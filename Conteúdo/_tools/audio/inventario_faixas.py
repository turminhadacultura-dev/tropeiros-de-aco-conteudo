#!/usr/bin/env python
# -*- coding: utf-8 -*-
"""Inventario das faixas de `Conteudo/musicas`.

Compara o AUDIO DECODIFICADO (nao os bytes do arquivo): duas faixas com o
mesmo conteudo, mas gravadas em codificacoes diferentes, so apareceram como
iguais por decodificar para a mesma amostra. Mostra a duracao, a taxa e a
impressao digital de cada faixa, e agrupa as repetidas.

Uso: python inventario_faixas.py
"""
import glob
import hashlib
import os

import numpy as np
import soundfile as sf

RAIZ = os.path.dirname(os.path.abspath(__file__))      # Conteudo/_tools/audio
MUSICAS = os.path.normpath(os.path.join(RAIZ, os.pardir, os.pardir, "musicas"))


def digital(dados: np.ndarray) -> str:
    """A impressao digital do audio (mesma = mesmo conteudo)."""
    m = dados.mean(axis=1)
    passo = max(1, len(m) // 20000)
    m = m[::passo][:20000]
    return hashlib.md5(np.ascontiguousarray(m, dtype=np.float32)).hexdigest()[:10]


def main() -> None:
    arquivos = sorted(glob.glob(os.path.join(MUSICAS, "**", "*.mp3"), recursive=True))
    grupos = {}
    for f in arquivos:
        dados, taxa = sf.read(f, dtype="float32", always_2d=True)
        d = digital(dados)
        rel = os.path.relpath(f, MUSICAS)
        grupos.setdefault(d, []).append((rel, len(dados) / taxa, taxa))
    for d, itens in sorted(grupos.items(), key=lambda x: x[1][0][0].lower()):
        if len(itens) > 1:
            print("== mesma musica (%s) ==" % d)
            for rel, dur, taxa in itens:
                print("   %6.1fs %5d Hz  %s" % (dur, taxa, rel))
    print("\n--- todas (%d faixas, %d distintas) ---" % (len(arquivos), len(grupos)))
    for d, itens in sorted(grupos.items(), key=lambda x: x[1][0][0].lower()):
        rel, dur, taxa = itens[0]
        marca = "  <-- igual a: " + ", ".join(r for r, _, _ in itens[1:]) if len(itens) > 1 else ""
        print("%6.1fs %5d Hz  %s%s" % (dur, taxa, rel, marca))


if __name__ == "__main__":
    main()
