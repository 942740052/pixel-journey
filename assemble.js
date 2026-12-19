const parent='n1'
const out={}
for(const [key,kind,x,y,z] of [
 ['Buddy1','bud',1,0,-13],['Buddy2','mist',2,0,-13],['Buddy3','echo',1,0,-13],['Buddy4','reef',1,0,-13],['Buddy5','star',1,0,-13],
 ['Wild2','mist',0,0,-7],['Wild3','echo',18,.9,0],['Wild4','reef',0,-3,17],['Wild5','star',-12,1,9],
 ['Ranger','ranger',-5,0,1],['Opponent','bud',-6.5,0,1]
]){
 const {root}=await scene.assets.instantiateModel({parent,name:key,resource:uris[kind],enableCollision:false})
 await scene.transforms.set({nodes:[root],space:'local',value:{position:{x,y,z}}})
 out[key]=root
 if(key.startsWith('Buddy')&&key!=='Buddy1'||key==='Wild5')await scene.nodes.update([root],{active:false})
}
const ui=await scene.assets.instantiateUI({parent,resource:uris.ui})
await scene.scripts.setScopeRole({nodes:[parent],role:'host'})
return {out,ui}
