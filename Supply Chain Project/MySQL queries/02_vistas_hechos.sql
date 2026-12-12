USE supply_chain;

### Hechos: una fila por línea de pedido, solo IDs, fechas, cantidades e importes
# Los nombres, países y categorías se sacan de las dimensiones

# Compras a proveedores
CREATE OR REPLACE VIEW vw_fact_compras AS
SELECT
    po.PO_ID                                            AS id_pedido,
    po.Supplier_ID                                      AS id_proveedor,
    po.Raw_Material_ID                                  AS id_producto,
    po.Order_Quantity                                   AS cantidad,
    po.Unit_Cost                                        AS coste_unitario,
    po.Total_Cost                                       AS coste_total,
    po.Order_Date                                       AS fecha_pedido,
    po.Delivery_Date_Planned                            AS ETA,
    po.Delivery_Date_Actual                             AS ATA,
    DATEDIFF(po.Delivery_Date_Planned, po.Order_Date)   AS tiempo_estimado,
    DATEDIFF(po.Delivery_Date_Actual, po.Order_Date)    AS tiempo_real,
    # NULL si aún no ha llegado: así no cuenta como retraso
    CASE
        WHEN po.Delivery_Date_Actual IS NULL THEN NULL
        WHEN po.Delivery_Date_Actual <= po.Delivery_Date_Planned THEN 1
        ELSE 0
    END                                                 AS OTD
FROM procurement_orders AS po;

# Ventas a clientes
CREATE OR REPLACE VIEW vw_fact_ventas AS
SELECT
    so.Order_ID                                         AS id_pedido,
    so.Customer_ID                                      AS id_cliente,
    so.Product_ID                                       AS id_producto,
    so.Order_Status                                     AS estado,
    so.Order_Quantity                                   AS cantidad,
    so.Unit_Price                                       AS precio_venta,
    so.Discount                                         AS descuento,
    so.Order_Quantity * so.Unit_Price * (1 - so.Discount)       AS facturacion,
    so.COGS                                             AS coste_ventas,    # COGS es el total de la línea, no unitario
    so.Order_Quantity * so.Unit_Price * (1 - so.Discount)
        - so.COGS                                       AS margen,
    so.Shipping_Mode                                    AS modo_envio,
    so.Shipping_Carrier                                 AS carrier,
    so.Order_Date                                       AS fecha_pedido,
    so.Shipping_Date_Scheduled                          AS ETD,
    so.Shipping_Date_Actual                             AS ATD,
    DATEDIFF(so.Shipping_Date_Scheduled, so.Order_Date) AS tiempo_estimado_envio,
    DATEDIFF(so.Shipping_Date_Actual, so.Order_Date)    AS tiempo_real_envio,
    CASE
        WHEN so.Shipping_Date_Actual IS NULL THEN NULL
        WHEN so.Shipping_Date_Actual <= so.Shipping_Date_Scheduled THEN 1
        ELSE 0
    END                                                 AS envio_a_tiempo
FROM sales_orders AS so;

SELECT * FROM vw_fact_compras;
SELECT * FROM vw_fact_ventas;
