"""Tests de `engine.py`. No necesitan yt-dlp ni red.

    python3 -B -m unittest discover -s test/python
"""

import json
import os
import sys
import tempfile
import unittest
from types import SimpleNamespace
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
        with self.assertRaisesRegex(RuntimeError, "PODVIDIOUS_NO_EJS_VERSION"):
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


class FakeDownloadError(Exception):
    pass


class FakeCancelled(Exception):
    pass


class DownloadTest(unittest.TestCase):
    """`download` con un yt-dlp de mentira."""

    def setUp(self):
        folder = tempfile.TemporaryDirectory()
        self.addCleanup(folder.cleanup)
        self.folder = folder.name
        self.options = []
        self.outcomes = []  # un error o None (descarga bien) por intento
        self.cancelled = False
        test = self

        class YoutubeDL:
            def __init__(self, options):
                test.options.append(options)

            def __enter__(self):
                return self

            def __exit__(self, *args):
                return False

            def extract_info(self, url, download):
                error = test.outcomes.pop(0)
                if error:
                    raise FakeDownloadError(error)
                path = os.path.join(test.folder, "abc.m4a")
                with open(path, "w") as file:
                    file.write("audio")
                return {"id": "abc", "requested_downloads": [{"filepath": path}]}

        utils = SimpleNamespace(
            DownloadError=FakeDownloadError,
            DownloadCancelled=FakeCancelled,
            match_filter_func=lambda text: text,
        )
        fake = SimpleNamespace(YoutubeDL=YoutubeDL, utils=utils)
        patcher = mock.patch.dict(sys.modules, {"yt_dlp": fake})
        patcher.start()
        self.addCleanup(patcher.stop)

    def download(self, *outcomes, variant="original"):
        self.outcomes = list(outcomes)
        listener = SimpleNamespace(isCancelled=lambda: self.cancelled)
        return json.loads(
            engine.download(
                "u", "high", variant, self.folder, "tmp", "cache", "/qjs", listener
            )
        )

    def test_primero_visionos_sin_javascript(self):
        self.assertEqual(self.download(None)["id"], "abc")

        (first,) = self.options
        self.assertEqual(first["js_runtimes"], {})
        self.assertEqual(
            first["extractor_args"]["youtube"]["player_client"], ["visionos"]
        )

    def test_si_falla_repite_con_los_clientes_por_defecto(self):
        self.download("HTTP Error 403", None)

        self.assertEqual(self.options[1]["js_runtimes"], {"quickjs": {"path": "/qjs"}})
        self.assertNotIn("extractor_args", self.options[1])

    def test_original_o_nivelado(self):
        self.download(None)
        self.download(None, variant="leveled")

        self.assertEqual(self.options[0]["format"], "ba[format_id!*=drc]/ba")
        self.assertEqual(self.options[1]["format"], "ba[format_id*=drc]/ba")

    def test_sin_formato_de_audio(self):
        error = "ERROR: Requested format is not available"
        with self.assertRaisesRegex(RuntimeError, "PODVIDIOUS_NO_AUDIO"):
            self.download(error, error)

    def test_lo_de_miembros_no_se_reintenta(self):
        with self.assertRaisesRegex(RuntimeError, "members-only"):
            self.download("Join this channel to get access to members-only content")

        self.assertEqual(len(self.options), 1)

    def test_cancelada_antes_de_empezar(self):
        self.cancelled = True
        with self.assertRaisesRegex(RuntimeError, "PODVIDIOUS_CANCELLED"):
            self.download(None)

        self.assertEqual(self.options, [])


if __name__ == "__main__":
    unittest.main()
