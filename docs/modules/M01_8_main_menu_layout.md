# M01.8 — Layout Visual: Main Menu

**Escena:** `res://scenes/menus/MainMenu.tscn`  
**Módulo:** 1 — Núcleo y Arquitectura Base  
**Fecha de creación:** 2026-12-30  
**Estado:** ✅ Implementado — sin lógica de negocio conectada  
**Plataforma objetivo:** Android (portrait, 1080×1920 referencia)

---

## Descripción

Pantalla principal del juego construida íntegramente con nodos de UI de Godot
(`Control`, `MarginContainer`, `VBoxContainer`, `Label`, `Button`, `ColorRect`).
No contiene lógica de negocio ni conexiones de señales: es una capa puramente
visual y estructural que será cableada en el Módulo 2 (UI Logic).

La jerarquía está diseñada para:
- Adaptarse a cualquier resolución con anclajes `PRESET_FULL_RECT`.
- Respetar las **safe areas** de Android (notch, esquinas redondeadas, barra de
  navegación) mediante márgenes explícitos en `SafeAreaMargin`.
- Garantizar **zonas táctiles cómodas** (≥ 80 px de alto, ≥ 480 px de ancho)
  en cada botón, cumpliendo las guías de Material Design y Apple HIG.

---

## Jerarquía de nodos

```
MainMenu (Control)                          ← Raíz, full-rect, PRESET_FULL_RECT
│
├─ Background (ColorRect)                   ← Fondo sólido placeholder (#140F0A)
│                                              full-rect, mouse_filter=IGNORE
│
└─ SafeAreaMargin (MarginContainer)         ← Respeta safe areas Android
   │  margin_left/right: 48 px
   │  margin_top: 64 px  |  margin_bottom: 64 px
   │
   └─ ContentColumn (VBoxContainer)         ← Columna central, alignment=CENTER
      │  separation: 48 px
      │  size_flags: EXPAND_FILL (H y V)
      │
      ├─ LogoSection (VBoxContainer)        ← Bloque del logotipo, SHRINK_CENTER
      │  │  alignment: CENTER
      │  │
      │  ├─ LogoPlaceholder (Label)         ← Texto "AETHELSTONE", dorado, 52 px
      │  │    min_size: (0, 160)  |  H_ALIGN: CENTER  |  color: #F2CC66
      │  │
      │  └─ TaglinePlaceholder (Label)      ← "Conquista. Diplomacia. Leyenda."
      │       font_size: 20 px  |  color: #BFA680 (70%)
      │
      ├─ ButtonsSection (VBoxContainer)     ← Bloque de botones, SHRINK_CENTER
      │  │  separation: 16 px
      │  │
      │  ├─ BtnNuevaPartidaWrapper (MarginContainer)
      │  │  └─ BtnNuevaPartida (Button)     ← "Nueva Partida"
      │  │
      │  ├─ BtnContinuarPartidaWrapper (MarginContainer)
      │  │  └─ BtnContinuarPartida (Button) ← "Continuar Partida"
      │  │
      │  ├─ BtnOpcionesWrapper (MarginContainer)
      │  │  └─ BtnOpciones (Button)         ← "Opciones"
      │  │
      │  ├─ BtnCreditosWrapper (MarginContainer)
      │  │  └─ BtnCreditos (Button)         ← "Créditos"
      │  │
      │  └─ BtnSalirWrapper (MarginContainer)
      │     └─ BtnSalir (Button)            ← "Salir"
      │
      └─ VersionLabel (Label)               ← "v0.1.0-dev", alineado a la derecha
           font_size: 14 px  |  color: #807260 (70%)  |  SIZE_SHRINK_END
```

**Total de nodos: 19**

---

## Anclajes y layout responsivo

| Nodo | Preset de anclaje | Comportamiento |
|---|---|---|
| `MainMenu` (raíz) | `PRESET_FULL_RECT` | Ocupa el 100% del viewport en cualquier resolución |
| `Background` | `PRESET_FULL_RECT` | Fondo siempre a pantalla completa |
| `SafeAreaMargin` | `PRESET_FULL_RECT` | Contenedor de safe area, también a pantalla completa |
| `ContentColumn` | `SIZE_EXPAND_FILL` (H y V) | Rellena todo el espacio disponible dentro del margen |
| `LogoSection` | `SIZE_EXPAND_FILL` H / `SIZE_SHRINK_CENTER` V | Ancho completo, alto mínimo necesario, centrado |
| `ButtonsSection` | `SIZE_EXPAND_FILL` H / `SIZE_SHRINK_CENTER` V | Ancho completo, alto mínimo necesario, centrado |
| Cada `Button` | `SIZE_EXPAND_FILL` H / `SIZE_SHRINK_CENTER` V | Ancho 100% del contenedor, alto mínimo garantizado |
| `VersionLabel` | `SIZE_EXPAND_FILL` H / `SIZE_SHRINK_END` V | Se ancla al final (inferior) del ContentColumn |

El `VBoxContainer` raíz usa `alignment = CENTER` para centrar verticalmente el
bloque logo + botones en pantallas muy altas (tablets, plegables).

---

## Safe Areas Android

```
┌─────────────────────────────────────┐
│          ← 64 px top margin →       │  ← notch / status bar
│  ←48px→                    ←48px→  │  ← rounded corners
│                                     │
│         [LOGO + BUTTONS]            │
│                                     │
│          ← 64 px bot margin →       │  ← barra de navegación Android
└─────────────────────────────────────┘
```

Los márgenes se aplican como **theme constant overrides** en `SafeAreaMargin`,
lo que permite actualizarlos en runtime desde GDScript sin reconstruir la escena:

```gdscript
# Ejemplo para actualizar safe areas en runtime (Módulo 2+)
$SafeAreaMargin.add_theme_constant_override("margin_top",    DisplayServer.get_display_safe_area().position.y)
$SafeAreaMargin.add_theme_constant_override("margin_bottom", screen_h - DisplayServer.get_display_safe_area().end.y)
$SafeAreaMargin.add_theme_constant_override("margin_left",   DisplayServer.get_display_safe_area().position.x)
$SafeAreaMargin.add_theme_constant_override("margin_right",  screen_w - DisplayServer.get_display_safe_area().end.x)
```

---

## Tamaños táctiles mínimos

| Elemento | Ancho mínimo | Alto mínimo | Justificación |
|---|---|---|---|
| Botones de menú | 480 px | **80 px** | Material Design: 48 dp @ 240 dpi ≈ 9 mm físicos |
| Área de logotipo | — | 160 px | Espacio visual reservado para asset gráfico futuro |
| Separación entre botones | — | 16 px | Evita toques accidentales entre áreas táctiles |
| Margen lateral safe area | 48 px | — | Protege de esquinas redondeadas y notch lateral |
| Margen superior safe area | — | 64 px | Protege de notch superior y status bar |
| Margen inferior safe area | — | 64 px | Protege de barra de navegación Android |

> **Referencia:** Material Design 3 recomienda un mínimo de 48×48 dp para
> targets táctiles. A 240 dpi (densidad media Android) eso equivale a ~115 px.
> El valor de 80 px está calibrado para 160 dpi (baseline mdpi) que es la
> resolución de referencia de Godot, equivalente a ~12.7 mm físicos — cómodo
> para dedo adulto.

---

## Paleta de colores placeholder

| Elemento | Color hex | Uso |
|---|---|---|
| Fondo | `#140F0A` | Marrón muy oscuro, tono medieval |
| Título AETHELSTONE | `#F2CC66` | Dorado, identidad visual |
| Tagline | `#BFA680` al 70% | Crema apagado |
| Versión | `#807260` al 70% | Gris cálido discreto |
| Botones | Tema por defecto Godot | Placeholder — se personalizará con Theme en M2+ |

---

## Nodos placeholder vs definitivos

| Nodo | Estado actual | Reemplazar por |
|---|---|---|
| `Background` (ColorRect) | Placeholder de color | TextureRect con arte de fondo |
| `LogoPlaceholder` (Label) | Texto plano | TextureRect con imagen del logotipo |
| `TaglinePlaceholder` (Label) | Texto plano | Label con LabelSettings / Theme |
| `BtnNuevaPartida` etc. | Button sin estilo | Button con Theme personalizado medieval |
| `VersionLabel` | String hardcodeado | Texto dinámico desde ProjectSettings |

---

## Conexiones de señales pendientes (Módulo 2)

| Botón | Señal | Acción prevista |
|---|---|---|
| `BtnNuevaPartida` | `pressed` | Ir a escena de configuración de partida (GameSetup) |
| `BtnContinuarPartida` | `pressed` | Cargar partida guardada o deshabilitar si no existe |
| `BtnOpciones` | `pressed` | Abrir panel de opciones |
| `BtnCreditos` | `pressed` | Abrir pantalla de créditos |
| `BtnSalir` | `pressed` | `get_tree().quit()` |

---

## Validación

- **Errores estructurales:** 0
- **Errores en runtime headless (3s):** 0
- **Warnings en runtime:** Solo señales de `EventBus` sin consumir todavía
  (esperado — ningún sistema las conecta en esta fase)
- **Screenshot visual:** Generado y verificado — layout centrado, botones
  visibles y correctamente distribuidos en viewport 1280×720
