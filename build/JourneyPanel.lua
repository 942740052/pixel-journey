local Scope=require("official.core.runtime_scope")
local scope=Scope.from(self)
local host
local text,buttons,actions,cache={},{},{},{}
-- The panel is bound by path, so a trimmed hierarchy must report the missing
-- path instead of failing on the first nil component.
local function report(what) print("[面板] "..what) end
local function get(path,t)
 local node=scope:GetGameObjectByPath(path)
 if not node then report("缺少节点 "..path) return nil end
 local part=node:GetComponent(t)
 if not part then report("缺少组件 "..path) end
 return part
end
function Start()
 host=scope:GetRuntimeHostScript("Journey.lua")
 if not host then report("缺少脚本 Journey.lua") end
 local label=typeof(CS.UnityEngine.UI.Text)
 text[1]=get("info/head",label)
 text[2]=get("info/note",label)
 for i=1,4 do
  local id=i
  text[i+2]=get("act"..i.."/cap"..i,label)
  buttons[i]=get("act"..i,typeof(CS.UnityEngine.UI.Button))
  if buttons[i] then
   -- Rebinding the same button must replace the old listener, otherwise one tap
   -- would settle two turns.
   if actions[i] then buttons[i].onClick:RemoveListener(actions[i]) end
   actions[i]=function() if host then host.Press(id) end end
   buttons[i].onClick:AddListener(actions[i])
  end
 end
end
local t=0
function Update()
 t=t+UnityEngine.Time.deltaTime
 if not host or t<.1 then return end
 t=0
 local lines=host.ReadPanel()
 if not lines then return end
 for i,v in ipairs(lines) do
  if text[i] and cache[i]~=v then text[i].text=v;cache[i]=v end
 end
end
function OnDestroy()
 for i=1,4 do
  if buttons[i] and actions[i] then buttons[i].onClick:RemoveListener(actions[i]) end
 end
end
