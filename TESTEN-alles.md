# De grote test (alle drie de mods samen)

Zet de drie zips uit `uit/` in `%APPDATA%\Factorio\mods` en verwijder oudere RungWorks-zips.
Begin een nieuwe wereld. Met `/editor` kun je alles gratis plaatsen en heb je een oneindige stroombron.

Volg eerst `TESTEN-sortline.md` (ring bouwen) en `TESTEN-depot.md` (magazijn). Daarna:

## Instellingen onthouden
1. Stel op een magazijn een paar aansluitingen en een minimum/maximum in.
2. Maak een blauwdruk van het magazijn en zet ze ernaast: dezelfde instellingen.
3. Shift+rechtsklik op het eerste, shift+linksklik op een ander magazijn: instellingen overgenomen.

## Stroom
4. SortLine-menu, tab Instellingen: zet "Stroom nodig" aan. De sorter stopt met opzetten en meldt een storing.
5. Plaats een aandrijfkast bij een paal: de sorter werkt weer.
6. Kijk in het stroomscherm: zonder bestellingen daalt het verbruik van de kast naar een tiende.

## Logistiek (Ctrl+Shift+L)
7. Koppel het magazijn als ontvangstkist aan een uitgang van de ring en zet hout in een aanleverkist.
8. Geef in het magazijn voor hout minimum 50, maximum 100. Binnen tien seconden verschijnt de bestelling.
9. Zet "Automatisch bestellen" uit en controleer dat er niets meer besteld wordt.

## Keuzes die ik zelf maakte: klopt dit voor jou?
- Stroom staat standaard uit. 5 kW per tegel ring, ecostand een tiende.
- De banden blijven zonder stroom draaien (het spel kan gewone banden niet uitzetten); alleen de inducties stoppen.
- Logistiek bestelt tot het maximum, en alleen voor magazijnen die als ontvangstkist aan de ring hangen.
- Een blauwdruk draaien draait het magazijn niet mee; gebruik daarvoor de staande versie.
