#!/bin/bash
# ==============================================================================
# Paso 4: Guardar el mapa generado por SLAM
# ==============================================================================

source /opt/ros/humble/setup.bash

echo "=========================================================="
echo " Guardando el mapa en ~/map y en proyecto3/mapas/..."
echo "=========================================================="

mkdir -p /home/pablo/proyecto3/mapas

# Guardar en la carpeta personal ~/map (como pide la práctica)
ros2 run nav2_map_server map_saver_cli -f ~/map

# Guardar también una copia dentro de la carpeta del proyecto
ros2 run nav2_map_server map_saver_cli -f /home/pablo/proyecto3/mapas/map

echo ""
echo "¡Mapa guardado con éxito!"
echo "Archivos generados:"
echo " - ~/map.pgm y ~/map.yaml"
echo " - ~/proyecto3/mapas/map.pgm y ~/proyecto3/mapas/map.yaml"
