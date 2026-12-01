import json
import os
import socket
from http.server import BaseHTTPRequestHandler, HTTPServer

VERSION = os.environ.get("VERSION", "desconocida")
ENTORNO = os.environ.get("ENTORNO", "local")


class Manejador(BaseHTTPRequestHandler):
    def do_GET(self):
        if self.path == "/health":
            self.responder(200, {"estado": "ok"})
        else:
            self.responder(200, {
                "servicio": "catalogo",
                "version": VERSION,
                "entorno": ENTORNO,
                "tarea": socket.gethostname(),
            })

    def responder(self, codigo, cuerpo):
        datos = json.dumps(cuerpo).encode()
        self.send_response(codigo)
        self.send_header("Content-Type", "application/json")
        self.end_headers()
        self.wfile.write(datos)


HTTPServer(("0.0.0.0", 8080), Manejador).serve_forever()
