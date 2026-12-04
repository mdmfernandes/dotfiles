# ====================
# Miguel's ZSH aliases
# ====================

# ls (eza, if installed)
if exists eza; then
    alias ls='eza -lh --group-directories-first --icons=auto'
    alias la='ls -a'
    alias lt='eza --tree --level=2 --long --icons --git'
    alias lta='lt -a'
    alias ltm='ls --sort=modified'  # newest last
    alias lsz='ls --sort=size'      # biggest last
    alias l.='ls -d .*'
else
    alias ls='ls -lh --color=auto --group-directories-first'
    alias la='ls -A'
    if exists tree; then
        alias lt='tree -L 2 -C --dirsfirst'
        alias lta='lt -a'
    fi
    alias ltm='ls -tr'  # newest last
    alias lsz='ls -Sr'  # biggest last
    alias l.='ls -d .*'
fi
alias ll='ls'
alias l='ls'

# cd
alias ...=../..
alias ....=../../..
alias .....=../../../..
alias ......=../../../../..
alias -- -='cd -'
alias 1='cd -'
alias 2='cd -2'
alias 3='cd -3'
alias 4='cd -4'
alias 5='cd -5'
alias 6='cd -6'
alias 7='cd -7'
alias 8='cd -8'
alias 9='cd -9'
alias dv='dirs -v'

# grep
alias grep='grep --color=auto --exclude-dir={.bzr,CVS,.git,.hg,.svn,.idea,.tox}'

# Man pages
alias help='man'

# ripgrep
if exists rg; then
    alias rga='rg --text' # Treat binary files as text
    alias rgu='rg -uuu'   # Unrestricted grep (similar to `grep -r`)
fi

# fd
if exists fd; then
    alias fdu='fd -uuu' # Unrestricted find
fi

# Make directory with parents
alias md='mkdir -pv'

# Use colordiff for diff, if installed
if exists colordiff; then
    alias diff='colordiff'
else
    alias diff='diff --color=auto'
fi

# Use bat as cat, if installed
if exists bat; then
    alias cat='bat -pp'
fi

# Show path with \n
alias path='printf ${PATH//:/\\n}'

# Vim
if exists nvim; then
    alias nvi='nvim'
    alias vimdiff='nvim -d'
fi
# `sudo -e` is the same as `sudoedit` but also works in MacOS
alias svi='sudo -e' # Requires 'EDITOR=nvim'

# Show all ports
alias ports='ss -tulpan'

## Security
# Confirmation before override
alias mv='mv -i'
alias rm='rm -i'
alias cp='cp -i'
alias ln='ln -i'
# Don't allow to operate recursively on '/'
alias chown='chown --preserve-root'
alias chmod='chmod --preserve-root'
alias chgrp='chgrp --preserve-root'

# Disks
alias df='df -h'
alias dud='du -d 1 -h'        # Size of files at depth 1 in current location
alias duf='du -sh'            # Size of files in current location
alias dusz='du -sh -- * | sort -h' # size of each file in current location, biggest last
alias du='du -h'
alias lsblkf='lsblk --fs' # Show info about filesystems in `lsblk`

# IP
alias ip='ip -color=auto' # Colorize the output if a terminal is available

# Git
alias ga='git add'
alias gaa='git add --all'
alias gb='git branch -vv'
alias gba='git branch -a -vv'
alias gbd='git branch --delete'
alias gbdf='git branch --delete --force'
alias gbr='git branch --remote'
alias gbu='git branch --set-upstream-to'
alias gc='git commit -v'
alias gc!='git commit -v --amend'
alias gcn!='git commit -v --no-edit --amend'
alias gca='git commit -v -a'
alias gca!='git commit -v -a --amend'
alias gcan!='git commit -v -a --no-edit --amend'
alias gcam='git commit -a -m'
alias gcb='git checkout -b'
alias gcm='git commit -m'
alias gco='git checkout'
alias gd='git diff'
alias gds='git diff --stat'
alias gfv='git fetch --verbose'
alias gfp='git fetch --verbose --prune'
alias gl='git log --no-merges'
alias gld='git log --no-merges --patch'
alias glm='git log'
alias gls='git log --stat --no-merges'
alias glsm='git log --stat'
alias glg='git log --graph'
alias glga='git log --graph --decorate --all'
alias glo='git log --oneline --decorate --no-merges'
alias glog='git log --oneline --decorate --graph'
alias gloga='git log --oneline --decorate --graph --all'
alias glom='git log --oneline --decorate'
alias glon='git log --oneline --no-decorate --no-merges'
alias gmf='git merge --ff-only'
alias gp='git push'
alias gpd='git push --dry-run'
alias gpf='git push --force-with-lease'
alias grst='git reset --mixed'
alias grsth='git reset --hard'
alias grsts='git reset --soft'
alias grv='git remote --verbose'
alias grb='git rebase'
alias gri='git rebase --interactive'
alias gst='git status'
alias gss='git status --short'
alias gsw='git switch'
alias gswc='git switch --create'
alias gswd='git switch --detach'
alias gtg='git tag'
alias gtgn='git tag -n'
alias gtgr='git ls-remote --tags'
alias guf='git pull --ff-only'
alias gur='git pull --rebase'
alias gwl='git worktree list'

# TMUX
# Attach a session (last or named)
ta() {
    # If it has no arguments
    if [ -z "$1" ]; then
        tmux attach-session
    else
        tmux attach-session -t $1
    fi
}
# Create a session (default or named)
ts() {
    # If it has no arguments
    if [ -z "$1" ]; then
        tmux new-session
    else
        tmux new-session -A -s $1
    fi
}
alias tl='tmux list-sessions'
alias tk='tmux kill-session -t'
alias t='tmux attach || tmux new -s Work' # attach, or create the Work session

# AI and tools
if exists opencode; then
    alias oc='opencode --auto'
fi
if exists claude; then
    alias cx='printf "\033[2J\033[3J\033[H" && claude --permission-mode auto'
fi
if exists mise; then
    alias mup='MISE_MINIMUM_RELEASE_AGE=0 mise up'
fi

# Compression
alias decompress='tar -xzf'

# Other commands
alias :q='exit'
alias copy="${clipboard_copy}"   # set in zshrc: Wayland, X11 or OSC 52
alias zshrc="${=EDITOR} $ZDOTDIR/.zshrc"
