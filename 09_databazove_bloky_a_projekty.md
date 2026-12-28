09. Databázové bloky a Projekty (`NOTEBLOCK` / NOTE ID 4)

Tento dokument detailně popisuje architekturu, datový model, uživatelskou konfiguraci a obchodní logiku Databázových bloků a Projektů v systému Databox CONTACT Web.
---
1. Architektura a koncepce Databázových bloků
Databázové bloky (zkráceně Bloky) představují nejvyšší úroveň přizpůsobitelných procesních databází v systému Databox CONTACT Web. Stojí na stejné úrovni jako klíčové entitní agendy (Firmy, Osoby).
Rozhodovací logika: Uživatelská tabulka vs. Databázový blok
Uživatelská tabulka: Volí se pro jednoduché, ploské evidence s několika základními atributy (např. jednoduchá evidence vydaných nabídek obsahující pouze datum, částku a stav).

Databázový blok: Volí se pro rozsáhlé, komplexní a procesně orientované agendy, které vyžadují celý životní cyklus, navázané pod-tabulky (režim Master-Detail), dokumenty, galerii, časový výkaz, události v Diáři a vlastní automatizované workflows (např. řízení obchodního případu od poptávky po realizaci, servisní činnosti, správa strojního parku).

Typické agendy řešené přes Databázové bloky
Projektové a Obchodní agendy:
Obchodní případy / Příležitosti
Zakázky a Etapy
Projekty (SW/HW vývoj, stavby)
Marketingové kampaně
Výběrová řízení

Servisní a Majetkové agendy:
Stroje a zařízení
Servisní zakázky / Hotline
Nájemní a prodejní zakázky
Příslušenství a vybavení

---
2. Databázový model a struktura tabulek
Architektura bloků je zkonstruována minimalisticky. Místo neustálého přidávání pevných databázových sloupců staví na kombinaci základních stavových atributů v hlavní tabulce, doplňkových dynamických parametrů (Dodatků) a navázaných relací.
```
+------------------+         1 : N         +----------------------+
|    NOTEBLOCK     | --------------------> |         NOTE         |
| (Definice bloku) |                       | (Záznamy / Projekty) |
+------------------+                       +----------------------+
                                                      |
                                       +--------------+--------------+
                                       |              |              |
                                  1:N  v         1:N  v         1:N  v
                                 +----------+   +----------+   +----------+
                                 |  TABLES  |   |   LINK   |   | ADDITION |
                                 | (Tabulky)|   | (Vazby)  |   | (Dodatky)|
                                 +----------+   +----------+   +----------+
```
A. Tabulka `NOTEBLOCK` (Definice bloku)
Slouží pro registraci a globální konfiguraci dané agendy (bloku).

Field Name	Type	Description

`BLOCKNAME`	WideString(21)	Systémový identifikátor bloku

`NAZEV`	WideString(50)	Zobrazovaný název agendy v UI

`IDENT`	WideString(10)	Kódové označení agendy

`PUBLIC`	Boolean	Příznak veřejné/globální dostupnosti

`BASE_SET`	BLOB Wide Memo	INI konfigurace globálního chování, UI, akcí a tabulek

`FIELD_SET`	BLOB Wide Memo	INI konfigurace vlastností jednotlivých formulářových polí

`CREATOR / LASTEDIT`	WideString(21)	Auditní informace o autorovi a posledním editorovi

`CRDATE / EDDATE`	DateTime	Datum vytvoření a poslední úpravy

B. Tabulka `NOTE` (Záznam / Projekt)
Základní datovou jednotkou jakéhokoliv databázového bloku je Projekt (uložený v tabulce `NOTE`).

Field Name	Type	Description

`UID`	GUID	Unikátní identifikátor záznamu

`CPCN` / `CN`	Int32	ID profilu (`CPCN`) a číslo záznamu (`CN`)

`IDENT`	WideString(30)	Číslo zakázky / identifikátor (např. 26-008)

`NAZEV`	WideString(250)	Název projektu / zakázky

`STARTDATE` / `ENDDATE`	Date	Časové ohraničení projektu (datum zahájení a ukončení)

`ICONTYPE`	Int16	Status projektu (odkazuje na ikonku statusu z profilu)

`PRIORITY`	Int16	Kategorie projektu (barva a klasifikace záznamu)

`ID1`, `CPCX1`, `CX1`	Int16 / Int32	Primary Vazba ID 1 na hlavního klienta / firmu / osobu

`NOTES_OWNER`	WideString(21)	Název databázového bloku, do kterého projekt patří (`NOTEBLOCK.BLOCKNAME`)

`MEMO` / `MEMOTYPE`	BLOB Memo / Int16	Hlavní textová poznámka / detail (HTML nebo plain text)

`MEMOOWNER`	WideString(21)	Vlastník projektu – doménové jméno odpovědného uživatele (`USERSET.DOMNAME`)

---
3. Vizuální identita a UX
Barevné kódování agend: Každý Databázový blok má přiřazenou svou unikátní barvu v rozhraní (propisuje se do hlaviček, bočních lišt a stromového menu). Vzhledem k unifikovanému vzhledu formulářů a mřížek napříč systémem slouží barevné odlišení jako okamžitý vizuální kotvící bod (např. Stroje a zařízení = Fialová, Projekty/Zakázky = Červeno-hnědá).
360° Pohled u klienta: Na kartě konkrétní firmy nebo osoby se v záložce Projekty zobrazují všechny navázané blokové záznamy včetně jejich aktuálních statusů, kategorií, časového průběhu a vykázaného času.

---
4. Konfigurační model (INI soubory v `NOTEBLOCK`)
Konfigurace chování a vzhledu každého bloku je uložena přímo v záznamu tabulky `NOTEBLOCK` ve dvou klíčových paměťových polích `BASE_SET` a `FIELD_SET`.

A. Globální nastavení: `BASE_SET`
Řídí globální strukturu UI, záložky, použité číselníky, napojené moduly a skriptovací akce.
`[ICONS]` & `[PRIORITY]`: Definují povolenou sadu ikonek (statusů) a priorit (kategorií) z databáze `PROFILESET` a jejich výchozí hodnoty (`DefIconType`, `DefPriority`).
`[BASE]`: Systémová nastavení agendy, včetně odkazu na spouštěné databázové procedury po uložení (`WEB_AfterPost=Fce_SYST_ProjektDur`) a ikonu agendy (`Agenda4.png`).
`[LISTS]`:
`Tabs`: Navázané záložky na kartě (např. `LINK`, `FIRM`, `PERSON`, `DOCUMENT`, `EMAIL`, `TABLE_*`, `EVENT`, `ADDITION`).
`Details`: Aktivní rozbalovací widgety na hlavní kartě (např. výkazy, události, dokumenty).
`Inspector`: Výčet polí a skupin dodatků zobrazených v pravém/detailním panelu.
`Grid`: Specifikace sloupců a jejich pořadí v hlavním přehledovém seznamu projektů.
`[DOCUMENT]`: Definice cesty a názvové konvence pro automatický export a ukládání dokumentů (např. `ExportDir=Projekty\[Projekt.Subjekt1]\[Projekt.Název]`).
`[IDENT]`: Pravidla pro automatické generování číselných řad (např. `Expression=[YY]-[N.3]` vytváří kód 26-008).
`[NOTIF_*]` & `[RIGHT]`: Matice přístupových práv, úprav a automatických notifikací pro vlastníky a uživatele při změnách v projektu či navázaných podsystémech.

B. Nastavení polí: `FIELD_SET`
Definuje chování konkrétních polí formuláře a podmíněnou logiku zobrazení.
Parametry atributů: U jednotlivých polí (např. `NAZEV`, `STARTDATE`, `MEMOOWNER`) nastavuje vlastnosti jako:
`Required=1` (povinné pole)
`ReadOnly=1` (pouze pro čtení)
`BoldValue=1` (tučné zvýraznění hodnota)
`AlarmDayPrev` / `AlarmDayNext` (upozornění před/po datu)
Podmíněné zobrazení dodatků (`[ADD_*_CONDITION]`): Řídí dynamické zviditelnění doplňkových polí podle hodnot v jiných polích (např. zobrazení dodatku `ADD_96_80` pouze v případě, že je `Projekt.PrioritaID` v množině `0, 1, 5, 4, 7`).

---
5. Uživatelské Akce a Makrojazyk (`[ACTION_*]`)
V sekcích `[ACTION_Název]` v souboru `BASE_SET` lze definovat naprogramovatelná tlačítka. Tato tlačítka se v uživatelském rozhraní automaticky vykreslují v levém ovládacím panelu pod žlutým tlačítkem akcí.
Příklad definice akce v INI:
```ini
[ACTION_Dokončit]
GetParam=ActualSubject;Není vybrán projekt
o[projekt].Create(Typ=Project)
o[dodatky].Create(Typ=AdditionList)
o[value].Create(Typ=Value; ValueType=text)
o[podminka-text].Create(Typ=Condition; ValueType=text)

o[projekt].Load(CN=actual)
o[dodatky].Load(Source=o[projekt])

Dataset=NOTE.Edit
SetField=NOTE.ICONTYPE=53
SetField=NOTE.ENDDATE=0
Dataset=NOTE.Post

// Validace povinného vyplnění dodatku před dokončením
o[value].Value=o[dodatky].96_105   // Dodatek: Odsouhlaseno
o[podminka-text].Load(Source1=o[value].Value; Operator==; Value2=)
o[podminka-text].Validate(OnTrue=break; ErrMessage=Položka Odsouhlaseno musí být vyplněna.)

Program=GotoSubject
```
Funkce tlačítek akcí:
Změna stavu/statusu (ikony) a automatické nastavení koncových dat.
Validace datových podmínek před provedením operace.
Automatické generování záznamů v navázaných uživatelských tabulkách (Workflow) a spárování s Diářem (`NOTE.LINKEVENT`).
Změna vlastníka projektu (např. předání na modul `HOTLINE`).
---
6. Připravenost pro AI Integraci
Strukturované workflows: Díky striktně definovaným statusům (`ICONTYPE`), kategoriím (`PRIORITY`) a INI akcím může AI snadno interpretovat, v jaké fázi se daný obchodní či servisní případ nachází.
Přístup k celému grafu: Přes relace v tabulce `LINK` a navázané tabulky má AI model okamžitý přístup ke všem e-mailům, výkazům práce, dokumentům i záznamům v Diáři spojeným s daným projektem.
Analýza nestrukturovaných dat: Pole `MEMO` v tabulce `NOTE` v kombinaci s navázanými textovými dodatky představují ideální vstup pro LLM modely k automatické sumarizaci stavu projektu, generování nabídek nebo návrhu dalších kroků.

## 7. Zápis Hotline přes API a číselná řada LASTCX

Při založení Hotline vždy vyplňte **Kategorii** (`NOTE.PRIORITY`, parametr `priority`) a **Identifikaci** (`NOTE.IDENT`, parametr `ident`). Zápis dokončete ověřením záznamu i posledního čísla v `LASTCX`.

1. V `getnoteblock_get` otevřete blok s `BLOCKNAME=HOTLINE`. Z konfigurace bloku zjistěte povolené kategorie (`BASE_SET.PRIORITY.PriorityID`) a pravidlo číslování (`BASE_SET.IDENT`). Název kategorie přiřaďte k ID podle číselníku z `getprofilset_get`. Zvolte kategorii odpovídající případu. Například **Synchronizace nastavení** má ID `20`, **Synchronizace oprava** ID `21`.
2. Přes `getlastinc_get` načtěte sdílený roční čítač. Pro ověřenou konfiguraci Hotline je rozsah `incname="NOTE_IDENT"`, `notes_owner="HOTLINE"`, `domname=""`, `year="<rok řady>"`, `month="0"`, `day="-1"`. Pro čtení lze `domname` vynechat, ale v odpovědi ověřte, že jde o řádek s prázdným `DOMNAME`. Hodnota `DAY=-1` je součástí klíče tohoto čítače. Při chybějícím či nejednoznačném řádku ověřte konfiguraci a existující čísla před přidělením identifikace.
3. Pro konfiguraci `[YY][N.4]` a rozsah `NOTES_OWNER,YEAR` sestavte identifikaci ze dvou posledních číslic roku a hodnoty `LASTVALUE + 1` doplněné na čtyři číslice. Například pro rok 2026 a `LASTVALUE=353` je další identifikace `260354`. Před zápisem přes `getnote_get` s `notesowner="HOTLINE"` a kandidátem v `ident` ověřte dostupnost čísla. Při souběhu nebo nesouladu s existujícími záznamy znovu načtěte stav řady a vyřešte kolizi před zápisem.
4. Vytvořte záznam přes `insertnote_post` s `notes_owner="HOTLINE"`, názvem, kategorií a identifikací. U již založeného případu doplňte chybějící údaje přes `editnote_get` s jeho `CPCN` a `CN`. Pomocí `getnote_get` ověřte, že identifikace patří správnému záznamu a kategorie je uložená. Při nejasné odpovědi nejdřív záznam dohledávejte podle identifikace, aby opakování nevytvořilo další Hotline.
5. Po uložení znovu načtěte stejný čítač. Pokud je stále na původní hodnotě, pošlete přes `editlastinc_get` stejný rozsah včetně `domname=""` a do `lastvalue` zadejte text s pořadovým číslem bez prefixu roku, například `"354"`. Pokud čítač už dosáhl této hodnoty nebo vyšší, zachovejte aktuální hodnotu a ověřte, že přiřazená identifikace patří jedinému záznamu. Čítač nikdy nesnižujte. Závěrečným voláním `getlastinc_get` potvrďte uložený stav.

---

## 8. Práce s bloky z karty firmy

**Nabídky**, **Zakázky** a **Stroje** jsou v profilu DEMO databázové bloky vytvořené při implementaci. Konkrétní názvy, pole, statusy, číselné řady a role se mohou u různých zákazníků lišit. Postup otevření bloku, založení záznamu, výběru vazeb, uložení a kontroly je společný. **Smlouvy** v DEMO jsou naproti tomu [uživatelská tabulka u firmy](03_uzivatelske_tabulky_a_master_detail.md#5-práce-s-uživatelskou-tabulkou-na-kartě-firmy).

### Zakázky

1. Na kartě firmy v levém panelu **Karty u organizace** klikněte na název **Zakázky**. Zelené **+ Přidat** u nadpisu zakázek otevře formulář nového záznamu. V DEMO se předvyplnily **Číslo projektu**, **Zákazník**, status **příprava**, datum začátku a zodpovědná osoba. **Číslo projektu** a **Název** jsou označené jako povinné. Obnovovací šipka vedle čísla při zkoušce znovu nabídla stejné číslo.
2. Vyplňte **Název**. Nabídka **Výběr** u polí **Status** a **Zodpovědná osoba** zobrazí dostupné hodnoty. U data tlačítko **Dnes** doplní aktuální datum, tlačítko **Výběr** otevře kalendář a datum lze zadat i ručně. Po opuštění pole zkontrolujte zobrazenou hodnotu.
3. Tři tečky (**Vybrat**) u zákazníka otevřou výběr firem. U kontaktní osoby otevřou dialog s kontakty zákazníka v části **Odkazy na osoby**. V obou dialozích dvojklik vybere řádek. Křížek u kontaktní osoby vymaže výběr. Tlačítka **+** u zákazníka a kontaktní osoby otevřela formulář nové firmy, respektive nové osoby. Oba vložené formuláře byly při zkoušce zavřeny přes **Zrušit**.
4. V **Umístění** jsou pole **Ulice**, **Město**, **PSČ** a **Poznámka k umístění**. V **Rozpočtu** lze zadat **Smluvní cenu projektu**, **Sazbu práce** a **Ostatní náklady**. **Suma subdodávek**, **Hodiny práce z výkazů**, **Suma práce** a **Hrubý zisk** byly v testu jen pro čtení. Dole ve formuláři je **Poznámka** k celé zakázce.
5. Klikněte na **Uložit** a v mřížce na kartě firmy najděte zakázku podle čísla. Dvojklik na řádek otevře samostatnou kartu zakázky. Šipka u položky **Zákazník** v detailu otevře kartu firmy, odkud lze zakázku znovu najít a otevřít.
6. V otevřené zakázce ověřte **Detail**, **Umístění**, **Rozpočet** i **Poznámku**. Pokud některý údaj po založení chybí, otevřete odpovídající panel jeho tužkou a uložte změnu v samostatném formuláři. Čísla u názvů **Umístění** a **Rozpočet** ukazují, kolik polí je vyplněných.

Ověřeno 10. 12. 2026 u firmy **Práce Liberec** na zakázce **26-0005**. Po prvním uložení se v otevřené zakázce zobrazil status **realizace**, datum konce **18. 12. 2026**, vybraná kontaktní osoba a zadané částky. Umístění a poznámka se při první kontrole nezobrazily. Po uložení přes samostatné tužky a opětovném otevření ze seznamu byla ověřena všechna čtyři pole umístění i text poznámky. V rozpočtu zůstala smluvní cena **24 800 Kč**, sazba práce **850 Kč** a ostatní náklady **1 250 Kč**.

### Nabídky

1. Na kartě firmy v levém panelu **Karty u organizace** otevřete **Nabídky** a u nadpisu klikněte na zelené **+ Přidat**. V DEMO se předvyplnily **Číslo OP**, **Zákazník**, status **poptávka**, kategorie **rozpracováno** a zodpovědná osoba. Obnovovací šipka vedle **Čísla OP** znovu nabídla stejné číslo.
2. Vyplňte **Název** a **Datum začátku**. Z nabídek **Výběr** lze zvolit status, kategorii a zodpovědnou osobu. Tři tečky u pole **Kontaktní osoba** otevřou výběr kontaktů zákazníka. Dvojklik potvrdí vybranou osobu.
3. Pro vazbu na existující zakázku klikněte na tři tečky (**Vybrat**) v poli **Zakázka**. V mřížce vyhledejte správné číslo projektu a řádek potvrďte dvojklikem. Formulář nabídky pak v poli ukáže číslo a název zakázky. Tlačítko **+** ve stejném poli otevírá formulář nové zakázky. V DEMO se v něm zákazník nepředvyplnil. Vložený formulář byl při zkoušce zavřen tlačítkem **Zrušit**.
4. V **Detailu poptávky** lze vyplnit **Nabídkovou cenu**, **Termín realizace (plán)** a **Platnost nabídky**. Tlačítko **Dnes** doplní aktuální datum, tlačítko **Výběr** otevře kalendář a datum lze zadat i ručně. Formulář obsahuje dílčí události **Odeslání nabídky**, **Přijetí objednávky** a **Nezájem**. **Umístění** obsahuje ulici, město, PSČ a poznámku k místu. Samostatná **Poznámka** je pod panely.
5. Klikněte na **Uložit** a v seznamu na kartě firmy vyhledejte nabídku podle čísla OP. Dvojklik otevře detail. V poli **Zakázka** ověřte číslo projektu. Šipka vedle pole otevře přímo kartu propojené zakázky.

Ověřeno 10. 12. 2026 u firmy **Práce Liberec** na nabídce **26-N0002**. Po opětovném otevření zůstala uložená vazba na zakázku **26-0005** a šipka otevřela její detail. V nabídce zůstala cena **24 900 Kč**, plán realizace **18. 12. 2026**, platnost do **16. 12. 2026**, údaje o umístění a poznámka. U položky **Odeslání nabídky** se uložil zkušební termín v evidenci.

### Stroje a role firmy

1. Na kartě firmy v levém panelu **Karty u organizace** vyberte **Stroje** a u nadpisu stiskněte zelené **+ Přidat**. V DEMO se předvyplnila otevřená firma jako **Místo provozu**, status **v provozu**, kategorie **náš stroj** a aktuální uživatel jako **Technik**. **Vlastník stroje** byl při otevření prázdný.
2. Vyplňte **Model** a **Výrobní číslo**. Tři tečky u polí **Místo provozu** a **Vlastník stroje** otevřou výběr firem. Dvojklik potvrdí vybranou firmu. Křížek u vlastníka vymaže výběr. Tlačítko **+** u místa provozu otevřelo formulář nové firmy, který byl při zkoušce zavřen tlačítkem **Zrušit**.
3. Přes **Výběr** nastavte **Status**, **kategorii** a **Technika**. V DEMO byly dostupné stavy **v provozu**, **mimo provoz** a **zrušeno** a kategorie **náš stroj** a **cizí stroj**. Vyplňte data **Uvedení do provozu** a **Poslední servis**. Ikona **Dnes** doplnila aktuální datum, tlačítko **Výběr** otevřelo kalendář s výběrem dne. Datum šlo zadat i ručně.
4. V panelu **Parametry stroje** vyberte **Značku** kliknutím do pole s číselníkem. Tlačítko se třemi tečkami bylo v DEMO neaktivní. Doplňte **Rok výroby**, **Konec záruky**, **Příští servis**, **Interní zák.číslo** a **Typ servisní sml.** Pod panelem je **Poznámka** k celému stroji.
5. Klikněte na **Uložit** a dohledávejte záznam podle výrobního čísla. Pokud je stejná firma místem provozu i vlastníkem, zobrazí se v jejím seznamu dva řádky s různými hodnotami ve sloupci **Role**. Dvojklik na kterýkoli z nich v testu otevřel detail stejného stroje. Šipka u **Místa provozu** v detailu vedla zpět na kartu firmy.

Ověřeno 10. 12. 2026 u firmy **Práce Liberec** na stroji **DEMO – manipulační vozík** s výrobním číslem `DEMO-PL-20261210-01`. Po opětovném otevření zůstaly uložené obě role firmy, status **mimo provoz**, kategorie **cizí stroj**, identifikace, provozní údaje, všech šest parametrů a poznámka. V detailu byl ověřen poslední servis **10. 12. 2026**, v kalendáři zvolený příští servis **18. 12. 2026** a konec záruky **5. 1. 2028**.

### Příslušenství v detailu stroje

**Příslušenství** je uživatelská tabulka navázaná na konkrétní stroj. Při implementaci se konfiguruje podle zadání zákazníka, takže v jiném profilu mohou být odlišné sloupce, stavy i podmínky zobrazení polí. Ovládání vychází z [uživatelských tabulek](03_uzivatelske_tabulky_a_master_detail.md#5-práce-s-uživatelskou-tabulkou-na-kartě-firmy).

1. Na kartě firmy otevřete **Stroje** a dvojklikem vyberte stroj. Na jeho hlavní kartě najděte tabulku **Příslušenství** a klikněte na zelené **+ Přidat řádek** u jejího nadpisu.
2. V DEMO formulář nabízí **Stav**, **Název příslušenství**, **Výrobní číslo**, **Poznámku** a **Datum instalace**. Nový řádek měl stav **na stroji**. Po volbě **demontováno** se zobrazilo i **Datum demontáže**. Obě data lze kontrolovat ve sloupcích tabulky.
3. Po **Uložit** ověřte příslušenství v mřížce podle výrobního čísla. Dvojklikem otevřete řádek, kde lze údaje zkontrolovat nebo upravit a znovu uložit.

Ověřeno 10. 12. 2026 na stroji `DEMO-PL-20261210-01`. Řádek **DEMO – ochranná mřížka** s číslem `DEMO-PRISL-20261210-01` se po opětovném otevření zobrazil se stavem **demontováno**, datem instalace **9. 12. 2026** a datem demontáže **10. 12. 2026**.

### Dílčí událost v detailu nabídky

Dvojklik na řádek v **Nabídkách** firmy otevře detail záznamu. V DEMO se v něm zobrazila vazba na dříve vybranou zakázku. Šipka u položky **Zákazník** vede zpět na kartu firmy.

V panelu **Detail poptávky** otevřete úpravu tužkou. Dílčí událost **Odeslání nabídky** má vlastní typ, termín, příznak splnění a uživatele. Ikona **Dnes** doplnila termín a změna zůstala v panelu po uložení. Šlo o uložení termínu v evidenci. Během zkoušky se žádná nabídka e-mailem neposílala. Lupa u této položky bez nastaveného termínu otevřela prázdný překryv. Po zavření překryvu se dalo pokračovat v úpravě nabídky.

## Událost při změně tabulky u projektu

Uložení projektu a uložení řádku jeho uživatelské tabulky jsou dvě různé události. Pro první se `WEB_AfterPost` nastavuje v `NOTEBLOCK`, pro druhou v `TABSET.BASE_SET` v sekci `[BASE]`. Při zápisu do dodatku rozlišujte ID definice pole v ADDSET a ID uložené hodnoty v ADDITION. [Příklad pro Subdodávky](priklady/procedury/Fce_DEMO_SubdodavkyDPH.md) popisuje přepočet pouze pro příslušnou zakázku.
