const bundle=JSON.parse(document.getElementById('payload').textContent);
document.getElementById('payload').remove();
const {images:art,groups,topics}=bundle;
const $=s=>document.querySelector(s),all=s=>[...document.querySelectorAll(s)];
const stage=$('.instrument'),area=$('.stage-area'),page=$('.page'),hub=$('.hub');
let orientation=identity.slice(),unit=0,gesture=null,draw=null,pending=false,indexOpen=false;
let focused=groups[0].center;
const picture=(key)=>'data:image/'+art[key].type+';base64,'+art[key].data;
const picSources=new Map();
function url(key){if(!picSources.has(key))picSources.set(key,picture(key));return picSources.get(key);}
function drawArt(el){
  if(!el.dataset.art||!el.firstElementChild||!el.clientHeight||!el.clientWidth)return;
  const [w,h,l,t,r,b]=art[el.dataset.art].size;
  const scale=Math.min(el.clientWidth/(r-l),el.clientHeight/(b-t)),img=el.firstElementChild;
  img.style.width=w*scale+'px';img.style.height=h*scale+'px';
  img.style.left=(el.clientWidth-scale*(r-l))*.5-l*scale+'px';
  img.style.top=(el.clientHeight-scale*(b-t))*.5-t*scale+'px';
}
const opticalObserver=new ResizeObserver(entries=>entries.forEach(({target})=>drawArt(target)));
function setArt(el,key){
  el.dataset.art=key;
  let img=el.firstElementChild;
  if(!img){img=new Image();img.draggable=false;img.alt='';el.append(img);opticalObserver.observe(el);}
  img.src=url(key);drawArt(el);
}
function number(el,n){
  for(const old of el.children)opticalObserver.unobserve(old);
  el.replaceChildren();
  for(const d of n){
    const node=document.createElement('span');node.className='art';
    const b=art['digit-'+d].size;
    node.style.setProperty('--w',((b[4]-b[2])/(b[5]-b[3])*(el.id==='topicDigits'?17:18))+'px');
    el.append(node);setArt(node,'digit-'+d);
  }
}
all('[data-art]').forEach(el=>setArt(el,el.dataset.art));
all('[data-number]').forEach(el=>number(el,el.dataset.number));
$('#hubArt').src=url('hub');$('.paper').src=url('paper');
$('.phone').style.backgroundImage='url('+url('bg')+')';
$('#instrumentBase').src=url('studio');$('#brass').src=url('brass');
for(let i=1;i<=topics.length;i++){
  const b=document.createElement('button');const n=String(i).padStart(2,'0');
  b.setAttribute('aria-label',n+' · '+topics[i-1]);b.dataset.unit=i;
  for(const asset of ['picture-'+n,'label-'+n]){
    const el=document.createElement('span');el.className='art';b.append(el);setArt(el,asset);
  }
  b.addEventListener('click',()=>{toggleIndex(false);jump(i);stage.focus({preventScroll:true});});
  $('.index').append(b);
}
function updateUnit(i){
  if(i===unit)return;
  unit=i;const n=String(i).padStart(2,'0');
  number($('#topicDigits'),n);setArt($('.title-art'),art['hero-'+n]?'hero-'+n:'label-'+n);
  setArt($('.scene-art'),'picture-'+n);$('#spoken').textContent=n+' · '+topics[i-1];
  $('.topic').setAttribute('aria-label',$('#spoken').textContent);
  $('.previous').disabled=i===1;$('.next').disabled=i===topics.length;
  for(const b of $('.index').children)b.setAttribute('aria-current',String(+b.dataset.unit===i));
  page.dataset.unit=n;
}
function refresh(){
  const loc=rotate(conjugate(orientation),front);
  const angle=Math.acos(limit(loc[2],-1,1));
  updateUnit(limit(1+Math.round(angle*(topics.length-1)/pi),1,topics.length));
  let best=-Infinity;
  for(const group of groups){if(group.unit===unit){const w=dot(group.center,loc);if(w>best){best=w;focused=group.center;}}}
  if(!pending){
    pending=true;requestAnimationFrame(()=>{
      pending=false;if(page.hidden||indexOpen||!draw)return;
      draw(orientation,focused);stage.dataset.orientation=orientation.map(v=>v.toFixed(5)).join(',');
    });
  }
}
function jump(next){
  next=limit(next,1,topics.length);
  const loc=rotate(conjugate(orientation),front),phi=Math.atan2(loc[1],loc[0]);
  // Select an actual constellation, preserving the explored side of the atlas.
  let target=groups.filter(g=>g.unit===next).reduce((a,b)=>{
    const bearing=v=>v.center[0]*Math.cos(phi)+v.center[1]*Math.sin(phi);
    return bearing(a)>bearing(b)?a:b;
  }).center;
  orientation=product(between(rotate(orientation,target),front),orientation);refresh();
}
function toggleIndex(open){
  indexOpen=open;$('.index').hidden=!open;
  for(const sel of ['.stage-area','.topic','.step-controls'])$(sel).hidden=open;
  $('.themen').setAttribute('aria-expanded',String(open));
  $('.themen').setAttribute('aria-label',open?'Zur Sternkugel':'Themenübersicht öffnen');
  if(!open){sizeScene();refresh();}
}
function navigate(){
  const inPath=location.hash==='#lernpfad';
  hub.hidden=inPath;page.hidden=!inPath;gesture=null;
  if(!inPath)toggleIndex(false);
  sizeScene();refresh();
}
$('.enter').onclick=()=>{location.hash='lernpfad';};
$('.book-home').onclick=$('.back').onclick=()=>{if(indexOpen){toggleIndex(false);return;}location.hash='lernen';};
$('.themen').onclick=()=>toggleIndex(!indexOpen);
$('.previous').onclick=()=>jump(unit-1);$('.next').onclick=()=>jump(unit+1);
window.addEventListener('hashchange',navigate);
// Chromium can suppress the synthesized click immediately after a continuous drag.
// Accept a stationary touch release on a navigation button exactly once.
const buttonsRoot=$('.phone');
const taps=new Map(),handled=new WeakMap();
buttonsRoot.addEventListener('pointerdown',e=>{
  const button=e.target.closest('button');
  if(e.pointerType==='touch'&&e.isPrimary&&button&&!button.disabled)
    taps.set(e.pointerId,{button,x:e.clientX,y:e.clientY});
});
buttonsRoot.addEventListener('pointercancel',e=>taps.delete(e.pointerId));
buttonsRoot.addEventListener('pointerup',e=>{
  const hit=taps.get(e.pointerId);taps.delete(e.pointerId);
  if(!hit||hit.button.disabled||Math.hypot(e.clientX-hit.x,e.clientY-hit.y)>9)return;
  if(!hit.button.contains(document.elementFromPoint(e.clientX,e.clientY)))return;
  handled.set(hit.button,performance.now());
  hit.button.click();
});
buttonsRoot.addEventListener('click',e=>{
  const button=e.target.closest('button');
  if(e.isTrusted&&e.detail>0&&e.sourceCapabilities?.firesTouchEvents!==false&&
     performance.now()-(handled.get(button)??-Infinity)<500){
    e.preventDefault();e.stopImmediatePropagation();
  }
},true);
function trackball(clientX,clientY){
  const rect=stage.getBoundingClientRect();
  const x=((clientX-rect.x)/rect.width-globeProjection[0])/globeProjection[2];
  const y=(globeProjection[1]-(clientY-rect.y)/rect.height)/globeProjection[3];
  const d=x*x+y*y;
  return normalize([x,y,d<.5?Math.sqrt(1-d):.5/Math.sqrt(d)]);
}
function follow(e){
  if(gesture?.id!==e.pointerId)return;
  orientation=product(between(gesture.start,trackball(e.clientX,e.clientY)),gesture.base);refresh();
}
stage.addEventListener('pointerdown',e=>{
  if(!e.isPrimary||gesture||(e.pointerType==='mouse'&&e.button!==0))return;
  gesture={id:e.pointerId,start:trackball(e.clientX,e.clientY),base:orientation.slice()};
  stage.setPointerCapture(e.pointerId);stage.focus({preventScroll:true});
});
stage.addEventListener('pointermove',follow);
stage.addEventListener('pointerup',e=>{
  if(gesture?.id!==e.pointerId)return;
  follow(e);gesture=null;if(stage.hasPointerCapture(e.pointerId))stage.releasePointerCapture(e.pointerId);
});
for(const name of ['pointercancel','lostpointercapture'])stage.addEventListener(name,e=>{if(gesture?.id===e.pointerId)gesture=null;});
stage.addEventListener('keydown',e=>{
  const options={ArrowRight:unit+1,ArrowUp:unit+1,ArrowDown:unit-1,ArrowLeft:unit-1,Home:1,End:topics.length};
  if(Object.hasOwn(options,e.key)){e.preventDefault();jump(options[e.key]);}
});
function sizeScene(){
  if(!hub.hidden){const box=hub.getBoundingClientRect();const w=Math.min(box.width,box.height*420/850);
    $('.hubFrame').style.cssText='width:'+w+'px;height:'+(w*850/420)+'px';}
  if(!page.hidden&&!indexOpen){
    const b=area.getBoundingClientRect(),size=Math.floor(Math.min(b.width,b.height));
    stage.style.width=stage.style.height=size+'px';
    refresh();
  }
}
new ResizeObserver(sizeScene).observe($('.phone'));new ResizeObserver(sizeScene).observe(area);
function load(key){return new Promise((ok,fail)=>{const img=new Image();img.onload=()=>ok(img);img.onerror=fail;img.src=url(key);});}
async function setup(){
  const maps=await Promise.all(['ratio','light','sky'].map(load));
  const old=stage.querySelector('canvas');
  function fallback(){
    const canvas=document.createElement('canvas');canvas.setAttribute('aria-hidden','true');
    stage.querySelector('canvas').replaceWith(canvas);draw=softwareRenderer(canvas,maps);stage.dataset.renderer='canvas';refresh();
  }
  try{
    draw=glRenderer(old,maps);stage.dataset.renderer='webgl';
    old.addEventListener('webglcontextlost',e=>{e.preventDefault();fallback();},{once:true});
  }catch{fallback();}
  refresh();
}
navigate();setup();
