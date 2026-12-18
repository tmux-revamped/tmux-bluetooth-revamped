#!/usr/bin/env bats

# shellcheck source=test/tmux_helpers.bash
source "${BATS_TEST_DIRNAME:-.}/tmux_helpers.bash"

setup() {
  ROOT="$(cd "${BATS_TEST_DIRNAME}/.." && pwd)"
  setup_tmux_server
}

teardown() {
  [[ -z "${HOST:-}" ]] || command tmux -S "${HOST}" kill-server 2>/dev/null || :
  [[ -z "${HOST:-}" ]] || rm -f "${HOST}"
  teardown_tmux_server
}

settled() {
  local delay
  for delay in 0.01 0.02 0.05 0.1 0.1 0.2 0.2 0.5 0.5 1 1 1 2 2; do
    "$@" && return 0
    sleep "${delay}"
  done
  "$@"
}

attached() {
  local clients
  clients=$(tmux list-clients -F x 2>/dev/null)
  [[ -n "${clients}" ]]
}

host_shows() {
  local screen
  screen=$(command tmux -S "${HOST}" capture-pane -p -t host)
  [[ "${screen}" == *"$1"* ]]
}

load_plugin() {
  local quoted
  quoted=$(printf '%s' "$1" | sed "s/'/'\\\\''/g")
  tmux run-shell "'${quoted}/bluetooth-revamped.tmux'"
}

key_binding() {
  local table
  table=$(tmux list-keys -T prefix)
  awk -v key="$1" '{ for (i = 1; i < NF; i++) { if ($i == "-T") { if ($(i + 2) == key) { print } break } } }' <<<"${table}"
}

placeholder_command() {
  sed -n -e 's/##/#/g' -e "s/.*#(\\(.* status $2\\)).*/\\1/p" <<<"$1"
}

@test "entrypoint - every placeholder in status-right becomes a status call" {
  # Arrange
  set_option @revamped_breakpoints off
  set_option status-right '#{bluetooth_icon} #{bluetooth} [#{bluetooth_count}] #{bluetooth_min} %H:%M '

  # Act
  load_plugin "${ROOT}"

  # Assert
  local value
  value="$(get_option status-right)"
  [[ "${value}" == "#('${ROOT}/bin/bluetooth-revamped' status icon) #('${ROOT}/bin/bluetooth-revamped' status device) [#('${ROOT}/bin/bluetooth-revamped' status count)] #('${ROOT}/bin/bluetooth-revamped' status min) %H:%M " ]]
}

@test "entrypoint - a placeholder the medium or compact tier drops is wrapped in the width conditional, and one every tier keeps is not" {
  # Arrange
  set_option status-right '#{bluetooth_count} #{bluetooth} #{bluetooth_min}'

  # Act
  load_plugin "${ROOT}"

  # Assert
  local value tool="#('${ROOT}/bin/bluetooth-revamped' status"
  value="$(get_option status-right)"
  [[ "${value}" == "${tool} count) #{?#{e|>=:#{client_width},200},${tool} device),#{?#{e|>=:#{client_width},120},,}} #{?#{e|>=:#{client_width},200},${tool} min),#{?#{e|>=:#{client_width},120},${tool} min medium),}}" ]]
}

@test "entrypoint - the medium and compact options and the shared breakpoints replace the defaults" {
  # Arrange
  set_option @bluetooth_revamped_medium all
  set_option @bluetooth_revamped_compact device
  set_option @revamped_breakpoints '80 100'
  set_option status-right '#{bluetooth}#{bluetooth_count}'

  # Act
  load_plugin "${ROOT}"

  # Assert
  local value tool="#('${ROOT}/bin/bluetooth-revamped' status"
  value="$(get_option status-right)"
  [[ "${value}" == "#{?#{e|>=:#{client_width},100},${tool} device),#{?#{e|>=:#{client_width},80},${tool} device medium),${tool} device compact)}}#{?#{e|>=:#{client_width},100},${tool} count),#{?#{e|>=:#{client_width},80},${tool} count),}}" ]]
}

host_walk() {
  while [[ "$#" -ge 2 ]]; do
    command tmux -S "${HOST}" resize-window -t host -x "$1"
    settled host_shows "$2" && printf '%s|' "$1"
    shift 2
  done
}

@test "entrypoint - a client draws the full, medium and compact forms as its width crosses the breakpoints" {
  # Arrange
  HOST="${TMUX_SOCKET}-host"
  mkdir -p "${BATS_TEST_TMPDIR:?}/stubs"
  cp -f "${ROOT}/test/bin/system_profiler" "${ROOT}/test/bin/blueutil" "${ROOT}/test/bin/uname" "${BATS_TEST_TMPDIR}/stubs/"
  printf 'Bluetooth:\n      Connected:\n          MX Master:\n              Address: AA:BB:CC:00:00:02\n              Battery Level: 50%%\n' >"${BATS_TEST_TMPDIR}/dump"
  tmux set-environment -g PATH "${BATS_TEST_TMPDIR}/stubs:${PATH}"
  tmux set-environment -g REVAMPED_TEST_UNAME_S Darwin
  tmux set-environment -g REVAMPED_TEST_BLUETOOTH_DUMP "${BATS_TEST_TMPDIR}/dump"
  PATH="${BATS_TEST_TMPDIR}/stubs:${PATH}" REVAMPED_TEST_UNAME_S=Darwin REVAMPED_TEST_BLUETOOTH_DUMP="${BATS_TEST_TMPDIR}/dump" TMUX="${TMUX_SOCKET},0,0" "${ROOT}/bin/bluetooth-revamped" refresh >/dev/null
  set_option @bluetooth_revamped_icon 'I'
  set_option status-right '[#{bluetooth_icon}][#{bluetooth_min}][#{bluetooth}]'
  load_plugin "${ROOT}"
  command tmux -S "${HOST}" -f /dev/null new-session -d -s host -x 250 -y 30 \
    "env -u TMUX TERM=xterm-256color tmux -S '${TMUX_SOCKET}' attach-session -t test"
  settled attached

  # Act
  run host_walk 250 '[I][MX Master 50%][MX Master 50%]' 150 '[I][50%][]' 90 '[I][][]'

  # Assert
  [[ "${output}" == "250|150|90|" ]]
}

@test "entrypoint - a client draws the device list whole, by first word, and as a count with the lowest battery" {
  # Arrange
  HOST="${TMUX_SOCKET}-host"
  mkdir -p "${BATS_TEST_TMPDIR:?}/stubs"
  cp -f "${ROOT}/test/bin/system_profiler" "${ROOT}/test/bin/blueutil" "${ROOT}/test/bin/uname" "${BATS_TEST_TMPDIR}/stubs/"
  printf 'Bluetooth:\n      Connected:\n          MX Master:\n              Address: AA:BB:CC:00:00:02\n              Battery Level: 50%%\n' >"${BATS_TEST_TMPDIR}/dump"
  tmux set-environment -g PATH "${BATS_TEST_TMPDIR}/stubs:${PATH}"
  tmux set-environment -g REVAMPED_TEST_UNAME_S Darwin
  tmux set-environment -g REVAMPED_TEST_BLUETOOTH_DUMP "${BATS_TEST_TMPDIR}/dump"
  PATH="${BATS_TEST_TMPDIR}/stubs:${PATH}" REVAMPED_TEST_UNAME_S=Darwin REVAMPED_TEST_BLUETOOTH_DUMP="${BATS_TEST_TMPDIR}/dump" TMUX="${TMUX_SOCKET},0,0" "${ROOT}/bin/bluetooth-revamped" refresh >/dev/null
  set_option @bluetooth_revamped_medium all
  set_option @bluetooth_revamped_compact all
  set_option status-right '[#{bluetooth}]'
  load_plugin "${ROOT}"
  command tmux -S "${HOST}" -f /dev/null new-session -d -s host -x 250 -y 30 \
    "env -u TMUX TERM=xterm-256color tmux -S '${TMUX_SOCKET}' attach-session -t test"
  settled attached

  # Act
  run host_walk 250 '[MX Master 50%]' 150 '[MX 50%]' 90 '[1 50%]'

  # Assert
  [[ "${output}" == "250|150|90|" ]]
}

@test "entrypoint - placeholders in status-left are replaced too" {
  # Arrange
  set_option status-left '#{bluetooth_count} #{bluetooth_count}|'

  # Act
  load_plugin "${ROOT}"

  # Assert
  local value
  value="$(get_option status-left)"
  [[ "${value}" == "#('${ROOT}/bin/bluetooth-revamped' status count) #('${ROOT}/bin/bluetooth-revamped' status count)|" ]]
}

@test "entrypoint - a status line without placeholders is left as it was" {
  # Arrange
  set_option status-right '#[fg=red]#H %H:%M'

  # Act
  load_plugin "${ROOT}"

  # Assert
  local value
  value="$(get_option status-right)"
  [[ "${value}" == '#[fg=red]#H %H:%M' ]]
}

@test "entrypoint - a checkout path with a space, a hash and a quote still runs" {
  # Arrange
  local copy="${BATS_TEST_TMPDIR:?}/it's #1 dir"
  mkdir -p "${copy}"
  cp -Rf "${ROOT}/bin" "${ROOT}/lib" "${ROOT}/bluetooth-revamped.tmux" "${copy}/"
  set_option status-right '#{bluetooth_count}'
  load_plugin "${copy}"
  local value command
  value="$(get_option status-right)"
  command="$(placeholder_command "${value}" count)"

  # Act
  TMUX="${TMUX_SOCKET},0,0" run sh -c "${command}"

  # Assert
  [[ "${status}" -eq 0 ]]
  [[ "${output}" =~ ^[0-9]+$ ]]
}

@test "entrypoint - git tracks the entry point and the tool as executable" {
  # Arrange
  local entry=bluetooth-revamped.tmux tool=bin/bluetooth-revamped

  # Act
  run git -C "${ROOT}" ls-files --stage -- "${entry}" "${tool}"

  # Assert
  [[ "${lines[0]}" == 100755\ * ]]
  [[ "${lines[1]}" == 100755\ * ]]
}

@test "entrypoint - prefix M-h opens the device popup" {
  # Arrange
  local key=M-h

  # Act
  load_plugin "${ROOT}"

  # Assert
  run key_binding "${key}"
  [[ "${output}" == *"display-popup -E"*"bin/bluetooth-revamped' popup"* ]]
}

@test "entrypoint - pressing prefix M-h shows the devices, from a checkout path with a space, a hash and a quote" {
  # Arrange
  local copy="${BATS_TEST_TMPDIR}/it's #1 dir" quoted
  HOST="${TMUX_SOCKET}-host"
  mkdir -p "${copy}" "${BATS_TEST_TMPDIR}/stubs"
  cp -Rf "${ROOT}/bin" "${ROOT}/lib" "${ROOT}/bluetooth-revamped.tmux" "${copy}/"
  cp -f "${ROOT}/test/bin/system_profiler" "${ROOT}/test/bin/blueutil" "${ROOT}/test/bin/uname" "${BATS_TEST_TMPDIR}/stubs/"
  printf 'Bluetooth:\n      Connected:\n          MX Master:\n              Address: AA:BB:CC:00:00:02\n              Battery Level: 50%%\n' >"${BATS_TEST_TMPDIR}/dump"
  quoted=$(printf '%s' "${copy}" | sed -e "s/'/'\\\\''/g" -e 's/#/##/g')
  tmux set-environment -g PATH "${BATS_TEST_TMPDIR}/stubs:${PATH}"
  tmux set-environment -g REVAMPED_TEST_UNAME_S Darwin
  tmux set-environment -g REVAMPED_TEST_BLUETOOTH_DUMP "${BATS_TEST_TMPDIR}/dump"
  tmux run-shell "'${quoted}/bluetooth-revamped.tmux'"
  command tmux -S "${HOST}" -f /dev/null new-session -d -s host -x 120 -y 30 \
    "env -u TMUX TERM=xterm-256color tmux -S '${TMUX_SOCKET}' attach-session -t test"
  settled attached

  # Act
  command tmux -S "${HOST}" send-keys -t host C-b M-h

  # Assert
  settled host_shows "MX Master"
}

@test "entrypoint - the popup key follows its tmux option" {
  # Arrange
  set_option @bluetooth_revamped_popup_key M-y

  # Act
  load_plugin "${ROOT}"

  # Assert
  run key_binding M-y
  [[ "${output}" == *"bluetooth-revamped' popup"* ]]
}

@test "entrypoint - none binds no key" {
  # Arrange
  set_option @bluetooth_revamped_popup_key none

  # Act
  load_plugin "${ROOT}"

  # Assert
  run key_binding M-h
  [[ "${output}" != *"bluetooth-revamped"* ]]
}

@test "entrypoint - a key the person bound stays theirs" {
  # Arrange
  tmux bind-key -T prefix M-h split-window

  # Act
  load_plugin "${ROOT}"

  # Assert
  run key_binding M-h
  [[ "${output}" == *"split-window"* ]]
  [[ "${output}" != *"bluetooth-revamped"* ]]
}

@test "entrypoint - loading twice keeps the popup on its key" {
  # Arrange
  load_plugin "${ROOT}"

  # Act
  load_plugin "${ROOT}"

  # Assert
  run key_binding M-h
  [[ "${output}" == *"bluetooth-revamped' popup"* ]]
}

@test "entrypoint - a status line of several lines keeps them and has its placeholder replaced" {
  # Arrange
  tmux set-option -g status-right $'a\n#{bluetooth} \\n\nb'

  # Act
  tmux run-shell "'${ROOT}/bluetooth-revamped.tmux' >'${BATS_TEST_TMPDIR}/apply.out' 2>&1; echo \$? >'${BATS_TEST_TMPDIR}/apply.code'"

  # Assert
  run cat "${BATS_TEST_TMPDIR}/apply.code" "${BATS_TEST_TMPDIR}/apply.out"
  [[ "${output}" == "0" ]]
  run tmux -u show-option -gqv status-right
  [[ "${output}" == $'a\n'*$' \\n\nb' ]]
  [[ "${output}" != *'#{bluetooth}'* ]]
}
