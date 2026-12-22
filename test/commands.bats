#!/usr/bin/env bats

# shellcheck source=test/commands_helpers.bash
source "${BATS_TEST_DIRNAME:-.}/commands_helpers.bash"

@test "commands - status device prints every device" {
  # Arrange
  local name=device
  stored_reading

  # Act
  tool status "${name}"

  # Assert
  [[ "${status}" -eq 0 ]]
  [[ "${output}" == "AirPods Pro 85%, MX Master 50%" ]]
}

@test "commands - status icon, count and min print their placeholders" {
  # Arrange
  stored_reading
  tool status icon
  local icon="${output}"
  tool status count
  local count="${output}"

  # Act
  tool status min

  # Assert
  [[ "${icon}" == "BT" ]]
  [[ "${count}" == "2" ]]
  [[ "${output}" == "MX Master 50%" ]]
}

@test "commands - status NAME medium and compact select the short forms" {
  # Arrange
  stored_reading
  tool status device medium
  local medium="${output}"
  tool status device compact
  local compact="${output}"

  # Act
  tool status min compact

  # Assert
  [[ "${medium}" == "AirPods 85%, MX 50%" ]]
  [[ "${compact}" == "2 50%" ]]
  [[ "${output}" == "50%" ]]
}

@test "commands - status with a form it does not know prints the full form" {
  # Arrange
  stored_reading

  # Act
  tool status device narrow

  # Assert
  [[ "${status}" -eq 0 ]]
  [[ "${output}" == "AirPods Pro 85%, MX Master 50%" ]]
}

@test "commands - status without a name is a usage error" {
  # Arrange
  local command=status

  # Act
  tool "${command}"

  # Assert
  [[ "${status}" -eq 1 ]]
  [[ "${output}" == "bluetooth-revamped: no placeholder given. run 'bluetooth-revamped help' for usage." ]]
}

@test "commands - status with an unknown name is a bad value" {
  # Arrange
  local name=battery

  # Act
  tool status "${name}"

  # Assert
  [[ "${status}" -eq 1 ]]
  [[ "${output}" == "bluetooth-revamped: status must be device, icon, count or min, got: battery" ]]
}

@test "commands - options in both forms change what status prints" {
  # Arrange
  local separator=' | '
  stored_reading

  # Act
  tool --separator "${separator}" --format='<%s>' status device

  # Assert
  [[ "${output}" == "<AirPods Pro 85% | MX Master 50%>" ]]
}

@test "commands - an option wins over the environment" {
  # Arrange
  stored_reading
  local bluetooth_revamped_icon=env

  # Act
  BLUETOOTH_REVAMPED_ICON="${bluetooth_revamped_icon}" tool --icon=flag status icon

  # Assert
  [[ "${output}" == "flag" ]]
}

@test "commands - the environment wins over the tmux option" {
  # Arrange
  stored_reading
  local bluetooth_revamped_icon=env
  printf 'tmux' >"${REVAMPED_TEST_TMUX_DIR}/g.-._bluetooth_revamped_icon"

  # Act
  BLUETOOTH_REVAMPED_ICON="${bluetooth_revamped_icon}" tool status icon

  # Assert
  [[ "${output}" == "env" ]]
}

apply_tool_call() {
  local root
  root="$(cd "${REVAMPED_TESTS_DIR}/.." && pwd)"
  printf "#('%s/bin/bluetooth-revamped' status %s)" "${root}" "$1"
}

@test "commands - apply --compact overrides the compact tmux option" {
  # Arrange
  tmux set-option -g status-right '#{bluetooth_count}#{bluetooth_min}'
  tmux set-option -g @bluetooth_revamped_compact icon
  local count min
  count="$(apply_tool_call count)"
  min="$(apply_tool_call min)"
  local min_medium
  min_medium="$(apply_tool_call 'min medium')"

  # Act
  tool --compact count apply

  # Assert
  [[ "${status}" -eq 0 ]]
  local value
  value="$(tmux show-option -gqv status-right)"
  [[ "${value}" == "${count}#{?#{e|>=:#{client_width},200},${min},#{?#{e|>=:#{client_width},120},${min_medium},}}" ]]
}

@test "commands - apply --medium overrides the medium tmux option" {
  # Arrange
  tmux set-option -g status-right '#{bluetooth_count}#{bluetooth_min}'
  tmux set-option -g @bluetooth_revamped_medium icon
  local count min
  count="$(apply_tool_call count)"
  min="$(apply_tool_call min)"

  # Act
  tool --medium count apply

  # Assert
  [[ "${status}" -eq 0 ]]
  local value
  value="$(tmux show-option -gqv status-right)"
  [[ "${value}" == "${count}#{?#{e|>=:#{client_width},200},${min},#{?#{e|>=:#{client_width},120},,}}" ]]
}

@test "commands - apply leaves the popup key alone when another binding holds it" {
  # Arrange
  mkdir -p "${BATS_TEST_TMPDIR}/stubs"
  printf "#!/bin/sh\\nif [ \"\$1\" = list-keys ]; then printf \"bind-key -T prefix M-h split-window\\\\n\"; exit 0; fi\\nexec \"%s/bin/tmux\" \"\$@\"\\n" "${REVAMPED_TESTS_DIR}" >"${BATS_TEST_TMPDIR}/stubs/tmux"
  chmod +x "${BATS_TEST_TMPDIR}/stubs/tmux"
  export REVAMPED_TEST_TMUX_LOG="${BATS_TEST_TMPDIR}/tmux.log"

  # Act
  tool apply

  # Assert
  [[ "${status}" -eq 0 ]]
  run grep -c '^bind-key' "${REVAMPED_TEST_TMUX_LOG}"
  [[ "${output}" == "0" ]]
}

@test "commands - BLUETOOTH_REVAMPED_COMPACT overrides the compact tmux option" {
  # Arrange
  tmux set-option -g status-right '#{bluetooth_count}#{bluetooth_min}'
  tmux set-option -g @bluetooth_revamped_compact icon
  local count min
  count="$(apply_tool_call count)"
  min="$(apply_tool_call min)"
  local min_medium
  min_medium="$(apply_tool_call 'min medium')"

  # Act
  BLUETOOTH_REVAMPED_COMPACT=count tool apply

  # Assert
  [[ "${status}" -eq 0 ]]
  local value
  value="$(tmux show-option -gqv status-right)"
  [[ "${value}" == "${count}#{?#{e|>=:#{client_width},200},${min},#{?#{e|>=:#{client_width},120},${min_medium},}}" ]]
}

@test "commands - -- ends the options" {
  # Arrange
  local name=device
  stored_reading

  # Act
  tool -- status "${name}"

  # Assert
  [[ "${status}" -eq 0 ]]
  [[ "${output}" == "AirPods Pro 85%, MX Master 50%" ]]
}

@test "commands - an option without its value is a usage error" {
  # Arrange
  local option=--icon

  # Act
  tool status icon "${option}"

  # Assert
  [[ "${status}" -eq 1 ]]
  [[ "${output}" == "bluetooth-revamped: option '--icon' needs a value. run 'bluetooth-revamped help' for usage." ]]
}

@test "commands - an unknown option is a usage error before any reading" {
  # Arrange
  local option=--loud

  # Act
  tool "${option}" status device

  # Assert
  [[ "${status}" -eq 1 ]]
  [[ "${output}" == "bluetooth-revamped: unknown option '--loud'. run 'bluetooth-revamped help' for usage." ]]
}

@test "commands - an interval that is not a number is a bad value" {
  # Arrange
  local interval=soon

  # Act
  tool --interval "${interval}" status device

  # Assert
  [[ "${status}" -eq 1 ]]
  [[ "${output}" == "bluetooth-revamped: --interval must be a whole number of seconds, got: soon" ]]
}

@test "commands - an interval from the environment is checked too" {
  # Arrange
  export BLUETOOTH_REVAMPED_INTERVAL=1m

  # Act
  tool status device

  # Assert
  [[ "${status}" -eq 1 ]]
  [[ "${output}" == "bluetooth-revamped: --interval must be a whole number of seconds, got: 1m" ]]
}

@test "commands - an interval of 3600 keeps a reading for an hour" {
  # Arrange
  tool refresh
  one_device
  export REVAMPED_TEST_NOW=1003000

  # Act
  tool --interval 3600 status count

  # Assert
  [[ "${output}" == "2" ]]
}

@test "commands - list prints one device per line" {
  # Arrange
  local command=list

  # Act
  tool "${command}"

  # Assert
  [[ "${status}" -eq 0 ]]
  [[ "${output}" == $'AirPods Pro 85%\nMX Master 50%' ]]
}

@test "commands - list prints nothing with nothing connected" {
  # Arrange
  : >"${REVAMPED_TEST_BLUETOOTH_DUMP}"

  # Act
  tool list

  # Assert
  [[ "${status}" -eq 0 ]]
  [[ -z "${output}" ]]
}

@test "commands - list --json prints one JSON object" {
  # Arrange
  local flag=--json

  # Act
  tool list "${flag}"

  # Assert
  [[ "${status}" -eq 0 ]]
  [[ "${output}" == '{"devices":[{"name":"AirPods Pro","battery":85},{"name":"MX Master","battery":50}]}' ]]
}

@test "commands - --json with any command but list is a usage error" {
  # Arrange
  local flag=--json

  # Act
  tool "${flag}" status device

  # Assert
  [[ "${status}" -eq 1 ]]
  [[ "${output}" == "bluetooth-revamped: option '--json' works only with list. run 'bluetooth-revamped help' for usage." ]]
}

@test "commands - refresh reads now and says how many devices are connected" {
  # Arrange
  local command=refresh

  # Act
  tool "${command}"

  # Assert
  [[ "${status}" -eq 0 ]]
  [[ "${output}" == "Refreshed. 2 devices are connected." ]]
}

@test "commands - refresh says one device in the singular" {
  # Arrange
  one_device

  # Act
  tool refresh

  # Assert
  [[ "${output}" == "Refreshed. 1 device is connected." ]]
}

@test "commands - doctor checks upower on Linux" {
  # Arrange
  local uname_s=Linux

  # Act
  REVAMPED_TEST_UNAME_S="${uname_s}" tool doctor

  # Assert
  [[ "${status}" -eq 0 ]]
  [[ "${output}" =~ upower\ +ok ]]
}

@test "commands - doctor exits 1 on Linux without upower" {
  # Arrange
  local uname_s=Linux
  REVAMPED_TEST_UNAME_S="${uname_s}" harness_hide upower

  # Act
  REVAMPED_TEST_UNAME_S="${uname_s}" tool doctor

  # Assert
  [[ "${status}" -eq 1 ]]
  [[ "${output}" =~ upower\ +missing\ +apt\ install\ upower ]]
}

@test "commands - doctor checks system_profiler on macOS" {
  # Arrange
  local command=doctor

  # Act
  tool "${command}"

  # Assert
  [[ "${status}" -eq 0 ]]
  [[ "${output}" =~ system_profiler\ +ok ]]
}

@test "commands - doctor warns on a system with no Bluetooth reader" {
  # Arrange
  local uname_s=FreeBSD

  # Act
  REVAMPED_TEST_UNAME_S="${uname_s}" tool doctor

  # Assert
  [[ "${status}" -eq 0 ]]
  [[ "${output}" =~ source\ +warn\ +no\ Bluetooth\ reader ]]
}

@test "commands - an inherited internal variable of the plugin is ignored" {
  # Arrange
  export BLUETOOTH_REVAMPED_CORE_LOADED=1
  export BLUETOOTH_REVAMPED_DEFAULT_ICON=fake

  # Act
  tool version

  # Assert
  [[ "${status}" -eq 0 ]]
  [[ "${lines[0]}" =~ ^bluetooth-revamped\ [0-9]+\.[0-9]+\.[0-9]+$ ]]
}

@test "commands - status starts a background reading and the next call shows it" {
  # Arrange
  local wait=0.01 tries=0
  tool status count

  # Act
  until lock_released || [[ "${tries}" -ge 12 ]]; do
    sleep "${wait}"
    wait=$(awk -v w="${wait}" 'BEGIN { print w * 2 }')
    tries=$((tries + 1))
  done

  # Assert
  [[ "${output}" == "0" ]]
  tool status count
  [[ "${output}" == "2" ]]
}

@test "commands - status renders empty when no tmux server answers" {
  # Arrange
  local tmux_fail=1

  # Act
  REVAMPED_TEST_TMUX_FAIL="${tmux_fail}" tool status device

  # Assert
  [[ "${status}" -eq 0 ]]
  [[ -z "${output}" ]]
}

@test "commands - list still prints the devices when no tmux server answers" {
  # Arrange
  local tmux_fail=1

  # Act
  REVAMPED_TEST_TMUX_FAIL="${tmux_fail}" tool list

  # Assert
  [[ "${status}" -eq 0 ]]
  [[ "${output}" == $'AirPods Pro 85%\nMX Master 50%' ]]
}

@test "commands - refresh says why it fails when no tmux server answers" {
  # Arrange
  local tmux_fail=1

  # Act
  REVAMPED_TEST_TMUX_FAIL="${tmux_fail}" tool refresh

  # Assert
  [[ "${status}" -eq 1 ]]
  [[ "${output}" == "bluetooth-revamped: no tmux server is running, so the reading has nowhere to go" ]]
}

@test "commands - doctor names a tmux option whose value it does not know" {
  # Arrange
  tmux set-option -g @bluetooth_revamped_low soon

  # Act
  tool doctor

  # Assert
  run grep '^settings' <<<"${output}"
  [[ "${output}" == "settings           warn     unknown values: low=soon" ]]
}
