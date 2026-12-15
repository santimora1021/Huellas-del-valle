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
-- SECCIÓN 5: LOS 10 PAQUETES CON LOS 15 CURSORES EXPLÍCITOS (CUR_01 A CUR_15)
-- Nota: Cada paquete declara cursores explícitos (CURSOR ... IS) procesados con
-- OPEN / FETCH / CLOSE en PL/SQL, además de procedimientos SYS_REFCURSOR para Python.
-- -----------------------------------------------------------------------------

-- PKG #1: pkg_inventario (Incluye CUR #1 y CUR #2 explícitos + SYS_REFCURSOR Python)
CREATE OR REPLACE PACKAGE pkg_inventario AS
    CURSOR cur_productos_bajo_stock IS
        SELECT id_producto, codigo_sku, nombre, stock_actual, stock_minimo
        FROM PRODUCTO
        WHERE stock_actual <= stock_minimo AND activo = 1; -- CUR #1 (Explícito)
    CURSOR cur_productos_por_proveedor(p_id_prov IN NUMBER) IS
        SELECT codigo_sku, nombre, precio_venta, stock_actual
        FROM PRODUCTO
        WHERE id_proveedor = p_id_prov AND activo = 1; -- CUR #2 (Explícito)
    PROCEDURE prc_procesar_alerta_stock(p_total_alertas OUT NUMBER);
    PROCEDURE prc_resumen_productos_proveedor(p_id_prov IN NUMBER, p_cantidad OUT NUMBER);
    PROCEDURE prc_listar_catalogo_productos(p_cursor OUT SYS_REFCURSOR);
END pkg_inventario;
/
CREATE OR REPLACE PACKAGE BODY pkg_inventario AS
    PROCEDURE prc_procesar_alerta_stock(p_total_alertas OUT NUMBER) IS
        v_reg cur_productos_bajo_stock%ROWTYPE;
    BEGIN
        p_total_alertas := 0;
        OPEN cur_productos_bajo_stock;
        LOOP
            FETCH cur_productos_bajo_stock INTO v_reg;
            EXIT WHEN cur_productos_bajo_stock%NOTFOUND;
            p_total_alertas := p_total_alertas + 1;
        END LOOP;
        CLOSE cur_productos_bajo_stock;
    END;

    PROCEDURE prc_resumen_productos_proveedor(p_id_prov IN NUMBER, p_cantidad OUT NUMBER) IS
        v_reg cur_productos_por_proveedor%ROWTYPE;
    BEGIN
        p_cantidad := 0;
        OPEN cur_productos_por_proveedor(p_id_prov);
        LOOP
            FETCH cur_productos_por_proveedor INTO v_reg;
            EXIT WHEN cur_productos_por_proveedor%NOTFOUND;
            p_cantidad := p_cantidad + 1;
        END LOOP;
        CLOSE cur_productos_por_proveedor;
    END;

    PROCEDURE prc_listar_catalogo_productos(p_cursor OUT SYS_REFCURSOR) IS
    BEGIN
        OPEN p_cursor FOR SELECT * FROM PRODUCTO WHERE activo = 1 ORDER BY nombre;
    END;
END pkg_inventario;
/

-- PKG #2: pkg_seguridad_usuarios (Incluye CUR #3 y CUR #4 explícitos)
CREATE OR REPLACE PACKAGE pkg_seguridad_usuarios AS
    CURSOR cur_usuarios_inactivos IS
        SELECT id_usuario, username, rol FROM USUARIO WHERE activo = 0; -- CUR #3 (Explícito)
    CURSOR cur_usuarios_por_rol(p_rol IN VARCHAR2) IS
        SELECT id_usuario, username FROM USUARIO WHERE rol = p_rol AND activo = 1; -- CUR #4 (Explícito)
    FUNCTION fn_login(p_user IN VARCHAR2, p_hash IN VARCHAR2) RETURN VARCHAR2;
    PROCEDURE prc_auditar_usuarios_inactivos(p_total OUT NUMBER);
    PROCEDURE prc_contar_usuarios_rol(p_rol IN VARCHAR2, p_total OUT NUMBER);
END pkg_seguridad_usuarios;
/
CREATE OR REPLACE PACKAGE BODY pkg_seguridad_usuarios AS
    FUNCTION fn_login(p_user IN VARCHAR2, p_hash IN VARCHAR2) RETURN VARCHAR2 IS
    BEGIN
        RETURN fn_validar_credenciales(p_user, p_hash);
    END;

    PROCEDURE prc_auditar_usuarios_inactivos(p_total OUT NUMBER) IS
        v_reg cur_usuarios_inactivos%ROWTYPE;
    BEGIN
        p_total := 0;
        OPEN cur_usuarios_inactivos;
        LOOP
            FETCH cur_usuarios_inactivos INTO v_reg;
            EXIT WHEN cur_usuarios_inactivos%NOTFOUND;
            p_total := p_total + 1;
        END LOOP;
        CLOSE cur_usuarios_inactivos;
    END;

    PROCEDURE prc_contar_usuarios_rol(p_rol IN VARCHAR2, p_total OUT NUMBER) IS
        v_reg cur_usuarios_por_rol%ROWTYPE;
    BEGIN
        p_total := 0;
        OPEN cur_usuarios_por_rol(p_rol);
        LOOP
            FETCH cur_usuarios_por_rol INTO v_reg;
            EXIT WHEN cur_usuarios_por_rol%NOTFOUND;
            p_total := p_total + 1;
        END LOOP;
        CLOSE cur_usuarios_por_rol;
    END;
END pkg_seguridad_usuarios;
/

-- PKG #3: pkg_propietarios (Incluye CUR #5 explícito + SYS_REFCURSOR Python)
CREATE OR REPLACE PACKAGE pkg_propietarios AS
    CURSOR cur_propietarios_activos IS
        SELECT id_propietario, cedula, nombre_completo, correo
        FROM PROPIETARIO
        WHERE activo = 1
        ORDER BY nombre_completo; -- CUR #5 (Explícito)
    PROCEDURE prc_contar_propietarios_activos(p_total OUT NUMBER);
    PROCEDURE prc_obtener_propietarios(p_cursor OUT SYS_REFCURSOR);
END pkg_propietarios;
/
CREATE OR REPLACE PACKAGE BODY pkg_propietarios AS
    PROCEDURE prc_contar_propietarios_activos(p_total OUT NUMBER) IS
        v_reg cur_propietarios_activos%ROWTYPE;
    BEGIN
        p_total := 0;
        OPEN cur_propietarios_activos;
        LOOP
            FETCH cur_propietarios_activos INTO v_reg;
            EXIT WHEN cur_propietarios_activos%NOTFOUND;
            p_total := p_total + 1;
        END LOOP;
        CLOSE cur_propietarios_activos;
    END;

    PROCEDURE prc_obtener_propietarios(p_cursor OUT SYS_REFCURSOR) IS
    BEGIN
        OPEN p_cursor FOR SELECT * FROM PROPIETARIO WHERE activo = 1 ORDER BY nombre_completo;
    END;
END pkg_propietarios;
/

-- PKG #4: pkg_catalogo_especies (Incluye CUR #6 y CUR #7 explícitos + SYS_REFCURSOR Python)
CREATE OR REPLACE PACKAGE pkg_catalogo_especies AS
    CURSOR cur_especies_registradas IS
        SELECT id_especie, nombre FROM ESPECIE ORDER BY nombre; -- CUR #6 (Explícito)
    CURSOR cur_razas_especie_exp(p_id_especie IN NUMBER) IS
        SELECT id_raza, nombre FROM RAZA WHERE id_especie = p_id_especie ORDER BY nombre; -- CUR #7 (Explícito)
    PROCEDURE prc_contar_especies(p_total OUT NUMBER);
    PROCEDURE prc_contar_razas_especie(p_id_especie IN NUMBER, p_total OUT NUMBER);
    PROCEDURE prc_razas_por_especie(p_id_especie IN NUMBER, p_cursor OUT SYS_REFCURSOR);
END pkg_catalogo_especies;
/
CREATE OR REPLACE PACKAGE BODY pkg_catalogo_especies AS
    PROCEDURE prc_contar_especies(p_total OUT NUMBER) IS
        v_reg cur_especies_registradas%ROWTYPE;
    BEGIN
        p_total := 0;
        OPEN cur_especies_registradas;
        LOOP
            FETCH cur_especies_registradas INTO v_reg;
            EXIT WHEN cur_especies_registradas%NOTFOUND;
            p_total := p_total + 1;
        END LOOP;
        CLOSE cur_especies_registradas;
    END;

    PROCEDURE prc_contar_razas_especie(p_id_especie IN NUMBER, p_total OUT NUMBER) IS
        v_reg cur_razas_especie_exp%ROWTYPE;
    BEGIN
        p_total := 0;
        OPEN cur_razas_especie_exp(p_id_especie);
        LOOP
            FETCH cur_razas_especie_exp INTO v_reg;
            EXIT WHEN cur_razas_especie_exp%NOTFOUND;
            p_total := p_total + 1;
        END LOOP;
        CLOSE cur_razas_especie_exp;
    END;

    PROCEDURE prc_razas_por_especie(p_id_especie IN NUMBER, p_cursor OUT SYS_REFCURSOR) IS
    BEGIN
        OPEN p_cursor FOR SELECT id_raza, nombre FROM RAZA WHERE id_especie = p_id_especie ORDER BY nombre;
    END;
END pkg_catalogo_especies;
/

-- PKG #5: pkg_mascotas (Incluye CUR #8 y CUR #9 explícitos + SYS_REFCURSOR Python)
CREATE OR REPLACE PACKAGE pkg_mascotas AS
    CURSOR cur_recordatorio_vacunacion IS
        SELECT id_mascota, nombre, id_propietario FROM MASCOTA WHERE activo = 1; -- CUR #8 (Explícito)
    CURSOR cur_mascotas_senior IS
        SELECT id_mascota, nombre, fecha_nacimiento
        FROM MASCOTA
        WHERE activo = 1 AND MONTHS_BETWEEN(SYSDATE, fecha_nacimiento) >= 84; -- CUR #9 (Explícito)
    PROCEDURE prc_procesar_recordatorios(p_total OUT NUMBER);
    PROCEDURE prc_revisar_mascotas_senior(p_total OUT NUMBER);
    PROCEDURE prc_mascotas_por_propietario(p_id_prop IN NUMBER, p_cursor OUT SYS_REFCURSOR);
END pkg_mascotas;
/
CREATE OR REPLACE PACKAGE BODY pkg_mascotas AS
    PROCEDURE prc_procesar_recordatorios(p_total OUT NUMBER) IS
        v_reg cur_recordatorio_vacunacion%ROWTYPE;
    BEGIN
        p_total := 0;
        OPEN cur_recordatorio_vacunacion;
        LOOP
            FETCH cur_recordatorio_vacunacion INTO v_reg;
            EXIT WHEN cur_recordatorio_vacunacion%NOTFOUND;
            p_total := p_total + 1;
        END LOOP;
        CLOSE cur_recordatorio_vacunacion;
    END;

    PROCEDURE prc_revisar_mascotas_senior(p_total OUT NUMBER) IS
        v_reg cur_mascotas_senior%ROWTYPE;
    BEGIN
        p_total := 0;
        OPEN cur_mascotas_senior;
        LOOP
            FETCH cur_mascotas_senior INTO v_reg;
            EXIT WHEN cur_mascotas_senior%NOTFOUND;
            p_total := p_total + 1;
        END LOOP;
        CLOSE cur_mascotas_senior;
    END;

    PROCEDURE prc_mascotas_por_propietario(p_id_prop IN NUMBER, p_cursor OUT SYS_REFCURSOR) IS
    BEGIN
        OPEN p_cursor FOR SELECT * FROM MASCOTA WHERE id_propietario = p_id_prop AND activo = 1;
    END;
END pkg_mascotas;
/

-- PKG #6: pkg_veterinarios (Incluye CUR #10 explícito + SYS_REFCURSOR Python)
CREATE OR REPLACE PACKAGE pkg_veterinarios AS
    CURSOR cur_veterinarios_especialidad IS
        SELECT id_veterinario, nombre_completo, especialidad
        FROM VETERINARIO
        WHERE activo = 1
        ORDER BY nombre_completo; -- CUR #10 (Explícito)
    PROCEDURE prc_contar_veterinarios_activos(p_total OUT NUMBER);
    PROCEDURE prc_veterinarios_activos(p_cursor OUT SYS_REFCURSOR);
    PROCEDURE prc_proveedores_activos(p_cursor OUT SYS_REFCURSOR);
END pkg_veterinarios;
/
CREATE OR REPLACE PACKAGE BODY pkg_veterinarios AS
    PROCEDURE prc_contar_veterinarios_activos(p_total OUT NUMBER) IS
        v_reg cur_veterinarios_especialidad%ROWTYPE;
    BEGIN
        p_total := 0;
        OPEN cur_veterinarios_especialidad;
        LOOP
            FETCH cur_veterinarios_especialidad INTO v_reg;
            EXIT WHEN cur_veterinarios_especialidad%NOTFOUND;
            p_total := p_total + 1;
        END LOOP;
        CLOSE cur_veterinarios_especialidad;
    END;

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

-- PKG #7: pkg_agenda_citas (Incluye CUR #11 explícito + SYS_REFCURSOR Python)
CREATE OR REPLACE PACKAGE pkg_agenda_citas AS
    CURSOR cur_citas_pendientes_hoy IS
        SELECT id_cita, id_mascota, id_veterinario, fecha_hora
        FROM CITA
        WHERE TRUNC(fecha_hora) = TRUNC(SYSDATE) AND estado = 'Programada'; -- CUR #11 (Explícito)
    PROCEDURE prc_contar_citas_pendientes_hoy(p_total OUT NUMBER);
    PROCEDURE prc_citas_del_dia(p_fecha IN DATE, p_cursor OUT SYS_REFCURSOR);
    PROCEDURE prc_citas_por_veterinario(p_id_vet IN NUMBER, p_cursor OUT SYS_REFCURSOR);
END pkg_agenda_citas;
/
CREATE OR REPLACE PACKAGE BODY pkg_agenda_citas AS
    PROCEDURE prc_contar_citas_pendientes_hoy(p_total OUT NUMBER) IS
        v_reg cur_citas_pendientes_hoy%ROWTYPE;
    BEGIN
        p_total := 0;
        OPEN cur_citas_pendientes_hoy;
        LOOP
            FETCH cur_citas_pendientes_hoy INTO v_reg;
            EXIT WHEN cur_citas_pendientes_hoy%NOTFOUND;
            p_total := p_total + 1;
        END LOOP;
        CLOSE cur_citas_pendientes_hoy;
    END;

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

-- PKG #8: pkg_clinica_consultas (Incluye CUR #12 explícito + SYS_REFCURSOR Python)
CREATE OR REPLACE PACKAGE pkg_clinica_consultas AS
    CURSOR cur_consultas_mascota_exp(p_id_mascota IN NUMBER) IS
        SELECT id_consulta, fecha_consulta, diagnostico
        FROM CONSULTA
        WHERE id_mascota = p_id_mascota
        ORDER BY fecha_consulta DESC; -- CUR #12 (Explícito)
    PROCEDURE prc_contar_consultas_mascota(p_id_mascota IN NUMBER, p_total OUT NUMBER);
    PROCEDURE prc_historial_mascota(p_id_mascota IN NUMBER, p_cursor OUT SYS_REFCURSOR);
END pkg_clinica_consultas;
/
CREATE OR REPLACE PACKAGE BODY pkg_clinica_consultas AS
    PROCEDURE prc_contar_consultas_mascota(p_id_mascota IN NUMBER, p_total OUT NUMBER) IS
        v_reg cur_consultas_mascota_exp%ROWTYPE;
    BEGIN
        p_total := 0;
        OPEN cur_consultas_mascota_exp(p_id_mascota);
        LOOP
            FETCH cur_consultas_mascota_exp INTO v_reg;
            EXIT WHEN cur_consultas_mascota_exp%NOTFOUND;
            p_total := p_total + 1;
        END LOOP;
        CLOSE cur_consultas_mascota_exp;
    END;

    PROCEDURE prc_historial_mascota(p_id_mascota IN NUMBER, p_cursor OUT SYS_REFCURSOR) IS
    BEGIN
        OPEN p_cursor FOR SELECT * FROM vw_historial_clinico WHERE id_mascota = p_id_mascota;
    END;
END pkg_clinica_consultas;
/

-- PKG #9: pkg_servicios_clinicos (Incluye CUR #13 explícito + SYS_REFCURSOR Python)
CREATE OR REPLACE PACKAGE pkg_servicios_clinicos AS
    CURSOR cur_servicios_activos IS
        SELECT id_servicio, nombre, precio_base
        FROM SERVICIO
        WHERE activo = 1
        ORDER BY nombre; -- CUR #13 (Explícito)
    PROCEDURE prc_contar_servicios_activos(p_total OUT NUMBER);
    PROCEDURE prc_catalogo_servicios(p_cursor OUT SYS_REFCURSOR);
END pkg_servicios_clinicos;
/
CREATE OR REPLACE PACKAGE BODY pkg_servicios_clinicos AS
    PROCEDURE prc_contar_servicios_activos(p_total OUT NUMBER) IS
        v_reg cur_servicios_activos%ROWTYPE;
    BEGIN
        p_total := 0;
        OPEN cur_servicios_activos;
        LOOP
            FETCH cur_servicios_activos INTO v_reg;
            EXIT WHEN cur_servicios_activos%NOTFOUND;
            p_total := p_total + 1;
        END LOOP;
        CLOSE cur_servicios_activos;
    END;

    PROCEDURE prc_catalogo_servicios(p_cursor OUT SYS_REFCURSOR) IS
    BEGIN
        OPEN p_cursor FOR SELECT * FROM SERVICIO WHERE activo = 1 ORDER BY nombre;
    END;
END pkg_servicios_clinicos;
/

-- PKG #10: pkg_facturacion (Incluye CUR #14 y CUR #15 explícitos + SYS_REFCURSOR Python)
CREATE OR REPLACE PACKAGE pkg_facturacion AS
    CURSOR cur_resumen_mensual_ventas IS
        SELECT metodo_pago, SUM(total) AS total_metodo
        FROM FACTURA
        WHERE estado = 'Pagada'
        GROUP BY metodo_pago; -- CUR #14 (Explícito)
    CURSOR cur_facturas_pendientes IS
        SELECT id_factura, id_propietario, total
        FROM FACTURA
        WHERE estado = 'Pendiente'
        ORDER BY fecha_emision; -- CUR #15 (Explícito)
    PROCEDURE prc_calcular_resumen_ventas(p_monto_total OUT NUMBER);
    PROCEDURE prc_contar_facturas_pendientes(p_total OUT NUMBER);
    PROCEDURE prc_detalles_de_factura(p_id_factura IN NUMBER, p_cursor OUT SYS_REFCURSOR);
    PROCEDURE prc_facturas_por_propietario(p_id_prop IN NUMBER, p_cursor OUT SYS_REFCURSOR);
END pkg_facturacion;
/
CREATE OR REPLACE PACKAGE BODY pkg_facturacion AS
    PROCEDURE prc_calcular_resumen_ventas(p_monto_total OUT NUMBER) IS
        v_reg cur_resumen_mensual_ventas%ROWTYPE;
    BEGIN
        p_monto_total := 0;
        OPEN cur_resumen_mensual_ventas;
        LOOP
            FETCH cur_resumen_mensual_ventas INTO v_reg;
            EXIT WHEN cur_resumen_mensual_ventas%NOTFOUND;
            p_monto_total := p_monto_total + NVL(v_reg.total_metodo, 0);
        END LOOP;
        CLOSE cur_resumen_mensual_ventas;
    END;

    PROCEDURE prc_contar_facturas_pendientes(p_total OUT NUMBER) IS
        v_reg cur_facturas_pendientes%ROWTYPE;
    BEGIN
        p_total := 0;
        OPEN cur_facturas_pendientes;
        LOOP
            FETCH cur_facturas_pendientes INTO v_reg;
            EXIT WHEN cur_facturas_pendientes%NOTFOUND;
            p_total := p_total + 1;
        END LOOP;
        CLOSE cur_facturas_pendientes;
    END;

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
