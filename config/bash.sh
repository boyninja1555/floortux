# do nothing if not running interactively
case $- in
*i*) ;;
*) return ;;
esac

# don't put duplicate lines or lines starting with spaces in history
HISTCONTROL=ignoreboth

# append to history file
shopt -s histappend

# for setting history length see HISTSIZE and HISTFILESIZE in bash(1)
HISTSIZE=1000
HISTFILESIZE=2000

# update LINES and COLUMNS on window resize
shopt -s checkwinsize

# shell prompt
PS1='\[\e[38;5;208;3m\]\T\[\e[0;37m\]|\[\e[32;1m\]\u\[\e[0m\]@\[\e[94;1m\]\h\[\e[0;37m\]:\[\e[96m\]\W\[\e[0m\]\\$ '

# 'ls' color support
if [ -x /usr/bin/dircolors ]; then
	test -r ~/.dircolors && eval "$(dircolors -b ~/.dircolors)" || eval "$(dircolors -b)"
	alias ls='ls --color=auto'
	alias grep='grep --color=auto'
	alias fgrep='fgrep --color=auto'
	alias egrep='egrep --color=auto'
fi

if [ -f ~/.bash_aliases ]; then
	. ~/.bash_aliases
fi
