# Doklady zakázky v CP6

Referenční konfigurace z 14. 12. 2026 • `TABSET.BASE_SET` • CPCT=1620, CT=2, ID=4

V pořadí INI je zde **23 sekcí ACTION a 17 sekcí ACTIONSQL**. Výpis shrnuje čtený kód. Není exportem zdrojového textu. Přiřazení k typu dokladu je samostatně v TABDEF, pole 1620/6. Při převodu je nutné číst obě tabulky.

## Předmět nájmu 6060/2 • potvrzená pravidla referenčního profilu

Pravidla z 14. 12. 2026, výběr pro Účtování upřesněn 30. 12. 2026. Následující pravidla určují očekávaný výsledek pro web. Výpis kódu níže zachycuje jednotlivé kroky CP6, které se od výsledného stavu mohou lišit.

**Pravidlo referenčního profilu pro web.** Počítají se oba krajní kalendářní dny. Pro platné období platí `Dny = Datum do − Datum od + 1`. Při průběžném vyúčtování patří poslední účtovaný den do uzavřeného úseku. Pokračování začíná `Vyúčtování do + 1 kalendářní den` a vzniká jen tehdy, když nájem dále trvá.

| Situace | Co se má stát |
|---|---|
| Technik přebírá artikl | V mobilní aplikaci označí konkrétní artikl na DL nebo průběžném DL jako vrácený. Stav **vrácen P** (12566463) znamená **průběžně vrácen**. |
| Kancelář vystavuje vratku po označení technikem | Převzít skutečný den vrácení daného artiklu ze zdrojového dokladu. Pozdější vystavení vratky nesmí prodloužit nájem. |
| Již vrácený artikl | [WEB Účtování](#web-účtování-v-atp) ho vynechá. Zůstává na vratce se skutečným datem vrácení pro Soupis prací. |
| Průběžné účtování dosud dodaného artiklu | Jen pokud je stále dodán, bez vratky a Datum do přesahuje Vyúčtování do. Stávající řádek uzavřít ke dni Vyúčtování do ve stavu vrácen (8421504). Založit nový řádek **dodán** od následujícího kalendářního dne do konce nájmu. Zachovat identitu kusu a návaznost na původní dodávku. |
| Soupis | Pro zákazníka, pojišťovnu nebo stavební firmu vytvořit PDF s úplným rozpisem zařízení vrácených k danému okamžiku. |
| Průběžka | Pracovní dodací list s poznámkou Průběžka. Navázat všechny dosud dodané artikly ze všech částečně vyřízených DL téže zakázky. Technik je v mobilní aplikaci najde na jednom dokladu. Samotné seskupení nezakládá nové účtované období. |

### Kontrolní případy pro převod

1. Technik označí dva kusy 9. a 11. prosince. Vratka vystavená 14. prosince musí zachovat dva různé konce nájmu. Ani jeden kus se při účtování nesmí znovu založit jako dodaný.
2. U dodaného kusu od 23. 11. do 4. 12. při sazbě 300 Kč a účtování do 30. 11. vznikne 8 vyúčtovaných dní (23.–30. 11.) za 2 400 Kč a 4 zbývající dny (1.–4. 12.) za 1 200 Kč. Celkem 12 dní za 3 600 Kč. Hranice se započítá jen jednou. Pokud se konec nájmu shoduje s posledním účtovaným dnem, pokračování nevznikne.
3. Na dvou částečně vyřízených DL zbývá po jednom dodaném kusu. Průběžka má obsahovat oba kusy právě jednou. Ověřit následné označení v mobilní aplikaci, přenos data na vratku a samostatný výstup PDF soupisu.
4. Zapůjčení i vrácení 1. 11. při sazbě 300 Kč za den znamená 1 den za 300 Kč. Při nájmu 1.–2. 11. a vyúčtování do 1. 11. je druhý řádek 2.–2. 11., také za 300 Kč.

**Stav ověření.** Rozdělení nájmu a vazby řádků ověřeny v [WEB Účtování](#web-účtování-v-atp). Vytvoření [webového Soupisu prací](#web-soupis-prací-v-atp) a přepočet financí ověřeny 30. 12. 2026. Test nezahrnoval tisk soupisu. Zbývá ověřit zdrojové pole skutečného data vrácení u mobilní vratky.

## WEB Dodák v ATP

Ověřeno 29. 12. 2026 na místním zrcadle ATP v prohlížeči a kontrolou v databázi. Následující postup patří k místní úpravě CONTACT Web. Přehled akcí CP6 pokračuje v části [Seznam ACTION](#seznam-action).

### Částečná dodávka

1. V **Nájemních zakázkách → Doklady zakázky** založte přes **+** nový doklad. Pro `NOTES_OWNER=02_PROJEKTY` nastavuje `ATP_DokTyp` při založení typ **Nájem** (394758). Podle barvy se zpřístupní **WEB Dodák**.
2. Spusťte **WEB Dodák**. Hlavička se změní na **Dodací list** (16711680). Zkontrolujte číslo, termín a obě karty **Předmět nájmu** a **Služby**.
3. Z rozpracovaného dodacího listu odeberte celé řádky, které nyní nedodáváte. Odebrání před uložením vyřadí řádek pouze z výběru. V uzavřené nabídce zůstane ve stavu **nabídka** (65535). Volná služba zůstane u zakázky bez rodiče.
4. Uložte doklad. Ponechané položky změní rodiče a stav na **dodán** nebo **dodáno**. Při dalším spuštění se načtou pouze zbývající způsobilé řádky. Lze vystavit i dodací list obsahující jen služby.

**Jednotkou přesunu je celý původní řádek.** Pro dodání části množství z jednoho řádku není zaveden automatický rozpad. Změnou množství v náhledu nevznikne zbytek k pozdějšímu dodání. Popsané odebrání platí před uložením, nikoli pro mazání z již uloženého dokladu.

### Nastavení a zápis

V `TABSET.BASE_SET` hlavičky `1620_2`, `ID=4` je tato sekce.

```ini
[ACTION_WEB Dodák]
LoadFields=ATP_DL_Hlavicka
LoadRows=6060_2;ATP_DL_NajemMove;OnlyEmpty
LoadRows=25000_1;ATP_DL_SluzbyMove;OnlyEmpty
```

`ATP_DL_Hlavicka` navrhne číslo z identifikace zakázky a následujícího pořadí. `OnlyEmpty` brání doplnění neprázdné podtabulky. Opakovanému dodání brání výběr podle zakázky, stavu a rodiče spolu s přesunem originálu. Dva řádky se stejným katalogovým číslem lze dodat nezávisle.

| Podtabulka | Způsobilé barvy | Zdroj | Číslo DL |
|---|---|---|---|
| Předmět nájmu `6060_2` | 65535, 13229215, 16777215 | Uzavřená nabídka (9501436), u posledních dvou barev také navýšení (13229215) | `TABDATA_25000_32` |
| Služby `25000_1` | 65535, 13229215 | Uzavřená nabídka, u 13229215 také navýšení. Přípustné jsou i volné služby s oběma klíči rodiče 0 | `TABDATA_25000_31` |

- Funkce vracejí `DL_SRC_CPCR`, `DL_SRC_CR`, `DL_FROM_CPCR` a `DL_FROM_CR`. Klient je uchová odděleně od dočasné identity řádku formuláře. Dokud uživatel neuloží hlavičku, zdrojový řádek se nemění.
- Po získání klíčů hlavičky předá klient vybrané řádky obou podtabulek společně do `ATP_DL_MoveAll`. Parametry jsou `TABLE_CPCR`, `TABLE_CR`, `SRC_KEYS`, `SRC_COUNT` a `LOGGEDUSER_DOMNAME`. Formát výběru je `|CPCR:CR:PARENT_CPCR:PARENT_CR|…|`. Klient vynechá běžný INSERT pro takto označené řádky.
- Funkce kontroluje cílový dodací list, příslušnost ke stejné zakázce, původního rodiče, stav a počet řádků. Při neshodě počtu vrátí 0. Při shodě aktualizuje `PARENT_CPCR`, `PARENT_CR`, `COLOR=16711680`, pořadí v příslušné podtabulce, číslo DL a údaje o změně. Identita `CPCR/CR` i vazba na zakázku `CPCX/CX` zůstávají zachovány.
- `ATP_DL_Post` po uložení přepočte částky a DPH dodacího listu. Původní uzavřená nabídka si ponechá uložené součty. Přesunuté řádky již pod její hlavičkou nejsou. Pro původní obsah ověřte archivovaný výstup nabídky.

### Provozní omezení a diagnostika

- Samotné INI a SQL nestačí. Místní klient podporuje `ATP_MOVE_OK=1`, uchování `ATP_DL_SOURCE` při editaci a přesun při ukládání. Při aktualizaci webu ověřte i čekání na dokončení načítání podtabulek v `LoadRows`. Kolekci podtabulek před `flatMap` převeďte pomocí `Array.from`. Test s běžným polem původní chybu nezachytil.
- Hlavička se ukládá dříve než položky. Po chybě přenosu nejprve obnovte zakázku a zkontrolujte existenci hlavičky a rodiče řádků. Opakované založení může vytvořit další hlavičku. Místní klient omezuje `SRC_KEYS` na 1 500 znaků. Souběžné ukládání dvěma uživateli nebylo ověřeno.
- CP6 používá pro začátek nájmu termín dodávky z `25000_24`. Místní web při přesunu nájmu bere `NOTE.STARTDATE` a datum konce z dodatku projektu `25000_2`. U služeb zachovává uložená data. Při chybějícím termínu se v náhledu objevilo 30. 12. 1899. DPH hlavičky ověřte po uložení, v náhledu může zůstat nulová.

### Ověřené scénáře

| Test v zrcadle ATP | Výsledek |
|---|---|
| P26 0171, dvě dodávky nájmu | První doklad převzal VE4, TTK125 a OST5. Druhý převzal druhý VE4, druhý TTK125 a OST10. Všech šest původních klíčů zůstalo zachováno. Nájem 29 680 + 35 840 = 65 520 Kč. |
| P26 0169, společná dodávka a následně jen služby | Doklad -3 převzal osm řádků nájmu a služby P1, P5 a P12 za 8 200 Kč. Po odebrání P4 a D2 před uložením je doklad -4 načetl jako jediné dvě služby za 5 280 Kč. Další návrh měl obě karty prázdné a byl zrušen. |
| Kontrola proti nabídce P26 0169 | Včetně dřívějšího dokladu -2 za 3 550 Kč odpovídají služby nabídce přesně 17 030 Kč bez DPH. Kontrola původních klíčů, cen a množství potvrdila, že nevznikly kopie. |

U starších testů s kopírováním bylo nutné po záloze ručně spárovat čtyři kopie služeb s originály. Nová funkce staré duplicity automaticky neopravuje. Samotná shoda katalogového čísla k takové opravě nestačí.

## WEB Uzavřít a Průběžka v ATP

**Uzavřít** ukončí práci s jedním dodacím listem (DL). **Průběžka** přesune dodané předměty nájmu na společný otevřený DL a uzavře původní dodáky, na kterých už nezůstal aktivní předmět nájmu. Ani jeden krok sám o sobě neukončuje nájem ani neuvolňuje přístroje.

### Ruční uzavření dodáku

V CP6 nastaví `[ACTION_Uzavřít]` hodnotu `Object[doklad].COLOR=15251357` a příkazem `Program=OK` uloží a zavře formulář. V místním CONTACT Web je v `TABSET.BASE_SET` tabulky Doklady zakázky (`ID=4`, `1620_2`) tato sekce

```ini
[ACTION_WEB Uzavřít]
LoadFields=ATP_UZAVRIT_DL_V1
```

V `TABDEF.BASE_SET` pole Typ dokladu (`1620_6`) patří do stávající sekce `[ACTIONS]` řádek

```ini
ColorActions_16711680=WEB Storno,WEB Uzavřít
```

`ATP_UZAVRIT_DL_V1` je značka pro místní úpravu webového klienta. Při přenosu konfigurace nebo aktualizaci klienta ověřte i její obsluhu. U uloženého otevřeného DL změní klient barvu z `16711680` (`#0000FF`) na `15251357` (`#9DB7E8`) a spustí běžné uložení formuláře včetně kontrol. Pokud uložení neproběhne, vrátí ve formuláři původní barvu. Po úspěchu se editor zavře. Při opětovném otevření se již nenabízejí **WEB Uzavřít** ani **WEB Storno**. Původní řádky, jejich vazby a stavy zůstávají zachované.

### Kdy Průběžka uzavře původní doklady

1. `ATP_PR_Hlavicka` připraví nový otevřený DL s `TEXT2='Průběžka'`. Podtabulky načítají `ATP_DL_PRPredmet` a `ATP_DL_PRSluzby`. Už dodané služby zůstávají na původních dokladech.
2. Teprve při uložení ověří `ATP_PR_Move` zakázku, typ hlavičky, počet vybraných řádků a jejich původní rodiče. Před přesunem uloží údaje pro storno. Původním řádkům změní rodiče a číslo DL, období nájmu se tím neprodlužuje.
3. Pokud se přenáší alespoň jeden předmět nájmu, funkce projde **všechny ostatní otevřené DL téže zakázky**. Uzavře i dodák, na kterém zůstaly pouze služby. Dodák se zbývajícím předmětem `6060_2` ve stavu `16711680`, `13229215` nebo `16777215` zůstane otevřený. Samotná nová Průběžka zůstává otevřená. Pouhé načtení návrhu ani přenos samotných služeb uzavření nespouští.
4. V témže atomickém bloku se do `ATP_PR_Closed` uloží dvojice klíčů Průběžky `dp/dr` a každého právě uzavíraného dodáku `op/orr`. Již uzavřené doklady do této evidence nevstupují. Seznam nelze odvodit jen z původu přenesených položek, protože uzavřen mohl být i dodák obsahující pouze služby.

### Finance a storno Průběžky

Původní hlavičky si ponechávají historické částky. Do **Celkem služby** se nadále započítávají otevřené i uzavřené dodáky. **Aktuální nájem** a **Zbývá na zakázce** vycházejí z dodaných řádků, které po přesunu existují stále jen jednou.

U **Celkem s DPH** se od součtu hlaviček odečte původní cena s DPH přesunutých předmětů (`6060_31` z `ATP_ST_D`). Vazbu mezi zdrojem a Průběžkou určuje `ATP_ST_R`. Korekce platí, jen když původní i cílový doklad patří do započítávaných DL zakázky. Tím se zachovají služby původních dodáků a nájem se nezapočte dvakrát. Stejnou korekci musí obsahovat `ATP_WEB_Finance` i přepočet uvnitř `ATP_WEB_Storno`.

Při [stornu Průběžky](#web-storno-v-atp) se nejprve ověří návaznosti položek a stav všech dokladů v `ATP_PR_Closed`. Pokud některý chybí nebo už není uzavřeným DL téže zakázky, funkce vrátí `-3`. Při úspěchu znovu otevře jen evidované dodáky, obnoví původní vazby a hodnoty řádků, označí Průběžku jako Storno a přepočítá finance. Dříve ručně uzavřený dodák zůstane uzavřený.

### Ověření na zrcadle 30. 12. 2026

| Zkouška | Ověřený výsledek |
|---|---|
| Ruční uzavření v prohlížeči | Dvě služby za 5 280 Kč bez DPH zůstaly dodané na stejném dokladu. Všech šest porovnávaných údajů ve Financích zůstalo beze změny. |
| Uložení Průběžky v prohlížeči | Osm původních řádků přešlo na jedinou otevřenou Průběžku. Dva otevřené dodáky se uzavřely, třetí byl uzavřený už předem. |
| Kontrola součtů | Průběžka obsahovala nájem za 103 824 Kč s DPH. Na zakázce zůstalo celkem 122 897,60 Kč s DPH, služby 17 030 Kč a aktuální i zbývající nájem 92 700 Kč. |
| Storno na oddělené databázové kopii | Obnovily se původní vazby a stavy všech osmi řádků, otevřely se přesně dva dodáky a všech šest kontrolovaných finančních údajů odpovídalo výchozímu stavu. |

Ruční uzavření bylo testováno pod správcem. Zámek editace pro běžného uživatele a storno Průběžky přímo v prohlížeči zbývá ověřit.

## Tisk dodacího listu v CONTACT Web

Na zrcadle ATP ověřeno 29. 12. 2026. V **Dokladech zakázky** otevřete uložený dodací list, zvolte **Tisk → Dodací list** a vyčkejte na hlášení „Dodací list PDF - Dokument byl vygenerován“. PDF se uloží do dodatku **Dodací list PDF** (`25000_30`) dané hlavičky. Převod se spouští volbou tisku, nikoli samotným uložením akce WEB Dodák.

### Nastavení tisku a přílohy

Webová šablona `ATP-Dodaci-list.docx` vychází z původní `ATP-Dodací list.dot` z CP6. Patří do `Web/assets/templates` na serveru. Následující výřezy patří do tří různých záznamů pro `ID=4`, `CPCT=1620`, `CT=2`. Při doplnění zachovejte ostatní klíče, zejména tisk Nabídky.

**1. TABSET.BASE_SET — Doklady zakázky**

```ini
[DOCUMENT]
WEB_PRINT_ToPDF_Dodací list=ATP-Dodaci-list.docx
```

**2. TABDEF.BASE_SET — Typ dokladu `1620_6`**

```ini
[PRINT_TEMPLATES_CONDITIONS]
Dodací list=#0000FF,#9DB7E8
```

Barvy odpovídají otevřenému (16711680) a uzavřenému (15251357) dodacímu listu. Podmínka nabídky tisku je oddělená od podmínky zobrazení pole přílohy v editoru. Pole `25000_30` zůstalo v editoru viditelné jen pro otevřený dodací list. **Tisk uzavřeného dodacího listu je nastavený, prakticky zatím neověřený.**

**3. TABDEF.BASE_SET — Dodací list PDF `25000_30`**

```ini
[DOCUMENT]
WebTemplates=Dodací list
Templates=25000_3
ExportDir=ATP-Dodaci-listy
ExportFile=[Číslo dokladu] - Dodací list
Extension=pdf
CreateLink=0
SaveTabFiles=1
```

Název **Dodací list** musí souhlasit ve všech třech záznamech. `Templates=25000_3` zachovává vazbu pro CP6. Nastavení exportu je sdílené s CP6. Před nasazením zálohujte původní hodnoty a ověřte cesty pro oba klienty. Na zrcadle používá ServerIS k převodu LibreOffice a soubory ukládá do `C:\ATP-Dodaci-listy`. Ověřte instalaci LibreOffice, existenci složky a práva účtu služby k zápisu. Jednoduchá cesta a název podle čísla dokladu fungují i při nevyplněném odběrateli.

### Značky DOCX a podpisové sloupce

Číslo dokladu v titulku i záhlaví používá `<!--IDENT-->`, číslo zakázky `<!--SUBJEKT.IDENT-->` a termín předání `<!--TABDATA_25000_24-->`. Údaje odběratele se čtou z `SUBJEKT.CUSTOMER`, místo zápůjčky z názvu a dodatků zakázky. Před tiskem zkontrolujte odběratele, kontakt a termín.

Obě tabulky vytváří web dynamicky. Značku `TABLE` vložte do vlastního odstavce a příslušné značky `COLUMN` do následujícího odstavce. `V4` zapíná šedé záhlaví a mřížku. V ověřeném sestavení určuje šířku přípona `_w` s číslem. Řádky se načítají podle rodičovských klíčů konkrétního dokladu, v pořadí `PORADI`, bez filtru barvy položky. To je důležité u částečných dodávek.

**Předmět nájmu**

```text
<!--TABLE_6060_2_V4-->
<!--COLUMN_6060_2_DATE1_w115--> <!--COLUMN_6060_2_IDENT_w88--> <!--COLUMN_6060_2_TEXT1_w270--> <!--COLUMN_6060_2_NUMBER2_w70--> <!--COLUMN_6060_2_SUBJEKT1_w113--> <!--COLUMN_6060_2_DL_PREDANO_w135--> <!--COLUMN_6060_2_DL_DATUM_w117--> <!--COLUMN_6060_2_DL_VRACENO_w138-->
```

**Služby**

```text
<!--TABLE_25000_1_V4-->
<!--COLUMN_25000_1_DATE1_w125--> <!--COLUMN_25000_1_IDENT_w100--> <!--COLUMN_25000_1_TEXT2_w455--> <!--COLUMN_25000_1_NUMBER2_w85--> <!--COLUMN_25000_1_TABDATA_25000_16_w110--> <!--COLUMN_25000_1_DL_POTVRZENI_w171-->
```

| Tiskové pole | Účel na papíře |
|---|---|
| `DL_PREDANO` | Potvrzení dodání konkrétního předmětu |
| `DL_DATUM` | Ručně vyplněné datum vrácení |
| `DL_VRACENO` | Potvrzení vrácení konkrétního předmětu |
| `DL_POTVRZENI` | Potvrzení provedení služby |

**Podpisové sloupce vyžadují místní rozšíření tiskového modulu.** Jde o prázdné buňky pro ruční vyplnění, bez zápisu do databáze. Samotné přenesení DOCX a INI na jinou instalaci nestačí. Rozšíření v `printToDocx` se aktivuje pro hlavičku `1620_2`, pokud daná tabulka obsahuje `DL_PREDANO` nebo `DL_POTVRZENI`. Používá kopii definic sloupců s tiskovými názvy v `ExportName`, ponechává prostor pro podpis, opakuje záhlaví a omezuje dělení řádků mezi stránky. Při chybějícím `DATE1` nebo hodnotě 30. 12. 1899 použije termín dodávky z hlavičky. Pokud chybí i ten, zůstane datum prázdné.

Při aktualizaci klienta přeneste úpravu do nové verze a zopakujte tisk. V místním projektu ATP jsou podklady `dodak-sablona.py`, `dodak-tisk.cjs`, `dodak-tisk.sql` a záloha `output/zalohy/dodak-tisk-261229`. Zálohy nastavení v zrcadle mají názvy `ATP_DLTiskS29` a `ATP_DLTiskD29`.

### Ověření výstupu v prohlížeči a ATP

- **P26 0171-3** obsahoval tři řádky nájmu a tři služby. Výtisk zachoval prázdná místa pro potvrzení a nevyplněná data.
- **26-0002-2** obsahoval dva kusy EK2000 a službu D1. Datum 22. 12. 2026 se vytisklo u přístroje, služby i předání.
- Obě PDF se vešla na jednu A4. V `TABFILES` byla ověřena vazba přes `CPCR/CR` hlavičky a `CPCM=25000`, `CM=30`. Příloha Nabídky zůstala v `25000_29`. Při kontrole ověřte i samotný soubor na disku a jeho obsah.

## WEB Vratka v ATP

Ověřeno na místním zrcadle ATP v prohlížeči a v databázi. Jde o běžnou **Vratku**. Samostatná akce CP6 **Vratka P** pracuje s položkami označenými technikem (12566463). U těch musí zůstat skutečný den převzetí technikem, i když kancelář vystaví doklad později.

### Částečné vrácení předmětů nájmu

1. V **Nájemních zakázkách → Doklady zakázky** založte přes **+** nový doklad typu **Nájem** (394758) a zvolte **WEB Vratka**.
2. Zkontrolujte **Termín dodávky** (`25000_24`). Na běžné vratce znamená den vrácení. Předvyplní se dnešní datum.
3. Na kartě **Předmět nájmu** ponechte jen skutečně vrácené kusy. U stejného typu stroje je rozlišujte podle evidenčního čísla. Ze **Služeb** odeberte vše, co se nyní nedodává.
4. Uložte doklad. Až při uložení se přesunou vybrané původní řádky. Odebrání z rozpracovaného výběru ponechá řádek u původního dokladu. Při další vratce se znovu nabídnou dosud dodané předměty.
5. Ověřte datum konce, počet dnů, součty a karty vrácených přístrojů.

Částečné vrácení funguje po **celých řádcích**. Rozdělení množství jednoho řádku není implementováno. V CP6 je sice definována akce `Vratka-AfterPost`, ale v kontrolovaném nastavení není přiřazena ke stavu Vratka. Načtené řádky slouží k výběru. Přesun vychází z uložených hodnot původního řádku. Odečty, ceny a množství upravujte samostatně na položce.

### Načtení a přesun původních řádků

V `TABSET.BASE_SET` tabulky `1620_2` je akce dostupná přes `ColorActions_394758`. Výřez nastavení pro načtení hlavičky a obou podtabulek

```ini
[ACTION_WEB Vratka]
LoadFields=ATP_VR_Hlavicka
LoadRows=6060_2;ATP_DL_VRPredmet;OnlyEmpty
LoadRows=25000_1;ATP_DL_VRSluzby;OnlyEmpty
```

| Podtabulka | Co se načítá ze stejné zakázky | Co se změní při uložení |
|---|---|---|
| Předmět nájmu `6060_2` | Všechny dodané řádky (16711680) napříč dodacími listy | Rodič přejde na vratku, stav na vráceno (8421504), `DATE2` na termín vrácení. Zůstává `DATE1` i původní číslo DL `25000_32`. |
| Služby `25000_1` | Nabídka (65535) a navýšení (13229215) | Rodič přejde na vratku, stav na dodáno (16711680). Doplní se datum dodání a číslo vratky do `25000_31`. |

Samotné `OnlyEmpty` brání opětovnému načtení do neprázdné podtabulky. Přesun zajišťuje místní úprava klienta, která rozpozná `ATP_DL_SOURCE` s předponou `VR@` a předá vybrané klíče funkci `ATP_VR_Move`. Ta před zápisem ověří příslušnost k zakázce a stav řádků. Zachová `CPCR/CR` a změní `PARENT_CPCR/PARENT_CR`. Při testu dávky s již vráceným a dosud dodaným řádkem vrátila 0 bez přesunu. Po aktualizaci klienta ověřte i [WEB Dodák](#web-dodák-v-atp).

### Uvolnění přístrojů a výpočet spotřeby

- U vybraného přístroje se kontroluje vazba na zákazníka a existence jiného aktivního dodaného řádku. Pokud přístroj není dál dodán a zákazník odpovídá nebo je karta už volná, nastaví se ikona 43 a vyčistí se vazba `ID1/CPCX1/CX1`. Karty vynechaných kusů se nemění. Při nesouladu karty a řádku zkontrolujte obě evidence.
- V `WEB_AfterPost` hlavičky i obou podtabulek následuje po `ATP_DL_Post` funkce `ATP_VR_Post` a poté `ATP_WEB_Finance`. Dny zahrnují začátek i konec nájmu. Konečné ceny a DPH ověřte po uložení. Do **Celkem vratky** (`6060_58`) vstupuje `NUMBER2` bez DPH.
- **Spotřeba** v hlavičce (`251_13`) sčítá hodnoty `251_11` pouze u položek s vyplněným koncovým stavem `251_10`. Chybějící řádek, NULL, prázdný text i samotné mezery se vynechají. Výslovně zadaná **0 je platný odečet**. Filtr nemění uloženou hodnotu na položce. Při chybějícím odečtu proto může položka stále ukazovat zápornou hodnotu, která do součtu nevstoupí.

### Ověření částečné vratky v ATP

Na zakázce **P26 0168** se 29. 12. 2026 uložila vratka **P26 0168-3**. Ze čtyř předmětů se vrátily VE4 č. 852 a OST5, ze služeb se dodala D1. Přibyla pouze hlavička. Přístroj č. 852 se uvolnil, č. 603 zůstal přiřazený. Karta č. 777 byla volná již před testem navzdory dodanému řádku a zůstala beze změny.

Nájem činil 18 500 Kč, služby 400 Kč, DPH 3 969 Kč a celkem s DPH 22 869 Kč. VE4 č. 852 měl počáteční stav 164 bez koncového odečtu. Po přepočtu klesla spotřeba hlavičky z −180,4 na 0 kWh beze změny cen. Na dočasných datech prošel vyplněný i nulový odečet, chybějící a prázdný se vynechaly.

Další vratka nabídla pouze VE4 č. 603, TTK125 č. 777 a služby P1, P12 a P4. Druhý doklad byl po kontrole výběru zrušen.

## Tisk vratného listu v CONTACT Web

V **Dokladech zakázky** otevřete uloženou vratku a zvolte **Tisk → Vratka**. ServerIS převede sestavu přes LibreOffice do PDF a přiřadí ji k hlavičce stejného dokladu. Soubor najdete na kartě **Přílohy → Vratka PDF** (`25000_42`). Převod spouští volba tisku. Samotné uložení akce [WEB Vratka](#web-vratka-v-atp) PDF nevytváří.

### Šablona a podpisové sloupce

Šablona `ATP-Vratny-list.docx` vychází z `ATP-Vratný list.dot` z CP6. Vložte ji do `Web/assets/templates` na serveru. Číslo vratky v titulku a záhlaví používá `<!--IDENT-->`, číslo zakázky `<!--SUBJEKT.IDENT-->` a poznámka `<!--TEXT2-->`. Údaje odběratele se načítají ze `SUBJEKT.CUSTOMER`. Nevyplněné údaje o kontaktu, telefonu a objednávce zůstávají prázdné.

Obě tabulky vybírají položky podle vazby na konkrétní vratku bez filtru barvy. Předměty mají stav vráceno, služby dodáno. Při částečném vrácení se tak vytisknou jen řádky přesunuté na tuto vratku. Datum vrácení je **Datum do** (`DATE2`) jednotlivého předmětu. U služby se používá **Datum dodání** (`DATE1`).

Do DOCX patří značka `TABLE` do vlastního odstavce a všechny odpovídající značky `COLUMN` do následujícího skrytého odstavce. Verze `V4` zobrazuje šedé záhlaví a mřížku. Níže jsou přesné značky včetně šířek z ověřené šablony.

**Vrácení**

```html
<!--TABLE_6060_2_V4-->
<!--COLUMN_6060_2_DATE2_w144--> <!--COLUMN_6060_2_IDENT_w107--> <!--COLUMN_6060_2_TEXT1_w365--> <!--COLUMN_6060_2_NUMBER2_w85--> <!--COLUMN_6060_2_SUBJEKT1_w135--> <!--COLUMN_6060_2_DL_VRACENO_w210-->
```

**Služby**

```html
<!--TABLE_25000_1_V4-->
<!--COLUMN_25000_1_DATE1_w144--> <!--COLUMN_25000_1_IDENT_w107--> <!--COLUMN_25000_1_TEXT2_w500--> <!--COLUMN_25000_1_NUMBER2_w85--> <!--COLUMN_25000_1_VR_POTVRZENI_w210-->
```

`DL_VRACENO` (**Potvrzení vrácení**) a `VR_POTVRZENI` (**Potvrzení služby**) jsou prázdné tiskové sloupce pro ruční podpis u každého řádku. Nevytvářejí pole v ATP. Místní úprava tiskového modulu rozpoznává obě značky, nastavuje popisek **Datum vrácení**, opakování záhlaví a minimální výšku řádků pro podpis. Při přechodu na novou verzi klienta ověřte podporu obou značek i [tisk dodacího listu](#tisk-dodacího-listu-v-contact-web). Samotná kopie DOCX tuto podporu nezajistí.

### Automatické uložení do Vratka PDF

V profilu ATP jde o tři samostatné záznamy pro `ID=4`, `CPCT=1620`, `CT=2`. Před změnou zálohujte původní hodnoty. Do stávajících sekcí doplňte příslušné klíče a zachovejte tisk Nabídky i Dodacího listu. Název `Vratka` musí souhlasit ve všech třech záznamech.

**1. TABSET.BASE_SET — Doklady zakázky**

```ini
[DOCUMENT]
WEB_PRINT_ToPDF_Vratka=ATP-Vratny-list.docx
```

**2. TABDEF.BASE_SET — Typ dokladu `1620_6`**

```ini
[PRINT_TEMPLATES_CONDITIONS]
Vratka=#808080,#BFBFBF
```

**3. TABDEF.BASE_SET — Vratka PDF `25000_42`**

```ini
[DOCUMENT]
WebTemplates=Vratka
Templates=25000_6
ExportDir=ATP-Vratky
ExportFile=[Číslo dokladu] - Vratný list
Extension=pdf
CreateLink=0
SaveTabFiles=1
```

`Templates=25000_6` zachovává vazbu na šablonu CP6. Nastavení exportu je společné s CP6. Na zrcadle se PDF ukládá do `C:\ATP-Vratky`. Před přenosem ověřte cílovou složku pro oba klienty, oprávnění služby k zápisu a dostupnost LibreOffice. Při diagnostice zkontrolujte soubor na disku i vazbu v `TABFILES` podle `CPCR/CR` hlavičky a `CPCM=25000, CM=42`.

### Ověření tisku částečné vratky

Dne 29. 12. 2026 byl na zrcadle ATP v prohlížeči vytištěn doklad **P26 0168-3** (`16990/218`). Jednostránkové PDF obsahovalo VE4 č. 852, OST5 a službu D1. Oba předměty měly datum vrácení 29. 12. 2026. Dosud dodané kusy č. 603 a 777 se nevytiskly. V obou tabulkách zůstalo místo pro podpis. Soubor `P26 0168-3 - Vratný list.pdf` byl ověřen v kartě Přílohy, v `TABFILES` i vizuální kontrolou PDF.

**Rozsah testu.** Tisk je nastaven pro otevřenou (8421504) i uzavřenou (12566463) vratku. V prohlížeči byla ověřena otevřená vratka. Původní podmínka zobrazení pole `25000_42` v editoru platí pouze pro otevřenou vratku.

## WEB Účtování v ATP

V **Nájemních zakázkách → Doklady zakázky** založte přes **+** nový doklad typu **Nájem** (394758). Pokud chcete účtovat k jinému dni, vyplňte na kartě **Faktura** pole **Vyúčtování do** před spuštěním akce. Zvolte **WEB Účtování**, zkontrolujte období, předměty a služby, vyplňte povinné **Číslo faktury** a uložte. Vznikne doklad **Vyúčtování** (13627352).

### Výběr položek

- **Předmět nájmu** (`6060_2`) zahrnuje pouze stav **dodán** (16711680) na dané zakázce s platným začátkem nejpozději k účtovanému dni. Načítá i pokračování bez rodiče. Již vrácené kusy zůstávají na vratce pro **Soupis prací**.
- **Služby** (`25000_1`) zahrnují pouze **nabídku** (65535) a **navýšení** (13229215). CP6 předává do výběru také stav **smazaný** (10658279). Web ho záměrně vynechává. Vybraná služba se přesune pod vyúčtování, dostane stav **dodáno** (16711680), číslo dokladu do `25000_31` a datum služby podle termínu dodávky. Další účtování ji znovu nenabídne.

### Průběžné vyúčtování a zbývající dny

Počítejte každý kus samostatně. **Začátek** je `DATE1` položky. **Konec** je její původní `DATE2`, při chybějící hodnotě se při uložení použije **Konec nájmu** z hlavičky (`1620_11`). Hlavička přebírá datum konce ze zakázky (`ADD_25000_2`). **Mez** je **Vyúčtování do** (`25000_4`). Bez ruční volby se použije dnešek, nejvýše však datum konce zakázky, pokud je vyplněné.

Pro platné období se začátkem nejpozději k mezi platí následující výpočet v kalendářních dnech.

| Výsledek | Výpočet |
|---|---|
| Poslední účtovaný den | `min(konec, mez)` |
| Účtované dny | `poslední účtovaný den − začátek + 1` |
| Zbývající dny | `max(0, konec − mez)` |
| Pokračování při kladném zbytku | od `mez + 1 den` do původního konce včetně |

Při uložení se původní řádek přesune pod vyúčtování se stejným `CPCR/CR`. Dostane konec účtovaného úseku a stav **vrácen** (8421504). Jde o uzavření účtovaného úseku. Akce neuvolňuje kartu přístroje. Stav **vyúčtován** (6869368) přiřazuje v CP6 až akce **Soupis**.

Pokud zbývají dny, vznikne právě jeden nový řádek **dodán** s `PARENT_CPCR=0` a `PARENT_CR=0`. Zachová vazbu na přístroj, číslo původního DL (`25000_32`), množství a sazbu. Dny, cenu a DPH dostane jen za zbývající období. Při shodě meze s koncem nebo při pozdější mezi další řádek nevzniká. Součet dní obou úseků musí odpovídat délce původního období včetně obou krajních dní.

**Rozdíl proti CP6.** Původní `Ucto-AfterPost` odečítá novou hodnotu dní od staré (`25_1`) a začátek pokračování nastavuje přímo na mez. Staré záznamy mohou mít uložené dny bez započtení jednoho krajního dne. Web počítá z dat. Odečtení od historického počtu dní by mohlo jeden den ubrat a opakování meze by jeden den započítalo dvakrát.

### Nasazení a kontrola zápisu

V `TABDEF` typu dokladu `1620_6` je v `ColorActions_394758` položka `WEB Účtování`. V `TABSET.BASE_SET` hlavičky `1620_2` je nastaveno

```ini
[ACTION_WEB Účtování]
LoadFields=ATP_UCT_Hlavicka
LoadRows=6060_2;ATP_DL_UCTPredmet;OnlyEmpty
LoadRows=25000_1;ATP_DL_UCTSluzby;OnlyEmpty
```

Místní úprava klienta předává funkci pro předměty den jako `UCT_DEN` a označuje zdrojové klíče v `ATP_DL_SOURCE` předponou `UC@`. Při uložení volá `ATP_UCT_Move`, která kontroluje zakázku, stav, původního rodiče a počet vybraných řádků. V tomto kroku se nájem rozdělí. Opakované přepočítání hlavičky samo pokračování nezakládá. V `WEB_AfterPost` hlavičky a obou podtabulek běží `ATP_UCT_Post` po `ATP_VR_Post` a před `ATP_WEB_Finance`. Výsledné součty a DPH ověřte po uložení.

Pokud se uloží pouze hlavička a web nepotvrdí přenos, zkontrolujte nejprve její položky a hodnotu `TABDATA` pro `25000_4`. ATP očekává číselné pořadí dne, například `46386` pro 30. 12. 2026. Dlouhý text data s časovým pásmem při prvním pokusu zabránil přesunu. Po opravě formátu proběhl zápis úspěšně. Při aktualizaci klienta ověřte převod data i obsluhu `UC@`.

### Ověřeno na zrcadle ATP 30. 12. 2026

| Doklad | Výsledek v prohlížeči a ATP |
|---|---|
| **P26 0173-3** | TTK125 a TFV30, sazby 290 a 390 Kč za den. Od 15. do 30. 12. včetně připadlo na každý kus 16 dní. Nájem 10 880 Kč, DPH 2 284,80 Kč, celkem 13 164,80 Kč. |
| **Pokračování P26 0173** | Oba kusy od 31. 12. 2026 do 5. 1. 2027, každý 6 dní. Zbývá 1 740 + 2 340 = 4 080 Kč. Zachována vazba na DL P26 0173-2. Při stejné mezi se znovu nenabídl žádný kus. Náhled do 5. 1. nabídl jen obě pokračování a byl zrušen bez uložení. |
| **P26 0168-4** | K 23. 12. skončily oba dodané řádky bez pokračování. Nájem 7 840 Kč, služby P1, P12 a P4 za 2 740 Kč, DPH 2 221,80 Kč, celkem 12 801,80 Kč. Na vratce P26 0168-3 zůstaly oba dříve vrácené kusy i služba D1. |

U P26 0173 původní CP6 evidoval 21 dní. Kontrolní součet webu je **16 + 6 = 22 dní** na kus a **14 960 Kč** bez DPH za oba kusy. Vynechání smazané služby a zahrnutí navýšení bylo samostatně ověřeno na kopii dat.

## WEB Soupis prací v ATP

V **Nájemních zakázkách → Doklady zakázky** založte přes **+** nový doklad typu **Nájem** (394758). Zvolte **WEB Soupis prací**, zkontrolujte obě podtabulky a na kartě **Faktura** vyplňte povinné **Číslo faktury**. Po uložení zkontrolujte součty včetně DPH a na kartě zakázky hodnotu **Finance → Celkem soupis prací**.

### Co se do soupisu načte

Výběr probíhá za celou zakázku podle `CPCX/CX`. **Zahrnuje i dosud nevyúčtované dodané služby přímo z dodacích listů.** Součet vratky a vyúčtování proto nemusí pokrýt celý soupis.

| Podtabulka | Výběr podle CP6 | Stav po uložení |
|---|---|---|
| Předmět nájmu `6060_2` | `LoadPol-předměty-dodak` dostane stav vrácen (8421504). Dotaz připouští i navýšení (13229215) a kód 16777215 bez pojmenování v číselníku předmětů. | Vyúčtován (6869368) |
| Služby `25000_1` | `LoadPol-nákladyF` vybírá pouze stav dodáno (16711680). | Vyúčtované (6869368) |

Web vynechá řádky, které již patří pod soupis, i kdyby jim historicky zůstal původní stav. U průběžného [Účtování](#web-účtování-v-atp) se zahrne ukončený úsek. Pokračování ve stavu dodán zůstává v nájmu.

### Nastavení a přesun při uložení

V `TABDEF` pole Typ dokladu `1620_6` je v `ColorActions_394758` přidána volba `WEB Soupis prací`. Hlavička i vybrané řádky používají barvu `6869368` (`#78D168`). Barva je doplněna do filtrů `Sum` polí Celkem nájem (`1620_12`) a Celkem služby (`25000_22`). V `TABSET.BASE_SET` tabulky `1620_2` je tato sekce

```ini
[ACTION_WEB Soupis prací]
LoadFields=ATP_SP_Hlavicka
LoadRows=6060_2;ATP_DL_SPPredmet;OnlyEmpty
LoadRows=25000_1;ATP_DL_SPSluzby;OnlyEmpty
```

`ATP_SP_Hlavicka` načte typ, číslo dokladu, datum a provozovnu pro nový soupis. `OnlyEmpty` chrání neprázdnou podtabulku před dalším načtením. Místní úprava klienta označuje původní řádky v `ATP_DL_SOURCE` předponou `SP@`. Při aktualizaci klienta ověřte, že při uložení volá `ATP_SP_Move` a vynechá běžné vkládání kopií.

`ATP_SP_Move` ověří zakázku, typ hlavičky, stav položek, původního rodiče a počet vybraných řádků. Před přesunem zapíše původní vazby. U položek zachová `CPCR/CR`, nastaví `PARENT_CPCR/PARENT_CR` na hlavičku soupisu, změní stav a přidělí pořadí v každé podtabulce. Termíny, odkazy na přístroje a původní čísla DL zůstávají zachované. Po přesunu už tyto řádky nejsou v podtabulkách zdrojových dokladů.

### Evidence původu v ATP_SP_Puvod

| Pole | Význam |
|---|---|
| `docp, docr` | `CPCR, CR` hlavičky nového soupisu |
| `srcp, srcr` | Původní a stále platné `CPCR, CR` přesunuté položky |
| `oldp, oldr` | Předchozí `PARENT_CPCR, PARENT_CR` položky |
| `oldcolor, oldord` | Stav a pořadí položky před přesunem |

Primární klíč tvoří `docp, docr, srcp, srcr`. Tabulka slouží ke kontrole původu a jako podklad pro případnou opravu. Pro obnovení vazeb a částek je potřeba také [evidence webového storna](#web-storno-v-atp).

Kontrolní dotaz pro soupis `16990/224` seskupí přesunuté položky podle původního dokladu a podtabulky. Při kontrole jiného soupisu změňte oba klíče hlavičky.

```sql
SELECT h.IDENT, r.CPCT, r.CT, r.COLOR, COUNT(*) AS pocet
FROM ATP_SP_Puvod p
JOIN TABROW r ON r.CPCR=p.srcp AND r.CR=p.srcr
LEFT JOIN TABROW h ON h.CPCR=p.oldp AND h.CR=p.oldr
WHERE p.docp=16990 AND p.docr=224
  AND r.PARENT_CPCR=p.docp AND r.PARENT_CR=p.docr
GROUP BY h.IDENT, r.CPCT, r.CT, r.COLOR;
```

### Přepočet a ověření na P26 0168

`ATP_SP_Post` přepočte ceny a DPH u soupisu s vazbami v `ATP_SP_Puvod`. Poté `ATP_WEB_Finance` sečte za celou zakázku `NUMBER2` z hlaviček typu 6869368 a uloží výsledek bez DPH do `26001_12`. Při kontrole porovnávejte tento dodatek se součtem všech soupisů zakázky.

Dne 30. 12. 2026 byl v prohlížeči na zrcadle ATP uložen **P26 0168-5** s testovacím číslem faktury `TEST-SP-0168-5`.

| Zdroj | Předměty | Služby | Bez DPH |
|---|---:|---:|---:|
| Dodací list P26 0168-2 | 0 | 8 | 5 260 Kč |
| Vratka P26 0168-3 | 2 | 1 | 18 900 Kč |
| Vyúčtování P26 0168-4 | 2 | 3 | 10 580 Kč |
| **Součet** | **4** | **12** | **34 740 Kč** |

Nájem činil 26 340 Kč, služby 8 400 Kč, DPH 7 295,40 Kč a celkem s DPH 42 035,40 Kč. Na kartě zakázky se do `26001_12` zapsalo **34 740 Kč**. Počet řádků zakázky v `TABROW` vzrostl z 20 na 21 pouze o hlavičku. Všech 16 původních položek mělo stav 6869368 a dohledatelný zdroj. Další návrh P26 0168-6 měl obě podtabulky prázdné a byl zrušen bez uložení.

## WEB Storno v ATP

**Doklady se stornují od posledního navazujícího dokladu.** Pokud už položky Vratky převzal Soupis prací, nejdřív stornujte Soupis, potom Vratku. Otevřete uložený doklad, zvolte **WEB Storno**, zkontrolujte číslo dokladu a potvrďte storno. Neuložené změny ve formuláři se zahodí. Po úspěchu zvolte **Obnovit zakázku**. Tlačítko **Zrušit** pouze ukončí editaci.

### Zapojení v místním webu

V CP6 akce `Storno` nastaví hlavičce `COLOR=2431681`. Následné akce `SmazatPol-AfterPost` a `SmazatVed-AfterPost` označují jako smazané i vybrané řádky zakázky bez rodiče. Web tento hromadný postup nepřebírá. Vazba `0/0` může být původním stavem služby nebo pokračováním nájmu.

V `TABSET.BASE_SET` tabulky Doklady zakázky (`4/1620_2`) je zápis

```ini
[ACTION_WEB Storno]
LoadFields=ATP_STORNO_V1
```

**Samotné INI nestačí.** Značku `ATP_STORNO_V1` zachytí místní úprava klienta při provedení akce. Po potvrzení volá `ATP_WEB_Storno` s klíči dokladu a zakázky, očekávanou barvou a identitou přihlášeného uživatele. Při aktualizaci webu ověřte, že klient značku stále obsluhuje. V `TABDEF.BASE_SET` pole Typ dokladu (`1620_6`) určují dostupnost akce hodnoty `ColorActions_…` pro Nabídku (65535), Dodací list včetně Průběžky (16711680), Vratku včetně Vratky P (8421504), Vyúčtování (13627352) a Soupis prací (6869368).

### Co uchovat před přesunem

Funkce `ATP_DL_MoveAll`, `ATP_PR_Move`, `ATP_VR_Move`, `ATP_VP_Move`, `ATP_UCT_Move` a `ATP_SP_Move` zaznamenají po kontrole počtu vybraných řádků jejich stav před změnou. Klíčem cílového dokladu je dvojice `dp/dr`, klíčem původní položky `sp/sr`. Obě odpovídají `TABROW.CPCR/CR`. Katalogové číslo není jednoznačným klíčem.

| Tabulka | Účel |
|---|---|
| `ATP_ST_R` | Původní rodič `op/orr`, barva `oc`, pořadí `ord0`, data `d1/d2` a subjekt `ep/er`. Při rozdělení nájmu také klíč nově vzniklého pokračování `np/nr`. |
| `ATP_ST_D` | Původní hodnoty vybraných dodatků z `TABDATA` podle `CPCM/CM`, například dny, částky, DPH a číslo DL. |
| `ATP_ST_E` | Stav přístroje v `NOTE` podle `CPCN/CN`. Uchovává `ICONTYPE`, `ID1` i oba klíče vazby na zákazníka `CPCX1/CX1`. |
| `ATP_PR_Closed` | [Dodáky uzavřené konkrétní Průběžkou](#web-uzavřít-a-průběžka-v-atp). Při stornu se znovu otevřou jen tyto doklady. |
| `ATP_ST_Log` | Původní barva hlavičky, uživatel a čas úspěšného storna. Jedinečný klíč dokladu chrání před opakováním. |

U starších dokladů s přesunutými řádky musí být původ průkazně doložen. U testovaného Soupisu se použila evidence `ATP_SP_Puvod`, pro Vratku také záloha z doby před přesunem. Samotná evidence Soupisu neobsahuje původní hodnoty všech dodatků ani stav stroje. Chybějící údaje nelze spolehlivě odvodit z posledního dodáku.

### Obnova a kontroly

1. Ověřit příslušnost dokladu k zakázce, aktuální barvu a shodu položek s evidencí. Pokud řádek převzal další doklad, původní rodič je stornovaný nebo přístroj mezitím získal jinou vazbu či další aktivní nájem, operaci zastavit.
2. V jednom bloku `BEGIN ATOMIC` zapsat protokol a změnit barvu hlavičky na Storno. Hlavička s původními částkami zůstává dohledatelná. U samostatné otevřené Nabídky se vlastní nabídnuté řádky označí jako smazané (10658279).
3. U přesunutých předmětů a služeb měnit přímo původní řádky. Obnovit `PARENT_CPCR/PARENT_CR`, `COLOR`, `PORADI`, `DATE1/DATE2` a evidované dodatky. Nevytvářet kopie. Při stornu Vyúčtování se evidované pokračování označí jako smazané pouze tehdy, je-li stále dodané bez rodiče.
4. U Vratky obnovit stav a zákazníka podle uloženého stavu stroje. Samotné storno Soupisu vrací položky na jejich předchozí doklady a nemění přiřazení přístroje.
5. Ve stejné transakci přepočítat [Finance](#finance-na-kartě-zakázky-v-atp) z aktuálních řádků celé zakázky. Funkce obsahuje výpočty podle `ATP_WEB_Finance`, proto při změně vzorců zkontrolujte obě funkce. Pomocnou tabulku `#fin` vytvořit před vstupem do atomického bloku. U Nabídky se přepočítá také nabídková cena `6060_47`.

Výsledek `1` znamená úspěch. Při odmítnutí rozlišujte změněný nebo nepovolený doklad (`-1`), chybějící či neúplnou evidenci položek (`-2`), konflikt návaznosti nebo stavu řádku (`-3`) a konflikt přístroje (`-4`). Při nejasné odpovědi obnovte zakázku a před dalším pokusem ověřte hlavičku a protokol.

### Ověření na zrcadle 30. 12. 2026

- Databázový test předčasného storna Vratky vrátil `-3`. Položky v té době patřily platnému Soupisu.
- V prohlížeči se po stornu Soupisu za 34 740 Kč obnovily čtyři vrácené předměty a dvanáct dodaných služeb. Původními doklady byly Vratka, Vyúčtování i Dodací list.
- Po stornu Vratky se dva předměty vrátily jako dodané na původní Dodací list. Jedna služba se vrátila do stavu nabídnuto s rodičem `0/0`. U přístroje se obnovila vazba na původního zákazníka. Vyúčtování zůstalo platné.
- Kontrola proti evidenci potvrdila rodiče, stavy, pořadí, termíny a všech 95 porovnávaných hodnot dodatků. U tří řádků dotčených oběma kroky se porovnával stav před Vratkou.
- Na kartě zakázky byly **Aktuální nájem** a **Zbývá na zakázce** shodně 13 390 Kč, **Celkem služby** 5 260 Kč, **Celkem s DPH** 30 867,10 Kč, **Celkem soupis prací** a **Celkem vratky** po 0 Kč.

V prohlížeči byly ověřeny Soupis prací a Vratka. Ostatní typy a rozdělené pokračování nájmu vyžadují samostatnou provozní zkoušku.

## Finance na kartě zakázky v ATP

V místním zrcadle ATP přepočítává `ATP_WEB_Finance` po uložení dokladu nebo položky osm dodatků ve skupině **Finance**. Vychází z výrazů `ADDSET.BASE_SET` v CP6 pro `ID=44`. Při každém spuštění sečte aktuální data celé zakázky. Opakované uložení téhož Dodáku tak částky nezdvojí.

### Pořadí výpočtů

V `TABSET.BASE_SET` je pro **Doklady zakázky** (`1620_2`), **Předmět nájmu** (`6060_2`) a **Služby** (`25000_1`) při `ID=4` nastaveno stejné pořadí funkcí.

```ini
[BASE]
WEB_AfterPost=ATP_NabPost,ATP_DL_Post,ATP_VR_Post,ATP_UCT_Post,ATP_SP_Post,ATP_WEB_Finance
```

Příslušná funkce podle typu dokladu nejprve uloží součty a DPH, například `ATP_DL_Post` pro dodací list nebo `ATP_SP_Post` pro soupis prací. Teprve poté čte `ATP_WEB_Finance` částky z hlaviček a položek. Jde o výpočet po uložení. Při samostatné změně subdodávky nebo měsíčního výkazu se toto zapojení nespouští. Změna se projeví při příštím přepočtu zakázky.

### Vzorce podle CP6

Čísla dodatků odpovídají dvojici `CPCM_CM`. Pro doklady, nájem a subdodávky se vybírají řádky zakázky přes `TABROW.CPCX/CX`. Dodatky řádků v `TABDATA` se připojují přes oba klíče `CPCR/CR`. Prázdný součet má hodnotu nula.

| Dodatek na kartě | Klíč | Co se sčítá |
|---|---|---|
| Aktuální nájem | `26001_11` | Cena bez DPH `TABDATA_6060_26` z předmětů nájmu `6060_2` ve stavu dodán (16711680). |
| Celkem služby | `6060_52` | Celkem služby `TABDATA_25000_22` z hlaviček `1620_2` otevřených i uzavřených dodacích listů (16711680, 15251357). |
| Celkem soupis prací | `26001_12` | Celkem CZK `NUMBER2` z hlaviček `1620_2` typu Soupis prací (6869368). |
| Suma subdodávek | `6060_54` | Cena CZK `NUMBER1` z tabulky Subdodávky `26001_4`. Počet se znovu nenásobí. |
| Hodiny práce z výkazů | `6060_57` | Celkem `NUMBER2` z Měsíčního výkazu `10_2`, `ID=7`. Zakázka je zde v poli Subjekt1, vazba vede přes `CPCX1/CX1`. |
| Celkem vratky | `6060_58` | Celkem CZK `NUMBER2` z otevřených a uzavřených vratek `1620_2` (8421504, 12566463). |
| Celkem s DPH | `25000_10` | Celkem s DPH `TABDATA_25000_35` z otevřených a uzavřených dodacích listů `1620_2` (16711680, 15251357) po odečtení [překryvu s Průběžkou](#finance-a-storno-průběžky). |
| Zbývá na zakázce | `6060_59` | Stejný součet jako Aktuální nájem. Podle CP6 jde o cenu dosud dodaných předmětů bez DPH. Nabídková cena do vzorce nevstupuje. |

**Suma práce** (`6060_55`) zůstává podle dohody beze změny. Výraz CP6 je `[Hodiny práce z výkazů]*[Sazba práce]`. V ATP chybí dodatek Sazba práce. Denní sazba nájmu `251_22` má jiný význam. Funkce hodnotu Sumy práce nezapisuje ani nenuluje.

### Kontroly a uložení výsledků

- Funkce přijímá `TABLE_CPCR`, `TABLE_CR`, `TABLE_CPCX`, `TABLE_CX` a `LOGGEDUSER_DOMNAME`. Ověří blok `NOTE.NOTES_OWNER='02_PROJEKTY'` a příslušnost uloženého řádku k dané zakázce a jedné ze tří zapojených tabulek. Při neshodě vrací `result=0` bez zápisu.
- Výsledky zapisuje společně v `BEGIN ATOMIC` do `ADDITION` s `ID=34` podle `CPCX/CX` a `CPCM/CM`. Aktualizuje jen změněné hodnoty a chybějící dodatky založí. `result=8` znamená osm zpracovaných výpočtů. Počet skutečně změněných záznamů může být menší.
- Částky se zpracovávají v `NUMERIC(18,4)` a do textového pole `VALUE` se zapisují s desetinnou čárkou. Pro nové záznamy používá místní instalace `CPCD=16990` a čítač `SITESET.LASTCD` pro `PROFIL_CP=16990`. Při přenosu do jiné instalace ověřte číslo profilu.

### Ověření přepočtu

Na zakázce **P26 0171** se po uložení existujícího Dodáku `P26 0171-4` ve webu automaticky obnovila otevřená karta. Položky dokladu se při testu neměnily.

| Pole | Před uložením | Po uložení |
|---|---:|---:|
| Aktuální nájem | 0 Kč | 65 520 Kč |
| Celkem služby | 2 750 Kč | 9 150 Kč |
| Celkem s DPH | 3 080 Kč | 83 630,40 Kč |
| Zbývá na zakázce | 0 Kč | 65 520 Kč |

Na **P26 0169** se služby ze tří dodacích listů sečetly na 17 030 Kč, aktuální nájem na 92 700 Kč a celkem s DPH na 122 897,60 Kč. Na **26-0002** proběhl opakovaný přepočet z hlavičky i položky bez zdvojení hodnot.

Na historických datech zakázky `251/51` vyšel soupis prací 273 175 Kč a vratky 290 385 Kč. Tabulky subdodávek a měsíčních výkazů byly v zrcadle prázdné. Tyto dva vzorce byly ověřeny pouze na dočasných testovacích řádcích s výsledky 1 300 Kč a 11,25 hodiny.

## Seznam ACTION

K názvu v tabulce patří předpona `ACTION_`. INSPECTOR pracuje ve formuláři, VIEW nad přehledem, SYS je systémová akce. Webový formulář nabídky zpřístupnil v rozhraní názvy všech 23 akcí včetně SYS. Funkčnost procedur tím není ověřena.

| # | Název | Kontext | Co dělá podle CP6 |
|---:|---|---|---|
| 1 | Soupis | INSPECTOR | Hlavička 6869368. Přes LoadPol-předměty-dodak načte stav 8421504 i dvě další pevné hodnoty. Služby vybere přes LoadPol-nákladyF pro 16711680. Obě skupiny přepne na 6869368 a přepočte. |
| 2 | Dodák | INSPECTOR | Hlavička 16711680. U předmětů doplní č. DL z 1620/9, od z 25000/24 a do z dodatku zakázky 25000/2. U služeb nastaví číslo a datum dodání. |
| 3 | Vratka | INSPECTOR | Hlavička a předměty 8421504. Z dodaných řádků nastaví Datum do na termín dodávky dokladu. Služby dostanou 16711680, číslo a datum. |
| 4 | Měření | INSPECTOR | Nastaví typ 10698588. Samostatný výpočet vlhkosti v této akci není. |
| 5 | Účtování | INSPECTOR | Hlavička 13627352. Dodané předměty přepne na 8421504 a ukončí datem Vyúčtování do (25000/4). Ve výběru služeb je i 10658279. |
| 6 | Navýšení | INSPECTOR | Hlavička 13229215. Dodané předměty ponechá v 16711680 a změní Datum do na Konec nájmu (1620/11). Načte a přepočítá také služby. |
| 7 | Vratka-AfterPost | SYS | Definována. Počítá staré minus nové Dny (25/1), ale seskupuje součet množství 6060/20. Služby používají 25000/14. Zbytky ukládá bez rodiče jako dodané. U stavu Vratka není v přečteném AfterPost přiřazena. |
| 8 | Dodak-AfterPost | SYS | Kladný zbytek množství 6060/20 seskupí přes TEXT2 a IDENT, služby 25000/14 přes TEXT1 a IDENT. Zapíše nové řádky s nulovým rodičem do 65535. |
| 9 | Ucto-AfterPost | SYS | Pro kladný zbytek dnů zakládá dodanou položku bez rodiče s počátkem převzatým z Vyúčtování do. Oproti tomuto zápisu CP6 vyžaduje referenční profil ve webu začátek o den později. |
| 10 | Oprava | INSPECTOR | Načte Depo z ADDITION 25200/1 do 25000/44, nastaví 10698588 jako Měření a načte všechny předměty i náklady zakázky. Ověřit záměr sdíleného kódu. |
| 11 | Storno | INSPECTOR | Nastaví typ 2431681. Zavření formuláře bez zápisu má vlastní ovládací prvek Zrušit. |
| 12 | H.Tisk | VIEW | Vyžaduje označené řádky a volá PrintMulti s parametry 25000_2 a 0. |
| 13 | SmazatPol-AfterPost | SYS | Volá SQL SmazatPol pro předměty. |
| 14 | SmazatVed-AfterPost | SYS | Volá SQL SmazatVed pro služby. |
| 15 | VolnePolNab-AfterPost | SYS | Volá VolnePolNab. Nenalezeno v přiřazení typu dokladu. |
| 16 | VolneVedNab-AfterPost | SYS | Volá VolneVedNab. Nenalezeno v přiřazení typu dokladu. |
| 17 | VolnePolDod-AfterPost | SYS | Volá VolnePolDod pro volné předměty po vratce. |
| 18 | VolneVedDod-AfterPost | SYS | Volá VolneVedDod pro volné služby po vratce. |
| 19 | DenníSazbaAP | SYS | Podle CPCR/CR aktuálního dokladu volá DenniSazba. Přenáší cenu z řádku na přístroj. |
| 20 | Nabídka | INSPECTOR | Nastaví 65535. |
| 21 | Průběžka | INSPECTOR | Hlavička DL 16711680, TEXT2=Průběžka a 251/7=x. Načítá dodané předměty přes rozšířený filtr a služby přes LoadPol-nákladyD. V této akci nepřepisuje číslo zdrojového DL a období jako Dodák. |
| 22 | Vratka P | INSPECTOR | Vybere předměty a služby 12566463. Předměty dá do 8421504, služby do 16711680 s číslem dokladu a pevnou hodnotou sazby 21. |
| 23 | Uzavřít | INSPECTOR | Nastaví 15251357 a volá Program=OK. Jde o zápis a zavření. |

## Události a nabídka podle TABDEF

Pořadí je převzaté z ColorAction. Poslední dva názvy u DL a vratky odkazují na stejně pojmenované akce bloku ZAK. Způsob vyhledání napříč sekcemi musí potvrdit běhový test.

| Typ | Po zápisu v pořadí INI |
|---|---|
| Dodací list 16711680, včetně průběžky podle typu | Dodak-AfterPost → DenníSazbaAP → Nájem → Re-Kalk |
| Vratka 8421504 | VolnePolDod-AfterPost → VolneVedDod-AfterPost → Uvolnění → Re-Kalk |
| Nabídka 65535 | SmazatPol-AfterPost → SmazatVed-AfterPost |
| Storno 2431681 | SmazatPol-AfterPost → SmazatVed-AfterPost |
| Vyúčtování 13627352 | Ucto-AfterPost |

V poli Stav předmětu nájmu (6060/13) je navíc pro 16711680 AfterPost Nájem. Ověřit souběh s hlavičkou, zejména při uložení více řádků.

| Kontext ColorActions | Příkazy v pořadí INI |
|---|---|
| 0 | Soupis, Dodák, Vratka, Měření, Účtování, Navýšení, Oprava |
| 16711680 | Storno, Uzavřít |
| 8421504 | Storno |
| 394758 Nájem | Soupis, Dodák, Vratka, Měření, Účtování, Navýšení, Nabídka, Průběžka, Vratka P |

Další typy tvoří uzavřená nabídka 9501436, uzavřený DL 15251357 a uzavřená vratka 12566463. LOCK a LOCKPRINT mají podmínku pro poslední dvě hodnoty. Ověřit reálný účinek zámku i na tisku. Pro uzavřenou nabídku stejná podmínka v poli typu uvedena není.

## Katalog ACTIONSQL

Vždy rozlišit vlastníka sekce. Například SmazatPol v NOTEBLOCK nabídky má jiný účinek než SmazatPol v TABSET.

| # | Název za ACTIONSQL_ | Výběr či účinek |
|---:|---|---|
| 1 | Depo | ADDITION 25200/1 pro projekt. |
| 2 | LoadPol-předměty-dodak | TABROW 6060/2 pro projekt a COLOR z parametru **nebo** 13229215 **nebo** 16777215. Poslední kód chybí v seznamu sedmi stavů předmětu. |
| 3 | LoadPol-předměty | 6060/2 pro projekt a dvě zadané barvy alternativně. |
| 4 | LoadPol-nákladyD | 25000/1 pro projekt, tři alternativní barvy. |
| 5 | LoadPol-nákladyV | Obdobný dotaz, hodnoty předává volající akce. |
| 6 | LoadPol-náklady | Všechny služby projektu. |
| 7 | LoadPol-nákladyF | Služby projektu pro jedinou barvu. |
| 8 | Navy | Počet hlaviček 1620/2 ve dvou stavech plus jedna. Přímé volání v akci Navýšení nenalezeno. |
| 9 | LoadPol-předměty-all | Všechny předměty projektu. |
| 10 | LoadPol-předměty-navyseni | Parametr nebo 65535 či 13229215. Akce Navýšení přímo načítá LoadPol-předměty. |
| 11 | SmazatPol | Předměty 65535 nebo 8421504 → 10658279. |
| 12 | SmazatVed | Služby 65535 nebo 8421504 → 10658279. |
| 13 | VolnePolNab | Předměty 16711680 → 65535. |
| 14 | VolneVedNab | Služby 16711680 → 65535. |
| 15 | VolnePolDod | Předměty 8421504 → 16711680. |
| 16 | VolneVedDod | Služby 16711680 → 65535. Jde o jiný přechod než u předmětů. |
| 17 | DenniSazba | Pro děti dokladu s nenulovým CPCX1 i CX1 načte TABDATA 251/2, aktualizuje nebo doplní ADDITION 251/22 pro ID 34. Používá MergeCPCX_CX a dočasná data. |

Dotazy 11–16 vybírají podle projektu, tabulky a **obou nulových rodičovských klíčů** PARENT_CPCR a PARENT_CR. Mění stav, EDDATE a SYNDATE. Nejde o fyzické mazání. Změna může zasáhnout i jiné volné řádky téže zakázky. Při převodu otestovat dvě rozpracované dodávky současně.

## Vazby tiskových šablon

| Typ | ColorTemplates |
|---|---|
| Nabídka | 25000_7, 25000_1, 251_8, 251_9, 251_3, 251_2 |
| Navýšení | 25000_5 |
| DL | 25000_3, 251_5 |
| Soupis | 251_5, 251_1, 251_4, 251_10 |
| Vratka | 251_5, 25000_6 |
| Měření | 251_5 |
| Vyúčtování | 251_1, 251_4 |
| Uzavřený DL | prázdné přiřazení |

Tabulka zachycuje původní vazby CP6. Nastavení a zkoušky webové šablony popisuje oddíl [Tisk dodacího listu v CONTACT Web](#tisk-dodacího-listu-v-contact-web).
