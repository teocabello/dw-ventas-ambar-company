# DW_VENTAS — Proyecto de Análisis de Datos (Ambar Company)

Data Warehouse en esquema estrella (`DW_VENTAS`) y Notebook analítico en Python desarrollado por el **Grupo 04** (Diego Cabello Venturo, Maurixio Machaca Perez y Rafael Vega Leon) para la Evaluación Final de **Introducción a la Ciencia de Datos — IDAT**.

---

## Requisitos Previos

Antes de levantar el proyecto, asegúrate de contar con:

* **Git** instalado para clonar el repositorio.
* **Python 3.10 o superior** (marcar la casilla **Add python.exe to PATH** durante la instalación en Windows).
* **Visual Studio Code** con las extensiones oficiales de Microsoft:
  * `Python`
  * `Jupyter` (incluye `Jupyter Notebook Renderers`)
* *(Opcional)* **SQL Server** + **SQL Server Management Studio 22 (SSMS 22)** si deseas ejecutar la base de datos en vivo.

---

## Estructura del Proyecto

```text
dw-ventas-ambar-company/
├── EF_GRUPO_04_DW_VENTAS_Notebook.ipynb        # Notebook principal de análisis y visualización
├── data/
│   ├── adventureworks2025_ventas.csv           # Dataset base para ejecución local sin SQL Server
│   └── DW_VENTAS_CSV/                          # (Opcional) 9 CSV exportados desde SSMS 22
├── scripts/
│   └── exportar_dw_ventas_csv.py               # Exportador automático de SQL Server a CSV
├── sql/
│   ├── 01_ddl_etl_dw_ventas.sql                # Creación DDL y carga ETL de DW_VENTAS
│   └── 02_consultas_analiticas_dw_ventas.sql   # Validación de integridad y consultas analíticas
├── requirements.txt                            # Dependencias de Python
└── README.md
```

---

## Cómo Levantar el Proyecto (Paso a Paso)

### Paso 1: Clonar el repositorio

Abre **PowerShell** o la terminal de VS Code y ejecuta:

```powershell
git clone [https://github.com/teocabello/dw-ventas-ambar-company.git](https://github.com/teocabello/dw-ventas-ambar-company.git)
cd dw-ventas-ambar-company
```

### Paso 2: Instalar las dependencias de Python

Dentro de la carpeta del proyecto, instala las librerías requeridas:

```powershell
python -m pip install -r requirements.txt
```

*(Opcional)* Si vas a conectarte directamente a SQL Server o ejecutar `scripts/exportar_dw_ventas_csv.py`, instala también `pyodbc`:

```powershell
python -m pip install pyodbc
```

### Paso 3: Elegir cómo cargar los datos (`MODO_CARGA`)

Abre `EF_GRUPO_04_DW_VENTAS_Notebook.ipynb` y revisa la variable `MODO_CARGA` en la **Celda 1**:

* **`MODO_CARGA = "AUTO"` (recomendado / por defecto):**
  * Si existen los 9 CSV de `DW_VENTAS` dentro de `data/DW_VENTAS_CSV/`, los carga automáticamente.
  * Si no existen, ejecuta el pipeline ETL en Python sobre `data/adventureworks2025_ventas.csv` y reconstruye las 9 tablas del esquema estrella sin necesidad de SQL Server.
* **`MODO_CARGA = "CSV_DW"`:**
  * Fuerza la lectura directa de los 9 CSV exportados desde SSMS 22 ubicados en `data/DW_VENTAS_CSV/`:
    `DimTiempo.csv`, `DimCanal.csv`, `DimTerritorio.csv`, `DimVendedor.csv`, `DimMoneda.csv`, `DimCliente.csv`, `DimProducto.csv`, `FactPedidos.csv` y `FactVentas.csv`.
* **`MODO_CARGA = "SQL_SERVER"`:**
  * Conecta en vivo con tu base de datos `DW_VENTAS` en SQL Server. Actualiza `SERVIDOR_SQL` en la Celda 1 con el valor obtenido al ejecutar `SELECT @@SERVERNAME;` en SSMS 22.

### Paso 4: Ejecutar el Notebook

#### Opción A: En Visual Studio Code
1. Abre la carpeta `dw-ventas-ambar-company` en VS Code (**Archivo → Abrir carpeta...**).
2. Abre el archivo **`EF_GRUPO_04_DW_VENTAS_Notebook.ipynb`**.
3. Haz clic en **Select Kernel** (esquina superior derecha) → **Python Environments** y selecciona el intérprete de Python donde instalaste las dependencias.
4. En la barra superior del notebook haz clic en **Restart** y luego en **Run All** (*Ejecutar todo*).
5. Verifica que la **Celda 2** cargue las 9 tablas, la **Celda 3** marque `0 [OK]` en integridad referencial y se rendericen los **8 gráficos**.

#### Opción B: En el navegador (Jupyter Notebook)
1. Desde la terminal dentro de la carpeta del proyecto ejecuta:

```powershell
python -m jupyter notebook EF_GRUPO_04_DW_VENTAS_Notebook.ipynb
```

2. En la pestaña que se abrirá en `http://localhost:8888`, ve al menú **Kernel → Restart & Run All**.

---

## (Opcional) Levantar la Base de Datos en SQL Server (SSMS 22)

Si deseas replicar primero el Data Warehouse en SQL Server:

1. Abre **SSMS 22** y conéctate a tu instancia local.
2. Ejecuta **`sql/01_ddl_etl_dw_ventas.sql`** para crear `DW_VENTAS` y poblar las 7 dimensiones y 2 tablas de hechos.
3. Ejecuta **`sql/02_consultas_analiticas_dw_ventas.sql`** para validar `0` huérfanos y reproducir los 11 reportes analíticos.
4. *(Opcional)* Para exportar las 9 tablas a `data/DW_VENTAS_CSV/`, edita `SERVIDOR` en `scripts/exportar_dw_ventas_csv.py` y ejecuta:

```powershell
python scripts/exportar_dw_ventas_csv.py
```

---

## Solución Rápida de Problemas Comunes

| Problema | Solución |
| :--- | :--- |
| `pip` o `jupyter` no se reconoce en PowerShell | Anteponer `python -m` al comando (ej. `python -m pip install -r requirements.txt` o `python -m jupyter notebook`). |
| No se muestran los gráficos en VS Code | Verificar `%matplotlib inline` en la Celda 1, tener instalada la extensión **Jupyter Notebook Renderers** y reiniciar con **Restart → Run All**. |
| Aviso `Import "pyodbc" could not be resolved` | Instalar `python -m pip install pyodbc`, seleccionar el mismo intérprete en **Python: Select Interpreter** y en **Select Kernel**, y ejecutar **Python: Restart Language Server**. |