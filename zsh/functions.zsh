# ======================
# Miguel's ZSH functions
# ======================

# Get IP info (set IPINFO_TOKEN for higher rate limits)
function ipinfo() {
    # If it's not empty, it must be a valid IP
    if [[ -n $1 && ! $1 =~ ^[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}$ ]]; then
        echo -e '\e[31mInvalid IP address (IPv4 only)\e[0m'
        return 1
    fi

    # If jq is installed, make the output prettier
    if exists jq; then
        curl -s ${IPINFO_TOKEN:+-u "$IPINFO_TOKEN:"} "https://ipinfo.io/$1" | jq
    else
        curl -s ${IPINFO_TOKEN:+-u "$IPINFO_TOKEN:"} "https://ipinfo.io/$1"
    fi
}

# yazi shell wrapper: https://yazi-rs.github.io/docs/quick-start#shell-wrapper
function y() {
    local tmp="$(mktemp -t "yazi-cwd.XXXXXX")" cwd
    yazi "$@" --cwd-file="$tmp"
    IFS= read -r -d '' cwd < "$tmp"
    [ -n "$cwd" ] && [ "$cwd" != "$PWD" ] && builtin cd -- "$cwd"
    rm -f -- "$tmp"
}

# Open files with the default app, detached from the terminal
function open() {
    (xdg-open "$@" >/dev/null 2>&1 &)
}

# Neovim in the current directory, or with the given files
function n() {
    if (( $# == 0 )); then
        command nvim .
    else
        command nvim "$@"
    fi
}

# Compress a file or directory into <name>.tar.gz (`decompress` is an alias)
function compress() {
    tar -czf "${1%/}.tar.gz" "${1%/}"
}


#### zoxide as cd #############################################################
# Paths that exist (and options like `cd -2`) go to the builtin cd; anything else is a zoxide query.
if exists zoxide; then
    alias cd='zd'
    function zd() {
        if (( $# == 0 )); then
            builtin cd ~
        elif [[ -d $1 || $1 == [-+]* ]]; then
            builtin cd "$@"
        elif z "$@" 2>/dev/null; then # hide zoxide's error, print ours below
            printf '\U000F17A9 '
            pwd
        else
            echo "cd: no directory or zoxide match for: $*" >&2
            return 1
        fi
    }
fi


#### Git worktrees ############################################################
# Create a branch in a new worktree next to the main repo (../<repo>--<branch>) and cd into it.
# Works from anywhere in the repo, including other worktrees. Usage: gwa <branch> [base]
function gwa() {
    if [[ -z $1 ]]; then
        echo "Usage: gwa <branch> [base]"
        return 1
    fi

    local branch="$1" base="$2" common root wt_path
    common=$(git rev-parse --path-format=absolute --git-common-dir) || return
    root="${common:h}" # the main worktree, as the common dir is <repo>/.git
    wt_path="${root:h}/${root:t}--${branch//\//-}"

    if git show-ref --verify --quiet "refs/heads/${branch}"; then
        git worktree add "$wt_path" "$branch" || return
    else
        git worktree add -b "$branch" "$wt_path" ${base:+"$base"} || return
    fi
    exists mise && mise trust --quiet "$wt_path"
    builtin cd "$wt_path"
}

# Remove a worktree and its branch, then cd to the main repo.
# Usage: gwr [worktree path or name] (default: current)
function gwr() {
    local target="${1:-.}" wt root common branch
    if [[ ! -d $target ]]; then
        # Like `git worktree remove`: a name is the unique last path component(s) of a worktree
        local -a wts=(${${(M)${(f)"$(git worktree list --porcelain)"}:#worktree *}#worktree })
        local -a matches=(${(M)wts:#*/$target})
        if (( ${#matches} != 1 )); then
            echo "${#matches} worktrees match '${target}'"
            return 1
        fi
        target="${matches[1]}"
    fi

    wt=$(git -C "$target" rev-parse --show-toplevel) || return
    common=$(git -C "$wt" rev-parse --path-format=absolute --git-common-dir) || return
    root="${common:h}"
    branch=$(git -C "$wt" branch --show-current)

    if [[ $wt == "$root" ]]; then
        echo "Not in a linked worktree: ${wt}"
        return 1
    fi

    local changes=$(git -C "$wt" status --short)
    if [[ -n $changes ]]; then
        echo -e "\e[33mUncommitted changes in ${wt:t}, lost on removal:\e[0m\n${changes}"
    fi
    local prompt="Remove worktree ${wt:t}${branch:+ and delete branch ${branch}}?"
    if exists gum; then
        gum confirm "$prompt" || return 1
    else
        read -q "?${prompt} [y/N] " || { echo; return 1; }
        echo
    fi
    [[ $PWD == ${wt}(|/*) ]] && builtin cd "$root"
    git -C "$root" worktree remove --force "$wt" || return
    [[ -n $branch ]] && git -C "$root" branch -D "$branch"
}


#### Tmux layouts #############################################################
# Create a Tmux Dev Layout with editor, ai, and terminal
# Usage: tdl <oc|cx|codex|other_ai> [<second_ai>]
function tdl() {
    [[ -z $1 ]] && { echo "Usage: tdl <oc|cx|codex|other_ai> [<second_ai>]"; return 1; }
    [[ -z $TMUX ]] && { echo "You must start tmux to use tdl."; return 1; }

    local current_dir="$PWD" editor_pane="$TMUX_PANE" ai_pane ai2_pane
    local ai="$1" ai2="$2"

    # Name the current window after the base directory name
    tmux rename-window -t "$editor_pane" "${current_dir:t}"

    # Split window vertically - top 85%, bottom 15%
    tmux split-window -v -p 15 -t "$editor_pane" -c "$current_dir"

    # Split editor pane horizontally - AI on right 40%
    ai_pane=$(tmux split-window -h -p 40 -t "$editor_pane" -c "$current_dir" -P -F '#{pane_id}')

    # If second AI provided, split the AI pane vertically
    if [[ -n $ai2 ]]; then
        ai2_pane=$(tmux split-window -v -t "$ai_pane" -c "$current_dir" -P -F '#{pane_id}')
        tmux send-keys -t "$ai2_pane" "$ai2" C-m
    fi

    tmux send-keys -t "$ai_pane" "$ai" C-m
    tmux send-keys -t "$editor_pane" "$EDITOR ." C-m
    tmux select-pane -t "$editor_pane"
}

# Create a Tmux Dev Square layout with editor, diff watch, terminal, and opencode
# Usage: tds
function tds() {
    [[ -n $1 ]] && { echo "Usage: tds"; return 1; }
    [[ -z $TMUX ]] && { echo "You must start tmux to use tds."; return 1; }

    local current_dir="$PWD" editor_pane="$TMUX_PANE" diff_pane terminal_pane opencode_pane

    tmux rename-window -t "$editor_pane" "${current_dir:t}"

    terminal_pane=$(tmux split-window -v -p 50 -t "$editor_pane" -c "$current_dir" -P -F '#{pane_id}')
    diff_pane=$(tmux split-window -h -p 50 -t "$editor_pane" -c "$current_dir" -P -F '#{pane_id}')
    opencode_pane=$(tmux split-window -h -p 50 -t "$terminal_pane" -c "$current_dir" -P -F '#{pane_id}')

    tmux send-keys -t "$editor_pane" -l "nvim ."
    tmux send-keys -t "$editor_pane" C-m
    tmux send-keys -t "$diff_pane" -l "hunk diff --watch"
    tmux send-keys -t "$diff_pane" C-m
    tmux send-keys -t "$opencode_pane" -l "opencode"
    tmux send-keys -t "$opencode_pane" C-m

    tmux select-pane -t "$editor_pane"
}

# Create multiple tdl windows with one per subdirectory in the current directory
# Usage: tdlm <oc|cx|codex|other_ai> [<second_ai>]
function tdlm() {
    [[ -z $1 ]] && { echo "Usage: tdlm <oc|cx|codex|other_ai> [<second_ai>]"; return 1; }
    [[ -z $TMUX ]] && { echo "You must start tmux to use tdlm."; return 1; }

    local ai="$1" ai2="$2" base_dir="$PWD" first=true dir pane_id

    # Rename the session to the current directory name (replace dots/colons which tmux disallows)
    tmux rename-session "${${base_dir:t}//[.:]/-}"

    for dir in "$base_dir"/*(N/); do
        if $first; then
            # Reuse the current window for the first project
            tmux send-keys -t "$TMUX_PANE" "cd ${(q)dir} && tdl $ai $ai2" C-m
            first=false
        else
            pane_id=$(tmux new-window -c "$dir" -P -F '#{pane_id}')
            tmux send-keys -t "$pane_id" "tdl $ai $ai2" C-m
        fi
    done
}


#### SSH reconnect ############################################################
# Wrap ssh to clean up the terminal and reconnect when a connection drops.
#
# A remote tmux or editor arms terminal modes over the SSH pipe (mouse tracking, focus reporting, the alternate
# screen) that only it can disarm. If the connection dies instead of exiting cleanly, those modes stay armed on the
# local terminal, and every mouse move floods the prompt with escape junk.
function ssh() {
    local rc started=$SECONDS

    command ssh "$@"
    rc=$?

    [[ -t 1 ]] || return $rc
    _ssh_disarm

    # Reconnect only when an interactive session drops: ssh exits 255 for transport failures, but a fast 255 is a
    # connect/auth failure, a remote command's own 255 must not replay its side effects, and redirected stdin would
    # feed the remaining piped input to a fresh remote shell.
    if (( rc != 255 )) || [[ ! -t 0 ]] || ! _ssh_interactive "$@" || (( SECONDS - started < 30 )); then
        return $rc
    fi

    # Retry in a subshell, so Ctrl-C cancels both the in-flight attempt and the loop itself
    (
        while true; do
            echo "Connection lost. Reconnecting (Ctrl-C to stop)..."
            sleep 2
            command ssh "$@"
            rc=$?
            _ssh_disarm
            (( rc != 255 )) && exit $rc
        done
    )
}

# Disarm mouse tracking, focus reporting, and the alternate screen, and show the cursor again
function _ssh_disarm() {
    printf '\e[?1000l\e[?1002l\e[?1003l\e[?1006l\e[?1004l\e[?1049l\e[?25h'
}

# True for an interactive session: a destination and no remote command (from the arguments or a RemoteCommand)
function _ssh_interactive() {
    # ssh(1) options that consume a value, so their arguments are not mistaken for the destination
    local value_opts="BbcDEeFIiJLlmOoPpQRSWw"
    local -a args=("$@")
    local arg letters i dest="" opts_done="" resolved

    while (( $# )); do
        arg="$1"
        shift

        if [[ -z $opts_done && $arg == "--" ]]; then
            opts_done=1
        elif [[ -z $opts_done && $arg == -?* ]]; then
            letters="${arg#-}"
            for (( i = 1; i <= ${#letters}; i++ )); do
                if [[ $value_opts == *"${letters[i]}"* ]]; then
                    # The value is glued to the letter (-p2222) unless the letter ends the argument (-p 2222)
                    (( i == ${#letters} )) && shift
                    break
                fi
            done
        elif [[ -z $dest ]]; then
            dest="$arg"
        else
            return 1
        fi
    done

    [[ -n $dest ]] || return 1

    resolved=$(command ssh -G "${args[@]}" 2>/dev/null) || return 1
    ! grep -i '^remotecommand ' <<< "$resolved" | grep -qvi '^remotecommand none$'
}


#### Neovim theme #############################################################
# Copy this machine's Omarchy Neovim theme to SSH hosts, so their Neovim (nvim/plugin/theme.lua) follows it too.
# Writes the same files Omarchy does, and theme.generation makes a running Neovim on the host reload the theme.
# Skips hosts that run Omarchy themselves, so their own theme is not overwritten.
# Usage: nvim-theme-push <host> [<host>...]
function nvim-theme-push() {
    local spec="$HOME/.local/state/omarchy/current/theme/neovim.lua" host rc=0

    [[ -z $1 ]] && { echo "Usage: nvim-theme-push <host> [<host>...]"; return 1; }
    [[ -r $spec ]] || { echo -e "\e[31mNo Omarchy Neovim theme at $spec\e[0m"; return 1; }

    for host in "$@"; do
        # shellcheck disable=SC2016 # Expanded by the remote shell
        if command ssh "$host" '
            command -v omarchy >/dev/null && exit 3
            d=~/.local/state/omarchy/current
            mkdir -p "$d/theme" && cat > "$d/theme/neovim.lua" && date +%s > "$d/theme.generation"
        ' < "$spec"; then
            echo "$host: theme pushed"
        else
            (( $? == 3 )) && echo "$host: runs Omarchy, skipped" || { echo -e "\e[31m$host: push failed\e[0m"; rc=1; }
        fi
    done
    return $rc
}
