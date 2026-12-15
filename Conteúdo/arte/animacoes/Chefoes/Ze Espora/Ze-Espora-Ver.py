# Renderiza vistas do Zé Espora.  blender -b X.blend --python Ze-Espora-Ver.py -- saida.png [acao] [quadros,separados,por,virgula] [vistas]
import bpy, sys, math
from mathutils import Vector as V
from pathlib import Path
a = sys.argv[sys.argv.index('--') + 1:]
saida = Path(a[0]); acao = a[1] if len(a) > 1 and a[1] != '-' else None
quadros = [int(x) for x in a[2].split(',')] if len(a) > 2 else [1]
vistas = a[3].split(',') if len(a) > 3 else ['3q']
S = bpy.context.scene
cam = next(o for o in bpy.data.objects if o.type == 'CAMERA')
S.camera = cam
for o in bpy.data.objects:
    if o.type in ('LIGHT', 'CAMERA'):
        o.hide_set(False); o.hide_render = False
    if o.name == 'Plane':
        o.hide_set(False); o.hide_render = False
arm = next(o for o in bpy.data.objects if o.type == 'ARMATURE')
if acao:
    arm.animation_data_create(); arm.animation_data.action = bpy.data.actions[acao]
POS = {'3q': (2.4, -6, 1.54), 'frente': (0, -6.5, 1.3), 'lado': (6.5, 0, 1.3), 'costas': (-2.4, 6, 1.54), 'lado2': (-6.5, 0, 1.3)}
S.render.engine = 'CYCLES'; S.cycles.samples = 6; S.cycles.use_denoising = False
S.render.resolution_x = 420; S.render.resolution_y = 520
S.render.image_settings.file_format = 'PNG'
pasta = saida.parent / '_quadros'; pasta.mkdir(exist_ok=True)
arqs = []
for q in quadros:
    S.frame_set(q)
    for v in vistas:
        alvo = V((0, 0, .93)); cam.data.ortho_scale = 2.18
        if v.startswith('rosto'):
            cam.data.ortho_scale = .95; alvo = V((0, 0, 1.3))
            cam.location = {'rosto': (0, -6.5, 1.3), 'rosto3q': (3.4, -5.5, 1.5), 'rostolado': (6.5, 0, 1.3)}[v]
        else:
            cam.location = POS[v]
        cam.rotation_euler = (alvo - cam.location).to_track_quat('-Z', 'Y').to_euler()
        f = pasta / f'{saida.stem}_{q}_{v}.png'
        S.render.filepath = str(f)
        bpy.ops.render.render(write_still=True)
        arqs.append(str(f))
print('ARQS', '|'.join(arqs))
