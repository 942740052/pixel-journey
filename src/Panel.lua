local Scope=require("official.core.runtime_scope")
local scope=Scope.from(self)
local host
local text,buttons,actions,cache={},{},{},{}
local function get(path,t) return scope:GetGameObjectByPath(path):GetComponent(t) end
function Start()
 host=scope:GetRuntimeHostScript("Journey.lua")
 local label=typeof(CS.UnityEngine.UI.Text)
 text[1]=get("info/head",label)
 text[2]=get("info/note",label)
 for i=1,4 do
  local id=i
  text[i+2]=get("act"..i.."/cap"..i,label)
  buttons[i]=get("act"..i,typeof(CS.UnityEngine.UI.Button))
  actions[i]=function() host.Choose(id) end
  buttons[i].onClick:AddListener(actions[i])
 end
end
local t=0
function Update()
 t=t+UnityEngine.Time.deltaTime
 if not host or t<.1 then return end
 t=0
 local lines=host.ReadPanel()
 for i,v in ipairs(lines) do
  if cache[i]~=v then text[i].text=v;cache[i]=v end
 end
end
function OnDestroy()
 for i,button in ipairs(buttons) do button.onClick:RemoveListener(actions[i]) end
end
