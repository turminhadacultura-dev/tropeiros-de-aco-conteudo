import bpy, sys, math,random
from math import sin,cos,pi
from mathutils import Vector as V
from pathlib import Path
D=Path(__file__).resolve().parent
art=D.parents[3]/'Tropeiros de Aço/art'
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

for m,c,t,g,b in [(pele,(.147,.243,.004),35,(1,1,1),.001),(pele_clara,(.52,.42,.035),40,(1,1,1),.001),(poncho,(.016,.056,.112),68,(3,1,2),.003),(franja,(.009,.026,.062),60,(2,1,1),.002),(chapeu,(.122,.036,.008),25,(1,1,1),.004),(couro,(.118,.033,.008),36,(1,1,1),.003),(colete,(.15,.04,.007),33,(1,1,1),.003),(calca,(.33,.196,.09),55,(1,1,2),.002),(camisa,(.72,.53,.31),65,(1,1,1),.002),(bota,(.166,.044,.009),40,(1,1,1),.003),(madeira,(.25,.092,.017),8,(7,7,.55),.005)]:surface(m,c,t,g,b)
gold=F.material('Latão',(.99,.70,.29),rugosidade=.32,metal=.68)
ochre=F.material('Lã ocre',(.86,.55,.22))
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
def pol(t,n):return math.copysign(abs(t)**n,t)
def loft(n,profiles,m,k=32,exp=.92,pleat=0):
 rows=[]
 for j,(x,y,z,w,d) in enumerate(profiles):
  row=[]
  for i in range(k):
   a=i*2*pi/k;r=1+pleat*sin(6*a+j*.85)
   row.append((x+w*r*pol(cos(a),exp),y+d*r*pol(sin(a),exp),z+pleat*.32*cos(a*4+j)))
  rows.append(row)
 return ring(n,rows,m)
stage=0
for side,s in LADOS:
 x=s*.207
 joint='coxa_'+side
 loft('Calça bombacha',[(x*s1,y,z,w,d) for z,s1,y,w,d in [(.214,1,0,.079,.076),(.254,1,0,.087,.086),(.274,1,0,.093,.093),(.296,1,0,.118,.114),(.314,1,.001,.131,.126),(.337,1.01,0,.122,.127),(.38,1,0,.141,.151),(.485,.95,0,.146,.177),(.565,.9,0,.136,.16),(.61,.92,0,.063,.078)]],calca,20,.95,.033)
 joint='canela_'+side

 loft('Cano da bota',[(x,0,z,w,w) for z,w in [(.052,.088),(.127,.082),(.169,.092),(.181,.088),(.20,.097),(.236,.085),(.242,.072)]],bota,14,.97,.02)
 loft('Dobra',[(x,0,z,w,w) for z,w in [(.183,.106),(.19,.111),(.247,.115),(.258,.111),(.259,.065),(.248,.061)]],couro,16,1,.02)
 for z,r in [(.193,.111),(.249,.114),(.15,.082),(.121,.079)]:tube('Debrum',ellipse(x,0,z,r,r)+[(x+r,0,z)],.004,colete)
 joint='pe_'+side
 for n,m,levels in [('Sola arredondada',sola,[(.0,.0,.0,-.06),(.0,.106,.166,-.063),(.026,.109,.17,-.063),(.03,.101,.164,-.063)]),('Bota',bota,[(.026,.103,.165,-.063),(.061,.108,.163,-.063),(.085,.099,.147,-.059),(.112,.085,.107,-.019),(.132,.072,.081,-.005)])]:
  loft(n,[(x,y,z,w,d) for z,w,d,y in levels],m,20,.78)
 for i in range(13):
  a=-1.05+i*.17;tube('Costura',[(x+.108*pol(sin(k),.78),-.063-.166*pol(cos(k),.78),.039) for k in [a,a+.096]],.0019,ochre,4)
stage=1;joint='corpo'
loft('Colete de couro',[(0,.014,z,w,d) for z,w,d in [(.49,.218,.156),(.56,.309,.235),(.69,.324,.258),(.805,.302,.255),(.937,.291,.213),(1.052,.274,.166),(1.11,.177,.121)]],couro,20,.93,.018)
loft('Camisa',[(0,y,z,w,d) for z,y,w,d in [(.658,-.179,.12,.085),(.72,-.165,.14,.108),(.85,-.173,.105,.088),(.97,-.159,.093,.073)]],camisa,14,.8,.013)
for z in [.756,.822,.884]:ball('Botão',(0,-.278,z),(.012,.01,.012),gold)
ball('Quadril',(0,0,.512),(.282,.205,.116),calca,2,False)
hands={}
for side,s in LADOS:
 joint='braco_'+side
 a=V((s*.30,0,1.01));e=V((s*.49,-.07,.837));p=V((s*.566,-.325,.875)) if s<0 else V((s*.62,-.133,.632));hands[side]=p
 ball('Ombro',a,(.082,.082,.079),camisa)
 tube('Manga',[a,a.lerp(e,.52),e],[.075,.088,.082],camisa,11)
 d=(e-a).normalized()
 tube('Punho',[e-d*.043,e-d*.029,e+d*.021,e+d*.034],[.091,.105,.098,.088],camisa_dobra,12)
 tube('Dobra',[e-d*.012,e+d*.012],[.103,.102],camisa,12)
 tube('Antebraço',[e,e.lerp(p,.38),e.lerp(p,.83),p],[.068,.071,.047,.052],pele,12)
 def digit(name,points,rr):
  tube(name,points,rr,pele,9)
  for q,r in zip(points[1:],rr[1:]):ball(name+' • junta',q,(r,r,r),pele,2,False)
 if s<0:
  joint='punho'
  g=V((-.566,-.38,.875))
  ball('Palma fechada',g+V((-.005,.055,.001)),(.079,.052,.084),pele,2,False)
  for j in range(3):
   z=.044-.045*j
   digit('Pega '+str(j+1),[g+V((x,y,z+d)) for x,y,d in [(-.034,.046,0),(-.057,.012,.005),(-.047,-.032,.003),(-.009,-.052,0),(.025,-.044,-.003),(.038,-.026,-.006)]],[.029,.027,.025,.024,.022,.020])
  digit('Polegar em oposição',[g+V(t) for t in [(.036,.048,.014),(.063,.016,.04),(.056,-.028,.048),(.044,-.057,.024)]],[.043,.035,.03,.025])
 else:
  ball('Palma aberta',p,(.078,.06,.085),pele,2,False)
  for j in range(3):
   u=j-1
   digit('Dedo livre '+str(j+1),[p+V((x+u*w,-.028+u*.018+y,z)) for x,w,y,z in [(0,.033,0,-.021),(.021,.043,-.003,-.067),(.015,.047,.004,-.121+.014*abs(u)),(-.012,.042,.019,-.158+.019*abs(u))]],[.029,.025,.021,.018])
  digit('Polegar livre',[p+V(t) for t in [(-.03,-.012,.019),(-.069,-.05,-.016),(-.082,-.068,-.056),(-.073,-.072,-.079)]],[.039,.03,.024,.021])
for ob in C[0].objects:
 if ob.type=='MESH':
  for v in ob.data.vertices:
   p=ob.matrix_basis@v.co
   if abs(p.x)>.05:
    p.x=(.207 if p.x>0 else -.207)+(p.x-(.207 if p.x>0 else -.207))*(1.05 if ob.name.startswith('Calça') else 1.29)
    v.co=ob.matrix_basis.inverted()@p
stage=2;joint='cabeca'
# perfil contínuo da garganta à testa
def pol(t,n):return math.copysign(abs(t)**n,t)
def loft(n,profiles,m,k=32,exp=.92,pleat=0):
 rows=[]
 for j,(x,y,z,w,d) in enumerate(profiles):
  row=[]
  for i in range(k):
   a=i*2*pi/k;r=1+pleat*sin(6*a+j*.85)
   row.append((x+w*r*pol(cos(a),exp),y+d*r*pol(sin(a),exp),z+pleat*.32*cos(a*4+j)))
  rows.append(row)
 return ring(n,rows,m)
prof=[(1.068,.112,.115,.014),(1.09,.137,.166,.014),(1.136,.188,.209,.003),(1.2,.234,.251,-.013),(1.238,.278,.274,-.022),(1.255,.284,.279,-.022),(1.265,.282,.272,-.021),(1.278,.284,.28,-.025),(1.305,.279,.265,-.018),(1.337,.259,.243,-.01),(1.39,.244,.215,.003),(1.448,.237,.196,.019),(1.503,.201,.177,.021),(1.532,.157,.138,.022),(1.555,.01,.01,.025)]
def face(a,j):
 z,w,d,y=prof[j]
 return V((w*pol(sin(a),.77),y-d*pol(cos(a),.87)-.075*max(0,-cos(a))*math.exp(-((z-1.26)/.112)**2),z+-.021*(sin(a)**2)*math.exp(-((z-1.26)/.056)**2)))
k=18
head=ring('Rosto',[[face(2*pi*i/k,j) for i in range(k)] for j in range(len(prof))],pele)
olive=F.material('Garganta oliva',(.56,.51,.096))
head.data.materials.append(olive);head.data.materials.append(pele_clara)
for p in head.data.polygons:
 j=p.index//k
 if j<5:p.material_index=1 if j<4 or p.center.y>-.07 else 2
 if j==7 and p.center.y<-.10:p.material_index=0
for j,m,r in [(5,pele_clara,.009),(6,boca,.006),(7,pele_clara,.008)]:
 pts=[face(a*.058,j)+V((0,-.007,0)) for a in range(-22,23)]
 tube('Linha da boca',pts,[r*(.45+.55*sin(pi*i/44)**.25) for i in range(45)],m)
tri=head.modifiers.new('Facetas','TRIANGULATE')
stage=3
for s in [-1,1]:
 x=s*.182
 ball('Arco ocular',(x,-.115,1.407),(.087,.096,.108),pele,3,False)
 ball('Contorno',(x,-.193,1.41),(.061,.033,.062),boca,3)
 ball('Íris',(x,-.201,1.409),(.056,.033,.058),iris,3)
 ball('Pupila',(x*.976,-.221,1.408),(.039,.02,.04),pupila,3)
 ball('Luz',(x-.015,-.240,1.427),(.007,.004,.007),brilho_olho)
 tube('Pálpebra',[(x+.067*cos(a),-.199+.014*abs(cos(a)),1.408+.068*sin(a)) for a in [j*pi/16 for j in range(17)]],[.006+.008*sin(j*pi/16) for j in range(17)],pele)
 tube('Supercílio',[(x+s*u,-.208+.015*(u/.082)**2,1.467+.29*u-.027*(u/.082)**2) for u in [-.11,-.07,-.024,.015,.056,.082]],[.009,.023,.027,.026,.018,.007],pele,7)
 ball('Narina',(s*.052,-.261,1.334),(.009,.009,.015),boca).rotation_euler.y=s*.48
 for j in range(6):
  p=face(s*(.79+j*.078),8+j%2)
  ball('Pinta',p,(.006,.006,.004),pinta,1)
for o in list(C[2].objects)+list(C[3].objects):
 o.location.x*=1.008;o.scale.x*=1.008
stage=4;joint='corpo'
def cloth(a,t,d=0):
 x=sin(a);y=-cos(a)
 z=1.17-t*(.271-.054*abs(x)**1.5+.016*max(0,y))
 w=.165+.349*t+.035*sin(pi*t)+d
 b=.15+.171*t+.056*sin(pi*t)+d
 return V((w*x,b*y,z+.004*sin(9*a)*t+.054*sin(pi*t)*abs(x)**4))
ring('Poncho de lã',[[cloth(i*pi/48,j/14) for i in range(96)] for j in range(15)],poncho)
for t in [.21,.34,.51,.55,.84,.88,.98]:
 tube('Orla',[cloth(i*pi/48,t,.002) for i in range(97)],.0025 if t>.4 else .008,ochre if t in [.51,.55,.84,.88] else franja)
for i in range(24):
 a=i*pi/12
 for h in [-1,1]:
  rows=[]
  for j in range(13):
   t=j/12;u=.694+h*.114*(1-abs(2*t-1))
   rows.append([cloth(a+t*pi/12,u+q,.005) for q in [-.024,.024]])
  ring('Losango tecido',rows,ochre,False)
 ball('Miolo',cloth(a+.5*pi/12,.694,.005),(.006,.006,.005),ochre,1)
for i in range(92):
 a=i*pi/46;p=cloth(a,1);tube('Franja',[p,p+V((.008*sin(a),-.008*cos(a),-.022-random.random()*.015))],[.007,.004],franja,5)
def cape(u,t):
 return V((u*(.329+.079*t),.025+(.294+.036*t)*math.sqrt(1-u*u*.92)+.014*cos(33*u)*t,1.004-t*(.637-.18*abs(u))))
ring('Costas do poncho',[[cape(i/30-1,t/15) for i in range(61)] for t in range(16)],poncho,False)
backs={}
for j in range(51):
 p=cape(j/25-1,1);tube('Franja longa',[p,p+V((0,.018,-.09-.023*random.random()))],.008,franja,5)
for s in [-1,1]:
 tube('Gola dobrada',[(s*.26,.022,1.158),(s*.223,-.145,1.148),(s*.133,-.231,1.104),(0,-.256,1.067)],[.038,.033,.032,.024],franja)
 rows=[]
 for j in range(21):
  t=j/20
  row=[]
  for u,v in [(-.024,0),(.024,0),(.019,.012),(-.019,.012)]:
   xx=s*(.199-.445*t)+u;zz=1.132-.413*t-s*u
   q=.32;uu=xx/.35
   for _ in range(5):
    q=max(0,(1.004-zz)/(.637-.169*abs(uu)));uu=xx/(.329+.079*q)
   yy=cape(uu,q).y+.012
   if zz>.915:
    b=max(0,(zz-.915)/.217)
    yy=max(yy if zz<1.008 else 0,.354-.151*b*b-.56*xx*xx)
   row.append((xx,yy+v,zz))
  rows.append(row)
 for i in range(1,18):
  t=i/17;theta=.71+.97*t
  xx=.246+.147*(sin(theta)-sin(.71))/(1-sin(.71))-.06*t**6
  yy=.025+.332*cos(theta)
  zz=.719-.043*sin(t*pi/2)
  rows.append([(s*xx+u*cos(theta)+s*v*sin(theta),yy+v*cos(theta)-s*u*sin(theta),zz-s*u*(1+.2*t)) for u,v in [(-.021,0),(.021,0),(.021,.014),(-.021,.014)]])
 backs[s]=rows
ball('Encontro do couro',(0,.365,.95),(.018,.018,.018),gold)
stage=5
loft('Cintura bombacha',[(0,0,z,w,d) for z,w,d in [(.436,.223,.169),(.532,.326,.243),(.608,.333,.265),(.672,.312,.249)]],calca,20,.95,.018)
belt_start=len(C[5].objects)
ring('Guaiaca',[ellipse(0,0,z,.333,.284) for z in [.548,.64]],couro)
buckle(0,-.301,.594,.07,.043)
for s in [-1,1]:
 x=s*.256
 box('Bolsa',(x,-.233,.556),(.212,.148,.204),couro,.031)
 box('Tampa',(x,-.295,.60),(.21,.052,.112),colete,.018)
 box('Fecho',(x,-.33,.552),(.033,.014,.12),couro)
 buckle(x,-.344,.554,.022,.019)
 for j in range(13):
  tube('Pesponto',[(x-.072+.012*j,-.324,.565),(x-.065+.012*j,-.324,.565)],.0017,ochre,4)
 rows=[]
 for i in range(41):
  t=i/40;xx=s*(.231-.5*t);z=1.157-.463*t
  y=-.169-.173*sin(pi*t)**.73-.004*math.exp(-((t-.73)/.19)**2)-.012*s
  if t>.65:y=min(y,-.245)
  rows.append([(xx+dx,y+dy,z-s*dx) for dx,dy in [(-.019,0),(.019,0),(.019,-.014),(-.019,-.014)]])
 bridge=[]
 for xx,yy,zz,phi in [(.247,-.137,1.174,-1.1),(.255,-.081,1.189,-.57),(.26,0,1.198,0),(.25,.074,1.186,.59),(.228,.135,1.16,1.1)]:
  bridge.append([(s*xx+u,yy+v*sin(phi),zz-s*u*.58+v*cos(phi)) for u,v in [(-.021,0),(.021,0),(.021,.014),(-.021,.014)]])
 rows.extend([[(s*.268+u,-.226+v,.667-s*u) for u,v in [(-.019,0),(.019,0),(.019,-.014),(-.019,-.014)]],[(s*.261+u,-.19+v,.651-s*u) for u,v in [(-.019,0),(.019,0),(.019,-.014),(-.019,-.014)]]])
 band=ring('Alças contínuas',list(reversed(rows))+bridge+backs[s],colete)
 for y in [-.081,.074]:ball('Rebite ombro',(s*.255,y,1.2),(.009,.009,.007),gold,2)
 ball('Rebite lateral',(s*.391,.073,.677),(.007,.011,.011),gold,2)
 for j in range(2,39,2):ball('Rebite',V(rows[j][2])+V((-.016,-.004,s*.016)),(.003,.003,.003),gold,1)
ball('Botão das alças',(0,-.36,.943),(.016,.012,.016),gold)
for o in list(C[5].objects):
 if o.name.startswith(('Bolsa','Tampa','Fecho')):
  for p in o.data.polygons:p.use_smooth=True
for ob in list(C[5].objects)[belt_start:]:
 if not ob.name.startswith(('Alças','Rebite','Botão das alças')):ob.location.z+=.085
stage=6;joint='cabeca'
def brim(a,t):
 return V((cos(a)*t,sin(a)*t*.9+.024,1.527+.029*cos(a)**4*(t/.464)**3-.007*sin(a)*t/.464))
for off in [0,-.019]:
 ring('Aba',[[brim(j*pi/24,r)+V((0,0,off)) for j in range(48)] for r in [.145,.25,.36,.464]],chapeu)
tube('Vivo da aba',[brim(j*pi/24,.464)-V((0,0,.009)) for j in range(49)],.011,colete)
ring('Copa',[[V((cos(a)*r,.025+sin(a)*r*.96,z-.033*(1-abs(cos(a)))**3*(z>1.69))) for a in [j*pi/12 for j in range(24)]] for z,r in [(1.53,.226),(1.599,.217),(1.73,.179),(1.78,.159),(1.793,.12),(1.747,0)]],chapeu)
for k in range(3):
 tube('Trança',[(cos(a)*(.223+.006*cos(22*a+k*2*pi/3)),.025+sin(a)*(.215+.006*cos(22*a+k*2*pi/3)),1.567+.011*sin(22*a+k*2*pi/3)) for a in [j*pi/90 for j in range(181)]],.008,[couro,colete,fita][k],6)
def feather(t,u):
 w=.054*sin(pi*t)**.7*u
 return V((.206+.205*t-w*.77,-.074+.078*t+.011*abs(u),1.591+.274*t+w*.64))
for i in range(28):
 ring('Pena',[[feather(t,u) for u in (-1,0,1)] for t in [i/28,(i+.97)/28]],pena_mat if i<21 else pena_ponta,False)
tube('Haste',[feather(0,0),feather(1,0)],.004,madeira)
for o in C[6].objects:
 if o.name.startswith(('Aba','Vivo da aba')):o.scale.x*=.925
for i in range(64):
 a=i*pi/32
 tube('Costura da aba',[brim(a+u,.444)+V((0,0,.002)) for u in [0,.052]],.0016,ochre,5).scale.x=.925
stage=7;joint='cajado'
cx,cy=-.566,-.38
tube('Cajado',[(cx+x,cy,z) for x,z in [(0,0),(.009,.24),(-.012,.53),(0,.812),(0,.954),(-.014,1.097),(-.038,1.157),(-.015,1.2),(.024,1.205),(.05,1.166)]],[.018,.023,.026,.024,.024,.026,.04,.043,.038,.029],madeira,9)
ball('Castão',(cx+.008,cy,1.184),(.056,.045,.053),madeira,2,False)
for i in range(3):
 a=i*2*pi/3
 pts=[(cx+.009*sin(z*9)+.022*cos(a+z*4),cy+.022*sin(a+z*4),z) for z in [.08+j*.02 for j in range(36)]]
 tube('Fibra da madeira',pts,.0018,chapeu,5)
for i in range(7):
 tube('Empunhadura',ellipse(cx,cy,.948+i*.008,.027,.027,16)+[(cx+.027,cy,.948+i*.008)],.004,couro)

def trama(m,axes,freq,amount):
 t=m.node_tree
 bs=next(n for n in t.nodes if n.type=='BSDF_PRINCIPLED')
 coord=t.nodes.new('ShaderNodeTexCoord')
 prev=bs.inputs['Base Color'].links[0].from_socket
 for axis in axes:
  w=t.nodes.new('ShaderNodeTexWave');w.bands_direction=axis
  w.inputs['Scale'].default_value=freq;w.inputs['Distortion'].default_value=1.8 if len(axes)==2 else 8.0;w.inputs['Detail Scale'].default_value=4
  t.links.new(coord.outputs['Object'],w.inputs[0])
  mix=t.nodes.new('ShaderNodeMixRGB');mix.blend_type='MULTIPLY';mix.inputs[0].default_value=amount
  t.links.new(prev,mix.inputs[1]);t.links.new(w.outputs[0],mix.inputs[2]);prev=mix.outputs[0]
 t.links.new(prev,bs.inputs['Base Color'])
for m in [poncho,franja,camisa,calca]:trama(m,'XZ',39,.31 if m==poncho else .16)
for m in [chapeu,couro,colete,bota]:trama(m,'Z',46,.14)
trama(madeira,'X',17,.5)
rng=random.Random(18)
for o in list(S.objects):
 if o.type!='MESH' or not o.data.materials:continue
 m=o.data.materials[0]
 if m not in [pele,colete,camisa,calca,chapeu,couro,madeira,bota,poncho]:continue
 if len(o.data.polygons)>40 and not o.name.startswith(('Dedo','Pega','Polegar','Pinta','Pálpebra')):
  for p in o.data.polygons:p.use_smooth=False
  if o.name.startswith(('Rosto','Copa','Aba','Calça','Manga','Colete','Cajado','Bota','Palma','Antebraço')):
   if not o.modifiers.get('Facetas'):o.modifiers.new('Facetas','TRIANGULATE')
   attr=o.data.attributes.new('Talhe','FLOAT','FACE')
   for a in attr.data:a.value=rng.uniform(.73,1.23)
   if not m.get('talhado'):
    m['talhado']=True;t=m.node_tree;bs=next(n for n in t.nodes if n.type=='BSDF_PRINCIPLED')
    v=t.nodes.new('ShaderNodeAttribute');v.attribute_name='Talhe'
    k=t.nodes.new('ShaderNodeMath');k.operation='MAXIMUM';k.inputs[1].default_value=.75;t.links.new(v.outputs['Fac'],k.inputs[0])
    mix=t.nodes.new('ShaderNodeMixRGB');mix.blend_type='MULTIPLY';mix.inputs[0].default_value=.81
    t.links.new(bs.inputs['Base Color'].links[0].from_socket,mix.inputs[1]);t.links.new(k.outputs[0],mix.inputs[2]);t.links.new(mix.outputs[0],bs.inputs['Base Color'])
bpy.context.view_layer.update()
def ctrl(n,p):
 ob=bpy.data.objects.new(n,None);C[8].objects.link(ob);ob.empty_display_size=.043;ob.location=p;return ob
rig={n:ctrl(n,p) for n,p in [('corpo',(0,0,.50)),('cabeca',(0,0,1.12)),('cajado',(cx,cy,.875)),('punho',(cx,cy,.875))]}
for side,s in LADOS:
 for name,p in [('coxa',(s*.207,0,.50)),('canela',(s*.207,0,.26)),('braco',(s*.30,0,1.01)),('pe',(s*.207,0,.08))]:rig[name+'_'+side]=ctrl(name+'_'+side,p)
bpy.context.view_layer.update()
for o in list(S.objects):
 if 'joint' not in o:continue
 j=o['joint']
 if j.startswith('canela') and o.name.split('.')[0] in ['bico','sola','Costura da bota']:j='pe_'+j[-1]
 par=rig[j];o.parent=par;o.matrix_parent_inverse=par.matrix_world.inverted()
bpy.context.view_layer.update()
for ob in C[0].objects:
 if not ob.name.startswith('Calça'):continue
 shin=rig[ob['joint'].replace('coxa','canela')]
 vg=ob.vertex_groups.new(name='Barra presa ao cano')
 for i,weight in enumerate([1,1,1,.92,.72,.46,.12]):
  vg.add(list(range(i*20,(i+1)*20)),weight,'REPLACE')
 h=ob.modifiers.new('Encaixe da bombacha','HOOK');h.object=shin;h.vertex_group=vg.name;h.falloff_type='NONE'
 h.matrix_inverse=shin.matrix_world.inverted()@ob.matrix_world
 ob.modifiers.move(len(ob.modifiers)-1,0)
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
  A=V((s*.207+dx,0,.5+dz));P=V((s*.207,y,.08+z))
  mid=A.lerp(P,.57);mid.y-=.032+.107*sin(pi*v)**2
  for ob,p,q,L in [(a,A,mid,.24),(b,mid,P,.18)]:
   ob.location=p;ob.rotation_euler.x=math.atan2(q.y-p.y,p.z-q.z);ob.scale.z=(p-q).length/L
  c.location=P
  arm=rig['braco_'+side];arm.location=(s*.30+dx,0,1.01+dz)
  arm.rotation_euler.x=.30*s*cos(w-.19) if s>0 else -.105*cos(w)
  if s<0:
   fase_cajado=v;cane=rig['cajado'];cane.location=arm.location+arm.rotation_euler.to_matrix()@V((cx+.3,cy,-.135))
   cane.rotation_euler.x=.162*cos(w);cane.scale.z=(cane.location.z-.065*sin(pi*v)**2)/(.875*cos(cane.rotation_euler.x))
 tip=min(cane.location.z+sin(cane.rotation_euler.x)*(p.y-cy)+cos(cane.rotation_euler.x)*cane.scale.z*(p.z-.875) for o in C[7].objects if o.name=='Cajado' for p in [o.matrix_basis@vert.co for vert in o.data.vertices])
 cane.scale.z+=(tip-.065*sin(pi*fase_cajado)**2)/(.875*cos(cane.rotation_euler.x))
 rig['punho'].location=cane.location
 rig['punho'].rotation_euler=cane.rotation_euler
 for ob in rig.values():
  for prop in ['location','rotation_euler','scale']:ob.keyframe_insert(data_path=prop,frame=f)
S.frame_set(4)
studio=C[9]
def studio_obj(o):
 for c in list(o.users_collection):c.objects.unlink(o)
 studio.objects.link(o);o.hide_set(True);return o
def aim(o,p):
 o.location=p;o.rotation_euler=(V((0,0,.93))-o.location).to_track_quat('-Z','Y').to_euler()
bpy.ops.object.camera_add();cam=studio_obj(bpy.context.object);S.camera=cam;cam.data.type='ORTHO';cam.data.ortho_scale=2.18;aim(cam,(2.4,-6,1.54))
for p,power,size,colr in [((-3,-4,5),460,3,(1,.81,.57)),((3,-3,2.8),220,3,(.73,.84,1)),((1,2,4),540,2,(1,.68,.35))]:
 bpy.ops.object.light_add(type='AREA');o=studio_obj(bpy.context.object);aim(o,p);o.data.energy=power;o.data.size=size;o.data.color=colr
S.world=bpy.data.worlds.new('Ateliê');S.world.color=(.38,.30,.22)
bpy.ops.mesh.primitive_plane_add(size=200);floor=studio_obj(bpy.context.object);floor.data.materials.append(F.material('Linho',(.76,.65,.49)))
S.view_settings.look='AgX - Medium High Contrast'
for a in bpy.context.screen.areas:
 if a.type=='VIEW_3D':
  sp=a.spaces.active;sp.overlay.show_overlays=False;sp.shading.color_type='MATERIAL';sp.shading.show_cavity=True;sp.region_3d.view_location=(0,0,.93);sp.region_3d.view_rotation=cam.rotation_euler.to_quaternion();sp.region_3d.view_distance=3.22;sp.region_3d.view_perspective='ORTHO'
S.render.engine='CYCLES';S.cycles.samples=8;S.cycles.use_denoising=True;S.render.resolution_x=900;S.render.resolution_y=1000;S.render.resolution_percentage=100
S.render.filepath='//Sapo-V6.png'
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(D/'Sapo-V6.blend'))
bpy.ops.render.render(write_still=True)
S.render.resolution_percentage=50;S.cycles.samples=3;S.cycles.max_bounces=2
S.render.filepath=str(D/'quadrosV6'/'passo-')
bpy.ops.render.render(animation=True)

