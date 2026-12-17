-- E-R47: coordinador ampliado. Alpha 20 (A191-005): instalado; MotorEquipo60 lo usa (Modo, Investigar, Evaluar).
-- No registra proveedores.
-- Orquesta los módulos originales E-R25–27; no reemplaza Comparador60.lua.
local M={}
local function pending(m) return {estado='pendiente',motivo=m} end
local function text(x) return type(x)=='string' and x~='' end
local function id(x) return type(x)=='number' and x>0 and x<2147483648 and x%1==0 end
function M.Modo(ctx)
 if type(ctx)~='table' or ctx.version~=1 then return nil end
 if ctx.modalidad=='pve' and ctx.fase=='prebanda' then return 'pre_raid' end
 if ctx.modalidad=='pve' and ctx.fase=='bis' then return 'pve' end
 if ctx.modalidad=='pvp' and ctx.fase==nil then return 'pvp' end
end
-- En esta prueba sólo se admite procedencia explícitamente acreditada por ID, no
-- una fuente dependiente de variante. No deducir alcance ni trasladar datos de otro build.
local function evaluar(d,ctx,req)
 local modo=M.Modo(ctx)
 if not modo or not text(d.build) or not text(ctx.clase) or not text(ctx.especializacion) or not text(ctx.faccion) or type(ctx.nivel)~='number' or ctx.nivel<60 then return pending('contexto_selector') end
 if type(req)~='table' or not id(req.id) then return pending('identidad') end
 local o=req.origen
 if type(o)~='table' or o.id~=req.id or o.build~=d.build or o.confirmada~=true or o.alcance~='id' or not text(o.fuente) then return pending('identidad_origen') end
 local perfil=d.A.Perfil(ctx.especializacion,req.perfilExtra)
 if perfil.estado~='ok' or type(perfil.datos)~='table' then return pending('perfil_cliente') end
 local p=perfil.datos
 if p.clase~=ctx.clase or p.faccion~=ctx.faccion or p.nivel~=ctx.nivel or p.especializacion~=ctx.especializacion then return pending('contexto_cambiado') end
 -- E-R35: sólo las vías especializadas declaradas pasan por el motor adicional.
 -- La evidencia de la lectura pertenece al mismo personaje, build y perfil.
 if o.via~=nil then
  local l=req.lecturaObtencion
  if type(l)~='table' or l.build~=d.build or l.lecturaConfirmada~=true or l.clase~=p.clase or l.especializacion~=p.especializacion or l.faccion~=p.faccion or l.nivel~=p.nivel or l.rangoPvP~=p.rangoPvP then return pending('lectura_obtencion_contexto') end
  if type(d.O)~='table' or type(d.O.Evaluar)~='function' then return pending('motor_obtencion') end
  local via=d.O.Evaluar(d.E,req.id,d.build,o,l,modo)
  if type(via)~='table' then return pending('motor_obtencion') end
  if via.estado~='elegible' then return via end
 end
 local c=d.A.ConfiguracionActual()
 if c.estado~='ok' or type(c.datos)~='table' then return pending('configuracion_cliente') end
 -- Sólo la lectura completa de las ranuras habilita este indicador.
 p.configuracionCompleta=true
 local eleg=d.E.Configuracion(c.datos,p)
 if eleg.estado~='elegible' then return eleg end
 local can=d.A.Candidato(req.id,p,c.datos,req.ranura,o,modo)
 if can.estado~='elegible' then return can end
 if type(can.datos)~='table' or type(can.datos.item)~='table' or can.datos.item.id~=req.id then return pending('identidad_candidato') end
 local ch=d.C.Cambios(c.datos,can.datos.final,p,d.build,d.membresia,d.reglas)
 if ch.estado~='umbrales' then return pending('conjuntos_'..tostring(ch.motivo)) end
 -- Evitar sumar bonificaciones a estadísticas con posibles solapamientos/caps.
 -- No ocultar la pérdida de un bonus aunque el score de atributos aumente.
 if #ch.ganadas>0 or #ch.perdidas>0 then return {estado='pendiente',motivo='interacciones_conjunto',cambios=ch} end
 -- E-R34: no puntuar, ni siquiera sin caps declarados, sin revisión contextual.
 local lc=req.contextoLimites
 if type(lc)~='table' or lc.build~=d.build or lc.nivel~=p.nivel then return pending('contexto_limite_build_nivel') end
 if type(d.L)~='table' or type(d.L.Comparar)~='function' then return pending('motor_limites') end
 -- E-R47: every item/variant in both configurations needs explicit effect coverage.
 -- Never inject AP/SP, proc averages or aura values into the API stats.
 if type(d.F)~='table' or type(d.F.Validar)~='function' then return pending('motor_cobertura_efectos') end
 local fx=d.F.Validar(d.X,c.datos,can.datos.final,p,modo,d.build,req.contextoEfectos,lc,req.evidenciaEfectos)
 if type(fx)~='table' then return pending('motor_cobertura_efectos') end
 if fx.estado~='validado_estructural' then return fx end
 local val=d.L.Comparar(d.V,c.datos,can.datos.final,p,modo,req.pesos,lc,req.evidenciaLimites)
 if val.estado~='teorico' then return val end
 -- Los efectos individuales/escenarios y la certificación histórica siguen abiertos.
 -- Una puntuación teórica nunca se transforma aquí en una recomendación.
 return {estado='teorico',modalidad=modo,valoracion=val,cambios=ch,efectos=fx}
end
function M.Evaluar(d,ctx,req)
 if type(d)~='table' then return pending('dependencias') end
 local ok,r=pcall(evaluar,d,ctx,req)
 if not ok or type(r)~='table' then return pending('error_motor') end
 return r
end
-- Frontera segura del contrato v1. El prototipo no contiene datos certificados;
-- por tanto ni siquiera un estado ok recibido externamente habilita filas.
function M.ResultadoSelector(r)
 if type(r)~='table' then return {estado='error',elementos={},total=0} end
 local s=r.estado
 if s~='pendiente' and s~='error' and s~='especializacion' and s~='sindatos' then s='pendiente' end
 return {estado=s,elementos={},total=0}
end
-- E-R48: consulta documental independiente de Evaluar y del selector.
-- No promueve una lectura parcial a una evidencia de restricciones o de ranking.
function M.Investigar(d,id)
 if type(d)~='table' or type(d.P)~='table' or type(d.P.Consultar)~='function' then return pending('proveedor_evidencias') end
 local ok,r=pcall(d.P.Consultar,id,d.build,d.A)
 if not ok or type(r)~='table' or r.estado~='pendiente' or r.aptoRanking~=false or r.aptoAlta~=false then return pending('proveedor_evidencias') end
 return r
end
-- Cierre 10.1.0: registro al cargar el TOC; conserva el retorno para pruebas puras.
local _, GL = ...
if type(GL)=="table" and type(GL.N60)=="table" then
 GL.N60.MotoresEquipo=GL.N60.MotoresEquipo or {}
 GL.N60.MotoresEquipo.CoordinadorEquipo60=M
end
return M
