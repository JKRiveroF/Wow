-- E-R34, prototipo independiente: valida contexto de un límite antes de delegar a Valoracion60.
-- No incluye límites de Forever ni verifica por sí mismo la veracidad de una fuente.
local M={}
local function txt(s) return type(s)=='string' and s~='' end
local function num(n) return type(n)=='number' and n==n and n>-math.huge and n<math.huge end
local function integer(n) return num(n) and n%1==0 end
local function fail(m) return {estado='pendiente',motivo=m} end
local keys={'build','nivel','nivelObjetivo','tipoObjetivo','clase','especializacion','faccion','modo','configArmas','tipoAtaque','posicion','firmaTalentos','firmaRacial','firmaBuffs','firmaObjetivo','firmaBase'}
local opcionales={'criatura','zona','faseDia'}
local function contexto(c)
 if type(c)~='table' then return false end
 for _,k in ipairs(keys) do if k~='nivel' and k~='nivelObjetivo' and not txt(c[k]) then return false end end
 if c.nivel~=60 or not integer(c.nivelObjetivo) or c.nivelObjetivo<1 then return false end
 if c.faccion~='Alliance' and c.faccion~='Horde' then return false end
 for _,k in ipairs(opcionales) do if c[k]~=nil and not txt(c[k]) then return false end end
 if c.tipoObjetivo~='jugador' and c.tipoObjetivo~='mazmorra' and c.tipoObjetivo~='banda' and c.tipoObjetivo~='criatura' then return false end
 if c.tipoAtaque~='fisico' and c.tipoAtaque~='hechizo' and c.tipoAtaque~='auto_doble' and c.tipoAtaque~='mixto' and c.tipoAtaque~='desconocido' then return false end
 if c.modo~='pve' and c.modo~='pvp' and c.modo~='pre_raid' then return false end
 if (c.modo=='pvp')~=(c.tipoObjetivo=='jugador') then return false end
 return true
end
local function coincide(a,b)
 if not contexto(a) or not contexto(b) then return false end
 for _,k in ipairs(keys) do if a[k]~=b[k] then return false end end
 for _,k in ipairs(opcionales) do if a[k]~=b[k] then return false end end
 return true
end
function M.Validar(p,modo,w,c,pruebas)
 if not contexto(c) or type(p)~='table' or c.clase~=p.clase or c.especializacion~=p.especializacion or c.modo~=modo or c.faccion~=p.faccion or c.nivel~=p.nivel then return fail('contexto_limite') end
 if type(w)~='table' or type(w.limites)~='table' or type(w.baseSinEquipo)~='table' or w.limitesConfirmados~=true or type(pruebas)~='table' then return fail('evidencia_limite') end
 -- No reutilizar ponderaciones de otro objetivo, build, arma, zona o perfil.
 if not coincide(c,w.contexto) or w.confirmado~=true or not txt(w.fuente)
    or w.modo~=modo or w.clase~=p.clase or w.especializacion~=p.especializacion then return fail('contexto_pesos') end
 -- Incluso la ausencia de límites necesita una revisión para el escenario concreto.
 if not coincide(c,pruebas.contexto) or pruebas.revisionCompleta~=true or not txt(pruebas.fuente) then return fail('revision_limites') end
 if type(pruebas.campos)~='table' then return fail('evidencia_limite') end
 for k,v in pairs(w.limites) do
  if not txt(k) then return fail('unidad_o_base') end
  local e=pruebas.campos[k]
  if type(e)~='table' or e.acreditado~=true or not txt(e.fuente) or not coincide(c,e.contexto) then return fail('evidencia_campo') end
  if not num(v) or v<0 or v~=e.valor or not num(w.baseSinEquipo[k]) or w.baseSinEquipo[k]~=e.baseSinEquipo or e.unidad~='unidad_api_verificada' or e.claveAPI~=k then return fail('unidad_o_base') end
  -- A threshold for a single combat outcome is not a hard cap on total utility.
  if e.tipo~='saturacion_total' or e.otrosBeneficios~=false or e.contextosMixtos~=false then return fail('limite_no_total') end
  if string.find(string.upper(k),'DEFENSE',1,true) or string.find(string.upper(k),'CRIT',1,true) then return fail('umbral_no_saturacion') end
  if string.find(string.upper(k),'HIT',1,true) and (c.tipoAtaque=='mixto' or c.tipoAtaque=='desconocido') then return fail('golpe_contexto_mixto') end
 end
 for k in pairs(pruebas.campos) do if w.limites[k]==nil then return fail('campo_no_aplicado') end end
 return {estado='validado_estructural',contexto=c}
end
-- El vínculo con los enlaces impide aplicar a una pareja los límites de otra.
-- false acredita una mano vacía. nil indica que se desconoce.
local function armas(items,prueba)
 if type(items)~='table' or type(prueba)~='table' then return false end
 for s=16,18 do
  local x=items[s]
  if x==nil then
   if prueba[s]~=false then return false end
  elseif type(x)~='table' or not txt(x.enlace) or x.enlace~=prueba[s] then return false end
 end
 return true
end
function M.Comparar(Valoracion,antes,despues,p,modo,w,c,e)
 local r=M.Validar(p,modo,w,c,e)
 if r.estado~='validado_estructural' then return r end
 if not armas(antes,e.armasAntes) or not armas(despues,e.armasDespues) then return fail('configuracion_armas') end
 if type(Valoracion)~='table' or type(Valoracion.Comparar)~='function' then return fail('motor') end
 return Valoracion.Comparar(antes,despues,p,modo,w)
end
-- Cierre 10.1.0: registro al cargar el TOC; conserva el retorno para pruebas puras.
local _, GL = ...
if type(GL)=="table" and type(GL.N60)=="table" then
 GL.N60.MotoresEquipo=GL.N60.MotoresEquipo or {}
 GL.N60.MotoresEquipo.ContextoLimites60=M
end
return M
