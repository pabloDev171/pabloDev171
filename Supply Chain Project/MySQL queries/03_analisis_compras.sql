USE supply_chain;

### Análisis de los tiempos de entrega por proveedores

# %OTD y retraso medio de los pedidos que llegan tarde
# (NULL si el proveedor no tiene ningún pedido tarde)
SELECT
    c.id_proveedor,
    p.proveedor,
    p.pais,
    COUNT(*)                                            AS total_pedidos,
    SUM(c.OTD)                                          AS pedidos_a_tiempo,
    ROUND(AVG(c.OTD) * 100, 2)                          AS pct_otd,
    ROUND(
        AVG(CASE WHEN c.OTD = 0 THEN c.tiempo_real - c.tiempo_estimado END)
    , 0)                                                AS retraso_medio_dias
FROM vw_fact_compras AS c
JOIN vw_dim_proveedor AS p
    ON c.id_proveedor = p.id_proveedor
GROUP BY c.id_proveedor, p.proveedor, p.pais
ORDER BY pct_otd DESC, retraso_medio_dias ASC;

# Lead time medio real
SELECT
    c.id_proveedor,
    p.proveedor,
    p.pais,
    COUNT(*)                                            AS total_pedidos,
    ROUND(AVG(c.tiempo_real), 2)                        AS tiempo_medio_dias
FROM vw_fact_compras AS c
JOIN vw_dim_proveedor AS p
    ON c.id_proveedor = p.id_proveedor
GROUP BY c.id_proveedor, p.proveedor, p.pais
ORDER BY tiempo_medio_dias ASC;

# Desviación media del lead time real frente al estimado (%)
SELECT
    c.id_proveedor,
    p.proveedor,
    p.pais,
    COUNT(*)                                            AS total_pedidos,
    ROUND(AVG(
        (c.tiempo_real - c.tiempo_estimado) / NULLIF(c.tiempo_estimado, 0)
    ) * 100, 2)                                         AS pct_desviacion_tiempo
FROM vw_fact_compras AS c
JOIN vw_dim_proveedor AS p
    ON c.id_proveedor = p.id_proveedor
GROUP BY c.id_proveedor, p.proveedor, p.pais
ORDER BY pct_desviacion_tiempo ASC;


### Análisis del gasto y precio por proveedores

# Gasto y peso de cada proveedor sobre el gasto total
SELECT
    c.id_proveedor,
    p.proveedor,
    p.pais,
    COUNT(*)                                            AS total_pedidos,
    ROUND(SUM(c.coste_total), 2)                        AS gasto,
    ROUND(
        SUM(c.coste_total) * 100 / NULLIF(SUM(SUM(c.coste_total)) OVER (), 0)
    , 2)                                                AS pct_gasto
FROM vw_fact_compras AS c
JOIN vw_dim_proveedor AS p
    ON c.id_proveedor = p.id_proveedor
GROUP BY c.id_proveedor, p.proveedor, p.pais
ORDER BY pct_gasto DESC;

# Índice de precio: precio pagado frente a la media de cada producto
# 100 = media del producto | 85 = un 15 % más barato | 115 = un 15 % más caro
WITH base AS (
    SELECT
        id_proveedor,
        cantidad,
        coste_unitario,
        AVG(coste_unitario) OVER (PARTITION BY id_producto) AS coste_medio_producto
    FROM vw_fact_compras
)
SELECT
    b.id_proveedor,
    p.proveedor,
    p.pais,
    COUNT(*)                                            AS total_pedidos,
    ROUND(
        SUM(b.cantidad * b.coste_unitario) * 100
        / NULLIF(SUM(b.cantidad * b.coste_medio_producto), 0)
    , 2)                                                AS indice_precio,
    ROUND(
        SUM(b.cantidad * b.coste_unitario) * 100
        / NULLIF(SUM(b.cantidad * b.coste_medio_producto), 0) - 100
    , 2)                                                AS pct_indice
FROM base AS b
JOIN vw_dim_proveedor AS p
    ON b.id_proveedor = p.id_proveedor
GROUP BY b.id_proveedor, p.proveedor, p.pais
ORDER BY indice_precio ASC;
