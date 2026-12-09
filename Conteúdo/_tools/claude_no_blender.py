# Claude no Blender — uma caixa de texto na barra lateral do Blender (N > Claude)
# que manda o pedido para o Claude Code (claude -p). O Claude age na cena pelo
# servidor MCP do Blender (o mesmo add-on "Blender MCP", que precisa estar com o
# servidor ligado). Usa a assinatura do Claude Code: nao precisa de chave de API.
#
# A conversa continua entre um pedido e outro (--resume); "Nova conversa" zera.
# O texto completo fica no Editor de Texto, no bloco "Claude - conversa".

bl_info = {
    "name": "Claude no Blender",
    "author": "Tropeiros de Aco",
    "version": (1, 0, 0),
    "blender": (4, 2, 0),
    "location": "Vista 3D > Barra lateral (N) > Claude",
    "description": "Conversa com o Claude Code dentro da janela do Blender",
    "category": "Interface",
}

import glob
import json
import os
import queue
import shutil
import subprocess
import textwrap
import threading

import bpy

TEXTO_CONVERSA = "Claude - conversa"
MCP_CONFIG = {"mcpServers": {"blender": {"command": "uvx", "args": ["blender-mcp"]}}}
INSTRUCOES = (
    "Voce esta sendo chamado de dentro do Blender, por uma caixa de texto. "
    "Aja na cena aberta usando as ferramentas mcp__blender. Responda em portugues "
    "do Brasil, curto: o painel mostra poucas linhas."
)

# Estado da execucao (fora do bpy, para a thread poder escrever).
_estado = {
    "proc": None,
    "fila": queue.Queue(),
    "sessao": None,
    "linhas": [],      # o que o painel mostra (ultima resposta)
    "rodando": False,
}


# ---------------------------------------------------------------- utilidades

def _achar_claude():
    prefs = bpy.context.preferences.addons.get(__name__)
    if prefs and prefs.preferences.caminho_claude and os.path.isfile(prefs.preferences.caminho_claude):
        return prefs.preferences.caminho_claude
    achado = shutil.which("claude")
    if achado:
        return achado
    local = os.environ.get("LOCALAPPDATA", "")
    candidatos = glob.glob(os.path.join(local, "Microsoft", "WinGet", "Packages", "Anthropic.ClaudeCode*", "claude.exe"))
    candidatos += glob.glob(os.path.join(os.path.expanduser("~"), ".local", "bin", "claude*"))
    return candidatos[0] if candidatos else None


def _achar_uvx():
    achado = shutil.which("uvx")
    if achado:
        return achado
    candidatos = glob.glob(os.path.join(os.environ.get("APPDATA", ""), "Python", "Python*", "Scripts", "uvx.exe"))
    candidatos += glob.glob(os.path.join(os.path.expanduser("~"), ".local", "bin", "uvx*"))
    return candidatos[0] if candidatos else "uvx"


def _texto_conversa():
    txt = bpy.data.texts.get(TEXTO_CONVERSA)
    if txt is None:
        txt = bpy.data.texts.new(TEXTO_CONVERSA)
    return txt


def _anotar(linha, no_painel=True):
    _texto_conversa().write(linha + "\n")
    if no_painel:
        _estado["linhas"].append(linha)


def _redesenhar():
    wm = bpy.context.window_manager
    if not wm:
        return
    for janela in wm.windows:
        for area in janela.screen.areas:
            if area.type in {"VIEW_3D", "TEXT_EDITOR"}:
                area.tag_redraw()


# ---------------------------------------------------------------- execucao

def _ler_saida(proc, fila):
    for bruta in proc.stdout:
        bruta = bruta.strip()
        if bruta:
            fila.put(("json", bruta))
    erro = proc.stderr.read()
    proc.wait()
    fila.put(("fim", (proc.returncode, erro)))


def _tratar_evento(ev):
    tipo = ev.get("type")
    if tipo == "system" and ev.get("subtype") == "init":
        _estado["sessao"] = ev.get("session_id") or _estado["sessao"]
    elif tipo == "assistant":
        for bloco in ev.get("message", {}).get("content", []):
            if bloco.get("type") == "text" and bloco.get("text", "").strip():
                for linha in bloco["text"].replace("**", "").replace("`", "").strip().splitlines():
                    _anotar(linha)
            elif bloco.get("type") == "tool_use":
                nome = bloco.get("name", "").replace("mcp__blender__", "")
                _anotar("  [" + nome + "]")
                if bloco.get("name", "").endswith("execute_blender_code"):
                    codigo = bloco.get("input", {}).get("code", "")
                    _texto_conversa().write(textwrap.indent(codigo, "      ") + "\n")
    elif tipo == "result":
        _estado["sessao"] = ev.get("session_id") or _estado["sessao"]
        custo = ev.get("total_cost_usd")
        if ev.get("is_error"):
            _anotar("(erro: " + str(ev.get("result") or ev.get("subtype")) + ")")
        if custo is not None:
            _anotar("— pronto (%.1f s)" % (ev.get("duration_ms", 0) / 1000.0), no_painel=True)


def _vigiar():
    fila = _estado["fila"]
    mudou = False
    while True:
        try:
            tipo, dado = fila.get_nowait()
        except queue.Empty:
            break
        mudou = True
        if tipo == "json":
            try:
                _tratar_evento(json.loads(dado))
            except json.JSONDecodeError:
                _anotar(dado)
        elif tipo == "fim":
            codigo, erro = dado
            if codigo not in (0, None) and erro.strip():
                _anotar("(o claude saiu com erro %s)" % codigo)
                for linha in erro.strip().splitlines()[-6:]:
                    _anotar("  " + linha)
            _estado["rodando"] = False
            _estado["proc"] = None
    if mudou:
        _redesenhar()
    return 0.25 if _estado["rodando"] or not fila.empty() else None


def _cwd_do_arquivo():
    if bpy.data.filepath:
        return os.path.dirname(bpy.data.filepath)
    return os.path.expanduser("~")


# ---------------------------------------------------------------- operadores

class CLAUDE_OT_enviar(bpy.types.Operator):
    bl_idname = "claude.enviar"
    bl_label = "Enviar"
    bl_description = "Manda o pedido para o Claude"

    def execute(self, context):
        wm = context.window_manager
        pedido = wm.claude_pedido.strip()
        if not pedido:
            self.report({"WARNING"}, "Escreva um pedido primeiro")
            return {"CANCELLED"}
        if _estado["rodando"]:
            self.report({"WARNING"}, "O Claude ainda esta trabalhando")
            return {"CANCELLED"}
        claude = _achar_claude()
        if not claude:
            self.report({"ERROR"}, "Nao achei o claude.exe (configure nas preferencias do add-on)")
            return {"CANCELLED"}

        config = json.loads(json.dumps(MCP_CONFIG))
        config["mcpServers"]["blender"]["command"] = _achar_uvx()
        cmd = [
            claude, "-p",
            "--output-format", "stream-json", "--verbose",
            "--strict-mcp-config", "--mcp-config", json.dumps(config),
            "--allowedTools", "mcp__blender", "Read", "Glob", "Grep",
            "--append-system-prompt", INSTRUCOES,
        ]
        if _estado["sessao"]:
            cmd += ["--resume", _estado["sessao"]]

        _estado["linhas"] = []
        _anotar("")
        _anotar("> " + pedido)
        flags = getattr(subprocess, "CREATE_NO_WINDOW", 0)
        try:
            proc = subprocess.Popen(
                cmd, cwd=_cwd_do_arquivo(),
                stdin=subprocess.PIPE, stdout=subprocess.PIPE, stderr=subprocess.PIPE,
                encoding="utf-8", errors="replace", creationflags=flags,
            )
        except OSError as erro:
            self.report({"ERROR"}, "Nao consegui abrir o claude: %s" % erro)
            return {"CANCELLED"}
        proc.stdin.write(pedido)
        proc.stdin.close()

        _estado["proc"] = proc
        _estado["rodando"] = True
        threading.Thread(target=_ler_saida, args=(proc, _estado["fila"]), daemon=True).start()
        if not bpy.app.timers.is_registered(_vigiar):
            bpy.app.timers.register(_vigiar, first_interval=0.25)
        wm.claude_pedido = ""
        return {"FINISHED"}


class CLAUDE_OT_parar(bpy.types.Operator):
    bl_idname = "claude.parar"
    bl_label = "Parar"
    bl_description = "Interrompe o Claude"

    def execute(self, context):
        proc = _estado["proc"]
        if proc and proc.poll() is None:
            proc.terminate()
            _anotar("(interrompido)")
        return {"FINISHED"}


class CLAUDE_OT_nova(bpy.types.Operator):
    bl_idname = "claude.nova_conversa"
    bl_label = "Nova conversa"
    bl_description = "Esquece a conversa atual e comeca outra"

    def execute(self, context):
        _estado["sessao"] = None
        _estado["linhas"] = []
        _anotar("\n===== nova conversa =====", no_painel=False)
        return {"FINISHED"}


class CLAUDE_OT_ver_tudo(bpy.types.Operator):
    bl_idname = "claude.ver_tudo"
    bl_label = "Ver conversa inteira"
    bl_description = "Abre a conversa (e o codigo que o Claude rodou) no Editor de Texto"

    def execute(self, context):
        txt = _texto_conversa()
        for area in context.screen.areas:
            if area.type == "TEXT_EDITOR":
                area.spaces.active.text = txt
                return {"FINISHED"}
        bpy.ops.wm.window_new()
        nova = context.window_manager.windows[-1]
        area = nova.screen.areas[0]
        area.type = "TEXT_EDITOR"
        area.spaces.active.text = txt
        return {"FINISHED"}


# ---------------------------------------------------------------- interface

class CLAUDE_PT_painel(bpy.types.Panel):
    bl_label = "Claude"
    bl_space_type = "VIEW_3D"
    bl_region_type = "UI"
    bl_category = "Claude"

    def draw(self, context):
        layout = self.layout
        wm = context.window_manager

        col = layout.column(align=True)
        col.prop(wm, "claude_pedido", text="")
        linha = col.row(align=True)
        if _estado["rodando"]:
            linha.operator("claude.parar", icon="CANCEL")
        else:
            linha.operator("claude.enviar", icon="PLAY")
        linha.operator("claude.nova_conversa", text="", icon="FILE_NEW")
        linha.operator("claude.ver_tudo", text="", icon="TEXT")

        if _estado["rodando"]:
            layout.label(text="Pensando...", icon="TIME")

        caixa = layout.box().column(align=True)
        largura = max(20, int(context.region.width / 7.5))
        linhas = []
        for linha_txt in _estado["linhas"][-40:]:
            linhas += textwrap.wrap(linha_txt, largura) or [""]
        for linha_txt in linhas[-30:]:
            caixa.label(text=linha_txt)
        if not linhas:
            caixa.label(text="Escreva um pedido e clique em Enviar.")


class CLAUDE_Preferencias(bpy.types.AddonPreferences):
    bl_idname = __name__

    caminho_claude: bpy.props.StringProperty(
        name="claude.exe", subtype="FILE_PATH",
        description="Deixe vazio para achar sozinho",
    )

    def draw(self, context):
        self.layout.prop(self, "caminho_claude")
        self.layout.label(text="Achado agora: " + str(_achar_claude()))


CLASSES = (
    CLAUDE_OT_enviar, CLAUDE_OT_parar, CLAUDE_OT_nova, CLAUDE_OT_ver_tudo,
    CLAUDE_PT_painel, CLAUDE_Preferencias,
)


def register():
    for cls in CLASSES:
        bpy.utils.register_class(cls)
    bpy.types.WindowManager.claude_pedido = bpy.props.StringProperty(
        name="Pedido", description="O que voce quer que o Claude faca na cena",
    )


def unregister():
    proc = _estado["proc"]
    if proc and proc.poll() is None:
        proc.terminate()
    if bpy.app.timers.is_registered(_vigiar):
        bpy.app.timers.unregister(_vigiar)
    del bpy.types.WindowManager.claude_pedido
    for cls in reversed(CLASSES):
        bpy.utils.unregister_class(cls)


if __name__ == "__main__":
    register()
