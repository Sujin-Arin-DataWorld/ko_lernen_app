"""Measure lettering on the original transparent canvases. No image fragments are exported."""
from dataclasses import dataclass
import json
from pathlib import Path
import cv2
import numpy as np
from PIL import Image

KIT = Path(__file__).resolve().parent
RECORDS = json.loads((KIT/'masters.json').read_text(encoding='utf-8'))

@dataclass
class Letter:
    char: str
    x: int
    y: int
    w: int
    h: int
    mask: np.ndarray

def spans(values):
    edge = np.diff(np.r_[False,values,False].astype(np.int8))
    return list(zip(np.where(edge==1)[0],np.where(edge==-1)[0]))

def load_record(record):
    with Image.open(KIT/record['png']) as image:
        x,y,w,h=record['bounds']
        return np.asarray(image.convert('RGBA').crop((x,y,x+w,y+h)))

def primary_mask(im,style):
    r,g,b,a=np.moveaxis(im.astype(np.int16),-1,0)
    opaque=a>150
    if style=='paper': return opaque & (r>180) & (g>128) & (b>72) & (r-g<94)
    if style=='jade': return opaque & (g<122) & (r<120) & (b<110)
    if style=='ink': return opaque & (r<146) & (g<100) & (b<90)
    if style=='cream': return opaque & (r>160) & (g>110)
    if style=='round': return opaque & (g>r*1.04) & (r<110)
    if style=='gold': return opaque & (r>209) & (g>118)
    return opaque

def components(mask):
    _,ids,stats,_=cv2.connectedComponentsWithStats(mask.astype(np.uint8))
    return ids,[(i, tuple(map(int,s))) for i,s in enumerate(stats[1:],1) if s[4]>8]

def identify(line,text):
    ids,parts=components(line)
    count=len(text.replace(' ',''))
    if not parts:return [],'no ink'
    top=max(p[1][4] for p in parts)
    height=max(p[1][3] for p in parts if p[1][4]>.08*top)
    primary=[];other=[]
    for i,(x,y,w,h,area) in parts:
        if area>=top*.022 and h>=height*.32:
            primary.append([i,x,y,w,h])
        elif area>=top*.004:
            other.append([i,x,y,w,h])
    # Hyphens and short punctuation are independent glyphs, umlaut/tittle dots belong to a stem.
    extras=[];attached={}
    for i,x,y,w,h in other:
        center=x+w/2
        eligible=[p for p in primary if p[1]-.08*height<=center<=p[1]+p[3]+.08*height and
                  (y+h<=p[2]+height*.16 or y>=p[2]+p[4]-height*.12)]
        if eligible:
            p=min(eligible,key=lambda q: abs(center-(q[1]+q[3]/2)))
            attached.setdefault(p[0],[]).append(i)
        elif w>=height*.20 and h<=height*.38:
            extras.append([i,x,y,w,h])
    main=sorted(primary+extras, key=lambda p:p[1]+p[3]/2)
    if len(main)!=count:
        return [],f'{len(main)}/{count}'
    letters=[]
    for char,part in zip(text.replace(' ',''),main):
        labels=[part[0],*attached.get(part[0],[])]
        rects=[stats for i,stats in parts if i in labels]
        x=min(p[0] for p in rects);y=min(p[1] for p in rects)
        r=max(p[0]+p[2] for p in rects);b=max(p[1]+p[3] for p in rects)
        letter=np.isin(ids[y:b,x:r],labels)
        letters.append(Letter(char,x,y,r-x,b-y,letter))
    return letters,'ok'

def lines(record):
    im=load_record(record)
    text=record['label']
    if text=='Im Laden etwas finden':
        density=(im[:,:,3]>150).sum(axis=1)
        mid=int(np.argmin(density[int(len(im)*.39):int(len(im)*.61)])+int(len(im)*.39))
        return [(im[:mid],'Im Laden'),(im[mid:],'etwas finden')]
    return [(im,text)]

def profile_for(r):
    tab,role=r['tab'],r['kind']
    if r['label']=='Lernpfad':return 'cream'
    if role=='amount':return 'gold'
    if tab=='Hanok':return 'cream' if role=='title' else 'round'
    if r['label']=='03' or r['label']=='Tageschallenge':return 'cream'
    if role in ('level','title'):return 'paper'
    if tab in ('Spiele','Lernen'):return 'jade'
    return 'ink'

if __name__=='__main__':
    for r in RECORDS:
        for im,text in lines(r):
            style=profile_for(r)
            face,detail=identify(primary_mask(im,style),text)
            full,info=identify(primary_mask(im,''),text)
            print(r['tab'],text,style,detail,info)
