# RungWorks: ontwerp (29-12-2026, versie 10)

Status: goedgekeurd op 29-12-2026 (v9). Nieuw in v10: proefresultaten, verdeling in blokken, knoppenbalk. *RungWorks* is een werknaam.

## Bedoeling
Een Factorio-mod waarmee PLC's het hele bandensysteem aansturen. Je bouwt zelf modules (bijvoorbeeld voor tandwielen), een module vraagt wat ze nodig heeft, en precies die levering komt bij haar aan. Onderweg blijven de andere modules eraf. Opzet en gedrag zijn geïnspireerd op de Siemens S7.

Voorbeeld: module 6 vraagt 100 ijzeren platen. De opslag aan de andere kant van de map zet ze op de band, ze rijden voorbij modules 1 tot 5, en module 6 haalt ze eraf. Via splitters, ondergrondse banden en grijparmen die van band A naar band B overzetten, blijft het systeem weten waar ze liggen.

Geslaagd als: geen volle gemengde banden waarbij de laatste in de rij niets krijgt. Wie iets vraagt, krijgt het.

## Twee manieren van werken
De speler kiest zelf, en kan beide door elkaar gebruiken:

1. **Beheersysteem:** zonder te programmeren. Je zegt "van A naar B" of "200 ijzer in die kist"; het systeem zoekt het aanbod en levert via de banden.
2. **PLC programmeren:** eigen logica in ladderdiagram en later code.

Beide gebruiken dezelfde PLC, I/O-koppeling en bandvolging. Een toestel wordt door één van de twee aangestuurd, niet door beide.

## Niet
Safety, Profinet, HMI, GRAPH, Siemens-logo, een merknaam als productnaam, een kopie van hun grafisch ontwerp. Treinen en logistieke robots als vervoer. In de mod staat: "geïnspireerd op Siemens S7, niet verbonden met Siemens".

## Randvoorwaarden
- Factorio 2.1 (stabiel: 2.1.28). Werkt met en zonder Space Age; getest met Space Age.
- Alles deterministisch en opgeslagen in `storage`. Multiplayer wordt nog niet getest.
- Nederlands en Engels.
- **Factorio-stijl:** blokken, iconen, vensters en geluiden sluiten aan bij het basisspel (eigen GUI-stijlen van Factorio, afbeeldingen afgeleid van het basisspel). Niets mag als vreemd aanvoelen.
- Factorio draait niet in de ontwikkelomgeving: de opdrachtgever test in het spel, met per versie een testlijst.
- De repository is openbaar. Code uit andere mods alleen na controle van de licentie.

## Aanpakken
### Tekenen
| Aanpak | Voordeel | Nadeel |
|---|---|---|
| Editor in het spel (raster) | Alles op één plek, live | Meeste werk, geen vrij tekenen |
| Browser-editor + importcode | Mooier tekenen | Niet live |
| Alleen SCL-tekst | Snel | Geen ladder |

Gekozen: **editor in het spel**. SCL komt later als extra.

### Leveringen
| Aanpak | Voordeel | Nadeel |
|---|---|---|
| A. Echt volgen per stapel | Meerdere bestellingen tegelijk op één band | Moeilijkste stuk, rekenkracht |
| B. Tellen, één levering per band | Veel eenvoudiger | Anderen wachten, volgorde moet behouden blijven |

Gekozen: **A**.

## Werking

### PLC en I/O
- Een eigen blok. Elk blok heeft een naam en een eigen programma. Een nieuw blok staat in STOP.
- Groene draad = ingangen, rode draad = uitgangen.
- Je klikt een aangesloten toestel aan (band, splitter, grijparm, kist, machine) en kent een adres toe, bijvoorbeeld `PLC1 I0.1` of `PLC1 Q0.1`.
- De PLC leest en stuurt dat toestel zelf. Toestellen op dezelfde draad worden dus niet bij elkaar opgeteld; de draad bepaalt wat bereikbaar is.
- De I/O-kaart toont per adres: naam, toestel, plaats, draad, toestand, met een knop die naar de plek op de kaart springt.
- Losse signalen op de draad blijven ook koppelbaar (bijvoorbeeld water < 500).

### Knoppenbalk
Knoppen in Factorio's snelkoppelingenbalk naast de hotbar, in de stijl van het spel: in- of uitgang toewijzen, I/O-overzicht openen, markeringen tonen of verbergen. Klik op een knop en dan op een band, splitter of arm; rechtsklik stopt. Sneltoetsen blijven als extra.

### Portaal
Projectboom (OB1, later FC/FB/DB), tag-tabel, I/O-kaart, ladder-editor, watch-tabel, RUN/STOP, en later de lijst met bestellingen.

### Ladder en scan
Netwerken als raster; parallelle takken met verticale verbindingen; spoelen rechts. Scan: ingangen lezen, netwerken van boven naar onder, uitgangen schrijven. Timers en tellers als in S7. Tijd in speltijd (60 ticks per seconde).

### Meerdere PLC's
Eén PLC is master. De anderen zijn ermee verbonden met een masterdraad (via palen, zichtbaar op de map), melden zich bij naam aan en worden in vaste cycli uitgelezen. Zonder draadverbinding geen communicatie.

### Rollen
Er is één PLC-blok. Per blok kiest de speler een rol: **banden**, **vloeistoffen**, **energie** of **stations**. De rol bepaalt welke toestellen en vensters het blok aanbiedt.

### Vraag en aanbod
- Een module vraagt: item, aantal, afleverpunt (bijvoorbeeld "minimaal 400 in de eindkist, anders bouwen").
- De master houdt de wachtrij bij. Vragen naar hetzelfde item tellen op; elke bestelling houdt haar eigen stapels.
- Aan de bron zet een grijparm precies dat aantal op de band; elke stapel wordt aan de bestelling gekoppeld.
- De PLC telt per arm: is de bestelling vol, dan gaat de arm uit.
- Verdwijnt een stapel onverwacht (opgeraapt, band afgebroken), dan wordt het tekort opnieuw besteld.

### Verdelen over meerdere modules
Alleen aftellen is niet genoeg: een module die na elk verbruikt item bijbestelt, houdt haar arm open en laat niets voorbij.
- **Ondergrens:** pas bijbestellen onder een minimum, dan in een keer aanvullen tot het gewenste aantal.
- **Blokken om de beurt:** de bron levert per module een aaneengesloten blok. Een arm staat alleen aan als alles wat hij kan pakken van zijn eigen blok is, en uit op de grens van twee blokken.
- **Tekort:** verbruiken de modules meer dan de bron levert, dan krijgt iedereen om de beurt een blok. Een hogere prioriteit geeft meer blokken per beurt.

### Volgen op de band
- Elke stapel op een band heeft een nummer en een plaats (`get_detailed_contents`: `unique_id`, `position`). Het nummer geldt alleen zolang het item op banden ligt.
- Grijparm: kan niet op nummer kiezen, ook niet door hem op het juiste moment aan te zetten (op een volle band pakt hij de buur). De PLC kiest op itemsoort (filter), telt aantallen en houdt de arm uit zolang het blok van een ander passeert. Na een arm heeft de stapel een nieuw nummer en wordt ze opnieuw gekoppeld.
- Een band schakelen gaat via de circuitbesturing; `disabled_by_script` werkt niet op banden.
- Splitter: in 2.1 stuurbaar op invoervoorrang, uitvoervoorrang en filter. Voorrang laat bij een volle uitgang toch de andere kant toe; een filter is strikt maar kiest op itemsoort. De PLC schakelt op het moment dat de stapel aankomt.
- Ondergrondse band: heeft eigen lijnen voor het ondergrondse stuk, gedeeld tussen beide uiteinden.
- Gemengde band: elke stapel heeft zijn eigen soort en plaats.
- Route: de mod loopt het bandennet af van bron naar afleverpunt en weet welke splitters en armen geschakeld moeten worden.
- Alleen bestelde stapels worden gevolgd, en banden worden alleen bij armen en splitters gelezen, niet overal elke tick.

### Sorter: ring en reject-lijn
Zoals een sorteerinstallatie met karretjes op een rail: producten gaan op een **ring** en worden bij de juiste module door een splitter afgevoerd.
- Wat niet afgeleverd kan worden (module vol, uit of afgebroken) blijft niet staan: het rijdt verder en kan via de ring **terug naar de stock**.
- Kan dat niet, dan gaat het naar een **reject-lijn**, die terugloopt of in een reject-kist eindigt. Een sorter heeft er altijd een.
- De reject-kist wordt **eerst leeggemaakt**: pas daarna komt hetzelfde product uit de stock.
- Voorstel van Claude: de PLC zet niets nieuws op de ring als die te vol raakt (instelbare grens), anders loopt de ring vast.

### Baanrollen
Een stuk band krijgt een rol door het aan te klikken: **invoer**, **ring**, **afvoer** (met de module) of **reject-lijn**. Elke rol heeft een eigen zichtbare markering, en de sorter volgt de lijn zoals aangeduid. Voorstel van Claude: eerst rollen op gewone banden; eigen bandtypes kunnen later als het nodig blijkt.

### Beheersysteem: vraag en aanbod
Zoals de logistieke robots in het spel, maar dan over de banden.
- Een kist of magazijn krijgt een rol: **aanbod** (hier mag uit gehaald worden) of **vraag** (item en gewenste voorraad).
- Ligt de voorraad in een vraagkist onder het gewenste aantal, dan zoekt het systeem een aanbod, kiest een route en levert via grijparmen, banden en splitters.
- Ook een eenmalige opdracht kan: "breng 100 platen van A naar B".

### Magazijnbeheer
- Werkt met veel kisten of magazijnen. Elke gewone container telt mee, ook die uit een magazijnmod; geen enkele magazijnmod is verplicht. Met Warehousing Enhanced werkt de mod samen zonder er code uit over te nemen of haar te bundelen.
- **Sorteren:** bulk komt binnen en gaat automatisch naar het juiste magazijn (dit magazijn staal, dat magazijn koper).
- **Gemengde magazijnen** mogen ook. Bij het uitnemen kies je wat eruit komt (ijzer, koper), zodat het gesorteerd de band op gaat.
- Een overzicht toont wat waar ligt.

### PLC in STOP of afgebroken
In STOP of zonder stroom staan de uitgangen uit (zoals bij S7). Wordt het blok afgebroken, dan worden alle banden, splitters en grijparmen weer gewoon vrij.

### Space Age
- Een bestelling noemt item én **kwaliteit**.
- **Bedorven** items vallen uit de bestelling, gaan naar de reject-lijn en worden opnieuw besteld.
- **Gestapelde banden:** tellen per item, niet per plek op de band.
- **Planeten:** een masterdraad stopt per oppervlak; elke planeet of platform krijgt een eigen master.

## Extra functies
- **Eigen namen:** de speler kan elke PLC, module en kist hernoemen ("IJzerfabriek", "Tandwielfabriek"). Meldingen gebruiken die naam.
- **Storingslijst:** bijvoorbeeld "Tandwielfabriek vraagt ijzer, maar er is geen aanbod" of "stapel zit vast". Klikken toont de plek en waar de levering vandaan hoort te komen.
- **Prioriteit:** de speler stelt ze zelf in per bestelling of module. Er is geen vaste voorrang (niet iedereen speelt met vijanden).
- **Forceren:** een in- of uitgang handmatig op 0 of 1 zetten, zichtbaar gemarkeerd.
- **Simulatiemodus:** het programma loopt zonder de fabriek te sturen. Je ziet het in het schema gebeuren, met ernaast in tekst wat er gebeurt ("Q0.1 gaat aan: band 'aanvoer' gaat rollen"), zodat je leert hoe een PLC werkt.
- **Module kopiëren:** een werkende module plakken; adressen nummeren vanzelf door.
- **Overschot terugsturen:** een instelling, standaard uit.
- **Trendgrafiek:** verloop van de voorraad of een signaal.
- **Energiestand voor banden:** als optie rolt een band alleen wanneer het nodig is. De band springt aan vlak voor er iets aankomt en valt twee bandstukken achter het laatste item weer uit. Volgen de items kort op elkaar, dan blijft ze draaien. Hangt af van proefvraag 1; rekenkracht op lange banden nog te meten.
- **Stroomverbruik van banden en splitters:** een instelling. Per tegel, alleen als de band rolt; snellere banden zijn zuiniger: geel 1 kW, rood 0,7 kW, blauw 0,5 kW, turbo 0,4 kW. Factorio-banden hebben zelf geen stroomaansluiting, dus de mod moet dit nabootsen. Haalbaarheid nog te testen.
- **Noodstop:** per module of voor de hele fabriek.
- **Onderhoudsstand:** een module uitzetten; haar bestellingen wachten.
- **Statuslamp:** groen, oranje of rood op elke module.
- **Voorraadwaarschuwing:** bijvoorbeeld "ijzer raakt op" voor het aanbod leeg is.
- **Voorbeeldprogramma's** om van te leren.

## Aanvulling uit de hand-off van 29-12
Overgenomen:
- Woordgeheugen (32-bit) staat los van bitgeheugen; een fout in een programma zet de PLC in STOP (gebouwd in de rekenkern).
- **Energieregeling:** overschot of tekort in kW, reserve in accumulatoren, waarschuwing onder een drempel (bijvoorbeeld 30%), lastafschakeling per prioriteit.
- **Stationsregeling:** treinstations aansturen; de treinen zelf en de robots blijven zelfstandig.
- **UPS-monitor** en **JSON-import/export** van programma's en netwerkinstellingen.

Beslist:
1. De PLC stuurt gewone banden aan; banden onder PLC-regie krijgen een zichtbare markering. Geen aparte PLC-banden.
2. De master is verbonden met draad.
3. Eén PLC-blok met vier rollen. Energie komt in versie 6, vloeistoffen en stations in versie 10.

Aandachtspunten:
- Het basisspel heeft geen windmolens; die stap kan alleen met een andere mod.
- Zonnepanelen leveren altijd; stoom gaat in het basisspel vóór de accumulatoren. Een andere volgorde moet de PLC afdwingen met stroomschakelaars.

## Versies
Eerst elke versie speelbaar. Nadruk: banden en sorter, daarna het grote magazijn, daarna energie.

0. **Proef** (zie hieronder).
1. Basis: PLC-blok, aanklikbare I/O, I/O-kaart, eigen namen.
2. Ladder: bits, NO, NC, spoel, set, reset, parallelle takken, TON, RUN/STOP, live oplichten, forceren, simulatiemodus met uitleg, voorbeeldprogramma's.
3. **Sorter:** stapels volgen (banden, ondergronds, splitters, grijparmen), "van A naar B", ring, reject-lijn en reject-kist, energiestand voor banden.
4. Beheersysteem: aanbod- en vraagkisten, wachtrij, automatisch leveren, prioriteit, storingslijst, noodstop, onderhoudsstand, statuslamp, voorraadwaarschuwing.
5. **Mega-magazijn:** sorteren naar magazijnen, gemengde magazijnen, overzicht, overschot terugsturen, trendgrafiek.
6. **Energie:** energierol (overschot/tekort, accu's, lastafschakeling) en stroomverbruik van banden en splitters.
7. Meerdere PLC's met master en masterdraad.
8. Ladder uitgebreid: woorden, tellers, overige timers, flanken, vergelijken, MOVE, rekenen.
9. Code en structuur: FC, FB, datablocks, beperkte SCL (`IF`, `CASE`, `FOR`), kopiëren en blueprints, module kopiëren.
10. Rollen vloeistoffen en stations; JSON-import/export en UPS-monitor.

## Proef
Kleine wegwerpmod die in het spel antwoord geeft op:
1. Kan de mod een aangesloten band, splitter en grijparm lezen en aan- en uitzetten?
2. Houdt een stapel hetzelfde nummer van bandstuk naar bandstuk, door een ondergrondse band en door een splitter?
3. Kan de mod op het juiste moment een splitter laten afslaan voor één stapel?
4. Pakt een grijparm precies de gevolgde stapel op een volle, gemengde band, en niet zijn buur?
5. Wat kost het volgen van veel stapels?

Lukt 2 tot 4 niet, dan komt dit ontwerp terug op tafel voor er verder gebouwd wordt.

### Uitslag (29-12-2026, Factorio 2.1.28, express-banden)
1. Banden schakelen werkt via draad, niet via `disabled_by_script`. Een grijparm uitzetten per script werkt.
2. Ja: banden, hoeken, splitter en ondergrondse band.
3. Ja, met weinig items op de band.
4. **Nee:** twee van de twee keer pakte de arm een andere stapel. Daarom de blokken hierboven.
5. 248 stapels op 36 bandstukken lezen: 0,91 ms (een meting).

Blokken nagetest met twee armen: A bleef alles pakken wat van haar was, B vroeg 10 uit een blok van 20. B kreeg er precies 10 en A nam in 14 metingen niets van B's blok. Niet getest: blokken die elkaar raken, meer dan twee armen, meerdere itemsoorten door elkaar.

## Opbouw
- **Rekenkern:** pure Lua zonder spel-API, met tests buiten Factorio (`mod/rungworks/core/plc.lua`, `tests/plc_test.lua`), de sorterlogica (`core/sorter.lua`, `tests/sorter_test.lua`) en de verdeellogica (`core/verdeling.lua`, `tests/verdeling_test.lua`). Sorter en verdeling zijn nog niet aan elkaar gekoppeld.
- **Spelkoppeling:** blok, I/O-koppeling, toestellen lezen en schakelen.
- **Volgsysteem:** bandennet, bestellingen en stapels volgen.
- **Beheersysteem:** rollen van kisten, wachtrij, routekeuze, sorteren.
- **Portaal:** GUI voor het programma, het beheersysteem en de status.

## Keuzes van Claude (controleer deze)
1. Rode draad voor uitgangen.
2. Toestellen worden rechtstreeks gelezen en geschakeld; de draad is de aansluiting.
3. **Laden zoals bij S7:** wijzigingen werken pas na de knop "Laden".
4. **Woorden zijn 32-bit** (S7: 16-bit), want Factorio-signalen worden vaak groter dan 32767. `MW10` en `M10.0` overlappen niet.
5. Het blok verbruikt stroom; zonder stroom of in STOP staan de uitgangen uit.
6. De energierol komt na het magazijn; vloeistoffen en stations staan als laatste.
7. Het programma gaat verloren als het blok wordt afgebroken, tot versie 9.
8. De volgorde van de versies.
9. Turbo-band 0,4 kW per tegel; splitters tellen als vijf tegels band van dezelfde kleur.

## Overgelaten aan de bouwer
Rastergrootte, uiterlijk, recept, scaninterval, indeling van de Lua-bestanden.
