import bpy, math, random
from mathutils import Vector
from pathlib import Path
from collections import defaultdict
from math import sin, cos, tau, pi
bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene
scene.unit_settings.system = 'METRIC'
scene.render.fps = 24
palette = {}
for name, hexcolor, metal in [('ferro','454b50',.4),('ferrugem','80523d',.4),('madeira','524033',0),('escuro','29292c',0),('branco','e9e1ca',0),('vermelho','a93f30',0),('latao','b08d3c',.4),('salvia','7f946f',0),('pedra','777b77',0),('brita','626764',0),('barro','865941',0),('corda','aa8856',0),('azul','263951',0),('pele','73924d',0),('giz','c2c0b6',0)]:
    rgb=[int(hexcolor[i:i+2],16)/255 for i in (0,2,4)]
    rgb=tuple((v/12.92) if v<=.04045 else ((v+.055)/1.055)**2.4 for v in rgb)
    m=bpy.data.materials.new(name);m.diffuse_color=(*rgb,1);m.use_nodes=True
    p=m.node_tree.nodes.get('Principled BSDF');p.inputs['Base Color'].default_value=(*rgb,1);p.inputs['Metallic'].default_value=metal;p.inputs['Roughness'].default_value=.75
    palette[name]=m
parts=defaultdict(list)
def add(name,material):
    o=bpy.context.object;o.name=name;o.data.materials.append(palette[material]);parts[name].append(o);return o
def box(n,p,d,m,a=0):
    bpy.ops.mesh.primitive_cube_add(size=1,location=p)
    o=add(n,m);o.scale=d;o.rotation_euler.z=a;return o
def cylinder(n,p,r,h,m,N=12,rotation=(0,0,0),r2=None):
    bpy.ops.mesh.primitive_cone_add(vertices=N,radius1=r,radius2=r if r2 is None else r2,depth=h,location=p,rotation=rotation)
    return add(n,m)
def ball(n,p,d,m,N=2):
    bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=N,radius=1,location=p)
    o=add(n,m);o.scale=d;return o
def beam(n,a,b,w,m,depth=None):
    a,b=Vector(a),Vector(b);o=box(n,(a+b)/2,(w,depth or w,(b-a).length),m)
    o.rotation_euler=(b-a).to_track_quat('Z','Y').to_euler();return o
def tube(n,a,b,r,m,N=8,r2=None):
    a,b=Vector(a),Vector(b);o=cylinder(n,(a+b)/2,r,(b-a).length,m,N,r2=r2)
    o.rotation_euler=(b-a).to_track_quat('Z','Y').to_euler();return o
def mesh(n,v,f,m):
    d=bpy.data.meshes.new(n);d.from_pydata(v,[],f);d.update()
    o=bpy.data.objects.new(n,d);scene.collection.objects.link(o);o.data.materials.append(palette[m]);parts[n].append(o);return o
def ring(n,p,outer,inner,depth,m,N=16,axis='Y',teeth=False):
    x,y,z=p;vs=[]
    for level,r in [(-depth/2,outer),(-depth/2,inner),(depth/2,outer),(depth/2,inner)]:
        for i in range(N):
            a=tau*i/N; rr=r
            if teeth and r==outer:rr*=1 if i%4 in (1,2) else .81
            u,v=rr*cos(a),rr*sin(a)
            vs.append((x+u,y+level,z+v) if axis=='Y' else (x+u,y+v,z+level))
    faces=[]
    for i in range(N):
        j=(i+1)%N
        for a,b in ((0,1),(1,3),(3,2),(2,0)):faces.append((i+a*N,j+a*N,j+b*N,i+b*N))
    return mesh(n,vs,faces,m)
def join(name,items,origin=None):
    bpy.ops.object.select_all(action='DESELECT')
    for o in items:o.select_set(True)
    bpy.context.view_layer.objects.active=items[0]
    if len(items)>1:bpy.ops.object.join()
    o=bpy.context.object;o.name=name
    bpy.ops.object.transform_apply(location=False,rotation=True,scale=True)
    if origin is not None:
        scene.cursor.location=origin;bpy.ops.object.origin_set(type='ORIGIN_CURSOR')
    # A malha ganha normais coerentes mesmo quando usa perfis extrudados manualmente.
    bpy.ops.object.mode_set(mode='EDIT');bpy.ops.mesh.select_all(action='SELECT');bpy.ops.mesh.normals_make_consistent(inside=False);bpy.ops.object.mode_set(mode='OBJECT')
    return o
def finish(name,pivots=None,rig=None,cap=4000,center=True):
    pivots=pivots or {}
    meshes={n:join(n,objs,pivots.get(n,(0,0,0))) for n,objs in parts.items()}
    bpy.context.view_layer.update()
    pts=[o.matrix_world@Vector(p) for o in meshes.values() for p in o.bound_box]
    low=Vector(tuple(min(p[i] for p in pts) for i in range(3)));hi=Vector(tuple(max(p[i] for p in pts) for i in range(3)))
    dimensions={name:size} if size else {}
    if name in dimensions:
        old=hi-low
        factors=Vector(dim/extent if dim else 1 for dim,extent in zip(dimensions[name],old))
        for o in meshes.values():
            for v in o.data.vertices:
                for i in range(3):v.co[i]*=factors[i]
            for i in range(3):o.location[i]*=factors[i]
        low=Vector(low[i]*factors[i] for i in range(3))
        hi=Vector(hi[i]*factors[i] for i in range(3))
    if rig:rig(meshes,factors)
    if center:
        shift=Vector((-(low.x+hi.x)/2,-(low.y+hi.y)/2,-low.z))
        for o in scene.objects:
            if o.parent is None:o.location+=shift
    tris=sum(sum(len(p.vertices)-2 for p in o.data.polygons) for o in meshes.values())
    assert tris<=cap, (name,tris,cap)
    assert len(scene.objects)<=40 and not any(o.type in ('LIGHT','CAMERA') for o in scene.objects)
    print(f'TRIANGULOS={tris} OBJETOS={len(scene.objects)} LARGURA x PROFUNDIDADE x ALTURA = '+ ' x '.join(f'{v:.3f}' for v in hi-low))
    bpy.context.preferences.filepaths.save_version=0
    bpy.ops.wm.save_as_mainfile(filepath=str(Path(__file__).resolve().with_name(name+'.blend')),compress=True)
def new_color(n,rgb,emission=0):
    m=bpy.data.materials.new(n);m.diffuse_color=(*rgb,1);m.use_nodes=True
    b=m.node_tree.nodes.get('Principled BSDF');b.inputs['Base Color'].default_value=(*rgb,1)
    b.inputs['Roughness'].default_value=.77
    b.inputs['Emission Color'].default_value=(*rgb,1);b.inputs['Emission Strength'].default_value=emission
    palette[n]=m
new_color('arenito',(.238,.224,.176))
new_color('granito',(.138,.153,.152))
new_color('musgo',(.066,.125,.034))
new_color('liquen',(.23,.262,.108))
new_color('palha',(.46,.30,.13))
new_color('terra',(.163,.099,.048))
new_color('terracota',(.42,.132,.059))
new_color('basalto',(.057,.057,.065))
new_color('turquesa',(.061,.66,.59),.45)
def slab(n,p,d,m,seed=1,a=0,steps=4):
    """Bloco irregular de oito lados com dois chanfros."""
    rng=random.Random(seed);x,y,z=p;X,Y,Z=d
    shape=[(-.50,-.30),(-.30,-.50),(.28,-.50),(.50,-.28),(.50,.29),(.29,.50),(-.25,.50),(-.50,.26)]
    shape=[(u*X*rng.uniform(.93,1.07),v*Y*rng.uniform(.92,1.08)) for u,v in shape]
    xyz=[]
    levels=((.78,-.5),(1,-.30),(1,.30),(.86,.5)) if steps==4 else ((.90,-.5),(1,.28),(.86,.5))
    for f,h in levels:
        for u,v in shape:xyz.append((x+f*(u*cos(a)-v*sin(a)),y+f*(u*sin(a)+v*cos(a)),z+h*Z))
    faces=[tuple(reversed(range(8))),tuple(range((steps-1)*8,steps*8))]
    faces.extend((k*8+i,k*8+(i+1)%8,(k+1)*8+(i+1)%8,(k+1)*8+i) for k in range(steps-1) for i in range(8))
    return mesh(n,xyz,faces,m)
def path(n,pts,rad,m,N=6,closed=False):
    pts=[Vector(p) for p in pts]
    v=[]
    for i,p in enumerate(pts):
        a=pts[(i-1)%len(pts)] if i or closed else pts[0]
        b=pts[(i+1)%len(pts)] if i<len(pts)-1 or closed else pts[-1]
        d=(b-a).normalized();u=d.cross(Vector((0,0,1) if abs(d.z)<.85 else (0,1,0))).normalized()
        w=d.cross(u)
        r=rad[i] if isinstance(rad,(list,tuple)) else rad
        v.extend(p+r*(cos(tau*j/N)*u+sin(tau*j/N)*w) for j in range(N))
    f=[]
    for i in range(len(pts) if closed else len(pts)-1):
        h=(i+1)%len(pts)
        for j in range(N):f.append((i*N+j,i*N+(j+1)%N,h*N+(j+1)%N,h*N+j))
    if not closed:f.extend([tuple(reversed(range(N))),tuple(range((len(pts)-1)*N,len(pts)*N))])
    return mesh(n,v,f,m)
def disc_points(x,y,z,r,N=24):
    return [(x+r*cos(tau*i/N),y+r*sin(tau*i/N),z) for i in range(N)]
def lathe(n,profile,m,N=14):
    v=[(r*cos(i*tau/N),r*sin(i*tau/N),z) for z,r in profile for i in range(N)]
    f=[tuple(reversed(range(N))),tuple(range(len(v)-N,len(v)))]
    f.extend((j*N+i,j*N+(i+1)%N,(j+1)*N+(i+1)%N,(j+1)*N+i) for j in range(len(profile)-1) for i in range(N))
    return mesh(n,v,f,m)
def mark(n,pts,w,m,axis='Z'):
    """Grafismo de baixa espessura, com largura constante."""
    verts=[]
    for i,p in enumerate(pts):
        v=Vector(p);d=(Vector(pts[min(i+1,len(pts)-1)])-Vector(pts[max(i-1,0)])).normalized()
        cross=d.cross(Vector((0,0,1) if axis=='Z' else (0,1,0))).normalized()*w/2
        verts.extend((v+cross,v-cross))
    return mesh(n,verts,[(i,i+1,i+3,i+2) for i in range(0,len(verts)-2,2)],m)
def cut(o,c):
    bpy.ops.object.select_all(action='DESELECT');o.select_set(True);bpy.context.view_layer.objects.active=o
    mod=o.modifiers.new('Cavidade','BOOLEAN');mod.operation='DIFFERENCE';mod.object=c
    bpy.ops.object.modifier_apply(modifier=mod.name)
    parts[c.name].remove(c) if c.name in parts and c in parts[c.name] else None
    bpy.data.objects.remove(c,do_unlink=True)
    for k in list(parts):
        if not parts[k]:del parts[k]
def leaf(n,p,d,m):
    x,y,z=p;dx,dy,dz=d
    return mesh(n,[(x,y,z),(x+dx*.36-dy*.37,y+dy*.36+dx*.37,z+dz*.36),(x+dx,y+dy,z+dz),(x+dx*.38+dy*.29,y+dy*.38-dx*.29,z+dz*.38)],[(0,1,2,3)],m)
def tint(n,c,metal=0,alpha=1,glow=0):
    new_color(n,c,glow)
    m=palette[n];m.diffuse_color=(*c,alpha)
    b=m.node_tree.nodes.get('Principled BSDF')
    for k,v in [('Metallic',metal),('Alpha',alpha),('Roughness',.24)]:b.inputs[k].default_value=v
tint('patina',(.054,.21,.145),.32)
tint('bronze',(.61,.295,.07),.7)
tint('molhado',(.08,.095,.096),.12)
tint('chapa',(.088,.117,.132),.62)
tint('rebite',(.31,.34,.35),.64)
def profile(n,points,m,N=12):
    v=[(x+r*cos(i*tau/N),y+r*sin(i*tau/N),z) for x,y,z,r in points for i in range(N)]
    return mesh(n,v,[(j*N+i,j*N+(i+1)%N,(j+1)*N+(i+1)%N,(j+1)*N+i) for j in range(len(points)-1) for i in range(N)],m)
def prism(n,pts,depth,m):
    l=len(pts)
    mesh(n,[(x,y+d,z) for d in (-depth/2,depth/2) for x,y,z in pts],[tuple(range(l)),tuple(range(l,2*l))]+[(i,(i+1)%l,l+(i+1)%l,l+i) for i in range(l)],m)
new_color('cal',(.78,.675,.487))
new_color('mata',(.025,.109,.047))
new_color('folha',(.076,.198,.069))
new_color('casaca',(.019,.017,.032))
new_color('capa',(.059,.035,.048))
new_color('olho',(1,.63,.025),.52)
new_color('ocre',(.65,.273,.106))
new_color('sol',(.87,.51,.224))
new_color('sulco',(.25,.066,.032))
tint('obsidiana',(.026,.021,.048),.81)
tint('azulado',(.086,.179,.295),.78)
tint('noite',(.03,.041,.064),.68)
tint('alarme',(1,.009,.001),.1,1,3)
def bands(n,rows,colors,closed=True):
    N=len(rows[0]);faces=[]
    for j in range(len(rows)-1):
        for i in range(N if closed else N-1):
            a=j*N+i;b=j*N+(i+1)%N
            faces.append((a,b,b+N,a+N))
    o=mesh(n,sum(rows,[]),faces,colors[0])
    for c in colors[1:]:o.data.materials.append(palette[c])
    for f in o.data.polygons:f.material_index=(f.index//(N if closed else N-1))%len(colors)
    return o
new_color('neve',(.824,.913,1))
new_color('geada',(.522,.695,.806))
new_color('xisto',(.077,.104,.151))
new_color('ardosia',(.139,.174,.214))
new_color('casca',(.134,.071,.048))
new_color('cerne',(.404,.217,.11))
new_color('pinho',(.022,.083,.072))
new_color('agulhas',(.055,.158,.134))
tint('gelo',(.255,.647,.867),.06,.73)
tint('cristal',(.048,.624,1),.1,.92,.46)
tint('fissura',(.569,.852,1),0,1,.24)
palette['gelo'].node_tree.nodes.get('Principled BSDF').inputs['Roughness'].default_value=.1
def oval(n,x,y,z,w,h,m,N=8):
    return mesh(n,[(x+w*cos(i*tau/N),y+h*sin(i*tau/N),z) for i in range(N)],[tuple(range(N))],m)
def loft(n,levels,m,N=12,axis='Z',seed=0,rough=0):
    rng=random.Random(seed)
    offsets=[1+rng.uniform(-rough,rough) for i in range(N)]
    v=[]
    for x,y,z,w,d in levels:
        for i,q in enumerate(offsets):
            a=tau*i/N
            u=q*w*cos(a);t=q*d*sin(a)
            v.append((x+u,y+t,z) if axis=='Z' else (x+u,y,z+t))
    f=[tuple(reversed(range(N))),tuple(range(len(v)-N,len(v)))]
    f.extend((j*N+i,j*N+(i+1)%N,(j+1)*N+(i+1)%N,(j+1)*N+i) for j in range(len(levels)-1) for i in range(N))
    return mesh(n,v,f,m)
def shard(n,a,b,w,m='cristal',N=6):
    a,b=Vector(a),Vector(b);d=b-a
    u=d.orthogonal().normalized()*w;v=d.normalized().cross(u)
    pts=[a+d*t+r*(u*cos(i*tau/N)+v*sin(i*tau/N)) for t,r in [(0,.75),(.68,1)] for i in range(N)]+[b]
    return mesh(n,pts,[tuple(range(N))]+[(i,(i+1)%N,N+(i+1)%N,N+i) for i in range(N)]+[(N+i,N+(i+1)%N,2*N) for i in range(N)],m)
def snow(n,x,y,z,w,d,h,seed=1,N=10):
    return loft(n,[(x,y,z,w*.92,d*.92),(x,y,z+h*.45,w,d),(x+w*.04,y,z+h,w*.65,d*.65)],'neve',N,seed=seed,rough=.108)
size=None,2.6,1.6
new_color('pelo',(.078,.101,.148))
new_color('manto',(.034,.048,.081))
new_color('carvao',(.014,.019,.039))
new_color('cinza',(.207,.274,.362))
new_color('prata',(.387,.486,.565))
new_color('fulgor',(.794,.969,1),5)
new_color('frio',(.044,.626,1),1.35)
new_color('focinho',(.006,.01,.019))
B='Corpo';P='Pescoco';C='Cabeca';T='Cauda'
def coat(n,levels,colors,N=14):
    o=loft(n,[(0,y,z,w,h) for y,z,w,h in levels],colors[0],N,'Y')
    for m in colors[1:]:o.data.materials.append(palette[m])
    for f in o.data.polygons[2:]:
        h=sin(((f.index-2)%N+.5)*tau/N)
        f.material_index=0 if h>.42 else 1 if h>-.47 else 2
    return o
def tuft(n,a,b,r,m,N=5):
    return tube(n,a,b,r,m,N,.002)
coat(B,[(-.694,.863,.125,.162),(-.584,.892,.292,.359),(-.424,.912,.319,.407),(-.19,.907,.294,.377),(.103,.913,.233,.277),(.324,.899,.206,.228),(.53,.842,.252,.294),(.704,.82,.206,.244),(.79,.846,.116,.148)],['manto','pelo','cinza'],16)
loft(P,[(0,-.494,.639,.22,.165),(0,-.54,.85,.323,.307),(0,-.611,1.066,.344,.34),(0,-.656,1.246,.281,.337),(0,-.737,1.363,.187,.212)],'manto',14)
# Ruff and crest
for i in range(6):
    y=-.682+.148*i
    tuft(B if i>=3 else P,(0,y,1.198-.019*i),(0,y+.284,1.46-.044*i),.141-.006*i,'manto' if i%2 else 'pelo')
for s in [-1,1]:
    for i in range(6):
        y=-.774+.091*i
        tuft(P,(s*.166,y,1.207-.045*i),(s*(.371+.049*sin(i*2)),y+.184,1.063-.054*i),.122,'pelo' if i%2==0 else 'manto')
    for i in range(4):
        tuft(B,(s*(.207-.012*i),-.27+.162*i,.796),(s*(.282-.023*i),.012+.162*i,.609+.018*i),.084,'pelo')
    tuft(B,(s*.16,.626,.89),(s*.244,.841,.619),.093,'manto')
    tuft(P,(s*.233,-.68,1.073),(s*.316,-.701,.726),.118,'cinza')
    tuft(P,(s*.159,-.777,1.114),(s*.199,-.823,.665),.124,'prata')
tuft(P,(0,-.739,1.086),(0,-.81,.604),.176,'cinza')
for s in [-1,1]:
    tuft(P,(s*.137,-.628,1.283),(s*.26,-.174,1.286),.117,'manto')
    tuft(B,(s*.129,-.347,1.175),(s*.217,-.011,1.196),.114,'pelo')
# Angular brow, cheeks, jaw and tapered muzzle
coat(C,[(-1.278,1.139,.083,.068),(-1.176,1.159,.111,.085),(-1.045,1.212,.134,.121),(-.966,1.266,.213,.168),(-.84,1.285,.257,.206),(-.713,1.282,.207,.182),(-.635,1.233,.14,.124)],['pelo','cinza','prata'],14)
coat(C,[(-1.246,1.052,.078,.039),(-1.165,1.061,.101,.048),(-.997,1.094,.149,.079),(-.831,1.146,.175,.102)],['carvao','prata','cinza'],10)
ball(C,(0,-1.29,1.143),(.098,.059,.066),'focinho')
for s in [-1,1]:
    # Tall outer ear and inset triangular inner ear.
    pts=[(s*x,y,z) for x,y,z in [(.062,-.83,1.403),(.232,-.824,1.335),(.237,-.638,1.368),(.104,-.636,1.419),(.242,-.727,1.706),(.162,-.864,1.411)]]
    mesh(C,pts,[(0,1,2,3),(0,3,4),(3,2,4),(2,1,4),(1,5,4),(5,0,4),(0,5,1)],'manto')
    mesh(C,[(s*x,y,z) for x,y,z in [(.107,-.857,1.414),(.213,-.851,1.392),(.228,-.768,1.627),(.167,-.869,1.435)]],[(0,1,3),(1,2,3),(2,0,3)],'carvao')
    for i in range(3):
        tuft(C,(s*.143,-.891+.059*i,1.237-.032*i),(s*(.324+.028*i),-.767+.065*i,1.139-.068*i),.103,'cinza' if i==0 else 'pelo')
    for m,w,d,h in [('carvao',.103,.041,.051),('fulgor',.072,.047,.023)]:
        o=ball(C,(s*.144,-1.016 if m=='carvao' else -1.028,1.278),(w,d,h),m)
        o.rotation_euler=(0,-s*.37,s*.53)
    tube(C,(s*.05,-1.048,1.291),(s*.245,-.91,1.379),.031,'manto',6,.047)
    path(C,[(s*.069,-1.262,1.084),(s*.102,-1.151,1.081),(s*.143,-1.019,1.121),(s*.19,-.934,1.132)],.009,'focinho',5)
    for y,x,z in [(-1.167,.102,1.085),(-1.066,.135,1.112)]:
        tuft(C,(s*x,y,z),(s*x,y-.006,z-.059),.016,'geada')
    tuft(C,(s*.169,-.944,1.153),(s*.217,-.888,1.006),.061,'prata')
# Crystals, separate from the mane.
piv={}
tint('cristal_azul',(.004,.229,.719),.15,1,.49)
for j,s in enumerate([-1,0,1],1):
    n='cristal_peito_'+str(j)
    a=(s*.152,-.756,.886-.07*abs(s));piv[n]=a
    shard(n,a,(s*.303,-1.011+.061*abs(s),.609+.073*abs(s)),.095 if s==0 else .073,"cristal_azul")
    o=parts[n][0];o.data.materials.append(palette['frio'])
    for k in [2,5,8,11]:o.data.polygons[k].material_index=1
# Anatomical volumes for the legs with paw pads, toes and ice claws.
joints={}
for s,k in [(-1,'D'),(1,'E')]:
    for front in [True,False]:
        key=('F' if front else 'T')+k
        l='Perna_'+key;q='Canela_'+key
        y=(-.449 if front else .534)+s*(.025 if front else -.047);x=s*(.215 if front else .185)
        a=(x,y,.967 if front else .88);b=(x,y+(.067 if front else -.159),.533 if front else .511)
        ankle=(s*.231,y+(-.057 if front else .092),.124)
        joints[key]=(a,b,ankle)
        if front:
            loft(l,[(x,y,.995,.149,.206),(s*.243,y-.028,.84,.147,.197),(s*.239,y+.026,.657,.118,.139),(x,y+.07,.502,.084,.099)],'pelo',10)
            ball(l,(s*.226,y,.966),(.144,.21,.251),'manto')
            tuft(l,(x,y+.11,.756),(s*.262,y+.261,.571),.08,'pelo')
            loft(q,[(*b,.091,.091),(s*.225,y,.361,.073,.072),(s*.231,y-.067,.193,.059,.062),(*ankle,.069,.076)],'cinza',9)
        else:
            loft(l,[(x,y,.996,.111,.15),(x,y,.831,.148,.221),(x,y-.043,.684,.151,.214),(*b,.1,.112)],'pelo',12)
            ball(l,(x,y,.809),(.143,.224,.25),'pelo')
            loft(q,[(*b,.106,.125),(s*.213,y+.138,.327,.069,.093),(s*.223,y+.138,.237,.06,.066),(*ankle,.06,.068)],'cinza',9)
            tuft(q,(s*.211,y+.111,.356),(s*.222,y+.234,.335),.065,'pelo')
        ball(q,ankle,(.079,.088,.092),'manto')
        px,py,_=ankle
        ball(q,(px,py-.052,.073),(.109,.134,.073),'pelo')
        for i in [-1,0,1]:
            t=py-.142+.021*abs(i)
            ball(q,(px+.061*i,t,.051),(.047,.078,.051),'cinza',1)
            shard(q,(px+.061*i,t-.029,.061),(px+.073*i,t-.139,.008),.023,'gelo',5)
coat(T,[(.641,.914,.098,.124),(.789,.864,.151,.159),(.93,.721,.177,.198),(1.07,.55,.163,.199),(1.184,.436,.109,.134),(1.33,.375,.009,.008)],['manto','pelo','cinza'],10)
for i in range(4):
    y=.755+.108*i
    tuft(T,(0,y,.86-i*.142),(0,y+.223,.542-.093*i),.107,'cinza' if i>1 else 'pelo')
def rig(meshes,factors):
    arm=bpy.data.armatures.new('Lobo_da_Cerracao')
    o=bpy.data.objects.new('Lobo_Rig',arm);scene.collection.objects.link(o)
    bpy.ops.object.select_all(action='DESELECT');o.select_set(True);bpy.context.view_layer.objects.active=o
    bpy.ops.object.mode_set(mode='EDIT')
    def bone(n,a,b,p=None):
        q=arm.edit_bones.new(n);q.head=Vector(a)*factors;q.tail=Vector(b)*factors
        if p:q.parent=arm.edit_bones[p]
    bone('Raiz',(0,0,0),(0,0,.31))
    bone(B,(0,.49,.88),(0,-.47,.94),'Raiz')
    bone(P,(0,-.47,.94),(0,-.71,1.231),B)
    bone(C,(0,-.71,1.231),(0,-1.21,1.15),P)
    bone(T,(0,.597,.89),(0,1.224,.414),B)
    for key,(a,b,c) in joints.items():
        bone('Perna_'+key,a,b,'Raiz');bone('Canela_'+key,b,c,'Perna_'+key)
    bpy.ops.object.mode_set(mode='OBJECT')
    for n,obj in meshes.items():
        g=obj.vertex_groups.new(name=P if n in piv else n)
        g.add(list(range(len(obj.data.vertices))),1,'REPLACE')
        mod=obj.modifiers.new('Esqueleto','ARMATURE');mod.object=o;obj.parent=o
    from mathutils import Quaternion
    for frame in range(1,34,2):
        a=tau*(frame-1)/32;w=(1-cos(a))*.5
        for n,axis,angle in [(B,(1,0,0),-.013*w),(P,(1,0,0),-.037*w+.008*sin(a)),(C,(1,0,0),.043*w-.018*sin(a)),(T,(0,0,1),.14*sin(a))]:
            p=o.pose.bones[n];r=p.bone.matrix_local.to_quaternion()
            rot=Quaternion(axis,angle)
            if n==C:rot=Quaternion((0,0,1),.046*sin(a))@rot
            if n==T:rot=rot@Quaternion((1,0,0),-.071*w)
            p.rotation_quaternion=r.inverted()@rot@r
            p.keyframe_insert('rotation_quaternion',frame=frame,group=n)
        p=o.pose.bones[B];p.scale=(1+.024*w,1,1+.029*w);p.keyframe_insert('scale',frame=frame,group=B)
    act=o.animation_data.action;act.name='Animation'
    for fc in getattr(act,'fcurves',[]):fc.modifiers.new('CYCLES')
    scene.frame_start=1;scene.frame_end=33;scene.frame_set(1)
    arm.display_type='STICK'
finish('lobo_ceracao',piv,rig,6000)
