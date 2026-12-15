#!/bin/bash
# Fail-over test: stop nginx on nginx1, expect nginx2 to answer on the VIP,
# then start nginx on nginx1 again and expect nginx1 to answer.
VIP=192.168.56.3
WAIT=${WAIT:-10}

who_answers() { curl -s -m 3 "http://$VIP/" | sed -n 's/.*<h1>\(.*\)<\/h1>.*/\1/p'; }

# always bring nginx1 back, even if the test fails or is interrupted
trap 'vagrant ssh nginx1 -c "sudo systemctl start nginx" >/dev/null 2>&1' EXIT

check() { # <description> <expected host>
  local got
  got=$(who_answers)
  if [ "$got" = "$2" ]; then
    echo "PASS: $1 -> $got"
  else
    echo "FAIL: $1 -> expected $2, got '${got:-no response}'"
    exit 1
  fi
}

check "normal operation" nginx1

echo "Stopping nginx on nginx1..."
vagrant ssh nginx1 -c 'sudo systemctl stop nginx' >/dev/null 2>&1
sleep "$WAIT"
check "nginx1 down, VIP moved to backup" nginx2

echo "Starting nginx on nginx1..."
vagrant ssh nginx1 -c 'sudo systemctl start nginx' >/dev/null 2>&1
sleep "$WAIT"
check "nginx1 recovered, VIP back on master" nginx1

echo "Fail-over test passed."
