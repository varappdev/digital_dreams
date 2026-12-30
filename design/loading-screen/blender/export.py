# Turns the renders into the game's pictures: few colours, crisp pixels, edges
# that melt into the UI background so no screen shape ever shows a border.
import sys, os, glob, base64, zstandard
import numpy as np
from PIL import Image
D = sys.argv[1]; BG = np.array([13,15,19], float)
B = np.array([[0,32,8,40,2,34,10,42],[48,16,56,24,50,18,58,26],[12,44,4,36,14,46,6,38],[60,28,52,20,62,30,54,22],[3,35,11,43,1,33,9,41],[51,19,59,27,49,17,57,25],[15,47,7,39,13,45,5,37],[63,31,55,23,61,29,53,21]])/64-.5
def crush(a, colours, amount, keep=None):
    h, w, _ = a.shape
    seen = a if keep is None else np.vstack([a, np.tile(np.repeat(keep, w//len(keep)+1, 0)[:w], (48,1,1))])  # Shades too rare to win a place alone.
    pal = Image.fromarray(seen.clip(0,255).astype("uint8")).quantize(colours, method=Image.Quantize.MAXCOVERAGE, kmeans=12)
    d = a + np.tile(B,(h//8+1,w//8+1))[:h,:w,None]*amount
    out = Image.fromarray(d.clip(0,255).astype("uint8")).quantize(palette=pal, dither=Image.Dither.NONE)
    # Pixels that are only background take its exact colour, so the picture has no visible edge.
    flat = np.abs(a-BG).max(-1) < 1.5
    if flat.any():
        colours_ = np.array(out.getpalette()[:768]).reshape(-1,3); spare = 255
        colours_ = np.vstack([colours_, np.zeros((256-len(colours_),3),int)]); colours_[spare] = BG
        index = np.asarray(out).copy(); index[flat] = spare
        out = Image.fromarray(index, "P"); out.putpalette(colours_.astype("uint8").ravel().tolist())
    return out
REDS = BG+(np.array([84,38,36])-BG)*np.linspace(.35,1,8)[:,None]  # The cups' red, down into shadow.
def load(n): return np.asarray(Image.open(f"{D}/{n}").convert("RGB"), float)
for s in ("on","off"):
    a = load(f"{s}_raw.png"); h, w, _ = a.shape
    y, x = np.mgrid[0:h,0:w]; ex = np.minimum(x, w-1-x)/120; ey = np.minimum(y, (h-1-y)*.8)/110
    m = np.clip(np.minimum(ex,ey),0,1); m = (m*m*(3-2*m))[...,None]
    crush(BG+(a-BG)*m, 224, 7, REDS).save(f"{D}/room_{s}.png", optimize=True)
t = np.asarray(Image.open(f"{D}/travel_raw.png").convert("RGB").resize((352,264), Image.LANCZOS), float)
y, x = np.mgrid[0:264,0:352]; m = np.clip(1.25-np.hypot((x-176)/150,(y-168)/110),0,1)*np.clip((258-y)/40,0,1); m = (m*m*(3-2*m))[...,None]
crush(BG+(np.maximum(t,BG)-BG)*m, 200, 8).save(f"{D}/travel.png", optimize=True)
im = Image.open(f"{D}/dream_raw.png").convert("RGB").resize((352,264), Image.LANCZOS)
crush(np.asarray(im,float), 200, 14).save(f"{D}/dream.png", optimize=True)
# The game reads these: ready-made RGBA pixels, packed as text. Scene.luau lists how many parts each has.
P = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../../src/first/Art"); os.makedirs(P, exist_ok=True)
for f in ("room_on","room_off","dream","travel"):
    i = Image.open(f"{D}/{f}.png").convert("RGBA")
    t = base64.b64encode(zstandard.compress(i.tobytes(), 22)).decode()
    for old in glob.glob(f"{P}/{f}_*.txt"): os.remove(old)  # A longer picture before may have left an extra part.
    for n in range(0, len(t), 190000): open(f"{P}/{f}_{n//190000+1}.txt","w").write(t[n:n+190000])
    print(f, i.size, len(t), "characters in", -(-len(t)//190000), "parts")
print({f:os.path.getsize(f"{D}/{f}") for f in ("room_on.png","room_off.png","dream.png","travel.png")})
