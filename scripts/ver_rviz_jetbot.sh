#!/bin/bash
# ==============================================================================
# VISUALIZAR SLAM DEL JETBOT REAL EN RVIZ (PASO 2)
# ==============================================================================

source /opt/ros/humble/setup.bash

# EL JETBOT UTILIZA EL DOMAIN ID 133 (terminación de su IP 172.16.190.133)
export ROS_DOMAIN_ID=133

# Arreglo para que RViz no parpadee ni dé avisos en Wayland
export QT_QPA_PLATFORM=wayland

echo "=========================================================="
echo " Abriendo RViz conectado al Jetbot (ROS_DOMAIN_ID=133)..."
echo " Fichero de configuración: slam.rviz"
echo "=========================================================="

RVIZ_CONFIG="$HOME/slam.rviz"
if [ ! -f "$RVIZ_CONFIG" ]; then
    RVIZ_CONFIG="/home/pablo/proyecto3/config/slam.rviz"
fi

ros2 run rviz2 rviz2 -d "$RVIZ_CONFIG"
