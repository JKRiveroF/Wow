-- Guía del Aventurero · 10.2.2: qué pide y dónde se entrega cada misión de mazmorra, y en qué estado está para tu personaje.
-- Datos: QuestieDB para Forever 1.60.1 (GPL-3.0) y guías de Forever de Warcraft Tavern para los niveles que no trae.
-- No toca el diario ni la ruta de leveo: solo lee. Lo que el juego no deja leer se queda sin afirmar.
local _, GL = ...
if type(GL) ~= "table" then return end
local L = GL.L

-- DET: misión | nivel para aceptarla | clases (máscara) | r = repetible | previas que hacen falta todas | previas de las que vale
-- una | pasos de la cadena hasta aquí | primera de la cadena | quién la recoge (negativo = objeto) | incompatibles con ella | oficio:habilidad | reputación
local DET = [==[
17|38||||2500|||1470|||
166|14||||155|7|65|234|||
167|15|||||||656|||
168|14|||||||656|||
214|14||||155|7|65|820|||
261|34|||||||1182|||
373|16|||||||1646|||
377|22|||||||270|||
378|22||||303|||1074|||
386|22|||||||859|||
387|22|||||||1719|||
388|22|||||||1721|||
391|16||||389|3|373|1719|||
704|30||||739|3|738|1344|||
709|30|||||||2785|||
721|35||||720|||2909|||
722|35||||721|3|720|2909|||
914|10||||1490|6|870|5770|||
959|14|||||||3665|||
962|14|||||||3419|||
971|18|||||||2786|||
1013|16|||||||2934|||
1014|18|||||||1938|||
1048|33|||||||2425|||
1049|28|||||||3978|||
1050|28|||||||3979|||
1051|25|||||||3982|||
1053|34||||1052|3|261|3980|||
1098|18|||||||4444|||
1101|29||||1100|||4048|||
1102|29|||||||4451|||
1109|30|||||||2055|||
1113|30||||1109|||2055|||
1139|35||||762|9|720|2918|||
1142|25|||||||4521|||
1144|23|||||||4508|||
1160|25||||1159|8|1149|4488|||
1193|56||r|||||-179485|||
1198|18|||||||4787|||
1199|20|||||||4784|||
1200|18|||||||4783|||
1221|20|||||||3446|||
1275|18|||||||8997|||
1318|56|||||||9000012|||
1360|33|||||||6294|||
1445|38||||1444|4|1424|1443|||
1446|38|||||||5598|||
1475|38||||1469|7|1448|5384|||
1486|13|||||||5767|||
1487|15|||||||5768|||
1489|12||||880|4|870|5769|||
1490|12||||1489|5|870|5770|||
1491|13||||865|||3446|||
1654|20|2|||1653|6|1649|6181|||
1701|20|1|||1702|3|1699|5413|||
1740|20|256||||||6247|||
1838|20|1|||1824|||5878|||
1951|30|128|||1950|4|1947|6546|||
1956|35|128|||1955|3|1954|6546|||
2040|15|||||||6579|||
2198|37|||||||6826|||
2199|37||||2198|||6826|||
2200|37||||2199|3|2198|6912|||
2201|37||||2200|4|2198|-112877|||
2202|36||||2258|||6868|||
2204|37||||2201|5|2198|6826|||
2240|35|||||||1356|||
2278|40|||||||-131474|||
2280|40||||2278|||3978|||
2283|37|||||||6986|||
2284|37||||2283|||6912|||
2318|37||||2284|3|2283|6868|||
2339|37||||2338|5|2283|6868|||
2340|37||||2339|6|2283|6986|||
2341|37||||2340|7|2283|6868|||
2342|33|||||||5651|||
2398|35|||||||6906|||
2418|30|||||||2817|||
2768|40|||||||7407|||
2769|40|||||||4453|||
2770|40|||||||4453|||
2841|25|||||||3412|||
2842|20|||||||7853|||
2843|20||||2842|||7853|||
2846|40|||||||6546|||
2861|40|||||||6546|||
2864|40|||||||7876|||
2865|40|||||||7876|||
2904|20|||||||7853|||
2922|20|||||||7944|||
2923|20|||||||7944|||
2924|24|||||||6169|||
2925|24|||||||6169|||
2926|20|||||||1268|||
2927|20|||||||1268|||
2928|20|||||||6579|||
2929|25|||||||7937|||
2930|25|||||||7950|||
2931|25|||||||7950|||
2936|40||||2935|4|2933|3188|||
2945|28|||||||-142487|||
2947|28||||2945|||6826|||
2949|28||||2945|||3412|||
2951|25|||||||-142487|4601,4602||
2953|25||r||2952,4605,4606|3|2951|-142487|4603,4604||
2962|20||||2926|||1268|||
2991|40||||2990|4|2988|8022|||
3042|40|||||||7804|||
3341|37|||||||2308|||
3373|48|||||||-148512|||
3375|37||r||2201|5|2198|6826|||
3380|46|||||||7771|||
3444|46||||3380,3445|||7771|||
3445|46|||||||7771|||
3446|46||||3444|3|3380|-148836|||
3447|46||||3444|3|3380|-148838|||
3523|32|||||||8516|||
3525|32||||3523|||-152097|||
3527|40||||3520|||8579|||
3528|40||||4787|4|3520|8579|||
3636|39|||||||1284|||
3802|48||||3801|||-164689|||
3906|48|||||||9084|||
3907|48||||3906|||9084|||
3981|48||||3906|||9020|||
3982|48||||3981|3|3906|9020|||
4002|48||||4001|5|3906|4949|||
4003|48||||4002|6|3906|8929|||
4004|48||||4003|7|3906|4949|||
4024|52||||4022,4023|||9459|||
4063|52||||4062|3|4061|2921|||
4081|48|||||||9077|||
4082|50||||4081|||9077|||
4083|40|||||||-164869||186:230|
4121|52||||4122|4|4081|9080|||
4122|52||||4082|3|4081|9520|||
4123|50|||||||9536|||
4126|50|||||||1267|||
4128|50|||||||1267|||
4132|52||||4121|5|4081|9077|||
4133|50|||||||9078|||
4134|50|||||||9078|||
4136|48|||||||9544|||
4143|47||||4142|3|4141|9119|||
4146|47||||4147|3|4145|9118|||
4201|50|||||||9500|||
4241|48||||4224|8|4182|9023|||
4242|48||||4241|9|4182|9560|||
4262|48|||||||9561|||
4263|48||||4262|||9561|||
4264|50||||4242|10|4182|9023|||
4282|50||||4264|11|4182|9023|||
4286|50|||||||9177|||
4322|50||||4282|12|4182|9560|||
4324|48|||||||9544|||
4341|50||||3701|3|3702|9021|||
4342|50||||4341|4|3702|9021|||
4361|50||||4342|5|3702|2784|||
4362|50||||4361|6|3702|8929|||
4363|50||||4362|7|3702|2784|||
4701|55|||||||9562|||
4724|55|||||||9081|||
4729|55|||||||10260|||
4734|57||||4810|5|4726|10267|||
4735|57||||4734|6|4726|10267|||
4742|57|||||||10299|||
4743|57||||4742|||10299|||
4764|57|||||||9565|||
4765|57||||4764|||2285|||
4766|57|||||||9565|||
4768|57|||||||9078|||
4769|57|||||||9078|||
4771|57||||5531|9|4726|11035|||
4788|40||||5065|6|3520|10460|||
4862|55|||||||10260|||
4866|55|||||||9563|||
4867|55|||||||10799|||
4903|55|||||||9077|||
4907|57||||4810|5|4726|10267|||
4974|55||||4941|3|4903|4949|||
4981|55|||||||10257|||
4982|55||||4981|||10257|||
4983|55||||4982|3|4981|9080|||
5001|55|||||||10257|||
5002|55||||5001|||9560|||
5047|57|||||||10637|||
5063|57||r||5047|||10637|||
5067|57||r||5047|||10637|||
5068|57||r||5047|||10637|||
5081|55||||5002|3|5001|9560|||
5089|55|||||||9560|||
5102|55||||5089|||9560|||
5103|55|||||||10637||164:270|
5122|55||r|||||10917|||
5125|55||||5122|||10917|||
5127|55||||5126|||10918||164:270|
5160|57|||||||10929|||
5166|57||||5164|5|5160|10976|||
5167|57||||5164|5|5160|10976|||
5212|55|||||||11035|||
5213|55||||5212|||11035|||
5214|55|||||||11033|||
5243|55|||||||11036|||
5251|55|||||||11039|||
5262|55||||5251|||11039|||
5263|55||||5262|3|5251|11039|||
5281|55|||||||11140|||
5282|55||||5281|||11140|||
5306|50|||||||11192|5305,5307|164:250|
5341|52|||||||11022|||
5343|52|||||||11023|||
5382|55|||||||11216|||
5384|55||||5515|3|5382|11216|||
5403|50||r||5401,5503,5405|||10840|||
5404|50||r||5401,5503,5405|||10840|||
5463|57||||5462|6|5382|-176631|||
5466|57||||5465|9|5382|11286|||
5505|55||||5803|8|5092|11056|||
5511|55||||5804|8|5096|11057|||
5515|55||||5382|||11216|||
5518|56|||||||14338|||
5525|56|||||||14338|||
5526|56||||5527|||11801|||
5528|56|||||||14322|||
5529|55|||||||11035|||
5531|57||||5522|8|4726|11035|||
5582|55||r||5529|||11035|||
5722|9|||||||11834|||
5723|9|||||||11833|||
5724|9||||5722|||11833|||
5725|9|||||||2425|||
5728|9||||5727|3|5726|4949|||
5761|9|||||||3216|||
5848|52||||5846|6|5542|1855|||
6141|34|||||||1182|||
6163|56|||6135,6136||3|6022|11878|||
6502|50||||6501|16|4182|10929|||
6521|28||||6522|||2425|||
6522|28|||||||2425|||
6561|18|||||||9087|||
6562|17|||||||12736|||
6563|17|||||||12736|||
6565|17||||6564|||12736|||
6569|55||||6568|7|4903|11872|||
6602|55||||6601|12|4903|10182|||
6626|28|||||||12866|||
6821|56|||6804,6805||||13278|||
6921|21|||||||12736|||
6922|21|||||||12736|||
6981|15|||||||8418|||
7028|41|||||||13656|||
7029|41|||||||11823|7041||
7041|41|||||||11715|7029||
7044|41|||||||13716|||
7046|41||||7044|||13716|||
7064|45|||||||13699|7065||
7065|45|||||||13698|7064||
7066|39|||||||11832|||
7067|39|||||||13717|||
7068|39|||||||7311|7070||
7070|39|||||||4967|7068||
7201|48||||3906|||9078|||
7441|54|||||||14355|||
7461|56|||||||14358|||
7462|56||||7461|||-179517|||
7463|60|128||||||14368|||
7481|54|||||||14373|||
7482|54|||||||14374|||
7483|54||r||7481,7482|||14368|||
7484|54||r||7481,7482|||14368|||
7485|54||r||7481,7482|||14368|||
7488|54|||||||7877|||
7489|54|||||||7776|||
7492|54|||||||7776|||
7494|54|||||||7877|||
7498|54|8||||||14383|||
7499|54|1||||||14383|||
7500|54|128||||||14383|||
7501|54|2||||||14382|||
7502|54|256||||||14382|||
7503|54|4||||||14382|||
7504|54|16||||||14381|||
7505|54|64||||||14381|||
7506|54|1024||||||14381|||
7507|60|3||||||14368|||
7508|60|3|||7507|||14368|||
7581|60|256||||||14463|||
7604|60|||||||12944|||
7629|60|256|||7625|4|7623|14437|||
7644|60|2|||7643|9|7638|928|||
7647|60|2|||7646|11|7638|14568|97185||
7703|56|||||||14325|||
7761|55|||||||-179880|||
7848|55|||||||14387|||
7877|56||||7461|||-179517|||
8232|50|4|||8231|4|8151|8405|||
8236|50|8|||8235|3|8234|6768|||
8253|50|128|||8252|3|8251|8379|||
8257|50|16|||8256|3|8255|10922|||
8413|50|64|||8412|3|8410|6176|||
8418|50|2|||8416|3|8414|10838|||
8422|50|256|||8421|3|8419|14470|||
8425|50|1|||8424|3|8423|7572|||
8733|60||||8555|8|8286|15624|||910
8945|58||||8929,8930|10|84147|16031|||
8946|58||||8945|11|84147|16016|||
8948|58||||8947|13|84147|16032|||
8949|58||||8948|14|84147|16032|||
8950|58||||8949|15|84147|16032|||
8961|58||||8960|19|84147|16033|||
8966|58|129|||8962,8963,8964,8965|21|84147|16033|8967,8968,8969||
8967|58|1280|||8962,8963,8964,8965|21|84147|16033|8966,8968,8969||
8968|58|12|||8962,8963,8964,8965|21|84147|16033|8966,8967,8969||
8969|58|82|||8962,8963,8964,8965|21|84147|16033|8966,8967,8968||
8989|58|1090|||8985,8986,8987,8988|24|84147|16033|8990,8991,8992||
8990|58|9|||8985,8986,8987,8988|24|84147|16033|8989,8991,8992||
8991|58|144|||8985,8986,8987,8988|24|84147|16033|8989,8990,8992||
8992|58|260|||8985,8986,8987,8988|24|84147|16033|8989,8990,8991||
8994|58||||8989,8990,8991,8992|25|84147|16033|||
8995|58||||8994|26|84147|16073|||
8996|58||||8995|27|84147|16033|||
9015|58||||8950|16|84147|16016|||
9053|50|1024|||9051|3|9052|9619|||
78916|25|||||||4783|||
78917|25|||||||9087|||
82062|48|||||||222530|||
92065|47||||86814|||236573|||576
92066|47|||||||249853|||576
92069|45|||||||9000004|||
92070|47|||||||249855|||576
92343|45||||92345,92346|||5770|||
92344|45||||92345,92346|||9000005|||
92401|15|||||||250686|||
92415|15|||||||14450|||
92421|15|||||||266484|||
92422|15||||99156|3|356|251001|||
92432|30|||||||269127|||
92456|24|||||||5502|||
92457|24||||92432|||269127|||
92458|24||||92432|||269127|96984||
92489|24|||||||5694|||
92753|9||||92752|7|92742|253279|||
93404|35||||93594|4|93394|254674|||
93604|35|||||||253527|||
94968|40||||95278|15|93786|256418|||
94972|39||||95278|15|93786|256710|||
94973|38||||94968|16|93786|256657|||
94974|38||||94973|17|93786|256657|||
94975|38||||94768|14|93786|258570|||
94980|38|||||||259250|||
94981|38||||94980|||259250|||
94982|40||||94890|5|94879|257558|||
94983|38||||94890|5|94879|9000003|||
94984|39||||94907|3|94881|257591|||
94998|38||||94997|7|94879|259287|||
95036|20|2|||95034|8|91858|248840|||
95189|15|||||||15991|95204||
95195|15|||||||466|||
95204|15|||||||7825|95189||
95216|15||||451|4|447|11835|||
95250|15|||||||9000007|||
95262|48||||95198|4|95194|-630604|||
95309|48||||95285|3|95284|260386|||
95454|48||||95309|4|95284|-630604|||
95483|48||||96369|6|95284|4949|||
95646|24||||275|4|276|1244|||
95647|24||||98282|||262681|||
95663|24|||||||13155|||
95664|24|||||||9087|||
95682|24||||95663|||13155|||
95697|24|||||||3368|||
95737|24|||||||1480|||
95772|24|||||||262465|||
95775|30||||95770|4|629|2519|||
95776|30|||95770,95773||4|629|2464|||
95787|30||||95786|5|204|2277|||
95788|30||||95786|5|204|2277|||
95789|34|||||||773|||
95790|55|||||||9000006|||
95791|34|||||||773|||
95795|24||||95772|||956|||
95809|24||||95647|3|98282|1480|||
95810|24|||||||1077|||
95924|55|||||||8256|||
95925|55|||||||9000006|||
95926|55|||||||2055|||
95928|55|||||||9000011|||
96332|48||||95285|3|95284|9000009|||
96334|48||||95285|3|95284|3144|||
96335|48|||||||264770|||
96337|48|||||||-611086|||
96369|48||||95454|5|95284|260386|||
96376|48||||96337|||3230|96377,96379||
96377|48||||96337|||6946|96376,96379||
96381|48||||95198|4|95194|260271|||
96393|9||||96391|||2784|||
96394|10|||||||264943|||
96395|10|||||||265002|||
96403|10|||||||265003|||
96602|48||r||96603|||252085|||
96603|48|||||||252085|||
96609|44|||||||29049|||
96770|39|||||||20735|||
96771|37|||||||9000002|||
96772|46|||||||20735|||
96773|34|||||||20735|||
96774|30|||||||264074|||
96775|42|||||||9000013|||
96776|43|||||||9000008|||
96800|30|||||||264265|||
96812|45||||96799|5|96797||||
96984|24||||92434|4|544|2410|92458||
96986|24|||||||2278|||
96987|24|||||||268743|||
96988|24|||||||11044|||
97049|55|||||||10136|||
97130|34|||||||9000001|||
97173|52|||||||9000001|||
97196|34|||||||264078|||
97197|46|||||||259119|||
97198|52|||||||9000010|||
97288|15|||||||2055|||
97327|55|||||||235903|||
98325|55|||||||9077|||
98423|9|||||||2784|||
98685|54||r||7481,7482|||14368|||
98815|24||||484|||2094|||
98823|24||||95664|||259118|||
98824|24||||95810|||5387|||
]==]
local ENTREGA = [==[
-630604|Perfumed Note|Perfumed Note|
-611086|Connery's Trunk|Connery's Trunk|
-179880|La marca de Drakkisath|Drakkisath's Brand|
-179517|Tesoro de los Shen'dralar|Treasure of the Shen'dralar|
-179485|Trampa rota|Broken Trap|
-176631|Regalo de Menethil|Menethil's Gift|
-164869|Cáliz espectral|Spectral Chalice|
-164689|Monumento a Franclorn Forjador|Monument of Franclorn Forgewright|
-152097|Blandón de Belnistrasz|Belnistrasz's Brazier|
-148838|Ídolo de Hakkar|Idol of Hakkar|
-148836|Altar de Hakkar|Altar of Hakkar|
-148512|Fuente de esencia|Essence Font|
-142487|La Chispamática 5200|The Sparklematic 5200|
-131474|Los Discos de Norgannon|The Discs of Norgannon|
-112877|Cuenco de visión de Talvash|Talvash's Scrying Bowl|
234|Gryan Mantorrecio|Gryan Stoutmantle|40
270|Consejero Tallolino|Councilman Millstipe|10
466|General Marcus Jonathan|General Marcus Jonathan|1519
656|Wilder Cardortiga|Wilder Thistlenettle|1519
773|Krazek|Krazek|33
820|Explorador Riell|Scout Riell|40
859|Guardia Berton|Guard Berton|44
928|Lord Grisillo Quiebrasombras|Lord Grayson Shadowbreaker|1519
956|Dorin Filosón|Dorin Songblade|44
1074|Motley Garmason|Motley Garmason|11
1077|Prospector Whelgar|Prospector Whelgar|11
1182|Hermano Antón|Brother Anton|405
1244|Rethiel el Guardaverde|Rethiel the Greenwarden|11
1267|Ragnar Cebatruenos|Ragnar Thunderbrew|1
1268|Oci Voltiflop|Ozzie Togglevolt|1
1284|Arzobispo Benedictus|Archbishop Benedictus|1519
1344|Prospector Vetaferro|Prospector Ironband|38
1356|Prospector Pico Tormenta|Prospector Stormpike|1537
1443|Fel'zerul|Fel'zerul|8
1470|Ghak Sanadón|Ghak Healtouch|38
1480|Caitlin Grassman|Caitlin Grassman|11
1646|Baros Alexston|Baros Alexston|1519
1719|Alcaide Thelagua|Warden Thelwater|1519
1721|Nikova Raskol|Nikova Raskol|1519
1855|Tirión Vadín|Tirion Fordring|139
1938|Dalar Tejalba|Dalar Dawnweaver|130
2055|Maestro boticario Faranell|Master Apothecary Faranell|1497
2094|James Halloran|James Halloran|11
2277|Maestro cultural Dibbs|Loremaster Dibbs|267
2278|Melisara|Melisara|267
2285|Conde Remington Bonacresta|Count Remington Ridgewell|1519
2308|Andrew Brownell|Andrew Brownell|1497
2410|Magus Wordeen Vacuamirada|Magus Wordeen Voidglare|267
2425|Varimathras|Varimathras|1497
2464|Comandante Aggro'gosh|Commander Aggro'gosh|33
2519|Kin'weelay|Kin'weelay|33
2784|Rey Magni Barbabronce|King Magni Bronzebeard|1537
2785|Theldurin el Perdido|Theldurin the Lost|3
2786|Gerrig Agarrahueso|Gerrig Bonegrip|1537
2817|Aparejez|Rigglefuzz|3
2909|Grez Dedomaza|Hammertoe Grez|3
2918|Consejero Belgrum|Advisor Belgrum|1537
2921|Lotwil Veriatus|Lotwil Veriatus|3
2934|Vigilante Bel'dugur|Keeper Bel'dugur|1497
3144|Eitrigg|Eitrigg|1637
3188|Maestro Gadrin|Master Gadrin|14
3216|Neeru Hojafuego|Neeru Fireblade|1637
3230|Nazgrel|Nazgrel|1637
3368|Borstan|Borstan|1637
3412|Nogg|Nogg|1637
3419|Boticaria Zamah|Apothecary Zamah|1638
3446|Mebok Mizzyrix|Mebok Mizzyrix|17
3665|Operador de grúa Pelardo|Crane Operator Bigglefuzz|17
3978|Sabio Buscaverdad|Sage Truthseeker|1638
3979|Bibliotecaria Mae Palipolvo|Librarian Mae Paledust|1537
3980|Raleigh el Devoto|Raleigh the Devout|267
3982|Monika Sengutz|Monika Sengutz|267
4048|Díscolo Falfildel|Falfindel Waywarder|357
4444|Mortacechador Vincent|Deathstalker Vincent|209
4451|Auld Picopiedra|Auld Stonespire|1638
4453|Wizzle Pernolatón|Wizzle Brassbolts|400
4488|Parqual Fintallas|Parqual Fintallas|1497
4508|Willix el Importador|Willix the Importer|491
4521|Treshala Arroyobarbecho|Treshala Fallowbrook|1657
4783|Selgorm Guardalbas|Dawnwatcher Selgorm|1657
4784|Guardia Argenta Manados|Argent Guard Manados|1657
4787|Guardia Argenta Thaelrid|Argent Guard Thaelrid|719
4949|Thrall|Thrall|1637
4967|Archimago Tervosh|Archmage Tervosh|15
5384|Brohann Barriliga|Brohann Caskbelly|1519
5387|Alto Expedicionario Magellas|High Explorer Magellas|1537
5413|Furen Barbalarga|Furen Longbeard|1519
5502|Shylamiir|Shylamiir|1519
5598|Exiliado Atal'ai|Atal'ai Exile|47
5651|Patrick Garrett|Patrick Garrett|1497
5694|Sumo Hechicero Andromath|High Sorcerer Andromath|1519
5767|Nalpak|Nalpak|17
5768|Ebru|Ebru|17
5769|Archidruida Hamuul Runatótem|Arch Druid Hamuul Runetotem|1638
5770|Nara Bravacrín|Nara Wildmane|1638
5878|Thun'grim Vistafuego|Thun'grim Firegaze|17
6169|Klockmort Palmalicate|Klockmort Spannerspan|1537
6176|Bath'rah el Vigía del viento|Bath'rah the Windwatcher|36
6181|Jordan Fontana|Jordan Stilwell|1
6247|Doan Karhan|Doan Karhan|17
6294|Krom Brazorrecio|Krom Stoutarm|1537
6546|Tabetha|Tabetha|15
6579|Shoni el Shilenshioso|Shoni the Shilent|1519
6768|Lord Jorach Ravenholdt|Lord Jorach Ravenholdt|36
6826|Talvash del Kissel|Talvash del Kissel|1537
6868|Jarkal Musgofusión|Jarkal Mossmeld|3
6906|Baelog|Baelog|1337
6912|Restos de un paladín|Remains of a Paladin|1337
6946|Renzik "Cuchillo"|Renzik "The Shiv"|1519
6986|Dran Droffers|Dran Droffers|1637
7311|Uthel'nay|Uthel'nay|1637
7407|Ingeniero jefe Pasaquillas|Chief Engineer Bilgewhizzle|440
7572|Héroe caído de la Horda|Fallen Hero of the Horde|8
7771|Marvon Buscarroblones|Marvon Rivetseeker|440
7776|Talo Pezuñahendida|Talo Thornhoof|357
7804|Trenton Mazaligera|Trenton Lighthammer|440
7825|Oran Contorpiente|Oran Snakewrithe|1497
7853|Scooty|Scooty|33
7876|Tran'rek|Tran'rek|440
7877|Latronicus Lanzaluna|Latronicus Moonspear|357
7937|Alto Mecachifle Mekkatorque|High Tinker Mekkatorque|1537
7944|Maestro manitas Sobrechispa|Tinkmaster Overspark|1537
7950|Maestro mecánico Funditubo|Master Mechanic Castpipe|1537
8022|Thadius Sombramacabra|Thadius Grimshade|4
8256|Comisario Torio|Curator Thorius|1537
8379|Archimago Xylem|Archmage Xylem|16
8405|Ogtinc|Ogtinc|16
8418|Fala Ventsalvia|Falla Sagewind|17
8516|Belnistrasz|Belnistrasz|722
8579|Yeh'kinya|Yeh'kinya|440
8929|Princesa Moira Barbabronce|Princess Moira Bronzebeard|1585
8997|Gershala Noctusurro|Gershala Nightwhisper|148
9020|Comandante Gor'shak|Commander Gor'shak|1585
9021|Kharan Martillazo|Kharan Mighthammer|1585
9023|Alguacil Windsor|Marshal Windsor|1585
9077|Señor de la guerra Dientegore|Warlord Goretooth|3
9078|Maga oscura Vivian Latumba|Shadowmage Vivian Lagrave|3
9080|Lexlort|Lexlort|3
9081|Galamav el Preciso|Galamav the Marksman|3
9084|Truenozón|Thunderheart|3
9087|Bashana Runatótem|Bashana Runetotem|1638
9118|Larion|Larion|490
9119|Muigin|Muigin|490
9177|Oralius|Oralius|46
9459|Cyrus Therepentio|Cyrus Therepentous|46
9500|Coima Nagmara|Mistress Nagmara|1585
9520|Grark Lorkrub|Grark Lorkrub|46
9536|Maxwort Suprandor|Maxwort Uberglint|46
9544|Yuka Llavenrosca|Yuka Screwspigot|46
9560|Mariscal Maxwell|Marshal Maxwell|46
9561|Jalinda Espiga|Jalinda Sprig|46
9562|Helendis Rivacuerno|Helendis Riverhorn|46
9563|John Andrajoso|Ragged John|46
9565|Mayara Alasol|Mayara Brightwing|46
9619|Abrecaminos Torwa|Torwa Pathfinder|490
10136|Químico Fuely|Chemist Fuely|1497
10182|Rexxar|Rexxar|405
10257|Bijou|Bijou|1583
10260|Kibler|Kibler|46
10267|Tinkee Vaporio|Tinkee Steamboil|46
10299|Infiltrador Escudo del Estigma|Scarshield Infiltrator|1583
10460|Prospector Ferrobota|Prospector Ironboot|440
10637|Malyfous Martilloscuro|Malyfous Darkhammer|618
10799|Warosh|Warosh|1583
10838|Comandante Ashlam Puñovalor|Commander Ashlam Valorfist|28
10840|Oficial Argenta Purocorazón|Argent Officer Pureheart|28
10917|Aurius|Aurius|2017
10918|Lorax|Lorax|618
10922|Greta Pezuñamusgo|Greta Mosshoof|361
10929|Haleh|Haleh|618
10976|Jeziba|Jeziba|28
11022|Alexi Barov|Alexi Barov|85
11023|Weldon Barov|Weldon Barov|28
11033|Smokey LaRue|Smokey LaRue|139
11035|Betina Bigglezink|Betina Bigglezink|139
11036|Leonid Barthalomew el Venerado|Leonid Barthalomew the Revered|139
11039|Duque Nicholas Zverenhoff|Duke Nicholas Zverenhoff|139
11044|Doctor Martin Felben|Doctor Martin Felben|1497
11056|Alquimista Arbington|Alchemist Arbington|28
11057|Boticario Dithers|Apothecary Dithers|85
11140|Egan|Egan|139
11192|Kilram|Kilram|618
11216|Eva Sarkhoff|Eva Sarkhoff|28
11286|Magistrado Marduke|Magistrate Marduke|28
11715|Talendria|Talendria|405
11801|Rabine Saturna|Rabine Saturna|493
11823|Vark Marcaguerra|Vark Battlescar|405
11832|Guardián Rémulos|Keeper Remulos|493
11833|Rahauro|Rahauro|1638
11834|Maur Tótem Siniestro|Maur Grimtotem|2437
11835|Theodore Griffs|Theodore Griffs|1497
11872|Myranda la Fada|Myranda the Hag|28
11878|Nathanos Clamañublo|Nathanos Blightcaller|139
12736|Je'neu Sancrea|Je'neu Sancrea|331
12866|Myriam Lunacanta|Myriam Moonsinger|17
12944|Lokhtos Tratoscuro|Lokhtos Darkbargainer|1585
13155|Agente Mortacechador|Deathstalker Agent|11
13278|Duque Hydraxis|Duke Hydraxis|16
13656|Willow|Willow|405
13698|Vigilante Marandis|Keeper Marandis|405
13699|Selendra|Selendra|405
13716|Celebras el Redimido|Celebras the Redeemed|2100
13717|Paria Centauro|Centaur Pariah|405
14322|Vapuleador Kreeg|Stomper Kreeg|2557
14325|Capitán Kromcrush|Captain Kromcrush|2557
14338|Knot Llavededo|Knot Thimblejack|2557
14355|Azj'Tordin|Azj'Tordin|357
14358|Anciano Shen'dralar|Shen'dralar Ancient|2557
14368|Tradicionalista Lydros|Lorekeeper Lydros|2557
14373|Sabio Korolusk|Sage Korolusk|357
14374|Erudito Runaespina|Scholar Runethorn|357
14381|Tradicionalista Javon|Lorekeeper Javon|2557
14382|Tradicionalista Mykos|Lorekeeper Mykos|2557
14383|Tradicionalista Kildrath|Lorekeeper Kildrath|2557
14387|Lothos Levantagrietas|Lothos Riftwaker|51
14437|Gorzeeki Ojosalvajes|Gorzeeki Wildeyes|46
14450|Supervisora de huérfanos Ruiseñor|Orphan Matron Nightingale|1519
14463|Daio el Decrépito|Daio the Decrepit|4
14470|Diblis|Impsy|361
14568|Arremetedor Atracoscuro|Darkreaver's Fallen Charger|2057
15624|Brizna del bosque|Forest Wisp|141
15991|Lady Dena Kennedy|Lady Dena Kennedy|1519
16016|Anthion Harmon|Anthion Harmon|139
16031|Ysida Harmon|Ysida Harmon|2017
16032|Falrin Tallarbol|Falrin Treeshaper|2557
16033|Bodley|Bodley|
16073|Espíritu de Lord Valthalak|Spirit of Lord Valthalak|1583
20735|Archmage Lan'dalock|Archmage Lan'dalock|36
29049|Arille Azuregaze|Arille Azuregaze|36
222530|Rugged Traveler|Rugged Traveler|1584
235903|Ekkal|Ekkal|
236573|Gatekeeper Rageroar|Gatekeeper Rageroar|16
248840|Trevan Rol|Trevan Rol|130
249853|Lorekeeper Nok|Lorekeeper Nok|
249855|Unele|Unele|
250686|Tabitha Heartweaver|Tabitha Heartweaver|130
251001|Deathguard Kristof|Deathguard Kristof|85
252085|Archmage Celindra|Archmage Celindra|36
253279|Alba Fairmoon|Alba Fairmoon|40
253527|Kog'thug the Brave|Kog'thug the Brave|
254674|Woodwyrd|Woodwyrd|
256418|Krom'rosh|Krom'rosh|16591
256657|Kreza Darkthorn|Kreza Darkthorn|16591
256710|Tran'gul|Tran'gul|16591
257558|Demar Brant|Demar Brant|16591
257591|Ashe Amberhall|Ashe Amberhall|16591
258570|Da'grosh|Da'grosh|16591
259118|Muln Earthfury|Muln Earthfury|215
259119|Alaana Stormwalker|Alaana Stormwalker|215
259250|Alphonse Dumas|Alphonse Dumas|16591
259287|Melanie Sable|Melanie Sable|16591
260271|Sully McCleary|Sully McCleary|15
260386|Commander Folkar|Commander Folkar|16620
262465|Daewyn Songblade|Daewyn Songblade|16732
262681|Ardin Grassman|Ardin Grassman|16732
264074|Mazu'kon|Mazu'kon|215
264078|Sutara Plainstalker|Sutara Plainstalker|215
264265|Magus Olvek|Magus Olvek|36
264770|Mason Connery|Mason Connery|16620
264943|Afadra Dunwall|Afadra Dunwall|1537
265002|Auxiliar fantasmal|Ghostly Attendant|16919
265003|Thom Filch|Thom Filch|1537
266484|Morbin Lightbane|Morbin Lightbane|1497
268743|Rexxie Aferracobre|Rexxie Copperclutch|16544
269127|Image of Archmage Modera|Image of Archmage Modera|130
9000001|Archimago Tiemporeja|Archmage Timear|36
9000002|Ranath Zancanoche|Ranath Nightstride|36
9000003|Sergeant Riftan|Sergeant Riftan|16591
9000004|Ogtinc|Ogtinc|16
9000005|Mathrengyl Garroso|Mathrengyl Bearwalker|1657
9000006|Comisario Torio|Curator Thorius|1537
9000007|Capitán Truman, dentro|Captain Truman, inside|
9000008|Olana Brighthoof|Olana Brighthoof|215
9000009|Sargento Ulka|Sergeant Ulka|15
9000010|Muln Furiatierra|Muln Earthfury|215
9000011|Mayena Abretierra|Mayena Earthseeker|215
9000012|Capitán Kromcrush|Captain Kromcrush|2557
9000013|Mazu'kon|Mazu'kon|215
]==]
local NOMBRE = [==[
65|La hermandad de los Defias|The Defias Brotherhood
155|La hermandad de los Defias|The Defias Brotherhood
204|Mala medicina|Bad Medicine
261|El sendero Escarlata|Down the Scarlet Path
275|Ampollas en la tierra|Blisters on The Land
276|Patas sucias|Tramping Paws
303|La guerra contra los Hierro Negro|The Dark Iron War
356|Patrulla de la retaguardia|Rear Guard Patrol
373|La carta sin enviar|The Unsent Letter
389|Bazil Thredd|Bazil Thredd
447|Una fórmula mortal|A Recipe For Death
451|Una fórmula mortal|A Recipe For Death
484|Piel de crocolisco joven|Young Crocolisk Skins
544|Colarse en la cárcel|Prison Break In
629|El Arrecife Mortal|The Vile Reef
720|Un signo de esperanza|A Sign of Hope
721|Un signo de esperanza|A Sign of Hope
738|Encontrar a Agmond|Find Agmond
739|Murdaloc|Murdaloc
762|Un embajador de mal|An Ambassador of Evil
865|Los cuernos de raptor|Raptor Horns
870|Las Charcas del Olvido|The Forgotten Pools
880|Fuentes de vida|Altered Beings
1052|El sendero Escarlata|Down the Scarlet Path
1100|El diario de Henrig Soliceja|Lonebrow's Journal
1109|Guano del Horado|Going, Going, Guano!
1149|Prueba de fe|Test of Faith
1159|Prueba de conocimiento|Test of Lore
1424|Charca de Lágrimas|Pool of Tears
1444|Vuelve con Fel'Zerul|Return to Fel'Zerul
1448|En búsqueda del templo|In Search of The Temple
1469|El relato de Rapsodio|Rhapsody's Tale
1489|Hamuul Runatótem|Hamuul Runetotem
1490|Nara Bravacrín|Nara Wildmane
1649|Escrito sobre valor|The Tome of Valor
1653|La prueba de rectitud|The Test of Righteousness
1699|El guantelete de Rethban|The Rethban Gauntlet
1702|El forjador de escudos|The Shieldsmith
1824|Prueba en Tierra de Gigantes|Trial at the Field of Giants
1947|Viaje al pantano|Journey to the Marsh
1950|Santo y seña|Get the Scoop
1954|El orbe infernal|The Infernal Orb
1955|El exorcismo|The Exorcism
2198|El collar hecho añicos|The Shattered Necklace
2199|Esa información tiene un precio|Lore for a Price
2200|El regreso a Uldaman|Back to Uldaman
2201|Encuentra las gemas|Find the Gems
2258|Componentes de Tierras Inhóspitas|Badlands Reagent Run
2278|Los discos de platino|The Platinum Discs
2283|La recuperación del collar|Necklace Recovery
2284|La recuperación del collar, 2ª parte|Necklace Recovery, Take 2
2338|La traducción del diario|Translating the Journal
2339|Encuentra las gemas y la fuente de poder|Find the Gems and Power Source
2340|Entregar las gemas|Deliver the Gems
2500|Componentes de Tierras Inhóspitas|Badlands Reagent Run
2842|Scooty, ingeniero jefe|Chief Engineer Scooty
2926|Gnogaine|Gnogaine
2933|Botellas de veneno|Venom Bottles
2935|Consulta al maestro Gadrin|Consult Master Gadrin
2945|Un anillo sucio|Grime-Encrusted Ring
2951|¡El Destellamatic 5200!|The Sparklematic 5200!
2952|¡El Destellamatic 5200!|The Sparklematic 5200!
2988|Las jaulas de Secacorteza|Witherbark Cages
2990|Thadius Sombramacabra|Thadius Grimshade
3380|El Templo Sumergido|The Sunken Temple
3444|El Círculo de Piedras|The Stone Circle
3445|El Templo Sumergido|The Sunken Temple
3520|Los espíritus de los estriadores|Screecher Spirits
3523|La plaga de la Zahúrda|Scourge of the Downs
3701|Las humeantes Ruinas de Thaurissan|The Smoldering Ruins of Thaurissan
3702|Las ruinas humeantes de Thaurissan|The Smoldering Ruins of Thaurissan
3801|El legado de los Hierro Negro|Dark Iron Legacy
3906|La discordia de las llamas|Disharmony of Flame
3981|Comandante Gor'shak|Commander Gor'shak
4001|¿Qué pasa?|What Is Going On?
4002|Los Reinos del Este|The Eastern Kingdom
4003|El rescate real|The Royal Rescue
4022|Un sabor a llamarada|A Taste of Flame
4023|Un sabor a llamarada|A Taste of Flame
4061|La revuelta de las máquinas|The Rise of the Machines
4062|La revuelta de las máquinas|The Rise of the Machines
4081|MATAR INMEDIATAMENTE: enanos Hierro Negro|KILL ON SIGHT: Dark Iron Dwarves
4082|MATAR INMEDIATAMENTE: oficiales Hierro Negro de alto rango|KILL ON SIGHT: High Ranking Dark Iron Officials
4121|¡Estás en un aprieto!|Precarious Predicament
4122|Grark Lorkrub|Grark Lorkrub
4141|Muigin y Larion|Muigin and Larion
4142|Visita a Gregan|A Visit to Gregan
4145|Larion y Muigin|Larion and Muigin
4147|El taller de Marvon|Marvon's Workshop
4182|La amenaza de los dragonantes|Dragonkin Menace
4224|Los verdaderos maestros|The True Masters
4241|El alguacil Windsor|Marshal Windsor
4242|Esperanza perdida|Abandoned Hope
4262|Gran maestro Pyron|Overmaster Pyron
4264|Una nota arrugada|A Crumpled Up Note
4282|Una brizna de esperanza|A Shred of Hope
4341|Kharan Martillazo|Kharan Mighthammer
4342|El relato de Kharan|Kharan's Tale
4361|Portador de malas noticias|The Bearer of Bad News
4362|El destino del reino|The Fate of the Kingdom
4605|¡El Destellamatic 5200!|The Sparklematic 5200!
4606|¡El Destellamatic 5200!|The Sparklematic 5200!
4726|Esencia de cría|Broodling Essence
4734|Un huevo congelado|Egg Freezing
4742|El sello de ascensión|Seal of Ascension
4764|El Broche de Equipasino|Doomrigger's Clasp
4787|El huevo antiguo|The Ancient Egg
4810|Vuelve con Tinkee|Return to Tinkee
4903|La orden del Señor de la Guerra|Warlord's Command
4941|La sabiduría de Eitrigg|Eitrigg's Wisdom
4981|La espía Bijou|Operative Bijou
4982|Las pertenencias de Bijou|Bijou's Belongings
5001|Las pertenencias de Bijou|Bijou's Belongings
5002|Un mensaje para Maxwell|Message to Maxwell
5047|¡Pip Perspicaz, a su servicio!|Pip Quickwit, At Your Service!
5065|Las tablillas perdidas de Mosh'aru|The Lost Tablets of Mosh'aru
5089|Orden del general Drakkisath|General Drakkisath's Command
5092|Despejando el camino|Clear the Way
5096|Distracción Escarlata|Scarlet Diversions
5122|El medallón de Fe|The Medallion of Faith
5126|La historia de Lorax|Lorax's Tale
5160|El Protectorado de la matrona|The Matron Protectorate
5164|Catálogo del Díscolo|Catalogue of the Wayward
5212|La carne no miente|The Flesh Does Not Lie
5251|El archivista|The Archivist
5262|La verdad cae del cielo|The Truth Comes Crashing Down
5281|Espíritus inquietos|The Restless Souls
5382|Doctor Theolen Krastinov, el Carnicero|Doctor Theolen Krastinov, the Butcher
5401|Comisión del Alba Argenta|Argent Dawn Commission
5405|Comisión de El Alba Argenta|Argent Dawn Commission
5462|El moribundo, Ras Levescarcha|The Dying, Ras Frostwhisper
5465|Memorias del Vínculo del Alma|Soulbound Keepsake
5503|Comisión del Alba Argenta|Argent Dawn Commission
5515|Bolsa de los horrores de Krastinov|Krastinov's Bag of Horrors
5522|Leonid Barthalomew|Leonid Barthalomew
5527|Un relicario de pureza|A Reliquary of Purity
5529|Crías de dragón apestadas|Plagued Hatchlings
5531|Betina Bigglezink|Betina Bigglezink
5542|Perros demoníacos|Demon Dogs
5722|Buscando la cartera perdida|Searching for the Lost Satchel
5726|Enemigos ocultos|Hidden Enemies
5727|Enemigos ocultos|Hidden Enemies
5803|El escarabajo de Araj|Araj's Scarab
5804|El escarabeo de Araj|Araj's Scarab
5846|De amor y familia|Of Love and Family
6022|Matar con un propósito|To Kill With Purpose
6135|Alatardecer, cómo te odio…|Duskwing, Oh How I Hate Thee...
6136|El corpulento|The Corpulent One
6501|El Ojo del dragón|The Dragon's Eye
6522|Una alianza nefasta|An Unholy Alliance
6564|Lealtad a los dioses antiguos|Allegiance to the Old Gods
6568|El testamento de Rexxar|The Testament of Rexxar
6601|El ascenso|Ascension...
6804|Agua envenenada|Poisoned Water
6805|Sirocosos y reptarenas|Stormers and Rumblers
7044|Leyendas de Maraudón|Legends of Maraudon
7461|Locura interior|The Madness Within
7481|Leyendas élficas|Elven Legends
7482|Leyendas élficas|Elven Legends
7507|Compendio de Nostro|Nostro's Compendium
7623|Lord Pesadilla|Lord Banehollow
7625|Polvo estelar xorothiano|Xorothian Stardust
7638|Lord Grisillo Quiebrasombras|Lord Grayson Shadowbreaker
7643|El antiguo espíritu equino|Ancient Equine Spirit
7646|El cristal de adivinación|The Divination Scryer
8151|El talismán del cazador|The Hunter's Charm
8231|Los vándalos marinos|Wavethrashing
8234|Bolsa azur sellada|Sealed Azure Bag
8235|Los fragmentos codificados|Encoded Fragments
8251|El polvo mágico|Magic Dust
8252|El coral de las sirenas|The Siren's Coral
8255|Los trotadores Pezuñamusgo|Of Coursers We Know
8256|El icor de los no-muertos|The Ichor of Undeath
8286|Lo que nos depara el futuro|What Tomorrow Brings
8410|Maestría elemental|Elemental Mastery
8412|ótem de espíritu|Spirit Totem
8414|Expulsión de los demonios|Dispelling Evil
8416|Piedras inertes de la Plaga|Inert Scourgestones
8419|Pedido de un diablillo|An Imp's Request
8421|La mercancía equivocada|The Wrong Stuff
8423|Parentesco guerrero|Warrior Kinship
8424|La guerra contra los Sombra Jurada|War on the Shadowsworn
8555|Encomienda a los Vuelos|The Charge of the Dragonflights
8929|Buscando a Anthion|In Search of Anthion
8930|Buscando a Anthion|In Search of Anthion
8945|La súplica de un muerto|Dead Man's Plea
8947|La extraña petición de Anthion|Anthion's Strange Request
8948|Un viejo amigo de Anthion|Anthion's Old Friend
8949|La vendetta de Falrin|Falrin's Vendetta
8950|El encantamiento del provocador|The Instigator's Enchantment
8960|El triste destino de Bodley|Bodley's Unfortunate Fate
8962|Componentes importantes|Components of Importance
8963|Componentes importantes|Components of Importance
8964|Componentes importantes|Components of Importance
8965|Componentes importantes|Components of Importance
8985|Más componentes importantes|More Components of Importance
8986|Más componentes importantes|More Components of Importance
8987|Más componentes importantes|More Components of Importance
8988|Más componentes importantes|More Components of Importance
8989|La parte derecha del amuleto de Lord Valthalak|The Right Piece of Lord Valthalak's Amulet
8990|La parte derecha del amuleto de Lord Valthalak|The Right Piece of Lord Valthalak's Amulet
8991|La parte derecha del amuleto de Lord Valthalak|The Right Piece of Lord Valthalak's Amulet
8992|La parte derecha del amuleto de Lord Valthalak|The Right Piece of Lord Valthalak's Amulet
8994|Últimos preparativos|Final Preparations
8995|Mea Culpa, Lord Valthalak|Mea Culpa, Lord Valthalak
9051|Prueba de toxicidad|Toxic Test
9052|Veneno de pétalo de sangre|Bloodpetal Poison
84147|An Earnest Proposition|An Earnest Proposition
86814|Blackmaw Counter-Offensive|Blackmaw Counter-Offensive
91858|Diplomatic Incident|Diplomatic Incident
92345|Beneath Nordrassil|Beneath Nordrassil
92346|Beneath Nordrassil|Beneath Nordrassil
92432|An Alarming Request|An Alarming Request
92434|Blood in the Streets|Blood in the Streets
92742|Testing the Wells|Testing the Wells
92752|Explosive Consultation|Explosive Consultation
93394|Meeting the Magister|Meeting the Magister
93594|Word of the Woods|Word of the Woods
93786|A Message in Blood|A Message in Blood
94768|Bring Me His Head|Bring Me His Head
94879|Scraps of Knowledge|Scraps of Knowledge
94881|Curious Trinkets|Curious Trinkets
94890|Bring Me His Head|Bring Me His Head
94907|A Small Favor|A Small Favor
94968|Eye of Mugg|Eye of Mugg
94973|Krol'dok Moulding|Krol'dok Moulding
94980|Krol'dok Moulding|Krol'dok Moulding
94997|Lingering Essence|Lingering Essence
95034|The Debt|The Debt
95194|Our Man in Theramore|Our Man in Theramore
95198|The Return of the King?|The Return of the King?
95278|It Is Time, Brother...|It Is Time, Brother...
95284|The Elite of the Elite|The Elite of the Elite
95285|Right Place, Wrong Time|Right Place, Wrong Time
95309|No Orc Left Behind|No Orc Left Behind
95454|The Honor of the Kor'kron|The Honor of the Kor'kron
95647|Lost in the Thicket Things|Lost in the Thicket Things
95663|Dragonmaw Rumors|Dragonmaw Rumors
95664|Elder Knowledge|Elder Knowledge
95770|Locating the Lost City|Locating the Lost City
95772|Songblade Search|Songblade Search
95773|Enemies in the Water|Enemies in the Water
95786|An Acquaintance in Southshore|An Acquaintance in Southshore
95810|Lost Relic Carry|Lost Relic Carry
96337|More Valuable Than Gold|More Valuable Than Gold
96369|Bad News for Folkar|Bad News for Folkar
96391|Underground Map|Underground Map
96603|Unstable Magic|Unstable Magic
96797|The Orphan|The Orphan
96799|A Heavy Responsibility|A Heavy Responsibility
98282|Alchemical Hazards|Alchemical Hazards
99156|Rear Guard Patrol|Rear Guard Patrol
]==]
local ZONA = [==[
1|Dun Morogh|Dun Morogh
3|Tierras Inhóspitas|Badlands
4|Las Tierras Devastadas|Blasted Lands
8|Pantano de las Penas|Swamp of Sorrows
10|Bosque del Ocaso|Duskwood
11|Los Humedales|Wetlands
14|Durotar|Durotar
15|Marjal Revolcafango|Dustwallow Marsh
16|Azshara|Azshara
17|Los Baldíos|The Barrens
28|Tierras de la Peste del Oeste|Western Plaguelands
33|Vega de Tuercespina|Stranglethorn Vale
36|Montañas de Alterac|Alterac Mountains
38|Loch Modan|Loch Modan
40|Páramos de Poniente|Westfall
44|Montañas Crestagrana|Redridge Mountains
46|Las Estepas Ardientes|Burning Steppes
47|Tierras del Interior|The Hinterlands
51|La Garganta de Fuego|Searing Gorge
85|Claros de Tirisfal|Tirisfal Glades
130|Bosque de Argénteos|Silverpine Forest
139|Tierras de la Peste del Este|Eastern Plaguelands
141|Teldrassil|Teldrassil
148|Costa Oscura|Darkshore
209|Castillo de Colmillo Oscuro|Shadowfang Keep
215|Mulgore|Mulgore
267|Laderas de Trabalomas|Hillsbrad Foothills
331|Vallefresno|Ashenvale
357|Feralas|Feralas
361|Frondavil|Felwood
400|Las Mil Agujas|Thousand Needles
405|Desolace|Desolace
440|Tanaris|Tanaris
490|Cráter de Un'Goro|Un'Goro Crater
491|Horado Rajacieno|Razorfen Kraul
493|Claro de la Luna|Moonglade
618|Cuna del Invierno|Winterspring
719|Cavernas de Brazanegra|Blackfathom Deeps
722|Zahúrda Rajacieno|Razorfen Downs
1337|Uldaman|Uldaman
1497|Entrañas|Undercity
1519|Ventormenta|Stormwind
1537|Forjaz|Ironforge
1583|Cumbre de Roca Negra|Blackrock Spire
1584|Profundidades de Roca Negra|Blackrock Depths
1585|Profundidades de Roca Negra|Blackrock Depths
1637|Orgrimmar|Orgrimmar
1638|Cima del Trueno|Thunder Bluff
1657|Darnassus|Darnassus
2017|Stratholme|Stratholme
2057|Scholomance|Scholomance
2100|Maraudon|Maraudon
2437|Sima Ígnea|Ragefire Chasm
2557|La Masacre|Dire Maul
16544|Ciudad de Dalaran|City of Dalaran
16591|Clarofluvial|Riverglades
16620|Prisión de Alcaz|Alcaz Prison
16732|Excavación|Excavation Site
16919|Salón de los Feudales|Hall of Thanes
]==]

local function Txt(es, en) return GL.ingles and en or es end
local function Partes(s)
  local t = {}
  for p in (s .. "|"):gmatch("([^|]*)|") do t[#t + 1] = p end
  return t
end
local function Ids(s)
  local t = {}
  for n in (s or ""):gmatch("%d+") do t[#t + 1] = tonumber(n) end
  return t
end
-- Los nombres se buscan en su texto cuando hacen falta, sin dejar otra tabla en memoria.
local function Busca(texto, id)
  local linea = ("\n" .. texto):match("\n" .. (tostring(id):gsub("%-", "%%-")) .. "|([^\n]*)")
  return linea and Partes(linea)
end

local ficha
local function Ficha(id)
  if not ficha then
    ficha = {}
    for linea in DET:gmatch("[^\n]+") do
      local a = linea:match("^(%d+)|")
      if a then ficha[tonumber(a)] = linea end
    end
  end
  local f = ficha[id]
  if type(f) == "string" then
    local c = Partes(f)
    f = { nivel = tonumber(c[2]), clases = tonumber(c[3]), repetible = c[4] == "r", todas = Ids(c[5]), alguna = Ids(c[6]),
      pasos = tonumber(c[7]), primera = tonumber(c[8]), entrega = tonumber(c[9]), excluye = Ids(c[10]), oficio = c[11], reputacion = tonumber(c[12]) }
    ficha[id] = f
  end
  return f
end
GL.FichaMision1022 = Ficha

-- «X, en Zona» de quien recoge la misión
function GL.EntregaMision1022(id)
  local f = Ficha(id)
  local c = f and f.entrega and Busca(ENTREGA, f.entrega)
  if not c then return nil end
  local z = c[3] ~= "" and Busca(ZONA, c[3])
  return Txt(c[1], c[2]) .. (z and (L", en " .. Txt(z[1], z[2])) or "")
end
function GL.NombreMision1022(id)
  local c = Busca(NOMBRE, id)
  return c and Txt(c[1], c[2])
end

local CLASE = { WARRIOR = 1, PALADIN = 2, HUNTER = 4, ROGUE = 8, PRIEST = 16, SHAMAN = 64, MAGE = 128, WARLOCK = 256, DRUID = 1024 }
local function MiClase()
  if type(UnitClass) ~= "function" then return nil end
  local ok, _, c = pcall(UnitClass, "player")
  if not ok or (issecretvalue and issecretvalue(c)) then return nil end
  return CLASE[c]
end
local function Hecha(id)   -- true, false o nil si el juego no deja leerlo
  if GL.HistorialRequisitoR37 then return GL.HistorialRequisitoR37(id) end
  return GL.MisionCompletada and GL.MisionCompletada(id) or false
end

-- Estado para tu personaje: "diario", "hecha", "clase" (de otra clase), "otra" (hiciste una incompatible), "repetible",
-- "nivel" (y el que pide), "previa" (y la que falta) o "coger". Ante la duda, "coger": nunca se da por imposible.
function GL.EstadoMision1022(id)
  if GL.MisionEnDiario and GL.MisionEnDiario(id) == true then return "diario" end
  if Hecha(id) == true then return "hecha" end
  local f = Ficha(id)
  if not f then return "coger" end
  local mia = MiClase()
  if f.clases and mia and math.floor(f.clases / mia) % 2 == 0 then return "clase" end
  for _, x in ipairs(f.excluye) do if Hecha(x) == true then return "otra", x end end
  for _, x in ipairs(f.todas) do if Hecha(x) == false then return "previa", x end end
  if #f.alguna > 0 then
    local falta = f.alguna[1]
    for _, x in ipairs(f.alguna) do if Hecha(x) ~= false then falta = nil; break end end
    if falta then return "previa", falta end
  end
  local ok, nivel = pcall(function() return GL.NivelJugadorR14 and GL.NivelJugadorR14() end)
  if ok and type(nivel) == "number" and f.nivel and nivel < f.nivel then return "nivel", f.nivel end
  return f.repetible and "repetible" or "coger"
end

-- Recuento de una lista de misiones: total no cuenta las de otra clase, las repetibles ni las incompatibles.
function GL.CuentaMisiones1022(lista)
  local r, vistos = { total = 0, hecha = 0, diario = 0, coger = 0, nivel = 0, previa = 0, clase = 0, repetible = 0, otra = 0 }, {}
  for _, q in ipairs(lista or {}) do
    local id = tonumber(q.q)
    if id and not vistos[id] then
      vistos[id] = true
      local e = GL.EstadoMision1022(id)
      r[e] = r[e] + 1
      if e ~= "clase" and e ~= "repetible" and e ~= "otra" then r.total = r.total + 1 end
    end
  end
  return r
end

-- Orden para una visita: lo que ya llevas, lo que puedes coger, lo que aún pide algo y al final lo que no te toca.
local ORDEN = { diario = 1, coger = 2, repetible = 3, previa = 4, nivel = 5, hecha = 6, otra = 7, clase = 8 }
function GL.OrdenVisita1022(lista)
  local t = {}
  for i, q in ipairs(lista or {}) do
    local e, x = "coger", nil
    if tonumber(q.q) then e, x = GL.EstadoMision1022(tonumber(q.q)) end
    t[i] = { q = q, estado = e, dato = x, i = i }
  end
  table.sort(t, function(a, b)
    if a.estado ~= b.estado then return ORDEN[a.estado] < ORDEN[b.estado] end
    return a.i < b.i
  end)
  return t
end

local OFICIO = { ["164"] = "Herrería", ["186"] = "Minería" }
local FACCION = { [576] = { "Bastión Fauces de Madera", "Timbermaw Hold" }, [910] = { "Linaje de Nozdormu", "Brood of Nozdormu" } }
local function Pide(f)
  local t = ""
  local o, n = (f.oficio or ""):match("^(%d+):(%d+)$")
  if o and OFICIO[o] then t = L" · pide " .. L(OFICIO[o]) .. " " .. n end
  local r = f.reputacion and FACCION[f.reputacion]
  if r then t = t .. L" · pide reputación neutral con " .. Txt(r[1], r[2]) end
  return t
end

-- Lo que falta saber de una misión según su estado
function GL.ExtraMision1022(id, estado, dato)
  if estado == "coger" and Ficha(id) then return Pide(Ficha(id)) end
  if estado == "diario" then
    local e = GL.EntregaMision1022(id)
    return e and (L" · se entrega a " .. e) or ""
  elseif estado == "nivel" then return L" · necesitas nivel " .. dato
  elseif estado == "repetible" then return L" · repetible"
  elseif estado == "otra" then return L" · ya hiciste otra incompatible"
  elseif estado == "previa" then
    local f, n = Ficha(id), GL.NombreMision1022(dato)
    if not n then return "" end
    local p = f.primera and f.primera ~= dato and GL.NombreMision1022(f.primera)
    return L" · antes: " .. "[" .. n .. "]" .. (p and (L", cadena de " .. f.pasos .. L" desde " .. "[" .. p .. "]") or "")
  end
  return ""
end

-- Una línea con lo que da de sí la visita
function GL.ResumenVisita1022(lista)
  local r, t = GL.CuentaMisiones1022(lista), {}
  if r.diario > 0 then t[#t + 1] = r.diario .. L" en el diario" end
  if r.coger > 0 then t[#t + 1] = r.coger .. L" para coger" end
  if r.previa > 0 then t[#t + 1] = r.previa .. L" con misión previa" end
  if r.nivel > 0 then t[#t + 1] = r.nivel .. L" piden más nivel" end
  if r.hecha > 0 then t[#t + 1] = r.hecha .. L" hechas" end
  if #t == 0 then return nil end
  return L"Tu visita: " .. table.concat(t, ", ") .. "."
end
