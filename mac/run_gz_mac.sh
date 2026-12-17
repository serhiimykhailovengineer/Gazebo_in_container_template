#!/usr/bin/env bash
set -eo pipefail
cd "$(dirname "$0")/.."
settings=$(docker compose config --environment)
export GZ_PARTITION="$(printf '%s\n' "$settings" | sed -n 's/^GZ_PARTITION=//p')"
export GZ_PARTITION="${GZ_PARTITION:-sim}"
MAC_IP=$(printf '%s\n' "$settings" | sed -n 's/^MAC_IP=//p')
export MAC_IP="${MAC_IP:-$(ipconfig getifaddr en0 || true)}"
: "${MAC_IP:?Set MAC_IP in .env}"
docker compose up -d --build --wait
cid=$(docker compose ps -q gazebo)
export GZ_IP="$MAC_IP"
export GZ_RELAY="$(docker inspect -f '{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}' "$cid")"
echo "Gazebo GUI $GZ_IP -> server $GZ_RELAY (partition $GZ_PARTITION)"
assets="$PWD/.gz-assets"
mkdir -p "$assets"
docker compose cp gazebo:/opt/ros/jazzy/share/nav2_minimal_tb3_sim "$assets/"
export GZ_SIM_RESOURCE_PATH="$assets:$assets/nav2_minimal_tb3_sim/models${GZ_SIM_RESOURCE_PATH:+:$GZ_SIM_RESOURCE_PATH}"
for attempt in {1..8}; do
    if gz service -l | grep -q '/gazebo/worlds'; then
        exec gz sim -g
    fi
    sleep 1
done
echo "Gazebo discovery failed. Check routing to $GZ_RELAY, MAC_IP and the firewall." >&2
exit 1
