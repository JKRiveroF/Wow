-- E-R26: adaptador. Alpha 20 (A191-005): en el TOC; MotorEquipo60 lo usa para leer objetos. API de R60 por inyeccion.
-- Evidencia externa se entrega explicitamente; no se convierte un indicio en una regla.
local M={}
local function entero(v) return type(v)=='number' and v==v and v>=0 and v<2147483648 and v%1==0 end
local function numero(v) return type(v)=='number' and v==v and v>-math.huge and v<math.huge end
local function texto(v) return type(v)=='string' and v~='' end
local function call(f,...) if type(f)~='function' then return false end;return pcall(f,...) end
local function res(s,m,d) return {estado=s,motivo=m,datos=d} end
local function idlink(s) if not texto(s) then return nil end; local i=tonumber(s:match('^item:(%d+)[:|]') or s:match('|Hitem:(%d+)[:|]') or s:match('^item:(%d+)$'));if entero(i) and i>0 then return i end end
local slots={INVTYPE_HEAD={1},INVTYPE_NECK={2},INVTYPE_SHOULDER={3},INVTYPE_CHEST={5},INVTYPE_ROBE={5},INVTYPE_WAIST={6},INVTYPE_LEGS={7},INVTYPE_FEET={8},INVTYPE_WRIST={9},INVTYPE_HAND={10},INVTYPE_FINGER={11,12},INVTYPE_TRINKET={13,14},INVTYPE_CLOAK={15},INVTYPE_WEAPON={16,17},INVTYPE_2HWEAPON={16},INVTYPE_WEAPONMAINHAND={16},INVTYPE_WEAPONOFFHAND={17},INVTYPE_HOLDABLE={17},INVTYPE_SHIELD={17},INVTYPE_RANGED={18},INVTYPE_RANGEDRIGHT={18},INVTYPE_THROWN={18},INVTYPE_RELIC={18}}
local combatSlots={1,2,3,5,6,7,8,9,10,11,12,13,14,15,16,17,18}
local function cloneRule(v) if type(v)~='table' then return v end;local o={};for k,x in pairs(v) do o[k]=x end;return o end
function M.Nuevo(util,api,elegibilidad,evidencias,sellos,build)
  local A={};util=util or {};api=api or {};evidencias=evidencias or {};sellos=sellos or {}
  function A.Leer(obj)
    local id=type(obj)=='number' and obj or idlink(obj)
    if not entero(id) or id==0 then return res('pendiente','identidad') end
    if sellos[id]==true then return res('noaplica','noequipable',{id=id,equipable=false}) end
    local ok,i=call(util.InfoObjeto,obj)
    if not ok or type(i)~='table' then return res('pendiente','info') end
    if idlink(i.enlace)~=id or (type(obj)=='string' and i.enlace~=obj) then return res('pendiente','identidad') end
    if not texto(i.nombre) or not entero(i.nivelReq) or not entero(i.nivel) or not entero(i.clase) or not entero(i.subclase) or type(i.ranura)~="string" then return res('pendiente','metadatos') end
    local d={id=id,nombre=i.nombre,enlace=i.enlace,nivel=i.nivelReq,ilvl=i.nivel,claseObjeto=i.clase,subclase=i.subclase,tipoRanura=i.ranura,fuente='cliente'}
    if entero(i.calidad) then d.calidad=i.calidad end
    if i.ranura=='INVTYPE_NON_EQUIP' or i.ranura=='' then return res('noaplica','noequipable',d) end
    if not slots[i.ranura] or (i.clase~=2 and i.clase~=4) then return res('pendiente','tipo_ranura',d) end
    d.equipable=true;d.ranuras={};for _,s in ipairs(slots[i.ranura]) do d.ranuras[s]=true end
    d.dosManos=i.ranura=='INVTYPE_2HWEAPON';d.requiereDual=i.ranura=='INVTYPE_WEAPON' or i.ranura=='INVTYPE_WEAPONOFFHAND'
    local so,stats=call(util.Estadisticas,i.enlace)
    if not so or type(stats)~='table' or next(stats)==nil then return res('pendiente','estadisticas',d) end
    d.stats={};for k,v in pairs(stats) do if not texto(k) or not numero(v) then return res('pendiente','estadisticas',d) end;d.stats[k]=v end
    local ev=evidencias[id]
    -- Un tooltip sin texto rojo no acredita restricciones ocultas. La evidencia debe corresponder al build e identidad.
    if type(ev)~='table' or ev.id~=id or not texto(build) or ev.build~=build or ev.restriccionesConfirmadas~=true or not texto(ev.fuente) then return res('pendiente','restricciones',d) end
    if ev.nivel~=d.nivel or ev.tipoRanura~=d.tipoRanura or ev.claseObjeto~=d.claseObjeto or ev.subclase~=d.subclase then return res('pendiente','discrepancia',d) end
    for _,k in ipairs({'clase','faccion','especializacion','competencia','requisitoUsoAdicional','grupoUnico','limiteUnico','artisan'}) do d[k]=cloneRule(ev[k]) end
    d.restriccionesConfirmadas=true;d.fuenteRestricciones=ev.fuente
    -- Se registran por separado la valoración y la completitud del tooltip/estadísticas.
    d.coberturaStats=ev.coberturaStats==true;d.efectosValorados=ev.efectosValorados==true;d.conjuntosValorados=ev.conjuntosValorados==true
    -- No usar puntuación base para una variante encantada o con otras modificaciones sin confirmación por enlace exacto.
    d.varianteValorada=ev.enlaceValorado==i.enlace
    return res('ok','lectura',d)
  end
  function A.Perfil(especializacion,extra)
    local ok,n=call(api.UnitLevel,'player');local c,_,cl=call(api.UnitClass,'player');local f,fac=call(api.UnitFactionGroup,'player')
    if not ok or not entero(n) or not c or not texto(cl) or not f or (fac~='Alliance' and fac~='Horde') or not texto(especializacion) then return res('pendiente','perfil') end
    local p={nivel=n,clase=cl,faccion=fac,especializacion=especializacion};local q,dual=call(api.CanDualWield);if q and type(dual)=='boolean' then p.dual=dual end
    -- No se deduce competencia, rango ni ampliación Artisan por clase o reputación.
    if type(extra)=='table' then for _,k in ipairs({'competencias','rangoPvP','artisanAmpliado','requiereDosDagas','copiasDisponibles'}) do p[k]=cloneRule(extra[k]) end end
    return res('ok','perfil',p)
  end
  function A.ConfiguracionActual()
    local o={};for _,s in ipairs(combatSlots) do
      local ok,e=call(api.GetInventoryItemLink,'player',s);local oi,i=call(api.GetInventoryItemID,'player',s)
      if not ok or not oi or (e==nil and i~=nil) or (e~=nil and (not entero(i) or i==0 or idlink(e)~=i)) then return res('pendiente','ranura_'..s) end
      if e then local r=A.Leer(e);if r.estado~='ok' then return res('pendiente','ranura_'..s..'_'..r.motivo) end;o[s]=r.datos end
    end
    return res('ok','configuracion',o)
  end
  function A.Candidato(obj,p,piezas,destino,origen,modo)
    local r=A.Leer(obj);if r.estado~='ok' then return r end
    if type(elegibilidad)~='table' or type(p)~='table' or type(piezas)~='table' or p.configuracionCompleta~=true then return res('pendiente','contexto') end
    local u=elegibilidad.Uso(r.datos,p);if u.estado~='elegible' then return u end
    if not entero(destino) or not r.datos.ranuras[destino] then return res('noaplica','ranura') end
    local final={};for s,i in pairs(piezas) do final[s]=i end;final[destino]=r.datos
    if destino==16 and r.datos.dosManos then final[17]=nil end
    local v=elegibilidad.Configuracion(final,p);if v.estado~='elegible' then return v end
    -- Un anillo, abalorio o arma ya equipado no acredita una segunda copia.
    for s,i in pairs(final) do
      if s~=destino and i.id==r.datos.id then
        local n=type(p.copiasDisponibles)=='table' and p.copiasDisponibles[i.id]
        if not entero(n) then return res('pendiente','copias') end
        if n<2 then return res('noaplica','copias') end
      end
    end
    local o=elegibilidad.Obtencion(origen,p,modo);if o.estado~='elegible' then return o end
    return res('elegible','candidato',{item=r.datos,final=final})
  end
  return A
end
-- Cierre 10.1.0: registro al cargar el TOC; conserva el retorno para pruebas puras.
local _, GL = ...
if type(GL)=="table" and type(GL.N60)=="table" then
 GL.N60.MotoresEquipo=GL.N60.MotoresEquipo or {}
 GL.N60.MotoresEquipo.AdaptadorEquipo60=M
end
return M
