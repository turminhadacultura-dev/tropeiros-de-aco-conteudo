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
def plume(n,start,end,w,m):
    a=Vector(start);d=Vector(end)-a
    u=d.cross(Vector((0,0,1))).normalized()*w;h=Vector((0,0,w*.31))
    mesh(n,[a,a+d*.34+u,a+d*.78+u*.65,a+d,a+d*.75-u*.82,a+d*.26-u,a+d*.52+h,a+d*.52-h*.42],[(i,(i+1)%6,k) for k in (6,7) for i in range(6)],m)
size=4,2,None
B='Corpo';C='Cabeca';P='Pescoco';T='Cauda'
ball(B,(0,0,.548),(.308,.502,.265),'noite')
for i in range(4):
    y=-.218+.132*i
    ball(B,(0,y,.587),(.316-.015*i,.177,.246-.009*i),'chapa' if i%2 else 'azulado')
    for s in [-1,1]:
        ball(B,(s*.182,y,.776-.012*i),(.018,)*3,'rebite',1)
for i in range(4):
    tube(P,(0,-.28-.071*i,.608+.04*i),(0,-.363-.071*i,.657+.04*i),.204-.011*i,'ferro' if i%2 else 'noite',12)
ball(C,(0,-.62,.804),(.223,.238,.206),'chapa')
ball(C,(0,-.653,.859),(.216,.226,.171),'noite')
for s in [-1,1]:
    ball(C,(s*.153,-.789,.837),(.063,.063,.052),'alarme')
    beam(C,(s*.077,-.863,.856),(s*.215,-.716,.917),.047,'azulado')
    cylinder(C,(s*.217,-.577,.82),.074,.03,'ferro',10,(0,pi/2,0))
    cylinder(C,(s*.236,-.577,.82),.036,.017,'bronze',6,(0,pi/2,0))
for z,m,d in [(.79,'rebite',.12),(.724,'ferro',.076)]:
    mesh(C,[(-.139,-.751,z),(0,-.74,z+d),(.139,-.751,z),(0,-.756,z-.043),(-.065,-.973,z-.014),(0,-.972,z+d*.43),(.065,-.973,z-.014),(0,-.96,z-.038),(0,-1.115,z-.103)],[(3,2,1,0)]+[(i,(i+1)%4,4+(i+1)%4,4+i) for i in range(4)]+[(4+i,4+(i+1)%4,8) for i in range(4)],m)
for i in range(-3,4):
    plume(T,(.044*i,.269,.54),(.109*i,.885-abs(i)*.048,.42),.092,'noite' if i%2 else 'azulado')
for s,k,v in [(-1,'D','valvula_1'),(1,'E','valvula_2')]:
    a='Asa_'+k+'1';b='Asa_'+k+'2'
    tube(a,(s*.175,-.086,.649),(s*.99,-.163,.654),.091,'chapa',10,.075)
    tube(b,(s*.99,-.163,.654),(s*1.71,-.066,.594),.072,'ferro',10,.023)
    for i in range(7):
        x=.231+i*.112
        plume(a,(s*x,-.157,.64),(s*(x+.163),.574-.041*i,.49),.105,'azulado' if i%2 else 'noite')
        plume(a,(s*x,-.174,.675),(s*(x+.132),.242-.018*i,.601),.093,'ferro')
    for i in range(8):
        x=.978+.093*i
        plume(b,(s*x,-.158+.012*i,.656-.009*i),(s*(1.19+.1157*i),.424-.062*i,.486+i*.012),.098,'chapa' if i%2 else 'azulado')
        plume(b,(s*x,-.171+.012*i,.667-.009*i),(s*(x+.24),.124-.023*i,.603),.081,'ferro')
    for x,n in [(.306,a),(.99,b)]:
        ring(n,(s*x,-.137,.74),.139,.061,.048,'bronze',28,'Z',True)
        cylinder(n,(s*x,-.137,.742),.048,.071,'rebite',8)
    x=s*.654
    tube(a,(x,-.398,.674),(x,.22,.674),.146,'noite',12,.12)
    for y in [-.364,.078,.187]:tube(a,(x,y,.674),(x,y+.034,.674),.151 if y<0 else .133,'ferro',12)
    ring(a,(x,-.404,.674),.151,.116,.038,'rebite',16)
    for i in range(6):
        t=i*tau/6
        tube(a,(x,-.421,.674),(x+.113*cos(t),-.41,.674+.113*sin(t)),.018,'chapa',4,.009)
    cylinder(a,(x,-.124,.844),.047,.106,'bronze',8)
    ring(v,(x,-.124,.911),.135,.099,.033,'bronze',16,'Z')
    for t in [0,pi/2]:box(v,(x,-.124,.91),(.215,.023,.024),'latao',t)
    cylinder(v,(x,-.124,.912),.036,.048,'latao',6)
    tube(B,(s*.131,.11,.423),(s*.176,.179,.233),.072,'ferro',8,.046)
    tube(B,(s*.176,.179,.233),(s*.164,.024,.116),.045,'bronze',8,.036)
    for j in [-1,0,1]:
        path(B,[(s*.164,.024,.116),(s*.164+j*.053,-.057,.108),(s*.164+j*.069,-.102,.045),(s*.164+j*.067,-.065,.008)],[.026,.022,.017,.001],'chapa',5)
def rig(meshes):
    from mathutils import Quaternion
    arm=bpy.data.armatures.new('Corvo')
    o=bpy.data.objects.new('Corvo_Rig',arm);scene.collection.objects.link(o)
    bpy.ops.object.select_all(action='DESELECT');o.select_set(True);bpy.context.view_layer.objects.active=o
    bpy.ops.object.mode_set(mode='EDIT')
    def bone(n,a,b,p=None):
        q=arm.edit_bones.new(n);q.head=a;q.tail=b
        if p:q.parent=arm.edit_bones[p]
    bone('Raiz',(0,0,0),(0,0,.21))
    bone(B,(0,.25,.55),(0,-.27,.6),'Raiz')
    bone(P,(0,-.27,.6),(0,-.542,.766),B)
    bone(C,(0,-.542,.766),(0,-1,.8),P)
    bone(T,(0,.25,.55),(0,.87,.42),B)
    for s,k in [(-1,'D'),(1,'E')]:
        a='Asa_'+k+'1'
        bone(a,(s*.212,-.086,.649),(s*.99,-.163,.654),B)
        bone('Asa_'+k+'2',(s*.99,-.163,.654),(s*1.96,0,.55),a)
    bpy.ops.object.mode_set(mode='OBJECT')
    for n,obj in meshes.items():
        g=obj.vertex_groups.new(name={'valvula_1':'Asa_D1','valvula_2':'Asa_E1'}.get(n,n))
        g.add(list(range(len(obj.data.vertices))),1,'REPLACE')
        mod=obj.modifiers.new('Esqueleto','ARMATURE');mod.object=o;obj.parent=o
    for frame in range(1,34,2):
        t=tau*(frame-1)/32
        def turn(n,axis,angle):
            p=o.pose.bones[n];q=p.bone.matrix_local.to_quaternion()
            p.rotation_quaternion=q.inverted()@Quaternion(axis,angle)@q
            p.keyframe_insert('rotation_quaternion',frame=frame,group=n)
        for s,k in [(-1,'D'),(1,'E')]:
            turn('Asa_'+k+'1',(0,1,0),-s*(.47*sin(t)+.043*sin(2*t)))
            turn('Asa_'+k+'2',(0,1,0),-s*(.29*sin(t-.93)+.29*sin(.93)-.235*sin(t)**2))
        for n,r in [(B,.041*sin(t)),(P,-.058*sin(t)),(C,.017*sin(t)),(T,.121*sin(t))]:turn(n,(1,0,0),r)
        p=o.pose.bones[B];p.location=p.bone.matrix_local.to_quaternion().inverted()@Vector((0,0,.076*(1-cos(t))))
        p.keyframe_insert('location',frame=frame,group=B)
    act=o.animation_data.action;act.name='Animation'
    for fc in getattr(act,'fcurves',[]):fc.modifiers.new('CYCLES')
    scene.frame_start=1;scene.frame_end=33;scene.frame_set(1)
finish('corvo_aco',{'valvula_1':(-.654,-.124,.911),'valvula_2':(.654,-.124,.911)},rig,6000)
