# Elementvred för ventil med M30x1,5

Manuellt vred för en elementventil med M30x1,5-gänga (vanlig gänga för termostathuvuden: Heimeier, MMA, Oventrop m.fl.). Gängan mäter 29,7 mm över topparna och är 6 mm lång, alltså 4 varv. Modell: `radiator_knob.scad` (OpenSCAD + BOSL2).

- `stl/radiator_knob_base.stl`: basen, skruvas på ventilen. 46 mm i diameter, 23,5 mm hög.
- `stl/radiator_knob_knob.stl`: vredet, skruvas på basen. 52 mm i diameter, 18 mm högt.
- `stl/radiator_knob_fit_test.stl`: bara basens nedre 7,5 mm med ventilgängan. Skriv ut den först och provskruva den på ventilen.

## Utformning

- **Basen** har invändig M30x1,5 mot ventilen och utvändig M40x2 mot vredet. Den nedre kragen har grepp så att basen kan dras åt för hand mot ventilens ansats.
- **Vredet** har en tapp i mitten som trycker på ventilpiggen. Medurs stänger. Samma vridning drar också åt basen på ventilen, så basen lossnar inte när man stänger.
- **Slaglängd:** 6 mm (3 varv). Tappen står 1,5 mm utanför piggen (20 mm från ansatsen) när vredet är helt öppet, och kan trycka 3 + 1,5 mm, ner till 15,5 mm. Gängan griper minst 4 varv även helt öppet. Skruvar man längre ut lossnar vredet helt.
- **Utskrift:** basen med kragen nedåt, vredet med toppen nedåt. Inga stöd behövs.

## Att kontrollera

1. **Ventilgängan:** `valve_slop` 0,11 är samma som passade för kranadaptern (M22x1). Är den för trång eller lös, ändra den och skriv ut fit_test igen.
2. **Piggens läge:** `pin_z` (20 mm) och `pin_stroke` (3 mm). Hela vredet räknas om från dem.
3. **Insatsen i ventilen:** basen är öppen 28 mm i diameter ovanför gängan, för mässingssexkanten och den bruna konan. Tappen är 10 mm i diameter och går som längst in till 15,5 mm från ansatsen. Om konan runt piggen sticker ut längre än ca 14 mm, minska `over_close` eller `post_d`.
4. **Vredet på basen:** `knob_slop` 0,15 (utskrift mot utskrift). Om vredet går trögt, öka den.
5. **Om basen ändå lossnar** när man öppnar: dra åt den hårdare, eller lägg en gummipackning mellan basen och ventilens ansats.
