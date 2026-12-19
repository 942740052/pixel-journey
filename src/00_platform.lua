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
