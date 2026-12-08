"""Vigia a pasta principal do jogo e avisa (uma linha) quando ela muda e fica
3 minutos parada, sinal de que a outra máquina terminou uma leva de ajustes.

Uso: python -u mobile/vigiar.py [segundos_entre_olhadas] [olhadas_paradas]
"""
import os
import sys
import time
from pathlib import Path

SRC = Path(__file__).resolve().parent.parent.parent.parent / "Tropeiros de Aço"
SKIP = {".git", ".godot", "caminho-das-tropas"}
EVERY = int(sys.argv[1]) if len(sys.argv) > 1 else 60
QUIET = int(sys.argv[2]) if len(sys.argv) > 2 else 3


def snapshot() -> dict[str, tuple[int, int]]:
    out = {}
    for dirpath, dirnames, filenames in os.walk(SRC):
        if Path(dirpath) == SRC:
            dirnames[:] = [d for d in dirnames if d not in SKIP]
        for f in filenames:
            p = Path(dirpath) / f
            try:
                st = p.stat()
            except OSError:
                continue
            out[str(p.relative_to(SRC))] = (st.st_size, int(st.st_mtime))
    return out


base = snapshot()
last = base
quiet = 0
print(f"vigiando {SRC} ({len(base)} arquivos)", flush=True)
while True:
    time.sleep(EVERY)
    try:
        now = snapshot()
    except OSError:
        continue
    if now != last:
        quiet = 0
        last = now
        continue
    if now != base:
        quiet += 1
        if quiet >= QUIET:
            changed = sorted(k for k in now.keys() | base.keys() if now.get(k) != base.get(k))
            shown = ", ".join(changed[:12]) + (f" (+{len(changed) - 12})" if len(changed) > 12 else "")
            print(f"MUDOU {len(changed)} arquivo(s): {shown}", flush=True)
            base = now
            quiet = 0
