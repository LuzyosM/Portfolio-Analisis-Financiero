[Inventario_Consultas_Dependencias.md](https://github.com/user-attachments/files/35763656/Inventario_Consultas_Dependencias.md)
# Inventario técnico de consultas — Conciliación financiera

Fuente: `Proyecto_Conciliacion_Financiera(3).xlsx`.
Extracción directa del paquete DataMashup del libro. Los nombres y dependencias se obtuvieron del código M.

## Inventario y dependencias

| # | Consulta | Depende de |
|---:|---|---|
| 1 | `Stg_Operacoes` | Fuente externa / sin dependencia de otra consulta |
| 2 | `Stg_Liquidacoes` | Fuente externa / sin dependencia de otra consulta |
| 3 | `Operacoes_Normalizadas` | `Stg_Operacoes` |
| 4 | `Liquidacoes_Normalizadas` | `Stg_Liquidacoes` |
| 5 | `Auditoria_Operacoes` | `Operacoes_Normalizadas` |
| 6 | `Auditoria_Liquidacoes` | `Liquidacoes_Normalizadas` |
| 7 | `Liquidacoes_Agrupadas_Chave` | `Liquidacoes_Normalizadas` |
| 8 | `Operacoes_Agrupadas_Chave` | `Operacoes_Normalizadas` |
| 9 | `Conciliacao_Agrupada` | `Liquidacoes_Agrupadas_Chave`, `Operacoes_Agrupadas_Chave` |
| 10 | `Operacoes_Sem_Liquidacoes` | `Liquidacoes_Agrupadas_Chave`, `Operacoes_Agrupadas_Chave` |
| 11 | `Liquidacoes_Sem_Operacao` | `Liquidacoes_Agrupadas_Chave`, `Operacoes_Agrupadas_Chave` |
| 12 | `Investigacao_Liquidacoes_Duplas` | `Conciliacao_Agrupada` |
| 13 | `Classificacao_Conciliacao` | `Conciliacao_Agrupada` |
| 14 | `Indicadores_Conciliacao` | `Stg_Operacoes`, `Operacoes_Sem_Liquidacoes`, `Liquidacoes_Sem_Operacao`, `Classificacao_Conciliacao` |

## Flujo lógico detectado

```text
Stg_Operacoes → Operacoes_Normalizadas → Auditoria_Operacoes
                                  └→ Operacoes_Agrupadas_Chave ─┐
Stg_Liquidacoes → Liquidacoes_Normalizadas → Auditoria_Liquidacoes
                                  └→ Liquidacoes_Agrupadas_Chave ─┤
                                                                   ↓
                                                     Conciliacao_Agrupada
                                                       ├→ Investigacao_Liquidacoes_Duplas
                                                       └→ Classificacao_Conciliacao
Operacoes_Agrupadas_Chave + Liquidacoes_Agrupadas_Chave
    ├→ Operacoes_Sem_Liquidacoes
    └→ Liquidacoes_Sem_Operacao

Stg_Operacoes + Classificacao_Conciliacao + Operacoes_Sem_Liquidacoes
+ Liquidacoes_Sem_Operacao → Indicadores_Conciliacao
```

## Observaciones técnicas verificables

1. `Stg_Operacoes` y `Stg_Liquidacoes` leen archivos Excel mediante `File.Contents` con rutas locales absolutas bajo `C:\Users\User\Proyecto_Conciliacion_Financeira\DADOS_ORIGINAIS\`. Para reproducir el refresh en otro equipo habrá que parametrizar o actualizar esas rutas.
2. `Operacoes_Normalizadas` ordena por `DATA_OPERACAO` y filtra `STATUS_OPERACAO = "APROVADA"`.
3. `Liquidacoes_Normalizadas` ordena por `DATA_COMPRA`; en el código extraído no aparece un filtro equivalente por estado.
4. `Auditoria_Operacoes` y `Auditoria_Liquidacoes` auditan las consultas normalizadas, no las tablas staging originales.
5. La conciliación agrupada compara autorización, BIN, final de tarjeta, fecha y valor bruto mediante una unión izquierda.
6. La clasificación distingue coincidencia 1:1, operación sin liquidación, múltiples liquidaciones, múltiples operaciones y combinaciones múltiples.
7. `Indicadores_Conciliacao` usa `Stg_Operacoes` para los conteos por estado y, por separado, las consultas de conciliación y pendientes.
8. El archivo contiene 14 declaraciones `shared` y 14 conexiones de libro asociadas a consultas. La inspección de conexiones indica `saveData=1` para `Indicadores_Conciliacao` y `Operacoes_Sem_Liquidacoes`; no se interpreta esto por sí solo como una validación completa del destino de carga de todas las consultas.

## Alcance de esta extracción

- El archivo `.m` adjunto conserva el texto M extraído, sin reescritura ni optimización.
- Las dependencias se identificaron por referencias entre nombres de consultas en el código M.
- La matriz de dependencias es una lectura estática; no ejecuta las consultas ni certifica que los archivos externos de origen estén disponibles.
- No se modificó el libro Excel original.
