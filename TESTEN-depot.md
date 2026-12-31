# Depot testen in het spel

De werking is automatisch getest op de headless server. Het uiterlijk, het venster en het aanklikken nog niet.

Installeren: zet `rungworks-depot_0.1.0.zip` (en voor de koppeling `rungworks-sortline_0.1.0.zip`) in `%APPDATA%\Factorio\mods`.

1. Maak een Centraal magazijn (50 ijzeren platen, 10 elektronische schakelingen) en zet het neer.
2. Klik erop. Zie je vier tabbladen met Nederlandse teksten, en twee rijen van 24 knoppen?
3. Kies boven aansluiting 1 tot 3, klik "Alles in", leg banden met platen tegen het gebouw. Verdwijnen ze erin?
4. Kies onder aansluiting 1 en 2, kies een product, klik "Vast product uit". Komt het eruit?
5. Voorraad: minimum 100, maximum 400. Klopt de status?
6. Bestellingen: zet 6 onderste aansluitingen op "Bestellingen uit" en bestel 200. Komen er precies 200?
7. "Kist openen": zie je de inhoud, en toont de volgende klik weer het venster?
8. Breek het magazijn af. Krijg je de inhoud terug?

Met SortLine: een grijparm van het magazijn naar de ring (Aanleverkist), of splitter op de ring, band, aansluiting "Alles in" (Ontvangstkist).

## Automatische proeven
`python3 tests/depot/draai.py`, `tests/spel/draai.sh depot_<naam> 9100`, `tests/spel/draai-weg.sh depot_weg_mod`.

## Bekende grenzen van 0.1.0
- Tekening is voorlopig (stalen kisten naast elkaar); recept niet in balans.
- Een blauwdruk onthoudt de instellingen van de aansluitingen niet.
- Depot bestelt zelf niets bij; het meldt tekorten. Bijvullen kan met een SortLine-regel op het magazijn.
- "Alles in" neemt ook aan wat boven het maximum komt.
