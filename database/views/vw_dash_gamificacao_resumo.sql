USE [DB_I_SEE_YOU];
GO

-- Progresso geral do usuário: pontos, sequência, missões, conquistas, mundos e resgates.
CREATE OR ALTER VIEW dbo.vw_dash_gamificacao_resumo
AS
WITH pontos_usuario AS (
    SELECT
        id_usuario,
        SUM(CASE WHEN tp_movimentacao = 'C' THEN nr_pontos ELSE 0 END) AS qt_pontos_acumulados,
        SUM(CASE WHEN tp_movimentacao = 'C' THEN nr_pontos ELSE -nr_pontos END) AS qt_saldo_pontos
    FROM dbo.TB_SY_MOVIMENTACAO_PONTOS
    GROUP BY id_usuario
),
missoes_usuario AS (
    SELECT
        id_usuario,
        SUM(CASE WHEN fl_concluido = 1 THEN 1 ELSE 0 END) AS qt_missoes_concluidas,
        SUM(CASE WHEN fl_concluido = 0 THEN 1 ELSE 0 END) AS qt_missoes_em_andamento
    FROM dbo.TB_SY_A_USUARIO_MISSAO
    GROUP BY id_usuario
),
conquistas_usuario AS (
    SELECT id_usuario, COUNT(*) AS qt_conquistas_obtidas
    FROM dbo.TB_SY_A_USUARIO_CONQUISTA
    GROUP BY id_usuario
),
mundos_usuario AS (
    SELECT id_usuario, COUNT(*) AS qt_mundos_desbloqueados
    FROM dbo.TB_SY_A_USUARIO_MUNDO
    GROUP BY id_usuario
),
resgates_usuario AS (
    SELECT id_usuario, COUNT(*) AS qt_premios_resgatados
    FROM dbo.TB_SY_RESGATE_PREMIO
    GROUP BY id_usuario
),
total_catalogo AS (
    SELECT
        (SELECT COUNT(*) FROM dbo.TB_SY_MISSAO) AS qt_missoes_total,
        (SELECT COUNT(*) FROM dbo.TB_SY_CONQUISTA WHERE fl_ativo = 1) AS qt_conquistas_total,
        (SELECT COUNT(*) FROM dbo.TB_SY_MUNDO WHERE fl_ativo = 1) AS qt_mundos_total
)
SELECT
    u.id_usuario,
    ISNULL(u.nm_exibicao, 'Desconhecido') AS nm_exibicao,
    ISNULL(pu.qt_pontos_acumulados, 0) AS qt_pontos_acumulados,
    ISNULL(pu.qt_saldo_pontos, 0) AS qt_saldo_pontos,
    ISNULL(sq.nr_sequencia_atual, 0) AS nr_sequencia_atual,
    ISNULL(sq.nr_maior_sequencia, 0) AS nr_maior_sequencia,
    ISNULL(mu.qt_missoes_concluidas, 0) AS qt_missoes_concluidas,
    ISNULL(mu.qt_missoes_em_andamento, 0) AS qt_missoes_em_andamento,
    tc.qt_missoes_total,
    ISNULL(cu.qt_conquistas_obtidas, 0) AS qt_conquistas_obtidas,
    tc.qt_conquistas_total,
    CAST(
        100.0 * ISNULL(cu.qt_conquistas_obtidas, 0) / NULLIF(tc.qt_conquistas_total, 0)
        AS DECIMAL(5,2)
    ) AS pc_conquistas_obtidas,
    ISNULL(mn.qt_mundos_desbloqueados, 0) AS qt_mundos_desbloqueados,
    tc.qt_mundos_total,
    ISNULL(rg.qt_premios_resgatados, 0) AS qt_premios_resgatados
FROM dbo.TB_SY_USUARIO AS u
CROSS JOIN total_catalogo AS tc
LEFT JOIN pontos_usuario AS pu ON pu.id_usuario = u.id_usuario
LEFT JOIN dbo.TB_SY_SEQUENCIA AS sq ON sq.id_usuario = u.id_usuario
LEFT JOIN missoes_usuario AS mu ON mu.id_usuario = u.id_usuario
LEFT JOIN conquistas_usuario AS cu ON cu.id_usuario = u.id_usuario
LEFT JOIN mundos_usuario AS mn ON mn.id_usuario = u.id_usuario
LEFT JOIN resgates_usuario AS rg ON rg.id_usuario = u.id_usuario
WHERE u.dt_exclusao IS NULL;
GO
