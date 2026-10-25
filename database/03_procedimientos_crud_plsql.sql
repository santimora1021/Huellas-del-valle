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
-- SECCIÓN 3: LOS 25 PROCEDIMIENTOS ALMACENADOS (SP_01 A SP_25)
-- -----------------------------------------------------------------------------

-- SP #1: sp_registrar_cita
CREATE OR REPLACE PROCEDURE sp_registrar_cita(
    p_id_mascota IN NUMBER, p_id_veterinario IN NUMBER,
    p_fecha_hora IN TIMESTAMP, p_motivo IN VARCHAR2, p_id_generado OUT NUMBER
) AS
BEGIN
    IF fn_veterinario_disponible(p_id_veterinario, p_fecha_hora) = 0 THEN
        RAISE_APPLICATION_ERROR(-20001, 'El veterinario ya posee una cita programada en esa fecha y hora.');
    END IF;
    p_id_generado := seq_cita.NEXTVAL;
    INSERT INTO CITA (id_cita, id_mascota, id_veterinario, fecha_hora, motivo, estado)
    VALUES (p_id_generado, p_id_mascota, p_id_veterinario, p_fecha_hora, p_motivo, 'Programada');
    COMMIT;
END;
/

-- SP #2: sp_registrar_consulta
CREATE OR REPLACE PROCEDURE sp_registrar_consulta(
    p_id_cita IN NUMBER, p_sintomas IN VARCHAR2, p_diagnostico IN VARCHAR2,
    p_tratamiento IN VARCHAR2, p_peso_kg IN NUMBER, p_id_consulta OUT NUMBER
) AS
BEGIN
    p_id_consulta := seq_consulta.NEXTVAL;
    INSERT INTO CONSULTA (id_consulta, id_cita, sintomas, diagnostico, tratamiento, peso_registrado_kg)
    VALUES (p_id_consulta, p_id_cita, p_sintomas, p_diagnostico, p_tratamiento, p_peso_kg);
    UPDATE CITA SET estado = 'Atendida' WHERE id_cita = p_id_cita;
    COMMIT;
END;
/

-- SP #3: sp_generar_factura
CREATE OR REPLACE PROCEDURE sp_generar_factura(
    p_id_propietario IN NUMBER, p_id_consulta IN NUMBER,
    p_metodo_pago IN VARCHAR2, p_id_factura OUT NUMBER
) AS
BEGIN
    p_id_factura := seq_factura.NEXTVAL;
    INSERT INTO FACTURA (id_factura, id_propietario, id_consulta, metodo_pago, estado)
    VALUES (p_id_factura, p_id_propietario, p_id_consulta, p_metodo_pago, 'Pagada');
    COMMIT;
END;
/

-- SP #4: sp_agregar_linea_factura
CREATE OR REPLACE PROCEDURE sp_agregar_linea_factura(
    p_id_factura IN NUMBER, p_id_servicio IN NUMBER,
    p_id_producto IN NUMBER, p_cantidad IN NUMBER
) AS
    v_precio NUMBER(12,2);
BEGIN
    IF p_id_servicio IS NOT NULL THEN
        v_precio := fn_obtener_precio_servicio(p_id_servicio);
    ELSE
        v_precio := fn_obtener_precio_producto(p_id_producto);
    END IF;
    INSERT INTO DETALLE_FACTURA (id_detalle, id_factura, id_servicio, id_producto, cantidad, precio_unitario, subtotal_linea)
    VALUES (seq_detalle_factura.NEXTVAL, p_id_factura, p_id_servicio, p_id_producto, p_cantidad, v_precio, v_precio * p_cantidad);
    COMMIT;
END;
/

-- SP #5: sp_insertar_propietario
CREATE OR REPLACE PROCEDURE sp_insertar_propietario(
    p_cedula IN VARCHAR2, p_nombre IN VARCHAR2, p_telefono IN VARCHAR2,
    p_correo IN VARCHAR2, p_direccion IN VARCHAR2, p_id_out OUT NUMBER
) AS
BEGIN
    p_id_out := seq_propietario.NEXTVAL;
    INSERT INTO PROPIETARIO (id_propietario, cedula, nombre_completo, telefono, correo, direccion, activo)
    VALUES (p_id_out, p_cedula, p_nombre, p_telefono, p_correo, p_direccion, 1);
    COMMIT;
END;
/

-- SP #6: sp_actualizar_propietario
CREATE OR REPLACE PROCEDURE sp_actualizar_propietario(
    p_id_propietario IN NUMBER, p_telefono IN VARCHAR2, p_correo IN VARCHAR2, p_direccion IN VARCHAR2
) AS
BEGIN
    UPDATE PROPIETARIO SET telefono = p_telefono, correo = p_correo, direccion = p_direccion
    WHERE id_propietario = p_id_propietario;
    COMMIT;
END;
/

-- SP #7: sp_inactivar_propietario
CREATE OR REPLACE PROCEDURE sp_inactivar_propietario(p_id_propietario IN NUMBER) AS
BEGIN
    UPDATE PROPIETARIO SET activo = 0 WHERE id_propietario = p_id_propietario;
    COMMIT;
END;
/

-- SP #8: sp_insertar_mascota
CREATE OR REPLACE PROCEDURE sp_insertar_mascota(
    p_id_propietario IN NUMBER, p_id_raza IN NUMBER, p_nombre IN VARCHAR2,
    p_sexo IN CHAR, p_fecha_nac IN DATE, p_peso_kg IN NUMBER, p_id_out OUT NUMBER
) AS
BEGIN
    p_id_out := seq_mascota.NEXTVAL;
    INSERT INTO MASCOTA (id_mascota, id_propietario, id_raza, nombre, sexo, fecha_nacimiento, peso_kg, activo)
    VALUES (p_id_out, p_id_propietario, p_id_raza, p_nombre, p_sexo, p_fecha_nac, p_peso_kg, 1);
    COMMIT;
END;
/

-- SP #9: sp_actualizar_mascota
CREATE OR REPLACE PROCEDURE sp_actualizar_mascota(
    p_id_mascota IN NUMBER, p_nombre IN VARCHAR2, p_peso_kg IN NUMBER
) AS
BEGIN
    UPDATE MASCOTA SET nombre = p_nombre, peso_kg = p_peso_kg WHERE id_mascota = p_id_mascota;
    COMMIT;
END;
/

-- SP #10: sp_inactivar_mascota
CREATE OR REPLACE PROCEDURE sp_inactivar_mascota(p_id_mascota IN NUMBER) AS
BEGIN
    UPDATE MASCOTA SET activo = 0 WHERE id_mascota = p_id_mascota;
    COMMIT;
END;
/

-- SP #11: sp_insertar_especie
CREATE OR REPLACE PROCEDURE sp_insertar_especie(p_nombre IN VARCHAR2, p_descripcion IN VARCHAR2) AS
BEGIN
    INSERT INTO ESPECIE (id_especie, nombre, descripcion) VALUES (seq_especie.NEXTVAL, p_nombre, p_descripcion);
    COMMIT;
END;
/

-- SP #12: sp_actualizar_especie
CREATE OR REPLACE PROCEDURE sp_actualizar_especie(p_id_especie IN NUMBER, p_nombre IN VARCHAR2, p_descripcion IN VARCHAR2) AS
BEGIN
    UPDATE ESPECIE SET nombre = p_nombre, descripcion = p_descripcion WHERE id_especie = p_id_especie;
    COMMIT;
END;
/

-- SP #13: sp_insertar_raza
CREATE OR REPLACE PROCEDURE sp_insertar_raza(p_id_especie IN NUMBER, p_nombre IN VARCHAR2) AS
BEGIN
    INSERT INTO RAZA (id_raza, id_especie, nombre) VALUES (seq_raza.NEXTVAL, p_id_especie, p_nombre);
    COMMIT;
END;
/

-- SP #14: sp_actualizar_raza
CREATE OR REPLACE PROCEDURE sp_actualizar_raza(p_id_raza IN NUMBER, p_nombre IN VARCHAR2) AS
BEGIN
    UPDATE RAZA SET nombre = p_nombre WHERE id_raza = p_id_raza;
    COMMIT;
END;
/

-- SP #15: sp_insertar_veterinario
CREATE OR REPLACE PROCEDURE sp_insertar_veterinario(
    p_codigo IN VARCHAR2, p_nombre IN VARCHAR2, p_especialidad IN VARCHAR2, p_telefono IN VARCHAR2
) AS
BEGIN
    INSERT INTO VETERINARIO (id_veterinario, codigo_colegiado, nombre_completo, especialidad, telefono, activo)
    VALUES (seq_veterinario.NEXTVAL, p_codigo, p_nombre, p_especialidad, p_telefono, 1);
    COMMIT;
END;
/

-- SP #16: sp_actualizar_veterinario
CREATE OR REPLACE PROCEDURE sp_actualizar_veterinario(
    p_id_veterinario IN NUMBER, p_especialidad IN VARCHAR2, p_telefono IN VARCHAR2, p_activo IN NUMBER
) AS
BEGIN
    UPDATE VETERINARIO SET especialidad = p_especialidad, telefono = p_telefono, activo = p_activo
    WHERE id_veterinario = p_id_veterinario;
    COMMIT;
END;
/

-- SP #17: sp_cancelar_cita
CREATE OR REPLACE PROCEDURE sp_cancelar_cita(p_id_cita IN NUMBER) AS
BEGIN
    UPDATE CITA SET estado = 'Cancelada' WHERE id_cita = p_id_cita;
    COMMIT;
END;
/

-- SP #18: sp_reprogramar_cita
CREATE OR REPLACE PROCEDURE sp_reprogramar_cita(p_id_cita IN NUMBER, p_nueva_fecha IN TIMESTAMP) AS
    v_id_vet NUMBER;
BEGIN
    SELECT id_veterinario INTO v_id_vet FROM CITA WHERE id_cita = p_id_cita;
    IF fn_veterinario_disponible(v_id_vet, p_nueva_fecha) = 0 THEN
        RAISE_APPLICATION_ERROR(-20002, 'El veterinario no está disponible en el nuevo horario solicitado.');
    END IF;
    UPDATE CITA SET fecha_hora = p_nueva_fecha WHERE id_cita = p_id_cita;
    COMMIT;
END;
/

-- SP #19: sp_insertar_servicio
CREATE OR REPLACE PROCEDURE sp_insertar_servicio(p_codigo IN VARCHAR2, p_nombre IN VARCHAR2, p_precio IN NUMBER) AS
BEGIN
    INSERT INTO SERVICIO (id_servicio, codigo, nombre, precio_unitario, activo)
    VALUES (seq_servicio.NEXTVAL, p_codigo, p_nombre, p_precio, 1);
    COMMIT;
END;
/

-- SP #20: sp_actualizar_servicio
CREATE OR REPLACE PROCEDURE sp_actualizar_servicio(p_id_servicio IN NUMBER, p_precio IN NUMBER, p_activo IN NUMBER) AS
BEGIN
    UPDATE SERVICIO SET precio_unitario = p_precio, activo = p_activo WHERE id_servicio = p_id_servicio;
    COMMIT;
END;
/

-- SP #21: sp_insertar_proveedor
CREATE OR REPLACE PROCEDURE sp_insertar_proveedor(
    p_cedula_jur IN VARCHAR2, p_empresa IN VARCHAR2, p_telefono IN VARCHAR2, p_correo IN VARCHAR2
) AS
BEGIN
    INSERT INTO PROVEEDOR (id_proveedor, cedula_juridica, nombre_empresa, telefono, correo)
    VALUES (seq_proveedor.NEXTVAL, p_cedula_jur, p_empresa, p_telefono, p_correo);
    COMMIT;
END;
/

-- SP #22: sp_actualizar_proveedor
CREATE OR REPLACE PROCEDURE sp_actualizar_proveedor(
    p_id_proveedor IN NUMBER, p_telefono IN VARCHAR2, p_correo IN VARCHAR2
) AS
BEGIN
    UPDATE PROVEEDOR SET telefono = p_telefono, correo = p_correo WHERE id_proveedor = p_id_proveedor;
    COMMIT;
END;
/

-- SP #23: sp_insertar_producto
CREATE OR REPLACE PROCEDURE sp_insertar_producto(
    p_id_proveedor IN NUMBER, p_sku IN VARCHAR2, p_nombre IN VARCHAR2,
    p_precio IN NUMBER, p_stock_ini IN NUMBER, p_stock_min IN NUMBER
) AS
BEGIN
    INSERT INTO PRODUCTO (id_producto, id_proveedor, codigo_sku, nombre, precio_unitario, stock_actual, stock_minimo, activo)
    VALUES (seq_producto.NEXTVAL, p_id_proveedor, p_sku, p_nombre, p_precio, p_stock_ini, p_stock_min, 1);
    COMMIT;
END;
/

-- SP #24: sp_registrar_ingreso_stock
CREATE OR REPLACE PROCEDURE sp_registrar_ingreso_stock(p_id_producto IN NUMBER, p_cantidad_ingreso IN NUMBER) AS
BEGIN
    UPDATE PRODUCTO SET stock_actual = stock_actual + p_cantidad_ingreso WHERE id_producto = p_id_producto;
    COMMIT;
END;
/

-- SP #25: sp_crear_usuario_sistema
CREATE OR REPLACE PROCEDURE sp_crear_usuario_sistema(
    p_username IN VARCHAR2, p_hash IN VARCHAR2, p_rol IN VARCHAR2, p_id_vet IN NUMBER
) AS
BEGIN
    INSERT INTO USUARIO (id_usuario, username, password_hash, rol, id_veterinario, activo)
    VALUES (seq_usuario.NEXTVAL, p_username, p_hash, p_rol, p_id_vet, 1);
    COMMIT;
END;
/

-- -----------------------------------------------------------------------------
