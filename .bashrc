# If you face any issues, contact us on GitLab!

# ~/.bashrc

# If not running interactively, don't do anything
[[ $- != *i* ]] && return

alias ls='lsd -l'
alias ll='lsd -la'

export XCURSOR_THEME=capitaine-cursors-white
export XCURSOR_SIZE=24

export XDG_DATA_HOME="/home/sougato/.local/share"
export XDG_CONFIG_HOME="/home/sougato/.config"
export XDG_STATE_HOME="/home/sougato/.local/state"
export XDG_CACHE_HOME="/home/sougato/.cache"
export EDITOR="nvim"

eval "$(starship init bash)"

#colorscript random
# neofetch
# cowsay putsomethinghere

####################
## CUSTOM ALIASES ##
####################

# Misc Aliases
alias colourscript=colorscript
alias shell="echo $SHELL"
alias show="clear && colourscript random"

# Suckless
alias cld="rm config.def.h.rej config.def.h.orig dwm.1.rej dwm.c.rej config.h"
alias cldm="rm config.def.h.rej dmenu.c.orig config.h"
alias clds="rm config.def.h.rej st.c.orig config.h"
alias st="st -z 18"

# Emacs aliases
alias doom="~/.emacs.d/bin/doom"
alias ecli="emacs -nw"

# List
alias ls="lsd -l"
alias ll="lsd -Alh"

# Git
alias addall="git add ."
alias gitrm="git restore --staged"
alias commit="git commit -m"
alias push="git push"

# Packaging
#alias update-repo="repo-add chde-repo.db.tar.gz *.pkg.tar.zst"
#alias clean="rm -rf chde-configs/ pkg src"
#alias rn="rm chde-repo.db chde-repo.files;mv chde-repo.db.tar.gz chde-repo.db; mv chde-repo.files.tar.gz chde-repo.files"

# Dotfiles
alias d="git --git-dir=$HOME/.dotfiles/ --work-tree=$HOME"
alias dls="config ls-tree --full-tree -r --name-only HEAD"
alias da="d add -u"
alias dc="d commit -m"
alias dp="d push; d push codeberg; d push github"
alias ds="d status"
alias drm="d restore --staged"
alias cysinfoo=cysinfo
alias cysinfooo="cysinfo"
alias cysinfo_online="curl -s https://gitlab.com/charged1/cysinfo/-/raw/main/cysinfo.sh | bash"

alias se="sudoedit"
alias sen="sudoedit /etc/nixos/configuration.nix"
alias nrs="sudo nixos-rebuild switch"
alias nrb="sudo nixos-rebuild boot"
