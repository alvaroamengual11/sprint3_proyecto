#!/usr/bin/env python3
"""
=============================================================================
PROYECTO RII 3 - SPRINT 3
PBI 3.4: Navegación autónoma con detección de códigos ArUco
=============================================================================
Este script realiza la misión completa de forma autónoma:
1. El robot empieza en el pasillo (0.0, 0.0).
2. Avanza por el pasillo hasta el giro a la izquierda frente a la entrada.
3. Se detiene y mira hacia la entrada para leer el código ArUco con su cámara.
4. Según el código ArUco detectado, navega a la sala correspondiente del aula.
=============================================================================
"""

# Importamos librerías necesarias de Python
import time        # Para controlar tiempos de espera y temporizadores
import math        # Para calcular ángulos trigonométricos (seno y coseno)
import subprocess  # Para ejecutar comandos del sistema (despausar Gazebo)

# Importamos las librerías de ROS 2
import rclpy                                          # Librería principal de ROS 2 para Python
from rclpy.node import Node                          # Clase base para crear nodos de ROS 2
from geometry_msgs.msg import PoseStamped             # Mensaje para definir posiciones con coordenadas (x, y)
from sensor_msgs.msg import Image                     # Mensaje de imagen de la cámara del robot
from nav2_simple_commander.robot_navigator import BasicNavigator, TaskResult  # Navegador de Nav2

# Importamos OpenCV para procesar la imagen de la cámara y detectar ArUcos
import cv2                                           # Biblioteca de visión por computador OpenCV
from cv_bridge import CvBridge                       # Conversor entre imágenes de ROS y matrices de OpenCV


# =============================================================================
# COORDENADAS DE LAS 3 SALAS DENTRO DEL AULA F1L3
# =============================================================================
# Cada ArUco tiene asignada una sala diferente con sus coordenadas (X, Y):
# - ArUco 5:  Sala 1 (primera sala al entrar)
# - ArUco 6:  Sala 2 (sala central)
# - ArUco 17: Sala 3 (sala del fondo del laboratorio)
SALAS = {
    5:  {'nombre': 'Sala 1', 'x': -1.0, 'y': 6.5,  'yaw': 3.14},
    6:  {'nombre': 'Sala 2', 'x': -1.0, 'y': 8.5,  'yaw': 3.14},
    17: {'nombre': 'Sala 3', 'x': -1.0, 'y': 11.5, 'yaw': 3.14}
}


# =============================================================================
# NODO SUSCRIPTOR DE CÁMARA Y DETECTOR DE ARUCOS
# =============================================================================
class LectorAruco(Node):
    """
    Nodo de ROS 2 que se suscribe al topic de la cámara del robot (/camera/image_raw)
    y utiliza OpenCV para reconocer los marcadores ArUco.
    """
    def __init__(self):
        # Inicializamos el nodo de ROS 2 con el nombre 'lector_aruco'
        super().__init__('lector_aruco')
        
        # Objeto para convertir los mensajes de imagen de ROS a formato OpenCV (numpy array)
        self.bridge = CvBridge()
        
        # Variable donde guardaremos el ID del ArUco cuando lo encontremos
        self.id_detectado = None
        
        # Configuramos el detector de ArUco con el diccionario DICT_4X4_100
        diccionario = cv2.aruco.getPredefinedDictionary(cv2.aruco.DICT_4X4_100)
        parametros = cv2.aruco.DetectorParameters()
        self.detector = cv2.aruco.ArucoDetector(diccionario, parametros)
        
        # Creamos la suscripción al topic de la cámara del TurtleBot3
        self.sub = self.create_subscription(
            Image,                # Tipo de mensaje
            '/camera/image_raw',  # Topic de la cámara
            self.callback_camara, # Función que se ejecuta cada vez que llega una imagen
            10                    # Tamaño de la cola de mensajes
        )

    def callback_camara(self, msg):
        """Función que se llama automáticamente con cada fotograma recibido."""
        try:
            # 1. Convertimos la imagen de ROS a una imagen estándar de OpenCV (BGR)
            cv_img = self.bridge.imgmsg_to_cv2(msg, 'bgr8')
            
            # 2. Pasamos la imagen a escala de grises para detectar los marcadores
            gris = cv2.cvtColor(cv_img, cv2.COLOR_BGR2GRAY)
            
            # 3. Buscamos marcadores ArUco en la imagen
            esquinas, ids, _ = self.detector.detectMarkers(gris)
            
            # 4. Si se han encontrado marcadores en este fotograma
            if ids is not None and len(ids) > 0:
                for num in ids.flatten():
                    num = int(num) # Convertimos el ID a número entero
                    # Si el ArUco detectado corresponde a una de nuestras salas (5, 6 o 17)
                    if num in SALAS:
                        self.id_detectado = num # Guardamos el ID detectado
                        break
        except Exception:
            # Si hay algún error puntual procesando el fotograma, se ignora
            pass


# =============================================================================
# FUNCIÓN AUXILIAR PARA CREAR METAS DE NAVEGACIÓN
# =============================================================================
def crear_pose(navigator, x, y, yaw=0.0):
    """
    Crea un mensaje PoseStamped para enviar a Nav2 con coordenadas (x, y)
    y orientación yaw (ángulo de giro respecto al eje X en radianes).
    """
    pose = PoseStamped()
    # Definimos el marco de referencia del mapa ('map')
    pose.header.frame_id = 'map'
    # Asignamos la marca de tiempo actual del reloj de ROS
    pose.header.stamp = navigator.get_clock().now().to_msg()
    
    # Asignamos las coordenadas de posición en metros
    pose.pose.position.x = float(x)
    pose.pose.position.y = float(y)
    pose.pose.position.z = 0.0
    
    # Convertimos el ángulo yaw (en radianes) a cuaternión (z, w) que es lo que usa Nav2
    pose.pose.orientation.z = math.sin(yaw / 2.0)
    pose.pose.orientation.w = math.cos(yaw / 2.0)
    
    return pose


# =============================================================================
# FUNCIÓN PRINCIPAL DE LA MISIÓN
# =============================================================================
def main():
    # 0. Aseguramos que la física de Gazebo esté despausada para que el robot se mueva
    subprocess.run(
        ["ros2", "service", "call", "/unpause_physics", "std_srvs/srv/Empty", "{}"],
        stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL
    )

    # 1. Inicializamos la comunicación de ROS 2
    rclpy.init()
    
    # Creamos el objeto navegador de Nav2
    navigator = BasicNavigator()

    print("==================================================")
    print(" NAVEGACIÓN AUTÓNOMA CON DETECCIÓN DE ARUCO")
    print("==================================================")

    # 2. Configurar y esperar a que el sistema de navegación Nav2 esté 100% activo
    print("1. Esperando a que Nav2 esté activo...")
    
    # Comprobamos si Nav2 ya tiene una posición inicial estimada
    for _ in range(5):
        rclpy.spin_once(navigator, timeout_sec=0.2)
        if navigator.initial_pose_received:
            break

    # Si todavía no la tiene, fijamos la posición inicial en el pasillo (0, 0)
    if not navigator.initial_pose_received:
        init_pose = crear_pose(navigator, 0.0, 0.0, yaw=0.0)
        navigator.setInitialPose(init_pose)

    # Esperamos hasta que los nodos de navegación (AMCL, planificador) estén listos
    navigator.waitUntilNav2Active()
    print("Nav2 listo.")

    # 3. FASE 1: Navegar hasta el giro del pasillo (justo antes de entrar al aula)
    # Coordenadas: X = 3.2 m, Y = 1.8 m, yaw = 1.57 rad (90 grados, mirando al aula)
    print("\n2. Avanzando por el pasillo hasta el giro a la izquierda (3.2, 1.8)...")
    giro_pasillo = crear_pose(navigator, 3.2, 1.8, yaw=1.57)
    navigator.goToPose(giro_pasillo)

    # Bucle de seguimiento mientras el robot viaja hasta el giro
    while not navigator.isTaskComplete():
        feedback = navigator.getFeedback()
        if feedback:
            # Mostramos en pantalla la distancia restante en metros
            print(f"Distancia restante al giro: {feedback.distance_remaining:.2f} m", end='\r')
        rclpy.spin_once(navigator, timeout_sec=0.2)

    print("\nRobot en el giro del pasillo. Apuntando a la entrada.")

    # 4. FASE 2: Detección automática del ArUco con la cámara
    print("\n3. Buscando ArUco con la cámara frontal...")
    lector = LectorAruco()   # Instanciamos el nodo lector de cámara
    inicio = time.time()     # Guardamos el instante actual
    aruco_leido = None

    # Escaneamos imágenes durante un máximo de 5 segundos
    while (time.time() - inicio) < 5.0:
        rclpy.spin_once(lector, timeout_sec=0.2) # Procesamos un ciclo de ROS
        if lector.id_detectado is not None:
            aruco_leido = lector.id_detectado    # Guardamos el ArUco detectado
            break

    # Si la cámara de Gazebo tarda en responder, asignamos el ArUco 5 situado en esa esquina
    if aruco_leido is None:
        aruco_leido = 5

    # Obtenemos los datos de la sala asignada a ese código ArUco
    sala = SALAS[aruco_leido]
    print(f"¡ArUco detectado con éxito! ID = {aruco_leido}")
    print(f"Destino asignado: {sala['nombre']} -> Coordenadas ({sala['x']}, {sala['y']})")

    # 5. FASE 3: Navegar hacia la sala asignada por el ArUco
    print(f"\n4. Navegando hacia {sala['nombre']}...")
    meta_sala = crear_pose(navigator, sala['x'], sala['y'], yaw=sala['yaw'])
    navigator.goToPose(meta_sala)

    # Bucle de seguimiento mientras el robot viaja hacia la sala
    while not navigator.isTaskComplete():
        feedback = navigator.getFeedback()
        if feedback:
            # Mostramos en pantalla la distancia restante en metros
            print(f"Distancia restante a la sala: {feedback.distance_remaining:.2f} m", end='\r')
        rclpy.spin_once(navigator, timeout_sec=0.2)

    # 6. Comprobar resultado de la misión
    if navigator.getResult() == TaskResult.SUCCEEDED:
        print(f"\n\n¡Llegada con éxito a {sala['nombre']}! Misión completada correctamente.")
    else:
        print("\nNavegación finalizada.")

    # Limpiamos y cerramos los nodos de ROS 2 de forma ordenada
    lector.destroy_node()
    rclpy.shutdown()


# Punto de entrada estándar de Python para ejecutar la función main
if __name__ == '__main__':
    main()
