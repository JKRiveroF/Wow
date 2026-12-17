-- E-R49: resolución documental de nombre. Módulo aislado, sin TOC ni caché persistente.
local M={}
local function txt(s)return type(s)=='string' and s:match('%S')~=nil end
local function validID(i)return type(i)=='number' and i>0 and i<2147483648 and i%1==0 end
local function linkID(s)if not txt(s)then return nil end;return tonumber(s:match('^item:(%d+)[:|]') or s:match('|Hitem:(%d+)[:|]') or s:match('^item:(%d+)$'))end
local locales={enUS=true,enGB=true,esES=true,esMX=true}
function M.Resolver(i,locale,api,documental)
 local r={id=i,localeSolicitado=locale,estado='pendiente',traduccionCertificada=false,aptoRanking=false,aptoAlta=false}
 if not validID(i) or not locales[locale] then r.motivo='contexto';return r end
 if type(api)=='table' and type(api.GetLocale)=='function' and type(api.InfoObjeto)=='function' then
  local ok,l=pcall(api.GetLocale);if ok and l==locale then
   local read,d=pcall(api.InfoObjeto,i)
   if read and type(d)=='table' and linkID(d.enlace)==i and txt(d.nombre) then
    r.nombre=d.nombre;r.estado='observado_cliente';r.fuente='cliente';r.localeObservado=l
    -- Even an English-looking name read in esES is an observation, not proof of translation.
    return r
   end
  end
 end
 if type(documental)=='table' and documental.id==i and txt(documental.nombre_en) and txt(documental.fuente) then
  r.nombre=documental.nombre_en;r.estado='respaldo_documental_en';r.fuente=documental.fuente;r.localeObservado='en_no_especificado';r.motivo='nombre_cliente_no_disponible';return r
 end
 r.motivo='nombre_no_acreditado';return r
end
-- Cierre 10.1.0: registro al cargar el TOC; conserva el retorno para pruebas puras.
local _, GL = ...
if type(GL)=="table" and type(GL.N60)=="table" then
 GL.N60.MotoresEquipo=GL.N60.MotoresEquipo or {}
 GL.N60.MotoresEquipo.NombreEquipo60=M
end
return M
