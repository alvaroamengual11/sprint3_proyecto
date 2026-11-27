#!/bin/bash
# ==============================================================================
# Paso 1: Lanzar la simulación de Gazebo con TurtleBot3 World
# ==============================================================================

source /opt/ros/humble/setup.bash
export TURTLEBOT3_MODEL=burger
export GAZEBO_MODEL_PATH=$GAZEBO_MODEL_PATH:/opt/ros/humble/share/turtlebot3_gazebo/models

echo "=========================================================="
echo " Lanzando Gazebo con TurtleBot3 (Modelo: burger)..."
echo "=========================================================="

ros2 launch turtlebot3_gazebo turtlebot3_world.launch.py
