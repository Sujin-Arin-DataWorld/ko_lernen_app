const assert=require('node:assert/strict'),path=require('node:path');
const fs=require('node:fs'),{pathToFileURL}=require('node:url');
const {chromium}=require('playwright');
(async()=>{
 const b=await chromium.launch({channel:'chrome',headless:true});
 try {
 const p=await b.newPage({viewport:{width:1160,height:840},deviceScaleFactor:2});
 const entries=JSON.parse(fs.readFileSync(path.join(__dirname,'masters.json'),'utf8'));const errors=[];p.on('pageerror',e=>errors.push(String(e)));
 await p.goto(pathToFileURL(path.resolve(process.env.SORI_SPECIMEN || path.join(__dirname,'Schriftprobe.html'))).href);
 await p.evaluate(async()=>{await document.fonts.ready;await Promise.all([...document.images].map(x=>x.decode()))});
 assert.equal(await p.locator('#examples [data-source=master]').count(),5);
 assert.equal(await p.locator('#examples [data-source=typeset]').count(),5);
 assert.equal(await p.locator('#examples svg.sori-master').count(),5);
 const specials=await p.evaluate(()=>SoriReferenceFaces.special.map(([t,r,v,k])=>[
   HangulSoriLettering.lookup(t,r,v)===HangulSoriLettering.lookup(t,k,v),
   HangulSoriLettering.faceFor(t,r,v)===SoriReferenceFaces.tabs[t][k]
 ]));
 assert(specials.length===4 && specials.every(row=>row.every(Boolean)));
 const digests=await p.evaluate(async rows=>{
   const sums=[];
   for(const r of rows){
     const x=await HangulSoriLettering.png(r.tab,r.kind,r.label);
     const bin=Uint8Array.from(atob(x.split(',')[1]),c=>c.charCodeAt(0));
     const sum=new Uint8Array(await crypto.subtle.digest('SHA-256',bin));
     sums.push([...sum].map(x=>x.toString(16).padStart(2,'0')).join(''));
   }return sums;
 },entries);
 assert.deepEqual(digests,entries.map(r=>r.originalSha256));
 for(const tab of ['Heute','Lernen','Spiele','Hanok','Belohnungen']){
   const file=fs.readFileSync(path.join(__dirname,'approved-fonts',tab+'-Masters.ttf')).toString('base64');
   const rows=entries.filter(x=>x.tab===tab);
   const shapes=await p.evaluate(async({tab,file,rows})=>{
     const f=new FontFace('Master'+tab,"url(data:font/ttf;base64,"+file+")");await f.load();document.fonts.add(f);
     const c=document.createElement('canvas');c.width=800;c.height=100;
     const ctx=c.getContext('2d');ctx.font='64px Master'+tab;ctx.textRendering='optimizeLegibility';ctx.fontKerning='normal';
     return rows.map(row=>{
       const code=String.fromCodePoint(parseInt(row.fontCodepoint.slice(2),16));
       ctx.clearRect(0,0,c.width,c.height);ctx.fillText(row.label,4,70);
       const pixels=ctx.getImageData(0,0,c.width,c.height).data;
       let drawn=0;for(let i=0;i<pixels.length;i+=4)if(pixels[i+3]&&pixels[i]!==pixels[i+2])drawn++;
       return [ctx.measureText(row.label).width,ctx.measureText(code).width,drawn];
     });
   },{tab,file,rows});
   assert(shapes.every(([a,b,colored])=>a>0&&Math.abs(a-b)<.1&&colored>50),tab+' whole word substitution '+JSON.stringify(shapes));

 }
 await p.screenshot({path:path.join(require('node:os').tmpdir(),'hangulsori-Schriftprobe-check.png'),fullPage:true});
 await p.locator('#examples').screenshot({path:path.join(__dirname,'Referenz-Neusatz.png')});
 for(const name of ['Heute','Lernen','Spiele','Hanok','Belohnungen']){
  await p.getByRole('button',{name,exact:true}).click();
  await p.locator('#phrase').fill('Grüße aus 한옥 · 03');
  assert(await p.locator('#download').isEnabled());assert(await p.locator('#preview').isVisible());
  assert.equal(await p.locator('#preview').getAttribute('data-source'),'typeset');
  assert.equal(await p.locator('#preview').innerText(),'Grüße aus 한옥 · 03');
 }
 await p.getByRole('button',{name:'Belohnungen',exact:true}).click();
 await p.locator('#retype').click();
 assert.equal(await p.locator('#reference').getAttribute('data-source'),'master');
 assert.equal(await p.locator('#preview').getAttribute('data-source'),'typeset');
 const comparison=await p.evaluate(async()=>({
   ref:await HangulSoriLettering.png('Belohnungen','quest','Erste neue Einheit'),
   composed:await HangulSoriLettering.png('Belohnungen','quest','Erste neue Einheit',{typeset:true})
 }));
 assert.notEqual(comparison.ref,comparison.composed);
 const renders=await p.evaluate(async()=>{
  const results={};
  for(const [tab,roles] of Object.entries(SoriReferenceFaces.tabs))for(const [kind,face] of Object.entries(roles)){
   if(results[face])continue;
   const png=await HangulSoriLettering.png(tab,kind,'ÄÖÜ äöü ß · 한글 03');
   const img=new Image();img.src=png;await img.decode();
   const c=document.createElement('canvas');c.width=img.width;c.height=img.height;
   const ctx=c.getContext('2d');ctx.drawImage(img,0,0);
   const pixels=ctx.getImageData(0,0,c.width,c.height).data;
   const colors=new Set();let opaque=0;
   for(let i=0;i<pixels.length;i+=4){if(pixels[i+3]!==255)continue;opaque++;colors.add(pixels.slice(i,i+3).join(','))}
   results[face]={opaque,colors:colors.size,transparentCorner:pixels[3]===0,loaded:document.fonts.check('64px "HS-'+face+'"','Ä')};
  }return results;
 });
 assert.equal(Object.keys(renders).length,Object.keys(JSON.parse(fs.readFileSync(path.join(__dirname,'reference-fonts/index.json'),'utf8')).faces).length);
 for(const v of Object.values(renders))assert(v.opaque>1000&&v.colors>12&&v.transparentCorner&&v.loaded,JSON.stringify(v));
 const download=p.waitForEvent('download');await p.locator('#download').click();
 assert.match((await download).suggestedFilename(),/\.png$/);
 for(const width of [320,390]){
  await p.setViewportSize({width,height:700});
  await p.locator('#phrase').fill('Frühlingsspaziergang im Innenhof · 한옥에서 만나요!');
  await p.addStyleTag({content:'#preview{font-size:64px}'});
  assert(await p.locator('main').evaluate(el=>document.documentElement.scrollWidth<=innerWidth && el.scrollWidth<=el.clientWidth+1));
 }
 await p.getByRole('button',{name:'Lernen',exact:true}).click();
 await p.locator('#kind').selectOption('content');await p.locator('#phrase').fill('Hangul Grammatik');
 assert.equal(await p.locator('#preview').getAttribute('data-source'),'composed');
 assert.equal(await p.locator('#preview .sori-composed img').count(),2);
 const joined=p.waitForEvent('download');await p.locator('#download').click();await joined;
 await p.locator('#phrase').fill('');assert(await p.locator('#download').isDisabled());
 assert.deepEqual(errors,[]);console.log(JSON.stringify({exactPngs:digests.length,shapedFaces:5,editableFaces:Object.keys(renders).length,composed:true,renders}));
 } finally{await b.close()}
})().catch(err=>{console.error(err);process.exit(1)});
