-- Versioned profile save. The key carries the actor id, so two players on one
-- device never overwrite each other. The editor key-value API is not confirmed
-- yet: inject JourneyStorage={get=function(key),set=function(key,value)} and the
-- module falls back to a global table that survives a scene reload.
save={version=2}
JourneySaveMemory=JourneySaveMemory or {}
local function backend()
 local s=JourneyStorage
 if s and s.get and s.set then return s end
 return nil
end
local function playerId()
 local actor=platform.actor()
 return actor and tostring(actor.actorID) or "local"
end
function save.key()
 return "sprout.journey.p"..playerId()
end
-- Plain literals only, so the payload stays readable and every field can be
-- validated after decoding without running stored code.
local function encode(v)
 local t=type(v)
 if t=="number" then return string.format("%.17g",v) end
 if t=="string" then return string.format("%q",v) end
 if t=="boolean" then return tostring(v) end
 if t=="table" then
  local out={}
  for k,x in pairs(v) do out[#out+1]="["..encode(k).."]="..encode(x) end
  return "{"..table.concat(out,",").."}"
 end
 return "nil"
end
local function decode(text)
 if type(text)~="string" then return nil end
 local pos=1
 local function skip() while text:sub(pos,pos):match("%s") do pos=pos+1 end end
 local function quoted()
  local out={}
  pos=pos+1
  while pos<=#text do
   local c=text:sub(pos,pos)
   if c=="\\" then
    local n=text:sub(pos+1,pos+1)
    if n=="n" then out[#out+1]="\n" elseif n=="t" then out[#out+1]="\t"
    elseif n=='"' or n=="\\" then out[#out+1]=n
    else return nil end
    pos=pos+2
   elseif c=='"' then
    pos=pos+1
    return table.concat(out)
   else out[#out+1]=c;pos=pos+1 end
  end
  return nil
 end
 local value
 value=function()
  skip()
  local c=text:sub(pos,pos)
  if c=="{" then
   pos=pos+1
   local out={}
   while true do
    skip()
    local stop=text:sub(pos,pos)
    if stop=="}" then pos=pos+1 return out end
    if stop~="[" then return nil end
    pos=pos+1
    local k=value()
    if k==nil then return nil end
    skip()
    if text:sub(pos,pos)~="]" then return nil end
    pos=pos+1
    skip()
    if text:sub(pos,pos)~="=" then return nil end
    pos=pos+1
    local v=value()
    if v==nil then return nil end
    out[k]=v
    skip()
    local sep=text:sub(pos,pos)
    if sep=="," then pos=pos+1 elseif sep~="}" then return nil end
   end
  elseif c=='"' then return quoted() end
  local word=text:match("^[%w%+%-%.]+",pos)
  if not word then return nil end
  pos=pos+#word
  if word=="true" then return true end
  if word=="false" then return false end
  return tonumber(word)
 end
 local out=value()
 if out==nil then return nil end
 skip()
 if pos<=#text then return nil end
 return out
end
local function number(v,lo,hi)
 if type(v)=="number" and v==v and v>=lo and v<=hi then return v end
 return nil
end
-- A damaged or outdated file is rejected as a whole, so the player starts a
-- clean profile instead of half-restoring a broken one.
local function profile(data)
 if type(data)~="table" or data.version~=save.version then return nil,"版本或格式不符" end
 if type(data.book)~="table" or type(data.party)~="table" then return nil,"图鉴或队伍不是表" end
 local book,n={},0
 for id,pet in pairs(data.book) do
  local level=type(pet)=="table" and number(pet.level,1,10) or nil
  local xp=type(pet)=="table" and number(pet.xp,0,2) or nil
  if type(id)~="number" or id%1~=0 or id<1 or id>#species or not level or not xp then return nil,"图鉴字段无效" end
  book[id]={level=level,xp=xp}
  n=n+1
 end
 if n==0 or not book[1] then return nil,"图鉴缺少初始伙伴" end
 local party={}
 for i=1,#data.party do
  local id=data.party[i]
  if type(id)~="number" or not book[id] then return nil,"队伍成员无效" end
  party[#party+1]=id
 end
 if #party==0 or #party>rules.teamLimit then return nil,"队伍人数无效" end
 local slot=nil
 for i,id in ipairs(party) do if id==data.lead then slot=i end end
 if not slot then return nil,"领队不在队伍里" end
 return {book=book,party=party,slot=slot,lead=data.lead,medal=data.medal==true}
end
local function read()
 local b=backend()
 if b then return b.get(save.key()) end
 return JourneySaveMemory[save.key()]
end
local function write(text)
 local b=backend()
 if b then b.set(save.key(),text) else JourneySaveMemory[save.key()]=text end
end
function save.load()
 local text=read()
 if type(text)~="string" or text=="" then return false end
 local p,why=profile(decode(text))
 if not p then
  print("[存档] "..why.."，按新档开始")
  return false
 end
 state.book=p.book
 state.party=p.party
 state.active=p.slot
 state.lead=p.lead
 state.medal=p.medal
 return true
end
function save.write()
 write(encode({version=save.version,book=state.book,party=state.party,lead=state.lead,medal=state.medal==true}))
end
function save.clear()
 write("")
end
-- The editor and the tests can inspect what would be written.
function save.snapshot()
 return {book=state.book,party=state.party,lead=state.lead,medal=state.medal}
end
save.encode=encode
save.decode=decode
