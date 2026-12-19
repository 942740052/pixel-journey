import * as T from 'three'
const scene=new T.Scene(), camera=new T.PerspectiveCamera(48,1,.1,600)
camera.position.set(5,42,-73);camera.lookAt(0,0,0)
scene.add(new T.HemisphereLight(0xfffcea,0x85b9cf,1.8))
let seed=851
const rand=()=>((seed=seed*16807%2147483647)/2147483647)
const leaf=0x74b953,lime=0xbdd852,sky=0x4eccc1,dark=0x293955,oak=0x87452c,wood=0xc77540,gold=0xffc63d,cream=0xffe8b8,pink=0xf87582
const mats=new Map()
function b(x,y,z,w,h,d,c,solid=false){
 if(!mats.has(c))mats.set(c,new T.MeshStandardMaterial({color:c,roughness:.96}))
 const o=new T.Mesh(new T.BoxGeometry(w,h,d),mats.get(c))
 o.position.set(x,y,z);scene.add(o)
 if(!solid)o.userData.collision=false
 return o
}
// continuous plateau with a stepped basin
b(0,-3,-12,64,6,40,0x8ec95a,true)
for(const s of [-1,1])b(s*20,-3,20,24,6,24,0x89be50,true)
b(0,-3,30,16,6,4,0x8ec85f,true)
b(0,-5,21,16,2,14,0x31acba,true)
for(let j=0;j<20;j++)b(0,-2.1-j*.1,8.15+j*.3,16,4,.301,j<5?0xe9d287:j%2?0x47bcc0:0x50c6ca,true)
const water=b(0,-.4,18.25,15.99,.07,19.4,0x43c9f2)
water.material.transparent=true;water.material.opacity=.29;water.userData.waterSurface=true
for(let i=0;i<110;i++){
 let x=(rand()-.5)*15,z=15+rand()*12
 b(x,-3.99,z,1,.03,.54,i%2?0x72d8d9:0x4dc7b4)
 if(Math.abs(x)>4){
  b(x,-3.5,z,.19,1,.2,i%2?pink:gold)
  b(x,-3.3,z,.6,.18,.2,i%2?pink:gold)
  b(x+.27,-3.05,z,.14,.54,.2,i%2?pink:gold)
  b(x,-2.1+rand()*2,z,.13,.13,.13,cream)
 }
}
function house(x,z,tile){
 b(x,1.59,z,5,3.2,4,cream,true)
 for(let i=0;i<5;i++)b(x,3.1+i*.45,z,6-i*1.14,.51,5,i%2?tile:0x8b483a)
 for(let s of [-1,1]){
  b(x+2.37*s,1.6,z,.28,3.2,4.3,oak)
  b(x+1.52*s,1.75,z-2.04,1.05,1.2,.15,dark)
  for(const dx of [-.23,.23])for(const y of [1.51,2])b(x+1.52*s+dx,y,z-2.15,.38,.38,.15,gold)
  b(x+1.52*s,1.07,z-2.18,1.35,.17,.5,wood)
  b(x+1.52*s,1.27,z-2.26,1,.26,.27,leaf)
 }
 b(x,1,z-2.05,1.3,2,.22,oak);b(x-.41,1,z-2.2,.14,.14,.14,gold)
 b(x,2.32,z-2.24,1.9,.28,.86,tile);b(x,3.63,z-2.55,.72,.69,.1,gold)
 b(x+1.6,4,z+.5,.65,2,.74,dark)
 b(x+1.6,5,z+.5,.86,.23,.96,oak)
}
function tree(x,z,i){
 const h=2+rand()*2
 b(x,h/2,z,.66,h,.68,oak)
 for(let j=0;j<3;j++){
  const k=3.35-j*.79
  b(x,h+j*.85,z,k,1.23,k,(i%4===0?[0xe16b74,0xff9e8d,0xffc7a9]:[0x288665,0x49ad60,0x96cd53])[j])
 }
 b(x+.88,h+.28,z-1.7,.36,.46,.35,gold)
}
house(-7,-6,0xe35a37);house(7,-6,0x287ea4)
house(-12,-19,0x477ec7);house(12,-19,0xc85b70)
for(let i=-16;i<8;i++)for(let j=-2;j<=2;j++){
 b(j,.014,i,.99,.035,.99,[0xdfad71,0xf7cb87,0xf1c77e][Math.floor(rand()*3)])
}
for(let j=-21;j<=21;j++)for(let i=-1;i<2;i++)b(j,.04,i,.97,.03,.98,j%3?0xe0bc73:0xffdf8d)
for(const s of [-1,1]){
 for(let i=-7;i<=7;i++){
  b(25*s,2,i,7,4.1,1.02,i%2?0x43546c:0x566582,true)
  b(24*s,4.45,i,10,1.2,1.05,i%3?0x667797:0x626688,true)
  b(24*s,5.2,i,9,.45,1.06,leaf)
  if(Math.abs(i)>4)b(20*s,1.95,i,6,4,1.06,0x52627c,true)
 }
 for(let i=0;i<15;i++){
  const side=i%2?1:-1,x=s*(16+rand()*5),z=side*(2.4+rand()*1.7)
  b(x,.55,z,.5,1.1,.46,i%2?0x9873ce:0x36c7ca);b(x,1.3,z,.27,.55,.27,0x9af2ff)
 }
 for(let j=0;j<7;j++){
  b(20*s,4.25,j-3,1.2,1.65,1.03,0x4c5473)
  b(12*s,.59,j+6,.18,1.2,.18,oak)
 }
 for(let j=0;j<5;j++)tree(s*(11+j*3),16+rand()*9,j)
 for(let j=0;j<7;j++)tree(s*(4+j*3.5),-25+rand()*3,j+1)
 for(let j=0;j<6;j++){
  b(s*(4+j),.51,-10,.18,1,.22,oak)
  b(s*(4+j),.54,-10,1,.21,.16,wood)
 }
 for(const z of [-10,4]){
  b(3.2*s,1.14,z,.24,2.33,.24,oak)
  b(3.2*s,2.41,z,.56,.57,.53,gold)
  b(3.2*s,2.78,z,.73,.2,.74,dark)
 }
 for(let i=0;i<30;i++){
  const h=4+Math.floor(rand()*10)
  b(s*(32+rand()*3),h/2-1,i*2.3-33,6,h,3,0x518596,true)
  b(i*2.3-33,h/2-1,s*34,3,h,6,0x5f8996,true)
  b(i*2.3-33,h-1,s*34,3,.9,6,0xa3cf66)
 }
}
for(let j=0;j<720;j++){
 const x=Math.round(rand()*48-24),z=Math.round(rand()*48-24)
 if(Math.abs(x)<3||Math.abs(z)<2||z>7&&Math.abs(x)<9)continue
 b(x,.016,z,.97,.038,.98,j%2?0x75b451:0x9bd563)
 if(j%3===0){
  b(x,.22,z,.11,.43,.11,0x358857)
  b(x,.43,z,.31,.21,.29,[cream,pink,gold][j%5%3])
 }
}
for(let i=0;i<10;i++)tree((i%2?-1:1)*(11+rand()*5),-13+rand()*6,i)
// Bake static decoration by material while retaining independent collision and water.
const groups=new Map()
for(const o of [...scene.children]){
 if(!o.isMesh||o.userData.waterSurface||o.userData.collision!==false)continue
 o.updateMatrix()
 const g=o.geometry.index?o.geometry.toNonIndexed():o.geometry.clone()
 g.applyMatrix4(o.matrix)
 const k=o.material
 if(!groups.has(k))groups.set(k,[])
 groups.get(k).push(g);scene.remove(o)
}
for(const [mat,gs] of groups){
 const g=new T.BufferGeometry()
 for(const key of ['position','normal']){
  const buffer=new Float32Array(gs.reduce((n,e)=>n+e.attributes[key].array.length,0))
  let cursor=0
  for(const part of gs){buffer.set(part.attributes[key].array,cursor);cursor+=part.attributes[key].array.length}
  g.setAttribute(key,new T.BufferAttribute(buffer,3))
 }
 const merged=new T.Mesh(g,mat)
 merged.userData.collision=false
 scene.add(merged)
}
window.__gddExport={scene,camera,modules:[]}


