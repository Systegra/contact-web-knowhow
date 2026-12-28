# 07. Agenda Diář (TIMELINE & TIMEMEMO), události, aktivity, úkoly a vazební tabulka LINK

Tento dokument detailně popisuje architekturu agendy **Diář** v systému **Databox CONTACT Web**, koncept událostí, rozdělení na aktivity a úkoly, systém sledování plnění, databázová pole v NexusDB a univerzální vazební mechanismus realizovaný přes tabulku `LINK`.

---

## 1. Koncept agendy Diář vs. Kalendář

V názvosloví systému **CONTACT Web** existuje jasné funkční rozlišení mezi Diářem a Kalendářem:

* **Kalendář (Zobrazení a navigace):** Slouží výhradně jako roční/měsíční vizuální mřížka a nástroj pro listování v čase.
* **Diář (Časový zápisník a agenda):** Pracovní prostor pro vytváření, evidenci a řízení časových záznamů. Každý uživatel systému má svůj **vlastní osobní diář** (určený vlastnictvím `DIAROWNER`). Diáře lze mezi uživateli podle přidělených práv sdílet a plánovat do diářů kolegů.
* **Hlavní entita (Událost):** Základní datovou jednotkou Diáře je **Událost**, která se dělí na dva typy:
  1. **Aktivity:** Časově ohraničené události, které začínají a končí v konkrétní čas a datum (např. schůzka od 9:00 do 10:30).
  2. **Úkoly:** Vícedenní nebo celodenní události, které nemají pevně stanovený přesný čas od–do, ale mají stanovený termín splnění.

---

## 2. Parametry události a klíčový princip plnění

Každá událost je v systému charakterizována dvěma základními atributy a striktní logikou dokončení:

### A. Klasifikace události
1. **Ikona (`ICONTYPE`):** Určuje základní druh akce (např. *Telefonát / Call*, *Jednání / Schůzka*, *Úkol / Udělat*, *Konzultace*)[cite: 8, 9].
2. **Kategorie (`PRIORITA`):** Specifikuje charakter či způsob realizace:
   * **Směr / Místo:** *Příchozí*, *Odchozí*, *Mimo firmu*.
   * **Forma:** *Online*, *MS Teams* (plánované online schůzky)[cite: 9].
   * **Důležitost:** *Důležitá*, *Informativní*.

### B. Princip plnění a sledování nesplněných událostí
* **„Události jsou od toho, aby se plnily.“** – Základní filozofie řízení agendy.
* **Záznam minulosti:** Při zpětném vkládání proběhlého jednání uživatel zaškrtne **Splněno**[cite: 9].
* **Plánování do budoucna:** Nově naplánovaná událost zůstává nezaškrtnutá.
* **Seznam nesplněných událostí:** Pokud má jakákoliv nezaškrtnutá událost datum konce v minulosti, systém ji automaticky propaguje do speciálního přehledu **Nesplněné události** (notifikační seznam upozorňující uživatele na skluz v agendě)[cite: 8, 11].

---

## 3. Databázová struktura (`TIMELINE` & `TIMEMEMO`)

Data Diáře jsou v NexusDB rozdělena do dvou úzce propojených tabulek pro optimalizaci výkonu a kapacit:

### A. Hlavní tabulka událostí (`TIMELINE`)
Uchovává strukturované řádkové atributy, časová razítka a stavové příznaky události[cite: 10].

* **`DIAROWNER` & `EVENTOWNER`:** Identifikace vlastníka diáře a autora/vlastníka události (uživatelské doménové jméno)[cite: 10].
* **`STARTDAY` & `STARTTIME` / `DURATION`:** Datum a přesný čas začátku události a její trvání[cite: 10].
* **`DISPLAYFROM` & `DISPLAYTO`:** Rozsah zobrazení události v mřížce Diáře[cite: 10].
* **`ICONTYPE` & `EVENTTYPE`:** Číselné kódy vybrané ikony a typu události (0 = aktivita/termín, 1 = úkol)[cite: 10]. Při zapnutí volby **Celý den** se `EVENTTYPE` nastaví na 1.
* **`DONE`:** Stav splnění[cite: 10]. Při splnění se předává `done=100`, při zrušení splnění `done=0`. Pro výběr nesplněných událostí se používá rozsah 0–99.
* **`PRIVATED`:** Příznak privátní události (skryté před ostatními uživateli s přístupem ke sdílenému diáři)[cite: 10].
* **`ALARM` & `REPEATED`:** Nastavení notifikací/připomínek a opakování události[cite: 10].
* **`CPCE`, `CE`, `CW` & `ID`:** Složené klíče a unikátní identifikátory záznamu[cite: 10].
* **`CREATOR`, `LASTEDIT`, `CRDATE`, `EDDATE`, `SYNDATE`:** Kompletní auditní stopa vzniku a úprav[cite: 10].

### B. Textová a HTML paměť (`TIMEMEMO`)
Obsahuje rozsáhlé textové popisy události a bohatý obsah[cite: 12].

* **`MEMO` (BLOB Wide Memo):** Samotný tělo zápisu[cite: 12]. Popisek podporuje **plný HTML formát**, což z události dělá primární registr komunikace (vkládání celých formátovaných e-mailů, zápisů z jednání, detailních požadavků a analýz)[cite: 9, 12].
* **Zjednodušené CRM:** U zákazníků, kteří nepoužívají komplexní agendu Obchodních případů, slouží HTML pole `MEMO` v událostech jako kompletní kronika vývoje vztahu se zákazníkem.

---

## 4. Provázanost entit a univerzální tabulka `LINK`

Události v Diáři neexistují izolovaně, ale jsou úzce propojeny s ostatními moduly systému (Firma, Osoba, Projekt, Dokument atd.)[cite: 9, 10].

### A. Křížové relace přes tabulku `LINK`
Veškeré křížové vztahy mezi událostmi a okolními entitami spravuje centrální vazební tabulka **`LINK`**.
* **Jedna událost může mít současně vazbu na:**
  * **Firmu** (`FIRM` / ID 51)[cite: 9]
  * **Kontaktní osobu** (`PERSON` / ID 52)[cite: 9]
  * **Projekt / Blok** (`NOTEBLOCK` / ID 4)[cite: 9]
  * **Dokumenty** (`DOCUMENT`)[cite: 9]

### B. Univerzálnost tabulky `LINK`
Tabulka `LINK` neslouží pouze pro Diář, ale realizuje **jakékoliv M:N relace** napříč celým systémem CONTACT Web:
* Vazba **Firma $\rightarrow$ Firma** (např. mateřská/dceřiná společnost, partnerství).
* Vazba **Projekt $\rightarrow$ Projekt** (podprojekty, etapy).
* Vazba **Firma $\rightarrow$ Projekt** nebo **Osoba $\rightarrow$ Projekt**.
* Konkrétní typ a význam relace v tabulce `LINK` je vždy definován příslušným ID typu vazby.

---

## 5. Standardní klientské a kolaborativní funkce

Diář CONTACT Web disponuje kompletní sadou standardních funkcí elektronických kalendářových systémů:
* **Pozvánky a schůzky:** Odesílání pozvánek na schůzky dalším účastníkům.
* **E-mailová integrace:** Přímé odesílání e-mailů z detailu události.
* **Notifikace a alarmy:** Systémové a e-mailové připomínky nadcházejících událostí.
* **Týmové plánování a sdílení:** Přepínání náhledů mezi diáři jednotlivých kolegů či celých oddělení (např. *1. Zákaznická podpora*, *3. Vývoj*)[cite: 8].

---

## 6. Založení události na kartě firmy

Postup je ověřený v profilu DEMO. Nabídky typů a kategorií, dodatečná pole a dostupné funkce se mohou lišit podle nastavení profilu a oprávnění uživatele.

1. V agendě **Firmy** otevřete kartu požadované firmy a v panelu **Události** klikněte na zelené **+ Přidat**. Formulář nové události se otevře s předvyplněnou vazbou na firmu.
2. V horním panelu formuláře zkontrolujte uživatele, pro kterého je událost určena. Volba **Skupiny uživatelů** zpřístupňuje nabídku skupin.
3. Vyberte **typ události**, například **jednání**, a **kategorii**, například **on-line**. Typ určuje, která další pole formulář zobrazí.
4. Vyplňte **Začátek**, **Od**, **Konec** a **Do** podle možností daného typu. **Trvání** se přepočítává podle času. Tlačítko předvoleb u pole **Trvání** nabízí například 5, 10, 15 a 30 minut nebo 1 a 2 hodiny. Volba **30 min** ve zkoušce upravila koncový čas.
5. Podle potřeby nastavte **Celý den**, **Privátní** a **Splněno**. Celodenní režim skryje zadávání konkrétních časů. Při návratu z celodenního režimu znovu zkontrolujte začátek, konec i trvání.

Událost lze založit i přímo v agendě **Diář** přes zelené **+ Přidat → Aktivita** nebo **Úkol**. U běžné aktivity založené přímo v Diáři lze firmu vyhledat a označit v panelu **Odkazy na organizace**.

### Pole jednání a vazby

- Typ **jednání** v DEMO zobrazuje **Firmu**, **Kontaktní osobu**, **Předmět jednání**, **Zápis z jednání**, **Výstup** a **Příští kontakt**. Tlačítko se třemi tečkami na konci řádku **Kontaktní osoba** otevře výběr. V něm lze zvolit osobu z kontaktů přidružené firmy.
- **Předmět jednání** stručně popisuje téma. **Výstup** se volí z číselníku, například **další jednání**. **Příští kontakt** eviduje datum navazujícího kontaktu.
- U výchozího typu se zobrazily samostatné panely **Odkazy na organizace** a **Odkazy na osoby**. U typu **jednání** byly firma a kontaktní osoba přímo ve formuláři.
- **Odkazy na projekty** umožňují vyhledat projekt podle názvu. **Odkazy na dokumenty** nabízejí výběr souboru nebo přetažení. Pokud není vhodný záznam nebo soubor, ponechte vazbu prázdnou.

### Horní lišta a HTML zápis

| Ovládací prvek | Funkce ověřená v DEMO |
| --- | --- |
| **Budova, osoba, sluchátko, uživatel** | Nabídky pro vložení údajů do textu zápisu. Ověřeno vložení názvu firmy, telefonního čísla a jména uživatele. Nabídka pod ikonou osoby v testovaném stavu nevrátila položku. |
| **Kalendář a hodiny v horní liště** | Vloží aktuální datum nebo čas do textu zápisu. Termín události se nastavuje v samostatných polích. |
| **Tisk** | Otevře dialog tisku. |
| **Pozvánka** | Otevře samostatný e-mailový formulář s poli **Komu**, **Kopie**, **Předmět**, **Od** a **Zobrazované jméno**. Formulář uvádí přílohu iCalendar. Pozvánka nebyla při zkoušce odeslána. |
| **Email** | Podle nápovědy zapíná odeslání e-mailu po uložení události. Při uložení zkušebního jednání zůstal vypnutý. |
| **Opakovat událost** | Otevře nastavení série. Po zapnutí lze nastavit sekvenci **den** nebo **týden**, interval, období **Od–Do** a dny v týdnu. Vyzkoušeno otevření a výběr týdenní sekvence. Zkušební série se neuložila. |

Do editoru **Zápis z jednání** lze vložit formátovaný HTML obsah. Při zkoušce se zachovaly nadpisy, tučný text i odrážky po přepnutí panelu, po uložení i při opětovném otevření z Diáře. Lišta editoru nabízí funkce **Zpět**, **Opakovat** a formátování textu. Další možnosti, například zarovnání, číslování, odrážky, odkaz, vyčištění formátování a příkazy pro tabulky, jsou v nabídce se třemi tečkami.

### Kopie události a kontrola po uložení

1. Pokud chcete vytvořit ještě jednu událost, použijte pole **Kopie** a nastavte datum a čas. Tlačítko předvoleb nabízí například **za týden**, **za 2 týdny**, **za měsíc**, **za půl roku** nebo **za rok**.
2. Klikněte na **Uložit**. Při vyplněném poli **Kopie** se ve zkoušce uložil původní záznam i druhý záznam na zvolený termín. Kopie v Diáři obsahovala poznámku **Kopie ze dne** s datem původní události a převzala také HTML zápis.
3. V panelu **Události** na kartě firmy ověřte uložené záznamy. Pokud zakládáte pouze jednu událost, ponechte pole **Kopie** prázdné. Série více opakování se nastavuje samostatně tlačítkem **Opakovat událost**.

### Otevření uložené události z Diáře

1. V horní liště otevřete **Diář → Aktivity** a vyhledejte jednání v kalendáři podle data a času. Pokud jste vytvořili kopii, rozlište ji podle termínu a textu **Kopie ze dne**.
2. Jedním kliknutím na událost zobrazíte **náhled**. Do vlastního editačního formuláře přejdete **dvojklikem na událost v kalendáři** nebo **kliknutím do textu otevřeného náhledu**. Druhý postup byl ověřen při zkoušce.
3. Otevření formuláře poznáte podle tlačítek **Uložit** a **Zrušit**. Ověřte termín, předmět a uložený zápis. Pokud pouze kontrolujete obsah, formulář můžete zavřít přes **Zrušit**.

---

## 7. Úkol a práce se seznamem událostí na kartě firmy

1. Na kartě firmy vyberte vlevo **Přidat → Úkol**. V DEMO se předvyplnila vazba na firmu, výchozí typ **udělat** a zapnutá volba **Celý den**.
2. Vyplňte termín a zápis úkolu. Celodenní formulář má předvolby trvání v dnech, týdnech nebo měsících. Volba **2 dny** ve zkoušce nastavila konec na následující den po začátku.
3. Klikněte na **Uložit**. Úkol přibyl mezi **Události** firmy. Dokončení lze zaznamenat přímo v mřížce zaškrtávacím polem u řádku. Ve zkoušce byl příznak splnění potvrzen zobrazeným zaškrtnutím.
4. V samostatné kartě **Události** se vedle zeleného **+** nachází výběr typu události a přepínače **Moje události** a **Rozbalit**. Vyzkoušený filtr **jednání** ponechal v mřížce jednání a skryl řádek úkolu typu **udělat**.
