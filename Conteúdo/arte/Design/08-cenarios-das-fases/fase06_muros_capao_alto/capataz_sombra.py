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
new_color('cal',(.78,.675,.487))
new_color('mata',(.025,.109,.047))
new_color('folha',(.076,.198,.069))
new_color('casaca',(.019,.017,.032))
new_color('capa',(.059,.035,.048))
new_color('olho',(1,.63,.025),.52)
def lock(n,x,y,z,k):
    ring(n,(x,y,z+.045*k),.05*k,.032*k,.024*k,'ferro',12)
    box(n,(x,y,z),(.138*k,.066*k,.103*k),'ferrugem')
    box(n,(x,y-.034*k,z),(.11*k,.009*k,.082*k),'ferro')
    cylinder(n,(x,y-.04*k,z+.011*k),.014*k,.006*k,'escuro',8,(pi/2,0,0))
    box(n,(x,y-.04*k,z-.01*k),(.013*k,.006*k,.03*k),'escuro')
def links(n,x,y,z,k,count,N=8):
    for i in range(count):
        ring(n,(x+i*.054*k,y,z),.04*k,.027*k,.012*k,'ferro' if i%3 else 'ferrugem',N,'Y' if i%2==0 else 'Z')
def patch(n,x,y,z,w,h,m):
    mesh(n,[(x+w*r*cos(i*tau/9),y,z+h*r*sin(i*tau/9)) for i,r in enumerate([1,.72,.98,.49,.93,.63,1,.82,.57])],[tuple(range(9))],m)
size=None
C='Cabeca';T='Tronco'
ball('Quadril',(0,0,.363),(.137,.1,.098),'casaca')
lathe(T,[(.262,.192),(.416,.133),(.55,.158),(.641,.184),(.695,.105)],'casaca',16).scale.y=.74
lathe(T,[(.521,.139),(.565,.175),(.679,.131),(.697,.095)],'capa',16).scale.y=.808
cylinder(T,(0,0,.43),.142,.045,'madeira',16).scale.y=.756
box(T,(0,-.112,.43),(.067,.016,.047),'bronze')
ball(C,(0,-.022,.782),(.224,.162,.127),'mata',3)
ball(C,(0,-.064,.745),(.193,.139,.081),'musgo')
path(C,[(i*.031,-.205+.058*(i/5)**2,.746-.026*(i/5)**2) for i in range(-5,6)],.005,'casaca')
lathe(C,[(.9,.162),(.935,.196),(1.046,.143),(1.063,.112)],'casaca',20)
cylinder(C,(0,0,.969),.188,.037,'capa',24,r2=.168)
rim=[]
for i in range(36):
    a=tau*i/36;r=.253+.046*cos(3*a);rim.append((r*sin(a),-r*cos(a),1.046-.054*cos(3*a)))
v=[(.177*sin(tau*i/36),-.177*cos(tau*i/36),.904) for i in range(36)]+rim
mesh(C,v,[(i,(i+1)%36,36+(i+1)%36,36+i) for i in range(36)],'casaca')
path(C,[(x,y,z-.007) for x,y,z in rim],.007,'bronze',5,True)
joints={}
for s,k in [(-1,'D'),(1,'E')]:
    ball(C,(s*.113,-.105,.867),(.092,.085,.075),'mata')
    ball(C,(s*.114,-.18,.864),(.063,.023,.023),'olho').rotation_euler.y=-s*.18
    ball(C,(s*.11,-.202,.864),(.009,.005,.019),'casaca',1)
    beam(C,(s*.044,-.191,.868),(s*.181,-.168,.912),.023,'mata')
    ball(C,(s*.032,-.188,.79),(.009,.008,.007),'casaca',1)
    for z,y in [(.334,-.119),(.39,-.102),(.481,-.104),(.536,-.12),(.589,-.128),(.633,-.118)]:
        ball(T,(s*.052,y,z),(.013,)*3,'bronze',1)
    sh=(s*.151,0,.604);el=(s*.215,0,.464);ha=(s*.267,-.115,.392)
    hp=(s*.079,0,.357);kn=(s*.101,-.017,.193);fo=(s*.109,0,.061)
    joints[k]=sh,el,ha,hp,kn,fo
    b='Braco_'+k;f='Antebraco_'+k;l='Perna_'+k;q='Canela_'+k
    tube(b,sh,el,.064,'casaca',10,.042)
    ball(b,sh,(.069,.072,.064),'capa')
    ball(b,el,(.046,)*3,'casaca')
    tube(f,el,ha,.047,'casaca',10,.034)
    tube(f,Vector(ha).lerp(Vector(el),.3),Vector(ha).lerp(Vector(el),.17),.043,'bronze')
    ball(f,ha,(.047,.046,.042),'mata')
    for i in [-1,0,1]:ball(f,(s*.269,-.151,.391+.016*i),(.032,.014,.011),'musgo',1)
    tube(l,hp,kn,.065,'capa',10,.053)
    tube(q,(s*.1,-.018,.222),fo,.061,'madeira',10,.045)
    cylinder(q,(s*.101,-.016,.206),.068,.041,'terra')
    ball(q,(s*.109,-.04,.057),(.071,.117,.057),'madeira')
    cylinder(q,(s*.109,-.044,.014),.072,.028,'casaca').scale.y=1.68
tube('Antebraco_D',(-.267,-.115,.458),(-.288,-.15,.301),.017,'madeira')
for i in range(5):
    a=tau*i/5
    for j in range(7):
        x=-.288+.023*cos(a);y=-.15+.023*sin(a)
        o=ring('Antebraco_D',(x,y,.294-.037*j),.014,.009,.005,'ferro',6)
        for v in o.data.vertices:
            v.co.z=.294-.037*j+(v.co.z-.294+.037*j)*1.88
            if j%2:v.co.x,v.co.y=x+(v.co.y-y),y+(v.co.x-x)
    tube('Antebraco_D',(x,y,.055),(x,y,.021),.012,'chapa',5,.001)
def rig(meshes):
    arm=bpy.data.armatures.new('Esqueleto_do_Capataz')
    o=bpy.data.objects.new('Capataz_Rig',arm);scene.collection.objects.link(o)
    bpy.ops.object.select_all(action='DESELECT');o.select_set(True);bpy.context.view_layer.objects.active=o
    bpy.ops.object.mode_set(mode='EDIT')
    def bone(n,a,b,p=None):
        q=arm.edit_bones.new(n);q.head=a;q.tail=b
        if p:q.parent=arm.edit_bones[p]
    bone('Raiz',(0,0,0),(0,0,.22))
    bone('Quadril',(0,0,.32),(0,0,.4),'Raiz')
    bone('Tronco',(0,0,.4),(0,0,.695),'Quadril')
    bone('Cabeca',(0,0,.695),(0,0,.83),'Tronco')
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
    socket=bpy.data.objects.new('encaixe_lampiao',None)
    scene.collection.objects.link(socket);socket.empty_display_size=.023
    socket.parent=o;socket.parent_type='BONE';socket.parent_bone='Antebraco_E'
    bpy.context.view_layer.update()
    from mathutils import Matrix
    socket.matrix_world=Matrix.Translation((.267,-.132,.387))
finish('capataz_sombra',rig=rig,cap=6000,center=False)
