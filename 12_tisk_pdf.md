# 12. Tisk / PDF v Databox CONTACT Web

Z dat v systému lze podle šablony Wordu sestavit doklad, smlouvu, výkaz nebo podklady k tisku. Nejprve určete, odkud uživatel tisk spustí. Stejná značka `<!--IDENT-->` může označovat číslo projektu, číslo servisního výkazu nebo číslo knihy jízd.

[Rejstřík značek z původních 13 šablon](12_tisk_pdf_znacky.md) · [Tisk nabídky do PDF](#tisk-nabídky-do-pdf) · [Podtabulky nabídky](#podtabulky-nabídky) · [ExportName v tisku nabídky](#exportname-v-tisku-nabídky)

## Registrace šablony

V příslušné INI konfiguraci doplňte do sekce `[DOCUMENT]` jeden řádek pro každou šablonu. Existující položky zachovejte.

```ini
[DOCUMENT]
WEB_PRINT_Služební - Kniha jízd=ipc/Kniha-Jizd-Sluzebni.docx
WEB_PRINT_Soukromé - Vyúčtování cesty=ipc/Kniha-Jizd-Soukrome.docx
```

- Za `WEB_PRINT_` následuje název v nabídce systému. Může obsahovat mezery a diakritiku. Volitelný příznak `ToPDF_` před názvem zapne [převod do PDF](#tisk-nabídky-do-pdf) a v menu se nezobrazí.
- Za rovnítkem je cesta od kořenového adresáře šablon včetně názvu souboru. **Název souboru musí být bez mezer a bez diakritiky.**
- Druhý řádek ukazuje registraci soukromých jízd. Samostatný vzor výkazu výdajů je jiný dokument.

| Odkud se tiskne | Kde nastavit [DOCUMENT] | Výchozí záznam |
|---|---|---|
| Tabulka u projektu | `TABSET.BASE_SET`, ID = 4 | Řádek tabulky |
| Projekt přes žluté tlačítko **Akce** | `NOTEBLOCK.BASE_SET` příslušného bloku | Projekt |
| Tabulka uživatele | `TABSET.BASE_SET`, ID = 7 | Řádek tabulky |
| Osoba | `PROFILSET`, INI `SET_PERSON` | Osoba |
| Firma | `PROFILSET`, INI `SET_FIRM` | Firma |

## Jak číst značky ve Wordu

Značky jsou součástí textu dokumentu. Ve vzorech se objevuje `<!-- IDENT -->` i `<!--IDENT-->`. Při úpravě zachovejte ověřený zápis. Tečka přechází k vlastnosti navázaného záznamu. Jednotky a interpunkci lze ponechat v běžném textu, například `<!--NUMBER1--> km`.

- `ADD_CPCM_CM` označuje dodatek subjektu, `TABDATA_CPCM_CM` dodatek řádku tabulky. [CPCM a CM](11_funkce_procedury_a_vypocty.md) jsou čísla profilu a dodatku.
- [CPCT a CT](03_uzivatelske_tabulky_a_master_detail.md) určují profil tabulky a číslo tabulky v profilu. V `TABLE_25577_8_V4` je to dvojice `25577, 8`. ID agendy je samostatný údaj.
- Čísla a význam polí vždy ověřte v cílové konfiguraci. Například `NUMBER2` znamená v různých vzorech motohodiny, měsíční nájemné nebo instalační poplatek.

## 1. Tisk řádku tabulky u projektu

V servisním výkazu je `<!-- IDENT -->` číslo výkazu, `<!-- DATE1 -->` datum zahájení a `<!--TABDATA_1000_148.FULLNAME-->` jméno technika. V nájemní smlouvě je `<!--NUMBER1-->` délka nájmu v měsících. V servisní smlouvě patří `<!--SUBJEKT.IDENT-->` sériovému číslu stroje.

| Zdroj | Příklady |
|---|---|
| Nadřazený projekt | `SUBJEKT.IDENT`, `SUBJEKT.NAZEV`, `SUBJEKT.MEMO`, `SUBJEKT.ADD_1000_49` |
| Zákazník projektu | `SUBJEKT.CUSTOMER.FIRMA`, `SUBJEKT.CUSTOMER.PFORMA`, `SUBJEKT.CUSTOMER.ADD_18926_1` |
| Vazba v dodatku projektu | `SUBJEKT.ADD_1000_33.ULICE`, `SUBJEKT.ADD_1000_57.NAZEV` |
| Kontaktní osoba v těchto smlouvách | `SUBJEKT1.FNAME`, `SUBJEKT1.SNAME`, `SUBJEKT1.EMAIL` |
| Kontakt přes pole řádku | `TABDATA_18925_14.EMAIL` |
| Přihlášený uživatel | `LOGGEDUSER.FULLNAME`, `LOGGEDUSER.MOBIL` |

Vzor výkazu používá u „Vypracoval“ `<!-- LOGGEDUSER.SIGNATURE_70 -->` a u „Převzal“ `<!--SIGNATURE_70-->`.

### Tisk nabídky do PDF

Ověřeno 28. 12. 2026 v CONTACT Web v261125 na kopii [profilu půjčovny](Pujcovna/nabidky.md). Uživatel na **uloženém řádku** vybere **Tisk → Nabídka**. Web sestaví DOCX, ServerIS jej převede do PDF a výsledek se uloží do pole **Nabídka PDF** téže verze dokladu. Samotné uložení řádku tento tisk nespouští.

#### Tři místa nastavení

Před změnou zálohujte šablonu, dotčené sekce INI, původní přílohu a její záznamy v `TABDATA` a `TABFILES`. Následující příklady patří do **tří různých záznamů**. Upravte klíče v existujících sekcích, ostatní nastavení včetně šablon CP6 zachovejte. Názvy souboru a složky jsou ilustrační.

**1. Registrace na hlavičce.** Soubor `Nabidka.docx` uložte do `Web\assets\templates\`. V `TABSET.BASE_SET` tabulky **Doklady zakázky** (`ID=4`, `CPCT=1620`, `CT=2`) nahraďte původní `WEB_PRINT_Nabídka=Nabidka.docx` tímto řádkem. Ponechte pouze jednu registraci stejnojmenné nabídky.

```ini
[DOCUMENT]
WEB_PRINT_ToPDF_Nabídka=Nabidka.docx
```

**2. Viditelnost příkazu.** V `TABDEF.BASE_SET` pole **Typ dokladu** (`COLOR`, `1620_6`) zpřístupněte šablonu pro otevřenou i uzavřenou nabídku. Pokud sekci používáte, nastavte v ní každou nabízenou šablonu. Barvy v této sekci se vztahují k hlavičce. Výběr [řádků podtabulek](#podtabulky-nabídky) má vlastní filtr.

```ini
[PRINT_TEMPLATES_CONDITIONS]
Nabídka=#FFFF00,#FCFA90
```

**3. Cílová příloha.** V `TABDEF.BASE_SET` pole **Nabídka PDF** na stejné hlavičce (Dokument, `TYP=102`, `CPCM=25000`, `CM=29`) nastavte vazbu na název příkazu.

```ini
[DOCUMENT]
WebTemplates=Nabídka
ExportDir=Nabidky
ExportFile=[Číslo dokladu] - Nabídka
CreateLink=0
```

- `WebTemplates` obsahuje přesný název z menu včetně diakritiky, bez `ToPDF_` a bez názvu souboru. Klient v261125 čte i `WebTemplate`. Více názvů oddělte čárkou bez mezer za čárkou. Klient vybere první odpovídající pole, proto jednu šablonu přiřaďte jedinému cíli.
- `ExportDir` je zde existující podsložka v `DocumentDir` služby ServerIS. Účet služby do ní musí smět zapisovat. Do `ExportFile` dejte jednoznačné číslo verze dokladu. Příponu `.pdf` doplní systém. Při chybějící firmě zůstal v názvu souboru doslovný text `[Projekt.Subjekt1]`.
- `CreateLink=0` zabránilo další kopii v Dokumentech projektu. Příloha na řádku zůstala dostupná. V testu už bylo nastaveno `SaveTabFiles=1`. Nutnost tohoto klíče se samostatně neověřovala.
- Pro CP6 zůstaly zachovány `Templates` i `Extension=doc`. Převod jediné webové šablony zajistilo `ToPDF_`. Podle kódu v261125 umí převod vyvolat i `Extension=pdf` na cílovém poli. Taková změna se týká všech šablon směrovaných do pole.

#### Převod na serveru a kontrola výsledku

Testovaná verze ServerIS ve Windows hledala `LibreOffice\program\soffice.exe` pod `%ProgramFiles%` nebo `%ProgramW6432%`. Pomohla systémová instalace 64bitového LibreOffice přímo na počítači, kde běží ServerIS. Ruční převod na pracovní stanici funkčnost služby neověří.

1. Na uložené zkušební nabídce spusťte **Tisk → Nabídka** a vyčkejte na hlášení **Nabídka PDF – Dokument byl vygenerován**. Název souboru se může objevit už během převodu.
2. Znovu otevřete doklad. Z **Přílohy → Nabídka PDF** stáhněte a otevřete PDF. Ověřte číslo dokladu, obě tabulky, částky a existenci souboru v cílové složce.
3. Pro dvojici `CPCR/CR` dané hlavičky a `CPCM/CM = 25000/29` porovnejte `TABDATA.VALUE` s `TABFILES.FILE_NAME`. Po opakovaném tisku v testu zůstala jedna vazba se stejnou dvojicí `CPCD/CD`. Ověřte i jinou verzi nabídky téhož projektu.

**Při chybě „Nepodařilo se vygenerovat PDF“** zkontrolujte nejdřív umístění LibreOffice a oprávnění služby. V testu se při neúspěšném převodu vyprázdnilo `TABDATA.VALUE`, ačkoli původní soubor i vazba v `TABFILES` zůstaly. Před opakováním tisku nebo obnovou ze zálohy ověřte, ke kterému řádku a poli soubor patří.

## 2. Přímý tisk projektu přes Akce

Při přímém tisku je projekt výchozím záznamem. Příklad stejného údaje ve dvou kontextech ukazuje, kdy vynechat předponu `SUBJEKT.`.

| Údaj | Projekt přes Akce | Řádek u projektu |
|---|---|---|
| Číslo projektu | `IDENT` | `SUBJEKT.IDENT` |
| Ulice zákazníka | `CUSTOMER.ULICE` | `SUBJEKT.CUSTOMER.ULICE` |
| Číslo objednávky ve vzoru | `ADD_1000_49` | `SUBJEKT.ADD_1000_49` |
| Výrobní číslo stroje ve vzoru | `ADD_1000_57.IDENT` | `SUBJEKT.ADD_1000_57.IDENT` |

Výstupní kontrola používá `STARTDATE` a `ENDDATE` pro dodání a vrácení. Kupní smlouva čte jméno zástupce přes `ADD_1000_20.FNAME`. Servisní protokol obsahuje `NAZEV` a `PRIORITY`.

**Pozor na pravopis.** Přímý tisk projektu používá pro název zákazníka `<!--SUBJECT1-->` s C. Ve značkách `SUBJEKT1.FNAME` nebo `SUBJEKT1.NAZEV` je K. Tyto zápisy nezaměňujte.

Příklad řetězení vazeb ve výstupní kontrole ukazuje model a dva dodatky stejného stroje.

```text
Model: <!--ADD_1000_57.NAZEV-->
Zdvih: <!--ADD_1000_57.ADD_1000_72-->
Stavební výška: <!--ADD_1000_57.ADD_1000_73-->
```

### YALE CZ – nasazení kupní smlouvy PNY/PNO

**CONTACT Web u YALE běží na vzdáleném serveru.** Uložení DOCX do sdílené projektové složky samo o sobě neaktualizuje tiskovou šablonu na serveru. Při změně existující smlouvy postupujte takto (ověřeno 17. 12. 2026).

1. Zálohujte předchozí verzi a připravte `Kupni_smlouva_PNY_PNO.docx`. Zachovejte název souboru bez mezer a diakritiky.
2. V CONTACT Web otevřete **Správce systému → Nastavení profilu → Prodej – zakázky → Tiskové šablony**. Jde o blok `01_OBCHODNIPRIPADY`.
3. Otevřete existující řádek **Kupní smlouva**. Přes **Vyberte soubor** vložte DOCX, ponechte zobrazovaný název i skupiny akcí a zvolte **Uložit**. Nevytvářejte druhou položku stejného názvu.
4. Vraťte se na stejnou prodejní zakázku a zvolte **Akce → Kupní smlouva**. V nově staženém souboru porovnejte částku a měnu s kartou **Info zákazník**. Zkontrolujte měnu v článku II i III, údaje stroje, adresu místa provozu, podpisy a záruční přílohu.
5. Pokud se změna neprojeví, ověřte blok, nahranou verzi a nově stažený výstup. Při návratu ke starší verzi nahrajte zálohu do stejné položky a zopakujte tisk.

Při testu po změně souboru pouze ve sdílené složce zůstala měna prázdná. Po nahrání přes profil se na stejné zakázce objevila na obou místech hodnota CZK. Údaje zakázky se při testu neměnily.

#### Pole kupní smlouvy YALE

| Údaj | Značka pro přímý tisk | Zjištění |
|---|---|---|
| Částka smlouvy | `<!--ADD_26001_11-->` | Přenos ověřen. Měnu doplňuje samostatná značka. |
| Měna smlouvy | `<!--ADD_1000_223-->` | Ověřeno v obou článcích. `1000_10` je jiné pole „Měna“. |
| Číslo nabídky ze dne | `<!--ADD_1000_226-->` | Použít jedinou značku za „dle nabídky č.“. Nepřidávat `1000_69` ani další „ze dne“. Při testu bylo pole prázdné i na kartě. |
| Spisová značka kupujícího | `<!--CUSTOMER.ADD_1000_225-->` | Dodatek firmy. Může obsahovat i název soudu. Před doplněním samostatného soudu ověřte obsah. |
| Výrobce a model | `<!--ADD_1000_57.ADD_1000_6-->`, `<!--ADD_1000_57.NAZEV-->` | Ověřeno na zakázce s navázaným strojem. Samotné výrobní číslo v `1000_28` nenahrazuje vazbu `1000_57`. |
| Pohon a nosnost | `<!--ADD_1000_57.ADD_1000_79-->`, `<!--ADD_1000_57.ADD_1000_171-->` | Ve zkušebním výstupu prázdné. Ověřit na kartě navázaného stroje. |
| Místo provozu | `ADD_1000_33` s vlastnostmi `FIRMA`, `PFORMA`, `ULICE`, `PSC`, `MISTO` | Přenos ověřen. Sídlo kupujícího se čte přes `CUSTOMER` a může se lišit. |
| Kontaktní osoba pod místem provozu | `ADD_1000_20` s vlastnostmi `FTITUL`, `FNAME`, `SNAME`, `MOBIL`, `EMAIL` | Ve zkušebním výstupu prázdné. Ověřit s vyplněnou vazbou na osobu. |

Značka `<!--ADD_1000_136-->` patří v YALE k poli **Smluvní nájezd mth** u nájemní zakázky. Do této kupní smlouvy se nevkládá.

#### Když se generování v LibreOffice zastaví

- Vyzkoušejte na stejné zakázce funkční **Výstupní kontrolu**. Ověřte, že záznam má vyplněné potřebné vazby. Rozlišujte nedokončené generování, nenahrazenou značku a prázdnou hodnotu.
- V jednoduchém DOCX otestujte značky v tabulce. Pokud se tisk zastaví, zkoušejte samostatně kupujícího, spisovou značku, stroj, nabídku s cenou a měnou, provozovnu a kontaktní osobu. Ve skupině, která selže, testujte po jedné značce.
- U YALE pomohlo sestavit smlouvu ze základu fungující výstupní kontroly. Číslo smlouvy je v těle dokumentu, číslování článků je běžný text. Použity jsou jednoduché tabulky a vložené obrázky bez plovoucího ukotvení. Dokument nemá záhlaví, zápatí, formulářové prvky Wordu, vazby na vlastní XML ani komentáře. Tiskové značky ve tvaru `<!--…-->` musí zůstat viditelným textem.
- Přesnou příčinu původního zastavení se nepodařilo izolovat. Samotné odstranění komentářů a polí nestačilo. Lokální převod do PDF ověří rozložení, ale nenahradí test generování přes **Akce** na vzdáleném serveru.

## 3. Uživatelské tabulky (ID = 7)

V knize jízd označuje `SUBJEKT1` vozidlo, v nabídce stroj. Druh navázaného subjektu závisí na konkrétní vazbě.

```text
KNIHA JÍZD č. <!--IDENT-->
Období: <!--DATE1-->
Zaměstnanec: <!--USER.EMAILNAME-->
Číslo účtu: <!--USER.ADD_25577_28-->
SPZ: <!--SUBJEKT1.IDENT-->
Počáteční stav km: <!--TABDATA_25577_202--> km
Koncový stav km: <!--TABDATA_25577_197--> km
```

Výkaz výdajů používá `NUMBER1` pro částku k proplacení a `NUMBER2` pro počet dokladů. `USER` ve vzorech označuje zaměstnance. Nezaměňujte ho automaticky za přihlášeného uživatele `LOGGEDUSER`. Při testu zvolte odlišného zaměstnance a přihlášeného uživatele.

Nabídka čte odběratele přes `TABDATA_12012_229.FIRMA`, obrázek stroje přes `SUBJEKT1.IMAGE_150`, nosnost přes `SUBJEKT1.ADD_12012_13` a jméno zpracovatele přes `LOGGEDUSER.FULLNAME`.

## 4. Osoby

```text
Karta osoby - <!--FTITUL--> <!--FNAME--> <!-- SNAME-->
Celá adresa: <!--ULICE-->, <!--PSC-->  <!--MISTO-->
Oslovení v 5. pádě: <!--ADD_18014_9-->
Telefon: <!--ADD_18014_23-->
E-mail: <!--ADD_18014_24-->
Vazby na osoby:
<!-- LINKEDPERSONS -->
Události:
<!-- LINKEDEVENTS -->
```

Telefon a e-mail jsou v této konfiguraci dodatky osoby. Karta obsahuje také tabulku „OM místa“ se sloupcem `COLOR` (viz níže).

## 5. Firmy

```text
<!-- FIRMA --> <!-- PFORMA -->  (<!--X-->  <!-- Y -->)
<!-- ULICE -->
<!-- MISTO -->   <!-- PSC -->
IČO: <!-- ICO -->  DIČ: <!-- DIC -->
Spojení:
<!-- EMAILY -->
<!-- TELEFONY -->
<!-- MOBILY -->
Poznámka:
<!-- POZN -->
Kontakty:
<!-- LINKEDPERSONS -->
Události:
<!-- LINKEDEVENTS -->
```

V [klasifikaci firem](01_zakladni_profil_firmy.md) znamená X status a Y kategorii. Konkrétní podobu výstupu ověřte v náhledu. Karta firmy i osoby obsahuje výpis osob a událostí bez samostatné definice jejich sloupců.

## Tabulky uvnitř dokumentu

Za značkou `TABLE` následují značky `COLUMN` se stejnou dvojicí CPCT a CT. Zachovejte pořadí sloupců. Příklady zachycují text značek, rozložení Wordu je třeba ověřit v šabloně.

### Podtabulky nabídky

V DOCX vložte `TABLE` jako text do vlastního odstavce. Do následujícího odstavce vypište `COLUMN` v pořadí, v jakém mají jít sloupce za sebou. Každou značku ponechte v jednom souvislém úseku textu se stejným formátováním. Klient vytvoří záhlaví i řádky dynamicky. Ve Wordu proto nepřipravujte pevnou tabulku s jedním vzorovým řádkem položky.

**Předmět nájmu** má devět sloupců. Po názvu, dnech, množství a slevě následuje jednotková cena po slevě (`TABDATA_251_2`), základ, sazba DPH, DPH a cena s DPH.

```text
<!--TABLE_6060_2_V2_#FFFF00-->
<!--COLUMN_6060_2_TEXT1_w300--> <!--COLUMN_6060_2_TABDATA_25_1_w55--> <!--COLUMN_6060_2_NUMBER2_w100--> <!--COLUMN_6060_2_TABDATA_6060_27_w65--> <!--COLUMN_6060_2_TABDATA_251_2_w120--> <!--COLUMN_6060_2_TABDATA_6060_26_w120--> <!--COLUMN_6060_2_TABDATA_6060_29_w78--> <!--COLUMN_6060_2_TABDATA_6060_30_w100--> <!--COLUMN_6060_2_TABDATA_6060_31_w122-->
```

**Služby** mají osm sloupců. Zde je `NUMBER1` jednotková cena služby. U nájmu je ve stejném poli ceníková cena, proto v předchozí ukázce chybí. Vynecháním `IDENT` v obou tabulkách odpadnou katalogová čísla pouze z tisku.

```text
<!--TABLE_25000_1_V2_#FFFF00-->
<!--COLUMN_25000_1_TEXT2_w340--> <!--COLUMN_25000_1_NUMBER2_w82--> <!--COLUMN_25000_1_TABDATA_25000_16_w95--> <!--COLUMN_25000_1_NUMBER1_w125--> <!--COLUMN_25000_1_TABDATA_25000_17_w117--> <!--COLUMN_25000_1_TABDATA_25000_18_w85--> <!--COLUMN_25000_1_TABDATA_25000_19_w96--> <!--COLUMN_25000_1_TABDATA_25000_20_w120-->
```

- **Vzhled.** `V1` je bez mřížky v těle tabulky, `V2` má vodorovné čáry v záhlaví a vnější rámeček, `V3` má mřížku. Výchozí varianta bez označení je v tomto klientu `V1`. Podle popisu vzorových šablon má `V4` mřížku a šedé záhlaví. V kódu v261125 chybí pro `V4` samostatné nastavení rámečků, proto vzhled ověřte v PDF. Nabídka byla vyzkoušena s `V2`.
- **Šířka.** Použijte malé `w`, například `_w200`. Klient v261125 násobí číslo deseti a výsledek předává ve dvacetinách bodu. `_w200` tedy odpovídá 100 bodům. Součet šířek v každé ukázce je 1 060 před přepočtem. Přizpůsobte jej šířce stránky po odečtení okrajů.
- **Řádky.** `#FFFF00` na konci `TABLE` vybírá žluté položky podle jejich vlastní barvy. U uzavřené nabídky ověřte, jaké barvy si položky ponechaly. Klient v261125 žádá řádky podle `PORADI` vzestupně, pouze první stránku se 100 řádky na podtabulku. U delších dokladů ověřte i poslední položku a shodu se součty.
- **Popis produktu.** U názvu produktu (`TYP=201`) může klient připojit pod název i popis (`TYP=217`, zde `251_1`). Před přidáním dalšího sloupce s popisem ověřte náhled.

**Součet položek** čte uložené částky hlavičky. V korunové šabloně dejte do tří buněk za značku pevnou mezeru a text `Kč`. Při jiné měně změňte i popisek.

| Bez DPH | DPH | Celkem s DPH |
|---|---|---|
| `<!--NUMBER2--> Kč` | `<!--TABDATA_25000_43--> Kč` | `<!--TABDATA_25000_35--> Kč` |

### ExportName v tisku nabídky

V původním klientu **v261125** čte `ExportName` export do Excelu. Tisk přes `printToDocx` bere pro běžná záhlaví `TABDEF.NAME`. Samotné nastavení INI tedy v této verzi ke zkrácení textu v DOCX a PDF nestačí.

Do `TABDEF.BASE_SET` pole **Množství** (`6060_20`, `NUMBER2`, `TYP=205`) v tabulce **Předmět nájmu** (`6060_2`) doplňte do existující sekce tento klíč. Název pole ve formuláři ponechte beze změny.

```ini
[BASE]
ExportName=Množ.
```

**Místní úprava klienta** vybírá popisek už při sestavení záhlaví DOCX. Omezení je dáno současně tabulkou **Doklady zakázky** a cílovým polem **Nabídka PDF**. Proměnné `table`, `documentField` a `field` v příkladu označují definici hlavičky, cílové pole dokumentu a právě tištěný sloupec podtabulky.

```js
const nabidka = +table.ID === 4 && +table.CPCT === 1620 && +table.CT === 2
  && +documentField?.CPCM === 25000 && +documentField?.CM === 29
const popisek = (nabidka && field.BASE_SET?.BASE?.ExportName?.trim()) || field.NAME
```

Pravidlo mění jen text záhlaví. Prázdný nebo chybějící `ExportName` vrátí původní jméno. Ve formuláři zůstává **Množství**, v nabídce se vytiskne **Množ.** a u služby zůstane **Počet**. Po aktualizaci webu ověřte, zda nová verze už umí `ExportName` přímo a zda aktualizace místní úpravu nepřepsala. Zkontrolujte formulář, PDF nabídky a tisk jiného typu dokladu.

### Karta osoby bez přípony

```text
<!-- TABLE_18014_1 --> <!-- COLUMN_18014_1_COLOR --> <!-- COLUMN_18014_1_TEXT1 --> <!-- COLUMN_18014_1_TEXT2 -->
```

### Servisní výkaz se dvěma tabulkami V2

```text
<!--TABLE_1000_6_V2 -->
<!-- COLUMN_1000_6_TEXT2 --> <!-- COLUMN_1000_6_DATE1 --> <!-- COLUMN_1000_6_NUMBER2 --> <!-- COLUMN_1000_6_TABDATA_1000_155 -->
<!--TABLE_1000_5_V2 -->
<!-- COLUMN_1000_5_TEXT2 --> <!-- COLUMN_1000_5_NUMBER2 --> <!-- COLUMN_1000_5_TABDATA_1000_157 -->
```

### Výkaz výdajů V3 s pořadím položek

```text
<!--TABLE_25577_6_V3-->
<!--COLUMN_25577_6_PORADI--> <!-- COLUMN_25577_6_DATE1 --> <!-- COLUMN_25577_6_TEXT1_w600--> <!-- COLUMN_25577_6_NUMBER1_w150--> <!-- COLUMN_25577_6_SUBJEKT1_w260--> <!-- COLUMN_25577_6_IDENT-->
```

### Kniha jízd V4 se samostatnými jízdami a náklady

```text
<!--TABLE_25577_8_V4-->
<!-- COLUMN_25577_8_DATE1_w135 --> <!-- COLUMN_25577_8_TEXT1_w370--> <!-- COLUMN_25577_8_IDENT_w300--> <!-- COLUMN_25577_8_TABDATA_25577_83-->  <!-- COLUMN_25577_8_NUMBER2_w130--> <!-- COLUMN_25577_8_TABDATA_25577_193_w100--> <!-- COLUMN_25577_8_SUBJEKT1_w260--> <!-- COLUMN_25577_8_TEXT2_w260-->
<!--TABLE_25577_15_V4-->
<!-- COLUMN_25577_15_DATE1_w135 --> <!-- COLUMN_25577_15_TABDATA_25577_192_w370--> <!-- COLUMN_25577_15_TABDATA_25577_191_w300--> <!-- COLUMN_25577_15_NUMBER2 --> <!-- COLUMN_25577_15_TABDATA_25577_195_w260 --> <!-- COLUMN_25577_15_NUMBER1_w260 -->
```

## Co ověřit při nasazení

1. Vyberte správnou agendu a zkontrolujte cestu, název souboru a položku nabídky.
2. Použijte zkušební záznam s odlišným číslem projektu a řádku, vyplněnými vazbami a více položkami. Porovnejte údaje v dokumentu se zdrojem. Opakujte s prázdnou vazbou.
3. Zkontrolujte pořadí sloupců, zalomení stránek, diakritiku, jednotky, obrázky, podpisy a případné nenahrazené značky také ve výsledném PDF.

**Meze příkladů.** Zkouška převodu do PDF se týkala uložené nabídky v CONTACT Web v261125. U původních 13 šablon zbývá ověřit výchozí vzhled bez přípony, význam přípon `_70` a `_150` u obrázků a podpisů, způsob výběru `USER`, oddělovače více spojení a pravidla pro mezery. Starší servisní protokol DOC obsahuje také `<zak_Adresa>` a `<zak_ICO>`. Podpora tohoto formátu a obou odlišných značek ve webové verzi není ověřena.
