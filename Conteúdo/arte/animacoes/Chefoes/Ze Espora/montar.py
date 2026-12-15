import sys
from PIL import Image
saida=sys.argv[1]; arqs=sys.argv[2].split('|'); cols=int(sys.argv[3]) if len(sys.argv)>3 else 6
ims=[Image.open(f) for f in arqs]; w,h=ims[0].size; rows=(len(ims)+cols-1)//cols
m=Image.new('RGB',(w*cols,h*rows))
for i,im in enumerate(ims): m.paste(im,((i%cols)*w,(i//cols)*h))
m.save(saida); print(saida)
