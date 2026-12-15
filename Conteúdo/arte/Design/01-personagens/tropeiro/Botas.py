import bpy,math
from mathutils import Vector as V
s=bpy.context.scene
errors=[]
for i in range(1,33):
 s.frame_set(i)
 dg=bpy.context.evaluated_depsgraph_get()
 for o in s.objects:
  if o.name.startswith('Calça'):
   ev=o.evaluated_get(dg);h=next(m for m in o.modifiers if m.type=='HOOK');mat=h.object.matrix_world@h.matrix_inverse
   errors.extend((ev.matrix_world@ev.data.vertices[j].co-mat@o.data.vertices[j].co).length for j in range(60))
print("DESVIO",max(errors),flush=True)
s.render.resolution_x=520;s.render.resolution_y=360;s.cycles.samples=4
for name,pos,i in [('Perfil',(5,-.6,1.45),12),('Frente',(0,-5,1.5),12),('Apoio',(-5,-1,1.1),28)]:
 s.frame_set(i);c=s.camera;c.location=pos;c.rotation_euler=(V((0,0,.268))-c.location).to_track_quat('-Z','Y').to_euler();c.data.ortho_scale=.84
 s.render.filepath='//Bota-'+name+'.png';bpy.ops.render.render(write_still=True)

