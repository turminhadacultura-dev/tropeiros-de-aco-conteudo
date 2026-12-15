import bpy
from mathutils import Vector as V
s=bpy.context.scene
p=bpy.data.objects['Palma fechada']
arm=min([o for o in s.objects if o.name.startswith('braco_')],key=lambda o:o.location.x)
dist=[]
for i in range(1,33):
 s.frame_set(i)
 q=arm.matrix_world@V((-.266,-.325,-.135))
 dist.append((q-p.matrix_world.translation).length)
print('PULSO',max(dist),flush=True);assert max(dist)<.02
s.render.resolution_x=480;s.render.resolution_y=420;s.cycles.samples=5
for name,obj,i in [('Pega',p,12),('Livre',bpy.data.objects['Palma aberta'],25)]:
 s.frame_set(i)
 c=s.camera;t=obj.matrix_world.translation;c.location=t+V((.55,-2,.44));c.rotation_euler=(t-c.location).to_track_quat('-Z','Y').to_euler();c.data.ortho_scale=.41
 s.render.filepath='//'+name+'-V5.png';bpy.ops.render.render(write_still=True)

