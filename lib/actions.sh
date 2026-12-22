#!/bin/sh

[ -n "${BLUETOOTH_REVAMPED_ACTIONS_LOADED:-}" ] && return 0
BLUETOOTH_REVAMPED_ACTIONS_LOADED=1

# shellcheck source=SCRIPTDIR/../lib/bluetooth.sh
. "${REVAMPED_LIB:?}/bluetooth.sh"

bluetooth_revamped_popup_key() {
  bluetooth_revamped_setting popup_key "${BLUETOOTH_REVAMPED_DEFAULT_POPUP_KEY}"
}

bluetooth_revamped_binding() {
  bluetooth_revamped_binding_keys=$(tmux list-keys -T prefix 2>/dev/null) || bluetooth_revamped_binding_keys=""
  printf '%s' "${bluetooth_revamped_binding_keys}" | awk -v key="$1" '{ for (i = 1; i < NF; i++) { if ($i == "-T") { if ($(i + 2) == key) { print } break } } }'
}

bluetooth_revamped_tool() {
  if revamped_is_macos; then
    printf 'blueutil\n'
  else
    printf 'bluetoothctl\n'
  fi
}

bluetooth_revamped_remedy() {
  if revamped_is_macos; then
    printf 'brew install blueutil\n'
  else
    printf 'apt install bluez\n'
  fi
}

bluetooth_revamped_need_tool() {
  BLUETOOTH_REVAMPED_TOOL=$(bluetooth_revamped_tool)
  BLUETOOTH_REVAMPED_PROBLEM=""
  revamped_has_command "${BLUETOOTH_REVAMPED_TOOL}" && return 0
  bluetooth_revamped_need_tool_remedy=$(bluetooth_revamped_remedy)
  BLUETOOTH_REVAMPED_PROBLEM="$1 needs ${BLUETOOTH_REVAMPED_TOOL}. install it with: ${bluetooth_revamped_need_tool_remedy}"
}

bluetooth_revamped_find() {
  printf '%s\n' "${BLUETOOTH_REVAMPED_RECORDS}" | BLUETOOTH_REVAMPED_WANT="$1" awk -F '\t' '
    BEGIN { want = ENVIRON["BLUETOOTH_REVAMPED_WANT"] }
    NF >= 5 && (tolower($2) == tolower(want) || $5 == want) { print $1 "\t" $2 "\t" $5; exit }
  '
}

bluetooth_revamped_names() {
  printf '%s\n' "${BLUETOOTH_REVAMPED_RECORDS}" | awk -F '\t' -v state="$1" 'NF >= 5 && $1 == state { print $5 }'
}

bluetooth_revamped_run_tool() {
  if revamped_is_macos; then
    blueutil "--$1" "$2" >/dev/null 2>&1
  else
    bluetoothctl "$1" "$2" >/dev/null 2>&1
  fi
}

bluetooth_revamped_action() {
  bluetooth_revamped_need_tool "$1"
  [ -z "${BLUETOOTH_REVAMPED_PROBLEM}" ] || return 0
  bluetooth_revamped_collect || return
  bluetooth_revamped_action_match=$(bluetooth_revamped_find "$2") || return
  if [ -z "${bluetooth_revamped_action_match}" ]; then
    BLUETOOTH_REVAMPED_PROBLEM="no paired device is named or addressed '$2'"
    return 0
  fi
  bluetooth_revamped_action_address=$(printf '%s\n' "${bluetooth_revamped_action_match}" | cut -f 2) || return
  bluetooth_revamped_action_name=$(printf '%s\n' "${bluetooth_revamped_action_match}" | cut -f 3) || return
  if ! bluetooth_revamped_run_tool "$1" "${bluetooth_revamped_action_address}"; then
    BLUETOOTH_REVAMPED_PROBLEM="${BLUETOOTH_REVAMPED_TOOL} could not $1 ${bluetooth_revamped_action_name}"
    return 0
  fi
  bluetooth_revamped_refresh || return
  BLUETOOTH_REVAMPED_DONE="${bluetooth_revamped_action_name} is $1ed."
}

bluetooth_revamped_power_state() {
  if revamped_is_macos; then
    bluetooth_revamped_power_state_raw=$(blueutil --power 2>/dev/null) || bluetooth_revamped_power_state_raw=""
  else
    bluetooth_revamped_power_state_raw=$(bluetoothctl show 2>/dev/null) || bluetooth_revamped_power_state_raw=""
  fi
  case "${bluetooth_revamped_power_state_raw}" in
  1 | *"Powered: yes"*) printf 'on\n' ;;
  *) printf 'off\n' ;;
  esac
}

bluetooth_revamped_power() {
  bluetooth_revamped_need_tool power
  [ -z "${BLUETOOTH_REVAMPED_PROBLEM}" ] || return 0
  bluetooth_revamped_power_want="$1"
  if [ "$1" = toggle ]; then
    bluetooth_revamped_power_now=$(bluetooth_revamped_power_state)
    bluetooth_revamped_power_want=on
    [ "${bluetooth_revamped_power_now}" = off ] || bluetooth_revamped_power_want=off
  fi
  if ! bluetooth_revamped_switch "${bluetooth_revamped_power_want}"; then
    BLUETOOTH_REVAMPED_PROBLEM="${BLUETOOTH_REVAMPED_TOOL} could not turn Bluetooth ${bluetooth_revamped_power_want}"
    return 0
  fi
  bluetooth_revamped_refresh || return
  BLUETOOTH_REVAMPED_DONE="Bluetooth is ${bluetooth_revamped_power_want}."
}

bluetooth_revamped_switch() {
  if revamped_is_macos; then
    case "$1" in
    on) blueutil --power 1 >/dev/null 2>&1 ;;
    *) blueutil --power 0 >/dev/null 2>&1 ;;
    esac
    return
  fi
  bluetoothctl power "$1" >/dev/null 2>&1
}

bluetooth_revamped_tier() {
  bluetooth_revamped_tier_value=$(bluetooth_revamped_setting "$1" "$2") || return
  [ -n "${bluetooth_revamped_tier_value}" ] || bluetooth_revamped_tier_value="$2"
  printf '%s\n' "${bluetooth_revamped_tier_value}"
}

bluetooth_revamped_apply_status() {
  bluetooth_revamped_apply_medium=$(bluetooth_revamped_tier medium "${BLUETOOTH_REVAMPED_DEFAULT_MEDIUM}") || return
  bluetooth_revamped_apply_compact=$(bluetooth_revamped_tier compact "${BLUETOOTH_REVAMPED_DEFAULT_COMPACT}") || return
  bluetooth_revamped_apply_breakpoints=$(revamped_tmux_get @revamped_breakpoints) || return
  revamped_publish_breakpoints "${bluetooth_revamped_apply_breakpoints}"
  bluetooth_revamped_apply_quoted=$(printf '%s\n' "${REVAMPED_LIB%/*}/bin/bluetooth-revamped" | sed -e "s/'/'\\\\''/g" -e 's/#/##/g') || return
  for bluetooth_revamped_apply_option in status-left status-right; do
    bluetooth_revamped_apply_current=$(revamped_tmux_get "${bluetooth_revamped_apply_option}") || return
    bluetooth_revamped_apply_new=$(revamped_publish_placeholders "${bluetooth_revamped_apply_current}" '#{' "${BLUETOOTH_REVAMPED_PLACEHOLDERS}" "#('${bluetooth_revamped_apply_quoted}' status " ')' "${bluetooth_revamped_apply_medium}" "${bluetooth_revamped_apply_compact}" "${BLUETOOTH_REVAMPED_SHORT}" ' ') || return
    revamped_tmux_set "${bluetooth_revamped_apply_option}" "${bluetooth_revamped_apply_new}" || return
  done
}

bluetooth_revamped_apply_bind() {
  bluetooth_revamped_apply_key=$(bluetooth_revamped_popup_key) || return
  [ -n "${bluetooth_revamped_apply_key}" ] || bluetooth_revamped_apply_key="${BLUETOOTH_REVAMPED_DEFAULT_POPUP_KEY}"
  [ "${bluetooth_revamped_apply_key}" != none ] || return 0
  bluetooth_revamped_apply_bound=$(bluetooth_revamped_binding "${bluetooth_revamped_apply_key}") || return
  case "${bluetooth_revamped_apply_bound}" in
  "" | *bluetooth-revamped*) : ;;
  *) return 0 ;;
  esac
  bluetooth_revamped_apply_tool=$(printf '%s\n' "${REVAMPED_LIB%/*}/bin/bluetooth-revamped" | sed -e "s/'/'\\\\''/g" -e "s/#/'\"\$(printf '%b' '\\\\0043')\"'/g") || return
  tmux bind-key -T prefix "${bluetooth_revamped_apply_key}" display-popup -E -w 80% -h 80% "'${bluetooth_revamped_apply_tool}' popup"
}

bluetooth_revamped_apply() {
  bluetooth_revamped_apply_status || return
  bluetooth_revamped_apply_bind
}
