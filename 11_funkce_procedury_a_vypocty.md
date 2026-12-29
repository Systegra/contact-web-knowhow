# Funkce, procedury a výpočty v Databox CONTACT Web

Znalostní databáze popisuje konfiguraci výchozích hodnot, výpočtů polí, událostí `AfterPost` a akcí nad záznamy. Vychází z popisu a ukázek SQL dodaných pro Databox CONTACT Web.

## Pravidla pro doplňování kapitoly

Z dalších vláken do této kapitoly doplňujeme pouze obecná pravidla pro tvorbu databázových funkcí a procedur a jejich konfiguraci v INI. Zapisujeme zejména:

- kdy se funkce nebo procedura spouští a která nastavení její spuštění řídí
- které parametry ServerIS v daném kontextu předává, jak se jmenují a jaké mají datové typy
- jak funkce vrací výsledek nebo zapisuje změny do databáze
- které klíče, hodnoty a oddělovače patří do příslušných sekcí INI

Konkrétní případy, kompletní SQL a konfigurace jednotlivých agend řešíme v samostatných vláknech. Pokud krátká ukázka pomáhá vysvětlit obecné pravidlo, uvádíme jen část potřebnou k jeho pochopení.

## Konfigurace v BASE_SET

Standardní dodatky (`ADDSET`) a tabulkové dodatky (`TABSET` / `TABDEF`) používají stejný princip. Pole `BASE_SET` obsahuje text ve formátu INI. V sekci `[STORED_FUNCTION]` určuje klíč `Name` funkci nebo proceduru.

```ini
[STORED_FUNCTION]
Name=Fce_SYST_MesickyVykaz_Soucet
```

V příkladech se používá také `Name=IPC_odpracovaneDny`. V obecném popisu je uveden tvar `Name=nexusdb@nazevProcedury`. Podmínky použití prefixu `nexusdb@` zbývá ověřit.

Funkce se volají například pro výpočet výchozí hodnoty nebo při události `AfterPost`. Z ukázek známe konkrétní okamžik volání u `Fce_SYST_projDur`, která se spouští po uložení projektu. U databázových bloků lze webovou funkci po uložení nastavit klíčem `WEB_AfterPost` v sekci `[BASE]`. Viz [nastavení databázových bloků a projektů](09_databazove_bloky_a_projekty.md). Pravidla přiřazení návratových hodnot jednotlivým polím zbývá doplnit.

## Jak ServerIS doplňuje parametry

Při deklaraci parametrů funkce se používají značky polí z Databox CONTACT Web. ServerIS podle nich předává hodnoty při volání funkce. Název parametru a datový typ musí odpovídat údajům, které funkce potřebuje.

| Oblast | Značky |
|---|---|
| Firmy (`FIRM`) | `FIRM_CPCF`, `FIRM_CF`, `FIRM_FIRMA`, `FIRM_PFORMA`, `FIRM_ULICE`, `FIRM_ULICE2`, `FIRM_MISTO`, `FIRM_PSC`, `FIRM_REGION`, `FIRM_STAT`, `FIRM_CS`, `FIRM_ICO`, `FIRM_SKUPINA`, `FIRM_X`, `FIRM_Y` |
| Projekty (`NOTE`) | `NOTE_IDENT`, `NOTE_NAZEV`, `NOTE_SUBJECT1` |
| Projekty při `AfterPost` | `NOTE_CPCN`, `NOTE_CN`, `NOTE_IDENT`, `NOTE_NAZEV`, `NOTE_ICONTYPE`, `NOTE_PRIORITY`, `NOTE_MEMOOWNER`, `NOTE_NOTES_OWNER`, `NOTE_ID1`, `NOTE_CPCX1`, `NOTE_CX1` |
| Standardní dodatky | `ADD_CPCM_CM` |
| Tabulkové dodatky | `TABDATA_CPCM_CM`, `NUMBER1`, `NUMBER2`, `TEXT1`, `TEXT2`, `DATE1`, `DATE2`, `LOGGEDUSER_DOMNAME varchar(100)`, `TABLE_CPCR int`, `TABLE_CR int`, `TABLE_CPCX int`, `TABLE_CX int`, `TABLE_ID1 int`, `TABLE_CPCX1 int`, `TABLE_CX1 int` |

Ve značkách `ADD_CPCM_CM` a `TABDATA_CPCM_CM` je `CPCM` číslo profilu dodatku a `CM` číslo dodatku v tomto profilu. Například `TABDATA_10_187` označuje dodatek `187` v profilu `10`.

Při `AfterPost` projektu se předávají parametry `NOTE_CPCX1` a `NOTE_CX1`. Parametr `NOTE_CX1` používá i ukázka `Fce_Firma_Mesto`. Samostatná ukázka `Fce_SYST_projDur` deklaruje `LINK_CPCN` a `LINK_CN` pro identifikaci projektu.

## Výchozí hodnota podle navázaného projektu

U řádku uživatelské tabulky s `TABROW.ID = 7` určuje vlastníka dvojice `CPCX = 0` a `CX = USERSET.USERCOLOR`. Pro výpočet výchozí hodnoty podle pole **Subjekt** použijte druhou vazbu řádku. Typ cílového záznamu určuje `ID1`, jeho klíč tvoří `CPCX1` a `CX1`. Podrobnosti popisuje [kapitola 3](03_uzivatelske_tabulky_a_master_detail.md).

Pokud Subjekt odkazuje na projekt (`ID1 = 4`), odpovídá `CPCX1` poli `NOTE.CPCN` a `CX1` poli `NOTE.CN`. Při založení řádku může funkce podle obou částí klíče načíst kategorii projektu z `NOTE.PRIORITY` a pomocí `CASE` ji převést na výchozí hodnotu pole. Význam čísel kategorií závisí na konfiguraci dané agendy.

Pro tento způsob předvyplnění je doložena deklarace `(SUBJEKT1 varchar(100), CPCX1 int, CX1 int)`. K vyhledání projektu stačí oba číselné parametry. V této deklaraci mají názvy `CPCX1` a `CX1` bez předpony `TABLE_`.

## Výchozí hodnoty z dodatků uživatele a projektu

Při výběru z `ADDITION` rozlišujte vlastníka řádku a subjekt, na který řádek odkazuje. Pro uživatelskou tabulku s `TABROW.ID = 7` platí následující vazby.

| Zdroj hodnoty | Parametry funkce | Výběr v `ADDITION` |
|---|---|---|
| Dodatek uživatele, kterému řádek patří | `CX int` | `ID = 37`, sloupec `CX` odpovídá předanému `USERSET.USERCOLOR` |
| Dodatek projektu vybraného v poli Subjekt | `CPCX1 int`, `CX1 int` | `ID = 34`, sloupce `CPCX` a `CX` odpovídají parametrům `CPCX1` a `CX1` |

Konkrétní dodatek určuje dvojice `CPCM` a `CM`. Pokud se parametr jmenuje stejně jako sloupec, lze jej před dotazem uložit do jednoznačně pojmenované lokální proměnné. Například po `SET v_user_cx = CX` lze použít podmínku `ad.CX = v_user_cx`.

Pokud `ADDITION.VALUE` obsahuje složený klíč firmy, obě jeho části použijte pro spojení s tabulkou `FIRM`.

```sql
JOIN FIRM f ON f.CPCF = SplitToCPCX(ad.VALUE)
           AND f.CF = SplitToCX(ad.VALUE)
```

Z navázaného záznamu lze vrátit například `f.FIRMA`. Pro chybějící název lze pomocí `CASE` vrátit prázdný řetězec.

Před číselným porovnáním převeďte textovou hodnotu dodatku na odpovídající číselný typ. Pokud má mít přednost pouze kladná hodnota, použijte `CASE WHEN hlavni_hodnota > 0 THEN hlavni_hodnota ELSE nahradni_hodnota END`. Při nule, záporné hodnotě nebo `NULL` se použije náhradní hodnota.

## Výpočty více polí na jednom řádku

V `TABDEF.BASE_SET` přiřaďte každému výslednému poli vlastní funkci přes `[STORED_FUNCTION]` a klíč `Name`. Pro vzájemně související výsledky používejte stejné vstupní parametry a shodné zaokrouhlování mezivýsledků. Funkce pak mohou běžet v libovolném pořadí. V ověřené konfiguraci byl původní výraz odstraněn a v sekci `[EXTENDED]` bylo nastaveno `AutoCalc=0`.

Při kontrole měnových polí porovnejte výsledek SQL, zobrazení ve formuláři a hodnotu po uložení. Počet zobrazovaných desetinných míst určuje `PocetDes` v sekci `[BASE]`. Zápis souhrnu do nadřazeného záznamu řeší samostatná událost po uložení řádku.

[Příklad výpočtu základu, DPH a konečné ceny včetně kontrolních dotazů](priklady/procedury/DEMO_Sub_Vypocty.md)

## Návaznost hodnot mezi řádky podtabulky

Pokud počáteční stav řádku navazuje na konečný stav předchozího řádku, lze při přidání na konec převzít aktuální konečný stav z hlavičky. Při zpětném vložení je rozhodující pozice nového řádku v pořadí záznamů. Funkce, která pouze sečte dvě hodnoty aktuálního řádku, sama návaznost dalších řádků nezajistí.

### Postup přepočtu

1. Vyberte řádky stejné podtabulky patřící k jedné hlavičce. Určete jednoznačné pořadí včetně pravidla pro více záznamů se stejným datem.
2. První řádek začíná počátečním stavem hlavičky. Každý další řádek přebírá konečný stav bezprostředně předcházejícího řádku.
3. Po vložení, opravě nebo smazání přepočítejte stavy od první dotčené pozice do konce. Při změně pořadí začněte na dřívější z původní a nové pozice. Vycházejte vždy z uložených přírůstků, aby opakovaný přepočet dal stejný výsledek.
4. Do hlavičky přeneste konečný stav posledního řádku. Pokud po smazání nezůstane žádný řádek, u čistě přírůstkového výpočtu odpovídá konečný stav počátečnímu stavu hlavičky.

## Součty a maxima z podtabulky

Pro výpočet hlavičkové hodnoty z řádků podtabulky jsou k dispozici funkce `SUM` a `MAX`. `SUM` sečte hodnoty a `MAX` z nich vybere nejvyšší.

```ini
[STORED_FUNCTION]
Sum=1.96.20/TABDATA_96_242/
```

| Část zápisu | Význam |
|---|---|
| `1` | `TABROW.ID` pro tabulku u firmy |
| `96.20` | Dvojice `CPCT.CT` z `TABSET`, která určuje podtabulku |
| `TABDATA_96_242` | Sčítaný tabulkový dodatek `242` v profilu `96` |

Ukázka zachovává koncové lomítko. Konkrétní konfigurační zápis pro `MAX` zatím nebyl doložen.

## Přepočet dodatku vlastníka po uložení řádku tabulky

Pokud se řádky ukládají nezávisle na formuláři vlastníka, nastavte událost na zdrojové tabulce. ServerIS po uložení řádku použije klíč v `TABSET.BASE_SET`.

```ini
[BASE]
WEB_AfterPost=NazevFunkce
```

V jednom klíči `WEB_AfterPost` lze uvést více názvů funkcí oddělených čárkou, například `WEB_AfterPost=FunkceA,FunkceB`. Při doplnění další funkce zkontrolujte, ke které tabulce patří stávající obsluhy.

Parametry `TABLE_CPCR` a `TABLE_CR` označují uložený řádek. Při volání z podtabulky dohledáte klíč hlavičky v jeho polích `PARENT_CPCR` a `PARENT_CR`. Při volání z hlavičky lze její klíč použít přímo k výběru podřízených řádků. Také význam `TABLE_CPCX1` a `TABLE_CX1` závisí na poli Subjekt dané tabulky. Hlavička a podtabulka mohou odkazovat na různé subjekty.

Pokud funkce čte uložený souhrn z hlavičky, ověřte, kdy se po přímé změně řádků v SQL obnoví příslušný součet nebo maximum. Při testu porovnejte souhrn s uloženými řádky ještě před jeho přenosem do dalšího záznamu.

Pro tabulku u projektu se osvědčily parametry `TABLE_CPCX int`, `TABLE_CX int` a `LOGGEDUSER_DOMNAME varchar(100)`. První dva určují vlastníka. Odpovídají `TABROW.CPCX/CX` a `NOTE.CPCN/CN`. Parametry `TABLE_CPCR/TABLE_CR` označují jednotlivý řádek. Při součtu za celý projekt filtrujte podle vlastníka i definice tabulky.

Funkce s `MODIFIES SQL DATA` uloží výsledek do `ADDITION.VALUE`. Vyhledejte dodatek podle `ID, CPCX, CX, CPCM, CM`. Existující řádek aktualizujte, chybějící založte podle pravidel profilu. Uložení na webu ověřte čtením dodatku i zobrazením na kartě vlastníka. Stejnou zapisující funkci nepřiřazujte zároveň přes `[STORED_FUNCTION] Name` cílového pole. Událost po smazání ověřte zvlášť.

[Ověřený příklad pro DEMO včetně SQL a testu](priklady/procedury/Fce_DEMO_SubdodavkyDPH.md)

### První vložení hodnoty a čítače v NexusDB

Při přímém zápisu z funkce ověřte, odkud klient bere další číslo. Kontrola musí zahrnovat i **následující uložení z webu**. V [testu nabídek](Pujcovna/nabidky.md) z 22. 12. 2026 se přepočtená částka uložila, ale při dalším založení projektu zůstal formulář v načítání a jeden dodatek chyběl. Čítač zaostával za posledním uloženým klíčem o jednu hodnotu.

| Cílová tabulka | Jak porovnat čítač s uloženými klíči v testovaném profilu |
|---|---|
| `TABDATA` | `LASTCX.LASTCX` pro `TABLENAME='TABDATA'` a příslušné `CPCX` porovnat s `MAX(TABDATA.CD)` pro odpovídající `CPCD`. |
| `ADDITION` | `SITESET.LASTCD` pro dané `PROFIL_CP` porovnat s `MAX(ADDITION.CD)` pro odpovídající `CPCD`. |

Při přenosu SQL příkladu s `MAX(CD)+1` zkontrolujte také systémový čítač. Vyšší hodnotu čítače nesnižujte. Při vkládání rezervujte nové číslo a uložte řádek v rámci téže transakce. Při aktualizaci existujícího dodatku zachovejte jeho klíč. V různých profilech se může lišit způsob přidělování čísel. Souběžné zápisy je nutné vyzkoušet zvlášť.

Po opravě se osvědčila kontrola ve třech krocích. Nejprve vložte chybějící dodatek funkcí, poté změňte zdrojový řádek a nakonec vytvořte z webu další záznam s dodatky. Zkontrolujte úplnost údajů, čítače a neměnnost částek při opakovaném uložení stejných vstupů.

## LoadFields a LoadRows

V klientu **v261229** mohou [akce v editačním formuláři tabulky](03_uzivatelske_tabulky_a_master_detail.md#8-akce-v-editačním-formuláři-tabulky) volat funkce NexusDB s výsledkem `RETURNS TABLE READS SQL DATA`. Parametry klient čte z deklarace funkce a hodnoty doplňuje z právě editované hlavičky, a to i při načítání do podtabulky. Funkce dostane i změny provedené předchozími příkazy, pokud pro ně deklaruje parametry.

| Parametry | Zdroj |
|---|---|
| `TABLE_CPCT`, `TABLE_CT` | Definice editované tabulky |
| `TABLE_CPCR`, `TABLE_CR` | Editovaný řádek. U nového řádku počítejte i s nulami. |
| `TABLE_CPCX`, `TABLE_CX` | Vlastník řádku, například projekt |
| `TABLE_ID1`, `TABLE_CPCX1`, `TABLE_CX1` | Typ a klíče navázaného subjektu |
| `IDENT`, `COLOR`, `USERDOMNAME` | Katalogové číslo, pokud ho `IDENT` obsahuje, číselná barva a `USER.DOMNAME` z řádku |

**LoadFields** přijímá pouze název funkce. Výsledek musí mít **právě jeden řádek**. Nula i více řádků v izolovaném testu vyvolaly chybu. Klient přiřadí vrácená pole hlavičce. Vracejte jen sloupce, které chcete změnit. Příklad výsledku funkce `WEB_NacistHlavickuObjednavky` používá ilustrační zdroj `#temp_table`.

```sql
RETURN SELECT TOP 1 'Servisní zakázka' AS TEXT1,
       1500 AS NUMBER1, 5 AS TABDATA_1964_25
FROM #temp_table;
```

`TOP 1` nezajistí výsledek pro prázdný zdroj. Při výběru konkrétní objednávky použijte jednoznačný klíč.

**LoadRows** přijímá identifikaci cílové podtabulky, název funkce a případně [režim načtení a klíč](03_uzivatelske_tabulky_a_master_detail.md#režimy-loadrows). Příklad těla funkce `WEB_NacistPolozkyObjednavky(TABLE_CPCX INTEGER, TABLE_CX INTEGER)` pro podtabulku, kde množství patří do `NUMBER1`, vybírá položky jednoho vlastníka.

```sql
RETURN SELECT KATALOG AS IDENT, MNOZSTVI AS NUMBER1, NAZEV AS TEXT1
FROM #temp_table
WHERE CPCX = TABLE_CPCX AND CX = TABLE_CX;
```

Nahraďte zdroj skutečnou tabulkou a aliasy přizpůsobte definici cíle. U obou příkazů musí každý vrácený řádek mít alespoň jedno rozpoznané pole. U více dokladů téhož vlastníka doplňte podmínku pro příslušný zdrojový doklad.

## Ruční spuštění procedury tlačítkem Akce

Žluté tlačítko **Akce** na kartě projektu otevře nabídku, ze které může uživatel spustit proceduru. Webové akce se nastavují v INI konfiguraci databázového bloku v `NOTEBLOCK`.

| Sekce | Účel |
|---|---|
| `[WEB_ACTIONS]` | Mapuje uživatelský název akce na název procedury. Například `Vrácen=YALE_WEB_AKCE_Vracen` přiřadí akci **Vrácen** proceduru `YALE_WEB_AKCE_Vracen`. |
| `[WEB_ACTIONS_SETTINGS]` | Určuje, které akce se zobrazí pro konkrétní stav projektu. Klíč má tvar `StatusAction_<číslo_stavu>`. Hodnota obsahuje názvy akcí bez předpony `WEB `, oddělené čárkami. |
| `[ACTIONS_GROUPS]` | Rozděluje položky nabídky do skupin. Položky se oddělují středníkem. U webových akcí se zde používají názvy s předponou `WEB `, například `WEB Vrácen`. |

### Příklad konfigurace nájemních zakázek

```ini
[WEB_ACTIONS]
Faktura Začátek=YALE_WEB_AKCE_FakturaZac
Faktura Konec=YALE_WEB_AKCE_FakturaKon
Kontrakt=YALE_WEB_AKCE_Kontrakt
Nájem=YALE_WEB_AKCE_Najem
Vrácen=YALE_WEB_AKCE_Vracen
Příslušenství=YALE_WEB_AKCE_Prislusenstvi

[WEB_ACTIONS_SETTINGS]
StatusAction_3=Nájem,Příslušenství
StatusAction_63=Nájem,Příslušenství
StatusAction_56=Vrácen,Faktura Začátek,Kontrakt,Příslušenství
StatusAction_53=Faktura Začátek,Kontrakt,Faktura Konec,Příslušenství

[ACTIONS_GROUPS]
AKCE=WEB Nájem;WEB Faktura Začátek;WEB Kontrakt;WEB Vrácen;WEB Faktura Konec;WEB Příslušenství
TISK=Nabídka pronájmu;Nájemní smlouva;Nájemní ZDARMA;Nájemní PLACENÁ;Předávací protokol;Výstupní kontrola;Vratka;Nájemní smlouva ZDARMA;Nájemní smlouva PLACENÁ
OBECNÉ=Nová verze;Vytvořit adresář
```

Pro stav `56` se ve skupině **AKCE** zobrazí **WEB Faktura Začátek**, **WEB Kontrakt**, **WEB Vrácen** a **WEB Příslušenství**. Výběr **WEB Vrácen** zavolá `YALE_WEB_AKCE_Vracen`. Pro stav `53` je v nabídce **WEB Faktura Konec**, která volá `YALE_WEB_AKCE_FakturaKon` popsanou v části [Fakturace při ukončení nájmu](#fakturace-při-ukončení-nájmu).

### Co provede WEB Vrácen

[Funkce `YALE_WEB_AKCE_Vracen`](priklady/procedury/YALE_WEB_AKCE_Vracen.sql) přijímá identifikátory zakázky `NOTE_CPCN` a `NOTE_CN` a parametr `LOGGEDUSER_DOMNAME`.

1. Na nájemní zakázce v `NOTE` nastaví stav `ICONTYPE = 53`. V ukázkové konfiguraci se pro tento stav zobrazí mimo jiné **WEB Faktura Konec**.
2. V `ADDITION` načte identifikátor stroje z dodatku `ID = 34`, `CPCM = 1000`, `CM = 57` u zakázky. Kartu stroje v `NOTE` dohledá pomocí `MergeCPCX_CX` a nastaví `ID1 = 1`, `CPCX1 = 1360`, `CX1 = 4`, `SORT1 = 'YALE'` a `ICONTYPE = 34`.
3. Na kartě stroje vyprázdní hodnoty existujících dodatků **Místo provozu** (`CM = 33`) a **Termín nájmu** (`CM = 139`). Oba dodatky vybírá podle `ID = 34` a `CPCM = 1000`.
4. U každého upraveného řádku uloží `LASTEDIT = '1_1SPRÁVCE'` a aktuální čas do `EDDATE` a `SYNDATE`. Návratový dotaz vybírá `true` z `profilset`.

Blok **Ukončení kontraktu**, označený v SQL jako zrušený 15. 10. 2026, je v komentáři. `LOGGEDUSER_DOMNAME` se používá pouze v tomto zakomentovaném bloku.

## SQL příklady

| Příklad | Vstupy a chování |
|---|---|
| [Měsíční výkaz hodin](priklady/procedury/Fce_SYST_MesickyVykaz_Soucet.sql) | `NUMBER1` je první den, `TABDATA_10_187` až `TABDATA_10_216` reprezentují dny 2–31. Funkce sčítá všech 31 hodnot typu `double precision`. Na ukázkovém formuláři je deset dnů po osmi hodinách a ostatní hodnoty jsou nulové. Pole **Celkem** zobrazuje 80 hodin. |
| [Celková cena položky](priklady/procedury/Fce_SYST_PolozkyF_Celkem.sql) | Vynásobí množství `NUMBER2` jednotkovou cenou `NUMBER1`. |
| [Firma a místo u projektu](priklady/procedury/Fce_Firma_Mesto.sql) | Podle `NOTE_CPCX1` a `NOTE_CX1` vyhledá firmu přes `FIRM.CPCF` a `FIRM.CF`. Vrací `FIRMA + ' - ' + MISTO` jako `varchar(100)`. Parametr `NOTE_NAZEV` je deklarovaný a tělo funkce jej nepoužívá. |
| [Přepočet hodin projektu po uložení](priklady/procedury/Fce_SYST_projDur.sql) | Pro projekt vybere vazby `LINK.ID = 24`, dohledá události v `TIMELINE` a sečte `DURATION` po převodu na hodiny. Součet zapíše jako `varchar(20)` do `ADDITION.VALUE` pro `CPCM = 96` a `CM = 48`. Návratový dotaz vrací `1 AS result`. |
| [Fakturace při ukončení nájmu](priklady/procedury/YALE_WEB_AKCE_FakturaKon.sql) | Vytvoří hlavičku, položky a tabulkové dodatky, aktualizuje čítač faktur a nastaví stav zakázky. Podrobnosti jsou v následující části. |

Ukázky deklarují `RETURNS table`. Výpočty hodnot zpravidla vracejí `SELECT TOP 1 result FROM "profilset"`. Akce měnící uložená data deklarují také `MODIFIES SQL DATA` a ve zde doložených příkladech používají jako návratovou hodnotu konstantu `1` nebo `true`.

## Fakturace při ukončení nájmu

1. `YALE_WEB_AKCE_FakturaKon` přijímá `NOTE_CPCN` a `NOTE_CN` a načte zakázku z `NOTE` s vlastníkem `NAJEMNIZAKAZKY`. Z dodatků profilu `1000` načte stroj (`57`), měnu (`10`), sazbu (`93`), účtované období (`163`) a zpětnou dopravu (`145`). Stroj dohledá v `04_STROJEAZARIZENI`.
2. Do `#faktury` uloží podklady včetně počtu účtovaných dnů, který bere z čísla dne v `ENDDATE`. Denní sazbu použije přímo. Měsíční sazbu vydělí počtem kalendářních dnů v měsíci ukončení. Výslednou denní sazbu vynásobí počtem účtovaných dnů.
3. Existenci faktury kontroluje podle data vystavení, identifikátoru smlouvy a dvojice `CPCX` / `CX`. Při shodě provede `SELECT` se stavem `Řádek je již vložen`. Jinak vytvoří hlavičku v `TABROW` (`CPCT = 1000`, `CT = 41`) a vloží či aktualizuje roční čítač `TAB_1000_41` v `LASTINC`. Číslo dokladu tvoří poslední dvě číslice roku, `DFA` a čtyřmístné pořadové číslo.
4. Do `TABDATA` zapíše dodatky hlavičky pro prodejce (`554`, hodnota z `MEMOOWNER`), splatnost (`566`, 14 dní) a měnu (`578`).
5. Do podtabulky `TABROW` (`CT = 42`) přidá pronájem stroje a zpětnou dopravu. Na hlavičku odkazuje přes `PARENT_CPCR` / `PARENT_CR` a pro obě položky zapisuje dodatek **Celkem** (`1000` / `567`). Při vložení používá `SYSTEM_ROW#` a následným `UPDATE` doplňuje `CR` nebo `CD`.
6. Po větvi pro založení či nalezení faktury nastaví u zakázky `NOTE.ICONTYPE = 8` (**Vyúčtovaná**). Návratový dotaz vybírá `true` z `profilset`.

Ukázky v tabulce dokumentují dodanou konfiguraci a nebyly spuštěny proti databázi. Samostatný příklad pro DEMO uvádí vlastní výsledky testů.
