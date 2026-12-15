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
 if n=='pelo':surface(m,(.093,.029,.011),27,(5,1,6),.0025)
 if n in ['Couro conhaque','Couro tostado','correia','couro_cabresto','peitoral']:surface(m,{'Couro conhaque':(.26,.092,.023),'Couro tostado':(.18,.052,.012),'peitoral':(.25,.113,.034)}.get(n,(.07,.023,.008)),48,(1,1,1),.004)
 if n=='lona_bruaca':surface(m,(.46,.26,.092),52,(1,1,2),.004)
 if n=='pelego_azul':surface(m,(.028,.072,.143),50,(4,1,1),.004)
 if n=='focinho':surface(m,(.48,.30,.20),33,(1,1,1),.002)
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
 def ear(t,x,y):return base+V((s*(.127*t+x),.057*t+y,.438*t-.32*x))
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
 if o.type not in ['MESH','CURVE'] or o.name=='Plane':continue
 n=o.name.split('.')[0]
 if n in ['perna','canela','joelho','boleto','casco']:
  i=(2 if o.location.y>0 else 0)+int(o.location.x<0)
  p=legs[i][0 if n=='perna' else 1 if n in ['canela','joelho'] else 2]
 elif n in ['sabugo','vassoura']:p=tail
 elif n in ['pescoco','cabeca','focinho','crina','narina','boca','olho','brilho','estrela','topete','orelha','orelha_dentro','orelha_borda','argola_queixo','cabresto','cabresto_face'] or n=='argola' and o.location.y<-.9:p=neck
 elif o.users_collection[0].name[:2] in ['03','04']:p=load
 else:p=root
 if 'parte' in o:p={'neck':neck,'root':root,'load':load,'tail':tail}[o['parte']]
 bind(o,p)
def key(o):
 for prop in ['location','rotation_euler','scale']:o.keyframe_insert(data_path=prop,frame=f)
for f in range(1,34):
 t=(f-1)/32;w=t*2*pi;bob=.016*cos(2*w);sway=.018*sin(w)
 root.location=(sway,0,1.10+bob);root.rotation_euler.y=.023*sin(w);key(root)
 neck.rotation_euler.x=.048*sin(2*w-.6);key(neck)
 tail.rotation_euler.y=.19*sin(w+.5);tail.rotation_euler.x=.085*sin(2*w);key(tail)
 load.rotation_euler.y=.036*sin(w-.5);load.location.z=1.36+.008*cos(2*w-.9);key(load)
 for i,(a,b,c) in enumerate(legs):
  u=(t-[.25,.75,0,.5][i])%1
  v=max(0,(u-.625)/.375)
  dy=-.24+.48*u/.625 if u<.625 else .24*cos(pi*v)
  lift=.132*sin(pi*v)**2
  base=.55 if i>1 else -.52
  x=.19*(-1 if i%2 else 1)
  A=Vector((x,base,.95+bob));C=Vector((x,base+dy,.13+lift))
  B=A.lerp(C,.57);B.y+=(-1 if i<2 else 1)*(.018+.155*sin(pi*v)**2)
  for o,P,Q,L in [(a,A,B,.47),(b,B,C,.35)]:
   o.location=P;o.rotation_euler.x=math.atan2(Q.y-P.y,P.z-Q.z);o.scale.z=(Q-P).length/L;key(o)
  c.location=C;c.rotation_euler.x=.29*sin(2*pi*v)*sin(pi*v);key(c)
S.frame_set(25)
S.camera.location=(5,-3.7,2.2);S.camera.rotation_euler=(Vector((0,-.28,1.06))-S.camera.location).to_track_quat('-Z','Y').to_euler()
S.camera.data.ortho_scale=4.04
S.render.resolution_x=1200;S.render.resolution_y=900;S.cycles.samples=6
S.render.filepath='//Mula-V3.png'
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(D/'Mula-V3.blend'))
bpy.ops.render.render(write_still=True)


S.render.resolution_percentage=50
S.cycles.samples=3
S.cycles.max_bounces=2
S.render.filepath=str(D/'quadrosV3'/'passo-')
bpy.ops.render.render(animation=True)
