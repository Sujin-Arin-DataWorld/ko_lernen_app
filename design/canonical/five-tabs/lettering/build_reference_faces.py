"""Build editable per-role fonts from approved outline measurements and reference lighting."""
from collections import defaultdict
from functools import lru_cache
import argparse, string, textwrap, unicodedata
from pathlib import Path
from statistics import median
import cv2
import numpy as np
from fontTools.feaLib.builder import addOpenTypeFeaturesFromString
from fontTools.fontBuilder import FontBuilder
from fontTools.colorLib.builder import buildCOLR, buildCPAL
from fontTools.pens.ttGlyphPen import TTGlyphPen
from fontTools.ttLib import TTFont
from reference_measure import FACES, KIT, RECORDS, samples
from reference_donors import choose, group, ink, SOURCES
from reference_paint import Drawing, Material, drawing, outline, paint_regions, paper_initial, UNITS
import json, shutil

ALPHABET=''.join(dict.fromkeys(string.ascii_letters+string.digits+string.punctuation+' ÄÖÜäöüßẞÉéÀàÈèÁáÇçÑñÔôÊêÏïËëÜüïÅåøØ«»„“”‚‘’–—…·×€'))
OUT=KIT/'reference-fonts'
ROLES={
 'Heute':{'title':'HeuteTitel','content':'HeuteLektion','action':'HeuteLektion'},
 'Lernen':{'title':'LernenTitel','content':'LernenInhalt','action':'HeuteLektion'},
 'Spiele':{'title':'LernenTitel','content':'SpieleInhalt','action':'SpieleInhalt'},
 'Hanok':{'title':'HanokRegister','content':'HanokAktion','action':'HanokAktion'},
 'Belohnungen':{'title':'BelohnungenTitel','content':'BelohnungenAufgabe','action':'BelohnungenAufgabe'},
}
for roles in ROLES.values():roles.update(quest='BelohnungenAufgabe',level='Stufe',amount='Gold')
ROLES['Lernen']['path']='Lernpfad'
ROLES['Lernen']['lessonNumber']='Lektionszahl'
ROLES['Spiele']['daily']='Tageschallenge'
ROLES['Belohnungen']['section']='AufgabenKopf'
SPECIAL=[
    ('Lernen','title','Lernpfad','path'),
    ('Lernen','level','03','lessonNumber'),
    ('Spiele','content','Tageschallenge','daily'),
    ('Belohnungen','quest','Aufgaben','section'),
]

@lru_cache(maxsize=600)
def native(n,idx):
    return drawing(samples(n)[0][idx])

def select_samples(numbers):
    forms={};pairs=defaultdict(list);primary={};spaces=[]
    for number in numbers:
        ss,sp=samples(number)
        for idx,s in enumerate(ss):
            # Prefer the nearest word/source, and a normal body form over unusually tiny ink.
            if s.char not in forms and min(s.mask.shape)>5:forms[s.char]=(number,idx,s)
        for pair,values in sp.items():
            pairs[pair].extend(values)
            if number==numbers[0]:primary[pair]=values
        for a,b in zip(ss,ss[1:]):
            if b.position==a.position+2 and b.x>a.x and a.label==b.label:
                gap=(b.x-a.x-a.mask.shape[1])*a.scale
                if 65<gap<480:spaces.append(gap)
    pairs.update(primary)
    return forms,pairs,int(median(spaces)) if spaces else 230

def related(style):
    if style=='ink':return FACES['LernenInhalt'][1]
    if style=='jade':return FACES['BelohnungenAufgabe'][1]
    if style=='round':return FACES['HanokRegister'][1]
    if style=='cream':return FACES['HanokAktion'][1]
    return []

def form_from_sibling(sibling,fx,fy,stroke,paint):
    mask=cv2.resize(sibling.mask.astype('uint8'),None,fx=fx,fy=fy,interpolation=cv2.INTER_LINEAR)
    if abs(stroke)>=1:
        radius=max(1,round(abs(stroke)))
        kernel=cv2.getStructuringElement(cv2.MORPH_ELLIPSE,(2*radius+1,2*radius+1))
        mask=(cv2.dilate if stroke>0 else cv2.erode)(mask,kernel)
    return paint.paint(mask>0,sibling.baseline*fy,'related')

def transferred_dimensions(forms,siblings):
    shared=[ch for ch in forms.keys()&siblings.keys() if ch.isalnum()]
    if not shared:return 1.,1.,0
    ratios=[];weights=[]
    for ch in shared:
        a=native(*forms[ch][:2]);b=native(*siblings[ch][:2])
        ratios.append([a.mask.shape[1]/b.mask.shape[1],a.mask.shape[0]/b.mask.shape[0]])
        weights.append(a.mask.mean()-b.mask.mean())
    fx,fy=np.clip(np.median(ratios,axis=0),.78,1.22)
    return fx,fy,float(np.clip(np.median(weights)*12,-2,2))

def donor_drawing(family,weight,scales,char,material):
    src,t=ink(family,weight,320,char)
    sx,sy=scales[group(char)]
    mask=cv2.resize(src,None,fx=sx/UNITS,fy=sy/UNITS,interpolation=cv2.INTER_AREA)>110
    return material.paint(mask,-t*sy/UNITS,'constructed')

def accented(base,accent,paint):
    # The body is the fitted source letter, including its material. Space dots by
    # cap height so Ä and Ü keep the same weight as the observed lowercase umlauts.
    h,w=base.mask.shape
    dot_h=max(9,round(min(19,w*.17)));dot_w=dot_h+1
    gap=max(8,round(dot_h*.6));rise=dot_h+gap
    if accent!='\u0308':return None
    size=max(w,2*dot_w+gap+6)
    mask=np.zeros((h+rise,size),bool);offset=(size-w)//2
    mask[rise:,offset:offset+w]=base.mask
    rgb=np.zeros((*mask.shape,3),np.uint8);rgb[rise:,offset:offset+w]=base.rgb
    dot_image=np.zeros((dot_h+2,dot_w+2),np.uint8)
    cv2.ellipse(dot_image,(dot_w//2+1,dot_h//2+1),(dot_w//2,dot_h//2),0,0,360,1,-1)
    dot=paint.paint(dot_image>0,dot_h,'constructed')
    full_width=2*dot.mask.shape[1]+gap
    for x in [max(0,(size-full_width)//2),min(size-dot.mask.shape[1],(size+full_width)//2-dot.mask.shape[1])]:
        hh,ww=dot.mask.shape
        mask[:hh,x:x+ww]|=dot.mask
        rgb[:hh,x:x+ww][dot.mask]=dot.rgb[dot.mask]
    return Drawing(mask,rgb,base.baseline+rise,'accent')

@lru_cache(maxsize=700)
def native_paths(number,idx,style):
    d=native(number,idx)
    return vector_shapes(d,style)

def vector_shapes(d,style):
    return [(color,outline(region,d.baseline,16)) for color,region in paint_regions(d,style)]

def build_face(face):
    style,numbers=FACES[face]
    forms,pairs,space=select_samples(numbers)
    native_samples={k:v[2] for k,v in forms.items()}
    atlas=face in ('Lernpfad','Tageschallenge','Lektionszahl')
    skeleton,weight,scales,error=choose('atlas' if atlas else style,native_samples)
    mood=Material(style,[native(*v[:2]) for v in forms.values()])
    sibling_numbers={
        'Lernpfad':FACES['HeuteLektion'][1],
        'Tageschallenge':FACES['SpieleInhalt'][1],
        'Lektionszahl':[],
        'AufgabenKopf':FACES['BelohnungenAufgabe'][1],
    }.get(face,related(style))
    siblings,_,_=select_samples(sibling_numbers)
    fx,fy,stroke=transferred_dimensions(forms,siblings)
    all_forms={};sources={}
    for ch in ALPHABET:
        if ch==' ':continue
        if ch in forms:
            n,i,s=forms[ch];d=native(n,i)
            sources[ch]={'type':'measured','from':s.label,'tab':RECORDS[n-1]['tab'],'png':RECORDS[n-1]['png']}
        elif len(decomp:=unicodedata.normalize('NFD',ch))==2 and decomp[0] in all_forms and decomp[1]=='\u0308':
            d=accented(all_forms[decomp[0]],decomp[1],mood)
            sources[ch]={'type':'accent','from':decomp[0]}
        elif ch in siblings:
            n,i,s=siblings[ch];d=form_from_sibling(native(n,i),fx,fy,stroke,mood)
            sources[ch]={'type':'related','from':s.label,'tab':RECORDS[n-1]['tab']}
        else:
            d=donor_drawing(skeleton,weight,scales,ch,mood)
            sources[ch]={'type':'constructed'}
            if style=='paper' and ch in 'DEFIKMNPR' and 'H' in forms:
                d=paper_initial(d,native(*forms['H'][:2]))
        all_forms[ch]=d

    cmap={ord(ch):'uni%04X'%ord(ch) for ch in ALPHABET}
    cmap[160]=cmap[32]
    order=['.notdef',*dict.fromkeys(cmap.values())]
    metrics={'.notdef':(500,0),cmap[32]:(space,0)}
    glyphs={'.notdef':TTGlyphPen(None).glyph(),cmap[32]:TTGlyphPen(None).glyph()}
    colors={};layers={};adv={}
    gaps=[v for vals in pairs.values() for v in vals if -110<v<110]
    gap=max(5,min(38,float(np.median(gaps)) if gaps else 20))
    for ch,d in all_forms.items():
        name=cmap[ord(ch)]
        paths=native_paths(*forms[ch][:2],style) if ch in forms else vector_shapes(d,style)
        glyphs[name]=paths[0][1]
        width=round(d.mask.shape[1]*UNITS+gap)
        metrics[name]=(width,16);adv[ch]=width
        layers[name]=[]
        for j,(color,glyph) in enumerate(paths):
            if glyph.numberOfContours==0:continue
            layer=name+'.layer'+str(j);glyphs[layer]=glyph;order.append(layer)
            offset=glyph.xMin if hasattr(glyph,'xMin') else min(c[0] for c in glyph.coordinates)
            metrics[layer]=(width,int(offset))
            if color not in colors:colors[color]=len(colors)
            layers[name].append((layer,colors[color]))
    fb=FontBuilder(1000,isTTF=True);fb.setupGlyphOrder(order);fb.setupCharacterMap(cmap)
    fb.setupGlyf(glyphs);fb.setupHorizontalMetrics(metrics);fb.setupHorizontalHeader(ascent=1020,descent=-320)
    family='Hangul Sori '+face
    fb.setupNameTable(dict(familyName=family,styleName='Regular',fullName=family,psName='HangulSori-'+face,uniqueFontIdentifier=family+' 2.0',
        version='Version 2.000',description='Letterforms reconstructed from Hangul Sori reference lettering. Additional forms use '+skeleton+'.',
        copyright='Original artwork: Hangul Sori. Supplementary outlines derived from '+skeleton+'; see accompanying OFL.'))
    fb.setupOS2(sTypoAscender=1020,sTypoDescender=-320,sTypoLineGap=0,usWinAscent=1100,usWinDescent=350)
    fb.setupPost();fb.setupMaxp()
    fb.font['CPAL']=buildCPAL([[tuple(c/255 for c in rgb)+(1.,) for rgb in colors]])
    fb.font['COLR']=buildCOLR(layers,version=0,glyphMap=fb.font.getReverseGlyphMap())
    # Optical pair gaps measured on the original baseline. Keep deliberate overhangs.
    kern=[]
    for (a,b),vals in sorted(pairs.items()):
        if a not in adv or b not in adv:continue
        value=int(np.clip(np.median(vals)-gap,-95,75))
        if abs(value)>2:kern.append(f'pos {cmap[ord(a)]} {cmap[ord(b)]} {value};')
    if kern:addOpenTypeFeaturesFromString(fb.font,'languagesystem DFLT dflt; languagesystem latn dflt; feature kern {'+'\n'.join(kern)+'} kern;')
    font_path=OUT/(face+'.ttf');fb.save(font_path)
    assert set(map(ord,ALPHABET))<=TTFont(font_path).getBestCmap().keys()
    report={'family':family,'style':style,'skeleton':skeleton,'weight':weight,'glyphs':sources,'kerningPairs':len(kern),'references':numbers}
    (OUT/(face+'.json')).write_text(json.dumps(report,ensure_ascii=False,separators=(',',':')),encoding='utf-8')
    print(face, len(forms),'measured',skeleton,weight,font_path.stat().st_size,flush=True)

def write_index():
    reports={face:json.loads((OUT/(face+'.json')).read_text(encoding='utf-8')) for face in FACES}
    for name in sorted({p['skeleton'] for p in reports.values()}):
        shutil.copyfile(SOURCES[name][1],OUT/(name+'-OFL.txt'))
    index={'tabs':ROLES,'special':SPECIAL,'faces':reports}
    (OUT/'index.json').write_text(json.dumps(index,ensure_ascii=False,separators=(',',':')),encoding='utf-8')
    coverage={key:{ch:info['type'] for ch,info in report['glyphs'].items()} for key,report in reports.items()}
    optical={}
    for i,record in enumerate(RECORDS,1):
        readings=samples(i)[0]
        if readings:
            row=min(readings,key=lambda s:s.base)
            x,y,w,h=record['bounds']
            optical[record['png']]=[round(w*row.scale/1000,4),round(row.base*row.scale/1000,4)]
    (OUT/'faces.js').write_text('globalThis.SoriReferenceFaces='+json.dumps(
        {'tabs':ROLES,'special':SPECIAL,'coverage':coverage,'optical':optical},ensure_ascii=False,separators=(',',':'))+';',encoding='utf-8')

if __name__=='__main__':
    parser=argparse.ArgumentParser()
    parser.add_argument('faces',nargs='*')
    parser.add_argument('--index-only',action='store_true')
    args=parser.parse_args()
    cv2.setNumThreads(1)
    OUT.mkdir(exist_ok=True)
    if not args.index_only:
        for face in (args.faces or list(FACES)):build_face(face)
    if not args.faces:write_index()
