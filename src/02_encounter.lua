-- A single whole turn is resolved per button press. Never roll on UI refresh.
local function startFight(id)
 local duel=id==rules.duel
 local foe=duel and trainer.pet or id
 local lv=duel and trainer.level or (id==5 and 2 or 1)
 local hp=species[foe].hp+4*(lv-1)
 state.battle={assist=hasSupport(),id=id,foe=foe,level=lv,enemy=hp,max=hp,hp=species[state.lead].hp+4*(state.book[state.lead].level-1),energy=0,turn=1,msg="蓄力后进攻更强"}
end
local function finish(result)
 local f=state.battle
 state.battle=nil
 if result=="run" then say("暂时撤退，队伍已恢复");return end
 if result=="loss" then say("惜败，休整后再试");return end
 local id=f.id
 local duel=id==rules.duel
 local mark=""
 if duel then
  state.medal=true
  mark="赢得芽铃徽章"
 elseif result=="catch" and not state.book[id] then
  state.book[id]={level=1,xp=0}
  if #state.party<rules.teamLimit then table.insert(state.party,id) end
  mark=species[id].name.." 加入图鉴"
 else
  mark="对战胜利"
 end
 local before=state.book[state.lead].level
 earn(state.lead,duel and 3 or 2)
 if not duel then
  state.wild[id].next=state.clock+zones[id].respawn
  if state.wild[id].t then state.wild[id].t.gameObject:SetActive(false) end
 else
  state.trainerNext=state.clock+rules.rest
 end
 state.target=nil
 say(mark..(state.book[state.lead].level>before and " · 伙伴升级！" or " · 获得经验"))
 save.write()
end
local function chance(f)
 if f.id==rules.duel or state.book[f.id] then return 0 end
 if f.enemy<=f.max*.25 then return 100 end
 return math.min(100,math.floor(15+70*(1-f.enemy/f.max)+5*f.energy+(f.assist and 15 or 0)))
end
local function turn(action)
 local f=state.battle
 if action==4 then finish("run");return end
 local guarding=action==2
 if action==1 then
  local bonus=(species[state.lead].element%3+1==species[f.foe].element) and 2 or 0
  local damage=species[state.lead].power+state.book[state.lead].level-1+bonus+f.energy*3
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
   f.hp=math.min(species[state.lead].hp+4*(state.book[state.lead].level-1),f.hp+12)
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
