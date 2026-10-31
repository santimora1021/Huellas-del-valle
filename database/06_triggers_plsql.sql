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
