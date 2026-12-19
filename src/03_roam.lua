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
