#!/usr/bin/env python3
"""
=============================================================================
PROYECTO RII 3 - SPRINT 3
PBI 3.1: Publicación de coordenadas e ID de códigos ArUco con cámara cenital
=============================================================================
Este nodo conecta la cámara USB cenital, detecta marcadores ArUco del
tablero Eurobot 2027 (diccionario DICT_4X4_100) y publica en tiempo real
sus IDs y coordenadas en un topic de texto para poder visualizarlo con:
    ros2 topic echo /arucos_cenital
=============================================================================
"""

import sys
import rclpy
from rclpy.node import Node
from std_msgs.msg import String
import cv2

class PublicadorCamaraCenital(Node):
    """Nodo que captura de la cámara cenital USB y publica los ArUcos detectados."""
    def __init__(self):
        super().__init__('publicador_camara_cenital')

        # Creamos el publicador en el topic '/arucos_cenital'
        self.publisher_ = self.create_publisher(String, '/arucos_cenital', 10)

        # Configuramos el detector ArUco con el diccionario DICT_4X4_100 (Eurobot 2027)
        self.diccionario = cv2.aruco.getPredefinedDictionary(cv2.aruco.DICT_4X4_100)
        self.parametros = cv2.aruco.DetectorParameters()
        self.detector = cv2.aruco.ArucoDetector(self.diccionario, self.parametros)

        # Abrimos la cámara USB (índice 0 o 2 según puerto)
        self.cap = cv2.VideoCapture(0)
        if not self.cap.isOpened():
            # Intentar puerto alternativo
            self.cap = cv2.VideoCapture(2)

        # Temporizador para capturar y procesar a 10 Hz (cada 0.1 segundos)
        self.timer = self.create_timer(0.1, self.procesar_fotograma)
        self.get_logger().info('Nodo de Cámara Cenital iniciado. Publicando en /arucos_cenital')

    def procesar_fotograma(self):
        ret, frame = self.cap.read()
        if not ret:
            msg = String()
            msg.data = "Error: No se puede leer de la cámara USB cenital"
            self.publisher_.publish(msg)
            return

        # Convertir a escala de grises para detección
        gris = cv2.cvtColor(frame, cv2.COLOR_BGR2GRAY)
        esquinas, ids, _ = self.detector.detectMarkers(gris)

        msg = String()
        # Si se detectan ArUcos en el tablero
        if ids is not None and len(ids) > 0:
            lineas = []
            for i, num in enumerate(ids.flatten()):
                # Calculamos el centro del ArUco (X, Y en píxeles de la cámara)
                centro_x = int(esquinas[i][0][:, 0].mean())
                centro_y = int(esquinas[i][0][:, 1].mean())
                lineas.append(f"ArUco ID: {num} -> Posicion (X: {centro_x} px, Y: {centro_y} px)")
            
            # Formato de texto publicado en el topic
            msg.data = " | ".join(lineas)
        else:
            # Si no hay marcadores en el campo de visión
            msg.data = "Sin marcadores ArUco detectados"

        # Publicamos el mensaje en el topic
        self.publisher_.publish(msg)

    def destroy_node(self):
        if self.cap.isOpened():
            self.cap.release()
        super().destroy_node()


def main(args=None):
    rclpy.init(args=args)
    nodo = PublicadorCamaraCenital()
    try:
        rclpy.spin(nodo)
    except KeyboardInterrupt:
        pass
    finally:
        nodo.destroy_node()
        rclpy.shutdown()

if __name__ == '__main__':
    main()
