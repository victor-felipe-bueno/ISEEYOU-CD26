USE [DB_I_SEE_YOU];
GO

-- Pontos por mês: créditos por origem, débitos e saldo acumulado.
CREATE OR ALTER VIEW dbo.vw_dash_pontos_extrato_mensal
AS
WITH movimentacao_mes AS (
    SELECT
        mp.id_usuario,
        mp.nr_pontos,
        mp.tp_movimentacao,
        mp.tp_origem,
        DATEFROMPARTS(
            YEAR(DATEADD(HOUR, -3, mp.dt_registro)),
            MONTH(DATEADD(HOUR, -3, mp.dt_registro)),
            1
        ) AS dt_mes
    FROM dbo.TB_SY_MOVIMENTACAO_PONTOS AS mp
    INNER JOIN dbo.TB_SY_USUARIO AS u
        ON u.id_usuario = mp.id_usuario
    WHERE u.dt_exclusao IS NULL
),
resumo_mes AS (
    SELECT
        id_usuario,
        dt_mes,
        SUM(CASE WHEN tp_movimentacao = 'C' AND tp_origem = 'M' THEN nr_pontos ELSE 0 END) AS qt_pontos_missao,
        SUM(CASE WHEN tp_movimentacao = 'C' AND tp_origem = 'Q' THEN nr_pontos ELSE 0 END) AS qt_pontos_conquista,
        SUM(CASE WHEN tp_movimentacao = 'C' AND tp_origem = 'S' THEN nr_pontos ELSE 0 END) AS qt_pontos_sequencia,
        SUM(CASE WHEN tp_movimentacao = 'C' AND tp_origem = 'A' THEN nr_pontos ELSE 0 END) AS qt_pontos_ajuste_credito,
        SUM(CASE WHEN tp_movimentacao = 'C' THEN nr_pontos ELSE 0 END) AS qt_pontos_creditados,
        SUM(CASE WHEN tp_movimentacao = 'D' THEN nr_pontos ELSE 0 END) AS qt_pontos_debitados
    FROM movimentacao_mes
    GROUP BY id_usuario, dt_mes
)
SELECT
    id_usuario,
    dt_mes,
    qt_pontos_missao,
    qt_pontos_conquista,
    qt_pontos_sequencia,
    qt_pontos_ajuste_credito,
    qt_pontos_creditados,
    qt_pontos_debitados,
    qt_pontos_creditados - qt_pontos_debitados AS qt_saldo_mes,
    SUM(qt_pontos_creditados - qt_pontos_debitados) OVER (
        PARTITION BY id_usuario
        ORDER BY dt_mes
        ROWS UNBOUNDED PRECEDING
    ) AS qt_saldo_acumulado
FROM resumo_mes;
GO
