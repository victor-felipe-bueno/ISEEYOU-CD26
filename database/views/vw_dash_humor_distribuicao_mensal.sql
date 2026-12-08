USE [DB_I_SEE_YOU];
GO

-- Quantas vezes cada humor apareceu no mês e sua fatia (%) no total do mês.
CREATE OR ALTER VIEW dbo.vw_dash_humor_distribuicao_mensal
AS
WITH registro_humor_mes AS (
    SELECT
        rh.id_usuario,
        rh.id_humor,
        rh.nr_intensidade,
        DATEFROMPARTS(
            YEAR(DATEADD(HOUR, -3, rh.dt_registro)),
            MONTH(DATEADD(HOUR, -3, rh.dt_registro)),
            1
        ) AS dt_mes
    FROM dbo.TB_SY_REGISTRO_HUMOR AS rh
    INNER JOIN dbo.TB_SY_USUARIO AS u
        ON u.id_usuario = rh.id_usuario
    WHERE u.dt_exclusao IS NULL
)
SELECT
    rm.id_usuario,
    rm.dt_mes,
    h.id_humor,
    h.nm_humor,
    COUNT(*) AS qt_registros,
    CAST(
        100.0 * COUNT(*) / SUM(COUNT(*)) OVER (PARTITION BY rm.id_usuario, rm.dt_mes)
        AS DECIMAL(5,2)
    ) AS pc_registros_mes,
    CAST(AVG(CAST(rm.nr_intensidade AS DECIMAL(4,2))) AS DECIMAL(3,2)) AS nr_intensidade_media
FROM registro_humor_mes AS rm
INNER JOIN dbo.TB_SY_HUMOR AS h
    ON h.id_humor = rm.id_humor
GROUP BY rm.id_usuario, rm.dt_mes, h.id_humor, h.nm_humor;
GO
