# 12. Tisk / PDF v Databox CONTACT Web

Z dat v systému lze podle šablony Wordu sestavit doklad, smlouvu, výkaz nebo podklady k tisku. Nejprve určete, odkud uživatel tisk spustí. Stejná značka `<!--IDENT-->` může označovat číslo projektu, číslo servisního výkazu nebo číslo knihy jízd.

[Rejstřík značek ze všech 13 šablon](12_tisk_pdf_znacky.md)

## Registrace šablony

V příslušné INI konfiguraci doplňte do sekce `[DOCUMENT]` jeden řádek pro každou šablonu. Existující položky zachovejte.

```ini
[DOCUMENT]
WEB_PRINT_Služební - Kniha jízd=ipc/Kniha-Jizd-Sluzebni.docx
WEB_PRINT_Soukromé - Vyúčtování cesty=ipc/Kniha-Jizd-Soukrome.docx
```

- `WEB_PRINT_` je příkaz. Text mezi ním a rovnítkem je název v nabídce systému. Může obsahovat mezery a diakritiku.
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

**Meze příkladů.** Ze samotných šablon nelze určit rozdíly mezi zápisem bez přípony a variantami `_V2`, `_V3`, `_V4`, pravidla opakování řádků, význam a jednotky `_w320`, `_70` a `_150`, způsob výběru `USER`, oddělovače více spojení ani pravidla pro mezery. Způsob převodu do PDF nebyl testován. Starší servisní protokol DOC obsahuje také `<zak_Adresa>` a `<zak_ICO>`. Podpora tohoto formátu a obou odlišných značek ve webové verzi není ověřena.
