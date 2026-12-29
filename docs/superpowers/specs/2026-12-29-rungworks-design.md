# RungWorks: ontwerp (29-12-2026)

Status: ter goedkeuring. *RungWorks* is een werknaam.

## Bedoeling
Een Factorio-mod met een centrale virtuele PLC, zodat je logica in een ladderdiagram schrijft in plaats van met veel combinatoren en draden. De opzet en het gedrag zijn geïnspireerd op de Siemens S7.

Geslaagd als: PLC plaatsen, rood en groen aansluiten, signalen aan adressen koppelen, ladder tekenen, de fabriek reageert en contacten lichten live op.

## Niet
Safety, Profinet, HMI, GRAPH, Siemens-logo, een merknaam als productnaam, een kopie van hun grafisch ontwerp. In de mod staat: "geïnspireerd op Siemens S7, niet verbonden met Siemens".

## Randvoorwaarden
- Factorio 2.1 (stabiel: 2.1.28). Werkt met en zonder Space Age; getest met Space Age.
- Alles deterministisch en opgeslagen in `storage`, zodat multiplayer niet uit de pas loopt. Multiplayer wordt nog niet getest.
- Nederlands en Engels.
- Factorio draait niet in de ontwikkelomgeving: testen in het spel gebeurt door de opdrachtgever, met per versie een testlijst.
- De repository is openbaar. Code uit andere mods alleen na controle van de licentie.

## Aanpakken
| Aanpak | Voordeel | Nadeel |
|---|---|---|
| Editor in het spel (raster) | Alles op één plek, live | Meeste werk, geen vrij tekenen |
| Browser-editor + importcode | Mooier tekenen | Steeds wisselen, niet live |
| Alleen SCL-tekst | Snel | Geen ladder |

Gekozen: **editor in het spel**, omdat live meekijken het hart van het idee is. SCL komt later als extra.

## Werking

### Blok
- Een eigen blok met een ingangskant en een uitgangskant, elk rood en groen. Elk blok heeft zijn eigen programma.
- Een ingangssignaal is de som van rood en groen. Een signaal dat ontbreekt, telt als 0.
- Een nieuw blok staat in STOP.
- Uitgangen gaan op beide uitgangsdraden.

### Portaal
Openen door op het blok te klikken: projectboom (OB1, later FC/FB/DB), tag-tabel, ladder-editor, watch-tabel, RUN/STOP.

### Adressen en tags
| Tag | Betekenis |
|---|---|
| Ingangsbit `I0.0` | vergelijking van een signaal met een vast getal (=, ≠, <, >, ≤, ≥), bijvoorbeeld water < 500 |
| Ingangswoord `IW2` | de waarde van een signaal |
| Uitgangsbit `Q0.0` | stuurt een signaal met waarde 1 |
| Uitgangswoord `QW4` | stuurt een signaal met de waarde van het woord |
| Geheugen `M0.0`, `MW10` | intern, begint op nul |

De tag-tabel waarschuwt als twee tags hetzelfde uitgangssignaal gebruiken, want die waarden worden opgeteld.

### Ladder
- Een programma is een lijst netwerken. Een netwerk is een raster: kies een vakje, kies een element.
- Parallelle takken maak je met verticale verbindingen. Spoelen staan rechts.

### Scan
Ingangen lezen, netwerken van boven naar onder uitvoeren, uitgangen schrijven. Timers en tellers werken als in S7 (IN, PT, Q, ET en CU, R, PV, CV). Tijd telt in speltijd: 60 ticks per seconde.

## Versies
1. Blok, tags voor bits, NO, NC, spoel, set, reset, parallelle takken, TON, RUN/STOP, live oplichten.
2. Woorden, TOF, TP, CTU, CTD, flanken, vergelijken, MOVE, rekenen.
3. FC, FB, datablocks, kopiëren en blueprints.
4. Beperkte SCL (`IF`, `CASE`, `FOR`).

## Opbouw
- **Rekenkern:** pure Lua zonder spel-API, met tests buiten Factorio. Krijgt programma, ingangsbeeld en tijd; geeft uitgangsbeeld en de status per element.
- **Spelkoppeling:** blok plaatsen en weghalen, signalen lezen met `LuaEntity.get_signals`, schrijven via een verborgen constant combinator (`sections`, `set_slot`).
- **Portaal:** GUI die alleen het programma bewerkt en de status toont.

Nog niet bewezen: de draadaansluitingen van een eigen blok en het schrijven via de verborgen combinator in 2.1. Daarom eerst een proef: blok plaatsen, één signaal lezen en schrijven.

## Keuzes van Claude (controleer deze)
1. **Laden zoals bij S7.** Wijzigingen werken pas na de knop "Laden", zodat een half getekend netwerk de fabriek niet aanstuurt.
2. **Woorden zijn 32-bit.** In S7 is een woord 16-bit (tot 32767), maar Factorio-signalen worden vaak groter. Gevolg: `MW10` en `M10.0` zijn losse waarden en overlappen niet.
3. **Stroom.** Het blok verbruikt stroom. Zonder stroom of in STOP staan alle uitgangen uit en beginnen timers opnieuw.
4. **Scan.** Elke tick, per blok instelbaar op trager voor de prestaties.
5. **Vrijspelen** samen met het circuitnetwerk.
6. **Kwaliteit.** Een tag kiest een signaal inclusief kwaliteit; standaard normaal.
7. **Programma kwijt bij weghalen.** In versie 1 en 2 verdwijnt het programma als het blok wordt afgebroken of vernield. Bewaren komt met kopiëren en blueprints in versie 3.

## Overgelaten aan de bouwer
Afmetingen van het raster, uiterlijk en iconen, recept, indeling van de Lua-bestanden.
