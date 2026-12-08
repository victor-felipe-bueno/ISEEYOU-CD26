USE [DB_I_SEE_YOU];
GO

-- Humor por dia: quantidade, intensidade e humor predominante (empate: maior intensidade, depois menor id).
CREATE OR ALTER VIEW dbo.vw_dash_humor_diario
AS
WITH registro_humor_local AS (
    SELECT
        rh.id_usuario,
        rh.id_humor,
        rh.nr_intensidade,
        CAST(DATEADD(HOUR, -3, rh.dt_registro) AS DATE) AS dt_dia
    FROM dbo.TB_SY_REGISTRO_HUMOR AS rh
    INNER JOIN dbo.TB_SY_USUARIO AS u
        ON u.id_usuario = rh.id_usuario
    WHERE u.dt_exclusao IS NULL
),
ranking_humor_dia AS (
    SELECT
        id_usuario,
        dt_dia,
        id_humor,
        ROW_NUMBER() OVER (
            PARTITION BY id_usuario, dt_dia
            ORDER BY COUNT(*) DESC, MAX(nr_intensidade) DESC, id_humor
        ) AS nr_posicao
    FROM registro_humor_local
    GROUP BY id_usuario, dt_dia, id_humor
),
resumo_dia AS (
    SELECT
        id_usuario,
        dt_dia,
        COUNT(*) AS qt_registros,
        CAST(AVG(CAST(nr_intensidade AS DECIMAL(4,2))) AS DECIMAL(3,2)) AS nr_intensidade_media,
        MAX(nr_intensidade) AS nr_intensidade_maxima
    FROM registro_humor_local
    GROUP BY id_usuario, dt_dia
)
SELECT
    rd.id_usuario,
    rd.dt_dia,
    DATEADD(DAY, -(DATEDIFF(DAY, '19000101', rd.dt_dia) % 7), rd.dt_dia) AS dt_inicio_semana,
    rd.qt_registros,
    rd.nr_intensidade_media,
    rd.nr_intensidade_maxima,
    h.id_humor AS id_humor_predominante,
    h.nm_humor AS nm_humor_predominante
FROM resumo_dia AS rd
INNER JOIN ranking_humor_dia AS rk
    ON rk.id_usuario = rd.id_usuario
   AND rk.dt_dia = rd.dt_dia
   AND rk.nr_posicao = 1
INNER JOIN dbo.TB_SY_HUMOR AS h
    ON h.id_humor = rk.id_humor;
GO
