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
-- SECCIÓN 5: LOS 10 PAQUETES CON LOS 15 CURSORES (PKG_01 A PKG_10 / CUR_01 A CUR_15)
-- -----------------------------------------------------------------------------

-- PKG #1: pkg_inventario (Incluye CUR #1 y CUR #8)
CREATE OR REPLACE PACKAGE pkg_inventario AS
    CURSOR cur_productos_bajo_stock IS
        SELECT codigo_sku, nombre, stock_actual, stock_minimo FROM PRODUCTO WHERE stock_actual <= stock_minimo;
    PROCEDURE prc_listar_catalogo_productos(p_cursor OUT SYS_REFCURSOR); -- CUR #8
END pkg_inventario;
/
CREATE OR REPLACE PACKAGE BODY pkg_inventario AS
    PROCEDURE prc_listar_catalogo_productos(p_cursor OUT SYS_REFCURSOR) IS
    BEGIN
        OPEN p_cursor FOR SELECT * FROM PRODUCTO WHERE activo = 1 ORDER BY nombre;
    END;
END pkg_inventario;
/

-- PKG #2: pkg_seguridad_usuarios
CREATE OR REPLACE PACKAGE pkg_seguridad_usuarios AS
    FUNCTION fn_login(p_user IN VARCHAR2, p_hash IN VARCHAR2) RETURN VARCHAR2;
END pkg_seguridad_usuarios;
/
CREATE OR REPLACE PACKAGE BODY pkg_seguridad_usuarios AS
    FUNCTION fn_login(p_user IN VARCHAR2, p_hash IN VARCHAR2) RETURN VARCHAR2 IS
    BEGIN
        RETURN fn_validar_credenciales(p_user, p_hash);
    END;
END pkg_seguridad_usuarios;
/

-- PKG #3: pkg_propietarios (Incluye CUR #2)
CREATE OR REPLACE PACKAGE pkg_propietarios AS
    PROCEDURE prc_obtener_propietarios(p_cursor OUT SYS_REFCURSOR); -- CUR #2
END pkg_propietarios;
/
CREATE OR REPLACE PACKAGE BODY pkg_propietarios AS
    PROCEDURE prc_obtener_propietarios(p_cursor OUT SYS_REFCURSOR) IS
    BEGIN
        OPEN p_cursor FOR SELECT * FROM PROPIETARIO WHERE activo = 1 ORDER BY nombre_completo;
    END;
END pkg_propietarios;
/

-- PKG #4: pkg_catalogo_especies (Incluye CUR #11)
CREATE OR REPLACE PACKAGE pkg_catalogo_especies AS
    PROCEDURE prc_razas_por_especie(p_id_especie IN NUMBER, p_cursor OUT SYS_REFCURSOR); -- CUR #11
END pkg_catalogo_especies;
/
CREATE OR REPLACE PACKAGE BODY pkg_catalogo_especies AS
    PROCEDURE prc_razas_por_especie(p_id_especie IN NUMBER, p_cursor OUT SYS_REFCURSOR) IS
    BEGIN
        OPEN p_cursor FOR SELECT id_raza, nombre FROM RAZA WHERE id_especie = p_id_especie ORDER BY nombre;
    END;
END pkg_catalogo_especies;
/

-- PKG #5: pkg_mascotas (Incluye CUR #3 y CUR #15)
CREATE OR REPLACE PACKAGE pkg_mascotas AS
    CURSOR cur_recordatorio_vacunacion IS
        SELECT id_mascota, nombre FROM MASCOTA WHERE activo = 1; -- CUR #15
    PROCEDURE prc_mascotas_por_propietario(p_id_prop IN NUMBER, p_cursor OUT SYS_REFCURSOR); -- CUR #3
END pkg_mascotas;
/
CREATE OR REPLACE PACKAGE BODY pkg_mascotas AS
    PROCEDURE prc_mascotas_por_propietario(p_id_prop IN NUMBER, p_cursor OUT SYS_REFCURSOR) IS
    BEGIN
        OPEN p_cursor FOR SELECT * FROM MASCOTA WHERE id_propietario = p_id_prop AND activo = 1;
    END;
END pkg_mascotas;
/

-- PKG #6: pkg_veterinarios (Incluye CUR #12 y CUR #13)
CREATE OR REPLACE PACKAGE pkg_veterinarios AS
    PROCEDURE prc_veterinarios_activos(p_cursor OUT SYS_REFCURSOR); -- CUR #12
    PROCEDURE prc_proveedores_activos(p_cursor OUT SYS_REFCURSOR);  -- CUR #13
END pkg_veterinarios;
/
CREATE OR REPLACE PACKAGE BODY pkg_veterinarios AS
    PROCEDURE prc_veterinarios_activos(p_cursor OUT SYS_REFCURSOR) IS
    BEGIN
        OPEN p_cursor FOR SELECT * FROM VETERINARIO WHERE activo = 1 ORDER BY nombre_completo;
    END;
    PROCEDURE prc_proveedores_activos(p_cursor OUT SYS_REFCURSOR) IS
    BEGIN
        OPEN p_cursor FOR SELECT * FROM PROVEEDOR ORDER BY nombre_empresa;
    END;
END pkg_veterinarios;
/

-- PKG #7: pkg_agenda_citas (Incluye CUR #5 y CUR #6)
CREATE OR REPLACE PACKAGE pkg_agenda_citas AS
    PROCEDURE prc_citas_del_dia(p_fecha IN DATE, p_cursor OUT SYS_REFCURSOR); -- CUR #5
    PROCEDURE prc_citas_por_veterinario(p_id_vet IN NUMBER, p_cursor OUT SYS_REFCURSOR); -- CUR #6
END pkg_agenda_citas;
/
CREATE OR REPLACE PACKAGE BODY pkg_agenda_citas AS
    PROCEDURE prc_citas_del_dia(p_fecha IN DATE, p_cursor OUT SYS_REFCURSOR) IS
    BEGIN
        OPEN p_cursor FOR SELECT * FROM vw_agenda_citas_diaria WHERE TRUNC(fecha_hora) = TRUNC(p_fecha);
    END;
    PROCEDURE prc_citas_por_veterinario(p_id_vet IN NUMBER, p_cursor OUT SYS_REFCURSOR) IS
    BEGIN
        OPEN p_cursor FOR SELECT * FROM CITA WHERE id_veterinario = p_id_vet ORDER BY fecha_hora DESC;
    END;
END pkg_agenda_citas;
/

-- PKG #8: pkg_clinica_consultas (Incluye CUR #4)
CREATE OR REPLACE PACKAGE pkg_clinica_consultas AS
    PROCEDURE prc_historial_mascota(p_id_mascota IN NUMBER, p_cursor OUT SYS_REFCURSOR); -- CUR #4
END pkg_clinica_consultas;
/
CREATE OR REPLACE PACKAGE BODY pkg_clinica_consultas AS
    PROCEDURE prc_historial_mascota(p_id_mascota IN NUMBER, p_cursor OUT SYS_REFCURSOR) IS
    BEGIN
        OPEN p_cursor FOR SELECT * FROM vw_historial_clinico WHERE id_mascota = p_id_mascota;
    END;
END pkg_clinica_consultas;
/

-- PKG #9: pkg_servicios_clinicos (Incluye CUR #7)
CREATE OR REPLACE PACKAGE pkg_servicios_clinicos AS
    PROCEDURE prc_catalogo_servicios(p_cursor OUT SYS_REFCURSOR); -- CUR #7
END pkg_servicios_clinicos;
/
CREATE OR REPLACE PACKAGE BODY pkg_servicios_clinicos AS
    PROCEDURE prc_catalogo_servicios(p_cursor OUT SYS_REFCURSOR) IS
    BEGIN
        OPEN p_cursor FOR SELECT * FROM SERVICIO WHERE activo = 1 ORDER BY nombre;
    END;
END pkg_servicios_clinicos;
/

-- PKG #10: pkg_facturacion (Incluye CUR #9, CUR #10 y CUR #14)
CREATE OR REPLACE PACKAGE pkg_facturacion AS
    CURSOR cur_resumen_mensual_ventas IS
        SELECT metodo_pago, SUM(total) AS total_metodo FROM FACTURA WHERE estado = 'Pagada' GROUP BY metodo_pago; -- CUR #14
    PROCEDURE prc_detalles_de_factura(p_id_factura IN NUMBER, p_cursor OUT SYS_REFCURSOR); -- CUR #9
    PROCEDURE prc_facturas_por_propietario(p_id_prop IN NUMBER, p_cursor OUT SYS_REFCURSOR); -- CUR #10
END pkg_facturacion;
/
CREATE OR REPLACE PACKAGE BODY pkg_facturacion AS
    PROCEDURE prc_detalles_de_factura(p_id_factura IN NUMBER, p_cursor OUT SYS_REFCURSOR) IS
    BEGIN
        OPEN p_cursor FOR SELECT * FROM DETALLE_FACTURA WHERE id_factura = p_id_factura;
    END;
    PROCEDURE prc_facturas_por_propietario(p_id_prop IN NUMBER, p_cursor OUT SYS_REFCURSOR) IS
    BEGIN
        OPEN p_cursor FOR SELECT * FROM FACTURA WHERE id_propietario = p_id_prop ORDER BY fecha_emision DESC;
    END;
END pkg_facturacion;
/

-- -----------------------------------------------------------------------------
