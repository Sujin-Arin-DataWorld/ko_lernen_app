"""Build the single-axis motion study inside Blender from the supplied image masters."""
from pathlib import Path
import hashlib
import json
import math
import struct
import sys
import zlib

import bpy
import numpy as np
from mathutils import Vector


ROOT = Path(__file__).resolve().parents[1]
BUILD = ROOT / "materials"
STUDY = ROOT / "source/instrument-study.png"
INDIGO = ROOT / "source/indigo.png"
CX, CY, RX, RZ = 453.4, 358.6, 275.0, 278.3
S = 276.0
WIDTH, HEIGHT = 1774, 887
LAST, ROLL, BRUSH_OFFSET = 81, 107, 92
FRAME_DIR = BUILD / "frames"


def image_data(path):
    image = bpy.data.images.load(str(path), check_existing=True)
    w, h = image.size
    data = np.empty(w*h*4, np.float32)
    image.pixels.foreach_get(data)
    return image, data.reshape(h,w,4)[::-1].copy()


def linear(rgb):
    rgb = np.maximum(0,rgb)
    return np.where(rgb <= .04045, rgb / 12.92, ((rgb+.055)/1.055)**2.4)


def srgb(rgb):
    rgb=np.maximum(0,rgb)
    return np.where(rgb<=.0031308,12.92*rgb,1.055*np.power(rgb,1/2.4)-.055)


def bake_png(path, rgb):
    """Write a full material bake made from Blender-loaded images, with no resampling by the OS."""
    data = np.ascontiguousarray(np.rint(np.clip(rgb,0,1)*255).astype(np.uint8))
    h,w,_=data.shape
    def chunk(tag, value):
        return struct.pack(">I",len(value))+tag+value+struct.pack(">I",zlib.crc32(tag+value)&0xffffffff)
    raw=b"".join(b"\0"+row.tobytes() for row in data)
    path.write_bytes(b"\x89PNG\r\n\x1a\n"+chunk(b"IHDR",struct.pack(">IIBBBBB",w,h,8,2,0,0,0))+
                     chunk(b"IDAT",zlib.compress(raw,6))+chunk(b"IEND",b""))
    return bpy.data.images.load(str(path))


def sample(rgb, x, y):
    h,w=rgb.shape[:2]
    x=np.clip(x,0,w-1.001);y=np.clip(y,0,h-1.001)
    ix=x.astype(np.int32);iy=y.astype(np.int32)
    fx=(x-ix)[...,None];fy=(y-iy)[...,None]
    return ((1-fy)*((1-fx)*rgb[iy,ix]+fx*rgb[iy,ix+1])+
            fy*((1-fx)*rgb[iy+1,ix]+fx*rgb[iy+1,ix+1]))


def smooth_valid(rgb, valid, sigma):
    h,w=valid.shape
    fy=np.fft.fftfreq(h)[:,None];fx=np.fft.rfftfreq(w)[None,:]
    kernel=np.exp(-2*math.pi**2*sigma**2*(fx**2+fy**2))
    def blurred(a):
        return np.fft.irfft2(np.fft.rfft2(a)*kernel,s=(h,w),axes=(0,1))
    weights=blurred(valid.astype(np.float32))
    return np.stack([blurred(rgb[:,:,i]*valid)/np.maximum(weights,.00001) for i in range(3)],axis=2).astype(np.float32)


def material_bakes(study, original_globe):
    # Keep lighting in camera coordinates. Grain and inlaid star lines rotate with
    # their surface. Marked and occluded areas use the existing unmarked master.
    rgb=study[:,:HEIGHT,:3]
    lin=linear(rgb)
    py,px=np.mgrid[:HEIGHT,:HEIGHT]
    nx=(px-CX)/RX;nz=(CY-py)/RZ
    disk=nx*nx+nz*nz
    cup=(px>336)&(px<573)&(py>238)&(py<422)
    brush=(px>502)&(px<596)&(py>506)&(py<618)
    # Entire symbol footprint is excluded from illumination estimation.
    band_y=390+136*np.sqrt(np.maximum(0,1-((px-451)/276)**2))
    band=(np.abs(py-band_y)<18)&(py>390)
    silver=(rgb[:,:,0]>.56*rgb[:,:,2]) & (rgb[:,:,0]>.14)
    fix=(cup|brush)&silver | band
    valid=(disk<.983)&(~fix)
    lighting=smooth_valid(lin,valid,12)
    lighting=np.clip(lighting,.001,1)
    camlight=bake_png(BUILD/"Fixed studio light.png",srgb(lighting))

    globe_lin=linear(original_globe[:,:,:3])
    standalone_ok=original_globe[:,:,3]>.85
    standalone_light=smooth_valid(globe_lin,standalone_ok,20)
    detail=globe_lin/np.maximum(standalone_light,.001)
    # Recover the unlit detail of the approved front and synthesize the unseen
    # hemisphere only by reprojecting the supplied blank indigo material.
    ref_detail=lin/np.maximum(lighting,.001)
    fallback=sample(detail,624+nx*571,635-nz*576)
    front=np.where((valid&(disk<.954))[:,:,None],ref_detail,fallback)
    h,w=1024,2048
    v,u=np.mgrid[:h,:w]
    lon=(u+.5)/w*2*math.pi-math.pi
    lat=math.pi/2-(v+.5)/h*math.pi
    x=np.cos(lat)*np.sin(lon);y=-np.cos(lat)*np.cos(lon);z=np.sin(lat)
    total=np.zeros((h,w,3),np.float32);weights=np.zeros((h,w),np.float32)
    # Cube directions ensure even the two poles have a well-conditioned source.
    projections=[(x,z,-y,True),(-x,z,y,False),(y,z,x,False),(-y,z,-x,False),
                 (x,y,z,False),(x,-y,-z,False)]
    for dx,dz,facing,approved in projections:
        wt=np.maximum(facing,0)**5
        if approved:
            piece=sample(front,CX+dx*RX,CY-dz*RZ)
            wt=wt*2.5
        else:
            piece=sample(detail,624+dx*571,635-dz*576)
        total+=piece*wt[:,:,None];weights+=wt
    reflectance=total/np.maximum(weights[:,:,None],.001)
    # Encode ratios logarithmically so the 8-bit texture retains both indigo
    # grain and the gold highlights. Shader decoding happens in linear light.
    logratio=(np.log2(np.clip(reflectance,1/8,32))+3)/8
    atlas=bake_png(BUILD/"Indigo star atlas.png",logratio)
    atlas.colorspace_settings.name="Non-Color"
    return camlight,atlas


def mesh(name,verts,faces,uvs):
    data=bpy.data.meshes.new(name)
    data.from_pydata(verts,[],faces);data.update()
    obj=bpy.data.objects.new(name,data);bpy.context.collection.objects.link(obj)
    if uvs:
        layer=data.uv_layers.new(name="Image coordinates")
        for loop in data.loops:
            layer.uv[loop.index].vector=uvs[loop.vertex_index]
    return obj


def lattice(name,cols,rows,point):
    verts=[];uvs=[];faces=[]
    for j in range(rows+1):
        for i in range(cols+1):
            position,uv=point(i/cols,j/rows)
            verts.append(position);uvs.append(uv)
            if i and j:
                n=j*(cols+1)+i
                faces.append((n-cols-2,n-cols-1,n,n-1))
    return mesh(name,verts,faces,uvs)


def material(name):
    mat=bpy.data.materials.new(name);mat.use_nodes=True
    tree=mat.node_tree;tree.nodes.clear()
    output=tree.nodes.new("ShaderNodeOutputMaterial");output.location=(850,0)
    return mat,tree,output


def tex(tree,img,uv=None,label=None):
    n=tree.nodes.new("ShaderNodeTexImage");n.image=img;n.label=label or img.name
    n.interpolation="Linear";n.extension="EXTEND"
    if uv:tree.links.new(uv,n.inputs["Vector"])
    return n


def scalar(tree,op,a,b=0):
    node=tree.nodes.new("ShaderNodeMath");node.operation=op
    for idx,val in enumerate((a,b)):
        if isinstance(val,(float,int)):node.inputs[idx].default_value=val
        else:tree.links.new(val,node.inputs[idx])
    return node.outputs[0]


def emission(tree,output,color):
    shader=tree.nodes.new("ShaderNodeEmission")
    tree.links.new(color,shader.inputs["Color"]);tree.links.new(shader.outputs[0],output.inputs["Surface"])
    return shader


def use(obj,mat):
    obj.data.materials.append(mat)
    return obj


def image_plane_material(image):
    mat,tree,out=material("Approved painted source · camera projection")
    emission(tree,out,tex(tree,image).outputs["Color"])
    return mat


def world(px,py,y):
    return ((px-CX)/S,y,(CY-py)/S)


def original_uv(px,py):
    return (px/WIDTH,1-py/HEIGHT)


def brass_band(source,mat):
    # Follow the existing photographed front rim. The actual texture continues
    # in registration with the original background down to its brass grain.
    rgb=source[:HEIGHT,:HEIGHT,:3]
    rows=[];yx=np.arange(HEIGHT)
    for x in range(178,730):
        pred=390+136*math.sqrt(max(0,1-((x-451)/276)**2))
        c=rgb[:,x]
        gold=(c[:,0]>c[:,2]*1.47)&(c[:,1]>c[:,2]*1.21)&(c[:,0]>.40)
        chosen=np.flatnonzero(gold&(np.abs(yx-pred)<22))
        runs=[run for run in np.split(chosen,np.where(np.diff(chosen)>1)[0]+1) if len(run)>2]
        if not runs:continue
        run=min(runs,key=lambda rr:abs((rr[0]+rr[-1])/2-pred))
        if (x<193 or x>711) and abs((run[0]+run[-1])/2-pred)>12:continue
        rows.append((x,run[0]-1.4,run[-1]+1.5))
    arr=np.array(rows)
    def point(u,v):
        x=arr[0,0]+u*(arr[-1,0]-arr[0,0])
        a,b=[np.interp(x,arr[:,0],arr[:,i]) for i in [1,2]]
        py=a+(b-a)*v
        nx=(x-CX)/RX;nz=(CY-py)/RZ
        depth=-math.sqrt(max(0,1-nx*nx-nz*nz))-.026
        return world(x,py,depth),original_uv(x,py)
    return use(lattice("Fixed brass · original foreground band",len(rows)-1,3,point),mat)


def globe_material(light,atlas):
    mat,tree,out=material("Indigo lacquer · rotating source grain, fixed window light")
    coord=tree.nodes.new("ShaderNodeTexCoord")
    shade=tex(tree,light,coord.outputs["Window"]).outputs["Color"]
    ratio=tex(tree,atlas).outputs["Color"]
    sep=tree.nodes.new("ShaderNodeSeparateColor")
    tree.links.new(ratio,sep.inputs["Color"])
    combine=tree.nodes.new("ShaderNodeCombineColor")
    for i in range(3):
        value=scalar(tree,"SUBTRACT",scalar(tree,"MULTIPLY",sep.outputs[i],8),3)
        tree.links.new(scalar(tree,"POWER",2,value),combine.inputs[i])
    product=tree.nodes.new("ShaderNodeVectorMath");product.operation="MULTIPLY"
    tree.links.new(combine.outputs[0],product.inputs[0]);tree.links.new(shade,product.inputs[1])
    emission(tree,out,product.outputs[0])
    return mat


def sphere_point(u,v):
    lon=2*math.pi*u-math.pi;lat=math.pi*v-math.pi/2
    return (math.cos(lat)*math.sin(lon),-math.cos(lat)*math.cos(lon), math.sin(lat)),(u,v)


def silver_material(photo):
    # Both curved inlays project the same untouched full-resolution source image.
    # Silver is keyed from the dark-indigo paper in linear light; empty areas
    # of each decal mesh transmit the globe texture and the real near-side ring.
    mat,tree,out=material("Silver inlay · full approved diptych, optically keyed")
    image=tex(tree,photo);color=image.outputs["Color"]
    sep=tree.nodes.new("ShaderNodeSeparateColor");tree.links.new(color,sep.inputs[0])
    contrast=scalar(tree,"SUBTRACT",sep.outputs[0],scalar(tree,"MULTIPLY",sep.outputs[2],.42))
    alpha=tree.nodes.new("ShaderNodeMapRange");alpha.clamp=True
    alpha.interpolation_type="SMOOTHERSTEP"
    tree.links.new(contrast,alpha.inputs["Value"])
    alpha.inputs["From Min"].default_value=.007
    alpha.inputs["From Max"].default_value=.08
    glow=tree.nodes.new("ShaderNodeEmission");tree.links.new(color,glow.inputs[0])
    trans=tree.nodes.new("ShaderNodeBsdfTransparent");mix=tree.nodes.new("ShaderNodeMixShader")
    tree.links.new(alpha.outputs[0],mix.inputs[0])
    tree.links.new(trans.outputs[0],mix.inputs[1]);tree.links.new(glow.outputs[0],mix.inputs[2])
    tree.links.new(mix.outputs[0],out.inputs["Surface"])
    return mat


def inlay(name,bounds,center,forward_offset,mat,rig):
    x0,y0,x1,y1=bounds;cx,cy=center
    off=math.radians(forward_offset)
    def point(u,v):
        px=x0+u*(x1-x0);py=y1-v*(y1-y0)
        x=(px-cx)/RX;z=(cy-py)/RZ;y=-math.sqrt(max(0,1-x*x-z*z))
        new_y=y*math.cos(off)-z*math.sin(off)
        new_z=y*math.sin(off)+z*math.cos(off)
        return (x*1.0013,new_y*1.0013,new_z*1.0013),original_uv(px,py)
    obj=use(lattice(name,90,64,point),mat);obj.parent=rig
    return obj


def arrangement(scene):
    for screen in bpy.data.screens:
        for area in screen.areas:
            if area.type=="VIEW_3D":
                space=area.spaces.active;space.region_3d.view_perspective="CAMERA"
                space.region_3d.view_camera_zoom=6;space.overlay.show_overlays=False
                space.shading.type="MATERIAL";space.shading.use_scene_world=True
    scene.timeline_markers.new("02 · Was ist das?",frame=1)
    scene.timeline_markers.new("Drag hold · foreshortening",frame=49)
    scene.timeline_markers.new("03 · Was machst du?",frame=LAST)


def main():
    FRAME_DIR.mkdir(parents=True, exist_ok=True)
    bpy.ops.wm.read_factory_settings(use_empty=True)
    scene=bpy.context.scene
    photo,raw=image_data(STUDY);photo.name="APPROVED · complete two-view painting"
    original,globe=image_data(INDIGO);original.name="ORIGINAL · blank indigo sphere";original.use_fake_user=True
    lighting,atlas=material_bakes(raw,globe)
    mat=image_plane_material(photo)
    # A full, unsliced reference plane; the orthographic camera frames one piece.
    def plate(u,v):
        x,y=-5+u*(WIDTH+10),-5+(1-v)*(HEIGHT+10)
        return world(x,y,1.9),original_uv(x,y)
    use(lattice("Fixed studio · hanji, pivots, foot and contact shadows",1,1,plate),mat)
    brass_band(raw,mat)
    camera_data=bpy.data.cameras.new("Study · orthographic")
    camera=bpy.data.objects.new("Fixed camera · one globe",camera_data);scene.collection.objects.link(camera)
    camera.location=world(HEIGHT/2,HEIGHT/2,-7)
    camera.rotation_euler=(math.radians(90),0,0);camera_data.type="ORTHO";camera_data.ortho_scale=HEIGHT/S
    scene.camera=camera
    # Fixed silhouette is mildly elliptical in the approved camera projection.
    mount=bpy.data.objects.new("Projection calibration · fixed",None);scene.collection.objects.link(mount)
    mount.scale=(RX/S,1,RZ/S)
    rig=bpy.data.objects.new("ROLL · scrub timeline 1—81",None);scene.collection.objects.link(rig);rig.parent=mount
    surface=use(lattice("Celestial globe · curved rotating surface",240,144,sphere_point),globe_material(lighting,atlas));surface.parent=rig
    for face in surface.data.polygons:face.use_smooth=True
    silver=silver_material(photo)
    cup=inlay("02 · teacup constellation", (338,243,575,421),(CX,CY),0,silver,rig)
    brush=inlay("03 · brush constellation",(1298,275,1407,398),(1327.5,359.4),BRUSH_OFFSET,silver,rig)
    # Explicit linear samples make the Blender playhead an exact drag angle.
    for frame in range(1,LAST+1):
        rig.rotation_euler.x=-math.radians(ROLL*(frame-1)/(LAST-1))
        rig.keyframe_insert(data_path="rotation_euler",index=0,frame=frame,group="Finger position")
    scene.frame_start=1;scene.frame_end=LAST;scene.render.fps=30
    scene.render.engine="CYCLES";scene.cycles.samples=12;scene.cycles.use_denoising=False
    scene.cycles.max_bounces=4;scene.cycles.transparent_max_bounces=8
    scene.render.threads_mode="FIXED";scene.render.threads=12
    scene.render.resolution_x=720;scene.render.resolution_y=720;scene.render.resolution_percentage=100
    scene.render.image_settings.file_format="PNG";scene.render.image_settings.color_mode="RGB"
    scene.render.image_settings.compression=18
    scene.render.dither_intensity=0
    scene.view_settings.view_transform="Standard";scene.view_settings.look="None";scene.view_settings.gamma=1
    scene.render.film_transparent=False;scene.render.use_persistent_data=True
    scene.render.filepath="//build/frames/angle-"
    scene.world=bpy.data.worlds.new("Baked, fixed studio illumination")
    arrangement(scene)
    notes=bpy.data.texts.new("Review — origin and controls")
    notes.write("02 to 03. Scrub frames 1–81 to hold any position. Only the globe and its two surface inlays turn.\n"
                "The full approved ImageGen two-view plate provides the exact pedestal, background, brass band and silver designs. The concealed hemisphere uses the original blank indigo material. "
                "This study has a fixed camera. UVs, the rear material and the motion envelope infer depth from the two-dimensional artwork. All image dependencies are packed.\n")
    evidence={}
    for frame in [1,25,49,65,75,81]:
        scene.frame_set(frame)
        state={}
        for obj in [cup,brush]:
            camera_depths=[-(obj.matrix_world@v.co).y for v in obj.data.vertices]
            state[obj.name]={"frontVertexFraction":round(sum(d>0 for d in camera_depths)/len(camera_depths),4),
                             "frontSignedDepthRange":[round(min(camera_depths),5),round(max(camera_depths),5)]}
        evidence[frame]=state
    scene.frame_set(1)
    bpy.ops.file.pack_all()
    bpy.context.preferences.filepaths.save_version=0
    bpy.ops.wm.save_as_mainfile(filepath=str(ROOT/"source/Cheongu-02-03.blend"),compress=True)
    (BUILD/"geometry-check.json").write_text(json.dumps({"blender":bpy.app.version_string,
        "angleRangeDegrees":[0,ROLL],"frames":evidence,"inputs":{p.name:hashlib.sha256(p.read_bytes()).hexdigest() for p in (STUDY,INDIGO)}},indent=2),encoding="utf-8")
    for f in [1,49,LAST]:
        scene.frame_set(f);scene.render.filepath=str(FRAME_DIR/f"angle-{f:04}.png")
        bpy.ops.render.render(write_still=True)


if __name__=="__main__":
    main()
