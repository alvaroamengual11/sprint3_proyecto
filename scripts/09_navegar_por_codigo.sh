#!/bin/bash
# ==============================================================================
# PBI 3.3: NAVEGACIÓN PREDEFINIDA POR CÓDIGO (MUNDO F1L3)
# ==============================================================================

source /opt/ros/humble/setup.bash
export TURTLEBOT3_MODEL=waffle_pi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROYECTO_DIR="$SCRIPT_DIR/.."

echo "=========================================================="
echo "    PBI 3.3: NAVEGACIÓN POR CÓDIGO - LABORATORIO F1L3     "
echo "=========================================================="
echo "El robot parte del pasillo y navegará hasta el destino"
echo "indicado en el código de forma 100% autónoma."
echo ""
echo "Elige la meta dentro del laboratorio F1L3:"
echo " 1) Sala Central del laboratorio [Por defecto] (X = -1.0, Y = 8.0)"
echo " 2) Sala 1 (Primera estancia)                 (X = -1.0, Y = 6.5)"
echo " 3) Sala 3 (Fondo del laboratorio)            (X = -1.0, Y = 11.5)"
echo " 4) Puerta del laboratorio                    (X =  3.5, Y = 4.5)"
echo " 5) Introducir coordenadas personalizadas"
echo "=========================================================="
read -p "Opción [Por defecto 1]: " opc
opc=${opc:-1}

case $opc in
    1)
        python3 "$PROYECTO_DIR/src/predefined_navigation.py" -1.0 8.0
        ;;
    2)
        python3 "$PROYECTO_DIR/src/predefined_navigation.py" -1.0 6.5
        ;;
    3)
        python3 "$PROYECTO_DIR/src/predefined_navigation.py" -1.0 11.5
        ;;
    4)
        python3 "$PROYECTO_DIR/src/predefined_navigation.py" 3.5 4.5
        ;;
    5)
        read -p "Introduce coordenada X: " custom_x
        read -p "Introduce coordenada Y: " custom_y
        python3 "$PROYECTO_DIR/src/predefined_navigation.py" "$custom_x" "$custom_y"
        ;;
    *)
        python3 "$PROYECTO_DIR/src/predefined_navigation.py"
        ;;
esac
