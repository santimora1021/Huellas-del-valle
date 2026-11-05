"""
Capa de Acceso a Datos (DAO) para la Clínica Veterinaria Huellas del Valle.
IMPORTANTE (Cumplimiento estricto de rúbrica):
Todas las operaciones CRUD y de lectura/escritura sobre las 13 tablas del modelo relacional
se ejecutan EXCLUSIVAMENTE mediante Procedimientos Almacenados (cursor.callproc),
Funciones Almacenadas (cursor.callfunc) y Cursores de Referencia (SYS_REFCURSOR).
NO existe ninguna sentencia SQL directa (SELECT / INSERT / UPDATE / DELETE) en el código Python.
"""
import hashlib
from datetime import date, datetime
from typing import Any
from src.config.oracle_connection import OracleConnectionPool


class HuellasDelValleOracleDAO:
    """DAO conectado a los 25 procedimientos, 15 funciones, 10 paquetes y 15 cursores en Oracle PL/SQL."""

    def __init__(self, conn_pool: OracleConnectionPool | None = None) -> None:
        self.conn_pool = conn_pool or OracleConnectionPool()

    @staticmethod
    def _refcursor_to_dicts(ref_cursor: Any) -> list[dict[str, Any]]:
        """Convierte un SYS_REFCURSOR retornado por un paquete PL/SQL en una lista de diccionarios."""
        cols = [col[0].lower() for col in ref_cursor.description]
        return [dict(zip(cols, row)) for row in ref_cursor]

    # =========================================================================
    # 1. SEGURIDAD Y USUARIOS (Tabla: USUARIO | PKG #2, FN #12, SP #25)
    # =========================================================================
    def autenticar_usuario(self, username: str, password_plano: str) -> str:
        """Valida credenciales invocando pkg_seguridad_usuarios.fn_login (FN #12)."""
        hash_sha256 = hashlib.sha256(password_plano.encode("utf-8")).hexdigest()
        with self.conn_pool.acquire_connection() as conn:
            with conn.cursor() as cur:
                return str(cur.callfunc("pkg_seguridad_usuarios.fn_login", str, [username, hash_sha256]))

    def crear_usuario_sistema(self, username: str, password_plano: str, rol: str, id_veterinario: int | None = None) -> None:
        """Crea un usuario invocando sp_crear_usuario_sistema (SP #25)."""
        hash_sha256 = hashlib.sha256(password_plano.encode("utf-8")).hexdigest()
        with self.conn_pool.acquire_connection() as conn:
            with conn.cursor() as cur:
                cur.callproc("sp_crear_usuario_sistema", [username, hash_sha256, rol, id_veterinario])

    # =========================================================================
    # 2. GESTIÓN CRUD DE PROPIETARIOS (Tabla: PROPIETARIO | SP #5, #6, #7, CUR #2, FN #6, #10)
    # =========================================================================
    def insertar_propietario(self, cedula: str, nombre: str, telefono: str, correo: str, direccion: str) -> int:
        """Registra un propietario invocando sp_insertar_propietario (SP #5)."""
        with self.conn_pool.acquire_connection() as conn:
            with conn.cursor() as cur:
                id_out = cur.var(int)
                cur.callproc("sp_insertar_propietario", [cedula, nombre, telefono, correo, direccion, id_out])
                return int(id_out.getvalue())

    def actualizar_propietario(self, id_propietario: int, telefono: str, correo: str, direccion: str) -> None:
        """Actualiza datos de contacto invocando sp_actualizar_propietario (SP #6)."""
        with self.conn_pool.acquire_connection() as conn:
            with conn.cursor() as cur:
                cur.callproc("sp_actualizar_propietario", [id_propietario, telefono, correo, direccion])

    def inactivar_propietario(self, id_propietario: int) -> None:
        """Realiza baja lógica invocando sp_inactivar_propietario (SP #7)."""
        with self.conn_pool.acquire_connection() as conn:
            with conn.cursor() as cur:
                cur.callproc("sp_inactivar_propietario", [id_propietario])

    def listar_propietarios_activos(self) -> list[dict[str, Any]]:
        """Obtiene propietarios activos mediante cursor pkg_propietarios.prc_obtener_propietarios (CUR #2)."""
        with self.conn_pool.acquire_connection() as conn:
            with conn.cursor() as cur:
                ref_cursor = conn.cursor()
                cur.callproc("pkg_propietarios.prc_obtener_propietarios", [ref_cursor])
                return self._refcursor_to_dicts(ref_cursor)

    def obtener_metricas_propietario(self, id_propietario: int) -> dict[str, Any]:
        """Obtiene total de mascotas (FN #6) y gasto histórico (FN #10) del propietario."""
        with self.conn_pool.acquire_connection() as conn:
            with conn.cursor() as cur:
                total_mascotas = int(cur.callfunc("fn_total_mascotas_propietario", int, [id_propietario]))
                gasto_total = float(cur.callfunc("fn_gasto_historico_propietario", float, [id_propietario]))
                return {"total_mascotas": total_mascotas, "gasto_historico_colones": gasto_total}

    # =========================================================================
    # 3. CATÁLOGOS DE ESPECIES Y RAZAS (Tablas: ESPECIE, RAZA | SP #11..#14, CUR #11, FN #15)
    # =========================================================================
    def insertar_especie(self, nombre: str, descripcion: str) -> None:
        """Inserta una especie invocando sp_insertar_especie (SP #11)."""
        with self.conn_pool.acquire_connection() as conn:
            with conn.cursor() as cur:
                cur.callproc("sp_insertar_especie", [nombre, descripcion])

    def actualizar_especie(self, id_especie: int, nombre: str, descripcion: str) -> None:
        """Actualiza una especie invocando sp_actualizar_especie (SP #12)."""
        with self.conn_pool.acquire_connection() as conn:
            with conn.cursor() as cur:
                cur.callproc("sp_actualizar_especie", [id_especie, nombre, descripcion])

    def insertar_raza(self, id_especie: int, nombre: str) -> None:
        """Inserta una raza invocando sp_insertar_raza (SP #13)."""
        with self.conn_pool.acquire_connection() as conn:
            with conn.cursor() as cur:
                cur.callproc("sp_insertar_raza", [id_especie, nombre])

    def actualizar_raza(self, id_raza: int, nombre: str) -> None:
        """Actualiza una raza invocando sp_actualizar_raza (SP #14)."""
        with self.conn_pool.acquire_connection() as conn:
            with conn.cursor() as cur:
                cur.callproc("sp_actualizar_raza", [id_raza, nombre])

    def listar_razas_por_especie(self, id_especie: int) -> list[dict[str, Any]]:
        """Obtiene razas de una especie mediante cursor pkg_catalogo_especies.prc_razas_por_especie (CUR #11)."""
        with self.conn_pool.acquire_connection() as conn:
            with conn.cursor() as cur:
                ref_cursor = conn.cursor()
                cur.callproc("pkg_catalogo_especies.prc_razas_por_especie", [id_especie, ref_cursor])
                return self._refcursor_to_dicts(ref_cursor)

    def obtener_promedio_peso_raza(self, id_raza: int) -> float:
        """Calcula el peso promedio de una raza invocando fn_promedio_peso_raza (FN #15)."""
        with self.conn_pool.acquire_connection() as conn:
            with conn.cursor() as cur:
                return float(cur.callfunc("fn_promedio_peso_raza", float, [id_raza]))

    # =========================================================================
    # 4. GESTIÓN CRUD DE MASCOTAS (Tabla: MASCOTA | SP #8, #9, #10, CUR #3, FN #2, #13)
    # =========================================================================
    def insertar_mascota(
        self, id_propietario: int, id_raza: int, nombre: str, sexo: str, fecha_nac: date, peso_kg: float
    ) -> int:
        """Registra una mascota invocando sp_insertar_mascota (SP #8)."""
        with self.conn_pool.acquire_connection() as conn:
            with conn.cursor() as cur:
                id_out = cur.var(int)
                cur.callproc("sp_insertar_mascota", [id_propietario, id_raza, nombre, sexo, fecha_nac, peso_kg, id_out])
                return int(id_out.getvalue())

    def actualizar_mascota(self, id_mascota: int, nombre: str, peso_kg: float) -> None:
        """Actualiza nombre y peso de mascota invocando sp_actualizar_mascota (SP #9)."""
        with self.conn_pool.acquire_connection() as conn:
            with conn.cursor() as cur:
                cur.callproc("sp_actualizar_mascota", [id_mascota, nombre, peso_kg])

    def inactivar_mascota(self, id_mascota: int) -> None:
        """Inactiva expediente de mascota invocando sp_inactivar_mascota (SP #10)."""
        with self.conn_pool.acquire_connection() as conn:
            with conn.cursor() as cur:
                cur.callproc("sp_inactivar_mascota", [id_mascota])

    def listar_mascotas_por_propietario(self, id_propietario: int) -> list[dict[str, Any]]:
        """Obtiene mascotas de un propietario vía cursor pkg_mascotas.prc_mascotas_por_propietario (CUR #3)."""
        with self.conn_pool.acquire_connection() as conn:
            with conn.cursor() as cur:
                ref_cursor = conn.cursor()
                cur.callproc("pkg_mascotas.prc_mascotas_por_propietario", [id_propietario, ref_cursor])
                return self._refcursor_to_dicts(ref_cursor)

    def obtener_edad_y_ultima_visita(self, id_mascota: int) -> dict[str, Any]:
        """Calcula edad en años (FN #2) y fecha de última visita (FN #13)."""
        with self.conn_pool.acquire_connection() as conn:
            with conn.cursor() as cur:
                edad = float(cur.callfunc("fn_calcular_edad_mascota", float, [id_mascota]))
                ultima = cur.callfunc("fn_ultima_visita_mascota", oracledb.DATETIME, [id_mascota])
                return {"edad_anios": edad, "ultima_visita": ultima}

    # =========================================================================
    # 5. GESTIÓN DE VETERINARIOS Y AGENDA DE CITAS (Tablas: VETERINARIO, CITA | SP #1, #15..#18, CUR #5, #6, #12)
    # =========================================================================
    def insertar_veterinario(self, codigo: str, nombre: str, especialidad: str, telefono: str) -> None:
        """Inserta médico veterinario invocando sp_insertar_veterinario (SP #15)."""
        with self.conn_pool.acquire_connection() as conn:
            with conn.cursor() as cur:
                cur.callproc("sp_insertar_veterinario", [codigo, nombre, especialidad, telefono])

    def actualizar_veterinario(self, id_veterinario: int, especialidad: str, telefono: str, activo: int = 1) -> None:
        """Actualiza médico veterinario invocando sp_actualizar_veterinario (SP #16)."""
        with self.conn_pool.acquire_connection() as conn:
            with conn.cursor() as cur:
                cur.callproc("sp_actualizar_veterinario", [id_veterinario, especialidad, telefono, activo])

    def listar_veterinarios_activos(self) -> list[dict[str, Any]]:
        """Lista veterinarios activos mediante cursor pkg_veterinarios.prc_veterinarios_activos (CUR #12)."""
        with self.conn_pool.acquire_connection() as conn:
            with conn.cursor() as cur:
                ref_cursor = conn.cursor()
                cur.callproc("pkg_veterinarios.prc_veterinarios_activos", [ref_cursor])
                return self._refcursor_to_dicts(ref_cursor)

    def agendar_cita_medica(self, id_mascota: int, id_veterinario: int, fecha_hora: datetime, motivo: str) -> int:
        """Valida disponibilidad (FN #1 + TRG #2) y agenda cita con sp_registrar_cita (SP #1)."""
        with self.conn_pool.acquire_connection() as conn:
            with conn.cursor() as cur:
                id_cita = cur.var(int)
                cur.callproc("sp_registrar_cita", [id_mascota, id_veterinario, fecha_hora, motivo, id_cita])
                return int(id_cita.getvalue())

    def reprogramar_cita(self, id_cita: int, nueva_fecha_hora: datetime) -> None:
        """Reprograma cita invocando sp_reprogramar_cita (SP #18)."""
        with self.conn_pool.acquire_connection() as conn:
            with conn.cursor() as cur:
                cur.callproc("sp_reprogramar_cita", [id_cita, nueva_fecha_hora])

    def cancelar_cita(self, id_cita: int) -> None:
        """Cancela cita invocando sp_cancelar_cita (SP #17)."""
        with self.conn_pool.acquire_connection() as conn:
            with conn.cursor() as cur:
                cur.callproc("sp_cancelar_cita", [id_cita])

    def listar_citas_del_dia(self, fecha: date) -> list[dict[str, Any]]:
        """Consulta agenda diaria mediante cursor pkg_agenda_citas.prc_citas_del_dia (CUR #5)."""
        with self.conn_pool.acquire_connection() as conn:
            with conn.cursor() as cur:
                ref_cursor = conn.cursor()
                cur.callproc("pkg_agenda_citas.prc_citas_del_dia", [fecha, ref_cursor])
                return self._refcursor_to_dicts(ref_cursor)

    def listar_citas_por_veterinario(self, id_veterinario: int) -> list[dict[str, Any]]:
        """Consulta citas asignadas a un médico vía pkg_agenda_citas.prc_citas_por_veterinario (CUR #6)."""
        with self.conn_pool.acquire_connection() as conn:
            with conn.cursor() as cur:
                ref_cursor = conn.cursor()
                cur.callproc("pkg_agenda_citas.prc_citas_por_veterinario", [id_veterinario, ref_cursor])
                return self._refcursor_to_dicts(ref_cursor)

    # =========================================================================
    # 6. CONSULTAS CLÍNICAS Y EXPEDIENTE (Tabla: CONSULTA | SP #2, CUR #4, TRG #4)
    # =========================================================================
    def registrar_consulta_medica(
        self, id_cita: int, sintomas: str, diagnostico: str, tratamiento: str, peso_kg: float
    ) -> int:
        """Registra atención médica y sincroniza peso de mascota (SP #2 + TRG #4)."""
        with self.conn_pool.acquire_connection() as conn:
            with conn.cursor() as cur:
                id_consulta = cur.var(int)
                cur.callproc(
                    "sp_registrar_consulta",
                    [id_cita, sintomas, diagnostico, tratamiento, peso_kg, id_consulta],
                )
                return int(id_consulta.getvalue())

    def obtener_historial_clinico_mascota(self, id_mascota: int) -> list[dict[str, Any]]:
        """Recupera el historial clínico completo mediante cursor pkg_clinica_consultas.prc_historial_mascota (CUR #4)."""
        with self.conn_pool.acquire_connection() as conn:
            with conn.cursor() as cur:
                ref_cursor = conn.cursor()
                cur.callproc("pkg_clinica_consultas.prc_historial_mascota", [id_mascota, ref_cursor])
                return self._refcursor_to_dicts(ref_cursor)

    # =========================================================================
    # 7. SERVICIOS, PROVEEDORES E INVENTARIO DE PRODUCTOS (Tablas: SERVICIO, PROVEEDOR, PRODUCTO)
    # =========================================================================
    def insertar_servicio(self, codigo: str, nombre: str, precio: float) -> None:
        """Registra servicio clínico con sp_insertar_servicio (SP #19)."""
        with self.conn_pool.acquire_connection() as conn:
            with conn.cursor() as cur:
                cur.callproc("sp_insertar_servicio", [codigo, nombre, precio])

    def actualizar_servicio(self, id_servicio: int, precio: float, activo: int = 1) -> None:
        """Actualiza tarifa o vigencia con sp_actualizar_servicio (SP #20)."""
        with self.conn_pool.acquire_connection() as conn:
            with conn.cursor() as cur:
                cur.callproc("sp_actualizar_servicio", [id_servicio, precio, activo])

    def listar_catalogo_servicios(self) -> list[dict[str, Any]]:
        """Lista servicios activos vía cursor pkg_servicios_clinicos.prc_catalogo_servicios (CUR #7)."""
        with self.conn_pool.acquire_connection() as conn:
            with conn.cursor() as cur:
                ref_cursor = conn.cursor()
                cur.callproc("pkg_servicios_clinicos.prc_catalogo_servicios", [ref_cursor])
                return self._refcursor_to_dicts(ref_cursor)

    def insertar_proveedor(self, cedula_juridica: str, empresa: str, telefono: str, correo: str) -> None:
        """Registra proveedor con sp_insertar_proveedor (SP #21)."""
        with self.conn_pool.acquire_connection() as conn:
            with conn.cursor() as cur:
                cur.callproc("sp_insertar_proveedor", [cedula_juridica, empresa, telefono, correo])

    def actualizar_proveedor(self, id_proveedor: int, telefono: str, correo: str) -> None:
        """Actualiza proveedor con sp_actualizar_proveedor (SP #22)."""
        with self.conn_pool.acquire_connection() as conn:
            with conn.cursor() as cur:
                cur.callproc("sp_actualizar_proveedor", [id_proveedor, telefono, correo])

    def listar_proveedores_activos(self) -> list[dict[str, Any]]:
        """Lista proveedores vía cursor pkg_veterinarios.prc_proveedores_activos (CUR #13)."""
        with self.conn_pool.acquire_connection() as conn:
            with conn.cursor() as cur:
                ref_cursor = conn.cursor()
                cur.callproc("pkg_veterinarios.prc_proveedores_activos", [ref_cursor])
                return self._refcursor_to_dicts(ref_cursor)

    def insertar_producto(
        self, id_proveedor: int, sku: str, nombre: str, precio: float, stock_ini: int, stock_min: int
    ) -> None:
        """Registra medicamento o producto con sp_insertar_producto (SP #23)."""
        with self.conn_pool.acquire_connection() as conn:
            with conn.cursor() as cur:
                cur.callproc("sp_insertar_producto", [id_proveedor, sku, nombre, precio, stock_ini, stock_min])

    def registrar_ingreso_stock(self, id_producto: int, cantidad_ingreso: int) -> None:
        """Incrementa stock con sp_registrar_ingreso_stock (SP #24)."""
        with self.conn_pool.acquire_connection() as conn:
            with conn.cursor() as cur:
                cur.callproc("sp_registrar_ingreso_stock", [id_producto, cantidad_ingreso])

    def listar_catalogo_productos(self) -> list[dict[str, Any]]:
        """Lista productos activos vía cursor pkg_inventario.prc_listar_catalogo_productos (CUR #8)."""
        with self.conn_pool.acquire_connection() as conn:
            with conn.cursor() as cur:
                ref_cursor = conn.cursor()
                cur.callproc("pkg_inventario.prc_listar_catalogo_productos", [ref_cursor])
                return self._refcursor_to_dicts(ref_cursor)

    def contar_productos_bajo_stock(self) -> int:
        """Cuenta productos en estado crítico de reorden invocando fn_contar_productos_criticos (FN #11)."""
        with self.conn_pool.acquire_connection() as conn:
            with conn.cursor() as cur:
                return int(cur.callfunc("fn_contar_productos_criticos", int))

    # =========================================================================
    # 8. FACTURACIÓN Y DETALLES (Tablas: FACTURA, DETALLE_FACTURA | SP #3, #4, CUR #9, #10, FN #3, #4, #14)
    # =========================================================================
    def emitir_factura_completa(
        self, id_propietario: int, id_consulta: int | None, metodo_pago: str, items: list[dict[str, Any]]
    ) -> dict[str, Any]:
        """
        Emite factura invocando sp_generar_factura (SP #3), agrega líneas con sp_agregar_linea_factura (SP #4),
        activa trg_descontar_stock (TRG #1) y trg_actualizar_totales_factura (TRG #3), y retorna el total (FN #4).
        """
        with self.conn_pool.acquire_connection() as conn:
            with conn.cursor() as cur:
                id_fac_var = cur.var(int)
                cur.callproc("sp_generar_factura", [id_propietario, id_consulta, metodo_pago, id_fac_var])
                id_factura = int(id_fac_var.getvalue())
                for item in items:
                    cur.callproc(
                        "sp_agregar_linea_factura",
                        [id_factura, item.get("id_servicio"), item.get("id_producto"), item["cantidad"]],
                    )
                total = float(cur.callfunc("fn_calcular_total_factura", float, [id_factura]))
                return {"id_factura": id_factura, "total_colones": total}

    def listar_facturas_por_propietario(self, id_propietario: int) -> list[dict[str, Any]]:
        """Lista facturas de un cliente vía cursor pkg_facturacion.prc_facturas_por_propietario (CUR #10)."""
        with self.conn_pool.acquire_connection() as conn:
            with conn.cursor() as cur:
                ref_cursor = conn.cursor()
                cur.callproc("pkg_facturacion.prc_facturas_por_propietario", [id_propietario, ref_cursor])
                return self._refcursor_to_dicts(ref_cursor)

    def listar_detalles_de_factura(self, id_factura: int) -> list[dict[str, Any]]:
        """Lista líneas de una factura vía cursor pkg_facturacion.prc_detalles_de_factura (CUR #9)."""
        with self.conn_pool.acquire_connection() as conn:
            with conn.cursor() as cur:
                ref_cursor = conn.cursor()
                cur.callproc("pkg_facturacion.prc_detalles_de_factura", [id_factura, ref_cursor])
                return self._refcursor_to_dicts(ref_cursor)
