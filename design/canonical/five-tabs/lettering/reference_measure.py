"""Calibrate letter outlines, baselines, spacing and color against approved individual art."""
from collections import defaultdict
from functools import lru_cache
import hashlib
from scipy import ndimage
from reference_geometry import *

# Connected paint regions, ordered from the left. A group can be a paper fold,
# separate umlaut or tittle. Fused, ambiguous outlines are never used as one letter.
REGIONS = {
    'Heute': [('H',[0,1,2,3]),('e',[4]),('u',[5]),('t',[6]),('e',[7])],
    'Lernen': [('L',[0,1,2]),('e',[3]),('r',[4]),('n',[5]),('e',[6]),('n',[7])],
    'Belohnungen': [('B',[0,1]),*zip('elohnungen',[[i] for i in range(2,12)])],
    'etwas finden': [('e',[0]),('tw',[1]),('as',[2]),('f',[3]),('i',[4,5]),('n',[6]),('d',[7]),('e',[8]),('n',[9])],
    'Erste neue Einheit': [*zip('ErsteneueE',[[i] for i in range(10)]),('i',[10,11]),('nh',[12]),('e',[13]),('i',[14,15]),('t',[16])],
    'Zweite neue Einheit': [('Z',[0]),('w',[1]),('e',[2]),('i',[3,4]),*zip('teneueE',[[i] for i in range(5,12)]),('inh',[12,13]),('e',[14]),('i',[15,16]),('t',[17])],
    'Aufgaben': [('A',[0]),('u',[1]),('f',[2]),('g',[3]),('ab',[4]),('e',[5]),('n',[6])],
    'Tageschallenge': [*zip('Tagesch',[[i] for i in range(7)]),('al',[7]),*zip('lenge',[[i] for i in range(8,13)])],
    'Karten lernen': [('Kart',[0]),('e',[1]),('n',[2]),('l',[3]),('e',[4]),('rn',[5]),('e',[6]),('n',[7])],
}
def split_measured_join(letter, centers):
    """Follow a narrow ink contact vertically so swashes keep their own overhangs."""
    m=letter.mask;h,w=m.shape
    depth=cv2.distanceTransform(m.astype('uint8'),cv2.DIST_L2,5)
    edges=[np.full(h,-1)]
    for center,radius in centers:
        lo=max(0,center-radius);hi=min(w,center+radius+1);xx=np.arange(lo,hi)
        cost=depth[:,lo:hi]*3 + m[:,lo:hi]*2 + ((xx-center)/radius)**2*.52
        cumulative=cost[0];parents=np.zeros((h,len(xx)),np.uint8)
        for y in range(1,h):
            pad=np.pad(cumulative,2,constant_values=np.inf)
            candidates=np.array([pad[k:k+len(xx)]+abs(2-k)*.15 for k in range(5)])
            choice=np.argmin(candidates,axis=0)
            parents[y]=choice;cumulative=cost[y]+candidates[choice,np.arange(len(xx))]
        col=int(cumulative.argmin());edge=np.zeros(h,int)
        for y in range(h-1,-1,-1):
            edge[y]=xx[col]
            if y:col+=int(parents[y,col])-2
        edges.append(edge)
    edges.append(np.full(h,w))
    out=[]
    for char,left,right in zip(letter.char,edges,edges[1:]):
        mask=m & (np.arange(w)[None,:]>left[:,None]) & (np.arange(w)[None,:]<=right[:,None])
        ys,xs=np.where(mask);x,y=xs.min(),ys.min();rr,bb=xs.max()+1,ys.max()+1
        out.append(Letter(char,letter.x+x,letter.y+y,rr-x,bb-y,mask[y:bb,x:rr]))
    return out

def isolated(im, text, style):
    mask=primary_mask(im,style)
    if text in REGIONS:
        ids,parts=components(mask);largest=max(p[4] for _,p in parts)
        parts=sorted([(i,p) for i,p in parts if p[4]>=largest*.021],key=lambda t:t[1][0])
        groups=REGIONS[text]
        assert ''.join(ch for ch,_ in groups)==text.replace(' ',''),text
        letters=[]
        for ch,indices in groups:
            chosen=[parts[i] for i in indices]
            x=min(p[0] for _,p in chosen);y=min(p[1] for _,p in chosen)
            r=max(p[0]+p[2] for _,p in chosen);b=max(p[1]+p[3] for _,p in chosen)
            glyph=Letter(ch,x,y,r-x,b-y,np.isin(ids[y:b,x:r],[i for i,_ in chosen]))
            joins={('Karten lernen','Kart'):[(242,48),(409,40),(555,40)],
                   ('Karten lernen','rn'):[(147,42)]}.get((text,ch))
            letters.extend(split_measured_join(glyph,joins) if joins else [glyph])
        return letters
    for candidate in (mask,primary_mask(im,'')):
        letters,_=identify(candidate,text)
        if letters:return letters
    return []

@dataclass
class Sample:
    char: str
    label: str
    record: int
    position: int
    x: int
    y: int
    base: float
    scale: float
    advance: float
    mask: np.ndarray
    rgb: np.ndarray

def median(values, fallback):
    return float(np.median(values)) if values else fallback

@lru_cache(maxsize=64)
def samples(number):
    r=RECORDS[number-1];label=r['label'];style=profile_for(r)
    assert hashlib.sha256((KIT/r['png']).read_bytes()).hexdigest()==r['originalSha256']
    result=[];pairs=defaultdict(list)
    for im,text in lines(r):
        letters=isolated(im,text,style)
        if not letters:continue
        caps=[g.h for g in letters if len(g.char)==1 and (g.char.isupper() or g.char.isdigit())]
        lows=[g.h for g in letters if g.char in list('acemnorsuvwxz')]
        non_desc=[g.y+g.h for g in letters if len(g.char)==1 and g.char.isalnum() and g.char not in 'gjpqyQG']
        # A common x-height within a face, including measurements from short, lowercase-only lines.
        ratio={'paper':.735,'jade':.705,'round':.735,'ink':.70,'cream':.735,'gold':.72}[style]
        cap=median(caps,median(lows,im.shape[0]*.7)/ratio)
        baseline=median(non_desc,im.shape[0]-1)
        scale=720/cap
        seeds=np.zeros(im.shape[:2],dtype=np.int16)
        for i,g in enumerate(letters,1):seeds[g.y:g.y+g.h,g.x:g.x+g.w][g.mask]=i
        nearest=ndimage.distance_transform_edt(seeds==0,return_distances=False,return_indices=True)
        owners=seeds[tuple(nearest)]
        alpha=im[:,:,3]
        # Bound measurements to actual ink. Connected alpha islands which belong to a
        # single letter retain their full bevel, even when neighboring glyphs overhang.
        _,islands,stats,_=cv2.connectedComponentsWithStats((alpha>116).astype('uint8'))
        for idx,(left,top,w,h,area) in enumerate(stats[1:],1):
            if area<16:continue
            local=islands[top:top+h,left:left+w]==idx
            hits=np.unique(seeds[top:top+h,left:left+w][local]);hits=hits[hits!=0]
            if len(hits)==1:owners[top:top+h,left:left+w][local]=hits[0]
        owners[(alpha<=116)]=0
        pos=0
        row=[]
        for i,g in enumerate(letters):
            while text[pos]==' ':pos+=1
            if len(g.char)>1:
                pos+=len(g.char);continue
            assert text[pos]==g.char,(text,pos,g.char)
            # Work with contour measurement windows in memory. Output consists of vector paths.
            area=owners==i+1
            ys,xs=np.where(area)
            x,y=int(xs.min()),int(ys.min())
            rr,bb=int(xs.max()+1),int(ys.max()+1)
            mask=area[y:bb,x:rr]
            right_margin=16
            advance=(rr-x)*scale+2*right_margin
            s=Sample(g.char,label,number,pos,x,y,baseline,scale,advance,mask.copy(),im[y:bb,x:rr,:3].copy())
            result.append(s)
            row.append(s)
            pos+=1
        for a,b in zip(row,row[1:]):
            if b.position==a.position+1:
                pairs[(a.char,b.char)].append((b.x-a.x-a.mask.shape[1])*scale)
    return result,pairs

# In each list the first source sets the preferred form of a repeated letter.
# Inherited sources are siblings with the same drawing treatment; the role is also significant.
FACES={
    'HeuteTitel':('paper',[1,3,45,34,35,36,37,38,39]),
    'LernenTitel':('paper',[3,1,45,34,35,36,37,38,39]),
    'BelohnungenTitel':('paper',[45,1,3,34,35,36,37,38,39]),
    'LernenInhalt':('jade',[5,4,6,8,9,10,11,13,14,15,7,12,16,17,18,19,20,21,23,24,25,26,27]),
    'SpieleInhalt':('jade',[21,16,18,19,20,25,26,27,17,23,24,5,4,6,7,8,9,10,11,13,14,15]),
    'HeuteLektion':('ink',[2,42,40,41,46]),
    'BelohnungenAufgabe':('ink',[40,41,42,2,46]),
    'HanokRegister':('cream',[28,29,30]),
    'HanokAktion':('round',[31,32,47,49,48,33]),
    'Stufe':('paper',[34,35,36,37,38,39,1,3,45]),
    'Gold':('gold',[43,44]),
    'Lernpfad':('cream',[50,51]),
    'AufgabenKopf':('ink',[46]),
    'Tageschallenge':('cream',[22]),
    'Lektionszahl':('cream',[51]),
}
