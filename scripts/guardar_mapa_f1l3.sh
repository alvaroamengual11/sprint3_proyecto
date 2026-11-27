#!/bin/bash
# ==============================================================================
# GUARDAR MAPA F1L3 (CON PARÁMETROS ROBUSTOS DE QOS Y SIM TIME)
# ==============================================================================

source /opt/ros/humble/setup.bash

echo "=========================================================="
echo " Guardando mapa F1L3 desde el topic /map..."
echo "=========================================================="

mkdir -p "$HOME/proyecto3/mapas"

# Comando oficial con soporte de QoS Transient Local y reloj de Gazebo
ros2 run nav2_map_server map_saver_cli -f "$HOME/mapa_f1l3" \
    --ros-args \
    -p map_subscribe_transient_local:=true \
    -p use_sim_time:=true

if [ -f "$HOME/mapa_f1l3.yaml" ]; then
    cp "$HOME/mapa_f1l3.yaml" "$HOME/proyecto3/mapas/mapa_f1l3.yaml" 2>/dev/null
    cp "$HOME/mapa_f1l3.pgm" "$HOME/proyecto3/mapas/mapa_f1l3.pgm" 2>/dev/null
    echo ""
    echo "MAPA GUARDADO CON EXITO"
    echo "  - $HOME/mapa_f1l3.yaml"
    echo "  - $HOME/mapa_f1l3.pgm"
    echo "  - $HOME/proyecto3/mapas/mapa_f1l3.yaml"
    echo "=========================================================="
else
    echo "Error al guardar el mapa. Comprueba que Cartographer siga abierto en su terminal."
fi
