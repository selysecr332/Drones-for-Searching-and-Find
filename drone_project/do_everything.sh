#!/usr/bin/env bash
# Do everything needed to build and run the multi-UAV simulation (no sudo here).
# You must run once: sudo bash install_gazebo_deps.sh
#
# If you use a Python venv, run "deactivate" first; building inside a venv
# can make Clang miss C++ headers and fail with 'cstdlib' file not found.

set -e
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
# If script lives in drone_project and PX4-Autopilot is a subdir, use it
if [ -d "$SCRIPT_DIR/PX4-Autopilot" ]; then
  PX4_ROOT="$SCRIPT_DIR/PX4-Autopilot"
else
  PX4_ROOT="$SCRIPT_DIR"
fi
cd "$PX4_ROOT"

# Use GCC to avoid Clang "cstdlib not found" when env (e.g. venv) affects includes
export CC=gcc
export CXX=g++

echo "=== 1. Git submodules ==="
git submodule update --init --recursive

echo "=== 2. Build PX4 SITL ==="
DONT_RUN=1 make px4_sitl_default

echo "=== 3. Build Gazebo Classic plugin ==="
if ! (cd build/px4_sitl_default && ninja sitl_gazebo-classic); then
  echo ""
  echo "Gazebo Classic target not available (Gazebo dev packages missing)."
  echo "Run this once (will ask for your password):"
  echo "  sudo bash $SCRIPT_DIR/install_gazebo_deps.sh"
  echo ""
  echo "Then reconfigure and re-run (CMake must see Gazebo):"
  echo "  rm -rf $PX4_ROOT/build/px4_sitl_default"
  echo "  bash $SCRIPT_DIR/do_everything.sh"
  echo ""
  echo "Or run full PX4 setup: sudo bash $PX4_ROOT/Tools/setup/ubuntu.sh"
  exit 1
fi

echo ""
echo "=== Build finished. To see the drones ==="
echo ""
echo "  cd $PX4_ROOT"
echo "  ./Tools/simulation/gazebo-classic/sitl_multiple_run.sh -m iris -n 3"
echo ""
echo "Gazebo will open with 3 iris drones. To use ROS/MAVROS, see RUN_DRONES.md"
echo ""
