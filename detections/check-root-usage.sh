#!/usr/bin/env bash
# Read the root filesystem once. Exit codes match the monitoring states below.
set -o pipefail

if ! used=$(LC_ALL=C df -P / | awk 'NR == 2 {print $5}') ||
   [[ ! $used =~ ^([0-9]+)%$ ]]; then
    echo 'UNKNOWN | Cannot read root usage'
    exit 3
fi

# Read the captured digits in base 10, even if the value has a leading zero.
percent=$((10#${BASH_REMATCH[1]}))
if (( percent >= 95 )); then
    echo "CRITICAL | / is $percent% used"
    exit 2
elif (( percent >= 85 )); then
    echo "WARNING | / is $percent% used"
    exit 1
else
    echo "OK | / is $percent% used"
    exit 0
fi
