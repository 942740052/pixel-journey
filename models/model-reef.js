module.exports=function(root,{THREE:T}){
 const k='reef',m=new Map()
 function b(x,y,z,w,h,d,c){
  if(!m.has(c))m.set(c,new T.MeshStandardMaterial({color:c,roughness:.95}))
  const a=new T.Mesh(new T.BoxGeometry(w*.1,h*.1,d*.1),m.get(c))
  a.position.set(x*.1,y*.1,z*.1);a.name="Block"+root.children.length;root.add(a)
 }
 const ink=0x23233d,milk=0xfff0c7,leaf=0x62ba41,gold=0xffbe33,red=0xe4533c
 const aqua=k==='reef',c=aqua?0x14aecf:0x52508d
 b(0,5,0,8,6,6,c);b(0,3,-2.9,6,2,.5,milk)
 for(const s of [-1,1]){
  b(2.2*s,5,-3,1.1,1.7,.5,ink);b(2.3*s,5.5,-3.29,.5,.5,.1,milk)
  b(2.6*s,3.9,-3.3,1.3,.6,.1,0xff8a92)
  if(aqua){
   b(s*4.6,5,.5,1.8,1.1,3,0x79fbd5);b(s*5.7,5.6,1,1,1.2,2,0x03a2b3)
   b(s*1.4,5,4,2,4,1.5,c);b(s*2.3,5,5.5,2.2,5,1.5,gold)
  }else{
   b(s*2.9,8.4,0,1.9,2.9,2,0xbb85e8)
   b(s*5,6,0,3,3,1.1,0x8e6be6);b(s*7.1,7,0,1.7,3,1.1,0x744aca)
   b(s*8.4,8.5,0,1,1.9,1.1,0xb681ee);b(s*5.3,4,0,1,1,1,0x7538a6)
  }
 }
 b(0,4,-3.5,1.1,.6,.4,red)
 b(0,8.1,-.7,1.1,1.5,3,gold)
 b(0,9.3,-2,1.6,1.6,1.6,aqua?gold:0x88ffff)
}

