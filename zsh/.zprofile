# shortcut: use Zsh builtins for the standard Apple Silicon layout, use shellenv for other layouts.
if [[ $OSTYPE == darwin* && -x /opt/homebrew/bin/brew && -d /opt/homebrew/Cellar &&
      -d /opt/homebrew/Library/Homebrew && -z ${HOMEBREW_BREW_FILE-} ]]; then
  if [[ "$PATH:" != /opt/homebrew/bin:/opt/homebrew/sbin:* ]]; then
    export HOMEBREW_PREFIX=/opt/homebrew
    export HOMEBREW_CELLAR=/opt/homebrew/Cellar
    export HOMEBREW_REPOSITORY=/opt/homebrew
    fpath[1,0]=/opt/homebrew/share/zsh/site-functions
    export FPATH
    export PATH="/opt/homebrew/bin:/opt/homebrew/sbin${PATH+:$PATH}"
    if [[ -n ${MANPATH-} ]]; then
      MANPATH=${MANPATH%"${MANPATH##*[!:]}"}
      export MANPATH=":${MANPATH#"${MANPATH%%[!:]*}"}"
    fi
    export INFOPATH="/opt/homebrew/share/info:${INFOPATH:-}"
  fi
elif [[ $OSTYPE == darwin* ]]; then
  if [[ -x /opt/homebrew/bin/brew ]]; then
    eval "$(/opt/homebrew/bin/brew shellenv zsh)"
  elif [[ -x /usr/local/bin/brew ]]; then
    eval "$(/usr/local/bin/brew shellenv zsh)"
  fi
elif [[ $OSTYPE == linux* ]]; then
  for brew_bin in /home/linuxbrew/.linuxbrew/bin/brew "$HOME/.linuxbrew/bin/brew" "${commands[brew]}"; do
    if [[ -x $brew_bin ]]; then
      eval "$("$brew_bin" shellenv zsh)"
      break
    fi
  done
  unset brew_bin
fi

# Added by OrbStack: command-line tools and integration
# This won't be added again if you remove it.
if [[ $OSTYPE == darwin* && -r ~/.orbstack/shell/init.zsh ]]; then
  source ~/.orbstack/shell/init.zsh 2>/dev/null || :
fi
