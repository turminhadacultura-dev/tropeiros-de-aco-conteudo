import bpy
s=bpy.context.scene
def bottom(o):return min((o.matrix_world@v.co).z for v in o.data.vertices)
feet=[o for o in s.objects if o.name.startswith('Sola arredondada')]
cane=bpy.data.objects['Cajado'] if 'Cajado' in bpy.data.objects else next(o for o in s.objects if o.name.lower().startswith('cajado'))
def pose():return [v for o in s.objects if o.type=='EMPTY' for row in o.matrix_world for v in row]
s.frame_set(1);p=pose()
h=[]
for i in range(1,33):
 s.frame_set(i);h.append([min(bottom(o) for o in feet),bottom(cane)])
s.frame_set(33)
print('Ciclo',max(abs(a-b) for a,b in zip(p,pose())),'Solas',min(x for x,y in h),max(x for x,y in h),'Cajado',min(y for x,y in h),max(y for x,y in h))
