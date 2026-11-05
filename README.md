# Clínica Veterinaria Huellas del Valle — Sistema de Gestión (Oracle PL/SQL + Python)

**Universidad Fidélitas** — Facultad de Ingeniería en Sistemas de Computación  
**Curso:** SC-504 Lenguajes de Base de Datos  
**Estudiante:** Santiago Mora Chaves (`Santimora1021`)  
**Grupo:** 31 | **III Cuatrimestre 2026**

---

## Descripción del Proyecto

**Huellas del Valle** es un sistema de gestión clínica, inventario y facturación para una clínica veterinaria ubicada en Santo Domingo de Heredia. El sistema está construido sobre una base de datos relacional **Oracle Database (21c XE / 19c)** normalizada hasta la **Tercera Forma Normal (3FN)** con **13 tablas**, cuya lógica de negocio y operaciones CRUD están íntegramente encapsuladas en **SQL y PL/SQL** y son consumidas desde **Python** mediante la biblioteca oficial **`python-oracledb`**.

> **Cumplimiento estricto de la rúbrica (Segundo Avance - 50%+ del Código):**  
> En la capa de aplicación Python (`src/dao/oracle_veterinaria_dao.py`) **no existe ninguna sentencia SQL directa** (`SELECT`, `INSERT`, `UPDATE`, `DELETE`). Todas las operaciones de lectura y escritura se ejecutan exclusivamente mediante `cursor.callproc()`, `cursor.callfunc()` y cursores `SYS_REFCURSOR`.

---

## Inventario de Objetos Programados en Oracle PL/SQL

| Categoría de Objeto | Cantidad Exigida en Rúbrica | Cantidad Implementada | Archivo en el Repositorio |
| :--- | :---: | :---: | :--- |
| **Tablas Normalizadas (3FN)** | Modelo completo | **13 Tablas + 13 Secuencias** | [`database/01_tablas_y_secuencias_3fn.sql`](database/01_tablas_y_secuencias_3fn.sql) |
| **Funciones Almacenadas** | 15 | **15 Funciones (`fn_01` a `fn_15`)** | [`database/02_funciones_plsql.sql`](database/02_funciones_plsql.sql) |
| **Procedimientos Almacenados (CRUD)** | 25 | **25 Procedimientos (`sp_01` a `sp_25`)** | [`database/03_procedimientos_crud_plsql.sql`](database/03_procedimientos_crud_plsql.sql) |
| **Vistas Almacenadas** | 10 | **10 Vistas (`vw_01` a `vw_10`)** | [`database/04_vistas_plsql.sql`](database/04_vistas_plsql.sql) |
| **Paquetes PL/SQL** | 10 | **10 Paquetes (`pkg_01` a `pkg_10`)** | [`database/05_paquetes_y_cursores_plsql.sql`](database/05_paquetes_y_cursores_plsql.sql) |
| **Cursores (Explícitos y `SYS_REFCURSOR`)** | 15 | **15 Cursores (`cur_01` a `cur_15`)** | [`database/05_paquetes_y_cursores_plsql.sql`](database/05_paquetes_y_cursores_plsql.sql) |
| **Disparadores (Triggers)** | 5 | **5 Triggers (`trg_01` a `trg_05`)** | [`database/06_triggers_plsql.sql`](database/06_triggers_plsql.sql) |
| **Script Consolidado Ejecutable** | — | **Todos los objetos + Datos Semilla** | [`database/Huellas_del_Valle_PLSQL_Completo.sql`](database/Huellas_del_Valle_PLSQL_Completo.sql) |
| **Diccionario de Datos** | — | **Documentación de las 13 tablas** | [`docs/Diccionario_de_Datos_Huellas_del_Valle.md`](docs/Diccionario_de_Datos_Huellas_del_Valle.md) |

---

## Estructura del Repositorio

```text
Huellas-del-valle/
├── database/
│   ├── 01_tablas_y_secuencias_3fn.sql          # DDL de las 13 tablas en 3FN y secuencias
│   ├── 02_funciones_plsql.sql                  # Las 15 funciones almacenadas
│   ├── 03_procedimientos_crud_plsql.sql        # Los 25 procedimientos almacenados (CRUD completo)
│   ├── 04_vistas_plsql.sql                     # Las 10 vistas clínicas, de agenda y facturación
│   ├── 05_paquetes_y_cursores_plsql.sql        # Los 10 paquetes y 15 cursores (explícitos y SYS_REFCURSOR)
│   ├── 06_triggers_plsql.sql                   # Los 5 disparadores de integridad y stock
│   ├── 07_datos_semilla_huellas_del_valle.sql  # Carga inicial mediante procedimientos almacenados
│   └── Huellas_del_Valle_PLSQL_Completo.sql    # Script maestro unificado para Oracle SQL Developer
├── src/
│   ├── config/
│   │   └── oracle_connection.py                # Pool de conexión seguro con python-oracledb
│   ├── dao/
│   │   └── oracle_veterinaria_dao.py           # Capa DAO 100% vía callproc/callfunc/SYS_REFCURSOR
│   └── app.py                                  # Aplicación principal (Avance II - 50%+ funcional)
├── docs/
│   ├── Diccionario_de_Datos_Huellas_del_Valle.md
│   └── Avance_2_Proyecto_Grupo_31.pdf
├── tests/
│   └── test_conexion_y_crud_plsql.py           # Verificación automatizada de ausencia de SQL directo
└── requirements.txt
```
