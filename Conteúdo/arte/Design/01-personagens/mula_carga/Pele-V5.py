# V5: superfície contínua e articulações
import numpy as np
bpy.context.view_layer.update()
parts=[]
for o in list(S.objects):
 n=o.name.split('.')[0]
 if n in ['tronco','pescoco','perna','joelho','canela','boleto']:parts.append(o)
 if n in ['Pinceladas tronco','Pinceladas pescoco']:bpy.data.objects.remove(o,do_unlink=True)
bpy.ops.object.select_all(action='DESELECT')
for o in parts:o.select_set(True)
bpy.context.view_layer.objects.active=O['tronco']
bpy.ops.object.join()
skin=bpy.context.object
skin.name='Corpo contínuo'
bpy.ops.object.transform_apply(location=True,rotation=True,scale=True)
skin.data.remesh_voxel_size=.016
bpy.ops.object.voxel_remesh()
def mod(typ,**kw):
 m=skin.modifiers.new(typ,typ)
 for a,b in kw.items():setattr(m,a,b)
 bpy.ops.object.modifier_apply(modifier=m.name)
mod('SMOOTH',factor=.78,iterations=9)
mod('DECIMATE',ratio=.19)
mod('SMOOTH',factor=.41,iterations=2)
for p in skin.data.polygons:p.use_smooth=True
skin.data.materials.clear()
coat=hair.copy();coat.name='Castanho • pincel e sombras';skin.data.materials.append(coat)
nt=coat.node_tree; bs=next(n for n in nt.nodes if n.type=='BSDF_PRINCIPLED')
tint=nt.nodes.new('ShaderNodeVertexColor');tint.layer_name='Pelagem';tint.location=(-720,585)
mix=nt.nodes.new('ShaderNodeMixRGB');mix.blend_type='MULTIPLY';mix.inputs[0].default_value=1;mix.location=(-335,415)
nt.links.new(bs.inputs['Base Color'].links[0].from_socket,mix.inputs[1]);nt.links.new(tint.outputs['Color'],mix.inputs[2]);nt.links.new(mix.outputs[0],bs.inputs['Base Color'])
col=skin.data.color_attributes.new(name='Pelagem',type='FLOAT_COLOR',domain='POINT')
def smooth(a,b,x):
 t=max(0,min(1,(x-a)/(b-a)));return t*t*(3-2*t)
for j,v in enumerate(skin.data.vertices):
 x,y,z=v.co
 f=smooth(.32,.73,z+.016*sin(43*y+27*x))
 k=(.19+.89*f)*(.88+.23*sin(y*5+z*3)+.14*cos(z*21+5*y))*(.94+.12*random.random())
 belly=.75*smooth(.92,.66,z)*smooth(.52,.16,abs(y))
 col.data[j].color=(k+belly,k*(.8+.23*f)+belly*1.7,k+belly*2.2,1)
skin['etapa']=0
part='neck'
# Mechas curtas alternadas e debrum do cabresto
for s in [-1,1]:
 for j in range(13):
  t=j/13
  line('Costura da face',tan,[H(s*(.191-.04*q),.135+.12*q,-.06) for q in [t,t+.041]],.0018,2,4)
 for j in range(32):
  a=j/32;p=V((s*(.03+random.random()*.03),-1.20+.61*a,1.93-.46*a))
  line('crina',black if j%2 else dark,[p-V((0,.025,.073)),p,p+V((s*.009,.025+random.random()*.05,.079+random.random()*.038))],[.018,.015,.0006],k=5)
# Carga de lona com dobras e compressão sob as tiras
part='load'
for o in list(S.objects):
 if o.name.split('.')[0] in ['fardo','Pinceladas fardo','Cinta','x_cangalha']:bpy.data.objects.remove(o,do_unlink=True)
def bundle(y,a,extra=0):
 q=(y+.018)/.369
 r=max(.02,1-abs(q)**4)**.27
 r*=1-.068*sum(math.exp(-((y-h)/.033)**2) for h in [-.162,.122])
 r+=.016*cos(8*a+10*y)+.024*sin(a*5-y*16)+extra
 return V((.318*r*powr(cos(a),.8),y,1.651+.198*r*powr(sin(a),.85)))
ys=[-.386+i*.736/38 for i in range(39)]
bag5=rings('Fardo de lona',M['lona_bruaca'],[[bundle(y,i*pi/16) for i in range(32)] for y in ys],4)
for p in bag5.data.polygons:p.use_smooth=True
for h in [-.162,.122]:
 rows=[]
 for j in range(39):
  a=-.21+j*(pi+.42)/38
  rows.append([bundle(h+y,a,e) for y,e in [(-.024,.014),(.024,.014),(.024,.055),(-.024,.055)]])
 rings('Tiras do fardo',strap,rows,4)
 for s in [-1,1]:
  p=bundle(h,-.21 if s==1 else pi+.21,.036)
  line('Amarra',strap,[p,(s*.335,h,1.445),(s*.40,h,1.368)],.022,4)
for a in [.39,pi-.39]:
 line('Bainha do fardo',tan,[bundle(y,a,.01) for y in ys],.0045,4)
for s in [-1,1]:
 for k in range(2):
  x=s*(.315-.014*k)
  line('Faixa tecida',tan,[V((x,.425+.112*cos(j*pi/16),1.66+.112*sin(j*pi/16))) for j in range(33)],.003,4)
# Ferragens da sela e detalhes de desgaste
for s in [-1,1]:
 for j in range(30):
  y=-.244+j*.0165
  def stitch(t):return V((s*(.674-.108*(.052+.04*(t/.26)**4)),t,1.182+.04*(t/.26)**4))
  line('Linha encerada',tan,[stitch(y),stitch(y+.008)],.0022,3,4)
for o in S.objects:
 if o.name.startswith('Plane'):o.data.materials[0]=pigment('Fundo de linho',(.58,.455,.31))

part='root'
rings('Correia do peito',strap,[[V((dx,y+dy,z)) for dx,dy in [(-.036,0),(.036,0),(.036,-.018),(-.036,-.018)]] for y,z in [(-1.011,1.04),(-.986,.948),(-.942,.868),(-.864,.788),(-.76,.736),(-.58,.706),(-.25,.671)]],2)
oval('Roseta central',gold,(0,-1.034,1.017),(.038,.01,.035),2)
for o in S.objects:
 n=o.name.split('.')[0]
 if n in ['Fivela','Lingueta','Rebite','Correia de couro','Vivo','Pesponto','Linha encerada']:
  for v in o.data.vertices:
   x,y,z=v.co
   if n in ['Fivela','Lingueta']:d=.019
   elif n=='Rebite':d=.011
   elif n=='Correia de couro':d=.012 if z<1.38 else .006
   else:d=.006
   v.co.x-=math.copysign(d,x)
 if n in ['olho','Pálpebra','Sobrancelha']:
  for v in o.data.vertices:
   x,y,z=v.co;v.co.y-=.012+.52*(abs(x)-.16);v.co.x-=math.copysign(.008,x)
 if n=='Rédea':
  for v in o.data.vertices:
   x,y,z=v.co
   v.co.x+=math.copysign(.044*sin(pi*max(0,min(1,(y+1.45)/.77))),x)
 if n in ['orelha','orelha_dentro']:
  for v in o.data.vertices:
   x,y,z=v.co;v.co.x+=math.copysign(.025*sin(pi*max(0,min(1,(z-1.89)/.42))),x)
 if n=='focinho':
  for p in o.data.polygons:p.use_smooth=True
 if n=='manta':o.data.materials[0]=pigment('Manta de lã',(.075,.034,.014))
# Textura da trama em escala fina
for m in [M['pelego_azul'],M['lona_bruaca']]:
 nt=m.node_tree;bs=next(n for n in nt.nodes if n.type=='BSDF_PRINCIPLED')
 tex=nt.nodes.new('ShaderNodeTexCoord');tex.location=(-1300,-870)
 wave=nt.nodes.new('ShaderNodeTexWave');wave.location=(-980,-865);wave.inputs['Scale'].default_value=67;wave.inputs['Distortion'].default_value=.7
 nt.links.new(tex.outputs['Object'],wave.inputs[0])
 b=nt.nodes.new('ShaderNodeBump');b.location=(-270,-840);b.inputs['Distance'].default_value=.002;b.inputs['Strength'].default_value=.4
 nt.links.new(wave.outputs[0],b.inputs['Height']);nt.links.new(bs.inputs['Normal'].links[0].from_socket,b.inputs['Normal']);nt.links.new(b.outputs[0],bs.inputs['Normal'])

part='neck'
for s in (-1,1):
 p=H(.159*s,.128,.064)
 o=oval('Órbita',hair,p+V((-.029*s,.001,-.007)),(.048,.085,.07))
 for face in o.data.polygons:face.use_smooth=True
for o in S.objects:
 if o.name.split('.')[0] in ['olho','Pálpebra','Sobrancelha']:
  for v in o.data.vertices:v.co.x-=math.copysign(.004,v.co.x)
 if o.name.startswith('orelha_dentro'):
  for v in o.data.vertices:
   x,y,z=v.co;v.co.y+=.002

