section Section1;

shared Stg_Operacoes = let
    Origen = Excel.Workbook(File.Contents("C:\Users\User\Proyecto_Conciliacion_Financiera\DADOS_ORIGINAIS\BASE_OPERACOES_SINTETICA.xlsx"), null, true),
    tbOperacoes_Table = Origen{[Item="tbOperacoes",Kind="Table"]}[Data],
    #"Tipo cambiado" = Table.TransformColumnTypes(tbOperacoes_Table,{{"ID_OPERACAO", type text}, {"COD_COMERCIO", type text}, {"NOME_COMERCIO", type text}, {"ADQUIRENTE", type text}, {"MARCA_CARTAO", type text}, {"BIN_CARTAO", Int64.Type}, {"FINAL_CARTAO", Int64.Type}, {"COD_AUTORIZACAO", type text}, {"DATA_OPERACAO", Int64.Type}, {"VALOR_OPERACAO_BRL", type number}, {"TIPO_OPERACAO", type text}, {"PARCELAS", Int64.Type}, {"STATUS_OPERACAO", type text}}),
    #"Tipo cambiado1" = Table.TransformColumnTypes(#"Tipo cambiado",{{"BIN_CARTAO", type text}, {"FINAL_CARTAO", type text}, {"DATA_OPERACAO", type date}})
in
    #"Tipo cambiado1";

shared Stg_Liquidacoes = let
    Origen = Excel.Workbook(File.Contents("C:\Users\User\Proyecto_Conciliacion_Financiera\DADOS_ORIGINAIS\BASE_LIQUIDACOES_SINTETICA.xlsx"), null, true),
    tbLiquidacoes_Table = Origen{[Item="tbLiquidacoes",Kind="Table"]}[Data],
    #"Tipo cambiado" = Table.TransformColumnTypes(tbLiquidacoes_Table,{{"ID_LIQUIDACAO", type text}, {"COD_ESTABELECIMENTO", type text}, {"ADQUIRENTE", type text}, {"MARCA_CARTAO", type text}, {"BIN_CARTAO", Int64.Type}, {"FINAL_CARTAO", Int64.Type}, {"COD_AUTORIZACAO", type text}, {"DATA_COMPRA", Int64.Type}, {"DATA_LIQUIDACAO", Int64.Type}, {"VALOR_BRUTO_BRL", type number}, {"TAXA_MDR", type number}, {"VALOR_TAXA_BRL", type number}, {"VALOR_LIQUIDO_BRL", type number}, {"STATUS_LIQUIDACAO", type text}}),
    #"Tipo cambiado1" = Table.TransformColumnTypes(#"Tipo cambiado",{{"BIN_CARTAO", type text}, {"FINAL_CARTAO", type text}, {"DATA_COMPRA", type date}, {"DATA_LIQUIDACAO", type date}})
in
    #"Tipo cambiado1";

shared Operacoes_Normalizadas = let
    Origen = Stg_Operacoes,
    #"Filas ordenadas" = Table.Sort(Origen,{{"DATA_OPERACAO", Order.Ascending}}),
    #"Filas filtradas" = Table.SelectRows(#"Filas ordenadas", each ([STATUS_OPERACAO] = "APROVADA"))
in
    #"Filas filtradas";

shared Liquidacoes_Normalizadas = let
    Origen = Stg_Liquidacoes,
    #"Filas ordenadas" = Table.Sort(Origen,{{"DATA_COMPRA", Order.Ascending}})
in
    #"Filas ordenadas";

shared Auditoria_Operacoes = let
    Source = Operacoes_Normalizadas,

    ColumnNames = Table.ColumnNames(Source),

    TotalRows = Table.RowCount(Source),

    AuditRecords =
        List.Transform(
            ColumnNames,
            (ColumnName) =>
                let
                    RawValues =
                        Table.Column(Source, ColumnName),

                    Attempts =
                        List.Transform(
                            RawValues,
                            each try _
                        ),

                    ErrorCount =
                        List.Count(
                            List.Select(
                                Attempts,
                                each [HasError]
                            )
                        ),

                    SuccessfulValues =
                        List.Transform(
                            List.Select(
                                Attempts,
                                each not [HasError]
                            ),
                            each [Value]
                        ),

                    NullCount =
                        List.Count(
                            List.Select(
                                SuccessfulValues,
                                each _ = null
                            )
                        ),

                    EmptyCount =
                        List.Count(
                            List.Select(
                                SuccessfulValues,
                                each
                                    if Value.Is(_, type text)
                                    then Text.Trim(_) = ""
                                    else false
                            )
                        ),

                    ValidValues =
                        List.Select(
                            SuccessfulValues,
                            each
                                if _ = null then false
                                else if Value.Is(_, type text)
                                    then Text.Trim(_) <> ""
                                else true
                        ),

                    ValidCount =
                        List.Count(ValidValues),

                    DuplicateCount =
                        List.Count(ValidValues) -
                        List.Count(List.Distinct(ValidValues)),

                    QualityPercentage =
                        if TotalRows = 0 then
                            null
                        else
                            Number.Round(
                                ValidCount / TotalRows * 100,
                                2
                            )

                in
                    [
                        Columna = ColumnName,
                        Total_Registros = TotalRows,
                        Valores_Nulos = NullCount,
                        Valores_Vacios = EmptyCount,
                        Errores = ErrorCount,
                        Valores_Validos = ValidCount,
                        Valores_Duplicados = DuplicateCount,
                        Porcentaje_Calidad = QualityPercentage
                    ]
        ),

    Result =
        Table.FromRecords(AuditRecords),

    Final =
        Table.TransformColumnTypes(
            Result,
            {
                {"Columna", type text},
                {"Total_Registros", Int64.Type},
                {"Valores_Nulos", Int64.Type},
                {"Valores_Vacios", Int64.Type},
                {"Errores", Int64.Type},
                {"Valores_Validos", Int64.Type},
                {"Valores_Duplicados", Int64.Type},
                {"Porcentaje_Calidad", type number}
            }
        )

in
    Final;

shared Auditoria_Liquidacoes = 
let
    Source = Liquidacoes_Normalizadas,

    ColumnNames = Table.ColumnNames(Source),

    TotalRows = Table.RowCount(Source),

    AuditRecords =
        List.Transform(
            ColumnNames,
            (ColumnName) =>
                let
                    RawValues =
                        Table.Column(Source, ColumnName),

                    Attempts =
                        List.Transform(
                            RawValues,
                            each try _
                        ),

                    ErrorCount =
                        List.Count(
                            List.Select(
                                Attempts,
                                each [HasError]
                            )
                        ),

                    SuccessfulValues =
                        List.Transform(
                            List.Select(
                                Attempts,
                                each not [HasError]
                            ),
                            each [Value]
                        ),

                    NullCount =
                        List.Count(
                            List.Select(
                                SuccessfulValues,
                                each _ = null
                            )
                        ),

                    EmptyCount =
                        List.Count(
                            List.Select(
                                SuccessfulValues,
                                each
                                    if Value.Is(_, type text)
                                    then Text.Trim(_) = ""
                                    else false
                            )
                        ),

                    ValidValues =
                        List.Select(
                            SuccessfulValues,
                            each
                                if _ = null then false
                                else if Value.Is(_, type text)
                                    then Text.Trim(_) <> ""
                                else true
                        ),

                    ValidCount =
                        List.Count(ValidValues),

                    DuplicateCount =
                        List.Count(ValidValues) -
                        List.Count(List.Distinct(ValidValues)),

                    QualityPercentage =
                        if TotalRows = 0 then
                            null
                        else
                            Number.Round(
                                ValidCount / TotalRows * 100,
                                2
                            )

                in
                    [
                        Columna = ColumnName,
                        Total_Registros = TotalRows,
                        Valores_Nulos = NullCount,
                        Valores_Vacios = EmptyCount,
                        Errores = ErrorCount,
                        Valores_Validos = ValidCount,
                        Valores_Duplicados = DuplicateCount,
                        Porcentaje_Calidad = QualityPercentage
                    ]
        ),

    Result =
        Table.FromRecords(AuditRecords),

    Final =
        Table.TransformColumnTypes(
            Result,
            {
                {"Columna", type text},
                {"Total_Registros", Int64.Type},
                {"Valores_Nulos", Int64.Type},
                {"Valores_Vacios", Int64.Type},
                {"Errores", Int64.Type},
                {"Valores_Validos", Int64.Type},
                {"Valores_Duplicados", Int64.Type},
                {"Porcentaje_Calidad", type number}
            }
        )

in
    Final
;

shared Liquidacoes_Agrupadas_Chave = 
let
    Fonte = Liquidacoes_Normalizadas,

    #"Filas agrupadas" =
        Table.Group(
            Fonte,
            {
                "COD_AUTORIZACAO",
                "BIN_CARTAO",
                "FINAL_CARTAO",
                "DATA_COMPRA",
                "VALOR_BRUTO_BRL"
            },
            {
                {
                    "QTD_LIQUIDACOES",
                    each Table.RowCount(_),
                    Int64.Type
                },
                {
                    "TOTAL_BRUTO_BRL",
                    each
                        List.Sum(
                            [VALOR_BRUTO_BRL]
                        ),
                    type number
                },
                {
                    "TOTAL_TAXA_BRL",
                    each
                        List.Sum(
                            List.RemoveNulls([VALOR_TAXA_BRL])
                        ),
                    type number
                },
                {
                    "TOTAL_LIQUIDO_BRL",
                    each
                        List.Sum(
                            List.RemoveNulls([VALOR_LIQUIDO_BRL])
                        ),
                    type number
                }
            }
        )

in
    #"Filas agrupadas"
;

shared Operacoes_Agrupadas_Chave = let
    Fonte = Operacoes_Normalizadas,

    Agrupado = Table.Group(
        Fonte,
        {
            "COD_AUTORIZACAO",
            "BIN_CARTAO",
            "FINAL_CARTAO",
            "DATA_OPERACAO",
            "VALOR_OPERACAO_BRL"
        },
        {
            {
                "QTD_OPERACOES",
                each Table.RowCount(_),
                Int64.Type
            }
        }
    )
in
    Agrupado;

shared Conciliacao_Agrupada = 
let
    Operacoes = Operacoes_Agrupadas_Chave,

    Liquidacoes = Table.RenameColumns(
        Liquidacoes_Agrupadas_Chave,
        {
            {"COD_AUTORIZACAO", "L_COD_AUTORIZACAO"},
            {"BIN_CARTAO", "L_BIN_CARTAO"},
            {"FINAL_CARTAO", "L_FINAL_CARTAO"},
            {"DATA_COMPRA", "L_DATA_COMPRA"},
            {"VALOR_BRUTO_BRL", "L_VALOR_BRUTO_BRL"}
        }
    ),

    Combinacao = Table.Join(
        Operacoes,
        {
            "COD_AUTORIZACAO",
            "BIN_CARTAO",
            "FINAL_CARTAO",
            "DATA_OPERACAO",
            "VALOR_OPERACAO_BRL"
        },
        Liquidacoes,
        {
            "L_COD_AUTORIZACAO",
            "L_BIN_CARTAO",
            "L_FINAL_CARTAO",
            "L_DATA_COMPRA",
            "L_VALOR_BRUTO_BRL"
        },
        JoinKind.LeftOuter
    ),

    Resultado = Table.SelectColumns(
        Combinacao,
        {
            "COD_AUTORIZACAO",
            "BIN_CARTAO",
            "FINAL_CARTAO",
            "DATA_OPERACAO",
            "VALOR_OPERACAO_BRL",
            "QTD_OPERACOES",
            "QTD_LIQUIDACOES"
        }
    ),
    #"Filas ordenadas" = Table.Sort(Resultado,{{"DATA_OPERACAO", Order.Ascending}})
in
    #"Filas ordenadas"
;

shared Operacoes_Sem_Liquidacoes = 
let
    Operacoes = Operacoes_Agrupadas_Chave,

    Liquidacoes = Liquidacoes_Agrupadas_Chave,

    SemCorrespondencia =
        Table.NestedJoin(
            Operacoes,
            {
                "COD_AUTORIZACAO",
                "BIN_CARTAO",
                "FINAL_CARTAO",
                "DATA_OPERACAO",
                "VALOR_OPERACAO_BRL"
            },
            Liquidacoes,
            {
                "COD_AUTORIZACAO",
                "BIN_CARTAO",
                "FINAL_CARTAO",
                "DATA_COMPRA",
                "VALOR_BRUTO_BRL"
            },
            "Liquidacoes",
            JoinKind.LeftAnti
        )

in
    SemCorrespondencia
;

shared Liquidacoes_Sem_Operacao = let
    Liquidacoes = Liquidacoes_Agrupadas_Chave,

    Operacoes = Operacoes_Agrupadas_Chave,

    SemCorrespondencia = Table.NestedJoin(
        Liquidacoes,
        {
            "COD_AUTORIZACAO",
            "BIN_CARTAO",
            "FINAL_CARTAO",
            "DATA_COMPRA",
            "VALOR_BRUTO_BRL"
        },
        Operacoes,
        {
            "COD_AUTORIZACAO",
            "BIN_CARTAO",
            "FINAL_CARTAO",
            "DATA_OPERACAO",
            "VALOR_OPERACAO_BRL"
        },
        "Operacoes",
        JoinKind.LeftAnti
    ),

    Resultado = Table.RemoveColumns(
        SemCorrespondencia,
        {"Operacoes"}
    )
in
    Resultado;

shared Investigacao_Liquidacoes_Duplas = let
    Origen = Conciliacao_Agrupada,
    #"Filas filtradas" = Table.SelectRows(Origen, each ([QTD_LIQUIDACOES] = 2))
in
    #"Filas filtradas";

shared Classificacao_Conciliacao = 
let
    Origen = Conciliacao_Agrupada,

    Clasificacion = Table.AddColumn(
        Origen,
        "STATUS_CONCILIACAO",
        each
            let
                QtdOp = [QTD_OPERACOES],
                QtdLiq = [QTD_LIQUIDACOES]
            in
                if QtdOp = null then
                    "ERRO_CONTROLE_OPERACOES"

                else if QtdLiq = null or QtdLiq = 0 then
                    if QtdOp = 1 then
                        "OPERACAO_SEM_LIQUIDACAO"
                    else
                        "MULTIPLAS_OPERACOES_SEM_LIQUIDACAO"

                else if QtdOp = 1 and QtdLiq = 1 then
                    "CONCILIADA_1_A_1"

                else if QtdOp = 1 and QtdLiq > 1 then
                    "MULTIPLAS_LIQUIDACOES"

                else if QtdOp > 1 and QtdLiq = 1 then
                    "MULTIPLAS_OPERACOES"

                else
                    "MULTIPLAS_OPERACOES_E_LIQUIDACOES",
        type text
    )
in
    Clasificacion
;

shared Indicadores_Conciliacao = 
let
    // ==========================================
    // 1. FUENTES
    // ==========================================

    Operacoes = Stg_Operacoes,
    Classificacao = Classificacao_Conciliacao,
    Pendentes = Operacoes_Sem_Liquidacoes,
    LiquidacoesSemOperacao = Liquidacoes_Sem_Operacao,

    // ==========================================
    // 2. FUNCION PARA SUMAR COLUMNAS
    // ==========================================

    SomaColuna = (Tabela as table, Coluna as text) as number =>
        let
            Valores = List.Transform(
                Table.Column(Tabela, Coluna),
                each if _ = null then 0 else Number.From(_)
            ),
            Resultado =
                if List.IsEmpty(Valores) then 0
                else List.Sum(Valores)
        in
            Resultado,

    // ==========================================
    // 3. FUNCION PARA SUMAR VALORES AGRUPADOS
    // ==========================================

    SomaMultiplicada = (
        Tabela as table,
        ColunaValor as text,
        ColunaQuantidade as text
    ) as number =>
        let
            Valores = List.Transform(
                Table.ToRecords(Tabela),
                (Registro) =>
                    (
                        if Record.Field(Registro, ColunaValor) = null
                        then 0
                        else Number.From(
                            Record.Field(Registro, ColunaValor)
                        )
                    )
                    *
                    (
                        if Record.Field(Registro, ColunaQuantidade) = null
                        then 0
                        else Number.From(
                            Record.Field(Registro, ColunaQuantidade)
                        )
                    )
            ),
            Resultado =
                if List.IsEmpty(Valores) then 0
                else List.Sum(Valores)
        in
            Resultado,

    // ==========================================
    // 4. ESTADOS DE TODAS LAS OPERACIONES
    // ==========================================

    Aprovadas = Table.SelectRows(
        Operacoes,
        each [STATUS_OPERACAO] = "APROVADA"
    ),

    Devolvidas = Table.SelectRows(
        Operacoes,
        each [STATUS_OPERACAO] = "DEVOLVIDA"
    ),

    Canceladas = Table.SelectRows(
        Operacoes,
        each [STATUS_OPERACAO] = "CANCELADA"
    ),

    Rejeitadas = Table.SelectRows(
        Operacoes,
        each [STATUS_OPERACAO] = "REJEITADA"
    ),

    QtdAprovadas = Table.RowCount(Aprovadas),
    QtdDevolvidas = Table.RowCount(Devolvidas),
    QtdCanceladas = Table.RowCount(Canceladas),
    QtdRejeitadas = Table.RowCount(Rejeitadas),

    ValorAprovadas = SomaColuna(
        Aprovadas,
        "VALOR_OPERACAO_BRL"
    ),

    // ==========================================
    // 5. OPERACIONES CONCILIADAS 1:1
    // ==========================================

    Conciliadas = Table.SelectRows(
        Classificacao,
        each [STATUS_CONCILIACAO] = "CONCILIADA_1_A_1"
    ),

    QtdConciliadas = SomaColuna(
        Conciliadas,
        "QTD_OPERACOES"
    ),

    ValorConciliado = SomaMultiplicada(
        Conciliadas,
        "VALOR_OPERACAO_BRL",
        "QTD_OPERACOES"
    ),

    // ==========================================
    // 6. OPERACIONES PENDIENTES
    // ==========================================

    QtdPendentes = SomaColuna(
        Pendentes,
        "QTD_OPERACOES"
    ),

    ValorPendentes = SomaMultiplicada(
        Pendentes,
        "VALOR_OPERACAO_BRL",
        "QTD_OPERACOES"
    ),

    // ==========================================
    // 7. EXCEPCIONES DE CONCILIACION
    // ==========================================

    Excecoes = Table.SelectRows(
        Classificacao,
        each not List.Contains(
            {
                "CONCILIADA_1_A_1",
                "OPERACAO_SEM_LIQUIDACAO"
            },
            [STATUS_CONCILIACAO]
        )
    ),

    QtdExcecoes = SomaColuna(
        Excecoes,
        "QTD_OPERACOES"
    ),

    ValorExcecoes = SomaMultiplicada(
        Excecoes,
        "VALOR_OPERACAO_BRL",
        "QTD_OPERACOES"
    ),

    // ==========================================
    // 8. LIQUIDACIONES SIN OPERACION
    // ==========================================

    QtdLiquidacoesSemOperacao = SomaColuna(
        LiquidacoesSemOperacao,
        "QTD_LIQUIDACOES"
    ),

    ValorBrutoSemOperacao = SomaColuna(
        LiquidacoesSemOperacao,
        "TOTAL_BRUTO_BRL"
    ),

    ValorTaxasSemOperacao = SomaColuna(
        LiquidacoesSemOperacao,
        "TOTAL_TAXA_BRL"
    ),

    ValorLiquidoSemOperacao = SomaColuna(
        LiquidacoesSemOperacao,
        "TOTAL_LIQUIDO_BRL"
    ),

    // ==========================================
    // 9. INDICADORES PORCENTUALES
    // ==========================================

    PercentualConciliacao =
        if QtdAprovadas = 0 then 0
        else QtdConciliadas / QtdAprovadas,

    PercentualFinanceiro =
        if ValorAprovadas = 0 then 0
        else ValorConciliado / ValorAprovadas,

    // ==========================================
    // 10. TABLA RESUMEN UNICA
    // ==========================================

    Resultado = #table(
        type table [
            CATEGORIA = text,
            INDICADOR = text,
            RESULTADO = number,
            UNIDADE = text
        ],
        {
            // OPERACIONES
            {"OPERACOES", "TOTAL_APROVADAS", QtdAprovadas, "Operacoes"},
            {"OPERACOES", "TOTAL_DEVOLVIDAS", QtdDevolvidas, "Operacoes"},
            {"OPERACOES", "TOTAL_CANCELADAS", QtdCanceladas, "Operacoes"},
            {"OPERACOES", "TOTAL_REJEITADAS", QtdRejeitadas, "Operacoes"},

            // FINANCIERO - OPERACIONES
            {"FINANCEIRO", "VALOR_TOTAL_APROVADO", ValorAprovadas, "BRL"},

            // CONCILIACION
            {"CONCILIACAO", "OPERACOES_CONCILIADAS_1_A_1", QtdConciliadas, "Operacoes"},
            {"CONCILIACAO", "OPERACOES_PENDENTES", QtdPendentes, "Operacoes"},
            {"CONCILIACAO", "OPERACOES_EM_EXCECAO", QtdExcecoes, "Operacoes"},

            // FINANCIERO - CONCILIACION
            {"FINANCEIRO", "VALOR_CONCILIADO_1_A_1", ValorConciliado, "BRL"},
            {"FINANCEIRO", "VALOR_PENDENTE", ValorPendentes, "BRL"},
            {"FINANCEIRO", "VALOR_EM_EXCECAO", ValorExcecoes, "BRL"},

            // LIQUIDACIONES
            {"LIQUIDACOES", "LIQUIDACOES_SEM_OPERACAO", QtdLiquidacoesSemOperacao, "Liquidacoes"},

            // FINANCIERO - LIQUIDACIONES
            {"FINANCEIRO", "VALOR_BRUTO_SEM_OPERACAO", ValorBrutoSemOperacao, "BRL"},
            {"FINANCEIRO", "TAXAS_SEM_OPERACAO", ValorTaxasSemOperacao, "BRL"},
            {"FINANCEIRO", "LIQUIDO_SEM_OPERACAO", ValorLiquidoSemOperacao, "BRL"},

            // INDICADORES PORCENTUALES
            {"INDICADORES", "PERCENTUAL_CONCILIACAO_QTD", PercentualConciliacao, "Percentual"},
            {"INDICADORES", "PERCENTUAL_CONCILIACAO_FINANCEIRA", PercentualFinanceiro, "Percentual"}
        }
    )

in
    Resultado
;
