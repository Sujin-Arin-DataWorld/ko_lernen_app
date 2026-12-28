// Assemble complete ImageGen originals at print resolution. Pixel bounds are for
// placement only; the renderer never carves a sprite out of an app screenshot.
const fs = require('node:fs');
const path = require('node:path');
const {chromium} = require('C:/dev/hangulsori/ko_lernen_app/node_modules/playwright');
const directory = __dirname;
const canonical = 'C:/dev/hangulsori/wt/five-tab-ui-canon-20261202/design/canonical/five-tabs';
const parts = ['horn','sound-wave','word-deck','word-card','hangul-board','hangul-giyeok'];
const masters = ['Book-frame','Grammatik','Hoeren','Alltagsszenen','Sternkugel','Markt'];
const files = Object.fromEntries([
  ...parts.map(k=>[k,path.join(directory,'../parts-review',k+'.png')]),
  ...masters.map(k=>[k,path.join(directory,'originals',k+'.png')]),
  ...['0','3'].map(k=>[k,path.join(canonical,'shared/controls','digit-'+k+'.png')])
]);
const data = Object.fromEntries(Object.entries(files).map(([k,p])=>[k,'data:image/png;base64,'+fs.readFileSync(p).toString('base64')]));
(async()=>{
  const browser=await chromium.launch({channel:'chrome',headless:true});
  try{
    const page=await browser.newPage();
    const result=await page.evaluate(async data=>{
      const inputs={};
      const log=[];
      for (const [k,v] of Object.entries(data)){
        const im=new Image(); im.src=v; await im.decode();
        const c=document.createElement('canvas'); c.width=im.width;c.height=im.height;
        const g=c.getContext('2d',{willReadFrequently:true});g.drawImage(im,0,0);
        const pixels=g.getImageData(0,0,c.width,c.height).data;
        let l=c.width,r=-1,t=c.height,b=-1;
        for(let y=0;y<c.height;y++)for(let x=0;x<c.width;x++){
          if(pixels[(y*c.width+x)*4+3]<35)continue;
          l=Math.min(l,x);r=Math.max(r,x);t=Math.min(t,y);b=Math.max(b,y);
        }
        inputs[k]={im,l,t,w:r-l+1,h:b-t+1};
      }
      const canvas=document.createElement('canvas');canvas.width=2048;canvas.height=3072;
      const g=canvas.getContext('2d');g.scale(2,2);
      g.imageSmoothingEnabled=true;g.imageSmoothingQuality='high';
      g.drawImage(inputs['Book-frame'].im,0,0,1024,1536);
      function place(k,x,y,w,h){
        const o=inputs[k],s=Math.min(w/o.w,h/o.h);
        if(2*s>1.001)throw new Error('Insufficient object detail: '+k);
        g.drawImage(o.im,x+(w-o.w*s)/2-o.l*s,y+(h-o.h*s)/2-o.t*s,o.im.width*s,o.im.height*s);
        log.push({part:k,source:[o.im.width,o.im.height],visibleBounds:[o.w,o.h],outputScale:+(s*2).toFixed(3)});
      }
      place('horn',83,64,256,255);
      place('sound-wave',345,142,17,56);place('sound-wave',365,122,24,94);place('sound-wave',390,99,31,139);
      place('word-deck',551,75,351,231);place('word-card',683,234,95,90);
      place('Hoeren',92,417,325,282);place('Grammatik',545,440,374,235);
      place('Alltagsszenen',68,775,382,256);place('hangul-board',552,773,360,262);
      place('hangul-giyeok',675,895,61,75);
      place('Sternkugel',101,1137,312,301);place('Markt',558,1232,384,240);
      place('0',709,1150,40,52);place('3',752,1150,37,52);
      return {image:canvas.toDataURL('image/png').split(',')[1],log};
    },data);
    fs.writeFileSync(path.join(directory,'Lernen-HD.png'),Buffer.from(result.image,'base64'));
    fs.writeFileSync(path.join(directory,'resolution.json'),JSON.stringify({canvas:[2048,3072],frame:[1024,1536],objects:result.log},null,2));
  }finally{await browser.close();}
})().catch(err=>{console.error(err);process.exitCode=1;});
