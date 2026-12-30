const fs=require('fs'),z=require('zlib'),{sin,cos,exp,hypot,pow}=Math;
function int(n){let b=Buffer.alloc(4);b.writeUInt32BE(n>>>0);return b}
function chunk(t,d){let b=Buffer.concat([Buffer.from(t),d]),c=-1;for(let v of b){c^=v;for(let i=8;i--; )c=c>>>1^(c&1?0xedb88320:0)}return Buffer.concat([int(d.length),b,int(~c)])}
for(let [n,count,bottom,colors] of [[16,7,327,'032122 005339 20a868'],[17,13,340,'350c22 831339 e64960'],[18,7,325,'a56f69 e7c6ae fff9ed'],[19,6,328,'62091b c40617 ff4234']]){
let pal=colors.split(' ').map(s=>Buffer.from(s,'hex')),buf=Buffer.alloc(3757*1675),balls=[];
for(let side of [-1,1]){
let a=[],L=0,w=0;
for(let i=0;i<=2000;i++){
let t=i/2000,u=1-t,x=466*u**3+3*(466+side*54)*u*u*t+3*(side<0?354:569)*u*t*t+(side<0?396:528)*t**3,y=bottom*u**3+3*bottom*u*u*t+3*277*u*t*t+(side<0?252:246)*t**3,k=n==17?1-.36*t:1-.56*t;
if(i){let ds=hypot(x-a[i-1].x,y-a[i-1].y);L+=ds;w+=ds/k}
a.push({x,y,w,k})}
for(let j=side<0?0:1;j<=count;j++){let p=a.find(v=>v.w>=w*(j/count));balls.push({...p,r:p.k*w/count*.502})}
}
balls.sort((a,b)=>a.r-b.r)
let mix=(a,b,t)=>a.map((v,i)=>v+(b[i]-v)*Math.max(0,Math.min(1,t)))
for(let Y=230;Y<364;Y++)for(let X=360;X<556;X++){
let near=balls.filter(b=>hypot(X-b.x,Y-b.y)<b.r*1.7+2);if(!near.length)continue;
let sum=[0,0,0,0];
for(let i=0;i<16;i++){
let x=X+(i%4+.5)/4,y=Y+((i>>2)+.5)/4,col=[68,20,28],alpha=0;
for(let b of near){
let u=(x-b.x)/b.r,v=(y-b.y)/b.r,d=hypot(u,v);
if(alpha<1)alpha=Math.max(alpha,.43*exp(-4*Math.max(0,hypot(u-.06,v-.21)-.77)**2));
if(d>1)continue;
alpha=1;let h=Math.sqrt(1-d*d),l=.72*h-.33*u-.63*v;
if(n==16)l+=.075*sin(17*v+4*sin(2*u+b.x)+b.y+3*h);
col=mix(mix([...pal[0]],pal[1],(l+.22)*1.6),pal[2],(l-.36)*1.65);
let g=(a,c,s,t)=>exp(-(((u-a)/s)**2+((v-c)/t)**2));
col=mix(col,n==18?[255,235,191]:[255,133,96],g(.26,.64,.46,.18)*.34);
col=mix(col,[205,180,255],exp(-((d-.85)**2)/.008)*(.15+.45*Math.max(0,-u)));
col=mix(col,pal[0],(d-.91)*9);
col=mix(col,[255,255,255],.42*g(-.32,-.44,.36,.25)+.85*g(-.34,-.45,.18,.135)+.85*g(-.04,-.58,.075,.07));
}
if(y<265 && x>397.5-.12*(y-252) && x<524+.12*(y-246))alpha=0;col=mix(col,[50,13,22],.52*Math.max(0,1-(y-(x<460?250:244))/21));col.forEach((v,k)=>sum[k]+=v*alpha);sum[3]+=alpha}
if(sum[3])buf.set([...sum.slice(0,3).map(v=>Math.round(v/sum[3])),Math.round(sum[3]*255/16)],Y*3757+1+X*4)
}
fs.writeFileSync('jewel'+n+'.png',Buffer.concat([Buffer.from('89504e470d0a1a0a','hex'),chunk('IHDR',Buffer.concat([int(939),int(1675),Buffer.from([8,6,0,0,0])])),chunk('IDAT',z.deflateSync(buf)),chunk('IEND',Buffer.alloc(0))]))
}


