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
-- SECCIÓN 1: SECUENCIAS Y TABLAS EN TERCERA FORMA NORMAL (13 TABLAS)
-- -----------------------------------------------------------------------------
CREATE SEQUENCE seq_especie START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seq_raza START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seq_propietario START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seq_mascota START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seq_veterinario START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seq_usuario START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seq_cita START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seq_consulta START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seq_servicio START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seq_proveedor START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seq_producto START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seq_factura START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seq_detalle_factura START WITH 1 INCREMENT BY 1 NOCACHE;

CREATE TABLE ESPECIE (
    id_especie NUMBER(10) PRIMARY KEY,
    nombre VARCHAR2(60) NOT NULL UNIQUE,
    descripcion VARCHAR2(200)
);

CREATE TABLE RAZA (
    id_raza NUMBER(10) PRIMARY KEY,
    id_especie NUMBER(10) NOT NULL,
    nombre VARCHAR2(80) NOT NULL,
    CONSTRAINT fk_raza_especie FOREIGN KEY (id_especie) REFERENCES ESPECIE(id_especie)
);

CREATE TABLE PROPIETARIO (
    id_propietario NUMBER(10) PRIMARY KEY,
    cedula VARCHAR2(20) NOT NULL UNIQUE,
    nombre_completo VARCHAR2(120) NOT NULL,
    telefono VARCHAR2(20) NOT NULL,
    correo VARCHAR2(120) NOT NULL UNIQUE,
    direccion VARCHAR2(250) NOT NULL,
    activo NUMBER(1) DEFAULT 1 NOT NULL CHECK (activo IN (0, 1))
);

CREATE TABLE MASCOTA (
    id_mascota NUMBER(10) PRIMARY KEY,
    id_propietario NUMBER(10) NOT NULL,
    id_raza NUMBER(10) NOT NULL,
    nombre VARCHAR2(80) NOT NULL,
    sexo CHAR(1) NOT NULL CHECK (sexo IN ('M', 'H')),
    fecha_nacimiento DATE NOT NULL,
    peso_kg NUMBER(6,2) NOT NULL CHECK (peso_kg > 0),
    activo NUMBER(1) DEFAULT 1 NOT NULL CHECK (activo IN (0, 1)),
    CONSTRAINT fk_mascota_prop FOREIGN KEY (id_propietario) REFERENCES PROPIETARIO(id_propietario),
    CONSTRAINT fk_mascota_raza FOREIGN KEY (id_raza) REFERENCES RAZA(id_raza)
);

CREATE TABLE VETERINARIO (
    id_veterinario NUMBER(10) PRIMARY KEY,
    codigo_colegiado VARCHAR2(25) NOT NULL UNIQUE,
    nombre_completo VARCHAR2(120) NOT NULL,
    especialidad VARCHAR2(80) NOT NULL,
    telefono VARCHAR2(20) NOT NULL,
    activo NUMBER(1) DEFAULT 1 NOT NULL CHECK (activo IN (0, 1))
);

CREATE TABLE USUARIO (
    id_usuario NUMBER(10) PRIMARY KEY,
    username VARCHAR2(50) NOT NULL UNIQUE,
    password_hash VARCHAR2(256) NOT NULL,
    rol VARCHAR2(30) NOT NULL CHECK (rol IN ('Administrador', 'Veterinario', 'Recepcionista')),
    id_veterinario NUMBER(10) NULL,
    activo NUMBER(1) DEFAULT 1 NOT NULL CHECK (activo IN (0, 1)),
    CONSTRAINT fk_usuario_vet FOREIGN KEY (id_veterinario) REFERENCES VETERINARIO(id_veterinario)
);

CREATE TABLE CITA (
    id_cita NUMBER(10) PRIMARY KEY,
    id_mascota NUMBER(10) NOT NULL,
    id_veterinario NUMBER(10) NOT NULL,
    fecha_hora TIMESTAMP NOT NULL,
    motivo VARCHAR2(250) NOT NULL,
    estado VARCHAR2(20) DEFAULT 'Programada' NOT NULL CHECK (estado IN ('Programada', 'Atendida', 'Cancelada')),
    CONSTRAINT fk_cita_mascota FOREIGN KEY (id_mascota) REFERENCES MASCOTA(id_mascota),
    CONSTRAINT fk_cita_vet FOREIGN KEY (id_veterinario) REFERENCES VETERINARIO(id_veterinario)
);

CREATE TABLE CONSULTA (
    id_consulta NUMBER(10) PRIMARY KEY,
    id_cita NUMBER(10) NOT NULL UNIQUE,
    fecha_atencion TIMESTAMP DEFAULT SYSTIMESTAMP NOT NULL,
    sintomas VARCHAR2(500) NOT NULL,
    diagnostico VARCHAR2(500) NOT NULL,
    tratamiento VARCHAR2(600) NOT NULL,
    peso_registrado_kg NUMBER(6,2) NOT NULL CHECK (peso_registrado_kg > 0),
    CONSTRAINT fk_consulta_cita FOREIGN KEY (id_cita) REFERENCES CITA(id_cita)
);

CREATE TABLE SERVICIO (
    id_servicio NUMBER(10) PRIMARY KEY,
    codigo VARCHAR2(20) NOT NULL UNIQUE,
    nombre VARCHAR2(120) NOT NULL,
    precio_unitario NUMBER(12,2) NOT NULL CHECK (precio_unitario > 0),
    activo NUMBER(1) DEFAULT 1 NOT NULL CHECK (activo IN (0, 1))
);

CREATE TABLE PROVEEDOR (
    id_proveedor NUMBER(10) PRIMARY KEY,
    cedula_juridica VARCHAR2(20) NOT NULL UNIQUE,
    nombre_empresa VARCHAR2(140) NOT NULL,
    telefono VARCHAR2(20) NOT NULL,
    correo VARCHAR2(120) NOT NULL
);

CREATE TABLE PRODUCTO (
    id_producto NUMBER(10) PRIMARY KEY,
    id_proveedor NUMBER(10) NOT NULL,
    codigo_sku VARCHAR2(30) NOT NULL UNIQUE,
    nombre VARCHAR2(120) NOT NULL,
    precio_unitario NUMBER(12,2) NOT NULL CHECK (precio_unitario > 0),
    stock_actual NUMBER(10) DEFAULT 0 NOT NULL CHECK (stock_actual >= 0),
    stock_minimo NUMBER(10) DEFAULT 5 NOT NULL CHECK (stock_minimo >= 0),
    activo NUMBER(1) DEFAULT 1 NOT NULL CHECK (activo IN (0, 1)),
    CONSTRAINT fk_producto_prov FOREIGN KEY (id_proveedor) REFERENCES PROVEEDOR(id_proveedor)
);

CREATE TABLE FACTURA (
    id_factura NUMBER(10) PRIMARY KEY,
    id_propietario NUMBER(10) NOT NULL,
    id_consulta NUMBER(10) NULL UNIQUE,
    fecha_emision TIMESTAMP DEFAULT SYSTIMESTAMP NOT NULL,
    subtotal NUMBER(12,2) DEFAULT 0 NOT NULL,
    impuesto_iva NUMBER(12,2) DEFAULT 0 NOT NULL,
    total NUMBER(12,2) DEFAULT 0 NOT NULL,
    metodo_pago VARCHAR2(30) NOT NULL CHECK (metodo_pago IN ('Efectivo', 'Tarjeta', 'SINPE')),
    estado VARCHAR2(20) DEFAULT 'Pagada' NOT NULL CHECK (estado IN ('Pagada', 'Anulada')),
    CONSTRAINT fk_factura_prop FOREIGN KEY (id_propietario) REFERENCES PROPIETARIO(id_propietario),
    CONSTRAINT fk_factura_cons FOREIGN KEY (id_consulta) REFERENCES CONSULTA(id_consulta)
);

CREATE TABLE DETALLE_FACTURA (
    id_detalle NUMBER(10) PRIMARY KEY,
    id_factura NUMBER(10) NOT NULL,
    id_servicio NUMBER(10) NULL,
    id_producto NUMBER(10) NULL,
    cantidad NUMBER(10) NOT NULL CHECK (cantidad > 0),
    precio_unitario NUMBER(12,2) NOT NULL CHECK (precio_unitario > 0),
    subtotal_linea NUMBER(12,2) NOT NULL,
    CONSTRAINT fk_det_factura FOREIGN KEY (id_factura) REFERENCES FACTURA(id_factura),
    CONSTRAINT fk_det_servicio FOREIGN KEY (id_servicio) REFERENCES SERVICIO(id_servicio),
    CONSTRAINT fk_det_producto FOREIGN KEY (id_producto) REFERENCES PRODUCTO(id_producto),
    CONSTRAINT chk_item_exclusivo CHECK (
        (id_servicio IS NOT NULL AND id_producto IS NULL) OR
        (id_servicio IS NULL AND id_producto IS NOT NULL)
    )
);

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
-- SECCIÓN 6: LOS 5 DISPARADORES / TRIGGERS (TRG_01 A TRG_05)
-- -----------------------------------------------------------------------------

-- TRG #1: trg_descontar_stock
CREATE OR REPLACE TRIGGER trg_descontar_stock
BEFORE INSERT ON DETALLE_FACTURA
FOR EACH ROW
BEGIN
    IF :NEW.id_producto IS NOT NULL THEN
        IF fn_verificar_stock_disponible(:NEW.id_producto, :NEW.cantidad) = 0 THEN
            RAISE_APPLICATION_ERROR(-20010, 'Stock insuficiente en inventario para el producto solicitado.');
        END IF;
        UPDATE PRODUCTO SET stock_actual = stock_actual - :NEW.cantidad WHERE id_producto = :NEW.id_producto;
    END IF;
END;
/

-- TRG #2: trg_validar_traslape_cita
CREATE OR REPLACE TRIGGER trg_validar_traslape_cita
BEFORE INSERT ON CITA
FOR EACH ROW
DECLARE
    v_ocupado NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_ocupado FROM CITA
    WHERE id_veterinario = :NEW.id_veterinario AND fecha_hora = :NEW.fecha_hora AND estado = 'Programada';
    IF v_ocupado > 0 THEN
        RAISE_APPLICATION_ERROR(-20011, 'Choque de horario detectado por disparador en la agenda médica.');
    END IF;
END;
/

-- TRG #3: trg_actualizar_totales_factura
CREATE OR REPLACE TRIGGER trg_actualizar_totales_factura
AFTER INSERT OR DELETE ON DETALLE_FACTURA
FOR EACH ROW
DECLARE
    v_id_fac NUMBER := NVL(:NEW.id_factura, :OLD.id_factura);
    v_delta  NUMBER := NVL(:NEW.subtotal_linea, 0) - NVL(:OLD.subtotal_linea, 0);
BEGIN
    UPDATE FACTURA
    SET subtotal = subtotal + v_delta,
        impuesto_iva = ROUND((subtotal + v_delta) * 0.13, 2),
        total = ROUND((subtotal + v_delta) * 1.13, 2)
    WHERE id_factura = v_id_fac;
END;
/

-- TRG #4: trg_sincronizar_peso_mascota
CREATE OR REPLACE TRIGGER trg_sincronizar_peso_mascota
AFTER INSERT ON CONSULTA
FOR EACH ROW
BEGIN
    UPDATE MASCOTA SET peso_kg = :NEW.peso_registrado_kg
    WHERE id_mascota = (SELECT id_mascota FROM CITA WHERE id_cita = :NEW.id_cita);
END;
/

-- TRG #5: trg_prevenir_borrado_fisico_prop
CREATE OR REPLACE TRIGGER trg_prevenir_borrado_fisico_prop
BEFORE DELETE ON PROPIETARIO
FOR EACH ROW
BEGIN
    RAISE_APPLICATION_ERROR(-20015, 'Operación denegada: utilice sp_inactivar_propietario para baja lógica.');
END;
/

-- =============================================================================
-- UNIVERSIDAD FIDÉLITAS - SC-504 LENGUAJES DE BASE DE DATOS
-- CLÍNICA VETERINARIA "HUELLAS DEL VALLE" (SANTO DOMINGO DE HEREDIA)
-- SECCIÓN 7: CARGA DE DATOS SEMILLA MEDIANTE PROCEDIMIENTOS ALMACENADOS
-- =============================================================================
DECLARE
    v_id_prop1 NUMBER;
    v_id_prop2 NUMBER;
    v_id_masc1 NUMBER;
    v_id_masc2 NUMBER;
    v_id_cita1 NUMBER;
    v_id_cons1 NUMBER;
    v_id_fact1 NUMBER;
BEGIN
    -- 1. Especies y Razas (SP #11 y SP #13)
    sp_insertar_especie('Canino', 'Perros domésticos de todas las tallas');
    sp_insertar_especie('Felino', 'Gatos domésticos');
    sp_insertar_especie('Exótico', 'Conejos, aves y pequeños mamíferos');

    sp_insertar_raza(1, 'Golden Retriever');
    sp_insertar_raza(1, 'Pastor Alemán');
    sp_insertar_raza(1, 'French Poodle');
    sp_insertar_raza(2, 'Siamés');
    sp_insertar_raza(2, 'Persa');

    -- 2. Veterinarios y Usuarios del Sistema (SP #15 y SP #25)
    sp_insertar_veterinario('CMV-1045', 'Dra. Valeria Solís Méndez', 'Medicina Interna', '8844-1122');
    sp_insertar_veterinario('CMV-1189', 'Dr. Esteban Rojas Vargas', 'Cirugía General', '8855-3344');
    sp_insertar_veterinario('CMV-1302', 'Dra. Sofía Calderón Mora', 'Dermatología', '8866-5566');

    sp_crear_usuario_sistema('admin.huellas', 'e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855', 'Administrador', NULL);
    sp_crear_usuario_sistema('vsolis', '8c6976e5b5410415bde908bd4dee15dfb167a9c873fc4bb8a81f6f2ab448a918', 'Veterinario', 1);
    sp_crear_usuario_sistema('recepcion1', '240be518fabd2724ddb6f04eeb1da5967448d7e831c08c8fa822809f74c720a9', 'Recepcionista', NULL);

    -- 3. Propietarios y Mascotas (SP #5 y SP #8)
    sp_insertar_propietario('4-0231-0891', 'Carlos Alberto Jiménez Chaves', '8711-2233', 'cjimenez@correo.cr', 'Santo Domingo de Heredia, 200m Norte del Parque', v_id_prop1);
    sp_insertar_propietario('1-1452-0774', 'María Fernanda Brenes Salas', '8922-4455', 'mfbrenes@correo.cr', 'San Vicente de Santo Domingo, Heredia', v_id_prop2);

    sp_insertar_mascota(v_id_prop1, 1, 'Max', 'M', TO_DATE('2022-05-14', 'YYYY-MM-DD'), 28.50, v_id_masc1);
    sp_insertar_mascota(v_id_prop2, 4, 'Luna', 'H', TO_DATE('2023-09-20', 'YYYY-MM-DD'), 4.20, v_id_masc2);

    -- 4. Servicios Clínicos, Proveedores y Productos (SP #19, SP #21 y SP #23)
    sp_insertar_servicio('SRV-CON-01', 'Consulta Médica General Veterinaria', 18000);
    sp_insertar_servicio('SRV-VAC-01', 'Vacunación Múltiple Anual', 15000);
    sp_insertar_servicio('SRV-DES-01', 'Desparasitación Interna y Externa', 12000);

    sp_insertar_proveedor('3-101-554433', 'Distribuidora Veterinaria del Valle S.A.', '2244-8899', 'ventas@vetvalle.co.cr');
    sp_insertar_proveedor('3-101-778899', 'Laboratorios Farmavet Costa Rica', '2260-1100', 'pedidos@farmavet.cr');

    sp_insertar_producto(1, 'MED-ANT-001', 'Amoxicilina Veterinaria 250mg', 8500, 40, 10);
    sp_insertar_producto(1, 'MED- antip-02', 'Pipeta Antipulgas Canina Grande', 11500, 25, 5);
    sp_insertar_producto(2, 'ALI-VET-003', 'Alimento Renal Terapéutico 3kg', 24500, 4, 5);

    -- 5. Cita, Consulta y Factura con IVA 13% y Descuento de Stock (SP #1, SP #2, SP #3 y SP #4)
    sp_registrar_cita(v_id_masc1, 1, TO_TIMESTAMP('2026-11-05 09:00:00', 'YYYY-MM-DD HH24:MI:SS'), 'Control anual y vacunación', v_id_cita1);
    sp_registrar_consulta(v_id_cita1, 'Paciente activo, apetito normal', 'Sano - Control preventivo', 'Se aplica vacuna anual y antipulgas', 28.90, v_id_cons1);

    sp_generar_factura(v_id_prop1, v_id_cons1, 'SINPE', v_id_fact1);
    sp_agregar_linea_factura(v_id_fact1, 1, NULL, 1);
    sp_agregar_linea_factura(v_id_fact1, NULL, 2, 1);
END;
/
