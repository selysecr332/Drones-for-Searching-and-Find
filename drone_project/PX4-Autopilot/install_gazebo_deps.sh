#!/usr/bin/env bash
# Install Gazebo Classic dev packages so PX4 can build sitl_gazebo-classic.
# Run with: sudo bash install_gazebo_deps.sh

set -e
RELEASE=$(lsb_release -rs 2>/dev/null || true)
echo "Detected Ubuntu release: ${RELEASE}"

case "$RELEASE" in
  22.04|24.04)
    echo "Installing Gazebo Classic for Ubuntu $RELEASE..."
    apt-get update -qq
    # Remove Harmonic if present (PX4 Gazebo Classic needs Gazebo 11)
    apt-get remove -y -qq gz-harmonic 2>/dev/null || true
    apt-get install -y -qq aptitude 2>/dev/null || apt-get install -y -qq apt
    # Add OSRF repo for Gazebo Classic
    wget -q https://packages.osrfoundation.org/gazebo.gpg -O /usr/share/keyrings/pkgs-osrf-archive-keyring.gpg
    echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/pkgs-osrf-archive-keyring.gpg] http://packages.osrfoundation.org/gazebo/ubuntu-stable $(lsb_release -cs) main" > /etc/apt/sources.list.d/gazebo-stable.list
    apt-get update -qq
    # Use aptitude if available to resolve deps; else apt
    if command -v aptitude >/dev/null 2>&1; then
      aptitude install -y gazebo libgazebo11 libgazebo-dev || apt-get install -y -qq gazebo11 libgazebo11-dev
    else
      apt-get install -y -qq gazebo11 libgazebo11-dev 2>/dev/null || apt-get install -y -qq gazebo libgazebo-dev
    fi
    ;;
  20.04)
    echo "Adding Gazebo repo for Ubuntu 20.04..."
    echo "deb http://packages.osrfoundation.org/gazebo/ubuntu-stable $(lsb_release -cs) main" > /etc/apt/sources.list.d/gazebo-stable.list
    wget -q http://packages.osrfoundation.org/gazebo.key -O - | apt-key add -
    apt-get update -qq
    apt-get install -y -qq gazebo11 libgazebo11-dev
    ;;
  18.04)
    echo "Adding Gazebo repo for Ubuntu 18.04..."
    echo "deb http://packages.osrfoundation.org/gazebo/ubuntu-stable $(lsb_release -cs) main" > /etc/apt/sources.list.d/gazebo-stable.list
    wget -q http://packages.osrfoundation.org/gazebo.key -O - | apt-key add -
    apt-get update -qq
    apt-get install -y -qq gazebo9 libgazebo9-dev
    ;;
  *)
    echo "Unknown release. Run full PX4 setup: sudo bash Tools/setup/ubuntu.sh"
    exit 1
    ;;
esac

apt-get install -y -qq \
  gstreamer1.0-plugins-base gstreamer1.0-plugins-good gstreamer1.0-plugins-bad gstreamer1.0-plugins-ugly \
  libgstreamer-plugins-base1.0-dev libeigen3-dev libopencv-dev protobuf-compiler libxml2-utils pkg-config

echo "Done. Reconfigure and build (from PX4-Autopilot root):"
echo "  rm -rf build/px4_sitl_default"
echo "  bash do_everything.sh"
