#!/bin/bash
# ==============================================================================
# SPRINT 3: NAVEGACIÓN EN EL MUNDO REAL F1L3 (RVIZ + CÓDIGO)
# ==============================================================================

source /opt/ros/humble/setup.bash
source /home/pablo/proyecto3/install/setup.bash

export TURTLEBOT3_MODEL=waffle_pi
export GAZEBO_MODEL_PATH=$GAZEBO_MODEL_PATH:/opt/ros/humble/share/turtlebot3_gazebo/models:$HOME/.gazebo/models

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROYECTO_DIR="$SCRIPT_DIR/.."

# Cerrar procesos previos
killall -q -9 gzserver gzclient rviz2 cartographer_node 2>/dev/null
pkill -9 -f "f1l3_world.launch.py" 2>/dev/null
pkill -9 -f "navegacion_fluida.launch.py" 2>/dev/null
pkill -9 -f "sprint3.launch.py" 2>/dev/null
sleep 1

MAP_PATH="$HOME/mapa_f1l3.yaml"
if [ ! -f "$MAP_PATH" ]; then
    MAP_PATH="$PROYECTO_DIR/mapas/mapa_f1l3.yaml"
fi

if [ ! -f "$MAP_PATH" ]; then
    echo "AVISO: Aun no existe el mapa $MAP_PATH."
    echo "Ejecuta primero ./mapear_f1l3.sh para recorrer y guardar el mapa del aula F1L3."
    exit 1
fi

echo "=========================================================="
echo " 1. Abriendo Gazebo con el mundo F1L3..."
echo "=========================================================="
gnome-terminal --title="1. GAZEBO - MUNDO F1L3" -- bash -c "
source /opt/ros/humble/setup.bash
source $PROYECTO_DIR/install/setup.bash
export TURTLEBOT3_MODEL=waffle_pi
export GAZEBO_MODEL_PATH=\$GAZEBO_MODEL_PATH:/opt/ros/humble/share/turtlebot3_gazebo/models:\$HOME/.gazebo/models
ros2 launch f1l3_gazebo f1l3_world.launch.py
"

echo "Esperando 7 segundos a que Gazebo cargue..."
sleep 7

echo "=========================================================="
echo " 2. Abriendo Nav2 y RViz para el mundo F1L3..."
echo "=========================================================="
gnome-terminal --title="2. NAVEGACION - RVIZ2 F1L3" -- bash -c "
source /opt/ros/humble/setup.bash
source $PROYECTO_DIR/install/setup.bash
export TURTLEBOT3_MODEL=waffle_pi
ros2 launch $PROYECTO_DIR/launch/navegacion_fluida.launch.py map:=$MAP_PATH
"

echo "Esperando 8 segundos a que Nav2 y RViz2 inicialicen..."
sleep 8

# Asegurar que el reloj y la física de Gazebo estén activos (con timeout de 2 segundos)
timeout 2s ros2 service call /unpause_physics std_srvs/srv/Empty "{}" > /dev/null 2>&1

echo "=========================================================="
echo " 3. Ajustando pose inicial del robot en el pasillo F1L3..."
echo "=========================================================="
python3 -c "
import rclpy, time
from rclpy.node import Node
from geometry_msgs.msg import PoseWithCovarianceStamped

rclpy.init()
n = Node('auto_pose_f1l3', parameter_overrides=[
    rclpy.parameter.Parameter('use_sim_time', rclpy.Parameter.Type.BOOL, True)
])
p = n.create_publisher(PoseWithCovarianceStamped, '/initialpose', 10)

m = PoseWithCovarianceStamped()
m.header.frame_id = 'map'
m.pose.pose.position.x = 0.0
m.pose.pose.position.y = 0.0
m.pose.pose.orientation.w = 1.0
m.pose.covariance[0] = 0.25
m.pose.covariance[7] = 0.25
m.pose.covariance[35] = 0.068

# Publicar repetidamente durante varios ciclos para asegurar recepción por AMCL
for _ in range(15):
    m.header.stamp = n.get_clock().now().to_msg()
    p.publish(m)
    rclpy.spin_once(n, timeout_sec=0.2)
    time.sleep(0.1)

print('Pose inicial configurada automáticamente en el pasillo F1L3 (X=0.0, Y=0.0).')
n.destroy_node()
rclpy.shutdown()
"

echo ""
echo "=========================================================="
echo " ¡NAVEGACIÓN DEL MUNDO F1L3 LISTA!"
echo "=========================================================="
echo " A) Para navegar con flechas en RViz (PBI 3.2):"
echo "    - Clic en 'Nav2 Goal' y marca el destino en el aula."
echo ""
echo " B) Para navegar por código simple (PBI 3.3):"
echo "    - En otra terminal: python3 src/predefined_navigation.py"
echo ""
echo " C) Para misión autónoma con ArUco (PBI 3.4):"
echo "    - En otra terminal: python3 src/autonomous_navigation.py"
echo "=========================================================="
