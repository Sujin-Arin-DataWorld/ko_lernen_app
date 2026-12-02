"""Vectorize ink boundaries and fit a directional material field to the real lettering."""
from dataclasses import dataclass
import cv2
import numpy as np
from contourpy import contour_generator
from scipy import ndimage
from fontTools.pens.ttGlyphPen import TTGlyphPen

CAP=224
UNITS=720/CAP

@dataclass
class Drawing:
    mask: np.ndarray
    rgb: np.ndarray
    baseline: float
    origin: str

def drawing(sample):
    k=sample.scale/UNITS
    width=max(2,round(sample.mask.shape[1]*k));height=max(2,round(sample.mask.shape[0]*k))
    # Premultiplied measurement avoids pulling color from fully transparent pixels.
    alpha=sample.mask.astype(np.float32)
    a=cv2.resize(alpha,(width,height),interpolation=cv2.INTER_AREA)
    colors=cv2.resize(sample.rgb.astype(np.float32)*alpha[:,:,None],(width,height),interpolation=cv2.INTER_AREA)
    colors=np.divide(colors,np.maximum(a[:,:,None],.001)).clip(0,255).astype('uint8')
    return Drawing(a>.47,colors,(sample.base-sample.y)*sample.scale/UNITS,'source')

def field_coordinates(mask):
    padded=np.pad(mask,2)
    d=cv2.distanceTransform(padded.astype('uint8'),cv2.DIST_L2,5)[2:-2,2:-2]
    smooth=cv2.GaussianBlur(d,(0,0),1.25)
    gy,gx=np.gradient(smooth)
    direction=(gx*.70+gy*.70)/np.maximum(.3,np.hypot(gx,gy))
    height,width=mask.shape
    y=np.broadcast_to(np.linspace(0,1,height)[:,None],(height,width))
    bins=(np.clip(y*9,0,8).astype(int),
          np.digitize(d,[1.5,3.2,5.5,9.,15.,25.]),
          np.clip((direction+1)*3.5,0,6).astype(int))
    return np.ravel_multi_index(bins,(9,7,7))

class Material:
    def __init__(self,style,samples):
        self.style=style
        sums=np.zeros((441,3));counts=np.zeros(441)
        for d in samples:
            mask=d.mask.copy()
            if style=='paper':
                r,g,b=np.moveaxis(d.rgb.astype(int),-1,0)
                mask&=(r>180)&(g>128)&(b>72)&(r-g<92)
            indices=field_coordinates(d.mask)[mask]
            counts+=np.bincount(indices,minlength=441)
            for i in range(3):sums[:,i]+=np.bincount(indices,weights=d.rgb[:,:,i][mask],minlength=441)
        colors=sums/np.maximum(counts[:,None],1)
        shape=(9,7,7);missing=(counts<4).reshape(shape)
        nearest=ndimage.distance_transform_edt(missing,return_distances=False,return_indices=True)
        self.colors=colors.reshape(*shape,3)[tuple(nearest)].reshape(-1,3).clip(0,255).astype('uint8')

    def paint(self,mask,baseline,origin):
        if self.style=='paper':
            dx,dy=8,12
        elif self.style=='gold':
            dx,dy=4,8
        else:
            dx,dy=1,2
        h,w=mask.shape
        mask=np.pad(mask,((2,dy+2),(2,dx+2)))
        sides=mask.copy()
        for step in range(1,dy+1):
            sides|=np.roll(mask,(step,round(step*dx/dy)),axis=(0,1))
        rgb=self.colors[field_coordinates(mask)].copy()
        if self.style=='paper':
            # Umber at the foot of the vermilion cut-paper sidewall.
            y=np.broadcast_to(np.linspace(0,1,rgb.shape[0])[:,None],mask.shape)
            tone=np.stack((178-53*y,64-30*y,32-17*y),axis=-1).astype('uint8')
            rgb[~mask]=tone[~mask]
        else:
            side=self.colors[field_coordinates(sides)].copy()
            rgb[~mask]=(side[~mask]*.74).astype('uint8')
        return Drawing(sides,rgb,baseline+2,origin)

def paper_initial(body, reference):
    """Fit the photographed left-stem fold and cloud to a compatible new capital."""
    def stem(d):
        y=min(d.mask.shape[0]-1,max(0,round(d.baseline*.76)))
        edges=np.diff(np.r_[False,d.mask[y],False].astype('int8'))
        intervals=list(zip(np.flatnonzero(edges==1),np.flatnonzero(edges==-1)))
        return next(((l,r) for l,r in intervals if r-l>13 and l<d.mask.shape[1]*.27),None)
    target=stem(body);source=stem(reference)
    if not target or not source:return body
    l,r=target;sl,sr=source
    sx=(r-l)/(sr-sl)
    if sx<.42 or sx>2.3:return body
    sy=body.baseline/reference.baseline
    # Follow the same stem down to its foot. The exposed fold is allowed to
    # extend above the cap, while the cloud pigment stays inside the letter.
    top=round(13*sy)
    mask=np.pad(body.mask,((top,0),(0,0)));rgb=np.pad(body.rgb,((top,0),(0,0),(0,0)))
    h,w=mask.shape
    transform=np.float32([[sx,0,l-sl*sx],[0,sy,top-5*sy]])
    sample=cv2.warpAffine(reference.rgb,transform,(w,h),flags=cv2.INTER_LINEAR)
    alpha=cv2.warpAffine(reference.mask.astype('float32'),transform,(w,h),flags=cv2.INTER_LINEAR)
    yy,xx=np.ogrid[:h,:w]
    crop=np.clip((r+3-xx)/max(3,(r-l)*.16),0,1)
    upper=np.clip((body.baseline*.29+top-yy)/(body.baseline*.1),0,1)
    lower=np.clip((yy-top-body.baseline*.47)/(body.baseline*.12),0,1)
    blend=np.clip(alpha*crop*(upper+lower),0,1)
    blend*=mask | (upper>.55)
    rgb=(rgb*(1-blend[:,:,None])+sample*blend[:,:,None]).astype('uint8')
    return Drawing(mask | ((blend>.5)&(upper>.55)),rgb,body.baseline+top,body.origin)

def outline(mask,baseline,left):
    pen=TTGlyphPen(None)
    if not mask.any():return pen.glyph()
    # Subpixel isocontours, preserving counters and isolated umlaut dots.
    pad=2
    coverage=cv2.GaussianBlur(np.pad(mask.astype('float32'),pad),(0,0),.62)
    for points in contour_generator(z=coverage).lines(.5):
        points=cv2.approxPolyDP(points.astype('float32')[:,None,:],.36,True)[:,0,:]
        if len(points)<3 or abs(cv2.contourArea(points))<.8:continue
        def coord(p):return (round(left+(p[0]-pad)*UNITS),round((baseline-p[1]+pad)*UNITS))
        after=np.roll(points,-1,axis=0)
        va=points-np.roll(points,1,axis=0);vb=after-points
        na=np.linalg.norm(va,axis=1);nb=np.linalg.norm(vb,axis=1)
        corners=((va*vb).sum(axis=1)<.68*na*nb)&(np.minimum(na,nb)>2.7)
        def coords(curve):
            curve=(curve-[pad,pad])*[UNITS,-UNITS]+[left,baseline*UNITS]
            return list(map(tuple,np.rint(curve).astype(int).tolist()))
        controls=coords(points);mids=coords((points+after)*.5)
        pen.moveTo(mids[-1])
        for control,end,corner in zip(controls,mids,corners):
            if corner:pen.lineTo(control);pen.lineTo(end)
            else:pen.qCurveTo(control,end)
        pen.closePath()
    return pen.glyph()

def paint_regions(drawing,style):
    mask=drawing.mask
    rgb=drawing.rgb
    # Vector regions in measured colors, never embedded raster snippets.
    colors=rgb[mask]
    k=min(len(colors),14 if style in ('paper','gold') else 8)
    if not k:return []
    probe=colors[::max(1,len(colors)//6500)].astype('float32')
    k=min(k,len(probe))
    cv2.setRNGSeed(327)
    _,_,palette=cv2.kmeans(probe,k,None,(cv2.TERM_CRITERIA_EPS|cv2.TERM_CRITERIA_MAX_ITER,22,.5),1,cv2.KMEANS_PP_CENTERS)
    palette=np.unique(np.clip(np.round(palette),0,255).astype('uint8'),axis=0)
    # Nearest measured color, with no dependency on machine/system fonts at draw time.
    labels=np.zeros(len(colors),np.uint8);best=np.full(len(colors),np.inf,np.float32)
    floats=colors.astype('float32')
    for i,c in enumerate(palette):
        distance=np.sum((floats-c)**2,axis=1)
        take=distance<best;labels[take]=i;best[take]=distance[take]
    order=np.argsort(np.bincount(labels,minlength=len(palette)))[::-1]
    result=[(tuple(map(int,palette[order[0]])),mask)]
    layer=np.zeros(mask.shape,'uint8');layer[mask]=labels+1
    layer=cv2.medianBlur(layer,3)
    for i in order[1:]:
        region=(layer==i+1)&mask
        if region.sum()>=5:result.append((tuple(map(int,palette[i])),region))
    return result
