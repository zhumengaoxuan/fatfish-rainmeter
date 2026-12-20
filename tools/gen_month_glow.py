# Generate baked glow month labels for @Resources/glow/month_1.png ... month_12.png.
# Style follows existing clock digits: white core (240,240,248), cool blue halo (184,216,248).
# Canvas 270x144 (3x of 90x48); core ink starts at (14,12) in 1x coords.
from PIL import Image, ImageDraw, ImageFont, ImageFilter
import numpy as np, os
S=3; W1,H1=90,48; W,H=W1*S,H1*S
FONT=ImageFont.truetype(r'C:\Windows\Fonts\msyhbd.ttc',68)
core_left,core_top=14*S,12*S
outdir=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','@Resources','glow')
for m in range(1,13):
    txt=str(m)+'月'; bb=FONT.getbbox(txt)
    mask=Image.new('L',(W,H),0); ImageDraw.Draw(mask).text((core_left-bb[0],core_top-bb[1]),txt,font=FONT,fill=255)
    mf=np.array(mask).astype(np.float32)/255.0
    b1=np.array(mask.filter(ImageFilter.GaussianBlur(7.5))).astype(np.float32)/255.0
    b2=np.array(mask.filter(ImageFilter.GaussianBlur(16))).astype(np.float32)/255.0
    ga=np.clip((b1*0.95+b2*0.35)*255,0,205)
    glow=np.zeros((H,W,4),dtype=np.uint8); glow[:,:,0]=184; glow[:,:,1]=216; glow[:,:,2]=248; glow[:,:,3]=ga.astype(np.uint8)
    core=np.zeros((H,W,4),dtype=np.uint8); core[:,:,0]=240; core[:,:,1]=240; core[:,:,2]=248; core[:,:,3]=(mf*255).astype(np.uint8)
    out=Image.alpha_composite(Image.fromarray(glow,'RGBA'),Image.fromarray(core,'RGBA'))
    out.save(os.path.join(outdir,'month_%d.png'%m))
print('generated 12 month glow assets')
