import bpy, math
from math import sin,cos,pi
from mathutils import Vector
from pathlib import Path
D=Path(bpy.data.filepath).parent
S=bpy.context.scene
S.frame_start=1;S.frame_end=32;S.render.fps=24
O=bpy.data.objects
def surface(m,c,scale,grain,depth):
 t=m.node_tree
 bs=next(n for n in t.nodes if n.type=='BSDF_PRINCIPLED')
 def node(typ,x,y):
  a=t.nodes.new('ShaderNode'+typ);a.location=(x,y);return a
 def link(a,b):t.links.new(a,b)
 v=node('TexCoord',-1400,-350);mapn=node('VectorMath',-1200,-350);mapn.operation='MULTIPLY';mapn.inputs[1].default_value=grain;link(v.outputs['Object'],mapn.inputs[0])
 noise=node('TexNoise',-950,-350);noise.inputs['Scale'].default_value=scale;noise.inputs['Detail'].default_value=3.5;link(mapn.outputs[0],noise.inputs[0])
 ramp=node('ValToRGB',-700,-350);link(noise.outputs[0],ramp.inputs[0])
 for e,pos,k in zip(ramp.color_ramp.elements,[.25,.75],[.65,1.35]):e.position=pos;e.color=(*[x*k for x in c],1)
 link(ramp.outputs[0],bs.inputs['Base Color'])
 bump=node('Bump',-400,-510);link(noise.outputs[0],bump.inputs['Height']);bump.inputs['Strength'].default_value=.38;bump.inputs['Distance'].default_value=depth;link(bump.outputs[0],bs.inputs['Normal'])
 m.diffuse_color=(*c,1)
for m in list(bpy.data.materials):
 n=m.name
 if n=='pelo':surface(m,(.093,.029,.011),27,(5,1,6),.0025)
 if n in ['Couro conhaque','Couro tostado','correia','couro_cabresto','peitoral']:surface(m,{'Couro conhaque':(.26,.092,.023),'Couro tostado':(.18,.052,.012),'peitoral':(.25,.113,.034)}.get(n,(.07,.023,.008)),48,(1,1,1),.004)
 if n=='lona_bruaca':surface(m,(.46,.26,.092),52,(1,1,2),.004)
 if n=='pelego_azul':surface(m,(.028,.072,.143),50,(4,1,1),.004)
 if n=='focinho':surface(m,(.48,.30,.20),33,(1,1,1),.002)
for o in list(S.objects):
 if o.name.startswith('boleto'):o.data.materials[0]=bpy.data.materials['pelo_escuro']
 if o.name.startswith('orelha'):o.scale.x*=1.24
 if o.name.startswith('olho'):o.scale*=1.25
 if o.name.startswith('canela'):o.data.materials[0]=bpy.data.materials['pelo_escuro']
 if o.name.startswith(('perna','tronco','pescoco','cabeca','fardo','focinho')):
  for p in o.data.polygons:p.use_smooth=False
 if o.name.startswith('casco'):o.scale.y*=1.24
rig=bpy.data.collections.new('06 • Controles do passo');S.collection.children.link(rig)
def pivot(name,loc):
 o=bpy.data.objects.new(name,None);rig.objects.link(o);o.location=loc;o.empty_display_size=.075;return o
def bind(o,p):
 o.parent=p;o.matrix_parent_inverse=p.matrix_world.inverted()
root=pivot('Dorso',(0,0,1.1));neck=pivot('Nuca',(0,-.72,1.22));tail=pivot('Cauda livre',(0,.86,1.22));load=pivot('Carga',(0,0,1.36))
legs=[]
for i in range(4):
 x=.19*(-1 if i%2 else 1);y=.55 if i>1 else -.52
 legs.append([pivot('Passo %d • '%i+n,(x,y,z)) for n,z in zip(['coxa','canela','casco'],[.95,.48,.13])])
bpy.context.view_layer.update()
for o in [neck,tail,load]:bind(o,root)
for o in list(S.objects):
 if o.type not in ['MESH','CURVE'] or o.name=='Plane':continue
 n=o.name.split('.')[0]
 if n in ['perna','canela','joelho','boleto','casco']:
  i=(2 if o.location.y>0 else 0)+int(o.location.x<0)
  p=legs[i][0 if n=='perna' else 1 if n in ['canela','joelho'] else 2]
 elif n in ['sabugo','vassoura']:p=tail
 elif n in ['pescoco','cabeca','focinho','crina','narina','boca','olho','brilho','estrela','topete','orelha','orelha_dentro','orelha_borda','argola_queixo','cabresto','cabresto_face'] or n=='argola' and o.location.y<-.9:p=neck
 elif o.users_collection[0].name[:2] in ['03','04']:p=load
 else:p=root
 bind(o,p)
def key(o):
 for prop in ['location','rotation_euler','scale']:o.keyframe_insert(data_path=prop,frame=f)
for f in range(1,34):
 t=(f-1)/32;w=t*2*pi;bob=.016*cos(2*w);sway=.018*sin(w)
 root.location=(sway,0,1.10+bob);root.rotation_euler.y=.023*sin(w);key(root)
 neck.rotation_euler.x=.048*sin(2*w-.6);key(neck)
 tail.rotation_euler.y=.19*sin(w+.5);tail.rotation_euler.x=.085*sin(2*w);key(tail)
 load.rotation_euler.y=.036*sin(w-.5);load.location.z=1.36+.008*cos(2*w-.9);key(load)
 for i,(a,b,c) in enumerate(legs):
  u=(t-[.25,.75,0,.5][i])%1
  v=max(0,(u-.625)/.375)
  dy=-.24+.48*u/.625 if u<.625 else .24*cos(pi*v)
  lift=.132*sin(pi*v)**2
  base=.55 if i>1 else -.52
  x=.19*(-1 if i%2 else 1)
  A=Vector((x,base,.95+bob));C=Vector((x,base+dy,.13+lift))
  B=A.lerp(C,.57);B.y+=(-1 if i<2 else 1)*(.018+.155*sin(pi*v)**2)
  for o,P,Q,L in [(a,A,B,.47),(b,B,C,.35)]:
   o.location=P;o.rotation_euler.x=math.atan2(Q.y-P.y,P.z-Q.z);o.scale.z=(Q-P).length/L;key(o)
  c.location=C;c.rotation_euler.x=.29*sin(2*pi*v)*sin(pi*v);key(c)
S.frame_set(10)
S.camera.location=(5,-3.7,2.2);S.camera.rotation_euler=(Vector((0,-.28,1.06))-S.camera.location).to_track_quat('-Z','Y').to_euler()
S.camera.data.ortho_scale=3.74
S.render.resolution_x=1200;S.render.resolution_y=900;S.cycles.samples=12
S.render.filepath='//Passo.png'
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(D/'Mula-Passo.blend'))
bpy.ops.render.render(write_still=True)

S.render.resolution_percentage=50
S.cycles.samples=3
S.cycles.max_bounces=2
S.render.filepath=str(D/'quadros'/'passo-')
bpy.ops.render.render(animation=True)
