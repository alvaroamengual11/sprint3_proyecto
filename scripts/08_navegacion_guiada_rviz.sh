#!/bin/bash
# ==============================================================================
# NAVEGACIÓN GUIADA DESDE RVIZ2 (NAV2)
# ==============================================================================

source /opt/ros/humble/setup.bash
export TURTLEBOT3_MODEL=burger

# Arreglo para que RViz2 no parpadee en Wayland / Ubuntu
export QT_QPA_PLATFORM=wayland
export vblank_mode=0

MAP_FILE="$HOME/map.yaml"
if [ ! -f "$MAP_FILE" ]; then
    MAP_FILE="/home/pablo/proyecto3/mapas/map.yaml"
fi

echo "=========================================================="
echo " Iniciando Navigation 2 con el mapa cargado..."
echo " Mapa: $MAP_FILE"
echo "=========================================================="

ros2 launch turtlebot3_navigation2 navigation2.launch.py use_sim_time:=True map:="$MAP_FILE"
