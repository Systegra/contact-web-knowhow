# Referenční profil půjčovny vysoušecí techniky

## Mapa obrazovek

| Oblast | Zjištění |
|---|---|
| Domů | Poslední zakázky a doklady, upozornění a úkoly. U dokladů jsou samostatné soubory pro nabídku, soupis, zálohu, měřicí list, dodací list a vratku. Ověřit i formát DOC, přípony a názvy polí se liší. |
| Firmy a Osoby | Na zakázce odlišit zákazníka, koncového zákazníka a kontaktní osobu. Doklad má vlastní osobu a kontakt na místě. |
| Diář | Aktivity a úkoly. V desktopu má karta zakázky Události. |
| Nabídky | Samostatný blok. Hlavní karta, galerie, poznámka, dokumenty, doklady zakázky. Nabídka je také typ dokladu uvnitř nájemní zakázky. Převod mezi bloky nebyl spuštěn. |
| Nájemní zakázky | Hlavní karta, galerie, poznámka, dokumenty, doklady zakázky, přístroje a zařízení, aktivity, úkoly, xMěření, Dodání - Vrácení. Na hlavní kartě též umístění a pojišťovna. Plán, skutečné ukončení, konec nájmu a datum vyúčtování mají samostatná pole. |
| Přístroje a zařízení | Karta kusu, galerie, dokumenty, archiv zakázek. Evidenční a výrobní číslo, stav, zákazník, provozovna, příkon, pořizovací cena, nájmy, dny, denní sazba. Vazby na zakázky, příslušenství a předmět nájmu. Jeden typ artiklu může mít více kusů. |
| Sklady | Katalog, pohledy Cenik a Sklady. Desktop nabízí Produkty. Fyzické skladové pohyby nebyly ověřeny. |
| Archivace | V nastavení webu jsou bloky Archiv zakázek a Archiv nabídek. V hlavní navigaci nebyly samostatně zobrazené. Prověřit práva, přesun vazeb a dohledání dokumentů. |

## Tabulky pod zakázkou

Číselné dvojice označují tabulky v referenčním profilu. Před použitím u dalšího zákazníka ověřit jejich konfiguraci.

| Tabulka | Účel |
|---|---|
| 1620/2 Doklady zakázky | Typ, číslo, datum, provozovna, doprava, osoba, součty, daň, spotřeba, měna, kurs, faktura a soubory. Typ dokladu má v desktopu datový typ Barva. |
| 6060/2 Předmět nájmu | TABSET uvádí rodiče 1620/2. Stav, artikl, kus, dny, množství, ceny, období, odečty, příkon, číslo DL, vlastník. |
| 25000/1 Služby | Práce a doprava, počet a jednotka, cena, daň, datum dodání, stav a číslo DL. |
| 25/1 xMěření | Datum, místo, kontakt, ukončení, vlhkost konstrukce podlahy, mazaniny a zdiva, výsledky. |
| 16990/1 Dodání - Vrácení | Stav, QR, přístroj, datum, MTH, poznámka, ID. Zobrazený přehled byl prázdný. Používání QR v provozu není potvrzené. |

## Původní vzorce CONTACT 6.5

**Pozor na dny.** Původní vzorec níže zachycuje konfiguraci CP6. Pro výpočet v novém řešení platí [započtení obou krajních dnů](doklady.md).

| Pole | Výraz |
|---|---|
| Dny | `[Datum do]-[Datum od]` |
| Sleva | `[Sleva %]*[Ceníková cena]/100` |
| Jednotková cena | `[Ceníková cena]-[Sleva]` |
| Cena bez DPH | `[Dny]*[Množství]*[Jednotková cena]` |
| DPH | `[Cena bez DPH]*[Sazba DPH %]/100` |
| MTH | `[Koncové]-[Počáteční]*[Příkon]` |
| Celkem nájem na dokladu | `[T_6060_2.Cena bez DPH]` |

## Co otestovat při přenosu

- U individuální sazby ověřit, že přepočet nepřepíše historickou jednotkovou cenu novým ceníkem. Zahrnout samostatné kusy i množstevní řádek.
- Při prázdném koncovém odečtu ověřit zápornou spotřebu. Porovnat výraz MTH při příkonu odlišném od jedné s výsledkem v CP6.
- U sazby DPH zkontrolovat uloženou hodnotu, formát procent a výpočet daně na smíšeném dokladu. U kurzu odlišného od jedné prověřit pořadí operací.
- Při ukončení nájmu zachovat dříve vyúčtované úseky a zkontrolovat dostupnost konkrétního stroje.
