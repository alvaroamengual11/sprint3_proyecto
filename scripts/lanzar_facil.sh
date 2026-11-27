#!/bin/bash
# ==============================================================================
# MODO FÁCIL: Lanza Gazebo y SLAM sin llenar la terminal de mensajes,
# y te deja el control del robot por teclado directamente aquí.
# ==============================================================================

source /opt/ros/humble/setup.bash
export TURTLEBOT3_MODEL=burger
export GAZEBO_MODEL_PATH=$GAZEBO_MODEL_PATH:/opt/ros/humble/share/turtlebot3_gazebo/models

# Limpiar cualquier proceso previo
killall -q -9 gzserver gzclient rviz2 cartographer_node 2>/dev/null
sleep 1

echo "=========================================================="
echo " 1. Iniciando Gazebo en segundo plano (sin spam en pantalla)..."
echo "=========================================================="
ros2 launch turtlebot3_gazebo turtlebot3_world.launch.py > /tmp/gazebo.log 2>&1 &
PID_GAZEBO=$!

echo "Esperando 7 segundos a que cargue el mundo virtual..."
sleep 7

echo "=========================================================="
echo " 2. Iniciando SLAM Cartographer y RViz2..."
echo "=========================================================="
ros2 launch turtlebot3_cartographer cartographer.launch.py use_sim_time:=True > /tmp/cartographer.log 2>&1 &
PID_SLAM=$!

echo "Esperando 4 segundos a que se abra RViz2..."
sleep 4

cleanup() {
    echo ""
    echo "Cerrando simulación y SLAM..."
    kill $PID_SLAM $PID_GAZEBO 2>/dev/null
    killall -q -9 gzserver gzclient rviz2 cartographer_node 2>/dev/null
    echo "Todo cerrado correctamente."
}
trap cleanup EXIT INT TERM

echo ""
echo "=========================================================="
echo " ¡TODO LISTO! Ya puedes conducir el robot desde aquí:"
echo "   w : Avanzar"
echo "   x : Marcha atrás"
echo "   a : Girar a la izquierda"
echo "   d : Girar a la derecha"
echo "   s / espacio : Parar"
echo "   Ctrl + C : Salir y cerrar todo"
echo "=========================================================="
echo ""

ros2 run turtlebot3_teleop teleop_keyboard
