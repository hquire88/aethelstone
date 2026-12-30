# Contexto del Proyecto: [Nombre de tu Juego]

## 1. Entorno Técnico y Plataforma
- **Motor:** Godot Engine `v4.7.2.stable.official` (GDScript 2.0 estricto).
- **Plataforma objetivo:** Android (Mobile).
- **Renderizador:** Mobile (Vulkan / Compatibility según `project.godot`).
- **Orientación:** Portrait (Vertical) — *[Cambiar a Landscape si tu juego es horizontal]*.
- **Resolución base / Stretch:** `canvas_items` con aspecto `expand` para adaptarse a distintas pantallas y notches/bordes redondeados.

## 2. Reglas Estrictas de GDScript (Godot 4.7.2)
- **NO uses sintaxis de Godot 3.** Por ejemplo: usa `@export` (no `export`), `@onready` (no `onready`), `await` (no `yield`), `CharacterBody2D` (no `KinematicBody2D`), `Callable` para señales (`signal.connect(_on_algo)` en vez de strings), y `instantiate()` (no `instance()`).
- **Tipado estático obligatorio:** Declara siempre tipos en variables, parámetros y retornos de funciones (`var vida: int = 100`, `func atacar(dano: int) -> void:`).
- **Nombres y convenciones:**
  - `snake_case` para variables, funciones, señales y nombres de archivos `.gd` / `.tscn`.
  - `PascalCase` para nombres de clases (`class_name`) y nodos en el árbol de escena.
  - `UPPER_SNAKE_CASE` para constantes y enums.
- **Signals > Referencias directas:** Desacopla escenas usando señales hacia arriba (`emit()`) y llamadas directas hacia abajo. Evita abusar de `get_parent().get_parent()`.

## 3. Consideraciones Específicas para Android
- **Controles táctiles:** Prioriza `InputEventScreenTouch`, `InputEventScreenDrag` o nodos `TouchScreenButton` / `Control` en lugar de depender de eventos exclusivos de mouse o teclado (el teclado solo se usa para pruebas en PC).
- **Áreas seguras (Safe Area):** En elementos de UI (HUD, botones superiores/inferiores), ten en cuenta `DisplayServer.get_display_safe_area()` para que no queden tapados por la cámara frontal o la barra de gestos de Android.
- **Rutas de archivos:**
  - Los recursos de solo lectura van en `res://`.
  - Los archivos de guardado, configuración o datos en tiempo de ejecución **siempre** van en `user://` (nunca intentes escribir en `res://`).
- **Rendimiento móvil:** Evita instanciar o destruir nodos pesados dentro de `_process()` o `_physics_process()`. Prefiere usar `Timer` o *object pooling* si hay muchos elementos en pantalla.
- **Botón "Atrás" de Android:** Maneja el evento `NOTIFICATION_WM_GO_BACK_REQUEST` en el menú o controlador principal para pausar o volver a la pantalla anterior en vez de cerrar la app de golpe.

## 4. Estructura de Carpetas
Respeta esta organización al crear nuevos archivos:
- `res://scenes/` — Escenas `.tscn` agrupadas por módulo (`ui/`, `gameplay/`, `menus/`, etc.).
- `res://scripts/` — Scripts `.gd` (o junto a su escena correspondiente si es un componente único).
- `res://autoload/` — Singletons globales (AudioManager, GameState, SaveSystem).
- `res://assets/` — Sprites, íconos, fuentes y audio.
- `res://data/` — Archivos `.json`, `.tres` (Resources) o configuraciones estáticas.

## 5. Flujo de Trabajo del Agente
- Antes de modificar una escena `.tscn` o un script existente, lee su contenido completo para respetar los nombres de nodos y señales actuales.
- No modifiques `project.godot` sin avisar qué ajuste vas a cambiar y por qué.
- Si generas un script nuevo que depende de nodos hijos, indica explícitamente la estructura del árbol de nodos y las señales que hay que conectar.
- Al terminar un cambio importante, verifica que no haya errores de sintaxis en GDScript ni referencias rotas (`res://` inexistentes).
