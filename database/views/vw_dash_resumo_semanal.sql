USE [DB_I_SEE_YOU];
GO

-- Indicadores da semana e variação em relação à semana imediatamente anterior (vazio se ela não teve dados).
CREATE OR ALTER VIEW dbo.vw_dash_resumo_semanal
AS
WITH bem_estar_semana AS (
    SELECT
        id_usuario,
        dt_inicio_semana,
        COUNT(*) AS qt_dias_com_registro,
        CAST(AVG(nr_estresse_medio) AS DECIMAL(3,2)) AS nr_estresse_medio,
        CAST(AVG(nr_horas_sono) AS DECIMAL(4,2)) AS nr_horas_sono_media,
        CAST(AVG(nr_qualidade_sono_media) AS DECIMAL(3,2)) AS nr_qualidade_sono_media
    FROM dbo.vw_dash_bem_estar_diario
    GROUP BY id_usuario, dt_inicio_semana
),
credito_local AS (
    SELECT
        id_usuario,
        nr_pontos,
        CAST(DATEADD(HOUR, -3, dt_registro) AS DATE) AS dt_dia
    FROM dbo.TB_SY_MOVIMENTACAO_PONTOS
    WHERE tp_movimentacao = 'C'
),
credito_semana AS (
    SELECT
        id_usuario,
        nr_pontos,
        DATEADD(DAY, -(DATEDIFF(DAY, '19000101', dt_dia) % 7), dt_dia) AS dt_inicio_semana
    FROM credito_local
),
pontos_semana AS (
    SELECT
        id_usuario,
        dt_inicio_semana,
        SUM(nr_pontos) AS qt_pontos_ganhos
    FROM credito_semana
    GROUP BY id_usuario, dt_inicio_semana
),
semana_com_atividade AS (
    SELECT id_usuario, dt_inicio_semana FROM bem_estar_semana
    UNION
    SELECT id_usuario, dt_inicio_semana FROM pontos_semana
),
resumo AS (
    SELECT
        s.id_usuario,
        s.dt_inicio_semana,
        ISNULL(bs.qt_dias_com_registro, 0) AS qt_dias_com_registro,
        bs.nr_estresse_medio,
        bs.nr_horas_sono_media,
        bs.nr_qualidade_sono_media,
        ISNULL(ps.qt_pontos_ganhos, 0) AS qt_pontos_ganhos
    FROM semana_com_atividade AS s
    INNER JOIN dbo.TB_SY_USUARIO AS u
        ON u.id_usuario = s.id_usuario
    LEFT JOIN bem_estar_semana AS bs
        ON bs.id_usuario = s.id_usuario AND bs.dt_inicio_semana = s.dt_inicio_semana
    LEFT JOIN pontos_semana AS ps
        ON ps.id_usuario = s.id_usuario AND ps.dt_inicio_semana = s.dt_inicio_semana
    WHERE u.dt_exclusao IS NULL
)
SELECT
    atual.id_usuario,
    atual.dt_inicio_semana,
    DATEADD(DAY, 6, atual.dt_inicio_semana) AS dt_fim_semana,
    atual.qt_dias_com_registro,
    atual.nr_estresse_medio,
    atual.nr_estresse_medio - anterior.nr_estresse_medio AS nr_variacao_estresse,
    atual.nr_horas_sono_media,
    atual.nr_horas_sono_media - anterior.nr_horas_sono_media AS nr_variacao_horas_sono,
    atual.nr_qualidade_sono_media,
    atual.qt_pontos_ganhos
FROM resumo AS atual
LEFT JOIN resumo AS anterior
    ON anterior.id_usuario = atual.id_usuario
   AND anterior.dt_inicio_semana = DATEADD(DAY, -7, atual.dt_inicio_semana);
GO
