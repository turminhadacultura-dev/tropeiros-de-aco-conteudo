import json
from pathlib import Path


ROOT = Path(__file__).resolve().parents[2]
GAME = ROOT / "Tropeiros de Aço"
OUT = ROOT / "Conteúdo" / "documentos" / "Roteiro de narração - Tropeiros de Aço.md"


def read_json(path: Path) -> dict:
    return json.loads(path.read_text(encoding="utf-8-sig"))


def section(lines: list[str], heading: str, body: str) -> None:
    if not body:
        return
    lines.extend([f"#### {heading}", "", body.strip(), ""])


lines = [
    "# Roteiro de narração — Tropeiros de Aço",
    "",
    "Textos extraídos dos arquivos usados pelo jogo. Os trechos entre colchetes são indicações de tela e não precisam ser narrados. `{pista}` é substituído pela pista encontrada durante a partida.",
    "",
    "## Abertura",
    "",
]

story = read_json(GAME / "data" / "historia.json")
folha = story.get("folha_rota", {})
lines.append(f"### {folha.get('titulo', '')}")
lines.append("")
lines.append(f"*{folha.get('subtitulo', '')}*")
lines.append("")
for label, value in folha.get("campos", []):
    lines.append(f"**{label}:** {value}")
lines.extend(["", folha.get("caminho", ""), "", "**Instruções ao portador**", ""])
for i, text in enumerate(folha.get("instrucoes", []), 1):
    lines.append(f"{i}. {text}")
lines.extend(["", "**Observações do capitão**", "", folha.get("observacoes", ""), "", folha.get("assinatura", ""), ""])
section(lines, "Carta de Joaquim", story.get("carta", {}).get("texto", ""))

fase_files = [GAME / "data" / "historia.json"] + sorted(
    (GAME / "data").glob("historia_fase*.json"),
    key=lambda p: int(p.stem.replace("historia_fase", "")),
)

for path in fase_files:
    data = read_json(path)
    phase_num = data.get("fase", 1)
    lines.extend([f"## Fase {phase_num} — {data.get('titulo', 'Caminho de Viamão')}", ""])
    if data.get("epoca"):
        lines.append(f"**Época mostrada no jogo:** {data['epoca']}.")
        lines.append("")

    camps = data.get("acampamentos", [])
    if not camps and phase_num == 1:
        camps = story.get("acampamentos", [])

    for camp in camps:
        lines.extend([f"### {camp.get('id', '')}. {camp.get('title', camp.get('titulo', ''))}", ""])
        section(lines, "Texto de abertura", camp.get("narration", ""))
        challenge = camp.get("challenge", {})
        if challenge:
            section(lines, "Desafio", "**" + challenge.get("title", "") + "**\n\n" + challenge.get("instruction", ""))
        section(lines, "Conclusão", camp.get("completion_text", ""))
        reward = camp.get("reward", {})
        if reward.get("badge"):
            badge = reward["badge"]
            section(lines, "Conquista", badge.get("title", ""))
        page = reward.get("educational_page", {})
        if page:
            section(lines, "Página educativa", f"**{page.get('title', '')}**\n\n{page.get('text', '')}")
        unlock = reward.get("story_unlock", {})
        if unlock:
            section(lines, "História desbloqueada", f"**{unlock.get('title', '')}**\n\n{unlock.get('text', '')}")
        journal = camp.get("diario", {})
        if journal:
            section(lines, "Diário de Joaquim", f"**{journal.get('titulo', '')}**\n\n{journal.get('texto', '')}")

    for item in data.get("bordo", story.get("bordo", []) if phase_num == 1 else []):
        section(lines, item.get("titulo", "Registro de bordo"), item.get("texto", ""))

    for rumor in data.get("rumores", []):
        section(lines, "Boato de tropeiro", rumor)

    for key, label in (("resgate", "Resgate"), ("final_completion", "Final da fase")):
        ending = data.get(key, {})
        if ending:
            section(lines, ending.get("titulo", ending.get("title", label)), ending.get("texto", ending.get("message", "")))

if story.get("resgate"):
    ending = story["resgate"]
    section(lines, "Resgate de Joaquim", f"**{ending.get('titulo', '')}**\n\n{ending.get('texto', '')}\n\n[Objetivo] {ending.get('objetivo', '')}")
if story.get("final_completion"):
    ending = story["final_completion"]
    section(lines, ending.get("title", "Final"), ending.get("message", ""))

source = (GAME / "scripts" / "main.gd").read_text(encoding="utf-8")
start = source.find("const CENAS_FINAL_SECRETO := [")
if start >= 0:
    end = source.find("\nvar save_path", start)
    block = source[start:end]
    lines.extend(["## Final secreto", ""])
    import re
    for title, text, speaker, speech in re.findall(
        r'\{"titulo":\s*"([^"]*)",\s*"texto":\s*(?:"((?:[^"\\]|\\.)*)"|CARTA_JOAQUIM)(?:,\s*"fala_titulo":\s*"([^"]*)",\s*"fala":\s*"((?:[^"\\]|\\.)*)")?\}',
        block,
        re.S,
    ):
        spoken = json.loads('"' + text + '"') if text else ""
        said = json.loads('"' + speech + '"') if speech else ""
        section(lines, title, (spoken + (f"\n\n**{speaker}:** {said}" if speaker else "")).strip())

OUT.write_text("\n".join(lines).rstrip() + "\n", encoding="utf-8")
print(f"Criado: {OUT}")
print(f"Caracteres: {OUT.stat().st_size:,}")
