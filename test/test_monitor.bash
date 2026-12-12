#!/usr/bin/env bash
# SPDX-FileCopyrightText: 2026 Yoshinari Aita
# SPDX-License-Identifier: BSD-3-Clause

set -eo pipefail

workspace_dir="${1:-$HOME/countup_ws}"
log_file="$(mktemp)"

source /opt/ros/jazzy/setup.bash
cd "$workspace_dir"
colcon build --packages-select countup_monitor
source install/setup.bash

set +e
timeout 5s ros2 run countup_monitor monitor \
  --ros-args -p timeout_sec:=1.0 >"$log_file" 2>&1
run_status=$?
set -e

cat "$log_file"

if [ "$run_status" -ne 124 ]; then
  echo "Monitor did not run until the timeout."
  rm -f "$log_file"
  exit 1
fi

if ! grep -q "Count messages timed out" "$log_file"; then
  echo "Timeout warning was not found."
  rm -f "$log_file"
  exit 1
fi

rm -f "$log_file"
