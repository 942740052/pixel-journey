module.exports=function(root,{THREE:T}){
 const k='ranger',m=new Map()
 function b(x,y,z,w,h,d,c){
  if(!m.has(c))m.set(c,new T.MeshStandardMaterial({color:c,roughness:.95}))
  const a=new T.Mesh(new T.BoxGeometry(w*.1,h*.1,d*.1),m.get(c))
  a.position.set(x*.1,y*.1,z*.1);a.name="Block"+root.children.length;root.add(a)
 }
 const ink=0x23233d,milk=0xfff0c7,leaf=0x62ba41,gold=0xffbe33,red=0xe4533c
 if(k==='ranger'){
  for(const s of [-1,1]){
    b(1.45*s,3,0,2.5,6,3,0x37536c);b(1.45*s,1,-.5,2.6,2,4,ink)
    b(4*s,8,0,2,5,3,0x25988d);b(4*s,5.6,0,1.8,2,2.8,0xffcb96)
  }
  b(0,8,0,6,6,4,0x1f8878);b(0,10,0,7,1.4,5,gold);b(0,13,0,6,5.5,5,0xffc78d)
  b(0,15,.5,6.8,2.6,5.8,0x5b342e);b(0,16,0,9,.8,8,red);b(0,17,0,6,1.7,5.5,red);b(0,16.8,-3,2,1.4,.5,gold)
  b(0,8,3,5,5,2,0x783d29)
  for(const s of [-1,1])b(1.5*s,12.8,-2.6,.65,1.25,.4,ink)
  return
 }
 const c=k==='bud'?0xf78239:k==='mist'?0x49c7cf:0x925ada
 b(0,4,1.6,6,5,7,c);b(0,7,-2,8,6,5.8,c);b(0,5,-4.7,6,2,1,milk)
 for(const s of [-1,1]){
  for(const d of [-.5,4])b(2*s,1.2,d,2,2.4,2,k==='star'?gold:ink)
  b(s*2.4,7,-5,1.2,1.9,.4,ink);b(s*2.55,7.55,-5.24,.55,.54,.1,0xffffff)
  b(s*3,5.65,-5.1,1.4,.7,.2,0xff9182)
  if(k==='bud'){
   b(2.9*s,10.8,-1.9,2.3,3.1,2,c);b(3.4*s,12.5,-1.9,1.3,1,2,ink);b(2.9*s,10.9,-3,1.25,2,.4,milk)
  }else if(k==='mist'){
   b(3*s,11,-2,1.3,4,1.3,milk);b(4*s,11.6,-2,2,1.2,1.2,milk);b(4.7*s,12.3,-2,.9,1.7,1,gold)
   b(4.2*s,8,-2,2,1.5,2,0x2489ad)
  }else{
   b(4*s,5,1,2.4,4,6,0x593faa);b(5*s,6,3,1.5,3,5,gold);b(3*s,10.4,-1,2,1.6,2,milk)
  }
 }
 b(0,5.9,-5.4,1.6,1.1,1.1,k==='star'?gold:ink)
 b(0,4,-2,6.4,1,5,red);b(0,3.6,-4.6,1,1,.7,gold)
 if(k==='bud'){b(0,5,6,3,3,4,c);b(0,7,7,4,3,3,leaf);b(1,9,7,2,1.8,2,0xbbe951)}
 if(k==='mist'){b(0,9,-4.9,1.5,1.6,.4,milk);b(0,5,5.6,3,3,2,milk)}
 if(k==='star'){b(0,11,-2,1.4,4,1,gold);b(0,11,-2,4,1.4,1,gold);b(0,6,6,5,1,4,0x693b9e)}
}

