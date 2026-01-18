FROM nvcr.io/nvidia/isaac-sim:4.5.0

# Set environment variables
ENV DEBIAN_FRONTEND=noninteractive
ENV LANG=en_US.UTF-8
ENV LOCALE=en_US.UTF-8

# Install dependencies for adding ROS 2 repository
RUN apt-get update && apt-get install -y \
    curl \
    gnupg2 \
    lsb-release \
    locales \
    && rm -rf /var/lib/apt/lists/*

# Install dependencies
RUN apt-get update && apt-get install -y \
    git \
    && rm -rf /var/lib/apt/lists/*

# Clone Isaac Lab
WORKDIR /root
RUN git clone https://github.com/isaac-sim/IsaacLab.git

# Install Isaac Lab
WORKDIR /root/IsaacLab
# optimization: skip some heavy deps if possible, but standard install is safest
# We use the python from the isaac sim container
# isaaclab.sh serves as a wrapper. inside container we can source it? 
# Usually ./isaaclab.sh --install works.
# But inside docker, we might need to set up the environment first.
# Using the python interpreter directly is often more robust in Dockerfiles.
# But Isaac Lab comes with `isaaclab.sh` which handles paths.
# Let's try to run the install script.
# Ensuring we use the python bound to Isaac Sim.
# The base image puts python in path? Usually yes.
RUN ./isaaclab.sh --install

# Install rsl_rl (if not covered by Isaac Lab) and tensorboard
RUN /isaac-sim/python.sh -m pip install rsl_rl tensorboard

# Set environment variable for Isaac Lab
# (Optional, might be helpful for scripts)
ENV ISAACLAB_PATH=/root/IsaacLab

# Install bdx_walk package
WORKDIR /workspace
COPY . /workspace
RUN /isaac-sim/python.sh -m pip install -e exts/bdx_walk/.

WORKDIR /workspace
# Entrypoint is default
ENTRYPOINT ["/bin/bash"]

