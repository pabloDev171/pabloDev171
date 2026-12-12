USE supply_chain;

# Solo pedidos completados: los cancelados y pendientes inflarían la facturación

### Facturación y margen

# Top 20 clientes por facturación
SELECT
    v.id_cliente,
    c.cliente,
    c.segmento,
    c.pais,
    COUNT(*)                                            AS total_pedidos,
    ROUND(SUM(v.facturacion), 2)                        AS facturacion,
    ROUND(SUM(v.margen), 2)                             AS margen,
    ROUND(SUM(v.margen) * 100 / NULLIF(SUM(v.facturacion), 0), 2) AS pct_margen
FROM vw_fact_ventas AS v
JOIN vw_dim_cliente AS c
    ON v.id_cliente = c.id_cliente
WHERE v.estado = 'Completed'
GROUP BY v.id_cliente, c.cliente, c.segmento, c.pais
ORDER BY facturacion DESC
LIMIT 20;

# Facturación y margen por segmento (B2B / B2C)
SELECT
    c.segmento,
    COUNT(*)                                            AS total_pedidos,
    ROUND(SUM(v.facturacion), 2)                        AS facturacion,
    ROUND(SUM(v.facturacion) * 100 / SUM(SUM(v.facturacion)) OVER (), 2) AS pct_facturacion,
    ROUND(SUM(v.margen), 2)                             AS margen,
    ROUND(SUM(v.margen) * 100 / NULLIF(SUM(v.facturacion), 0), 2) AS pct_margen
FROM vw_fact_ventas AS v
JOIN vw_dim_cliente AS c
    ON v.id_cliente = c.id_cliente
WHERE v.estado = 'Completed'
GROUP BY c.segmento
ORDER BY facturacion DESC;

# Facturación y margen por categoría de producto
SELECT
    p.categoria,
    SUM(v.cantidad)                                     AS unidades,
    ROUND(SUM(v.facturacion), 2)                        AS facturacion,
    ROUND(SUM(v.margen), 2)                             AS margen,
    ROUND(SUM(v.margen) * 100 / NULLIF(SUM(v.facturacion), 0), 2) AS pct_margen,
    ROUND(AVG(v.descuento) * 100, 2)                    AS descuento_medio
FROM vw_fact_ventas AS v
JOIN vw_dim_producto AS p
    ON v.id_producto = p.id_producto
WHERE v.estado = 'Completed'
GROUP BY p.categoria
ORDER BY facturacion DESC;


### Cumplimiento de envíos

# %envíos a tiempo y retraso medio por carrier y modo de envío
SELECT
    carrier,
    modo_envio,
    COUNT(*)                                            AS total_pedidos,
    ROUND(AVG(envio_a_tiempo) * 100, 2)                 AS pct_a_tiempo,
    ROUND(
        AVG(CASE WHEN envio_a_tiempo = 0 THEN tiempo_real_envio - tiempo_estimado_envio END)
    , 1)                                                AS retraso_medio_dias
FROM vw_fact_ventas
WHERE estado = 'Completed'
GROUP BY carrier, modo_envio
ORDER BY carrier, pct_a_tiempo DESC;


### Evolución mensual

# Facturación, margen y %cancelados por mes
SELECT
    DATE_FORMAT(fecha_pedido, '%Y-%m')                  AS mes,
    SUM(estado = 'Completed')                           AS pedidos_completados,
    ROUND(SUM(CASE WHEN estado = 'Completed' THEN facturacion END), 2) AS facturacion,
    ROUND(SUM(CASE WHEN estado = 'Completed' THEN margen END), 2)      AS margen,
    ROUND(AVG(estado = 'Cancelled') * 100, 2)           AS pct_cancelados
FROM vw_fact_ventas
GROUP BY mes
ORDER BY mes;
