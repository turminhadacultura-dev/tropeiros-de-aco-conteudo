import bpy
from pathlib import Path
s=bpy.context.scene
d=Path(bpy.data.filepath).parent
grupos=sorted([c for c in s.collection.children if c.name[:2] in ['01','02','03','04','05','06','07','08']],key=lambda c:c.name)
for c in grupos:
 for o in c.objects:o.hide_set(True)
i=0
def mostrar():
 global i
 c=grupos[i]
 for o in c.objects:o.hide_set(False)
 bpy.context.workspace.status_text_set(c.name)
 i+=1
 if i<len(grupos):return 3.0
 bpy.context.workspace.status_text_set(None)
 with bpy.context.temp_override(window=bpy.context.window_manager.windows[0]):
  bpy.ops.screen.animation_play()
  (d/'janela-V5-revista.txt').write_text(str(bpy.context.screen.is_animation_playing))
bpy.app.timers.register(mostrar,first_interval=1)




