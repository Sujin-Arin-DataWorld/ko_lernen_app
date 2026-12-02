"""One OpenType face per tab. Each ligature draws an entire approved wordmark."""
from pathlib import Path
import base64, io, json
from PIL import Image
from fontTools.fontBuilder import FontBuilder
from fontTools.pens.ttGlyphPen import TTGlyphPen
from fontTools.ttLib import TTFont,newTable
from fontTools.ttLib.tables.sbixStrike import Strike
from fontTools.ttLib.tables.sbixGlyph import Glyph
from fontTools.feaLib.builder import addOpenTypeFeaturesFromString

def build(kit,records):
    grouped={tab:[r for r in records if r['tab']==tab] for tab in dict.fromkeys(r['tab'] for r in records)}
    out=kit/'approved-fonts'
    out.mkdir(exist_ok=True)
    for tab,entries in grouped.items():
        labels=[r['label'] for r in entries]
        assert len(labels)==len(set(labels)),tab
        letters=sorted(set(''.join(labels)))
        cmap={ord(ch):'u%04X'%ord(ch) for ch in letters}
        order=['.notdef',*cmap.values()]
        metrics={n:(320,0) for n in order}
        fb=FontBuilder(1000,isTTF=True)
        strike=Strike(ppem=256,resolution=72)
        docs=[]
        rules=[]
        for i,r in enumerate(entries):
            name='word%03d'%i
            index=len(order)
            order.append(name)
            cmap[0xe000+i]=name
            raw=(kit/r['png']).read_bytes()
            x,y,w,h=r['bounds']
            # Optical box is 720 font units high; SVG preserves the original PNG.
            scale=720/h
            source=Image.open(io.BytesIO(raw)).convert('RGBA')
            encoded=base64.b64encode(raw).decode('ascii')
            svg=(f'<svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink">'
                 f'<g id="glyph{index}"><image x="{-x*scale:.5f}" y="{-720-y*scale:.5f}" '
                 f'width="{source.width*scale:.5f}" height="{source.height*scale:.5f}" '
                 f'xlink:href="data:image/png;base64,{encoded}"/></g></svg>')
            docs.append((svg,index,index))
            cropped=source.crop((x,y,x+w,y+h))
            bitmap=cropped.resize((max(1,round(w*scale*.256)),184),Image.Resampling.LANCZOS)
            data=io.BytesIO();bitmap.save(data,'PNG')
            strike.glyphs[name]=Glyph(glyphName=name,graphicType='png ',imageData=data.getvalue())
            metrics[name]=max(1,round(w*scale)),0
            letters_in_label=' '.join(cmap[ord(ch)] for ch in r['label'])
            rules.append((len(r['label']),f'sub {letters_in_label} by {name};'))
            r['fontCodepoint']='U+%04X'%(0xe000+i)
        fb.setupGlyphOrder(order);fb.setupCharacterMap(cmap)
        fb.setupGlyf({name:TTGlyphPen(None).glyph() for name in order})
        fb.setupHorizontalMetrics(metrics);fb.setupHorizontalHeader(ascent=820,descent=-180)
        family='Hangul Sori '+tab+' Masters'
        fb.setupNameTable(dict(familyName=family,styleName='Regular',fullName=family,
                            psName=family.replace(' ','')+'-Regular',uniqueFontIdentifier=family+' 1.0'))
        fb.setupOS2(sTypoAscender=820,sTypoDescender=-180,usWinAscent=820,usWinDescent=180)
        fb.setupPost();fb.setupMaxp()
        font=fb.font; font['SVG ']=newTable('SVG ');font['SVG '].docList=docs
        font['sbix']=newTable('sbix');font['sbix'].strikes={256:strike}
        subs='\n'.join(rule for _,rule in sorted(rules,reverse=True))
        addOpenTypeFeaturesFromString(font,'languagesystem DFLT dflt; languagesystem latn dflt; feature rlig {\n'+subs+'\n} rlig;')
        path=out/(tab+'-Masters.ttf');font.save(path)
        # Verify the full PNG inside every compiled master glyph byte for byte.
        verified=TTFont(path)
        for doc,entry in zip(verified['SVG '].docList,entries,strict=True):
            image=doc.data.split('data:image/png;base64,')[1].split('"')[0]
            assert base64.b64decode(image)==(kit/entry['png']).read_bytes()


if __name__ == "__main__":
    kit = Path(__file__).resolve().parent
    build(kit, json.loads((kit / "masters.json").read_text(encoding="utf-8")))
