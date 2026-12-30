# SortLine testen in het spel

De logica is automatisch getest op de headless server. Het uiterlijk, de menu's en het aanklikken nog niet.

Installeren: kopieer de map `mod/rungworks-sortline` naar je Factorio-map `mods`.
Zet `mod/rungworks-proef` uit als die nog aanstaat.

1. Bouw een gesloten ring van banden met twee splitters erin.
2. Achter de vrije kant van elke splitter: band, grijparm, kist.
3. Onder de ring: voorraadkist met ijzeren platen en een grijparm die op de ring zet. Geef de grijparmen stroom.
4. Open het menu (knop in de balk of Ctrl+Shift+S). Zie je zes tabbladen met Nederlandse teksten?
5. Aanduiden > Ring: sleep over een stuk ring. Krijg je "Aangeduid: Ring"?
6. Aanduiden > Ontvangstkist (splitter + kist), Reject-kist (andere splitter + kist), Aanleverkist (kist + grijparm).
7. Uitgangen: kies ijzeren plaat, minimum 50, maximum 100, Bewaren.
8. Volgt de kist tot ongeveer 100? Klopt Bestellingen, en licht Toon de weg op?
9. Haal platen uit de kist tot onder 50. Wordt er aangevuld?
10. Breek een stuk ring af. Staat er een storing, en stopt de inductie?

11. Zet de reject-kist vol. Blijft de ring rijden en staat er "De reject-kist is vol"?

Noteer bij elke stap wat je ziet, liefst met een schermafbeelding.

## Automatische proeven
`python3 tests/sortline/draai.py` en `FACTORIO=<map> tests/spel/draai.sh <proef> 12100`
(proeven staan in `tests/spel/rws-test/proeven/`), plus `tests/spel/draai-laden.sh` en `tests/spel/draai-weg.sh` (product uit een verwijderde mod).
