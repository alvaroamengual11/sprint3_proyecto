#!/bin/bash
# ==============================================================================
# SPRINT 3 - PBI 3.4: NAVEGACIÓN AUTÓNOMA CON DETECCIÓN DE ARUCOS (MUNDO F1L3)
# ==============================================================================

source /opt/ros/humble/setup.bash
source /home/pablo/proyecto3/install/setup.bash

export TURTLEBOT3_MODEL=waffle_pi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROYECTO_DIR="$SCRIPT_DIR/.."

python3 "$PROYECTO_DIR/src/autonomous_navigation.py"
