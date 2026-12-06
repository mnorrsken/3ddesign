# Adapter kran M22x1 till Gardena-hane

Adapter från vattenkranens utvändiga M22x1-gänga (strålsamlargängan) till en Gardena snabbkoppling, hane. Modell: `tap_gardena_adapter.scad` (OpenSCAD + BOSL2).

- `stl/tap_gardena_adapter.stl`: hela adaptern, 30,5 mm hög.
- `stl/tap_gardena_adapter_fit_test.stl`: bara den gängade toppen (ca 7 mm). Skriv ut den först och provskruva den på kranen.

## Utformning

- **Utskrift:** PETG, stående på Gardena-spetsen med gänghålet uppåt. Alla överhäng är 45°, så det behövs inget stödmaterial. Spetsen har en liten yta mot bädden, så använd brim.
- **Kransidan:** invändig M22x1-gänga, 4,5 mm djup, med fas vid öppningen. Hålet är medvetet grundare än kranens 5 mm gänga, så att pipens ände når O-ringen innan adaptern tar stopp mot en eventuell kant på kranen.
- **O-ring:** ett spår i botten av gänghålet där pipens ände trycker mot ringen, som brickan i en strålsamlare. Spåret är gjort för en **O-ring 17x2 mm** som trycks ihop 25 %.
- **Gardena-sidan:** ingen O-ring. Gardena-kopplingen (honan) har en egen O-ring som tätar mot hanen.
- **Utsida:** sexkant 28 mm, så att den kan dras åt med en nyckel.
- **Vattenhål:** 8 mm i stället för Gardenas vanliga 9 mm. Annars blir väggen under låsspåret bara 1,3 mm tunn i PETG.

## Att kontrollera

1. **Gängan:** kranen mäter 21,5 mm över topparna, så gängorna griper inte så djupt. Om testbiten sitter glappt, sänk `slop` från 0,05 till 0. Om den kärvar, höj den.
2. **O-ringen:** pipens ände måste täcka området 17–21 mm i diameter. Om pipen är tunnväggig med stort hål (över ca 17,5 mm), ändra `oring_id` och `oring_cs`. Spåret räknas om automatiskt.
3. **Gardena-måtten:** det finns ingen officiell ritning. Måtten kommer från tre öppna modeller som stämmer överens inom ca 0,4 mm. Gardena-profilen finns bara i den stora utskriften, så den syns först när en riktig Gardena-koppling kopplas på. Låsspårets sida mot kroppen är 45° i stället för rak för att kunna skrivas ut. Det påverkar inte greppet, eftersom kopplingen håller mot nosens raka baksida.

## Källor för Gardena-profilen

- [ctrmint/3D-Printing-SCAD (2inchbarb-to-Gardena.scad)](https://github.com/ctrmint/3D-Printing-SCAD/blob/main/hose-to-gardena/2inchbarb-to-Gardena.scad)
- [eldoberino/openscad-projects (GardenaSplitter.scad)](https://github.com/eldoberino/openscad-projects/blob/master/GardenaSplitter/GardenaSplitter.scad)
- [UBaer21/UB.scad (modulen Gardena)](https://github.com/UBaer21/UB.scad)
