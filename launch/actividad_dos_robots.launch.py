from launch import LaunchDescription
from launch_ros.actions import Node
import os

def generate_launch_description():
    pkg_dir = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    rviz_config_path = os.path.join(pkg_dir, 'config', 'rviz_actividad.rviz')

    return LaunchDescription([
        # 1. world -> robot_1 (x=2, y=1, z=0, yaw=0.785 rad / 45 grados)
        Node(
            package='tf2_ros',
            executable='static_transform_publisher',
            name='tf_world_to_robot1',
            arguments=['--x', '2', '--y', '1', '--z', '0', '--yaw', '0.785', '--frame-id', 'world', '--child-frame-id', 'robot_1']
        ),

        # 2. robot_1 -> robot_2 (x=1, y=0, z=0)
        Node(
            package='tf2_ros',
            executable='static_transform_publisher',
            name='tf_robot1_to_robot2',
            arguments=['--x', '1', '--y', '0', '--z', '0', '--frame-id', 'robot_1', '--child-frame-id', 'robot_2']
        ),

        # 3. Ruedas de robot_1
        Node(
            package='tf2_ros',
            executable='static_transform_publisher',
            name='tf_robot1_to_l_wheel',
            arguments=['--x', '0', '--y', '0.5', '--z', '0', '--frame-id', 'robot_1', '--child-frame-id', 'l_wheel_1']
        ),
        Node(
            package='tf2_ros',
            executable='static_transform_publisher',
            name='tf_robot1_to_r_wheel',
            arguments=['--x', '0', '--y', '-0.5', '--z', '0', '--frame-id', 'robot_1', '--child-frame-id', 'r_wheel_1']
        ),

        # 4. Ruedas de robot_2
        Node(
            package='tf2_ros',
            executable='static_transform_publisher',
            name='tf_robot2_to_l_wheel',
            arguments=['--x', '0', '--y', '0.5', '--z', '0', '--frame-id', 'robot_2', '--child-frame-id', 'l_wheel_2']
        ),
        Node(
            package='tf2_ros',
            executable='static_transform_publisher',
            name='tf_robot2_to_r_wheel',
            arguments=['--x', '0', '--y', '-0.5', '--z', '0', '--frame-id', 'robot_2', '--child-frame-id', 'r_wheel_2']
        ),

        # 5. RViz2
        Node(
            package='rviz2',
            executable='rviz2',
            name='rviz2',
            arguments=['-d', rviz_config_path]
        )
    ])
