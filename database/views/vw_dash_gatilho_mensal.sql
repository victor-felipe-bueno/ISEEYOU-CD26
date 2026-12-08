USE [DB_I_SEE_YOU];
GO

-- Gatilhos de estresse por mês: ocorrências, nível médio e ranking (1 = mais frequente).
CREATE OR ALTER VIEW dbo.vw_dash_gatilho_mensal
AS
WITH estresse_gatilho_mes AS (
    SELECT
        e.id_usuario,
        eg.id_gatilho,
        e.nr_nivel,
        DATEFROMPARTS(
            YEAR(DATEADD(HOUR, -3, e.dt_registro)),
            MONTH(DATEADD(HOUR, -3, e.dt_registro)),
            1
        ) AS dt_mes
    FROM dbo.TB_SY_MNT_ESTRESSE AS e
    INNER JOIN dbo.TB_SY_A_ESTRESSE_GATILHO AS eg
        ON eg.id_estresse = e.id_estresse
    INNER JOIN dbo.TB_SY_USUARIO AS u
        ON u.id_usuario = e.id_usuario
    WHERE u.dt_exclusao IS NULL
)
SELECT
    egm.id_usuario,
    egm.dt_mes,
    g.id_gatilho,
    g.nm_gatilho,
    COUNT(*) AS qt_ocorrencias,
    CAST(AVG(CAST(egm.nr_nivel AS DECIMAL(4,2))) AS DECIMAL(3,2)) AS nr_nivel_medio,
    DENSE_RANK() OVER (
        PARTITION BY egm.id_usuario, egm.dt_mes
        ORDER BY COUNT(*) DESC
    ) AS nr_ranking_mes
FROM estresse_gatilho_mes AS egm
INNER JOIN dbo.TB_SY_GATILHO AS g
    ON g.id_gatilho = egm.id_gatilho
GROUP BY egm.id_usuario, egm.dt_mes, g.id_gatilho, g.nm_gatilho;
GO
