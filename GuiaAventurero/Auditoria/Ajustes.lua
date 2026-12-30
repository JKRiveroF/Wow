local _, GL = ...
function GL.CrearFilaAuditoria(padre)
  local function tr(es,en) return GL.ingles and en or es end
  local fila=CreateFrame("Frame",nil,padre)
  fila.altoFila=178
  fila:SetHeight(174)
  local titulo=GL.Texto(fila,"GameFontNormal")
  titulo:SetPoint("TOPLEFT",fila,"TOPLEFT",0,-4)
  local resumen=GL.Texto(fila,"GameFontHighlightSmall")
  resumen:SetPoint("TOPLEFT",fila,"TOPLEFT",0,-23)
  resumen:SetPoint("TOPRIGHT",fila,"TOPRIGHT",0,-23)
  resumen:SetJustifyH("LEFT")
  local motor,confirmar,fallo
  local function ultimo()
    local db=GuiaAventureroAuditoria
    if type(db)=="table" and type(db.lotes)=="table" then return db.lotes[db.ultimo] end
  end
  local intensivo=ultimo() and ultimo().intensivo or false
  local iniciar,modo,reintentar,borrar
  local function pintar()
    if not fila:IsVisible() then return end
    local lote=ultimo()
    local activo=motor and motor.activa
    local estado=tr("Desactivada","Off")
    if fallo or (lote and lote.error) then estado=tr("Revisar datos o versión","Check data or build")
    elseif activo then estado=motor.combate and tr("En combate","In combat") or tr("En curso","Running")
    elseif lote then estado=tr("En pausa","Paused") end
    local n,c,p,u,d=0,0,0,0,0
    if lote then
      for _,r in pairs(lote.datos) do
        if r.intentos>0 then n=n+1 end
        if r.estado=="completo" then c=c+1
        elseif r.estado=="parcial" then p=p+1
        elseif r.estado=="no_disponible" then u=u+1 end
        d=d+#(r.diferencias or {})
      end
      if not activo and c+p+u==678 then estado=tr("Finalizada","Finished") end
    end
    titulo:SetText(tr("Auditoría de equipo · ","Gear audit · ")..estado)
    if lote then
      resumen:SetText(string.format(tr("Consultados %d/678 · Pendientes %d\nCompletos %d · Parciales %d\nNo disponibles %d · Diferencias %d\nConsultas %d · Tiempo activo %ds\nÚltimo lote %s · %s",
        "Checked %d/678 · Pending %d\nComplete %d · Partial %d\nUnavailable %d · Differences %d\nQueries %d · Active time %ds\nLast batch %s · %s"),
        n,678-c-p-u,c,p,u,d,lote.consultas,lote.segundos,lote.build,lote.idioma))
    else
      resumen:SetText(tr("678 objetos · Lectura voluntaria\nSe pausa en combate. Puedes reanudarla\ntras volver a entrar. Los datos se guardan\naparte del progreso del personaje.",
        "678 items · Optional scan\nPauses in combat. Resume after login.\nAudit data is stored separately from\ncharacter progress."))
    end
    iniciar.texto:SetText(activo and tr("Pausar","Pause") or (lote and tr("Reanudar","Resume") or tr("Iniciar","Start")))
    modo.texto:SetText(intensivo and tr("Intensivo","Intensive") or tr("Ligero","Light"))
    borrar.texto:SetText(confirmar and tr("Confirmar borrado","Confirm deletion") or tr("Borrar auditoría","Delete audit"))
    if activo or p+u==0 then reintentar:Disable() else reintentar:Enable() end
    if activo or not GuiaAventureroAuditoria then borrar:Disable() else borrar:Enable() end
  end
  local function ejecutar(repetir)
    confirmar=nil
    if not motor then motor=GL.CrearColaAuditoria(pintar) end
    fallo=not motor
    if not motor then pintar(); return end
    if motor.activa then motor.Pausar() else motor.Iniciar(intensivo,repetir) end
  end
  local function boton(label,fn,izq,y,ayuda)
    local b=GL.CrearBoton(fila,label,fn,nil,21)
    if izq then
      b:SetPoint("TOPLEFT",fila,"TOPLEFT",0,y)
      b:SetPoint("RIGHT",fila,"CENTER",-2,0)
    else
      b:SetPoint("TOPRIGHT",fila,"TOPRIGHT",0,y)
      b:SetPoint("LEFT",fila,"CENTER",2,0)
    end
    if GL.Ayuda then GL.Ayuda(b,label,ayuda) end
    return b
  end
  iniciar=boton(tr("Auditoría","Audit"),function() ejecutar(false) end,true,-113,
    tr("Solo consulta fichas. Pausar detiene las lecturas. Una captura completa aún requiere revisión.",
       "Reads item records only. Pause stops queries. Complete captures still require review."))
  modo=boton(tr("Ritmo","Rate"),function()
    confirmar=nil
    intensivo=not intensivo
    if motor then motor.lote.intensivo=intensivo end
    pintar()
  end,false,-113,tr("Ligero, hasta 1 consulta por segundo. Intensivo, hasta 5. Una por fotograma.",
    "Light allows up to 1 query per second. Intensive allows up to 5. One per frame."))
  reintentar=boton(tr("Reintentar","Retry"),function() ejecutar(true) end,true,-138,
    tr("Reabre solo los parciales y no disponibles y continúa los pendientes.",
       "Retries only partial and unavailable records and resumes pending items."))
  borrar=boton(tr("Borrar auditoría","Delete audit"),function()
    if motor and motor.activa then return end
    if confirmar then
      motor,GuiaAventureroAuditoria,confirmar,fallo=nil,nil,nil,nil
      intensivo=false
    else confirmar=true end
    pintar()
  end,false,-138,tr("Pulsa dos veces para eliminar solo los lotes de auditoría de la cuenta en todos los idiomas y versiones.",
    "Click twice to erase only the account's audit batches across all languages and builds."))
  fila:SetScript("OnShow",pintar)
  fila:SetScript("OnHide",function() confirmar=nil end)
  fila.Actualizar=function() end
  pintar()
  return fila
end
