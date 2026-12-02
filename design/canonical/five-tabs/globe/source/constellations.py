"""Re-use the reviewed Blender instrument; author a spherical atlas of ten lessons."""
from pathlib import Path
import importlib.util
import json
import math
import bpy
import numpy as np

ROOT=Path(__file__).resolve().parents[1]
BUILD=ROOT/'materials'
OLD=ROOT/'source'
spec=importlib.util.spec_from_file_location('instrument_source',OLD/'build_scene.py')
source=importlib.util.module_from_spec(spec);spec.loader.exec_module(source)

# Ordered coordinates of designed asterisms in their local tangent planes.
# These are lesson marks inspired by the submitted atlas, not named historical stars.
patterns=[
 ([(-.94,-.35),(-.60,.05),(-.32,.66),(.06,.45),(.28,.03),(.78,-.31),(.51,-.71)],[(0,1),(1,2),(2,3),(3,4),(4,5),(4,6)],2),
 ([(-.95,.31),(-.54,.46),(-.22,-.14),(.22,-.54),(.68,-.06),(.90,.55),(.38,.70)],[(0,1),(1,2),(2,3),(3,4),(4,5),(5,6)],4),
 ([(-.94,-.21),(-.49,-.41),(-.18,.03),(.08,.51),(.50,.65),(.88,.16),(.61,-.58)],[(0,1),(1,2),(2,3),(3,4),(4,5),(2,6)],3),
 ([(-.91,.54),(-.58,.20),(-.67,-.44),(-.11,-.61),(.27,-.13),(.67,.07),(.91,.55)],[(0,1),(1,2),(2,3),(3,4),(4,5),(5,6),(1,4)],4),
 ([(-.90,-.46),(-.57,-.03),(-.49,.50),(-.03,.22),(.40,.63),(.82,.43)],[(0,1),(1,2),(2,3),(3,4),(4,5)],3),
 ([(-.84,.22),(-.57,-.36),(-.07,-.24),(.08,.35),(.55,.53),(.86,-.10)],[(0,1),(1,2),(2,3),(3,4),(4,5),(0,3)],1),
 ([(-.85,-.56),(-.57,-.23),(-.27,.45),(.18,.67),(.51,.21),(.79,-.23),(.31,-.42)],[(0,1),(1,2),(2,3),(3,4),(4,5),(4,6)],2),
 ([(-.95,.24),(-.47,-.39),(-.05,-.08),(.30,.46),(.80,.37),(.64,-.42)],[(0,1),(1,2),(2,3),(3,4),(4,5),(2,5)],4),
 ([(-.92,-.27),(-.37,-.10),(-.14,.47),(.20,.72),(.54,.31),(.40,-.26),(.86,-.53)],[(0,1),(1,2),(2,3),(3,4),(4,5),(5,6),(1,5)],3),
 ([(-.88,.51),(-.66,-.13),(-.16,-.51),(.19,-.32),(.46,.22),(.85,.55)],[(0,1),(1,2),(2,3),(3,4),(4,5),(1,4)],4)
]

def build_atlas():
    w,h=2048,1024
    j,i=np.mgrid[:h,:w].astype(np.float32)
    lng=(i+.5)*2*np.pi/w-np.pi;lat=np.pi/2-(j+.5)*np.pi/h
    x=np.cos(lat)*np.sin(lng);y=np.sin(lat);z=np.cos(lat)*np.cos(lng)
    ink=np.zeros((h,w,3),np.float32)
    groups=[]
    for level,(points,edges,bright) in enumerate(patterns):
        th=level*math.pi/9
        count=max(1,round(10*math.sin(th)))
        for k in range(count):
            phi=2*math.pi*(k/count+.061*(level%3))
            c=np.array([math.sin(th)*math.cos(phi), math.sin(th)*math.sin(phi), math.cos(th)])
            east=np.cross([0,1,0],c)
            if np.linalg.norm(east)<.01:east=np.cross([1,0,0],c)
            east/=np.linalg.norm(east);north=np.cross(c,east)
            ang=.22*math.sin(k*2.7+level*1.1)
            east,north=east*math.cos(ang)+north*math.sin(ang),north*math.cos(ang)-east*math.sin(ang)
            facing=c[0]*x+c[1]*y+c[2]*z
            mask=facing>.918
            X,Y,Z=x[mask],y[mask],z[mask];D=facing[mask]
            U=(X*east[0]+Y*east[1]+Z*east[2])/D
            V=(X*north[0]+Y*north[1]+Z*north[2])/D
            scale=.265 if count==1 else .208
            ps=np.asarray(points)*[scale,scale*.79]
            line=np.zeros_like(U);dot=line.copy();flare=line.copy()
            for a,b in edges:
                ax,ay=ps[a];bx,by=ps[b]
                dx,dy=bx-ax,by-ay
                t=np.clip(((U-ax)*dx+(V-ay)*dy)/(dx*dx+dy*dy),0,1)
                distance=np.hypot(U-ax-dx*t,V-ay-dy*t)
                line=np.maximum(line,np.clip((.0041-distance)/.0025,0,1))
            for n,(px,py) in enumerate(ps):
                dx,dy=U-px,V-py
                dist=np.hypot(dx,dy)
                rad=.018 if n==bright else (.011 if n%2==0 else .009)
                dot=np.maximum(dot,np.clip((rad-dist)/(.0045),0,1))
                if n==bright:
                    rays=np.minimum(abs(dx)*1.25+abs(dy)*.14,abs(dy)*1.25+abs(dx)*.14)
                    flare=np.maximum(flare,np.maximum(np.clip((.010-rays)/.006,0,1),.42*np.exp(-dist*dist/.00072)))
            ink[mask]=np.maximum(ink[mask],np.stack([line,dot,flare],axis=-1))
            groups.append({'unit':level+1,'center':np.round(c,7).tolist()})
    atlas=source.bake_png(BUILD/'Constellation atlas.png',ink)
    atlas.colorspace_settings.name='Non-Color'
    (BUILD/'asterisms.json').write_text(json.dumps(groups,separators=(',',':')),encoding='utf-8')
    return atlas

def render(scene,name):
    scene.render.filepath=str(BUILD/name)
    bpy.ops.render.render(write_still=True)

def main():
    bpy.ops.wm.open_mainfile(filepath=str(OLD/'Cheongu-02-03.blend'))
    scene=bpy.context.scene
    for obj in list(bpy.data.objects):
        if obj.name.startswith(('02 ·','03 ·')):bpy.data.objects.remove(obj,do_unlink=True)
    rig=next(o for o in scene.objects if o.name.startswith('ROLL'))
    rig.animation_data_clear();rig.rotation_mode='QUATERNION';rig.rotation_quaternion=(1,0,0,0)
    rig.name='Free globe · quaternion rotation'
    for marker in list(scene.timeline_markers):scene.timeline_markers.remove(marker)
    surface=next(o for o in scene.objects if o.name.startswith('Celestial globe'))
    brass=next(o for o in scene.objects if o.name.startswith('Fixed brass'))
    studio=next(o for o in scene.objects if o.name.startswith('Fixed studio'))
    scene.render.image_settings.color_mode='RGB'
    render(scene,'Clean instrument.png')
    # Export the actual foreground geometry for correct occlusion at every angle.
    surface.hide_render=True;studio.hide_render=True;scene.render.film_transparent=True
    scene.render.image_settings.color_mode='RGBA';render(scene,'Foreground brass.png')
    surface.hide_render=False;studio.hide_render=False;scene.render.film_transparent=False
    atlas=build_atlas()
    tree=surface.active_material.node_tree
    shader=next(n for n in tree.nodes if n.type=='EMISSION')
    old=shader.inputs[0].links[0].from_socket
    tex=source.tex(tree,atlas);sep=tree.nodes.new('ShaderNodeSeparateColor')
    tree.links.new(tex.outputs['Color'],sep.inputs[0])
    maxstar=source.scalar(tree,"MAXIMUM",sep.outputs[1],sep.outputs[2])
    alpha=source.scalar(tree,"MAXIMUM",maxstar,source.scalar(tree,"MULTIPLY",sep.outputs[0],.65))
    gold=tree.nodes.new('ShaderNodeMixRGB')
    gold.inputs[1].default_value=(.85,.49,.15,1);gold.inputs[2].default_value=(1,.90,.65,1)
    tree.links.new(maxstar,gold.inputs[0])
    mix=tree.nodes.new('ShaderNodeMixRGB');tree.links.new(alpha,mix.inputs[0]);tree.links.new(old,mix.inputs[1])
    tree.links.new(gold.outputs[0],mix.inputs[2]);tree.links.new(mix.outputs[0],shader.inputs[0])
    scene.render.image_settings.color_mode='RGB';render(scene,'Constellations in Blender.png')
    notes=next(iter(bpy.data.texts),None)
    if notes:
        notes.clear();notes.write('A1.1 · Ten fictional learning constellations. Rotate the Free globe object about any axis. Camera and instrument stay fixed. The interactive edition uses the same baked spherical atlas, studio light, and foreground brass from this scene.')
    scene.frame_start=1;scene.frame_end=1;scene.frame_set(1)
    bpy.ops.object.select_all(action='DESELECT');rig.select_set(True);bpy.context.view_layer.objects.active=rig
    bpy.context.preferences.filepaths.save_version=0
    bpy.ops.file.pack_all()
    bpy.ops.wm.save_as_mainfile(filepath=str(ROOT/'Lernpfad-constellations.blend'),compress=True)

main()
