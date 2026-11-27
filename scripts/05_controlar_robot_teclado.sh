#!/bin/bash
# ==============================================================================
# Paso 3: Teleoperación por teclado para mover el robot y mapear
# ==============================================================================

source /opt/ros/humble/setup.bash
export TURTLEBOT3_MODEL=burger

echo "=========================================================="
echo " Control del TurtleBot3 con el teclado:"
echo "   w : Acelerar hacia adelante"
echo "   x : Frenar / Marcha atrás"
echo "   a : Girar a la izquierda"
echo "   d : Girar a la derecha"
echo "   s / espacio : Parada de emergencia"
echo "   Ctrl + C : Salir"
echo "=========================================================="

ros2 run turtlebot3_teleop teleop_keyboard
