USE [DB_I_SEE_YOU];
GO

-- Pares (pico de estresse, horas dormidas) dos dias que têm os dois registros. Coincidência, não causa.
CREATE OR ALTER VIEW vw_correlacao_sono_estresse AS (
SELECT
    e.id_usuario,
    ISNULL(u.nm_exibicao, 'Desconhecido') AS nm_exibicao,
    e.nr_pico,
    s.nr_horas_dormidas,
    e.dt_dia

FROM vw_estresse_semanal e
INNER JOIN vw_sono_semanal s
ON e.id_usuario = s.id_usuario AND e.dt_dia = s.dt_dia

LEFT JOIN TB_SY_USUARIO u
ON e.id_usuario = u.id_usuario
);
GO
