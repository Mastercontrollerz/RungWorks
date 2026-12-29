# RungWorks proef: installeren en testen

Wegwerpmod. Ze test of het ontwerp kan; het is nog geen PLC. Ze is niet in Factorio zelf getest: meld elke fout.

## Installeren
1. Sluit Factorio.
2. Druk op Windows+R, typ `%APPDATA%\Factorio\mods` en druk op Enter.
3. Zet `rungworks-proef_0.0.1.zip` in die map. Niet uitpakken.
4. Start Factorio (2.1) en kijk onder **Mods** of "RungWorks proef" aan staat.

Start een **nieuw testspel** (niet je eigen fabriek). Typ in de chat `/editor` om gratis te kunnen bouwen; herhaal het commando eventueel ter bevestiging. Staat de tijd in de editor stil, zet hem dan aan.

## Toetsen
Zet de muis op een toestel en druk op de toets. Je kunt ze wijzigen bij Instellingen > Besturing.

| Toets | Doet |
|---|---|
| Ctrl+Shift+I | toestel bekijken (draad, stapels, hand) |
| Ctrl+Shift+U | aan/uit via script |
| Ctrl+Shift+D | aan/uit via de draad |
| Ctrl+Shift+V | de stapel op dit bandstuk volgen |
| Ctrl+Shift+S | splitter: gevolgde stapel naar links, nog eens: rechts, nog eens: vrij |
| Ctrl+Shift+G | grijparm: alleen de gevolgde stapel pakken, nog eens: vrij |
| Ctrl+Shift+M | rekenkracht meten (banden binnen 100 tegels) |
| Ctrl+Shift+X | alles stoppen |

## Testen
Gebruik voor volgen eerst een trage gele band. Na elke test: Ctrl+Shift+X.

1. **Aan en uit.** Sluit een band, een splitter en een grijparm aan met een rode of groene draad (bijvoorbeeld naar een elektriciteitspaal). Doe op elk I, dan U (kijk, en nog eens U), dan D (kijk, en nog eens D). Stopt en start het echt?
2. **Nummer houden.** Leg een paar losse platen op een lange band met een bocht, een ondergrondse band en een splitter. Muis op het bandstuk met een plaat, V. Volgt de groene cirkel dezelfde plaat tot het einde? Let op "NUMMER VERANDERD" en "KWIJT".
3. **Splitter.** Muis op de splitter, S. Daarna op de band ervoor V. Gaat de gevolgde plaat naar de gevraagde kant en de rest naar de andere? Probeer links en rechts.
4. **Grijparm, los.** Grijparm van band A naar band B. Muis op de arm, G, dan V op een plaat op band A. Pakt hij die plaat? Herkent de mod haar weer op band B?
5. **Grijparm, vol en gemengd.** Zelfde opstelling met een volle band met ijzer en koper door elkaar. Pakt hij de juiste, of meldt de mod "een ANDERE stapel"?
6. **Rekenkracht.** Sta bij een grote lap volle banden (liefst enkele honderden stukken) en druk M.

## Terugsturen
Stuur dit bestand in de chat: `%APPDATA%\Factorio\script-output\rungworks-proef.txt`. Schrijf erbij wat je in het spel zag, zeker als dat iets anders was dan de melding.

## Verwijderen
Haal de zip uit de map `mods`.
