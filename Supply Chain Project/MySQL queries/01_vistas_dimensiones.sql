USE supply_chain;

### Dimensiones: una fila por producto, proveedor y cliente
# Power BI las relaciona 1 a muchos con las vistas de hechos

# Productos (sirve para compras y ventas: Raw_Material_ID = Product_ID)
CREATE OR REPLACE VIEW vw_dim_producto AS
SELECT
    pm.Product_ID                                       AS id_producto,
    pm.SKU                                              AS sku,
    pm.Product_Name                                     AS producto,
    pm.Category                                         AS categoria,
    pm.Subcategory                                      AS subcategoria,
    pm.Unit_Cost                                        AS coste_estandar,
    pm.Standard_Price                                   AS precio_estandar,
    pm.Launch_Date                                      AS fecha_lanzamiento,
    pm.Discontinuation_Date                             AS fecha_descatalogacion
FROM product_master AS pm;

# Proveedores
CREATE OR REPLACE VIEW vw_dim_proveedor AS
SELECT
    sup.Supplier_ID                                     AS id_proveedor,
    sup.Supplier_Name                                   AS proveedor,
    sup.Country                                         AS pais,
    sup.Region                                          AS region,
    sup.On_Time_Delivery_Rate                           AS otd_historico,
    sup.Certification_Level                             AS certificacion,
    sup.Preferred_Supplier_Flag                         AS preferente
FROM supplier_master AS sup;

# Clientes
CREATE OR REPLACE VIEW vw_dim_cliente AS
SELECT
    cm.Customer_ID                                      AS id_cliente,
    cm.Customer_Name                                    AS cliente,
    cm.Industry                                         AS industria,
    cm.Market_Segment                                   AS segmento,
    cm.Country                                          AS pais,
    cm.City                                             AS ciudad
FROM customer_master AS cm;

SELECT * FROM vw_dim_producto;
SELECT * FROM vw_dim_proveedor;
SELECT * FROM vw_dim_cliente;