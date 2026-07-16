<div align="center">

# Casio A158WA-1 para Apple Watch

<img src="art/exports/face-master-2050x2510.png" width="300" alt="Carátula Casio A158WA-1 renderizada">

**Réplica de la carátula del Casio A158WA-1** (módulo 593, el clásico de acero)
para Apple Watch: app de watchOS en SwiftUI + arte vectorial en ultra alta resolución.

</div>

---

## Qué incluye

| | |
|---|---|
| **App de watchOS** (`CasioA158/`) | La carátula "viva": hora en 7 segmentos, día/fecha, luz de fondo al tocar y **complicaciones configurables**. Todo el dibujo es vectorial (SwiftUI `Path`), así que se ve nítida en cualquier tamaño de Watch. |
| **Arte vectorial** (`art/`) | SVG maestro paramétrico y PNGs hasta 4100×5020 px, con los tamaños nativos de cada Apple Watch. Para la carátula de Fotos o Clockology. |
| **Preview web** (`preview/`) | La misma carátula funcionando en el navegador, sin necesidad de Xcode. |

Los detalles del original están replicados a partir de las fotos de producto de
Casio: el anillo azul acero, la tipografía de `CASIO` / `ALARM CHRONO`, los
guiones rojos de los botones, el `Lithium` en cursiva dorada, el LCD
verde-grisáceo **con los segmentos apagados visibles de fondo**, la caja
`WATER RESIST` y el escudo `WR`.

> [!IMPORTANT]
> **watchOS no admite carátulas de terceros.** Apple no expone ninguna API para
> ello, así que lo más cercano —y lo que hacen todas las apps de este tipo— es
> una app a pantalla completa. watchOS **siempre** muestra su propia hora en la
> esquina superior derecha mientras hay una app abierta; es una regla de la
> plataforma y ninguna app puede ocultarla.

---

## Opción A — La app de watchOS

### Requisitos

- Un **Mac con Xcode** lo bastante reciente para el watchOS de tu reloj
  (ver [Solución de problemas](#solución-de-problemas) — es el error más común).
- iPhone emparejado con el Apple Watch (watchOS 9+, Series 4 en adelante).
- Un Apple ID. El gratuito sirve, con la limitación de los 7 días (más abajo).

### Pasos

1. Abre `CasioA158/CasioA158.xcodeproj` en Xcode.
2. Conecta el **iPhone por cable**. En iPhone y Apple Watch activa el **Modo de
   desarrollador**: Ajustes → Privacidad y seguridad → Modo de desarrollador
   (en el Watch aparece tras conectarlo la primera vez).
3. En Xcode: proyecto (icono azul) → target **CasioA158** → **Signing &
   Capabilities**. El proyecto viene con el Team y el Bundle ID del autor, así
   que **tienes que cambiar los dos** o la firma fallará:
   - En **Team**, elige tu Apple ID (*Add an Account…* si no aparece).
   - Cambia el **Bundle Identifier** por uno único tuyo, p. ej.
     `com.tunombre.CasioA158`.
4. Elige tu **Apple Watch** como destino en la barra superior.
5. **▶ Run** (⌘R). La primera vez, en el Watch: Ajustes → General → Gestión de
   dispositivos → confía en tu Apple ID.

### Que se comporte como carátula

En el Watch: **Ajustes → General → Volver al reloj** → busca **Casio A158** en la
lista → **Personalizado → Tras 1 hora**. Así, al bajar y subir la muñeca, sigues
viendo el Casio en vez de la carátula del sistema.

### Uso

| Gesto | Acción |
|---|---|
| Toque | Luz de fondo (verde azulada, como el LED del original) |
| Mantener pulsado | Abre los ajustes |

### Complicaciones configurables

Los dos slots del LCD que en el original muestran el día y la fecha son
configurables de forma independiente:

- **Slot central** — día de la semana, batería %, hora de una 2ª zona horaria,
  semana del año o vacío.
- **Slot derecho** — fecha, batería %, 2ª zona, semana o vacío.

Además: formato **12/24 h** (con indicador `PM` como el original), parpadeo de
los dos puntos, idioma de los días (`SU MO TU…` como el original o `DO LU MA…`),
offset de la 2ª zona (UTC−12 a UTC+14) e iconos de señal horaria y alarma.

En pantalla siempre activa (muñeca abajo) se ocultan los segundos, para no
mostrar datos desactualizados — igual que hacen las carátulas de Apple.

### Nota sobre el Apple ID gratuito

Con un Apple ID gratuito la firma **caduca a los 7 días**: la app deja de abrir y
hay que volver a darle ▶ Run (30 segundos). Con el Apple Developer Program
(99 USD/año) dura un año.

### Solución de problemas

<details>
<summary><b>«The developer disk image could not be mounted» / <code>kAMDMobileImageMounterPersonalizedBundleMissingVariantError</code></b></summary>

<br>

Tu **Xcode es más antiguo que el watchOS del reloj**. Para depurar en un
dispositivo real, Xcode le monta una *developer disk image* (DDI); desde iOS 17 /
watchOS 10 esas imágenes son "personalizadas" y Xcode debe encontrar dentro del
paquete la variante exacta de ese modelo y esa versión. Si el sistema del
dispositivo es más nuevo que tu Xcode, esa variante no existe y el montaje falla.

Para confirmarlo:

```bash
xcrun devicectl list devices     # ¿aparecen como "connected (no DDI)"?
xcodebuild -showsdks             # ¿qué watchOS soporta tu Xcode?
```

La solución es actualizar Xcode. Ojo con la cadena de dependencias, que es donde
mucha gente se atasca: **cada Xcode exige una versión mínima de macOS, y cada
macOS deja fuera Macs antiguos.** Si tu Mac ya no puede subir de macOS, se queda
clavado en un Xcode que quizá no alcance el watchOS de tu reloj — y entonces no
hay arreglo por software. En ese caso, usa la **Opción B**, que no necesita Xcode.

</details>

<details>
<summary><b>La app se abre pero al rato desaparece</b></summary>

<br>

Es la caducidad de los 7 días del Apple ID gratuito. Vuelve a darle ▶ Run.

</details>

---

## Opción B — Carátula de Fotos (sin Xcode)

Los PNG de `art/exports/` están renderizados a los tamaños **nativos exactos** de
cada Apple Watch:

| Archivo | Modelo |
|---|---|
| `face-series10-46mm-416x496.png` | Series 10 / 11, 46 mm |
| `face-series10-42mm-374x446.png` | Series 10 / 11, 42 mm |
| `face-ultra-49mm-410x502.png` | Ultra, 49 mm |
| `face-45mm-396x484.png` | Series 7/8/9, 45 mm |
| `face-44mm-368x448.png` | Series 4–6 / SE, 44 mm |
| `face-41mm-352x430.png` | Series 7/8/9, 41 mm |
| `face-40mm-324x394.png` | Series 4–6 / SE, 40 mm |
| `face-series10-46mm-2x…`, `…-3x…`, `face-2x…`, `face-3x…` | Versiones 2×/3× — más nitidez, porque Fotos recorta y reescala |
| `face-master-4100x5020.png` | Máster ultra HD (10×) |

Para saber tu tamaño: Watch → Ajustes → General → Información → Modelo. Ante la
duda, usa una versión 3×: Fotos la reescala sin perder nitidez.

1. Pasa la imagen al iPhone (AirDrop) y guárdala en Fotos.
2. App **Watch** en el iPhone → **Carátulas** → **Fotos** → elige la imagen.
3. Coloca la hora del sistema arriba o abajo. La imagen es estática (el LCD marca
   `10:58 50`, como la foto oficial de Casio); la hora real la pone watchOS.

También sirven de fondo en **Clockology** si quieres una versión animada sin
Xcode: `face-master-*` como fondo + capas de hora encima.

---

## Desarrollo

```bash
npm install        # instala sharp
npm run build      # regenera el SVG maestro y todos los PNG en art/exports/
npm run preview    # servidor en :8433 → /preview/index.html
```

El preview trae botones para probar 24 h, días en español, la luz y los iconos.

`art/casio-face.mjs` es la **única fuente de verdad** del dibujo (geometría de
los segmentos de 7 y 14 trazos, colores y layout). La app SwiftUI usa exactamente
las mismas coordenadas en `SegmentDisplay.swift` y `FaceView.swift`, así que
**un cambio de diseño hay que aplicarlo en los dos sitios**.

> [!NOTE]
> `sharp` está fijado a la 0.32.6 a propósito: es la última que funciona en
> Node 18.15. Si usas Node 18.17+ puedes subirla sin problema.

## Estructura

```
CasioA158/                    Proyecto Xcode (app watchOS)
  CasioA158WatchApp/
    CasioA158App.swift        Entrada de la app
    FaceView.swift            La carátula (layout 410×502, escala a cualquier Watch)
    SegmentDisplay.swift      Render vectorial de 7 y 14 segmentos (módulo 593)
    FaceModel.swift           Ajustes y contenido de los slots (complicaciones)
    SettingsView.swift        Pantalla de ajustes
art/
  casio-face.mjs              Generador SVG paramétrico (fuente de verdad)
  build.mjs                   Exportador de PNGs
  casio-a158wa-face.svg       SVG maestro (vector, resolución infinita)
  casio-a158wa-case.svg       Variante con caja de acero (WIP, el bisel necesita trabajo)
  exports/                    PNGs (ver tabla arriba) + appicon-1024.png
preview/index.html            Preview web en vivo
```

---

## Licencia y marcas

El **código** de este repositorio es MIT.

El diseño del A158WA, `CASIO`, `ALARM CHRONO` y `WR` son **marcas y propiedad
intelectual de Casio Computer Co., Ltd.** Este es un homenaje hecho por un fan,
sin relación ni respaldo de Casio, publicado para uso personal y con fines
educativos. No lo subas a la App Store ni lo vendas.
