export ZSH="/Users/guyi/.oh-my-zsh"
export PYENV_VIRTUALENV_DISABLE_PROMPT=1
export EDITOR=vim

ZSH_THEME="powerlevel10k/powerlevel10k"

setopt HIST_EXPIRE_DUPS_FIRST
setopt HIST_IGNORE_ALL_DUPS

if type brew &>/dev/null; then
	FPATH=$(brew --prefix)/share/zsh-completions:$FPATH
	autoload -Uz compinit
	compinit
fi

HOMEBREW_COMMAND_NOT_FOUND_HANDLER="$(brew --repository)/Library/Homebrew/command-not-found/handler.sh"
if [ -f "$HOMEBREW_COMMAND_NOT_FOUND_HANDLER" ]; then
  source "$HOMEBREW_COMMAND_NOT_FOUND_HANDLER";
fi

plugins=()
plugins+=(git)
plugins+=(conda-zsh-completion)
#plugins+=(command-not-found)
plugins+=(you-should-use)
#plugins+=(zsh-autocomplete)
plugins+=(autoupdate)
plugins+=(ssh-agent)
plugins+=(z)
plugins+=(extract)
plugins+=(fast-syntax-highlighting)
plugins+=(web-search)
# plugins+=(autoenv)
# plugins+=(zsh-syntax-highlighting)

export ZSH_CUSTOM_AUTOUPDATE_QUIET=true

source $ZSH/oh-my-zsh.sh

function omz_termsupport_precmd {
  [[ "${DISABLE_AUTO_TITLE:-}" != true ]] || return
  title "$ZSH_THEME_TERM_TAB_TITLE_IDLE [$USER@$(hostname -s)]" "$ZSH_THEME_TERM_TAB_TITLE_IDLE [$USER@$(hostname -s)]"
}

function omz_termsupport_preexec {
  [[ "${DISABLE_AUTO_TITLE:-}" != true ]] || return

  emulate -L zsh
  setopt extended_glob

  # split command into array of arguments
  local -a cmdargs
  cmdargs=("${(z)2}")
  # if running fg, extract the command from the job description
  if [[ "${cmdargs[1]}" = fg ]]; then
    # get the job id from the first argument passed to the fg command
    local job_id jobspec="${cmdargs[2]#%}"
    # logic based on jobs arguments:
    # http://zsh.sourceforge.net/Doc/Release/Jobs-_0026-Signals.html#Jobs
    # https://www.zsh.org/mla/users/2007/msg00704.html
    case "$jobspec" in
      <->) # %number argument:
        # use the same <number> passed as an argument
        job_id=${jobspec} ;;
      ""|%|+) # empty, %% or %+ argument:
        # use the current job, which appears with a + in $jobstates:
        # suspended:+:5071=suspended (tty output)
        job_id=${(k)jobstates[(r)*:+:*]} ;;
      -) # %- argument:
        # use the previous job, which appears with a - in $jobstates:
        # suspended:-:6493=suspended (signal)
        job_id=${(k)jobstates[(r)*:-:*]} ;;
      [?]*) # %?string argument:
        # use $jobtexts to match for a job whose command *contains* <string>
        job_id=${(k)jobtexts[(r)*${(Q)jobspec}*]} ;;
      *) # %string argument:
        # use $jobtexts to match for a job whose command *starts with* <string>
        job_id=${(k)jobtexts[(r)${(Q)jobspec}*]} ;;
    esac

    # override preexec function arguments with job command
    if [[ -n "${jobtexts[$job_id]}" ]]; then
      1="${jobtexts[$job_id]}"
      2="${jobtexts[$job_id]}"
    fi
  fi

  # cmd name only, or if this is sudo or ssh, the next cmd
  local CMD="${1[(wr)^(*=*|sudo|ssh|mosh|rake|-*)]:gs/%/%%}"
  local LINE="${2:gs/%/%%}"

  title "%100>...>${LINE} [$USER@$(hostname -s)]%<<" "$CMD [$USER@$(hostname -s)]"
}

#bindkey '\t' menu-select "$terminfo[kcbt]" menu-select
#bindkey -M menuselect '\t' menu-complete "$terminfo[kcbt]" reverse-menu-complete
#zstyle ':autocomplete:*complete*:*' insert-unambiguous yes

# To customize prompt, run `p10k configure` or edit ~/.p10k.zsh.
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh

umask 0022

alias ll='eza -l --icons auto --git --time-style iso'
alias lla='ll -a'
alias ls='eza --icons auto'
alias la='eza -a --icons auto'
alias l='eza --git-ignore --icons auto'

# eval `dircolors ~/.dircolors/dircolors.ansi-dark`

set_proxy() {
    HOST=localhost
    export http_proxy=http://$HOST:7890
    export https_proxy=http://$HOST:7890
    export ftp_proxy=$HOST:7890
    export no_proxy=login.csail.mit.edu,202.120.39.121
}

# zsh $ZSH_CUSTOM/plugins/zsh-autocomplete/zsh-autocomplete.plugin.zsh

export ANDROID_HOME=/Users/$USER/Library/Android/sdk
export PATH=${PATH}:$ANDROID_HOME/tools/bin:$ANDROID_HOME/platform-tools
#export JAVA_HOME=/Library/Java/JavaVirtualMachines/jdk-18.0.1.1.jdk/Contents/Home
export PATH=${PATH}:/Library/TeX/texbin

source ~/.iterm2_shell_integration.zsh

source ~/venv-python3.13/bin/activate  # commented out by conda initialize

alias matlab='/Applications/MATLAB_R2021b.app/bin/matlab -nodesktop'

bindkey "^[^[[C" forward-word
bindkey "^[[1;3C" forward-word
bindkey "^[^[[D" backward-word
bindkey "^[[1;3D" backward-word
bindkey "^[[H" beginning-of-line
bindkey "^[[F" end-of-line
