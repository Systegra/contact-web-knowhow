# 03. Architektura uživatelských tabulek (Subsystém TABSET) a Master-Detail

Tento dokument detailně popisuje vnitřní databázovou architekturu NexusDB pro tvorbu dynamických uživatelských tabulek (subsystém `TABSET`), jejich Master-Detail relace, řízení workflow pomocí pole `COLOR` a obousměrné provázání subjektů.

---

## 1. Databázová struktura subsystému TABSET

Uživatelské tabulky umožňují rozšiřovat hlavní entitu Organizace (i další entitní typy) o strukturované 1:N agendy (např. *Firemní flotila*, *Fakturace*, *Slevy / Individuální ceníky*, *Kontrakty*).

### Přehled klíčových databázových tabulek:
* **`TABSET` (Definice tabulky):** 
  * Zakládací tabulka uchovávající metadata o tabulce.
  * Složený unikátní klíč: **`CPCT`** (číslo profilu, např. `1000`) + **`CT`** (unikátní číslo tabulky v rámci profilu).
  * **`ID` (Identifikátor entity):** Určuje, ke které agendě tabulka patří (`1` = Firmy/Organizace, `2` = Osoby, `3` = Události, `4` = Projekty/Bloky, `7` = Uživatelé).
  * **`BASE_SET`:** Konfigurační INI blok (BLOB Wide Memo) obsahující pravidla, chování, tiskové šablony a skripty.
* **`TABDEF` (Definice sloupců):**
  * Obsahuje definice jednotlivých polí (sloupců) uživatelské tabulky.
  * Určuje název (`NAME`), typ (`TYP`), pořadí (`PORADI`), viditelnost (`VISIBLE`), editovatelnost (`READONLY`) a rozšířené podmínky.
* **`TABROW` (Core datová tabulka – Optimalizovaný řádek):**
  * Základní řídicí tabulka pro fyzické ukládání dat.
  * Obsahuje fixní sadu předpřipravených generických sloupců (`TEXT1`, `TEXT2`, `NUMBER1`, `NUMBER2`, `DATE1`, `DATE2`, `COLOR`, `IDENT` atd.), které se na aplikační úrovni na základě `TABDEF` logicky přejmenovávají.
* **`TABDATA` (Rozšíření datových polí):**
  * Přetékající/rozšiřující tabulka pro dynamická pole, která se nevejdou do fixní struktury `TABROW`.
  * Hodnoty se ukládají jako textový řetězec (`VALUE` - VARCHAR) a na aplikační úrovni se přetypovávají (castejí) podle formátu z definice.
  * Vazba na konkrétní řádek je realizována přes relaci `CPCR` / `CR`.
* **`TABFILES` & `TABMEMO` (Přílohy a dlouhé texty):**
  * **`TABFILES`:** Ukládá soubory a dokumenty vázané k řádku tabulky (`FILE_PATH`, `FILE_NAME`, `FILE_SIZE`).
  * **`TABMEMO` / `TIMEMEMO`:** Uchovává rozsáhlé textové zápisy, poznámky a HTML obsahy vázané na řádek `TABROW`.

---

## 2. Hierarchie Master-Detail a podřízené tabulky

Uživatelské tabulky podporují vícenásobné zanoření (např. Nadřízená tabulka *Fakturace* -> Podřízená tabulka *Položky faktury*).

### Technická vazba rodič-dítě:
* Podřízená tabulka má ve svém záznamu v tabulce **`TABSET`** vypleštěná pole **`PARENT_CPCT`** a **`PARENT_CT`**, která směřují na nadřízenou tabulku.
* **Uživatelské rozhraní (CONTACT Web):** V horní části modálního okna/formuláře se zobrazuje a edituje hlavičkový záznam (Master), zatímco v dolní části je přímo integrovaná mřížka s podřízenými řádky (Detail), kde lze položky okamžitě přidávat nebo upravovat.

---

## 3. Význam a pokročilá logika pole `COLOR` (Stav)

Pole **`COLOR`** uchovává stav řádku tabulky (např. *Založená*, *Připravená do Pohody*, *Vyúčtovaná v Pohodě*, *Storno*) a v systému zastává 3 klíčové funkce:

1. **Vizuální rozlišení a status:** Barevně rozlišuje řádky v přehledových mřížkách (gridech).
2. **Zamčení záznamu (`LOCK_WEB` / INI):** 
   * Umožňuje definovat stavy, při kterých se formulář automaticky uzamkne proti změnám (např. schválená či vyúčtovaná faktura).
   * Lze definovat výjimky pro konkrétní uživatelské skupiny, které mohou data upravovat i v zamčeném stavu.
3. **Podmíněné zobrazování polí:** 
   * Umožňuje dynamicky skrývat nebo zobrazovat ostatní pole formuláře v závislosti na zvoleném stavu (např. pole *Datum ukončení* se zobrazí pouze tehdy, je-li stav přepnut na *Ukončený*).

---

## 4. Obousměrná vazba přes pole Subjekt (`ID1`, `CPCX1`, `CX1`)

Pro provázání tabulkového řádku s jinou entitou (Firma, Osoba, Projekt/Smlouva) se používá trojice polí v `TABROW`:
* **`ID1`:** Typ cílového subjektu (`1` = Firma, `2` = Osoba, `4` = Projekt/Blok).
* **`CPCX1` + `CX1`:** Profil a ID konkrétního záznamu cílového subjektu.

### Princip obousměrné viditelnosti (Bidirectional Link):
Díky této architektuře je vytvořený vztah viditelný z obou stran:
* **Z pohledu Organizace:** V detailu firmy vidím přehled všech jejích faktur a u každé faktury odkaz na příslušnou smlouvu.
* **Z pohledu Projektu / Smlouvy:** Při otevření detailu konkrétní smlouvy systém automaticky načte a zobrazí všechny faktury, které na tuto smlouvu přes pole `CX1` odkazují.

---

## 5. Práce s uživatelskou tabulkou na kartě firmy

**Smlouvy** v DEMO jsou uživatelská tabulka u firmy vytvořená při implementaci. Jiné profily mohou mít jiný název, sadu sloupců a číselníků. Karta tabulky pracuje s řádky navázanými na otevřenou firmu. Pro srovnání v DEMO fungují **Nabídky**, **Zakázky** a **Stroje** jako [samostatné databázové bloky](09_databazove_bloky_a_projekty.md#8-práce-s-bloky-z-karty-firmy).

1. Na kartě firmy vyberte v levém menu **Smlouvy**. Kliknutím na zelené **+** v liště tabulky otevřete formulář nového řádku.
2. V DEMO se vyplňuje **Stav**, **Typ**, **Předmět**, **Datum podpisu**, **Datum ukončení** a **Poznámka**. Ověřená zkušební kombinace byla **Platná** a **Servisní**. Přílohu lze přidat do pole **Dokument** i po založení řádku.
3. Klikněte na **Uložit** a zkontrolujte nový řádek přímo v tabulce. Pod záhlavím sloupců jsou filtry. Tlačítko ve tvaru přeškrtnutého osmiúhelníku slouží ke zrušení filtru.
4. Ikona tří sloupců otevře **Výběr sloupců**. Zaškrtnutím lze zobrazit i další sloupce, například **Datum vytvoření**, **Položku vytvořil**, **Datum editace** a **Naposledy editoval**.
5. Nabídka se třemi tečkami obsahuje **Přehled** a **Exportovat do XLS**. Export nabídne **Aktuální stránku** nebo **Všechny řádky**. Volba **Aktuální stránku** při zkoušce vytvořila sešit `Smlouvy.xlsx` s listem `CONTACT Web`.

### Příloha na existujícím řádku

1. Na kartě firmy v levém panelu **Karty u organizace** klikněte na název **Smlouvy** a dvojklikem otevřete příslušný řádek.
2. V poli **Dokument** klikněte na tři tečky (**Přidat**), vyberte soubor a zkontrolujte, že formulář ukazuje jeho název. Klikněte na **Uložit** a ověřte, že se název souboru zobrazí ve sloupci **Dokument**. Pokud uložení v otevřeném formuláři není dostupné, znovu otevřete řádek z karty firmy a zkontrolujte stav tlačítka.
3. Dalekohled **Zobrazit** ve sloupci **Dokument** otevřel uložené PDF na samostatné kartě v Chromu. Pro stažení znovu otevřete detail řádku a v poli **Dokument** klikněte na ikonu šipky dolů.
4. Pro kontrolu exportu zvolte v liště tabulky **⋯ → Exportovat do XLS → Aktuální stránku**. V sešitu najděte záznam podle sloupce **Předmět** a zkontrolujte název souboru ve sloupci **Dokument**.

Ověřeno 10. 12. 2026 v profilu DEMO na kartě firmy **Práce Liberec**. Na existujícím řádku **DEMO – test evidence smlouvy** zůstala po opětovném otevření příloha `DEMO-zkusebni-dokument.pdf`. Chrome zobrazil její jedinou stránku s testovacím identifikátorem. PDF stažené z uloženého řádku mělo shodný otisk SHA-256 s výchozím souborem. Po uložení obsahoval export `Smlouvy.xlsx` na listu `CONTACT Web` zkušební řádek i název PDF ve sloupci **Dokument**.

### Přehled napříč firmami
- **Přehled** z nabídky se třemi tečkami otevře širší přehled tabulky se sloupcem **Firma**. Tentýž přehled byl v DEMO dostupný přes **Pohledy → Možnosti → Přehledy** dvojklikem na položku **Smlouvy**.
- V přehledu klikněte na šipku za názvem firmy. Otevře se karta organizace, ke které řádek patří.

## 6. Přepočet součtu u vlastníka po uložení řádku

V `TABSET.BASE_SET` lze v sekci `[BASE]` nastavit `WEB_AfterPost`. Pro součet za zakázku omezte `TABROW` podle `ID, CPCT, CT, CPCX, CX`. Sloupec s vyplněným `TABDEF.FIELDNAME` může ležet přímo v `TABROW`. Hodnoty z `TABDATA` připojte přes `CPCR, CR` a vyberte správný dodatek. [Příklad zápisu do rozpočtu zakázky](priklady/procedury/Fce_DEMO_SubdodavkyDPH.md) ukazuje obě větve zápisu do `ADDITION`.

## 7. Nastavení tabulek pro web a kontrola prvního uložení

V `TABSET.BASE_SET` se nastavuje chování celé tabulky. V `TABDEF.BASE_SET` se nastavuje jednotlivé pole. Při úpravě doplňte klíče do existující sekce `[BASE]` a zachovejte ostatní sekce včetně podmínek podle barvy.

### Ověřeno v CONTACT Web v261125 na kopii profilu půjčovny 22. 12. 2026

| Příznak | Co zkontrolovat |
|---|---|
| Katalog vrací množství na nulu | V obou podtabulkách nabídky bez kontroly zásob se použily `ProductCount=0` a `GoBellowStock=1` spolu s `ShowLines=1` a `ParentDelete=1`. Zápis `GoBellowStock` je záměrný. `GoBellowStock=1` umožňuje vybrat libovolné množství bez ohledu na stav skladu a vypíná automatický odečet zásoby. U tabulek se skutečnými skladovými pohyby nejprve ověřte pravidla skladu. |
| Hlavička je jeden dlouhý formulář | U souvisejících polí v `TABDEF` nastavte stejnou hodnotu, např. `Skupina=Celkem`. Podmínky viditelnosti podle typu nebo barvy zůstávají samostatné. |
| Po zadání 10 % se sleva počítá jako 0,1 % | Zkontrolujte `TABDEF.TYP` i skutečnou hodnotu v `TABDATA`. V testu pole typu celé číslo (`20`) uložilo `0.1`. Po přepnutí na procenta (`30`) a novém zadání uložilo `10`. Prověřte dřívější hodnoty odděleně. Změna definice sama staré řádky nepřepočítala. |
| Sazba DPH se zobrazí jako 2100 % nebo je částka DPH stále 21 | Rozlište procentní sazbu a peněžní částku. U sazby ověřte typ Procenta a výchozí hodnotu. Pevnou sazbu neukládejte jako výchozí částku daně. V testu při základu 400 a sazbě 21 % vyšla DPH 84. |
| Uloží se pouze hlavička s názvem PDF | Prověřte výsledek přenosu souboru, skutečnou cestu po dosazení značek a zápis podřízených řádků. V testu přenos do neexistující podsložky skončil HTTP 400, ačkoli v `TABFILES` již byl odkaz. Před opakováním zkontrolujte existující hlavičku. |

[Postup od založení projektu po společné uložení přílohy a dvou podtabulek](Pujcovna/nabidky.md) zahrnuje také kontrolu částek v CP6. Pro již uložený doklad viz [registraci šablony, automatický převod do PDF a vazbu na pole Dokument](12_tisk_pdf.md#tisk-nabídky-do-pdf).

### Další volby podle dodané konfigurace

Následující volby pocházejí z podkladů ke konfiguraci webu. V uvedeném testu nabídek se jednotlivě neověřovaly. Jména polí, číselné klíče a katalogová čísla v příkladech nahraďte hodnotami příslušného profilu.

| `TABSET.BASE_SET` • sekce `[BASE]` | Použití |
|---|---|
| `TimelineChart=1` | Graf vytíženosti uživatelů z polí `DATE1`, `DATE2` a `SUBJECT1` u uživatelské tabulky. |
| `OffersGroup=TABDATA_12345_335` | Cílové pole pro verzi objednávky při výběru produktů. |
| `Columns=MNOZSTVI,PRODEJ_CENA_CZK` | Sloupce zobrazené při výběru produktů. |
| `Currency=1` | Převzetí měny pro Excel z pole typu Produkt.Měna v nadřízené tabulce. |
| `DefaultProducts` | Katalogová čísla výchozích položek podtabulky oddělená středníkem. |
| `ShowColorbar=1` | Tlačítka barev v horní liště. |
| `ShowPrintButton=1`, `PrintTitle=Výplatní páska` | Tlačítko tisku a nadpis tabulky při tisku. Každý klíč patří na vlastní řádek. |
| `Username=EmailFromName` | V uživatelské tabulce zobrazit jméno z `EmailFromName` místo `FULLNAME`. |
| `FormType=2` | Formulář dotazníku. |
| `ItemsFromTable=1_12345_16` | Seznam hodnot čerpaný z tabulky. |
| `LoginCheck=1` | Potvrzení hesla při editaci. |

| `TABDEF.BASE_SET` • sekce `[BASE]` | Použití |
|---|---|
| `Layout=H` | Vodorovné zobrazení pole typu Seznam-nový. |
| `ExportName=Množ.` | Vlastní název sloupce při exportu do Excelu. Klient v261229 jej používá i pro [záhlaví tabulky v DOCX a navazujícím PDF](12_tisk_pdf.md#exportname-v-tisku-nabídky). Název pole ve formuláři se nemění. |
| `Html=1` | Dlouhá poznámka v `TABMEMO` ve formátu HTML. |

## 8. Akce v editačním formuláři tabulky

V CONTACT Web **v261229** se tlačítka pro editovaný řádek definují v `TABSET.BASE_SET` příslušné tabulky. Text za `ACTION_` je název tlačítka. Příklad předpokládá existenci obou [SQL funkcí pro načtení dat](11_funkce_procedury_a_vypocty.md#loadfields-a-loadrows) a podtabulky `1000_5`.

```ini
[ACTION_Načíst díly z objednávky]
SetField=INSPECTOR.TEXT1=Servisní zakázka
SetField=INSPECTOR.NUMBER1=100
SetField=INSPECTOR.DATE1=0
SetField=INSPECTOR.DATE2=7
SetField=INSPECTOR.1964_25=5
LoadFields=WEB_NacistHlavickuObjednavky
LoadRows=1000_5;WEB_NacistPolozkyObjednavky;OnlyEmpty
SetField=INSPECTOR.COLOR=6869368
```

- Zachovejte pořadí, opakované klíče, přesný zápis příkazů a konce řádků CRLF. Komentáře za hodnotou vynechte. Klient čeká na dokončení každého kroku. Jestliže `LoadFields` vrátí `NUMBER1=1500`, přepíše předchozích 100.
- `SetField` zapisuje do formuláře. Pro datum typu `50` je hodnota posun ve dnech od dneška, tedy 0 pro dnešek a 7 pro datum za týden. U dodatku odpovídá `INSPECTOR.1964_25` poli `TABDATA_1964_25`. Barvu typu `21` zadávejte jako číslo.
- Dostupnost lze omezit v `TABDEF.BASE_SET` pole `COLOR` v sekci `[ACTIONS]` například pomocí `ColorActions_65535=Načíst díly z objednávky`. Více názvů oddělte čárkou bez přidaných mezer. Chybějící klíč pro barvu výběr akcí neomezí.
- Akce s načítáním vyžaduje povolené ukládání formuláře. `LoadRows` vyhledá podtabulku podle `CPCT_CT`, může otevřít její kartu a čeká na načtení řádků. Před vložením volá výpočty dodatků. Ověřte výsledek ve formuláři a po uložení znovu načtěte doklad.

### Režimy LoadRows

Pro jedno načtení vyberte **jednu** z následujících variant. Každý další řádek `LoadRows` v akci je další samostatný příkaz.

| Příkaz | Chování |
|---|---|
| `LoadRows=1000_5;WEB_NacistPolozkyObjednavky` | Výchozí režim `OnlyEmpty`. |
| `LoadRows=1000_5;WEB_NacistPolozkyObjednavky;OnlyEmpty` | Pokud už v cíli existuje řádek, klient přeskočí i volání této funkce. |
| `LoadRows=1000_5;WEB_NacistPolozkyObjednavky;Append` | Přidá všechny vrácené položky včetně duplicit. |
| `LoadRows=1000_5;WEB_NacistPolozkyObjednavky;Missing;IDENT.KATALOG` | Přidá jen první výskyt každého dosud chybějícího katalogového čísla. Existující řádky neaktualizuje. |

`Missing` prochází cestu ke klíči v naformátovaném řádku. Zde jde o vlastnost `KATALOG` objektu `IDENT`. Chybějící klíč, `null`, prázdný řetězec nebo objekt místo hodnoty v načítané položce vyvolá chybu. Číslo a text se stejnými číslicemi jsou různé klíče.

**Izolovaný test v261229 ze dne 29. 12. 2026.** Pro vstup A, A, B se dvěma různými termíny A zůstaly po dvou načteních v režimu `OnlyEmpty` tři řádky, při `Append` šest a při `Missing;IDENT.KATALOG` pouze první A a B. Test použil skutečnou obsluhu příkazů s náhradou SQL, formátování a datové tabulky. Zápis do databáze nebyl součástí testu. Viz [přenos položek nabídky](Pujcovna/migrace.md#načtení-položek-nabídky-do-dokladu).
