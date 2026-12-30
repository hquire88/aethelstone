# M01.9 — Visuals del Fondo: Templo de Eldervale y Cristal Aethelstone

**Escena modificada:** `res://scenes/menus/MainMenu.tscn`  
**Script de animación:** `res://scenes/menus/main_menu_bg_animator.gd`  
**Módulo:** 1 — Núcleo y Arquitectura Base  
**Fecha de creación:** 2026-12-30  
**Estado:** ✅ Implementado con placeholders — listo para sustitución de assets

---

## Descripción

Composición visual por capas del fondo del Menú Principal. Implementada con
nodos `Node2D` + `Polygon2D` (geometría pura, sin texturas) para garantizar
color real en cualquier dispositivo Android sin dependencias de assets externos.
Las animaciones se ejecutan con `Tween` en bucle infinito — sin `AnimationPlayer`,
sin shaders, sin partículas — optimizadas para GPU móvil (mínimo coste por frame).

**Viewport de referencia:** 1280 × 720 px  
**Stretch mode:** `canvas_items / expand` → escala automática a cualquier resolución Android

---

## Arquitectura de capas (z-order de fondo a frente)

```
MainMenu (Control) — raíz full-rect
│
├─ [0] Background (ColorRect)           ← z=0 — fondo sólido #140F0A
│
├─ [1] BgSceneLayer (Node2D)            ← z=1 — TODAS las capas visuales
│   │   script: main_menu_bg_animator.gd
│   │
│   ├─ TempleLayer (Node2D)             ← z=1a — silueta del templo Eldervale
│   │   └─ TemplePlaceholder (Polygon2D)   forma: polígono de templo con torres
│   │
│   ├─ FogLayer (Node2D)                ← z=1b — niebla de profundidad
│   │   └─ FogPlaceholder (Polygon2D)      forma: rectángulo semitransparente
│   │
│   ├─ CrystalLayer (Node2D)            ← z=1c — cristal Aethelstone flotante
│   │   └─ CrystalPivot (Node2D)           pivote de rotación y levitación
│   │       ├─ CrystalGlow (Polygon2D)     halo exterior muy transparente
│   │       └─ CrystalPlaceholder (Polygon2D)  cristal principal (diamante)
│   │
│   └─ RunesLayer (Node2D)              ← z=1d — runas luminosas pulsantes
│       ├─ RuneNW (Polygon2D)              octágono dorado, arco superior NW
│       ├─ RuneN  (Polygon2D)              octágono dorado, arco superior N
│       ├─ RuneNE (Polygon2D)              octágono dorado, arco superior NE
│       └─ RuneW  (Polygon2D)              octágono dorado, lateral W
│
└─ [2] SafeAreaMargin (MarginContainer) ← z=2 — UI encima de todo
    └─ ContentColumn (VBoxContainer)
        ├─ LogoSection (logo + tagline)
        ├─ ButtonsSection (5 botones)
        └─ VersionLabel
```

**Total nodos añadidos:** 16 (1 Node2D raíz + 4 capas + 11 polígonos)  
**Total nodos en escena:** 32

---

## Posicionamiento de capas (viewport 1280×720)

| Capa | Posición X | Posición Y | Zona visual | Descripción |
|---|---|---|---|---|
| `TempleLayer` | 640 (centro) | 650 | Tercio inferior | Silueta de templo con dos torres y pico central |
| `FogLayer` | 640 (centro) | 430 | Zona media | Banda horizontal semitransparente 1280×60 px |
| `CrystalLayer` | 640 (centro) | 95 | Zona superior | Cristal encima del logo, no lo tapa |
| `RunesLayer` | 640 (centro) | 95 | Arco superior | Runas en semicírculo superior alrededor del cristal |

### Distribución de runas (radio 90 px desde el cristal)

| Runa | Ángulo | Posición relativa | Alpha |
|---|---|---|---|
| `RuneN` | 270° | Directamente encima | 1.00 |
| `RuneNW` | 210° | Arriba-izquierda | 0.88 |
| `RuneNE` | 330° | Arriba-derecha | 0.88 |
| `RuneW` | 180° | Lateral izquierdo | 0.80 |

---

## Paleta de colores placeholder

| Elemento | Color RGBA | Descripción |
|---|---|---|
| Templo | `Color(0.10, 0.13, 0.22, 0.82)` | Azul pizarra oscuro, silueta medieval |
| Niebla | `Color(0.20, 0.14, 0.30, 0.22)` | Púrpura muy suave, casi invisible |
| Cristal (halo) | `Color(0.38, 0.65, 1.00, 0.12)` | Azul eléctrico, muy transparente |
| Cristal (cuerpo) | `Color(0.55, 0.82, 0.98, 0.90)` | Azul hielo brillante |
| Runas | `Color(0.90, 0.72, 0.28, 0.70)` | Dorado ámbar, semitransparente |

---

## Animaciones configuradas

Todas las animaciones están implementadas en
[`res://scenes/menus/main_menu_bg_animator.gd`](res://scenes/menus/main_menu_bg_animator.gd)
usando `Tween` en bucle infinito. Se arrancan en `_ready()` del nodo `BgSceneLayer`.

### Animación 1 — `crystal_rotate` (rotación del cristal)

| Parámetro | Valor |
|---|---|
| Nodo animado | `CrystalLayer/CrystalPivot` |
| Propiedad | `rotation` |
| Rango | 0 → TAU (vuelta completa) |
| Duración | **18 segundos** por vuelta |
| Curva | `EASE_IN_OUT / TRANS_SINE` |
| Loop | Infinito |
| Coste GPU | Mínimo — solo transform 2D |

### Animación 2 — `crystal_float` (levitación sinusoidal)

| Parámetro | Valor |
|---|---|
| Nodo animado | `CrystalLayer/CrystalPivot` |
| Propiedad | `position:y` |
| Rango | 0 → −22 px → 0 (ping-pong) |
| Duración ciclo | **4 segundos** (2s subida + 2s bajada) |
| Curva | `EASE_IN_OUT / TRANS_SINE` |
| Loop | Infinito |
| Coste GPU | Mínimo — solo transform 2D |

### Animación 3 — `runes_pulse` (pulso de runas)

Cada runa tiene **dos Tweens independientes** (opacidad + escala) con desfase
de fase para que no pulsen sincronizadas:

| Runa | Desfase de fase | Alpha mín→máx | Escala base | Escala pico |
|---|---|---|---|---|
| `RuneNW` | 0.00 s | 0.25 → 1.00 | 0.85 | 0.97 |
| `RuneN` | 0.65 s | 0.25 → 1.00 | 0.90 | 1.02 |
| `RuneNE` | 1.30 s | 0.25 → 1.00 | 0.95 | 1.07 |
| `RuneW` | 1.95 s | 0.25 → 1.00 | 1.00 | 1.12 |

| Parámetro | Valor |
|---|---|
| Duración medio ciclo | **1.3 s** (sube + baja = 2.6 s total) |
| Curva | `EASE_IN_OUT / TRANS_SINE` |
| Loop | Infinito |
| Coste GPU | Mínimo — solo modulate + scale 2D |

---

## Decisiones de optimización para GPU móvil Android

| Decisión | Alternativa descartada | Razón |
|---|---|---|
| `Polygon2D` con color sólido | `Sprite2D` + textura PNG | Sin lectura de textura en GPU, sin atlas, sin VRAM |
| `Tween` en script | `AnimationPlayer` con tracks | Sin overhead de AnimationMixer, sin rutas de nodo frágiles |
| Sin partículas | `GPUParticles2D` para el brillo | Las partículas tienen coste de fill rate alto en móvil |
| Sin shaders | Shader de glow/fresnel | Mobile renderer tiene restricciones; los shaders custom añaden coste de compilación |
| Loop `TRANS_SINE` | Keyframes bezier manuales | Mismo resultado visual, cero overhead de interpolación custom |
| 4 runas pequeñas (r=9 px) | 8–12 runas más grandes | Menos draw calls, menos vértices, misma lectura visual |
| Rotación en `CrystalPivot` | Rotación en `CrystalPlaceholder` | El pivote agrupa cristal + halo, una sola transformación |

---

## Requisitos de sprites finales para el artista

Cuando los assets gráficos estén listos, sustituir cada `Polygon2D` placeholder
por un `Sprite2D` o `TextureRect` con la textura correspondiente. Los nodos de
animación (`CrystalPivot`, `RunesLayer`) **no cambian** — solo se reemplaza el
nodo visual hoja.

### Sprite 1 — Templo de Eldervale (`TemplePlaceholder`)

| Atributo | Especificación |
|---|---|
| Nodo destino | `TempleLayer/TemplePlaceholder` |
| Tipo sustituto | `Sprite2D` (centered=true) |
| Resolución recomendada | **1040 × 300 px** (proporción 3.5:1) |
| Formato | PNG con canal alpha |
| Contenido | Silueta oscura de templo medieval con dos torres laterales, pico central, arcos góticos. Estilo: silhouette art, tonos azul-pizarra oscuro con ligero borde luminoso en la cima |
| Alpha | Semitransparente en bordes superiores para fundir con el cielo |
| Posición en escena | Centrado en X=640, Y=650 |

### Sprite 2 — Niebla (`FogPlaceholder`)

| Atributo | Especificación |
|---|---|
| Nodo destino | `FogLayer/FogPlaceholder` |
| Tipo sustituto | `Sprite2D` (centered=true) |
| Resolución recomendada | **1280 × 120 px** |
| Formato | PNG con canal alpha |
| Contenido | Banda de niebla horizontal, gradiente de transparencia en bordes superior e inferior. Tonos púrpura-gris oscuro |
| Alpha | 0 en bordes, ~0.4 en centro |
| Posición en escena | Centrado en X=640, Y=430 |

### Sprite 3 — Cristal Aethelstone (`CrystalPlaceholder`)

| Atributo | Especificación |
|---|---|
| Nodo destino | `CrystalLayer/CrystalPivot/CrystalPlaceholder` |
| Tipo sustituto | `Sprite2D` (centered=true) |
| Resolución recomendada | **128 × 160 px** (con padding transparente para el halo) |
| Formato | PNG con canal alpha |
| Contenido | Gema/cristal facetado en forma de diamante vertical. Colores: azul hielo (#8CD4FA) con reflejos blancos internos y borde luminoso. Estilo: fantasy gem, facetas visibles, brillo interno |
| Halo | Incluir halo difuso en la propia textura (reemplaza `CrystalGlow`) |
| Posición en escena | Centrado en X=640, Y=95 — rota continuamente |
| Nota de animación | El sprite rotará 360° en 18 s. Diseñar con simetría radial para que la rotación sea natural |

### Sprite 4 — Runas luminosas (`RuneNW`, `RuneN`, `RuneNE`, `RuneW`)

| Atributo | Especificación |
|---|---|
| Nodo destino | `RunesLayer/Rune*` (4 nodos) |
| Tipo sustituto | `Sprite2D` (centered=true) |
| Resolución recomendada | **48 × 48 px** cada runa |
| Formato | PNG con canal alpha |
| Contenido | Símbolo rúnico anglosajón / nórdico. Líneas finas sobre fondo transparente. Color base: dorado ámbar (#E6B847). Brillo en el trazo |
| Variantes | 4 diseños distintos (una por runa) o 1 diseño rotado |
| Nota de animación | El alpha pulsa entre 0.25 y 1.0. Diseñar para que se vea bien en ambos extremos de opacidad |

---

## Notas de integración futura

- **Fondo artístico completo:** Cuando exista un arte de fondo pintado (templo + cielo + atmósfera), reemplazar `Background` (ColorRect) por un `TextureRect` full-rect y hacer `TempleLayer` + `FogLayer` transparentes o eliminarlos.
- **Partículas de polvo mágico:** Añadir `GPUParticles2D` como hijo de `CrystalLayer` solo cuando el rendimiento en el dispositivo objetivo lo permita (medir con el profiler de Godot en Android).
- **Audio ambiental:** Añadir `AudioStreamPlayer` como hijo de `BgSceneLayer` con loop de música de menú.
- **Transición de entrada:** Animar `BgSceneLayer.modulate.a` de 0→1 al entrar a la escena (fade-in de 0.8 s) desde el script de lógica del menú (Módulo 2).
