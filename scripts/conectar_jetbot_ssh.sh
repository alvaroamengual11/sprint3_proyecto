#!/bin/bash
# ==============================================================================
# CONECTAR POR SSH AL ROBOT REAL JETBOT
# ==============================================================================

JETBOT_IP="172.16.190.133"

echo "=========================================================="
echo " Conectando por SSH al Jetbot ($JETBOT_IP)..."
echo " (Usuario: jetbot)"
echo "=========================================================="

ssh -o StrictHostKeyChecking=no jetbot@$JETBOT_IP
