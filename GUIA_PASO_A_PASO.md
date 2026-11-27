# GUIA PASO A PASO DE EJECUCION - SPRINT 3 (GRUPO 12)

Esta guía explica exactamente qué comandos escribir en cada terminal para ejecutar y defender ante el profesor cada una de las actividades del Sprint 3, tanto usando el menú interactivo como abriendo terminales manualmente.

---

## INDICE DE ACTIVIDADES
1. [PBI 3.4: Misión Autónoma con Detección de ArUco (0.4 puntos)](#pbi-34-misión-autónoma-con-detección-de-aruco-04-puntos)
2. [PBI 3.3: Navegación Predefinida por Código (0.2 puntos)](#pbi-33-navegación-predefinida-por-código-02-puntos)
3. [PBI 3.2: SLAM (Mapeo) y Navegación Guiada con RViz (0.2 puntos)](#pbi-32-slam-mapeo-y-navegación-guiada-con-rviz-02-puntos)
4. [PBI 3.1: Cámara Cenital ArUco Eurobot 2027 (0.1 puntos)](#pbi-31-cámara-cenital-aruco-eurobot-2027-01-puntos)
5. [PBI 3.6: Demostración desde Launch Único](#pbi-36-demostración-desde-launch-único)

---

## PBI 3.4: Misión Autónoma con Detección de ArUco (0.4 puntos)

> **Qué hace:** El TurtleBot3 arranca en el pasillo `(0, 0)`, avanza hasta el giro a la izquierda frente a la puerta `(3.2, 1.8, yaw=1.57)`, se detiene, lee con su cámara frontal el código ArUco (`DICT_4X4_100`) y según el ID entra directamente a su sala:
> - **ArUco 5** -> **Sala 1** `(X = -1.0, Y = 6.5)`
> - **ArUco 6** -> **Sala 2** `(X = -1.0, Y = 8.5)`
> - **ArUco 17** -> **Sala 3** `(X = -1.0, Y = 11.5)`

---

### MODO A: Con el Menú Interactivo (Recomendado - 2 terminales)

#### Terminal 1 (Entorno de Simulación):
```bash
cd ~/proyecto3
./ejecutar.sh
```
- Pulsa la opción **`1`** *(Abrir Simulación)*.
- Se abrirán Gazebo con el aula F1L3 y RViz2 con el mapa y la cámara.

#### Terminal 2 (Misión ArUco):
```bash
cd ~/proyecto3
./ejecutar.sh
```
- Pulsa la opción **`3`** *(Misión autónoma con ArUco)*.
- El robot comenzará a avanzar de inmediato de forma 100% automática.

---

### MODO B: Abriendo Terminales Manualmente (Paso a paso con comandos ROS 2)

#### Terminal 1: Abrir Gazebo con el Mundo F1L3
```bash
source /opt/ros/humble/setup.bash
source ~/proyecto3/install/setup.bash

export TURTLEBOT3_MODEL=waffle_pi
export GAZEBO_MODEL_PATH=$GAZEBO_MODEL_PATH:/opt/ros/humble/share/turtlebot3_gazebo/models:$HOME/.gazebo/models

ros2 launch f1l3_gazebo f1l3_world.launch.py
```
*(Espera unos 5 segundos a que cargue el entorno 3D)*.

#### Terminal 2: Abrir Navegación Nav2 y RViz
```bash
source /opt/ros/humble/setup.bash
source ~/proyecto3/install/setup.bash

export TURTLEBOT3_MODEL=waffle_pi

ros2 launch ~/proyecto3/launch/navegacion_fluida.launch.py map:=/home/pablo/proyecto3/mapas/mapa_f1l3.yaml
```
*(Verás abrirse RViz con el mapa y el recuadro de la cámara abajo a la izquierda)*.

#### Terminal 3: Lanzar el Nodo Autónomo
```bash
source /opt/ros/humble/setup.bash
source ~/proyecto3/install/setup.bash

python3 ~/proyecto3/src/autonomous_navigation.py
```

---
---

## PBI 3.3: Navegación Predefinida por Código (0.2 puntos)

> **Qué hace:** El robot parte del pasillo `(0.0, 0.0)` y se desplaza de forma autónoma hasta la meta fijada en el propio código `(-1.0, 8.5)` dentro del laboratorio.

---

### MODO A: Con el Menú Interactivo

#### Terminal 1:
```bash
cd ~/proyecto3
./ejecutar.sh
```
- Pulsa la opción **`1`** *(Abrir Simulación)*.

#### Terminal 2:
```bash
cd ~/proyecto3
./ejecutar.sh
```
- Pulsa la opción **`2`** *(Navegación por código simple)*.

---

### MODO B: Abriendo Terminales Manualmente

#### Terminal 1: Entorno (Gazebo + Nav2 + RViz)
```bash
cd ~/proyecto3
./scripts/lanzar_navegacion_f1l3.sh
```

#### Terminal 2: Ejecutar navegación por código
```bash
source /opt/ros/humble/setup.bash
source ~/proyecto3/install/setup.bash

python3 ~/proyecto3/src/predefined_navigation.py
```
*(Si el profesor pide cambiar la coordenada: `python3 ~/proyecto3/src/predefined_navigation.py -1.0 11.5`)*.

---
---

## PBI 3.2: SLAM (Mapeo) y Navegación Guiada con RViz (0.2 puntos)

---

### Parte 1: Mapear el aula con SLAM Cartographer (Conduciendo con WASD)

#### MODO A: Con el Menú
```bash
cd ~/proyecto3
./ejecutar.sh
```
- Pulsa la opción **`4`** *(Mapear circuito con SLAM)*.

#### MODO B: Manualmente
```bash
cd ~/proyecto3
./mapear_f1l3.sh
```

#### Controles en la terminal:
- **`w`**: avanzar | **`s`** / **espacio**: frenar | **`x`**: marcha atrás
- **`a`**: girar izquierda | **`d`**: girar derecha
- Recorre el pasillo y el laboratorio. Cuando el mapa en RViz esté completo, pulsa **`Ctrl + C`** en la terminal y se guardará en `mapas/mapa_f1l3.yaml` y `.pgm`.

---

### Parte 2: Navegación Guiada con RViz (Herramienta Nav2 Goal)

1. En una terminal lanza la simulación:
   ```bash
   cd ~/proyecto3
   ./scripts/lanzar_navegacion_f1l3.sh
   ```
2. En la ventana de RViz2 que se abre:
   - Haz clic en el botón superior **`Nav2 Goal`** (o `2D Goal Pose`).
   - Haz clic en cualquier habitación del mapa y arrastra ligeramente el ratón para orientar la flecha.
   - El robot calculará la ruta y navegará esquivando los obstáculos guiado por RViz.

---
---

## PBI 3.1: Cámara Cenital ArUco Eurobot 2027 (0.1 puntos)

> **Qué hace:** Conecta la cámara USB cenital al PC, reconoce los códigos ArUco del tablero (`DICT_4X4_100`) y publica en vivo su ID y posición `(X, Y)` en el topic `/arucos_cenital`.

---

### MODO A: Con el Menú

#### Terminal 1 (Nodo detector):
```bash
cd ~/proyecto3
./ejecutar.sh
```
- Pulsa la opción **`5`** *(Cámara Cenital ArUco Eurobot)*.

#### Terminal 2 (Ver los datos en directo):
```bash
source /opt/ros/humble/setup.bash
ros2 topic echo /arucos_cenital
```

---

### MODO B: Abriendo Terminales Manualmente

#### Terminal 1 (Conectar cámara USB e iniciar nodo):
```bash
source /opt/ros/humble/setup.bash
source ~/proyecto3/install/setup.bash

python3 ~/proyecto3/src/camara_cenital.py
```

#### Terminal 2 (Demostración al profesor):
```bash
source /opt/ros/humble/setup.bash
ros2 topic echo /arucos_cenital
```

#### Qué hacer durante la demostración:
1. Mueve un marcador ArUco por el tablero: el profesor verá en la Terminal 2 cómo las coordenadas `X, Y` se actualizan a 10 Hz.
2. Quita el marcador: la terminal mostrará `'Sin marcadores ArUco detectados'`.

---
---

## PBI 3.6: Demostración desde Launch Único

La rúbrica especifica: *"Las demostraciones se ejecutan desde un único fichero launch"*.

Para arrancar el sistema completo con un solo comando ROS 2:
```bash
source /opt/ros/humble/setup.bash
source ~/proyecto3/install/setup.bash

ros2 launch g12_prii3_nav_turtlebot sprint3.launch.py
```
*(Abre automáticamente Gazebo con F1L3, la navegación Nav2 y RViz2 con cámara en un solo paso).*
