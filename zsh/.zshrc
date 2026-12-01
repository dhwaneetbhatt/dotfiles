# Prompt preamble
# Put anything that may ask for console input above the instant prompt.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${USER}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${USER}.zsh"
fi

# PATH and asdf
# Older Homebrew asdf versions shipped a shell initializer.
if [[ -n $HOMEBREW_PREFIX && -r "$HOMEBREW_PREFIX/opt/asdf/libexec/asdf.sh" ]]; then
  source "$HOMEBREW_PREFIX/opt/asdf/libexec/asdf.sh"
fi

typeset -U path PATH
path=(
  ${HOMEBREW_PREFIX:+$HOMEBREW_PREFIX/bin}
  ${HOMEBREW_PREFIX:+$HOMEBREW_PREFIX/sbin}
  ${HOMEBREW_PREFIX:+$HOMEBREW_PREFIX/opt/curl/bin}
  ${HOMEBREW_PREFIX:+$HOMEBREW_PREFIX/opt/unzip/bin}
  "${ASDF_DATA_DIR:-$HOME/.asdf}/shims"
  "$HOME/.local/bin"
  "${path[@]}"
)
if [[ $OSTYPE == darwin* && -d /opt/homebrew/opt/libpq/bin ]]; then
  path[1,0]=/opt/homebrew/opt/libpq/bin
fi

# Oh My Zsh and completions
export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME="powerlevel10k/powerlevel10k"
DISABLE_UNTRACKED_FILES_DIRTY="true"
COMPLETION_WAITING_DOTS="true"
plugins=(git) # Herdr handles multiplexing.

source "$ZSH/oh-my-zsh.sh"

# History
HISTFILE="$HOME/.zsh_history"
HISTSIZE=50000
SAVEHIST=50000
HISTORY_IGNORE="(ls|cd|pwd|exit|cd ..|ls *)"

setopt EXTENDED_HISTORY SHARE_HISTORY HIST_IGNORE_ALL_DUPS HIST_IGNORE_SPACE
setopt HIST_REDUCE_BLANKS HIST_VERIFY

zshaddhistory() {
  emulate -L zsh
  [[ ! $1 =~ $HISTORY_IGNORE ]]
}

# Aliases and functions
alias zshconfig="nvim ~/.zshrc"
alias reload="source ~/.zshrc"

git() {
  if [[ ${1:-} == worktree && ${2:-} == add ]] && command -v git-sprout >/dev/null 2>&1; then
    shift 2
    command git sprout add "$@"
  else
    command git "$@"
  fi
}

# Fuzzy finder and key bindings
if (( $+commands[fd] )); then
  export FZF_DEFAULT_COMMAND='fd --type f'
elif (( $+commands[fdfind] )); then
  export FZF_DEFAULT_COMMAND='fdfind --type f'
fi
if [[ -n ${FZF_DEFAULT_COMMAND-} ]]; then
  export FZF_CTRL_T_COMMAND="${FZF_CTRL_T_COMMAND-$FZF_DEFAULT_COMMAND}"
fi
if [[ -f ~/.fzf.zsh ]]; then
  source ~/.fzf.zsh
elif (( $+commands[fzf] )); then
  fzf_shell_dir=${commands[fzf]:A:h:h}/shell
  # Older Debian packages ship the integration scripts as examples.
  if [[ $OSTYPE == linux* && ${commands[fzf]:A} == /usr/bin/fzf && -d /usr/share/doc/fzf/examples ]]; then
    fzf_shell_dir=/usr/share/doc/fzf/examples
  fi
  if [[ -r "$fzf_shell_dir/key-bindings.zsh" && -r "$fzf_shell_dir/completion.zsh" ]]; then
    source "$fzf_shell_dir/key-bindings.zsh"
    source "$fzf_shell_dir/completion.zsh"
  elif fzf_init=$(fzf --zsh 2>/dev/null); then
    eval "$fzf_init"
  fi
  unset fzf_init fzf_shell_dir
fi

# Prompt settings
[[ -f ~/.p10k.zsh ]] && source ~/.p10k.zsh

# Local environment
[[ -f ~/.zshrc.local ]] && source ~/.zshrc.local
[[ -f ~/.claude-env ]] && source ~/.claude-env

# Editor plugins
[[ -f "$ZSH_CUSTOM/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh" ]] &&
  source "$ZSH_CUSTOM/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh"

# Syntax highlighting must load after plugins that register ZLE widgets.
[[ -f "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh" ]] &&
  source "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"
