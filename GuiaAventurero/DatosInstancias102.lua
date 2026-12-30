-- DatosInstancias102.lua (10.2.0, ampliado en la 10.2.1): lo que la auditoría de mazmorras y bandas ha podido acreditar por encima de
-- DatosWowhead.lua, DatosBandas94.lua, MapasBandas102.lua y Mazmorras.lua: identificadores de PNJ, botín por jefe, encuentros
-- que faltaban, misiones, niveles, entradas, mecánicas por papel y enemigos a vigilar.
-- Data from ForeverDB.net (https://foreverdb.net), build 1.60.1.71542: GPL-3.0 con atribución (artículo 7(b)).
-- También: QuestieDB para Forever (GPL-3.0) y la base Classic de CMaNGOS (GPL-3.0).
-- Generado por herramientas/instancias102/escribe.py: no se edita a mano. Nada está certificado dentro del juego.
-- Creado por JKRiveroF.
local _, GL = ...
if type(GL) ~= "table" or type(GL.WH) ~= "table" or type(GL.WH.jefes) ~= "table" then return end
local function Txt(es, en) return GL.ingles and en or es end

-- Por línea: nombre | PNJ (+ = encuentro nuevo) | nombre inglés | muertes vistas en Forever | altas id:porcentaje (? = por
-- contrastar, g = publicado en guías de Forever) | retirados | por contrastar | confirmados (g = por guía) | hechizos con sus
-- etiquetas (F = visto en registros de Forever, G = citado por guías de Forever, P = de Forever, probable según ForeverDB) | inmune:resiste | número de su texto en
-- TextosInstancias1021_es.lua y _en.lua. «@clave|ficha» abre una instancia; la ficha es la página de ForeverDB.net (! = guía).
local JEFES = [==[
@Bancal del Creador|3001-shapers-terrace
Titanosaurio|253201||3|||||||76
Pezuñatrueno|261812||3|||||||77
Crestaveneno|261813||3|||||||78
Matriarca cuernoatroz|262127||3|285951g||||||79
Cenizas|261974||2|||||||80
Rey Op|261993|||280026?,280027?||||||324
Garfanieve|262297||2|||||||81
Rayo|262081||2|||||1240682P,1242440P,1244981P,1248147P,1269404P||83
Vitrix|272561||2|280029g||||||82
Izha'Rel y Tor'Rel|253218|Izha'Rel and Tor'Rel|3|||||||84
Nanaya|261809||2|273128,273116g|||272028g,285952g|||85
Botín sin jefe concreto|+|||287045g,287040g,287038g,252938g,287042g,287043g,287044g,287046g,14318g,287037g,287039g,287041g,15682g,15686g,15684g
@Salón de los Feudales|3065-the-hall-of-thanes
Faldrim Yunquemar|||29|||||1292602P||23
Magmatus|||27|||||||24
Saqueo|||26|||||||25
Durgen Martillo Funesto|||25|||||||26
@Cumbre de Roca Negra|229-blackrock-spire
Inferior: Alto Señor Omokk|9196||32|13284:9.4,13285:6.2||||8269jG,10101pG||224
Inferior: Cazador de las Sombras Vosh'gajin|9236||31|||||16098aciG,16708dm,16097admG||225
Inferior: Maestro de guerra Voone|9237||31|||||15615,10966p,15284lG,15708w,15618s,16075s||226
Inferior: Madre Telabrasada|10596||31|249521:25.8,13185:6.5||||16468avG,16104kmsG,16103x||228
Inferior: Urok Aullapocalipsis|10584||8|||||16508artG,16509,15580,16473||229
Inferior: Intendente Zigris|9736||30|16680:16.7,16683:16.7,16696:13.3,16703:13.3,16713:13.3,16735:10,16673:6.7,16716,273115||||15504h,16497asG,15609ar,16496||230
Inferior: Halycon|10220||29|||||13738,8876||231
Inferior: Gizrul el esclavista|10268||29|22313:17.2,16735:6.9||||8269jG,16128eG,16495||232
Inferior: Señor Supremo Vermiothalak|9568||29|272018:24.1||||11130ap,23511a,20691lG,12887kpG||233
Superior: Piroguardián brasadivino|9816||37|249520:37.8,16681:8.1,13371:21.6,249429:8.1||||23462aG,23341a,20228,13376aF,16536mF,16079aF|4:|234
Superior: Solakar Corona de Fuego|10264|||||||16727asG,16556||235
Superior: Goraluk Yunquegrieta|10899|||||||6253sG,16172,15580||236
Superior: Jed Observarrunas (raro)|10509|||||||15749fp,11972,14516||237
Superior: Gyth|10339|||||||20667k,20712k,18763ms|:124|238
Superior: Jefe de Guerra Desgarro Puño Negro|10429||36|12953:25,12960:22.2,16669:19.4,22225:19.4,12952:13.9,249429:8.3,12630g||||8269j,13736F,15708wF,15284l,23931amoG,16359kF,16390ikF,10101pF,16350kmsF,16328xF,15754lF,15589aF||239
Superior: La Bestia|10430||36|273109:5.6||||1223758P,14100atF,16785apF,16636fpF,16788F,15506u,20477,16144F,15570mF||240
Superior: General Drakkisath|10363||34|272017:26.5||||16789jF,12097F,16805dF,15548amo,16419aF,15284l,23462a,15754lF,15588amoF,9573ikG,20691lG,23023dkG,23931amoG||241
Superior: Lord Valthalak (invocado)|16042||3|22335,22343,22337,22342,22336,22340,22339|22267,22269,22268,22253,12602,13098,13141,13142,16666,16674,16688,16690,16700,16706,16721,16726,16730,15730,13519,12592|||8269j,27249xF,27382F,27286gF,27338aF,27383aF||242
Inferior: Mor Pezuña Gris (invocado)|+16080|Lower: Mor Grayhoof (summoned)||22306,22319,22322,22325,22398,249519||||27737am,27527hiG,27532huG,27530aG,27543,27551a,27553s,27556,27564uzG,27567gi,27554l,27545j,27555,27557,27546||227
Inferior: Guardia vil ardiente (raro)|+10263|Lower: Burning Felguard (rare)||13181g,13182g||||16046ao,15548amo,15580||314
Inferior: Carnicero Cumbrerroca (raro)|+9219|Lower: Spirestone Butcher (rare)||12608g,13286g||||||311
Inferior: Señor de batalla Cumbrerroca (raro)|+9218|Lower: Spirestone Battle Lord (rare)||13284g,13285g||||||312
Inferior: Señor Magus Cumbrerroca (raro)|+9217|Lower: Spirestone Lord Magus (rare)||13261g,13282g,13283g||||6742ju,8365ju,13323dimG,15230i||313
Inferior: Bannok Hacha Macabra (raro)|+9596|Lower: Bannok Grimaxe (rare)||12621g,12634g,12637g,12838?||||13737w||308
Inferior: Colmillo de cristal (raro)|+10376|Lower: Crystal Fang (rare)||13184g,13185g,13218g||||||309
Inferior: Ghok Bashguud (raro)|+9718|Lower: Ghok Bashguud (rare)||13198g,13203g,13204g||||8269j,11972||310
@Zul'Gurub|309-zulgurub
Suma Sacerdotisa Jeklik||||||||22911fs,23918amn,22644a,12097,23954hi,24210,23974x
Sumo Sacerdote Venoxis||||||||23859,23895hu,23858ahm,23860im,3391,23861a,23537j,23979g
Suma Sacerdotisa Mar'li||||||||24099av,24300im,24109ju,3391,22911fs,24110anr,24082
Señor sangriento Mandokir||||||||24408fs,16856w,13736,19134at,24407,25104,23537j,24314
Gri'lek||||||||24646j,6524as
Hazza'rah||||||||24684g,24664ad,24685,24728x
Renataki||||||||24649,24699,24698as,3391
Wushoolay||||||||25033a,24819g,24680gi,24682k
Gahz'ranka||||||||16099ko,24326ap,22421ix
Sumo Sacerdote Thekal||||||||22859w,24185ju,22666mn,8269j,24189ap
Suma Sacerdotisa Arlokk||||||||24212m,12540s,24210
Jin'do el Malhechor||||||||24053dm,24309x,24306c,24262x,24466
Hakkar||||||||24327q,24178q,24318j,24687amn,24688av,19818,24324,24328a,24686s,24689j,24690s
@Maraudon|349-maraudon
Lord Lenguavil|12236||13|275864||||21655G,7964ams,21390lG,16100,674,21080,8817asG|:64|175
Noxxion|13282||12|17702g||||21687av,22916p,21547a|16:8|176
Latisable|12258||12|||||15584lG,8876,15978,15976G||177
Meshlok el Cosechador|12237|||||||13446,15593as,24375asG||179
Celebras el Maldito|12225||13|17740,17739,17191,251403g,254098g,252871g,254102g,252920g,252918g||||21807i,12747mrG,21968x,21793aioG||178
Derrumblo|12203||13|254106g,262890g,254096g,252871g,252920g,251403g,251404g,251405g||||21808as,5568a,18670p||180
Princesa Theradras|12201||17|17707,17710,17713,17711,17780g,254102g,254096g,252921g,254106g,252868g,251403g||||21832G,21869atG,8876,21909G|8:|183
Escamapodrida|13596||14|17730,258296,254100g,252871g,254106g,252919g,254098g,252920g,252868g||||16495G,15978,5697uG,131uG||182
Manitas Gizlock|13601||9|17719,17717,252919g,251403g,254102g,252869g,251404g||||29419at,9143aG,21833G,16100G||181
@Templo de Atal'Hakkar|109-sunken-temple
Atal'alarion|8580||10|10773,10780,10781,10782||||12887kpG,6524as||184
Loh'ro|5714|||10784g||||12782G,9205,13540,8242s,3639||292
Gasher|5713|||10783g||||13540,15580||189
Mijan|5717|||10783g||||13540,8148,8362hiu,11899ixG,12492hi||188
Zolo|5712|||||||13540,12058giG,12506x||187
Zul'Lor|5716|||10787g,10784g||||13540,15584l,12530amG||186
Hukku|5715|||||||12790x,13540,12279ci,9081ai,12471iG||185
Jammal'an el Profeta|5710||11|10804,10805,10803,273119||||12492hF,8376xF,12468aF,13540,12479,10893mG,12480cF||191
Ogom el Desdichado|5711|||||||12493c,11639m,12471i||190
Sastrón|5720||11|12243||||12884k,12882kpF,16359k|8:|192
Guadañasueños|5721||8|12243||||12884kF,12882kpF,16359k|8:|193
Hazzas|5722|||12243,10624||||12884k,12882kp|8:|194
Morphaz|5719||14|12243||||12884kF,12882kpF|8:|195
Sombra de Eranikus|5709||15|10847,272026||||12890msF,11876asG,12891kF,8876,3391F,16359kG|8:|293
Avatar de Hakkar|8443||10|||||12889acG,6607s,12888mqG,10893mG||294
Botín sin jefe concreto||||16216g,15733g
Alevín de Hakkar|+5708|Spawn of Hakkar||10801g,10802g||||12280iG||295
@Gnomeregan|90-gnomeregan
Grubbis|||29|||||||134
Radiactivo viscoso|||33||||||16:|135
Electrocutor 6000|||31|||||11082kG,15605,11085gG||136
Gopleamasa 9-60|||29|||||10887ap,5568a,8374kG||137
Embajador Hierro Negro (raro)||||||||12544u,184iu,10870x,9053i,3053a,16412G|:64|138
Mekigeniero Termochufe|||30|4415:3.3,4413,4411g,7192?,6672?||||11130apG||139
Botín sin jefe concreto|+|||9510g,9490g,9489g,9487g,9491g,9508g,9488g,9509g,9486g,9485g
@Castillo de Colmillo Oscuro|33-shadowfang-keep
Fel Steed / Shadow Charger||||||||7139as||320
Rethilgore|||47|270024:6.7||||7295gimrG||110
Zarpador el Carnicero|||45|251347:4.4||||7485||111
Barón Filargenta|||46|253948||||7068ciwG||112
Comandante Vallefont|||45|||||5588ms,1026iG||113
Odo el Cegato|||45|1483:6.7,6641:6.7,6642:6.7,251347:4.4,253948:4.4||||7481aG||114
Capitán Juramorte (raro)||||||||7165,15584lG,9080o||115
Fenrus el Devorador|||44|252793||||7125iv||116
Maestro de lobos Nandos|||45|1935:2.2||||7487x,7488x,7489x||117
Archimago Arugal|||45|251347:4.4||||7588iG,7803as,7621cqG||118
Botín sin jefe concreto|+|||1935g,3194g,2205g,2807g,1974g,2292g,1318g,1484g
@La Ciudad Sumergida|2970-the-drowned-city
Zul'Alai|||24|||||||46
Var'Taka|||19|||||||47
Elemental primigenio|||15|||||||48
Capitán Alzapavor||Captain Dreadrise|22|||||||49
Deathless Marrow|||17|||||||50
Min'loth la Serpiente|||17|||||||51
Umbra||||||||||52
Branquia||||||||||53
"Pyromancer" Braxton||||||||||54
Botín sin jefe concreto|+|||287002g,287003g,286999g,286998g,286997g,287006g,287000g,287005g,287004g,287001g
@Horado Rajacieno|47-razorfen-kraul
Roogug|||30|||||9532i,8270x||126
Médium Jargba|||32|||||14515imqG,9613iG||128
Aggem Malaespina|||34|3870:5.9,253986g||||6192j,8286x,14900hi||127
Señor Supremo Colmicarnero|||35|6679:42.9||||9128j,15548amo,7165||129
Agathelos el Furioso|||34|||||8260jG,8285as,8555,8269j||131
Cazador ciego (raro)||||||||||132
Clamor de Tierra Halmgar||||||||8270x,2484x,9532iG||130
Charlga Filonavaja|||36|||||8361bG,6077hu,8292gG,8358||133
Botín sin jefe concreto|+|||3569g,6679g,1488g,2264g,2039g,4438g,1975g,1976g,2549g,1727g,776g,1978g
@Ruinas de Lordaeron|2999-ruins-of-lordaeron
Colmimarchito||Witherfang|42|286978:5.1,286979:5.1||||3358vF||27
El barón|||45|||||1326990F,17307psF,5568aF||28
Viktor el Abyecto|||38|286981:5.4||||3358vF||29
El Abandonado||The Abandoned|40|286978:5.3,286980:5.3||||6136moF,1266011F,14907amrF||30
Bjork|||41|286977:7.9,286978:5.3,286980:5.3||||14099pF,1301635F||31
Rath'mael|||50|286977:4.7,286979:4.7||||13376aF,18399aiF||32
Capitán de Lordaeron (raro, Horda)||||||||||33
Botín sin jefe concreto|+|||286981g,286978g,286979g,286980g,286977g
@Profundidades de Roca Negra|230-blackrock-depths
Alto Interrogador Gerstahn|9018||13|11626,11624,22240,11625||||14032mG,14033iG,13704atG,12040u||196
Lord Roccor|9025||13|||||13729m,13728,6524asG|:12|197
Domador de jaurías Grebmar|9319||7|||||21049juG,13730a,15615||198
Gorosh el Endemoniado|9027|||||||15708wG,13736G,21049juG||199
Grisez|9028|||277117g||||6524asG,8269j||200
Eviscerador|9029|||||||14331G,15245aiG,7121bG,11740uG||201
Ok'thor el Rompedor|9030|||||||9433amG,13323dimG||202
Anub'shiah|9031|||||||13787u,15472i,15471nrG,12493c,15470acG,8994ims||203
Hedrum el Trepador|9032|||||||3609sv,15474arG,15475avG,745r,6751v||204
Theldren|16059|||22317g,22318g,22330g||||||205
Finoso Virunegro|9056||13|11841,22223,11842,11839||||8258,13953,15493hiG,15346u,11978||210
Piromántico Fruto del Saber|9024||15|||||15041uG,15095i,15616m,15038xG||206
Bael'Gar|9016||12|11807,11802,11805,11803||||23378G||212
Lord Incendius|9017||18|19268||||13900ai,14099pG,13899ai,26977acG|4:|211
Guarda Stilgiss|9041||13|11755,22242,276884||||15044uG,12674amrG,12675imoG,12544u||207
Verek|9042|||276884g||||15042c,8599j||208
General Forjainquina|9033||15|11816,11820,11821,11817,11464g|11815|||15572G,15088,15097||213
Señor Gólem Argelmach|8983||17|11823,11819,11669,11822,273127,273113,11465g||||15305gi,15605,15507uG|:8|214
Falange|9502||9|276879||||15588amoG,14099pG,15285aG||218
Hurley Negrálito|9537||13|18043,18044,22275,11735||||9573ik,14872j||216
Vigía Presaletal|9476||6|22256,22205,22254||||11971,15504h||209
Embajador Latifuego|9156||13|273122||||||219
Magmus|9938||17|277129g||||15593asG,15668ai||220
Emperador Dagran Thaurissan|9019||16|272019||||17492s,15636b||222
Ribbly Llavenrosca|+9543|Ribbly Screwspigot|11|11612,11742,2663,2662,11313g||||9080o,12540s||215
Plugger Aropatoso|+9499|Plugger Spazzring|5|12793,12791,276877,18653||||8994ms,12742mG,12739,13338cG,13787u,921||217
Los Siete|+9039|The Seven|14|11927,11923,11920,11922,11929,11921||||11971,15580,12169,15062,15044u,15244kmo,12674amr,12675imo,15087,15583,15092x,13787u,15245ai,12742im,12493c,14033i,12040u,15232i,15585hi,15586hi,11974u,15587i,9080o,15284l,13737w,12544u,8364ai,22766,12540s,15582,15581||221
Princesa Moira Barbabronce|+8929|Princess Moira Bronzebeard||12553,12554,12556,12557||||15587i,15654m,10934i,15586hi,13912,8362hiu||223
Panzor el Invencible (raro)|+8923|Panzor the Invincible (rare)||11785g,11787g,22245g,11786g||||9941zG|:124|307
Botín sin jefe concreto|+|||22205g,22255g,22256g,22254g,11922g,11926g,12557g,11925g,12554g,11929g,12556g,11921g,11927g,12553g,11920g,15781g,15770g,251467g,16053g,16048g,16049g,18654g,18661g,12546g,12555g,12552g,12549g,12542g,22305g,12547g,11611g,12527g,12550g,12532g,12551g,11614g,11615g,12528g
@Uldaman|70-uldaman
Los enanos perdidos (Baelog, Eric y Olaf)|6906||6|9400,9404||||14516,15620,8242sG,6268jG||157
Baelog|6906|||9401g,9399g||||14516,15620||317
Eric «The Swift»|6907|||||||6268j||318
Olaf|6908|||9403g||||8242s||319
Revelosh|6910||21|254040,252896g||||16006giG,15801iF||158
Hierraya|7228||16|274484||||8374kF,10101p,11876as||159
Centinela Obsidiano|7023||20|274430,274425,274428,254042,274485g||||10061xF,10072F||160
Vigilante pétreo anciano|7206||18|274431,15731||||10132xF,10094xF,6524asF||161
Galgann Flamartillo|7291||18|||||9482imF,3356imF,8053mF,11969aF||162
Grimlok|4854||19|254046,7670g||||11892aci,8143x,8292gF,9532iF,6742juF||163
Archaedas|2748||18|274432,9418,9413,7992,3874,7975,7672g||||6524asF,10252aF,10258F||164
Bichos (se liga al equiparse)||||9392g,9397g,9426g,9432g,9430g,9423g
@Núcleo de Magma|409-molten-core
Lucifron||||||||19702am,19703ac,19460|:32
Magmadar||||||||19451j,19408amt,19411,19272k
Gehennas||||||||19716acw,19717a,19729|:4
Garr||||||||19492,19496amo,19516j
Shazzrah||||||||19712am,19713ac,19715,19714u|:64
Barón Geddon||||||||19695,19659am,20475,20478|4:
Golemagg el Incinerador||||||||19953j,20228,19798a,18943|:4
Sulfuron Presagista||||||||19778a,19779j,19780aps,19781a,19776m
Mayordomo Executus||||||||20620,21075a,20619a
Ragnaros||||||||20566ap,20565,19818,19773,19780aps|4:
@Monasterio Escarlata|189-scarlet-monastery
Cementerio: Interrogador Vishas|||50|3873:4.5||||14032m,8981||140
Cementerio: Mago sangriento Thalnos|||45|252515:4.8||||8814aiG,12470a,8053mG,9613iG||141
Cementerio: Azshir el Insomne||||||||5137ciG,7399mt,9373gimG||144
Cementerio: Campeón caído||||||||7366,15496lG,7160,19644,21949|32:|143
Cementerio: Dorsacerado||||||||21007ac,3815aiv||142
Biblioteca: Domador de jaurías Loksey|||31|||||6192j,6742juG||145
Biblioteca: Arcanista Doan|||28|251399:14.3,251401,7146:50,252847g,252896g||||13323dimG,8988aimnG,9433am||146
Armería: Herod|||22|251398,255730:9.1|||10330|15496l,8989bG,8269j,8260j||147
Catedral: Comandante Escarlata Mograine||||251398g||||8990,5589ms,1020b,14518m||149
Catedral: Alta Inquisidora Melenablanca|||20|7723:50,10330:25,7724:20,252896:10,251402,252847,254044g||||12039hi,9481i,22187u,9256as,14515imq||150
Catedral: Alto Inquisidor Fairbanks|||20|251398,251400,252896||||8282ci,15090mG,12096imt,8399adim,12039hiG,11647,8279||148
@Scholomance|289-scholomance
Ayudante de sangre de Kirtonos|14861|Blood Steward of Kirtonos||||||22371c,12493c,3609sv,4086||321
Kirtonos el Heraldo|10506||29|16702:10.3,12843:79.3||||18144ksG,6016,12882kpG,8379y,17228a,12889ac,14515imq,16467,18116j||243
Jandice Barov|10503||14|16702,12843|18335||14548,16701,18689,18690,14545,14541,22394,12808|16098aci,8994ims,17773x,18270eG,18116j,24673acG||244
Traquesangre|11622||32|12753:6.2,14508:6.2,13920:9.4|||14537,14538,16711,14539,18782,14528,18686|10101pG,18368,16727asG,18116j||245
Marduz Pozonegro|10433||19|12843,276069g,276071g||||17695G,17228aG,15284lG,12040uG|:32|296
Vectus|10432||17|276072,276073,273130,12843,12753,273121g||||16046aoG,18399aiG|:16|297
Ras Levescarcha|||31|273125:96.8,12753:6.5,273112g,285960g|19106,19103||14503,13952,14502,14525,18694,18696,14522,14340,16689,18693,18695,12843|18099amopG,18763ims,12096imtG,8398aimo,11130ap,18100u|:16|298
Instructora Malicia|10505||30||||14626,14641,18683,14611,23200,14612,14615,14616,14620,14621,14622,14623,14624,14629,14631,14632,14633,14636,14637,14638,14640,18680,18681,18682,18684,23201,12843,12753|17831ac,18376aim,8362hiu,13747amo,17843hi,15586hi,18116j||251
Doctor Theolen Krastinov|11261||30|19233:6.7,273118g|||14622,23200,14620,14632,14636,14640,18682,18683,14638,23201,14611,14612,14614,14615,14616,14623,14624,14626,14629,14631,14633,14637,14641,18680,18681,18684,12843,13523,14617|16509,18103s,8269jG||250
Tradicionalista Polkelt|10901||29|19231:6.9,23201,12713:6.9|||14611,14612,14614,14615,14616,14620,14621,14622,14623,14624,14626,14629,14631,14632,14633,14636,14637,14638,14640,14641,18680,18681,18682,18683,18684,12753,12841|18151e,18149ei,8245aim,16359k,18116j||249
El Devorador|10507||30|23200|||14616,18681,14632,14611,14612,14614,14615,14620,14621,14622,14623,14624,14626,14629,14631,14633,14636,14637,14638,14640,14641,18680,18682,18683,18684,23201,12843,12753|17963l,15584l,15550a,18670pG||248
Lord Alexei Barov|10504||30|12753:10|||14624,18684,14611,14614,14616,14621,14640,14641,18682,14612,14615,14620,14623,14629,14631,14632,14633,14636,14637,14638,18681,18683,23201,14622,14626,12843|17820aciwG,17467G,11668im,11700im,18116j||247
Lady Illucia Barov|10502||30|23200:6.7,23201:3.3|||14611,14612,14614,14615,14616,14620,14621,14622,14623,14624,14626,14629,14631,14632,14633,14636,14637,14638,14640,14641,18680,18681,18682,18683,18684,12843|12528aimn,17289,18671ac,12542imt,14515imqG,18116j||299
Maestro oscuro Gandling|||30|21525:43.3,285962g||13950|12843|15790i,12040u,18702ci,17950,18116j||252
Kormok|||4||||22326,22331,22332,22303,22333|27689am,20741a,8269j,27688uG,27687,27695||300
Death Knight Darkreaver||||276784g|12704,18749||18759g,18760g,18761g,18758g,18880g|22644a,15284l,17393i,7645imq,23261x||246
Botín común de Scholomance||||16255g,15776g,252940g,15773g,249523g,18335g|||16254g,18702g,14536g,18697g,20520g,18699g,18701g,16722g,18700g,18698g
@Ruinas de Ahn'Qiraj|509-ruins-of-ahnqiraj
Kurinnaxx||||||||26527j,3391,25814k
General Rajaxx||||||||6713y,8269j,25599ap,20477,18943
Moam||||||||15550a,18941,25672ap,25685
Buru el Manducador||||||||96,1834,1557,25640,20512a
Ayamiss el Cazador||||||||8269j,25852s,3391
Osirio el Sinmarcas||||||||25189s,25188ap,25195ac,19818|:124
@Cavernas del Túmulo|3052-the-barrow-deeps
Aullido Gélido|259867||1|277172g,278666g,278555g,18204g,278615g,278616g,278607g,278656g,278611g,279493g,278657g||||1302609F,1302623F,1302987F,1302989F,1305105F,1302766F,1302770F,1302846F,1302882F,1311628aF,1304936aF,1305338aF||1
Amethrax|259907|||277179g,278614g,278658g,278921g,278662g,278663g,278918g,278919g,278914g,279494g,278920g||||1305867aF,1304518F,1322304F,1305127F||5
Anciano Garranudo|259904|||277175g,278668g,278669g,278963g,278962g,278958g,278947g,278959g,279497g,278960g,278961g||||1302131F,1298801F,1302496F||2
Khalith la Tejepavor|259902|||277174g,278664g,278939g,278934g,278659g,278935g,278936g,278660g,278942g,279496g,278938g||||||3
Pozo de las Penas|259866|||277178g,278661g,278667g,278927g,278933g,278928g,279495g,278929g,278930g,278931g,278932g||||||4
Del'lynar Melomadera|259911|||278671g,278665g,278940g,278943g,278971g,278941g,278937g,279499g,278945g,278975g||||1295752G,1298674G,1297898G,1297905G,1297971G,1295651G,1297966G||6
Ravus y Darlissa|259905|||278670g,278969g,279498g,278968g,278964g,278965g,278916g,278967g,278966g,278556g,279036g,279035g,279034g||||||7
Sonya Sombrasanto|259912|||278957g,269027g,278980g,278979g,278977g,278976g,278981g,279039g,279038g,279037g,279503g,278944g,278978g||||1292832G,1285606G,1285610G,1292836G,1295565G,1289125G,1292467G,1292989G,1292396G,1292753G,1305053G,1305343G,1292387G,1295482G||8
Umbrinoth||||278973g,278988g,278951g,278986g,278926g,278970g,278923g,278922g,278608?,278985?,278924?,278915?,278613?,278925?,278913?||||1309321P,1309323P,1295903G,1295767G,1295704G,1296016G,1295984G,1295719G||9
@La Masacre|429-dire-maul
Este: Pusillín|14354||8|18316,18320,18267,18303||||17145ao,14145,15242iG,15228iG,22424aoG,22735jzG||271
Este: Lethtendris|14327||8|18311,18302,18301,18325||||22709iG,12742imG,17228aG,13338cG,16247ciG,22710m,14887aiG||272
Este: Hidromilecio|13280||8|18307,18324,18305,18317,18322,19268,18357,18362,18363,12662||||22420am,22419ampy,22421ix,22714x|16:|273
Este: Zevrim Pezuñahendida|11490||8|18358,18359,18360,18361,12662||||22478amG,22651isG||274
Este: Alzzin el Formaferal|11492||8|18310,18318,18327,18309,18321,18312,18314,18315,18326,18328,18356,18357,18359,24222,272020g,18360g||||22128u,7948hiu,19319l,22689o,22691y,10101p,22662e,22660j,22688j,22661iv|:8|275
Oeste: Tendris Alabeo|11489||5|18356,273120,18362g||||22994rG,22916p,5568aG,22924amr|:8|277
Oeste: Magíster Kalendris|11487||3|18361,18362||||22917j,22919gioG,17146mG,7645imqG,17287iG||278
Oeste: Tsu'zee|11467|||||||15581,21060doG,12540sG,7159G||279
Oeste: Illyanna Roblecuervo|11488||5|18359,18364||||22908a,22910G,22914amo,20735l,20904,14295aG||280
Oeste: Immol'thar|11496||5|18356,18357,18359||||5568a,16128eG,8269jG,22899x,22950||281
Oeste: Príncipe Tortheldrin|11486||3|21525,272021g||||22920pG,8876,15589aG,22995,20537G,20691l||282
Norte: Guardia Mol'dar|14326||1|18493,18494,18496,18497,18498,18450,18451,18458,18459,18460,18462,18463,18464||||1304753P,15749fpG,15580,11972,10101pG,8269jG,15655s,20691l||284
Norte: Vapuleador Kreeg|14322||1|||||16740apG,8269jG,15577aG,22833kG,22835||285
Norte: Guardia Fengus|14321||1|18356,18358,18362,18250||||15749fpG,15580,11972,10101pG,8269jG,15655s,22572,20691l||286
Norte: Guardia Slip'kik|14323||1|18493,18494,18496,18497,18498,18450,18451,18458,18459,18460,18462,18463,18464||||1304751P,15749fpG,15580,11972,10101pG,8269jG,17307ps,20691l||287
Norte: Capitán Kromcrush|14325||1|18250||||22859wG,22857,19134atG,8599j,22860x||288
Norte: Rey Gordok|11501||1|18359,18361,18362,272022g||||15572,22886fp,15708w,16727asG,15982hiG,17194iG,22884atG||290
Norte: Cho'Rush el Observador|14324|||||||15305gi,8376x,15982hiG,15531amr,13745aim,17139u,22884atG,15234i,17290i,17194iG,16170ju,16740apG,10947iG||289
Este: Isalien (invocado)|+16097|East: Isalien (summoned)||22304,22314,22315,22345,22401,22472||||22907,14443l,12024r,27636,27637hiu,27639x||276
Oeste: Lord Hel'nurath (invocado)|+14506|West: Lord Hel'nurath (summoned)||18754,18756,18757,12662||||17146m,23224ciw,18670p,20989dm|:64|283
@Sima Ígnea|389-ragefire-chasm
Ogglesílex|||45|251342,252776||||15584l||86
Taragaman el Hambriento|||45|||||18072pG,11970a||87
Jergosh el Conjurador|||45|251342:5.3,2881:5.3,4346:5.3||||20800imG,18267c||88
Bazzalan|||45|||||14873,3616||89
@Las Minas de la Muerte|36-deadmines
Rhahk'Zor|||53|252776,5578:4||||6304sG||99
Minero Johnson (raro)|||5|||||12097||301
Sneed's Shredder / Sneed|||53|10401:6||||6713yG,3603G,7399mt,5141x||100
Gilnid|||53|10402:12,251342,252776||||5213oG||101
Don Mamporro|||53|1951:10,252771:6,1934:4,252776,4294:4,4347:4,7364:4||||6435s,12787,6432asG,6264||102
Cocinitas|||53|252776:6,4297:4||||5174hiG,6306a||105
Capitán Verdetez|||53|1951:4,4412:4||||5208iv,5532l||103
Edwin VanCleef|||53|1934:4||||12787,674,5200xG||104
Botín sin jefe concreto|+|||1934g,1930g,10402g,1925g,1944g,1936g,1943g,1945g,10401g,10400g,1951g,1929g
@Cima Hyjal|2981-hyjal-summit
Bandalar|249790||3|18202g,278203g,278210g,278213g,278209g,278513g,278215g,278206g,278202g,278211g,278207g,278205g,278212g,278214g,278208g,278496g,278509g,278519g,278204g||||1330887aF,1250494F,1250316F,1250320F,1250381mF,1250387F,1250396aF||10
Anciano de la Descomposición|250076||2|278270g,278271g,278251g,279486g,278253g,279485g,278239g,278247g,278511g,278248g,278237g,278236g,278240g,279484g,278250g,278238g,272403g,278217g,278216g,278497g||||||11
Batallón Tiempo Perdido||||278269g,278256g,278254g,278267g,278266g,278520g,278526g,278259g,278218g,278257g,279489g,278264g,278260g,278258g,278263g,278539g,278255g,278268g,278498g||||||12
Sylvestris Cantocaso|257638|||278272g,278275g,278294g,278219g,278278g,278546g,278220g,278280g,278277g,278295g,278537g,278274g,278298g,278499g,278547g,278296g,278273g,278297g,18203g||||||13
Viejo Acechapenumbras|250070||1|278419g,278424g,278416g,278503g,278227g,278422g,278426g,278417g,278508g,278413g,278414g,278425g,278420g,278514g,278421g,278418g,278510g,278226g||||||14
Gharalis el Abisal|250075|||280206g,278435g,279492g,278428g,278545g,278504g,278228g,278432g,278436g,278439g,278431g,278430g,278438g,278434g,279491g,278442g,278440g,278433g||||1263738P,1287664P||15
Kathris el Embrujado|250077|||279028g,279029g,279030g,278450g,278229g,278449g,278445g,278453g,278474g,278463g,278505g||||||16
Anara Viento Gélido|249787|||278300g,278302g,278221g,278310g,278524g,278306g,278301g,278304g,278311g,278299g,278303g,278309g,278307g,278305g,278538g,278500g,278540g,279487g,278308g||||||17
Anciano Minderel|253861|||278313g,278542g,278480g,278312g,278318g,278319g,278317g,278541g,278320g,278315g,278322g,278223g,278316g,278321g,278544g,278222g,278314g,278323g,278501g||||||18
Rastreador Ventoleve|250074|||279040g,279041g,279042g,278412g,278390g,16665g,278389g,278451g,278393g,278410g,278224g,278502g||||||19
Consejo de las Espinas|250082|||278409g,278454g,278458g,278446g,278459g,278522g,278455g,278407g,278392g,278460g,278443g,278411g,279488g,278456g,278447g,278457g,279490g,278408?,278506g||||||20
Nythus el Vinculasueño|250078|||278405g,278394g,278429g,278464g,278475g,278473g,278461g,278441g,278452g,278507g,278448g,278444g,278395g,278476g,278408g||||1270648P||21
El Rey Salvaje|250079|||280207g,278477g,278478g,278427g,278488g,278495g,278481g,279482g,280205g,280210g,280211g,280208g,280209g,278486g,280213g,291869g,278487g,279026g,279025g,279024g,280212g||||1269585P,1269603P,1294510P,1298874P||22
@Bastión Krol'dok|3039-kroldok-stronghold
Machacaesclavos Grox|258966|Slavecrusher Grox|19|273101g||||11428sF,1280085F,21049juF||55
Comandante Crepuscular Zarmok|258972||18|||||1296130F,1280011aF,12057F,8599jF||56
Cuidadora de guerra Ashka|259281|War Handler Ashka|17|||||9128jF,12057F,1282076F||57
Nar'gurk|258964||17|267104g||||1280356aiF,1280259F||58
Jefazo Toof||||||||||59
Señor supremo Mugg|258968||16|267086g||||1282386P,1282393F,1282394F,1282397F||60
Bichos (se liga al equiparse)||||287010g,287011g,287016g,287007g,287015g
Kroog|+|Kroog||279863g,279857g||||||325
@Cavernas de Brazanegra|48-blackfathom-deeps
Ghamoo-ra|||58|3416:1.8,3414,11098||||5568aG||119
Lady Sarevess|||53|||||246mo,865amrG,8435kG,6660||120
Gelihast|||59|2879:3.5,252824:3.5,273843:3.5,7363:3.5||||6533r||121
Lorgus Jett||||||||12167i,12550uG||123
Viejo Serra'kis|||45|11084:4.4,252513:4.4,16782:8.9||||||124
Señor Crepuscular Kelris|||55|||||15587iG,8399adimG||122
Aku'mai|||54|16782:9.3||||3815aivG,3490jG||125
Botín sin jefe concreto|+|||1454g,3414g,3413g,3416g,3417g,2034g
@Mazmorras de Ventormenta|34-stormwind-stockade
Targor el Pavoroso|||35|1076:11.8,3608:2.9||||8599j,8876,674||106
Dextren Tutor|||27|||||19134at,11976,7165,5246atG||302
Kam Furiahonda|||30|274092:10.3||||7164,8242sG||107
Hamhock|||30|||||6742juG,421giG||108
Bazil Thredd|||27|6454:7.4||||7964ams,9128j,674||109
Bruegal Nudoferro (raro)||||||||||303
Botín sin jefe concreto|+|||1076g,274092g
@Excavación|2998-excavation-site-wetlands
Espinasal|||24|||||||34
Sombradiente||Shadetooth|22|||||||35
Horror de las Tierras Altas|||1|||||||36
Guardián de reliquias|||23|||||||37
@Ciudad de Dalaran|2959-city-of-dalaran
Atrexis el Caballero de la Tumba|||25|||||||38
Lyn el Ignorado|||9|||||||39
Anomalía Arcana|||23|||||||40
Arcanic Enigma||||||||||41
Centinela inestable|||23|||||||42
Anciano vil|||25|||||||43
Devorador de maná|||23|||||||44
Sombra del archimago|||23|||||||45
Botín sin jefe concreto|+|||286992g,286990g,286996g,286995g,286991g,286993g,286994g,286988g,286987g,286989g
@Templo de Ahn'Qiraj|531-ahnqiraj-temple
El profeta Skeram||||||||26192aim,26194
Los tres insectos (Yauj, Vem y Kri)||||||||25807hi,25808,3242s,26580amt
Guardia de batalla Sartura||||||||8269j,26083,25174l,27680j
Fankriss el Implacable||||||||25646w,25831x,22994r
Viscidus||||||||25991av,25993k
Princesa Huhuran||||||||26068j,26051j,26050,26180adv,26053an
Los emperadores gemelos||||||||26006i,26607ao,7393h,27897,26007p,26613,18943,27680j|124:
Ouro||||||||26615j,18941,26616p
@Zahúrda Rajacieno|129-razorfen-downs
Tuten'kash|7355||11|||||12252krG,12255acG,12254||151
Mordresh Ojo de Fuego|7357||12|252846,254044g,254042g||||12470aG,12466iG||153
Glotón|8567||12|274385,252896,252897g||||12795j,12787,12627G,16345G||155
Morrandrajos|7354||2|||||7645imqG,12039hiG,11639m,12471i,11659iG||154
Amnennar el Gélido|7358||12|274381,10420g||||15531amrG,13009pG,15530imo,12642x||156
Fauzpeste el Putrefacto|7356||11|274380,252896g||||12946aen,12947||152
Bichos (se liga al equiparse)||||10574g,10581g,10571g,10567g,10583g,10578g
@Guarida Alanegra|469-blackwing-lair
Sangrevaja el Indomable||||||||23023dk,22425a,24375as,19632l,18943,19873,19872s
Vaelastrasz el Corrupto||||||||23461ik,23462a,19983l,15847Kp,18173|4:
Señor de prole Capazote||||||||15284l,18670p,23331aop,24573w
Faucefogo||||||||22539k,23339kp,23341a,3391|4:
Ebanorroca||||||||22539k,23339kp,3391,23340|4:
Flamagor||||||||23342j,22539k,23339kp,3391|4:
Chromaggus||||||||23537j,23128j
Nefarian||||||||22539k,22687cw,19983l,19818,23397a|4:
@Zul'Farrak|209-zulfarrak
Antu'sul|8127||53|9243:1.9,254102g,251407g||||8376x,11899ix,11895hi,11894x||165
Theka el Mártir|7272||52|274641:36.5,274639:34.6,274638:32.7,251398:3.9,254046:3.9,4090:1.9,251399,254048,14479:3.9,8623:1.9,9243||||8600eiG,11089bG||166
Médico brujo Zum'rah|7271||51|274642:25.5,12469:3.9,6440,9243,277112g,254098g,251405g,252867g||||12739iG,15245ai,11086x,12491hi||167
Nekrum Cometripas|7796||37|274643:48.5,274645:27.3,9473:24.2,274644:24.2,274646:24.2,274647:21.2,9474:15.2,9470:12.1,9475:12.1,274648:9.1,251399:6.1,252847:6.1,252846,8623:3,9243||||8600ei||168
Sacerdote oscuro Sezz'ziz|7275||33|274643:36.4,274646:24.2,274648:24.2,274647:18.2,274644:9.1,274645:9.1,252845:6.1,13102:3,9243||||13704atG,8362hiu,12039hi,15537i||169
Sargento Bly|7604|||274646g,9512g,6440g,9480g,274647g,274648g,8548g||||12170,11972||170
Hidromántica Velratha|7795||51|274653:47.1,274651:29.4,274652:25.5,8623,9243||||12491hi,11086x,15245ai,12739i||171
Jefe Ukorz Cabellarena|7267||48|274655:39.6,274654:37.5,254096:8.3,11178:6.2,9480,9243,254106g,252918g||||8269j,7366,11837k,15496lG,11838,11904x||172
Zerillis|10082|||274658g,5616g||||6533r,12551mo,15547||173
Gahz'rilla|7273||45|274657:33.3||||11836ims,11902apG,11131io||174
Ruuzlu|+7797|Ruuzlu||274655g,274654g,9479g,252919g||||7160,7366,15496l||304
Ánima de polvo (raro)|+10081|Dustwraith (rare)||12471g,12469g,2040g||||12254,15667||305
Sandarr Asaltadunas (raro)|+10080|Sandarr Dunereaver (rare)||274659g,274660g||||11976,13730a,12555||306
@Guarida de Onyxia|249-onyxias-lair
Onyxia|||2|18422,228162,278550,278552,278553,279031,279032,279033,228165g,13000g,278548g,278551g,278549g,228166g,279047g,10608g|16921,16914,16929,16908,16900,16939,16947,16955,16963||18423,17067,17064,17966,17969,18705g,18205g,17078g,18813g,17068g,17075g,17964g,17965g,15410g|18435kG,19983lG,15847KpG,18500kpG,19633pG,18392aG,18351a,20203aG,18958mG,12097G,20019dG,18564aG,445498G|4:8|291
@Cavernas de los Lamentos|43-wailing-caverns
Lady Anacondra|||61|||||5187hiF,700dimF,8148F,9532iF,7948hiuF||91
Kresh|||59|10316:3.9||||||90
Lord Cobrahn|||54|252771,4346:3.9||||7965jF,5188hiF,8040dimG,9532iF,3616||92
Dragón feérico descarriado (raro)||||||||||95
Lord Pythas|||55|253948:3.9,6390:3.9||||5187hiF,700dimF,8147amoF,9532iF||93
Skum|||51|10413:4.2,12979:4.2,251347,252793,7288:4.2||||6254giF||94
Lord Serpentis|||67|252793:4,7363:4||||6778hiF,700dimF,9532iF,7399mtF||96
Verdan el Eterno|||59||935|||8142amrF||97
Mutanus el Devorador|||50|||||8150amsF,7967dimqF,7399mtF,7294F||98
Botín sin jefe concreto|+|||10413g
@Prisión de Alcaz|2994-alcaz-prison
Maestra de las mareas Ca'zass|255997||7|273883g||||||61
Sobrestante Wrex|255391||7|274028g|||263992g|||62
Katerina la Limpiadora|257016||6|274028g||||||63
Commander Folkar|260386|||||||||64
El Interrogador|256236||9||||274029g|||66
Zarla Ober / Rugellama|255707||6|||||||65
Botín sin jefe concreto|+|||287025g,287017g,287018g,287020g,287019g,287021g,287026g,287023g,287024g,287022g
@Bastión Faucenegra|2974-blackmaw-hold
Faucemarchita|247195||1|280062,280064,249697g||||||68
Diapaan el Diabólico|247206||1|280056,280058||||||67
Chamán anciano Melenasangre|247209||1|280068,280069,280070,276893g,286415g||||||71
Morrohueso el Inquebrantable|247198||1|280060,280061,249696g||||||69
Varrox Pezuña Lúgubre|247234||1|272027g,249692g||||||73
Behemoth Faucenegra|247207||1|280065,280066,280067||||||72
Espíritu desvinculado|247231||1|280071,280072||||||70
Moontouched Wanderer (raro)|269104|||280080g,280079g||||||74
Gortek the Apprentice (raro)|269111|||280078g,280077g||||||75
Mopes (raro)|+|Mopes (rare)||280081g,280082g||||||315
Tunnelweb Matriarch (raro)|+|Tunnelweb Matriarch (rare)||280086g,280085g||||||316
Botín sin jefe concreto|+|||252893g,251453g
@Stratholme|329-stratholme
Vivo: Ezra Grimm|11058||6|276395,276394,273129,12843,13172g,276396g||||7964amsG,17294ikG,23511a||322
Vivo: Skul (raro)|10393|||12843||||15499mo,16799imo,15230i,12544u||253
Vivo: Escupezones Foreste (raro)|10558||16|12843||||16798dimG,16244a,14443lG,16100,16331|:124|255
Vivo: El imperdonable|10516||18|12843|||13409,13405,13408,13404|14907amr,22766,8822|:124|254
Vivo: Jefe de correos Gassol|11143|||12843||||6253s,12542imtG,12741ac,13338c,3417||256
Vivo: Timmy el Cruel|10808||19|16723,12843|||13401,13400|12787,17470,8599jG||257
Vivo: Malor el Entusiasta|11032||19|276398,276399,276397g||||12734asG,16172G,10310G,15493hiG||323
Vivo: Maestro cañonero Willey|10997||19|||||15615,10101p,16496,16615,11729i||259
Vivo: Archivista Galford|10811||19|12811g|||13386,13387,13385,18716|17366a,17274i,17293imsG||260
Vivo: Gran Cruzado Dathrohan / Balnazzar|10812||19|22301,14512g,272025?,285872g|||13358,18720,13359,13360,18718,12103,18717,13369,16725,13348g|17286ams,20830i,20603a,15398sG,9256asG,20741a||261
No-muerto: Magistrado Barthilas|10435||25|12843:72,12382:60,12735:20,254140:8||||16793,10887apG,14099pG,16792,16794||263
No-muerto: Pidrespina|10809||5|12843||||14331G||264
No-muerto: Nerub'enkan|10437||21|12843:71.4,13508,249524:9.5||||4962rG,6016,16418xG,17235xG||265
No-muerto: Armero Guardia Negra|11121||15|276455,276434,276456||||16867ac||266
No-muerto: Baronesa Anastari|10436||21|273131:100,12843:71.4,13514:19.1,273124||||16565i,16867acG,18327aimnG,17244qG||267
No-muerto: Maleki el Pálido|10438||21|12843:71.4,13509,249524:14.3||||17503imoG,16869isG,17238imG,17243im||268
No-muerto: Ramstein el Empachador|10439||21|12735:100,12843:71.4|||13515,13374,13372,13375,13373,18723|5568a,17307psG,6788||269
No-muerto: Barón Osahendido|10440||21|16687:14.3,16668:4.8,16678:4.8,12843:71.4,285873g|||22408,13349,16694,13340,13345,13346,16699,22410,22411,16719,13344,16709,13361,13368,16728,16732,22412,13505g|15708wG,15284lG,17393i,17473,17467G||270
Vivo: Sothos y Jarien (invocados)|16102|||||||16856wG||262
Botín común de Stratholme|||||||16671g,16723g,16714g,16681g,16697g,16736g,16685g,16702g
Vivo: Forjador de martillos carmesí (invocado)|+11120|Live: Crimson Hammersmith (summoned)|18|276404,276403,276419,18781||||17445||258
]==]

-- clave | niveles del buscador de grupos del cliente | entrada mapa:x:y | nivel mínimo para entrar | zona | zone
local INST = [==[
Salón de los Feudales|13-20
Cumbre de Roca Negra|||48
Maraudon|46-55|1443:29.1:62.6|25
Templo de Atal'Hakkar|||45
Gnomeregan||1426:24.3:39.8|19
Castillo de Colmillo Oscuro|20-30|1421:44.8:67.8|11
La Ciudad Sumergida|35-42
Horado Rajacieno|29-38|1413:42.6:90.0|25
Ruinas de Lordaeron||1420:63.3:67.5
Profundidades de Roca Negra|||42
Uldaman|41-51||30
Monasterio Escarlata|||20
Scholomance||1422:69.7:73.2|33
La Masacre|54-60||31
Sima Ígnea|||10
Las Minas de la Muerte|17-26||10
Bastión Krol'dok|40-47
Cavernas de Brazanegra|||15
Mazmorras de Ventormenta|24-32|1453:51.4:68.5|15
Ciudad de Dalaran||1421:69.3:45.6||Bosque de Argénteos (alcantarillas de Dalaran, en el lago)|Silverpine Forest (Dalaran sewers, by the lake)
Zahúrda Rajacieno|37-46||35
Zul'Farrak||1446:38.7:20.0|39
Cavernas de los Lamentos|15-24||10
Prisión de Alcaz|48-55|1445:75.4:13.9
Stratholme||1423:26.2:9.9|37
]==]

-- clave | facción | id | nombre | name | quién la da | giver
local MIS = [==[
Cumbre de Roca Negra|AH|4734|Un huevo congelado|Egg Freezing|Tinkee Vaporio, en Las Estepas Ardientes (65, 24) · desde nivel 57|Tinkee Steamboil, in Burning Steppes (65, 24) · from level 57
Cumbre de Roca Negra|H|4769|Vivian Latumba y la tablilla de Rocanegra|Vivian Lagrave and the Darkstone Tablet|Boticaria Zinge, en Entrañas (50, 68) · desde nivel 57|Apothecary Zinge, in Undercity (50, 68) · from level 57
Cumbre de Roca Negra|H|4982|Las pertenencias de Bijou|Bijou's Belongings|Bijou, dentro de la mazmorra · desde nivel 55|Bijou, inside the dungeon · from level 55
Cumbre de Roca Negra|H|4983|El informe de reconocimiento de Bijou|Bijou's Reconnaissance Report|Bijou, dentro de la mazmorra · desde nivel 55|Bijou, inside the dungeon · from level 55
Cumbre de Roca Negra|AH|5306|Piedra Serpiente de la Cazadora de las Sombras|Snakestone of the Shadow Huntress|Kilram, en Cuna del Invierno (61, 37) · desde nivel 50|Kilram, in Winterspring (61, 37) · from level 50
Cumbre de Roca Negra|AH|8994|Últimos preparativos|Final Preparations|Bodley, en Montaña Roca Negra (49, 64) · desde nivel 58|Bodley, in Blackrock Mountain (49, 64) · from level 58
Cumbre de Roca Negra|H|98325|Blood and Thunder|Blood and Thunder|Señor de la guerra Dientegore, en Tierras Inhóspitas (6, 48) · desde nivel 55|Warlord Goretooth, in Badlands (6, 48) · from level 55
Maraudon|AH|93404|Rot and Regret|Rot and Regret|Woodwyrd, en el este de Shen'dralas; el agua se coge de un géiser junto a Escamapodrida · desde nivel 35|Woodwyrd, in eastern Shen'dralas; fill the vial at a geyser by Rotgrip · from level 35
Maraudon|H|96776|An'she's Radiance|An'she's Radiance|Olana Brighthoof, en el Altiplano del Vigía del Cielo de Mulgore; se recoge detrás de Derrumblo · desde nivel 43|Olana Brighthoof, at Skywatcher Plateau in Mulgore; found behind Landslide · from level 43
Templo de Atal'Hakkar|H|4146|Combustible de irradior|Zapper Fuel|Liv Rizzlefix, en Los Baldíos (62, 39) · desde nivel 47|Liv Rizzlefix, in The Barrens (62, 39) · from level 47
Templo de Atal'Hakkar|AH|8257|La sangre de Morphaz|Blood of Morphaz|Ogtinc, en Azshara (42, 43) · solo Sacerdote · desde nivel 50|Ogtinc, in Azshara (42, 43) · Priest only · from level 50
Templo de Atal'Hakkar|AH|3444|El Círculo de Piedras|The Stone Circle|Marvon Buscarroblones, en Tanaris (53, 46) · desde nivel 46|Marvon Rivetseeker, in Tanaris (53, 46) · from level 46
Templo de Atal'Hakkar|A|3445|El Templo Sumergido|The Sunken Temple|Ángelas Brisaluna, en Feralas (32, 46) · desde nivel 46|Angelas Moonbreeze, in Feralas (32, 46) · from level 46
Templo de Atal'Hakkar|AH|8232|El draco verde|The Green Drake|Ogtinc, en Azshara (42, 43) · solo Cazador · desde nivel 50|Ogtinc, in Azshara (42, 43) · Hunter only · from level 50
Templo de Atal'Hakkar|AH|8236|La llave azur|The Azure Key|Archimago Xylem, en Azshara (29, 40) · solo Pícaro · desde nivel 50|Archmage Xylem, in Azshara (29, 40) · Rogue only · from level 50
Templo de Atal'Hakkar|AH|8253|Destruye a Morphaz|Destroy Morphaz|Archimago Xylem, en Azshara (29, 40) · solo Mago · desde nivel 50|Archmage Xylem, in Azshara (29, 40) · Mage only · from level 50
Templo de Atal'Hakkar|H|8413|Vudú|Da Voodoo|Bath'rah el Vigía del viento, en Montañas de Alterac (80, 67) · solo Chamán · desde nivel 50|Bath'rah the Windwatcher, in Alterac Mountains (80, 67) · Shaman only · from level 50
Templo de Atal'Hakkar|A|8418|La forja de la piedra de poderío|Forging the Mightstone|Comandante Ashlam Puñovalor, en Tierras de la Peste del Oeste (43, 84) · solo Paladín · desde nivel 50|Commander Ashlam Valorfist, in Western Plaguelands (43, 84) · Paladin only · from level 50
Templo de Atal'Hakkar|AH|8422|Plumas de trol|Trolls of a Feather|Diblis, en Frondavil (41, 45) · solo Brujo · desde nivel 50|Impsy, in Felwood (41, 45) · Warlock only · from level 50
Templo de Atal'Hakkar|AH|8425|Plumas Vudú|Voodoo Feathers|Héroe caído de la Horda, en Pantano de las Penas (34, 66) · solo Guerrero · desde nivel 50|Fallen Hero of the Horde, in Swamp of Sorrows (34, 66) · Warrior only · from level 50
Templo de Atal'Hakkar|AH|9053|Un ingrediente mejor|A Better Ingredient|Abrecaminos Torwa, en Cráter de Un'Goro (72, 76) · solo Druida · desde nivel 50|Torwa Pathfinder, in Un'Goro Crater (72, 76) · Druid only · from level 50
Gnomeregan|H|2843|¡Gnomer-yaaaaa!|Gnomer-gooooone!|Scooty, en Vega de Tuercespina (28, 77) · desde nivel 20|Scooty, in Stranglethorn Vale (28, 77) · from level 20
Gnomeregan|A|2923|Maestro manitas Sobrechispa|Tinkmaster Overspark|Hermano Sarno, en Ventormenta (51, 48) · desde nivel 20|Brother Sarno, in Stormwind (51, 48) · from level 20
Gnomeregan|A|2925|Klockmort Palmalicate|Klockmort's Essentials|Mathiel, en Darnassus (60, 45) · desde nivel 24|Mathiel, in Darnassus (60, 45) · from level 24
Gnomeregan|A|2927|Al día siguiente|The Day After|Gnoarn, en Forjaz (69, 51) · desde nivel 20|Gnoarn, in Ironforge (69, 51) · from level 20
Gnomeregan|A|2931|Trabajar para Funditubo|Castpipe's Task|Gaxim Silvóxido, en Sierra Espolón (60, 67) · desde nivel 25|Gaxim Rustfizzle, in Stonetalon Mountains (60, 67) · from level 25
Gnomeregan|A|2947|La devolución del anillo|Return of the Ring|La Chispamática 5200, dentro de la mazmorra · desde nivel 28|The Sparklematic 5200, inside the dungeon · from level 28
Gnomeregan|H|2949|La devolución del anillo|Return of the Ring|La Chispamática 5200, dentro de la mazmorra · desde nivel 28|The Sparklematic 5200, inside the dungeon · from level 28
Gnomeregan|AH|2951|¡El Destellamatic 5200!|The Sparklematic 5200!|La Chispamática 5200, dentro de la mazmorra · desde nivel 25|The Sparklematic 5200, inside the dungeon · from level 25
Gnomeregan|AH|2953|El Destellamatic en acción|More Sparklematic Action|La Chispamática 5200, dentro de la mazmorra · desde nivel 25|The Sparklematic 5200, inside the dungeon · from level 25
Castillo de Colmillo Oscuro|AH|1740|El orbe de Soran'ruk|The Orb of Soran'ruk|Doan Karhan, en Los Baldíos (49, 57) · solo Brujo · desde nivel 20|Doan Karhan, in The Barrens (49, 57) · Warlock only · from level 20
Castillo de Colmillo Oscuro|H|95036|A Moon-Kissed Blade|A Moon-Kissed Blade|Lumina Windsinger, en Bosque de Argénteos (43, 41) · solo Paladín · desde nivel 20|Lumina Windsinger, in Silverpine Forest (43, 41) · Paladin only · from level 20
Horado Rajacieno|A|1701|Armadura de mallas endurecida con fuego|Fire Hardened Mail|Furen Barbalarga, en Ventormenta (65, 37) · solo Guerrero · desde nivel 20|Furen Longbeard, in Stormwind (65, 37) · Warrior only · from level 20
Horado Rajacieno|H|1838|Armadura brutal|Brutal Armor|Thun'grim Vistafuego, en Los Baldíos (57, 30) · solo Guerrero · desde nivel 20|Thun'grim Firegaze, in The Barrens (57, 30) · Warrior only · from level 20
Horado Rajacieno|H|6522|Una alianza nefasta|An Unholy Alliance|Empieza con el objeto «Pergamino pequeño» · desde nivel 28|Starts from the item Small Scroll · from level 28
Profundidades de Roca Negra|H|3982|¿Qué pasa?|What Is Going On?|Comandante Gor'shak, dentro de la mazmorra · desde nivel 48|Commander Gor'shak, inside the dungeon · from level 48
Profundidades de Roca Negra|H|4002|Los Reinos del Este|The Eastern Kingdom|Thrall, en Orgrimmar (32, 38) · desde nivel 48|Thrall, in Orgrimmar (32, 38) · from level 48
Profundidades de Roca Negra|H|4004|¿Princesa salvada?|The Princess Saved?|Princesa Moira Barbabronce, dentro de la mazmorra · desde nivel 48|Princess Moira Bronzebeard, inside the dungeon · from level 48
Profundidades de Roca Negra|H|4082|MATAR INMEDIATAMENTE: oficiales Hierro Negro de alto rango|KILL ON SIGHT: High Ranking Dark Iron Officials|MATAR INMEDIATAMENTE, en Tierras Inhóspitas (4, 47) · desde nivel 50|KILL ON SIGHT, in Badlands (4, 47) · from level 50
Profundidades de Roca Negra|H|4121|¡Estás en un aprieto!|Precarious Predicament|Grark Lorkrub, en Las Estepas Ardientes (40, 34) · desde nivel 52|Grark Lorkrub, in Burning Steppes (40, 34) · from level 52
Profundidades de Roca Negra|H|4122|Grark Lorkrub|Grark Lorkrub|Lexlort, en Tierras Inhóspitas (6, 48) · desde nivel 52|Lexlort, in Badlands (6, 48) · from level 52
Profundidades de Roca Negra|H|4133|Vivian Latumba|Vivian Lagrave|Boticaria Zinge, en Entrañas (50, 68) · desde nivel 50|Apothecary Zinge, in Undercity (50, 68) · from level 50
Profundidades de Roca Negra|A|4322|La fuga de la prisión|Jail Break!|Alguacil Windsor, dentro de la mazmorra · desde nivel 50|Marshal Windsor, inside the dungeon · from level 50
Profundidades de Roca Negra|A|4342|El relato de Kharan|Kharan's Tale|Kharan Martillazo, dentro de la mazmorra · desde nivel 50|Kharan Mighthammer, inside the dungeon · from level 50
Profundidades de Roca Negra|AH|8961|Tres reyes de Fuego|Three Kings of Flame|Bodley, en Montaña Roca Negra (49, 64) · desde nivel 58|Bodley, in Blackrock Mountain (49, 64) · from level 58
Profundidades de Roca Negra|AH|82062|Ever After|Ever After|Rugged Traveler, dentro de la mazmorra · desde nivel 48|Rugged Traveler, inside the dungeon · from level 48
Profundidades de Roca Negra|H|97197|Fragment of the Firelands|Fragment of the Firelands|Alaana Stormwalker, en Mulgore (33, 23) · desde nivel 46|Alaana Stormwalker, in Mulgore (33, 23) · from level 46
Profundidades de Roca Negra|H|3906|La discordia de las llamas|Disharmony of Flame|Truenozón, en Tierras Inhóspitas (3, 48) · desde nivel 48|Thunderheart, in Badlands (3, 48) · from level 48
Profundidades de Roca Negra|A|4262|Gran maestro Pyron|Overmaster Pyron|Jalinda Espiga, en Las Estepas Ardientes (85, 70) · desde nivel 48|Jalinda Sprig, in Burning Steppes (85, 70) · from level 48
Uldaman|A|721|Un signo de esperanza|A Sign of Hope|Prospector Ryedol, en Tierras Inhóspitas (53, 43) · desde nivel 35|Prospector Ryedol, in Badlands (53, 43) · from level 35
Uldaman|AH|1956|Poder en Uldaman|Power in Uldaman|Tabetha, en Marjal Revolcafango (46, 57) · solo Mago · desde nivel 35|Tabetha, in Dustwallow Marsh (46, 57) · Mage only · from level 35
Uldaman|A|2198|El collar hecho añicos|The Shattered Necklace|Empieza con el objeto «Collar destrozado» · desde nivel 37|Starts from the item Shattered Necklace · from level 37
Uldaman|A|2199|Esa información tiene un precio|Lore for a Price|Talvash del Kissel, en Forjaz (36, 4) · desde nivel 37|Talvash del Kissel, in Ironforge (36, 4) · from level 37
Uldaman|A|2200|El regreso a Uldaman|Back to Uldaman|Talvash del Kissel, en Forjaz (36, 4) · desde nivel 37|Talvash del Kissel, in Ironforge (36, 4) · from level 37
Uldaman|A|2201|Encuentra las gemas|Find the Gems|Restos de un paladín, dentro de la mazmorra · desde nivel 37|Remains of a Paladin, inside the dungeon · from level 37
Uldaman|A|2204|Restaurar el collar|Restoring the Necklace|Cuenco de visión de Talvash, dentro de la mazmorra · desde nivel 37|Talvash's Scrying Bowl, inside the dungeon · from level 37
Uldaman|H|2284|La recuperación del collar, 2ª parte|Necklace Recovery, Take 2|Dran Droffers, en Orgrimmar (59, 37) · desde nivel 37|Dran Droffers, in Orgrimmar (59, 37) · from level 37
Uldaman|H|2339|Encuentra las gemas y la fuente de poder|Find the Gems and Power Source|Jarkal Musgofusión, en Tierras Inhóspitas (2, 46) · desde nivel 37|Jarkal Mossmeld, in Badlands (2, 46) · from level 37
Uldaman|H|2340|Entregar las gemas|Deliver the Gems|Jarkal Musgofusión, en Tierras Inhóspitas (2, 46) · desde nivel 37|Jarkal Mossmeld, in Badlands (2, 46) · from level 37
Uldaman|H|2341|La recuperación del collar, 3ª parte|Necklace Recovery, Take 3|Dran Droffers, en Orgrimmar (59, 37) · desde nivel 37|Dran Droffers, in Orgrimmar (59, 37) · from level 37
Uldaman|A|3375|Otra ampolla|Replacement Phial|Talvash del Kissel, en Forjaz (36, 4) · desde nivel 37|Talvash del Kissel, in Ironforge (36, 4) · from level 37
Monasterio Escarlata|AH|1951|Rituales de poder|Rituals of Power|Magus Tirth, en Las Mil Agujas (78, 76) · solo Mago · desde nivel 30|Magus Tirth, in Thousand Needles (78, 76) · Mage only · from level 30
Scholomance|AH|5068|Coraza Sed de Sangre|Breastplate of Bloodthirst|Catálogo de Malyfous, en Cuna del Invierno (61, 39) · desde nivel 57|Malyfous's Catalogue, in Winterspring (61, 39) · from level 57
Scholomance|AH|5167|Quijotes del Desafiante cromático|Legplates of the Chromatic Defier|Catálogo del Díscolo, en Tierras de la Peste del Oeste (39, 67) · desde nivel 57|Catalogue of the Wayward, in Western Plaguelands (39, 67) · from level 57
La Masacre|AH|7483|El Tratado de Prontitud|Libram of Rapidity|Tradicionalista Lydros, dentro de la mazmorra · desde nivel 54|Lorekeeper Lydros, inside the dungeon · from level 54
La Masacre|AH|7485|El tratado sobre protección|Libram of Protection|Tradicionalista Lydros, dentro de la mazmorra · desde nivel 54|Lorekeeper Lydros, inside the dungeon · from level 54
La Masacre|H|7492|Campamento Mojache|Camp Mojache|Presagista Balthazad, en Entrañas (64, 44) · desde nivel 54|Harbinger Balthazad, in Undercity (64, 44) · from level 54
La Masacre|AH|7581|Las selladuras de la prisión|The Prison's Bindings|Daio el Decrépito, en Las Tierras Devastadas (34, 50) · solo Brujo · desde nivel 60|Daio the Decrepit, in Blasted Lands (34, 50) · Warlock only · from level 60
La Masacre|A|7644|La gualdrapa de arcanita bendecida|Blessed Arcanite Barding|Antiguo espíritu equino, lugar sin confirmar · solo Paladín · desde nivel 60|Ancient Equine Spirit, place not confirmed · Paladin only · from level 60
La Masacre|A|7647|Juzgar y redimir|Judgment and Redemption|Lord Grisillo Quiebrasombras, en Ventormenta (48, 50) · solo Paladín · desde nivel 60|Lord Grayson Shadowbreaker, in Stormwind (48, 50) · Paladin only · from level 60
Las Minas de la Muerte|A|1654|La prueba de rectitud|The Test of Righteousness|Jordan Fontana, en Dun Morogh (52, 37) · solo Paladín · desde nivel 20|Jordan Stilwell, in Dun Morogh (52, 37) · Paladin only · from level 20
Bastión Krol'dok|H|94974|Key Ingredients|Key Ingredients|Kreza Darkthorn, en Clarofluvial (60, 46) · desde nivel 38|Kreza Darkthorn, in Riverglades (60, 46) · from level 38
Bastión Krol'dok|A|94981|Key Ingredients|Key Ingredients|Alphonse Dumas, en Clarofluvial (64, 82) · desde nivel 38|Alphonse Dumas, in Riverglades (64, 82) · from level 38
Bastión Krol'dok|A|94998|Curios of Curiosity|Curios of Curiosity|Ashe Amberhall, en Clarofluvial (67, 81) · desde nivel 38|Ashe Amberhall, in Riverglades (67, 81) · from level 38
Excavación|H|95663|Dragonmaw Rumors|Dragonmaw Rumors|Zaruk, en Tierras Altas de Arathi (75, 36) · desde nivel 24|Zaruk, in Arathi Highlands (75, 36) · from level 24
Ciudad de Dalaran|A|96602|More Unstable Magic|More Unstable Magic|Archmage Celindra, en Montañas de Alterac (14, 60) · desde nivel 48|Archmage Celindra, in Alterac Mountains (14, 60) · from level 48
Zahúrda Rajacieno|AH|93604|Agamaggan's Blood|Agamaggan's Blood|Kog'thug el Bravo, en el Refugio Erizapúas (Desolace) · desde nivel 35|Kog'thug the Brave, at Bristleback Retreat (Desolace) · from level 35
Zul'Farrak|AH|2861|La tarea de Tabetha|Tabetha's Task|Anastasia Hartwell, en Entrañas (85, 10) · desde nivel 40|Anastasia Hartwell, in Undercity (85, 10) · from level 40
Zul'Farrak|A|2991|Medallón de Nekrum|Nekrum's Medallion|Thadius Sombramacabra, en Las Tierras Devastadas (67, 19) · desde nivel 40|Thadius Grimshade, in Blasted Lands (67, 19) · from level 40
Zul'Farrak|A|2769|Los hermanos Pernolatón|The Brassbolts Brothers|Klockmort Palmalicate, en Forjaz (68, 46) · desde nivel 40|Klockmort Spannerspan, in Ironforge (68, 46) · from level 40
Cavernas de los Lamentos|H|1489|Hamuul Runatótem|Hamuul Runetotem|Tonga Tótem de Runa, en Los Baldíos (52, 32) · desde nivel 12|Tonga Runetotem, in The Barrens (52, 32) · from level 12
Prisión de Alcaz|A|95262|The Secret Prison|The Secret Prison|Sully McCleary, en Marjal Revolcafango (63, 42) · desde nivel 48|Sully McCleary, in Dustwallow Marsh (63, 42) · from level 48
Prisión de Alcaz|H|95483|Thrall Needs to Know|Thrall Needs to Know|Commander Folkar, dentro de la mazmorra · desde nivel 48|Commander Folkar, inside the dungeon · from level 48
Prisión de Alcaz|H|96376|State Secrets|State Secrets|Nazgrel, en Orgrimmar (32, 36) · desde nivel 48|Nazgrel, in Orgrimmar (32, 36) · from level 48
Prisión de Alcaz|A|96377|State Secrets|State Secrets|Renzik "Cuchillo", en Ventormenta (78, 71) · desde nivel 48|Renzik "The Shiv", in Stormwind (78, 71) · from level 48
Prisión de Alcaz|A|96381|A Bit of Wet Work|A Bit of Wet Work|Sully McCleary, en Marjal Revolcafango (63, 42) · desde nivel 48|Sully McCleary, in Dustwallow Marsh (63, 42) · from level 48
Stratholme|AH|5063|Almete del Sabio Escarlata|Cap of the Scarlet Savant|Catálogo de Malyfous, en Cuna del Invierno (61, 39) · desde nivel 57|Malyfous's Catalogue, in Winterspring (61, 39) · from level 57
Stratholme|AH|5067|Leotardos de Arcana|Leggings of Arcana|Catálogo de Malyfous, en Cuna del Invierno (61, 39) · desde nivel 57|Malyfous's Catalogue, in Winterspring (61, 39) · from level 57
Stratholme|AH|5166|Coraza del Vuelo Cromático|Breastplate of the Chromatic Flight|Catálogo del Díscolo, en Tierras de la Peste del Oeste (39, 67) · desde nivel 57|Catalogue of the Wayward, in Western Plaguelands (39, 67) · from level 57
Stratholme|AH|5403|Piedras de la Plaga del invasor|Invader's Scourgestones|Oficial Argenta Purocorazón, en Tierras de la Peste del Oeste (43, 84) · desde nivel 50|Argent Officer Pureheart, in Western Plaguelands (43, 84) · from level 50
Stratholme|AH|5404|Piedras de la Plaga del corruptor|Corruptor's Scourgestones|Oficial Argenta Purocorazón, en Tierras de la Peste del Oeste (43, 84) · desde nivel 50|Argent Officer Pureheart, in Western Plaguelands (43, 84) · from level 50
Gnomeregan|A|2945|Un anillo sucio|Grime-Encrusted Ring|Empieza con un anillo que se suelta dentro|Starts with a ring that drops inside
Zul'Farrak|A|2864|Tran'rek|Tran'rek|Krazek, en Vega de Tuercespina|Krazek, in Stranglethorn Vale
Cumbre de Roca Negra|AH|5103|Muerte abrasadora|Hot Fiery Death|Los restos humanos que hay en la Cumbre superior · desde nivel 55|The Human Remains in the upper spire · from level 55
Cumbre de Roca Negra|AH|8996|Regresa junto a Bodley|Return to Bodley|Espíritu de Lord Valthalak, dentro, al terminar «Mea Culpa, Lord Valthalak» · desde nivel 58|Spirit of Lord Valthalak, inside, after “Mea Culpa, Lord Valthalak” · from level 58
La Masacre|A|7877|El tesoro de los Shen'dralar|The Treasure of the Shen'dralar|Anciano Shen'dralar, dentro de la mazmorra|Shen'dralar Ancient, inside the dungeon
La Masacre|AH|98685|Libram of Binding|Libram of Binding|Tradicionalista Lydros, dentro de la mazmorra · desde nivel 54|Lorekeeper Lydros, inside the dungeon · from level 54
Scholomance|AH|7629|Entrega de diablillo|Imp Delivery|Gorzeeki Ojosalvaje, en Las Estepas Ardientes; se hace en el laboratorio de alquimia · solo Brujo · desde nivel 60|Gorzeeki Wildeyes, in Burning Steppes; done at the alchemy lab · Warlock only · from level 60
Stratholme|AH|8946|Prueba de vida|Proof of Life|Ysida Harmon, dentro, al liberarla · desde nivel 58|Ysida Harmon, inside, once freed · from level 58
Cavernas de Brazanegra|H|78917|The Heart of the Void|The Heart of the Void|Empieza con la perla de Brazanegra que se consigue dentro; se entrega a Bashana Tótem de Runas, en Cima del Trueno · desde nivel 25|Starts from the Blackfathom Pearl found inside; turned in to Bashana Runetotem, in Thunder Bluff · from level 25
Zahúrda Rajacieno|H|97196|The Coldbringer's Eye|The Coldbringer's Eye|Sutara Plainstalker, en Mulgore · desde nivel 34|Sutara Plainstalker, in Mulgore · from level 34
Zul'Farrak|H|96775|Zum'rah's Head|Zum'rah's Head|Mazu'kon, en Mulgore · desde nivel 42|Mazu'kon, in Mulgore · from level 42
Uldaman|H|2278|Los discos de platino|The Platinum Discs|Discos de Norgannon, dentro tras Archaedas|Disks of Norgannon, inside after Archaedas
Cumbre de Roca Negra|H|4788|Las últimas tablillas|The Final Tablets|Prospector Ferrobota, en Tanaris (inferior)|Prospector Ironboot, in Tanaris (lower)
La Masacre|H|7441|Pusillín y el ancestro Azj'Tordin|Pusillin and the Elder Azj'Tordin|Azj'Tordin, en el Pabellón de Lariss (Este)|Azj'Tordin, at Lariss Pavilion (East)
Cumbre de Roca Negra|H|4729|Las mascotas exóticas de Kibler|Kibler's Exotic Pets|Kibler, en Flame Crest (inferior)|Kibler, at Flame Crest (lower)
Cumbre de Roca Negra|H|4862|Bestia amaestrada|En-Ay-Es-Tee-Why|Kibler, en Flame Crest (inferior)|Kibler, at Flame Crest (lower)
Cumbre de Roca Negra|H|4735|La colecta de huevos|Egg Collection|Tinkee Vaporio, en Flame Crest (superior)|Tinkee Steamboil, at Flame Crest (upper)
Cumbre de Roca Negra|H|4742|El sello de ascensión|Seal of Ascension|Vaelan, dentro (inferior; llave de la superior)|Vaelan, inside (lower; key to the upper part)
Cumbre de Roca Negra|H|4743|El sello de ascensión|Seal of Ascension|Vaelan, dentro de la mazmorra|Vaelan, inside the dungeon
Cumbre de Roca Negra|H|4866|La leche de la madre|Mother's Milk|John Andrajoso, en Flame Crest (inferior)|Ragged John, at Flame Crest (lower)
Cumbre de Roca Negra|H|4867|Urok Aullasino|Urok Doomhowl|Warosh, dentro (inferior)|Warosh, inside (lower)
Cumbre de Roca Negra|H|4907|Tinkee Vaporino|Tinkee Steamboil|Felnok Acerovera, en Cuna del Invierno|Felnok Steelspring, in Winterspring
Cumbre de Roca Negra|H|5047|¡Pip Perspicaz, a su servicio!|Finkle Einhorn, At Your Service!|Pip Perspicaz, dentro de la mazmorra|Pip Quickwit, inside the dungeon
Cumbre de Roca Negra|H|5127|La forja demoníaca|The Demon Forge|Lorax, en Cuna del Invierno (superior)|Lorax, in Winterspring (upper)
Cumbre de Roca Negra|H|5160|El Protectorado de la matrona|The Matron Protectorate|Awbee, dentro (superior)|Awbee, inside (upper)
Cumbre de Roca Negra|H|7761|La orden de Puño Negro|Blackhand's Command|Objeto del Intendente Escudo del Estigma (superior)|Item from the Scarshield Quartermaster (upper)
Cumbre de Roca Negra|H|8966|La parte izquierda del amuleto de Lord Valthalak|The Left Piece of Lord Valthalak's Amulet|Bodley, dentro de la mazmorra|Bodley, inside the dungeon
Cumbre de Roca Negra|H|8989|La parte derecha del amuleto de Lord Valthalak|The Right Piece of Lord Valthalak's Amulet|Bodley, dentro de la mazmorra|Bodley, inside the dungeon
Cumbre de Roca Negra|H|8995|Mea Culpa, Lord Valthalak|Mea Culpa, Lord Valthalak|Bodley, dentro de la mazmorra|Bodley, inside the dungeon
La Masacre|H|1193|Una trampa rota|A Broken Trap|Trampa rota, dentro de la mazmorra|Broken Trap, inside the dungeon
La Masacre|H|1318|Asunto Gordok sin finiquitar|Unfinished Gordok Business|Capitán Kromcrush, en el ala norte, con el traje de ogro puesto o tras un tributo|Captain Kromcrush, in the north wing, wearing the ogre suit or after a tribute run
La Masacre|H|5518|El traje de orgo Gordok|The Gordok Ogre Suit|Knot Llavededo, dentro (Norte)|Knot Thimblejack, inside (North)
La Masacre|H|5525|¡Libera a Knot!|Free Knot!|Knot Llavededo, dentro de la mazmorra|Knot Thimblejack, inside the dungeon
La Masacre|H|5528|La cata de los Gordok|The Gordok Taste Test|Vapuleador Kreeg, dentro de la mazmorra|Stomper Kreeg, inside the dungeon
La Masacre|H|7461|Locura interior|The Madness Within|Antiguo Shen'dralar, dentro (Oeste)|Shen'dralar Ancient, inside (West)
La Masacre|H|7484|El Tratado de Concentración|Libram of Focus|Tradicionalista Lydros, dentro de la mazmorra|Lorekeeper Lydros, inside the dungeon
La Masacre|H|7498|Garona: un estudio acerca de la discreción y la traición|Garona: A Study on Stealth and Treachery|la suelta un enemigo (objeto que empieza la misión)|dropped by an enemy (an item that starts the quest)
La Masacre|H|7499|Códice de Defensa|Codex of Defense|la suelta un enemigo (objeto que empieza la misión)|dropped by an enemy (an item that starts the quest)
La Masacre|H|7500|El libro de cocina del Arcanista|The Arcanist's Cookbook|la suelta un enemigo (objeto que empieza la misión)|dropped by an enemy (an item that starts the quest)
La Masacre|H|7501|La Luz y cómo alterarla|The Light and How To Swing It|la suelta un enemigo (objeto que empieza la misión)|dropped by an enemy (an item that starts the quest)
La Masacre|H|7502|Controlar las Sombras|Harnessing Shadows|la suelta un enemigo (objeto que empieza la misión)|dropped by an enemy (an item that starts the quest)
La Masacre|H|7503|La mayor raza de cazadores|The Greatest Race of Hunters|la suelta un enemigo (objeto que empieza la misión)|dropped by an enemy (an item that starts the quest)
La Masacre|H|7504|Sagrada Bologna: lo que la Luz nunca te dirá|Holy Bologna: What the Light Won't Tell You|la suelta un enemigo (objeto que empieza la misión)|dropped by an enemy (an item that starts the quest)
La Masacre|H|7505|El choque de Escarcha y tú|Frost Shock and You|la suelta un enemigo (objeto que empieza la misión)|dropped by an enemy (an item that starts the quest)
La Masacre|H|7506|El Sueño Esmeralda|The Emerald Dream...|la suelta un enemigo (objeto que empieza la misión)|dropped by an enemy (an item that starts the quest)
La Masacre|H|7507|Compendio de Nostro|Foror's Compendium|la suelta un enemigo (objeto que empieza la misión)|dropped by an enemy (an item that starts the quest)
La Masacre|H|7508|Forjar Quel'Serrar|The Forging of Quel'Serrar|la suelta un enemigo (objeto que empieza la misión)|dropped by an enemy (an item that starts the quest)
La Masacre|H|7703|El aunto inacabado de Gordok|Unfinished Gordok Business|Capitán Kromcrush, dentro (Norte)|Captain Kromcrush, inside (North)
La Masacre|H|8948|Un viejo amigo de Anthion|Anthion's Old Friend|Anthion Harmon, en Tierras de la Peste del Este|Anthion Harmon, in Eastern Plaguelands
La Masacre|H|8949|La vendetta de Falrin|Falrin's Vendetta|Falrin Tallarbol, dentro de la mazmorra|Falrin Treeshaper, inside the dungeon
La Masacre|H|8950|El encantamiento del provocador|The Instigator's Enchantment|Falrin Tallarbol, dentro de la mazmorra|Falrin Treeshaper, inside the dungeon
La Masacre|H|8967|La parte izquierda del amuleto de Lord Valthalak|The Left Piece of Lord Valthalak's Amulet|Bodley, dentro de la mazmorra|Bodley, inside the dungeon
La Masacre|H|8990|La parte derecha del amuleto de Lord Valthalak|The Right Piece of Lord Valthalak's Amulet|Bodley, dentro de la mazmorra|Bodley, inside the dungeon
]==]

-- clave | id de misión:nivel para aceptarla, c = se puede compartir (guías de Forever)
local DETQ = [==[
Bancal del Creador|95790:55,95924:55c,95925:55,95926:55c,95928:55c,97049:55c
Salón de los Feudales|96393:9c,96394:10c,96395:10c,96403:10c,98423:9
Cumbre de Roca Negra|4701:55c,4724:55c,4729:55,4734:57,4735:57,4743:55,4764:57c,4768:57c,4788:40,4862:55c,4866:55c,4867:55,4903:55,4974:55,4981:55c,4982:55,5001:55c,5002:55,5081:55,5089:55,6821:56
Maraudon|7028:41c,7029:41,7041:41,7044:41c,7046:41,7064:45c,7065:45c,7066:39,7067:39,7068:38c,7070:38c,93404:35c,96776:43c
Templo de Atal'Hakkar|1445:38,1446:38c,1475:41,3373:48,3380:46c,3444:46,3445:46c,3446:46,3447:46,3528:40,4143:47,4146:47,8232:50,8236:50,8253:50,8257:50,8413:50,8418:50,8422:50,8425:50,9053:50
Gnomeregan|2841:25,2842:25c,2843:25,2904:20c,2922:20c,2924:24c,2926:20,2928:20c,2929:25c,2930:25c,2945:25,2962:20
Castillo de Colmillo Oscuro|1013:16c,1014:18c,1098:18c,1654:20,1740:20,78261:20,95036:20
La Ciudad Sumergida|95775:30c,95776:30c,95787:30c,95788:30c,95789:34c,95791:34c,96774:30c,97130:34c
Horado Rajacieno|1101:29,1102:29c,1109:30c,1142:25c,1144:22,1221:20,1701:20,1838:20,6522:28
Ruinas de Lordaeron|92401:15c,92415:15,92421:15c,92422:15,95189:16,95195:16,95204:16,95216:16,95250:16c,97288:16
Profundidades de Roca Negra|3801:48c,3906:48c,3907:48,3981:48,4001:48,4003:48,4004:48,4024:52,4063:52,4081:48c,4082:50,4123:50c,4126:50c,4132:52,4134:50,4136:48,4201:50,4262:48c,4263:48,4286:50c,4341:50,4342:50,4361:50,4362:50,4363:50,7201:48c,7487:55c
Uldaman|17:36,704:30,709:30c,722:35,1139:35,1360:33c,2198:37,2202:36,2240:35,2278:40,2283:37,2342:33c,2398:35c
Monasterio Escarlata|1048:33c,1049:28c,1050:28c,1051:25c,1053:34,1113:30,1160:25,1951:30,96800:30c
Scholomance|4771:57,5341:52c,5343:52c,5382:55c,5384:55,5466:57,5505:55,5511:55,5515:55,5529:55c
La Masacre|1193:56,5518:54c,5525:57,5526:56,7441:54c,7461:56c,7463:60,7481:54c,7482:54c,7488:54c,7489:54c,7703:56,7877:56
Sima Ígnea|5722:9c,5723:9c,5724:9,5725:9c,5728:9,5761:9c
Las Minas de la Muerte|166:14,167:15c,168:14c,214:15,373:16,2040:15c,92753:9
Bastión Krol'dok|94968:40c,94972:39c,94973:38,94975:38c,94980:38,94982:40c,94983:38c,94984:39c,96771:37c
Cavernas de Brazanegra|971:18c,1198:20c,1199:20c,1200:18c,1275:18c,6561:18c,6563:18c,6565:17,6921:21c,6922:21
Mazmorras de Ventormenta|377:22c,378:25,386:22c,387:22c,388:22c,391:16
Excavación|95646:24,95647:24,95664:24,95682:24,95697:24,95772:24,95810:24,98815:24
Ciudad de Dalaran|92456:24,92457:24,92458:24,92489:24,96984:24,96986:24,96987:24,96988:24
Zahúrda Rajacieno|3341:37c,3523:32,3525:32,3636:39,6521:28,6626:28c
Zul'Farrak|2768:40c,2769:40c,2770:40c,2846:40c,2865:40c,2936:40,2991:40,3042:40c,3527:40
Cavernas de los Lamentos|914:10,959:14c,962:14c,1486:13c,1487:15c,1491:13,6981:15
Prisión de Alcaz|95262:48,95309:48c,96332:48c,96334:48c,96335:48,96381:48c,96772:46c
Bastión Faucenegra|92065:47c,92066:47c,92067:45,92069:45c,92070:47,92343:45c,92344:45c,97173:52c,97198:52c,97327:55
Stratholme|5122:55c,5125:55,5212:55c,5213:55,5214:55c,5243:55c,5251:55c,5262:55,5263:55c,5282:55,5463:57,5848:52,6163:56
]==]

-- clave | enemigo~enemy:etiquetas ...
local ENEMIGOS = [==[
Cumbre de Roca Negra|Profeta Espina Ahumada~Smolderthorn Seer:ihcuH|Acólito Escudo del Estigma~Scarshield Acolyte:ihmuH|Místico Cumbrerroca~Spirestone Mystic:ihu|Tejedor de tinieblas Puño Negro~Blackhand Dreadweaver:iwcH|Místico Espina Ahumada~Smolderthorn Mystic:ih|Sacerdote de las Sombras Espina Ahumada~Smolderthorn Shadow Priest:dm|Araña de la cumbre~Spire Spider:smx|Tejedor de tienblas Pirotigma~Firebrand Dreadweaver:cme|Guardia de élite cromático~Chromatic Elite Guard:sw|Bruto Pirotigma~Firebrand Grunt:wm|Tejeoscuro Pirotigma~Firebrand Darkweaver:cmH|Brujo Escudo del Estigma~Scarshield Warlock:xH
Maraudon|Arrastrapiés de la Caverna~Cavern Shambler:ihsu|Diemetradón subterráneo~Subterranean Diemetradon:nm|Guardián Theradrim~Theradrim Guardian:sx|Sátiro Putridus~Putridus Satyr:s|Vapuleador Raizonda~Deeprot Stomper:s|Enmarañador Raizonda~Deeprot Tangler:mu|Rondador de la Caverna~Cavern Lurker:s|Dríade celebriana~Celebrian Dryad:v
Templo de Atal'Hakkar|Médico brujo Atal'ai~Atal'ai Witch Doctor:ihdmH|Sumo sacerdote Atal'ai~Atal'ai High Priest:ihmux|Caminamuerte Atal'ai~Atal'ai Deathwalker:itmx
Gnomeregan|Médico Negador~Holdout Medic:ihuH|Agente Hierro Negro~Dark Iron Agent:x
Castillo de Colmillo Oscuro|Custodio de los Lamentos~Wailing Guardsman:nm|Servidor encantado~Haunted Servitor:c|Hijo de Arugal~Son of Arugal:c|Horror Lupino~Lupine Horror:x|Oficial atormentado~Tormented Officer:c
Horado Rajacieno|Sacerdote Caramuerte~Death's Head Priest:ihuH|Acólito Caramuerte~Death's Head Acolyte:ihu|Guardabalí~Ward Guardian:ih|Murciélago del Horado mayor~Greater Kraul Bat:nsm|Tejepolvo Rajacieno~Razorfen Dustweaver:smx|Maestro de bestias Rajacieno~Razorfen Beastmaster:vxH|Instructor de bestias Rajacieno~Razorfen Beast Trainer:mxH|Sabio Caramuerte~Death's Head Sage:ix|Profeta Caramuerte~Death's Head Seer:ix|Totémico de Rajacieno~Razorfen Totemic:ix|Geomántico Rajacieno~Razorfen Geomancer:xH|Controlador Rajacieno~Razorfen Handler:xH
Profundidades de Roca Negra|Médico Yunque Colérico~Anvilrage Medic:ihuH|Oficial Yunque Colérico~Anvilrage Officer:ihs|Alguacil Yunque Colérico~Anvilrage Marshal:ihH|Guardaespaldas Crepuscular~Twilight Bodyguard:suH|Emisario Crepuscular~Twilight Emissary:muH|Capitán de Yunque Colérico~Anvilrage Captain:w|Torturador del Martillo Crepuscular~Twilight's Hammer Torturer:mH|Constructo Belisario~Warbringer Construct:s|Parroquiano beodo~Hammered Patron:s
Uldaman|Cazareliquias Forjatiniebla~Shadowforge Relic Hunter:ihnmH|Oráculo Grutacanto~Stonevault Oracle:ihuxH|Basilisco Dorsaljade~Jadespine Basilisk:idmu|Alcaudociélago~Shrike Bat:nm|Tejellama Grutacanto~Stonevault Flameweaver:muH|Asistente de piedra~Stone Steward:s|Geomántico Grutacanto~Stonevault Geomancer:mH|Escórpido lativenenoso~Venomlash Scorpid:v|Geólogo Forjatiniebla~Shadowforge Geologist:mH
Monasterio Escarlata|Capellán Escarlata~Scarlet Chaplain:ihuH|Abad Escarlata~Scarlet Abbot:ihuH|Protector Escarlata~Scarlet Protector:ihH|Arúspice Escarlata~Scarlet Scryer:idmH|Adepto Escarlata~Scarlet Adept:ihH|Muerto angustiado~Anguished Dead:iwc|Gallardo Escarlata~Scarlet Gallant:sm|Zahorí Escarlata~Scarlet Wizard:muH|Hechicero Escarlata~Scarlet Sorcerer:mH|Fantasma encantado~Haunting Phantasm:x|Evocador Escarlata~Scarlet Evoker:uH
Scholomance|Acólito de Scholomance~Scholomance Acolyte:ihm|Neófito de Scholomance~Scholomance Neophyte:itm|Invocador Oscuro de Scholomance~Scholomance Dark Summoner:cmx|Tutor espectral~Spectral Tutor:nm|Protector resucitado~Risen Protector:nm|Maestro espectral~Spectral Teacher:smu|Necromántico de Scholomance~Scholomance Necromancer:cH|Guerrero resucitado~Risen Warrior:sm|Necrófago malsano~Diseased Ghoul:e|Adepto de Scholomance~Scholomance Adept:mH|Guarda resucitado~Risen Guard:s|Ocultista de Scholomance~Scholomance Occultist:mu
La Masacre|Señor de la magia Gordok~Gordok Mage-Lord:idmu|Brujo Gordok~Gordok Warlock:scmux|Guardián Combadera~Warpwood Guardian:ihu|Guardián petrificado~Petrified Guardian:ihu|Jurapenas Mala Hierba~Wildspawn Felsworn:itmu|Hechicero Eldreth~Eldreth Sorcerer:idm|Capitán Gordok~Gordok Captain:itm|Espectrasma Eldreth~Eldreth Spectre:h|Timador Mala Hierba~Wildspawn Trickster:scv|Tosco Gordok~Gordok Brute:sw|Espíritu Eldreth~Eldreth Spirit:nm|Invocador Altonato~Highborne Summoner:mx
Sima Ígnea|Chamán Furia Ardiente~Ragefire Shaman:ih|Fiel abrasador~Searing Blade Cultist:c|Déspota abrasador~Searing Blade Enforcer:s|Brujo abrasador~Searing Blade Warlock:x
Las Minas de la Muerte|Ingeniero goblin~Goblin Engineer:xH|Formarrasca Defias~Defias Squallshaper:muH|Zahorí Defias~Defias Wizard:muH|Tallador de madera goblin~Goblin Woodcarver:s|Guardanegro Defias~Defias Blackguard:s|Sobrestante Defias~Defias Overseer:mH|Evocador Defias~Defias Evoker:uH|Pirata Defias~Defias Pirate:x
Cavernas de Brazanegra|Mago oscuro Crepuscular~Twilight Shadowmage:iqmxH|Oráculo Cegaluz~Blindlight Oracle:ihuH|Acólito Crepuscular~Twilight Acolyte:ihu|Aquamántivo Crepuscular~Twilight Aquamancer:mxH|Bruja de mar Brazanegra~Blackfathom Sea Witch:muH|Acechasombras Malarraíz~Fallenroot Shadowstalker:c|Cazatumbres Crepuscular~Twilight Loreseeker:mu|Quijaforte Aku'mai~Aku'mai Snapjaw:s|Habitabosta Cegaluz~Blindlight Muckdweller:v
Mazmorras de Ventormenta|Insurgente Defias~Defias Insurgent:sH
Zahúrda Rajacieno|Nigromante Caramuerte~Death's Head Necromancer:idmuxH|Alma gélida~Frozen Soul:nm|Invocador esquelético~Skeletal Summoner:cx|Cuerolanza marchito~Withered Spearhide:e|Geomántica Caramuerte~Death's Head Geomancer:mH|Capitán Astillóseo~Splinterbone Captain:s
Zul'Farrak|Cazasombras Furiarena~Sandfury Shadowhunter:dsmH|Reptador de la arena Sul'lithuz~Sul'lithuz Sandcrawler:sm|Guardián Furiarena~Sandfury Guardian:v
Cavernas de los Lamentos|Druida del Colmillo~Druid of the Fang:ihdm|Arrastrado descarriado~Deviate Shambler:ihu|Colminferno descarriado~Deviate Dreadfang:tm|Víbora descarriada~Deviate Viper:v|Agregador descarriado~Deviate Adder:v|Venala descarriada~Deviate Venomwing:v
Stratholme|Defensor carmesí~Crimson Defender:ihsmH|Hechicero carmesí~Crimson Sorcerer:idmuH|Ciudadano fantasmal~Ghostly Citizen:wc|Conjurador carmesí~Crimson Conjuror:imxH|Necromántico Thuzadin~Thuzadin Necromancer:mux|Reptador de la cripta~Crypt Crawler:nm|Vomitón bílico~Bile Spewer:vx|Cadáver destrozado~Mangled Cadaver:me|Nigromante Thuzadin~Thuzadin Shadowcaster:cm|Ciudadano espectral~Spectral Citizen:cm|Alma en pena plañidera~Shrieking Banshee:n|Bestia de la cripta~Crypt Beast:n
]==]

-- clave | escuela:jefes que hacen ese daño, de más a menos (10.2.2)
local ESCUELAS22 = [==[
Cumbre de Roca Negra|8:6,4:6,16:2
Zul'Gurub|8:5,32:4
Maraudon|8:2
Templo de Atal'Hakkar|8:8,32:4
Gnomeregan|8:1
Castillo de Colmillo Oscuro|32:2,8:2
Horado Rajacieno|8:4
Ruinas de Lordaeron|8:2
Profundidades de Roca Negra|4:9,32:6,8:4
Uldaman|8:2
Núcleo de Magma|4:5,32:3
Monasterio Escarlata|32:3
Scholomance|32:7,8:2,4:2
Ruinas de Ahn'Qiraj|8:2
Cavernas del Túmulo|16:1
La Masacre|32:6,8:4,64:4
Sima Ígnea|4:2
Las Minas de la Muerte|8:2
Cima Hyjal|8:1
Bastión Krol'dok|32:1
Cavernas de Brazanegra|8:3
Mazmorras de Ventormenta|8:1
Templo de Ahn'Qiraj|8:4
Zahúrda Rajacieno|4:1
Guarida Alanegra|4:4,32:4
Zul'Farrak|32:3,8:2
Guarida de Onyxia|4:1
Cavernas de los Lamentos|8:6
Stratholme|32:5,4:3,16:3
]==]

-- Quién da la misión, donde la lista tenía a otro.
local DADOR = { [722] = { "Grez Dedomaza, dentro de la mazmorra", "Hammertoe Grez, inside the dungeon" }, [1139] = { "Consejero Belgrum, en Forjaz", "Advisor Belgrum, in Ironforge" }, [2768] = { "Ingeniero jefe Pasaquillas, en Gadgetzan", "Chief Engineer Bilgewhizzle, in Gadgetzan" }, [4286] = { "Oralius, en Las Estepas Ardientes", "Oralius, in Burning Steppes" }, [95795] = { "Daewyn Songblade, dentro de la mazmorra", "Daewyn Songblade, inside the dungeon" }, [95790] = { "El diario de campo roto del campamento del principio, bajo el balcón; se entrega al Comisario Torio, en Forjaz (71, 16)", "The torn field journal at the camp below the first balcony; hand in to Curator Thorius, in Ironforge (71, 16)" }, [95925] = { "Comisario Torio, en Forjaz (71, 16): completa el mapa del Bancal", "Curator Thorius, in Ironforge (71, 16): fill in the map of the Terrace" }, [95928] = { "Mayena Abretierra, en el Altiplano del Vigía del Cielo de Mulgore (35, 22): cuatro cristales distintos", "Mayena Earthseeker, at Skywatcher Plateau in Mulgore (35, 22): four different crystals" }, [92069] = { "Ogtinc, en Azshara (42, 43): garras y colmillos", "Ogtinc, in Azshara (42, 43): claws and tusks" }, [97173] = { "Archimago Tiemporeja, en Dalaran (15, 74): tótem ritual, tras Melenasangre", "Archmage Timear, in Dalaran (15, 74): ritual totem, past Bloodmane" }, [97198] = { "Muln Furiatierra, en Mulgore (33, 23): tótem ritual, tras Melenasangre", "Muln Earthfury, in Mulgore (33, 23): ritual totem, past Bloodmane" }, [96771] = { "Ranath Zancanoche, en Dalaran (18, 66): acaba con Zalfan", "Ranath Nightstride, in Dalaran (18, 66): slay Zalfan" }, [96332] = { "Sargento Ulka, en la Isla de Alcaz (70, 19), tras «Right Place, Wrong Time»", "Sergeant Ulka, on Alcaz Island (70, 19), after Right Place, Wrong Time" }, [95309] = { "Sargento Ulka, en la Isla de Alcaz (70, 19), tras «Right Place, Wrong Time»; se entrega a Folkar, dentro", "Sergeant Ulka, on Alcaz Island (70, 19), after Right Place, Wrong Time; hand in to Folkar, inside" }, [95250] = { "Capitán Truman, dentro, a la izquierda de la entrada", "Captain Truman, inside, left of the entrance" }, [1318] = { "Capitán Kromcrush, en el ala norte, con el traje de ogro puesto o tras un tributo", "Captain Kromcrush, in the north wing, wearing the ogre suit or after a tribute run" } }

local function Partes(s, sep)
  local t = {}
  for p in (s .. sep):gmatch("(.-)%" .. sep) do t[#t + 1] = p end
  return t
end
local function Numeros(s)
  local t = {}
  for n in (s or ""):gmatch("%d+") do t[tonumber(n)] = true end
  return t
end

------------------------------------------------------------------------
-- 10.2.1: consejos por papel y notas de cada instancia. Cada idioma va en su archivo y solo se conserva el que se usa; un texto
-- se busca cuando se va a enseñar, así que no se construye ninguna tabla por jefe.
------------------------------------------------------------------------
local TEXTOS, LIBRES = {}, {}
function GL.PonerTextosInstancias1021(idioma, texto) TEXTOS[idioma] = texto end
local function Soltar1021()
  if GL.ingles then if TEXTOS.en then TEXTOS.es = nil end elseif TEXTOS.es then TEXTOS.en = nil end
end
local function Seccion1021(marca)
  local todo = (GL.ingles and TEXTOS.en) or (not GL.ingles and TEXTOS.es) or TEXTOS.es or TEXTOS.en
  local _, hasta = (todo or ""):find("\n" .. marca .. "\n", 1, true)
  if not hasta then return LIBRES end
  local fin = todo:find("\n[@#]", hasta) or #todo + 1
  local t = {}
  for tipo, texto in todo:sub(hasta + 1, fin - 1):gmatch("(%u) ([^\n]+)") do t[#t + 1] = { tipo, texto } end
  return t
end
if type(CreateFrame) == "function" then
  local marco = GL.MarcoInicio(CreateFrame("Frame"))
  marco:RegisterEvent("PLAYER_LOGIN")
  marco:SetScript("OnEvent", function(self) self:UnregisterAllEvents(); Soltar1021() end)
end
-- ¿Hay algo que desplegar? (P, R, E u O), sin construir el texto
function GL.HayNotasInstancia1021(clave)
  for _, x in ipairs(Seccion1021("@" .. tostring(clave))) do if x[1] ~= "A" then return true end end
  return false
end
local TITULOS = {
  A = { "Acceso", "Access" }, P = { "Preparación", "Preparation" }, R = { "Recorrido", "Route" }, E = { "Enemigos", "Enemies" }, O = { "Profesiones", "Professions" },
}
-- Notas de una instancia: las de un tipo, en una frase sin título; las de varios, cada una con su título y en el orden pedido.
function GL.NotasInstancia1021(clave, tipos)
  local t, l = Seccion1021("@" .. tostring(clave)), {}
  for tipo in tipos:gmatch(".") do
    local f = {}
    for _, x in ipairs(t) do if x[1] == tipo then f[#f + 1] = x[2] end end
    if tipo == "P" and #tipos > 1 then f[#f + 1] = GL.PreparacionInstancia1022(tostring(clave)) end   -- 10.2.2
    if #f > 0 then l[#l + 1] = (#tipos == 1 and "" or (Txt(TITULOS[tipo][1], TITULOS[tipo][2]) .. ": ")) .. table.concat(f, " ") end
  end
  return #l > 0 and table.concat(l, "\n") or nil
end

------------------------------------------------------------------------
-- Botín, PNJ y encuentros: se suman a las listas una sola vez, al cargar.
------------------------------------------------------------------------
-- Objetos que la lista tenía solo por su nombre inglés; el identificador es el del cliente de Forever.
local IDS = { ["Freya's Sigil"] = 272028, ["Stone Heart of the Watcher"] = 285952, ["Overseer's Keyring"] = 263992, ["Ornate Shackle Key"] = 274029 }

local function Aplicar()
  local lista, fuente, porNombre
  local guia = "Guías de Forever (Warcraft Tavern, warcraft.wiki.gg)"
  for linea in JEFES:gmatch("[^\n]+") do
    if linea:sub(1, 1) == "@" then
      local clave, ficha = linea:match("^@(.-)|(.*)$")
      lista = GL.WH.jefes[clave]
      fuente = "https://foreverdb.net/" .. (ficha:sub(1, 1) == "!" and ("guides/" .. ficha:sub(2)) or ("dungeon/" .. ficha))
      porNombre = {}
      for _, j in ipairs(lista or {}) do porNombre[j.n] = j end
    elseif lista then
      local c = Partes(linea, "|")
      local nuevo, npc = (c[2] or ""):match("^(%+?)(%d*)$")
      local j = porNombre[c[1]]
      if not j and nuevo == "+" then
        j = { n = c[1], botin = {}, nuevo102 = true }
        porNombre[c[1]], lista[#lista + 1] = j, j
      end
      if j then
        if npc and npc ~= "" and not j.npc then j.npc = tonumber(npc) end
        if (c[3] or "") ~= "" then j.ing = c[3] end
        -- La ficha colectiva comparte criatura con Baelog. Solo cuenta la victoria del encuentro.
        if c[1] == "Los enanos perdidos (Baelog, Eric y Olaf)" then j.soloEncuentro = 548 end
        j.muertes102 = tonumber(c[4])
        j.mec102 = (c[9] or "") ~= "" and c[9] or nil
        j.inm102 = (c[10] or "") ~= "" and c[10] or nil
        j.texto1021 = tonumber(c[11])
        j.botin = j.botin or {}
        local fuera, dudosos, vistos, hay = Numeros(c[6]), Numeros(c[7]), Numeros(c[8]), {}
        for id in (c[8] or ""):gmatch("(%d+)g") do vistos[tonumber(id)] = "g" end
        for i = #j.botin, 1, -1 do
          local o = j.botin[i]
          if not o.id then o.id = IDS[o.n or ""] end
          if o.id and fuera[o.id] then table.remove(j.botin, i)
          elseif o.id then
            hay[o.id] = true
            if dudosos[o.id] then o.pendiente977 = true
            elseif vistos[o.id] then o.pendiente977, o.fuente977 = nil, vistos[o.id] == "g" and guia or fuente end
          end
        end
        for alta in (c[5] or ""):gmatch("[^,]+") do
          local id, p, duda, g = alta:match("^(%d+):?([%d%.]*)(%??)(g?)$")
          id = tonumber(id)
          if id and not hay[id] then
            hay[id] = true
            j.botin[#j.botin + 1] = { id = id, p = tonumber(p), fuente977 = g == "g" and guia or fuente, pendiente977 = duda == "?" or nil }
          end
        end
      end
    end
  end
  -- Dos encuentros con sitio fijo en Classic que faltaban en el plano de Roca Negra: su aparición en CMaNGOS, llevada al
  -- dibujo con el ajuste de los otros ocho jefes de la planta (error medio 0,009). Referencia de Classic, sin certificar.
  local roca = GL._mapasAddon and GL._mapasAddon["Profundidades de Roca Negra"]
  for _, p in ipairs(roca and roca.plantas or {}) do
    if p.f == "m1584-2" then
      -- su sala es la Tumba de los Invocadores; la marca va en el brazo sur, porque el centro lo tapa el rótulo pintado
      table.insert(p.jefes, { 0.403, 0.377, GL.L("Los Siete"), overlay977 = true })
      table.insert(p.jefes, { 0.348, 0.639, GL.L("Ribbly Llavenrosca"), overlay977 = true })
    end
  end
  JEFES = nil
end
Aplicar()

------------------------------------------------------------------------
-- Mazmorras.lua llama a esto con la lista recién hecha de tu facción, antes de resolver los mapas.
------------------------------------------------------------------------
function GL.CompletarMazmorras102(datos, faccion)
  local por = {}
  for _, m in ipairs(datos) do por[m.clave] = m end
  for linea in INST:gmatch("[^\n]+") do
    local c = Partes(linea, "|")
    local m = por[c[1]]
    if m then
      local lo, hi = (c[2] or ""):match("^(%d+)%-(%d+)$")
      if lo then m.min, m.max = tonumber(lo), tonumber(hi) end
      local mapa, x, y = (c[3] or ""):match("^(%d+):([%d%.]+):([%d%.]+)$")
      if mapa then m.e = { m = tonumber(mapa), x = tonumber(x), y = tonumber(y) } end
      m.entrar102 = tonumber(c[4])
      if (c[5] or "") ~= "" then m.z = Txt(c[5], c[6]) end
    end
  end
  for linea in ENEMIGOS:gmatch("[^\n]+") do
    local clave, resto = linea:match("^(.-)|(.*)$")
    if por[clave] then por[clave].enemigos102 = resto end
  end
  if faccion ~= "Alliance" and faccion ~= "Horde" then return end
  local mia = faccion == "Alliance" and "A" or "H"
  local puestas = {}
  for _, m in ipairs(datos) do
    m.misiones = m.misiones or {}
    puestas[m.clave] = {}
    for _, q in ipairs(m.misiones) do
      if q.q then puestas[m.clave][q.q] = true end
      if DADOR[q.q] then q.d = Txt(DADOR[q.q][1], DADOR[q.q][2]) end
    end
  end
  for linea in MIS:gmatch("[^\n]+") do
    local c = Partes(linea, "|")
    local m, id = por[c[1]], tonumber(c[3])
    if m and c[2]:find(mia, 1, true) and not puestas[c[1]][id] then
      puestas[c[1]][id] = true
      m.misiones[#m.misiones + 1] = { n = Txt(c[4], c[5]), q = id, d = Txt(c[6], c[7]) }
    end
  end
  for linea in DETQ:gmatch("[^\n]+") do
    local clave, resto = linea:match("^(.-)|(.*)$")
    if por[clave] then
      local det = {}
      for id, nivel, comp in resto:gmatch("(%d+):(%d*)(c?)") do det[tonumber(id)] = { tonumber(nivel), comp == "c" } end
      for _, q in ipairs(por[clave].misiones) do
        local x = det[q.q]
        -- las que esta lista ya sacó de QuestieDB llevan su nivel escrito
        if x and x[1] and not q.d:find(Txt("desde nivel ", "from level "), 1, true) then q.d = q.d .. Txt(" · desde nivel ", " · from level ") .. x[1] end
        if x and x[2] then q.d = q.d .. Txt(" · se puede compartir", " · can be shared") end
      end
    end
  end
end

------------------------------------------------------------------------
-- Mecánicas por papel, para la ayuda de la lista de jefes.
------------------------------------------------------------------------
-- Cada etiqueta sale de las propiedades del hechizo (disipación, lanzamiento, objetivo, efecto), no de una estrategia.
local EFECTO = {
  i = { "se puede cortar", "can be interrupted" }, m = { "magia", "magic" }, c = { "maldición", "curse" }, e = { "enfermedad", "disease" }, v = { "veneno", "poison" },
  h = { "cura", "heals" }, u = { "se purga", "purgeable" }, a = { "daño en área", "area damage" }, k = { "cono frontal", "frontal cone" }, K = { "golpe de cola", "tail swipe" },
  l = { "alcanza a los de al lado", "hits those next to the target" }, g = { "salta entre jugadores", "jumps between players" }, t = { "mete miedo", "fears" }, s = { "aturde", "stuns" },
  d = { "duerme o desorienta", "sleeps or disorients" }, q = { "controla la mente", "mind control" }, n = { "silencia", "silences" }, r = { "inmoviliza", "roots" }, p = { "empuja", "knocks back" },
  x = { "invoca", "summons" }, w = { "reduce las curas", "cuts healing" }, j = { "lo refuerza", "buffs it" }, y = { "desarma", "disarms" }, z = { "refleja hechizos", "reflects spells" },
  f = { "carga", "charges" }, o = { "ralentiza", "slows" }, b = { "lo hace inmune", "makes it immune" },
}
local PAPELES = {
  { "T", "Tanques", "Tanks", { { "k", "de espaldas al grupo", "face it away from the group" }, { "p", "espalda contra una pared", "back against a wall" }, { "j", "guarda una defensa", "save a cooldown" }, { "y", "cuenta con el desarme", "expect the disarm" } } },
  { "S", "Sanadores", "Healers", { { "[mcev]", "disipa", "dispel" }, { "w", "guarda una cura fuerte", "save a strong heal" }, { "a", "daño de grupo", "group damage" } } },
  { "D", "Daño", "Damage", {} },   -- 10.2.2 (INC-25): consejo escrito para todo el que hace daño
  { "M", "Cuerpo a cuerpo", "Melee", { { "i", "corta", "interrupt" }, { "a", "apártate con poca vida", "step out when low" }, { "K", "nadie detrás", "nobody behind it" } } },
  { "R", "A distancia", "Ranged", { { "i", "corta", "interrupt" }, { "g", "separaos", "spread out" }, { "u", "purga", "purge" }, { "z", "no lances sobre", "do not cast into" }, { "x", "mata lo que invoque", "kill what it summons" } } },
}
local ESCUELAS = { { 1, "Físico", "Physical" }, { 2, "Sagrado", "Holy" }, { 4, "Fuego", "Fire" }, { 8, "Naturaleza", "Nature" }, { 16, "Escarcha", "Frost" }, { 32, "Sombras", "Shadow" }, { 64, "Arcano", "Arcane" } }
local function Escuelas(n)
  local t = {}
  n = tonumber(n) or 0
  for _, e in ipairs(ESCUELAS) do if math.floor(n / e[1]) % 2 == 1 then t[#t + 1] = Txt(e[2], e[3]) end end
  return table.concat(t, ", ")
end
local function Secreto(v) return issecretvalue and issecretvalue(v) and true or false end
local function NombreHechizo(id)
  local ok, i
  if C_Spell and C_Spell.GetSpellInfo then
    ok, i = pcall(C_Spell.GetSpellInfo, id)
    if ok and not Secreto(i) and type(i) == "table" and not Secreto(i.name) and type(i.name) == "string" and i.name ~= "" then return i.name end
  end
  if GetSpellInfo then
    ok, i = pcall(GetSpellInfo, id)
    if ok and not Secreto(i) and type(i) == "string" and i ~= "" then return i end
  end
end
-- { { nombre, etiquetas, visto (F registros, G guías) } } con los hechizos que el cliente sabe nombrar, sin repetir nombre.
local function Hechizos(j)
  local t, por = {}, {}
  for id, et, f in (j.mec102 or ""):gmatch("(%d+)([%lK]*)([FGP]?)") do
    local n = NombreHechizo(tonumber(id))
    if n then
      if por[n] then
        for e in et:gmatch(".") do if not por[n][2]:find(e, 1, true) then por[n][2] = por[n][2] .. e end end
        if f == "F" or por[n][3] == "" then por[n][3] = f end
      else por[n] = { n, et, f }; t[#t + 1] = por[n] end
    end
  end
  return t
end
local MAX_HECHIZOS, MAX_NOMBRES = 9, 4
function GL.MecanicasJefe102(j)
  if type(j) ~= "table" then return "" end
  local l, hechizos, forever, classic, citado = {}, Hechizos(j), false, false, false
  local textos = j.texto1021 and Seccion1021("#" .. j.texto1021) or LIBRES
  for i, h in ipairs(hechizos) do
    if h[3] == "F" then forever = true elseif h[3] == "G" then citado = true elseif h[3] ~= "P" then classic = true end
    if i <= MAX_HECHIZOS then
      local ef = {}
      for e in h[2]:gmatch(".") do if EFECTO[e] then ef[#ef + 1] = Txt(EFECTO[e][1], EFECTO[e][2]) end end
      l[#l + 1] = "· " .. h[1] .. (#ef > 0 and (": " .. table.concat(ef, ", ")) or "") .. (h[3] == "F" and Txt(" (visto en Forever)", " (seen in Forever)") or h[3] == "G" and Txt(" (citado en guías de Forever)", " (cited by Forever guides)") or h[3] == "P" and Txt(" (probable en Forever)", " (likely in Forever)") or "")
    end
  end
  if #l > 0 then table.insert(l, 1, Txt("Mecánicas", "Mechanics")) end
  for _, x in ipairs(textos) do if x[1] == "G" then l[#l + 1] = x[2] end end
  for _, p in ipairs(PAPELES) do
    local frases, avisos = {}, {}
    for _, x in ipairs(textos) do if x[1] == p[1] then frases[#frases + 1] = x[2] end end
    for _, r in ipairs(p[4]) do
      local n = {}
      for _, h in ipairs(hechizos) do if h[2]:find(r[1]) and #n < MAX_NOMBRES then n[#n + 1] = h[1] end end
      if #n > 0 then avisos[#avisos + 1] = Txt(r[2], r[3]) .. ": " .. table.concat(n, ", ") end
    end
    if #avisos > 0 then frases[#frases + 1] = table.concat(avisos, "; ") .. "." end
    if #frases > 0 then l[#l + 1] = Txt(p[2], p[3]) .. ": " .. table.concat(frases, " ") end
  end
  if j.inm102 then
    local e, r = j.inm102:match("^(%d*):(%d*)$")
    if (e or "") ~= "" then l[#l + 1] = Txt("Inmune a: ", "Immune to: ") .. Escuelas(e) .. "." end
    if (r or "") ~= "" then l[#l + 1] = Txt("Resiste mucho: ", "Strongly resists: ") .. Escuelas(r) .. "." end
    classic = true
  end
  if #textos > 0 then l[#l + 1] = Txt("Los consejos en frase son de guías y notas de Forever, sin comprobar en el juego.", "Full-sentence advice comes from Forever guides and patch notes, not checked in the game.") end
  if classic then l[#l + 1] = Txt((forever or citado) and "Lo que no lleva «visto» o «citado» son datos de Classic, sin confirmar." or "Datos de Classic, sin confirmar en Forever.", (forever or citado) and "Anything not marked \"seen\" or \"cited\" is Classic data, not confirmed." or "Classic data, not confirmed in Forever.") end
  if j.muertes102 then l[#l + 1] = string.format(Txt("Muertes registradas en Forever: %d (ForeverDB.net).", "Kills recorded in Forever: %d (ForeverDB.net)."), j.muertes102) end
  return table.concat(l, "\n")
end

function GL.TextoEntrar102(m)
  return Txt(" · se entra desde nivel ", " · enter from level ") .. m.entrar102
end

-- 10.2.2: qué conviene llevar, contado sobre las habilidades de los jefes y de los enemigos a vigilar. Es orientativo: no hay
-- ningún requisito aquí, y los números dicen cuántos lo piden.
local LLEVAR = {
  { "m", "quien quite magia", "someone to remove magic" }, { "c", "maldiciones", "curses" }, { "v", "venenos", "poisons" }, { "e", "enfermedades", "diseases" },
  { "t", "algo contra el miedo", "something against fear" }, { "u", "quien purgue", "someone to purge" }, { "i", "quien corte hechizos", "someone to interrupt" },
}
local function Cuentas(clave)   -- cuántos lo piden, por letra, y escuelas de daño de los jefes
  local cuenta, d = {}, {}
  local function Suma(et) for _, x in ipairs(LLEVAR) do if et:find(x[1], 1, true) then cuenta[x[1]] = (cuenta[x[1]] or 0) + 1 end end end
  for _, j in ipairs(GL.WH.jefes[clave] or {}) do
    local et = ""
    for e in (j.mec102 or ""):gmatch("%d+([%lK]*)") do et = et .. e end
    Suma(et)
  end
  for linea in ENEMIGOS:gmatch("[^\n]+") do
    if linea:sub(1, #clave + 1) == clave .. "|" then for et in linea:gmatch(":(%a*)") do Suma(et) end end
  end
  local total = 0
  for _, n in pairs(cuenta) do total = total + n end
  if total < 3 then return nil end   -- con tan pocos datos no hay consejo que dar
  for linea in ESCUELAS22:gmatch("[^\n]+") do
    if linea:sub(1, #clave + 1) == clave .. "|" then for e, n in linea:gmatch("(%d+):(%d+)") do d[#d + 1] = { tonumber(e), tonumber(n) } end end
  end
  return cuenta, d
end
-- 10.2.4: lo mismo, para pintarlo con iconos: { { letra, cuántos } }, { { escuela, cuántos, nombre } }, de más a menos
function GL.LlevarInstancia103(clave)
  local cuenta, d = Cuentas(clave)
  if not cuenta then return {}, {} end
  local l = {}
  for i, x in ipairs(LLEVAR) do if cuenta[x[1]] then l[#l + 1] = { x[1], cuenta[x[1]], i } end end
  table.sort(l, function(a, b) if a[2] ~= b[2] then return a[2] > b[2] end return a[3] < b[3] end)
  for _, x in ipairs(d) do x[3] = Escuelas(x[1]) end
  return l, d
end
function GL.PreparacionInstancia1022(clave)
  local cuenta, escuelas = Cuentas(clave)
  if not cuenta then return nil end
  local l, d = {}, {}
  for _, x in ipairs(LLEVAR) do if cuenta[x[1]] then l[#l + 1] = Txt(x[2], x[3]) .. " (" .. cuenta[x[1]] .. ")" end end
  for _, x in ipairs(escuelas) do d[#d + 1] = Escuelas(x[1]) .. " (" .. x[2] .. ")" end
  local t = #l > 0 and (Txt("Conviene llevar: ", "Worth bringing: ") .. table.concat(l, ", ") .. ".") or ""
  if #d > 0 then t = t .. (t ~= "" and " " or "") .. Txt("Daño mágico de los jefes: ", "Bosses' magic damage: ") .. table.concat(d, ", ") .. Txt("; ahí rinden las auras y pociones de protección.", "; protection auras and potions help there.") end
  if t == "" then return nil end
  return t .. Txt(" Entre paréntesis, cuántos jefes o enemigos lo hacen. Orientativo, no obligatorio.", " In brackets, how many bosses or enemies do it. A guide, not a requirement.")
end
-- 10.2.2: agrupados por lo que hay que hacer con ellos; un enemigo sale en cada grupo que le toca.
local GRUPOS_ENEMIGOS = {
  { "ihx", "Cortad o matad primero a", "Interrupt or kill first" }, { "qtdns", "Os quitan el control", "They take control away from you" },
  { "mcevw", "Dejan efectos que disipar", "They leave effects to dispel" }, { "u", "Purgad a", "Purge" }, { "H", "Huyen con poca vida (que no lleguen a otro grupo)", "They flee at low health (keep them from other packs)" },
}
-- 10.2.4: uno por enemigo, con lo que hace: { { n, qué = "cortar" | "control" | "disipar" | "purgar" | "huye", efectos } }
local QUE_HACER = { { "[ihx]", "cortar" }, { "[qtdns]", "control" }, { "[mcevw]", "disipar" }, { "u", "purgar" }, { "H", "huye" } }
function GL.EnemigosLista103(m)
  local r = {}
  for es, en, et in ((type(m) == "table" and m.enemigos102) or ""):gmatch("([^~|]+)~([^:|]+):(%a*)") do
    local que, ef = nil, {}
    for i, x in ipairs(QUE_HACER) do if not que and et:find(x[1]) then que = i end end
    for x in et:gmatch("%a") do if EFECTO[x] and x ~= "i" and x ~= "u" then ef[#ef + 1] = Txt(EFECTO[x][1], EFECTO[x][2]) end end
    if que then r[#r + 1] = { n = Txt(es, en), que = QUE_HACER[que][2], orden = que, i = #r, efectos = table.concat(ef, ", ") } end
  end
  table.sort(r, function(a, b) if a.orden ~= b.orden then return a.orden < b.orden end return a.i < b.i end)
  return r
end
local MAX_ENEMIGOS = 5
function GL.EnemigosMazmorra102(m)
  local l, todos = {}, {}
  for es, en, et in ((type(m) == "table" and m.enemigos102) or ""):gmatch("([^~|]+)~([^:|]+):(%a*)") do todos[#todos + 1] = { Txt(es, en), et } end
  for _, g in ipairs(GRUPOS_ENEMIGOS) do
    local t = {}
    for _, e in ipairs(todos) do
      local ef, toca = {}, e[2]:find("[" .. g[1] .. "]")
      for x in e[2]:gmatch("[" .. g[1] .. "]") do if EFECTO[x] and x ~= "i" and x ~= "u" then ef[#ef + 1] = Txt(EFECTO[x][1], EFECTO[x][2]) end end
      if toca and #t < MAX_ENEMIGOS then t[#t + 1] = e[1] .. (#ef > 0 and (" (" .. table.concat(ef, ", ") .. ")") or "") end
    end
    if #t > 0 then l[#l + 1] = Txt(g[2], g[3]) .. ": " .. table.concat(t, "; ") .. "." end
  end
  if #l == 0 then return nil end
  return Txt("Enemigos a vigilar, según Classic", "Enemies to watch, from Classic") .. "\n" .. table.concat(l, "\n")
end
