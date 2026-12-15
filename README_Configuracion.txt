CONFIGURACIÓN E INSTALACIÓN - CLÍNICA VETERINARIA HUELLAS DEL VALLE (SC-504)
1. Ejecutar el script Huellas_del_Valle_PLSQL.sql en Oracle Database 21c XE / 23ai (usuario HUELLAS_ADMIN).
2. Instalar dependencias en Python 3.11+: pip install oracledb
3. Definir las variables de entorno ORACLE_USER, ORACLE_PASS y ORACLE_DSN (ver .env.example).
   Por seguridad, oracle_connection.py no incluye ninguna contraseña por defecto en código fuente.
4. Ejecutar la aplicación gráfica: python ui/app_veterinaria_gui.py
