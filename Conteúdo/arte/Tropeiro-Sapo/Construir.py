import bpy, sys, math,random
from math import sin,cos,pi
from mathutils import Vector as V
from pathlib import Path
D=Path(__file__).resolve().parent
art=D.parents[1]/'Tropeiros de Aço/art'
sys.path.insert(0,str(art/'blender/oficina'))
import ferramentas as F
bpy.ops.wm.read_factory_settings(use_empty=True)
S=bpy.context.scene
DESENHOS=str(art/'desenhos/personagens')
exec((art/'blender/oficina/receitas/personagens/tropeiro.py').read_text('utf-8-sig'))
random.seed(77)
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

for m,c,t,g,b in [(pele,(.114,.225,.01),35,(1,1,1),.001),(pele_clara,(.56,.47,.064),40,(1,1,1),.001),(poncho,(.007,.031,.077),68,(3,1,2),.003),(franja,(.009,.026,.062),60,(2,1,1),.002),(chapeu,(.103,.03,.006),25,(1,1,1),.004),(couro,(.118,.033,.008),36,(1,1,1),.003),(colete,(.228,.071,.019),33,(1,1,1),.003),(calca,(.33,.196,.09),55,(1,1,2),.002),(camisa,(.72,.53,.31),65,(1,1,1),.002),(bota,(.166,.044,.009),40,(1,1,1),.003),(madeira,(.25,.092,.017),8,(7,7,.55),.005)]:surface(m,c,t,g,b)
gold=F.material('Latão',(.99,.70,.29),rugosidade=.32,metal=.68)
ochre=F.material('Lã ocre',(.99,.68,.28))
iris=F.material('Âmbar',(.72,.375,.025),rugosidade=.17)
C=[bpy.data.collections.new(s) for s in ['01 • Calça e botas','02 • Colete e braços','03 • Cabeça','04 • Olhos e expressão','05 • Poncho e franjas','06 • Couro e latão','07 • Chapéu e pena','08 • Cajado','09 • Movimento','10 • Estúdio']]
for c in C:S.collection.children.link(c)
def add(o):
 for c in list(o.users_collection):c.objects.unlink(o)
 C[stage].objects.link(o);o['joint']=joint;return o
def ball(name,p,sc,m,k=2,soft=True):return add(F.esfera(name,p,1,m,escala=sc,detalhe=k,suave=soft))
def tube(name,pts,r,m,k=8):
 return add(F.tubo(name,list(map(V,pts)),[r]*len(pts) if isinstance(r,(int,float)) else r,m,lados=k))
def box(name,p,sc,m,r=.007):return add(F.caixa(name,p,sc,m,chanfro=r))
def ring(name,rows,m,closed=True):
 n=len(rows[0]);fs=[]
 for j in range(len(rows)-1):
  for i in range(n if closed else n-1):
   a=j*n+i;b=j*n+(i+1)%n;fs.append((a,b,b+n,a+n))
 return add(F.malha(name,[tuple(p) for row in rows for p in row],fs,m))
def ellipse(x,y,z,w,d,n=32):return [(x+w*cos(i*2*pi/n),y+d*sin(i*2*pi/n),z) for i in range(n)]
def buckle(x,y,z,w,h):
 def power(t):return math.copysign(abs(t)**.32,t)
 tube('Fivela',[(x+w*power(cos(i*pi/12)),y,z+h*power(sin(i*pi/12))) for i in range(25)],.006 if w>.03 else .0035,gold)
 tube('Pino',[(x-w,y-.003,z),(x+.004,y-.003,z)],.003,gold)
stage=0
coxas();canelas();botas()
for joint,ls in partes.items():
 for o in ls:add(o)
for side,s in LADOS:
 joint='canela_'+side;x=s*.12
 for z,r in [(.192,.101),(.235,.101),(.124,.086),(.105,.086)]:
  tube('Debrum da bota',ellipse(x,0,z,r,r)+[(x+r,0,z)],.005,couro)
 for j in range(8):tube('Costura da bota',[(x-.071+j*.018,-.141,.099-.016*((j-3.5)/3.5)**2),(x-.062+j*.018,-.14,.099-.016*((j-3.5)/3.5)**2)],.002,ochre)
for o in list(S.objects):
 if o.name.startswith('joelho'):o.scale*=.945
 if o.name.startswith('sola'):bpy.data.objects.remove(o,do_unlink=True)
 elif o.name.startswith('bico'):o.scale.x*=1.11;o.scale.y*=1.09
for side,s in LADOS:
 joint='pe_'+side
 def footprint(z,r):
  return [(s*.12+r*.102*math.copysign(abs(cos(a))**.68,cos(a)),-.066+r*.165*math.copysign(abs(sin(a))**.68,sin(a)),z) for a in [i*pi/12 for i in range(24)]]
 ring('Sola arredondada',[footprint(z,r) for z,r in [(0,0),(.001,.96),(.008,1),(.025,1),(.031,.94),(.031,0)]],sola)
 tube('Vira',footprint(.027,1)+[footprint(.027,1)[0]],.0035,colete)
stage=1;joint='corpo'
tronco()
for o in partes['corpo']:add(o)
ball('Camisa de linho',(0,-.15,.824),(.105,.114,.25),camisa,3)
for z in [.69,.752,.814]:ball('Botão',(0,-.268+(z-.824)**2, z),(.014,.009,.014),gold)
hands={}
for side,s in LADOS:
 joint='braco_'+side
 a=V((s*.30,0,1.01));e=V((s*.405,-.07,.837));p=V((s*.49,-.325,.875)) if s<0 else V((s*.497,-.118,.598));hands[side]=p
 ball('Ombro',a,(.095,.096,.097),camisa)
 tube('Manga',[a,a.lerp(e,.52),e],[.094,.106,.082],camisa,11)
 d=(e-a).normalized()
 tube('Punho',[e-d*.043,e-d*.029,e+d*.021,e+d*.034],[.091,.105,.098,.088],camisa_dobra,12)
 tube('Dobra',[e-d*.012,e+d*.012],[.103,.102],camisa,12)
 tube('Antebraço',[e,e.lerp(p,.38),e.lerp(p,.83),p],[.068,.071,.047,.052],pele,12)
 ball('Palma',p,(.066,.056,.07),pele,3)
 if s<0:
  for j in range(3):
   z=p.z+.035-j*.036
   tube('Dedos da pega',[(p.x-.04,p.y,z),(p.x-.053,p.y-.064,z),(p.x-.011,p.y-.09,z),(p.x+.017,p.y-.081,z)],[.02,.021,.019,.015],pele)
   ball('Dedo',(p.x+.017,p.y-.081,z),(.018,.018,.018),pele)
  ball('Polegar',p+V((.041,-.05,.032)),(.03,.04,.026),pele)
 else:
  for j in range(3):
   v=p+V((.018+j*.005,(j-1)*.036,-.104+.011*j))
   tube('Dedo',[p+V((0,(j-1)*.029,-.025)),v+V((.018,0,.035)),v],[.026,.021,.019],pele)
   ball('Ponta',v,(.02,.02,.021),pele)
  tube('Polegar',[p,p+V((-.04,-.059,-.015)),p+V((-.035,-.066,-.062))],[.032,.024,.018],pele)
stage=2;joint='cabeca'
cabeca();pintas()
for o in partes[joint]:add(o)
stage=3
for s in [-1,1]:
 x=s*.166
 ball('Órbita',(x,-.118,1.421),(.113,.111,.122),pele,3)
 ball('Contorno',(x,-.197,1.431),(.087,.055,.086),boca,3)
 ball('Olho',(x,-.21,1.431),(.077,.063,.076),iris,3)
 ball('Pupila',(x*.965,-.253,1.435),(.051,.031,.052),pupila,3)
 ball('Reflexo',(x-.023,-.282,1.459),(.011,.008,.011),brilho_olho)
 ball('Luz pequena',(x+.02,-.283,1.416),(.005,.004,.005),brilho_olho)
 tube('Pálpebra',[(x+.093*cos(t*pi/14),-.199,1.427+.091*sin(t*pi/14)) for t in range(15)],.014,pele)
 ball('Narina',(s*.044,_cara_y(s*.044,1.351),1.351),(.009,.005,.014),boca)
 for i in range(5):
  t=.194+.016*i;z=1.31+.014*(i%2)
  ball('Sarda',(s*t,_cara_y(s*t,z),z),(.009,.006,.008),pinta)
for zoff,m,r in [(-.011,pele_clara,.010),(.001,boca,.006)]:
 pts=[]
 for i in range(41):
  u=i/20-1;x=.264*u;z=1.261+.028*u**4+zoff
  pts.append((x,_cara_y(x,z)-.004,z))
 tube('Sorriso',pts,r,m)
stage=4;joint='corpo'
def cloth(a,t,d=0):
 x=sin(a);y=-cos(a);rear=max(0,y)
 z=1.173-t*(.258-.067*abs(x)+.054*rear)
 w=.193+.277*t+.016*sin(pi*t)+d
 b=.196+.112*t+.021*sin(pi*t)+d
 return V((w*x,b*y,z+.007*sin(7*a)*t))
ring('Poncho',[[cloth(i*pi/48,j/12) for i in range(96)] for j in range(13)],poncho)
for t in [.12,.24,.48,.54,.88,.94,1]:
 tube('Orla',[cloth(i*pi/48,t,.003) for i in range(97)],.004 if t>.4 else .009,ochre if t in [.48,.54,.88,.94] else franja)
for i in range(28):
 a=i*pi/14
 tube('Losango',[cloth(a+j*pi/14,t,.006) for j,t in [(0,.71),(.25,.631),(.5,.565),(.75,.631),(1,.71),(.75,.78),(.5,.849),(.25,.78),(0,.71)]],.006,ochre,5)
 ball('Ponto',cloth(a+.5*pi/14,.71,.007),(.008,.008,.008),ochre,1)
for i in range(86):
 a=i*pi/43;p=cloth(a,1);tube('Franja',[p,p+V((.008*sin(a),-.008*cos(a),-.049-random.random()*.017))],[.008,.005],franja,5)
def cape(u,t):
 return V((u*(.345+.065*t),.024+(.302+.071*t)*math.sqrt(1-u*u*.92)+.016*cos(33*u)*t,1.037-t*(.635-.169*abs(u))))
ring('Costas do poncho',[[cape(i/25-1,t/12) for i in range(51)] for t in range(13)],poncho,False)
for j in range(51):
 p=cape(j/25-1,1);tube('Franja longa',[p,p+V((0,.018,-.085-.019*random.random()))],.007,franja,5)
stage=5
ring('Guaiaca',[ellipse(0,0,z,.297,.266) for z in [.546,.636]],couro)
buckle(0,-.281,.592,.063,.042)
for s in [-1,1]:
 x=s*.204
 box('Bolsa',(x,-.226,.564),(.157,.106,.156),colete,.024)
 box('Tampa',(x,-.279,.604),(.161,.025,.071),couro,.012)
 box('Fecho',(x,-.297,.566),(.031,.013,.093),colete)
 buckle(x,-.308,.563,.022,.018)
 for j in range(11):
  tube('Pesponto',[(x-.066+.012*j,-.295,.58),(x-.059+.012*j,-.295,.58)],.0017,ochre,4)
 rows=[]
 for i in range(31):
  t=i/30;xx=s*(.27-.473*t);z=1.113-.485*t
  y=-.176-.145*sin(pi*t)**.7-.015*s-.075*math.exp(-((t-.34)/.166)**2)
  if t>.68:y=min(y,-.242)
  rows.append([(xx+dx,y+dy,z-s*dx) for dx,dy in [(-.021,0),(.021,0),(.021,-.015),(-.021,-.015)]])
 ring('Alças cruzadas',rows,colete)
 for j in range(3,29,3):ball('Rebite',V(rows[j][2])+V((-.016,-.004,s*.016)),(.004,.004,.004),gold,1)
ball('Botão das alças',(0,-.366,.837),(.022,.012,.022),gold)
stage=6;joint='cabeca'
def brim(a,t):
 return V((cos(a)*t,sin(a)*t*.9+.024,1.555+.067*cos(a)**4*(t/.464)**3-.039*sin(a)*t/.464))
for off in [0,-.019]:
 ring('Aba',[[brim(j*pi/24,r)+V((0,0,off)) for j in range(48)] for r in [.145,.25,.36,.464]],chapeu)
tube('Vivo da aba',[brim(j*pi/24,.464)-V((0,0,.009)) for j in range(49)],.011,colete)
ring('Copa',[[V((cos(a)*r,.025+sin(a)*r*.96,z-.033*(1-abs(cos(a)))**3*(z>1.69))) for a in [j*pi/12 for j in range(24)]] for z,r in [(1.53,.226),(1.599,.217),(1.73,.179),(1.78,.159),(1.793,.12),(1.747,0)]],chapeu)
for k in range(3):
 tube('Trança',[(cos(a)*(.223+.006*cos(22*a+k*2*pi/3)),.025+sin(a)*(.215+.006*cos(22*a+k*2*pi/3)),1.601+.011*sin(22*a+k*2*pi/3)) for a in [j*pi/90 for j in range(181)]],.008,[couro,colete,fita][k],6)
def feather(t,u):
 w=.054*sin(pi*t)**.7*u
 return V((.206+.205*t-w*.77,-.074+.078*t+.011*abs(u),1.591+.274*t+w*.64))
for i in range(28):
 ring('Pena',[[feather(t,u) for u in (-1,0,1)] for t in [i/28,(i+.97)/28]],pena_mat if i<21 else pena_ponta,False)
tube('Haste',[feather(0,0),feather(1,0)],.004,madeira)
stage=7;joint='cajado'
cx,cy=-.49,-.38
tube('Cajado',[(cx+x,cy,z) for x,z in [(0,0),(.009,.24),(-.012,.53),(0,.812),(0,.954),(-.014,1.097),(-.038,1.157),(-.015,1.2),(.024,1.205),(.05,1.166)]],[.018,.023,.026,.024,.024,.026,.04,.043,.038,.029],madeira,9)
ball('Castão',(cx+.008,cy,1.184),(.056,.045,.053),madeira,2,False)
for i in range(7):
 tube('Empunhadura',ellipse(cx,cy,.948+i*.008,.027,.027,16)+[(cx+.027,cy,.948+i*.008)],.004,couro)
bpy.context.view_layer.update()
def ctrl(n,p):
 ob=bpy.data.objects.new(n,None);C[8].objects.link(ob);ob.empty_display_size=.043;ob.location=p;return ob
rig={n:ctrl(n,p) for n,p in [('corpo',(0,0,.50)),('cabeca',(0,0,1.12)),('cajado',(cx,cy,.875))]}
for side,s in LADOS:
 for name,p in [('coxa',(s*.12,0,.50)),('canela',(s*.12,0,.26)),('braco',(s*.30,0,1.01)),('pe',(s*.12,0,.08))]:rig[name+'_'+side]=ctrl(name+'_'+side,p)
bpy.context.view_layer.update()
for o in list(S.objects):
 if 'joint' not in o:continue
 j=o['joint']
 if j.startswith('canela') and o.name.split('.')[0] in ['bico','sola','Costura da bota']:j='pe_'+j[-1]
 par=rig[j];o.parent=par;o.matrix_parent_inverse=par.matrix_world.inverted()
for m in bpy.data.materials:
 if m.node_tree:
  bs=next((n for n in m.node_tree.nodes if n.type=='BSDF_PRINCIPLED'),None)
  if bs and not bs.inputs['Base Color'].is_linked:m.diffuse_color=bs.inputs['Base Color'].default_value
S.frame_start=1;S.frame_end=32;S.render.fps=24
for f in range(1,34):
 t=(f-1)/32;w=t*2*pi
 dx=.016*sin(w);dz=-.018-.012*cos(w*2)
 rig['corpo'].location=(dx,0,.50+dz);rig['corpo'].rotation_euler.z=.059*sin(w)
 rig['cabeca'].location=(dx,0,1.12+dz);rig['cabeca'].rotation_euler=(.027*sin(w*2),.025*sin(w),-.063*sin(w))
 for side,s in LADOS:
  a,b,c=[rig[k+'_'+side] for k in ['coxa','canela','pe']]
  u=(t+(.5 if s<0 else 0))%1;v=max(0,(u-.5625)/.4375)
  y=-.134+.268*u/.5625 if u<.5625 else .134*cos(pi*v)
  z=.082*sin(pi*v)**2
  A=V((s*.12+dx,0,.5+dz));P=V((s*.12,y,.08+z))
  mid=A.lerp(P,.57);mid.y-=.032+.107*sin(pi*v)**2
  for ob,p,q,L in [(a,A,mid,.24),(b,mid,P,.18)]:
   ob.location=p;ob.rotation_euler.x=math.atan2(q.y-p.y,p.z-q.z);ob.scale.z=(p-q).length/L
  c.location=P
  arm=rig['braco_'+side];arm.location=(s*.30+dx,0,1.01+dz)
  arm.rotation_euler.x=.30*s*cos(w-.19) if s>0 else -.105*cos(w)
  if s<0:
   cane=rig['cajado'];cane.location=arm.location+arm.rotation_euler.to_matrix()@V((cx+.3,cy,-.135))
   cane.rotation_euler.x=.162*cos(w);cane.scale.z=(cane.location.z-.065*sin(pi*v)**2)/(.875*cos(cane.rotation_euler.x))
 tip=min(cane.location.z+sin(cane.rotation_euler.x)*(p.y-cy)+cos(cane.rotation_euler.x)*cane.scale.z*(p.z-.875) for o in C[7].objects if o.name=='Cajado' for p in [o.matrix_basis@vert.co for vert in o.data.vertices])
 cane.location.z+=.065*sin(pi*v)**2-tip
 for ob in rig.values():
  for prop in ['location','rotation_euler','scale']:ob.keyframe_insert(data_path=prop,frame=f)
S.frame_set(3)
studio=C[9]
def studio_obj(o):
 for c in list(o.users_collection):c.objects.unlink(o)
 studio.objects.link(o);o.hide_set(True);return o
def aim(o,p):
 o.location=p;o.rotation_euler=(V((0,0,.93))-o.location).to_track_quat('-Z','Y').to_euler()
bpy.ops.object.camera_add();cam=studio_obj(bpy.context.object);S.camera=cam;cam.data.type='ORTHO';cam.data.ortho_scale=2.18;aim(cam,(2.14,-6,1.94))
for p,power,size,colr in [((-3,-4,5),620,3,(1,.81,.57)),((3,-3,2.8),330,3,(.73,.84,1)),((1,2,4),800,2,(1,.68,.35))]:
 bpy.ops.object.light_add(type='AREA');o=studio_obj(bpy.context.object);aim(o,p);o.data.energy=power;o.data.size=size;o.data.color=colr
S.world=bpy.data.worlds.new('Ateliê');S.world.color=(.31,.26,.19)
bpy.ops.mesh.primitive_plane_add(size=200);floor=studio_obj(bpy.context.object);floor.data.materials.append(F.material('Linho',(.76,.65,.49)))
S.view_settings.look='AgX - Medium High Contrast'
for a in bpy.context.screen.areas:
 if a.type=='VIEW_3D':
  sp=a.spaces.active;sp.overlay.show_overlays=False;sp.shading.color_type='MATERIAL';sp.shading.show_cavity=True;sp.region_3d.view_location=(0,0,.93);sp.region_3d.view_rotation=cam.rotation_euler.to_quaternion();sp.region_3d.view_distance=3.22;sp.region_3d.view_perspective='ORTHO'
S.render.engine='CYCLES';S.cycles.samples=8;S.cycles.use_denoising=True;S.render.resolution_x=900;S.render.resolution_y=1000;S.render.resolution_percentage=100
S.render.filepath='//Tropeiro-Sapo.png'
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(D/'Tropeiro-Sapo.blend'))
bpy.ops.render.render(write_still=True)
S.render.resolution_percentage=50;S.cycles.samples=3;S.cycles.max_bounces=2
S.render.filepath=str(D/'quadros'/'passo-')
bpy.ops.render.render(animation=True)

