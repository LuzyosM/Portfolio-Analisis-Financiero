Inventario de consultas y dependencias — Conciliación financiera
Fuente de este inventario
Inventario reconstruido desde el código Power Query (DataMashup) embebido en el archivo
Proyecto_Conciliacion_Financiera(4).xlsx, revisado el 22-12-2026.

Se identificaron 14 consultas. El código M completo y extraído del libro se encuentra en:

power-query/Consultas_Conciliacion_Financiera.m
Importante: el libro Excel contiene las definiciones M de estas consultas. Las fuentes originales
(BASE_OPERACOES_SINTETICA.xlsx y BASE_LIQUIDACOES_SINTETICA.xlsx) son archivos externos
referenciados por rutas locales de Windows. Para ejecutar el proyecto en otro equipo, actualiza
esas rutas en las dos consultas Stg_... o parametriza la ubicación de los archivos.

1. Inventario
#	Consulta	Tipo / función	Dependencia directa	Carga recomendada
1	Stg_Operacoes	Staging de la fuente de operaciones; importa la tabla tbOperacoes y tipa columnas.	Archivo externo BASE_OPERACOES_SINTETICA.xlsx	Solo conexión
2	Stg_Liquidacoes	Staging de liquidaciones; importa tbLiquidacoes y tipa columnas.	Archivo externo BASE_LIQUIDACOES_SINTETICA.xlsx	Solo conexión
3	Operacoes_Normalizadas	Ordena por fecha y filtra operaciones APROVADA.	Stg_Operacoes	Solo conexión
4	Liquidacoes_Normalizadas	Ordena liquidaciones por fecha de compra.	Stg_Liquidacoes	Solo conexión
5	Auditoria_Operacoes	Auditoría por columna: nulos, vacíos, errores, válidos, duplicados y porcentaje de calidad.	Operacoes_Normalizadas	Solo conexión
6	Auditoria_Liquidacoes	Auditoría por columna con los mismos controles de calidad.	Liquidacoes_Normalizadas	Solo conexión
7	Liquidacoes_Agrupadas_Chave	Agrupa liquidaciones por clave compuesta y calcula cantidad, bruto, tasas y neto.	Liquidacoes_Normalizadas	Solo conexión
8	Operacoes_Agrupadas_Chave	Agrupa operaciones por clave compuesta y calcula cantidad de operaciones.	Operacoes_Normalizadas	Solo conexión
9	Conciliacao_Agrupada	Cruce Left Outer entre operaciones y liquidaciones agrupadas; conserva cantidad en ambos lados.	Operacoes_Agrupadas_Chave, Liquidacoes_Agrupadas_Chave	Solo conexión
10	Operacoes_Sem_Liquidacoes	Identifica operaciones agrupadas sin correspondencia mediante Left Anti.	Operacoes_Agrupadas_Chave, Liquidacoes_Agrupadas_Chave	Solo conexión
11	Liquidacoes_Sem_Operacao	Identifica liquidaciones agrupadas sin operación mediante Left Anti.	Liquidacoes_Agrupadas_Chave, Operacoes_Agrupadas_Chave	Solo conexión
12	Investigacao_Liquidacoes_Duplas	Aísla filas de la conciliación donde QTD_LIQUIDACOES = 2.	Conciliacao_Agrupada	Solo conexión
13	Classificacao_Conciliacao	Asigna estado de conciliación según cantidad de operaciones y liquidaciones.	Conciliacao_Agrupada	Solo conexión
14	Indicadores_Conciliacao	Consolida cantidades, importes y porcentajes para el resumen de gestión.	Stg_Operacoes, Classificacao_Conciliacao, Operacoes_Sem_Liquidacoes, Liquidacoes_Sem_Operacao	Cargar tabla de indicadores
La recomendación de carga es una propuesta de organización para el modelo. La evidencia de conexiones
del archivo confirma 14 consultas y muestra que las salidas de indicadores y operaciones pendientes
tenían datos guardados en el libro; no todas las opciones de carga del editor de Power Query pueden
deducirse únicamente de la tabla de conexiones.
2. Dependencias en forma de árbol
BASE_OPERACOES_SINTETICA.xlsx
└── Stg_Operacoes
    ├── Operacoes_Normalizadas
    │   ├── Auditoria_Operacoes
    │   └── Operacoes_Agrupadas_Chave
    │       ├── Conciliacao_Agrupada
    │       │   ├── Investigacao_Liquidacoes_Duplas
    │       │   └── Classificacao_Conciliacao
    │       ├── Operacoes_Sem_Liquidacoes
    │       └── Liquidacoes_Sem_Operacao (como tabla de comparación)
    └── Indicadores_Conciliacao (consulta de origen de estados)

BASE_LIQUIDACOES_SINTETICA.xlsx
└── Stg_Liquidacoes
    └── Liquidacoes_Normalizadas
        ├── Auditoria_Liquidacoes
        └── Liquidacoes_Agrupadas_Chave
            ├── Conciliacao_Agrupada
            ├── Operacoes_Sem_Liquidacoes (como tabla de comparación)
            └── Liquidacoes_Sem_Operacao

Indicadores_Conciliacao
├── Stg_Operacoes
├── Classificacao_Conciliacao
├── Operacoes_Sem_Liquidacoes
└── Liquidacoes_Sem_Operacao
3. Clave de conciliación
El código M agrupa y compara por estos cinco campos:
Operaciones	Liquidaciones
COD_AUTORIZACAO	COD_AUTORIZACAO
BIN_CARTAO	BIN_CARTAO
FINAL_CARTAO	FINAL_CARTAO
DATA_OPERACAO	DATA_COMPRA
VALOR_OPERACAO_BRL	VALOR_BRUTO_BRL
La autorización no se usa de forma aislada. La coincidencia requiere que los cinco atributos correspondan.
4. Estados implementados en Classificacao_Conciliacao
Condición	Estado
Cantidad de operaciones nula	ERRO_CONTROLE_OPERACOES
Sin liquidación y una operación	OPERACAO_SEM_LIQUIDACAO
Sin liquidación y más de una operación	MULTIPLAS_OPERACOES_SEM_LIQUIDACAO
Una operación y una liquidación	CONCILIADA_1_A_1
Una operación y más de una liquidación	MULTIPLAS_LIQUIDACOES
Más de una operación y una liquidación	MULTIPLAS_OPERACOES
Más de una operación y más de una liquidación	MULTIPLAS_OPERACOES_E_LIQUIDACOES
5. Indicadores producidos
La consulta Indicadores_Conciliacao genera una tabla con cuatro columnas:
CATEGORIA, INDICADOR, RESULTADO y UNIDADE.

Indicadores presentes en el archivo:
- Total de operaciones aprobadas, devueltas, canceladas y rechazadas.
- Valor total aprobado.
- Operaciones conciliadas 1:1, pendientes y en excepción.
- Valor conciliado, pendiente y en excepción.
- Cantidad de liquidaciones sin operación.
- Valor bruto, tasas y valor líquido de liquidaciones sin operación.
- Porcentaje de conciliación por cantidad y por importe.
6. Observaciones técnicas importantes
1. Operacoes_Normalizadas filtra STATUS_OPERACAO = "APROVADA". Por tanto, el universo que entra al cruce de operaciones es el de aprobadas.
2. Liquidacoes_Normalizadas no aplica un filtro por STATUS_LIQUIDACAO; conserva las filas de staging ordenadas por fecha.
3. Conciliacao_Agrupada realiza un LeftOuter desde operaciones hacia liquidaciones. La clasificación resultante cubre las operaciones y sus posibles correspondencias.
4. Liquidacoes_Sem_Operacao ejecuta el cruce inverso con LeftAnti, para detectar liquidaciones huérfanas.
5. Investigacao_Liquidacoes_Duplas filtra exactamente QTD_LIQUIDACOES = 2; no incluye automáticamente grupos con tres o más liquidaciones. La clasificación general sí contempla QTD_LIQUIDACOES > 1.
6. La consulta Indicadores_Conciliacao suma importes de operaciones agrupadas multiplicando valor por cantidad; las liquidaciones sin operación suman los totales agrupados.
7. El archivo incluye rutas absolutas locales en las consultas de staging. Deben cambiarse antes de compartir o ejecutar en otro entorno.
8. Este inventario describe las consultas y dependencias que están efectivamente embebidas en el Excel. No incorpora consultas antiguas mencionadas en conversaciones anteriores si no aparecen en este libro.
7. Resultados guardados en la hoja de indicadores
Los valores guardados en la hoja Hoja10 del archivo revisado son:
Indicador	Resultado
Operaciones aprobadas	50.930
Operaciones devueltas	1.846
Operaciones canceladas	3.015
Operaciones rechazadas	4.209
Valor total aprobado	R$ 25.296.865,39
Operaciones conciliadas 1:1	31.500
Operaciones pendientes	18.930
Operaciones en excepción	500
Valor conciliado 1:1	R$ 15.689.641,54
Valor pendiente	R$ 9.376.841,89
Valor en excepción	R$ 230.381,96
Liquidaciones sin operación	7.500
Valor bruto sin operación	R$ 4.035.525,06
Tasas sin operación	R$ 88.933,71
Neto sin operación	R$ 3.946.591,35
Conciliación por cantidad	61,85%
Conciliación financiera	62,02%
Código M: power-query/Consultas_Conciliacion_Financiera.m
