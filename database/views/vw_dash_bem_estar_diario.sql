USE [DB_I_SEE_YOU];
GO

-- Um registro por dia com qualquer registro de humor, estresse ou sono. Vazio = não registrado, não zero.
CREATE OR ALTER VIEW dbo.vw_dash_bem_estar_diario
AS
WITH estresse_dia AS (
    SELECT
        id_usuario,
        CAST(DATEADD(HOUR, -3, dt_registro) AS DATE) AS dt_dia,
        CAST(AVG(CAST(nr_nivel AS DECIMAL(4,2))) AS DECIMAL(3,2)) AS nr_estresse_medio,
        MAX(nr_nivel) AS nr_estresse_pico
    FROM dbo.TB_SY_MNT_ESTRESSE
    GROUP BY id_usuario, CAST(DATEADD(HOUR, -3, dt_registro) AS DATE)
),
sono_dia AS (
    SELECT
        id_usuario,
        CAST(DATEADD(HOUR, -3, dt_fim) AS DATE) AS dt_dia,
        CAST(SUM(DATEDIFF(MINUTE, dt_inicio, dt_fim)) / 60.0 AS DECIMAL(4,2)) AS nr_horas_sono,
        CAST(AVG(CAST(nr_qualidade AS DECIMAL(4,2))) AS DECIMAL(3,2)) AS nr_qualidade_sono_media,
        SUM(nr_despertares) AS qt_despertares
    FROM dbo.TB_SY_MNT_SONO
    GROUP BY id_usuario, CAST(DATEADD(HOUR, -3, dt_fim) AS DATE)
),
dia_com_registro AS (
    SELECT id_usuario, dt_dia FROM dbo.vw_dash_humor_diario
    UNION
    SELECT id_usuario, dt_dia FROM estresse_dia
    UNION
    SELECT id_usuario, dt_dia FROM sono_dia
)
SELECT
    d.id_usuario,
    d.dt_dia,
    DATEADD(DAY, -(DATEDIFF(DAY, '19000101', d.dt_dia) % 7), d.dt_dia) AS dt_inicio_semana,
    hd.nm_humor_predominante,
    hd.nr_intensidade_media AS nr_intensidade_humor_media,
    ed.nr_estresse_medio,
    ed.nr_estresse_pico,
    sd.nr_horas_sono,
    sd.nr_qualidade_sono_media,
    sd.qt_despertares
FROM dia_com_registro AS d
INNER JOIN dbo.TB_SY_USUARIO AS u
    ON u.id_usuario = d.id_usuario
LEFT JOIN dbo.vw_dash_humor_diario AS hd
    ON hd.id_usuario = d.id_usuario AND hd.dt_dia = d.dt_dia
LEFT JOIN estresse_dia AS ed
    ON ed.id_usuario = d.id_usuario AND ed.dt_dia = d.dt_dia
LEFT JOIN sono_dia AS sd
    ON sd.id_usuario = d.id_usuario AND sd.dt_dia = d.dt_dia
WHERE u.dt_exclusao IS NULL;
GO
