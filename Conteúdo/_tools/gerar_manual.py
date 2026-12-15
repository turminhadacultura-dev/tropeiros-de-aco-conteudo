"""Monta o manual do jogo: pega o manual_fonte.html e embute as pinturas (reduzidas) em base64.
Uso: python gerar_manual.py   ->  Conteúdo/documentos/Tropeiros de Aço - Manual do Jogo.html"""
import base64, io, pathlib
from PIL import Image
aqui = pathlib.Path(__file__).resolve().parent
art = aqui.parent.parent / "Tropeiros de Aço" / "art"
def img(nome, larg):
    im = Image.open(art / nome).convert("RGB")
    im.thumbnail((larg, larg * 2))
    b = io.BytesIO(); im.save(b, "JPEG", quality=72, optimize=True)
    return "data:image/jpeg;base64," + base64.b64encode(b.getvalue()).decode()
html = (aqui / "manual_fonte.html").read_text(encoding="utf-8")
for chave, (nome, larg) in {"CAPA": ("obra_08.jpg", 1100), "OBRA2": ("obra_02.jpg", 520), "OBRA5": ("obra_05.jpg", 520)}.items():
    html = html.replace("{{%s}}" % chave, img(nome, larg))
saida = aqui.parent / "documentos" / "Tropeiros de Aço - Manual do Jogo.html"
saida.write_text(html, encoding="utf-8")
print(saida, len(html) // 1024, "KB")
