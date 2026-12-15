#!/usr/bin/env bash
# SPDX-FileCopyrightText: 2026 Yoshinari Aita
# SPDX-License-Identifier: BSD-3-Clause

set -eo pipefail

workspace_dir="${1:-$HOME/countup_ws}"
log_file="$(mktemp)"
topic_log="$(mktemp)"

source /opt/ros/jazzy/setup.bash
cd "$workspace_dir"
colcon build --packages-select countup_monitor
source install/setup.bash
timeout 6s ros2 topic echo /countup_timeout std_msgs/msg/Bool >"$topic_log" 2>&1 &
topic_pid=$!

(
  sleep 2
  timeout 2s ros2 topic pub -r 2 /countup std_msgs/msg/Int16 "{data: -5}"
) >/dev/null 2>&1 &
publisher_pid=$!

set +e
timeout 5s ros2 run countup_monitor monitor \
  --ros-args -p timeout_sec:=1.0 >"$log_file" 2>&1
run_status=$?
set -e

cat "$log_file"

if [ "$run_status" -ne 124 ]; then
  echo "Monitor did not run until the timeout."
  rm -f "$log_file" "$topic_log"
  exit 1
fi

set +e
wait "$topic_pid"
topic_status=$?
set -e

if [ "$topic_status" -ne 124 ]; then
  echo "Topic echo did not run until the timeout."
  rm -f "$log_file" "$topic_log"
  exit 1
fi

if ! grep -q "data: true" "$topic_log"; then
  echo "Timeout state was not published on /countup_timeout."
  rm -f "$log_file" "$topic_log"
  exit 1
fi

if ! grep -q "data: false" "$topic_log"; then
  echo "Recovery state was not published on /countup_timeout."
  rm -f "$log_file" "$topic_log"
  exit 1
fi

if ! grep -q "Count messages timed out" "$log_file"; then
  echo "Timeout warning was not found."
  rm -f "$log_file" "$topic_log"
  exit 1
fi

rm -f "$log_file" "$topic_log"
