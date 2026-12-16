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
tint('telha',(.28,.069,.037),.06)
tint('canal',(.049,.085,.129),.3)
tint('vidraca',(.023,.051,.073),.35)
tint('gas',(1,.56,.163),0,1,2.6)
tint('brasa',(1,.116,.007),0,1,2.1)
new_color('anil',(.04,.144,.32))
new_color('esmalte',(.085,.28,.53))
new_color('jade',(.25,.434,.393))
new_color('goiaba',(.68,.358,.232))
new_color('nuvem',(.52,.477,.399))
def oval(n,x,y,z,w,h,m,N=12):
    mesh(n,[(x+w*cos(i*tau/N),y+h*sin(i*tau/N),z) for i in range(N)],[tuple(range(N))],m)
def patch(n,x,y,z,w,h,m):
    mesh(n,[(x+w*r*cos(i*tau/9),y,z+h*r*sin(i*tau/9)) for i,r in enumerate([1,.72,.98,.49,.93,.63,1,.82,.57])],[tuple(range(9))],m)
def roof(w,d,z,h,count):
    for s in [-1,1]:
        box('telhado',(0,s*d/4,z+h/2),(w,math.hypot(d/2,h),.099),'telha').rotation_euler.x=-s*math.atan2(h,d/2)
        for j in range(count):
            x=(j+.5-count/2)*w/count
            tube('telhado',(x,0,z+h+.04),(x,s*d/2,z+.04),.063,'barro' if j%4 else 'terracota',4)
        box('beiral',(0,s*(d/2-.036),z-.074),(w,.09,.138),'madeira')
    tube('cumeeira',(-w/2,0,z+h+.084),(w/2,0,z+h+.084),.099,'terracota',8)
# Adereço visual estático reaproveitado do Capanga-Saque-V2.
import json,zlib,base64
size=.04,.27,.16
v,f,idx=json.loads(zlib.decompress(base64.b64decode('eNrtXFmS7Tau3JDcwXlYi8Ofvf8tPGQCoI4OqSp/vui4Ua64oiAMBEEQSKn8999/h/+EGFKt119yFUqZ6cKtMmr/5/r7L5J7imfygzmOWpo+V0cbG/dv9CU9xRrnt/SN+mROOY4Gcsg1jW/mEzW0kuaX6BFHfFdcWihGLS1SXqkzFVzknoarjSKaxBmUs8RWXibEq95HORvFScaZ61GvMo+Ujoo/ed88bVPizTZmO/uD3DWMdJyy6qn5OGWXXF8mdTLs0ye78I37adi3T5a/y4zFXBtzTt/+rmk245YQ21YrRok7XuUoXNtqzVH1KsvWSNvEduVPl+/av/bOpv5ryc76tzV77Gtxa3ws2ue23oL4k7iF/zEhyKbLvv/m7bKsxNy7bd1W5x6EZ/rtkU34l8MSgoZXfdbd4TGMqA5LofR9wVIr6rqIBzb2JBFGD8Q0U93SzTfzI1Z+5t0NfzDvdh/XQ3TU+raSaaSa9xDNIwwzodQ9xErL7rtS2nuIuepziLnu59bcVH9Gyq4Y1JFtQ6TioV8R/N/kmkLr7+SYQ7MtlHv9gdvJvB59xBflT/qu/Unf1b/xH80T/3bba6XkuVmf5+wr5uaufWP/0r7xP8SPFNtPk9/pD/beZTVthWWPb+w7/cnemm2Us/RFLqHl3bid/Y3u/C9Rh8CfPyyc01/i6sz+m/jbtWVIZLyvjJNfJ9dbjT/4zsgv2qPk/R5ftZ/JS/oivxh3Zs+l1fK+7qlLvvtpx/5C38V/8bdRdOVyWnXArf1H6i37vKr/mh7DLOWHqFn0c8yeyb9Jv6NiyizTe9AcyXdIOvktoh/05lVNGGa6lHbzPiHyC/nI/LBsZ36xTErZnDQeU8nxnX6e+L8lP6VLVaPWdcnM3ejC9U5PJebkmSDXrEHec0lP9jP5wd2SHbhdTqedeyc/uHu2Ddakdhgb904+6245pvGue5HP824hew46zXuRF/fTq1X6i/mD1xf9yV9ExYv6F/qTv3U78fbJv9Cf/L339OL6F/qL/n3hX+gv89/D7oX+5v8WQlV+2RY/0FORbeWbKqVk7VTN5cl+Jj+4S0hWquV64N7JT+42TLjkoAP3Rj7rLqOlH3Qv8nneoiX9MO9FXtxPr6KN+Mnri/7kT23mF/Uv9Ce/HDblZfIv9Cd/9Y5pd/0L/UX/vvAv9Jf572H3Qn/xfwuzj/flk6QR578g/yb9xfoX/p3+nF0ezfZ0GpodhD8s8OamD+nufqIvflkl6Tve+Red5Gwtyq7+Qd61n7nPwnfdX6dwloOY0vPM4XBKx9Sias95FdyS+8oi1wc7PT+qZes5R96467QG+U7mn9wi/DvVn1TLjso/aM4jPjV/x5TBBy/zhvS685cW4lm7LnmO4yf1rcSXiav0OtvL1J/ad7d/qT/6/bBqZ+fcQfHLsv28ML95/hfP/uK53zzzadspIJPspp/C3egvEflBPcXcUfhHTH3ST0HzST9FxZn/PDm+QlBcovZmUTNu5HLRR83lB/LNnmKqfWeXrjM/6PSOFW678k/qpvrMehK8qx3//csq9V5ad0QolvxCm6UtlGamZEpTCunB+kL+4I6yUpp2pSGt/Zv7RP7kHsWK/NqSbbVP7gP5qLv04K8GTrpv8nHeUrGN8j7vm+zct0ezNJb1xds3zfkU/U9G39W+0T/5ZVY1vkz6jf7gl772xeMv5LP2fbnf6OfZ78H2Rv9cccl0ztRL/Tfkz4AIZpG04bVszDv1MxwkExnak2LbYmmnfvIOb8WqJO2xMR/In1aXPhf4OfY5H8ifumsJjnKWtm3AE/lTt5y1FkytzF33gfypu9TsyGbtu+4D+RELtQ9/HVjGHko7+cGdW7czSNYz7ewH+lN7nHbGjJDzQf1Of+rPhte3kvbkJP6O5UX8C/khfRTzGIDAw+wO9Ofspr8LyaXFw+x2+lP/sGq7Nu/Ynvp3+jNP+HuiMkM7pJmN/Om73AwE3JeW5BKTez7vYXfgPgrvscf6zn2T99Tf0kj95ci4aYcDOqe3k2aRHm5Mo1vo19kPyf5Afy5D9bc+OZR4WIedft5ku7Pe6E/7Sx3+4rCNg/07/ZFYZ3SMKee9shkjrWb+K4wUYrvLzFZ274XWg23hHls5pQgrp5oUZIfDriTLENLGboEma+NQRathP47SsJu1ln7Ib8JmOxxY9UF58PS4JV/9tsHXU8rKw9yK+7uMMk7ZN0X/XCKczJPAMamz5pNvhrkE6GDc0+PstmAzpH0X1uEQ3UF1S8HOFTmUDp6RVbXKTlx72FSx2nkiy75bHqW0sajpbT9wZctYKEjzWA71cvHEOEo8HXrB/Sp2HBJ7Hf7aKfa9YpaKz5etj117QL/gq5rTKa17UddjPBwLfdorcGlP0p6Yq8dsy/LsvmrdDzU5O/cNUYulCNlOad8QNZvtTVqmPZehErLCe+aD6ckQMSHPsKcy4bYJt/JdWurbf7NYSsy6H+clmmNK+U6kWgxYJiqSyOIpj3vh19cbqE/lcXqsjFgOBaYHFT6/2avTUWwxmn+y9chDnl5ai3HseSjb9pcsNQ8B56tSJHT3JY/F3FZimKd+4QMjmYdup2SL4hZzOGXBxR9bXQkr1h/oc0oQ+7L5JwCjm9+c+0w98qbpneKJd1Gd9+vtSLBgPJu9yA/umrxe3nS/0V/4t3m/0Z/80YuJYcEui3O/gF9kaeK8xMeeX1vR6Shu1bwkjcjY6F2akvWpgH/oJ6nNT/1v7Q/qrpwB6eRd94O8q/4ybVi2iaKm72RJQk5vM2/SfyF/C/9irpYe4wx15/VzI87WDz795v6e15G9VztsJPlZKSTbtK0u0so8FO7rTfuY3+SQuzm1JKlIP8mkJsslVbySv6nVqZJB+/oywEqf2yxgoOujgxlVcLNio0t2vsu7ZLbG3hYoV+N4t3rgDenGLs5rjgfOvrF/SE/356RSlem0WrYistdWyg/+9ondyjW3p/LwypNc5/QmWWrcfeZrvfIo84eZycTmq8tPkXBkPcSJ6X2u9LfRD+o248+V3rz5YtRvK2VxoEVRsGIz1eHv1CUxpvWRxMhf5Bk/kuXtzS363xbDN89zLbft8bXU3/vjGWe/7IHfgnyL4pepu2fePPdwTS5WyCV/CYFzPu7kZoWjiOlzI4ttxdGGeR9DH+zeAZXRyqrJVv7/Vv6kfut+UHfVX8zfmr8sSzF48SV69pm1Yh6Uys6/k/8Qv7E/jdu4tVD2EjNIC2rneO/rE7hoHw4cyF/spfj7Lynu4sa+kf+yd+Dr+2GvwyU0+06PbfqySOm5zjkLpJ39Sd641Xjpqi7tzf3zojlXSEiBPM7UJ3P0WrWHW/Vi3qj2twS9GNlfiUhLUR9kq/2SQ+j3GRmmFdc/kA/Chfy3rFa5+HV6TJdcYyHLJWV1xFXFvxeTnRQQUiyyCpRuQ3og3JTyT1yRyNQv6V0KVrJfkoMrAi6PK8l9TFMeGxe/mstXDRdYkjwk/NBz5Xpxg4j5+YKQeLWrqF6p41IAY4EJOZNBenOIlbZMUhiPvjSvWi/9EP8SG0yaTAscJVxS8OFKVMlcuSGk6RtXhDo5UCVBcjWrMPWLn74X4RBzySUP5IvJLQbhosaAe9w7YqZkgpjUPdIp0X/CLw9zYiIyNZtthC8qpiRTy/JAUAvE1/SQeFc8WHz6crerBbIeakyhtqpyxYu0VrwtwpikEoReyWcmyzBV7tR1ozEMPxElkZmNv8JLMDFzDrykMXTrxKORSyEO1OVJV6Cry2XGV0QUZ4+QCeYeCZms7pXpJPUDrOhqb8d6JgsZiaOkISPm8K+8MtaODktX19CSvaZWyxpjbRky+TK9IpqhCEdVNQFzV5cKw1Q/ImSiOi9clQEl4qIuM6SaOzK06eLKinb1ocxuql8QMUPDHBFTNEYzdwyDT4JAtA4LmWg3M2zTOJSQmbrPEDLRnEz/JA+Zqb5AyCBqLGS6RRoiXz0IubaTMyJWtzesMm0iV3atb1DsimAhE1coSgZQbdxpU1er2F5HzEwL60EPBo0Z5IuhMVNtPcXD+uSYl+R+tjNTnC2BCKmShuUMnISzxyUnLc+C2i7pODp0SacspQW/PJTkJWwsbqS2lFTOr75FmBB4VzKrqGDp1kS+eDzQ+diFEggsXKQClIKuU6EEU9RLsaFXkYPLCiF6mWCRvkOXyXUVDXYxFWxChRA+W0SbjPCspB/5L6pFwsa/rpNbIqTDTunfpNJk8Tqh6ppkk5wqz3LSsFZ8yU9Z5KZcyG/Qh2JAfIBDfDTFxKYixX/VLme++NWA+EgemGCcYnLQB+RfUctyRR6QdaEf6wCbGiWXIgTTmpTLRZlip2RlChOeptOCnfCTXstayLoxCsXkJjonr8XNkq81eWIGcqiE7iPuDuZ8rBKjX6Vh4tgOXEU8FfCrTw7xlPiLlEif0HP6yHCKuA2JUrcudhuOM91y2DnIcZqqsP0S7KBmJAGcdjx2YsKGQnLXYxLHR8MdjnAFXuWTqxx8JNs0IlFye8UMKbCg+wjJSQ8U7EycSVktG6Zdkxl2OM5hzRmiQRJT5B+yAKWPOKu5ayPSQcHJQJkFu73hDkciBcmbaQF/wih1D+5gJBsYbX3kLsYLuViRNilFdnKUpY7MFrFCCiyIPpKoiVXtlKdk48Smsx1qmcpsONui0xrOh4Cn1/ygby4p0ecn250y63CZ8ARTcmzgwx1qb8jL8BKf7EiM4dJOB+9h0NnJHY6SjvRJ8gmd+zJOXOFJLQ4gYeAOR8htvMMRDkje4Ujsx54dekSIxQNlE6XI9k2IcqY76W/kaoDOUYcu3OGTxfh0DjgTYI+WXGIn7elrhLKH+iTR0QLm1ogMQXuyaVd76hrhl9rHVA3c6FH2dJL9l4LKxNmdna+DJk/yj4jFoguvt80WSplup2iHlKj7b6ByS25LhycwB62d5DAJkKvHolyhAtURKoeIk1KLOEhpuMNR0tEHn9Ajj3Oc9RFPFo5En+ylxB2eZIcnnr7kwyGM05k7PLGKQ3VJfThIUR5xhyccwSiguBvxsj5lFDWUgkqFBSaPaxzL0KLVqOxp9AmJezqDR2LXbJGoSvAUPZElQ+GPIdKkTByyssv1w9wsORDvdrPOdqIkQTHHGk9WMk2c3pwDDlyJ68RqBh8H4U1E4vqljmIPpQSfJE8zvpxQcEkBTsvw6Zx0iPJLqwPuJzzNkcgcsJzzk32UOio11jqojWW2WX2Gec/oVnM21flaoXb1YFY/C696SXQl1NzBfJYjCkSVMlRKVu1R/dm1jEvUl7gDUsO8UTtRSoQ8yNURiruEWfFJVP0ik6deRreAMolRAMuyxGHWkilAQ1oaxKqA1aZ3UWmjXmItCJ/BwwrCYMWS5EgFatNAPYt6nOvXEQHDooCrVbF+fBKVL+pjfrKJTziT5LrEXIdPr1SnRoFYjL3CGkrXADFD73I2soYauyyxuRb0RNM5BPUEVhJaks0vYe8yR6aBsg9r3322KEdVO+Jh+tpm2Y3iZ9jDJ4VWYSvnN7BanD/nl9VnfFmDDzHwSUtiW5DYamHEdUCJiho1a7ci0lEBa1kuErJ4I1utL7OVCMklOx/6U+05edVB5wgyMVKZ2fg4QguEgp5WZ4kx/IFQ5s7JFY0qCmntI6FvrlG1EW2pyZ7kzpGTklJ4jmWJOpUZlwZU5Iwz7A6Jl9yyS+HTKhP9I+icEWyUVcva+pGGO6TJ3sSLuayrIidFlt2feVbhQ3jSmW3wJQ2whcwzIHe0A3JHYwmRxTvaHKIXAh8tw5WcCnmq1dBenYbdMdDZtzUS2lAarGq4Q31RR6wSdQS62pJhP+5QO3ThN9qoyEmSu84WmmHdXDPCjPlkb6avr7lX0N1L5NP+HLqyWwb74TPNIZifxG7m+U5/YlY6P1jcbw1YMazf8ifn3tyfDeuuM4rqJfPLVM/T6iLZpkgWLkFH0m7JOVCC4hi4kl6br2f0Kq4REJh7VOxJbRshU/wWFXdAgyydmfac5ANkwEYv4D6eZkMLWCShIWSbGSEBkIzSgkm5aaKPGZN2kk6ZkM5Rclq8ZwR5wy2T7Kz6OPcEVAGAlOobNkrLsuRPwirSOXdCKcNtgY2pLzsxqjYjtD9Tuzl0ktLmWVvaojZ2aKukv7S2VOpWpmtZPVlmxh+6z6psaEvlmaTC0Jt1bQLRWVVtS4VNyyi2pWiEirWlQbtDSZTD2keJQPSXVdvSbkIkbmXL0iJ0lEk7VKFiNLQtRTuatC1FKxy0LUUzHdSiPoyNd4e1pbIJGNXoD7taj7a0aD+Ff6v1nmhVi3eoFc2YdmboSas2tGhEizW/aHe1+W/oWPUB9JldO0r0pFFxADStQdEByYSyPooZyLNy2bQnlUvKRU/arD0VqnXA2jtHbzgD+2frRDM7a2tXI1tK61eroQRtjbr3nrxfV5fabeHm6kuntedoPdGPanmPxjTeLas/OFZrWlczysZwNaO4mt6MsjWNqxnFVV7NqDWV1oziqnvjyNYUo7la07iaUVxlbz+pr+LOsiWvEa4WjTzxUyY11KU9e4NLy+IaRZvRan7JW5fM6s1vNu3asueijbF5qVgDP1abHJYnkjXp99zHmm3QRtwa6qStt42KQgQ6oobx2Xqj4W5ptd5xNdu4yqvZxlVdzTau+mq2vWkeq/WOq9nGVV7NNq7qarZx1b29hj5YULvbAutshKtFIw9485IJW6drpz112Zkf7Xx+PFkftLka8aaNvzbwuMKdvJp0ABTml2SQhM6hGQihtGEghM49GAihjX8yEEJHxUCIsfSNB7SAlj4uaCEvEKLbqCxoIfiThBbKAiGGARRpQQvzARHkBSZkAwzCgha6gxCAFgA73JAEaMzk2miHBSaEi4CCgQlJ23kDE7I18MmhBTbwxaEFQghtQQto2atDC2juFT6YDh8oCDEMaFCri8IcNmoKc+gIEAeBDYUkkgEbNyQBy+MCIWB58BGBiOyQxOA8FiRR16jrHOaCJAghLDCB8IK+xAgKNMy5AArCC6QVAhQKVwBkAECRtBUm33xAGaDnBWUEPL2gDGgfpp1QjeojlJFNn0IZ0WXSE2PpAxyBtZgLksgLvMgGUIQFZeDJ5lAGWjcdEQxBIxQXlNEXeIGr6eAFoYy4wAtc5QVe4Kou8AJXfYEXuJoOXhDKiAZe6FW2pkt1SYmrL5OgHc0Fsz5gDtLSasRRSMduDSDsyQqBwDK03zpiixntScq7pRAs6d4AohUEjNP1/U4jjKP/tzU2qbijjSrgHTSc5gm2nj7C+qGpVpl9KuSi0NAwcMaAoqFtqzWckDIc2AB0APDGgBuCNsbH+5IPzBaCOsUgF4A6gA/SbAvUGQZeKKiTHSwhqNMNLMmITUQW94NeNR8R4qkOAxDiQYut3kVbDsCANAAJAH0+AJ/qMA4AH753qw74YB24OxTwiQaPAPABGKT/d0DOFCBS19l21aAtGOGfCgjI4R94XncxgY2+RoShHEjh/Ww0Al03ZBYGoa97pKCAakgc5TUiH+tqhUCGgyzYt2PFdeN9h0cIfTWDORTiyeYzjmBn78anT7YFnSQfYcVqXaNELymApl7KBmERQOt9jYICdgr7NZOpo0rgyaATBQiHjwIAuWJPKig3HWSZQ2k2qgoN6X7gW+XpMBzfzCaDGTkC3JSdj3fuUV58iPmcDFzjFbyrI0AgnFWx+RHoa5qJhgKnCiJx56wRzjEATJaXhsKTmj+5RslAOYVsi8NihGybgYcJnwngjkJKhKi6Z0XQalxZkfDjktkUEjQpCgUrZEbPYy00fxK08pFmhjsrBoUuNbsRrCwGtSlYGT1PEEYMvh8IVjbzhIKV0TMRwcrodhKsLAbwKliZHTjlHLDaeUUI4ND7RIA3muVkZulZPENP7KoFPfPt9HC4EPMYC36dxUbMbDV5dsNVGSvX2dz1SYDJcWWNQnmWbTgbgNiswRTObmvUVKaOisLSqTeTqfBzc3Ab+U5n23mF+bu+vmQ26nIaTjuAkqx7mFd7e9Cwogu2bStj8qzCrwLf/cr3CEA6TtmxXivAp3WNAOuy61GA10cEmvn+XrNp1TO8qM8Sfa1rmwjnItOuEb8z0A9EMuNFRzzR+dHAenFBYDhaZOGOjugFSGlzwa/RRwR/WSmYFEYlK06OUJEp1I0n0w18T13bWnzE0yvbac/TIq0Rzo/Qve5BJTCKA8OgK60X3Ue6xwido1KoTmOVVI0PZ2qawU9KSKr+EoV70EbJYPfhT0KuSiFcnxyy5tlP+jrVxjpvg660ZlOe0d3h8+JQd3C4HjC5fuGBs4rz7w7Xcw3rgutX1seZE1fsspYqXiERrg/rxMOKZc+7hOuDZ8xhu1ghXdoxvV4iXA9vZI8JrLtldtvvGpGE61ctxXip60UXYPewAHrA9WkB9LgqDtDzqi1IPhnfWFII4C/wvjyg/LHAe1SGY70e6Absa+3W9dWBjaa+OtARYf7k0DpAeILpc8H8DQC+w/x4uty0vEZJafYkQOHgUgjcjzVKRusL5u/+QoAwf1mgPwDx5C8ECPNnf1lAq6qPUHcDvNdMS1ga4PYNdReHyAktE+p3WBqjuWBpgN99OMyPCmkmh7Mx0heVqFEGLKsL2AdgXnxEcL86zA9IW4FvAvv9c0RwfzjMD0heX1UA5iecv0YTcHZYMD9eRwSfEeeYHeYn2N587niyV/MSXxYoH2H+6LA7AfjgPuP8ioP+8Cfh/L5gftCa+4Vw/lj+nD533EflpS81qCssL02l0fMK85cFg+NqOOxOmB+jtmD+tF4IRIPy79cDyZ8EcM9XAHPB/IDX1+sBgu1hwfzRIXkC4hHQ+4LyC3gXzD9cCmi80xaUDxA+OMyPJ3VE2vSXBdTc/ZUDgfvi+gjzA8AvC+bva1QN2E8O88My+xau2ZNjAfvNXxbwxUTmCwF+3/e/+RP//Pz5+fPz5+fPz//Xn3/++T8OGjTq')))
tint('aco_noturno',(.063,.105,.159),.6)
palette['aco_noturno'].node_tree.nodes.get('Principled BSDF').inputs['Roughness'].default_value=.4
o=mesh('revolver',[(x,z,-y) for x,y,z in v],f,'madeira')
o.data.materials.append(palette['aco_noturno'])
for p,i in zip(o.data.polygons,idx):p.material_index=i
finish('revolver_1899',cap=900)
