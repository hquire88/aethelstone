# AETHELSTONE - Arquitectura del Proyecto

## Stack Tecnológico
- **Motor:** Godot Engine 4.7
- **Lenguaje:** GDScript 2.0 (Tipado estático obligatorio)
- **Plataforma:** Android (Mobile)

## Estructura de Directorios
- `res://core/`: Lógica central, managers y constantes.
- `res://data/`: Definiciones de recursos estáticos y modelos.
- `res://systems/`: Módulos de gameplay (Economía, Combate, etc.).
- `res://scenes/`: Escenas (.tscn) del juego.
- `res://ui/`: Componentes de interfaz de usuario.
- `res://docs/`: Documentación técnica y seguimiento.

## Autoloads Registrados
- **`EventBus`** (`res://core/events/event_bus.gd`): Singleton global de señales para desacoplar completamente la lógica de negocio de los componentes de UI y sistemas independientes.
- **`GameManager`** (`res://core/managers/game_manager.gd`): Singleton global coordinador de la máquina de estados global del juego, validación de configuraciones iniciales y flujo de inicio/reinicio/fin de partida.

## Separación de Responsabilidades
1. **Datos Estáticos:** Definidos mediante `Resource` (clases .gd que extienden `Resource` y archivos .tres). No se modifican en tiempo de ejecución.
2. **Datos Dinámicos:** Gestionados por el `GameState`. Representan el estado actual de la partida.
3. **Interfaz de Usuario (UI):** Desacoplada mediante el uso de un `EventBus` global. La UI reacciona a señales y no gestiona lógica de negocio.
