# Bilerek hatali ornekler: yalnizca kurallari denemek icin. Calistirmayin.
import hashlib, html, os, subprocess, requests, jwt
from flask import request, Flask, Markup

app = Flask(__name__)


def sql(cur):
    name = request.args["name"]
    # ruleid: oss-python-sql-injection
    cur.execute("SELECT * FROM users WHERE name = '" + name + "'")
    # ruleid: oss-python-sql-injection
    cur.execute(f"SELECT * FROM users WHERE name = '{name}'")
    # ruleid: oss-python-sql-injection
    q = "SELECT * FROM users WHERE name = '%s'" % name
    cur.execute(q)
    # ok: oss-python-sql-injection
    cur.execute("SELECT * FROM users WHERE name = %s", (name,))


def xss():
    # ruleid: oss-python-xss
    a = Markup("<b>" + request.args["q"] + "</b>")
    # ok: oss-python-xss
    b = Markup("<b>" + html.escape(request.args["q"]) + "</b>")
    return a, b


def cmd(host):
    # ruleid: oss-python-command-injection
    os.system("ping " + host)
    # ruleid: oss-python-command-injection
    subprocess.run(f"ping {host}", shell=True)
    # ok: oss-python-command-injection
    subprocess.run(["ping", host])
    # ok: oss-python-command-injection
    os.system("uptime")


def tls(url):
    # ruleid: oss-python-tls-verify-off
    requests.get(url, verify=False)
    # ok: oss-python-tls-verify-off
    requests.get(url)


# ruleid: oss-python-csrf-off
@csrf_exempt
def pay(request):
    return None


# ok: oss-python-csrf-off
def pay_safe(request):
    return None


def cookies(resp, token):
    # ruleid: oss-python-insecure-cookie
    resp.set_cookie("sid", token, httponly=False)
    # ok: oss-python-insecure-cookie
    resp.set_cookie("sid", token, httponly=True, secure=True, samesite="Lax")


def token(t, key):
    # ruleid: oss-python-jwt-no-verify
    jwt.decode(t, options={"verify_signature": False})
    # ok: oss-python-jwt-no-verify
    jwt.decode(t, key, algorithms=["HS256"])


def invoice(request):
    # ruleid: oss-python-idor
    Invoice.objects.get(id=request.GET["id"])
    # ok: oss-python-idor
    Invoice.objects.get(id=request.GET["id"], owner=request.user)


def store(password, data):
    # ruleid: oss-python-weak-password-hash
    hashlib.md5(password.encode()).hexdigest()
    # ok: oss-python-weak-password-hash
    hashlib.sha256(data).hexdigest()
