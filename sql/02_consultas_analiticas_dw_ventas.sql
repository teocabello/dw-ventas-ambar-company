/* =========================================================================
   02. CONSULTAS ANALÍTICAS Y VALIDACIÓN INTEGRAL SOBRE DW_VENTAS
   Proyecto : Evaluación Final — Introducción a la Ciencia de Datos (Ambar Company)
   Grupo 04 : Diego Cabello Venturo, Maurixio Machaca Perez, Rafael Vega Leon
   ========================================================================= */

USE DW_VENTAS;
GO

-- 1. Integridad referencial en las 7 dimensiones (todas las columnas deben ser 0)
SELECT
    (SELECT COUNT(*) FROM dbo.FactVentas fv  LEFT JOIN dbo.DimCliente    d ON fv.ClienteKey      = d.ClienteKey    WHERE d.ClienteKey    IS NULL) AS Huerf_FV_Cliente,
    (SELECT COUNT(*) FROM dbo.FactVentas fv  LEFT JOIN dbo.DimProducto   d ON fv.ProductoKey     = d.ProductoKey   WHERE d.ProductoKey   IS NULL) AS Huerf_FV_Producto,
    (SELECT COUNT(*) FROM dbo.FactVentas fv  LEFT JOIN dbo.DimTerritorio d ON fv.TerritorioKey   = d.TerritorioKey WHERE d.TerritorioKey IS NULL) AS Huerf_FV_Territorio,
    (SELECT COUNT(*) FROM dbo.FactVentas fv  LEFT JOIN dbo.DimVendedor   d ON fv.VendedorKey     = d.VendedorKey   WHERE d.VendedorKey   IS NULL) AS Huerf_FV_Vendedor,
    (SELECT COUNT(*) FROM dbo.FactVentas fv  LEFT JOIN dbo.DimMoneda     d ON fv.MonedaKey       = d.MonedaKey     WHERE d.MonedaKey     IS NULL) AS Huerf_FV_Moneda,
    (SELECT COUNT(*) FROM dbo.FactVentas fv  LEFT JOIN dbo.DimTiempo     d ON fv.TiempoPedidoKey = d.TiempoKey     WHERE d.TiempoKey     IS NULL) AS Huerf_FV_Tiempo,
    (SELECT COUNT(*) FROM dbo.FactPedidos fp LEFT JOIN dbo.DimCanal      d ON fp.CanalKey        = d.CanalKey      WHERE d.CanalKey      IS NULL) AS Huerf_FP_Canal;

-- 2. Panorama financiero consolidado y control logístico (FactPedidos)
SELECT
    COUNT(*)                                                                  AS PedidosUnicos,
    CAST(SUM(SubTotal) AS DECIMAL(18,2))                                      AS VentasNetas_USD,
    CAST(SUM(TaxAmt) AS DECIMAL(18,2))                                        AS Impuestos_USD,
    CAST(SUM(TaxAmt) * 100.0 / SUM(SubTotal) AS DECIMAL(5,1))                 AS Pct_Impuestos,
    CAST(SUM(Freight) AS DECIMAL(18,2))                                       AS Flete_USD,
    CAST(SUM(Freight) * 100.0 / SUM(SubTotal) AS DECIMAL(5,1))                AS Pct_Flete,
    CAST(SUM(TotalDue) AS DECIMAL(18,2))                                      AS FacturacionTotal_USD,
    CAST(SUM(COGS_Pedido) AS DECIMAL(18,2))                                   AS COGS_USD,
    CAST(SUM(UtilidadBruta_Pedido) AS DECIMAL(18,2))                          AS UtilidadBruta_USD,
    CAST(SUM(UtilidadBruta_Pedido) * 100.0 / SUM(SubTotal) AS DECIMAL(5,1))   AS MargenGlobal_Pct,
    CAST(AVG(SubTotal) AS DECIMAL(18,2))                                      AS TicketPromedio_USD,
    MIN(DiasEnvio)                                                            AS MinDiasEnvio,
    MAX(DiasEnvio)                                                            AS MaxDiasEnvio,
    SUM(CAST(EntregaTardia AS INT))                                           AS EntregasTardias
FROM dbo.FactPedidos;

-- 3. Rentabilidad por canal (FactPedidos + DimCanal)
SELECT
    c.NombreCanal,
    COUNT(*)                                                                  AS Pedidos,
    CAST(SUM(fp.SubTotal) AS DECIMAL(18,2))                                   AS VentasNetas_USD,
    CAST(SUM(fp.COGS_Pedido) AS DECIMAL(18,2))                                AS COGS_USD,
    CAST(SUM(fp.UtilidadBruta_Pedido) AS DECIMAL(18,2))                       AS UtilidadBruta_USD,
    CAST(SUM(fp.UtilidadBruta_Pedido) * 100.0 / SUM(fp.SubTotal) AS DECIMAL(5,1)) AS Margen_Pct,
    CAST(AVG(fp.SubTotal) AS DECIMAL(18,2))                                   AS TicketPromedio_USD
FROM dbo.FactPedidos AS fp
INNER JOIN dbo.DimCanal AS c ON fp.CanalKey = c.CanalKey
GROUP BY c.NombreCanal
ORDER BY VentasNetas_USD DESC;

-- 4. Segmentación por tipo de cliente (FactPedidos + DimCliente)
SELECT
    dc.TipoCliente,
    COUNT(DISTINCT dc.ClienteKey)                                             AS ClientesActivos,
    COUNT(fp.PedidoKey)                                                       AS Pedidos,
    CAST(SUM(fp.SubTotal) AS DECIMAL(18,2))                                   AS VentasNetas_USD,
    CAST(SUM(fp.UtilidadBruta_Pedido) AS DECIMAL(18,2))                       AS UtilidadBruta_USD,
    CAST(SUM(fp.UtilidadBruta_Pedido) * 100.0 / SUM(fp.SubTotal) AS DECIMAL(5,1)) AS Margen_Pct
FROM dbo.FactPedidos AS fp
INNER JOIN dbo.DimCliente AS dc ON fp.ClienteKey = dc.ClienteKey
GROUP BY dc.TipoCliente;

-- 5. Evolución anual por canal y margen global (DimTiempo + DimCanal)
SELECT
    t.Anio,
    CAST(SUM(CASE WHEN c.CanalKey = 1 THEN fp.SubTotal ELSE 0 END) AS DECIMAL(18,2))             AS Ventas_Online,
    CAST(SUM(CASE WHEN c.CanalKey = 1 THEN fp.UtilidadBruta_Pedido ELSE 0 END) AS DECIMAL(18,2)) AS Util_Online,
    CAST(SUM(CASE WHEN c.CanalKey = 0 THEN fp.SubTotal ELSE 0 END) AS DECIMAL(18,2))             AS Ventas_Reseller,
    CAST(SUM(CASE WHEN c.CanalKey = 0 THEN fp.UtilidadBruta_Pedido ELSE 0 END) AS DECIMAL(18,2)) AS Util_Reseller,
    CAST(SUM(fp.SubTotal) AS DECIMAL(18,2))                                                      AS Ventas_Totales,
    CAST(SUM(fp.UtilidadBruta_Pedido) * 100.0 / SUM(fp.SubTotal) AS DECIMAL(5,1))                AS MargenGlobal_Pct
FROM dbo.FactPedidos AS fp
INNER JOIN dbo.DimTiempo AS t ON fp.TiempoPedidoKey = t.TiempoKey
INNER JOIN dbo.DimCanal  AS c ON fp.CanalKey        = c.CanalKey
GROUP BY t.Anio
ORDER BY t.Anio;

-- 6. Quiebre operativo mensual 2025 con función de ventana LAG()
WITH Mensual2025 AS (
    SELECT
        t.Anio, t.Mes, t.NombreMes,
        COUNT(*) AS Pedidos,
        SUM(CASE WHEN c.CanalKey = 1 THEN fp.SubTotal ELSE 0 END) AS Ventas_Online,
        SUM(CASE WHEN c.CanalKey = 0 THEN fp.SubTotal ELSE 0 END) AS Ventas_Reseller,
        SUM(fp.SubTotal)                                          AS Ventas_Totales
    FROM dbo.FactPedidos AS fp
    INNER JOIN dbo.DimTiempo AS t ON fp.TiempoPedidoKey = t.TiempoKey
    INNER JOIN dbo.DimCanal  AS c ON fp.CanalKey        = c.CanalKey
    WHERE t.Anio = 2025
    GROUP BY t.Anio, t.Mes, t.NombreMes
)
SELECT
    Anio, Mes, NombreMes, Pedidos,
    CAST(Ventas_Online AS DECIMAL(18,2))   AS Ventas_Online,
    CAST(Ventas_Reseller AS DECIMAL(18,2)) AS Ventas_Reseller,
    CAST(Ventas_Totales AS DECIMAL(18,2))  AS Ventas_Totales,
    CAST((Ventas_Totales - LAG(Ventas_Totales) OVER (ORDER BY Mes)) * 100.0
         / NULLIF(LAG(Ventas_Totales) OVER (ORDER BY Mes), 0) AS DECIMAL(6,1)) AS Var_Mensual_Pct
FROM Mensual2025
ORDER BY Mes;

-- 7. Desempeño por categoría y Top 6 subcategorías en pérdida B2B (FactVentas + DimProducto)
SELECT
    dp.Categoria,
    COUNT(DISTINCT fv.SalesOrderID) AS PedidosUnicos,
    SUM(fv.Cantidad)                AS UnidadesVendidas,
    CAST(SUM(fv.ImporteVenta) AS DECIMAL(18,2)) AS VentasTotales_USD,
    CAST(SUM(fv.UtilidadBruta) AS DECIMAL(18,2)) AS UtilidadBruta_USD,
    CAST(SUM(fv.UtilidadBruta) * 100.0 / SUM(fv.ImporteVenta) AS DECIMAL(5,1)) AS Margen_Pct
FROM dbo.FactVentas AS fv
INNER JOIN dbo.DimProducto AS dp ON fv.ProductoKey = dp.ProductoKey
GROUP BY dp.Categoria
ORDER BY VentasTotales_USD DESC;

SELECT TOP 6
    dp.Subcategoria,
    COUNT(*)                                                              AS Lineas_B2B,
    SUM(CAST(fv.FlagMargenNegativo AS INT))                               AS LineasBajoCosto,
    CAST(SUM(fv.ImporteVenta) AS DECIMAL(18,2))                           AS VentasNetas_B2B,
    CAST(SUM(fv.UtilidadBruta) AS DECIMAL(18,2))                          AS UtilidadBruta_B2B,
    CAST(SUM(fv.UtilidadBruta) * 100.0 / SUM(fv.ImporteVenta) AS DECIMAL(5,1)) AS Margen_Pct
FROM dbo.FactVentas AS fv
INNER JOIN dbo.DimProducto AS dp ON fv.ProductoKey = dp.ProductoKey
WHERE fv.CanalKey = 0
GROUP BY dp.Subcategoria
ORDER BY UtilidadBruta_B2B ASC;

-- 8. Diagnóstico bajo costo y correlación de Pearson (r = 0.949)
WITH Pares AS (
    SELECT CAST(dp.CostoEstandar AS FLOAT) AS x, CAST(fv.PrecioUnitario AS FLOAT) AS y,
           fv.FlagMargenNegativo, fv.Descuento, fv.UtilidadBruta
    FROM dbo.FactVentas AS fv
    INNER JOIN dbo.DimProducto AS dp ON fv.ProductoKey = dp.ProductoKey
)
SELECT
    COUNT(*)                                                                                   AS TotalLineas,
    SUM(CAST(FlagMargenNegativo AS INT))                                                       AS LineasBajoCosto,
    CAST(SUM(CAST(FlagMargenNegativo AS INT)) * 100.0 / COUNT(*) AS DECIMAL(5,1))              AS Pct_BajoCosto,
    SUM(CASE WHEN FlagMargenNegativo = 1 AND Descuento = 0 THEN 1 ELSE 0 END)                  AS BajoCosto_SinDescuento,
    CAST(SUM(CASE WHEN FlagMargenNegativo = 1 THEN UtilidadBruta ELSE 0 END) AS DECIMAL(18,2)) AS PerdidaBajoCosto_USD,
    ROUND((CAST(COUNT(*) AS FLOAT) * SUM(x * y) - SUM(x) * SUM(y)) /
          SQRT((CAST(COUNT(*) AS FLOAT) * SUM(x * x) - POWER(SUM(x), 2)) *
               (CAST(COUNT(*) AS FLOAT) * SUM(y * y) - POWER(SUM(y), 2))), 4)                  AS Pearson_r
FROM Pares;

-- 9. Rentabilidad por territorio (FactPedidos + DimTerritorio)
SELECT
    dt.GrupoTerritorio, dt.NombreTerritorio, dt.CodigoPais,
    COUNT(*)                                                                  AS Pedidos,
    CAST(AVG(CAST(fp.CanalKey AS FLOAT)) * 100.0 AS DECIMAL(5,1))             AS Peso_Online_Pct,
    CAST(SUM(fp.SubTotal) AS DECIMAL(18,2))                                   AS VentasNetas_USD,
    CAST(SUM(fp.UtilidadBruta_Pedido) AS DECIMAL(18,2))                       AS UtilidadBruta_USD,
    CAST(SUM(fp.UtilidadBruta_Pedido) * 100.0 / SUM(fp.SubTotal) AS DECIMAL(5,1)) AS Margen_Pct
FROM dbo.FactPedidos AS fp
INNER JOIN dbo.DimTerritorio AS dt ON fp.TerritorioKey = dt.TerritorioKey
GROUP BY dt.GrupoTerritorio, dt.NombreTerritorio, dt.CodigoPais
ORDER BY UtilidadBruta_USD DESC;

-- 10. Exposición por divisa (FactPedidos + DimMoneda)
SELECT
    dm.CodigoMoneda, dm.NombreMoneda,
    CASE WHEN dm.MonedaKey = 0 THEN 'Moneda Base' ELSE 'Con Tasa de Cambio' END AS TipoOperacionMoneda,
    COUNT(*)                                                                    AS Pedidos,
    CAST(SUM(fp.SubTotal) AS DECIMAL(18,2))                                     AS VentasNetas_USD,
    CAST(SUM(fp.UtilidadBruta_Pedido) AS DECIMAL(18,2))                         AS UtilidadBruta_USD,
    CAST(SUM(fp.UtilidadBruta_Pedido) * 100.0 / SUM(fp.SubTotal) AS DECIMAL(5,1)) AS Margen_Pct
FROM dbo.FactPedidos AS fp
INNER JOIN dbo.DimMoneda AS dm ON fp.MonedaKey = dm.MonedaKey
GROUP BY dm.CodigoMoneda, dm.NombreMoneda, CASE WHEN dm.MonedaKey = 0 THEN 'Moneda Base' ELSE 'Con Tasa de Cambio' END
ORDER BY VentasNetas_USD DESC;

-- 11. Diagnóstico de los 17 vendedores B2B (FactVentas + DimVendedor)
SELECT
    v.NombreVendedor, v.TerritorioAsignado,
    COUNT(*)                                                              AS LineasTotales,
    SUM(CAST(fv.FlagMargenNegativo AS INT))                               AS LineasBajoCosto,
    CAST(SUM(fv.ImporteVenta) AS DECIMAL(18,2))                           AS VentasNetas_USD,
    CAST(SUM(fv.UtilidadBruta) AS DECIMAL(18,2))                          AS UtilidadBruta_USD,
    CAST(SUM(fv.UtilidadBruta) * 100.0 / SUM(fv.ImporteVenta) AS DECIMAL(5,1)) AS Margen_Pct
FROM dbo.FactVentas AS fv
INNER JOIN dbo.DimVendedor AS v ON fv.VendedorKey = v.VendedorKey
WHERE v.VendedorKey <> 0
GROUP BY v.NombreVendedor, v.TerritorioAsignado
ORDER BY UtilidadBruta_USD ASC;
GO
