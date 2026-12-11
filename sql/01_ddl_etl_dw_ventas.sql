/* =========================================================================
   01. CREACIÓN Y CARGA ETL DEL DATA WAREHOUSE DW_VENTAS (VERSIÓN 2)
   Proyecto : Evaluación Final — Introducción a la Ciencia de Datos (Ambar Company)
   Grupo 04 : Diego Cabello Venturo, Maurixio Machaca Perez, Rafael Vega Leon
   Docente  : Walter Alberto Palomino Canales
   Origen   : AdventureWorks2025
   Destino  : DW_VENTAS (7 Dimensiones + 2 Tablas de Hechos)
   ========================================================================= */

IF DB_ID('DW_VENTAS') IS NULL
BEGIN
    CREATE DATABASE DW_VENTAS;
END;
GO

USE DW_VENTAS;
GO

-- Limpieza en orden inverso a las dependencias (Hechos -> Dimensiones)
IF OBJECT_ID('dbo.FactVentas',    'U') IS NOT NULL DROP TABLE dbo.FactVentas;
IF OBJECT_ID('dbo.FactPedidos',   'U') IS NOT NULL DROP TABLE dbo.FactPedidos;
IF OBJECT_ID('dbo.DimCliente',    'U') IS NOT NULL DROP TABLE dbo.DimCliente;
IF OBJECT_ID('dbo.DimProducto',   'U') IS NOT NULL DROP TABLE dbo.DimProducto;
IF OBJECT_ID('dbo.DimTerritorio', 'U') IS NOT NULL DROP TABLE dbo.DimTerritorio;
IF OBJECT_ID('dbo.DimCanal',      'U') IS NOT NULL DROP TABLE dbo.DimCanal;
IF OBJECT_ID('dbo.DimVendedor',   'U') IS NOT NULL DROP TABLE dbo.DimVendedor;
IF OBJECT_ID('dbo.DimMoneda',     'U') IS NOT NULL DROP TABLE dbo.DimMoneda;
IF OBJECT_ID('dbo.DimTiempo',     'U') IS NOT NULL DROP TABLE dbo.DimTiempo;
GO

-- =========================================================================
-- 1. MODELO FÍSICO (DDL) — 7 DIMENSIONES Y 2 TABLAS DE HECHOS
-- =========================================================================
CREATE TABLE dbo.DimTiempo (
    TiempoKey     INT PRIMARY KEY,
    Fecha         DATE NOT NULL UNIQUE,
    Anio          SMALLINT NOT NULL,
    Trimestre     TINYINT NOT NULL,
    Mes           TINYINT NOT NULL,
    NombreMes     NVARCHAR(20) NOT NULL,
    AnioMes       CHAR(7) NOT NULL,
    Dia           TINYINT NOT NULL
);

CREATE TABLE dbo.DimCanal (
    CanalKey        INT PRIMARY KEY,
    OnlineOrderFlag BIT NOT NULL UNIQUE,
    NombreCanal     NVARCHAR(30) NOT NULL,
    TipoOperacion   NVARCHAR(30) NOT NULL
);

CREATE TABLE dbo.DimTerritorio (
    TerritorioKey      INT IDENTITY(1,1) PRIMARY KEY,
    TerritoryID_Origen INT NOT NULL UNIQUE,
    NombreTerritorio   NVARCHAR(50) NOT NULL,
    CodigoPais         NVARCHAR(10) NOT NULL,
    GrupoTerritorio    NVARCHAR(50) NOT NULL
);

CREATE TABLE dbo.DimVendedor (
    VendedorKey          INT IDENTITY(1,1) PRIMARY KEY,
    SalesPersonID_Origen INT NOT NULL UNIQUE,
    NombreVendedor       NVARCHAR(150) NOT NULL,
    TerritorioAsignado   NVARCHAR(50) NOT NULL,
    CuotaVentas          DECIMAL(18,2) NULL
);

CREATE TABLE dbo.DimMoneda (
    MonedaKey             INT IDENTITY(1,1) PRIMARY KEY,
    CurrencyRateID_Origen INT NOT NULL UNIQUE,
    CodigoMoneda          NCHAR(3) NOT NULL,
    NombreMoneda          NVARCHAR(50) NOT NULL,
    FechaTasa             DATE NULL,
    TasaPromedio          DECIMAL(12,6) NOT NULL
);

CREATE TABLE dbo.DimCliente (
    ClienteKey        INT IDENTITY(1,1) PRIMARY KEY,
    CustomerID_Origen INT NOT NULL UNIQUE,
    NombreCliente     NVARCHAR(150) NOT NULL,
    NombreTienda      NVARCHAR(150) NOT NULL,
    TipoCliente       NVARCHAR(30)  NOT NULL
);

CREATE TABLE dbo.DimProducto (
    ProductoKey       INT IDENTITY(1,1) PRIMARY KEY,
    ProductID_Origen  INT NOT NULL UNIQUE,
    NombreProducto    NVARCHAR(150) NOT NULL,
    Categoria         NVARCHAR(100) NOT NULL,
    Subcategoria      NVARCHAR(100) NOT NULL,
    Color             NVARCHAR(50)  NOT NULL,
    CostoEstandar     DECIMAL(12,4) NOT NULL,
    PrecioLista       DECIMAL(12,4) NOT NULL
);

CREATE TABLE dbo.FactPedidos (
    PedidoKey            INT IDENTITY(1,1) PRIMARY KEY,
    SalesOrderID         INT NOT NULL UNIQUE,
    TiempoPedidoKey      INT NOT NULL,
    TiempoVencimientoKey INT NOT NULL,
    TiempoEnvioKey       INT NOT NULL,
    ClienteKey           INT NOT NULL,
    TerritorioKey        INT NOT NULL,
    CanalKey             INT NOT NULL,
    VendedorKey          INT NOT NULL,
    MonedaKey            INT NOT NULL,
    DiasEnvio            SMALLINT NOT NULL,
    EntregaTardia        BIT NOT NULL,
    SubTotal             DECIMAL(18,4) NOT NULL,
    TaxAmt               DECIMAL(18,4) NOT NULL,
    Freight              DECIMAL(18,4) NOT NULL,
    TotalDue             DECIMAL(18,4) NOT NULL,
    COGS_Pedido          DECIMAL(18,4) NOT NULL,
    UtilidadBruta_Pedido DECIMAL(18,4) NOT NULL,
    CONSTRAINT FK_FactPedidos_TiempoPed  FOREIGN KEY (TiempoPedidoKey)      REFERENCES dbo.DimTiempo(TiempoKey),
    CONSTRAINT FK_FactPedidos_TiempoVen  FOREIGN KEY (TiempoVencimientoKey) REFERENCES dbo.DimTiempo(TiempoKey),
    CONSTRAINT FK_FactPedidos_TiempoEnv  FOREIGN KEY (TiempoEnvioKey)       REFERENCES dbo.DimTiempo(TiempoKey),
    CONSTRAINT FK_FactPedidos_Cliente    FOREIGN KEY (ClienteKey)           REFERENCES dbo.DimCliente(ClienteKey),
    CONSTRAINT FK_FactPedidos_Territorio FOREIGN KEY (TerritorioKey)        REFERENCES dbo.DimTerritorio(TerritorioKey),
    CONSTRAINT FK_FactPedidos_Canal      FOREIGN KEY (CanalKey)             REFERENCES dbo.DimCanal(CanalKey),
    CONSTRAINT FK_FactPedidos_Vendedor   FOREIGN KEY (VendedorKey)          REFERENCES dbo.DimVendedor(VendedorKey),
    CONSTRAINT FK_FactPedidos_Moneda     FOREIGN KEY (MonedaKey)            REFERENCES dbo.DimMoneda(MonedaKey)
);

CREATE TABLE dbo.FactVentas (
    VentaKey           INT IDENTITY(1,1) PRIMARY KEY,
    SalesOrderID       INT NOT NULL,
    SalesOrderDetailID INT NOT NULL UNIQUE,
    TiempoPedidoKey    INT NOT NULL,
    ClienteKey         INT NOT NULL,
    ProductoKey        INT NOT NULL,
    TerritorioKey      INT NOT NULL,
    CanalKey           INT NOT NULL,
    VendedorKey        INT NOT NULL,
    MonedaKey          INT NOT NULL,
    Cantidad           INT NOT NULL,
    PrecioUnitario     DECIMAL(12,4) NOT NULL,
    Descuento          DECIMAL(6,4)  NOT NULL,
    ImporteVenta       DECIMAL(18,4) NOT NULL,
    CostoTotalLinea    DECIMAL(18,4) NOT NULL,
    UtilidadBruta      DECIMAL(18,4) NOT NULL,
    FlagMargenNegativo BIT NOT NULL,
    CONSTRAINT FK_FactVentas_Tiempo     FOREIGN KEY (TiempoPedidoKey) REFERENCES dbo.DimTiempo(TiempoKey),
    CONSTRAINT FK_FactVentas_Cliente    FOREIGN KEY (ClienteKey)      REFERENCES dbo.DimCliente(ClienteKey),
    CONSTRAINT FK_FactVentas_Producto   FOREIGN KEY (ProductoKey)     REFERENCES dbo.DimProducto(ProductoKey),
    CONSTRAINT FK_FactVentas_Territorio FOREIGN KEY (TerritorioKey)   REFERENCES dbo.DimTerritorio(TerritorioKey),
    CONSTRAINT FK_FactVentas_Canal      FOREIGN KEY (CanalKey)        REFERENCES dbo.DimCanal(CanalKey),
    CONSTRAINT FK_FactVentas_Vendedor   FOREIGN KEY (VendedorKey)     REFERENCES dbo.DimVendedor(VendedorKey),
    CONSTRAINT FK_FactVentas_Moneda     FOREIGN KEY (MonedaKey)       REFERENCES dbo.DimMoneda(MonedaKey)
);
GO

-- =========================================================================
-- 2. CARGA ETL DE DIMENSIONES
-- =========================================================================
DECLARE @FechaMin DATE, @FechaMax DATE;
SELECT
    @FechaMin = CAST(MIN(OrderDate) AS DATE),
    @FechaMax = CAST(MAX(CASE WHEN DueDate >= ShipDate THEN DueDate ELSE ShipDate END) AS DATE)
FROM AdventureWorks2025.Sales.SalesOrderHeader;

WITH Calendario AS (
    SELECT @FechaMin AS Fecha
    UNION ALL
    SELECT DATEADD(DAY, 1, Fecha) FROM Calendario WHERE Fecha < @FechaMax
)
INSERT INTO dbo.DimTiempo (TiempoKey, Fecha, Anio, Trimestre, Mes, NombreMes, AnioMes, Dia)
SELECT
    CONVERT(INT, CONVERT(CHAR(8), Fecha, 112)),
    Fecha, YEAR(Fecha), DATEPART(QUARTER, Fecha), MONTH(Fecha),
    CASE MONTH(Fecha)
        WHEN 1  THEN 'Enero'      WHEN 2  THEN 'Febrero'   WHEN 3  THEN 'Marzo'
        WHEN 4  THEN 'Abril'      WHEN 5  THEN 'Mayo'      WHEN 6  THEN 'Junio'
        WHEN 7  THEN 'Julio'      WHEN 8  THEN 'Agosto'    WHEN 9  THEN 'Septiembre'
        WHEN 10 THEN 'Octubre'    WHEN 11 THEN 'Noviembre' WHEN 12 THEN 'Diciembre'
    END,
    CONVERT(CHAR(7), Fecha, 120), DAY(Fecha)
FROM Calendario
OPTION (MAXRECURSION 0);
GO

INSERT INTO dbo.DimCanal (CanalKey, OnlineOrderFlag, NombreCanal, TipoOperacion)
VALUES (0, 0, 'Reseller (B2B)', 'Mayorista'),
       (1, 1, 'Online (Minorista)', 'Minorista');
GO

INSERT INTO dbo.DimTerritorio (TerritoryID_Origen, NombreTerritorio, CodigoPais, GrupoTerritorio)
SELECT TerritoryID, LTRIM(RTRIM(Name)), LTRIM(RTRIM(CountryRegionCode)), LTRIM(RTRIM([Group]))
FROM AdventureWorks2025.Sales.SalesTerritory;
GO

SET IDENTITY_INSERT dbo.DimVendedor ON;
INSERT INTO dbo.DimVendedor (VendedorKey, SalesPersonID_Origen, NombreVendedor, TerritorioAsignado, CuotaVentas)
VALUES (0, 0, 'Sin vendedor - Online', 'NO APLICA', NULL);
SET IDENTITY_INSERT dbo.DimVendedor OFF;

INSERT INTO dbo.DimVendedor (SalesPersonID_Origen, NombreVendedor, TerritorioAsignado, CuotaVentas)
SELECT
    sp.BusinessEntityID,
    LTRIM(RTRIM(CONCAT(LTRIM(RTRIM(p.FirstName)), ' ', LTRIM(RTRIM(p.LastName))))),
    LTRIM(RTRIM(ISNULL(st.Name, 'SIN TERRITORIO'))),
    CAST(sp.SalesQuota AS DECIMAL(18,2))
FROM AdventureWorks2025.Sales.SalesPerson AS sp
INNER JOIN AdventureWorks2025.Person.Person AS p ON sp.BusinessEntityID = p.BusinessEntityID
LEFT JOIN AdventureWorks2025.Sales.SalesTerritory AS st ON sp.TerritoryID = st.TerritoryID;
GO

SET IDENTITY_INSERT dbo.DimMoneda ON;
INSERT INTO dbo.DimMoneda (MonedaKey, CurrencyRateID_Origen, CodigoMoneda, NombreMoneda, FechaTasa, TasaPromedio)
VALUES (0, 0, 'USD', 'Moneda base USD', NULL, 1.000000);
SET IDENTITY_INSERT dbo.DimMoneda OFF;

INSERT INTO dbo.DimMoneda (CurrencyRateID_Origen, CodigoMoneda, NombreMoneda, FechaTasa, TasaPromedio)
SELECT
    cr.CurrencyRateID, cr.ToCurrencyCode,
    LTRIM(RTRIM(ISNULL(c.Name, cr.ToCurrencyCode))),
    CAST(cr.CurrencyRateDate AS DATE),
    CAST(cr.AverageRate AS DECIMAL(12,6))
FROM AdventureWorks2025.Sales.CurrencyRate AS cr
LEFT JOIN AdventureWorks2025.Sales.Currency AS c ON cr.ToCurrencyCode = c.CurrencyCode
WHERE cr.CurrencyRateID IN (
    SELECT DISTINCT CurrencyRateID FROM AdventureWorks2025.Sales.SalesOrderHeader WHERE CurrencyRateID IS NOT NULL
);
GO

INSERT INTO dbo.DimCliente (CustomerID_Origen, NombreCliente, NombreTienda, TipoCliente)
SELECT
    c.CustomerID,
    CASE
        WHEN p.BusinessEntityID IS NOT NULL THEN LTRIM(RTRIM(CONCAT(LTRIM(RTRIM(p.FirstName)), ' ', LTRIM(RTRIM(p.LastName)))))
        WHEN s.BusinessEntityID IS NOT NULL THEN LTRIM(RTRIM(s.Name))
        ELSE 'SIN NOMBRE'
    END,
    LTRIM(RTRIM(ISNULL(s.Name, 'NO APLICA'))),
    CASE WHEN c.StoreID IS NOT NULL THEN 'Tienda / Mayorista' ELSE 'Persona / Minorista' END
FROM AdventureWorks2025.Sales.Customer AS c
LEFT JOIN AdventureWorks2025.Person.Person AS p ON c.PersonID = p.BusinessEntityID
LEFT JOIN AdventureWorks2025.Sales.Store  AS s ON c.StoreID  = s.BusinessEntityID;
GO

INSERT INTO dbo.DimProducto (ProductID_Origen, NombreProducto, Categoria, Subcategoria, Color, CostoEstandar, PrecioLista)
SELECT
    pr.ProductID,
    LTRIM(RTRIM(pr.Name)),
    LTRIM(RTRIM(ISNULL(pc.Name, 'SIN CATEGORIA'))),
    LTRIM(RTRIM(ISNULL(ps.Name, 'SIN SUBCATEGORIA'))),
    ISNULL(NULLIF(LTRIM(RTRIM(pr.Color)), ''), 'SIN COLOR'),
    CAST(pr.StandardCost AS DECIMAL(12,4)),
    CAST(pr.ListPrice    AS DECIMAL(12,4))
FROM AdventureWorks2025.Production.Product AS pr
LEFT JOIN AdventureWorks2025.Production.ProductSubcategory AS ps ON pr.ProductSubcategoryID = ps.ProductSubcategoryID
LEFT JOIN AdventureWorks2025.Production.ProductCategory    AS pc ON ps.ProductCategoryID    = pc.ProductCategoryID;
GO

-- =========================================================================
-- 3. CARGA ETL DE TABLAS DE HECHOS (FactPedidos y FactVentas)
-- =========================================================================
WITH CostoPorPedido AS (
    SELECT sod.SalesOrderID, SUM(CAST(sod.OrderQty AS DECIMAL(18,4)) * pr.StandardCost) AS COGS_Pedido
    FROM AdventureWorks2025.Sales.SalesOrderDetail AS sod
    INNER JOIN AdventureWorks2025.Production.Product AS pr ON sod.ProductID = pr.ProductID
    GROUP BY sod.SalesOrderID
)
INSERT INTO dbo.FactPedidos (
    SalesOrderID, TiempoPedidoKey, TiempoVencimientoKey, TiempoEnvioKey,
    ClienteKey, TerritorioKey, CanalKey, VendedorKey, MonedaKey,
    DiasEnvio, EntregaTardia, SubTotal, TaxAmt, Freight, TotalDue, COGS_Pedido, UtilidadBruta_Pedido
)
SELECT
    soh.SalesOrderID,
    CONVERT(INT, CONVERT(CHAR(8), soh.OrderDate, 112)),
    CONVERT(INT, CONVERT(CHAR(8), soh.DueDate,   112)),
    CONVERT(INT, CONVERT(CHAR(8), soh.ShipDate,  112)),
    dc.ClienteKey, dt.TerritorioKey, dcn.CanalKey, dv.VendedorKey, dm.MonedaKey,
    DATEDIFF(DAY, soh.OrderDate, soh.ShipDate),
    CASE WHEN soh.ShipDate > soh.DueDate THEN 1 ELSE 0 END,
    soh.SubTotal, soh.TaxAmt, soh.Freight, soh.TotalDue, cp.COGS_Pedido, soh.SubTotal - cp.COGS_Pedido
FROM AdventureWorks2025.Sales.SalesOrderHeader AS soh
INNER JOIN CostoPorPedido    AS cp  ON soh.SalesOrderID = cp.SalesOrderID
INNER JOIN dbo.DimCliente    AS dc  ON soh.CustomerID   = dc.CustomerID_Origen
INNER JOIN dbo.DimTerritorio AS dt  ON soh.TerritoryID  = dt.TerritoryID_Origen
INNER JOIN dbo.DimCanal      AS dcn ON soh.OnlineOrderFlag = dcn.OnlineOrderFlag
INNER JOIN dbo.DimVendedor   AS dv  ON ISNULL(soh.SalesPersonID,  0) = dv.SalesPersonID_Origen
INNER JOIN dbo.DimMoneda     AS dm  ON ISNULL(soh.CurrencyRateID, 0) = dm.CurrencyRateID_Origen;
GO

INSERT INTO dbo.FactVentas (
    SalesOrderID, SalesOrderDetailID, TiempoPedidoKey,
    ClienteKey, ProductoKey, TerritorioKey, CanalKey, VendedorKey, MonedaKey,
    Cantidad, PrecioUnitario, Descuento, ImporteVenta, CostoTotalLinea, UtilidadBruta, FlagMargenNegativo
)
SELECT
    soh.SalesOrderID, sod.SalesOrderDetailID,
    CONVERT(INT, CONVERT(CHAR(8), soh.OrderDate, 112)),
    dc.ClienteKey, dp.ProductoKey, dt.TerritorioKey, dcn.CanalKey, dv.VendedorKey, dm.MonedaKey,
    sod.OrderQty, sod.UnitPrice, sod.UnitPriceDiscount, sod.LineTotal,
    sod.OrderQty * dp.CostoEstandar,
    sod.LineTotal - (sod.OrderQty * dp.CostoEstandar),
    CASE WHEN sod.LineTotal < (sod.OrderQty * dp.CostoEstandar) THEN 1 ELSE 0 END
FROM AdventureWorks2025.Sales.SalesOrderHeader AS soh
INNER JOIN AdventureWorks2025.Sales.SalesOrderDetail AS sod ON soh.SalesOrderID = sod.SalesOrderID
INNER JOIN dbo.DimCliente    AS dc  ON soh.CustomerID      = dc.CustomerID_Origen
INNER JOIN dbo.DimProducto   AS dp  ON sod.ProductID       = dp.ProductID_Origen
INNER JOIN dbo.DimTerritorio AS dt  ON soh.TerritoryID     = dt.TerritoryID_Origen
INNER JOIN dbo.DimCanal      AS dcn ON soh.OnlineOrderFlag = dcn.OnlineOrderFlag
INNER JOIN dbo.DimVendedor   AS dv  ON ISNULL(soh.SalesPersonID,  0) = dv.SalesPersonID_Origen
INNER JOIN dbo.DimMoneda     AS dm  ON ISNULL(soh.CurrencyRateID, 0) = dm.CurrencyRateID_Origen;
GO

-- Validación comparativa de conteos en las 9 tablas (Origen vs. Destino)
WITH Conteos AS (
    SELECT 'DimCliente' AS Tabla, (SELECT COUNT(*) FROM AdventureWorks2025.Sales.Customer) AS Origen, (SELECT COUNT(*) FROM dbo.DimCliente) AS Destino
    UNION ALL SELECT 'DimProducto', (SELECT COUNT(*) FROM AdventureWorks2025.Production.Product), (SELECT COUNT(*) FROM dbo.DimProducto)
    UNION ALL SELECT 'DimTerritorio', (SELECT COUNT(*) FROM AdventureWorks2025.Sales.SalesTerritory), (SELECT COUNT(*) FROM dbo.DimTerritorio)
    UNION ALL SELECT 'DimVendedor (+1 Online)', (SELECT COUNT(*) FROM AdventureWorks2025.Sales.SalesPerson) + 1, (SELECT COUNT(*) FROM dbo.DimVendedor)
    UNION ALL SELECT 'DimMoneda (+1 USD base)', (SELECT COUNT(DISTINCT CurrencyRateID) FROM AdventureWorks2025.Sales.SalesOrderHeader WHERE CurrencyRateID IS NOT NULL) + 1, (SELECT COUNT(*) FROM dbo.DimMoneda)
    UNION ALL SELECT 'DimCanal', 2, (SELECT COUNT(*) FROM dbo.DimCanal)
    UNION ALL SELECT 'DimTiempo (días)', (SELECT DATEDIFF(DAY, MIN(OrderDate), MAX(CASE WHEN DueDate >= ShipDate THEN DueDate ELSE ShipDate END)) + 1 FROM AdventureWorks2025.Sales.SalesOrderHeader), (SELECT COUNT(*) FROM dbo.DimTiempo)
    UNION ALL SELECT 'FactPedidos', (SELECT COUNT(*) FROM AdventureWorks2025.Sales.SalesOrderHeader), (SELECT COUNT(*) FROM dbo.FactPedidos)
    UNION ALL SELECT 'FactVentas', (SELECT COUNT(*) FROM AdventureWorks2025.Sales.SalesOrderDetail), (SELECT COUNT(*) FROM dbo.FactVentas)
)
SELECT Tabla, Origen, Destino, CASE WHEN Origen = Destino THEN 'OK' ELSE 'REVISAR' END AS Estado
FROM Conteos;
GO
