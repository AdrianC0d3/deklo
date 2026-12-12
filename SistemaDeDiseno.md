# Sistema de diseño de Deklo

Deklo debe sentirse **confiable, moderna y tranquila**: tu ISR en orden, sin estrés.
Todo el código vive en `Deklo/Diseno` y los colores en `Deklo/Assets.xcassets/Deklo`.
Las propuestas visuales están en el lienzo «Deklo · Propuestas de diseño».

## Color: Petróleo

Cada color tiene versión clara y oscura en el catálogo de assets. Xcode genera su nombre
en Swift, así que se usan como `Color.fondo` o `.foregroundStyle(Color.textoSecundario)`.

| Nombre | Claro | Oscuro | Uso |
| --- | --- | --- | --- |
| `principal` (AccentColor) | `#136B7F` | `#5CC8DE` | Botones, enlaces, pestaña activa, gráficas |
| `sobrePrincipal` | `#FFFFFF` | `#091216` | Texto o ícono encima del principal |
| `principalSuave` | `#DCEEF2` | `#12333D` | Fondo de avatares e íconos |
| `fondo` | `#F2F6F7` | `#091216` | Fondo de pantallas |
| `superficie` | `#FFFFFF` | `#132026` | Filas y tarjetas |
| `texto` | `#0F2129` | `#E9F2F4` | Texto principal |
| `textoSecundario` | `#55676F` | `#93A7AF` | Fechas, notas, encabezados |
| `linea` | `#DFE7EA` | `#22343C` | Separadores y fondo de barras |
| `tarjeta` | `#0F4C5C` | `#10394A` | Tarjeta del ISR a pagar |
| `tarjetaTexto` / `tarjetaTextoSecundario` | `#FFFFFF` / `#CDE7EE` | `#FFFFFF` / `#A9DCE8` | Texto en la tarjeta |
| `durazno` / `duraznoTexto` | `#FFD9C2` / `#6B2A06` | `#F6B48F` / `#3A1606` | Solo la fecha límite |
| `aviso` / `avisoSuave` | `#9A3F0C` / `#FDE7DA` | `#F4A877` / `#3B2316` | Avisos que no son error |
| `peligro` | `#B42318` | `#FF8A80` | Cerca del tope, errores |
| `grafica` | `#136B7F` | `#2E9BB3` | Barra del tope anual y barra del mes actual en «Año» |
| `graficaAnterior` | `#136B7F` al 40 % | `#2E9BB3` al 40 % | Barras de meses anteriores en «Año» |

Reglas:
- El durazno es el único color cálido y se reserva para la fecha límite. Si aparece en todos lados, pierde fuerza.
- Nada de verdes neón, dorados ni degradados: Deklo no debe parecer una app de apuestas.
- Todo texto cumple contraste 4.5:1 en claro y en oscuro.
- En modo oscuro las gráficas usan petróleo medio, no el cian del principal, para que no brillen de más.

## Tipografía: Inter

`Font.deklo(_:)` da cada estilo. Todos crecen con el tamaño de letra que elige el usuario.
Los archivos están en `Deklo/Recursos/Fuentes` (Inter 4.1: Regular, Medium, SemiBold, Bold y ExtraBold,
con su licencia SIL Open Font License, que permite incluirla en la app). Se registran al abrir la app;
si faltaran, se usa la fuente del sistema con el mismo tamaño.

Los títulos de la barra de navegación se ponen en Inter desde `DelegadoApp` (en `didFinishLaunching`).
No los muevas al `init` de la App: ahí iOS pierde el color de acento y todo se vuelve azul.

| Estilo | Tamaño base | Peso | Uso |
| --- | --- | --- | --- |
| `.cifraGrande` | 48 | Bold | El ISR a pagar |
| `.titulo` | 22 | Bold | Títulos de tarjeta, porcentaje del tope |
| `.cuerpo` | 17 | Regular | Texto de filas (es el estilo por defecto) |
| `.cuerpoFuerte` | 17 | SemiBold | Montos en filas |
| `.subtitulo` | 15 | Medium | Etiquetas sobre cifras |
| `.nota` | 13 | Regular | Fechas, pies de sección |
| `.etiqueta` | 13 | SemiBold | Encabezados de sección, la etiqueta de fecha |

Las cifras llevan `.monospacedDigit()` para que no bailen al cambiar.

## Espacio y forma

- Espacios (`Espacio`): 4, 8, 12, 16, 24, 32.
- Radios (`Radio`): 12 chico, 20 medio, 24 grande.

## Componentes (`Deklo/Diseno/Componentes.swift`)

| Componente | Para qué |
| --- | --- |
| `.estiloDeklo()` | Fondo y letra de una List o un Form |
| `.filasDeklo()` | Fondo de las filas de una Section |
| `EncabezadoSeccion`, `PieSeccion` | Títulos y notas de sección |
| `FilaDato` | Dato y cantidad en una fila |
| `TarjetaISR` | La cifra protagonista con su fecha límite |
| `EtiquetaFecha` | Etiqueta durazno con «Vence el… · faltan N días» |
| `FilaCobro`, `AvatarCliente` | Un cobro con las iniciales del cliente |
| `BarraAvance` | Avance contra el tope anual (rojo en alerta) |

## Ícono

Recibo blanco con borde dentado y «dk.» en Inter ExtraBold, con el punto en durazno,
sobre petróleo `#0F4C5C`. Versiones clara, oscura y tintada en `AppIcon.appiconset`.
Para volver a dibujarlas:

```bash
swift Herramientas/GenerarIcono.swift Deklo/Recursos/Fuentes/Inter-ExtraBold.ttf Deklo/Assets.xcassets/AppIcon.appiconset
```

## Botones

- El botón + de «Este mes» usa el color `tarjeta`: iOS pone su ícono en blanco, y sobre el
  petróleo claro del modo oscuro no se leería.

## Revisar en el simulador

En la versión de desarrollo, abre la app con el argumento `-capturas` para ver las
funciones Pro con datos de ejemplo (Xcode: Product › Scheme › Edit Scheme › Run › Arguments).
Ese modo no existe en la versión que se publica.
