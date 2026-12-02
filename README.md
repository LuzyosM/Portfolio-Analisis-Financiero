# Conciliación financiera automatizada \| Excel 365 y Power Query

**Proyecto de portafolio · Análisis financiero · Automatización ·
Calidad y trazabilidad de datos**

[Español](#español) · [Português](#português)

------------------------------------------------------------------------

## Español

### 1. Resumen del proyecto

Este proyecto desarrolla un proceso de conciliación financiera
automatizada entre dos fuentes de información: operaciones registradas
internamente y liquidaciones reportadas por adquirentes de tarjetas.

La solución utiliza **Microsoft Excel 365 y Power Query** para importar,
preparar, normalizar, agrupar y comparar los registros. El objetivo es
identificar coincidencias exactas de forma controlada, separar
operaciones pendientes y liquidaciones sin correspondencia, reconocer
situaciones ambiguas y producir indicadores que ayuden a dimensionar el
impacto financiero.

El caso fue construido con **datos sintéticos** para fines educativos y
de portafolio. No representa información real de una empresa ni
reproduce datos confidenciales.

### 2. Problema de negocio

En un proceso de pagos con tarjeta, los registros internos de una
empresa deben contrastarse con las liquidaciones informadas por los
adquirentes. Las diferencias pueden generar operaciones pendientes,
liquidaciones sin operación identificada o coincidencias múltiples que
requieren investigación.

Una conciliación basada únicamente en códigos coincidentes puede
producir falsos positivos. Por eso, este proyecto utiliza una clave
compuesta y clasifica los resultados según la cantidad de operaciones y
liquidaciones asociadas.

### 3. Objetivos

-   Automatizar la preparación y comparación de dos fuentes financieras.
-   Estandarizar tipos de datos e identificadores antes de conciliar.
-   Auditar valores nulos, vacíos, errores y valores repetidos por
    columna.
-   Agrupar registros por una clave compuesta antes de realizar el
    cruce.
-   Identificar coincidencias 1:1, operaciones sin liquidación y
    liquidaciones sin operación.
-   Separar los casos con múltiples operaciones o liquidaciones para
    evitar confirmar cruces ambiguos.
-   Cuantificar importes conciliados, pendientes y asociados a
    excepciones.
-   Mantener un flujo documentado y susceptible de actualización.

### 4. Tecnologías y herramientas

-   **Microsoft Excel 365** --- archivo de trabajo y presentación de
    resultados.
-   **Power Query** --- extracción, transformación, agrupación,
    combinación y cálculo de indicadores.
-   **Lenguaje M** --- lógica de transformación y reglas implementadas
    en las consultas.
-   **GitHub** --- versionado y publicación de la documentación y los
    artefactos del proyecto.

### 5. Arquitectura de las consultas

El libro contiene **14 consultas de Power Query**. Su flujo lógico es:

``` text
Stg_Operacoes ──> Operacoes_Normalizadas ──> Auditoria_Operacoes
                         │
                         └──> Operacoes_Agrupadas_Chave ──────┐
                                                              │
Stg_Liquidacoes ─> Liquidacoes_Normalizadas ─> Auditoria_Liquidacoes
                         │                                    │
                         └──> Liquidacoes_Agrupadas_Chave ────┤
                                                              v
                                                    Conciliacao_Agrupada
                                                       │          │
                                                       │          └─> Investigacao_Liquidacoes_Duplas
                                                       v
                                              Classificacao_Conciliacao
                                                       │
Operacoes_Agrupadas_Chave ──> Operacoes_Sem_Liquidacoes
Liquidacoes_Agrupadas_Chave ─> Liquidacoes_Sem_Operacao
                                                       │
                                                       v
                                               Indicadores_Conciliacao
```

**Inventario de consultas**

  -----------------------------------------------------------------------
  Consulta                            Responsabilidad
  ----------------------------------- -----------------------------------
  `Stg_Operacoes`                     Importación de la tabla de
                                      operaciones desde el archivo
                                      fuente.

  `Stg_Liquidacoes`                   Importación de la tabla de
                                      liquidaciones desde el archivo
                                      fuente.

  `Operacoes_Normalizadas`            Ordena y filtra las operaciones con
                                      estado `APROVADA`.

  `Liquidacoes_Normalizadas`          Ordena los registros de
                                      liquidación.

  `Auditoria_Operacoes`               Perfil de calidad por columna de
                                      las operaciones normalizadas.

  `Auditoria_Liquidacoes`             Perfil de calidad por columna de
                                      las liquidaciones normalizadas.

  `Liquidacoes_Agrupadas_Chave`       Agrupa liquidaciones por los campos
                                      de la clave y agrega cantidades e
                                      importes.

  `Operacoes_Agrupadas_Chave`         Agrupa operaciones por los campos
                                      de la clave y cuenta registros.

  `Conciliacao_Agrupada`              Cruza las tablas agrupadas mediante
                                      una unión izquierda.

  `Operacoes_Sem_Liquidacoes`         Identifica claves de operaciones
                                      sin correspondencia en
                                      liquidaciones.

  `Liquidacoes_Sem_Operacao`          Identifica claves de liquidaciones
                                      sin correspondencia en operaciones.

  `Investigacao_Liquidacoes_Duplas`   Aísla casos donde la cantidad
                                      agrupada de liquidaciones es igual
                                      a dos.

  `Classificacao_Conciliacao`         Clasifica los resultados según las
                                      cantidades de operaciones y
                                      liquidaciones.

  `Indicadores_Conciliacao`           Consolida indicadores operativos y
                                      financieros.
  -----------------------------------------------------------------------

### 6. Criterio de conciliación

El cruce se realiza mediante una **clave compuesta** formada por:

-   Código de autorización (`COD_AUTORIZACAO`).
-   BIN de la tarjeta (`BIN_CARTAO`).
-   Últimos dígitos de la tarjeta (`FINAL_CARTAO`).
-   Fecha de operación / compra (`DATA_OPERACAO` / `DATA_COMPRA`).
-   Importe bruto de la operación (`VALOR_OPERACAO_BRL` /
    `VALOR_BRUTO_BRL`).

La clasificación distingue:

-   `CONCILIADA_1_A_1`: una operación asociada a una liquidación.
-   `OPERACAO_SEM_LIQUIDACAO`: una operación sin liquidación.
-   `MULTIPLAS_OPERACOES_SEM_LIQUIDACAO`: varias operaciones sin
    liquidación.
-   `MULTIPLAS_LIQUIDACOES`: una operación asociada a varias
    liquidaciones.
-   `MULTIPLAS_OPERACOES`: varias operaciones asociadas a una
    liquidación.
-   `MULTIPLAS_OPERACOES_E_LIQUIDACOES`: múltiples registros en ambos
    lados.
-   `ERRO_CONTROLE_OPERACOES`: categoría prevista por la lógica cuando
    la cantidad de operaciones es nula.

Los casos múltiples no se presentan como conciliaciones 1:1 confirmadas;
se mantienen identificados para revisión.

### 7. Resultados e indicadores del archivo

Los siguientes valores corresponden a la tabla de indicadores guardada
en el libro Excel entregado:

  Indicador                                                Resultado
  ---------------------------------------------- -------------------
  Operaciones aprobadas                                       50.930
  Operaciones devueltas                                        1.846
  Operaciones canceladas                                       3.015
  Operaciones rechazadas                                       4.209
  Valor total aprobado                             R\$ 25.296.865,39
  Operaciones conciliadas 1:1                                 31.500
  Operaciones pendientes                                      18.930
  Operaciones en excepción                                       500
  Valor conciliado 1:1                             R\$ 15.689.641,54
  Valor pendiente                                   R\$ 9.376.841,89
  Valor en excepción                                  R\$ 230.381,96
  Liquidaciones sin operación                                  7.500
  Valor bruto de liquidaciones sin operación        R\$ 4.035.525,06
  Tasas de liquidaciones sin operación                 R\$ 88.933,71
  Valor líquido de liquidaciones sin operación      R\$ 3.946.591,35
  Porcentaje de conciliación por cantidad                    61,85 %
  Porcentaje de conciliación financiera                      62,02 %

**Lectura de los indicadores:** el porcentaje por cantidad representa la
proporción de operaciones aprobadas conciliadas 1:1 respecto del total
de operaciones aprobadas. El porcentaje financiero compara el valor
conciliado 1:1 con el valor total aprobado. Los importes pendientes y en
excepción se muestran por separado.

### 8. Alcance y limitaciones técnicas conocidas

-   La extracción del código M y la matriz de dependencias se realizaron
    a partir del paquete Power Query del libro.
-   Las consultas `Stg_Operacoes` y `Stg_Liquidacoes` contienen rutas
    locales absolutas de Windows para los archivos de origen. Para
    actualizar el proceso en otro equipo, esas rutas deberán
    configurarse para el entorno correspondiente.
-   `Operacoes_Normalizadas` filtra `STATUS_OPERACAO = "APROVADA"`.
    `Liquidacoes_Normalizadas` ordena por fecha, pero el código extraído
    no contiene un filtro equivalente por estado de liquidación.
-   La conciliación implementada compara fecha e importe bruto además de
    los identificadores. Las diferencias de fecha o importe no se
    clasifican en consultas específicas dentro de esta versión.
-   `Investigacao_Liquidacoes_Duplas` selecciona los grupos con
    `QTD_LIQUIDACOES = 2`; no constituye por sí sola una resolución de
    duplicados.
-   La matriz de dependencias es un análisis estático del código. No
    certifica por sí sola la disponibilidad de las fuentes externas ni
    la ejecución exitosa de una actualización en otro equipo.
-   Los indicadores documentados son los valores almacenados en el libro
    revisado; deben recalcularse y validarse al cambiar los archivos de
    origen.

### 9. Estructura de documentación

``` text
portfolio-analisis-financiero/
├── README.md
└── 01_Projeto_Conciliacao_Financeira/
    ├── 01_Excel_Power_Query/
    ├── 02_Codigo_M/
    ├── 03_Documentacao/
    ├── 04_Evidencias/
    └── 05_Dashboard_Power_BI/
```

Los archivos de código e inventario deben publicarse en sus carpetas
correspondientes. El libro Excel se publicará después de revisar las
rutas, conexiones y posibles metadatos locales.

### 10. Próximas etapas

1.  Documentar individualmente las 14 consultas y sus transformaciones.
2.  Revisar las rutas de origen para facilitar la reproducción del
    proceso.
3.  Validar los resultados con casos de prueba y conciliaciones de
    control.
4.  Preparar evidencias visuales del flujo y de los indicadores.
5.  Evaluar la construcción de un dashboard en Power BI.
6.  Reproducir la lógica de conciliación en Python para comparar
    resultados.

### 11. Nota de independencia

Proyecto independiente desarrollado con fines de aprendizaje y
demostración profesional. Los nombres, registros e importes utilizados
son sintéticos. No se incluyen datos de clientes, transacciones
bancarias reales ni información confidencial de terceros.

------------------------------------------------------------------------

## Português

### 1. Resumo do projeto

Este projeto desenvolve um processo automatizado de conciliação
financeira entre duas fontes de informação: operações registradas
internamente e liquidações informadas pelas adquirentes de cartões.

A solução utiliza **Microsoft Excel 365 e Power Query** para importar,
preparar, padronizar, agrupar e comparar os registros. O objetivo é
identificar correspondências exatas de forma controlada, separar
operações pendentes e liquidações sem correspondência, reconhecer
situações ambíguas e gerar indicadores para dimensionar o impacto
financeiro.

O estudo de caso utiliza **dados sintéticos**, exclusivamente para fins
educacionais e de portfólio. Não representa informações reais de uma
empresa nem reproduz dados confidenciais.

### 2. Problema de negócio

Em um processo de pagamentos com cartão, os registros internos de uma
empresa precisam ser comparados com as liquidações informadas pelas
adquirentes. As divergências podem gerar operações pendentes,
liquidações sem operação identificada ou correspondências múltiplas que
exigem investigação.

Uma conciliação baseada apenas em códigos coincidentes pode gerar falsos
positivos. Por isso, este projeto utiliza uma chave composta e
classifica os resultados de acordo com a quantidade de operações e
liquidações associadas.

### 3. Objetivos

-   Automatizar a preparação e a comparação de duas fontes financeiras.
-   Padronizar tipos de dados e identificadores antes da conciliação.
-   Auditar valores nulos, vazios, erros e valores repetidos por coluna.
-   Agrupar registros por uma chave composta antes do cruzamento.
-   Identificar correspondências 1:1, operações sem liquidação e
    liquidações sem operação.
-   Separar casos com múltiplas operações ou liquidações para evitar
    confirmar cruzamentos ambíguos.
-   Quantificar valores conciliados, pendentes e associados a exceções.
-   Manter um fluxo documentado e passível de atualização.

### 4. Tecnologias e ferramentas

-   **Microsoft Excel 365** --- arquivo de trabalho e apresentação dos
    resultados.
-   **Power Query** --- extração, transformação, agrupamento, combinação
    e cálculo de indicadores.
-   **Linguagem M** --- lógica de transformação e regras implementadas
    nas consultas.
-   **GitHub** --- versionamento e publicação da documentação e dos
    artefatos do projeto.

### 5. Arquitetura das consultas

A pasta de trabalho contém **14 consultas do Power Query**. O fluxo
lógico está apresentado na seção em espanhol, e o inventário técnico
identifica a responsabilidade de cada consulta.

### 6. Critério de conciliação

O cruzamento utiliza uma **chave composta** formada por código de
autorização, BIN do cartão, últimos dígitos do cartão, data da
operação/compra e valor bruto.

A classificação diferencia correspondências 1:1, operações sem
liquidação, liquidações sem operação e grupos com múltiplas operações ou
liquidações. Os casos múltiplos permanecem identificados para análise,
sem serem tratados como conciliações 1:1 confirmadas.

### 7. Resultados e indicadores

Os indicadores armazenados na pasta de trabalho revisada incluem:

-   **50.930** operações aprovadas.
-   **31.500** operações conciliadas 1:1.
-   **18.930** operações pendentes.
-   **500** operações em exceção.
-   **R\$ 25.296.865,39** em valor total aprovado.
-   **R\$ 15.689.641,54** em valor conciliado 1:1.
-   **R\$ 9.376.841,89** em valor pendente.
-   **R\$ 230.381,96** em valor em exceção.
-   **7.500** liquidações sem operação correspondente.
-   **61,85 %** de conciliação por quantidade.
-   **62,02 %** de conciliação financeira.

Os valores são os resultados armazenados no arquivo Excel analisado e
devem ser recalculados quando as fontes forem atualizadas.

### 8. Limitações técnicas conhecidas

-   As consultas de origem utilizam caminhos locais absolutos do
    Windows, que precisam ser configurados para outro ambiente.
-   A consulta de operações normalizadas filtra o status `APROVADA`; a
    consulta de liquidações normalizadas não apresenta filtro
    equivalente por status no código extraído.
-   A conciliação compara identificadores, data e valor bruto.
    Diferenças de data ou valor não são classificadas em consultas
    específicas nesta versão.
-   A consulta de investigação de liquidações duplicadas seleciona
    grupos com quantidade igual a dois; isso não representa,
    isoladamente, a confirmação de duplicidade.
-   O inventário de dependências é uma análise estática do código e não
    comprova a atualização bem-sucedida em outro computador.

### 9. Próximas etapas

1.  Documentar individualmente as 14 consultas.
2.  Revisar os caminhos das fontes para facilitar a reprodutibilidade.
3.  Validar os resultados com casos de teste e controles.
4.  Preparar evidências visuais do processo e dos indicadores.
5.  Avaliar a criação de um dashboard no Power BI.
6.  Reproduzir a lógica de conciliação em Python e comparar os
    resultados.

### 10. Independência do projeto

Projeto independente desenvolvido para aprendizado e demonstração
profissional. Os nomes, registros e valores são sintéticos. Não são
utilizados dados de clientes, transações bancárias reais ou informações
confidenciais de terceiros.
