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
