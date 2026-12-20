from PIL import Image, ImageDraw, ImageFont
import os
os.makedirs("assets/icon", exist_ok=True)
S = 1024
def font(size):
    for p in ["/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"]:
        try:
            return ImageFont.truetype(p, size)
        except Exception:
            pass
    return ImageFont.load_default()
def disc(d, box, top=(255,224,138), bot=(200,146,26)):
    x0,y0,x1,y1 = box
    h = y1 - y0
    for i in range(h):
        k = i / h
        c = tuple(int(top[j]*(1-k)+bot[j]*k) for j in range(3))
        d.line([(x0,y0+i),(x1,y0+i)], fill=c)
def make(bg):
    im = Image.new("RGBA", (S,S), (11,19,48,255) if bg else (0,0,0,0))
    cx, r = S//2, 300
    mask = Image.new("L", (S,S), 0)
    ImageDraw.Draw(mask).ellipse((cx-r,cx-r,cx+r,cx+r), fill=255)
    layer = Image.new("RGBA", (S,S), (0,0,0,0))
    disc(ImageDraw.Draw(layer), (cx-r,cx-r,cx+r,cx+r))
    im.paste(layer, (0,0), mask)
    d = ImageDraw.Draw(im)
    f = font(260)
    w = d.textlength("777", font=f)
    d.text((cx - w/2, cx - 150), "777", font=f, fill=(11,19,48,255))
    return im
make(True).save("assets/icon/icon.png")
make(False).save("assets/icon/icon_fg.png")
