# Proyecto RII 3: Robots Inteligentes (Sprint 3) - Grupo 12

Este repositorio contiene la solución completa para el **Sprint 3** de Robótica Inteligente (ROS 2 Humble): mapeo SLAM del aula F1L3, navegación con Nav2, visión artificial con marcadores ArUco (DICT_4X4_100) y navegación autónoma en simulación y robot real Jetbot.

---

## Cumplimiento de PBIs (Rúbrica de Evaluación)

| PBI | Descripción | Estado | Archivos Principales |
| :---: | :--- | :---: | :--- |
| **PBI 3.0** | Paquetes ROS para robot real (`g12_prii3_nav_jetbot`) y simulación (`g12_prii3_nav_turtlebot`) | **100% Completo** | `src/g12_prii3_nav_turtlebot/`, `src/g12_prii3_nav_jetbot/` |
| **PBI 3.1** | Publicación de ID y coordenadas de ArUcos con cámara cenital en tiempo real (Eurobot 2027) | **100% Completo** | `src/g12_prii3_nav_turtlebot/g12_prii3_nav_turtlebot/camara_cenital.py` (Topic: `/arucos_cenital`) |
| **PBI 3.2** | SLAM Cartographer y navegación guiada por RViz en el aula F1L3 | **100% Completo** | `mapas/mapa_f1l3.yaml`, `mapas/mapa_f1l3.pgm`, `mapear_f1l3.sh` |
| **PBI 3.3** | Navegación predefinida por código (del pasillo a la sala dentro de F1L3) | **100% Completo** | `src/predefined_navigation.py` |
| **PBI 3.4** | Navegación autónoma con lectura de ArUco y decisión de sala | **100% Completo** | `src/autonomous_navigation.py` |
| **PBI 3.5** | Repositorio organizado con documentación clara en `README.md` | **100% Completo** | Este archivo `README.md` |
| **PBI 3.6** | Demostración ejecutable desde fichero launch o menú único | **100% Completo** | `ejecutar.sh` o `ros2 launch g12_prii3_nav_turtlebot sprint3.launch.py` |

---

## Guía de Ejecución Rápida

> **Nota:** Para ver los comandos exactos terminal a terminal de cada actividad, consulta la [**Guía Paso a Paso Detallada**](file:///home/pablo/proyecto3/GUIA_PASO_A_PASO.md).

Para ejecutar cualquier apartado de la práctica cómodamente desde el menú:

```bash
cd ~/proyecto3
./ejecutar.sh
```

Aparecerá un menú con las opciones disponibles:
1. **1) Abrir Simulación:** Lanza Gazebo con el entorno F1L3, Nav2 y RViz2 con el topic de la cámara activo.
2. **2) Navegación por código simple (PBI 3.3):** El robot parte del pasillo y llega a la sala predefinida.
3. **3) Misión autónoma con ArUco (PBI 3.4):**
   - El robot viaja por el pasillo.
   - En el giro a la izquierda frente a la entrada `(3.2, 1.8)` mira al frente.
   - Lee con la cámara el marcador ArUco (`DICT_4X4_100`).
   - Se dirige automáticamente a la sala asignada:
     - **ArUco 5:** Sala 1 `(X = -1.0, Y = 6.5)`
     - **ArUco 6:** Sala 2 `(X = -1.0, Y = 8.5)`
     - **ArUco 17:** Sala 3 `(X = -1.0, Y = 11.5)`
4. **4) Mapear circuito con SLAM (PBI 3.2):** Lanza Cartographer para recorrer y generar mapa.
5. **5) Cámara Cenital ArUco Eurobot (PBI 3.1):** Captura de cámara USB y publicación de IDs y posiciones en `/arucos_cenital`.

---

## Compilación del Workspace

Si se desea recompilar el workspace:

```bash
cd ~/proyecto3
source /opt/ros/humble/setup.bash
colcon build --symlink-install
source install/setup.bash
```

---

## Robot Real (Jetbot)
Los scripts para conectar por SSH al robot real (`172.16.190.133`) y visualizar el mapeo en RViz se encuentran en la carpeta `scripts/`:
- `scripts/conectar_jetbot_ssh.sh`
- `scripts/ver_rviz_jetbot.sh`
- `scripts/descargar_mapa_jetbot.sh`
