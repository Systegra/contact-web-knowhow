# 02. Organizace, Dodatky (ADDSET) a Přístupová práva

Tento dokument popisuje konfiguraci agendy Organizací (Firem), architekturu vlastních polí (Dodatků) a logiku přístupových práv v systému **Databox CONTACT Web**.

---

## 1. Koncept Organizace a Vlastníka (Obchodník)

### Terminologie
V systému se dříve používal pojem *Firma*, nicméně pro pokrytí univerzálních potřeb zákazníků (školy, úřady, neziskové organizace, státní instituce) se pracuje s obecným konceptem **Organizace / Subjekt**. Názvosloví v UI je plně konfigurovatelné.

### Vlastník Organizace (`DOMNAME`)
Každá Organizace (stejně jako Osoba, Projekt nebo Událost) má právě jednoho primárního vlastníka:
* **Identifikace:** V databázi je vlastník reprezentován pomocí pole **`DOMNAME`** (přihlašovací doména uživatele), což je hlavní uživatelský index.
* **Pojmenování v UI:** V rozhraní se pole zobrazuje typicky jako *Obchodník*, *Správce kontaktu* nebo *Vlastník*.

---

## 2. Řízení přístupových práv a viditelnosti podle Vlastníka

Pole vlastníka (`DOMNAME`) slouží jako primární filtr pro řízení přístupu a viditelnost záznamů:

1. **Globální viditelnost:** Uživatel vidí a upravuje všechny Organizace v databázi.
2. **Omezení edice:** Uživatel vidí všechny Organizace, ale upravovat může pouze ty, kde je zapsán jako vlastník.
3. **Striktní privátní režim:** Uživatel vidí výhradně Organizace, u kterých je přihlášen jako vlastník (`DOMNAME`). Cizí organizace jsou v adresáři skryté.

### Příklady INI konfigurace práv:
* **`PROFILSET.SET_FIRM -> [ICON_SECURITY]`**:
  * `Secured=2,5,3` – Zabezpečené ikony/statusy (pro přístup k detailu firmy musí mít běžný uživatel danou ikonu povolenou v `USERSET.SET_FIRM.ICON_SECURITY.Secured`). U ikony 5 má `Secured` přednost před `Confidential`.
  * `Confidential=4,6,5` – Důvěrné ikony (kontrola projde, pokud je přihlášený uživatel vlastníkem firmy, vlastník patří do skupiny povolené tomuto uživateli nebo firma nemá vlastníka).
* **`PROFILSET.SET_FIRM -> [RIGHT]`**:
  * `Enabled=1`, `HideUnauthorized=1` – Skrytí neautorizovaných firem z přehledu.
* **`USERSET.SET_FIRM -> [RIGHTS]`**:
  * `BasicEdit=1` – Povoluje úpravu statusu, kategorie a poznámky i v režimu čtení. Pro jednotlivá pole mají přednost výslovně nastavená práva `StatusQuickEdit`, `CategoryQuickEdit` a `DescriptionQuickEdit`.
* **`USERSET.SET_USER -> [RIGHTS]`**:
  * `HeadOfGroups=1000_3343` – Povoluje uživateli měnit vlastníka firmy, pokud stávající vlastník patří do dané skupiny.

---

## 3. Architektura Dodatků (Tabulka `ADDSET`)

Dodatky představují custom doplňková pole pro různé agendy.

### Struktura tabulky `ADDSET`:
* **`ID` (Určení subjektu):**
  * `41` = **Firmy / Organizace**
  * `42` = Osoby
  * `43` = Události
  * `44` = Projekty / Bloky
  * `47` = Uživatelé
* **`CPCM` + `CM` (Složený klíč):** `CPCM` odkazuje na číslo profilu (`PROFIL_CP`, např. `1000`), `CM` je unikátní pořadové číslo dodatku v rámci profilu.
* **`CPCC` + `CC` (Vazba na číselník):** Pro doplňková pole typu výběrový seznam tvoří relaci do tabulky `CATEGORYTREE`.
* **`DESC`:** Název doplňkového pole v UI (např. *Servisní smlouva*, *KAM*, *Počet strojů*).
* **`TYP`:** Datový formát a ovládací prvek (text, číslo, datum, seznam, checkbox, poznámka apod.).
* **`VISIBLE` / `READONLY`:** Příznaky viditelnosti a zamezení editace.
* **`PORADI`:** Pořadí zobrazení na formuláři.

### Detailní nastavení v INI poli `BASE_SET` (tabulka `ADDSET`):
* **`[BASE]`**: `Hint=`, `Required=1`, `SumEnabled=0`, `DefValue=`, `Hypertext=1`.
* **`[EXTENDED]`**: `PswGen=1` (generování hesla), `EmailFromConnect=1` (převzetí e-mailu ze spojení), `TableViewer=...` (zobrazení navázané tabulky).
* **`[STORED_FUNCTION]`**: `Name=...` (vypočítávaná hodnota ze zadané funkce nebo suma z podtabulky).
* **`[WEB_VALIDATION]`**: `Rule=>0` (validace vstupní hodnoty).

---

## 4. Zobrazení Dodatků v Uživatelském Rozhraní

1. **Uživatelská viditelnost:** V nastavení uživatele (`USERSET`) lze definovat, které konkrétní dodatky se danému uživateli zobrazují na hlavní kartě adresáře.
2. **Seskupení do Akordeonů:** Dodatky lze řadit do skupin (definovaných v tabulce kategorií), které v UI tvoří samostatné rozbalovací panely (akordeony).
3. **Výchozí panel „Dodatečná pole“:** Pokud dodatek není zařazen do žádné vlastní skupiny, systém jej automaticky vykreslí ve výchozím panelu s názvem **Dodatečná pole** (např. *Dodatečná pole (7/15)*).

---

## 5. Založení organizace a kontaktní osoby v CONTACT Web

Postup je ověřený v profilu DEMO. Názvy agend, nabídky číselníků a dodatečná pole se mohou lišit podle nastavení profilu.

### Otevření formuláře a doplnění údajů podle IČO

1. Na horní liště otevřete **Firmy** a zůstaňte v seznamu firem. Pokud máte otevřenou kartu konkrétní firmy, vraťte se nejprve do seznamu. Vlevo klikněte na zelené **+ Přidat** a vyberte **Organizace**. Stejný formulář otevřete stejnou volbou přímo z hlavní **Domovské stránky**.
2. Pokud IČO znáte, zadejte ho do pole **IČO**. Pokud ho neznáte, zadejte do pole **Firma** obchodní název a klikněte na lupu na konci řádku. Aplikace otevře výsledky vyhledávání v ARES v další záložce. Ověřte správný subjekt podle názvu a sídla a přeneste jeho IČO do formuláře.
3. Klikněte na tlačítko na konci řádku **IČO**. V DEMO má nápovědu **Přepsat informace o organizaci z Zivefirmy.cz**. Zkontrolujte doplněný název a adresní údaje.
4. Pokud doplněný název obsahuje právní formu, vyberte odpovídající položku v poli **Právní forma** pod názvem a právní formu z pole **Firma** odstraňte. Například zadejte **Ukázková firma** do pole **Firma** a vyberte **s. r. o.** v číselníku právních forem. Aplikace z obou polí sestaví zobrazovaný název.
5. Podle potřeby vyberte **Vlastník**, **Status** a **Kategorie**.

### Spojení, dodatečná pole a fakturační adresa

- V panelu **Spojení u organizace** vyplňte ověřené firemní údaje. V DEMO jsou k dispozici **Mobil**, **Telefon**, **E-mail**, **Web** a **Datová schránka**.
- V panelu **Dodatečná pole** vyplňte údaje podle konfigurace profilu. V DEMO jsou například **Potenciál**, **Obor činnosti**, **Smlouva**, **Obchodní podmínky** a **Příští kontakt**.
- Pokud chcete vyplnit samostatné fakturační údaje, rozbalte panel **Fakturační adresa** a zaškrtněte **Fakturační adresa**. Doplňte **Název dle OR**, **Ulice FA**, **Město FA** a **PSČ FA**. Pole **Poznámka FA** použijte podle potřeby.
- Při doplňování z webu ověřte zdroj podle IČO nebo sídla. Nedohledané údaje ponechte prázdné.

### Kontaktní osoba a ověření po uložení

1. Ve spodní části téhož formuláře rozbalte panel začínající **Příjmení Jméno**. Po otevření má nadpis **Osoba**.
2. Vyplňte povinná pole **Priorita** a **Příjmení**. Pro běžnou kontaktní osobu v DEMO vyberte **1-kontaktní osoba**. Doplňte **Jméno**, případně titul, oddělení a funkci.
3. V samostatném panelu **Spojení u osoby** zadejte ověřený mobil, e-mail nebo jiné spojení konkrétní osoby. Obecné firemní spojení patří do panelu **Spojení u organizace**. U osoby jej použijte, pokud má záměrně sloužit i jako spojení na danou osobu.
4. Klikněte na **Uložit** ve formuláři organizace. Na otevřené kartě firmy v panelu **Kontakty** ověřte, že je osoba v seznamu uvedena se správným jménem a funkcí.

Po založení také rozbalte **Fakturační adresu** a **Dodatečná pole** a zkontrolujte hodnoty na uložené kartě. Při zkoušce v DEMO se nepřenesly textové údaje fakturační adresy a text pole **Obchodní podmínky**. Chybějící údaje lze doplnit tužkou v záhlaví příslušného panelu, uložit a znovu zkontrolovat.

Související kapitola popisuje [agendu Osoby a vazby osob na firmy](06_agenda_osoby_person.md).

---

## 6. Přidání spojení a kontaktní osoby z karty firmy

V agendě **Firmy** otevřete kartu existující firmy a rozbalte panel **Kontakty**. V jeho modré liště jsou dvě tlačítka se znaménkem plus. Telefon se znaménkem plus přidává spojení přímo k firmě. Silueta osoby se znaménkem plus zakládá novou kontaktní osobu a rovnou ji přiřadí k otevřené firmě.

### Přidání dalšího spojení na firmu

1. V modré liště **Kontakty** klikněte na ikonu **telefonu se znaménkem plus**.
2. Zkontrolujte název firmy ve formuláři a vyplňte požadované pole. V DEMO jsou k dispozici **Mobil**, **Telefon**, **E-mail**, **Web** a **Datová schránka**. Pokud přidáváte například druhý firemní e-mail, stačí vyplnit **E-mail**.
3. Klikněte na **Uložit**. V panelu **Kontakty** zkontrolujte, že nové spojení přibylo mezi firemními spojeními vedle těch dosavadních.

### Přidání další kontaktní osoby

1. V modré liště **Kontakty** klikněte na ikonu **osoby se znaménkem plus**.
2. V panelu **Osoba** vyberte hodnotu v povinném poli **Priorita** a vyplňte povinné **Příjmení**. Doplňte **Jméno** a podle potřeby titul, funkci nebo oddělení. V DEMO lze pro další osobu vybrat například prioritu **4-další osoba**.
3. V panelu **Spojení u osoby** doplňte její kontaktní údaje, například e-mail. Potom klikněte na **Uložit**.
4. Na kartě firmy v panelu **Kontakty** najděte novou osobu podle jména. Rozbalte její položku a ověřte, že se zadané spojení zobrazuje v detailu osoby.

### Rozšiřující údaje a poznámka u spojení

1. V dialogu **Přidat spojení** zadejte například telefon.
2. Klikněte na **tři tečky na konci řádku Telefon**. V rozšířeném dialogu jsou v DEMO pole **Prefix**, **Telefon**, **Kategorie** a **Poznámka**.
3. Doplňte požadované hodnoty. Pokud zadáváte mezinárodní předvolbu do pole **Prefix**, zadejte zbývající číslo do pole **Telefon**.
4. Klikněte nejprve na **Uložit** v rozšířeném dialogu a potom znovu na **Uložit** v hlavním formuláři spojení.
5. Na kartě firmy ověřte, že se v panelu **Kontakty** zobrazuje celé telefonní číslo spolu s kategorií a poznámkou.

### Filtrování kontaktů lupou

1. Klikněte na **lupu** v modré liště **Kontakty**. Otevře se pole **Vyhledat**.
2. Zadejte část jména osoby, telefonního čísla nebo firemního e-mailu. Panel se filtruje už při psaní. V DEMO se například podle posledních čtyř číslic našlo firemní telefonní spojení. Samostatnou zkouškou se podle e-mailu uloženého pouze v rozbaleném detailu osoby tato osoba nenašla.
3. Smažte hledaný text, aby se znovu zobrazil celý seznam. Dalším kliknutím na lupu pole zavřete.

### Přechod z firmy na kartu osoby

V panelu **Kontakty** na kartě firmy rozbalte osobu. Za jejím jménem klikněte na **ikonu šipky vystupující ze čtverce**. Otevře se hlavní karta osoby, kde v panelu **Kontakty** uvidíte vazbu na firmu. [Přechod zpět z karty osoby](06_agenda_osoby_person.md#5-přechod-z-osoby-na-kartu-firmy) funguje přes stejnou ikonu u názvu rozbalené firmy.

---

## 7. Další ovládání karty organizace

Položky pod **Karty u organizace** se konfigurují při implementaci. V profilu DEMO jsou **Smlouvy** příkladem [uživatelské tabulky u firmy](03_uzivatelske_tabulky_a_master_detail.md#5-práce-s-uživatelskou-tabulkou-na-kartě-firmy). **Nabídky**, **Zakázky** a **Stroje** jsou příklady [databázových bloků](09_databazove_bloky_a_projekty.md#8-práce-s-bloky-z-karty-firmy). V dalších implementacích se mohou lišit názvy, pole a dostupné karty. Základní postup přidávání, výběru a ukládání zůstává stejný pro daný druh agendy.

### Poznámka a odkazy z hlavní karty

- V panelu **Poznámka** klikněte na tužku, zadejte text a klikněte na **Uložit**. Ikony kalendáře a hodin vloží do textu aktuální datum, respektive čas. Po uložení se text zobrazí přímo v panelu.
- Kliknutím na číslo **IČO** v záhlaví otevřete nabídku odkazů na **ARES**, **Veřejný rejstřík**, **Insolvenční rejstřík**, **Živnostenský rejstřík** a **Živéfirmy.cz**. Odkazy používají IČO z otevřené karty. Ikona mapy u adresy vede na vyhledání adresy v mapě.
- Na kartě firmy obsahuje zelené **Přidat** samostatné volby **Osoba** a **Odkaz na osobu**, stejně jako **Organizace** a **Odkaz na organizaci**. Pro prázdný formulář nové firmy začněte ze seznamu firem nebo z domovské stránky. Volba **Organizace** přímo na otevřené kartě v DEMO otevřela formulář s předvyplněnými údaji stávající firmy.

### Odkaz na existující osobu nebo organizaci

1. Pro přiřazení existující osoby zvolte **Přidat → Odkaz na osobu**. Vyhledejte osobu tlačítkem na konci řádku **Osoba**, zvolte povinnou **Prioritu** a podle potřeby vyberte **Funkci** a **Oddělení**. Po uložení se osoba s rolí zobrazí v **Kontaktech** firmy.
2. Pro vazbu mezi firmami zvolte **Přidat → Odkaz na organizaci**. Formulář předvyplní **Aktuální organizaci**. Vyberte **Protějšek**, vyplňte popisek **Vztah** pro každou stranu a podle potřeby nastavte číselnou **Prioritu**.
3. Po uložení ověřte, že se v **Kontaktech** zobrazí navázaná organizace s prioritou a popiskem vztahu k protějšku.

### Zatřídění firmy do stromu

1. V levém menu otevřete **Karty u organizace → Zatřídění** a klikněte na zelené **+ Přidat**.
2. Rozbalovacím trojúhelníkem otevřete požadovanou větev. Klikněte na konkrétní uzel a zkontrolujte nadpis **Vybrané zatřídění**. V DEMO byla ověřena větev **2. Kategorie → produkt 1**.
3. V části **Přidat následující subjekty do zatřídění** označte firmu. Dialog nabízí i navázané osoby, které lze přiřadit samostatně. Klikněte na **Uložit** a ověřte cestu k uzlu v mřížce.
4. Tužka u řádku zatřídění otevře poznámku k této konkrétní vazbě. Po uložení se poznámka zobrazí vedle cesty k uzlu.
5. **Lupa** otevře stromový filtr. Vyberte uzel a potvrďte **OK**. V DEMO výběr nadřazené větve nezobrazil řádek zatříděný do podřízeného uzlu. Filtr vrátíte do výchozího stavu tlačítkem s přeškrtnutým osmiúhelníkem.

### Oprava záhlaví, existujícího spojení a kopírování

- Tužka v záhlaví firmy otevře formulář organizace s uloženými hodnotami. V DEMO byla ověřena změna **Statusu** a jeho zobrazení v záhlaví po uložení. Modré tlačítko **Opravit** na kartě nabízí položky **Organizace**, **Poznámka**, **Spojení** a **Dodatečná pole**.
- Chcete-li upravit konkrétní existující spojení, rozbalte jeho řádek v **Kontaktech** a použijte tužku u spojení. Otevře se formulář s poli **Prefix**, **Spojení**, **Kategorie** a **Poznámka**. Po uložení zkontrolujte hodnotu přímo na řádku. Při zkoušce úpravy webového spojení se delší kategorie zkrátila na 10 znaků. Krátký popisek se uložil celý.
- Ikona schránky v rozbaleném řádku zkopíruje hodnotu spojení. Po akci se v DEMO zobrazilo **Zkopírováno do schránky**.
- Volba **Opravit → Spojení** v DEMO otevřela formulář s prázdnými poli. Uložený zkušební web se přidal jako další spojení a původní web zůstal v seznamu.
- Boční nabídka **Akce** zobrazila volby **Převzít vlastníka** a **Uvolnit vlastníka**. Samotné změny vlastnictví těmito příkazy se při zkoušce neprováděly.

### Pohledy a přehledy z levého menu

1. V levém menu vyberte **Pohledy → Možnosti**. Stránka ukáže seznam **Pohledy** a seznam **Přehledy**. Existující pohled v levém menu lze otevřít kliknutím na jeho název.
2. Pro nový pohled klikněte na zelené **+** u seznamu **Pohledy** a zadejte **Název pohledu**. Návrhář v DEMO rozděluje dostupná pole do skupin **Firmy**, **Dodatečná pole** a **Spojení**.
3. Zaškrtněte požadované sloupce. Pokud potřebujete přednastavený filtr, zadejte hodnotu u příslušného pole a potvrďte ji Enterem. Ve zkoušce byly zvoleny sloupce **Firma** a **IČO** a použit filtr na konkrétní IČO.
4. Klikněte na **Uložit**. Dvojklikem v seznamu pohled otevřete a zkontrolujte sloupce a výsledky filtru. Zkušební pohled zobrazil jedinou odpovídající firmu.
5. Seznam **Přehledy** nabízí i přehledy uživatelských tabulek. Dvojklik na **Smlouvy** otevřel přehled s údaji o firmách. [Postup práce se Smlouvami](03_uzivatelske_tabulky_a_master_detail.md#5-práce-s-uživatelskou-tabulkou-na-kartě-firmy).
