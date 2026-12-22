# Conciliación financiera | Power Query

> **Proyecto de análisis financiero y control operativo**  
> **Tecnologías:** Excel · Power Query · Power BI (capa de visualización prevista)  
> **Próximas etapas:** Python reproducible · agente de IA

## 1. La historia: del registro transaccional al control financiero

Una operación aprobada no necesariamente significa que el dinero ya fue liquidado. Para el área financiera, la diferencia entre lo que se aprobó, lo que se liquidó y lo que todavía no encuentra correspondencia representa exposición, trabajo de investigación y riesgo de errores en el cierre.

Este proyecto nació para responder una pregunta concreta:

**¿Podemos demostrar, registro por registro y en términos monetarios, qué operaciones aprobadas encontraron su liquidación, cuáles siguen pendientes y qué movimientos requieren investigación?**

El trabajo utiliza dos fuentes transaccionales —operaciones y liquidaciones— y construye un proceso de preparación, validación, cruce y clasificación. El objetivo no es solamente producir un total: es dejar evidencia del resultado y facilitar que los casos pendientes puedan rastrearse.

![Flujo del proyecto](assets/01_flujo_proyecto.png)

## 2. Preguntas de negocio que responde

| Pregunta de negocio | Qué permite decidir |
|---|---|
| ¿Cuántas operaciones fueron aprobadas? | Dimensionar el universo que debe controlarse. |
| ¿Cuántas operaciones aprobadas encontraron una liquidación 1:1? | Medir el resultado efectivo de la conciliación. |
| ¿Cuántas operaciones aprobadas continúan sin liquidación? | Priorizar la investigación de valores pendientes. |
| ¿Cuál es el importe asociado a las operaciones pendientes? | Cuantificar la exposición financiera pendiente de aclaración. |
| ¿Qué registros presentan coincidencias múltiples o duplicidades? | Separar los casos ambiguos que no deben resolverse automáticamente. |
| ¿Cuántas liquidaciones no encontraron una operación? | Detectar movimientos que necesitan trazabilidad y análisis. |
| ¿Cuál es la tasa de conciliación por cantidad y por importe? | Evaluar el proceso desde una perspectiva operativa y financiera. |

## 3. Cómo se construyó el proceso en Power Query

### Etapa 1 — Protección y preparación de las fuentes

Se parte de dos conjuntos de datos independientes:

- **Operaciones:** movimientos originados en el sistema transaccional.
- **Liquidaciones:** movimientos reportados para el proceso de liquidación.

Los archivos originales se conservan como fuentes. La transformación se trabaja sobre consultas, evitando modificar directamente los datos de origen.

### Etapa 2 — Normalización

Se estableció una capa de normalización para cada fuente:

- `Operacoes_Normalizadas`
- `Liquidacoes_Normalizadas`

El propósito es alinear los campos necesarios para comparar ambas bases: tipos de datos, fechas, identificadores, campos de tarjeta e importes. Esta capa separa la preparación de datos de las reglas de conciliación y facilita reproducir el proceso.

### Etapa 3 — Calidad de datos

Antes de interpretar las diferencias, se revisa la calidad de los campos que intervienen en el cruce. El control considera, entre otros aspectos:

- valores nulos y errores;
- consistencia de tipos y formatos;
- duplicidades en identificadores;
- registros con más de una coincidencia potencial.

**Decisión metodológica:** un código de autorización repetido no se considera suficiente para afirmar que dos registros representan la misma transacción. Los casos ambiguos se conservan para revisión, en lugar de forzar una coincidencia.

### Etapa 4 — Cruce entre operaciones y liquidaciones

El cruce utiliza una **clave compuesta** construida con los campos disponibles en ambas fuentes:

- `COD_AUTORIZACAO`
- `BIN_CARTAO`
- `FINAL_CARTAO`
- `DATA_OPERACAO` (fecha de compra/operación)
- importe bruto de la operación (`VALOR_OPERACAO_BRUTO` / campo equivalente normalizado)

La lógica compara los atributos en conjunto. Esto reduce el riesgo de emparejar movimientos diferentes que compartan únicamente el código de autorización.

![Lógica del cruce](assets/02_logica_cruce.png)

### Etapa 5 — Clasificación de resultados

El proceso separa los resultados en grupos que tienen significado operativo:

1. **Conciliadas 1:1:** una operación encuentra una única liquidación correspondiente.
2. **Operaciones pendientes:** operaciones aprobadas que no encuentran liquidación asociada.
3. **Excepciones:** casos con coincidencias múltiples o duplicidades que necesitan análisis.
4. **Liquidaciones sin operación:** registros de liquidación para los que no se encuentra una operación correspondiente.

La separación es importante: una coincidencia ambigua no debe contarse como conciliación exitosa, y una liquidación sin operación no debe desaparecer del análisis.

## 4. Resultados observados en el archivo de trabajo

Los siguientes valores proceden de la hoja de indicadores del archivo entregado `Proyecto_Conciliacion_Financiera.xlsx`. Los importes están expresados en reales brasileños (BRL).

| Indicador | Resultado |
|---|---:|
| Operaciones aprobadas | 50.930 |
| Operaciones conciliadas 1:1 | 31.500 |
| Operaciones pendientes | 18.930 |
| Operaciones en excepción | 500 |
| Valor total aprobado | R$ 25.296.865,39 |
| Valor conciliado 1:1 | R$ 15.689.641,54 |
| Valor pendiente | R$ 9.376.841,89 |
| Valor en excepción | R$ 230.381,96 |
| Liquidaciones sin operación | 7.500 |
| Valor bruto de liquidaciones sin operación | R$ 4.035.525,06 |
| Tasas de liquidaciones sin operación | R$ 88.933,71 |
| Valor líquido de liquidaciones sin operación | R$ 3.946.591,35 |

**Tasa de conciliación por cantidad:** 61,85%  
**Tasa de conciliación financiera:** 62,02%

![Resultados operativos](assets/03_resultados_operativos.png)

> **Lectura ejecutiva:** el archivo registra 18.930 operaciones aprobadas pendientes, asociadas a R$ 9,38 millones. Además, identifica 7.500 liquidaciones sin operación correspondiente por un valor bruto aproximado de R$ 4,04 millones. Son dos universos distintos de investigación y deben analizarse por separado.

### Nota sobre el alcance de las cifras

Los indicadores anteriores son los valores exportados en el libro de trabajo adjunto. Las hojas de detalle permiten observar registros pendientes y listados de duplicidades, pero el archivo no contiene el código M completo ni el archivo PBIX. Por eso, este README documenta el método y los resultados disponibles, sin presentar el Excel como si fuera el código fuente íntegro de Power Query.

## 5. Qué valor aporta al negocio

- **Visibilidad financiera:** convierte diferencias entre fuentes en importes cuantificables.
- **Control operativo:** distingue conciliaciones válidas de pendientes y excepciones.
- **Trazabilidad:** permite volver al detalle de los registros que requieren investigación.
- **Calidad de decisión:** evita ocultar duplicidades o resolver automáticamente casos ambiguos.
- **Reproducibilidad:** define reglas explícitas que pueden implementarse en otra tecnología y compararse contra una referencia común.

## 6. Próxima etapa: replicar el proceso en Python

La siguiente fase consiste en reconstruir el mismo flujo en Python, manteniendo las mismas fuentes, reglas de normalización, clave compuesta y criterios de clasificación.

La réplica no se considerará correcta solo porque el código se ejecute. Debe producir los mismos resultados que Power Query para los mismos datos y reglas.

### Criterios de equivalencia

| Control | Power Query | Python |
|---|---|---|
| Total de operaciones aprobadas | Referencia | Debe coincidir |
| Conciliaciones 1:1 | Referencia | Debe coincidir |
| Operaciones pendientes | Referencia | Debe coincidir |
| Excepciones / duplicidades | Referencia | Debe coincidir |
| Liquidaciones sin operación | Referencia | Debe coincidir |
| Importes por clasificación | Referencia | Deben coincidir |
| Tasa por cantidad y financiera | Referencia | Deben coincidir |

Se compararán tanto los totales como los identificadores de los registros clasificados en cada grupo. Así se evita que dos resultados agregados iguales oculten diferencias en el detalle.

## 7. Visión futura: un agente de IA para ejecutar y explicar el proceso

La tercera etapa será desarrollar un agente de IA que pueda asistir en la ejecución y explicación del proceso. La intención es que el agente:

1. reciba los archivos de operaciones y liquidaciones;
2. valide estructura, campos y calidad básica;
3. ejecute el flujo de conciliación aprobado;
4. genere indicadores y listados de excepciones;
5. produzca un informe que explique los resultados y destaque los casos que requieren revisión humana.

**El agente no debe inventar coincidencias ni sustituir los controles financieros.** Los casos ambiguos deben permanecer identificados como excepciones y requerir validación.

Esta etapa es una evolución planificada; no se presenta como una funcionalidad ya implementada.

## 8. Regla central del proyecto: mismos datos, mismas reglas, mismos resultados

La arquitectura de las tres etapas se apoya en cuatro criterios:

- **Exactitud:** las reglas de conciliación deben aplicarse de forma consistente.
- **Rendimiento:** el flujo debe manejar volúmenes relevantes de datos de manera eficiente.
- **Organización:** separar fuentes, normalización, controles y resultados.
- **Reproducibilidad:** poder ejecutar el proceso nuevamente y explicar cómo se obtuvo cada indicador.

El resultado de Power Query será la referencia de validación para Python y, posteriormente, para el agente de IA.

## 9. Competencias demostradas

- Preparación y transformación de datos con Power Query.
- Integración de fuentes transaccionales.
- Construcción de claves compuestas para conciliación.
- Análisis de duplicidades y excepciones.
- Conciliación operativa y cuantificación de impacto financiero.
- Definición de indicadores de gestión.
- Documentación de reglas de negocio y diseño de procesos reproducibles.

## 10. Estructura sugerida del repositorio

```text
portfolio-analisis-financiero/
└── conciliacion-financiera/
    ├── README.md
    ├── assets/
    │   ├── 01_flujo_proyecto.png
    │   ├── 02_logica_cruce.png
    │   └── 03_resultados_operativos.png
    ├── power-query/
    │   └── documentacion-consultas.md
    ├── python/                 # Próxima etapa
    └── agente-ia/               # Etapa futura
```

## 11. Conclusión

Este proyecto transforma una tarea de comparación entre archivos en un proceso estructurado de control financiero. El foco está en responder preguntas de negocio, cuantificar el dinero pendiente de conciliación, identificar excepciones y mantener trazabilidad.

La evolución hacia Python y un agente de IA permitirá evaluar no solo la automatización, sino también la consistencia de los resultados entre tecnologías. **La condición de éxito será que las tres implementaciones respeten las mismas reglas y lleguen al mismo resultado, tanto en los indicadores como en el detalle de los registros.**
