# AETHELSTONE - Registro de Progreso

## Módulo 1: Núcleo y Arquitectura Base
- [x] **1.1 Estructura y Enumeraciones:** Creación de directorios base y estados globales.
- [x] **1.2 EventBus Centralizado:** Singleton global (`EventBus` en `res://core/events/event_bus.gd`) registrado y documentado en `docs/modules/M01_3_event_bus.md`.
- [x] **1.3 Modelos de Datos:** Creación de clases estáticas basadas en `Resource` (`FactionData`, `TerritoryData`, `ScenarioData`, `GameSettings`) con validaciones básicas en `res://data/models/`.
- [x] **1.4 GameState:** Implementación de la clase `GameState` (`res://core/state/game_state.gd`) para gestionar el estado dinámico y mutable de la partida separándolo de los datos estáticos, con método `reset()`. Documentado en `docs/modules/M01_4_game_state.md`.
- [x] **1.5 GameManager:** Implementación del Singleton `GameManager` (`res://core/managers/game_manager.gd`) registrado como Autoload para coordinar el flujo global, validar `GameSettings`, gestionar la máquina de estados y controlar inicio/reinicio/fin de partida. Documentado en `docs/modules/M01_5_game_manager.md`.
- [x] **1.6 Bootstrap:** Creación de la escena de inicialización técnica sin UI (`res://scenes/bootstrap/Bootstrap.tscn`) y su script (`bootstrap.gd`), verificando la existencia de `EventBus` y `GameManager`, configurando el estado inicial (`MAIN_MENU`) y reportando errores por el depurador. Documentado en `docs/modules/M01_6_bootstrap.md`.
- [x] **1.7 Unit Testing:** Suite de 29 pruebas unitarias (`res://tests/test_module_1.gd`, clase `TestModule1`) que verifican inicialización de GameManager, creación de GameState, cambios válidos de estado, emisión de señales en EventBus, instanciación y validación de modelos de datos, reinicio de partida y rechazo de configuraciones inválidas. Documentado en `docs/modules/M01_7_unit_tests.md`.

---

## ✅ BLOQUE FUNCIONAL MÓDULO 1 — CERRADO

**Todos los submódulos del Módulo 1 (1.1 → 1.7) han sido implementados, integrados y verificados.**  
El núcleo y la arquitectura base de Aethelstone están operativos y cubiertos por pruebas unitarias.

---

## Módulo 2: Interfaz de Usuario Base

- [x] **1.8 Main Menu Layout:** Escena visual `res://scenes/menus/MainMenu.tscn` con jerarquía `Control → MarginContainer (SafeAreaMargin) → VBoxContainer → LogoSection + ButtonsSection`. Incluye fondo placeholder, logotipo placeholder (Label "AETHELSTONE"), tagline y 5 botones táctiles (Nueva Partida, Continuar Partida, Opciones, Créditos, Salir) con `custom_minimum_size` de 480×80 px y márgenes de safe area Android (48 px laterales, 64 px superior e inferior). Sin lógica de negocio conectada. Documentado en `docs/modules/M01_8_main_menu_layout.md`.
- [x] **1.9 Aethelstone Visuals:** Composición visual por capas del fondo de `MainMenu.tscn`: silueta del templo Eldervale (inferior), banda de niebla semitransparente (media), cristal Aethelstone flotante con halo (superior, encima del logo) y 4 runas doradas en arco. Implementado con `Polygon2D` (sin texturas, color real garantizado en Android) y animaciones `Tween` en bucle: rotación del cristal (18 s/vuelta), levitación sinusoidal (±22 px, 4 s ciclo) y pulso de runas con desfases de fase. Script `res://scenes/menus/main_menu_bg_animator.gd` adjunto a `BgSceneLayer`. Documentado en `docs/modules/M01_9_aethelstone_visuals.md`.
- [x] **2.1 Selección de Dificultad:** Enumeración `DifficultyLevel` (APPRENTICE, NOBLE, CONQUEROR) en `GameEnums`. Recurso estático `DifficultyProfile` (`res://data/models/difficulty_profile.gd`) con 9 parámetros de IA y motor. Tres archivos `.tres` editables desde el Inspector (`res://data/difficulties/`). `GameSettings` y `GameState` actualizados para usar `DifficultyLevel` en lugar de `String`. `GameManager` ampliado con `select_difficulty()` y `get_active_difficulty_profile()`. Señal `difficulty_selected` añadida a `EventBus`. Escena `res://scenes/menus/DifficultySelect.tscn` con 3 tarjetas seleccionables, panel de detalle (nombre, descripción, pros, contras) y botones Confirmar/Volver. Sin lógica de IA, economía ni combate. Documentado en `docs/modules/M02_difficulty_selection.md`.

---

## ✅ BLOQUE FUNCIONAL MÓDULO 2 — CERRADO

**El Módulo 2 (submódulo 2.1) ha sido implementado e integrado.**  
La selección de dificultad está operativa: modelo de datos, integración con el núcleo (GameManager, GameState, EventBus) y UI básica funcional.

---

## Módulo 3: Escenarios Históricos
- [x] **3.1 Modelo de Datos Extendido:** `ScenarioData` actualizado con soporte para provincias, personajes y diplomacia inicial.
- [x] **3.2 Definición de Escenarios (JSON):** Creación de 4 escenarios base (`escenario_01.json` a `escenario_04.json`) con esquemas completos y validables.
- [x] **3.3 ScenarioLoader:** Servicio estático para listar y cargar escenarios dinámicamente desde el sistema de archivos.
- [x] **3.4 Integración en GameManager:** Métodos `select_scenario()` y `get_active_scenario()` implementados. Señal `scenario_selected` añadida al `EventBus`.
- [x] **3.5 UI de Selección de Escenario:** Escena `res://scenes/menus/ScenarioSelect.tscn` funcional con lista dinámica y panel de detalles técnicos. Documentado en `docs/modules/M03_historical_scenarios.md`.

---

## ✅ BLOQUE FUNCIONAL MÓDULO 3 — CERRADO

**El Módulo 3 ha sido implementado e integrado.**  
La infraestructura de escenarios históricos está lista, permitiendo la carga de configuraciones políticas y territoriales complejas desde JSON.

---
