import bpy,math
from mathutils import Vector
from pathlib import Path
s=bpy.context.scene
s.cycles.samples=4;s.render.resolution_x=600;s.render.resolution_y=520
for frame,name,pos in [(9,'Frente',(0,-6,1.32)),(18,'Perfil',(6,-.24,1.35)),(27,'Costas',(0,6,1.4)),(4,'TresQuartos',(3.8,-6,2.18))]:
 s.frame_set(frame);c=s.camera;c.location=pos;c.rotation_euler=(Vector((0,-.25,1.13))-c.location).to_track_quat('-Z','Y').to_euler();c.data.ortho_scale=3.62 if name=='Perfil' else 3.15
 s.render.filepath='//'+name+'-V5.png';bpy.ops.render.render(write_still=True)
