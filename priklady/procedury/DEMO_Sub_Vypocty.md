# DEMO – výpočty na řádku Subdodávek

Při změně počtu, jednotkové ceny nebo sazby přepočítá CONTACT Web částky na formuláři. Po uložení řádku [WEB_AfterPost přenese součet do Rozpočtu zakázky](Fce_DEMO_SubdodavkyDPH.md). Do rozpočtu vstupuje už vypočtená cena s DPH.

[Definice tří funkcí](DEMO_Sub_Vypocty.sql) · [Kontrolní dotazy bez zápisu](DEMO_Sub_Vypocty_test.sql)

## Vstupy v profilu DEMO

Tabulka Subdodávky má v `TABSET` klíče `ID=4, CPCT=26001, CT=4`. Při přenosu do jiného profilu ověřte v `TABDEF` jeho vlastní klíče a mapování.

| Pole | CPCM / CM | Parametr funkce | Význam |
|---|---|---|---|
| Počet | 26001 / 8 | `NUMBER2 double precision` | Množství |
| Cena CZK | 26001 / 9 | `NUMBER1 double precision` | Cena za jednotku bez DPH |
| DPH% | 6060 / 39 | `TABDATA_6060_39 int` | Sazba v celých procentech, např. 21 |

## Výstupy a nastavení TABDEF.BASE_SET

| Pole | CPCM / CM | Name v sekci STORED_FUNCTION | Výpočet |
|---|---|---|---|
| Celkem bez DPH | 6060 / 145 | `DEMO_Sub_Zaklad` | Počet × Cena CZK, zaokrouhleno na haléře |
| DPH | 6060 / 40 | `DEMO_Sub_Dan` | Zaokrouhlený základ × sazba / 100, zaokrouhleno na haléře |
| Celkem s DPH | 6060 / 41 | `DEMO_Sub_Celkem` | Zaokrouhlený základ + zaokrouhlená daň |

Každé pole má vlastní konfiguraci. Do stávajících sekcí doplňte nebo upravte pouze příslušné klíče. Ukázka platí pro pole DPH. Pro další dvě pole změňte `Name` podle tabulky.

```ini
[BASE]
PocetDes=2

[EXTENDED]
AutoCalc=0

[STORED_FUNCTION]
Name=DEMO_Sub_Dan
```

V DEMO jsme odstranili původní výrazy `[Cena CZK]*[DPH%]/100` a `[Cena CZK]+[DPH]`, které vynechávaly počet. Na poli DPH jsme změnili `PocetDes=0` na `2`. Při původním nastavení se částka 12,59 Kč zobrazovala jako 13 Kč. Ostatní nastavení polí i obsluhu `WEB_AfterPost` v `TABSET` jsme zachovali.

## Jak funguje výpočet

Funkce používají jen vstupy řádku, takže výsledek nezávisí na pořadí vyhodnocení polí. Vracejí jeden sloupec `result` přes `SELECT TOP 1 ... FROM profilset`. Hodnoty NULL nahrazují nulou. Výchozí sazba na novém formuláři DEMO byla 21 %. Nulová sazba vrací cenu bez daně.

Proměnná `z` drží základ v haléřích, `d` daň v haléřích. SQL zaokrouhluje každou část zvlášť pomocí `FLOOR` s korekcí pro výpočty v plovoucí řádové čárce. Při polovině haléře zaokrouhluje směrem od nuly. Výsledek převádí na Kč dělením 100. V ověřené verzi NexusDB samotný převod na `numeric(18,2)` ořízl 3,456 na 3,45 a dvouparametrový `ROUND` nebyl dostupný.

## Kontrolní příklady z 14. 12. 2026

Částky jsou v Kč. Čísla odpovídají sloupci `test_id` v kontrolním dotazu.

| Test | Cena CZK | Počet | DPH % | Bez DPH | DPH | S DPH |
|---:|---:|---:|---:|---:|---:|---:|
| 1 | 100,00 | 3 | 21 | 300,00 | 63,00 | 363,00 |
| 2 | 19,99 | 3 | 12 | 59,97 | 7,20 | 67,17 |
| 3 | 12,50 | 1 | 21 | 12,50 | 2,63 | 15,13 |
| 4 | 110,00 | 2 | 0 | 220,00 | 0,00 | 220,00 |
| 5 | 0,00 | 2 | 21 | 0,00 | 0,00 | 0,00 |
| 6 | 19,99 | 3 | 21 | 59,97 | 12,59 | 72,56 |

Případy 1–5 jsme ověřili v NexusDB. Případ 6 jsme ověřili po opravě přesnosti přímo ve webu. Při testu ve formuláři změňte vstup, opusťte pole a počkejte na odpověď serveru. Zkušební řádky lze zrušit bez uložení.

Na existujícím řádku jsme ověřili změnu počtu z 1 na 2 a zpět. Při ceně 100 Kč a sazbě 21 % se konečná částka změnila na 242 Kč a zpět na 121 Kč. Po uložení původního množství jsme v `TABDATA` ověřili základ 100 Kč, daň 21 Kč a celek 121 Kč. Rozpočet zakázky s jediným řádkem ukázal 121 Kč. Starší řádky se hromadně nepřepočítaly.
