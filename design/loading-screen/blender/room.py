# Renders the real room round the monitor. Pass "on" or "off". The camera faces
# the monitor squarely and is shifted, so its picture stays a true rectangle.
import bpy, math, random, sys
from mathutils import Vector
state, out, W, H, S, pic = sys.argv[-6], sys.argv[-5], int(sys.argv[-4]), int(sys.argv[-3]), int(sys.argv[-2]), sys.argv[-1]
on = state == "on"
random.seed(11)
bpy.ops.wm.read_factory_settings(use_empty=True)
sc = bpy.context.scene; sc.render.engine = "CYCLES"
p = bpy.context.preferences.addons["cycles"].preferences; p.compute_device_type = "OPTIX"; p.get_devices()
for d in p.devices: d.use = d.type == "OPTIX"
sc.cycles.device = "GPU"; sc.cycles.samples = S; sc.cycles.use_denoising = True
sc.render.resolution_x, sc.render.resolution_y = W, H; sc.view_settings.view_transform = "Standard"; sc.render.filepath = out
def srgb(h): return tuple((c/12.92 if c<=.04045 else ((c+.055)/1.055)**2.4) for c in (int(h[i:i+2],16)/255 for i in (0,2,4)))+(1,)
def mat(name, col, rough=.75, emit=0, col2=None, scale=4, bump=0):
    m = bpy.data.materials.new(name); m.use_nodes = True; n, l = m.node_tree.nodes, m.node_tree.links; b = n["Principled BSDF"]
    b.inputs["Base Color"].default_value = srgb(col); b.inputs["Roughness"].default_value = rough
    if emit: b.inputs["Emission Color"].default_value = srgb(col); b.inputs["Emission Strength"].default_value = emit
    if col2 or bump:
        c = n.new("ShaderNodeTexCoord"); t = n.new("ShaderNodeTexNoise"); t.inputs["Scale"].default_value = scale; t.inputs["Detail"].default_value = 8; l.new(c.outputs["Object"], t.inputs[0])
        if col2:
            r = n.new("ShaderNodeValToRGB"); e = r.color_ramp.elements; e[0].color, e[1].color = srgb(col), srgb(col2); e[0].position, e[1].position = .38, .66
            l.new(t.outputs["Fac"], r.inputs[0]); l.new(r.outputs[0], b.inputs["Base Color"])
        if bump: q = n.new("ShaderNodeBump"); q.inputs["Strength"].default_value = bump; l.new(t.outputs["Fac"], q.inputs["Height"]); l.new(q.outputs[0], b.inputs["Normal"])
    return m
def add(o, m): o.data.materials.append(m); return o
def cube(loc, size, m, rot=(0,0,0), bev=.02):
    bpy.ops.mesh.primitive_cube_add(size=1, location=loc, rotation=rot); o = bpy.context.object; o.scale = size; bpy.ops.object.transform_apply(location=False, rotation=False)
    if bev: x = o.modifiers.new("b","BEVEL"); x.width = bev; x.segments = 3
    return add(o, m)
def cyl(loc, r, h, m, rot=(0,0,0), r2=None):
    bpy.ops.mesh.primitive_cone_add(vertices=40, radius1=r, radius2=r if r2 is None else r2, depth=h, location=loc, rotation=rot); bpy.ops.object.shade_smooth_by_angle(); return add(bpy.context.object, m)
def words(*a, **k):  # Writing on paper: too dark to read until the monitor is on.
    o = text(*a, **k); o.hide_render = not on; return o
hand = bpy.data.fonts.load("C:/Windows/Fonts/segoepr.ttf")
def text(s, loc, size, m, rot=(math.pi/2,0,0), align="CENTER"):
    bpy.ops.object.text_add(location=loc, rotation=rot); o = bpy.context.object; o.data.body = s; o.data.size = size; o.data.align_x = align; o.data.align_y = "CENTER"; o.data.extrude = .002; return add(o, m)
def area(loc, rot, size, energy, col, size_y=None):
    bpy.ops.object.light_add(type="AREA", location=loc, rotation=rot); d = bpy.context.object.data; d.size = size; d.energy = energy; d.color = col
    if size_y: d.shape = "RECTANGLE"; d.size_y = size_y
    return d
D = -1.98                     # desk top
wall = mat("wall","6b6f73",.95,col2="565b61",scale=.7,bump=.12); wood = mat("wood","5b4a3d",.55,col2="433529",scale=2.2); woodd = mat("woodd","3b3029",.7)
plast = mat("plast","b9b19d",.5,bump=.02,scale=60); plastd = mat("plastd","8b8475",.6); dark = mat("dark","17191d",.4); paper = mat("paper","d9d6cc",.9); paper2 = mat("paper2","bdb8aa",.9); red = mat("red","b3261e",.7); ink = mat("ink","2b2f38",.9)
cube((0,3.1,0),(26,.2,16),wall,bev=0); cube((0,.55,D-.12),(15,5,.24),wood)
cube((0,2.98,D+.0),(26,.06,.3),woodd)
# Desk front: drawers, one left hanging open.
cube((0,-1.75,D-3.2),(15,.12,6),woodd,bev=0)
for x in (-4.6,4.6):
    for i in range(3):
        o = .55 if (x>0 and i==0) else 0
        cube((x,-1.9-o/2,D-.95-i*1.35),(3.4,.18+o,1.18),wood); cyl((x,-2.08-o,D-.95-i*1.35),.1,.16,plastd,(math.pi/2,0,0))
# A shallow middle drawer, too full of post to shut.
cube((0,-1.8,D-.97),(3.84,.06,1.2),dark,bev=0); cube((0,-2.0,D-1.0),(3.7,.5,.95),wood); cube((0,-1.98,D-.53),(3.5,.46,.05),dark,bev=0); cyl((0,-2.3,D-1.07),.1,.14,plastd,(math.pi/2,0,0))
for x,t,h,m_ in ((-1.2,-9,.62,0),(-.65,5,.5,1),(-.1,-3,.66,0),(.5,8,.52,1),(1.15,-6,.6,0)):
    c_ = cube((x,-1.98,D-.55),(1,.03,h),paper2 if m_ else paper,(math.radians(-3),math.radians(t),0),.005)
    if m_ == 0: q = cube((0,0,0),(.3,.012,.14),red,bev=0); q.parent = c_; q.location = (.32,-.022,h*.3)
# Monitor.
P = (3.6, 2.7)
bez = cube((0,.1,-.085),(4.3,.55,3.77),plast,bev=0)
hole = cube((0,.1,0),(P[0],2,P[1]),plast,bev=0); hole.hide_render = True
k = bez.modifiers.new("h","BOOLEAN"); k.object = hole; k.solver = "EXACT"; k = bez.modifiers.new("b","BEVEL"); k.width = .06; k.segments = 4; k.limit_method = "ANGLE"
cube((0,.75,-.05),(4.2,.9,3.5),plast,bev=.12); cube((0,1.6,-.05),(3.1,1.2,2.6),plastd,bev=.3)
for i in range(4): cyl((-1.4+i*.2,-.17,-1.66),.05,.05,plastd,(math.pi/2,0,0))
cyl((-1.72,-.17,-1.66),.05,.05,mat("led","ffd66e" if on else "e0913a",.4,emit=6 if on else 1.2),(math.pi/2,0,0))
glass = bpy.data.materials.new("glass"); glass.use_nodes = True; b = glass.node_tree.nodes["Principled BSDF"]; b.inputs["Base Color"].default_value = srgb("0b0e12"); b.inputs["Roughness"].default_value = .12
bpy.ops.mesh.primitive_plane_add(size=1, location=(0,.06,0), rotation=(math.pi/2,0,0)); g = bpy.context.object; g.scale = (*P,1); add(g, glass)
if on:
    im = glass.node_tree.nodes.new("ShaderNodeTexImage"); im.image = bpy.data.images.load(pic)
    glass.node_tree.links.new(im.outputs[0], b.inputs["Emission Color"]); b.inputs["Emission Strength"].default_value = 1
    def spill(loc, power, col, r=.8):
        bpy.ops.object.light_add(type="POINT", location=loc); d = bpy.context.object.data; d.energy = power; d.color = col; d.shadow_soft_size = r; bpy.context.object.visible_glossy = False
    area((0,-.55,0),(math.pi/2,0,0),3.0,30,(.60,.77,1),2.7)
    spill((0,-2.2,.35),95,(.60,.78,1)); spill((-2.9,-2.0,-.3),60,(.66,.8,1),.5); spill((2.9,-2.0,-.3),60,(.66,.8,1),.5); spill((0,-1.3,-1.3),20,(.86,1,.74),.5)
    area((0,2.2,.3),(math.radians(-90),0,0),4.6,75,(.42,.62,1),3.6)     # halo on the wall behind the case
# Keyboard, mouse.
cube((-.15,-.91,D+.04),(3.5,.8,.08),plast,(math.radians(2),0,0),.03)
for r in range(4):
    for c in range(14):
        if r == 3 and 4 < c < 10: continue  # The space bar covers these.
        wide = 5*.242 if r == 3 and c == 4 else 0
        cube((-1.72+c*.242+wide/2,-.64-r*.18,D+.1-r*.007),(.2+wide,.14,.06),plastd if c in (0,13) else paper2,(math.radians(2),0,0),.02)
mx, turn = 2.72, math.radians(-14)
body = cube((mx,-.98,D+.12),(.4,.6,.23),plast,(math.radians(2),0,turn),.1); bpy.ops.object.shade_smooth()
def on_mouse(size, loc): q = cube((0,0,0),size,dark,bev=0); q.parent = body; q.location = loc
on_mouse((.32,.012,.012),(0,.02,.112)); on_mouse((.012,.24,.012),(0,.14,.112)); on_mouse((.05,.1,.03),(0,.16,.115))
cable = bpy.data.curves.new("cable","CURVE"); cable.dimensions = "3D"; cable.bevel_depth = .022; sp = cable.splines.new("BEZIER"); route = ((mx+.07,-.69,.06),(mx-.08,-.4,.03),(2.45,.1,.03),(1.7,.75,.03)); sp.bezier_points.add(len(route)-1)
for pt,(x,y,z) in zip(sp.bezier_points,route): pt.co = (x,y,D+z); pt.handle_left_type = pt.handle_right_type = "AUTO"
o = bpy.data.objects.new("cable",cable); sc.collection.objects.link(o); cable.materials.append(plastd)
# Letters: a slumped pile nobody has opened, and the last one taped to the wall.
for i in range(11):
    sheet_ = cube((3.13+random.uniform(-.08,.08),.15+random.uniform(-.1,.1),D+.04+i*.062),(1.15,.85,.045),paper if i%3 else paper2,(0,random.uniform(-.015,.015),random.uniform(-.16,.16)),.008)
    if i in (4,7,10): q = cube((0,0,0),(.3,.012,.043),red,bev=0); q.parent = sheet_; q.location = (-.28,-.427,0)
env = cube((3.75,2.93,-.12),(1.5,.02,1.5),mat("letter","f1eee4",.9,emit=.2 if on else 0),(0,math.radians(3),0),.004)
tape = mat("tape","a99a6a",.6)
for x,t in ((-.63,38),(.63,-40)): q = cube((0,0,0),(.4,.012,.14),tape,bev=0); q.parent = env; q.location = (x,-.02,.68); q.rotation_euler = (0,math.radians(-t),0)
for i in range(4): q = cube((0,0,0),(1.1 if i<3 else .65,.006,.035),mat("line%d"%i,"8b8d8f"),bev=0); q.parent = env; q.location = (0 if i<3 else -.225,-.014,-.32-i*.1); q.hide_render = not on
stern = mat("stern","6e0d0b",.9)
def on_env(o, x, z): o.parent = env; o.location = (x,-.028,z); o.rotation_euler = (math.pi/2,0,0)
on_env(words("FINAL",(0,0,0),.34,stern),0,.34); on_env(words("NOTICE",(0,0,0),.34,stern),0,.0)
# Noodle pots, stacked and left.
cup, band = mat("cup","d8d2c4",.6), mat("band","9c4236",.7)
def pot(x,y,z,k=1): cyl((x,y,z+.36*k),.3*k,.72*k,cup,r2=.42*k); cyl((x,y,z+.36*k),.352*k,.3*k,band,r2=.396*k)
def hollow_pot(x,y,z):  # An open cup with real walls.
    bpy.ops.mesh.primitive_cone_add(vertices=48, radius1=.3, radius2=.42, depth=.72, end_fill_type="NOTHING", location=(x,y,z)); o = bpy.context.object; k = o.modifiers.new("s","SOLIDIFY"); k.thickness = .03; add(o,cup); bpy.ops.object.shade_smooth()
    cyl((x,y,z-.345),.3,.02,cup); cyl((x,y,z-.2),.33,.01,mat("broth","6b4426",.4))
    bpy.ops.mesh.primitive_cone_add(vertices=48, radius1=.354, radius2=.398, depth=.3, end_fill_type="NOTHING", location=(x,y,z)); add(bpy.context.object,band); bpy.ops.object.shade_smooth()
pot(-3.5,.5,D); pot(-3.5,.5,D+.36); hollow_pot(-3.5,.5,D+1.08); pot(-4.42,.35,D,.9)
cyl((-4.42,.35,D+.66),.39,.05,cup); cyl((-4.42,.35,D+.695),.34,.03,cup)
cyl((-4.37,.3,D+.88),.02,.9,plastd,(math.radians(8),math.radians(16),0))
# The one good thing: a small plant, watered, leaning to the light.
clay, green = mat("clay","b8643f",.8), mat("green","69b85a",.5,col2="4c9a4a")
px,py,slim = 1.99,-.75,.7  # Slim enough for an upright phone to show all of it.
cyl((px,py,D+.22),.19*slim,.42,clay,r2=.28*slim); cyl((px,py,D+.42),.31*slim,.08,clay); cyl((px,py,D+.445),.25*slim,.04,woodd)
def leaf(z,ang,l,tilt):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=20,ring_count=12,radius=1,location=(px-.1*(z-.5)+math.cos(ang)*l*.75,py+math.sin(ang)*l*.5-.05,D+z+tilt*l*.5)); o=bpy.context.object; o.scale=(l,l*.42,.03); o.rotation_euler=(0,-tilt if math.cos(ang)>0 else tilt,ang if math.cos(ang)>0 else ang+math.pi); add(o,green); bpy.ops.object.shade_smooth()
cyl((px-.04,py,D+.7),.02,.6,green,(0,math.radians(-8),0))
for z,an,l,t in ((.6,.2,.26,.5),(.7,2.9,.23,.45),(.85,.5,.24,.7),(.93,2.7,.23,.6),(1.03,1.7,.16,1.0)): leaf(z,an,l*slim,t)
# Alarm clock at a bad hour.
cube((-2.87,-.15,D+.27),(.7,.5,.5),dark,bev=.06); text("3:47",(-2.87,-.415,D+.27),.3,mat("digits","e08a3c",emit=.9))
# Window: a grey block opposite, blinds hanging crooked.
wx,wz = -4.1,2.65
cube((wx,3.0,wz),(2.2,.12,3.3),woodd)
sky = mat("night","2b3644",emit=.55); cube((wx,2.95,wz),(1.8,.1,2.9),sky,bev=0)
bl = mat("block","1d242d",emit=.5); lit = mat("lit","8a7a55",emit=.55)
for x,h in ((-.6,1.7),(.0,2.3),(.6,1.35)):
    cube((wx+x,2.9,wz-1.45+h/2),(.57,.06,h),bl,bev=0)
    for r in range(int(h/.36)):
        for c in range(3): cube((wx+x-.17+c*.17,2.86,wz-1.2+r*.36),(.1,.02,.18),lit if (r*7+c*3+int(x*4))%11==0 else sky,bev=0)
cube((wx,2.84,wz),(.1,.1,2.9),mat("pane","17191d",1),bev=0); cube((wx,2.7,wz-1.75),(2.3,.5,.12),wood)
slat = mat("slat","8d8c86",.7)
for i in range(9): cube((wx,2.7,wz+1.5-i*.13),(2.0,.16,.02),slat,(math.radians(35),math.radians(0 if i<7 else 3.2*(i-6)),0),0)
# Calendar: days crossed off, then nobody bothered.
cx,cz = 3.78,1.76
cube((cx,2.96,cz),(1.5,.05,1.8),paper,(0,math.radians(-3),0),.01); cube((cx-.04,2.92,cz+.72),(1.5,.04,.36),mat("cal","8398ad"),(0,math.radians(-3),0),0)
for i in range(28):
    r,c = divmod(i,7); x,z = cx-.63+c*.2, cz+.38-r*.33
    cube((x,2.92,z),(.17,.02,.26),paper2,bev=0)
    if i<12:
        for s_ in (-1,1): cube((x,2.9,z),(.19,.012,.03),red,(0,s_*.8,0),0).hide_render = not on
# A dead bulb, hung where every screen shape shows it.
bulb = mat("bulb","9aa3a8",.15)
cyl((.42,1.4,3.9),.018,3.1,dark); cyl((.42,1.4,2.35),.09,.24,dark); bpy.ops.mesh.primitive_uv_sphere_add(radius=.2,location=(.42,1.4,2.08)); add(bpy.context.object,bulb); bpy.ops.object.shade_smooth()
# Notes stuck to the case, so every screen shape shows them.
black = mat("black","0b0c10",.95)
yel, pink = mat("yel","e0d6a6",.85,emit=.05 if on else 0), mat("pink","e6b8b4",.85,emit=.1 if on else 0)
def note(x,z,m,rows,tilt,size):
    n_ = cube((x,-.2,z),(.92,.012,.8),m,(math.radians(-5),math.radians(tilt),0),0)
    for i,t in enumerate(rows): o = words(t,(0,0,0),size,black); o.data.font = hand; o.data.offset = .004; o.parent = n_; o.location = (0,-.012,(len(rows)-1)*.17-i*.34); o.rotation_euler = (math.pi/2,0,0)
note(-1.56,1.83,yel,("RENT","LATE"),-5,.44); note(1.56,1.83,pink,("CALL","HOME"),4,.43)
cube((0,-1,-5.86),(26,9,.2),mat("floor","3c3431",.7,col2="2c2624",scale=1.5),bev=0)
area((0,-6,-2.6),(math.radians(80),0,0),3,60 if on else 18,(.55,.7,1))
# Light: thin street light from the window side, well off the wall so its edge never shows there.
area((wx,1.2,wz),(math.radians(-68),0,math.radians(12)),3,110,(.55,.68,.9)); area((0,-7,6),(math.radians(48),0,0),9,150 if on else 115,(.5,.6,.8))
w = bpy.data.worlds.new("w"); sc.world = w; w.use_nodes = True; w.node_tree.nodes["Background"].inputs[0].default_value = srgb("2c3542"); w.node_tree.nodes["Background"].inputs[1].default_value = .22
# 352 of the 1024 pixels across are the picture; its centre is the image centre.
cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam")); sc.collection.objects.link(cam); sc.camera = cam
up, dist = 2.1, 15; cam.location = (0,-dist,up); cam.rotation_euler = (math.pi/2,0,0)
view = P[0]*1024/352; cam.data.sensor_width = 36; cam.data.lens = 36*dist/view; cam.data.shift_y = -up/view
bpy.ops.render.render(write_still=True)
