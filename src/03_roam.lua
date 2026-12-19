-- Local roaming entities remain independent from other players' collections.
local function roam()
 local x,z=state.hero.x-state.home.x,state.hero.z-state.home.z
 local best=rules.reach
 state.target=nil
 for id,zone in pairs(zones) do
  local obj=state.wild[id]
  local visible=state.clock>=obj.next and count()>=(zone.need or 1)
  if visible~=obj.shown then obj.shown=visible;if obj.t then obj.t.gameObject:SetActive(visible) end end
  if visible then
   if not state.battle or state.battle.id~=id then
    local a=state.clock*.53+id*1.7
    obj.x=zone.x+zone.r*math.sin(a)
    obj.z=zone.z+zone.r*.65*math.sin(2*a)
    if obj.t then moveModel(obj.t,obj.x,zone.height+.09+.09*math.sin(a*5),obj.z) end
   end
   local d=distance(x,z,obj.x,obj.z)
   if d<best and math.abs(state.hero.y-state.home.y-zone.height)<3.2 then best=d;state.target=id end
  end
 end
 local d=distance(x,z,trainer.x,trainer.z)
 if d<best and state.clock>=(state.trainerNext or 0) then state.target=rules.duel end
 if state.battle then
  local foe=state.battle.id==rules.duel and trainer or state.wild[state.battle.id]
  if distance(x,z,foe.x,foe.z)>rules.leave then finish("run") end
 end
end
local function tick(dt)
 local actor=platform.actor()
 if not actor then state.hero=nil;return end
 state.clock=state.clock+dt
 state.hero=actor.position
 if state.hero.y<state.home.y-6 then actor:Respawn();state.battle=nil;state.menu=nil;return end
 local t=state.buddies[state.lead]
 local blend=math.min(1,dt*6)
 if t then
  local p=t.position
  if distance(state.hero.x,state.hero.z,p.x,p.z)>6 then blend=1 end
  local bob=(state.lead>=3 and .46 or .05)+.07*math.sin(state.clock*5)
  t.position=platform.vector(p.x+(state.hero.x-1.12-p.x)*blend,state.hero.y+bob,p.z+(state.hero.z-.63-p.z)*blend)
 end
 roam()
end
