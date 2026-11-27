#!/bin/bash
# ==============================================================================
# SCRIPT PRINCIPAL - PROYECTO RII 3 (SPRINT 3 - GRUPO 12)
# ==============================================================================
# Menú interactivo para ejecutar las actividades del Sprint 3.
# ==============================================================================

cd "$(dirname "${BASH_SOURCE[0]}")"

# Cargamos el entorno global de ROS 2 Humble y el workspace
source /opt/ros/humble/setup.bash
source install/setup.bash 2>/dev/null

echo "=================================================="
echo "    PROYECTO RII 3 - SPRINT 3 (GRUPO 12)          "
echo "=================================================="
echo " 1) Abrir Simulación (Gazebo + RViz en F1L3)"
echo " 2) Navegación por código simple (PBI 3.3)"
echo " 3) Misión autónoma con ArUco (PBI 3.4)"
echo " 4) Mapear circuito con SLAM (PBI 3.2)"
echo " 5) Cámara Cenital ArUco Eurobot (PBI 3.1)"
echo " 0) Salir"
echo "=================================================="
read -p "Elige una opción: " opcion

case $opcion in
    1)
        ./scripts/lanzar_navegacion_f1l3.sh
        ;;
    2)
        python3 src/predefined_navigation.py
        ;;
    3)
        python3 src/autonomous_navigation.py
        ;;
    4)
        ./mapear_f1l3.sh
        ;;
    5)
        echo "Lanzando cámara cenital en /arucos_cenital..."
        echo "Para ver los datos en otra terminal: ros2 topic echo /arucos_cenital"
        python3 src/g12_prii3_nav_turtlebot/g12_prii3_nav_turtlebot/camara_cenital.py
        ;;
    0)
        echo "Saliendo..."
        exit 0
        ;;
    *)
        echo "Opción incorrecta."
        ;;
esac
