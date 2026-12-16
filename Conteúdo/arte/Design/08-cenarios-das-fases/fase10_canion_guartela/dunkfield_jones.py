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
new_color('estrato',(.433,.158,.123))
new_color('rosa',(.619,.273,.186))
new_color('vinho',(.196,.056,.043))
new_color('argila',(.304,.104,.069))
new_color('goiva',(.078,.03,.026))
new_color('pintura',(.314,.029,.013))
new_color('calcario',(.931,.802,.553))
tint('ouro',(.854,.469,.118),.77)
tint('cobre',(.471,.165,.057),.72)
tint('aco',(.067,.091,.14),.7)
tint('roxo',(.362,.042,1),.1,1,3)
tint('luz_azul',(.013,.451,1),.08,1,3.2)
tint('luz_vermelha',(1,.034,.016),.08,1,3.2)
tint('vidro',(.421,.757,.916),.06,.18)
def disc(n,p,r,h,m,N=16):
    return cylinder(n,p,r,h,m,N,(pi/2,0,0))
def spin(o,axis,turns,period=96):
    from mathutils import Vector
    for frame in range(1,period+2,4):
        o.rotation_euler[axis]=tau*turns*(frame-1)/period
        o.keyframe_insert(data_path='rotation_euler',index=axis,frame=frame)
    act=o.animation_data.action;act.name='Giro_'+o.name
    curves=act.fcurves if hasattr(act,'fcurves') else act.layers[0].strips[0].channelbags[0].fcurves
    for fc in curves:
        for p in fc.keyframe_points:p.interpolation='LINEAR'
        fc.modifiers.new('CYCLES')
    scene.frame_end=period+1;scene.frame_set(1)
boss=False
from mathutils import Quaternion
size=None,None,1.35 if boss else 1.2
new_color('pele_corvo',(.099,.158,.115))
new_color('queixo',(.196,.239,.145) if boss else (.483,.513,.196))
new_color('cicatriz',(.365,.273,.19))
new_color('veludo',(.011,.009,.024))
new_color('grafite',(.029,.029,.052))
new_color('roxo_escuro',(.106,.028,.126))
new_color('bota',(.034,.021,.023) if boss else (.101,.045,.021))
new_color('casaca_PO',(.225,.088,.038))
new_color('gola',(.36,.154,.053))
new_color('colete',(.031,.167,.162))
new_color('couros',(.117,.044,.021))
new_color('iris',(1,.574,.025) if boss else (.946,.47,.034),.56 if boss else .15)
tint('lente',(.043,.398,.459),.48)
skin='pele_corvo' if boss else 'pele'
C='Cabeca';T='Tronco';H='Quadril'
# Cabeça, maxilar e linha da boca
zc=.997 if boss else .943
w=.247 if boss else .176
d=.185 if boss else .141
joints={}
ball(C,(0,-.021,zc),(w,d,w*.616),skin,3)
ball(C,(0,-.054,zc-w*.209),(w*.932,d*.941,w*.392),'queixo')
ball(C,(0,-.061,zc+.002),(w*.973,d*.966,w*.429),skin)
def mouth(u):
    drop=(.002+.024*u**4+.012*u) if boss else (.031*u*u)
    return (w*.82*u,-.065-d*.958*math.sqrt(1-(.854*u)**2),zc-.034+drop)
path(C,[mouth(j/8) for j in range(-8,9)],.005 if boss else .0038,'casaca',5)
for s in [-1,1]:
    x=s*w*.542;z=zc+w*.353
    ball(C,(x,-d*.619,z),(.374*w,.386*w,.363*w),skin)
    ball(C,(x,-d*.99,z),(.303*w,.171*w,(.173 if boss else .296)*w),'veludo').rotation_euler.y=-s*.231
    ball(C,(x,-d*1.047,z),(.263*w,.17*w,(.11 if boss else .259)*w),'iris').rotation_euler.y=-s*(.292 if boss else .03)
    ball(C,(x*.935,-d*1.259,z),(.063*w,.052*w,.099*w if boss else .169*w),'veludo',2)
    if not boss:ball(C,(x*.935-.004,-d*1.313,z+.013),(.006,.003,.006),'branco',1)
    ball(C,(s*w*.206,-.061-d*.921,zc+.034),(.044*w,.031*w,.039*w),'mata',1)
    if boss:
        tube(C,(s*.056,-.217,z-.003),(s*.214,-.166,z+.068),.022,skin,7,.03)
    else:
        path(C,[(x-.046,-.174,z+.039),(x,-.185,z+.055+.012*s),(x+.047,-.168,z+.038)],.007,'musgo',5)
if boss:
    for j in range(2):
        path(C,[(-.201+.021*j,-.158,1.137),(-.17+.021*j,-.21,1.113),(-.144+.021*j,-.23,1.073),(-.126+.021*j,-.212,1.044),(-.098+.021*j,-.227,.995)],.0042,'cicatriz',5)
    lathe(C,[(1.151,.153),(1.152,.376),(1.178,.388),(1.186,.362),(1.182,.209),(1.315,.181),(1.348,.143),(1.33,.104)],'veludo',28).scale.y=.911
    cylinder(C,(0,0,1.218),.211,.056,'roxo_escuro',24,r2=.199).scale.y=.916
    ring(C,(0,0,1.176),.388,.375,.008,'grafite',28,'Z').scale.y=.911
    for j in range(3):
        a=Vector((.15,-.115,1.207));u=Vector((.24+.035*j,.138,.198-.072*j))
        path(C,[a,a+u*.55+Vector((0,0,.025)),a+u],.005,'capa',4)
        side=Vector((-.022,0,.039))
        mesh(C,[a,a+u*.37+side,a+u*.81+side*.6,a+u,a+u*.72-side*.49,a+u*.27-side*.6,a+u*.51+Vector((0,-.018,.018))],[(k,(k+1)%6,6) for k in range(6)],'grafite' if j==1 else 'veludo')
        for i in range(5):
            for s in [-1,1]:
                q=a+u*(.129+.128*i)+Vector((0,0,.016))
                t=q+u*.325+Vector((-.014*s,0,.039*s*(1-i*.098)))
                mesh(C,[q,t,q+u*.124,q+u*.31+Vector((-.012*s,.005,.023*s))],[(0,1,3),(0,3,2)],'grafite' if (i+j)%2 else 'noite')
    disc(C,(0,-.193,1.218),.038,.014,'bronze',10)
    prism(C,[(-.019,-.207,1.234),(.014,-.207,1.227),(.028,-.207,1.211),(.01,-.207,1.213),(-.014,-.207,1.204)],.008,'veludo')
    disc(C,(-.003,-.213,1.22),.005,.003,'ouro',6)
else:
    # Óculos apoiados na testa, duas lentes turquesa.
    ring(C,(0,0,1.04),.173,.15,.032,'couros',20,'Z').scale.y=.861
    for s in [-1,1]:
        x=s*.075
        disc(C,(x,-.166,1.101),.074,.068,'couros')
        ring(C,(x,-.206,1.101),.071,.051,.031,'bronze',16)
        disc(C,(x,-.215,1.101),.052,.012,'lente')
        beam(C,(x-.03,-.223,1.106),(x-.008,-.223,1.131),.006,'cal')
        box(C,(s*.153,-.141,1.081),(.025,.061,.045),'bronze')
    box(C,(0,-.191,1.097),(.068,.027,.019),'ouro')
    ball(C,(0,-.016,1.041),(.149,.123,.064),skin)
# Troncos
if boss:
    ball(H,(0,0,.396),(.212,.159,.129),'grafite')
    cylinder(T,(0,0,.876),.149,.182,skin,14)
    loft(T,[(0,0,.433,.183,.131),(0,0,.584,.221,.16),(0,0,.734,.264,.181),(0,0,.821,.224,.151),(0,0,.895,.126,.114)],skin,16)
    for s in [-1,1]:ball(T,(s*.099,-.112,.746),(.146,.098,.114),skin)
    cylinder(H,(0,0,.482),.218,.073,'bota',18).scale.y=.786
    box(H,(0,-.175,.482),(.119,.023,.067),'bronze')
    box(H,(0,-.191,.482),(.081,.012,.042),'veludo')
    # Poncho, abertura frontal e barra debruada.
    for s in [-1,1]:
        rows=[]
        for w1,d1,z1,ang in [(.168,.159,.912,.028),(.217,.211,.854,.38),(.207,.223,.736,1.033),(.228,.187,.508,.785),(.278,.217,.302,.545),(.28,.219,.281,.542),(.282,.22,.261,.54)]:
            rows.append([(s*w1*sin(a),-d1*cos(a),z1-.026*cos(a*4)-(.024 if s<0 else 0)*sin(a)) for a in [ang+(pi-ang)*i/12 for i in range(13)]])
        bands(T,rows,['veludo','grafite','veludo','veludo','roxo_escuro','veludo'],False)
        path(T,[row[0] for row in rows],.006,'grafite',4)
    lathe(T,[(.829,.172),(.87,.194),(.931,.152)],'veludo',16).scale.y=.92
    # Insígnia do Bando do Corvo
    prism(T,[(x,-.222,z) for x,z in [(-.064,.845),(-.048,.887),(-.014,.892),(.025,.876),(.069,.837),(.076,.811),(.028,.839),(-.007,.822),(-.04,.823)]],.012,'cal')
    disc(T,(-.013,-.234,.86),.014,.012,'veludo',8)
    for i in range(3):beam(T,(.028+i*.052,-.205,.787),(.078+i*.046,-.21+.005*i,.722),.006,'cicatriz')
else:
    ball(H,(0,0,.414),(.119,.098,.104),'azul')
    cylinder(T,(0,0,.839),.081,.135,skin,12)
    loft(T,[(0,0,.421,.123,.09),(0,0,.58,.105,.094),(0,0,.732,.132,.101),(0,0,.822,.099,.079)],'colete')
    for s in [-1,1]:
        rows=[]
        for w1,d1,z1,ang in [(.112,.109,.832,.335),(.147,.129,.761,.471),(.132,.114,.59,.566),(.146,.121,.441,.589),(.178,.137,.246,.75),(.182,.138,.23,.771)]:
            rows.append([(s*w1*sin(a),-d1*cos(a),z1+.035*cos(a)) for a in [ang+(pi-ang)*i/10 for i in range(11)]])
        bands(T,rows,['casaca_PO']*4+['gola'],False)
        prism(T,[(s*x,-.127,z) for x,z in [(.036,.825),(.107,.796),(.074,.756),(.1,.741),(.049,.626),(.042,.73)]],.009,'gola')
        box(T,(s*.117,-.085,.453),(.089,.041,.054),'couros',s*.653)
    for i in range(5):ball(T,(0,-.1,.535+.047*i),(.009,)*3,'ouro',1)
    lathe(T,[(.791,.087),(.813,.099),(.844,.086)],'cal',12)
    for s in [-1,1]:tube(T,(0,-.104,.795),(s*.049,-.11,.798),.012,'vinho',6,.025)
    disc(T,(.079,-.144,.619),.044,.019,'bronze')
    disc(T,(.079,-.156,.619),.034,.007,'calcario')
    for dx,dz in [(.012,.014),(-.007,.023)]:beam(T,(.079,-.163,.619),(.079+dx,-.163,.619+dz),.003,'madeira')
    path(T,[(.079,-.142,.66),(.076,-.146,.688),(.029,-.129,.589),(-.021,-.128,.568),(-.067,-.121,.631)],.0038,'ouro',5)
# Braços, luvas e botas
for s,k in [(-1,'D'),(1,'E')]:
    b='Braco_'+k;f='Antebraco_'+k;l='Perna_'+k;q='Canela_'+k
    if boss:
        sh=(s*.204,0,.795);el=(s*.301,-.008,.603);ha=(s*.344,-.083,.409)
        hp=(s*.11,0,.404);kn=(s*.14,-.017,.251);fo=(s*.149,0,.069)
        ball(b,sh,(.096,.119,.112),skin)
        tube(b,sh,el,.091,skin,12,.064)
        ball(b,(s*.263,-.034,.697),(.088,.087,.105),skin)
        ball(f,el,(.076,.081,.076),skin)
        tube(f,el,ha,.088,skin,12,.059)
        ball(f,(s*.321,-.046,.54),(.092,.086,.107),skin)
        tube(f,Vector(el).lerp(Vector(ha),.572),Vector(el).lerp(Vector(ha),.87),.088,'bota',12,.073)
        tube(f,Vector(el).lerp(Vector(ha),.62),Vector(el).lerp(Vector(ha),.67),.089,'bronze',12)
        for j in range(3):
            ball(f,(s*(.323+.042*(j-1)),-.147,.385),(.024,.038,.048),skin,1)
        ball(f,ha,(.077,.082,.077),skin)
        ball(f,(s*.291,-.124,.43),(.039,.049,.048),skin,1)
        r=.11
    else:
        sh=(s*.127,0,.764);el=(s*.177,-.015,.592);ha=(s*.191,-.094,.444)
        hp=(s*.072,0,.408);kn=(s*.087,-.012,.233);fo=(s*.099,0,.048)
        ball(b,sh,(.055,.071,.07),'casaca_PO')
        tube(b,sh,el,.052,'casaca_PO',10,.038)
        ball(f,el,(.042,.041,.042),'casaca_PO')
        tube(f,el,ha,.046,'casaca_PO',10,.031)
        tube(f,Vector(el).lerp(Vector(ha),.61),Vector(el).lerp(Vector(ha),.779),.046,'gola',10)
        tube(f,Vector(el).lerp(Vector(ha),.79),ha,.041,'couros',10,.031)
        ball(f,ha,(.039,.047,.051),'couros')
        for j in range(-1,2):ball(f,(s*.194,-.097+.021*j,.411),(.021,.014,.032),'couros',1)
        ball(f,(s*.162,-.124,.449),(.021,.019,.034),'couros',1)
        r=.063
    tube(l,hp,kn,r,'grafite' if boss else 'azul',12,r*.807)
    ball(l,kn,(r*.867,r*.88,r*.823),'grafite' if boss else 'azul')
    tube(q,kn,fo,r*.91,'bota',12,r*.69)
    cylinder(q,(kn[0],kn[1],kn[2]-.018),r,.049,'couros',12)
    box(q,(kn[0],kn[1]-r,kn[2]-.019),(.043,.012,.024),'bronze')
    o=ball(q,(fo[0],-.046,.061 if boss else .049),(r*1.073,r*1.511 if boss else .122,.073 if boss else .052),'bota')
    o=cylinder(q,(fo[0],-.046,.017),r*1.091,.034,'veludo',12);o.scale.y=1.416 if boss else 1.74
    joints[k]=(sh,el,ha,hp,kn,fo)
def rig(meshes,factors):
    # Aplicar a mesma mudança de altura às juntas.
    factor=factors.z
    arm=bpy.data.armatures.new('Esqueleto_Caldeira')
    o=bpy.data.objects.new('Comandante_Rig' if boss else 'Dunkfield_Rig',arm);scene.collection.objects.link(o)
    bpy.ops.object.select_all(action='DESELECT');o.select_set(True);bpy.context.view_layer.objects.active=o
    bpy.ops.object.mode_set(mode='EDIT')
    def bone(n,a,b,p=None):
        t=arm.edit_bones.new(n);t.head=Vector((a[0],a[1],a[2]*factor));t.tail=Vector((b[0],b[1],b[2]*factor))
        if p:t.parent=arm.edit_bones[p]
        if boss and n.startswith(('Braco','Antebraco')):t.head_radius=.093;t.tail_radius=.067
    bone('Raiz',(0,0,0),(0,0,.16))
    bone(H,(0,0,.398),(0,0,.521),'Raiz')
    neck=.899 if boss else .837
    bone(T,(0,0,.521),(0,0,neck),H);bone(C,(0,0,neck),(0,0,1.144),T)
    for k,(sh,el,ha,hp,kn,fo) in joints.items():
        bone('Braco_'+k,sh,el,T);bone('Antebraco_'+k,el,ha,'Braco_'+k)
        bone('Perna_'+k,hp,kn,H);bone('Canela_'+k,kn,fo,'Perna_'+k)
    bpy.ops.object.mode_set(mode='OBJECT')
    for n,obj in meshes.items():
        g=obj.vertex_groups.new(name=n);g.add(list(range(len(obj.data.vertices))),1,'REPLACE')
        obj.modifiers.new('Esqueleto','ARMATURE').object=o;obj.parent=o
    for frame in range(1,34,2):
        t=tau*(frame-1)/32;w=(1-cos(t))*.5;lag=sin(t)
        rotations={T:(-.024*w,.007*lag,0),C:(.027*w+.009*lag,(-.034 if boss else .087)*lag,.014*w if boss else -.067*w)}
        for s,k in [(-1,'D'),(1,'E')]:
            rotations['Braco_'+k]=(.016*w,0,s*(.027*w-.009*lag))
            rotations['Antebraco_'+k]=(-.023*w,0,s*.01*lag)
        for n,rot in rotations.items():
            p=o.pose.bones[n];p.rotation_mode='XYZ';p.rotation_euler=rot;p.keyframe_insert('rotation_euler',frame=frame,group=n)
        p=o.pose.bones[T];p.scale=(1+.011*w,1+.018*w,1+.027*w);p.keyframe_insert('scale',frame=frame,group=T)
    act=o.animation_data.action;act.name='Animation'
    curves=act.fcurves if hasattr(act,'fcurves') else act.layers[0].strips[0].channelbags[0].fcurves
    for fc in curves:fc.modifiers.new('CYCLES')
    scene.frame_start=1;scene.frame_end=33;scene.frame_set(1);arm.display_type='STICK'
finish('comandante_corvo' if boss else 'dunkfield_jones',rig=rig,cap=6000)
