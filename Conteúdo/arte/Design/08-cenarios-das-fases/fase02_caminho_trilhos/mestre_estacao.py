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
from mathutils import Matrix
# O nome das peças define os grupos de deformação rígida do personagem.
ball('Quadril',(0,0,.381),(.172,.132,.145),'azul')
ball('Tronco',(0,0,.532),(.182,.125,.189),'azul')
for z in (.414,.479,.541,.603):
    cylinder('Tronco',(0,-.128,z),.012,.01,'latao',8,(pi/2,0,0))
ball('Tronco',(0,-.004,.663),(.104,.091,.052),'branco',1)
ball('Cabeca',(0,-.006,.793),(.181,.133,.138),'pele')
ball('Cabeca',(0,-.111,.764),(.167,.069,.055),'pele')
for side in (-1,1):
    ball('Cabeca',(side*.103,-.067,.843),(.067,.079,.075),'pele')
    ball('Cabeca',(side*.100,-.134,.846),(.041,.025,.041),'latao')
    ball('Cabeca',(side*.100,-.156,.845),(.017,.009,.026),'escuro',1)
    beam('Cabeca',(side*.059,-.143,.893),(side*.142,-.133,.889),.016,'giz')
    for j in range(3):
        ball('Cabeca',(side*(.096+j*.017),-.167+j*.007,.788+j*.009),(.009,.005,.006),'salvia',1)
for a,b in [((-.142,-.143,.751),(-.075,-.174,.745)),((-.075,-.174,.745),(.075,-.174,.745)),((.075,-.174,.745),(.142,-.143,.751))]:
    tube('Cabeca',a,b,.0047,'escuro',6)
cylinder('Cabeca',(0,-.006,.954),.147,.076,'azul',14,r2=.152)
cylinder('Cabeca',(0,-.014,.917),.148,.024,'latao',14)
ball('Cabeca',(0,-.124,.913),(.133,.093,.015),'escuro')
cylinder('Cabeca',(0,-.154,.960),.015,.008,'latao',10,(pi/2,0,0))
bounds={}
for side,k in [(-1,'D'),(1,'E')]:
    sh=(side*.15,0,.625);el=(side*.216,-.012,.478);hand=(side*.24,-.088 if side>0 else -.143,.405 if side>0 else .46)
    hip=(side*.090,0,.394);knee=(side*.109,0,.245);foot=(side*.117,0,.083)
    tube('Braco_'+k,sh,el,.069,'azul',12,.052)
    tube('Antebraco_'+k,el,hand,.055,'azul',12,.042)
    ball('Antebraco_'+k,hand,(.048,.037,.043),'branco')
    tube('Perna_'+k,hip,knee,.081,'azul',12,.065)
    tube('Canela_'+k,knee,foot,.064,'azul',12,.053)
    ball('Canela_'+k,(side*.117,-.050,.055),(.080,.111,.055),'escuro')
    bounds[k]=(sh,el,hand,hip,knee,foot)
tube('Antebraco_D',(-.24,-.159,.402),(-.24,-.159,.691),.013,'madeira',8)
mesh('Antebraco_D',[(-.243,-.16,.676),(-.411,-.143,.643),(-.402,-.155,.565),(-.243,-.16,.582)],[(0,1,2,3)],'vermelho')
mesh('Antebraco_D',[(-.243,-.161,.676),(-.329,-.153,.659),(-.327,-.158,.574),(-.243,-.161,.582)],[(0,1,2,3)],'branco')
cylinder('Antebraco_E',(.247,-.127,.390),.032,.014,'latao',12,(pi/2,0,0))
cylinder('Antebraco_E',(.247,-.136,.390),.025,.005,'branco',12,(pi/2,0,0))
ring('Antebraco_E',(.249,-.131,.426),.01,.007,.003,'latao',8)
def make_rig(meshes):
    a=bpy.data.armatures.new('Esqueleto ferroviário');r=bpy.data.objects.new('Mestre_Estacao_Rig',a);scene.collection.objects.link(r)
    bpy.ops.object.select_all(action='DESELECT');r.select_set(True);bpy.context.view_layer.objects.active=r
    bpy.ops.object.mode_set(mode='EDIT')
    def bone(n,h,t,parent=None):
        b=a.edit_bones.new(n);b.head=h;b.tail=t
        if parent:b.parent=a.edit_bones[parent]
    bone('Raiz',(0,0,0),(0,0,.10));bone('Quadril',(0,0,.35),(0,0,.48),'Raiz')
    bone('Tronco',(0,0,.48),(0,0,.66),'Quadril');bone('Cabeca',(0,0,.66),(0,0,.94),'Tronco')
    for k,(sh,el,hand,hip,knee,foot) in bounds.items():
        bone('Braco_'+k,sh,el,'Tronco');bone('Antebraco_'+k,el,hand,'Braco_'+k)
        bone('Perna_'+k,hip,knee,'Quadril');bone('Canela_'+k,knee,foot,'Perna_'+k)
    bpy.ops.object.mode_set(mode='OBJECT')
    for n,o in meshes.items():
        g=o.vertex_groups.new(name=n);g.add(list(range(len(o.data.vertices))),1,'REPLACE')
        m=o.modifiers.new('Esqueleto','ARMATURE');m.object=r;o.parent=r
    r.show_in_front=True
finish('mestre_estacao',rig=make_rig,cap=5500)
