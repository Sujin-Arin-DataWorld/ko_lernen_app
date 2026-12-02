"""Build installable Korean/German OpenType color faces, all effects in em units."""
from copy import deepcopy
from pathlib import Path
import shutil
import json
from fontTools import subset
from fontTools.ttLib import TTFont
from fontTools.varLib.instancer import instantiateVariableFont
from fontTools.pens.ttGlyphPen import TTGlyphPen
from fontTools.pens.transformPen import TransformPen
from fontTools.pens.recordingPen import DecomposingRecordingPen
from fontTools.colorLib.builder import buildCOLR, buildCPAL
from fontTools.ttLib.tables.otTables import PaintFormat as PF

ROOT = Path(__file__).resolve().parent
SOURCES = Path(__file__).resolve().parents[4] / 'assets' / 'fonts'
OUT = ROOT / 'fonts'
OUT.mkdir(exist_ok=True)
latin = range(0x2500)
korean = [*range(0x1100,0x1200), *range(0x3130,0x3190), *range(0xa960,0xa980),
          *range(0xac00,0xd7fc), *range(0x3000,0x3040)]
def select(font, codes):
    options = subset.Options()
    options.layout_features = ['*']
    subsetter = subset.Subsetter(options)
    subsetter.populate(unicodes=codes)
    subsetter.subset(font)
    return font

def with_korean(font, donor):
    glyphset = donor.getGlyphSet()
    dest = font['glyf']
    order = list(font.getGlyphOrder())
    chars = font.getBestCmap()
    scale = font['head'].unitsPerEm/donor['head'].unitsPerEm
    for cp, orig in donor.getBestCmap().items():
        if cp not in ko_set or cp in chars:
            continue
        name = f'kor{cp:04X}'
        recording = DecomposingRecordingPen(glyphset)
        glyphset[orig].draw(recording)
        pen = TTGlyphPen(None)
        recording.replay(TransformPen(pen,(scale,0,0,scale,0,0)))
        dest[name] = pen.glyph()
        a,b = donor['hmtx'][orig]
        font['hmtx'][name] = round(a*scale),round(b*scale)
        order.append(name)
        for cmap in font['cmap'].tables:
            if cmap.isUnicode(): cmap.cmap[cp]=name
    font.setGlyphOrder(order)
    return font

# Material stops from the approved ivory paper, jade ink, chestnut ink and brass.
specs = json.loads((ROOT/'materials.json').read_text(encoding='utf-8'))
ko_set=set(korean)
paper = select(TTFont(SOURCES/'Paperlogy/Paperlogy-Bold.ttf'), [*latin,*korean])
noto = instantiateVariableFont(TTFont(SOURCES/'NotoSerif/NotoSerif-Variable.ttf'),{'wght':870,'wdth':96},inplace=True)
serif = with_korean(select(noto,latin),paper)
def rgba(value):
    return tuple(int(value[i:i+2],16)/255 for i in (0,2,4))+(1.,)

for kind, spec in specs.items():
    font = deepcopy(paper if kind=='display' else serif)
    em = font['head'].unitsPerEm
    palette = spec['colors']
    font['CPAL']=buildCPAL([[rgba(v) for v in palette]])
    def solid(i): return dict(Format=PF.PaintSolid,PaletteIndex=i,Alpha=1.)
    def glyph(name,paint): return dict(Format=PF.PaintGlyph,Glyph=name,Paint=paint)
    def shift(name,i,x,y):
        return dict(Format=PF.PaintTranslate,dx=round(x*em),dy=round(y*em),Paint=glyph(name,solid(i)))
    line=dict(ColorStop=[dict(StopOffset=t,PaletteIndex=i,Alpha=1.) for t,i in [(0,2),(.42,3),(1,4)]],Extend=0)
    face=dict(Format=PF.PaintLinearGradient,ColorLine=line,x0=0,y0=round(.77*em),x1=0,y1=0,x2=em,y2=round(.77*em))
    depth=spec['depth']
    paints={}
    for name in font.getGlyphOrder():
        if not font['glyf'][name].numberOfContours: continue
        layers=[shift(name,0,depth*.69,-depth),shift(name,1,depth*.42,-depth*.64),
                shift(name,1,depth*.2,-depth*.31),shift(name,2,-.005,.009),glyph(name,face)]
        paints[name]=dict(Format=PF.PaintColrLayers,Layers=layers)
    font['COLR']=buildCOLR(paints,version=1,glyphMap=font.getReverseGlyphMap())
    family='Hangul Sori '+spec['family']
    # Preserve embedded copyrights and licenses, replace original family identifiers.
    for entry in list(font['name'].names):
        if entry.nameID in (1,2,3,4,5,6,16,17,21,22,25): font['name'].names.remove(entry)
    for n,value in {1:family,2:'Regular',3:'HangulSori.1.000.'+kind,4:family,5:'Version 1.000',6:family.replace(' ','')+'-Regular',16:family,17:'Regular'}.items():
        font['name'].setName(value,n,3,1,0x409)
    for table in ('DSIG','STAT','vhea','vmtx'):
        if table in font: del font[table]
    font.flavor=None
    dest=OUT/(spec['file']+'.ttf')
    font.save(dest)
    print(dest.name, len(font.getBestCmap()), flush=True)
for source in ['NotoSerif','Paperlogy']:
    shutil.copyfile(SOURCES/source/'OFL.txt',OUT/(source+'-OFL.txt'))
