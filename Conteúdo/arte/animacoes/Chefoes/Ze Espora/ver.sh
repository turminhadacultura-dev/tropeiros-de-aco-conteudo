#!/bin/bash
# uso: ver.sh arquivo.blend saida.png acao quadros vistas [cols]
cd "$(dirname "$0")"
OUT=$("C:/Program Files/Blender Foundation/Blender 5.3/blender.exe" -b "$1" --python Ze-Espora-Ver.py -- "$2" "$3" "$4" "$5" 2>&1)
echo "$OUT" | grep -E "Error|Traceback|File \"" | head
A=$(echo "$OUT" | grep '^ARQS' | sed 's/^ARQS //')
python montar.py "$2" "$A" "${6:-6}"
