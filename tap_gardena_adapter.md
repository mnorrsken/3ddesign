# Adapter kran M22x1 till Gardena-hane

Adapter från vattenkranens utvändiga M22x1-gänga (strålsamlargängan) till en Gardena snabbkoppling, hane. Modell: `tap_gardena_adapter.scad` (OpenSCAD + BOSL2).

- `stl/tap_gardena_adapter.stl`: hela adaptern, 35,5 mm hög.
- `stl/tap_gardena_adapter_fit_test.stl`: bara den gängade toppen (ca 7 mm). Skriv ut den först och provskruva den på kranen.

## Utformning

- **Utskrift:** PETG, stående på Gardena-spetsen med gänghålet uppåt. Alla överhäng är 45°, utom ett litet steg på 0,8 mm i O-ringsspåret på Gardena-sidan, så det behövs inget stödmaterial. Spetsen har en liten yta mot bädden, så använd brim.
- **Kransidan:** invändig M22x1-gänga, 4,5 mm djup, med fas vid öppningen. Hålet är medvetet grundare än kranens 5 mm gänga, så att pipens ände når O-ringen innan adaptern tar stopp mot en eventuell kant på kranen.
- **O-ring:** ett spår i botten av gänghålet där pipens ände trycker mot ringen, som brickan i en strålsamlare. Spåret är gjort för en **O-ring 17x2 mm** som trycks ihop 25 %.
- **Gardena-sidan:** O-ring i spåret bakom nosen, som på originalet (Gardena 5303, 9 mm). Spåret är 3,2 mm brett i botten och 11,6 mm i diameter. Kopplingens spärrar griper bakom kragen (17 mm) och vilar på halsen (14 mm), som är fri 8,65 mm bakom kragen. Sedan kommer en rund bas (20 mm) innan sexkanten.
- **Utsida:** sexkant 28 mm, så att den kan dras åt med en nyckel.
- **Vattenhål:** 8 mm i stället för Gardenas vanliga 9 mm. Annars blir väggen under O-ringsspåret bara 1,3 mm tunn i PETG.

## Att kontrollera

1. **Gängan:** kranen mäter 21,5 mm över topparna, så gängorna griper inte så djupt. `slop` 0,05 och 0,075 var för trånga, nu är den 0,11 (gängan är 0,44 mm större i diameter än M22). I modellen är gängans innerdiameter nu 21,37 mm, nästan samma som kranens 21,5 mm över topparna, så det går inte att öka mycket mer utan att gängan tappar greppet.
2. **O-ringen:** pipens ände måste täcka området 17–21 mm i diameter. Om pipen är tunnväggig med stort hål (över ca 17,5 mm), ändra `oring_id` och `oring_cs`. Spåret räknas om automatiskt.
3. **Gardena-måtten:** det finns ingen officiell ritning. Måtten kommer från tre öppna modeller som stämmer överens inom ca 0,4 mm. Gardena-profilen finns bara i den stora utskriften, så den syns först när en riktig Gardena-koppling kopplas på. O-ringsspåret har en rak sida mot nosen. Sidan mot kroppen börjar med ett plant steg på 0,8 mm (`ring_step`), så att O-ringen inte glider upp, och fortsätter sedan i 45° för att kunna skrivas ut. Om O-ringen fortfarande glider upp, öka `ring_step` (max 2).

## Källor för Gardena-profilen

- [ctrmint/3D-Printing-SCAD (2inchbarb-to-Gardena.scad)](https://github.com/ctrmint/3D-Printing-SCAD/blob/main/hose-to-gardena/2inchbarb-to-Gardena.scad)
- [eldoberino/openscad-projects (GardenaSplitter.scad)](https://github.com/eldoberino/openscad-projects/blob/master/GardenaSplitter/GardenaSplitter.scad)
- [UBaer21/UB.scad (modulen Gardena)](https://github.com/UBaer21/UB.scad)
