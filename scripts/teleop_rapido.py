#!/usr/bin/env python3
"""
Teleoperador rápido para TurtleBot3:
- Sube la velocidad en pasos de 0.05 m/s por toque (en lugar de 0.01)
- Velocidad máxima de 0.40 m/s
- Muy reactivo y cómodo
"""

import os
import select
import sys
import termios
import tty

from geometry_msgs.msg import Twist
import rclpy
from rclpy.qos import QoSProfile

BURGER_MAX_LIN_VEL = 0.40
BURGER_MAX_ANG_VEL = 2.84

LIN_STEP = 0.05
ANG_STEP = 0.2

msg = """
========================================
   CONTROL RÁPIDO DE TURTLEBOT3
========================================
Movimiento:
        w
   a    s    d
        x

  w : Aumentar velocidad hacia adelante (+0.05)
  x : Frenar / Marcha atrás (-0.05)
  a : Girar izquierda (+0.2)
  d : Girar derecha (-0.2)
  s / espacio : Parada en seco inmediata

  Ctrl + C : Salir
========================================
"""

def get_key(settings):
    tty.setraw(sys.stdin.fileno())
    rlist, _, _ = select.select([sys.stdin], [], [], 0.1)
    if rlist:
        key = sys.stdin.read(1)
    else:
        key = ''
    termios.tcsetattr(sys.stdin, termios.TCSADRAIN, settings)
    return key

def main():
    settings = termios.tcgetattr(sys.stdin)
    rclpy.init()
    node = rclpy.create_node('teleop_rapido')
    pub = node.create_publisher(Twist, 'cmd_vel', QoSProfile(depth=10))

    target_lin_vel = 0.0
    target_ang_vel = 0.0

    print(msg)

    try:
        while True:
            key = get_key(settings)
            if key == 'w':
                target_lin_vel = min(BURGER_MAX_LIN_VEL, target_lin_vel + LIN_STEP)
                print(f"Velocidad: {target_lin_vel:.2f} m/s | Giro: {target_ang_vel:.2f} rad/s")
            elif key == 'x':
                target_lin_vel = max(-BURGER_MAX_LIN_VEL, target_lin_vel - LIN_STEP)
                print(f"Velocidad: {target_lin_vel:.2f} m/s | Giro: {target_ang_vel:.2f} rad/s")
            elif key == 'a':
                target_ang_vel = min(BURGER_MAX_ANG_VEL, target_ang_vel + ANG_STEP)
                print(f"Velocidad: {target_lin_vel:.2f} m/s | Giro: {target_ang_vel:.2f} rad/s")
            elif key == 'd':
                target_ang_vel = max(-BURGER_MAX_ANG_VEL, target_ang_vel - ANG_STEP)
                print(f"Velocidad: {target_lin_vel:.2f} m/s | Giro: {target_ang_vel:.2f} rad/s")
            elif key == ' ' or key == 's':
                target_lin_vel = 0.0
                target_ang_vel = 0.0
                print(f"¡PARADA EN SECO! Velocidad: 0.0 m/s")
            elif key == '\x03':  # Ctrl+C
                break

            twist = Twist()
            twist.linear.x = target_lin_vel
            twist.angular.z = target_ang_vel
            pub.publish(twist)

    except Exception as e:
        print(e)

    finally:
        twist = Twist()
        pub.publish(twist)
        termios.tcsetattr(sys.stdin, termios.TCSADRAIN, settings)
        node.destroy_node()
        rclpy.shutdown()

if __name__ == '__main__':
    main()
