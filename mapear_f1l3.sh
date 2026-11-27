#!/bin/bash
# ==============================================================================
# SPRINT 3: MAPEO DEL MUNDO F1L3 EN GAZEBO (ROBUSTO Y SIN CAÍDAS DE CARTOGRAPHER)
# ==============================================================================

source /opt/ros/humble/setup.bash
source /home/pablo/proyecto3/install/setup.bash

export TURTLEBOT3_MODEL=waffle_pi
export GAZEBO_MODEL_PATH=$GAZEBO_MODEL_PATH:/opt/ros/humble/share/turtlebot3_gazebo/models:$HOME/.gazebo/models

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROYECTO_DIR="$SCRIPT_DIR"

echo "=========================================================="
echo "      SPRINT 3 - MAPEO COMPLETO DEL MUNDO F1L3            "
echo "=========================================================="
echo "Robot: TurtleBot3 Waffle Pi"
echo "Mundo: f1l3_gazebo (Pasillo y laboratorio F1L3)"
echo "=========================================================="

# 1. Limpiar a fondo cualquier proceso anterior colgado
echo "1. Cerrando procesos anteriores colgados..."
killall -q -9 gzserver gzclient rviz2 cartographer_node cartographer_occupancy_grid_node 2>/dev/null
sleep 2

# Asegurar modelos ArUco
if [ ! -d "$HOME/.gazebo/models/aruco_5" ]; then
    echo "Instalando modelos ArUco en ~/.gazebo/models..."
    mkdir -p "$HOME/.gazebo/models"
    unzip -q -o "$PROYECTO_DIR/src/f1l3_gazebo/arucos_gazebo.zip" -d "$HOME/.gazebo/models/"
fi

# 2. Lanzar Gazebo
echo "2. Abriendo Gazebo con el mundo F1L3..."
gnome-terminal --title="1. GAZEBO - MUNDO F1L3" -- bash -c "
source /opt/ros/humble/setup.bash
source $PROYECTO_DIR/install/setup.bash
export TURTLEBOT3_MODEL=waffle_pi
export GAZEBO_MODEL_PATH=\$GAZEBO_MODEL_PATH:/opt/ros/humble/share/turtlebot3_gazebo/models:\$HOME/.gazebo/models
ros2 launch f1l3_gazebo f1l3_world.launch.py
"

echo "Esperando 8 segundos a que cargue el entorno 3D..."
sleep 8

# 3. Lanzar Cartographer con configuración inmune a fallos de IMU (base_footprint)
echo "3. Abriendo SLAM Cartographer y RViz (Configuración ultra-estable)..."
gnome-terminal --title="2. CARTOGRAPHER SLAM - F1L3" -- bash -c "
source /opt/ros/humble/setup.bash
export TURTLEBOT3_MODEL=waffle_pi
ros2 launch turtlebot3_cartographer cartographer.launch.py \
    use_sim_time:=True \
    cartographer_config_dir:=$PROYECTO_DIR/config \
    configuration_basename:=cartographer_f1l3.lua
"

echo "Esperando 6 segundos a que RViz inicialice..."
sleep 6

# Despausar la física de Gazebo por si acaso
ros2 service call /unpause_physics std_srvs/srv/Empty "{}" > /dev/null 2>&1

echo "=========================================================="
echo " ¡TODO LISTO PARA CONDUCIR Y MAPEAR!"
echo "=========================================================="
echo " RUTA RECOMENDADA:"
echo "   1) Avanza y retrocede por el PASILLO para dibujarlo bien."
echo "   2) Ve hacia la puerta con los códigos ArUco."
echo "   3) Entra al laboratorio y recorre los pasillos interiores."
echo "   4) Cuando veas en RViz el mapa completo y limpio,"
echo "      pulsa Ctrl+C aquí en esta ventana para guardarlo."
echo "=========================================================="
echo ""

# 4. Lanzar teleoperación rápida en esta terminal
python3 "$PROYECTO_DIR/scripts/teleop_rapido.py"

echo ""
echo "=========================================================="
echo " Guardando el mapa del mundo F1L3..."
echo "=========================================================="
mkdir -p "$HOME/proyecto3/mapas"

# Guardar con nav2_map_server map_saver_cli con QoS Transient Local y reloj de Gazebo
ros2 run nav2_map_server map_saver_cli -f "$HOME/mapa_f1l3" \
    --ros-args \
    -p map_subscribe_transient_local:=true \
    -p use_sim_time:=true

# Comprobar si se ha guardado bien
if [ -f "$HOME/mapa_f1l3.pgm" ]; then
    cp "$HOME/mapa_f1l3.yaml" "$HOME/proyecto3/mapas/mapa_f1l3.yaml" 2>/dev/null
    cp "$HOME/mapa_f1l3.pgm" "$HOME/proyecto3/mapas/mapa_f1l3.pgm" 2>/dev/null

    # Generar previsualización PNG para verla al instante
    python3 -c "
from PIL import Image
try:
    im = Image.open('$HOME/mapa_f1l3.pgm')
    im.save('$HOME/proyecto3/mapas/mapa_f1l3_preview.png')
    im.save('$HOME/.gemini/antigravity/brain/53606d7c-c154-4b82-951d-c68c8eefbb43/mapa_f1l3.png')
    print('Previsualización del mapa actualizada.')
except Exception as e:
    pass
"
    echo "Mapa guardado correctamente en: $HOME/mapa_f1l3.yaml"
else
    echo "Error al guardar el mapa. Comprueba si Cartographer estaba activo."
fi
echo "=========================================================="
