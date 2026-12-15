# V4 • volumes e ferragens
for o in list(S.objects):
 n=o.name.split('.')[0]
 if o.users_collection[0].name.startswith('03') or n in ['perna','canela','casco','Sobrancelha','Rédea','Bordado','Faixa de couro','peitoral','vassoura']:
  bpy.data.objects.remove(o,do_unlink=True)
 elif n=='tronco':
  for p in o.data.polygons:p.use_smooth=True
 elif n=='pescoco':
  for p in o.data.polygons:p.use_smooth=True
 elif n=='orelha_dentro':o.data.materials[0]=pink
 elif n=='olho':
  for v in o.data.vertices:v.co.z=1.717+(v.co.z-1.717)*.85
part='neck'
for s in [-1,1]:
 p=H(.159*s,.128,.064)
 line('Pálpebra',black,[p+V((s*.025,.059*cos(j*pi/10),.037*sin(j*pi/10)+.007*cos(j*pi/10))) for j in range(11)],[.003+.006*sin(j*pi/10) for j in range(11)])
 line('Sobrancelha',hair,[p+V((s*.006,u,.048+.01*cos(36*u)+.12*u)) for u in [-.068,-.033,0,.035,.061]],[.002,.013,.014,.009,.001])
 line('Rédea',strap,[(1-t)**2*H(s*.15,.39,-.04)+2*(1-t)*t*V((s*.24,-1.26,.79))+t*t*V((s*.31,-.68,1.24)) for t in [j/20 for j in range(21)]],.011,2)
for j in range(19):
 x=random.uniform(-.063,.063)
 line('topete',dark,[H(x,-.04,.147),H(x,.004,.217+random.random()*.025),H(x+.035,.035+random.random()*.045,.218)],[.024,.018,.001],k=5)
part='tail'
for j in range(32):
 x=random.uniform(-.079,.079);y=random.uniform(0,.096);z=random.uniform(.29,.44)
 line('vassoura',black if j%4==0 else dark,[(x*sin(t*pi*.77)+.023*sin(t*6),.86+.18*(1-(1-t)**5)+y*sin(t*pi*.8)+.105*t**5,1.26-(1.26-z)*t) for t in [k/12 for k in range(13)]],[.026*(1-(k/12)**4)+.001 for k in range(13)],k=5)
part='root'
for s in (-1,1):
 def breast(t,dz=0,r=0):
  return V((s*(.361+r)*sin(t*1.54),-.667-(.342+r)*cos(t*1.54),1.016+.219*t*t+dz))
 rows=[[breast(j/30,h,r) for h,r in [(-.042,0),(-.042,.018),(.042,.018),(.042,0)]] for j in range(31)]
 rings('Peitoral bordado',strap,rows,2)
 for h in [-.035,.035]:line('Debrum',tan,[breast(j/30,h,.019) for j in range(31)],.003,2)
 for j in range(10):
  line('Bordado',tan,[breast((j+t)/10,h,.021) for t,h in [(0,0),(.5,.022),(1,0),(.5,-.022),(0,0)]],.0036,2)
for i in range(4):
 x=.19*(-1 if i%2 else 1);y=.55 if i>1 else -.52;rear=i>1
 def limb(n,mat,rows):
  o=rings(n,mat,[[V((x+rx*cos(j*pi/7),y+dy+ry*sin(j*pi/7),z)) for j in range(14)] for z,dy,rx,ry in rows])
  del o['parte'];o['index']=i
  for p in o.data.polygons:p.use_smooth=True
 limb('perna',hair,[(1.22,0,.085,.15),(1.08,.02,.163,.25),(.92,.03,.176,.255),(.77,.02,.145,.181),(.64,.057,.096,.108),(.51,.02,.078,.089),(.46,0,.068,.07)] if rear else [(1.22,-.018,.068,.123),(1.07,-.038,.144,.205),(.935,-.052,.148,.204),(.803,-.01,.12,.145),(.68,.014,.089,.112),(.567,0,.062,.071),(.472,0,.071,.075)])
 limb('canela',dark,[(.493,0,.068,.073),(.435,.006,.062,.071),(.36,.013,.046,.054),(.235,.007,.048,.05),(.16,-.005,.06,.067),(.127,-.015,.054,.06)])
 limb('casco',M['casco'],[(.124,-.015,.058,.066),(.09,-.027,.07,.086),(.023,-.049,.082,.111),(.001,-.049,.079,.108)])
part='load'
leather=M['Couro conhaque'];flap=M['Couro tostado']
def powr(a,k):return math.copysign(abs(a)**k,a)
for s in (-1,1):
 def P(y,z,x):return V((s*(x-.11*(z-1.13)),y,z))
 def bag(n,mat,rows):
  return rings(n,mat,[[P(ry*powr(sin(j*pi/16),.48),z,c+rx*powr(cos(j*pi/16),.48)) for j in range(32)] for z,c,rx,ry in rows],3)
 bag('Bruaca',leather,[(.841,.5,.071,.232),(.863,.502,.113,.294),(.929,.506,.147,.333),(1.08,.494,.161,.343),(1.24,.481,.153,.339),(1.39,.466,.12,.308),(1.417,.455,.089,.265)])
 bag('Aba',flap,[(1.103,.636,.024,.25),(1.136,.627,.04,.313),(1.194,.606,.059,.335),(1.33,.551,.101,.334),(1.409,.487,.13,.317),(1.448,.477,.081,.282)])
 line('Vivo',strap,[P(y,z,x) for y,z,x in [(-.313,1.34,.622),(-.312,1.2,.649),(-.284,1.146,.66),(-.233,1.115,.665),(0,1.104,.668),(.233,1.115,.665),(.284,1.146,.66),(.312,1.2,.649),(.313,1.34,.622)]],.007,3)
 for j in range(27):
  y=-.256+j*.019
  line('Pesponto',tan,[P(t,1.146+.017*(t/.25)**4,.675-.006*(t/.25)**4) for t in (y,y+.012)],.0023,3,k=4)
 for y in [-.172,.172]:
  rows=[]
  for z,x in [(.915,.655),(.944,.666),(1.04,.676),(1.13,.683),(1.26,.674),(1.354,.656),(1.421,.616),(1.457,.55),(1.46,.44),(1.415,.313)]:
   rows.append([P(y+dy,z+dz,x+dx) for dy,dx,dz in [(-.024,0,0),(.024,0,0),(.024,.009,.008),(-.024,.009,.008)]])
  rings('Correia de couro',strap,rows,3)
  line('Fivela',gold,[P(y+.04*powr(cos(j*pi/12),.35),1.089+.049*powr(sin(j*pi/12),.35),.7) for j in range(25)],.008,3)
  line('Lingueta',gold,[P(y,1.043,.704),P(y,1.096,.708)],.005,3)
  for z,x in [(.964,.684),(1.235,.691),(1.3,.688)]:oval('Rebite',gold,P(y,z,x),(.006,.008,.008),3)
for o in S.objects:
 if o.type=='LIGHT':
  if o.location.y>0:o.data.energy=1100;o.data.color=(1,.66,.32)
  if o.location.x<0:o.data.energy=235
S.view_settings.look='AgX - Medium High Contrast'

part='root'
for s in (-1,1):
 line('Encaixe',strap,[(s*.374,-.682,1.234),(s*.36,-.611,1.244),(s*.337,-.54,1.292)],.029,2)
 oval('Roseta',gold,(s*.387,-.674,1.234),(.013,.032,.032),2)
# Pinceladas aderentes às faces, acompanhando o sentido do pelo
light=pigment('Pelo dourado',(.182,.066,.022))
shade=pigment('Pelo em sombra',(.052,.017,.007))
bpy.context.view_layer.update()
for o in list(S.objects):
 n=o.name.split('.')[0]
 if n not in ['tronco','cabeca','pescoco','Bruaca','Aba','fardo']:continue
 part='root' if n=='tronco' else 'neck' if n in ['cabeca','pescoco'] else 'load'
 g=1 if part!='load' else 4 if n=='fardo' else 3
 o.data.calc_loop_triangles()
 for tone in [0,1]:
  vs=[];fs=[]
  for tri in o.data.loop_triangles:
   a,b,c=[o.matrix_world@o.data.vertices[i].co for i in tri.vertices]
   z=(b-a).cross(c-a);area=z.length*.5;z.normalize()
   for j in range(int(area*(230 if part=='load' else 360)+random.random())):
    t=random.random();u=random.random()
    if u+t>1:u,t=1-u,1-t
    p=a+(b-a)*t+(c-a)*u+z*.0006
    d=V((.04,1,-.36)) if n=='tronco' else V((0,-.65,-1)) if n=='cabeca' else V((0,.7,-1))
    if part=='load':d=V((.3,1,random.uniform(-.9,.9)))
    w=z.cross(d).normalized()*random.uniform(.0007,.0024);h=w.cross(z).normalized()*random.uniform(.004,.018)
    l=len(vs);vs.extend([p-h,p+w,p+h,p-w]);fs.append((l,l+1,l+2,l+3))
  if vs:obj('Pinceladas '+n,([tan,flap][tone] if part=='load' else [light,shade][tone]),vs,fs,g)

