-- E-R48: proveedor experimental de investigación, no proveedor de ranking.
-- La ausencia de datos nunca significa ausencia de restricciones o efectos.
local M={}
local function txt(s)return type(s)=='string' and s~='' end
local function id(n)return type(n)=='number' and n>0 and n<2147483648 and n%1==0 end
local function pending(m)return {estado='pendiente',motivo=m,aptoRanking=false,aptoAlta=false}end
local function linkID(s) if not txt(s) then return nil end; return tonumber(s:match('^item:(%d+)[:|]') or s:match('|Hitem:(%d+)[:|]') or s:match('^item:(%d+)$')) end
local function finite(n)return type(n)=='number' and n==n and n<math.huge and n>-math.huge end
local fields={'nombre','grupo','ilvl_publicado','origen_indicio','estado_origen','fuente_cambio','efecto_indicio','observaciones_efecto','conflicto_efecto','ficha_completa','apto_ranking','apto_alta'}
function M.Nuevo(index,compartido)
 if type(index)~='table' then return nil,'indice' end
 local copy=compartido==true and index or {};local count=0
 for k,v in pairs(index)do
  if not id(k) or type(v)~='table' then return nil,'identidad' end
  local r=compartido==true and v or {}
  for _,f in ipairs(fields)do
   if type(v[f])~='string' then return nil,'campo' end
   if r~=v then r[f]=v[f] end
  end
  if not txt(r.nombre) or not txt(r.grupo) or not txt(r.fuente_cambio) or r.ficha_completa~='no' or r.apto_ranking~='no' or r.apto_alta~='no' or (r.conflicto_efecto~='si' and r.conflicto_efecto~='no') then return nil,'estado_indice' end
  if r.ilvl_publicado~='' and not id(tonumber(r.ilvl_publicado)) then return nil,'ilvl' end
  local n=tonumber(r.observaciones_efecto);if not finite(n) or n<0 or n%1~=0 or (r.conflicto_efecto=='si' and n<2) then return nil,'efectos' end
  if compartido~=true then copy[k]=r end
  count=count+1
 end
 -- Sólo el catálogo interno inmutable de la entrega puede compartir filas.
 -- Las llamadas ordinarias conservan el aislamiento de E-R48.
 local P={}
 function P.Total()return count end
 function P.Consultar(i,build,A)
  if not id(i) or not txt(build) then return pending('contexto') end
  local v=copy[i];if not v then return pending('id_no_investigado') end
  local o=pending('ficha_no_certificada');o.id=i;o.buildConsulta=build;o.investigacion={}
  for _,k in ipairs(fields)do o.investigacion[k]=v[k] end
  -- A historical item-level or source is not an authoritative restriction record.
  if v.grupo=='no_equipable' then o.motivo='clasificacion_documental_no_equipable';return o end
  if type(A)~='table' or type(A.Leer)~='function' then o.motivo='sin_lectura';return o end
  local ok,read=pcall(A.Leer,i)
  if not ok or type(read)~='table' then o.motivo='error_lectura';return o end
  local d=read.datos
  -- The adapter may return partially observed metadata before the restriction gate.
  if type(d)~='table' then o.motivo='lectura_pendiente';return o end
  if d.id~=i or linkID(d.enlace)~=i or d.fuente~='cliente' or not id(d.ilvl) then o.motivo='identidad_lectura';return o end
  o.lectura={id=i,enlace=d.enlace,ilvl=d.ilvl,buildConsulta=build,estadoAdaptador=read.estado,fuente='cliente_por_adaptador_no_certificada'}
  local n=tonumber(v.ilvl_publicado);o.contrasteIlvl=not n and 'sin_publicado' or (n==d.ilvl and 'coincide' or 'discrepa')
  -- Never copy observed stats into the ranking data or return an eligibility assertion.
  if v.conflicto_efecto=='si' then o.motivo='efecto_discrepante' elseif o.contrasteIlvl=='discrepa' then o.motivo='ilvl_discrepante' end
  return o
 end
 return P
end
-- Cierre 10.1.0: registro al cargar el TOC; conserva el retorno para pruebas puras.
local _, GL = ...
if type(GL)=="table" and type(GL.N60)=="table" then
 GL.N60.MotoresEquipo=GL.N60.MotoresEquipo or {}
 GL.N60.MotoresEquipo.ProveedorEvidencias60=M
end
return M
