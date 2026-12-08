USE [DB_I_SEE_YOU];
GO

-- Intensidade média do humor por dia da semana x período do dia, nos últimos 90 dias.
CREATE OR ALTER VIEW dbo.vw_dash_humor_mapa_calor
AS
WITH parametro_janela AS (
    SELECT 90 AS nr_dias_janela
),
registro_humor_local AS (
    SELECT
        rh.id_usuario,
        rh.nr_intensidade,
        DATEADD(HOUR, -3, rh.dt_registro) AS dt_registro_local
    FROM dbo.TB_SY_REGISTRO_HUMOR AS rh
    INNER JOIN dbo.TB_SY_USUARIO AS u
        ON u.id_usuario = rh.id_usuario
    CROSS JOIN parametro_janela AS pj
    WHERE u.dt_exclusao IS NULL
      AND rh.dt_registro >= DATEADD(DAY, -pj.nr_dias_janela, SYSUTCDATETIME())
),
registro_classificado AS (
    SELECT
        id_usuario,
        nr_intensidade,
        DATEDIFF(DAY, '19000101', CAST(dt_registro_local AS DATE)) % 7 + 1 AS nr_dia_semana,
        CASE
            WHEN DATEPART(HOUR, dt_registro_local) < 6 THEN 1
            WHEN DATEPART(HOUR, dt_registro_local) < 12 THEN 2
            WHEN DATEPART(HOUR, dt_registro_local) < 18 THEN 3
            ELSE 4
        END AS nr_periodo_dia
    FROM registro_humor_local
)
SELECT
    id_usuario,
    nr_dia_semana,
    CASE nr_dia_semana
        WHEN 1 THEN 'Seg' WHEN 2 THEN 'Ter' WHEN 3 THEN 'Qua' WHEN 4 THEN 'Qui'
        WHEN 5 THEN 'Sex' WHEN 6 THEN 'Sáb' WHEN 7 THEN 'Dom'
    END AS nm_dia_semana,
    nr_periodo_dia,
    CASE nr_periodo_dia
        WHEN 1 THEN 'Madrugada' WHEN 2 THEN 'Manhã' WHEN 3 THEN 'Tarde' WHEN 4 THEN 'Noite'
    END AS nm_periodo_dia,
    COUNT(*) AS qt_registros,
    CAST(AVG(CAST(nr_intensidade AS DECIMAL(4,2))) AS DECIMAL(3,2)) AS nr_intensidade_media
FROM registro_classificado
GROUP BY id_usuario, nr_dia_semana, nr_periodo_dia;
GO
