#!/usr/bin/env python3
"""Mede o som que SAI do navegador (não o que o jogo manda tocar). Rodar antes de toda publicação web.
uso: som_web.py PASTA_DO_EXPORT [segundos] [argumentos do jogo...]
Precisa de playwright e Chrome. Falha (código 1) se a saída ficar muda. Nasceu do erro da v0.31 à v0.45: jogo mudo na web."""
import sys, time, json, threading, http.server, functools, os
from playwright.sync_api import sync_playwright
R = sys.argv[1]; D = int(sys.argv[2]) if len(sys.argv) > 2 else 45; ARGS = sys.argv[3:]
HOOK = '''(()=>{window.__c=[];window.__t=[];const o=AudioNode.prototype.connect;
AudioNode.prototype.connect=function(d,...r){if(d instanceof AudioDestinationNode&&!this.__a){const a=d.context.createAnalyser();a.fftSize=8192;o.call(this,a);this.__a=a;window.__c.push(a)}return o.call(this,d,...r)};
const s=AudioBufferSourceNode.prototype.start;AudioBufferSourceNode.prototype.start=function(...a){window.__t.push(this.buffer?+this.buffer.duration.toFixed(2):0);return s.apply(this,a)};
window.__rms=()=>{let m=0;for(const a of window.__c){const b=new Float32Array(8192);a.getFloatTimeDomainData(b);let s=0;for(const v of b)s+=v*v;m=Math.max(m,Math.sqrt(s/8192))}return m}})()'''
class H(http.server.SimpleHTTPRequestHandler):
    def log_message(self, *a): pass
    def do_GET(self):
        if self.path.split("?")[0] in ("/", "/index.html") and ARGS:
            t = open(os.path.join(R, "index.html")).read().replace('"args":[]', '"args":' + json.dumps(["--"] + ARGS)).encode()
            self.send_response(200); self.send_header("Content-Type", "text/html"); self.end_headers(); self.wfile.write(t); return
        super().do_GET()
s = http.server.ThreadingHTTPServer(("127.0.0.1", 0), functools.partial(H, directory=R)); threading.Thread(target=s.serve_forever, daemon=True).start()
with sync_playwright() as p:
    b = p.chromium.launch(executable_path=os.environ.get("CHROME", "/usr/bin/google-chrome"), args=["--use-gl=angle", "--use-angle=swiftshader", "--enable-unsafe-swiftshader", "--ignore-gpu-blocklist", "--no-sandbox", "--autoplay-policy=no-user-gesture-required"])
    g = b.new_context(viewport={"width": 915, "height": 412}, has_touch=True, is_mobile=True, locale="pt-BR").new_page()
    g.add_init_script(HOOK); g.goto(f"http://127.0.0.1:{s.server_port}/"); t0 = time.time(); v = []
    while time.time() - t0 < D:
        time.sleep(.25); v.append((round(time.time() - t0, 1), g.evaluate("window.__rms()"), g.evaluate("window.__t.length")))
    tocou = g.evaluate("window.__t"); b.close()
pico = max(x[1] for x in v); com = sum(x[1] > .002 for x in v)
if os.environ.get("VER"):
    for i in range(0, len(v), 4): print(v[i][0], "#" * int(max(x[1] for x in v[i:i + 4]) * 200), v[i][2])
print(f"sons mandados tocar: {len(tocou)} {tocou[:12]} | pico na saída: {pico:.3f} | tempo com som: {com * 100 // len(v)}%")
ok = pico > .01 and com > len(v) * .2
print("RESULTADO:", "PASSOU" if ok else "FALHOU (saída muda)"); sys.exit(0 if ok else 1)
