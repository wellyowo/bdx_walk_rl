#!/bin/bash
set -e

# Build the Docker image
# Using -f to specify the Dockerfile explicitly, though it's in the current dir
# Assumes this script is run from the docker directory or that docker/Dockerfile exists relative to CWD
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
docker build -t isaac-sim-ros2-humble -f "$SCRIPT_DIR/Dockerfile" "$SCRIPT_DIR/.."
