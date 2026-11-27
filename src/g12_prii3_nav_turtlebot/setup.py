import os
from glob import glob
from setuptools import setup

package_name = 'g12_prii3_nav_turtlebot'

setup(
    name=package_name,
    version='1.0.0',
    packages=[package_name],
    data_files=[
        ('share/ament_index/resource_index/packages', ['resource/' + package_name]),
        ('share/' + package_name, ['package.xml']),
        (os.path.join('share', package_name, 'launch'), glob('launch/*.launch.py')),
    ],
    install_requires=['setuptools'],
    zip_safe=True,
    maintainer='Grupo 12',
    maintainer_email='pablo@todo.todo',
    description='Paquete de navegacion simulacion TurtleBot3 Sprint 3',
    license='Apache-2.0',
    tests_require=['pytest'],
    entry_points={
        'console_scripts': [
            'predefined_navigation = g12_prii3_nav_turtlebot.predefined_navigation:main',
            'autonomous_navigation = g12_prii3_nav_turtlebot.autonomous_navigation:main',
            'camara_cenital = g12_prii3_nav_turtlebot.camara_cenital:main',
        ],
    },
)
