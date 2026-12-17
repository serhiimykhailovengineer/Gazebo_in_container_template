#!/usr/bin/env bash
# Load the ROS 2 environment and the user workspace (if it is built), then run
# the command. .bashrc also sources this file, so interactive shells get the
# same environment.

# shellcheck disable=SC1091
source /opt/ros/jazzy/setup.bash
if [[ -f /ws/install/setup.bash ]]; then
    # shellcheck disable=SC1091
    source /ws/install/setup.bash
fi

# When .bashrc sources this file, do not run a command.
if [[ "${BASH_SOURCE[0]}" != "$0" ]]; then
    return 0
fi

exec "$@"
