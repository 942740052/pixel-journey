const fs=require('node:fs'), path=require('node:path')
process.chdir(path.resolve(__dirname,'..'))
const args=process.argv.slice(2)
const [id,status,now,next,evidence]=args
const allowed=['已构建','模拟通过','编辑器实测','真机实测','双机实测','待复测','待开发','受阻']
if(args.length!==5||args.some(s=>!s.trim()||/[\r\n<>]/.test(s))||!allowed.includes(status))
 throw Error('npm run finish -- 编号 状态 "当前结果" "下一步" 证据路径。可用状态 '+allowed.join('、'))
if(!/^[\w./-]+$/.test(evidence)||evidence.startsWith('/')||evidence.includes('..')||!fs.statSync(evidence).isFile())
 throw Error('请提供仓库内的证据文件')
const lock='.progress.lock'
fs.closeSync(fs.openSync(lock,'wx'))
try {
 const data=require('../progress.js')
 const row=data.items.find(r=>r[0]===id)
 if(!row)throw Error('未知模块 '+id)
 require('./check.cjs')
 const files=['progress.js','PROGRESS.md','HISTORY.md']
 const old=files.map(f=>fs.readFileSync(f,'utf8'))
 const date=new Date().toLocaleDateString('sv-SE',{timeZone:'Asia/Shanghai'})
 const previous=row[2]
 row[2]=status;row[4]=now;row[5]=next
 if(!row.includes(evidence))row.push(evidence)
 const js='// 进度数据源。通过 npm run finish 更新模块。\nconst journey = {\n  date:'+JSON.stringify(date)+', version:'+JSON.stringify(data.version)+',\n  items:[\n'+data.items.map(r=>'    '+JSON.stringify(r)).join(',\n')+'\n  ]\n}\nif(typeof module!=="undefined") module.exports=journey\n'
 const history='\n## '+date+' · '+id+' '+row[1]+'\n\n'+previous+' → '+status+'。'+now+'\n\n下一步　'+next+'　[验证证据]('+evidence+')\n'
 try{
  fs.writeFileSync(files[0],js)
  delete require.cache[require.resolve('../progress.js')]
  require('./index.cjs')
  fs.appendFileSync(files[2],history)
 }catch(err){
  files.forEach((f,i)=>fs.writeFileSync(f,old[i]))
  throw err
 }
 console.log(id,'已更新进度、文字索引和变更记录')
}finally{fs.unlinkSync(lock)}

