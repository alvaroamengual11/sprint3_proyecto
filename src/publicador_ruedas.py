#!/usr/bin/env python3
"""
Nodo de ROS 2 super sencillo que publica las transformaciones
de las ruedas izquierda y derecha respecto a la base del robot.
"""

import rclpy
from rclpy.node import Node
from geometry_msgs.msg import TransformStamped
from tf2_ros.static_transform_broadcaster import StaticTransformBroadcaster

class PublicadorRuedas(Node):
    def __init__(self):
        super().__init__('publicador_ruedas_node')
        self.broadcaster = StaticTransformBroadcaster(self)

        # 1. Transformación mundo -> robot_base
        tf_base = TransformStamped()
        tf_base.header.stamp = self.get_clock().now().to_msg()
        tf_base.header.frame_id = 'world'
        tf_base.child_frame_id = 'robot_base'
        tf_base.transform.translation.x = 2.0
        tf_base.transform.translation.y = 1.0
        tf_base.transform.translation.z = 0.0
        # Rotación de 45 grados (0.785 rad) en yaw
        tf_base.transform.rotation.z = 0.3826834
        tf_base.transform.rotation.w = 0.9238795

        # 2. Rueda Izquierda (robot_base -> l_wheel): +0.5m en eje Y
        tf_l_wheel = TransformStamped()
        tf_l_wheel.header.stamp = self.get_clock().now().to_msg()
        tf_l_wheel.header.frame_id = 'robot_base'
        tf_l_wheel.child_frame_id = 'l_wheel'
        tf_l_wheel.transform.translation.x = 0.0
        tf_l_wheel.transform.translation.y = 0.5
        tf_l_wheel.transform.translation.z = 0.0
        tf_l_wheel.transform.rotation.w = 1.0

        # 3. Rueda Derecha (robot_base -> r_wheel): -0.5m en eje Y
        tf_r_wheel = TransformStamped()
        tf_r_wheel.header.stamp = self.get_clock().now().to_msg()
        tf_r_wheel.header.frame_id = 'robot_base'
        tf_r_wheel.child_frame_id = 'r_wheel'
        tf_r_wheel.transform.translation.x = 0.0
        tf_r_wheel.transform.translation.y = -0.5
        tf_r_wheel.transform.translation.z = 0.0
        tf_r_wheel.transform.rotation.w = 1.0

        # Publicar todas las transformaciones estáticas
        self.broadcaster.sendTransform([tf_base, tf_l_wheel, tf_r_wheel])
        self.get_logger().info('Transformaciones de robot_base, l_wheel y r_wheel publicadas con éxito.')

def main():
    rclpy.init()
    node = PublicadorRuedas()
    try:
        rclpy.spin(node)
    except (KeyboardInterrupt, Exception):
        pass
    finally:
        node.destroy_node()
        if rclpy.ok():
            rclpy.shutdown()

if __name__ == '__main__':
    main()
