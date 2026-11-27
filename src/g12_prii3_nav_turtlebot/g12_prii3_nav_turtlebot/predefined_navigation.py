#!/usr/bin/env python3
"""
=============================================================================
PROYECTO RII 3 - SPRINT 3
PBI 3.3: Navegación predefinida por código (predefined_navigation)
=============================================================================
Este script envía al TurtleBot3 unas coordenadas fijadas en el código
para que el robot planifique la ruta y navegue de forma autónoma hasta
el interior del aula F1L3.
=============================================================================
"""

# Importamos librerías necesarias
import sys         # Para leer argumentos opcionales pasados por línea de comandos
import subprocess  # Para despausar la simulación de Gazebo
import rclpy       # Librería principal de ROS 2 para Python
from geometry_msgs.msg import PoseStamped                                    # Mensaje de posición objetivo
from nav2_simple_commander.robot_navigator import BasicNavigator, TaskResult # Navegador de Nav2


def crear_pose(navigator, x, y, yaw=0.0):
    """
    Crea un mensaje PoseStamped con el marco de referencia 'map'
    y las coordenadas (x, y) donde queremos que vaya el robot.
    """
    pose = PoseStamped()
    pose.header.frame_id = 'map'                          # Marco de coordenadas del mapa global
    pose.header.stamp = navigator.get_clock().now().to_msg() # Marca de tiempo actual de ROS
    pose.pose.position.x = float(x)                       # Coordenada X en metros
    pose.pose.position.y = float(y)                       # Coordenada Y en metros
    pose.pose.orientation.w = 1.0                         # Orientación inicial básica (hacia adelante)
    return pose


def main():
    # 0. Aseguramos que la física de Gazebo esté activa
    subprocess.run(
        ["ros2", "service", "call", "/unpause_physics", "std_srvs/srv/Empty", "{}"],
        stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL
    )

    # 1. Inicializamos la comunicación de ROS 2
    rclpy.init()
    
    # Creamos el objeto navegador para enviar órdenes a Nav2
    navigator = BasicNavigator()

    # Coordenadas de destino predefinidas en el código (Sala central del aula F1L3)
    meta_x = -1.0
    meta_y = 8.5

    # Si el usuario pasa coordenadas por terminal al ejecutar (ej: python3 predefined_navigation.py 2.0 3.0)
    if len(sys.argv) >= 3:
        try:
            meta_x = float(sys.argv[1])
            meta_y = float(sys.argv[2])
        except ValueError:
            pass

    print("==================================================")
    print(" NAVEGACIÓN PREDEFINIDA POR CÓDIGO (PBI 3.3)")
    print("==================================================")
    print(f"Meta objetivo: X = {meta_x:.2f}, Y = {meta_y:.2f}")

    # 2. Configurar la posición de inicio en el pasillo (0.0, 0.0)
    print("Esperando a Nav2...")
    init_pose = crear_pose(navigator, 0.0, 0.0)
    navigator.setInitialPose(init_pose)
    
    # Esperamos a que los nodos de navegación estén completamente listos
    navigator.waitUntilNav2Active()
    print("Nav2 listo.")

    # 3. Enviar la meta de navegación al robot
    print(f"\nNavegando hacia ({meta_x:.2f}, {meta_y:.2f})...")
    meta_pose = crear_pose(navigator, meta_x, meta_y)
    navigator.goToPose(meta_pose)

    # 4. Monitorizar el avance mientras el robot navega
    while not navigator.isTaskComplete():
        feedback = navigator.getFeedback()
        if feedback:
            # Imprime la distancia que falta para llegar a la meta
            print(f"Distancia restante: {feedback.distance_remaining:.2f} m", end='\r')
        rclpy.spin_once(navigator, timeout_sec=0.2)

    # 5. Comprobar si ha llegado con éxito
    if navigator.getResult() == TaskResult.SUCCEEDED:
        print("\n¡Objetivo alcanzado con éxito!")
    else:
        print("\nNavegación terminada.")

    # Cerramos ROS 2 de forma ordenada
    rclpy.shutdown()


# Punto de entrada estándar para ejecutar el script
if __name__ == '__main__':
    main()
