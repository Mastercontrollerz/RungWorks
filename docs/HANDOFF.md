# RungWorks PLC: handoff (29-12-2026)

Lees dit eerst. De opdrachtgever spreekt Nederlands. *RungWorks* is een werknaam.

## Opdracht in de woorden van de opdrachtgever (samengevat)
- Een Factorio-mod met een echte PLC in plaats van de grote combinatorblokken en lijnen trekken.
- Centraal: lijnen met rode en groene draad naar één "computer", inputs en outputs over die lijn.
- Ladderdiagram met adressering `I0.0`, `Q0.0`, `M0`, en ook "gewoon programmeren".
- Een portaal zoals bij Siemens; safety hoeft niet.
- Gedrag liefst zoals een S7.
- Eigen naam en uiterlijk, geen Siemens-logo of merknamen, maar wel laten blijken dat het op de S7 gebaseerd is.

## Status
- Nog geen code.
- Ontwerp voorgesteld; nog niet uitdrukkelijk goedgekeurd.

## Open vragen
1. Akkoord met het ontwerp hieronder?
2. Factorio 2.0 of 2.1? (voorstel: 2.0, nog niet bevestigd)
3. Met of zonder Space Age? Multiplayer nodig?
4. Naam van de repository (`gebruikersnaam/repo`).

## Ontwerp

### Doel
Geslaagd als: PLC plaatsen, rood en groen aansluiten, signalen aan adressen koppelen, ladder tekenen, de fabriek reageert en contacten lichten live op.

Niet: safety, Profinet, HMI, GRAPH, Siemens-logo, merknaam als productnaam, kopie van hun grafisch ontwerp. Vermelden: "geïnspireerd op Siemens S7, niet verbonden met Siemens".

### Aanpak
| Aanpak | Voordeel | Nadeel | Keuze |
|---|---|---|---|
| Editor in het spel (raster) | Alles op één plek, live | Meeste werk, geen vrij tekenen | Voorgesteld |
| Browser-editor + importcode | Mooier tekenen | Steeds wisselen, niet live | Nee |
| Alleen SCL-tekst | Snel | Geen ladder | Later als extra |

### Onderdelen
- **Blok:** ingangs- en uitgangskant, elk rood en groen.
- **Portaal:** projectboom (OB1, later FC/FB/DB), tag-tabel, ladder-editor, watch-tabel, RUN/STOP.
- **Adressen:** `I`, `Q`, `M` als bit (`I0.0`) en woord (`IW2`, `QW4`, `MW10`).
- **Tags:** ingangsbit = voorwaarde op een signaal (water < 500); ingangswoord = signaalwaarde; uitgangsbit stuurt signaal = 1; uitgangswoord stuurt de waarde.
- **Scan:** inputs lezen, netwerken van boven naar onder, outputs schrijven.
- **Gedrag:** timers (IN, PT, Q, ET) en tellers (CU, R, PV, CV) zoals S7; speltijd in ticks (60 per seconde). `M` start op nul. STOP zet alle uitgangen uit.
- **Taal:** Nederlands en Engels.

### Versies
1. Blok, tags, NO, NC, spoel, set, reset, parallelle takken, TON, RUN/STOP, live oplichten.
2. TOF, TP, CTU, CTD, flanken, vergelijken, MOVE, rekenen.
3. FC, FB, datablocks, kopiëren en blueprints.
4. Beperkte SCL (`IF`, `CASE`, `FOR`).

## Technische aanwijzingen (nog te verifiëren in de actuele API-docs)
- Runtime-staat in `storage`; alles deterministisch (multiplayer).
- Lezen via `LuaEntity.get_signals` op de ingangsconnectors.
- Schrijven via een verborgen constant combinator op de uitgangskant.
- Editor als raster van sprite-buttons; vrij lijnen tekenen is in de GUI niet praktisch.
- Netwerk bij opslaan omzetten naar een compacte vorm; scaninterval instelbaar voor UPS.
- Rekenkern als pure Lua-module, los van het spel te testen.
- Claude kan Factorio niet draaien: de opdrachtgever test in het spel, per versie een testlijst meeleveren.
- Signalen met dezelfde naam op één draad worden opgeteld: waarschuwen in de tag-tabel.

API-docs: https://lua-api.factorio.com/latest/

## Bestaande mods (ter referentie, geen ladder gevonden)
- https://mods.factorio.com/mod/Moon_Logic_2 (Lua, 2.0)
- https://mods.factorio.com/mod/Pythonator (Python-subset, vroeg stadium)
- https://mods.factorio.com/mod/m-microcontroller (assembly)
- https://mods.factorio.com/mod/SignalController (PLC-achtig, alleen 1.1)

Licenties nakijken voor er code wordt overgenomen.

## Eerste stappen in het project
1. Open vragen beantwoorden en ontwerp laten goedkeuren.
2. Repository koppelen, deze handoff als `docs/HANDOFF.md` bewaren.
3. Bouwplan voor versie 1 maken.
4. Eerst een proef: blok plaatsen, één signaal lezen en schrijven. Opdrachtgever test.
5. Daarna rekenkern met tests, dan de editor.
