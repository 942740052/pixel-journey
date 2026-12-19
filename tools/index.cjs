const fs=require('node:fs'), path=require('node:path')
process.chdir(path.resolve(__dirname,'..'))
const {items,date,version}=require('../progress.js')
const ids=new Set()
let md='# 像素旅伴 · '+version+'\n\n核对日期 '+date+'　[离线筛选](index.html) · [接手指南](README.md) · [验证记录](tests/verification.md)\n\n[Agent 提示词](AGENT_PROMPT.md) · [更新记录](HISTORY.md)\n\n由 progress.js 生成。状态按证据区分，编辑器实测仅指描述中列出的路径。\n'
for(const [id,title,status,priority,now,next,...links] of items){
 if(ids.has(id)||!next||links.length<2) throw Error(id)
 ids.add(id)
 for(const f of links) if(!fs.statSync(f).isFile())throw Error(f)
 md+='\n## '+id+' '+title+'\n\n'+priority+' · '+status+'　'+now+'\n\n下一步　'+next+'\n\n'+links.map(f=>'['+f+']('+f+')').join(' · ')+'\n'
}
fs.writeFileSync('PROGRESS.md',md)
console.log(ids.size,'entries verified')

