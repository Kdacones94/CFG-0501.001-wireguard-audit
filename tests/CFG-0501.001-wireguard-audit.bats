#!/usr/bin/env bats

SCRIPT="${BATS_TEST_DIRNAME}/../bin/CFG-0501.001-wireguard-audit.sh"

setup() {
    TEST_TMP="$(mktemp -d)"
    SHIM_BIN="${TEST_TMP}/bin"
    mkdir -p "${SHIM_BIN}"
    export CALLS_LOG="${TEST_TMP}/calls.log"
    : > "${CALLS_LOG}"

    cat <<'SHIM' > "${SHIM_BIN}/logger"
#!/usr/bin/env bash
printf 'logger %s
' "$*" >> "${CALLS_LOG}"
exit 0
SHIM
    chmod +x "${SHIM_BIN}/logger"

    export LOG_FILE="${TEST_TMP}/logs/automation.log"
    export STATE_DIR="${TEST_TMP}/state"
}

teardown() {
    rm -rf "${TEST_TMP}"
}

@test "script exists, is executable, and passes bash syntax check" {
    [ -f "${SCRIPT}" ]
    [ -x "${SCRIPT}" ]
    run bash -n "${SCRIPT}"
    [ "${status}" -eq 0 ]
}

@test "--help prints usage and exits 0" {
    run "${SCRIPT}" --help
    [ "${status}" -eq 0 ]
    [[ "${output}" == *"Usage:"* ]]
}

@test "unknown option exits non-zero with error message" {
    run "${SCRIPT}" --unknown-flag
    [ "${status}" -ne 0 ]
    [[ "${output}" == *"Unknown option"* ]]
}

@test "non-root execution is rejected with exit code 1" {
    if [[ "${EUID}" -eq 0 ]]; then
        skip "test runner is already root"
    fi
    run "${SCRIPT}" --dry-run
    [ "${status}" -eq 1 ]
    [[ "${output}" == *"must run as root"* ]]
}

@test "--dry-run reports WireGuard interface up when wg and ip succeed" {
    cat <<'SHIM' > "${SHIM_BIN}/wg"
#!/usr/bin/env bash
exit 0
SHIM
    cat <<'SHIM' > "${SHIM_BIN}/ip"
#!/usr/bin/env bash
printf 'ip %s
' "$*" >> "${CALLS_LOG}"
exit 0
SHIM
    chmod +x "${SHIM_BIN}/wg" "${SHIM_BIN}/ip"

    run env PATH="${SHIM_BIN}:${PATH}" WG_IFACE="wg0" fakeroot "${SCRIPT}" --dry-run
    [ "${status}" -eq 0 ]
    [ ! -d "${STATE_DIR}" ]
    [ ! -f "${LOG_FILE}" ]
    [[ "${output}" == *"WireGuard interface wg0 is up."* ]]
    grep -q "ip link show dev wg0" "${CALLS_LOG}"
}

@test "logs warning when WireGuard interface is down" {
    cat <<'SHIM' > "${SHIM_BIN}/wg"
#!/usr/bin/env bash
exit 0
SHIM
    cat <<'SHIM' > "${SHIM_BIN}/ip"
#!/usr/bin/env bash
exit 1
SHIM
    chmod +x "${SHIM_BIN}/wg" "${SHIM_BIN}/ip"

    run env PATH="${SHIM_BIN}:${PATH}" WG_IFACE="wg0" fakeroot "${SCRIPT}" --dry-run
    [ "${status}" -eq 0 ]
    [[ "${output}" == *"WireGuard interface wg0 is down"* ]]
}
