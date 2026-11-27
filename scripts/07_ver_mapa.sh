#!/bin/bash
# ==============================================================================
# Abrir mapas guardados en el visor de imágenes
# ==============================================================================

if [ -f "$HOME/mapa_f1l3.pgm" ]; then
    MAP_PATH="$HOME/mapa_f1l3.pgm"
elif [ -f "/home/pablo/proyecto3/mapas/mapa_f1l3.pgm" ]; then
    MAP_PATH="/home/pablo/proyecto3/mapas/mapa_f1l3.pgm"
elif [ -f "$HOME/map.pgm" ]; then
    MAP_PATH="$HOME/map.pgm"
else
    MAP_PATH="/home/pablo/proyecto3/mapas/map.pgm"
fi

if [ -f "$MAP_PATH" ]; then
    echo "Abriendo imagen del mapa: $MAP_PATH..."
    if command -v eog &> /dev/null; then
        eog "$MAP_PATH" &
    elif command -v gpicview &> /dev/null; then
        gpicview "$MAP_PATH" &
    else
        xdg-open "$MAP_PATH" &
    fi
else
    echo "No se ha encontrado ningún archivo .pgm. Ejecuta primero el mapeo con SLAM."
fi
