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
