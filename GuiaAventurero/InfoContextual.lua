-- InfoContextual.lua: informacion adicional de objetos en sus tooltips.
-- No modifica objetos ni automatiza acciones; solo añade datos informativos.
local _, GL = ...
if type(GL) ~= "table" then return end
local L = GL.L

local function Activo()
  return type(GuiaAventureroDB) == "table" and GuiaAventureroDB.infoContextual ~= false
end

local function Cabecera() return GL.ingles and "You have:" or "Tienes:" end   -- con dos espacios detrás: así la reconoce el filtro de secciones repetidas

local function AmpliarObjeto(tooltip)
  if not Activo() or not tooltip or not tooltip.GetItem then return end
  -- rc3 (RC2-REAL-003B): en los objetivos de nivel 60 la guía ya pone su sección propia (sin repetir nivel, tipo ni ranura)
  if GL.QoL and GL.QoL.TooltipPlan and GL.QoL.TooltipPlan(tooltip) then return end
  local ok, nombre, enlace = pcall(tooltip.GetItem, tooltip)
  if not ok or not enlace then return end
  local obtener = (C_Item and C_Item.GetItemInfo) or GetItemInfo
  if not obtener then return end
  local datos = { pcall(obtener, enlace) }
  if not datos[1] then return end
  local lineas = {}
  -- 9.7.4: cuántos tienes en total (bolsas y banco) y cuántos guardan tus otros personajes
  local id = tonumber(tostring(enlace):match("item:(%d+)"))
  local contar = (C_Item and C_Item.GetItemCount) or GetItemCount
  if id and contar then
    local okB, bolsas = pcall(contar, id)
    local okT, todo = pcall(contar, id, true)
    bolsas = (okB and tonumber(bolsas)) or 0
    local banco = math.max(0, ((okT and tonumber(todo)) or bolsas) - bolsas)
    local otros = {}
    if GL.ContarObjetoCuenta then
      local okC, lista = pcall(GL.ContarObjetoCuenta, id)
      for _, p in ipairs(okC and lista or {}) do
        if p.propio then
          if banco == 0 and p.banco > 0 then banco = p.banco end   -- el banco que viste la última vez que lo abriste
        elseif p.mochila + p.banco > 0 then
          otros[#otros+1] = p.n .. " " .. (p.mochila + p.banco)
        end
      end
    end
    -- prueba 07: una sola línea con quién lo tiene. El nivel, el requisito y el tipo ya los pone el juego.
    local puesto = bolsas == 1 and IsEquippedItem and select(2, pcall(IsEquippedItem, id)) == true
    if bolsas > 0 and not puesto then lineas[#lineas+1] = L"bolsas " .. bolsas end
    if banco > 0 then lineas[#lineas+1] = L"banco " .. banco end
    for _, t in ipairs(otros) do lineas[#lineas+1] = t end
  end
  if #lineas == 0 then return end
  tooltip:AddLine(Cabecera() .. "  |cffd9d9d9" .. table.concat(lineas, " · ") .. "|r", 0.41, 0.80, 0.94, true)
  tooltip:Show()
end

if GL.EngancharTooltipObjeto then GL.EngancharTooltipObjeto(AmpliarObjeto, L"información de objetos", Cabecera, true) end
