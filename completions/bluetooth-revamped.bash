# shellcheck shell=bash

_bluetooth_revamped_reply() {
  local words
  words=$(compgen "$@") || :
  IFS=$'\n' read -r -d '' -a COMPREPLY <<<"${words}" || :
}

_bluetooth_revamped() {
  local cur prev
  cur="${COMP_WORDS[COMP_CWORD]}"
  prev="${COMP_WORDS[COMP_CWORD - 1]}"

  case "${prev}" in
  --theme)
    _bluetooth_revamped_reply -W "kodougu catppuccin-mocha catppuccin-latte dracula nord gruvbox tokyo-night mono" -- "${cur}" || :
    return
    ;;
  status)
    _bluetooth_revamped_reply -W "device icon count min" -- "${cur}" || :
    return
    ;;
  power)
    _bluetooth_revamped_reply -W "on off toggle" -- "${cur}" || :
    return
    ;;
  --icons | --notify)
    _bluetooth_revamped_reply -W "0 1" -- "${cur}" || :
    return
    ;;
  --interval | --format | --separator | --icon | --low | --popup-key | --medium | --compact | connect | disconnect)
    COMPREPLY=()
    return
    ;;
  *) ;;
  esac

  _bluetooth_revamped_reply -W "status apply list refresh connect disconnect power popup doctor version help --interval --format --separator --icon --icons --notify --low --popup-key --medium --compact --json --theme" -- "${cur}" || :
}

complete -F _bluetooth_revamped bluetooth-revamped
