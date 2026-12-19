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
-- Every mutable gameplay value lives in this one table, so 05_save.lua can
-- snapshot and restore the profile without anything stranded in module locals.
local state={
 clock=0,active=1,lead=1,
 party={1},
 book={[1]={level=1,xp=0}},
 wild={},buddies={},
 battle=nil,target=nil,hero=nil,home=nil,trainerNext=nil,
 lastMsg=nil,untilMsg=nil,medal=false,menu=nil,selection=1
}
local function distance(x,z,a,b) return math.sqrt((x-a)^2+(z-b)^2) end
local function count()
 local n=0
 for _ in pairs(state.book) do n=n+1 end
 return n
end
local function say(s)
 state.lastMsg=s
 state.untilMsg=state.clock+2.8
end
local function moveModel(t,x,y,z)
 t.position=platform.vector(state.home.x+x,state.home.y+y,state.home.z+z)
end
local function showLead()
 for i=1,#species do
  local t=state.buddies[i]
  if t then t.gameObject:SetActive(i==state.lead) end
 end
end
-- The leader is part of the profile, so switching saves immediately.
local function cycle()
 state.active=state.active%#state.party+1
 state.lead=state.party[state.active]
 showLead()
 say(species[state.lead].name.." 出战")
 save.write()
end
local function earn(id,xp)
 local pet=state.book[id]
 pet.xp=pet.xp+xp
 while pet.xp>=3 and pet.level<10 do pet.xp=pet.xp-3;pet.level=pet.level+1 end
 if pet.level==10 then pet.xp=0 end
end
-- Support is evaluated at encounter entry, not on each button press.
local function hasSupport()
 local roster=platform.roster()
 local actor=platform.actor()
 local hero=state.hero
 if not actor or not hero then return false end
 local id=actor.actorID
 for i=0,roster.Length-1 do
  local other=roster[i]
  local a=other and other:GetActor()
  if a and a.actorID~=id and math.abs(a.position.y-hero.y)<3 and distance(a.position.x,a.position.z,hero.x,hero.z)<=7 then return true end
 end
 return false
end
