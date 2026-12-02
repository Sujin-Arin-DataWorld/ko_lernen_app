"""Verify whole-word substitution boundaries in the installable deliverable with HarfBuzz."""
import json
from pathlib import Path
from fontTools.ttLib import TTFont
import uharfbuzz as hb

root=Path(__file__).resolve().parent
rows=json.loads((root/'installable-fonts/words.json').read_text(encoding='utf-8'))
sources=json.loads((root/'reference-fonts/index.json').read_text(encoding='utf-8'))
for name in sources['faces']:
    path=root/'installable-fonts'/(name+'.ttf')
    tt=TTFont(path)
    face=hb.Face(path.read_bytes());font=hb.Font(face)
    cmap=tt.getBestCmap()
    def shape(text):
        buf=hb.Buffer();buf.add_str(text);buf.guess_segment_properties();hb.shape(font,buf)
        return [v.codepoint for v in buf.glyph_infos]
    for row in (r for r in rows if r['file']==path.name):
        target=tt.getGlyphID(cmap[int(row['codepoint'][2:],16)])
        assert shape(row['label'])==[target],(name,row['label'])
        assert target not in shape(row['label']+'xyz'),(name,row['label'],'suffix')
        assert target not in shape('xyz'+row['label']),(name,row['label'],'prefix')
    assert all(n for n in shape('Grüße, Öl, Maß, ẞ 0123456789!')),name
    tt.close()
print(f'{len(rows)} exact whole-word runs, {len(rows)*2} prefix/suffix boundaries, {len(sources["faces"])} German character sets')
