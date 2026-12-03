# Deklo

App para iPhone que ayuda a personas físicas en **RESICO** (México) a registrar sus cobros, calcular el ISR del mes y no olvidar el pago del día 17. Todos los datos se quedan en el teléfono.

> Deklo da una estimación. No sustituye la asesoría de un contador.

## Abrir el proyecto

1. Abre `Deklo.xcodeproj` con Xcode 16 o más reciente.
2. Selecciona el proyecto **Deklo** → target **Deklo** → pestaña **Signing & Capabilities** → elige tu equipo de Apple Developer en **Team**. Si el identificador `com.adrianc0d3.deklo` ya está ocupado, cámbialo.
3. Conecta tu iPhone, elígelo arriba como destino y presiona ▶︎ (Cmd+R).
4. Para correr las pruebas de cálculo: Cmd+U.

## Estructura

| Carpeta | Contenido |
| --- | --- |
| `Deklo/Modelos` | `Cobro` (SwiftData) y datos de ejemplo para las vistas previas |
| `Deklo/Fiscal` | Tablas RESICO y calculadora de ISR |
| `Deklo/Recursos/TablasRESICO.json` | Tasas y topes por año; se actualiza cada enero |
| `Deklo/Vistas` | Pantallas: Este mes, Agregar cobro, Historial, Año |
| `DekloTests` | Pruebas de los cálculos (Swift Testing) |

## Reglas que calcula (revisar con contador)

- ISR mensual = ingresos cobrados del mes × una sola tasa según el tramo (1.00% a 2.50%), sin deducciones.
- Se restan las retenciones de ISR que registres en cada cobro.
- Fecha límite: día 17 del mes siguiente.
- Tope anual: MXN 3.5 millones (2026) y MXN 5 millones (2027).

### Pendientes de confirmar

- Tasa de retención sugerida del 1.25% cuando cobras a una empresa (`AgregarCobroView.tasaRetencionSugerida`).
- Último tramo mensual de 2027: la fuente lo publica como "hasta $5,000,000"; se usó MXN 416,666.67 (5 millones ÷ 12) por coherencia con 2026.
- Reglas de operación de 2027 que el SAT aún debe publicar.

## Estado

Versión 0.1: registro de cobros, cálculo del mes, historial y avance contra el tope. Incluye recordatorio 3 días antes del 17. Incluye gráfica mensual y exportar PDF/CSV. Faltan suscripción y la versión de Mac.
