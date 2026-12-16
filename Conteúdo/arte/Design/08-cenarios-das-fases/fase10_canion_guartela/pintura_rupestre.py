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
size=2.4,.1,1.6
outline=[(-1.18,.21),(-.86,.039),(-.161,0),(.18,.05),(.93,.034),(1.2,.257),(1.17,1.24),(.971,1.517),(.349,1.6),(-.475,1.581),(-.953,1.43),(-1.2,1.187)]
prism('rocha',[(x,0,z) for x,z in outline],.08,'rosa')
for i,(x,z) in enumerate(outline):
    a,b=outline[(i+1)%len(outline)]
    mesh('borda',[(x,-.04,z),(a,-.04,b),(a*.934,-.047,.8+.934*(b-.8)),(x*.934,-.047,.8+.934*(z-.8))],[(0,1,2,3)],'estrato' if i%2 else 'argila')
def line(points,width=.027,m='pintura'):
    mark('figuras',[(x,-.0458-.00019*len(parts['figuras']),z) for x,z in points],width,m,'Y')
def spot(x,z,w,h,m='pintura'):
    mesh('figuras',[(x+w*cos(i*tau/10),-.046-.00022*len(parts['figuras']),z+h*sin(i*tau/10)) for i in range(10)],[tuple(range(10))],m)
for x,b,k in [(-.794,.467,1),(-.282,.504,.837)]:
    def L(points,w=.03):line([(x+a*k,b+h*k) for a,h in points],w*k)
    spot(x,b+.536*k,.12*k,.057*k)
    spot(x-.073*k,b+.594*k,.042*k,.047*k);spot(x+.076*k,b+.594*k,.042*k,.047*k)
    L([(0,.49),(0,.185)],.078)
    for s in [-1,1]:
        L([(0,.213),(.112*s,.143),(.073*s,.02),(.16*s,0)],.043)
    L([(-.192,.254),(-.139,.376),(0,.427),(.102,.325),(.197,.42)])
    L([(.182,-.022),(.208,.648)],.024)
spot(.529,.757,.278,.126)
spot(.851,.832,.122,.113)
for s in [-1,1]:spot(.851+.083*s,.935,.044,.047)
for x in [.303,.429,.653,.773]:line([(x,.739),(x-.028,.583),(x+.011,.456),(x+.076,.436)],.047)
line([(.314,.776),(.173,.854),(.083,1.014),(.126,1.107),(.204,1.069)],.043)
for i in range(7):spot(.36+i*.055,.756+.047*(-1)**i,.019,.021,'calcario')
for x in [.81,.885]:spot(x,.837,.017,.018,'calcario')
spot(.54,1.215,.105,.105,'calcario')
for i in range(12):
    a=tau*i/12
    line([(.54+t*cos(a),1.215+t*sin(a)) for t in [.132,.217]],.023,'calcario')
for j in [0,1]:line([(-.94+.054*i,.216+.082*j+.041*sin(i*.75)) for i in range(36)],.023,'calcario')
finish('pintura_rupestre')
