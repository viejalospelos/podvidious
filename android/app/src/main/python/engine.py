"""Motor de descarga: yt-dlp embebido y su actualización sin recompilar.

yt_dlp no se importa a nivel de módulo: antes hay que decidir si se usa la versión
incluida en el APK o una más nueva descargada en `updates_dir` (ver `setup`).
"""

import hashlib
import importlib.metadata
import json
import os
import re
import shutil
import sys
import time
import urllib.request
import zipfile

SORTS = {
    "high": ["lang", "abr"],
    "medium": ["lang", "abr~128"],
    "low": ["lang", "abr~64"],
}

# YouTube ofrece a veces una copia con el volumen nivelado (`-drc`).
FORMATS = {
    "original": "ba[format_id!*=drc]/ba",
    "leveled": "ba[format_id*=drc]/ba",
}

# Errores que no cambian por pedir el vídeo como otro cliente.
FINAL_ERRORS = re.compile(
    "members-only|channel's members|private video|will begin|premieres in", re.IGNORECASE
)

PACKAGES = ("yt_dlp", "yt_dlp_ejs")
ANSI = re.compile(r"\x1b\[[0-9;]*m")

_active = None  # versión de yt-dlp cargada en este proceso
_bundled = None  # versión incluida en el APK


def _key(version):
    return tuple(int(part) for part in re.findall(r"\d+", version))


def _pending_version(updates_dir):
    """Versión descargada que se usará en el próximo arranque, si la hay."""
    try:
        with open(os.path.join(updates_dir, "current"), encoding="utf-8") as file:
            version = file.read().strip()
    except OSError:
        return None
    if not os.path.isdir(os.path.join(updates_dir, version)):
        return None
    return version


def setup(updates_dir):
    global _active, _bundled
    if _active is not None:
        return
    # Se lee antes de tocar sys.path: después se vería la versión actualizada.
    _bundled = importlib.metadata.version("yt-dlp")
    version = _pending_version(updates_dir)
    if version and _key(version) > _key(_bundled):
        path = os.path.join(updates_dir, version)
        sys.path.insert(0, path)
        try:
            import yt_dlp  # noqa: F401
            import yt_dlp_ejs  # noqa: F401

            _active = version
            return
        except Exception as error:
            # Actualización rota: se vuelve a la versión del APK.
            print(f"No se pudo cargar yt-dlp {version}: {error!r}")
            sys.path.remove(path)
            for name in list(sys.modules):
                if name.split(".")[0] in PACKAGES:
                    del sys.modules[name]
    _active = _bundled


def versions(updates_dir):
    pending = _pending_version(updates_dir)
    if pending and _key(pending) <= _key(_active):
        pending = None
    return json.dumps({"active": _active, "bundled": _bundled, "pending": pending})


class _Logger:
    def debug(self, message):
        print(message)

    def info(self, message):
        print(message)

    def warning(self, message):
        print("AVISO", message)

    def error(self, message):
        print("ERROR", message)


def download(
    url, quality, variant, out_dir, temp_dir, cache_dir, qjs_path, listener
):
    """Descarga solo el audio y devuelve el JSON con los datos del episodio."""
    import yt_dlp

    started = time.monotonic()
    first_byte = [None]
    last = [0.0]

    def check_cancelled():
        if listener.isCancelled():
            raise RuntimeError("PODVIDIOUS_CANCELLED")

    def hook(status):
        if listener.isCancelled():
            raise yt_dlp.utils.DownloadCancelled()
        if status["status"] != "downloading":
            return
        now = time.monotonic()
        if first_byte[0] is None:
            first_byte[0] = now - started
        if now - last[0] < 0.5:
            return
        last[0] = now
        total = status.get("total_bytes") or status.get("total_bytes_estimate") or 0
        listener.onProgress(
            int(status.get("downloaded_bytes") or 0),
            int(total),
            status.get("info_dict", {}).get("title"),
        )

    options = {
        "format": FORMATS[variant],
        "format_sort": SORTS[quality],
        "paths": {"home": out_dir, "temp": temp_dir},
        "outtmpl": "%(id)s.%(ext)s",
        "overwrites": True,
        "noplaylist": True,
        "extract_flat": "in_playlist",
        "match_filter": yt_dlp.utils.match_filter_func("!is_live"),
        "fixup": "never",  # no hay FFmpeg
        "cachedir": cache_dir,
        "progress_hooks": [hook],
        "logger": _Logger(),
        "noprogress": True,
    }
    # Primero como `visionos`, que no obliga a ejecutar JavaScript de YouTube
    # (segundos en vez de medio minuto). Si falla, los clientes por defecto.
    attempts = (
        {
            "extractor_args": {"youtube": {"player_client": ["visionos"]}},
            "js_runtimes": {},
        },
        {"js_runtimes": {"quickjs": {"path": qjs_path}}},
    )

    info = None
    for number, attempt in enumerate(attempts, start=1):
        check_cancelled()
        try:
            with yt_dlp.YoutubeDL({**options, **attempt}) as ydl:
                info = ydl.extract_info(url, download=True)
            break
        except yt_dlp.utils.DownloadCancelled:
            raise RuntimeError("PODVIDIOUS_CANCELLED") from None
        except yt_dlp.utils.DownloadError as error:
            message = ANSI.sub("", str(error))
            if number < len(attempts) and not FINAL_ERRORS.search(message):
                print(f"Reintento con los clientes por defecto: {message}")
                continue
            if "Requested format is not available" in message:
                message = "PODVIDIOUS_NO_AUDIO"
            raise RuntimeError(message) from None

    if info.get("_type") == "playlist":
        raise RuntimeError("PODVIDIOUS_PLAYLIST")
    downloads = info.get("requested_downloads")
    if not downloads:
        raise RuntimeError("PODVIDIOUS_NOTHING_DOWNLOADED")

    path = downloads[0]["filepath"]
    episode = {
        "id": info["id"],
        "title": info.get("title") or info["id"],
        "author": info.get("uploader") or info.get("channel") or "",
        "duration": int(info.get("duration") or 0),
        "path": path,
        "ext": info.get("ext") or "",
        "codec": info.get("acodec") or "",
        "bitrate": info.get("abr") or info.get("tbr") or 0,
        "size": os.path.getsize(path),
        "thumbnail": info.get("thumbnail"),
        "downloadedAt": int(time.time() * 1000),
        # Segundos hasta el primer byte y en total.
        "startupSeconds": round(first_byte[0] or 0, 1),
        "totalSeconds": round(time.monotonic() - started, 1),
    }
    text = json.dumps(episode)
    _write(os.path.join(out_dir, f"{info['id']}.json"), text)
    return text


def _write(path, text):
    with open(path + ".tmp", "w", encoding="utf-8") as file:
        file.write(text)
    os.replace(path + ".tmp", path)


# Actualización ---------------------------------------------------------------


def _pypi(path):
    request = urllib.request.Request(f"https://pypi.org/pypi/{path}/json")
    with urllib.request.urlopen(request, timeout=30) as response:
        return json.load(response)


def _install_wheel(release, target):
    """Descarga la wheel de una release de PyPI, comprueba su hash y la descomprime."""
    wheel = next(f for f in release["urls"] if f["filename"].endswith("-py3-none-any.whl"))
    path = os.path.join(target, wheel["filename"])
    with urllib.request.urlopen(wheel["url"], timeout=60) as response, open(path, "wb") as file:
        shutil.copyfileobj(response, file)
    with open(path, "rb") as file:
        digest = hashlib.file_digest(file, "sha256").hexdigest()
    if digest != wheel["digests"]["sha256"]:
        raise RuntimeError(f"PODVIDIOUS_HASH:{wheel['filename']}")
    with zipfile.ZipFile(path) as archive:
        archive.extractall(target)
    os.remove(path)


def update(updates_dir):
    release = _pypi("yt-dlp")
    latest = release["info"]["version"]
    installed = _pending_version(updates_dir) or _active
    if _key(latest) <= max(_key(installed), _key(_active)):
        return json.dumps({"updated": False, "version": latest})

    # yt-dlp fija la versión exacta de yt-dlp-ejs que necesita.
    pins = [
        match.group(1)
        for requirement in release["info"]["requires_dist"] or []
        if (match := re.match(r"yt-dlp-ejs\s*==\s*([\w.]+)", requirement))
    ]
    if not pins:
        raise RuntimeError("PODVIDIOUS_NO_EJS_VERSION")

    os.makedirs(updates_dir, exist_ok=True)
    staging = os.path.join(updates_dir, latest + ".tmp")
    shutil.rmtree(staging, ignore_errors=True)
    os.makedirs(staging)
    _install_wheel(release, staging)
    _install_wheel(_pypi(f"yt-dlp-ejs/{pins[0]}"), staging)

    target = os.path.join(updates_dir, latest)
    shutil.rmtree(target, ignore_errors=True)
    os.rename(staging, target)
    _write(os.path.join(updates_dir, "current"), latest)

    for name in os.listdir(updates_dir):
        path = os.path.join(updates_dir, name)
        if os.path.isdir(path) and name not in (latest, _active):
            shutil.rmtree(path, ignore_errors=True)
    return json.dumps({"updated": True, "version": latest})
