// Node 22+. Hand plotted sprites, no source images. Run from the repository root.
import {writeFileSync} from 'node:fs';
import {deflateSync, crc32} from 'node:zlib';
const N=64, ink='1c1220', milk='fff3cc', gold='ffbf54', white='fffdeb';
let layers=[], pixels;
function layer(name){
  pixels=Array(N*N).fill(0);
  layers.push({name,pixels});
}
function dot(c,x,y){
  x=Math.round(x); y=Math.round(y);
  if(x>=0&&x<N&&y>=0&&y<N)pixels[y*N+x]=0xff000000+parseInt(c,16);
}
function box(c,x,y,w,h){
  for(let i=0;i<w;i++)for(let j=0;j<h;j++)dot(c,x+i,y+j);
}
function oval(c,x,y,w,h=w){
  for(let j=-h;j<=h;j++){
    const dx=Math.floor(w*Math.sqrt(1-j*j/(h*h)));
    box(c,x-dx,y+j,2*dx+1,1);
  }
}
function line(c,...a){
  for(let i=2;i<a.length;i+=2){
    const [x,y,u,v]=a.slice(i-2,i+2),n=Math.max(Math.abs(u-x),Math.abs(v-y),1);
    for(let j=0;j<=n;j++)dot(c,x+(u-x)*j/n,y+(v-y)*j/n);
  }
}
function poly(c,...a){
  for(let y=0;y<N;y++){
    const cuts=[];
    for(let i=0;i<a.length;i+=2){
      const [x1,y1,x2,y2]=a.concat(a).slice(i,i+4);
      if((y1>y)!=(y2>y))cuts.push(Math.round(x1+(y-y1)*(x2-x1)/(y2-y1)));
    }
    cuts.sort((x,y)=>x-y);
    for(let i=0;i<cuts.length;i+=2)box(c,cuts[i],y,cuts[i+1]-cuts[i]+1,1);
  }
  line(c,...a,...a.slice(0,2));
}
function star(x,y,c=milk){
  box(c,x-2,y,5,1);box(c,x,y-3,1,7);box(c,x-1,y-1,3,3);dot(white,x,y);
}
function u32(v){const b=Buffer.alloc(4);b.writeUInt32BE(v);return b}
function chunk(tag,data){
  const b=Buffer.concat([Buffer.from(tag),data]);
  return Buffer.concat([u32(data.length),b,u32(crc32(b))]);
}
const brass='db803c', rust='944238', shade='51253a', teal='188c8b', aqua='62fadc', blue='24405a';
function png(){
  const raw=Buffer.alloc(N*(4*N+1));
  for(let i=0;i<N*N;i++){
    const v=layers.reduce((v,l)=>l.pixels[i]||v,0);
    raw.writeUInt32BE(((v<<8)|(v>>>24))>>>0,4*i+1+Math.floor(i/N));
  }
  return Buffer.concat([Buffer.from('89504e470d0a1a0a','hex'),
    chunk('IHDR',Buffer.concat([u32(N),u32(N),Buffer.from([8,6,0,0,0])])),
    chunk('IDAT',deflateSync(raw)),chunk('IEND',Buffer.alloc(0))]);
}
function ring(x,y,r,c=teal){
  oval(ink,x,y,r);oval(brass,x,y,r-1);oval(gold,x,y-1,r-2);
  oval(ink,x,y,r-3);oval(c,x,y,r-4);
}
function gear(x,y,r,t){
  for(let j=0;j<8;j++){
    const a=(j+t/8)*Math.PI/4;
    const u=x+r*Math.cos(a),v=y+r*Math.sin(a);
    box(ink,u-3,v-3,7,7);box(brass,u-2,v-2,5,5);box(gold,u-2,v-2,5,2);
  }
  ring(x,y,r,shade);
  for(let j=0;j<4;j++){
    const a=(j+t/8)*Math.PI/2;
    line(gold,x,y,x+(r-3)*Math.cos(a),y+(r-3)*Math.sin(a));
  }
  ring(x,y,5,aqua);
}
function sky(){
  for(let i=0;i<8;i++)box([ink,'262039','313051','414168','79506b','be6261',brass,gold][i],0,i*8,64,8);
  oval(milk,48,17,10);star(9,9);star(27,6);
  for(let i=0;i<14;i++){
    const h=5+(i*7)%13;
    box(blue,i*5,64-h,5,h);box(blue,i*5,60-h,2,5);
    for(let j=0;j<h-2;j+=4)box(gold,i*5+1,66-h+j,2,2);
  }
}
function animal(cat,t){
  oval(ink,31,43,18,16);oval(rust,31,42,16,15);
  if(cat){line(ink,44,53,55,51,59,41,54,37,51,40);line(brass,44,54,56,52,60,41,54,36,51,39)}
  for(const x of [21,41]){
    const s=x<30?-1:1;
    poly(ink,x-10,24,x+10,24,x+10*s,6);
    poly(brass,x-7,23,x+7,23,x+8*s,11);
    oval(ink,x,57,7,3);oval(gold,x,56,6,2);
    oval(shade,x+5*s,42,5,10);oval(brass,x+5*s,41,4,8);
  }
  oval(ink,31,26,25,17);oval(brass,31,25,23,15);oval(gold,31,21,19,10);
  layer('Optics');
  for(const x of [20,42]){
    ring(x,26,11,blue);
    if(t!==3){oval(aqua,x+1,26,5,6);oval(ink,x+2,26,cat?1:3,4);box(white,x-2,22,3,3)}
    else box(aqua,x-5,26,11,1);
    if(cat)for(let j=0;j<2;j++)line(milk,x,33+j,x+(x<30?-16:16),32+j*5);
  }
  poly(ink,27,34,35,34,31,cat?38:41);poly(gold,29,35,33,35,31,38);
  gear(31,49,7,t);
}
function ship(t){
  poly(ink,16,31,2,17,6,31,2,42);oval(ink,34,29,28,15);
  oval(rust,34,28,26,13);oval(brass,34,25,24,10);oval(gold,34,23,21,7);
  for(let x=17;x<=51;x+=11)line(shade,x,18,x-3,25,x-2,34,x,39);
  line(milk,22,19,42,19);box(shade,10,30,49,3);
  for(let x=14;x<57;x+=6)box(aqua,x,30,3,1);
  line(ink,20,40,25,48,44,48,50,39);box(ink,23,45,24,7);box(brass,25,49,19,2);
  layer('Propeller');
  for(let x=26;x<45;x+=5)box(aqua,x,46,3,2);
  const dy=Math.round(6*Math.cos(t*Math.PI/4));line(gold,18,48-dy,21,48+dy);oval(rust,20,48,2);
}
function robot(t){
  for(const x of [21,43]){
    box(ink,x-6,46,13,14);box(brass,x-4,46,9,10);box(gold,x-5,55,11,3);
    ring(x+(x===21?-9:9),40,8,blue);
  }
  box(ink,16,30,33,22);box(rust,18,31,29,19);box(brass,20,33,25,15);
  line(ink,32,16,32,6,38,6);oval(t<4?aqua:milk,38,6,3);
  box(ink,10,12,45,20);box(gold,12,14,41,16);box(brass,12,18,41,12);
  box(ink,14,17,37,11);box(blue,16,19,33,7);
  layer('Pilot lights');
  for(const x of [23,41])box(aqua,x-2,21,5,t===4?1:4);
  gear(32,42,8,t);
}
function tower(t){
  box(ink,16,24,32,40);box(rust,19,24,26,40);
  poly(ink,11,27,32,1,53,27);poly(teal,16,25,32,7,48,25);
  poly(blue,32,7,32,25,48,25);box(gold,13,26,39,2);
  for(let i=22;i<44;i+=8)box(gold,i,54,4,10);
  ring(32,37,15,milk);layer('Clock hands');
  for(let j=0;j<12;j++)oval(rust,32+9*Math.cos(j*Math.PI/6),37+9*Math.sin(j*Math.PI/6),1);
  line(ink,27,32,32,37,32+8*Math.sin(t*Math.PI/4),37-8*Math.cos(t*Math.PI/4));
}
function lab(t){
  box(shade,0,0,64,64);
  for(let x=0;x<64;x+=8)box(ink,x,0,1,64);
  oval(ink,45,21,17);oval(blue,45,21,15);oval(milk,49,16,7);box(ink,44,5,2,33);box(ink,28,20,34,2);
  for(let x=3;x<23;x+=6){box(rust,x,7,5,20);box(gold,x,10,5,2);box(gold,x,23,5,2)}
  box(brass,0,27,25,3);box(ink,0,51,64,13);box(brass,0,52,64,2);
  layer('Elixirs');
  for(const [x,y,c] of [[13,45,gold],[33,40,aqua],[53,46,'fa6781']]){
    box(ink,x-4,y-14,9,13);box(milk,x-2,y-13,5,12);box(brass,x-4,y-15,9,3);
    oval(ink,x,y,9);oval(teal,x,y,7);oval(c,x,y+2,7,5);box(white,x-5,y-3,2,4);
    oval(c,x+2,y-17-t,1);
  }
}
const library={clockwork_owl:t=>animal(false,t), brass_airship:ship, mechanical_cat:t=>animal(true,t),
  steam_robot:robot,victorian_clock:tower,gearbox:t=>{gear(21,24,16,t);layer('Pinion');gear(45,44,10,-t)},alchemist_workshop:lab};
let id=-9400;
for(const [key,draw] of Object.entries(library)){
  const blobs=[],frames=[],times={createdAt:1797552000000,editedAt:1797552000000};
  let offset=0,thumb;
  for(let t=0;t<8;t++){
    layers=[];layer('Backdrop');
    if(['steam_robot','victorian_clock'].includes(key))sky();
    else if(key!=='alchemist_workshop')oval(shade,32,59,19,2);
    layer('Chassis');draw(t);
    if(!t){thumb=Buffer.alloc(N*N*4);for(let i=0;i<N*N;i++){const v=layers.reduce((v,l)=>l.pixels[i]||v,0);thumb.writeUInt32BE(((v<<8)|(v>>>24))>>>0,i*4)}writeFileSync('assets/images/atelier_'+key+'.png',png())}
    frames.push({id:t+1,stateId:1,name:'Tick '+(t+1),order:t,duration:125,...times,
      layers:layers.map(({name,pixels},order)=>{
        const bytes=Buffer.alloc(N*N*4);pixels.forEach((c,i)=>bytes.writeUInt32LE(c,i*4));
        blobs.push(bytes);
        const pixelsBlob={offset,byteLength:bytes.length};offset+=bytes.length;
        return {name,pixelsBlob,order,id:key+'-'+t+'-'+order,stableKey:key+'-'+order,
          layerId:t*3+order+1,isVisible:true,isLocked:false,opacity:1,effects:[]};
      })});
  }
  const manifest=Buffer.from(JSON.stringify({formatVersion:2,id:id--,name:key.replaceAll('_',' ').replace(/\b\w/g,c=>c.toUpperCase()),
    width:N,height:N,type:'pixelArt',states:[{id:1,name:'Clockwork',frameRate:8}],frames,
    selectedFrameId:1,selectedLayerId:3,thumbnailBlob:{offset,length:thumb.length},...times}));
  const len=Buffer.alloc(4);len.writeUInt32LE(manifest.length);
  writeFileSync('assets/data/'+key+'.pxv',Buffer.concat([Buffer.from('PXV\x02'),deflateSync(Buffer.concat([len,manifest,...blobs,thumb]))]));
}
