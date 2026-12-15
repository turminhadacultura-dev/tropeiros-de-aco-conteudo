import bpy
from mathutils import Vector
s=bpy.context.scene;s.cycles.samples=3;s.render.resolution_x=460;s.render.resolution_y=560
for name,pos in [('Frente',(0,-6,1.12)),('Perfil',(-6,0,1.12)),('Costas',(0,6,1.12))]:
 c=s.camera;c.location=pos;c.rotation_euler=(Vector((0,0,.925))-c.location).to_track_quat('-Z','Y').to_euler();c.data.ortho_scale=2.04
 s.render.filepath='//'+name+'-V5.png';bpy.ops.render.render(write_still=True)

