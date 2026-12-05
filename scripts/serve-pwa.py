#!/usr/bin/env python3
"""Serve the built Livro PWA over HTTPS on the Mac's local network."""

import argparse
import functools
import http.server
import ipaddress
import os
from pathlib import Path
import re
import socket
import ssl
import subprocess

BUILD = Path(__file__).resolve().parents[1] / "build/web"
KEYS = Path.home() / ".config/livro-pwa"


def openssl(*arguments, **options):
    return subprocess.run(["/usr/bin/openssl", *arguments], **options)


def certificates(hostname, address):
    os.umask(0o077)
    KEYS.mkdir(mode=0o700, parents=True, exist_ok=True)
    KEYS.chmod(0o700)
    root_pem = KEYS / "root.pem"
    root_key = KEYS / "root.key"
    root_download = KEYS / "Livro-CA.cer"
    server_pem = KEYS / "server.pem"
    server_key = KEYS / "server.key"

    if root_key.exists() != root_pem.exists():
        raise SystemExit(f"Autoridade local incompleta em {KEYS}.")
    if not root_key.exists():
        root_config = KEYS / "root.cnf"
        root_config.write_text(
            "[req]\ndistinguished_name=dn\nx509_extensions=ca\nprompt=no\n"
            "[dn]\nCN=Livro CA Local\n"
            "[ca]\nbasicConstraints=critical,CA:TRUE,pathlen:0\n"
            "keyUsage=critical,keyCertSign,cRLSign\nsubjectKeyIdentifier=hash\n"
        )
        openssl("req", "-new", "-x509", "-newkey", "rsa:3072", "-nodes",
                "-sha256", "-days", "3650", "-config", str(root_config),
                "-keyout", str(root_key), "-out", str(root_pem),
                check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    if not root_download.exists():
        openssl("x509", "-in", str(root_pem), "-outform", "DER",
                "-out", str(root_download), check=True)

    config = KEYS / "server.cnf"
    extensions = (
        "basicConstraints=critical,CA:FALSE\n"
        "keyUsage=critical,digitalSignature,keyEncipherment\n"
        "extendedKeyUsage=serverAuth\n"
        f"subjectAltName=DNS:{hostname},IP:{address}\n"
    )
    if (server_pem.exists() and server_key.exists() and config.exists()
            and config.read_text() == extensions
            and openssl("x509", "-checkend", "604800", "-noout", "-in", str(server_pem),
                        stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL).returncode == 0):
        return server_pem, server_key, root_download

    config.write_text(extensions)
    request = KEYS / "server.csr"
    openssl("req", "-new", "-newkey", "rsa:2048", "-nodes",
            "-subj", f"/CN={hostname}", "-keyout", str(server_key),
            "-out", str(request), check=True,
            stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    openssl("x509", "-req", "-in", str(request), "-CA", str(root_pem),
            "-CAkey", str(root_key), "-CAcreateserial", "-out", str(server_pem),
            "-days", "365", "-sha256", "-extfile", str(config), check=True)
    request.unlink()
    return server_pem, server_key, root_download


class Handler(http.server.SimpleHTTPRequestHandler):
    extensions_map = {
        **http.server.SimpleHTTPRequestHandler.extensions_map,
        ".wasm": "application/wasm",
        ".webmanifest": "application/manifest+json",
        ".mjs": "text/javascript",
    }

    def end_headers(self):
        self.send_header("Cross-Origin-Opener-Policy", "same-origin")
        self.send_header("Cross-Origin-Embedder-Policy", "require-corp")
        self.send_header("Cache-Control", "no-cache")
        self.send_header("X-Content-Type-Options", "nosniff")
        super().end_headers()

    def list_directory(self, path):
        self.send_error(404)
        return None


class DualStackServer(http.server.ThreadingHTTPServer):
    address_family = socket.AF_INET6

    def server_bind(self):
        self.socket.setsockopt(socket.IPPROTO_IPV6, socket.IPV6_V6ONLY, 0)
        super().server_bind()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--port", type=int, default=8443)
    parser.add_argument("--ip", type=ipaddress.IPv4Address,
                        help="IPv4 da rede local incluído no certificado")
    args = parser.parse_args()
    if not (BUILD / "sw.js").is_file():
        raise SystemExit("Gere a PWA primeiro com python3 scripts/build-pwa.py.")

    hostname = subprocess.check_output(
        ["/usr/sbin/scutil", "--get", "LocalHostName"], text=True
    ).strip().lower() + ".local"
    if not re.fullmatch(r"[a-z0-9-]+\.local", hostname):
        raise SystemExit("Nome Bonjour inválido.")
    if args.ip is None:
        route = subprocess.check_output(["/sbin/route", "-n", "get", "default"], text=True)
        match = re.search(r"^\s*interface: (\w+)\s*$", route, re.M)
        if match is None:
            raise SystemExit("Não foi possível localizar a rede local. Use --ip.")
        args.ip = ipaddress.IPv4Address(
            subprocess.check_output(["/usr/sbin/ipconfig", "getifaddr", match[1]], text=True).strip()
        )

    cert, key, ca = certificates(hostname, args.ip)
    tls = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER)
    tls.minimum_version = ssl.TLSVersion.TLSv1_2
    tls.load_cert_chain(cert, key)
    handler = functools.partial(Handler, directory=str(BUILD))
    with DualStackServer(("::", args.port), handler) as server:
        server.socket = tls.wrap_socket(server.socket, server_side=True)
        print(f"Livro: https://{hostname}:{args.port}/", flush=True)
        print(f"Certificado para instalar no iPad: {ca}", flush=True)
        try:
            server.serve_forever()
        except KeyboardInterrupt:
            pass


if __name__ == "__main__":
    main()
