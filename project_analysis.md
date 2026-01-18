# BDX Walk RL Project Analysis

This report provides a detailed technical analysis of the `bdx_walk_rl` project, specifically focusing on the Reinforcement Learning setup for the BDX bipedal robot using Isaac Lab.

## 1. Robot Asset Configuration
The core robot asset is defined in `exts/bdx_walk/bdx_walk/tasks/locomotion/velocity/config/bdx/rough_env_cfg.py`.

*   **USD Path**: The robot model is loaded from `~/bdx_walk_rl/data/robot/go_bdx/go_bdx/go_bdx.usd`.
    *   *Note*: This file is tracked via Git LFS (approx. 11MB).
*   **Actuators**:
    *   Type: `ImplicitActuatorCfg`
    *   Control Mode: Joint Position (implicit)
    *   **Stiffness (Kp)**: 50.0 for hips, knees, and ankles.
    *   **Damping (Kd)**: 1.0 for hips, knees, and ankles.
*   **Initialization**:
    *   Root Position: `(0.0, 0.0, 0.0)`
    *   Joint Positions: All initialized to `0.0`.
*   **Physics**:
    *   Self-collision enabled.
    *   Solver iterations: 4 position, 0 velocity.

## 2. Environment Setup
The environment is built upon `LocomotionVelocityRoughEnvCfg` (in `velocity_env_cfg.py`) and customized in `BDXRoughEnvCfg` (in `rough_env_cfg.py`).

*   **Scene**:
    *   4096 parallel environments (for training).
    *   Spacing: 2.5 meters.
    *   Terrain: Rough terrain generator (curriculum enabled by default in rough config), or flat plane.
*   **Observations (`ObservationsCfg`)**:
    *   **Policy Inputs**:
        *   Base Linear Velocity (x, y, z) + Noise +/- 0.1
        *   Base Angular Velocity (x, y, z) + Noise +/- 0.2
        *   Projected Gravity (gravity vector in body frame)
        *   Velocity Commands (target x, y, yaw)
        *   Joint Positions (relative to default) + Noise +/- 0.01
        *   Joint Velocities + Noise +/- 1.5
        *   Last Action
        *   Height Scan (RayCaster sensor for terrain perception)
*   **Actions**:
    *   Target Joint Positions.
    *   Scale factor: **0.5** (Actions are multiplied by 0.5 before being added to nominal position).

## 3. Reward Structure (MDP)
The reward function is a weighted sum of various terms defined in `BDXRewards`.

### Key Reward Functions (Custom implementations in `rewards.py`)
1.  **`track_lin_vel_xy_exp`** (Weight: +1.0)
    *   Tracks commanded linear velocity in the robot's local frame.
    *   Uses a Gaussian (exponential) kernel with `std=0.5`.
    *   *Refactoring Note*: Uses `quat_apply_inverse` for frame rotation.
2.  **`track_ang_vel_z_exp`** (Weight: +1.0)
    *   Tracks commanded yaw rate.
3.  **`feet_air_time`** (Weight: +0.5)
    *   Encourages taking steps with a swing phase > 0.4 seconds.
    *   Only active if velocity command > 0.1.
4.  **`feet_slide`** (Weight: -0.25)
    *   Penalizes foot velocity when the foot is in contact with the ground.
5.  **`termination_penalty`** (Weight: -200.0)
    *   Large penalty for early termination (falling).

### Standard Penalties (Inherited/Tuned)
*   **`dof_pos_limits`** (Weight: -1.0): Specifically penalizes ankle limits.
*   **`joint_deviation_hip`** (Weight: -0.2): Keeps hip yaw/roll near default.
*   **`lin_vel_z_l2`**: Penalizes vertical body velocity (inherited).
*   **`action_rate_l2`**: Penalizes rapid changes in action (inherited).

## 4. Agent Configuration (PPO)
The agent uses the PPO (Proximal Policy Optimization) algorithm provided by `rsl_rl`.

### BDX Rough PPO (`BDXRoughPPORunnerCfg`)
*   **Network Architecture**:
    *   Actor (Policy): `[512, 256, 128]` with ELU activation.
    *   Critic (Value): `[512, 256, 128]` with ELU activation.
*   **Training Parameters**:
    *   Max Iterations: 1500
    *   Steps per Env: 24
    *   Learning Rate: 1.0e-3 (Adaptive schedule)
    *   Entropy Coefficient: 0.005 (Encourages exploration)
    *   Mini-batches: 4
    *   Epochs: 5

### BDX Flat PPO (`BDXFlatPPORunnerCfg`)
*   Uses a smaller network: `[128, 128, 128]`.
*   Shorter training: 300 iterations.

## 5. Directory Structure Summary
*   `exts/bdx_walk/bdx_walk/tasks/locomotion/velocity/`: Core environment logic.
    *   `metrics/`: Reward definitions.
    *   `config/bdx/`: Robot-specific configurations (`rough_env_cfg.py`, `flat_env_cfg.py`).
*   `scripts/rsl_rl/`: Entry points.
    *   `train.py`: Main training loop.
    *   `play.py`: Inference/Playback script.
