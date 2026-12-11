"""
Exportador de tablas del Data Warehouse DW_VENTAS (SQL Server -> CSV).
Uso:
    python scripts/exportar_dw_ventas_csv.py
"""
import os
import pyodbc  
import pandas as pd

# Ajusta SERVIDOR según el resultado de: SELECT @@SERVERNAME; en SSMS 22
SERVIDOR = "localhost"
BASE_DATOS = "DW_VENTAS"
CARPETA_SALIDA = os.path.join("data", "DW_VENTAS_CSV")

TABLAS_DW = [
    "DimTiempo", "DimCanal", "DimTerritorio", "DimVendedor",
    "DimMoneda", "DimCliente", "DimProducto",
    "FactPedidos", "FactVentas",
]


def exportar_dw_ventas():
    os.makedirs(CARPETA_SALIDA, exist_ok=True)

    drivers = [d for d in pyodbc.drivers() if "SQL Server" in d]
    if not drivers:
        raise RuntimeError("No se encontró un controlador ODBC de SQL Server.")
    driver = sorted(drivers)[-1]

    conn_str = f"DRIVER={{{driver}}};SERVER={SERVIDOR};DATABASE={BASE_DATOS};Trusted_Connection=yes;"
    if "ODBC Driver" in driver:
        conn_str += "TrustServerCertificate=yes;"

    with pyodbc.connect(conn_str) as conn:
        for tabla in TABLAS_DW:
            df = pd.read_sql(f"SELECT * FROM dbo.{tabla}", conn)
            ruta = os.path.join(CARPETA_SALIDA, f"{tabla}.csv")
            df.to_csv(ruta, sep=";", index=False, encoding="utf-8-sig")
            print(f"[OK] {ruta} ({len(df):,} filas)")


if __name__ == "__main__":
    exportar_dw_ventas()
