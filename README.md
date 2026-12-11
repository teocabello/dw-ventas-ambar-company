# Data Warehouse `DW_VENTAS` — Código Fuente y Notebook en Python (Ambar Company)

Repositorio del **Grupo 04** para la Evaluación Final de **Introducción a la Ciencia de Datos** (IDAT — Escuela de Tecnología).

* **Docente:** Walter Alberto Palomino Canales
* **Integrantes:**
  * **Diego Cabello Venturo** — Líder de Proyecto y Analista de Negocio
  * **Maurixio Machaca Perez** — Ingeniero de Datos
  * **Rafael Vega Leon** — Científico de Datos
* **Modelo analítico:** Data Warehouse **`DW_VENTAS`** (7 dimensiones + 2 tablas de hechos | `31,465` pedidos únicos | `121,317` líneas de detalle | Periodo `2022–2025` | USD)

---

## Estructura del Repositorio

```text
dw-ventas-ambar-company/
├── EF_GRUPO_04_DW_VENTAS_Notebook.ipynb        # Notebook Python limpio, comentado y ejecutado (8 gráficos)
├── data/
│   ├── adventureworks2025_ventas.csv           # Fuente base para ejecución reproducible sin SQL Server
│   └── DW_VENTAS_CSV/                          # (Opcional) Coloca aquí los 9 CSV exportados desde SSMS 22
├── scripts/
│   └── exportar_dw_ventas_csv.py               # Script Python para exportar las 9 tablas desde SSMS 22
├── sql/
│   ├── 01_ddl_etl_dw_ventas.sql                # Creación DDL y ETL completo de DW_VENTAS (9 tablas)
│   └── 02_consultas_analiticas_dw_ventas.sql   # Integridad referencial (0 huérfanos) y 11 consultas
├── requirements.txt                            # Dependencias Python
├── .gitignore                                  # Exclusiones estándar
└── README.md                                   # Documentación del proyecto
```

---

## Cómo Ejecutar el Notebook de `DW_VENTAS`

1. Instala las dependencias:
```bash
pip install -r requirements.txt
```
2. Abre el notebook en Jupyter Notebook, VS Code o Google Colab:
```bash
jupyter notebook EF_GRUPO_04_DW_VENTAS_Notebook.ipynb
```
3. En la **Celda 1** puedes elegir el modo de origen mediante `MODO_CARGA`:
   * **`"AUTO"` (recomendado):** Si existen los 9 `.csv` exportados desde SSMS 22 en `data/DW_VENTAS_CSV/`, los carga directamente; de lo contrario, construye automáticamente las **9 tablas del esquema estrella `DW_VENTAS`** en Python desde `data/adventureworks2025_ventas.csv`.
   * **`"CSV_DW"`:** Carga únicamente los 9 `.csv` exportados desde `DW_VENTAS` (detecta automáticamente delimitador `,` o `;`).
   * **`"SQL_SERVER"`:** Conecta directamente a tu instancia local de SQL Server (`DW_VENTAS`) vía `pyodbc`.

---

## Resultados Validados en `DW_VENTAS`

| Indicador | Resultado Verificado |
| :--- | :--- |
| **Esquema estrella y calidad** | **9 tablas (`OK`)**, **0 registros huérfanos**, diferencia `$0.00` entre `FactPedidos` y `FactVentas` |
| **Sobreconteo eliminado** | Separa cabeceras y detalle corrigiendo un sesgo de **23.8x** (`$2,926.97M` → `$123.22M` reales) |
| **Panorama y logística** | Ventas netas `$109.85M`, COGS `$100.47M`, utilidad `$9.37M` (`8.5%`); despacho `7–8` días (`0` retrasos) |
| **Contraste por canal** | **Online** (`18,484` clientes) gana `+$11.69M` (`+39.8%`); **Reseller B2B** (`635` tiendas) pierde `-$2.32M` (`-2.9%`) |
| **Anomalía de precios B2B** | `29,161` líneas (`24.0%`) bajo costo (`-$5.03M`); **93.7%** (`27,337`) con `0%` descuento; Pearson `r = 0.9490` |
| **Quiebre operativo 2025** | Cese B2B (`$0`) en mayo y junio 2025: caídas intermensuales de `-63.5%` y `-97.5%` |
| **Vendedores y portafolio** | **16 de 17 vendedores B2B** en pérdida; `Accessories` lidera el catálogo con **50.0%** de margen |
