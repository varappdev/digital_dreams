# Renders the world on the monitor: dawn hills with a door standing open. The
# dead bulb and the small plant from the real room are here too, lit and huge.
import bpy, math, random, sys
from mathutils import noise, Vector
out, W, H, S = sys.argv[-4], int(sys.argv[-3]), int(sys.argv[-2]), int(sys.argv[-1])
random.seed(4)
bpy.ops.wm.read_factory_settings(use_empty=True)
sc = bpy.context.scene
sc.render.engine = "CYCLES"
p = bpy.context.preferences.addons["cycles"].preferences
p.compute_device_type = "OPTIX"; p.get_devices()
for d in p.devices: d.use = d.type == "OPTIX"
sc.cycles.device = "GPU"; sc.cycles.samples = S; sc.cycles.use_denoising = True
sc.render.resolution_x, sc.render.resolution_y = W, H
sc.view_settings.view_transform = "Standard"
sc.render.filepath = out

def srgb(h): return tuple(((int(h[i:i+2],16)/255+.055)/1.055)**2.4 if int(h[i:i+2],16)>10 else int(h[i:i+2],16)/255/12.92 for i in (0,2,4))+(1,)
def mat(name, col, rough=.9, emit=0, col2=None, scale=6):
    m = bpy.data.materials.new(name); m.use_nodes = True; n = m.node_tree.nodes; l = m.node_tree.links
    b = n["Principled BSDF"]; b.inputs["Base Color"].default_value = srgb(col); b.inputs["Roughness"].default_value = rough
    if emit: b.inputs["Emission Color"].default_value = srgb(col); b.inputs["Emission Strength"].default_value = emit
    if col2:
        t = n.new("ShaderNodeTexNoise"); t.inputs["Scale"].default_value = scale; r = n.new("ShaderNodeValToRGB")
        r.color_ramp.elements[0].color, r.color_ramp.elements[1].color = srgb(col), srgb(col2)
        r.color_ramp.elements[0].position, r.color_ramp.elements[1].position = .4, .6
        l.new(t.outputs["Fac"], r.inputs[0]); l.new(r.outputs[0], b.inputs["Base Color"])
    return m
def add(o, m): o.data.materials.append(m); return o
def cube(loc, size, m, rot=(0,0,0)):
    bpy.ops.mesh.primitive_cube_add(size=1, location=loc, rotation=rot); o = bpy.context.object; o.scale = size; return add(o, m)

# Sky: deep blue at the top keeps white text readable, warm at the horizon.
w = bpy.data.worlds.new("w"); sc.world = w; w.use_nodes = True; n, l = w.node_tree.nodes, w.node_tree.links
g = n.new("ShaderNodeTexCoord"); s = n.new("ShaderNodeSeparateXYZ"); r = n.new("ShaderNodeValToRGB")
l.new(g.outputs["Window"], s.inputs[0]); l.new(s.outputs["Y"], r.inputs[0]); l.new(r.outputs[0], n["Background"].inputs[0])
e = r.color_ramp.elements
e[0].position, e[0].color = .46, srgb("ffd9a0"); e[1].position, e[1].color = 1, srgb("1c4a96")
for pos, c in ((.51,"f9b795"),(.565,"b9a3cc"),(.64,"4f7fc4"),(.76,"2a5fae")): x = e.new(pos); x.color = srgb(c)
# The camera sees the painted sky; the ground is lit by a plain one.
n["Background"].inputs[1].default_value = 1
lp = n.new("ShaderNodeLightPath"); b2 = n.new("ShaderNodeBackground"); b2.inputs[0].default_value = srgb("9dbbe8"); b2.inputs[1].default_value = .55
mix = n.new("ShaderNodeMixShader"); l.new(lp.outputs["Is Camera Ray"], mix.inputs[0]); l.new(b2.outputs[0], mix.inputs[1]); l.new(n["Background"].outputs[0], mix.inputs[2]); l.new(mix.outputs[0], n["World Output"].inputs[0])

def height(x, y):
    v = 2.6*noise.noise(Vector((x*.045+3, y*.05, 0))) + .5*noise.noise(Vector((x*.14, y*.14, 5)))
    return v + .055*max(0, y-8) - .9*math.exp(-(x*x)/60)*(1 if y < 30 else 0)
bpy.ops.mesh.primitive_grid_add(x_subdivisions=220, y_subdivisions=220, size=130, location=(0,60,0))
gr = bpy.context.object
for v in gr.data.vertices: v.co.z = height(v.co.x, v.co.y+60)
bpy.ops.object.shade_smooth(); add(gr, mat("grass","4f9a5c",col2="78bd68",scale=9))
def ground(x, y): return height(x, y)
def PX(y): return 1.0*math.sin((23-y)/28*4.4)*(23-y)/28

path = mat("path","ead9a8")
for i in range(240):
    t = i/239; y = -5+t*28; x = PX(y)
    if i == 0: bpy.ops.mesh.primitive_cylinder_add(vertices=10, radius=1, depth=1, location=(0,-60,-60)); disc = add(bpy.context.object, path).data
    o = bpy.data.objects.new("path", disc); o.location = (x, y, ground(x,y)+.02); o.scale = (.46*(1-.35*t),)*2+(.1,); sc.collection.objects.link(o)
dx, dy = 0, 23.6; dz = ground(dx, dy)-.05
frame, leaf, glow = mat("frame","f4efe2"), mat("door","d2503f"), mat("in","fff0b8",emit=5)
for sx in (-1,1): cube((dx+sx*.95, dy, dz+1.75), (.24,.34,3.6), frame)
cube((dx, dy, dz+3.6), (2.3,.38,.26), frame); cube((dx, dy+.12, dz+1.75), (1.7,.04,3.45), glow)
cube((dx+1.45, dy-.62, dz+1.75), (1.6,.1,3.4), leaf, (0,0,math.radians(-52)))
bpy.ops.mesh.primitive_uv_sphere_add(radius=.15, location=(dx+1.72,dy-1.12,dz+1.7)); add(bpy.context.object, mat("knob","ffd873",.3,emit=.4))
bpy.ops.object.light_add(type="POINT", location=(dx,dy-1.2,dz+1.4)); bpy.context.object.data.energy=90; bpy.context.object.data.color=(1,.74,.55); bpy.context.object.data.shadow_soft_size=.6

fl = [mat("f%d"%i,c) for i,c in enumerate(("fff3d6","ffb3c1","ffe07a"))]
heads = []
for m_ in fl:
    bpy.ops.mesh.primitive_uv_sphere_add(segments=6, ring_count=4, radius=1, location=(0,-60,-60)); heads.append(add(bpy.context.object, m_).data)
for i in range(900):
    y = random.uniform(-1, 26); x = random.uniform(-1,1)*(5+y*.7)
    if abs(x-PX(y)) < .8 or (abs(x) < 2 and y > 21): continue
    r_ = random.uniform(.035,.075); o = bpy.data.objects.new("fl", random.choice(heads)); o.location = (x,y,ground(x,y)+.1); o.scale = (r_,)*3; sc.collection.objects.link(o)
trunk, tree = mat("trunk","6b4a3a"), mat("tree","2f7a55",col2="4c9a62",scale=3)
for x,y,s_ in ((-13,30,1.5),(-10.4,33,1.1),(-17,36,1.7)):
    z = ground(x,y); cube((x,y,z+s_*.8),(.3*s_,.3*s_,1.8*s_),trunk)
    bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=3, radius=1.35*s_, location=(x,y,z+s_*2.6)); add(bpy.context.object, tree)

cl = mat("cloud","fff6ee",emit=.28)
def cloud(x, y, z, s_):
    mb = bpy.data.metaballs.new("c"); mb.resolution = .28*s_; o = bpy.data.objects.new("c", mb); sc.collection.objects.link(o); o.location = (x,y,z); mb.materials.append(cl)
    for i in range(22):
        t = random.uniform(-1,1); el = mb.elements.new(); el.co = (t*4.2*s_, random.uniform(-.6,.6)*s_, random.uniform(0,1.5)*(1-t*t)*s_); el.radius = random.uniform(1.7,2.7)*s_*(1-.5*abs(t))
cloud(-19,70,16.5,1.2); cloud(35,76,17.5,1.1); cloud(-47,92,13.5,1.0)

bpy.ops.object.light_add(type="SUN", rotation=(math.radians(62),0,math.radians(-48))); su = bpy.context.object.data; su.energy=2.6; su.color=(1,.83,.62); su.angle=.05
cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam")); sc.collection.objects.link(cam); sc.camera = cam
cam.location = (0,-9,3.2+ground(0,-4)); cam.rotation_euler = (math.radians(93),0,0); cam.data.lens = 34
def seen(u, v, depth):  # The point at this share of the way across and down the picture.
    up = (.5-v)*.794*depth; t = math.radians(3)
    return Vector((cam.location.x+(u-.5)*1.0588*depth, cam.location.y+depth*math.cos(t)-up*math.sin(t), cam.location.z+depth*math.sin(t)+up*math.cos(t)))
bulb_at, cord_top = seen(.529,.365,20), seen(.529,-.05,20)
bulb_parts = []
bpy.ops.mesh.primitive_uv_sphere_add(segments=32, ring_count=16, radius=.52, location=bulb_at); bulb_parts.append(add(bpy.context.object, mat("bulb","ffe9ae",emit=1.6))); bpy.ops.object.shade_smooth()
bpy.ops.mesh.primitive_cylinder_add(radius=.23, depth=.55, location=bulb_at+Vector((0,0,.72))); bulb_parts.append(add(bpy.context.object, mat("socket","20263a")))
mid = (bulb_at+Vector((0,0,.9))+cord_top)/2
bpy.ops.mesh.primitive_cylinder_add(radius=.05, depth=(cord_top-bulb_at).length-.9, location=mid); bulb_parts.append(add(bpy.context.object, mat("cord","20263a")))
halo = bpy.data.materials.new("halo"); halo.use_nodes = True; hn, hl = halo.node_tree.nodes, halo.node_tree.links; hn.clear()
hc = hn.new("ShaderNodeTexCoord"); hg = hn.new("ShaderNodeTexGradient"); hg.gradient_type = "SPHERICAL"; hp = hn.new("ShaderNodeMath"); hp.operation = "POWER"; hp.inputs[1].default_value = 1.8
ht, he, hm, ho = hn.new("ShaderNodeBsdfTransparent"), hn.new("ShaderNodeEmission"), hn.new("ShaderNodeMixShader"), hn.new("ShaderNodeOutputMaterial"); he.inputs[0].default_value = srgb("ffe3a0")
hl.new(hc.outputs["Object"], hg.inputs[0]); hl.new(hg.outputs["Fac"], hp.inputs[0]); hl.new(hp.outputs[0], hm.inputs[0]); hl.new(ht.outputs[0], hm.inputs[1]); hl.new(he.outputs[0], hm.inputs[2]); hl.new(hm.outputs[0], ho.inputs[0])
bpy.ops.mesh.primitive_circle_add(vertices=48, radius=1, fill_type="NGON", location=bulb_at+Vector((0,.7,0)), rotation=(math.pi/2,0,0)); bpy.context.object.scale = (1.55,)*3; bulb_parts.append(add(bpy.context.object, halo))
# The plant from the desk, as tall as a tree.
clay, green = mat("clay","c96f45"), mat("green","6cc25c",.5,col2="4c9a4a",scale=2)
gx, gy, k = 13.2, 33, 6.4; gz = ground(gx,gy)-.2
for z, h, r1, r2, m_ in ((.26,.5,.19,.28,clay),(.5,.1,.31,.31,clay),(.55,.03,.25,.25,trunk),(.9,.8,.025,.025,green)):
    bpy.ops.mesh.primitive_cone_add(vertices=40, radius1=r1*k, radius2=r2*k, depth=h*k, location=(gx,gy,gz+z*k)); add(bpy.context.object, m_); bpy.ops.object.shade_smooth_by_angle()
for z,ang,l_,tilt in ((.72,.2,.26,.5),(.85,2.9,.3,.45),(1.05,.5,.24,.7),(1.15,2.7,.28,.6),(1.28,1.7,.16,1.0)):
    right = math.cos(ang) > 0
    bpy.ops.mesh.primitive_uv_sphere_add(segments=20, ring_count=12, radius=1, location=(gx+math.cos(ang)*l_*.75*k, gy+(math.sin(ang)*l_*.5-.05)*k, gz+(z+tilt*l_*.5)*k)); o = bpy.context.object
    o.scale = (l_*k, l_*.42*k, .03*k); o.rotation_euler = (math.radians(35), -tilt if right else tilt, ang if right else ang+math.pi); add(o, green); bpy.ops.object.shade_smooth()
# "travel": night has fallen and only the light from the door is left.
if "travel" in out:
    for x in w.node_tree.nodes:
        if x.type == "BACKGROUND": x.inputs[1].default_value = 0
    for k in list(w.node_tree.links):
        if k.to_node == n["Background"]: w.node_tree.links.remove(k)
    n["Background"].inputs[0].default_value = srgb("0d0f13"); n["Background"].inputs[1].default_value = 1
    for o in bulb_parts: o.hide_render = True
    su.energy = 0; cl.node_tree.nodes["Principled BSDF"].inputs["Emission Strength"].default_value = 0
    for o in list(sc.objects):
        if o.type == "META": o.hide_render = True
        if o.type == "LIGHT" and o.data.type == "POINT": o.data.energy = 800; o.location.y -= 1.6; o.location.z += .6
bpy.ops.render.render(write_still=True)
