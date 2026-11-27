#!/bin/bash
# ==============================================================================
# SIMULACIÓN NAVEGACIÓN FLUIDA (SIN CONGELAMIENTOS NI ERRORES DE RVIZ)
# ==============================================================================

source /opt/ros/humble/setup.bash
export TURTLEBOT3_MODEL=burger
export GAZEBO_MODEL_PATH=$GAZEBO_MODEL_PATH:/opt/ros/humble/share/turtlebot3_gazebo/models

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROYECTO_DIR="$SCRIPT_DIR/.."

# Cerrar cualquier proceso previo colgado
killall -q -9 gzserver gzclient rviz2 cartographer_node 2>/dev/null
sleep 1

MAP_PATH="$HOME/map.yaml"
if [ ! -f "$MAP_PATH" ]; then
    MAP_PATH="$PROYECTO_DIR/mapas/map.yaml"
fi

echo "=========================================================="
echo " 1. Abriendo Gazebo..."
echo "=========================================================="
gnome-terminal --title="GAZEBO" -- bash -c "source /opt/ros/humble/setup.bash; export TURTLEBOT3_MODEL=burger; ros2 launch turtlebot3_gazebo turtlebot3_world.launch.py"

echo "Esperando 7 segundos a que Gazebo cargue..."
sleep 7

echo "=========================================================="
echo " 2. Abriendo Navigation2 y RViz2 (versión optimizada y fluida)..."
echo "=========================================================="
gnome-terminal --title="NAVEGACION - RVIZ2" -- bash -c "source /opt/ros/humble/setup.bash; export TURTLEBOT3_MODEL=burger; ros2 launch $PROYECTO_DIR/launch/navegacion_fluida.launch.py map:=$MAP_PATH"

echo "Esperando 6 segundos a que RViz2 inicialice..."
sleep 6

echo "=========================================================="
echo " 3. Ajustando automáticamente la pose inicial del robot..."
echo "=========================================================="
python3 -c "
import rclpy, time
from rclpy.node import Node
from geometry_msgs.msg import PoseWithCovarianceStamped
rclpy.init()
n = Node('auto_pose')
p = n.create_publisher(PoseWithCovarianceStamped, '/initialpose', 10)
time.sleep(1.0)
m = PoseWithCovarianceStamped()
m.header.stamp = n.get_clock().now().to_msg()
m.header.frame_id = 'map'
m.pose.pose.position.x = -2.0
m.pose.pose.position.y = -0.5
m.pose.pose.orientation.w = 1.0
m.pose.covariance[0] = 0.25
m.pose.covariance[7] = 0.25
m.pose.covariance[35] = 0.068
p.publish(m)
print('Pose inicial configurada automáticamente.')
rclpy.shutdown()
"

echo ""
echo "=========================================================="
echo " ¡TODO LISTO Y FUNCIONANDO FLUIDO!"
echo ""
echo " Cómo navegar:"
echo "  A) CON FLECHAS EN RVIZ (PBI 3.2):"
echo "     - Haz clic arriba en 'Nav2 Goal' (flecha verde) y marca el destino en el mapa."
echo ""
echo "  B) POR CÓDIGO (PBI 3.3):"
echo "     - En otra terminal ejecuta: python3 src/predefined_navigation.py"
echo "     - O en el menú: ./ejecutar.sh -> Opción 2"
echo "     - ¡El robot irá a las coordenadas fijadas en el código sin tocar RViz!"
echo "=========================================================="
