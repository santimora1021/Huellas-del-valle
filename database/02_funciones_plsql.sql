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
-- SECCIÓN 2: LAS 15 FUNCIONES ALMACENADAS (FN_01 A FN_15)
-- -----------------------------------------------------------------------------

-- FN #1: fn_veterinario_disponible
CREATE OR REPLACE FUNCTION fn_veterinario_disponible(
    p_id_veterinario IN NUMBER,
    p_fecha_hora IN TIMESTAMP
) RETURN NUMBER IS
    v_choques NUMBER := 0;
BEGIN
    SELECT COUNT(*) INTO v_choques
    FROM CITA
    WHERE id_veterinario = p_id_veterinario
      AND estado = 'Programada'
      AND fecha_hora = p_fecha_hora;
    RETURN CASE WHEN v_choques = 0 THEN 1 ELSE 0 END;
END;
/

-- FN #2: fn_calcular_edad_mascota
CREATE OR REPLACE FUNCTION fn_calcular_edad_mascota(p_id_mascota IN NUMBER) RETURN NUMBER IS
    v_nac DATE;
BEGIN
    SELECT fecha_nacimiento INTO v_nac FROM MASCOTA WHERE id_mascota = p_id_mascota;
    RETURN TRUNC(MONTHS_BETWEEN(SYSDATE, v_nac) / 12, 1);
EXCEPTION WHEN NO_DATA_FOUND THEN RETURN 0;
END;
/

-- FN #3: fn_calcular_iva_factura
CREATE OR REPLACE FUNCTION fn_calcular_iva_factura(p_subtotal IN NUMBER) RETURN NUMBER IS
BEGIN
    RETURN ROUND(NVL(p_subtotal, 0) * 0.13, 2);
END;
/

-- FN #4: fn_calcular_total_factura
CREATE OR REPLACE FUNCTION fn_calcular_total_factura(p_id_factura IN NUMBER) RETURN NUMBER IS
    v_sub NUMBER(12,2);
BEGIN
    SELECT NVL(SUM(subtotal_linea), 0) INTO v_sub FROM DETALLE_FACTURA WHERE id_factura = p_id_factura;
    RETURN ROUND(v_sub + fn_calcular_iva_factura(v_sub), 2);
END;
/

-- FN #5: fn_verificar_stock_disponible
CREATE OR REPLACE FUNCTION fn_verificar_stock_disponible(p_id_producto IN NUMBER, p_cantidad IN NUMBER) RETURN NUMBER IS
    v_stock NUMBER;
BEGIN
    SELECT stock_actual INTO v_stock FROM PRODUCTO WHERE id_producto = p_id_producto;
    RETURN CASE WHEN v_stock >= p_cantidad THEN 1 ELSE 0 END;
EXCEPTION WHEN NO_DATA_FOUND THEN RETURN 0;
END;
/

-- FN #6: fn_total_mascotas_propietario
CREATE OR REPLACE FUNCTION fn_total_mascotas_propietario(p_id_propietario IN NUMBER) RETURN NUMBER IS
    v_total NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_total FROM MASCOTA WHERE id_propietario = p_id_propietario AND activo = 1;
    RETURN v_total;
END;
/

-- FN #7: fn_total_citas_pendientes_vet
CREATE OR REPLACE FUNCTION fn_total_citas_pendientes_vet(p_id_veterinario IN NUMBER) RETURN NUMBER IS
    v_total NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_total FROM CITA WHERE id_veterinario = p_id_veterinario AND estado = 'Programada';
    RETURN v_total;
END;
/

-- FN #8: fn_obtener_precio_servicio
CREATE OR REPLACE FUNCTION fn_obtener_precio_servicio(p_id_servicio IN NUMBER) RETURN NUMBER IS
    v_precio NUMBER(12,2);
BEGIN
    SELECT precio_unitario INTO v_precio FROM SERVICIO WHERE id_servicio = p_id_servicio;
    RETURN v_precio;
EXCEPTION WHEN NO_DATA_FOUND THEN RETURN 0;
END;
/

-- FN #9: fn_obtener_precio_producto
CREATE OR REPLACE FUNCTION fn_obtener_precio_producto(p_id_producto IN NUMBER) RETURN NUMBER IS
    v_precio NUMBER(12,2);
BEGIN
    SELECT precio_unitario INTO v_precio FROM PRODUCTO WHERE id_producto = p_id_producto;
    RETURN v_precio;
EXCEPTION WHEN NO_DATA_FOUND THEN RETURN 0;
END;
/

-- FN #10: fn_gasto_historico_propietario
CREATE OR REPLACE FUNCTION fn_gasto_historico_propietario(p_id_propietario IN NUMBER) RETURN NUMBER IS
    v_gasto NUMBER(12,2);
BEGIN
    SELECT NVL(SUM(total), 0) INTO v_gasto FROM FACTURA WHERE id_propietario = p_id_propietario AND estado = 'Pagada';
    RETURN v_gasto;
END;
/

-- FN #11: fn_contar_productos_criticos
CREATE OR REPLACE FUNCTION fn_contar_productos_criticos RETURN NUMBER IS
    v_criticos NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_criticos FROM PRODUCTO WHERE stock_actual <= stock_minimo AND activo = 1;
    RETURN v_criticos;
END;
/

-- FN #12: fn_validar_credenciales
CREATE OR REPLACE FUNCTION fn_validar_credenciales(p_username IN VARCHAR2, p_hash IN VARCHAR2) RETURN VARCHAR2 IS
    v_rol VARCHAR2(30);
BEGIN
    SELECT rol INTO v_rol FROM USUARIO WHERE username = p_username AND password_hash = p_hash AND activo = 1;
    RETURN v_rol;
EXCEPTION WHEN NO_DATA_FOUND THEN RETURN 'DENEGADO';
END;
/

-- FN #13: fn_ultima_visita_mascota
CREATE OR REPLACE FUNCTION fn_ultima_visita_mascota(p_id_mascota IN NUMBER) RETURN DATE IS
    v_fecha DATE;
BEGIN
    SELECT CAST(MAX(con.fecha_atencion) AS DATE) INTO v_fecha
    FROM CONSULTA con INNER JOIN CITA cit ON con.id_cita = cit.id_cita
    WHERE cit.id_mascota = p_id_mascota;
    RETURN v_fecha;
END;
/

-- FN #14: fn_ingresos_del_mes
CREATE OR REPLACE FUNCTION fn_ingresos_del_mes(p_mes IN NUMBER, p_anio IN NUMBER) RETURN NUMBER IS
    v_ingresos NUMBER(12,2);
BEGIN
    SELECT NVL(SUM(total), 0) INTO v_ingresos
    FROM FACTURA
    WHERE EXTRACT(MONTH FROM fecha_emision) = p_mes
      AND EXTRACT(YEAR FROM fecha_emision) = p_anio
      AND estado = 'Pagada';
    RETURN v_ingresos;
END;
/

-- FN #15: fn_promedio_peso_raza
CREATE OR REPLACE FUNCTION fn_promedio_peso_raza(p_id_raza IN NUMBER) RETURN NUMBER IS
    v_prom NUMBER(6,2);
BEGIN
    SELECT ROUND(NVL(AVG(peso_kg), 0), 2) INTO v_prom FROM MASCOTA WHERE id_raza = p_id_raza AND activo = 1;
    RETURN v_prom;
END;
/

-- -----------------------------------------------------------------------------
