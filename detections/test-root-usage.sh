#!/usr/bin/env bash
# Simulate df in a subshell so each test runs without changing disk usage.
cd -- "$(dirname -- "${BASH_SOURCE[0]}")" || exit 1

check_sample() {
    local sample=$1 expected=$2 code=$3 df_status=${4:-0}
    local actual status
    actual=$(
        df() {
            [[ $* == '-P /' ]] || return 1
            printf '%s\n' 'Filesystem 1024-blocks Used Available Capacity Mounted on'
            printf 'sample 100 0 0 %s /\n' "$sample"
            return "$df_status"
        }
        source ./check-root-usage.sh
    )
    status=$?
    if [[ $status != "$code" || $actual != "$expected" ]]; then
        printf 'FAIL input=%s df_exit=%s expected=%s (%s) got=%s (%s)\n' \
            "$sample" "$df_status" "$expected" "$code" "$actual" "$status" >&2
        exit 1
    fi
    printf 'PASS input=%s df_exit=%s result=%s (%s)\n' "$sample" "$df_status" "$actual" "$status"
}

check_sample '0%'   'OK | / is 0% used' 0
check_sample '84%'  'OK | / is 84% used' 0
check_sample '85%'  'WARNING | / is 85% used' 1
check_sample '94%'  'WARNING | / is 94% used' 1
check_sample '95%'  'CRITICAL | / is 95% used' 2
check_sample '100%' 'CRITICAL | / is 100% used' 2
check_sample '-'    'UNKNOWN | Cannot read root usage' 3
check_sample '10%'  'UNKNOWN | Cannot read root usage' 3 1
