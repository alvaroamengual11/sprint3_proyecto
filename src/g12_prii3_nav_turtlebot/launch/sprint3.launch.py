import os
from ament_index_python.packages import get_package_share_directory
from launch import LaunchDescription
from launch.actions import IncludeLaunchDescription, DeclareLaunchArgument
from launch.launch_description_sources import PythonLaunchDescriptionSource
from launch.substitutions import LaunchConfiguration
from launch_ros.actions import Node

def generate_launch_description():
    pkg_f1l3 = get_package_share_directory('f1l3_gazebo')
    pkg_nav2 = get_package_share_directory('nav2_bringup')
    
    # Ruta del mapa
    map_dir = LaunchConfiguration(
        'map',
        default='/home/pablo/proyecto3/mapas/mapa_f1l3.yaml'
    )
    
    # 1. Lanzar Gazebo con el mundo F1L3
    gazebo_cmd = IncludeLaunchDescription(
        PythonLaunchDescriptionSource(
            os.path.join(pkg_f1l3, 'launch', 'f1l3_world.launch.py')
        )
    )

    # 2. Lanzar Navegación Nav2 con RViz
    nav2_cmd = IncludeLaunchDescription(
        PythonLaunchDescriptionSource(
            os.path.join(pkg_nav2, 'launch', 'bringup_launch.py')
        ),
        launch_arguments={
            'map': map_dir,
            'use_sim_time': 'true',
            'params_file': os.path.join(pkg_nav2, 'params', 'nav2_params.yaml'),
            'autostart': 'true'
        }.items()
    )

    # 3. Lanzar RViz2 con la configuración fluida y la cámara
    rviz_cmd = Node(
        package='rviz2',
        executable='rviz2',
        name='rviz2',
        arguments=['-d', '/home/pablo/proyecto3/config/nav2_fluido.rviz'],
        parameters=[{'use_sim_time': True}],
        output='screen'
    )

    return LaunchDescription([
        DeclareLaunchArgument('map', default_value=map_dir, description='Ruta completa del mapa YAML'),
        gazebo_cmd,
        nav2_cmd,
        rviz_cmd
    ])
