#!/usr/bin/env python
# -*- coding: utf-8 -*-
"""Converte as MP3 da trilha em OGG Vorbis para o jogo.

O `scripts/musica.gd` do jogo toca os arquivos de `Tropeiros de Aco/audio/musica/`
pelo nome do arquivo, sem acento. Este script le as MP3 de `Conteudo/musicas/`
e grava o OGG correspondente, em 44100 Hz estereo (o mesmo dos OGGs ja no jogo).

O `soundfile` grava o OGG em pedacos (o libsndfile derruba o arquivo se for
escrito de uma vez so) — por isso o `write` recebe os quadros aos poucos.

**Uma faixa, um arquivo**, com o nome da musica (e nao `f5_exploracao_1`):
assim a mesma faixa serve a varias fases sem ser copiada, e o APK nao cresce
duas vezes. O `scripts/musica.gd` e que diz qual faixa toca em cada momento
de cada fase.

Uso:
    python mp3_para_ogg.py            # converte o que falta
    python mp3_para_ogg.py --forcar   # reconverte tudo
"""
import os
import sys

import numpy as np
import soundfile as sf
from scipy.signal import resample_poly

A = chr(0xE7)   # a com acento: "Aco"

RAIZ = os.path.dirname(os.path.abspath(__file__))            # Conteudo/_tools/audio
MUSICAS = os.path.normpath(os.path.join(RAIZ, os.pardir, os.pardir, "musicas"))
JOGO = os.path.normpath(os.path.join(RAIZ, os.pardir, os.pardir, os.pardir,
                                     "Tropeiros de A" + A + "o"))
DESTINO = os.path.join(JOGO, "audio", "musica")

TAXA = 44100          # a mesma dos OGGs que ja estao no jogo
CANAIS = 2

# O nome do arquivo no jogo (sem acento) -> a MP3 de origem, em
# "Conteudo/musicas" (as subpastas valem).
CONVERSOES = [
    # --- os momentos gerais (valem em qualquer fase) ---
    ("titulo",             "Tropeiros de Aço - Extended escolhida.mp3"),
    ("abertura",           "Tropeiros de Aço - Tema de Abertura.mp3"),
    ("perigo",             "Tropeiros de Aço - Fuga das Sombras.mp3"),
    ("vitoria",            "Tropeiros de Aço - Vitória dos Tropeiros.mp3"),
    ("final",              "Os Tropeiros de Aço.mp3"),
    ("fenda",              "Tropeiros de Aço - Enigmas de Pedra.mp3"),
    # --- as faixas das fases 1 a 4 (o nome novo, o mesmo audio) ---
    ("trilha_exploracao_2", "via mao/Trilha dos Tropeiros (Exploração) (1).mp3"),
    ("estrada_estelar",     "via mao/Tropeiros de Aço - Estrada Estelar.mp3"),
    ("taverna_tropeiro",    "Tropeiros de Aço - Taverna do Tropeiro.mp3"),
    ("noite_lanternas",     "Tropeiros de Aço - Noite das Lanternas.mp3"),
    ("duelo_fronteira",     "Tropeiros de Aço - Duelo na Fronteira.mp3"),
    ("cidade_encantada",    "trilhos/Tropeiros de Aço - Cidade Encantada.mp3"),
    ("heavy_metal",         "Tropeiros de Aço (Heavy Metal Fusion).mp3"),
    ("marcha_tropeiros",    "Tropeiros de Aço - Marcha dos Tropeiros.mp3"),
    ("fronteira_sombria",   "Tropeiros de Aço - Fronteira Sombria.mp3"),
    ("furia_de_aco",        "Tropeiros de Aço - Fúria de Aço.mp3"),
    ("ruinas_mata",         "Tropeiros de Aço - Ruínas na Mata.mp3"),
    ("selva_misteriosa",    "Tropeiros de Aço - Selva Misteriosa.mp3"),
    ("selva_noturna",       "Tropeiros de Aço - Selva Noturna.mp3"),
    ("despertar_colosso",   "Tropeiros de Aço - O Despertar do Colosso.mp3"),
    ("travessia_picos",     "furnas/Tropeiros de Aço - Travessia dos Picos.mp3"),
    ("torres_cristal",      "Tropeiros de Aço - Torres de Cristal.mp3"),
    ("camara_profunda",     "Tropeiros de Aço - Câmara Profunda.mp3"),
    ("dark_ominous",        "Tropeiros de Aço (Dark & Ominous).mp3"),
    # --- as faixas das fases 5 a 10 ---
    ("cume_estelar",        "Tropeiros de Aço - Cume Estelar.mp3"),
    ("mercado_feiticeiros", "via mao/Tropeiros de Aço - Mercado dos Feiticeiros.mp3"),
    ("sanfona",             "Tropeiros de Aço - Subtle Sanfona Mix.mp3"),
    ("masmorra_subterranea", "Tropeiros de Aço - Masmorra Subterrânea.mp3"),
    ("tema_principal",      "Tropeiros de Aço (Tema Principal).mp3"),
    ("vento_cortante",      "Tropeiros de Aço - Vento Cortante.mp3"),
    ("trilha_exploracao",   "Trilha dos Tropeiros (Exploração).mp3"),
    ("tema_abertura_1",     "Tropeiros de Aço - Tema de Abertura (1).mp3"),
    ("camara_profunda_1",   "Tropeiros de Aço - Câmara Profunda (1).mp3"),
    ("golpe_final",         "Tropeiros de Aço - Golpe Final.mp3"),
    ("tuneis_esquecidos",   "Tropeiros de Aço - Túneis Esquecidos.mp3"),
    ("emboscada_selva",     "puzzle/Tropeiros de Aço - Emboscada na Selva.mp3"),
    ("extended",            "Tropeiros de Aço - Extended.mp3"),
    ("extended_outro",      "Tropeiros de Aço - Extended Outro.mp3"),
    ("ultimo_confronto",    "Tropeiros de Aço - O Último Confronto.mp3"),
    # --- Faixas adicionais do acervo (para a lista aleatória do jogo) ---
    ("tropeiros_de_aco_16_bit_retro_mix", "Tropeiros de Aço (16-Bit Retro Mix).mp3"),
    ("tropeiros_de_aco_extended", "Tropeiros de Aço - Extended.mp3"),
    ("tropeiros_de_aco_camara_profunda", "Tropeiros de Aço - Câmara Profunda.mp3"),
    ("tropeiros_de_aco_duelo_na_fronteira", "Tropeiros de Aço - Duelo na Fronteira.mp3"),
    ("tropeiros_de_aco_enigmas_de_pedra", "Tropeiros de Aço - Enigmas de Pedra.mp3"),
    ("tropeiros_de_aco_extended_escolhida", "Tropeiros de Aço - Extended escolhida.mp3"),
    ("tropeiros_de_aco_marcha_dos_tropeiros", "Tropeiros de Aço - Marcha dos Tropeiros.mp3"),
    ("tropeiros_de_aco_tema_de_abertura", "Tropeiros de Aço - Tema de Abertura (1).mp3"),
    ("tropeiros_de_aco_trilha_exploracao", "Trilha dos Tropeiros (Exploração).mp3"),
    ("tropeiros_de_aco_os_tropeiros", "Os Tropeiros de Aço.mp3"),
    ("tropeiros_de_aco_trovao", "Os Tropeiros de Aço.wav"),
    ("tropeiros_de_aco_despertar_colosso", "Tropeiros de Aço - O Despertar do Colosso.mp3"),
    ("tropeiros_de_aco_fronteira_sombria", "Tropeiros de Aço - Fronteira Sombria.mp3"),
    ("tropeiros_de_aco_fuga_das_sombras", "Tropeiros de Aço - Fuga das Sombras.mp3"),
    ("tropeiros_de_aco_furia_de_aco", "Tropeiros de Aço - Fúria de Aço.mp3"),
    ("tropeiros_de_aco_golpe_final", "Tropeiros de Aço - Golpe Final.mp3"),
    ("tropeiros_de_aco_heavy_metal", "Tropeiros de Aço (Heavy Metal Fusion).mp3"),
    ("tropeiros_de_aco_noite_das_lanternas", "Tropeiros de Aço - Noite das Lanternas.mp3"),
    ("tropeiros_de_aco_o_ultimo_confronto", "Tropeiros de Aço - O Último Confronto.mp3"),
    ("tropeiros_de_aco_tema_principal", "Tropeiros de Aço (Tema Principal).mp3"),
    ("tropeiros_de_aco_tuneis_esquecidos", "Tropeiros de Aço - Túneis Esquecidos.mp3"),
    ("tropeiros_de_aco_torres_cristal", "Tropeiros de Aço - Torres de Cristal.mp3"),
    ("tropeiros_de_aco_taverna", "Tropeiros de Aço - Taverna do Tropeiro.mp3"),
    ("tropeiros_de_aco_cume_estelar", "Tropeiros de Aço - Cume Estelar.mp3"),
    ("tropeiros_de_aco_selva_misteriosa", "Tropeiros de Aço - Selva Misteriosa.mp3"),
    ("tropeiros_de_aco_selva_noturna", "Tropeiros de Aço - Selva Noturna.mp3"),
    ("tropeiros_de_aco_vento_cortante", "Tropeiros de Aço - Vento Cortante.mp3"),
    ("tropeiros_de_aco_travessia_picos", "furnas/Tropeiros de Aço - Travessia dos Picos.mp3"),
    ("tropeiros_de_aco_emboscada_selva", "puzzle/Tropeiros de Aço - Emboscada na Selva.mp3"),
    ("tropeiros_de_aco_cidade_encantada", "trilhos/Tropeiros de Aço - Cidade Encantada.mp3"),
    ("tropeiros_de_aco_estrada_estelar", "via mao/Tropeiros de Aço - Estrada Estelar.mp3"),
    ("tropeiros_de_aco_mercado_feiticeiros", "via mao/Tropeiros de Aço - Mercado dos Feiticeiros.mp3"),
]


def converte(origem: str, destino: str) -> None:
    """Decodifica o MP3 e grava o OGG em pedacos, em 44100 Hz estereo."""
    dados, taxa = sf.read(origem, dtype="float32", always_2d=True)
    if taxa != TAXA:
        # Reamostragem com filtro: 48000 -> 44100 e 44100 -> 44100 (nada).
        from math import gcd
        g = gcd(taxa, TAXA)
        dados = resample_poly(dados, TAXA // g, taxa // g, axis=0)
    if dados.shape[1] < CANAIS:
        dados = np.repeat(dados, CANAIS, axis=1)
    dados = np.clip(dados, -1.0, 1.0)
    with sf.SoundFile(destino, mode="w", samplerate=TAXA, channels=CANAIS,
                      format="OGG", subtype="VORBIS") as saida:
        bloco = 8192
        for i in range(0, dados.shape[0], bloco):
            saida.write(dados[i:i + bloco])


def main() -> int:
    forcar = "--forcar" in sys.argv
    os.makedirs(DESTINO, exist_ok=True)
    feitas, puladas, falhas = 0, 0, 0
    for nome, relativo in CONVERSOES:
        origem = os.path.join(MUSICAS, relativo.replace("/", os.sep))
        destino = os.path.join(DESTINO, nome + ".ogg")
        if not os.path.exists(origem):
            print("FALTA A MP3: %s" % relativo)
            falhas += 1
            continue
        if os.path.exists(destino) and not forcar:
            puladas += 1
            continue
        try:
            converte(origem, destino)
            kb = os.path.getsize(destino) // 1024
            print("ok %-20s %-58s %5d KB" % (nome, relativo, kb))
            feitas += 1
        except Exception as e:
            print("ERRO %s: %s" % (nome, e))
            falhas += 1
    print("\n%d convertidas, %d ja estavam, %d falhas" % (feitas, puladas, falhas))
    return 1 if falhas else 0


if __name__ == "__main__":
    sys.exit(main())
