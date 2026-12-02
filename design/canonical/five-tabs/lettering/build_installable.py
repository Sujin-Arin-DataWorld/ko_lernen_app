"""One installable font per lettering role, with both editable glyphs and registered art."""
import argparse
import base64
import hashlib
import io
import json
from pathlib import Path
from PIL import Image
from fontTools.feaLib.builder import addOpenTypeFeaturesFromString
from fontTools.pens.ttGlyphPen import TTGlyphPen
from fontTools.ttLib import TTFont, newTable
from fontTools.ttLib.tables.sbixGlyph import Glyph
from fontTools.ttLib.tables.sbixStrike import Strike

KIT=Path(__file__).resolve().parent
REF=KIT/'reference-fonts'
OUT=KIT/'installable-fonts'


def grouped_records(index,rows):
    groups={face:[] for face in index['faces']}
    for row in rows:
        role=next((k for t,r,v,k in index['special'] if (t,r,v)==(row['tab'],row['kind'],row['label'])),row['kind'])
        face=index['tabs'][row['tab']][role]
        groups[face].append(row)
    return groups


def attach(font,rows,scale_info):
    order=list(font.getGlyphOrder())
    cmap=font.getBestCmap().copy()
    alnums=' '.join(cmap[n] for n in sorted(cmap) if chr(n).isalnum())
    rules=['languagesystem DFLT dflt;', 'languagesystem latn dflt;', '@Word = ['+alnums+'];']
    calls=[]
    docs=[]
    strike=Strike(ppem=256,resolution=72)
    for i,r in enumerate(sorted(rows,key=lambda row:-len(row['label']))):
        label=r['label'];gid=len(order);name='master'+str(i)
        raw=(KIT/r['png']).read_bytes()
        assert hashlib.sha256(raw).hexdigest()==r['originalSha256']
        x,y,w,h=r['bounds']
        cap_width,baseline=scale_info.get(r['png'],[.72*w/h,.72])
        scale=cap_width*1000/w
        # The source has a fixed composition, including the two-line Heute lesson.
        baseline=max(0,min(h*scale,baseline*1000))
        im=Image.open(io.BytesIO(raw))
        encoded=base64.b64encode(raw).decode('ascii')
        body=(f'<svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink">'
              f'<g id="glyph{gid}"><image x="{-x*scale:.5f}" y="{-baseline-y*scale:.5f}" '
              f'width="{im.width*scale:.5f}" height="{im.height*scale:.5f}" '
              f'xlink:href="data:image/png;base64,{encoded}"/></g></svg>')
        docs.append((body,gid,gid))
        bitmap=im.convert('RGBA').crop((x,y,x+w,y+h)).resize(
            (max(1,round(w*scale*.256)),max(1,round(h*scale*.256))),Image.Resampling.LANCZOS)
        data=io.BytesIO();bitmap.save(data,'PNG')
        strike.glyphs[name]=Glyph(glyphName=name,graphicType='png ',imageData=data.getvalue(),
                                  originOffsetY=round((baseline-h*scale)*.256))
        order.append(name)
        font['glyf'].glyphs[name]=TTGlyphPen(None).glyph()
        font['hmtx'][name]=(max(1,round(w*scale)),0)
        code=0xf000+i
        for table in font['cmap'].tables:
            if table.isUnicode():table.cmap[code]=name
        letters=[cmap[ord(ch)] for ch in label]
        marked=' '.join(g+"'" for g in letters)
        sub='Art'+str(i);guard='Whole'+str(i)
        rules.append('lookup '+sub+' { sub '+' '.join(letters)+' by '+name+'; } '+sub+';')
        rules.extend(['lookup '+guard+' {','ignore sub @Word '+marked+';', 'ignore sub '+marked+' @Word;',
                      'sub '+letters[0]+"' lookup "+sub+' '+' '.join(g+"'" for g in letters[1:])+';',
                      '} '+guard+';'])
        calls.append('lookup '+guard+';')
        r['installCodepoint']='U+%04X'%code
    font.setGlyphOrder(order)
    font['glyf'].glyphOrder=order
    font['SVG ']=newTable('SVG ');font['SVG '].docList=docs
    font['sbix']=newTable('sbix');font['sbix'].strikes={256:strike}
    rules+=['feature rlig {',*calls,'} rlig;']
    addOpenTypeFeaturesFromString(font,'\n'.join(rules),tables=['GSUB'])


def build(face,rows,optical):
    font=TTFont(REF/(face+'.ttf'))
    if rows:attach(font,rows,optical)
    names=font['name']
    family='Hangul Sori '+face+' Edition'
    for id_,value in {1:family,3:family+' 2.1',4:family,5:'Version 2.100',6:'HangulSori-'+face+'-Edition'}.items():
        names.setName(value,id_,3,1,0x409)
        names.setName(value,id_,1,0,0)
    path=OUT/(face+'.ttf');font.save(path);font.close()
    with TTFont(path) as check:
        if rows:
            for doc,r in zip(check['SVG '].docList,sorted(rows,key=lambda row:-len(row['label'])),strict=True):
                raw=base64.b64decode(doc.data.split('data:image/png;base64,')[1].split('"')[0])
                assert hashlib.sha256(raw).hexdigest()==r['originalSha256']
    return [{'tab':r['tab'],'kind':r['kind'],'label':r['label'],'file':face+'.ttf',
             'codepoint':r['installCodepoint'],'sha256':r['originalSha256']} for r in rows]


if __name__=='__main__':
    parser=argparse.ArgumentParser()
    parser.add_argument('faces',nargs='*')
    args=parser.parse_args()
    OUT.mkdir(exist_ok=True)
    index=json.loads((REF/'index.json').read_text(encoding='utf-8'))
    data=(REF/'faces.js').read_text(encoding='utf-8')
    optical=json.loads(data.partition('=')[2].strip().rstrip(';'))['optical']
    groups=grouped_records(index,json.loads((KIT/'masters.json').read_text(encoding='utf-8')))
    out=[]
    for face in args.faces or groups:
        out.extend(build(face,groups[face],optical))
    if not args.faces:(OUT/'words.json').write_text(json.dumps(out,ensure_ascii=False,indent=2),encoding='utf-8')
    print(len(out),'embedded original words in',len(args.faces or groups),'editable faces')
