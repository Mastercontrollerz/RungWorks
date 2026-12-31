# RungWorks
Factorio plc 

## RungWorks SortLine
Ringsorter met vraag en aanbod over banden (`mod/rungworks-sortline`), werkt zonder de PLC-mod. Testen: `TESTEN-sortline.md`.

Bekende grenzen van 0.1.0: een ring; geen stroomverbruik of eco-modus; een invoerlijn via zijinvoer vult maar een strook;
rekentijd ongeveer 2 ms per tick bij een volle ring van 490 stapels (gemeten op de headless server).

Interface `rungworks-sortline` (versie 1): `meld_aanbod(kist, arm)`, `bestel(kist, item, aantal, kwaliteit)`, `status()`,
`get_events()` met de gebeurtenissen `rungworks-sortline-aankomst` en `rungworks-sortline-storing`.

Zonder reject-kist wordt er niets op de ring gezet. Een volle reject- of ontvangstkist laat stapels rondrijden.

## RungWorks Depot
Centraal magazijn met 24 ingebouwde bandaansluitingen per lange zijde (`mod/rungworks-depot`), werkt met of zonder SortLine. Testen: `TESTEN-depot.md`.

Interface `rungworks-depot` (versie 1): `magazijnen()`, `stel_poort(entity, zijde, nr, modus, item, kwaliteit)`,
`grens(entity, item, min, max, kwaliteit)`, `bestel(entity, item, aantal, banden, kwaliteit)`, `status(entity)`,
`get_events()` met de gebeurtenis `rungworks-depot-tekort`.

## RungWorks Logistics (0.1)

Een scherm voor het hele netwerk (Ctrl+Shift+L) en automatisch bijvullen van magazijnen via SortLine. Zie `TESTEN-alles.md`.
