// Compare the contours of a forced typesetting to an independently rendered source image.
const {chromium}=require('playwright');
const fs=require('node:fs'),path=require('node:path');
const assert=require('node:assert/strict'),{pathToFileURL}=require('node:url');
(async()=>{
 const browser=await chromium.launch({channel:'chrome',headless:true});
 try {
   const page=await browser.newPage();
   await page.goto(pathToFileURL(path.resolve(process.env.SORI_SPECIMEN || path.join(__dirname,'Schriftprobe.html'))).href);
   const report=await page.evaluate(async()=>{
     async function ink(url){
       const image=new Image();image.src=url;await image.decode();
       const c=document.createElement('canvas');c.width=image.width;c.height=image.height;
       const ctx=c.getContext('2d',{willReadFrequently:true});ctx.drawImage(image,0,0);
       const pix=ctx.getImageData(0,0,c.width,c.height).data;
       let l=c.width,r=0,t=c.height,b=0;
       for(let y=0;y<c.height;y++)for(let x=0;x<c.width;x++){
         if(pix[(y*c.width+x)*4+3]<120)continue;
         l=Math.min(l,x);r=Math.max(r,x);t=Math.min(t,y);b=Math.max(b,y);
       }
       const w0=r-l+1,h0=b-t+1;return {image,l,t,w0,h0};
     }
     function flat(box){
       const c=document.createElement('canvas');c.height=90;c.width=Math.max(1,Math.round(box.w0/box.h0*90));
       const ctx=c.getContext('2d');ctx.drawImage(box.image,box.l,box.t,box.w0,box.h0,0,0,c.width,c.height);
       return {p:ctx.getImageData(0,0,c.width,c.height).data,w:c.width,ratio:box.w0/box.h0};
     }
     const report=[];
     for(const [tab,kind,label] of [['Heute','title','Heute'],['Lernen','content','Wortpakete'],['Spiele','content','Wortkette'],['Hanok','action','Muster'],['Belohnungen','quest','Erste neue Einheit'],['Spiele','content','Karten lernen'],['Belohnungen','amount','+20']]){
       const a=flat(await ink(await HangulSoriLettering.png(tab,kind,label)));
       const b=flat(await ink(await HangulSoriLettering.png(tab,kind,label,{typeset:true,size:120,width:4000})));
       let best=0;
       // Subpixel font fitting may offset the whole word by a pixel. Preserve aspect ratio.
       for(let dx=-2;dx<=2;dx++)for(let dy=-1;dy<=1;dy++){
         let union=0,both=0;
         for(let y=-1;y<91;y++)for(let x=-2;x<Math.max(a.w,b.w)+2;x++){
           const xa=x-dx,ya=y-dy;
           const aa=x>=0&&y>=0&&x<a.w&&y<90&&a.p[(y*a.w+x)*4+3]>127;
           const bb=xa>=0&&ya>=0&&xa<b.w&&ya<90&&b.p[(ya*b.w+xa)*4+3]>127;
           if(aa||bb)union++; if(aa&&bb)both++;
         } best=Math.max(best,both/union);
       }
       report.push({tab,kind,label,aspectRatioDifferencePercent:+(100*(b.ratio/a.ratio-1)).toFixed(1),wholeWordSilhouetteIoU:+best.toFixed(3)});
     }return report;
   });
   assert(report.every(r=>Number.isFinite(r.wholeWordSilhouetteIoU)&&r.wholeWordSilhouetteIoU>0));
   fs.writeFileSync(path.join(__dirname,'comparison.json'),JSON.stringify({
     method:'Exact master bypassed. Normalize both ink boxes to the same height, keep their proportions, compare binary alpha inside the full word. This is a geometric diagnostic, not a style score.',samples:report},null,2));
   console.log(report);
 }finally{await browser.close()}
})().catch(err=>{console.error(err);process.exit(1)});
