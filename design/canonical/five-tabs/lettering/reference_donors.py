"""Choose a licensed construction skeleton for forms absent from the source art."""
from collections import defaultdict
from functools import lru_cache
import io
from pathlib import Path
import cv2
import numpy as np
from PIL import Image, ImageDraw, ImageFont
from fontTools.ttLib import TTFont

HERE=Path(__file__).resolve().parent
PROJECT=Path(__file__).resolve().parents[4] / 'assets' / 'fonts'
REG=HERE/'reference-sources'

SOURCES={
    'Fraunces':(REG/'fraunces.ttf',REG/'fraunces-OFL.txt'),
    'Nunito':(REG/'nunito.ttf',REG/'nunito-OFL.txt'),
    'Noto Serif':(PROJECT/'NotoSerif/NotoSerif-Variable.ttf',PROJECT/'NotoSerif/OFL.txt'),
    'Lora':(PROJECT/'Lora/Lora-Variable.ttf',PROJECT/'Lora/OFL.txt'),
    'Paperlogy':(PROJECT/'Paperlogy/Paperlogy-Bold.ttf',PROJECT/'Paperlogy/OFL.txt'),
}
@lru_cache(maxsize=64)
def pen_font(name,weight,px):
    path=SOURCES[name][0]
    font=ImageFont.truetype(str(path),px)
    tt=TTFont(path,lazy=True)
    if 'fvar' in tt:
        desired={'wght':weight,'opsz':40,'SOFT':88,'WONK':1}
        font.set_variation_by_axes([max(a.minValue,min(a.maxValue,desired.get(a.axisTag,a.defaultValue))) for a in tt['fvar'].axes])
    tt.close()
    return font

@lru_cache(maxsize=4000)
def ink(name,weight,px,char):
    font=pen_font(name,weight,px)
    l,t,r,b=font.getbbox(char,anchor='ls')
    image=Image.new('L',(max(1,r-l+4),max(1,b-t+4)))
    ImageDraw.Draw(image).text((2-l,2-t),char,font=font,fill=255,anchor='ls')
    bounds=image.getbbox()
    if not bounds:return np.zeros((1,1),np.uint8),0
    return np.asarray(image.crop(bounds)),t-2+bounds[1]

def group(char):
    if char.isdigit():return 'digit'
    if char.isupper():return 'cap'
    if char.islower():return 'lower'
    return 'punct'

def choose(style,reference):
    serif=style in ('jade','ink','gold','atlas')
    faces=(['Fraunces','Noto Serif','Lora'] if serif else ['Nunito','Paperlogy'])
    picks=[s for ch,s in reference.items() if ch.isascii() and ch.isalnum()]
    scores=[]
    for family in faces:
        for weight in ([700] if family=='Paperlogy' else [650,760,860,940]):
            distances=[]
            for sample in picks:
                pattern,_=ink(family,weight,112,sample.char)
                if pattern.shape==(1,1):continue
                a=cv2.resize(sample.mask.astype('uint8'),(64,72),interpolation=cv2.INTER_NEAREST)>0
                b=cv2.resize(pattern,(64,72),interpolation=cv2.INTER_AREA)>120
                overlap=np.count_nonzero(a&b)/max(1,np.count_nonzero(a|b))
                aspect=abs(np.log((sample.mask.shape[1]/sample.mask.shape[0])/(pattern.shape[1]/pattern.shape[0])))
                distances.append(1-overlap+.065*min(aspect,1.2))
            scores.append((np.mean(distances),family,weight))
    error,name,weight=min(scores)
    scales=defaultdict(list)
    for s in picks:
        pattern,_=ink(name,weight,320,s.char)
        # One scale for caps/ascenders, a separate one for the lowercase body.
        scales[(group(s.char),'w')].append(s.scale*s.mask.shape[1]/pattern.shape[1])
        scales[(group(s.char),'h')].append(s.scale*s.mask.shape[0]/pattern.shape[0])
    default=720/ink(name,weight,320,'H')[0].shape[0]
    values={cat:tuple(float(np.median(scales[(cat,dim)])) if scales[(cat,dim)] else default for dim in ('w','h')) for cat in ['lower','cap','digit','punct']}
    return name,weight,values,float(error)
