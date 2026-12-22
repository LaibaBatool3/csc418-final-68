"""Test packaged ShopCalc locally with Python 3 and Java 17. Requires free port 8080."""
from datetime import datetime, timezone
import os, socket, subprocess, time, urllib.request, urllib.error

def check(path, code, value=None):
    try:
        response = urllib.request.urlopen("http://127.0.0.1:8080"+path,timeout=3)
    except urllib.error.HTTPError as err:
        response = err
    with response:
        body = response.read().decode().strip()
        if response.status != code or (value is not None and body != value):
            raise RuntimeError((path,response.status,body))
        print(path,response.status,body)

with socket.socket() as s:
    s.bind(("127.0.0.1",8080))
print(datetime.now(timezone.utc).isoformat())
app = subprocess.Popen(["java","-jar","target/shopcalc.jar"],env=dict(os.environ,REG_NO="FA23-BSE-068"))
try:
    for attempt in range(50):
        if app.poll() is not None:
            raise RuntimeError("JAR exited")
        try:
            check("/health",200,"OK")
            break
        except urllib.error.URLError:
            time.sleep(.2)
    else:
        raise RuntimeError("startup timeout")
    check("/",200,"ShopCalc - RegNo: FA23-BSE-068")
    for x in [0,5,-2]:
        check("/score?x="+str(x),200,str(7*x+3))
    for query in ["","?x=","?x=abc","?x=%20"]:
        check("/score"+query,400)
    check("/metrics",200)
finally:
    app.terminate()
    app.wait(timeout=10)
