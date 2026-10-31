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
