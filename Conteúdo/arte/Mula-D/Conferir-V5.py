import bpy
s=bpy.context.scene
hooves=[o for o in s.objects if o.name.startswith('casco')]
def verts(o):return [o.matrix_world@v.co for v in o.data.vertices]
def sample():
 g=bpy.context.evaluated_depsgraph_get()
 return verts(bpy.data.objects['Corpo contínuo'].evaluated_get(g))+[p for o in hooves for p in verts(o)]
s.frame_set(1);a=sample();h=[]
for f in range(1,33):
 s.frame_set(f)
 h.append([min(p.z for p in verts(o))-bpy.data.objects['Plane'].location.z for o in hooves])
s.frame_set(33);b=sample()
print('erro de ciclo',max((x-y).length for x,y in zip(a,b)),'altura minima',min(map(min,h)),'apoios',min(sum(x<.005 for x in v) for v in h),'altura máxima',max(map(max,h)))

