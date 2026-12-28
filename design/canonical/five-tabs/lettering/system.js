/* Shared interface for headings, lesson/game names, actions, levels and rewards. */
(() => {
  const tabs = ['Heute','Lernen','Spiele','Hanok','Belohnungen'];
  const roles = Object.freeze({title:'Hanji',content:'Jade',action:'Ink',quest:'Ink',level:'Hanji',amount:'Gold',path:'Hanji',lessonNumber:'Gold',daily:'Hanji',section:'Ink'});
  const originals = new Map();
  const normalized = value => String(value ?? '').normalize('NFC').trim();
  const specials=globalThis.SoriReferenceFaces.special;
  function roleFor(tab,role,value){
    return specials.find(([t,r,v])=>t===tab && r===role && v===normalized(value))?.[3]||role;
  }
  const key = (tab,role,value) => {
    const text=normalized(value);
    const art=specials.find(([t,,v,preferred])=>t===tab && v===text && preferred===role);
    return JSON.stringify([tab,art?art[1]:role,text]);
  };
  const layout=new Map();
  function register(tab, role, label, src, bounds, size) {
    if (!roles[role] || !tabs.includes(tab) || !normalized(label) || !src) throw new Error('Invalid lettering master');
    const id=key(tab,role,label);
    if(layout.has(id)&&!bounds)return;
    if(surfaces.has(id)){URL.revokeObjectURL(surfaces.get(id));surfaces.delete(id)}
    originals.set(id,src);
    if(bounds) layout.set(id,{bounds,size});
  }
  function lookup(tab,role,label) {return originals.get(key(tab,role,label))}
  function family(role) {
    if(!Object.hasOwn(roles,role)) throw new Error('Unknown lettering role');
    return 'Sori'+roles[role];
  }
  function faceFor(tab,role,label='') {
    const map=globalThis.SoriReferenceFaces.tabs[tab];
    if(!map || !Object.hasOwn(roles,role)) throw new Error('Unknown lettering tab or role');
    return map[roleFor(tab,role,label)]||map.title;
  }
  function families(tab,role,label){
    return '"HS-'+faceFor(tab,role,label)+'", "'+family(role)+'", serif';
  }
  function provenance(tab,role,value){
    const chars=[...normalized(value)].filter(c=>c.trim());
    const face=faceFor(tab,role,value), map=globalThis.SoriReferenceFaces.coverage[face];
    const counts={measured:0,related:0,accent:0,constructed:0,fallback:0};
    for(const c of chars)counts[map[c]||'fallback']++;
    return {face,total:chars.length,...counts};
  }
  const surfaces=new Map();
  function displayURL(tab,role,label){
    const id=key(tab,role,label),src=originals.get(id),geometry=layout.get(id);
    if(!geometry)return src;
    if(surfaces.has(id))return surfaces.get(id);
    const [x,y,w,h]=geometry.bounds,[width,height]=geometry.size;
    const doc='<svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" width="'+w+'" height="'+h+'" viewBox="'+[x,y,w,h].join(' ')+'"><image width="'+width+'" height="'+height+'" xlink:href="'+src+'"/></svg>';
    const url=URL.createObjectURL(new Blob([doc],{type:'image/svg+xml'}));
    surfaces.set(id,url);return url;
  }
  function pieces(tab,role,label){
    const words=normalized(label).split(/\s+/u);
    if(words.length<2 || lookup(tab,role,label))return null;
    const tokens=[];
    for(let i=0;i<words.length;){
      let end=words.length;
      while(end>i && !lookup(tab,role,words.slice(i,end).join(' ')))end--;
      if(end===i)return null;
      tokens.push(words.slice(i,end).join(' '));i=end;
    }
    return tokens;
  }
  async function loadImage(src) {
    const im=new Image(); im.src=src; await im.decode(); return im;
  }
  async function png(tab,role,label,{size=160,width=1800,typeset=false}={}) {
    const text=normalized(label);
    if(!text) throw new Error('Empty lettering');
    if(!Number.isFinite(width)||width<64||width>8192||!Number.isFinite(size)||size<12||size>512) throw new RangeError('Invalid export size');
    const master=!typeset && lookup(tab,role,text);
    if(master && /^data:image\/png[;,]/.test(master))return master;
    if(master) {
      const im=await loadImage(master), c=document.createElement('canvas');
      c.width=im.naturalWidth;c.height=im.naturalHeight;c.getContext('2d').drawImage(im,0,0);
      return c.toDataURL('image/png');
    }
    const runs=!typeset && pieces(tab,role,text);
    if(runs){
      const parts=await Promise.all(runs.map(async word=>{
        const im=await loadImage(lookup(tab,role,word));
        const box=layout.get(key(tab,role,word))?.bounds||[0,0,im.width,im.height];
        const w=Math.min(width,size*box[2]/box[3]),h=w*box[3]/box[2];
        return {im,box,w,h};
      }));
      let x=0,y=0,lineHeight=0,used=0;
      for(const part of parts){
        if(x && x+part.w>width){y+=lineHeight+size*.22;x=0;lineHeight=0}
        part.x=x;part.y=y;used=Math.max(used,x+part.w);
        x+=part.w+size*.22;lineHeight=Math.max(lineHeight,part.h);
      }
      const c=document.createElement('canvas');c.width=Math.ceil(used);c.height=Math.ceil(y+lineHeight);
      if(c.height>16384)throw new RangeError('Label exceeds PNG height');
      const ctx=c.getContext('2d');ctx.imageSmoothingQuality='high';
      for(const p of parts)ctx.drawImage(p.im,...p.box,p.x,p.y,p.w,p.h);
      return c.toDataURL('image/png');
    }
    const font=size+'px '+families(tab,role,text);
    await document.fonts.load(font,text);
    const probe=document.createElement('canvas').getContext('2d');
    function setFont(ctx){ctx.font=font;ctx.fontKerning='normal';ctx.textRendering='optimizeLegibility'}
    setFont(probe);
    const inset=Math.min(Math.ceil(size*.12),Math.floor(width*.09));
    const limit=width-2*inset;
    const measure=v=>{
      const m=probe.measureText(v), left=Math.max(0,m.actualBoundingBoxLeft);
      return {w:Math.max(m.width,m.actualBoundingBoxRight)+left,left,
              top:m.actualBoundingBoxAscent,bottom:m.actualBoundingBoxDescent};
    };
    const lines=[];let line='';
    for(const word of text.split(/\s+/u)){
      const joined=line?line+' '+word:word;
      if(measure(joined).w<=limit){line=joined;continue}
      if(line) lines.push(line);
      line='';
      const graphemes=typeof Intl.Segmenter==='function'?Array.from(new Intl.Segmenter(undefined,{granularity:'grapheme'}).segment(word),s=>s.segment):Array.from(word);
      for(const g of graphemes){
        if(line && measure(line+g).w>limit){lines.push(line);line=''}
        line+=g;
      }
    }
    if(line)lines.push(line);
    const metrics=lines.map(measure);
    const top=Math.max(0,...metrics.map(m=>m.top)), bottom=Math.max(0,...metrics.map(m=>m.bottom));
    const step=Math.max(Math.ceil(size*1.32),top+bottom+Math.ceil(size*.08));
    const c=document.createElement('canvas');
    c.width=Math.min(width,Math.ceil(Math.max(...metrics.map(m=>m.w)))+inset*2);
    c.height=Math.max(1,Math.ceil(top+bottom+(lines.length-1)*step+inset*2));
    if(c.height>16384) throw new RangeError('Label exceeds PNG height');
    const ctx=c.getContext('2d');setFont(ctx);
    lines.forEach((v,i)=>{
      ctx.save();
      const scale=Math.min(1,limit/Math.max(1,metrics[i].w));
      ctx.translate(inset, inset+top+i*step);ctx.scale(scale,scale);
      ctx.fillText(v,metrics[i].left,0);ctx.restore();
    });
    return c.toDataURL('image/png');
  }
  class SoriLettering extends HTMLElement {
    static observedAttributes=['tab','kind','label','typeset'];
    connectedCallback(){this.render()}
    attributeChangedCallback(){if(this.isConnected)this.render()}
    render(){
      const role=this.getAttribute('kind')||'content', text=normalized(this.getAttribute('label'));
      const tab=this.getAttribute('tab');if(!tab)return;
      this.style.fontFamily=families(tab,role,text);
      const typeset=this.hasAttribute('typeset');
      const source=!typeset && lookup(tab,role,text);
      const runs=!typeset && pieces(tab,role,text);
      this.dataset.source=source?'master':runs?'composed':'typeset';
      if(runs){
        const span=document.createElement('span');span.className='sori-composed';
        span.setAttribute('role','img');span.setAttribute('aria-label',text);
        for(const word of runs){const im=new Image();im.src=displayURL(tab,role,word);im.alt='';span.append(im)}
        this.replaceChildren(span);return;
      }
      if(!source){
        this.textContent=text;
        return;
      }
      const geometry=layout.get(key(this.getAttribute('tab'),role,text));
      if(!geometry){
        const im=new Image();im.src=source;im.alt=text;im.className='sori-master';
        this.replaceChildren(im);return;
      }
      const ns='http://www.w3.org/2000/svg',svg=document.createElementNS(ns,'svg'),im=document.createElementNS(ns,'image');
      const [x,y,w,h]=geometry.bounds;
      svg.setAttribute('viewBox',[x,y,w,h].join(' '));
      svg.style.width=w/h+'em';svg.style.height='auto';
      svg.classList.add('sori-master');svg.setAttribute('role','img');svg.setAttribute('aria-label',text);
      im.setAttribute('href',source);im.setAttribute('width',geometry.size[0]);im.setAttribute('height',geometry.size[1]);
      svg.append(im);this.replaceChildren(svg);
    }
  }
  // Existing image-only interactive regions retain their geometry and semantic names.
  const entries=tab=>Array.from(originals.keys(),id=>JSON.parse(id)).filter(parts=>parts[0]===tab);
  const requests=new WeakMap();
  async function bindImage(image,tab,role,text,original) {
    const ticket=Symbol();requests.set(image,ticket);
    if(original) register(tab,role,text,original);
    const master=lookup(tab,role,text);
    image.alt=text;
    if(master){image.src=displayURL(tab,role,text);image.dataset.source='master';return}
    image.removeAttribute('src');
    if(!normalized(text)){delete image.dataset.source;return}
    const url=await png(tab,role,text);
    if(requests.get(image)===ticket){image.src=url;image.dataset.source=pieces(tab,role,text)?'composed':'typeset'}
  }
  window.HangulSoriLettering=Object.freeze({tabs:Object.freeze(tabs),roles,register,lookup,displayURL,entries,pieces,png,bindImage,roleFor,faceFor,families,provenance});
  customElements.define('sori-lettering',SoriLettering);
})();
