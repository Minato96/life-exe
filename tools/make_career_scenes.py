#!/usr/bin/env python3
"""Editorial career-key art using curated game-icons.net CC BY icons.

This is deliberately icon-led, not a fake screenshot: one consistent solid icon
family gives the six paths a recognisable visual key while keeping the existing
midnight/ivory/gold identity.
"""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFilter, ImageFont
import math, random, subprocess

ROOT=Path(__file__).resolve().parent.parent
OUT=ROOT/'assets/illustrations/careers'
W,H=1200,720
CAREERS=[
 ('technology','technology',(91,240,194)),
 ('business','business',(255,201,99)),
 ('finance','finance',(114,182,255)),
 ('creative','creative',(255,122,122)),
 ('service','service',(183,156,255)),
 ('entrepreneurship','entrepreneurship',(255,177,92)),
]


def icon_png(name,color):
    svg=ROOT/f'assets/icons/career/{name}.svg'
    png=Path('/tmp')/f'career_{name}_{color[0]}.png'
    tmp=Path('/tmp')/f'career_{name}_{color[0]}.svg'
    s=svg.read_text().replace('#FFFFFF','#%02x%02x%02x'%color)
    tmp.write_text(s)
    subprocess.run(['magick','-background','none',str(tmp),'-resize','420x420',str(png)],check=True)
    return Image.open(png).convert('RGBA')


def make(name,icon,color):
    canvas=Image.new('RGBA',(W,H),(7,12,20,255))
    d=ImageDraw.Draw(canvas)
    for y in range(H):
        t=y/(H-1)
        c=(int(6+12*t),int(11+16*t),int(20+24*t))
        d.line([(0,y),(W,y)],fill=c)
    rnd=random.Random(hash(name)&0xffff)
    for _ in range(90):
        x,y=rnd.randrange(W),rnd.randrange(40,470)
        d.ellipse((x,y,x+1,y+1),fill=(200,220,255,rnd.randrange(12,42)))
    # receding city blocks
    for i in range(18):
        bw=rnd.randrange(45,110); bh=rnd.randrange(40,190)
        x=i*72-40
        d.rectangle((x,500-bh,x+bw,540),fill=(13,23,38,235))
        for yy in range(510-bh,520,20):
            for xx in range(x+12,x+bw-8,22):
                if rnd.random()<0.3:
                    d.rectangle((xx,yy,xx+4,yy+5),fill=(100,145,180,42))
    # large quiet ring + halo
    glow=Image.new('RGBA',(W,H),(0,0,0,0)); gd=ImageDraw.Draw(glow)
    gd.ellipse((W//2-300,40,W//2+300,640),fill=(*color,20))
    canvas=Image.alpha_composite(canvas,glow.filter(ImageFilter.GaussianBlur(50)))
    d=ImageDraw.Draw(canvas)
    d.ellipse((W//2-270,90,W//2+270,630),outline=(*color,60),width=2)
    d.ellipse((W//2-250,110,W//2+250,610),outline=(*color,35),width=1)
    ic=icon_png(icon,color)
    canvas.alpha_composite(ic,(W//2-ic.width//2,130))
    # lower vignette; no text is baked in
    shade=Image.new('RGBA',(W,H),(0,0,0,0)); sd=ImageDraw.Draw(shade)
    for y in range(440,H):
        sd.line([(0,y),(W,y)],fill=(2,5,10,int(120*(y-440)/(H-440))))
    canvas=Image.alpha_composite(canvas,shade)
    canvas.convert('RGB').save(OUT/f'career_{name}.webp','WEBP',quality=91,method=6)


def main():
    for name,icon,color in CAREERS:
        make(name,icon,color); print(name)

if __name__=='__main__': main()
