-- =============================================================================
-- UNIVERSIDAD FIDÉLITAS - SC-504 LENGUAJES DE BASE DE DATOS
-- PROYECTO FINAL AVANCE II: CLÍNICA VETERINARIA "HUELLAS DEL VALLE"
-- Estudiante: Santiago Mora Chaves | Grupo 31 | III Cuatrimestre 2026
-- Contenido:
--   * DDL de las 13 Tablas Normalizadas en 3FN + Secuencias
--   * 15 Funciones (FN_01 a FN_15)
--   * 25 Procedimientos Almacenados (SP_01 a SP_25)
--   * 10 Vistas (VW_01 a VW_10)
--   * 10 Paquetes con 15 Cursores (PKG_01 a PKG_10 / CUR_01 a CUR_15)
--   * 5 Disparadores / Triggers (TRG_01 a TRG_05)
-- =============================================================================

-- -----------------------------------------------------------------------------
-- SECCIÓN 4: LAS 10 VISTAS DEL SISTEMA (VW_01 A VW_10)
-- -----------------------------------------------------------------------------

CREATE OR REPLACE VIEW vw_historial_clinico AS
SELECT m.id_mascota, m.nombre AS mascota, p.nombre_completo AS propietario,
       c.fecha_hora AS fecha_cita, v.nombre_completo AS veterinario,
       con.sintomas, con.diagnostico, con.tratamiento, con.peso_registrado_kg
FROM CONSULTA con
INNER JOIN CITA c ON con.id_cita = c.id_cita
INNER JOIN MASCOTA m ON c.id_mascota = m.id_mascota
INNER JOIN PROPIETARIO p ON m.id_propietario = p.id_propietario
INNER JOIN VETERINARIO v ON c.id_veterinario = v.id_veterinario;

CREATE OR REPLACE VIEW vw_agenda_citas_diaria AS
SELECT c.id_cita, c.fecha_hora, c.estado, c.motivo,
       m.nombre AS mascota, p.nombre_completo AS propietario, p.telefono,
       v.nombre_completo AS veterinario, v.especialidad
FROM CITA c
INNER JOIN MASCOTA m ON c.id_mascota = m.id_mascota
INNER JOIN PROPIETARIO p ON m.id_propietario = p.id_propietario
INNER JOIN VETERINARIO v ON c.id_veterinario = v.id_veterinario;

CREATE OR REPLACE VIEW vw_inventario_bajo_stock AS
SELECT pr.id_producto, pr.codigo_sku, pr.nombre, pr.stock_actual, pr.stock_minimo,
       pv.nombre_empresa AS proveedor, pv.telefono AS telefono_proveedor
FROM PRODUCTO pr
INNER JOIN PROVEEDOR pv ON pr.id_proveedor = pv.id_proveedor
WHERE pr.stock_actual <= pr.stock_minimo AND pr.activo = 1;

CREATE OR REPLACE VIEW vw_facturacion_detallada AS
SELECT f.id_factura, f.fecha_emision, p.cedula, p.nombre_completo AS cliente,
       f.subtotal, f.impuesto_iva, f.total, f.metodo_pago, f.estado
FROM FACTURA f
INNER JOIN PROPIETARIO p ON f.id_propietario = p.id_propietario;

CREATE OR REPLACE VIEW vw_directorio_mascotas_duenos AS
SELECT m.id_mascota, m.nombre AS mascota, e.nombre AS especie, r.nombre AS raza,
       m.sexo, m.peso_kg, p.nombre_completo AS propietario, p.telefono, p.correo
FROM MASCOTA m
INNER JOIN RAZA r ON m.id_raza = r.id_raza
INNER JOIN ESPECIE e ON r.id_especie = e.id_especie
INNER JOIN PROPIETARIO p ON m.id_propietario = p.id_propietario
WHERE m.activo = 1;

CREATE OR REPLACE VIEW vw_productividad_veterinarios AS
SELECT v.id_veterinario, v.codigo_colegiado, v.nombre_completo, v.especialidad,
       COUNT(c.id_cita) AS total_citas,
       SUM(CASE WHEN c.estado = 'Atendida' THEN 1 ELSE 0 END) AS citas_atendidas
FROM VETERINARIO v
LEFT JOIN CITA c ON v.id_veterinario = c.id_veterinario
GROUP BY v.id_veterinario, v.codigo_colegiado, v.nombre_completo, v.especialidad;

CREATE OR REPLACE VIEW vw_ventas_por_servicio AS
SELECT s.id_servicio, s.codigo, s.nombre,
       NVL(SUM(df.cantidad), 0) AS sesiones_facturadas,
       NVL(SUM(df.subtotal_linea), 0) AS ingresos_colones
FROM SERVICIO s
LEFT JOIN DETALLE_FACTURA df ON s.id_servicio = df.id_servicio
GROUP BY s.id_servicio, s.codigo, s.nombre;

CREATE OR REPLACE VIEW vw_ventas_por_producto AS
SELECT pr.id_producto, pr.codigo_sku, pr.nombre,
       NVL(SUM(df.cantidad), 0) AS unidades_vendidas,
       NVL(SUM(df.subtotal_linea), 0) AS ingresos_colones
FROM PRODUCTO pr
LEFT JOIN DETALLE_FACTURA df ON pr.id_producto = df.id_producto
GROUP BY pr.id_producto, pr.codigo_sku, pr.nombre;

CREATE OR REPLACE VIEW vw_propietarios_frecuentes AS
SELECT p.id_propietario, p.cedula, p.nombre_completo,
       COUNT(DISTINCT m.id_mascota) AS cantidad_mascotas,
       COUNT(DISTINCT f.id_factura) AS cantidad_facturas,
       NVL(SUM(f.total), 0) AS monto_acumulado
FROM PROPIETARIO p
LEFT JOIN MASCOTA m ON p.id_propietario = m.id_propietario
LEFT JOIN FACTURA f ON p.id_propietario = f.id_propietario
GROUP BY p.id_propietario, p.cedula, p.nombre_completo;

CREATE OR REPLACE VIEW vw_auditoria_usuarios_roles AS
SELECT u.id_usuario, u.username, u.rol, u.activo,
       NVL(v.nombre_completo, 'Personal Administrativo / Recepción') AS profesional_asociado
FROM USUARIO u
LEFT JOIN VETERINARIO v ON u.id_veterinario = v.id_veterinario;

-- -----------------------------------------------------------------------------
