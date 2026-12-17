#!/bin/bash
set -eo pipefail
share=/opt/ros/jazzy/share
tb3=$share/nav2_minimal_tb3_sim
export GZ_SIM_RESOURCE_PATH="$tb3/models:$share${GZ_SIM_RESOURCE_PATH:+:$GZ_SIM_RESOURCE_PATH}"
# Keep SceneBroadcaster for the remote GUI. EGL renders the lidar on the server.
xacro -o /tmp/world.sdf headless:=False "$tb3/worlds/tb3_sandbox.sdf.xacro"
exec gz sim -s -r --headless-rendering /tmp/world.sdf
