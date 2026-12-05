#!/usr/bin/env python3
"""Build the Livro web app and package all runtime files for offline use."""

import argparse
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parents[1]
BUILD = ROOT / "build/web"


def build_app(output):
    lock = (ROOT / "pubspec.lock").read_text()
    drift = re.search(r'^  drift:\n(?:    .+\n)+?    version: "([^"]+)"', lock, re.M)
    if drift is None:
        raise SystemExit("Versão do Drift ausente em pubspec.lock.")
    version = drift[1]
    release = f"https://github.com/simolus3/drift/releases/download/drift-{version}"

    with tempfile.TemporaryDirectory(prefix="livro-drift-") as dependencies:
        for asset in ("drift_worker.js", "sqlite3.wasm"):
            subprocess.run(
                ["curl", "--fail", "--silent", "--show-error", "--location",
                 "--retry", "3", f"{release}/{asset}", "--output", f"{dependencies}/{asset}"],
                check=True,
            )
        subprocess.run(
            [os.environ.get("FLUTTER", "flutter"), "build", "web", "--release",
             "--no-web-resources-cdn", "--pwa-strategy=none", "--output", str(output)],
            cwd=ROOT,
            check=True,
        )
        for asset in ("drift_worker.js", "sqlite3.wasm"):
            shutil.copyfile(Path(dependencies) / asset, output / asset)


def package_offline(output):
    worker = (ROOT / "scripts/livro-sw.js").read_bytes()
    digest = hashlib.sha256(worker)
    files = []
    for path in sorted(output.rglob("*")):
        relative = path.relative_to(output)
        if (not path.is_file() or any(part.startswith(".") for part in relative.parts)
                or path.suffix in (".map", ".symbols")
                or relative.as_posix() in ("sw.js", "flutter_service_worker.js")):
            continue
        filename = relative.as_posix()
        files.append(filename)
        digest.update(filename.encode())
        digest.update(hashlib.sha256(path.read_bytes()).digest())

    signature = digest.hexdigest()[:20]
    staged = output / ".sw.js.pending"
    staged.write_bytes(
        f'const CACHE = "livro-shell-{signature}";\n'
        f'const FILES = {json.dumps(files)};\n'.encode() + worker
    )
    staged.replace(output / "sw.js")
    print(f"PWA offline preparada com {len(files)} arquivos em {output}.")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, default=BUILD)
    output = parser.parse_args().output.resolve()
    build_app(output)
    package_offline(output)
