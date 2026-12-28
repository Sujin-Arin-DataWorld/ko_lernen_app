"""Bundle screen art and Blender texture maps in a portable offline review page."""
from pathlib import Path
import base64, io, json
from PIL import Image

root=Path(__file__).resolve().parents[1]
base=root.parent
b=root/'source'
shared=base/'shared'
assets={}
def add(key,path,maxside=900,lossless=False):
    with Image.open(path) as src:
        im=src.convert('RGBA' if 'A' in src.getbands() else 'RGB')
    im.thumbnail((maxside,maxside),Image.Resampling.LANCZOS)
    if im.mode=='RGBA':
        box=im.getchannel('A').point(lambda k:255 if k>=96 else 0).getbbox() or (0,0,*im.size)
    else:box=(0,0,*im.size)
    buf=io.BytesIO()
    im.save(buf,format='WEBP',lossless=lossless,quality=91,method=4,exact=True)
    assets[key]={'type':'webp','size':[*im.size,*box],'data':base64.b64encode(buf.getvalue()).decode('ascii')}
shared_files={'paper':'Themenblatt','bg':'background','gear':'settings-gear','coin':'yeopjeon-front','day':'calendar','nav-sheet':'navigation-four'}
shared_paths={key:shared/(name+'.png') for key,name in shared_files.items()}
shared_paths.update(level=shared/'levels/A1.png',suffix=shared/'levels/Suffix-1.png',lernpfad=base/'lernen/lettering/atlasWord.png')
for key in ['paper','bg','gear','coin','level','suffix','lernpfad','day','nav-sheet']:
    add(key,shared_paths[key],1000 if key in ['bg','paper'] else 700)
for k in ['back','bookmark','tab-material','tab-text']+['digit-'+str(i) for i in range(10)]:
    add(k,shared/'controls'/(k+'.png'),600)
for i in range(1,11):
    n=f'{i:02}';add('picture-'+n,root/'fixtures/illustrations'/(n+'.png'),850);add('label-'+n,root/'fixtures/lettering'/(n+'.png'),900)
    p=root/'fixtures/lettering'/(n+'-hero.png')
    if p.exists():add('hero-'+n,p,900)
add('hub',base/'screens/Lernen.png',1500)
maps=base/'globe/materials'
add('studio',maps/'Clean instrument.png',720)
add('brass',maps/'Foreground brass.png',720)
add('ratio',maps/'Indigo star atlas.png',2048,True)
add('light',maps/'Fixed studio light.png',887)
add('sky',maps/'Constellation atlas.png',2048,True)
topics=json.loads((root/'fixtures/topics.json').read_text(encoding='utf-8'))
data=json.dumps({'images':assets,'groups':json.loads((maps/'asterisms.json').read_text()),'topics':topics},separators=(',',':'),ensure_ascii=False)
template=(b/'review.html.in').read_text(encoding='utf-8')
for k,val in {'@@SKY@@':(b/'sky.js').read_text(encoding='utf-8'),'@@APP@@':(b/'app.js').read_text(encoding='utf-8'),'@@ASSETS@@':data}.items():
    template=template.replace(k,val)
(root/'Lernen-Lernpfad.html').write_text(template,encoding='utf-8')
print(len(assets),'images /',len(template.encode())//1024,'KiB')
