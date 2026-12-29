# Módulo 1.2: Modelos de Datos Extensibles

## Resumen
Este módulo define las clases base de recursos estáticos (`Resource`) utilizados en el juego Aethelstone para estructurar los datos del mundo, facciones, escenarios y la configuración inicial de la partida.

## Rutas y Clases Implementadas

### 1. FactionData
- **Ruta:** `res://data/models/faction_data.gd`
- **Clase:** `FactionData` (extiende `Resource`)
- **Campos:**
  - `id`: `String` (Identificador único de la facción)
  - `name`: `String` (Nombre visual)
  - `culture`: `String` (Cultura o trasfondo)
  - `description`: `String` (Descripción detallada multilínea)
- **Validación:** Requiere que `id` y `name` no estén vacíos.

### 2. TerritoryData
- **Ruta:** `res://data/models/territory_data.gd`
- **Clase:** `TerritoryData` (extiende `Resource`)
- **Campos:**
  - `id`: `String` (Identificador único del territorio)
  - `name`: `String` (Nombre del territorio)
  - `neighboring_territory_ids`: `Array[String]` (IDs de territorios adyacentes para el grafo del mapa)
- **Validación:** Requiere que `id` y `name` no estén vacíos.

### 3. ScenarioData
- **Ruta:** `res://data/models/scenario_data.gd`
- **Clase:** `ScenarioData` (extiende `Resource`)
- **Campos:**
  - `id`: `String` (Identificador del escenario)
  - `name`: `String` (Nombre del escenario o campaña)
  - `description`: `String` (Descripción y contexto histórico/jugable)
  - `available_faction_ids`: `Array[String]` (IDs de las facciones seleccionables en este escenario)
- **Validación:** Requiere `id`, `name` y que `available_faction_ids` no esté vacío.

### 4. GameSettings
- **Ruta:** `res://data/models/game_settings.gd`
- **Clase:** `GameSettings` (extiende `Resource`)
- **Campos:**
  - `difficulty`: `String` (Nivel de dificultad seleccionado, por defecto `"normal"`)
  - `selected_scenario_id`: `String` (ID del escenario elegido)
  - `selected_faction_id`: `String` (ID de la facción elegida por el jugador)
- **Validación:** Requiere que `difficulty`, `selected_scenario_id` y `selected_faction_id` estén definidos.

## Notas para Futuros Módulos
- **Ampliación de FactionData:** Se podrán añadir atributos de bonificaciones iniciales, relaciones diplomáticas base o recursos iniciales en submódulos de economía y diplomacia.
- **Ampliación de TerritoryData:** Se agregarán propiedades de terreno, recursos económicos, guarniciones militares y nodos de control.
- **Ampliación de ScenarioData:** Se podrán incluir condiciones de victoria/derrota personalizadas y eventos narrativos iniciales.
- **Persistencia:** Estos recursos `.tres` se cargarán mediante `ResourceLoader` o se gestionarán dinámicamente en el `GameState` durante la configuración de la partida.
