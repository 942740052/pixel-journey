-- Run in sprout/ with Lua 5.3+ or fengari. No editor required.
local function v(x,y,z) return {x=x,y=y,z=z} end
local function player(id)
 local actor={actorID=id,position=v(0,0,-7)}
 function actor:Respawn() self.position=v(0,0,-12) end
 return {GetActor=function() return actor end}
end
local party={[0]=player(1),[1]=player(2),Length=1}
local a=party[0]:GetActor()
DouyinPlayerService={GetLocalPlayer=function()return party[0]end,GetPlayers=function()return party end}
UnityEngine={Time={deltaTime=.1},Vector3=v}
DouyinCameraService={SetDistance=function()end,SetPitch=function()end}
local nodes={}
self={transform={position=v(0,0,0),Find=function(_,key)
 local t={position=v(0,0,0),gameObject={SetActive=function(o,flag)o.active=flag end}}
 nodes[key]=t
 return t
end}}
assert(loadfile("build/Journey.lua"))()
local function tick(n) for i=1,n do Update() end end
local function expect(i,s) local row=ReadPanel()[i]; assert(string.find(row,s,1,true),s.." missing from "..row) end
Start();tick(20)
expect(2,"露角兽")
assert(not nodes.Wild5.gameObject.active)
Choose(1);Choose(1);Choose(1);expect(5,"100%");Choose(3)
expect(1,"2/5");Choose(3);expect(1,"露角兽")
tick(2);assert(not nodes.Wild2.gameObject.active)
a.position=v(18,0,0);tick(28);expect(2,"晶耳蝠")
party.Length=2;party[1]:GetActor().position=v(19,0,0)
Choose(1);expect(1,"助战");expect(5,"30%")
Choose(1);Choose(1);Choose(2);Choose(2)
-- Test guaranteed capture separately from the random roll.
local roll=math.random
math.random=function()return 1 end
Choose(3);math.random=roll
tick(2);expect(1,"3/5");assert(nodes.Wild5.gameObject.active)
a.position=v(0,-4,17);tick(35);expect(2,"铃鳍鱼")
Choose(1);expect(1,"铃鳍鱼");a.position=v(-12,0,9);tick(35)
expect(2,"星翎鸟");Choose(1);expect(1,"星翎鸟");Choose(4)
a.position=v(-5,0,1);tick(190);assert(nodes.Wild2.gameObject.active)
expect(2,"阿岚");Choose(1);expect(1,"阿岚");expect(5,"治疗");Choose(4)
Choose(4);expect(1,"伙伴图鉴");Choose(2);Choose(3);expect(1,"晶耳蝠")
-- Fill the book, then swap a reserve into a full team.
math.random=function()return 1 end
for _,pos in ipairs({v(0,-4,17),v(-12,0,9)}) do
 a.position=pos;tick(32);Choose(1);Choose(3);tick(32)
end
math.random=roll
expect(1,"5/5");expect(1,"等级2")
Choose(4);Choose(2);Choose(3);expect(1,"铃鳍鱼")
Choose(4);Choose(1);Choose(3);expect(1,"晶耳蝠")
a.position=v(-5,0,1);party[1]:GetActor().position=v(-4,0,1);tick(32)
Choose(1);expect(1,"助战")
Choose(1);Choose(1);expect(2,"重击")
Choose(2);Choose(1);Choose(1);expect(2,"徽章");expect(1,"等级3")
tick(35);expect(3,"寻踪");tick(100);expect(3,"挑战")
print("PASS roster, rare unlock, retreat, assist, capture, switch, habitats, trainer victory, respawn, full book, level, cooldown")
-- T1: the editor can start without platform services and with a trimmed scene.
-- Reloading the bundle resets every gameplay local, so each case starts clean.
local function fresh() assert(loadfile("build/Journey.lua"))();save.clear() end
local function scene(skip)
 local map={}
 self={transform={position=v(0,0,0),Find=function(_,key)
  if skip[key] then return nil end
  local t={position=v(0,0,0),gameObject={SetActive=function(o,flag)o.active=flag end}}
  map[key]=t
  return t
 end}}
 return map
end
local function told(what)
 for _,m in ipairs(Platform.missing) do if m==what then return end end
 error(what.." 未被报出",2)
end
-- No service at all: the first frame used to index a nil DouyinPlayerService.
DouyinPlayerService=nil;DouyinCameraService=nil;UnityEngine=nil
scene{}
fresh();Start()
for i=1,5 do Update() end
expect(1,"芽尾狐");expect(3,"寻踪")
Choose(1);Choose(2);Choose(4)
told("缺少平台服务 DouyinPlayerService.GetLocalPlayer")
told("缺少平台服务 UnityEngine.Time.deltaTime")
-- Local player only: support stays off instead of indexing a nil roster.
scene{}
a.position=v(-4,0,1)
DouyinPlayerService={GetLocalPlayer=function()return party[0]end}
UnityEngine={Time={deltaTime=.1},Vector3=v}
fresh();Start();tick(20)
expect(2,"阿岚");Choose(1);expect(1,"阿岚")
assert(not string.find(ReadPanel()[1],"助战",1,true),"无名单时不应算出助战")
told("缺少平台服务 DouyinPlayerService.GetPlayers")
told("缺少平台服务 DouyinCameraService.SetDistance")
-- Trimmed scene: a nil Wild4 used to crash and ipairs hid Buddy4 and Buddy5.
local map=scene{Buddy4=true,Buddy5=true,Wild4=true}
a.position=v(0,-4,17)
DouyinPlayerService={GetLocalPlayer=function()return party[0]end,GetPlayers=function()return party end}
DouyinCameraService={SetDistance=function()end,SetPitch=function()end}
fresh();Start()
told("缺少节点 Buddy4");told("缺少节点 Buddy5");told("缺少节点 Wild4")
tick(3);expect(1,"芽尾狐")
Choose(1);expect(1,"铃鳍鱼")
for i=1,3 do Choose(1) end
expect(2,"对战胜利");assert(not map.Wild4)
print("PASS 无服务不崩、无名单助战返回 false、缺节点报名字并跳过")
-- T2: a tap settles one turn and a repeat inside the same beat is dropped.
scene{}
a.position=v(0,0,-7)
DouyinPlayerService={GetLocalPlayer=function()return party[0]end,GetPlayers=function()return party end}
DouyinCameraService={SetDistance=function()end,SetPitch=function()end}
UnityEngine={Time={deltaTime=.1},Vector3=v}
fresh();Start();tick(1)
expect(3,"对战")
Press(1);expect(1,"露角兽 体力22")
Press(1);expect(1,"露角兽 体力22")
tick(3);Press(1);expect(1,"露角兽 体力13")
-- The panel binds by path. A second Start must replace its listener, not stack
-- a duplicate that would settle a second turn per tap.
local host={}
host.Press=function(i) return Press(i) end
host.Choose=function(i) return Choose(i) end
host.ReadPanel=function() return ReadPanel() end
local paths,buttons={},{}
local function cap(path)
 local c={text=""}
 paths[path]={GetComponent=function() return c end}
 return c
end
cap("info/head");cap("info/note")
for i=1,4 do
 cap("act"..i.."/cap"..i)
 local b={listeners={}}
 b.onClick={
  AddListener=function(_,fn) table.insert(b.listeners,fn) end,
  RemoveListener=function(_,fn)
   for k,v in ipairs(b.listeners) do if v==fn then table.remove(b.listeners,k) break end end
  end
 }
 paths["act"..i]={GetComponent=function() return b end}
 buttons[i]=b
end
package.loaded["official.core.runtime_scope"]={from=function() return {
 GetRuntimeHostScript=function() return host end,
 GetGameObjectByPath=function(_,path) return paths[path] end
} end}
typeof=function(t) return t end
CS={UnityEngine={UI={Text="Text",Button="Button"}}}
scene{}
a.position=v(0,0,-7)
fresh();Start()
local journeyUpdate=Update
for i=1,10 do journeyUpdate() end
expect(3,"对战")
assert(loadfile("build/JourneyPanel.lua"))()
Start();Start()
assert(#buttons[1].listeners==1,"重复绑定后 act1 应只有一个监听")
buttons[1].listeners[1]();buttons[1].listeners[1]()
expect(1,"露角兽 体力22")
for i=1,3 do journeyUpdate() end
buttons[1].listeners[1]()
expect(1,"露角兽 体力13")
print("PASS 连点只结算一回合，面板重复绑定不叠加监听")
-- T3: one versioned profile per player, written on finish and read on Start.
local disk={}
JourneyStorage={get=function(k) return disk[k] end,set=function(k,v) disk[k]=v end}
scene{}
DouyinPlayerService={GetLocalPlayer=function()return party[0]end,GetPlayers=function()return party end}
DouyinCameraService={SetDistance=function()end,SetPitch=function()end}
UnityEngine={Time={deltaTime=.1},Vector3=v}
local function boot() assert(loadfile("build/Journey.lua"))() end
math.random=function()return 1 end
fresh();Start()
a.position=v(0,0,-7);tick(1);Choose(1);Choose(3)
a.position=v(18,0,0);tick(30);Choose(1);Choose(3)
Choose(3)
math.random=roll
local before=save.snapshot()
boot();Start()
local after=save.snapshot()
expect(1,"图鉴 3/5");expect(1,"露角兽")
assert(after.book[1].level==2 and after.book[1].xp==1,"经验应随存档恢复")
assert(after.lead==before.lead and #after.party==3,"领队与队伍应随存档恢复")
print("PASS 重启后图鉴 3/5、领队、经验一致")
-- An older version is ignored instead of crashing.
fresh()
disk[save.key()]=save.encode({version=1,book={[1]={level=9,xp=0}},party={1},lead=1,medal=true})
Start()
expect(1,"图鉴 1/5");expect(1,"等级1")
print("PASS 旧版本存档不崩，回落新档")
-- Truncated, non-table and inconsistent payloads all fall back.
for _,bad in ipairs({"{[1]={level=2","not a save"}) do
 fresh()
 disk[save.key()]=bad
 Start()
 expect(1,"图鉴 1/5")
end
fresh()
disk[save.key()]=save.encode({version=2,book={[1]={level=1,xp=0}},party={1,4},lead=1,medal=false})
Start()
expect(1,"图鉴 1/5")
print("PASS 损坏与不一致存档不崩，回落新档")
-- Two players on one device keep separate slots.
local service={GetLocalPlayer=function()return party[0]end,GetPlayers=function()return party end}
DouyinPlayerService=service
fresh();Start()
local keyOne=save.key()
a.position=v(0,0,-7);tick(1)
math.random=function()return 1 end
Choose(1);Choose(3)
a.position=v(18,0,0);tick(30)
Choose(1);Choose(3)
math.random=roll
expect(1,"图鉴 3/5")
local p2=player(7)
service.GetLocalPlayer=function()return p2 end
boot();Start()
local keyTwo=save.key()
expect(1,"图鉴 1/5")
tick(1)
math.random=function()return 1 end
Choose(1);Choose(3)
math.random=roll
expect(1,"图鉴 2/5")
service.GetLocalPlayer=function()return party[0]end
boot();Start()
expect(1,"图鉴 3/5")
assert(keyOne~=keyTwo and disk[keyOne] and disk[keyTwo],"两名玩家应各有一份存档")
print("PASS 双玩家存档互不覆盖")
-- Without a platform store the profile still survives a scene reload.
JourneyStorage=nil
fresh();Start()
a.position=v(0,0,-7);tick(1)
math.random=function()return 1 end
Choose(1);Choose(3)
math.random=roll
expect(1,"图鉴 2/5")
boot();Start()
expect(1,"图鉴 2/5")
print("PASS 无平台存储时内存存档仍可恢复")
