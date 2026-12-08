"""Traz para a versão Android tudo o que mudou na pasta principal do jogo.

Uso (na pasta caminho-das-tropas-android):
    python mobile/sincronizar.py            # só copia
    python mobile/sincronizar.py --apk      # copia, roda o autoteste e gera o APK
    python mobile/sincronizar.py --apk --forcar   # gera mesmo se o autoteste falhar

O que é só do Android nunca é apagado nem sobrescrito: mobile/, build/,
export_presets.cfg, os .bat e o LEIA-ANDROID.md. O project.godot é refeito a
partir do principal mais mobile/projeto_extra.godot.
"""
from __future__ import annotations

import filecmp
import glob
import os
import re
import shutil
import subprocess
import sys
from pathlib import Path

DST = Path(__file__).resolve().parent.parent
SRC = DST.parent.parent / "Tropeiros de Aço"  # o espelho fica em Conteúdo/

SKIP_DIRS = {".git", ".godot", "caminho-das-tropas", "mobile", "build", "android"}
# Da pasta principal, mas que não fazem sentido aqui (abririam o Claude no lugar errado).
NOT_COPIED = {"Continuar.bat", "CONTINUAR-AQUI.md", "GerarEXE.bat", "gerar_exe.py"}
PROTECTED = {"project.godot", "export_presets.cfg", "Sincronizar.bat", "GerarAPK.bat", "LEIA-ANDROID.md"}

GODOT = next(iter(glob.glob(os.path.expandvars(
    r"%LOCALAPPDATA%\Microsoft\WinGet\Packages\GodotEngine*\Godot_v4*_win64_console.exe"))), None)


def files(root: Path) -> set[str]:
    out = set()
    for dirpath, dirnames, filenames in os.walk(root):
        rel = Path(dirpath).relative_to(root)
        if rel == Path("."):
            dirnames[:] = [d for d in dirnames if d not in SKIP_DIRS]
            filenames = [f for f in filenames if f not in PROTECTED and f not in NOT_COPIED]
        if rel == Path("art"):
            # Fontes do Blender e desenhos de referência: não vão para o celular.
            dirnames[:] = [d for d in dirnames if d not in ("blender", "desenhos")]
        dirnames[:] = [d for d in dirnames if d != "__pycache__"]
        filenames = [f for f in filenames if not f.endswith((".blend1", ".pyc"))]
        for f in filenames:
            out.add(str(rel / f) if rel != Path(".") else f)
    return out


def mirror() -> list[str]:
    changed = []
    src, dst = files(SRC), files(DST)
    for rel in sorted(src):
        a, b = SRC / rel, DST / rel
        if b.exists() and filecmp.cmp(a, b, shallow=False):
            continue
        is_new = not b.exists()
        b.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(a, b)
        changed.append(("novo " if is_new else "") + rel)
    for rel in sorted(dst - src):
        (DST / rel).unlink()
        changed.append("apagado " + rel)
    return changed


def parse_ini(text: str) -> tuple[list[str], dict[str, dict[str, str]]]:
    """Devolve o cabeçalho (antes da 1ª seção) e {seção: {chave: linha}}."""
    head, sections, cur = [], {}, None
    for line in text.splitlines():
        m = re.match(r"^\[(.+)\]\s*$", line)
        if m:
            cur = m.group(1)
            sections.setdefault(cur, {})
        elif cur is None:
            head.append(line)
        elif line.strip() and not line.startswith(";"):
            key = line.split("=", 1)[0].strip()
            sections[cur][key] = line
    return head, sections


def build_project() -> bool:
    head, base = parse_ini((SRC / "project.godot").read_text(encoding="utf-8"))
    _, extra = parse_ini((DST / "mobile" / "projeto_extra.godot").read_text(encoding="utf-8"))
    for sec, keys in extra.items():
        base.setdefault(sec, {}).update(keys)
    out = [l for l in head if l.strip()] + ["; Gerado por mobile/sincronizar.py — edite a pasta principal ou mobile/projeto_extra.godot", ""]
    for sec, keys in base.items():
        out += [f"[{sec}]", ""] + list(keys.values()) + [""]
    text = "\n".join(out)
    p = DST / "project.godot"
    if p.exists() and p.read_text(encoding="utf-8") == text:
        return False
    p.write_text(text, encoding="utf-8")
    return True


def check_actions() -> list[str]:
    """Ações de teclado que o jogo criou e que ainda não têm botão de toque."""
    main = (DST / "scripts" / "main.gd").read_text(encoding="utf-8")
    m = re.search(r"func _setup_input\(\).*?var map := \{(.*?)\n\t\}", main, re.S)
    game = set(re.findall(r'"(\w+)":\s*\[', m.group(1))) if m else set()
    mob = (DST / "mobile" / "mobile.gd").read_text(encoding="utf-8")
    k = re.search(r"const KNOWN_ACTIONS := \[(.*?)\]", mob, re.S)
    known = set(re.findall(r'"(\w+)"', k.group(1))) if k else set()
    return sorted(game - known)


def run(args: list[str], timeout: int) -> tuple[int, str]:
    r = subprocess.run([GODOT, *args], cwd=DST, capture_output=True, text=True,
                       encoding="utf-8", errors="replace", timeout=timeout)
    return r.returncode, r.stdout + r.stderr


def main() -> int:
    if not SRC.is_dir():
        print(f"Pasta principal não encontrada: {SRC}")
        return 1
    changed = mirror()
    if build_project():
        changed.append("project.godot (refeito)")
    print(f"{len(changed)} arquivo(s) atualizados" + (":" if changed else "."))
    for c in changed:
        print("  ", c)
    missing = check_actions()
    if missing:
        print("ATENÇÃO: o jogo tem ações novas sem botão de toque:", ", ".join(missing))

    if "--apk" not in sys.argv:
        return 0
    if not GODOT:
        print("Godot não encontrado (winget install GodotEngine.GodotEngine).")
        return 1
    print("Importando recursos...")
    run(["--headless", "--path", ".", "--import"], 900)
    print("Autoteste...")
    code, out = run(["--headless", "--path", ".", "--", "--selftest"], 900)
    ok = "RESULTADO: TUDO OK" in out
    print("  " + ("TUDO OK" if ok else "FALHOU"))
    if not ok:
        print("\n".join(l for l in out.splitlines() if "FALHA" in l or "SCRIPT ERROR" in l))
        if "--forcar" not in sys.argv:
            print("APK não gerado. Use --forcar para gerar mesmo assim.")
            return 1
        print("Gerando mesmo assim (--forcar).")
    (DST / "build").mkdir(exist_ok=True)
    print("Gerando APK...")
    code, out = run(["--headless", "--path", ".", "--export-debug", "Android", "build/TropeirosDeAco.apk"], 1800)
    apk = DST / "build" / "TropeirosDeAco.apk"
    if code != 0 or not apk.exists():
        print(out[-4000:])
        return 1
    print(f"APK pronto: {apk} ({apk.stat().st_size / 1e6:.0f} MB)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
