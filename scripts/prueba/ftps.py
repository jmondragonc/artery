"""ftps.py <carpeta> <puerto> <usuario> <contraseña> <cert> <clave>: servidor FTPS explícito desechable.

`rclone serve ftp` no sirve aquí: con TLS responde 550 a la orden PBSZ, que envían los clientes.
"""
import sys

from pyftpdlib.authorizers import DummyAuthorizer
from pyftpdlib.handlers import TLS_FTPHandler
from pyftpdlib.servers import ThreadedFTPServer

carpeta, puerto, usuario, contrasena, cert, clave = sys.argv[1:]
cuentas = DummyAuthorizer()
cuentas.add_user(usuario, contrasena, carpeta, perm="elradfmwMT")


class Sesion(TLS_FTPHandler):
    authorizer = cuentas
    certfile = cert
    keyfile = clave
    tls_control_required = True
    tls_data_required = True


ThreadedFTPServer(("127.0.0.1", int(puerto)), Sesion).serve_forever()
