# Interactive shell defaults for the tex-template container.
# The account bashrc sources this file. Do not execute it.

# Do nothing in non interactive shells.
case "$-" in
  *i*) ;;
  *) return 0 ;;
esac

# History: larger, without duplicates, written after every command. The
# shell-history feature appends HISTFILE=/dc/shellhistory/.bash_history to
# this .bashrc after this file is sourced, so it wins in the Dev Container.
# Plain Docker Compose runs have no history volume and use the default file.
HISTSIZE=10000
HISTFILESIZE=20000
HISTCONTROL=ignoreboth:erasedups
shopt -s histappend cmdhist checkwinsize globstar
PROMPT_COMMAND="history -a${PROMPT_COMMAND:+;${PROMPT_COMMAND}}"

# Tab completion for commands, options and Git.
if ! shopt -oq posix && [ -r /usr/share/bash-completion/bash_completion ]; then
  # shellcheck source=/dev/null
  . /usr/share/bash-completion/bash_completion
fi

# Prompt with the current folder and Git branch. A no-op replaces the Git helper
# when it is not installed, so the prompt never prints errors.
if [ -r /usr/lib/git-core/git-sh-prompt ]; then
  . /usr/lib/git-core/git-sh-prompt
  GIT_PS1_SHOWDIRTYSTATE=1
fi
type __git_ps1 > /dev/null 2>&1 || __git_ps1() { :; }
PS1='\[\e[32m\]\u\[\e[0m\] \[\e[34m\]\w\[\e[0m\]$(__git_ps1 " (%s)")\n\$ '

# Short aliases. The tex prefix avoids clashes with system commands.
alias ls='ls --color=auto'
alias ll='ls -alF'
alias grep='grep --color=auto'
alias tex-build='bash /workspace/scripts/build.sh'
alias tex-watch='bash /workspace/scripts/build.sh --watch'
alias tex-lint='bash /workspace/scripts/lint.sh'
alias gs='git status --short --branch'
