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

