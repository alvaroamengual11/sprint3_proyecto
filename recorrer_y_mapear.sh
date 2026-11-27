#!/bin/bash
# ==============================================================================
# RECORRER EL CIRCUITO CON WASD Y GUARDAR EL MAPA
# ==============================================================================

source /opt/ros/humble/setup.bash
export TURTLEBOT3_MODEL=burger

# Cerrar cualquier proceso previo
killall -q -9 gzserver gzclient rviz2 cartographer_node 2>/dev/null
sleep 1

echo "=========================================================="
echo " 1. Abriendo ventana de Gazebo..."
echo "=========================================================="
gnome-terminal --title="GAZEBO - TURTLEBOT3" -- bash -c "source /opt/ros/humble/setup.bash; export TURTLEBOT3_MODEL=burger; ros2 launch turtlebot3_gazebo turtlebot3_world.launch.py"

echo "Esperando 7 segundos a que cargue Gazebo..."
sleep 7

echo "=========================================================="
echo " 2. Abriendo ventana de SLAM Cartographer y RViz2..."
echo "=========================================================="
gnome-terminal --title="SLAM CARTOGRAPHER Y RVIZ" -- bash -c "source /opt/ros/humble/setup.bash; export TURTLEBOT3_MODEL=burger; ros2 launch turtlebot3_cartographer cartographer.launch.py use_sim_time:=True"

echo "Esperando 4 segundos a que abra RViz2..."
sleep 4

echo "=========================================================="
echo " 3. ¡TODO LISTO! Conduce el robot desde esta ventana:"
echo "    w : Avanzar"
echo "    x : Marcha atrás"
echo "    a : Girar izquierda"
echo "    d : Girar derecha"
echo "    s / espacio : Parar"
echo ""
echo " Conduce por el circuito hasta ver el mapa completo."
echo " Cuando termines, pulsa Ctrl + C aquí para guardar el mapa."
echo "=========================================================="

ros2 run turtlebot3_teleop teleop_keyboard

echo ""
echo "=========================================================="
echo " Guardando el mapa generado..."
echo "=========================================================="
ros2 run nav2_map_server map_saver_cli -f ~/map
mkdir -p /home/pablo/proyecto3/mapas
ros2 run nav2_map_server map_saver_cli -f /home/pablo/proyecto3/mapas/map

echo ""
echo "¡Mapa guardado con éxito en ~/map.pgm y ~/map.yaml!"
killall -q -9 gzserver gzclient rviz2 cartographer_node 2>/dev/null
echo "Listo."
