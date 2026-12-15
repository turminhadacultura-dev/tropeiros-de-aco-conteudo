import bpy
from pathlib import Path
d=Path(bpy.data.filepath).parent
groups=[['tronco','pescoco'],['perna','canela','casco','boleto','joelho'],['cabeca','focinho','orelha','orelha_dentro','orelha_borda'],['olho','brilho','topete','crina','estrela','boca','narina','sabugo','vassoura']]
objects=[o for o in bpy.context.scene.objects if o.name!='Plane' and o.type in {'MESH','CURVE'}]
def stage(o):
 if o.name=='Corpo contínuo':return 0
 if o.name.startswith('Órbita'):return 2
 if o.name.startswith(('Pálpebra','Pinceladas cabeca')):return 3
 if o.name.startswith(('Sobrancelha','Rédea','Argola','Bordado')):return 4
 for i,g in enumerate(groups):
  if o.name.split('.')[0] in g:return i
 return int(o.users_collection[0].name[:2])+2
for o in objects:o.hide_set(True)
i=0
def step():
 global i
 for o in objects:
  if stage(o)==i:o.hide_set(False)
 bpy.context.workspace.status_text_set(['Corpo e musculatura','Cascos','Cabeça e orelhas','Crina e cauda','Arreios e cangalha','Bruacas de couro','Fardo e manta'][i])
 (d/'janela-V5.txt').write_text(str(i))
 i+=1
 if i<7:return 3.0
 bpy.context.workspace.status_text_set(None)
 if bpy.context.scene.frame_end==32:
  with bpy.context.temp_override(window=bpy.context.window_manager.windows[0]):
   bpy.ops.screen.animation_play()
   (d/'janela-V5.txt').write_text(str(bpy.context.screen.is_animation_playing))
bpy.app.timers.register(step,first_interval=1)




