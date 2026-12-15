# Pesos suaves de pescoço, espáduas e jarretes.
bpy.context.view_layer.update()
arm=bpy.data.armatures.new('Estrutura da mula')
ctrl=bpy.data.objects.new('Esqueleto da mula',arm);rig.objects.link(ctrl)
bpy.context.view_layer.objects.active=ctrl
ctrl.select_set(True)
targets=[root,neck]+[a for leg in legs for a in leg]
bpy.ops.object.mode_set(mode='EDIT')
for a in targets:
 bone=arm.edit_bones.new(a.name);bone.head=a.matrix_world.translation;bone.tail=bone.head+V((0,.095,0))
bpy.ops.object.mode_set(mode='OBJECT')
groups={}
for a in targets:
 pb=ctrl.pose.bones[a.name]
 con=pb.constraints.new('COPY_TRANSFORMS');con.target=a
 groups[a.name]=skin.vertex_groups.new(name=a.name)
for v in skin.data.vertices:
 x,y,z=v.co
 leg=legs[int(x<0)+2*int(y>0)]
 near=smooth(.15,.4,abs(y))
 wl=smooth(1.23,.69,z)*near*smooth(.01,.115,abs(x))
 wn=smooth(.67,1.09,-y+.70*(z-1.22))*(1-wl)
 low=smooth(.568,.397,z);foot=smooth(.186,.109,z)
 for a,wt in [(root,1-wn-wl),(neck,wn),(leg[0],wl*(1-low)),(leg[1],wl*low*(1-foot)),(leg[2],wl*foot)]:
  if wt>.00001:groups[a.name].add([v.index],wt,'REPLACE')
md=skin.modifiers.new('Passada','ARMATURE');md.object=ctrl
ctrl.hide_set(True)
bpy.ops.object.select_all(action='DESELECT')

