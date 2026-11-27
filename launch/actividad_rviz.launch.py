from launch import LaunchDescription
from launch_ros.actions import Node
import os

def generate_launch_description():
    pkg_dir = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    rviz_config_path = os.path.join(pkg_dir, 'config', 'rviz_actividad.rviz')

    return LaunchDescription([
        # 1. Base del robot (world -> robot_base)
        Node(
            package='tf2_ros',
            executable='static_transform_publisher',
            name='tf_world_to_robot_base',
            arguments=['--x', '2', '--y', '0.3', '--z', '0', '--yaw', '0.0', '--frame-id', 'world', '--child-frame-id', 'robot_base']
        ),

        # 2. Rueda izquierda (robot_base -> l_wheel)
        Node(
            package='tf2_ros',
            executable='static_transform_publisher',
            name='tf_robot_base_to_l_wheel',
            arguments=['--x', '0', '--y', '0.8', '--z', '0', '--frame-id', 'robot_base', '--child-frame-id', 'l_wheel']
        ),

        # 3. Rueda derecha (robot_base -> r_wheel)
        Node(
            package='tf2_ros',
            executable='static_transform_publisher',
            name='tf_robot_base_to_r_wheel',
            arguments=['--x', '0', '--y', '-0.8', '--z', '0', '--frame-id', 'robot_base', '--child-frame-id', 'r_wheel']
        ),

        # 4. RViz2
        Node(
            package='rviz2',
            executable='rviz2',
            name='rviz2',
            arguments=['-d', rviz_config_path]
        )
    ])
