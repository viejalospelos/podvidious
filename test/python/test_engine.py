"""Tests de `engine.py`. No necesitan yt-dlp ni red.

    python3 -B -m unittest discover -s test/python
"""

import json
import os
import sys
import tempfile
import unittest
from unittest import mock

sys.path.insert(
    0, os.path.join(os.path.dirname(__file__), "../../android/app/src/main/python")
)

import engine  # noqa: E402


def release(version, ejs="0.9.0"):
    requirements = [f'yt-dlp-ejs=={ejs}; extra == "default"'] if ejs else []
    return {"info": {"version": version, "requires_dist": requirements}}


class UpdateTest(unittest.TestCase):
    def setUp(self):
        folder = tempfile.TemporaryDirectory()
        self.addCleanup(folder.cleanup)
        self.updates = folder.name
        engine._active = engine._bundled = "2026.01.01"

    def update(self, latest, ejs="0.9.0"):
        installed = []
        with (
            mock.patch.object(engine, "_pypi", lambda path: release(latest, ejs)),
            mock.patch.object(
                engine, "_install_wheel", lambda rel, target: installed.append(target)
            ),
        ):
            return json.loads(engine.update(self.updates)), installed

    def versions(self):
        return json.loads(engine.versions(self.updates))

    def test_instala_la_nueva_y_queda_pendiente(self):
        result, installed = self.update("2026.2.1")

        self.assertEqual(result, {"updated": True, "version": "2026.2.1"})
        self.assertEqual(len(installed), 2)  # yt-dlp y yt-dlp-ejs
        self.assertEqual(self.versions()["pending"], "2026.2.1")

    def test_no_reinstala_lo_que_ya_tiene(self):
        self.update("2026.2.1")

        for latest in ("2026.2.1", "2026.1.1", "2025.12.31"):
            result, installed = self.update(latest)
            self.assertFalse(result["updated"], latest)
            self.assertEqual(installed, [])

    def test_borra_las_versiones_descargadas_antiguas(self):
        self.update("2026.2.1")
        self.update("2026.3.1")

        self.assertEqual(sorted(os.listdir(self.updates)), ["2026.3.1", "current"])

    def test_sin_la_version_de_ejs_no_toca_nada(self):
        with self.assertRaisesRegex(RuntimeError, "PODTUBE_NO_EJS_VERSION"):
            self.update("2026.2.1", ejs=None)

        self.assertIsNone(self.versions()["pending"])

    def test_ignora_un_puntero_a_una_carpeta_que_no_existe(self):
        with open(os.path.join(self.updates, "current"), "w") as file:
            file.write("2027.1.1")

        self.assertIsNone(self.versions()["pending"])


class SetupTest(unittest.TestCase):
    def setUp(self):
        folder = tempfile.TemporaryDirectory()
        self.addCleanup(folder.cleanup)
        self.updates = folder.name
        engine._active = engine._bundled = None
        path = list(sys.path)
        self.addCleanup(lambda: sys.path.__setitem__(slice(None), path))
        self.addCleanup(self.unload)
        self.unload()

    def unload(self):
        for name in list(sys.modules):
            if name.split(".")[0] in engine.PACKAGES:
                del sys.modules[name]

    def download(self, version, broken=False):
        for package in engine.PACKAGES:
            folder = os.path.join(self.updates, version, package)
            os.makedirs(folder)
            with open(os.path.join(folder, "__init__.py"), "w") as file:
                file.write("raise ImportError('rota')" if broken else "")
        with open(os.path.join(self.updates, "current"), "w") as file:
            file.write(version)

    def setup_engine(self):
        with mock.patch("importlib.metadata.version", return_value="2026.01.01"):
            engine.setup(self.updates)

    def test_carga_la_descargada_si_es_mas_nueva(self):
        self.download("2026.2.1")
        self.setup_engine()

        self.assertEqual(engine._active, "2026.2.1")
        self.assertEqual(engine._bundled, "2026.01.01")

    def test_usa_la_del_apk_si_es_mas_nueva(self):
        self.download("2025.12.1")
        self.setup_engine()

        self.assertEqual(engine._active, "2026.01.01")

    def test_vuelve_a_la_del_apk_si_la_descargada_esta_rota(self):
        self.download("2026.2.1", broken=True)
        self.setup_engine()

        self.assertEqual(engine._active, "2026.01.01")
        self.assertNotIn(os.path.join(self.updates, "2026.2.1"), sys.path)


if __name__ == "__main__":
    unittest.main()
