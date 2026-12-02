const assert=require('node:assert/strict');
const fs=require('node:fs'),path=require('node:path');
const {chromium}=require('playwright');
const root=__dirname, dir=path.join(root,'installable-fonts');
(async()=>{
 const browser=await chromium.launch({channel:'chrome',headless:true});
 try {
 const page=await browser.newPage();
 const index=JSON.parse(fs.readFileSync(path.join(root,'reference-fonts/index.json'),'utf8'));
 const rows=JSON.parse(fs.readFileSync(path.join(root,'masters.json'),'utf8'));
 const files=process.argv.slice(2);
 const names=files.length?files:fs.readdirSync(dir).filter(s=>s.endsWith('.ttf')).map(s=>s.slice(0,-4));
 let exact=0;
 for(const face of names){
   const entries=rows.filter(r=>{
     const role=index.special.find(([t,k,v])=>t===r.tab&&k===r.kind&&v===r.label)?.[3]||r.kind;
     return index.tabs[r.tab][role]===face;
   }).sort((a,b)=>b.label.length-a.label.length);
   const get=(folder)=>fs.readFileSync(path.join(root,folder,face+'.ttf')).toString('base64');
   const report=await page.evaluate(async({face,edition,reference,entries})=>{
     async function use(name,bytes){const font=new FontFace(name,'url(data:font/ttf;base64,'+bytes+')');await font.load();document.fonts.add(font)}
     await use('Edition'+face,edition);await use('Reference'+face,reference);
     const canvas=document.createElement('canvas');canvas.width=1600;canvas.height=170;
     const ctx=canvas.getContext('2d',{willReadFrequently:true});ctx.textRendering='optimizeLegibility';ctx.fontKerning='normal';
     function glyphs(name,text){
       ctx.clearRect(0,0,canvas.width,canvas.height);ctx.font='64px '+name+face;ctx.fillText(text,10,90);
       const m=ctx.measureText(text),n=Math.min(canvas.width,Math.ceil(m.width)+30);
       const data=ctx.getImageData(0,0,n,canvas.height).data;
       let color=0,hash=2166136261;
       for(let i=0;i<data.length;i+=4){if(data[i+3]&&data[i]!==data[i+2])color++;for(let c=0;c<4;c++)hash=Math.imul(hash^data[i+c],16777619)>>>0}
       return {width:m.width,color,hash};
     }
     return {
       novel:[glyphs('Edition','Völkergröße'),glyphs('Reference','Völkergröße')],
       suffix:entries.length?[glyphs('Edition',entries[0].label+'xyz'),glyphs('Reference',entries[0].label+'xyz')]:[],
       masters:entries.map((r,j)=>[r.label,glyphs('Edition',r.label),glyphs('Edition',String.fromCodePoint(0xf000+j))])
     };
   },{face,edition:get('installable-fonts'),reference:get('reference-fonts'),entries});
   const [newA,newB]=report.novel;
   console.log(face,JSON.stringify({novel:[newA,newB],known:report.masters.slice(0,1)}));
   function sameEditable(a,b,note){
     assert(Math.abs(a.width-b.width)<Math.max(.15,.002*b.width) && Math.abs(a.color-b.color)<Math.max(14,.012*b.color),note+' '+JSON.stringify([a,b]));
   }
   sameEditable(newA,newB,'Editable colour glyphs must survive embedded SVG/sbix in '+face);
   assert(newA.color>160);
   if(report.suffix.length)sameEditable(...report.suffix,'Do not substitute inside another word in '+face);
   for(const [label,a,b] of report.masters){assert.deepEqual(a,b,face+' '+label+' original substitution');assert(a.color>80,face+' '+label+' ink');exact++}
 }
 console.log(JSON.stringify({editableFaces:names.length,registeredSubstitutions:exact}));
 }finally{await browser.close()}
})().catch(err=>{console.error(err);process.exit(1)});
