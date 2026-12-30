-- E-R26: valoración teórica de configuraciones; no hay pesos numéricos de Forever inventados.
-- El conjunto de pesos debe estar acreditado para clase, especialización y modo.
local M={}
local function num(v) return type(v)=='number' and v==v and v>-math.huge and v<math.huge end
local function text(v) return type(v)=='string' and v~='' end
local function fail(m) return {estado='pendiente',motivo=m} end
local function total(piezas,w)
  if type(piezas)~='table' then return nil,'configuracion' end
  local stats={}
  for slot,i in pairs(piezas) do
    if type(slot)~="number" or slot%1~=0 or slot<1 or slot>19 then return nil,"ranura" end
    if type(i)~='table' or type(i.stats)~='table' or next(i.stats)==nil or i.coberturaStats~=true or i.efectosValorados~=true or i.conjuntosValorados~=true or i.varianteValorada~=true then return nil,'cobertura' end
    -- No asumir equivalencia de dos representaciones de poder de hechizos.
    if i.stats.ITEM_MOD_SPELL_POWER_SHORT~=nil and i.stats.ITEM_MOD_SPELL_DAMAGE_DONE_SHORT~=nil then return nil,'alias_hechizos' end
    for k,v in pairs(i.stats) do
      -- Las claves por mano son internas y se derivan una sola vez del DPS de la API.
      if k=='DPS_VARITA' or k=='DPS_DISTANCIA' or k=='DPS_DOS_MANOS' or k=='DPS_PRINCIPAL' or k=='DPS_SECUNDARIA' then return nil,'dps_duplicado' end
      if k=='ITEM_MOD_DAMAGE_PER_SECOND_SHORT' then
        -- No sumar DPS de armas distintas bajo un único peso: varita, distancia, mano y dos manos.
        if i.claseObjeto~=2 or not num(i.subclase) or i.subclase<0 or i.subclase%1~=0 then return nil,'dps_arma' end
        if slot==18 and i.subclase==19 then k='DPS_VARITA'
        elseif slot==18 then k='DPS_DISTANCIA'
        elseif slot==16 and i.dosManos==true then k='DPS_DOS_MANOS'
        elseif slot==16 and i.dosManos==false then k='DPS_PRINCIPAL'
        elseif slot==17 and i.dosManos==false then k='DPS_SECUNDARIA'
        else return nil,'dps_arma' end
      end
      if not text(k) or not num(v) or not num(w.pesos[k]) then return nil,'estadistica' end
      stats[k]=(stats[k] or 0)+v;if not num(stats[k]) then return nil,'estadistica' end
    end
  end
  if stats.ITEM_MOD_SPELL_POWER_SHORT~=nil and stats.ITEM_MOD_SPELL_DAMAGE_DONE_SHORT~=nil then return nil,'alias_hechizos' end
  local t=0
  for k,v in pairs(stats) do local cap=w.limites[k];if cap~=nil then
    local base=w.baseSinEquipo[k];if not num(base) or base<0 then return nil,'base_limite' end
    if not num(base+v) then return nil,'base_limite' end
    v=math.min(base+v,cap)-math.min(base,cap)
  end;t=t+v*w.pesos[k] end
  if not num(t) then return nil,'puntuacion' end
  return t
end
function M.Comparar(antes,despues,p,modo,w)
  if type(p)~='table' or p.configuracionCompleta~=true or (modo~='pve' and modo~='pvp' and modo~='pre_raid') then return fail('contexto') end
  if type(w)~='table' or w.confirmado~=true or w.clase~=p.clase or w.especializacion~=p.especializacion or w.modo~=modo or not text(w.fuente) or type(w.pesos)~='table' or next(w.pesos)==nil or w.limitesConfirmados~=true or type(w.limites)~='table' or type(w.baseSinEquipo)~='table' then return fail('perfil_pesos') end
  for k,v in pairs(w.pesos) do if not text(k) or not num(v) then return fail('perfil_pesos') end end
  for k,v in pairs(w.limites) do if not text(k) or not num(v) or v<0 or w.pesos[k]==nil or not num(w.baseSinEquipo[k]) or w.baseSinEquipo[k]<0 then return fail('limite') end end
  local a,ea=total(antes,w);if a==nil then return fail(ea) end
  local b,eb=total(despues,w);if b==nil then return fail(eb) end
  local d=b-a;if not num(d) then return fail('puntuacion') end
  -- Diferencia de puntuación, no DPS ni una certificación BiS. Nunca recomendar directamente.
  return {estado='teorico',antes=a,despues=b,diferencia=d,modalidad=modo,fuente=w.fuente}
end
-- Cierre 10.1.0: registro al cargar el TOC; conserva el retorno para pruebas puras.
local _, GL = ...
if type(GL)=="table" and type(GL.N60)=="table" then
 GL.N60.MotoresEquipo=GL.N60.MotoresEquipo or {}
 GL.N60.MotoresEquipo.Valoracion60=M
end
return M
