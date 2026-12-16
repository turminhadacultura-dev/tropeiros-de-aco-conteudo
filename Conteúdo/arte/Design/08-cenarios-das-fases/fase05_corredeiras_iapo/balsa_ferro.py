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
    if rig:rig(meshes)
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
def prop(n,x,y,z,k):
    tube(n,(x,y-.14*k,z),(x,y+.11*k,z),.041*k,'ferro',10)
    tube(n,(x,y-.05*k,z),(x,y+.056*k,z),.083*k,'ferrugem',10)
    for i in range(4):
        a=i*pi/2
        prism(n,[(x+k*(u*cos(a)-v*sin(a)),y+k*.32*u,z+k*(v*cos(a)+u*sin(a))) for u,v in [(-.035,.046),(-.113,.227),(-.087,.317),(.016,.35),(.103,.314),(.092,.214),(.038,.048)]],.029*k,'chapa')
        ball(n,(x+.053*k*cos(a),y+.057*k,z+.053*k*sin(a)),(.011*k,)*3,'bronze',1)
def wheel(n,x,y,z,k):
    ring(n,(x,y,z),.1*k,.078*k,.021*k,'bronze',16,'Z')
    for a in [0,pi/2]:box(n,(x,y,z),(.174*k,.014*k,.014*k),'latao',a)
    cylinder(n,(x,y,z),.024*k,.035*k,'latao',6)
def anchor(n,x,y,z,k):
    def p(u,v):return (x+k*u,y,z+k*v)
    tube(n,p(0,.034),p(0,.733),.042*k,'chapa',7,.023*k)
    tube(n,p(-.225,.587),p(.225,.587),.026*k,'ferrugem',8)
    ring(n,p(0,.773),.076*k,.048*k,.036*k,'ferro',12)
    for s in [-1,1]:
        path(n,[p(0,.037),p(.133*s,.084),p(.223*s,.172),p(.26*s,.25)],.032*k,'ferro',5)
        prism(n,[p(.161*s,.236),p(.297*s,.337),p(.294*s,.17)],.041*k,'ferrugem')
size=3.5,9,3.8
piv={}
for i in range(9):
    x=(i-4)*.37
    tube('toras',(x,-3.91+.028*cos(i),.42),(x,3.98,.42),.193,'madeira' if i%2 else 'barro',9)
    tube('toras',(x,-3.93+.028*cos(i),.42),(x,-3.89+.028*cos(i),.42),.144,'corda',9)
box('conves',(0,0,.681),(3.38,7.82,.18),'madeira')
for s in [-1,1]:
    for j in range(6):
        y=(j-2.5)*1.282
        box('couraça',(1.646*s,y,.695),(.133,1.258,.53),'chapa' if j%2 else 'ferro')
        for d in [-.47,.47]:
            tube('rebites',(s*1.7,y+d,.819),(s*1.75,y+d,.819),.046,'rebite',5)
    for y in [-3.3,-2.3,2.3,3.3]:
        cylinder('cunhos',(s*1.42,y,.91),.088,.31,'chapa',8)
        cylinder('cunhos',(s*1.42,y,1.061),.122,.053,'ferrugem',8)
    n='helice_'+str(1 if s<0 else 2)
    piv[n]=(s*.914,4.21,.621)
    prop(n,*piv[n],1.75)
    tube('mancais',(s*.914,3.69,.621),(s*.914,4.09,.621),.162,'chapa',10)
    beam('proa',(s*1.59,-3.65,.7),(0,-4.51,.7),.22,'ferro',.39)
    box('cabine',(s*1.148,0,1.89),(.045,2.94,.327),'escuro')
    for j in [-1,0,1]:box('cabine',(s*1.18,j*1.14,1.89),(.09,.134,.35),'ferro')
for z,h,w,d,m in [(1.247,.96,2.36,3,'chapa'),(1.853,.283,2.29,2.93,'escuro'),(2.18,.384,2.36,3,'ferro'),(2.409,.121,2.64,3.24,'ferrugem'),(2.498,.076,2.68,3.29,'chapa')]:
    box('cabine',(0,0,z),(w,d,h),m)
for x in [-1.116,-.38,.38,1.116]:
    box('cabine',(x,-1.49,1.869),(.124,.117,.36),'chapa')
    for z in [1,1.58,2.21]:tube('rebites',(x,-1.495,z),(x,-1.54,z),.042,'rebite',5)
for i in range(3):
    x=(i-1)*.839
    cylinder('tubos',(x,-.79,2.69),.09,.347,'bronze',8)
    cylinder('tubos',(x,-.79,2.59),.182,.097,'patina',8)
    n='valvula_'+str(i+1);piv[n]=(x,-.79,2.87)
    wheel(n,*piv[n],2.94)
ring('chamine',(-.48,.722,3.01),.29,.231,1.023,'chapa',12,'Z')
for z in [2.69,3.42]:cylinder('chamine',(-.48,.722,z),.321,.093,'ferrugem',12)
cylinder('chamine',(-.48,.722,3.478),.229,.012,'escuro')
anchor('ancora',-.903,-3.992,.17,1.35)
tube('suporte_ancora',(-.903,-3.993,1.218),(-.903,-3.47,.78),.049,'ferrugem',8)
cylinder('mastro',(.34,.953,3.15),.039,1.3,'madeira',8)
prism('bandeira',[(.34,.95,3.74),(1.52,.95,3.63),(1.34,.95,3.36),(1.57,.95,3.03),(.34,.95,3.12)],.025,'escuro')
prism('corvo',[(x,.923,z) for x,z in [(.58,3.41),(.62,3.54),(.79,3.596),(.968,3.536),(1.238,3.356),(1.29,3.222),(.956,3.349),(.79,3.284),(.63,3.315)]],.012,'branco')
tube('corvo',(.806,.9,3.444),(.806,.934,3.444),.071,'escuro',7)
finish('balsa_ferro',piv,cap=4500)
