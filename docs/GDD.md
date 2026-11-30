# Línea 9: Documento de diseño (v0.1, demo de lanzamientos)

## Visión

Videojuego de balonmano en 3D con control directo de un jugador. El objetivo
a largo plazo es un partido completo de 7 contra 7, con defensa en línea,
exclusiones de 2 minutos y contragolpes. Este documento cubre el primer
entregable: una demo vertical de lanzamientos a portería, pensada para
validar el mecanismo central antes de construir el partido completo.

## Por qué un minijuego de lanzamientos primero

El lanzamiento es la acción que más tiempo de pantalla ocupa en un partido
de balonmano real y la más difícil de hacer sentir bien en un videojuego.
Construir el partido completo sin validar esta mecánica arriesga meses de
trabajo sobre una base que no se siente bien. Un minijuego aislado permite
iterar la sensación del tiro en horas, no en semanas.

## Mecánica diferenciadora: el "brazo cansado"

La mayoría de los juegos de lanzamiento usan una carga de potencia lineal:
más tiempo presionado, más potencia, sin penalización. Línea 9 introduce un
costo real a la sobrecarga:

- La potencia crece de 0 a 1 en `charge_time_to_full` segundos (1.0s por
  defecto, ajustable en `resources/default_shot_profile.tres`).
- Pasado ese punto, cada segundo adicional de carga aumenta la dispersión
  del disparo (`overcharge_jitter_per_second`, 0.35° por segundo extra).
- El resultado: el jugador debe soltar cerca del punto óptimo para
  maximizar potencia y precisión a la vez. Esperar "demasiado" no es gratis,
  igual que en balonmano real un lanzamiento muy preparado le da tiempo al
  portero a leerlo.

Esta decisión es el núcleo de identidad del juego frente a otros títulos
deportivos genéricos. Todos los parámetros viven en un `Resource`
(`ShotProfile`), no en código, para poder ajustar la sensación del tiro sin
tocar el controlador del jugador.

## IA del portero

Máquina de estados de cuatro fases: `IDLE`, `REACTING`, `DIVING`,
`RECOVERING`. Al detectar el lanzamiento, el portero espera un tiempo de
reacción (`reaction_time`, 0.28s por defecto) antes de moverse, en vez de
teletransportarse al punto exacto del tiro. Después calcula el cruce
proyectado del balón con el plano de la portería (`Ball.predict_plane_crossing`)
usando las ecuaciones de tiro parabólico, y se desplaza hacia ese punto con
velocidad y alcance limitados (`dive_speed`, `max_reach_x`, `max_reach_y`).

Esto hace que el portero sea vencible por velocidad (tiros muy rápidos que
no le dan tiempo a reaccionar) y por colocación (esquinas fuera de su
alcance máximo), sin necesitar animación compleja todavía.

## Alcance de esta demo

Incluye:
- Movimiento en tercera persona con cámara orientable por mouse.
- Carga y liberación del lanzamiento con penalización por sobrecarga.
- Defensor que se posiciona para tapar el ángulo de tiro, sin perseguir
  al jugador: obliga a moverse lateralmente para abrir un hueco antes de
  lanzar (`DefenderAI`, en la línea de 6 metros).
- Portero con IA reactiva basada en predicción física.
- Detección de gol mediante sensor en la portería.
- Sesión de 10 intentos con marcador y resumen final de precisión.

No incluye (fuera de alcance deliberado):
- Defensa, otros jugadores de campo, exclusiones.
- Arcos reales de 6m/7m/9m (se usan líneas rectas de referencia).
- Animaciones de personaje; se usan cápsulas y materiales planos.
- Audio.

## Próximos hitos sugeridos

1. Reemplazar geometría placeholder por modelos humanoides estilizados
   (paquetes 3D de uso libre), y más adelante evaluar un pipeline de arte
   realista (comprado o encargado) como decisión aparte de presupuesto.
2. Mecánicas de regate contra el defensor (fintas, cambios de ritmo) y
   pase a un segundo jugador.
3. Partido completo 7 contra 7 con IA de equipo y reglamento.
4. Modos: carrera individual, torneo, multijugador local.

## Decisiones técnicas

- Motor: Godot 4.3, GDScript con tipado estático.
- Física: `CharacterBody3D` para jugador y portero, `RigidBody3D` para el
  balón, con `continuous_cd` activado para evitar que atraviese colisiones
  a alta velocidad.
- Estado de sesión centralizado en el autoload `GameManager`, para que la UI
  y la lógica de campo no dependan una de la otra directamente.
- Comunicación entre sistemas por señales, no por referencias directas
  entre nodos de gameplay, para poder reemplazar piezas sin romper el resto.
