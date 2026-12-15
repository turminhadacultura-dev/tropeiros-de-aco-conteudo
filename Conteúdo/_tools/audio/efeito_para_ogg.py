#!/usr/bin/env python
# -*- coding: utf-8 -*-
"""Converte os efeitos sonoros baixados da web para o formato do jogo.

O jogo hoje **sintetiza** quase todo o som (`scripts/audio.gd`, classe `Ambience`).
O usuario vai baixar efeitos de verdade da web — a lista de compras esta em
`Conteudo/EFEITOS-SONOROS-TROPEIROS-DE-ACO.md` — e este script deixa cada
arquivo pronto para o Godot:

    **OGG Vorbis, mono, 22050 Hz** (a taxa do `Ambience.RATE`, e mono porque o
    som e posicional e estereo dobra o tamanho do APK sem mudar nada).

**Como usar.** Baixe o efeito, corte no comprimento indicado pela lista, e
coloque o arquivo numa pasta de trabalho com o **nome exato** da lista
(`passos_grama.wav`, `correnteza.mp3`...). Depois:

    python efeito_para_ogg.py            # converte o que esta em BAIXADOS/
    python efeito_para_ogg.py --forcar   # reconverte tudo

O script recusa os nomes que nao estao na lista (para nao entrar um arquivo
errado por accidento) e avisa quando falta algum dos efeitos — a lista e o
que falta esta no arquivo de credito, no fim.

O mesmo cuidado do conversor da trilha: o `libsndfile` **derruba o arquivo** se
for escrito de uma vez so, entao o `write` recebe os quadros aos poucos.
"""
import os
import sys

import numpy as np
import soundfile as sf
from scipy.signal import resample_poly

A = chr(0xE7)   # a com acento: "Aco"

RAIZ = os.path.dirname(os.path.abspath(__file__))            # Conteudo/_tools/audio
JOGO = os.path.normpath(os.path.join(RAIZ, os.path.pardir, os.path.pardir, os.path.pardir,
                                     "Tropeiros de A" + A + "o"))
DESTINO = os.path.join(JOGO, "audio", "efeitos")
# Onde o usuario deixa os arquivos baixados (a pasta fica ao lado do script).
BAIXADOS = os.path.join(RAIZ, "baixados")
# O acervo de sons de ambiente que ja estava no projeto (o do PacDV) — estes
# nao precisam ser buscados na web, so convertidos.
ACERVO = os.path.normpath(os.path.join(RAIZ, os.path.pardir, os.path.pardir, "musicas"))

TAXA = 22050        # a mesma do Ambience.RATE
CANAIS = 1          # mono: o som e posicional

# Os sons do acervo que ja estao prontos: nome do jogo -> arquivo de origem.
DO_ACERVO = {
    "correnteza": "river-1.mp3",
    "cascata": "cachoeira-1.mp3",
    "chuva": "rain-6.mp3",
    "moncao": "rain_3.wav",
}

# Os nomes da lista de compras. O valor e o comprimento maximo em segundos
# (o que corta o arquivo, para o efeito nao arrastar).
NOMES = {
    # --- A. os sons que hoje sao sintetizados ---
    "passos_grama": 0.2,
    "passos_terra": 0.2,
    "passos_agua": 0.4,
    "passos_gelo": 0.3,
    "passos_telhado": 0.3,
    "fogueira": 4.0,
    "sino_madrinha": 0.9,
    "assobio_tropeiro": 0.8,
    "achado": 1.1,
    "vento_capim": 6.0,
    "grilo": 3.0,
    "passaro": 5.0,
    "engrenagem": 2.0,
    "fissura": 2.0,
    "maquina_pulso": 2.0,
    "gralha": 0.6,
    "curucaca": 1.9,
    "quero_quero": 1.0,
    "garca": 1.2,
    "jararaca": 1.4,
    "marimbondo": 2.0,
    "esturro_onca": 2.5,
    "pancada": 0.4,
    "assobio_corvo": 1.9,
    "relogio": 3.2,
    "apito_trem": 1.9,
    "resfolegar": 1.0,
    "chuva": 5.0,
    "vapor": 1.4,
    "zunido_rebenque": 0.2,
    "ferro": 0.4,
    "fita": 0.3,
    "tronco": 0.5,
    "estronco": 1.1,
    "aco": 0.8,
    "medalha": 1.8,
    "sino_cristal": 1.6,
    "baque": 0.9,
    # --- B. os sons que nao existem ---
    "correnteza": 6.0,
    "moncao": 8.0,
    "torrente": 2.0,
    "madeira_rio": 1.0,
    "fornalha": 4.0,
    "correntes": 2.0,
    "chicote": 0.5,
    "corvo_aco": 1.5,
    "asa_metal": 2.0,
    "tiro": 0.3,
    "tiro_duplo": 0.4,
    "sino_vila": 2.0,
    "lobo": 3.0,
    "gelo_estalando": 0.5,
    "neve_caindo": 6.0,
    "vento_gelado": 8.0,
    "comando_corvo": 1.5,
    "espada": 1.0,
    "pedra_arenito": 1.0,
    "telhado_balancando": 1.5,
    "muro_taipa": 1.0,
    "cascata": 8.0,
    "eco_cristal": 2.0,
    "engrenagem_roda": 4.0,
    "desmaio": 2.0,
    "morte": 3.0,
    "tique_relogio": 2.0,
}

# Os que sao **loops** (o som se repete ate o fim): nao se corta.
LOOPS = {
    "fogueira", "vento_capim", "grilo", "passaro", "maquina_pulso", "marimbondo",
    "resfolegar", "chuva", "correnteza", "moncao", "fornalha", "asa_metal",
    "neve_caindo", "vento_gelado", "cascata", "engrenagem_roda", "tique_relogio",
}

EXTENSOES = (".wav", ".mp3", ".ogg", ".flac", ".aiff", ".aif", ".m4a", ".opus")


def converte(origem: str, destino: str, maximo: float, loop: bool) -> None:
    """Decodifica e grava o OGG em pedacos, em 22050 Hz mono."""
    dados, taxa = sf.read(origem, dtype="float32", always_2d=True)
    if taxa != TAXA:
        from math import gcd
        g = gcd(taxa, TAXA)
        dados = resample_poly(dados, TAXA // g, taxa // g, axis=0)
    if dados.shape[1] > CANAIS:
        # Mono: a media dos canais (o som e posicional, nao ha o que perder).
        dados = dados.mean(axis=1).reshape(-1, 1)
    else:
        dados = dados.reshape(-1, 1)
    if not loop and maximo > 0.0:
        corte = int(maximo * TAXA)
        if dados.shape[0] > corte:
            dados = dados[:corte]
    dados = np.clip(dados, -1.0, 1.0)
    with sf.SoundFile(destino, mode="w", samplerate=TAXA, channels=CANAIS,
                      format="OGG", subtype="VORBIS") as saida:
        bloco = 8192
        for i in range(0, dados.shape[0], bloco):
            saida.write(dados[i:i + bloco])


def converte_um(nome: str, origem: str, destino: str, forcar: bool) -> bool:
    """Converte um efeito. Devolve True se deu certo (ou ja estava pronto)."""
    if os.path.exists(destino) and not forcar:
        print("ok  %-20s (ja estava)" % nome)
        return True
    try:
        converte(origem, destino, NOMES[nome], nome in LOOPS)
        kb = os.path.getsize(destino) // 1024
        print("ok  %-20s %5d KB  (%s)" % (nome, kb, os.path.basename(origem)))
        return True
    except Exception as e:
        print("ERRO %s: %s" % (nome, e))
        return False


def main() -> int:
    forcar = "--forcar" in sys.argv
    os.makedirs(DESTINO, exist_ok=True)
    prontos = []

    # 1) Os sons do acervo que ja estavam no projeto (nao precisam da web).
    for nome, arquivo in DO_ACERVO.items():
        origem = os.path.join(ACERVO, arquivo)
        if not os.path.exists(origem):
            print("FALTA O ACERVO: %s" % arquivo)
            continue
        if converte_um(nome, origem, os.path.join(DESTINO, nome + ".ogg"), forcar):
            prontos.append(nome)

    # 2) Os que o usuario baixou da web (o nome do arquivo e o da lista).
    if not os.path.isdir(BAIXADOS):
        print("\nA pasta de trabalho nao existe: %s" % BAIXADOS)
        print("Crie e ponha la os arquivos baixados (o nome do arquivo e o da lista).")
    else:
        for arq in sorted(os.listdir(BAIXADOS)):
            caminho, ext = os.path.splitext(arq)
            if ext.lower() not in EXTENSOES:
                continue
            if caminho not in NOMES:
                print("AVISO: '%s' nao esta na lista — pulado." % arq)
                continue
            if converte_um(caminho, os.path.join(BAIXADOS, arq),
                           os.path.join(DESTINO, caminho + ".ogg"), forcar):
                prontos.append(caminho)

    faltam = sorted(set(NOMES) - set(prontos))
    print("\n%d prontos de %d previstos" % (len(prontos), len(NOMES)))
    if faltam:
        print("Faltam %d: %s" % (len(faltam), ", ".join(faltam)))
    return 0


if __name__ == "__main__":
    sys.exit(main())

