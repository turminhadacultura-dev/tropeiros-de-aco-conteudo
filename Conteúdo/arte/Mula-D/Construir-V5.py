import bpy, math
from math import sin,cos,pi
from mathutils import Vector
from pathlib import Path
D=Path(bpy.data.filepath).parent
S=bpy.context.scene
S.frame_start=1;S.frame_end=32;S.render.fps=24
O=bpy.data.objects
def surface(m,c,scale,grain,depth):
 t=m.node_tree
 bs=next(n for n in t.nodes if n.type=='BSDF_PRINCIPLED')
 def node(typ,x,y):
  a=t.nodes.new('ShaderNode'+typ);a.location=(x,y);return a
 def link(a,b):t.links.new(a,b)
 v=node('TexCoord',-1400,-350);mapn=node('VectorMath',-1200,-350);mapn.operation='MULTIPLY';mapn.inputs[1].default_value=grain;link(v.outputs['Object'],mapn.inputs[0])
 noise=node('TexNoise',-950,-350);noise.inputs['Scale'].default_value=scale;noise.inputs['Detail'].default_value=3.5;link(mapn.outputs[0],noise.inputs[0])
 ramp=node('ValToRGB',-700,-350);link(noise.outputs[0],ramp.inputs[0])
 for e,pos,k in zip(ramp.color_ramp.elements,[.25,.75],[.65,1.35]):e.position=pos;e.color=(*[x*k for x in c],1)
 link(ramp.outputs[0],bs.inputs['Base Color'])
 bump=node('Bump',-400,-510);link(noise.outputs[0],bump.inputs['Height']);bump.inputs['Strength'].default_value=.38;bump.inputs['Distance'].default_value=depth;link(bump.outputs[0],bs.inputs['Normal'])
 m.diffuse_color=(*c,1)
for m in list(bpy.data.materials):
 n=m.name
 if n=='pelo':surface(m,(.103,.034,.012),33,(5,1,7),.0025)
 if n in ['Couro conhaque','Couro tostado','correia','couro_cabresto','peitoral']:surface(m,{'Couro conhaque':(.19,.064,.014),'Couro tostado':(.125,.037,.009),'peitoral':(.25,.113,.034)}.get(n,(.07,.023,.008)),48,(1,1,1),.004)
 if n=='lona_bruaca':surface(m,(.35,.164,.054),52,(1,1,2),.004)
 if n=='pelego_azul':surface(m,(.015,.042,.099),50,(4,1,1),.004)
 if n=='focinho':surface(m,(.375,.229,.144),33,(1,1,1),.002)
for o in list(S.objects):
 if o.name.startswith('boleto'):o.data.materials[0]=bpy.data.materials['pelo_escuro']
 if o.name.startswith('orelha'):o.scale.x*=1.24
 if o.name.startswith('olho'):o.scale*=1.25
 if o.name.startswith('canela'):o.data.materials[0]=bpy.data.materials['pelo_escuro']
 if o.name.startswith(('perna','tronco','pescoco','cabeca','fardo','focinho')):
  for p in o.data.polygons:p.use_smooth=False
 if o.name.startswith('casco'):o.scale.y*=1.24
import random,bmesh
random.seed(77)
V=Vector
M=bpy.data.materials
def pigment(n,c,r=.65):
 m=M.new(n);m.use_nodes=True;m.diffuse_color=(*c,1);bs=m.node_tree.nodes.get('Principled BSDF');bs.inputs[0].default_value=m.diffuse_color;bs.inputs['Roughness'].default_value=r;return m
black=pigment('Café',(.013,.005,.002));amber=pigment('Íris âmbar',(.17,.05,.005),.2);pupil=pigment('Pupila',(.004,.002,.001),.12);tan=pigment('Debrum mel',(.44,.20,.049));pink=pigment('Interior quente',(.077,.023,.013));ivory=M['estrela'];gold=M['Latão mel'];hair=M['pelo'];dark=M['pelo_escuro'];strap=M['couro_cabresto']
for o in list(S.objects):
 n=o.name.split('.')[0]
 if n in 'cabeca focinho crina narina boca olho brilho estrela topete orelha orelha_dentro orelha_borda argola_queixo cabresto cabresto_face sabugo vassoura bolso_bruaca'.split() or n=='argola' and o.location.y<-.9:bpy.data.objects.remove(o,do_unlink=True)
 elif n=='x_cangalha':o.location.z-=.097
 elif n=='pescoco':o.scale.x*=1.18
 elif n=='perna':
  for v in o.data.vertices:
   z=(o.matrix_world@v.co).z
   k=1+max(0,z-.55)*.85
   v.co.x*=k;v.co.y*=k
 elif n=='pelego':o.data.materials[0]=M['pelego_azul']
def obj(n,m,vs,fs,grp=1):
 mesh=bpy.data.meshes.new(n);mesh.from_pydata(vs,[],fs);mesh.update()
 bm=bmesh.new();bm.from_mesh(mesh);bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces));bm.to_mesh(mesh);bm.free()
 o=bpy.data.objects.new(n,mesh);next(g for g in bpy.data.collections if g.name.startswith('%02d'%grp)).objects.link(o);mesh.materials.append(m);o['parte']=part;return o
def rings(n,m,rows,g=1):
 k=len(rows[0]);h=len(rows);fs=[]
 for j in range(h-1):
  for i in range(k):
   a=j*k+i;b=j*k+(i+1)%k;fs.append((a,b,b+k,a+k))
 return obj(n,m,sum(rows,[]),fs+[tuple(range(k)),tuple(range((h-1)*k,h*k))],g)
def line(n,m,pts,r,g=1,k=7):
 pts=list(map(V,pts));rows=[];u=None
 for j,p in enumerate(pts):
  d=(pts[min(j+1,len(pts)-1)]-pts[max(0,j-1)]).normalized()
  if u is None:u=d.orthogonal()
  v=d.cross(u).normalized();u=v.cross(d).normalized();rad=r[j] if isinstance(r,list) else r
  rows.append([p+rad*(u*cos(i*2*pi/k)+v*sin(i*2*pi/k)) for i in range(k)])
 return rings(n,m,rows,g)
def oval(n,m,p,sc,g=1):
 return rings(n,m,[[V(p)+V((sc[0]*cos(a)*cos(i*pi/8),sc[1]*cos(a)*sin(i*pi/8),sc[2]*sin(a))) for i in range(16)] for a in [-1.56,-1.2,-.8,-.4,0,.4,.8,1.2,1.56]],g)
part='neck'
def H(x,t,h):return V((x,-1.18-.72*t-.694*h,1.76-.694*t+.72*h))
def skull(n,m,sects):
 return rings(n,m,[[H(rx*cos(i*pi/8),t,z+rz*sin(i*pi/8)) for i in range(16)] for t,z,rx,rz in sects])
skull('cabeca',hair,[(-.16,-.025,.062,.09),(-.096,-.02,.138,.17),(.02,-.025,.181,.216),(.135,-.025,.175,.208),(.23,-.021,.149,.17),(.36,0,.123,.125),(.441,0,.116,.104)])
skull('focinho',M['focinho'],[(.37,0,.12,.12),(.43,-.01,.142,.136),(.51,-.016,.144,.132),(.567,-.02,.116,.101),(.593,-.02,.069,.058),(.60,-.02,.025,.023)])
obj('estrela',ivory,[H(0,.054,.199),H(-.051,.127,.186),H(0,.21,.167),H(.051,.127,.186)],[(0,1,2),(0,2,3)])
for s in [-1,1]:
 oval('narina',black,H(.086*s,.556,.052),(.029,.019,.038))
 p=H(.159*s,.128,.064)
 for mat,dx,dy,dz,sc in [(black,0,0,0,(.025,.061,.046)),(amber,.017,-.009,0,(.021,.045,.038)),(pupil,.027,-.014,.001,(.016,.032,.031)),(ivory,.043,-.022,.018,(.007,.009,.009))]:
  oval('olho',mat,p+V((s*dx,dy,dz)),sc)
 line('Sobrancelha',dark,[p+V((s*.009,u,.051+.013*cos(36*u))) for u in [-.067,-.035,0,.035,.067]],[.002,.011,.014,.012,.003])
 base=H(s*.085,-.034,.14)
 def ear(t,x,y):return base+V((s*(.158*t+x),.057*t+y,.438*t-.32*x))
 ts=[0,.12,.33,.55,.73,.89,1];ws=[.031,.055,.079,.077,.058,.032,.003]
 rings('orelha',dark,[[ear(t,w*cos(i*pi/6),w*.54*sin(i*pi/6)) for i in range(12)] for t,w in zip(ts,ws)])
 rings('orelha_dentro',pink,[[ear(t,w*.67*cos(i*pi/6),w*(-.438+.135*sin(i*pi/6))) for i in range(12)] for t,w in zip(ts[1:-1],ws[1:-1])])
 line('cabresto_face',strap,[H(s*x,t,z) for x,t,z in [(.119,-.08,.127),(.189,.009,.02),(.18,.134,-.065),(.151,.26,-.06),(.135,.39,-.024)]],.018,2)
 for x,t,z in [(.18,.134,-.065),(.135,.39,-.024)]:
  line('Argola dourada',gold,[H(s*(x+.016),t+.029*cos(i*pi/8),z+.029*sin(i*pi/8)) for i in range(17)],.006,2)
 line('Rédea',strap,[H(s*.15,.39,-.04),V((s*.22,-1.33,1.13)),V((s*.26,-1.13,1.04)),V((s*.29,-.93,1.065)),V((s*.31,-.70,1.235))],.009,2)
for t,rx,rz in [(.378,.137,.134),(.015,.187,.221)]:
 line('cabresto',strap,[H(rx*cos(i*pi/16),t,rz*sin(i*pi/16)-(.025 if t<.1 else 0)) for i in range(33)],.017,2)
line('boca',dark,[H(.123*sin(i*pi/14),.491+.094*cos(i*pi/14),-.067) for i in range(-7,8)],.005)
for i in range(66):
 t=i/66;x=random.uniform(-.052,.052);p=V((x,-1.219+.676*t,1.916-.519*t));h=random.uniform(.066,.138)
 line('crina',dark if i%3 else black,[p-V((0,0,.064)),p,p+V((x*.45,.037,h))],[.027,.024,.001],k=5)
part='tail'
for i in range(23):
 x=random.uniform(-.069,.069);d=random.uniform(0,.09)
 line('vassoura',dark if i%3 else black,[(0,.831,1.264),(x,.999+d,1.12),(x,1.04+d,.82),(x*1.1,1.05+d,.58),(x*.6,1.17+d,.29+random.random()*.16)],[.035,.028,.019,.023,.001],k=5)
part='root'
for s in [-1,1]:
 path=[V((s*x,y,z)) for x,y,z in [(0,-.962,1.02),(.217,-.9,1.04),(.30,-.76,1.12),(.315,-.6,1.25)]]
 line('Faixa de couro',strap,path,.044,2,10)
 for j in range(9):
  t=j/9
  def chest(q,h):
   j=min(2,int(q*3));return path[j].lerp(path[j+1],q*3-j)+V((s*.044*sin(q*1.57),-.044*cos(q*1.57),h))
  line('Bordado',tan,[chest(t,0),chest(t+.055,.023),chest(t+.11,0),chest(t+.055,-.023),chest(t,0)],.005,2)
part='load'
for o in list(S.objects):
 if o.name.startswith(('pelego','amarra_pelego','Espiral da manta')):o.location.y+=.785;o.location.z-=.016
 if o.name.startswith('Cinta do fardo'):bpy.data.objects.remove(o,do_unlink=True)
for y in [-.15,.21]:
 pts=[(.305*cos(i*pi/24),y,1.65+.192*sin(i*pi/24)) for i in range(25)]
 line('Cinta',strap,[(.33,y,1.34)]+pts+[(-.33,y,1.34)],.021,4)

for s in [-1,1]:
 for y in [-.245,.245]:
  for j in range(11):
   z=1.16+.018*j
   line('Costura',tan,[(s*(.62-.18*(z-1.12)),y,z),(s*(.618-.18*(z-1.12)),y,z+.012)],.0025,3)
 for y in [-.17,.17]:
  for z in [1.23,1.31]:oval('Rebite',gold,(s*(.636-.176*(z-1.12)),y,z),(.006,.009,.009),3)


# V5 • volumes e ferragens
for o in list(S.objects):
 n=o.name.split('.')[0]
 if o.users_collection[0].name.startswith('03') or n in ['perna','canela','casco','Sobrancelha','Rédea','Bordado','Faixa de couro','peitoral','vassoura']:
  bpy.data.objects.remove(o,do_unlink=True)
 elif n=='tronco':
  for p in o.data.polygons:p.use_smooth=True
 elif n=='pescoco':
  for p in o.data.polygons:p.use_smooth=True
 elif n=='orelha_dentro':o.data.materials[0]=pink
 elif n=='olho':
  for v in o.data.vertices:v.co.z=1.717+(v.co.z-1.717)*.85
part='neck'
for s in [-1,1]:
 p=H(.159*s,.128,.064)
 line('Pálpebra',black,[p+V((s*.025,.059*cos(j*pi/10),.037*sin(j*pi/10)+.007*cos(j*pi/10))) for j in range(11)],[.003+.006*sin(j*pi/10) for j in range(11)])
 line('Sobrancelha',hair,[p+V((s*.006,u,.048+.01*cos(36*u)+.12*u)) for u in [-.068,-.033,0,.035,.061]],[.002,.013,.014,.009,.001])
 line('Rédea',strap,[(1-t)**2*H(s*.15,.39,-.04)+2*(1-t)*t*V((s*.24,-1.26,.79))+t*t*V((s*.31,-.68,1.24)) for t in [j/20 for j in range(21)]],.011,2)
for j in range(19):
 x=random.uniform(-.063,.063)
 line('topete',dark,[H(x,-.04,.147),H(x,.004,.217+random.random()*.025),H(x+.035,.035+random.random()*.045,.218)],[.024,.018,.001],k=5)
part='tail'
for j in range(32):
 x=random.uniform(-.079,.079);y=random.uniform(0,.096);z=random.uniform(.29,.44)
 line('vassoura',black if j%4==0 else dark,[(x*sin(t*pi*.77)+.023*sin(t*6),.86+.18*(1-(1-t)**5)+y*sin(t*pi*.8)+.105*t**5,1.26-(1.26-z)*t) for t in [k/12 for k in range(13)]],[.026*(1-(k/12)**4)+.001 for k in range(13)],k=5)
part='root'
for s in (-1,1):
 def breast(t,dz=0,r=0):
  return V((s*(.361+r)*sin(t*1.54),-.667-(.342+r)*cos(t*1.54),1.016+.219*t*t+dz))
 rows=[[breast(j/30,h,r) for h,r in [(-.042,0),(-.042,.018),(.042,.018),(.042,0)]] for j in range(31)]
 rings('Peitoral bordado',strap,rows,2)
 for h in [-.035,.035]:line('Debrum',tan,[breast(j/30,h,.019) for j in range(31)],.003,2)
 for j in range(10):
  line('Bordado',tan,[breast((j+t)/10,h,.021) for t,h in [(0,0),(.5,.022),(1,0),(.5,-.022),(0,0)]],.0036,2)
for i in range(4):
 x=.19*(-1 if i%2 else 1);y=.55 if i>1 else -.52;rear=i>1
 def limb(n,mat,rows):
  o=rings(n,mat,[[V((x+rx*cos(j*pi/7),y+dy+ry*sin(j*pi/7),z)) for j in range(14)] for z,dy,rx,ry in rows])
  del o['parte'];o['index']=i
  for p in o.data.polygons:p.use_smooth=True
 limb('perna',hair,[(1.22,0,.085,.15),(1.08,.02,.163,.25),(.92,.03,.176,.255),(.77,.02,.145,.181),(.64,.057,.096,.108),(.51,.02,.078,.089),(.46,0,.068,.07)] if rear else [(1.22,-.018,.068,.123),(1.07,-.038,.144,.205),(.935,-.052,.148,.204),(.803,-.01,.12,.145),(.68,.014,.089,.112),(.567,0,.062,.071),(.472,0,.071,.075)])
 limb('canela',dark,[(.493,0,.068,.073),(.435,.006,.062,.071),(.36,.013,.046,.054),(.235,.007,.048,.05),(.16,-.005,.06,.067),(.127,-.015,.054,.06)])
 limb('casco',M['casco'],[(.124,-.015,.058,.066),(.09,-.027,.07,.086),(.023,-.049,.082,.111),(.001,-.049,.079,.108)])
part='load'
leather=M['Couro conhaque'];flap=M['Couro tostado']
def powr(a,k):return math.copysign(abs(a)**k,a)
for s in (-1,1):
 def P(y,z,x):return V((s*(x-.11*(z-1.13)),y,z))
 def bag(n,mat,rows):
  return rings(n,mat,[[P(ry*powr(sin(j*pi/16),.48),z,c+rx*powr(cos(j*pi/16),.48)) for j in range(32)] for z,c,rx,ry in rows],3)
 bag('Bruaca',leather,[(.841,.5,.071,.232),(.863,.502,.113,.294),(.929,.506,.147,.333),(1.08,.494,.161,.343),(1.24,.481,.153,.339),(1.39,.466,.12,.308),(1.417,.455,.089,.265)])
 bag('Aba',flap,[(1.103,.636,.024,.25),(1.136,.627,.04,.313),(1.194,.606,.059,.335),(1.33,.551,.101,.334),(1.409,.487,.13,.317),(1.448,.477,.081,.282)])
 line('Vivo',strap,[P(y,z,x) for y,z,x in [(-.313,1.34,.622),(-.312,1.2,.649),(-.284,1.146,.66),(-.233,1.115,.665),(0,1.104,.668),(.233,1.115,.665),(.284,1.146,.66),(.312,1.2,.649),(.313,1.34,.622)]],.007,3)
 for j in range(27):
  y=-.256+j*.019
  line('Pesponto',tan,[P(t,1.146+.017*(t/.25)**4,.675-.006*(t/.25)**4) for t in (y,y+.012)],.0023,3,k=4)
 for y in [-.172,.172]:
  rows=[]
  for z,x in [(.915,.655),(.944,.666),(1.04,.676),(1.13,.683),(1.26,.674),(1.354,.656),(1.421,.616),(1.457,.55),(1.46,.44),(1.415,.313)]:
   rows.append([P(y+dy,z+dz,x+dx) for dy,dx,dz in [(-.024,0,0),(.024,0,0),(.024,.009,.008),(-.024,.009,.008)]])
  rings('Correia de couro',strap,rows,3)
  line('Fivela',gold,[P(y+.04*powr(cos(j*pi/12),.35),1.089+.049*powr(sin(j*pi/12),.35),.7) for j in range(25)],.008,3)
  line('Lingueta',gold,[P(y,1.043,.704),P(y,1.096,.708)],.005,3)
  for z,x in [(.964,.684),(1.235,.691),(1.3,.688)]:oval('Rebite',gold,P(y,z,x),(.006,.008,.008),3)
for o in S.objects:
 if o.type=='LIGHT':
  if o.location.y>0:o.data.energy=1100;o.data.color=(1,.66,.32)
  if o.location.x<0:o.data.energy=235
S.view_settings.look='AgX - Medium High Contrast'

part='root'
for s in (-1,1):
 line('Encaixe',strap,[(s*.374,-.682,1.234),(s*.36,-.611,1.244),(s*.337,-.54,1.292)],.029,2)
 oval('Roseta',gold,(s*.387,-.674,1.234),(.013,.032,.032),2)
# Pinceladas aderentes às faces, acompanhando o sentido do pelo
light=pigment('Pelo dourado',(.182,.066,.022))
shade=pigment('Pelo em sombra',(.052,.017,.007))
bpy.context.view_layer.update()
for o in list(S.objects):
 n=o.name.split('.')[0]
 if n not in ['tronco','cabeca','pescoco','Bruaca','Aba','fardo']:continue
 part='root' if n=='tronco' else 'neck' if n in ['cabeca','pescoco'] else 'load'
 g=1 if part!='load' else 4 if n=='fardo' else 3
 o.data.calc_loop_triangles()
 for tone in [0,1]:
  vs=[];fs=[]
  for tri in o.data.loop_triangles:
   a,b,c=[o.matrix_world@o.data.vertices[i].co for i in tri.vertices]
   z=(b-a).cross(c-a);area=z.length*.5;z.normalize()
   for j in range(int(area*(230 if part=='load' else 360)+random.random())):
    t=random.random();u=random.random()
    if u+t>1:u,t=1-u,1-t
    p=a+(b-a)*t+(c-a)*u+z*.0006
    d=V((.04,1,-.36)) if n=='tronco' else V((0,-.65,-1)) if n=='cabeca' else V((0,.7,-1))
    if part=='load':d=V((.3,1,random.uniform(-.9,.9)))
    w=z.cross(d).normalized()*random.uniform(.0007,.0024);h=w.cross(z).normalized()*random.uniform(.004,.018)
    l=len(vs);vs.extend([p-h,p+w,p+h,p-w]);fs.append((l,l+1,l+2,l+3))
  if vs:obj('Pinceladas '+n,([tan,flap][tone] if part=='load' else [light,shade][tone]),vs,fs,g)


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


rig=bpy.data.collections.new('06 • Controles do passo');S.collection.children.link(rig)
def pivot(name,loc):
 o=bpy.data.objects.new(name,None);rig.objects.link(o);o.location=loc;o.empty_display_size=.075;return o
def bind(o,p):
 o.parent=p;o.matrix_parent_inverse=p.matrix_world.inverted()
root=pivot('Dorso',(0,0,1.1));neck=pivot('Nuca',(0,-.72,1.22));tail=pivot('Cauda livre',(0,.86,1.22));load=pivot('Carga',(0,0,1.36))
legs=[]
for i in range(4):
 x=.19*(-1 if i%2 else 1);y=.55 if i>1 else -.52
 legs.append([pivot('Passo %d • '%i+n,(x,y,z)) for n,z in zip(['coxa','canela','casco'],[.95,.48,.13])])
bpy.context.view_layer.update()
for o in [neck,tail,load]:bind(o,root)
for o in list(S.objects):
 if o.type not in ['MESH','CURVE'] or o.name=='Plane' or o==skin:continue
 n=o.name.split('.')[0]
 if n in ['perna','canela','joelho','boleto','casco']:
  i=o.get('index',(2 if o.location.y>0 else 0)+int(o.location.x<0))
  p=legs[i][0 if n=='perna' else 1 if n in ['canela','joelho'] else 2]
 elif n in ['sabugo','vassoura']:p=tail
 elif n in ['pescoco','cabeca','focinho','crina','narina','boca','olho','brilho','estrela','topete','orelha','orelha_dentro','orelha_borda','argola_queixo','cabresto','cabresto_face'] or n=='argola' and o.location.y<-.9:p=neck
 elif o.users_collection[0].name[:2] in ['03','04']:p=load
 else:p=root
 if 'parte' in o:p={'neck':neck,'root':root,'load':load,'tail':tail}[o['parte']]
 bind(o,p)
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


def key(o):
 for prop in ['location','rotation_euler','scale']:o.keyframe_insert(data_path=prop,frame=f)
for f in range(1,34):
 t=(f-1)/32;w=t*2*pi;bob=.011*cos(2*w);sway=.013*sin(w)
 root.location=(sway,0,1.10+bob);root.rotation_euler.y=.023*sin(w);key(root)
 neck.rotation_euler.x=.035*sin(2*w-.6);key(neck)
 tail.rotation_euler.y=.19*sin(w+.5);tail.rotation_euler.x=.085*sin(2*w);key(tail)
 load.rotation_euler.y=.036*sin(w-.5);load.location.z=1.36+.008*cos(2*w-.9);key(load)
 for i,(a,b,c) in enumerate(legs):
  u=(t-[.25,.75,0,.5][i])%1
  v=max(0,(u-.625)/.375)
  dy=-.24+.48*u/.625 if u<.625 else .24*cos(pi*v)
  lift=.114*sin(pi*v)**2+.021*abs(sin(2*pi*v))*sin(pi*v)
  base=.55 if i>1 else -.52
  x=.19*(-1 if i%2 else 1)
  A=Vector((x,base,.95+bob));C=Vector((x,base+dy,.13+lift))
  B=A.lerp(C,.57);B.y+=(-1 if i<2 else 1)*(.018+.155*sin(pi*v)**2)
  for o,P,Q,L in [(a,A,B,.47),(b,B,C,.35)]:
   o.location=P;o.rotation_euler.x=math.atan2(Q.y-P.y,P.z-Q.z);o.scale.z=(Q-P).length/L;key(o)
  c.location=C;c.rotation_euler.x=.22*sin(2*pi*v)*sin(pi*v);key(c)
O['Plane'].location.z=.001
S.frame_set(26)
S.camera.location=(5,-3.62,2.10);S.camera.rotation_euler=(Vector((0,-.28,1.06))-S.camera.location).to_track_quat('-Z','Y').to_euler()
S.camera.data.ortho_scale=3.79
S.render.resolution_x=1200;S.render.resolution_y=900;S.cycles.samples=12
S.render.filepath='//Mula-V5.png'
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(D/'Mula-V5.blend'))
bpy.ops.render.render(write_still=True)


S.render.resolution_percentage=50
S.cycles.samples=4
S.cycles.max_bounces=2
S.render.filepath=str(D/'quadrosV5'/'passo-')
bpy.ops.render.render(animation=True)



