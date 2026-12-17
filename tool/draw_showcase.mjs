// Run with Node 22+ from the repository root. No input images or dependencies.
// Hand-authored pixel coordinates. Each sheet is painted back to front.
import {writeFileSync} from 'node:fs';
import {deflateSync, crc32} from 'node:zlib';
const N=96, ink='20132e', milk='fff3cc', gold='ffcb44', white='fffdeb';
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
function png(scale){
  const w=N*scale, raw=Buffer.alloc(w*(3*w+1));
  for(let y=0;y<w;y++)for(let x=0;x<w;x++){
    const i=Math.floor(y/scale)*N+Math.floor(x/scale);
    const v=layers.reduce((v,l)=>l.pixels[i]||v,0);
    raw.writeUIntBE(v&0xffffff,y*(3*w+1)+1+x*3,3);
  }
  return Buffer.concat([Buffer.from('89504e470d0a1a0a','hex'),
    chunk('IHDR',Buffer.concat([u32(w),u32(w),Buffer.from([8,2,0,0,0])])),
    chunk('IDAT',deflateSync(raw)),chunk('IEND',Buffer.alloc(0))]);
}
function save(key,name,id){
  const times={createdAt:Date.UTC(2026,11,17),editedAt:Date.UTC(2026,11,17)};
  const project={id,name,width:N,height:N,type:'pixelArt',states:[{id:1,name:'Idle',frameRate:10}],
    frames:[{id:1,stateId:1,name:'Frame 1',order:0,duration:100,...times,
      layers:layers.map((l,order)=>({...l,order,id:key+'-'+order,stableKey:key+'-'+order,
        layerId:order+1,isVisible:true,isLocked:false,opacity:1,effects:[]}))}],
    selectedFrameId:1,selectedLayerId:3,thumbnail:[...png(1)],...times};
  writeFileSync('assets/data/'+key+'.pxv',JSON.stringify(project));
  writeFileSync('docs/picell-showcase/'+key+'.png',png(4));
  layers=[];
}

// Pencil Scout
layer('Bamboo glade');
box('55dcc8',0,0,N,N);oval('b3f5b6',44,29,37,36);
for(const x of [-4,9,65,88]){
  box('159f95',x,0,6,96);box('28c4a4',x,0,2,96);
  for(let y=10+x%7;y<N;y+=22){
    box('057170',x-1,y,8,2);box('89e681',x,y,6,1);
    poly('08897a',x+3,y,x+11,y-9,x+19,y-10,x+14,y-4);
    poly('ccfb65',x+3,y,x-3,y-7,x-10,y-8,x-5,y-3);
  }
}
for(const [x,y] of [[5,35],[26,7],[54,10],[71,32],[91,53],[5,68]])star(x,y);
layer('Jacket and neckerchief');
oval(ink,39,94,29,29);oval('14635e',39,93,26,26);oval('219e78',34,94,21,25);
poly(ink,26,72,10,64,0,65,8,72,1,77,17,77,29,82);
poly(gold,25,74,9,66,4,66,11,72,6,75,17,75,28,80);
poly(ink,13,59,61,61,59,76,40,87,18,78);
poly('e47419',15,62,59,62,57,75,40,84,20,77);
poly(gold,15,63,59,64,55,73,40,81,18,72);
line(milk,19,71,40,78,55,72);
box(ink,37,87,3,9);box(gold,41,89,3,3);
layer('Red panda');
for(const s of [-1,1]){
  const ear=(c,...a)=>poly(c,...a.map((v,i)=>i%2?v:38+s*v));
  ear(ink,8,23,22,11,29,10,32,15,31,38,22,44);
  ear(milk,10,24,22,14,28,12,30,17,29,37,21,41);
  ear('ad3531',14,26,26,17,27,32,22,39);
  ear('652239',18,29,25,21,24,35);
}
oval(ink,38,46,31,28);oval(ink,38,54,34,21);
oval('bf3926',38,46,29,26);oval('bf3926',38,53,32,20);
oval('fa6324',38,43,28,23);oval('ff902d',37,32,22,11);
oval('fa6324',38,38,24,12);
for(const s of [-1,1]){
  const cheek=(c,...a)=>poly(c,...a.map((v,i)=>i%2?v:38+s*v));
  cheek('ffcb8c',4,55,17,48,29,45,32,51,29,52,32,54,30,59,33,62,22,67,7,71);
  cheek(milk,1,57,16,49,25,47,31,51,26,52,31,54,26,56,30,57,20,63,8,68);
  cheek('963235',10,46,18,40,22,45,16,59,16,53);
  oval(milk,38+s*15,35,5,3);
  const x=38+s*13;
  oval(ink,x,46,5,7);oval('72303a',x,49,3,2);
  box(white,x-2,41,3,4);dot(white,x+2,46);
  box('ff9274',38+s*22-3,54,6,2);
}
oval(milk,38,59,14,12);poly(ink,30,58,46,58,43,64,40,66,36,66,33,64);oval('ff6470',38,63,4,2);
oval(milk,33,56,5,4);oval(milk,43,56,5,4);
poly(ink,34,52,42,52,42,54,38,57,34,54);box('b46b5f',35,53,3,1);
layer('Pencil and paws');
poly(ink,58,91,79,22,91,6,94,26,74,96,58,96);
poly('ffc37c',60,90,81,22,90,11,92,26,72,95);
poly(ink,86,16,91,8,92,19);
poly('df651b',60,90,81,23,84,27,87,25,89,29,92,27,72,94);
poly(gold,60,90,81,23,84,27,87,25,67,93);
line(white,81,26,63,84);poly('8a86ab',60,88,73,92,72,95,59,91);
line(milk,60,89,71,92);
for(const [x,y] of [[73,73],[23,95]]){
  oval(ink,x,y,10,10);oval('693040',x,y,8,8);
  oval('96413a',x-1,y-3,7,4);
  for(const j of [-4,1,6])line(ink,x+j,y-6,x+j-2,y-2);
}
save('pencil_scout','Pencil Scout',-9151);

// Ember Koi
layer('Moonlit pool');
box('100e35',0,0,N,N);
for(const [x,y,w,h] of [[44,48,51,40],[45,48,45,33],[44,49,38,25],[45,49,26,16]]){
  oval('342265',x,y,w,h);oval('20164c',x-2,y,w-2,h-2);
  oval('160f3a',x-1,y,w-4,h-5);
}
for(const [x,y,w] of [[7,14,10],[20,7,7],[49,49,9],[92,64,13],[80,75,8],[9,88,12],[27,92,6]]){
  oval('062039',x,y+2,w,Math.ceil(w*.5));
  oval('067282',x,y,w,Math.ceil(w*.5));
  oval('23a59a',x,y-1,w-1,Math.floor(w*.4));
  poly('16123a',x,y,x+w,y,x+w,y+3);
  line('9ede83',x-w+2,y-2,x,y-4,x+4,y-3);
}
for(const [x,y] of [[2,37],[4,62],[36,8],[74,48],[57,84],[27,76],[68,5],[90,35],[47,59]]){
  box('6a366e',x-2,y,7,1);box('b95662',x,y,3,1);dot(gold,x+1,y);
}
layer('Silk fins');
const lava='e23619',sun='ff9416',hot='fff981',red='a8172f';
poly(red,38,28,25,23,11,28,2,41,6,27,17,18,30,17,44,22);
poly(sun,41,23,27,19,14,22,4,34,12,23,21,17,33,18);
line(hot,4,34,10,25,18,19,27,17,34,19);
poly(lava,52,30,62,42,59,54,51,61,55,52,50,55,53,45,44,40);
poly(gold,54,34,61,42,58,52,53,58,57,47);
line(hot,58,38,61,43,58,52,53,58);
poly(lava,38,70,55,61,63,45,74,38,89,41,76,45,69,56,78,50,91,49,79,57,65,69,48,72);
poly(sun,41,70,57,62,67,45,75,40,87,41,75,43,67,55,57,65);
poly(gold,46,70,60,66,75,54,88,50,79,55,67,66,57,70);
line(hot,50,65,56,61,63,47,71,40,78,38,88,41);
poly(red,39,68,55,70,70,78,89,80,77,85,62,84,46,73);
poly(sun,44,70,60,74,70,80,88,80,75,84,62,81);
line(hot,47,71,66,81,77,83,89,80);
layer('Koi');
const body=[46,72,30,71,18,64,12,55,11,44,15,34,25,24,40,16,54,13,65,13,75,17,74,23,66,31,51,37,37,41,29,48,27,56,31,63,40,68,50,69];
poly('ffb322',...body);line(milk,...body);
poly(lava,41,70,27,68,17,60,13,51,14,40,20,31,35,20,50,15,61,19,53,33,34,39,25,49,24,56,30,65);
poly(red,18,59,14,51,16,40,21,33,33,25,40,25,23,41,20,53,23,61);
poly(milk,43,17,55,13,65,14,74,17,72,23,66,30,50,36,43,36,48,29);
poly('ffb562',47,34,60,30,73,21,66,30,50,36);
poly('ff4320',43,17,54,14,61,15,55,19,50,19,48,23,44,22);
oval(lava,60,23,5,5);oval(ink,61,23,4,4);box(white,60,20,2,3);dot(gold,63,24);
line('a33132',70,22,74,20);
line('e87642',49,23,51,28,55,30);
for(const [x,y] of [[38,21],[32,24],[26,28],[34,30],[40,26],[42,32],[29,34],[23,38],[18,43],[19,50],[21,56],[26,61],[34,66]]){
  line(sun,x,y-2,x-2,y,x-1,y+3,x+3,y+3);
  line(hot,x-1,y+2,x+2,y+3);
}
poly(sun,39,35,45,38,42,48,34,56,36,48,31,51,34,41);
line(hot,44,37,43,45,34,56);line(milk,41,37,38,45,32,50);
line(gold,72,21,83,15,88,17,90,22,87,26);
line(hot,71,23,80,22,85,26,85,31,81,33);
layer('Lotus and lights');
for(const [x,y] of [[13,83],[81,69],[49,51]]){
  for(const s of [-1,1]){
    poly('ec3871',x,y,x+9*s,y-5,x+6*s,y,x,y+1);
    poly('ff8265',x,y,x+5*s,y-8,x+5*s,y-2);
  }
  poly(gold,x-3,y-3,x,y-10,x+3,y-3,x,y);
  oval(hot,x,y-2,3,1);box('ff7259',x-4,y+3,8,1);box(gold,x-2,y+5,4,1);
}
for(const [x,y] of [[8,49],[23,12],[41,11],[70,32],[63,56],[32,78],[56,89],[5,70],[79,9],[89,44]])star(x,y,hot);
save('ember_koi','Ember Koi',-9152);

// Neon Noodles
layer('Rain and reflections');
box('161441',0,0,N,N);
for(let x=0;x<96;x+=9){
  box('282762',x,x*7%20,8,74);
  for(let y=12+x%7;y<77;y+=8){
    box('3446a2',x+1,y,6,5);box('49bceb',x+2,y,2,4);
    if(y%3===0)box('f967aa',x+5,y,2,3);
  }
}
for(let i=0;i<55;i++)line('5984ed',i*23%96,i*37%76,i*23%96-1,i*37%76+4);
box('2b2164',0,79,96,17);
for(let i=0;i<94;i++){
  const x=i*37%96,y=80+i*29%16;
  box(['533787','375bce','1291db','19174c'][i%4],x,y,i%10+1,1);
}
for(const x of [15,76]){
  for(let j=0;j<7;j++)box(j%2?gold:'ff517d',x+j*7%9-5,81+2*j,14-j,1);
}
layer('Night counter');
const rose='fa2867', plum='5e204b', neon='ff68cd', peach='ff9864';
box(ink,9,20,78,61);box(plum,13,24,70,51);
box('371637',17,31,62,32);
for(const x of [11,79]){
  box('a23844',x,26,6,51);box(peach,x,27,1,49);
  for(let y=31;y<77;y+=8)box(plum,x+2,y,3,1);
}
for(const y of [46,55]){
  for(let i=0;i<3;i++){
    const x=18+i*5;
    box('e96353',x,y-5,4,5);box(gold,x+1,y-6,2,2);box(milk,x,y-3,3,2);
  }
  box('9f3246',16,y,18,2);box(peach,16,y,18,1);
}
box('b95548',64,51,11,9);
for(let x=65;x<76;x+=3)line(gold,x,53,x+(x-69)*.6,43);
box('fa9963',7,61,82,4);box(milk,7,61,82,1);
box('a72a47',10,65,76,3);
for(let x=15;x<80;x+=5)box('73203f',x,68,3,10);
for(const x of [22,47,72]){
  box(ink,x-6,74,3,11);box(ink,x+4,74,3,11);box('a24c76',x-5,80,10,1);
  oval(ink,x,74,10,4);oval('b12350',x,73,9,3);oval(rose,x,72,9,2);box('ff8391',x-6,71,10,1);
}
layer('Cat chef and ramen');
poly(ink,32,47,33,29,43,35,53,35,63,28,64,48);
poly(milk,34,46,35,32,44,37,53,37,61,31,62,47);
for(const x of [37,59])poly('ff947c',x-1,41,x,34,x+(x===37?5:-5),39);
oval(ink,48,56,13,10);oval('50b5d3',48,55,11,8);
oval(ink,48,45,17,11);oval(milk,48,45,16,10);
poly('f28d40',41,36,48,35,46,40,44,38,43,41);
for(const x of [40,55]){
  line(ink,x-3,45,x-1,43,x+1,43,x+3,45);box('ff9f86',x-3,47,5,2);
}
line(ink,44,49,46,50,48,48,50,50,52,49);box('bc4146',47,47,3,1);
for(const s of [-1,1]){
  line(ink,48+13*s,47,48+19*s,46);
  line(ink,48+13*s,49,48+18*s,50);
  oval(ink,48+12*s,58,5,4);oval(milk,48+12*s,58,4,3);
}
poly('d5334e',37,56,59,56,54,64,42,64);
box(milk,39,59,19,2);oval(milk,48,56,11,3);oval('ec6626',48,56,9,2);
line(gold,41,56,44,55,46,57,49,55,51,56);
oval(white,53,55,3,2);oval(gold,53,55,1);
line('ae512e',38,57,31,48);line('ae512e',40,56,35,48);
layer('Lanterns and awning');
poly(ink,3,23,16,6,79,6,92,23,92,27,3,27);
poly('433072',5,22,17,8,78,8,90,22);
for(let x=18;x<80;x+=6){
  const end=x+Math.round((x-48)/3);
  line('17163b',x,9,end,22);line('80539e',x+1,9,end+1,22);
}
box(rose,15,6,66,3);box(neon,15,6,66,1);
box(rose,3,21,90,4);box('ffabd0',3,22,90,1);
for(let x=13;x<78;x+=14){
  box('ad1641',x,25,13,8);poly('f73558',x,26,x+12,26,x+9,32,x,32);
  box(peach,x,31,12,1);
}
for(const x of [13,82]){
  box(ink,x-4,25,9,21);box(gold,x-1,44,3,5);
  oval('c52049',x,36,8,9);oval('ff622c',x,36,7,8);oval(gold,x,36,6,7);oval('fff697',x,36,4,6);
  for(let y=30;y<=42;y+=3)box('fc8128',x-6,y,13,1);
  box(milk,x-3,33,2,6);
}
// Lit bowl sign.
box(ink,34,1,28,19);box(neon,35,2,26,17);box('32184e',36,3,24,15);
poly('50f9ed',40,11,56,11,52,15,44,15);
box(white,41,11,15,1);
for(const x of [44,48,52])line('ff9ee0',x,9,x-1,7,x+1,5);
save('neon_noodles','Neon Noodles',-9153);
