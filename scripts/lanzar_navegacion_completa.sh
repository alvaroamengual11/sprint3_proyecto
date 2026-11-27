#!/bin/bash
# ==============================================================================
# Script todo-en-uno: Gazebo + Navegación Guiada desde RViz2 (Nav2)
# ==============================================================================

source /opt/ros/humble/setup.bash
export TURTLEBOT3_MODEL=burger
export GAZEBO_MODEL_PATH=$GAZEBO_MODEL_PATH:/opt/ros/humble/share/turtlebot3_gazebo/models

# Corrección de parpadeo en Wayland / AMD
export QT_QPA_PLATFORM=wayland
export vblank_mode=0

# Cerrar simulaciones previas que hayan quedado colgadas
killall -q -9 gzserver gzclient rviz2 2>/dev/null
sleep 1

MAP_FILE="$HOME/map.yaml"
if [ ! -f "$MAP_FILE" ]; then
    MAP_FILE="/home/pablo/proyecto3/mapas/map.yaml"
fi

echo "=========================================================="
echo " 1. Arrancando Gazebo (TurtleBot3 World)..."
echo "=========================================================="
ros2 launch turtlebot3_gazebo turtlebot3_world.launch.py > /tmp/gazebo_nav.log 2>&1 &
GAZEBO_PID=$!

echo "Esperando 7 segundos a que Gazebo cargue..."
sleep 7

echo "=========================================================="
echo " 2. Arrancando Navigation2 y RViz2 (con mapa cargado)..."
echo "=========================================================="
ros2 launch turtlebot3_navigation2 navigation2.launch.py use_sim_time:=True map:="$MAP_FILE" &
NAV_PID=$!

cleanup() {
    echo ""
    echo "Cerrando simulación y navegación..."
    kill $NAV_PID $GAZEBO_PID 2>/dev/null
    killall -q -9 gzserver gzclient rviz2 2>/dev/null
    echo "Listo."
}
trap cleanup EXIT INT TERM

wait $NAV_PID
