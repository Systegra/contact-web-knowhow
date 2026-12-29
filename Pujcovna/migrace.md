# Přenos akcí z CP6 do CONTACT Web

## Co je potřeba ověřit na webu

V detailu nabídky i zakázky se zobrazilo všech osm názvů akcí příslušného bloku. U stroje byla Kopie. Na seznamu zakázek má menu Akce jiný obsah než v detailu. U dokladu web zobrazil i systémové akce. Před nasazením ověřit skrytí SYS a oddělení INSPECTOR a VIEW.

V NexusDB byly viditelné pomocné funkce MergeCPCX_CX a StringReplace. Názvy tlačítek samy nepotvrzují, že ServerIS provádí příslušný kód. Následující katalog popisuje původní konfiguraci CP6 a návrh migrace. Stav implementace vyžaduje test na kopii.

### Konfigurace webových akcí

Podle kapitoly [Funkce, procedury a výpočty](../11_funkce_procedury_a_vypocty.md) se na kartě projektu v NOTEBLOCK používají tyto sekce.

| Umístění | Ověřit při převodu |
|---|---|
| `[WEB_ACTIONS]` | Mapování názvu tlačítka na proceduru NexusDB a její parametry. |
| `[WEB_ACTIONS_SETTINGS]` | Nabídku akcí podle stavu projektu přes `StatusAction_<číslo_stavu>`. |
| `[ACTIONS_GROUPS]` | Skupiny příkazů včetně předpony `WEB ` u webových akcí. |
| `[BASE]` | Funkci `WEB_AfterPost` po zápisu projektu. |

Tyto vazby platí pro blok projektu. U dokladu se v CP6 používá [COLOR pole Typ dokladu v TABDEF](doklady.md). U řádku tabulky zvlášť ověřit dostupný kontext, zdroj předchozí hodnoty a pořadí spouštění.

### Načtení položek nabídky do dokladu

Pro rozpracovaný řádek **Dokladů zakázky** (`1620_2`) lze ve v261229 využít [akci tabulky](../03_uzivatelske_tabulky_a_master_detail.md#8-akce-v-editačním-formuláři-tabulky). Následuje návrh pro první přenos do prázdného dokladu. Názvy funkcí jsou pracovní. Přenos na databázi půjčovny dosud nebyl ověřen.

```ini
[ACTION_Načíst z nabídky]
LoadFields=WEB_NacistHlavickuNabidky
LoadRows=6060_2;WEB_NacistNajemNabidky;OnlyEmpty
LoadRows=25000_1;WEB_NacistSluzbyNabidky;OnlyEmpty
```

1. Všem třem [funkcím](../11_funkce_procedury_a_vypocty.md#loadfields-a-loadrows) předejte výběr stejné zdrojové verze nabídky. Projekt `TABLE_CPCX/TABLE_CX` může mít několik nabídek. `TABLE_CPCR/TABLE_CR` patří editovanému cíli. Položky načítejte přes `PARENT_CPCR/PARENT_CR` vybrané zdrojové hlavičky a ověřte její příslušnost k projektu.
2. V hlavičce přeneste jen požadovaná pole. Zachovejte klíče, číslo a přílohy cíle. U nájmu vracejte název jako `TEXT1`, u služeb jako `TEXT2`. Množství patří v obou případech do `NUMBER2`. `NUMBER1` je ceníková cena nájmu nebo jednotková cena služby.
3. `OnlyEmpty` vyhodnocuje každou podtabulku zvlášť. Při dalším kliknutí může `LoadFields` znovu přepsat hlavičku, i když se položky přeskočí. Pokud už cíl obsahuje položky jiné nabídky, hrozí smíchání verzí. `Missing;IDENT.KATALOG` vynechá druhý termín téhož artiklu. Pro doplňování jednotlivých pozic použijte stabilní klíč zdrojové položky dostupný i v cíli.
4. Na kopii vyzkoušejte dvě verze nabídky, opakované kliknutí, chybu při načítání služeb a zrušení bez uložení. Po chybě zkontrolujte předchozí změny ve formuláři. Po uložení porovnejte obě podtabulky, termíny, ceny a DPH.

## NOTEBLOCK • pět bloků s příznakem PUBLIC

### Nabídky — 01_OBCHODNIPRIPADY / OP

| Akce | Chování CP6 |
|---|---|
| Kopie | Kopie NOTE, dodatků, předmětů 6060/2, služeb 25000/1 i hlaviček 1620/2. Vynuluje začátek, přidělí identifikaci a ikonu 57. Otestovat přemapování rodičů. |
| Zakázka | Změní vlastníka stávající NOTE na 02_PROJEKTY a ikonu na 56. Po zápisu LockNab uzavře nabídky 65535 → 9501436, SmazatPol a SmazatVed odpojí smazané řádky 10658279 vynulováním CPCX a CX. |
| Archiv | Ikona 54, ENDDATE=0, přesun do PUJCOVNASTROJU. |
| Rezervace | SQL rezervace nastaví stroje přes LINK 114 v obou směrech na ikonu 26. |
| Nová | Otevře zadání řádku 1620/2. Stejné jméno je v AFTERPOST Action_New. |
| Empty | SQL kopieP a kopieN na celém projektu nastaví 65535 a nulují CPCX1/CX1. Prověřit oprávnění a zobrazovaný název. |
| Časová osa | Vloží událost typu 1, ikona 57, priorita 3, začátek ze STARTDATE, konec z 25000/2, vlastník podle MEMOOWNER a text z názvu. |
| Přepočet dnů | Načte 6060/2 a kopíruje 25000/1 do 25/1. Ověřit interakci s automatickým výpočtem dle dat a počet skutečně změněných řádků. |

### Nájemní zakázky — 02_PROJEKTY / ZAK

| Akce | Chování CP6 |
|---|---|
| Kopie | Vytvoří nabídku v 01_OBCHODNIPRIPADY, kopíruje dodatky, předměty a služby. V přečteném skriptu chybí kopie hlaviček 1620/2. Začátek 0, nová identifikace, ikona 57. |
| Ukončit | Ikona 32, ENDDATE=0, název Nájem ukončen. Po zápisu spustí uvolneni a prepocet. |
| Nájem | SQL setartikl podle 6060/2 ve stavu 16711680 a nenulového CPCX1 nastaví stroji ikonu 56, ID1=1 a přiřadí zákazníka zakázky. |
| Uvolnění | SQL uvolneni pro 6060/2 ve stavu 8421504 nastaví ikonu stroje 43 a nulové ID1, CPCX1, CX1. Ověřit jiné aktivní zapůjčení téhož kusu. |
| Re-Kalk | Vynutí kalkulaci dodatku 26001/11 Aktuální nájem a zápis dodatků. Odlišit od SQL prepocet. |
| Sum | Nastaví zakázku na ikonu 32, zapíše a volá setartiklsum. Viditelná část aktualizuje 251/16 a používá TOP 1 z LINK 114. Celý dlouhý řádek SQL nebyl čitelný. Před převodem ověřit úplné spojení a výběr hodnoty. |
| Archiv | Přesun NOTE do ARCHIVZAKAZEK. |
| Časová osa | Vloží událost typu 1 s ikonou 56 a prioritou 4. Data, vlastník a název obdobně jako u nabídky. |

SQL **volny** je další definice pro uvolnění přes LINK 114. Uvolnění ve skriptu volá **uvolneni** přes vrácené položky. SQL **prepocet** vybere stroje zakázky, přes jejich dvojici klíčů připojí vrácené řádky i z historie a sčítá TABDATA 6060/26 do ADDITION 251/16. Ověřit násobení při více výskytech téhož stroje na zdrojové zakázce, převod desetinné čárky, přidělování čísel a souběh. Skripty vytvářejí a odstraňují rutiny. Pro migraci doporučuji spravovat společné funkce při nasazení a vyhnout se změnám definic během uživatelské operace.

Číslování ZAK má Unique=1, Autoincrement=1, výraz P[YY] [N.4], rozsah NOTES_OWNER,YEAR. Číslo dokladu má výraz [Projekt.Ident]-[Tabrow.Poradi], rozsah YEAR. Zachovat vazbu i při přesunu mezi bloky. U cílové složky dokumentů podle roku a identifikace zakázky ověřit přístup webové služby.

### Další veřejné bloky

- 04_STROJEAZARIZENI / STR — Kopie kopíruje NOTE a dodatky, přepočítá a zapíše. Ověřit unikátnost evidenčního čísla.
- PUJCOVNASTROJU / AN — Nabídka vrací záznam do 01_OBCHODNIPRIPADY s ikonou 57.
- ARCHIVZAKAZEK / AZ — Vrátit nastaví vlastníka 02_PROJEKTY. Ve skriptu není automatická obnova ikony.
- V NXM byly i neveřejné 06_POZNAMKY, 03_KAMPANE, 05_SERVISNIZAKAZKY. Jejich interní akce a vazby nejsou kompletně prověřené.

## Další tabulky a výpočty

- 6060/2 Předmět nájmu, akce **Načíst**. Podle 6060/21 načte SQL Prikon z ADDITION 251/23 pro ID 34 do 251/12. SQL Pocatek používá MAX(VALUE) z koncových odečtů TABDATA 251/10 daného stroje do 251/9. Ověřit textové versus číselné maximum, nulování počítadla, výměnu přístroje a datum odečtu.
- 25/1 xMěření má prázdnou sekci ACTION_Vypočítat. U 25000/1 Služby, 16990/1 Dodání - Vrácení a 1620/1 Příslušenství nebyla na konci BASE_SET vidět další akce. Automatizace může být řízená jiným polem nebo klientem.
- 6060/2 má stavy nabídka 65535, dodán 16711680, navýšení 13229215, vrácen 8421504, vrácen P 12566463, smazán 10658279, vyúčtován 6869368. U služeb znamená 12566463 průběžný. Na hlavičce jde o uzavřenou vratku. Stejnou barvu nelze překládat globálně.
- Služby počítají jednotková cena × počet, DPH = celkem náklady × sazba / 100, náklady s DPH = celkem náklady + DPH.
- Hlavička sčítá nájem 6060/2 a náklady 25000/1 zvlášť. Celkem CZK má přesný výraz `[Celkem nájem]+[Celkem služby]*[Kurs]`. Daň a cena s DPH sčítají obě položkové skupiny. Spotřeba přebírá MTH. U kurzu a MTH otestovat prioritu operátorů přímo proti CP6.
- V dokladech přebírá 251/22 stroje cenu 251/2 z řádku. Není prokázáno, že se stejnou cestou cena načítá i opačně.

**Pravidlo referenčního profilu pro web.** Počítají se oba krajní kalendářní dny. Pro platné období platí `Dny = Datum do − Datum od + 1`. Při průběžném vyúčtování patří poslední účtovaný den do uzavřeného úseku. Pokračování začíná `Vyúčtování do + 1 kalendářní den` a vzniká jen tehdy, když nájem dále trvá. Při převodu ověřit společně vzorec dnů a Ucto-AfterPost.

## Návrh hranice mezi webem a procedurami

1. **Příprava formuláře.** Web předá projekt, typ, zdroj, provozovnu a data. Procedura připraví řádky s původními hodnotami a klíči. Zrušení musí zachovat původní stav. RefreshTable a Calculate je potřeba převést na aktualizaci přehledu a přepočet formuláře.
2. **Potvrzení.** Předat původní i nové hodnoty množství a dnů, ověřit souběh, rodiče a stavy. Uložit hlavičku, položky, zbytky, vazby na stroje a přepočty v definovaném pořadí. Zajistit právě jedno provedení při opakovaném odeslání. Nepouštět všechny SYS podle jejich názvu.
3. **Po zápisu.** Web zajistí navigaci, tisk, soubory a obnovení dat. Oddělit chování při chybě zápisu od chyby generování dokumentu. Zaznamenat stav před a po provedení včetně identifikace zdrojových řádků.
4. **První ověření na kopii.** Doporučený pořádek je nabídka → zakázka → dodák → částečná vratka → účtování → průběžka → soupis → ukončení a archiv. Doplnit navýšení, Vratku P, opravu, storno, návrat z archivu a pokus o duplicitní uložení. Příklady jsou v [pravidlech účtování](doklady.md).

## Jak číst akce CP6

- `Inspector` zastupuje otevřený formulář. `TabRowList` s `DataObject=actual` pracuje s jeho řádky. `First`, `Next` a `Validate` určují průchod a vynechání řádků.
- `SQL.Load` vybere sekci ACTIONSQL. `Open` předá hodnoty do dotazu. Při shodném názvu vždy zkontrolovat blok nebo tabulku vlastníka.
- `SysValue=old-new` potřebuje předchozí i novou hodnotu. `Mode=new` s `Post` zapisuje nový řádek. Před kopírováním určit, zda se mění množství, nebo počet dnů.
- `RefreshTable` obnovuje přehled, `Calculate` přepočítává hodnoty v nadřízeném formuláři a `OK` potvrzuje a zavírá. Tyto kroky vyžadují součinnost webového klienta.

Popis vychází z dokumentace jazyka CP6 a statické kontroly profilu. Příklady z jiných řešení mohou používat odlišné kódy a pole. Chybí ověření všech rolí, neveřejných bloků, dlouhých SQL, tiskových výstupů a běhových výsledků na kopii.
