#!/bin/bash
# ==============================================================================
# Paso 2: Lanzar el nodo SLAM (Cartographer) y RViz2
# ==============================================================================

source /opt/ros/humble/setup.bash
export TURTLEBOT3_MODEL=burger

echo "=========================================================="
echo " Lanzando SLAM Cartographer (use_sim_time:=True)..."
echo "=========================================================="

ros2 launch turtlebot3_cartographer cartographer.launch.py use_sim_time:=True
