-- Reglas de uso y de acceso separadas. Motor puro cargado desde el TOC.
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
-- La variante de dos dagas se solicita expresamente. No se infiere de la rama.
-- Los tipos provienen del adaptador. No deducir entrenamiento de la clase.
function M.Manos(principal, secundaria, p)
  if type(p)~='table' then return verdict('pendiente','perfil') end
  if principal~=nil then
    if type(principal)~='table' or type(principal.dosManos)~='boolean' then return verdict('pendiente','manos') end
    if principal.dosManos and secundaria~=nil then return verdict('noaplica','dos_manos') end
    if principal.claseObjeto~=2 then return verdict('pendiente','tipo_principal') end
  end
  if secundaria~=nil then
    if type(secundaria)~='table' or type(secundaria.requiereDual)~='boolean' then return verdict('pendiente','dual') end
    if secundaria.dosManos==true then return verdict('noaplica','dos_manos') end
    if secundaria.requiereDual then
      if secundaria.claseObjeto~=2 or not principal then return verdict('pendiente','pareja') end
      if p.clase=='SHAMAN' or p.dual==false then return verdict('noaplica','dual') end
      if p.dual~=true then return verdict('pendiente','dual') end
    elseif secundaria.claseObjeto~=4 or
        (secundaria.tipoRanura~='INVTYPE_SHIELD' and secundaria.tipoRanura~='INVTYPE_HOLDABLE') then
      return verdict('pendiente','tipo_secundaria')
    end
  end
  if p.requiereDosDagas==true then
    if not principal or not secundaria or not secundaria.requiereDual then return verdict('noaplica','dos_dagas') end
    if not validInt(principal.subclase) or not validInt(secundaria.subclase) then return verdict('pendiente','dos_dagas') end
    if principal.subclase~=15 or secundaria.subclase~=15 then return verdict('noaplica','dos_dagas') end
  end
  return verdict('elegible','manos')
end

-- Se recibe la configuracion FINAL, no la lista de piezas salientes.
-- Slots 16/17 manos, 11/12 anillos, 13/14 abalorios. ranuras es un mapa acreditado.
-- Toda pieza debe contener su grupoUnico (false si no tiene), limite y artisan (bool).
function M.Configuracion(piezas,p)
  if type(piezas)~='table' or type(p)~='table' or p.configuracionCompleta~=true then return verdict('pendiente','configuracion') end
  local counts,limits={},{};local artisan=0
  for slot,item in pairs(piezas) do
    if not validInt(slot) or slot<1 or slot>19 or type(item)~='table' or type(item.ranuras)~='table' then return verdict('pendiente','ranura') end
    if item.ranuras[slot]~=true then return verdict('noaplica','ranura') end
    local u=M.Uso(item,p);if u.estado~='elegible' then return u end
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
  local manos=M.Manos(piezas[16],piezas[17],p)
  if manos.estado~='elegible' then return manos end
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
local function enlaceCoherente(item)
  local link=item.enlace
  if type(link)~="string" then return false end
  local id=link:match("^|Hitem:(%d+):[^|]*|h.-|h$") or link:match("^|c%x%x%x%x%x%x%x%x|Hitem:(%d+):[^|]*|h.-|h|r$")
  return tonumber(id)==item.id
end
-- El equipo actual admite ranuras vacías. Un objetivo evaluable de nivel 60
-- exige todos los puestos de combate, con la salvedad de las dos manos.
-- El llamante aporta las pruebas de uso y acceso de cada variante por modo.
function M.Objetivo(piezas,p,modo,pruebas)
  if type(p)~="table" or p.nivel~=60 or type(p.build)~="string" or p.build==""
     or type(p.clase)~="string" or p.clase=="" or type(p.especializacion)~="string" or p.especializacion==""
     or (p.faccion~="Alliance" and p.faccion~="Horde") or type(pruebas)~="table"
     or (modo~="pre_raid" and modo~="pve" and modo~="pvp") then return verdict("pendiente","contexto_objetivo") end
  local cfg=M.Configuracion(piezas,p)
  if cfg.estado~="elegible" then return cfg end
  if piezas[4] or piezas[19] then return verdict("noaplica","cosmetico") end
  local cantidad,orden={},{}
  for s=1,18 do
    if s~=4 and not (s==17 and piezas[16].dosManos) then
      local item=piezas[s]
      if not item then return verdict("pendiente","falta_"..s) end
      if item.build~=p.build or not enlaceCoherente(item) then
        return verdict("pendiente","variante_"..s)
      end
      local o=pruebas[s]
      if type(o)~="table" or o.id~=item.id or o.enlace~=item.enlace or o.build~=p.build or o.modo~=modo
         or o.clase~=p.clase or o.especializacion~=p.especializacion or o.faccion~=p.faccion
         or type(o.fuente)~="string" or o.fuente=="" or o.accesoVerificado~=true then
        return verdict("pendiente","prueba_"..s)
      end
      local acceso=M.Obtencion(o,p,modo)
      if acceso.estado~="elegible" then return acceso end
      cantidad[item.id]=(cantidad[item.id] or 0)+1
      if cantidad[item.id]>1 then
        local n=type(p.copiasDisponibles)=="table" and p.copiasDisponibles[item.id]
        if not validInt(n) then return verdict("pendiente","copias") end
        if n<cantidad[item.id] then return verdict("noaplica","copias") end
      end
      orden[#orden+1]=s
    end
  end
  return {estado="estructura",puestos=orden,modo=modo,aptoRanking=false}
end

-- Las bolsas contienen cantidades por enlace, sin las piezas equipadas.
-- La coincidencia de variante es literal. Cambiar los anillos o abalorios de
-- lado conserva el progreso. Una lectura parcial no se trata como bolsa vacía.
function M.ProgresoObjetivo(piezas,p,modo,pruebas,lectura)
  local objetivo=M.Objetivo(piezas,p,modo,pruebas)
  if objetivo.estado~="estructura" then return objetivo end
  if type(lectura)~="table" or lectura.build~=p.build or lectura.completa~=true
     or type(lectura.equipado)~="table" or type(lectura.bolsas)~="table" then
    return verdict("pendiente","inventario")
  end
  local faltas,usados,reservas={},{},{}
  local equipados,disponibles=0,0
  local function coincide(s,x)
    local visto=lectura.equipado[s]
    if not usados[s] and visto and visto.id==x.id and visto.enlace==x.enlace then
      usados[s]=true
      return true
    end
  end
  for s=1,18 do
    if s~=4 then
      local a=lectura.equipado[s]
      if a~=false and (type(a)~="table" or not validInt(a.id) or a.id==0 or not enlaceCoherente(a)) then
        return verdict("pendiente","inventario_"..s)
      end
    end
  end
  if piezas[16].dosManos and lectura.equipado[16] and lectura.equipado[16].enlace==piezas[16].enlace
     and lectura.equipado[17] then return verdict("pendiente","inventario_manos") end
  for _,s in ipairs(objetivo.puestos) do
    local x=piezas[s]
    local otro=(s==11 or s==13) and s+1 or (s==12 or s==14) and s-1
    if coincide(s,x) or (otro and coincide(otro,x)) then
      equipados=equipados+1
    else
      local cant=lectura.bolsas[x.enlace]
      if cant==nil then cant=0 end
      if not validInt(cant) then return verdict("pendiente","cantidad") end
      local n=reservas[x.enlace] or 0
      if n<cant then
        reservas[x.enlace]=n+1
        disponibles=disponibles+1
      else faltas[#faltas+1]=s end
    end
  end
  return {estado="progreso",total=#objetivo.puestos,equipados=equipados,enBolsas=disponibles,
          faltan=faltas,modo=modo,aptoRanking=false}
end
-- Simulador puro de coste de una familia JcJ. El estado de cada ID debe
-- ser explícito, incluida la cantidad cero. No decide la elegibilidad de uso.
-- Cada fila representa un solo canje de una azul y un sello por una épica.
function M.PresupuestoJcJ(plan,p,recursos)
  if type(p)~="table" or p.modo~="pvp" or type(p.build)~="string" or p.build==""
     or type(p.clase)~="string" or p.clase=="" or (p.faccion~="Alliance" and p.faccion~="Horde")
     or type(plan)~="table" or not next(plan) then return verdict("pendiente","contexto_jcj") end
  if type(recursos)~="table" or recursos.completa~=true or recursos.build~=p.build
     or recursos.faccion~=p.faccion or recursos.clase~=p.clase or type(recursos.objetos)~="table"
     or type(recursos.marcas)~="table" or not validInt(recursos.honor) then
    return verdict("pendiente","recursos")
  end
  local honor,marcas,rango,nivel,pendientes=0,{},0,0,0
  local usados,familia={}
  local validos={[1]=true,[3]=true,[5]=true,[6]=true,[7]=true,[8]=true,[9]=true,[10]=true}
  for slot,x in pairs(plan) do
    if not validos[slot] or type(x)~="table" or x.ranura~=slot or x.clase~=p.clase or x.faccion~=p.faccion
       or x.build~=p.build or x.modo~="pvp" or type(x.familia)~="string" or x.familia==""
       or (familia and familia~=x.familia) or type(x.fuente)~="string" or x.fuente=="" then
      return verdict("pendiente","identidad_jcj")
    end
    familia=x.familia
    for _,k in ipairs({"azul","sello","epico"}) do
      local id=x[k]
      if not validInt(id) or id==0 or usados[id] then return verdict("pendiente","id_jcj") end
      usados[id]=true
    end
    local cantidad=recursos.objetos
    if not validInt(cantidad[x.epico]) then return verdict("pendiente","inventario_jcj") end
    if cantidad[x.epico]==0 then
      if x.canjeConfirmado~=true or not validInt(x.nivelCanje) or not validInt(x.rangoCanje) then
        return verdict("pendiente","canje")
      end
      if not validInt(cantidad[x.azul]) or not validInt(cantidad[x.sello]) then
        return verdict("pendiente","inventario_jcj")
      end
      pendientes=pendientes+1
      rango=math.max(rango,x.rangoCanje)
      nivel=math.max(nivel,x.nivelCanje)
      if cantidad[x.azul]==0 then
        if x.ofertaAzulConfirmada~=true or not validInt(x.honorAzul) or not validInt(x.marca)
           or x.marca==0 or not validInt(x.cantidad) or x.cantidad==0
           or not validInt(x.nivelAzul) or not validInt(x.rangoAzul) then
          return verdict("pendiente","oferta_azul")
        end
        honor=honor+x.honorAzul
        marcas[x.marca]=(marcas[x.marca] or 0)+x.cantidad
        rango=math.max(rango,x.rangoAzul)
        nivel=math.max(nivel,x.nivelAzul)
      end
      if cantidad[x.sello]==0 then
        if x.ofertaSelloConfirmada~=true or not validInt(x.honorSello)
           or not validInt(x.rangoSello) or not validInt(x.nivelSello) then
          return verdict("pendiente","oferta_sello")
        end
        honor=honor+x.honorSello
        rango=math.max(rango,x.rangoSello)
        nivel=math.max(nivel,x.nivelSello)
      end
    end
  end
  local faltan={}
  for k,n in pairs(marcas) do
    if not validInt(recursos.marcas[k]) then return verdict("pendiente","saldo_marcas") end
    faltan[k]=math.max(0,n-recursos.marcas[k])
  end
  return {estado="presupuesto",familia=familia,pendientes=pendientes,honor=honor,marcas=marcas,
    faltaHonor=math.max(0,honor-recursos.honor),faltanMarcas=faltan,nivelRequerido=nivel,
    rangoRequerido=rango,aptoRanking=false}
end
-- Coste de las manos objetivo a nivel 60, con distancia opcional. El perfil
-- describe el objetivo, no el nivel actual. La lectura suma bolsas y equipo
-- por enlace exacto. No se reutiliza una misma copia al planificar dos armas.
function M.PresupuestoArmasJcJ(piezas,p,ofertas,recursos)
  if type(piezas)~="table" or type(p)~="table" or p.modo~="pvp" or p.nivel~=60
     or type(p.clase)~="string" or p.clase=="" or type(p.especializacion)~="string" or p.especializacion==""
     or (p.faccion~="Alliance" and p.faccion~="Horde") or type(p.build)~="string" or p.build==""
     or type(ofertas)~="table" then return verdict("pendiente","contexto_armas") end
  for s,x in pairs(piezas) do
    if (s~=16 and s~=17 and s~=18) or type(x)~="table" or x.build~=p.build
       or not enlaceCoherente(x) then return verdict("pendiente","variante_arma") end
  end
  local a,b,d=piezas[16],piezas[17],piezas[18]
  if not a or (not a.dosManos and not b) then return verdict("pendiente","faltan_manos") end
  local cfg=M.Configuracion(piezas,p)
  if cfg.estado~="elegible" then return cfg end
  if (a.dosManos and a.tipoRanura~="INVTYPE_2HWEAPON")
     or (not a.dosManos and a.tipoRanura~="INVTYPE_WEAPON" and a.tipoRanura~="INVTYPE_WEAPONMAINHAND")
     or (b and b.requiereDual and b.tipoRanura~="INVTYPE_WEAPON" and b.tipoRanura~="INVTYPE_WEAPONOFFHAND")
     or (d and (d.claseObjeto~=2 or (d.tipoRanura~="INVTYPE_RANGED" and d.tipoRanura~="INVTYPE_RANGEDRIGHT"))) then
    return verdict("pendiente","tipo_arma")
  end
  if type(recursos)~="table" or recursos.completa~=true or recursos.build~=p.build
     or recursos.faccion~=p.faccion or recursos.clase~=p.clase or type(recursos.porEnlace)~="table"
     or type(recursos.marcas)~="table" or not validInt(recursos.honor) then
    return verdict("pendiente","recursos")
  end
  local usadas,marcas,faltan={},{},{}
  local honor,rango,nivel,pendientes=0,0,0,0
  for s=16,18 do
    local x=piezas[s]
    if x then
      local k=x.enlace
      local copias=recursos.porEnlace[k]
      if not validInt(copias) then return verdict("pendiente","inventario_armas") end
      usadas[k]=(usadas[k] or 0)+1
      if usadas[k]>copias then
        local o=ofertas[k]
        if type(o)~="table" or o.confirmada~=true or o.build~=p.build or o.id~=x.id
           or o.enlace~=k or o.modo~="pvp" or o.faccion~=p.faccion or not validInt(o.npc) or o.npc==0
           or type(o.fuente)~="string" or o.fuente=="" or not validInt(o.honor) or o.honor==0
           or not validInt(o.marca) or o.marca==0 or not validInt(o.cantidad) or o.cantidad==0
           or not validInt(o.rangoCompra) or not validInt(o.nivelCompra) or o.nivelCompra>60 then
          return verdict("pendiente","oferta_arma")
        end
        if not validInt(recursos.marcas[o.marca]) then return verdict("pendiente","saldo_marcas") end
        honor=honor+o.honor
        marcas[o.marca]=(marcas[o.marca] or 0)+o.cantidad
        faltan[o.marca]=math.max(0,marcas[o.marca]-recursos.marcas[o.marca])
        rango=math.max(rango,o.rangoCompra)
        nivel=math.max(nivel,o.nivelCompra)
        pendientes=pendientes+1
      end
    end
  end
  return {estado="presupuesto",honor=honor,faltaHonor=math.max(0,honor-recursos.honor),
    marcas=marcas,faltanMarcas=faltan,pendientes=pendientes,nivelRequerido=nivel,
    rangoRequerido=rango,aptoRanking=false}
end
-- Cierre 10.1.0: registro al cargar el TOC; conserva el retorno para pruebas puras.
local _, GL = ...
if type(GL)=="table" and type(GL.N60)=="table" then
 GL.N60.MotoresEquipo=GL.N60.MotoresEquipo or {}
 GL.N60.MotoresEquipo.Elegibilidad60=M
end
return M
