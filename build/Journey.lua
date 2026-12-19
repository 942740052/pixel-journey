-- Platform services are injected by the editor and are absent in a bare
-- single-player preview or a headless run. Every access is resolved here with a
-- default, so a missing service degrades instead of raising "attempt to index a
-- nil value" on the first frame.
local platform={missing={}}
local reported={}
local emptyRoster={Length=0}
local fallbackStep=1/60
-- A half-injected global would fail later inside a frame, so report once per
-- name and keep the exact name for the caller and the log.
local function report(what)
 if reported[what] then return end
 reported[what]=true
 table.insert(platform.missing,what)
 print("[平台] "..what)
end
local function service(name,obj,field)
 if obj==nil or (field and obj[field]==nil) then
  report("缺少平台服务 "..name..(field and "."..field or ""))
  return nil
 end
 return obj
end
function platform.vector(x,y,z)
 if UnityEngine and UnityEngine.Vector3 then return UnityEngine.Vector3(x,y,z) end
 return {x=x,y=y,z=z}
end
function platform.step()
 local clock=UnityEngine and UnityEngine.Time
 if clock and clock.deltaTime then return clock.deltaTime end
 report("缺少平台服务 UnityEngine.Time.deltaTime")
 return fallbackStep
end
function platform.actor()
 local s=service("DouyinPlayerService",DouyinPlayerService,"GetLocalPlayer")
 if not s then return nil end
 local user=s.GetLocalPlayer()
 if not user then return nil end
 return user:GetActor()
end
function platform.roster()
 local s=service("DouyinPlayerService",DouyinPlayerService,"GetPlayers")
 if not s then return emptyRoster end
 return s.GetPlayers() or emptyRoster
end
function platform.camera(distance,pitch)
 local s=service("DouyinCameraService",DouyinCameraService,"SetDistance")
 if not s then return false end
 s.SetDistance(distance)
 if s.SetPitch then s.SetPitch(pitch) end
 return true
end
-- Nodes are bound by name on purpose. ipairs silently stopped at the first nil
-- Buddy and a nil Wild crashed on SetActive, so a missing node is reported with
-- its own name and the caller skips only that node.
function platform.node(root,path)
 local node=root and root.Find and root:Find(path)
 if not node then report("缺少节点 "..path) return nil end
 return node
end
Platform=platform

-- All coordinates are relative to the village root. Index 1 is the starter.
local species={
 {name="芽尾狐",skill="叶刃",hp=28,power=7,element=1},
 {name="露角兽",skill="水弹",hp=22,power=6,element=2},
 {name="晶耳蝠",skill="声波",hp=25,power=7,element=3},
 {name="铃鳍鱼",skill="涌潮",hp=27,power=8,element=2},
 {name="星翎鸟",skill="星落",hp=33,power=9,element=3}
}
local zones={
 [2]={title="青芽林",x=0,z=-7,height=0,r=1.8,respawn=18},
 [3]={title="回声洞",x=18,z=0,height=.88,r=1.6,respawn=24},
 [4]={title="沉星湾",x=0,z=17,height=-3,r=1.7,respawn=26},
 [5]={title="星光林",x=-12,z=9,height=1,r=1.4,respawn=40,need=3}
}
local rules={reach=5.5,leave=10,teamLimit=3,rest=12,duel=6}
local trainer={name="阿岚",x=-5,z=1,pet=1,level=4}
local clock,active,lead=0,1,1
local party={1}
local book={[1]={level=1,xp=0}}
local wild,buddies={},{}
local battle,target,hero,home,lastMsg,untilMsg,medal,menu
local function distance(x,z,a,b) return math.sqrt((x-a)^2+(z-b)^2) end
local function count()
 local n=0
 for _ in pairs(book) do n=n+1 end
 return n
end
local function say(s)
 lastMsg=s
 untilMsg=clock+2.8
end
local function moveModel(t,x,y,z)
 t.position=platform.vector(home.x+x,home.y+y,home.z+z)
end
local function showLead()
 for i=1,#species do
  local t=buddies[i]
  if t then t.gameObject:SetActive(i==lead) end
 end
end
local function cycle()
 active=active%#party+1
 lead=party[active]
 showLead()
 say(species[lead].name.." 出战")
end
local function earn(id,xp)
 local pet=book[id]
 pet.xp=pet.xp+xp
 while pet.xp>=3 and pet.level<10 do pet.xp=pet.xp-3;pet.level=pet.level+1 end
 if pet.level==10 then pet.xp=0 end
end
-- Support is evaluated at encounter entry, not on each button press.
local function hasSupport()
 local roster=platform.roster()
 local actor=platform.actor()
 if not actor or not hero then return false end
 local id=actor.actorID
 for i=0,roster.Length-1 do
  local other=roster[i]
  local a=other and other:GetActor()
  if a and a.actorID~=id and math.abs(a.position.y-hero.y)<3 and distance(a.position.x,a.position.z,hero.x,hero.z)<=7 then return true end
 end
 return false
end

-- A single whole turn is resolved per button press. Never roll on UI refresh.
local function startFight(id)
 local duel=id==rules.duel
 local foe=duel and trainer.pet or id
 local lv=duel and trainer.level or (id==5 and 2 or 1)
 local hp=species[foe].hp+4*(lv-1)
 battle={assist=hasSupport(),id=id,foe=foe,level=lv,enemy=hp,max=hp,hp=species[lead].hp+4*(book[lead].level-1),energy=0,turn=1,msg="蓄力后进攻更强"}
end
local function finish(result)
 local f=battle
 battle=nil
 if result=="run" then say("暂时撤退，队伍已恢复");return end
 if result=="loss" then say("惜败，休整后再试");return end
 local id=f.id
 local duel=id==rules.duel
 local mark=""
 if duel then
  medal=true
  mark="赢得芽铃徽章"
 elseif result=="catch" and not book[id] then
  book[id]={level=1,xp=0}
  if #party<rules.teamLimit then table.insert(party,id) end
  mark=species[id].name.." 加入图鉴"
 else
  mark="对战胜利"
 end
 local before=book[lead].level
 earn(lead,duel and 3 or 2)
 if not duel then
  wild[id].next=clock+zones[id].respawn
  if wild[id].t then wild[id].t.gameObject:SetActive(false) end
 else
  trainer.next=clock+rules.rest
 end
 target=nil
 say(mark..(book[lead].level>before and " · 伙伴升级！" or " · 获得经验"))
end
local function chance(f)
 if f.id==rules.duel or book[f.id] then return 0 end
 if f.enemy<=f.max*.25 then return 100 end
 return math.min(100,math.floor(15+70*(1-f.enemy/f.max)+5*f.energy+(f.assist and 15 or 0)))
end
local function turn(action)
 local f=battle
 if action==4 then finish("run");return end
 local guarding=action==2
 if action==1 then
  local bonus=(species[lead].element%3+1==species[f.foe].element) and 2 or 0
  local damage=species[lead].power+book[lead].level-1+bonus+f.energy*3
  f.energy=0
  f.enemy=f.enemy-damage
  f.msg="造成"..damage.."点伤害"
  if f.enemy<=0 then finish("win");return end
 elseif guarding then
  f.energy=math.min(2,f.energy+1)
  f.msg="格挡 · 蓄力"..f.energy
 elseif action==3 then
  if chance(f)==0 then
   if f.energy<1 then f.msg="先格挡蓄力";return end
   f.hp=math.min(species[lead].hp+4*(book[lead].level-1),f.hp+12)
   f.energy=f.energy-1
   f.msg="回复体力"
  elseif math.random(1,100)<=chance(f) then finish("catch");return
  else f.msg="挣脱了！" end
 end
 local dmg=species[f.foe].power+f.level-1
 if f.turn%3==0 then dmg=dmg*2 end
 if guarding then dmg=math.max(1,math.floor(dmg*.2)) end
 if f.assist then dmg=math.max(1,dmg-2) end
 f.hp=f.hp-dmg;f.turn=f.turn+1
 if f.hp<=0 then finish("loss") end
end


-- Local roaming entities remain independent from other players' collections.
local function roam()
 local x,z=hero.x-home.x,hero.z-home.z
 local best=rules.reach
 target=nil
 for id,zone in pairs(zones) do
  local obj=wild[id]
  local visible=clock>=obj.next and count()>=(zone.need or 1)
  if visible~=obj.shown then obj.shown=visible;if obj.t then obj.t.gameObject:SetActive(visible) end end
  if visible then
   if not battle or battle.id~=id then
    local a=clock*.53+id*1.7
    obj.x=zone.x+zone.r*math.sin(a)
    obj.z=zone.z+zone.r*.65*math.sin(2*a)
    if obj.t then moveModel(obj.t,obj.x,zone.height+.09+.09*math.sin(a*5),obj.z) end
   end
   local d=distance(x,z,obj.x,obj.z)
   if d<best and math.abs(hero.y-home.y-zone.height)<3.2 then best=d;target=id end
  end
 end
 local d=distance(x,z,trainer.x,trainer.z)
 if d<best and clock>=(trainer.next or 0) then target=rules.duel end
 if battle then
  local foe=battle.id==rules.duel and trainer or wild[battle.id]
  if distance(x,z,foe.x,foe.z)>rules.leave then finish("run") end
 end
end
local function tick(dt)
 local actor=platform.actor()
 if not actor then hero=nil;return end
 clock=clock+dt
 hero=actor.position
 if hero.y<home.y-6 then actor:Respawn();battle=nil;menu=nil;return end
 local t=buddies[lead]
 local blend=math.min(1,dt*6)
 if t then
  local p=t.position
  if distance(hero.x,hero.z,p.x,p.z)>6 then blend=1 end
  local bob=(lead>=3 and .46 or .05)+.07*math.sin(clock*5)
  t.position=platform.vector(p.x+(hero.x-1.12-p.x)*blend,hero.y+bob,p.z+(hero.z-.63-p.z)*blend)
 end
 roam()
end

local function nextGuide()
 if not book[2] then return "前方林地找露角兽 · 接近后选择对战" end
 if not book[3] then return "村东晶洞找晶耳蝠 · 沿横路向右" end
 if not book[4] then return "村北走下蓝色台阶 · 水下寻找铃鳍鱼" end
 if not book[5] then return "西北星光林出现了稀有的星翎鸟" end
 return medal and "图鉴已满 · 获得芽铃徽章" or "到十字路口西边挑战训练师阿岚"
end
local selection=1
function ReadPanel()
 local own=species[lead]
 local pet=book[lead]
 local f=battle
 if f then
  local pct=chance(f)
  local title=(f.assist and "助战 · " or "")..own.name.." 体力"..f.hp.."   对战   "..(f.id==rules.duel and "阿岚的" or "")..species[f.foe].name.." 体力"..math.max(0,f.enemy)
  local line=f.msg..(f.turn%3==0 and " · 对手即将重击！" or " · 剩四分之一可稳收")
  if pct==0 and f.turn%3~=0 then line=f.msg.." · 蓄力可治疗" end
  return {title,line,own.skill,"格挡蓄力",pct>0 and "收服 "..pct.."%" or "治疗","撤退"}
 end
 if menu then
  local p=book[selection]
  local tip=p and ("等级 "..p.level.." · 经验 "..p.xp.."/3 · "..species[selection].skill) or "未收服"
  local zone=zones[selection]
  return {"伙伴图鉴 "..selection.."/"..#species.."   "..species[selection].name,tip.." · "..(zone and zone.title or "初始伙伴"),"上一只","下一只",p and "领队" or "线索","返回"}
 end
 local hint=nextGuide()
 if target==rules.duel then hint="训练师阿岚 · 获胜可得徽章和经验"
 elseif target then hint="发现"..species[target].name.." · "..zones[target].title end
 if untilMsg and clock<untilMsg then hint=lastMsg end
 return {"芽铃村  ·  "..own.name.."  等级"..pet.level.."    图鉴 "..count().."/"..#species,hint,target and (target==rules.duel and "挑战" or "对战") or "寻踪","观察","换伙伴","图鉴"}
end
function Choose(i)
 if not hero then return end
 if battle then turn(i);return end
 if menu then
  if i<=2 then selection=(selection-1+(i==1 and -1 or 1))%#species+1
  elseif i==3 then
   menu=nil
   if book[selection] then
    local slot=nil
    for k,id in ipairs(party) do if id==selection then slot=k end end
    if not slot then slot=active;party[slot]=selection end
    active=slot;lead=selection;showLead();say(species[lead].name.." 成为领队")
   else
    local z=zones[selection];say(z.title..(z.need and " · 图鉴达到三种才现身" or " · 等它出来活动"))
   end
  else menu=nil end
  return
 end
 if i==1 then
  if target then startFight(target) else say(nextGuide()) end
 elseif i==2 then
  if target==rules.duel then say("阿岚的芽尾狐 · 等级四 · 第三回合重击")
  elseif target then say(species[target].name.." · 体力"..species[target].hp.." · 技能"..species[target].skill)
  else say("东边晶洞 · 北边水湾 · 西北星光林") end
 elseif i==3 then
  if #party>1 then cycle() else say("先通过对战收服第二只伙伴") end
 else menu=true;selection=lead end
end
local ready=false
function Start()
 home=self.transform.position
 for i=1,#species do
  buddies[i]=platform.node(self.transform,"Buddy"..i)
  if i>1 then wild[i]={t=platform.node(self.transform,"Wild"..i),next=0} end
 end
 showLead()
 ready=true
end
local adjusted=false
local beat=0
function Update()
 if not ready then return end
 local dt=platform.step()
 beat=beat+dt
 tick(dt)
 if hero and clock>1.5 and not adjusted then
  adjusted=true
  platform.camera(9,40)
 end
end
-- Panel taps land here so one tap settles exactly one turn. A repeat inside the
-- same beat (touch plus click, or a rebuilt button firing twice) is dropped
-- instead of resolving a second turn.
local pressGap=.18
local pressed=-1
function Press(i)
 if beat-pressed<pressGap then return end
 pressed=beat
 Choose(i)
end

