// Render the UI mocks at their design sizes and assert that every text row fits
// its own box. Needs a local Chrome; set CHROME=/path/to/chrome to override.
const fs=require('node:fs'),path=require('node:path'),os=require('node:os')
const {spawnSync}=require('node:child_process')
process.chdir(path.join(__dirname,'..'))
const chrome=process.env.CHROME||['/opt/google/chrome/chrome','/usr/bin/google-chrome','/usr/bin/chromium'].find(fs.existsSync)
if(!chrome)throw Error('未找到 Chrome，可用 CHROME 环境变量指定')
const args=['--headless=new','--no-sandbox','--disable-gpu','--hide-scrollbars','--virtual-time-budget=1500']
const rows=['head','note','cap1','cap2','cap3','cap4']
// The window is bigger than the viewport by the desktop chrome height, so the
// target size is calibrated once instead of guessed per file.
const probe=(w,h)=>{
 const tmp=path.join(os.tmpdir(),'ui-probe.html')
 fs.writeFileSync(tmp,'<body><pre id="report">x</pre><script>var d=document.documentElement')
 fs.appendFileSync(tmp,`;document.getElementById('report').textContent=d.clientWidth+'x'+d.clientHeight<\/script>`)
 const out=spawnSync(chrome,[...args,`--window-size=${w},${h}`,'--dump-dom','file://'+tmp],{encoding:'utf8'})
 fs.unlinkSync(tmp)
 return (out.stdout.match(/id="report">([^<]*)/)||[])[1]||''
}
const [cw,ch]=probe(800,600).split('x').map(Number)
if(!cw||!ch)throw Error('无法读取 Chrome 视口')
const pad=[800-cw,600-ch]
const measure=(file,w,h)=>{
 const tmp=path.join(os.tmpdir(),'ui-measure.html')
 fs.writeFileSync(tmp,fs.readFileSync(file,'utf8')+`<script>(function(){var rows=${JSON.stringify(rows)},out=[],seen=0,doc=document.documentElement,root=document.querySelector('[data-u-name="ui-journey"]');
for(var i=0;i<rows.length;i++){var el=document.querySelector('[data-u-name="'+rows[i]+'"]');if(!el){out.push(rows[i]+':missing');continue}seen++;
var r=el.getBoundingClientRect(),b=el.parentElement.getBoundingClientRect();
if(el.scrollWidth>el.clientWidth+1)out.push(rows[i]+':wide '+el.scrollWidth+'>'+el.clientWidth);
if(el.scrollHeight>el.clientHeight+1)out.push(rows[i]+':tall '+el.scrollHeight+'>'+el.clientHeight);
if(r.right>b.right+1||r.bottom>b.bottom+1)out.push(rows[i]+':outside')}
var rr=root.getBoundingClientRect(),head=document.querySelector('[data-u-name="head"]');
if(rr.right>doc.clientWidth+1)out.push('root:wide '+rr.right);
var p=document.createElement('pre');p.id='report';document.body.appendChild(p);
p.textContent=(out.length?'FAIL ':'PASS ')+seen+'/'+rows.length+' lines '+(out.join(' ')||'all inside')+' viewport '+doc.clientWidth+'x'+doc.clientHeight+' head '+getComputedStyle(head).fontSize})()<\/script>`)
 const out=spawnSync(chrome,[...args,`--window-size=${w},${h}`,'--dump-dom','file://'+tmp],{encoding:'utf8'})
 fs.unlinkSync(tmp)
 return (out.stdout.match(/id="report">([^<]*)/)||[])[1]||'FAIL 无测量结果'
}
const shots=[['ui/1170x2532.html',1170,2532,'build/ui-portrait.png'],['ui/1920x1080.html',1920,1080,'build/ui-landscape.png']]
let failed=0
for(const [file,w,h,png] of shots){
 const line=measure(file,w+pad[0],h+pad[1])
 console.log(png,line)
 if(!line.startsWith('PASS ')||!line.includes('viewport '+w+'x'+h))failed++
 const shot=spawnSync(chrome,[...args,`--window-size=${w+pad[0]},${h+pad[1]}`,`--screenshot=${path.resolve(png)}`,'file://'+path.resolve(file)],{encoding:'utf8'})
 if(!fs.existsSync(png))throw Error(png+' 截图失败\n'+shot.stderr)
}
// The portrait mock must scale with the screen width rather than a fixed font.
const scaled=measure('ui/1170x2532.html',2340+pad[0],2532+pad[1])
const size=parseFloat((scaled.match(/head ([\d.]+)px/)||[])[1])
console.log('build/ui-portrait-wide 2x 宽',scaled,size===64?'字号随宽度放大':'字号未随宽度变化')
if(!scaled.startsWith('PASS ')||Math.abs(size-64)>0.5)failed++
if(failed)throw Error(failed+' 项排版检查未通过')
