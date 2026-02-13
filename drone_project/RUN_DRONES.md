# How to Run the Drones (See Them in Gazebo)

## Quick path (one-time install, then one script)

1. **Install Gazebo Classic and build deps** (asks for your password once):
   ```bash
   cd /home/selysecr/drone_project/PX4-Autopilot
   sudo bash install_gazebo_deps.sh
   ```
2. **Build everything and get run instructions**:
   ```bash
   rm -rf build/px4_sitl_default   # so CMake sees Gazebo
   bash do_everything.sh
   ```
3. **Run the simulation** (as printed at the end):
   ```bash
   ./Tools/simulation/gazebo-classic/sitl_multiple_run.sh -m iris -n 3
   ```

If you prefer the full PX4 environment (including NuttX toolchain), use `sudo bash Tools/setup/ubuntu.sh` instead of step 1, then run step 2 (no need to remove `build/px4_sitl_default` if you didn’t build yet).

---

You can run the multi-UAV simulation in two ways: **without ROS** (simplest, just Gazebo + PX4 SITL) or **with ROS and MAVROS** (for controlling drones from ROS).

---

## Option A: Easiest – No ROS (Just See the Drones)

Use the built-in script. You only need PX4 and Gazebo Classic.

### 1. Install dependencies (one-time)

From the PX4-Autopilot root:

```bash
cd /home/selysecr/drone_project/PX4-Autopilot
bash Tools/setup/ubuntu.sh
```

Restart your computer if the script asks you to.

### 2. Build PX4 SITL and Gazebo Classic (one-time)

```bash
cd /home/selysecr/drone_project/PX4-Autopilot
git submodule update --init --recursive
DONT_RUN=1 make px4_sitl_default gazebo-classic
```

This can take several minutes. When it finishes, you should have `build/px4_sitl_default/bin/px4` and the Gazebo plugin built.

### 3. Run the simulation (see the drones)

```bash
cd /home/selysecr/drone_project/PX4-Autopilot
./Tools/simulation/gazebo-classic/sitl_multiple_run.sh -m iris -n 3
```

- **Gazebo** will open with an empty world and **3 iris drones**.
- Default world is `empty`. Use `-w <world>` for another world (e.g. `-w warehouse`).
- Change number of drones with `-n` (e.g. `-n 5`).

To control the drones you can connect **QGroundControl** (UDP, automatic discovery) or use the MAVLink ports shown in the terminal.

---

## Option B: With ROS and MAVROS (3 Drones + ROS Topics)

Use the ROS launch file so you get **Gazebo + 3 drones + MAVROS** (topics under `/uav0`, `/uav1`, `/uav2`).

### Prerequisites

- **ROS 1** (Noetic on Ubuntu 20.04 or Melodic on 18.04) with `ros-noetic-desktop-full` or `ros-melodic-desktop-full`
- **MAVROS** (and optionally GeographicLib):

  ```bash
  sudo apt-get install ros-${ROS_DISTRO}-mavros ros-${ROS_DISTRO}-mavros-extras ros-${ROS_DISTRO}-mavros-msgs
  wget https://raw.githubusercontent.com/mavlink/mavros/master/mavros/scripts/install_geographiclib_datasets.sh
  sudo bash ./install_geographiclib_datasets.sh
  ```

- **PX4 built** as in Option A (step 2).

### 1. Build the Gazebo plugin (mavlink_sitl_gazebo) in a catkin workspace (one-time)

The `multi_uav_mavros_sitl.launch` needs the `mavlink_sitl_gazebo` package to be built so `$(find mavlink_sitl_gazebo)` works:

```bash
mkdir -p ~/catkin_ws/src
cd ~/catkin_ws/src
ln -s /home/selysecr/drone_project/PX4-Autopilot/Tools/simulation/gazebo-classic/sitl_gazebo-classic .
cd ~/catkin_ws
catkin build
source devel/setup.bash
```

### 2. Source ROS and Gazebo setup

```bash
cd /home/selysecr/drone_project/PX4-Autopilot
source /opt/ros/noetic/setup.bash   # or melodic
source ~/catkin_ws/devel/setup.bash
source Tools/simulation/gazebo-classic/setup_gazebo.bash $(pwd) $(pwd)/build/px4_sitl_default
export ROS_PACKAGE_PATH=$ROS_PACKAGE_PATH:$(pwd):$(pwd)/Tools/simulation/gazebo-classic/sitl_gazebo-classic
export PATH="$(pwd)/bin:$(pwd)/build/px4_sitl_default/bin:$PATH"
```

### 3. Launch (see 3 drones in Gazebo + MAVROS)

```bash
roslaunch px4 multi_uav_mavros_sitl.launch
```

- Gazebo opens with **3 iris drones** (namespaces `uav0`, `uav1`, `uav2`).
- MAVROS topics: e.g. `/uav0/mavros/...`, `/uav1/mavros/...`, `/uav2/mavros/...`.

To run without the Gazebo GUI:

```bash
roslaunch px4 multi_uav_mavros_sitl.launch gui:=false
```

---

## Troubleshooting

- **“px4: command not found” when using roslaunch**  
  Make sure you ran:
  `export PATH="$(pwd)/bin:$(pwd)/build/px4_sitl_default/bin:$PATH"`  
  from the PX4-Autopilot directory before `roslaunch`.

- **“Could not find package 'mavlink_sitl_gazebo'”**  
  Build the catkin workspace (Option B step 1) and `source ~/catkin_ws/devel/setup.bash`.

- **“Could not find package 'px4'”**  
  Ensure:
  `export ROS_PACKAGE_PATH=$ROS_PACKAGE_PATH:$(pwd):$(pwd)/Tools/simulation/gazebo-classic/sitl_gazebo-classic`  
  (from PX4-Autopilot root).

- **Gazebo opens but no drones**  
  Check that PX4 and gazebo-classic were built:  
  `DONT_RUN=1 make px4_sitl_default gazebo-classic`  
  and that no firewall is blocking local UDP/TCP ports used by SITL.

- **Build errors**  
  Run `git submodule update --init --recursive` and ensure all dependencies from `Tools/setup/ubuntu.sh` are installed.
