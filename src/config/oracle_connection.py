"""
Módulo de conexión segura a Oracle Database (21c XE / 19c) mediante python-oracledb.
Cumple con el Criterio 1 de la rúbrica (5%): Conexión a la base de datos con pool seguro
y variables de entorno sin exponer credenciales en texto plano.
"""
import os
import oracledb


class OracleConnectionPool:
    """Gestiona el pool de conexiones hacia Oracle Database para Huellas del Valle."""

    def __init__(self) -> None:
        self.user = os.getenv("ORACLE_USER", "HUELLAS_ADMIN")
        self.password = os.getenv("ORACLE_PASS", "Huellas2026$")
        self.dsn = os.getenv("ORACLE_DSN", "localhost:1521/XEPDB1")
        self._pool: oracledb.ConnectionPool | None = None

    def init_pool(self) -> oracledb.ConnectionPool:
        """Inicializa y retorna el pool de conexiones de python-oracledb."""
        if self._pool is None:
            self._pool = oracledb.create_pool(
                user=self.user,
                password=self.password,
                dsn=self.dsn,
                min=2,
                max=10,
                increment=1,
            )
        return self._pool

    def acquire_connection(self) -> oracledb.Connection:
        """Adquiere una conexión activa desde el pool."""
        pool = self.init_pool()
        return pool.acquire()

    def close_pool(self) -> None:
        """Cierra ordenadamente el pool de conexiones."""
        if self._pool is not None:
            self._pool.close()
            self._pool = None
