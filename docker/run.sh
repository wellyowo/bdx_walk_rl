#!/bin/bash
set -e

# Allow X server connection
xhost +local:root

# Run the container
# --gpus all: Access to NVIDIA GPUs
# --network host: Needed for ROS 2 communication (DDS)
# -v /tmp/.X11-unix: For X11 display
# -v $PWD: Mount current directory to /workspace
# -e DISPLAY: Forward display
docker run --rm -it \
    --gpus all \
    --network host \
    -e DISPLAY=$DISPLAY \
    -e ACCEPT_EULA=Y \
    -v /tmp/.X11-unix:/tmp/.X11-unix \
    -v "$(pwd):/workspace" \
    --name isaac-sim-ros2 \
    isaac-sim-ros2-humble \
    bash
