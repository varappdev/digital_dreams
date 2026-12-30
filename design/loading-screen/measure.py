# Contrast of the title and the writing in the room, from the game-ready
# pictures, and whether any pixel gets much darker as the monitor comes on.
import numpy as np
from PIL import Image
def lum(name):
    c = np.asarray(Image.open(f"renders/{name}.png").convert("RGB"), float) / 255
    return np.where(c <= .03928, c / 12.92, ((c + .055) / 1.055) ** 2.4) @ [.2126, .7152, .0722]
sky = lum("dream")[int(264 * .09):int(264 * .25), 24:328]
print("title at its brightest sky pixel", round(1.05 / (sky.max() + .05), 2))
on, off = lum("room_on"), lum("room_off")
for name, (x0, y0, x1, y1) in {"RENT LATE": (322, 238, 396, 300), "CALL HOME": (632, 238, 704, 300), "FINAL NOTICE": (760, 380, 873, 440)}.items():
    part = on[y0:y1, x0:x1]
    print(name, round((np.percentile(part, 60) + .05) / (np.percentile(part, 4) + .05), 2))
# One letter's height gives the size of the notes' type on an upright phone 393 px
# wide, where one pixel of the picture is 216 / 264 px.
from PIL import ImageFont
x0, y0, x1, y1 = ImageFont.truetype("C:/Windows/Fonts/segoepr.ttf", 1000).getbbox("E")
for name, (a, b, c, d) in {"last E of LATE": (377, 268, 394, 304), "last E of HOME": (690, 270, 707, 304)}.items():
    part = on[b:d, a:c]; dark = part < np.percentile(part, 60) * .5
    rows = np.where(dark.sum(1) > 1)[0]; print(name, "type size on an upright phone", round((np.ptp(rows) + 1) * 216 / 264 / ((y1 - y0) / 1000), 1))
part = on[605:648, 198:248]
print("3:47", round((np.percentile(part, 99) + .05) / (np.percentile(part, 30) + .05), 2))
print("pixels over 10% darker once on", (on < off - .1).mean(), "mean light", off.mean().round(4), "to", on.mean().round(4))
