#!/bin/bash
# ==============================================================================
# DESCARGAR EL MAPA DESDE EL JETBOT REAL AL PC (PASO 4)
# ==============================================================================

JETBOT_IP="172.16.190.133"

echo "=========================================================="
echo " Descargando el mapa generado en el Jetbot al PC..."
echo "=========================================================="

mkdir -p "$HOME/proyecto3/mapas"

# Descargar ficheros map* desde el robot al HOME del PC
scp jetbot@$JETBOT_IP:~/map* "$HOME/"

if [ -f "$HOME/map.yaml" ]; then
    cp "$HOME"/map* "$HOME/proyecto3/mapas/" 2>/dev/null
    echo "Mapa del Jetbot descargado correctamente en $HOME/ y en ~/proyecto3/mapas/."
    
    # Abrir con visor de imágenes
    if command -v gpicview &> /dev/null; then
        gpicview "$HOME/map.pgm" &
    elif command -v eog &> /dev/null; then
        eog "$HOME/map.pgm" &
    else
        xdg-open "$HOME/map.pgm" &
    fi
else
    echo "No se encontro map.yaml en el robot. Comprueba si ejecutaste antes el comando de guardar en el robot:"
    echo "   ros2 run nav2_map_server map_saver_cli -f ~/map"
fi
