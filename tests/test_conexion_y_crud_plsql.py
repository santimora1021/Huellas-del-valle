"""
Pruebas de verificación de arquitectura PL/SQL y ausencia de SQL directo en Python.
Garantiza el cumplimiento de la restricción crítica de la rúbrica del Segundo Avance:
- Cero consultas SQL directas (SELECT / INSERT / UPDATE / DELETE) en la capa Python.
- Todas las operaciones utilizan cursor.callproc() y cursor.callfunc().
"""
import inspect
import unittest
from src.dao import oracle_veterinaria_dao


class TestCumplimientoRubricaPLSQL(unittest.TestCase):
    """Verifica que el código Python invoque únicamente objetos PL/SQL."""

    def test_ausencia_de_consultas_sql_directas_en_python(self) -> None:
        codigo_fuente = inspect.getsource(oracle_veterinaria_dao.HuellasDelValleOracleDAO)
        patrones_prohibidos = ["select ", "insert into ", "update ", "delete from ", ".execute("]
        for patron in patrones_prohibidos:
            self.assertNotIn(
                patron,
                codigo_fuente.lower(),
                f"Violación de rúbrica detectada: no se permite '{patron}' directo en Python.",
            )

    def test_uso_exclusivo_de_callproc_y_callfunc(self) -> None:
        codigo_fuente = inspect.getsource(oracle_veterinaria_dao.HuellasDelValleOracleDAO)
        self.assertIn("cur.callproc(", codigo_fuente)
        self.assertIn("cur.callfunc(", codigo_fuente)


if __name__ == "__main__":
    unittest.main()
