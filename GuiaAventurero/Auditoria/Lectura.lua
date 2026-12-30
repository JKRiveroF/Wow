-- El archivo solo registra una fábrica. No consulta el cliente al cargarse.
local _, GL = ...
function GL.CrearLecturaAuditoria()
  local function num(v)
    return type(v)=="number" and v==v and v>-math.huge and v<math.huge
  end
  local function texto(v) return type(v)=="string" and v~="" end
  local function decimal(s) return s and tonumber((s:gsub(",","."))) end
  local function limpiar(t)
    return t:gsub("|c%x%x%x%x%x%x%x%x",""):gsub("|r",""):gsub("\194\160"," "):lower()
  end
  local function info(r)
    local f = C_Item and C_Item.GetItemInfo or GetItemInfo
    if r.ronda==2 and type(GetItemInfo)=="function" then f=GetItemInfo end
    if not f then return "sin_api_info" end
    local nombre,enlace,calidad,nivel,req,tipo,subtipo,pila,ranura,icono,precio,clase,subclase,vinculo,expansion,setID,reactivo,descripcion = f(r.id)
    if not texto(nombre) then return "cache" end
    if not texto(enlace) or tonumber(enlace:match("|Hitem:(%d+)[:|]"))~=r.id
       or not enlace:find("|h["..nombre.."]|h",1,true) then return "identidad" end
    local o = r.observado
    if o.enlace and o.enlace~=enlace then return "otra_variante" end
    o.nombre,o.enlace=nombre,enlace
    for k,v in pairs({calidad=calidad,nivel_objeto=nivel,nivel_requerido=req,pila=pila,icono=icono,
        precio=precio,clase=clase,subclase=subclase,vinculo=vinculo,expansion=expansion,setID=setID}) do
      if num(v) and v>=0 then o[k]=v end
    end
    if type(ranura)=="string" then o.ranura=ranura end
    if texto(tipo) then o.tipo=tipo end
    if texto(subtipo) then o.subtipo=subtipo end
    if texto(descripcion) then o.descripcion=descripcion end
    if type(reactivo)=="boolean" then o.reactivo=reactivo end
  end

  local function stats(r)
    local f=C_Item and C_Item.GetItemStats or GetItemStats
    if r.ronda==2 and type(GetItemStats)=="function" then f=GetItemStats end
    if not f then return "sin_api_stats" end
    local valores=f(r.observado.enlace)
    if type(valores)~="table" or not next(valores) then return "sin_stats" end
    local t,mal={},false
    for k,v in pairs(valores) do
      if texto(k) and num(v) then t[k]=v else mal=true end
    end
    if next(t) then r.observado.estadisticas=t end
    if mal then return "stats_incompletas" end
    r.statsLeidas=true
  end

  -- Se conservan las dos columnas literales, incluso si no reconocemos el idioma.
  local function tooltip(r)
    local f=C_TooltipInfo and C_TooltipInfo.GetHyperlink
    local otro=C_TooltipInfo and C_TooltipInfo.GetItemByID
    if not f and not otro then return "sin_api_tooltip" end
    local o=r.observado
    local data
    if otro and (not f or r.ronda==2) then data=otro(r.id) else data=f(o.enlace) end
    if type(data)~="table" or type(data.lines)~="table" or #data.lines==0 then return "sin_tooltip" end
    if data.itemID and data.itemID~=r.id then return "id_tooltip" end
    if texto(data.hyperlink) and tonumber(data.hyperlink:match("item:(%d+)"))~=r.id then return "id_tooltip" end
    if Enum and Enum.TooltipDataType and Enum.TooltipDataType.Item and data.type
       and data.type~=Enum.TooltipDataType.Item then return "tipo_tooltip" end
    local lines,mal={},false
    for i,x in ipairs(data.lines) do
      local l={}
      if type(x.leftText)=="string" then l.izq=x.leftText end
      if type(x.rightText)=="string" then l.der=x.rightText end
      if num(x.type) then l.tipo=x.type end
      if not l.izq and not l.der then mal=true end
      for _,t in ipairs({l.izq or "",l.der or ""}) do
        if (RETRIEVING_ITEM_INFO and t==RETRIEVING_ITEM_INFO)
           or t:find("Retrieving item",1,true) or t:find("Recuperando informaci",1,true) then mal=true end
      end
      lines[i]=l
    end
    if not lines[1].izq or not limpiar(lines[1].izq):find(limpiar(o.nombre),1,true) then return "nombre_tooltip" end
    if not o.tooltip or #lines>=#o.tooltip or (not mal and #lines>1) then o.tooltip=lines end
    if mal or #lines<2 then return "tooltip_incompleto" end
    r.textoLeido=true
  end

  local function contar(r)
    local f=C_Item and C_Item.GetItemCount or GetItemCount
    local n=f(r.id,true)
    if not num(n) or n<0 or n%1~=0 then return "cantidad_desconocida" end
    r.observado.cantidadConBanco=n
    r.observado.horaCantidad=r.hora
  end
  local function uso(r)
    local f=C_Item and C_Item.GetItemSpell or GetItemSpell
    local nombre,id=f(r.observado.enlace)
    if texto(nombre) then r.observado.hechizo=nombre end
    if num(id) and id>0 then r.observado.hechizoID=id end
    if not r.observado.hechizoID then return "sin_hechizo_de_uso" end
  end
  local function usoEnTexto(r)
    for _,l in ipairs(r.observado.tooltip or {}) do
      local t=limpiar(l.izq or "")
      if t:match("^use:") or t:match("^uso:") or t:match("^usar:") then return true end
    end
  end

  local function analizar(r,ref,idioma)
    local o=r.observado
    local d={requisitos={},efectos={},bonos={}}
    r.derivado=d
    for i,linea in ipairs(o.tooltip or {}) do
      if i>1 then
        local t=limpiar((linea.izq or "").." "..(linea.der or "")):match("^%s*(.-)%s*$")
        if t:match("^requires") or t:match("^requiere") or t:match("^requisito") or t:match("^classes:")
          or t:match("^clases:") or t:match("^razas:") or t:match("^races:") or t:match("^unique") or t:match("^único") then
          d.requisitos[#d.requisitos+1]=i
        end
        local umbral=t:match("^%((%d+)%)%s*set") or t:match("^%((%d+)%)%s*conjunto")
        if umbral then d.bonos[#d.bonos+1]={linea=i,umbral=tonumber(umbral)} end
        if t:match("^equip") or t:match("^use:") or t:match("^uso:") or t:match("^usar:") or t:match("^al golpear")
          or t:match("^probabilidad") or t:match("^chance on hit") or t:match("^on hit") then d.efectos[#d.efectos+1]=i end
        local izquierda=limpiar(linea.izq or ""):match("^%s*(.-)%s*$")
        local arm=izquierda:match("^(%d+) armor$") or izquierda:match("^(%d+) de armadura$") or izquierda:match("^(%d+) p%. de armadura$")
          or izquierda:match("^armadura:?%s+(%d+)$") or izquierda:match("^(%d+) armadura$")
        if arm then d.armadura=tonumber(arm) end
        if o.clase==2 then
          local min,max=t:match("^(%d+)%s*%-%s*(%d+)")
          if not min then min,max=t:match("^daño:?%s*(%d+)%s*%-%s*(%d+)") end
          if min and (t:find("damage",1,true) or t:find("daño",1,true)) and not d.dano_min then
            d.dano_min,d.dano_max=tonumber(min),tonumber(max)
          end
          local v=t:match("speed%s*:?%s*(%d+[.,]?%d*)") or t:match("velocidad%s*:?%s*(%d+[.,]?%d*)")
          if v then d.velocidad=decimal(v) end
          if t:find("damage per second",1,true) or t:find("daño por segundo",1,true) or t:find(" dps",1,true) then
            local valor=t:match("^%s*%(?(%d+[.,]?%d*)")
            if valor then d.dps=decimal(valor) end
          end
        end
      end
    end
    if d.dano_min and d.dano_max and d.velocidad and d.velocidad>0 and d.dano_max>=d.dano_min then
      d.dps_calculado=(d.dano_min+d.dano_max)/(2*d.velocidad)
    end
    local faltan={}
    r.faltan=faltan
    local function falta(k) faltan[#faltan+1]=k end
    for _,k in ipairs({"nombre","enlace","calidad","nivel_objeto","nivel_requerido","ranura","clase","subclase"}) do
      if o[k]==nil then falta(k) end
    end
    r.infoLeida=#faltan==0
    if not r.textoLeido then falta("tooltip") end
    if not r.statsLeidas then falta("estadisticas") end
    if o.clase==2 then
      for _,k in ipairs({"dano_min","dano_max","velocidad","dps"}) do if not d[k] then falta(k) end end
    end
    if o.clase==4 and o.subclase and o.subclase>=1 and o.subclase<=6
        and not d.armadura and not (o.estadisticas and o.estadisticas.RESISTANCE0_NAME) then falta("armadura") end
    if ref.grupo:match("^tier_") then
      if not o.setID or o.setID==0 then falta("setID"); r.infoLeida=false end
      if #d.bonos==0 then falta("bonos") end
    end
    -- Al reintentar una ficha parcial se reutilizan los campos ya leídos.
    for _,k in ipairs(faltan) do
      if k=="armadura" or k=="bonos" or k=="dano_min" or k=="dano_max" or k=="velocidad" or k=="dps" then
        r.textoLeido=nil
      end
    end
    r.diferencias={}
    local function comparar(campo,a,b)
      if a and b and a~=b then
        r.diferencias[#r.diferencias+1]={campo=campo,referencia=a,observado=b}
      end
    end
    comparar("ilvl_publicado",tonumber(ref.ilvl_publicado),o.nivel_objeto)
    if idioma=="enUS" or idioma=="enGB" then comparar("nombre",ref.nombre,o.nombre) end
  end
  return {info=info,stats=stats,tooltip=tooltip,analizar=analizar,contar=contar,uso=uso,usoEnTexto=usoEnTexto,
    solicitar=function(r) C_Item.RequestLoadItemDataByID(r.id) end}
end
