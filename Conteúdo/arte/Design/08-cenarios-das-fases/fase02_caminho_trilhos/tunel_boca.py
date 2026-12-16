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
def rail(n,xs,z=.16,material='ferro'):
    outline=[(-.048,0),(.048,0),(.048,.025),(.017,.025),(.017,.093),(.039,.093),(.039,.14),(-.039,.14),(-.039,.093),(-.017,.093),(-.017,.025),(-.048,.025)]
    v=[(x+u,y,z+h) for x,y in xs for u,h in outline]
    k=len(outline);f=[tuple(range(k-1,-1,-1))]
    for a in range(len(xs)-1):
        for i in range(k):
            j=(i+1)%k;f.append((a*k+i,a*k+j,(a+1)*k+j,(a+1)*k+i))
    f.append(tuple((len(xs)-1)*k+i for i in range(k)))
    return mesh(n,v,f,material)
def text_mesh(n,body,p,size,m):
    d=bpy.data.curves.new(n,'FONT');d.body=body;d.align_x='CENTER';d.align_y='CENTER';d.size=size;d.resolution_u=3
    o=bpy.data.objects.new(n,d);scene.collection.objects.link(o);o.location=p;o.rotation_euler.x=pi/2;d.materials.append(palette[m])
    bpy.ops.object.select_all(action='DESELECT');o.select_set(True);bpy.context.view_layer.objects.active=o
    bpy.ops.object.convert(target='MESH');parts[n].append(bpy.context.object)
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
    dimensions={
        'trilho_reto':(1.5,6,.3),'trilho_desvio':(2,6,.5),'ponte_ferro':(3,12,4.5),
        'tunel_boca':(6,2,5.5),'sinal_ferroviario':(.5,.5,4.5),'cancela_cruzamento':(4,.6,2.2),
        'quadro_horarios':(1.2,.1,1.6),'torre_agua':(3,3,7),'relogio_estacao':(.6,.15,.6),
        'sucata_vapor':(2.5,2,1.2),'engrenagem_latao':(.6,.12,.6),'chave_torta':(.22,.03,.06),
        'lenha_feixe':(.8,.4,.3),'mestre_estacao':(None,None,1)
    }
    if name in dimensions and name!='mestre_estacao':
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
def arch(n,r0,r1,z,y0,y1,m,count=15):
    for i in range(count):
        a=pi*i/count+.012;b=pi*(i+1)/count-.012
        v=[(r*cos(t),y,z+r*sin(t)) for y in (y0,y1) for r,t in [(r0,a),(r1,a),(r1,b),(r0,b)]]
        mesh(n,v,[(3,2,1,0),(4,5,6,7),(0,1,5,4),(1,2,6,5),(2,3,7,6),(3,0,4,7)],m if i!=count//2 else 'brita')
for side in (-1,1):
    for i in range(5):
        box('alvenaria',(side*2.21,0,.275+i*.55),(1.57,1.82,.54),'pedra' if i%2 else 'brita')
arch('arco',1.54,2.13,2.63,-.94,.81,'pedra')
arch('anel_de_fuligem',1.48,1.56,2.64,-.85,.70,'escuro')
box('pedra_chave',(0,-.91,4.52),(.44,.18,.58),'giz')
box('abertura_escura',(0,.89,1.31),(2.99,.10,2.63),'escuro')
mesh('abertura_escura',[(0,.838,2.62)]+[(1.52*cos(i*pi/24),.838,2.62+1.52*sin(i*pi/24)) for i in range(25)],[(0,i,i+1) for i in range(1,25)],'escuro')
for x in (-.50,.5):rail('trilhos',[(x,-1),(x,.85)],.028)
for y in (-.88,-.46,-.02,.40,.77):box('dormentes',(0,y,.035),(1.46,.14,.07),'madeira')
for i in range(7):
    x=-2.51+i*.84
    pz=4.51+.43*(1-abs(x)/2.8)
    ball('barranco',(x,.25,pz),(.51,.70,min(.54,5.5-pz)),'barro',1)
for x,y,z in [(-2.44,-.91,2.31),(2.25,-.92,3.19),(-1.9,-.87,3.67),(1.51,-.86,4.22)]:
    ball('musgo',(x,y,z),(.23,.052,.14),'salvia',1)
finish('tunel_boca')
