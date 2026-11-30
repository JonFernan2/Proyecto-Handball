# Línea 9

Videojuego de balonmano en 3D. Nombre de trabajo: la línea de los 9 metros,
donde se decide la mayoría de los lanzamientos en un partido real.

Este repositorio contiene, por ahora, una demo jugable de lanzamientos a
portería. El diseño completo está en [`docs/GDD.md`](docs/GDD.md).

## Requisitos

- [Godot 4.3](https://godotengine.org/download) o superior.

## Cómo abrir el proyecto

1. Abre Godot 4.3+.
2. "Importar" y selecciona el archivo `project.godot` de esta carpeta.
3. Ejecuta con F5. La escena inicial es el menú principal.

## Controles

| Acción | Tecla |
|---|---|
| Moverse | W A S D |
| Mirar / apuntar | Mouse |
| Saltar | Espacio |
| Cargar y lanzar | Click izquierdo (mantener y soltar) |
| Cancelar carga | R |
| Salir del juego | Esc (libera el mouse) |

Apuntar es directo: hacia donde mira la cámara vuela el balón. Subir la
cámara sube el ángulo del tiro.

## Estructura del proyecto

```
scenes/     escenas .tscn por sistema (player, ball, goalkeeper, goal, ui, court)
scripts/    GDScript, organizado en las mismas carpetas que scenes/
resources/  recursos de datos (ej. ShotProfile, los parámetros del tiro)
docs/       documento de diseño
```

## Estado actual

Demo de un solo sistema: lanzamientos a portería contra un portero con IA.
No incluye partido completo, defensa, animaciones ni audio todavía. El
detalle de qué sigue está en `docs/GDD.md`.
