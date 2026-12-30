-- Prototipo independiente. IDs candidatos de P-R47, pendientes de cliente.
local M={}
local nodes={ [110290]={1225451,5},[110291]={1225435,5},[110289]={1225457,5},[110286]={1225459,2},[110292]={1225456,3},[110293]={1225455,2},[110284]={1225469,1} }
local function call(api,name,...)
 if type(api)~='table' or type(api[name])~='function' then return nil end
 local ok,v=pcall(api[name],...); if ok then return v end
end
function M.read(api)
 local out={status='unknown',ranks={}}
 local config=call(api,'GetConfigIDByTreeID',1187)
 if type(config)~='number' or config<=0 then return out end
 local count=0
 for id,d in pairs(nodes) do
  local n=call(api,'GetNodeInfo',config,id)
  if type(n)=='table' and type(n.activeRank)=='number' and n.activeRank>=0 and n.activeRank<=d[2] and n.activeRank%1==0 then
   -- Require identity confirmation for nonzero ranks.
   local entry=type(n.activeEntry)=='table' and call(api,'GetEntryInfo',config,n.activeEntry.entryID)
   local def=type(entry)=='table' and call(api,'GetDefinitionInfo',entry.definitionID)
   if n.activeRank==0 or (type(def)=='table' and def.spellID==d[1]) then
    out.ranks[d[1]]=n.activeRank; count=count+1
   end
  end
 end
 out.status=count==7 and 'complete' or (count>0 and 'partial' or 'unknown')
 return out
end
-- Cache scoped to an explicit character key; no polling or saved variables.
function M.newCache(api)
 local key, snapshot
 local C={}
 local function copy(r)
  local out={status=r.status,ranks={}}
  for id,v in pairs(r.ranks) do out.ranks[id]=v end
  return out
 end
 function C.invalidate() key=nil; snapshot=nil end
 function C.get(character)
  if type(character)~='string' or character=='' then
   C.invalidate(); return {status='unknown',ranks={}}
  end
  if key~=character then C.invalidate(); key=character end
  if not snapshot then
   local r=M.read(api)
   if r.status=='complete' then snapshot=r end
   return copy(r)
  end
  return copy(snapshot)
 end
 return C
end
local _, GL = ...
if type(GL) == "table" then
 GL.Profesiones102 = GL.Profesiones102 or {}
 GL.Profesiones102.AdaptadorLegacy = M
end
return M
