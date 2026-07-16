# Casio A158WA-1 para Apple Watch

Réplica fiel de la carátula del **Casio A158WA-1** (módulo 593, el clásico de acero)
construida como:

1. **App de watchOS** (`CasioA158/`) — la carátula "viva": hora en 7 segmentos,
   día/fecha, luz de fondo al tocar, y **complicaciones configurables** en el LCD.
   Todo el dibujo es vectorial (SwiftUI `Path`), así que se ve perfecta en
   cualquier tamaño de Apple Watch, en ultra alta resolución.
2. **Arte vectorial y PNGs en ultra alta resolución** (`art/`) — SVG maestro y
   exportaciones hasta 4100×5020 px, más los tamaños nativos de cada Apple Watch,
   para usar como carátula de Fotos o en Clockology.
3. **Preview web en vivo** (`preview/index.html`) — la misma carátula funcionando
   en el navegador.

> **Importante:** Apple no permite instalar carátulas de terceros "reales" en
> watchOS. La forma más cercana (y la que usan todas las apps de carátulas) es
> una app que ocupa toda la pantalla. watchOS siempre muestra su propia hora en
> la esquina superior derecha cuando hay una app abierta; es una regla de la
> plataforma y ninguna app puede ocultarla.

---

## ⚠️ Antes de empezar: esta iMac no puede instalar la app

Comprobado el 2026-07-16 en esta máquina:

| | |
|---|---|
| iMac | **iMac18,3** (27", 2017), Intel — macOS **13.7.8 Ventura** (su última versión posible) |
| Xcode | **15.2** → SDK máximo **watchOS 10.2 / iOS 17.2** |
| iPhone 16 Pro Max | **iOS 26.5.2** |
| Apple Watch Series 10 | **watchOS 26.5** |

Xcode 15.2 es de diciembre de 2023 y no conoce watchOS 26, por eso falla al
montar la *developer disk image* (`kAMDMobileImageMounterPersonalizedBundleMissingVariantError`).
No se arregla con ajustes: haría falta Xcode 16+ → que pide macOS 14.5+ → que no
soporta esta iMac de 2017 (Sonoma dejó fuera los iMac anteriores a 2019).

**Por eso, en esta Mac la vía real es la Opción B (carátula de Fotos), que no
necesita Xcode y ya está lista.** La Opción A queda documentada para cuando
tengas acceso a un Mac con Apple Silicon y Xcode reciente: el proyecto compila
tal cual, solo hay que abrirlo y darle ▶.

---

## Opción A — La app (requiere un Mac más reciente)

### Requisitos

- Un Mac con **macOS 15+ y Xcode 26** (no esta iMac — ver arriba).
- iPhone emparejado con tu Apple Watch (watchOS 9 o superior, Series 4 en adelante).
- Un Apple ID (el gratuito sirve; ver nota abajo).

### Pasos

1. Abre `CasioA158/CasioA158.xcodeproj` en Xcode (doble clic).
2. Conecta el **iPhone por cable** a la Mac. En iPhone y Apple Watch activa el
   **Modo de desarrollador**: Ajustes → Privacidad y seguridad → Modo de
   desarrollador (en el Watch aparece después de conectar la primera vez).
3. En Xcode, selecciona el proyecto (icono azul) → target **CasioA158** →
   pestaña **Signing & Capabilities**:
   - En **Team**, elige tu Apple ID (si no aparece: *Add an Account…* e inicia
     sesión con tu Apple ID).
   - Si Xcode se queja del bundle identifier, cámbialo por algo único, p. ej.
     `com.monillo007.CasioA158`.
4. En la barra superior, elige como destino tu **Apple Watch** (aparece como
   "Apple Watch de … (via iPhone)").
5. Pulsa **▶ Run** (⌘R). La primera vez el Watch pedirá confiar en el
   desarrollador: Watch → Ajustes → General → Gestión de disp. → confía en tu
   Apple ID.

### Que se comporte como carátula

- En el Watch: **Ajustes → General → Volver al reloj** → baja hasta la lista de
  apps → **Casio A158** → elige **Personalizado → Tras 1 hora**. Así, al bajar
  la muñeca y volverla a subir, seguirás viendo el Casio (hasta 1 hora entre
  interacciones).
- Sugerencia: añade la app al Dock o como complicación de acceso rápido para
  abrirla con un toque.

### Uso

| Gesto | Acción |
|---|---|
| Toque | Luz de fondo (verde azulada, como el LED del original) |
| Mantener pulsado | Abre los **Ajustes** de la carátula |

### Complicaciones configurables (en Ajustes)

- **Slot central** (donde el original muestra el día): día de la semana,
  batería %, hora de una 2ª zona horaria, semana del año o vacío.
- **Slot derecho** (donde el original muestra la fecha): fecha, batería %,
  2ª zona, semana o vacío.
- Formato **12/24 h** (con indicador PM como el original), parpadeo de los dos
  puntos, idioma de los días (inglés `SU MO TU…` como el original, o español
  `DO LU MA…`), offset de la 2ª zona (UTC−12 a UTC+14) e iconos de señal
  horaria y alarma.
- En pantalla siempre activa (muñeca abajo) se ocultan los segundos para no
  mostrar datos desactualizados, igual que hacen las carátulas de Apple.

### Nota sobre el Apple ID gratuito

Con un Apple ID gratuito la firma caduca a los **7 días**: la app deja de abrir
y hay que volver a darle ▶ Run desde Xcode (30 segundos). Con una cuenta del
Apple Developer Program (99 USD/año) dura 1 año.

---

## Opción B — Carátula de Fotos (sin Xcode) ← la vía para esta Mac

Los PNG de `art/exports/` están renderizados a los tamaños **nativos exactos**
de cada Apple Watch:

| Archivo | Modelo |
|---|---|
| **`face-series10-46mm-416x496.png`** | **Series 10 46 mm ← el tuyo** |
| `face-series10-42mm-374x446.png` | Series 10 42 mm |
| `face-series10-46mm-2x-832x992.png`, `…-3x-1248x1488.png` | Series 10 46 mm en 2×/3× (más nitidez al recortar) |
| `face-ultra-49mm-410x502.png` | Ultra 49 mm |
| `face-45mm-396x484.png` | Series 7/8/9 45 mm |
| `face-44mm-368x448.png` | Series 4–6 / SE 44 mm |
| `face-41mm-352x430.png` | Series 7/8/9 41 mm |
| `face-40mm-324x394.png` | Series 4–6 / SE 40 mm |
| `face-2x-820x1004.png`, `face-3x-1230x1506.png` | 2×/3× genéricos |
| `face-master-4100x5020.png` | máster ultra HD 10× |

Si no sabes si tu Series 10 es de 42 o 46 mm: Watch → Ajustes → General →
Información → Modelo. Ante la duda usa el de 46 mm en 3×; Fotos lo reescala.

1. Pásate la imagen al iPhone (AirDrop) y guárdala en Fotos.
2. App **Watch** en el iPhone → **Carátulas** → **Fotos** → elige la imagen.
3. Coloca la hora de Apple arriba o abajo (la imagen es estática: el LCD marca
   10:58 50 como en la foto oficial de Casio; la hora real la pone watchOS).

También sirven como fondo en **Clockology** si quieres montar la versión
animada sin Xcode (`face-master-*` como fondo + capas de hora encima).

---

## Regenerar el arte

```bash
npm install          # una vez (usa sharp)
node art/build.mjs   # regenera SVG + todos los PNG en art/exports/
```

Preview en vivo: `python3 -m http.server 8433` y abre
`http://localhost:8433/preview/index.html` (botones para 24 h, días en español,
luz, iconos).

El archivo `art/casio-face.mjs` es la única fuente de verdad del dibujo
(geometría de los 7/14 segmentos, colores y layout); la app SwiftUI usa
exactamente las mismas coordenadas (`SegmentDisplay.swift` / `FaceView.swift`).

---

## Estructura

```
CasioA158/                    Proyecto Xcode (app watchOS)
  CasioA158.xcodeproj
  CasioA158WatchApp/
    CasioA158App.swift        Entrada de la app
    FaceView.swift            La carátula (layout 410×502, escala a cualquier Watch)
    SegmentDisplay.swift      Render vectorial de 7 y 14 segmentos (módulo 593)
    FaceModel.swift           Ajustes + contenido de los slots (complicaciones)
    SettingsView.swift        Pantalla de ajustes
art/
  casio-face.mjs              Generador SVG paramétrico (fuente de verdad)
  build.mjs                   Exportador de PNGs
  casio-a158wa-face.svg       SVG maestro (vector, resolución infinita)
  casio-a158wa-case.svg       Versión con caja de acero octogonal
  exports/                    PNGs (ver tabla arriba) + appicon-1024.png
preview/index.html            Preview web en vivo
```

*Réplica para uso personal. "CASIO" y el diseño del A158WA son marcas de
Casio Computer Co., Ltd.*
