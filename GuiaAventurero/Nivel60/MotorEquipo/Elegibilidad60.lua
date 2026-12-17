-- E-R25: motor puro, candidato para conciliacion; no se carga desde el TOC.
-- No consulta API ni sustituye GL.EquipoUtil. Los datos deben venir de un adaptador
-- que certifique restricciones completas. nil significa desconocido, no libre.
local M = {}
local function validInt(v) return type(v)=='number' and v==v and v>=0 and v<2147483648 and v%1==0 end
local function verdict(state,reason) return {estado=state,motivo=reason} end
local function allowed(rule,value)
  if rule==true then return true end -- libre acreditado
  if type(rule)~='table' or type(value)~='string' then return nil end
  return rule[value]==true
end
-- Evalua uso, no obtencion. Rango, reputacion y profesion de adquisicion se tratan aparte.
function M.Uso(item,p)
  if type(item)~='table' or type(p)~='table' or not validInt(item.id) or item.id==0 then return verdict('pendiente','identidad') end
  if item.equipable==false then return verdict('noaplica','noequipable') end
  if item.equipable~=true or item.restriccionesConfirmadas~=true then return verdict('pendiente','restricciones') end
  if not validInt(item.nivel) or not validInt(p.nivel) then return verdict('pendiente','nivel') end
  if p.nivel<item.nivel then return verdict('noaplica','nivel') end
  for _,k in ipairs({'clase','faccion','especializacion'}) do
    local a=allowed(item[k],p[k]);if a==nil then return verdict('pendiente',k) elseif not a then return verdict('noaplica',k) end
  end
  if item.competencia~=false then -- false = no requerida, acreditado
    if type(item.competencia)~='string' or type(p.competencias)~='table' or p.competencias[item.competencia]==nil then return verdict('pendiente','competencia') end
    if p.competencias[item.competencia]~=true then return verdict('noaplica','competencia') end
  end
  if item.requisitoUsoAdicional~=false then return verdict('pendiente','requisito_adicional') end
  return verdict('elegible','uso')
end
-- Se recibe la configuracion FINAL, no la lista de piezas salientes.
-- Slots 16/17 manos, 11/12 anillos, 13/14 abalorios. ranuras es un mapa acreditado.
-- Toda pieza debe contener su grupoUnico (false si no tiene), limite y artisan (bool).
function M.Configuracion(piezas,p)
  if type(piezas)~='table' or type(p)~='table' or p.configuracionCompleta~=true then return verdict('pendiente','configuracion') end
  local counts,limits={},{};local artisan=0;local dosManos=false
  for slot,item in pairs(piezas) do
    if not validInt(slot) or slot<1 or slot>19 or type(item)~='table' or type(item.ranuras)~='table' then return verdict('pendiente','ranura') end
    if item.ranuras[slot]~=true then return verdict('noaplica','ranura') end
    local u=M.Uso(item,p);if u.estado~='elegible' then return u end
    if slot==16 then if type(item.dosManos)~='boolean' then return verdict('pendiente','manos') end;dosManos=item.dosManos end
    if slot==17 and item.requiereDual==true then if p.dual==nil then return verdict('pendiente','dual') elseif p.dual~=true then return verdict('noaplica','dual') end end
    if slot==17 and type(item.requiereDual)~='boolean' then return verdict('pendiente','dual') end
    if item.grupoUnico~=false then
      local g,l=item.grupoUnico,item.limiteUnico
      if type(g)~='string' or g=='' or not validInt(l) or l<1 then return verdict('pendiente','unicidad') end
      if limits[g] and limits[g]~=l then return verdict('pendiente','limite_discrepante') end
      limits[g]=l;counts[g]=(counts[g] or 0)+1
      if counts[g]>l then return verdict('noaplica','unicidad') end
    end
    if type(item.artisan)~='boolean' then return verdict('pendiente','artisan') end
    if item.artisan then artisan=artisan+1 end
  end
  if dosManos and piezas[17] then return verdict('noaplica','dos_manos') end
  if artisan>1 then
    if artisan>2 then return verdict('noaplica','artisan') end
    if type(p.artisanAmpliado)~='boolean' then return verdict('pendiente','artisan') end
    if not p.artisanAmpliado then return verdict('noaplica','artisan') end
  end
  return verdict('elegible','configuracion')
end
-- Pre-Raid estricto != acceso comercial. El rango PvP no se trata como requisito de equipar.
function M.Obtencion(o,p,modo)
  if type(o)~='table' or type(p)~='table' or o.confirmada~=true then return verdict('pendiente','origen') end
  if modo~='pre_raid' and modo~='pve' and modo~='pvp' then return verdict('pendiente','modo') end
  if type(o.dependeBanda)~='boolean' then return verdict('pendiente','banda') end
  if modo=='pre_raid' and o.dependeBanda then return verdict('noaplica','banda') end
  if type(o.rangoPvP)~='number' then return verdict('pendiente','rango') end
  if not validInt(o.rangoPvP) then return verdict('pendiente','rango') end
  if o.rangoPvP>0 then
    if not validInt(p.rangoPvP) then return verdict('pendiente','rango') end
    if p.rangoPvP<o.rangoPvP then return verdict('noaplica','rango') end
  end
  if o.otrosRequisitosCumplidos~=true then return verdict('pendiente','acceso') end
  return verdict('elegible','obtencion')
end
-- Cierre 10.1.0: registro al cargar el TOC; conserva el retorno para pruebas puras.
local _, GL = ...
if type(GL)=="table" and type(GL.N60)=="table" then
 GL.N60.MotoresEquipo=GL.N60.MotoresEquipo or {}
 GL.N60.MotoresEquipo.Elegibilidad60=M
end
return M
