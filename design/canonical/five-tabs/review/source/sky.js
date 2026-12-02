// Vectors are in camera coordinates: +x right, +y up, +z toward the reader.
const dot=(a,b)=>a[0]*b[0]+a[1]*b[1]+a[2]*b[2];
const cross=(a,b)=>[a[1]*b[2]-a[2]*b[1],a[2]*b[0]-a[0]*b[2],a[0]*b[1]-a[1]*b[0]];
const normalize=v=>{const n=Math.hypot(...v);return v.map(x=>x/n)};
const identity=[0,0,0,1], front=[0,0,1], pi=Math.PI;
const limit=(v,a,b)=>Math.max(a,Math.min(v,b));
function product(a,b){
  const c=cross(a,b);
  return normalize([c[0]+a[3]*b[0]+b[3]*a[0],c[1]+a[3]*b[1]+b[3]*a[1],
    c[2]+a[3]*b[2]+b[3]*a[2],a[3]*b[3]-dot(a,b)]);
}
function between(a,b){
  const d=limit(dot(a,b),-1,1);
  if(d<-.999999){const axis=normalize(cross(a,Math.abs(a[0])<.9?[1,0,0]:[0,1,0]));return [...axis,0];}
  return normalize([...cross(a,b),1+d]);
}
const conjugate=q=>[-q[0],-q[1],-q[2],q[3]];
function rotate(q,v){const t=cross(q,v).map(x=>2*x),s=cross(q,t);return v.map((x,i)=>x+q[3]*t[i]+s[i]);}
function matrix(q){return [...rotate(q,[1,0,0]),...rotate(q,[0,1,0]),...rotate(q,front)];}
const globeProjection=[453.4/887,358.6/887,275/887,278.3/887];

const fragmentShader=`
precision highp float;
varying vec2 sheet;
uniform sampler2D ratioMap,lightMap,inkMap;
uniform mat3 toLocal;
uniform vec3 focus;
uniform vec4 ellipse;
vec3 linearize(vec3 s){return mix(s/12.92,pow((s+.055)/1.055,vec3(2.4)),step(vec3(.04045),s));}
vec3 encode(vec3 s){s=max(s,vec3(0));return mix(12.92*s,1.055*pow(s,vec3(1./2.4))-.055,step(vec3(.0031308),s));}
void main(){
  vec2 p=(sheet-ellipse.xy)/ellipse.zw;p.y=-p.y;float rr=dot(p,p);
  if(rr>=1.){gl_FragColor=vec4(0.);return;}
  vec3 n=vec3(p,sqrt(max(0.,1.-rr)));
  vec3 d=normalize(toLocal*n);
  vec2 uv=vec2(fract(atan(d.x,d.z)/6.28318530718+.5),.5-asin(clamp(d.y,-1.,1.))/3.14159265359);
  vec3 material=exp2(texture2D(ratioMap,uv).rgb*8.-3.);
  vec3 lacquer=linearize(texture2D(lightMap,sheet).rgb)*material;
  vec3 ink=texture2D(inkMap,uv).rgb;
  float nearCluster=smoothstep(.945,.982,dot(d,focus));
  float depth=.08+.20*n.z+.72*nearCluster;
  float a=max(ink.r*(.42+.53*nearCluster),max(ink.g,ink.b))*depth;
  vec3 gold=mix(vec3(.76,.43,.13),vec3(1.,.89,.59),max(ink.g,ink.b));
  vec3 outColor=mix(lacquer,gold,a);
  gl_FragColor=vec4(encode(outColor),1.-smoothstep(.988,1.,rr));
}`;

function glRenderer(canvas,images){
  const gl=canvas.getContext('webgl',{alpha:true,antialias:false,premultipliedAlpha:false,depth:false,stencil:false});
  if(!gl)throw Error('WebGL unavailable');
  const program=gl.createProgram();
  for(const [type,code] of [[gl.VERTEX_SHADER,'attribute vec2 pos;varying vec2 sheet;void main(){gl_Position=vec4(pos,0.,1.);sheet=vec2(.5+pos.x*.5,.5-pos.y*.5);}'],[gl.FRAGMENT_SHADER,fragmentShader]]){
    const s=gl.createShader(type);gl.shaderSource(s,code);gl.compileShader(s);
    if(!gl.getShaderParameter(s,gl.COMPILE_STATUS))throw Error(gl.getShaderInfoLog(s));
    gl.attachShader(program,s);
  }
  gl.linkProgram(program);
  if(!gl.getProgramParameter(program,gl.LINK_STATUS))throw Error(gl.getProgramInfoLog(program));
  gl.useProgram(program);
  const buf=gl.createBuffer();gl.bindBuffer(gl.ARRAY_BUFFER,buf);
  gl.bufferData(gl.ARRAY_BUFFER,new Float32Array([-1,-1,1,-1,-1,1,-1,1,1,-1,1,1]),gl.STATIC_DRAW);
  const a=gl.getAttribLocation(program,'pos');gl.enableVertexAttribArray(a);gl.vertexAttribPointer(a,2,gl.FLOAT,false,0,0);
  gl.pixelStorei(gl.UNPACK_COLORSPACE_CONVERSION_WEBGL,gl.NONE);
  for(const [i,name] of ['ratioMap','lightMap','inkMap'].entries()){
    const tex=gl.createTexture();gl.activeTexture(gl.TEXTURE0+i);gl.bindTexture(gl.TEXTURE_2D,tex);
    for(const axis of [gl.TEXTURE_WRAP_S,gl.TEXTURE_WRAP_T])gl.texParameteri(gl.TEXTURE_2D,axis,gl.CLAMP_TO_EDGE);
    for(const filter of [gl.TEXTURE_MAG_FILTER,gl.TEXTURE_MIN_FILTER])gl.texParameteri(gl.TEXTURE_2D,filter,gl.LINEAR);
    gl.texImage2D(gl.TEXTURE_2D,0,gl.RGB,gl.RGB,gl.UNSIGNED_BYTE,images[i]);
    gl.uniform1i(gl.getUniformLocation(program,name),i);
  }
  const orient=gl.getUniformLocation(program,'toLocal'),focus=gl.getUniformLocation(program,'focus');
  gl.uniform4fv(gl.getUniformLocation(program,'ellipse'),globeProjection);
  return (q,c)=>{
    const size=Math.max(2,Math.min(800,Math.round(canvas.clientWidth*Math.min(devicePixelRatio,2.4))));
    if(canvas.width!==size){canvas.width=canvas.height=size;}
    gl.viewport(0,0,size,size);gl.uniformMatrix3fv(orient,false,matrix(conjugate(q)));
    gl.uniform3fv(focus,c);gl.drawArrays(gl.TRIANGLES,0,6);
  };
}

function softwareRenderer(canvas,images){
  const ctx=canvas.getContext('2d');
  const maps=images.map(img=>{
    const c=document.createElement('canvas');c.width=img.naturalWidth;c.height=img.naturalHeight;
    const g=c.getContext('2d',{willReadFrequently:true});g.drawImage(img,0,0);
    return {w:c.width,h:c.height,p:g.getImageData(0,0,c.width,c.height).data};
  });
  const linear=Array.from({length:256},(_,i)=>i/255<=.04045?i/255/12.92:((i/255+.055)/1.055)**2.4);
  const ratio=Array.from({length:256},(_,i)=>2**(i/255*8-3));
  const output=Array.from({length:4097},(_,i)=>Math.round(255*(i/4096<=.0031308?12.92*i/4096:1.055*(i/4096)**(1/2.4)-.055)));
  const [m,l,s]=maps;
  let geometry=[],frame;
  function resize(size){
    canvas.width=canvas.height=size;frame=ctx.createImageData(size,size);geometry=[];
    for(let y=0;y<size;y++)for(let x=0;x<size;x++){
      const u=(x+.5)/size,v=(y+.5)/size;
      const nx=(u-globeProjection[0])/globeProjection[2],ny=(globeProjection[1]-v)/globeProjection[3],r=nx*nx+ny*ny;
      if(r>=1)continue;
      const lp=(Math.floor(v*l.h)*l.w+Math.floor(u*l.w))*4;
      const i=4*(y*size+x);
      geometry.push([nx,ny,Math.sqrt(1-r),i,linear[l.p[lp]],linear[l.p[lp+1]],linear[l.p[lp+2]]]);
      frame.data[i+3]=255*Math.min(1,(1-r)/.012);
    }
  }
  return (q,c)=>{
    const size=Math.max(2,Math.min(400,Math.round(canvas.clientWidth*1.35)));
    if(canvas.width!==size||!frame)resize(size);
    const a=matrix(conjugate(q)),pixel=frame.data;
    for(const p of geometry){
      const [x,y,z,i]=p;
      const nx=a[0]*x+a[3]*y+a[6]*z,ny=a[1]*x+a[4]*y+a[7]*z,nz=a[2]*x+a[5]*y+a[8]*z;
      const u=(Math.atan2(nx,nz)/(2*pi)+1.5)%1,v=.5-Math.asin(limit(ny,-1,1))/pi;
      const mi=(Math.min(m.h-1,Math.floor(v*m.h))*m.w+Math.floor(u*m.w))*4;
      const si=(Math.min(s.h-1,Math.floor(v*s.h))*s.w+Math.floor(u*s.w))*4;
      const near=limit((nx*c[0]+ny*c[1]+nz*c[2]-.945)/.037,0,1);
      const star=Math.max(s.p[si+1],s.p[si+2])/255;
      const alpha=Math.max(s.p[si]/255*(.42+.53*near),star)*(.08+.20*z+.72*near);
      for(let j=0;j<3;j++){
        const gold=[.76,.43,.13][j]+[.24,.46,.46][j]*star;
        const val=p[4+j]*ratio[m.p[mi+j]]*(1-alpha)+gold*alpha;
        pixel[i+j]=output[limit(Math.round(val*4096),0,4096)];
      }
    }
    ctx.putImageData(frame,0,0);
  };
}
