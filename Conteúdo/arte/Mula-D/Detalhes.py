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

