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
tint('cristal',(.045,.39,.95),.12,.76,.25)
tint('vidro',(.39,.75,.95),.08,.24)
tint('espelho',(.48,.78,.96),.52)
tint('ouro',(.89,.52,.12),.68)
tint('aco',(.14,.16,.23),.78)
tint('sombra',(.035,.029,.07),.63)
tint('prata',(.34,.4,.51),.72)
tint('eco',(.18,.65,1),0,1,.65)
def spike(n,x,y,z,r,h,u,v):
    pts=[(x+u*t+r*s*cos(i*tau/6),y+v*t+r*s*sin(i*tau/6),z+h*t) for t,s in [(0,.82),(.74,1)] for i in range(6)]+[(x+u+r*.19,y+v,z+h)]
    mesh(n,pts,[tuple(range(6))]+[(i,(i+1)%6,6+(i+1)%6,6+i) for i in range(6)]+[(6+i,6+(i+1)%6,12) for i in range(6)],'cristal')
def oval(z):
    for r,y,d,m in [(.2,0,.035,'madeira'),(.19,-.013,.018,'latao'),(.171,-.022,.006,'espelho')]:
        cylinder('espelho',(0,y,z),r,d,m,32,(pi/2,0,0)).scale.y=1.17
size=None
tint('luar',(.88,.95,1),0,1,2)
tint('fenda',(.38,.18,1),0,1,3)
C='Cabeca';T='Tronco'
ball('Quadril',(0,0,.32),(.15,.113,.106),'sombra')
ball(T,(0,0,.481),(.163,.126,.18),'aco')
ball(C,(0,-.026,.725),(.227,.166,.139),'aco',3)
ball(C,(0,-.064,.676),(.195,.137,.079),'prata')
path(C,[(i*.031,-.204+.055*(i/5)**2,.688-.011*(i/5)**2) for i in range(-5,6)],.005,'sombra')
lathe(C,[(.85,.156),(.86,.32),(.874,.33),(.882,.173),(.983,.141),(1,.115)],'sombra',32)
ring(C,(0,0,.868),.331,.322,.009,'prata',32,'Z')
cylinder(C,(0,0,.904),.168,.034,'aco',24,r2=.157)
for j in range(14):
    a=j*tau/14
    def panel(t,h):
        r=.14+.099*h
        return (r*sin(t),-.77*r*cos(t),.635-h*(.185+.066*abs(cos(a))**5))
    vs=[panel(a-.224,0),panel(a+.224,0),panel(a+.224,.94),panel(a,1),panel(a-.224,.94)]
    mesh(T,vs,[tuple(reversed(range(5)))],'aco' if j%2 else 'sombra')
    path(T,vs[2:],.005,'prata')
    ball(T,panel(a,.34),(.009,)*3,'prata',1)
for i,j in enumerate([-1,0,1],1):
    a=j*tau/14
    pts=[panel(a+u,h) for u,h in [(-.09,.13),(.08,.39),(-.07,.47),(.1,.74),(.03,.85)]]
    path('rachadura_'+str(i),[(x,y-.005,z) for x,y,z in pts],[.002,.009,.006,.005,.001],'fenda')
joints={}
for s,k in [(-1,'D'),(1,'E')]:
    ball(C,(s*.115,-.104,.796),(.091,.083,.085),'sombra')
    ball(C,(s*.115,-.166,.8),(.064,.038,.053),'luar')
    beam(C,(s*.046,-.197,.803),(s*.185,-.176,.849),.024,'aco')
    ball(C,(s*.036,-.188,.739),(.01,.007,.007),'sombra',1)
    sh=(s*.146,0,.574);el=(s*.226,0,.407);ha=(s*.24,-.047,.268)
    hp=(s*.086,0,.32);kn=(s*.113,-.02,.185);fo=(s*.121,0,.061)
    joints[k]=sh,el,ha,hp,kn,fo
    b='Braco_'+k;f='Antebraco_'+k;l='Perna_'+k;q='Canela_'+k
    tube(b,sh,el,.057,'aco',12,.042)
    ball(b,el,(.048,)*3,'sombra')
    tube(f,el,ha,.049,'prata',12,.033)
    ball(f,ha,(.041,.048,.053),'aco')
    tube(l,hp,kn,.073,'sombra',12,.059)
    ball(q,kn,(.064,)*3,'aco')
    tube(q,kn,fo,.055,'aco',12,.047)
    cylinder(q,(s*.12,0,.146),.064,.027,'prata')
    ball(q,(s*.121,-.04,.05),(.083,.113,.05),'sombra')
    for i in [-1,0,1]:
        ball(q,(s*.121+.042*i,-.118,.03),(.029,.059-.012*abs(i),.025),'aco')
        ball(f,(s*.24,-.05+i*.024,.239),(.022,.014,.038-.006*abs(i)),'aco')
def rig(meshes):
    arm=bpy.data.armatures.new('Esqueleto_do_Reflexo')
    o=bpy.data.objects.new('Reflexo_Rig',arm);scene.collection.objects.link(o)
    bpy.ops.object.select_all(action='DESELECT');o.select_set(True);bpy.context.view_layer.objects.active=o
    bpy.ops.object.mode_set(mode='EDIT')
    def bone(n,a,b,p=None):
        q=arm.edit_bones.new(n);q.head=a;q.tail=b
        if p:q.parent=arm.edit_bones[p]
    bone('Raiz',(0,0,0),(0,0,.22))
    bone('Quadril',(0,0,.32),(0,0,.4),'Raiz')
    bone('Tronco',(0,0,.4),(0,0,.63),'Quadril')
    bone('Cabeca',(0,0,.63),(0,0,.83),'Tronco')
    for k,(sh,el,ha,hp,kn,fo) in joints.items():
        bone('Braco_'+k,sh,el,'Tronco');bone('Antebraco_'+k,el,ha,'Braco_'+k)
        bone('Perna_'+k,hp,kn,'Quadril');bone('Canela_'+k,kn,fo,'Perna_'+k)
    bpy.ops.object.mode_set(mode='OBJECT')
    for n,obj in meshes.items():
        g=obj.vertex_groups.new(name='Tronco' if n.startswith('rachadura_') else n)
        g.add(list(range(len(obj.data.vertices))),1,'REPLACE')
        mod=obj.modifiers.new('Esqueleto','ARMATURE');mod.object=o;obj.parent=o
    for frame in (1,9,17,25,33):
        a=tau*(frame-1)/32
        for n,rot in [('Tronco',(.022*(1-cos(a)),0,.009*sin(a))),('Cabeca',(-.014*(1-cos(a)),.018*sin(a),0)),('Braco_D',(.01*sin(a),0,-.011*(1-cos(a)))),('Braco_E',(-.01*sin(a),0,.011*(1-cos(a))))]:
            p=o.pose.bones[n];p.rotation_mode='XYZ';p.rotation_euler=rot;p.keyframe_insert('rotation_euler',frame=frame,group=n)
    act=o.animation_data.action;act.name='Animation'
    for fc in getattr(act,"fcurves",[]):fc.modifiers.new('CYCLES')
    scene.frame_start=1;scene.frame_end=33;scene.frame_set(1)
    o.show_in_front=False
finish('reflexo_aco',rig=rig,cap=6000)
