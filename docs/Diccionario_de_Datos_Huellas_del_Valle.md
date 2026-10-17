# Diccionario de Datos y Catálogo PL/SQL — Clínica Veterinaria Huellas del Valle

**Universidad Fidélitas** | **Curso:** SC-504 Lenguajes de Base de Datos  
**Estudiante:** Santiago Mora Chaves | **Grupo:** 31 | **III Cuatrimestre 2026**

---

## 1. Diccionario de Datos (13 Tablas en Tercera Forma Normal - 3FN)

| Tabla | Columna | Tipo de Dato | Restricciones | Descripción Funcional |
| :--- | :--- | :--- | :--- | :--- |
| `ESPECIE` | `id_especie` | `NUMBER(10)` | PK, NOT NULL | Identificador único de la especie animal. |
| `ESPECIE` | `nombre` | `VARCHAR2(60)` | NOT NULL, UNIQUE | Nombre de la especie (Canino, Felino, Exótico). |
| `ESPECIE` | `descripcion` | `VARCHAR2(200)` | NULL | Observaciones generales de manejo clínico. |
| `RAZA` | `id_raza` | `NUMBER(10)` | PK, NOT NULL | Identificador único de la raza. |
| `RAZA` | `id_especie` | `NUMBER(10)` | FK -> ESPECIE, NOT NULL | Especie a la que pertenece la raza. |
| `RAZA` | `nombre` | `VARCHAR2(80)` | NOT NULL | Nombre oficial de la raza. |
| `PROPIETARIO` | `id_propietario` | `NUMBER(10)` | PK, NOT NULL | Identificador único del dueño de mascota. |
| `PROPIETARIO` | `cedula` | `VARCHAR2(20)` | NOT NULL, UNIQUE | Cédula física o DIMEX del propietario. |
| `PROPIETARIO` | `nombre_completo` | `VARCHAR2(120)` | NOT NULL | Nombre y apellidos del propietario. |
| `PROPIETARIO` | `telefono` | `VARCHAR2(20)` | NOT NULL | Teléfono móvil de contacto en Heredia. |
| `PROPIETARIO` | `correo` | `VARCHAR2(120)` | NOT NULL, UNIQUE | Correo electrónico para envío de facturas. |
| `PROPIETARIO` | `direccion` | `VARCHAR2(250)` | NOT NULL | Dirección física en Santo Domingo de Heredia. |
| `PROPIETARIO` | `activo` | `NUMBER(1)` | DEFAULT 1, CHECK (0,1) | Estado lógico del registro (1=Activo, 0=Inactivo). |
| `MASCOTA` | `id_mascota` | `NUMBER(10)` | PK, NOT NULL | Identificador único del paciente veterinario. |
| `MASCOTA` | `id_propietario` | `NUMBER(10)` | FK -> PROPIETARIO, NOT NULL | Propietario responsable de la mascota. |
| `MASCOTA` | `id_raza` | `NUMBER(10)` | FK -> RAZA, NOT NULL | Raza registrada de la mascota. |
| `MASCOTA` | `nombre` | `VARCHAR2(80)` | NOT NULL | Nombre del paciente. |
| `MASCOTA` | `sexo` | `CHAR(1)` | CHECK ('M','H') | Sexo biológico del paciente (M=Macho, H=Hembra). |
| `MASCOTA` | `fecha_nacimiento` | `DATE` | NOT NULL | Fecha estimada o real de nacimiento. |
| `MASCOTA` | `peso_kg` | `NUMBER(6,2)` | CHECK (peso_kg > 0) | Último peso clínico registrado en kilogramos. |
| `MASCOTA` | `activo` | `NUMBER(1)` | DEFAULT 1, CHECK (0,1) | Estado activo del expediente clínico. |
| `VETERINARIO` | `id_veterinario` | `NUMBER(10)` | PK, NOT NULL | Identificador único del médico veterinario. |
| `VETERINARIO` | `codigo_colegiado` | `VARCHAR2(25)` | NOT NULL, UNIQUE | Carné del Colegio de Médicos Veterinarios de CR. |
| `VETERINARIO` | `nombre_completo` | `VARCHAR2(120)` | NOT NULL | Nombre completo del profesional. |
| `VETERINARIO` | `especialidad` | `VARCHAR2(80)` | NOT NULL | Área clínica (Cirugía, Medicina Interna, Dermatología). |
| `VETERINARIO` | `telefono` | `VARCHAR2(20)` | NOT NULL | Teléfono de contacto directo. |
| `VETERINARIO` | `activo` | `NUMBER(1)` | DEFAULT 1, CHECK (0,1) | Disponibilidad laboral del médico. |
| `USUARIO` | `id_usuario` | `NUMBER(10)` | PK, NOT NULL | Identificador de cuenta del sistema. |
| `USUARIO` | `username` | `VARCHAR2(50)` | NOT NULL, UNIQUE | Nombre de usuario para inicio de sesión. |
| `USUARIO` | `password_hash` | `VARCHAR2(256)` | NOT NULL | Hash criptográfico SHA-256 de la contraseña. |
| `USUARIO` | `rol` | `VARCHAR2(30)` | CHECK (Admin, Vet, Recep) | Rol de seguridad (Administrador, Veterinario, Recepcionista). |
| `USUARIO` | `id_veterinario` | `NUMBER(10)` | FK -> VETERINARIO, NULL | Vínculo opcional cuando el usuario es médico. |
| `USUARIO` | `activo` | `NUMBER(1)` | DEFAULT 1, CHECK (0,1) | Estado de acceso de la cuenta. |
| `CITA` | `id_cita` | `NUMBER(10)` | PK, NOT NULL | Identificador único de la cita programada. |
| `CITA` | `id_mascota` | `NUMBER(10)` | FK -> MASCOTA, NOT NULL | Paciente que recibirá atención médica. |
| `CITA` | `id_veterinario` | `NUMBER(10)` | FK -> VETERINARIO, NOT NULL | Médico asignado a la cita. |
| `CITA` | `fecha_hora` | `TIMESTAMP` | NOT NULL | Fecha y hora exacta de la cita. |
| `CITA` | `motivo` | `VARCHAR2(250)` | NOT NULL | Razón clínica de la visita. |
| `CITA` | `estado` | `VARCHAR2(20)` | CHECK (Prog., Atend., Canc.) | Estado operativo del turno. |
| `CONSULTA` | `id_consulta` | `NUMBER(10)` | PK, NOT NULL | Identificador único del acto médico. |
| `CONSULTA` | `id_cita` | `NUMBER(10)` | FK -> CITA, UNIQUE | Cita origen que dio lugar a la consulta. |
| `CONSULTA` | `fecha_atencion` | `TIMESTAMP` | DEFAULT SYSTIMESTAMP | Momento exacto de la valoración médica. |
| `CONSULTA` | `sintomas` | `VARCHAR2(500)` | NOT NULL | Anamnesis y signos clínicos observados. |
| `CONSULTA` | `diagnostico` | `VARCHAR2(500)` | NOT NULL | Diagnóstico médico veterinario definitivo o presuntivo. |
| `CONSULTA` | `tratamiento` | `VARCHAR2(600)` | NOT NULL | Indicaciones terapéuticas y medicación prescrita. |
| `CONSULTA` | `peso_registrado_kg` | `NUMBER(6,2)` | CHECK (peso_registrado_kg > 0) | Peso medido durante la consulta. |
| `SERVICIO` | `id_servicio` | `NUMBER(10)` | PK, NOT NULL | Identificador único del servicio clínico. |
| `SERVICIO` | `codigo` | `VARCHAR2(20)` | NOT NULL, UNIQUE | Código interno del servicio (ej. SRV-CON-01). |
| `SERVICIO` | `nombre` | `VARCHAR2(120)` | NOT NULL | Descripción del procedimiento médico. |
| `SERVICIO` | `precio_unitario` | `NUMBER(12,2)` | CHECK (precio_unitario > 0) | Tarifa vigente en colones costarricenses. |
| `SERVICIO` | `activo` | `NUMBER(1)` | DEFAULT 1, CHECK (0,1) | Vigencia en el catálogo comercial. |
| `PROVEEDOR` | `id_proveedor` | `NUMBER(10)` | PK, NOT NULL | Identificador único del laboratorio o distribuidor. |
| `PROVEEDOR` | `cedula_juridica` | `VARCHAR2(20)` | NOT NULL, UNIQUE | Cédula jurídica del proveedor. |
| `PROVEEDOR` | `nombre_empresa` | `VARCHAR2(140)` | NOT NULL | Razón social del proveedor veterinario. |
| `PROVEEDOR` | `telefono` | `VARCHAR2(20)` | NOT NULL | Teléfono comercial del proveedor. |
| `PROVEEDOR` | `correo` | `VARCHAR2(120)` | NOT NULL | Correo de pedidos e inventario. |
| `PRODUCTO` | `id_producto` | `NUMBER(10)` | PK, NOT NULL | Identificador único del medicamento o insumo. |
| `PRODUCTO` | `id_proveedor` | `NUMBER(10)` | FK -> PROVEEDOR, NOT NULL | Proveedor principal del artículo. |
| `PRODUCTO` | `codigo_sku` | `VARCHAR2(30)` | NOT NULL, UNIQUE | Código SKU de control de inventario. |
| `PRODUCTO` | `nombre` | `VARCHAR2(120)` | NOT NULL | Nombre comercial del fármaco o alimento. |
| `PRODUCTO` | `precio_unitario` | `NUMBER(12,2)` | CHECK (precio_unitario > 0) | Precio de venta al público en colones. |
| `PRODUCTO` | `stock_actual` | `NUMBER(10)` | CHECK (stock_actual >= 0) | Unidades físicas disponibles en clínica. |
| `PRODUCTO` | `stock_minimo` | `NUMBER(10)` | CHECK (stock_minimo >= 0) | Punto de reorden para alerta de agotamiento. |
| `PRODUCTO` | `activo` | `NUMBER(1)` | DEFAULT 1, CHECK (0,1) | Disponibilidad del producto para venta. |
| `FACTURA` | `id_factura` | `NUMBER(10)` | PK, NOT NULL | Identificador único del comprobante de venta. |
| `FACTURA` | `id_propietario` | `NUMBER(10)` | FK -> PROPIETARIO, NOT NULL | Cliente al que se emite la factura. |
| `FACTURA` | `id_consulta` | `NUMBER(10)` | FK -> CONSULTA, NULL, UNIQUE | Consulta médica asociada (opcional en compra directa). |
| `FACTURA` | `fecha_emision` | `TIMESTAMP` | DEFAULT SYSTIMESTAMP | Fecha y hora de facturación. |
| `FACTURA` | `subtotal` | `NUMBER(12,2)` | DEFAULT 0, NOT NULL | Monto acumulado antes de impuestos. |
| `FACTURA` | `impuesto_iva` | `NUMBER(12,2)` | DEFAULT 0, NOT NULL | Impuesto al Valor Agregado (13 %). |
| `FACTURA` | `total` | `NUMBER(12,2)` | DEFAULT 0, NOT NULL | Monto total en colones a cancelar. |
| `FACTURA` | `metodo_pago` | `VARCHAR2(30)` | CHECK (Efectivo, Tarjeta, SINPE) | Medio de pago utilizado por el cliente. |
| `FACTURA` | `estado` | `VARCHAR2(20)` | DEFAULT 'Pagada' | Estado financiero (Pagada, Anulada). |
| `DETALLE_FACTURA` | `id_detalle` | `NUMBER(10)` | PK, NOT NULL | Identificador único de la línea de factura. |
| `DETALLE_FACTURA` | `id_factura` | `NUMBER(10)` | FK -> FACTURA, NOT NULL | Factura a la que pertenece la línea. |
| `DETALLE_FACTURA` | `id_servicio` | `NUMBER(10)` | FK -> SERVICIO, NULL | Servicio facturado (excluyente con id_producto). |
| `DETALLE_FACTURA` | `id_producto` | `NUMBER(10)` | FK -> PRODUCTO, NULL | Producto facturado (excluyente con id_servicio). |
| `DETALLE_FACTURA` | `cantidad` | `NUMBER(10)` | CHECK (cantidad > 0) | Cantidad de unidades o sesiones cobradas. |
| `DETALLE_FACTURA` | `precio_unitario` | `NUMBER(12,2)` | CHECK (precio_unitario > 0) | Precio histórico congelado al facturar. |
| `DETALLE_FACTURA` | `subtotal_linea` | `NUMBER(12,2)` | NOT NULL | Resultado de cantidad * precio_unitario. |

---

## 2. Catálogo de los 25 Procedimientos Almacenados (CRUD y Reglas de Negocio)

| N.º | Procedimiento Almacenado | Tabla Objetivo | Propósito Funcional |
| :---: | :--- | :--- | :--- |
| 1 | `sp_registrar_cita` | `CITA` | Valida disponibilidad con fn_veterinario_disponible e inserta nueva cita médica (RF-06, RF-07). |
| 2 | `sp_registrar_consulta` | `CONSULTA / CITA` | Registra el diagnóstico y tratamiento, actualiza peso de mascota y marca la cita como Atendida (RF-08). |
| 3 | `sp_generar_factura` | `FACTURA` | Crea el encabezado de factura para un propietario y devuelve el id_factura generado (RF-14). |
| 4 | `sp_agregar_linea_factura` | `DETALLE_FACTURA` | Inserta línea de servicio o producto, recalcula IVA 13 % y activa trg_descontar_stock (RF-14, RF-15). |
| 5 | `sp_insertar_propietario` | `PROPIETARIO` | Crea un nuevo propietario validando unicidad de cédula y correo electrónico (RF-02). |
| 6 | `sp_actualizar_propietario` | `PROPIETARIO` | Actualiza teléfono, correo y dirección de un propietario existente en Santo Domingo (RF-02). |
| 7 | `sp_inactivar_propietario` | `PROPIETARIO` | Ejecuta baja lógica (activo = 0) sin perder trazabilidad histórica de facturas (RF-02). |
| 8 | `sp_insertar_mascota` | `MASCOTA` | Registra un nuevo paciente vinculado a su propietario y raza (RF-03). |
| 9 | `sp_actualizar_mascota` | `MASCOTA` | Actualiza peso clínico, nombre o datos maestros de una mascota (RF-03). |
| 10 | `sp_inactivar_mascota` | `MASCOTA` | Realiza baja lógica del expediente de una mascota (activo = 0) (RF-03). |
| 11 | `sp_insertar_especie` | `ESPECIE` | Registra una nueva especie en el catálogo clínico (RF-04). |
| 12 | `sp_actualizar_especie` | `ESPECIE` | Modifica nombre o descripción de manejo de una especie (RF-04). |
| 13 | `sp_insertar_raza` | `RAZA` | Registra una nueva raza asociada a una especie existente (RF-04). |
| 14 | `sp_actualizar_raza` | `RAZA` | Actualiza la denominación o especie de una raza (RF-04). |
| 15 | `sp_insertar_veterinario` | `VETERINARIO` | Incorpora un médico veterinario con su código colegiado (RF-05). |
| 16 | `sp_actualizar_veterinario` | `VETERINARIO` | Actualiza especialidad, teléfono o estado activo de un médico (RF-05). |
| 17 | `sp_cancelar_cita` | `CITA` | Cambia el estado de una cita a Cancelada liberando el bloque horario del médico (RF-07). |
| 18 | `sp_reprogramar_cita` | `CITA` | Modifica fecha y hora de una cita verificando previamente ausencia de choques (RF-06, RF-07). |
| 19 | `sp_insertar_servicio` | `SERVICIO` | Registra un nuevo procedimiento médico en el tarifario de la clínica (RF-10). |
| 20 | `sp_actualizar_servicio` | `SERVICIO` | Actualiza el precio unitario o estado de vigencia de un servicio clínico (RF-10). |
| 21 | `sp_insertar_proveedor` | `PROVEEDOR` | Da de alta un distribuidor farmacéutico o de alimentos veterinarios (RF-11). |
| 22 | `sp_actualizar_proveedor` | `PROVEEDOR` | Modifica datos de contacto de un proveedor registrado (RF-11). |
| 23 | `sp_insertar_producto` | `PRODUCTO` | Crea un medicamento o insumo con su stock inicial y punto de reorden (RF-12). |
| 24 | `sp_registrar_ingreso_stock` | `PRODUCTO` | Incrementa las existencias de un producto al recibir pedido de proveedor (RF-12). |
| 25 | `sp_crear_usuario_sistema` | `USUARIO` | Crea una cuenta de usuario almacenando el hash SHA-256 y su rol RBAC (RF-01, RNF-02). |

---

## 3. Catálogo de las 10 Vistas Almacenadas

| N.º | Nombre de la Vista | Tablas Involucradas | Propósito en el Sistema |
| :---: | :--- | :--- | :--- |
| 1 | `vw_historial_clinico` | `MASCOTA, CITA, VETERINARIO, CONSULTA` | Integra el expediente médico cronológico completo por mascota (RF-09). |
| 2 | `vw_agenda_citas_diaria` | `CITA, MASCOTA, PROPIETARIO, VETERINARIO` | Muestra las citas programadas con datos del dueño y médico asignado (RF-06). |
| 3 | `vw_inventario_bajo_stock` | `PRODUCTO, PROVEEDOR` | Lista los medicamentos cuyo stock_actual es menor o igual a stock_minimo (RF-13). |
| 4 | `vw_facturacion_detallada` | `FACTURA, PROPIETARIO, DETALLE_FACTURA` | Consolida encabezados de factura con cliente, subtotal, IVA y total (RF-14). |
| 5 | `vw_directorio_mascotas_duenos` | `MASCOTA, PROPIETARIO, RAZA, ESPECIE` | Directorio clínico de pacientes activos con su especie, raza y contacto del propietario. |
| 6 | `vw_productividad_veterinarios` | `VETERINARIO, CITA, CONSULTA` | Resume el total de citas atendidas y consultas realizadas por cada profesional. |
| 7 | `vw_ventas_por_servicio` | `SERVICIO, DETALLE_FACTURA, FACTURA` | Cuantifica la demanda e ingresos generados por cada procedimiento médico. |
| 8 | `vw_ventas_por_producto` | `PRODUCTO, DETALLE_FACTURA, FACTURA` | Reporta las unidades vendidas y facturación acumulada por artículo de inventario. |
| 9 | `vw_propietarios_frecuentes` | `PROPIETARIO, MASCOTA, FACTURA` | Identifica a los clientes con mayor número de mascotas y visitas clínicas. |
| 10 | `vw_auditoria_usuarios_roles` | `USUARIO, VETERINARIO` | Presenta las cuentas activas del sistema, su rol asignado y vínculo médico. |

---

## 4. Catálogo de las 15 Funciones Almacenadas

| N.º | Nombre de la Función | Tipo Retorno | Lógica de Cálculo |
| :---: | :--- | :--- | :--- |
| 1 | `fn_veterinario_disponible` | `NUMBER (1/0)` | Retorna 1 si el veterinario no tiene otra cita programada en esa fecha y hora (RF-06). |
| 2 | `fn_calcular_edad_mascota` | `NUMBER` | Calcula la edad exacta en años cumplidos a partir de fecha_nacimiento (RF-09). |
| 3 | `fn_calcular_iva_factura` | `NUMBER(12,2)` | Calcula el 13 % de Impuesto al Valor Agregado sobre el subtotal de una factura (RF-15). |
| 4 | `fn_calcular_total_factura` | `NUMBER(12,2)` | Devuelve la suma de subtotal + IVA para una factura específica (RF-15). |
| 5 | `fn_verificar_stock_disponible` | `NUMBER (1/0)` | Retorna 1 si stock_actual >= cantidad solicitada para un producto (RF-12). |
| 6 | `fn_total_mascotas_propietario` | `NUMBER` | Cuenta cuántas mascotas activas tiene registradas un propietario (RF-02). |
| 7 | `fn_total_citas_pendientes_vet` | `NUMBER` | Retorna la cantidad de citas en estado Programada para un veterinario. |
| 8 | `fn_obtener_precio_servicio` | `NUMBER(12,2)` | Obtiene la tarifa vigente de un servicio clínico por su identificador (RF-10). |
| 9 | `fn_obtener_precio_producto` | `NUMBER(12,2)` | Obtiene el precio unitario vigente de un medicamento o producto (RF-12). |
| 10 | `fn_gasto_historico_propietario` | `NUMBER(12,2)` | Suma el total histórico facturado y pagado por un cliente en la clínica. |
| 11 | `fn_contar_productos_criticos` | `NUMBER` | Retorna el número total de productos en estado de reorden inmediato (RF-13). |
| 12 | `fn_validar_credenciales` | `VARCHAR2` | Verifica usuario y hash de contraseña, devolviendo el rol o 'DENEGADO' (RF-01). |
| 13 | `fn_ultima_visita_mascota` | `DATE` | Devuelve la fecha de la última consulta médica registrada para una mascota (RF-09). |
| 14 | `fn_ingresos_del_mes` | `NUMBER(12,2)` | Calcula la facturación bruta acumulada en el mes y año indicados. |
| 15 | `fn_promedio_peso_raza` | `NUMBER(6,2)` | Calcula el peso promedio en kilogramos de los pacientes de una raza específica. |

---

## 5. Catálogo de los 10 Paquetes PL/SQL

| N.º | Nombre del Paquete | Responsabilidad Modular |
| :---: | :--- | :--- |
| 1 | `pkg_inventario` | Gestión de productos, ingreso de mercadería y cursores de stock mínimo (RF-11, RF-12, RF-13). |
| 2 | `pkg_seguridad_usuarios` | Autenticación de sesiones, creación de cuentas y validación de roles RBAC (RF-01). |
| 3 | `pkg_propietarios` | Operaciones CRUD encapsuladas y consultas de propietarios de mascotas (RF-02). |
| 4 | `pkg_catalogo_especies` | Mantenimiento de los catálogos maestros de especies y razas (RF-04). |
| 5 | `pkg_mascotas` | Gestión de expedientes de pacientes, cálculo de edad y actualización de peso (RF-03, RF-09). |
| 6 | `pkg_veterinarios` | Administración del personal médico veterinario y sus especialidades (RF-05). |
| 7 | `pkg_agenda_citas` | Programación, reprogramación, cancelación y validación de citas sin traslapes (RF-06, RF-07). |
| 8 | `pkg_clinica_consultas` | Registro de atención médica, signos clínicos, diagnóstico y recetas (RF-08, RF-09). |
| 9 | `pkg_servicios_clinicos` | Administración del catálogo tarifario de servicios veterinarios (RF-10). |
| 10 | `pkg_facturacion` | Emisión de facturas, inserción de detalles, cálculo de IVA 13 % y reportes de caja (RF-14, RF-15). |

---

## 6. Catálogo de los 5 Disparadores (Triggers)

| N.º | Nombre del Trigger | Evento de Disparo | Acción Automática |
| :---: | :--- | :--- | :--- |
| 1 | `trg_descontar_stock` | `BEFORE INSERT ON DETALLE_FACTURA` | Verifica existencias y descuenta automáticamente stock_actual al facturar un producto (RF-12). |
| 2 | `trg_validar_traslape_cita` | `BEFORE INSERT OR UPDATE ON CITA` | Impide agendar dos citas activas al mismo veterinario en el mismo bloque horario (RF-06). |
| 3 | `trg_actualizar_totales_factura` | `AFTER INSERT OR DELETE ON DETALLE_FACTURA` | Actualiza automáticamente subtotal, impuesto_iva (13 %) y total en FACTURA (RF-15). |
| 4 | `trg_sincronizar_peso_mascota` | `AFTER INSERT ON CONSULTA` | Actualiza automáticamente el peso_kg en la ficha MASCOTA con el peso medido en la consulta. |
| 5 | `trg_prevenir_borrado_fisico_prop` | `BEFORE DELETE ON PROPIETARIO` | Bloquea el DELETE físico y exige utilizar baja lógica (activo = 0) para proteger facturas históricas. |

---

## 7. Catálogo de los 15 Cursores (Explícitos y SYS_REFCURSOR)

| N.º | Nombre del Cursor | Modalidad / Paquete | Propósito de Iteración |
| :---: | :--- | :--- | :--- |
| 1 | `cur_productos_bajo_stock` | `Cursor explícito en pkg_inventario` | Recorre los productos con stock_actual <= stock_minimo para alertas de compra (RF-13). |
| 2 | `cur_listar_propietarios` | `SYS_REFCURSOR hacia Python` | Devuelve el listado de propietarios activos para la grilla de recepción (RF-02). |
| 3 | `cur_mascotas_por_propietario` | `SYS_REFCURSOR hacia Python` | Retorna todas las mascotas asociadas a un id_propietario específico (RF-03). |
| 4 | `cur_historial_mascota` | `SYS_REFCURSOR hacia Python` | Entrega las consultas históricas ordenadas por fecha para una mascota (RF-09). |
| 5 | `cur_citas_del_dia` | `SYS_REFCURSOR hacia Python` | Lista la agenda de citas programadas para una fecha específica (RF-06). |
| 6 | `cur_citas_por_veterinario` | `SYS_REFCURSOR hacia Python` | Filtra las citas pendientes asignadas a un médico veterinario (RF-06). |
| 7 | `cur_catalogo_servicios` | `SYS_REFCURSOR hacia Python` | Retorna los servicios clínicos activos con su tarifa vigente (RF-10). |
| 8 | `cur_catalogo_productos` | `SYS_REFCURSOR hacia Python` | Retorna el inventario de medicamentos con su stock y proveedor (RF-12). |
| 9 | `cur_detalles_de_factura` | `SYS_REFCURSOR hacia Python` | Recupera todas las líneas de servicio o producto de una factura (RF-14). |
| 10 | `cur_facturas_por_propietario` | `SYS_REFCURSOR hacia Python` | Lista los comprobantes emitidos a un cliente específico (RF-14). |
| 11 | `cur_razas_por_especie` | `SYS_REFCURSOR hacia Python` | Puebla dinámicamente los combos de raza según la especie seleccionada (RF-04). |
| 12 | `cur_veterinarios_activos` | `SYS_REFCURSOR hacia Python` | Lista los médicos activos para asignación de turnos en recepción (RF-05). |
| 13 | `cur_proveedores_activos` | `SYS_REFCURSOR hacia Python` | Lista los laboratorios y distribuidores registrados (RF-11). |
| 14 | `cur_resumen_mensual_ventas` | `Cursor explícito de cierre` | Itera sobre las facturas del mes para conciliar pagos en Efectivo, Tarjeta y SINPE. |
| 15 | `cur_recordatorio_vacunacion` | `Cursor explícito preventivo` | Identifica pacientes cuya última consulta supera los 180 días para seguimiento clínico. |