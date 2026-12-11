# Konfigurované agendy a formuláře CONTACT Web

Při průchodu jinou implementací CONTACT Web než DEMO jsem ověřil níže uvedené názvy, vstupy do formulářů a strukturu karet. Rozložení se řídí konfigurací profilu a dostupnými právy. Zkouška proběhla bez ukládání záznamů, spouštění akcí a exportu dat.

## Databázové bloky

Blok otevřete z horní navigace, ze skupiny bloků nebo z levého menu domovské stránky. V seznamu bloku zelené **Přidat** otevře nabídku. Vyberte v ní název bloku. Dvojklik ve sloupci **Název** otevře kartu existujícího záznamu. Datum, stav, kategorie a další pole se mezi bloky mohou lišit.

| Blok | Ověřené rozdíly ve formuláři |
| --- | --- |
| **Hotline** | Identifikace s obnovovací šipkou, název, zákazník, kontaktní osoba, stav, kategorie, vlastník a datum začátku. Dále část pro vykázaný čas a dílčí událost s termínem, příznakem splnění a uživatelem. V detailu byly dostupné mimo jiné karty **Poznámka**, **Aktivity**, **Úkoly** a **1-Denní výkaz**. |
| **Projekty** | Identifikace, zákazník a kontakt, kategorie, termíny a vlastník. Formulář doplňuje **Výkaz projektu**, dílčí událost a konfigurovaný kontrolní seznam kroků. Na kartě existujícího projektu je **2-Měsíční výkaz**. |
| **Vývoj a chyby** | Vlastní pole **Agenda**, **Kategorie** a **Vykázané hodiny** vedle běžných údajů o záznamu. |
| **Kampaně** | Formulář kampaně obsahoval název, stav, termíny a vlastníka. Související evidenci kontaktů lze otevřít také na kartě organizace. |
| **Služební auta** | Formulář obsahoval **SPZ**, název auta, vazby **Servisuje** a **Vlastník**, datum uvedení do provozu, stav a kategorii. Záznam vozidla lze vybírat v poli **Služební auto** v Knize jízd. |
| **Ostatní** | Seskupuje několik bloků s vlastními formuláři. Ověřený poznámkový blok měl název, zákazníka a datum začátku. Vývojový blok navíc obsahoval výkazy, dílčí událost a kontrolní seznam. **Wiki** měla název, zákazníka, stav, vlastníka a datum založení. |

## Vlastní agendy na kartě organizace

Názvy karet jsou konfigurovatelné. V této implementaci byly **Obchodní případy** otevřené jako uživatelská tabulka na kartě firmy. Mají vlastní řádkový formulář. Postup založení záznamu v bloku **Nabídky** je popsán v samostatném návodu. [Nabídky a zakázky v DEMO](09_databazove_bloky_a_projekty.md#nabídky).

- **Obchodní případy** mají pole pro předmět a druh případu, vazbu na aktivitu v Diáři, termíny, číslo a verzi, měnu, cenu, kontaktní osobu a dokumenty. **OP Aktivity** mají vlastní mřížku s předmětem, kontaktem, datem zápisu a splnění.
- **Provozní služby** mají hlavičku s obdobím, typem, datem zahájení, cenou a dalšími údaji. Uvnitř formuláře je **Rozpis služeb** v samostatné mřížce s položkami, katalogem, množstvím a cenou. Jde o příklad vztahu nadřazeného řádku a podřízené tabulky. [Uživatelské tabulky a Master-Detail](03_uzivatelske_tabulky_a_master_detail.md#2-hierarchie-master-detail-a-podřízené-tabulky).
- **Verze** evidují software, verzi, licenci, data aktivace a deaktivace a údaje o synchronizaci. **Faktury DUEL** zobrazují v mřížce číslo a datum faktury, splatnost, částky a sloupec **PDF**.
- Formulář **Kampaně kontakty** obsahoval subjekt, výsledek, firmu, datum kontaktu, událost, kontaktní osobu, stav, vlastníka a poznámku. Karta **Emaily** je na organizaci dostupná samostatně.
- Na hlavní kartě organizace lze rozbalit samostatné panely **Licence**, **Provoz** a **Fakturace**. Rozbalením se zobrazí jejich pole. V záhlaví panelů je dostupná tužka.

## Agendy uživatele

Tyto agendy jsou dostupné v levé navigaci domovské stránky v části **Agendy uživatele**. Lišta tabulky může nabídnout přidání, výběr sloupců a zrušení filtru. U záznamů, které byly v mřížce dostupné, šlo formulář otevřít dvojklikem.

| Agenda | Ověřené rozhraní |
| --- | --- |
| **Podklady** | Formulář s uživatelem, měsícem, obdobím, souhrny vyfakturovaných a zaplacených položek a panelem **Rozpis fakturace**. |
| **Pracovní výkazy** | Formulář s obdobím, stavem, odpracovanými dny a hodinami, absencemi a fondem pracovní doby. Obsahuje **1-Denní výkaz**, **2-Měsíční výkaz** a tlačítko **Načíst**. |
| **1-Denní výkaz** | Samostatná tabulka s uživatelem, kategorií, vazbou na zakázku, dnem, začátkem, koncem, dobou a poznámkou. |
| **Kniha jízd** | Formulář s uživatelem, povinným obdobím, vozidlem a souhrny kilometrů a tankování. V části **Jízdy** jsou ovladače pro nový řádek a práci s tabulkovým souborem. |
| **Náklady** | Formulář s uživatelem, typem, datem, poznámkou, částkou a polem **Doklad**. |

### Založení denního výkazu z karty projektu

1. Otevřete **Projekty** a dvojklikem na název přejděte na **Hlavní kartu** příslušného projektu.
2. V modré liště tabulky **1-Denní výkaz** klikněte na zelené tlačítko **Přidat řádek**. Zkontrolujte předvyplněného uživatele a pole **Zakázka**. Při založení z karty se do zakázky přenese otevřený projekt.
3. Pro práci na projektu vyberte **1-zakázka** pomocí tlačítka v horní části formuláře. Ověřte, že se hodnota zobrazuje v poli **Kategorie**.
4. Zadejte **Den**, **Začátek** a **Konec**. Po opuštění časových polí se dopočítá **Doba**. Popis práce vyplňte do **Poznámky** po výběru kategorie a před uložením zkontrolujte, že zůstal ve formuláři.
5. Klikněte na **Uložit** a ověřte nový řádek přímo v projektové tabulce. Zkouška potvrdila, že lze uložit i druhý řádek se stejnou kategorií, datem a časy. Před běžným vykázáním proto zkontrolujte, zda stejná práce už není vykázaná.

Při společné práci na projektu v interním CRM založte po dokončení práce záznam **1-Denní výkaz** u správného projektu s kategorií **1-zakázka**. Použijte skutečné datum, začátek a konec práce a krátký popis. Pokud čas nelze spolehlivě zjistit, vyžádejte si jej před uložením. **Hotline** je samostatný typ záznamu pro provedenou podporu po telefonickém nebo písemném požadavku.

### Součty hodin a dní v pracovních výkazech

1. Na domovské stránce otevřete **Agendy uživatele → Pracovní výkazy**. Nahoře vyberte měsíc a rok. Je-li aktivní filtr skupiny nebo uživatele, zkontrolujte, že zahrnuje hledaný výkaz.
2. Dvojklikem na jméno otevřete existující výkaz. Ve formuláři ověřte **Uživatele** a **Období** a přejděte na záložku **1-Denní výkaz**. Počkejte na načtení položek a zkontrolujte, že máte k dispozici celý seznam za vybrané období.
3. Pro součet hodin sečtěte hodnoty ve sloupci **Doba** u záznamů vykázané práce. Zachovejte desetinná místa. Pro součet dní spočítejte jedinečná data ve sloupci **Den**. Pokud má jedno datum více pracovních záznamů, sečtěte jejich hodiny a datum započítejte jednou. V ověřených případech byly pracovními kategoriemi **1-zakázka** a **2-konzultace**.
4. Výsledky zapište do polí **Odpracované hodiny** a **Odpracované dny** a klikněte na **Uložit**. V přehledu ověřte jméno, období a obě uložené hodnoty. Stejný postup opakujte pro každého uživatele a měsíc.

Tlačítko **Načíst** při ověřené zkoušce hodnoty do těchto dvou polí nedoplnilo. Výpočet z denních záznamů a ruční uložení byly ověřeny na dvou uživatelích za tři měsíce.

## Přehledy, reporty a Sklady

- V **Přehledech** byly dostupné **Obchodní případy**, **Provozní služby** a **Faktury DUEL**. Přehledy zobrazují mřížky napříč firmami. U **Provozních služeb** byly ověřeny sloupce **Firma**, **Období**, **Typ**, **Zahájení**, **Cena** a **Cena za období**. Formulář a rozpis služeb byly ověřeny na kartě firmy.
- V **Reportech** byly otevřeny obrazovky **Fakturace**, **Hotline**, **Náklady**, **Obchodní případy**, **Obrat** a **Události**. Zobrazují filtry období a výběrová pole pro skupiny, uživatele a další kritéria. U reportu Události byla vidět ikona tabulkového souboru.
- **Sklady → Katalog → Přidat → Produkt** otevře formulář s povinným názvem, katalogovým číslem a druhem. Ověřený formulář měl také typ, skupinu, jednotku, ceny v české měně a v eurech, marži, platnost, dodatečná pole a popis. Pod skupinou **Sklady** byla dostupná také samostatná skladová evidence s katalogovým číslem, názvem, množstvím skladem a jednotkou.

## Nastavení profilu a hranice ověření

Je-li pro roli dostupné **Nastavení profilu**, levé menu zpřístupňuje obecné nastavení, nastavení firem a osob, uživatelských agend a jednotlivých bloků. V nastavení bloků byl vidět panel **Kategorie**. **Nastavení uživatelů → Skupiny uživatelů** otevřelo přehled skupin.

U uvedených formulářů jsem ověřil otevření a rozložení. U denního výkazu z karty projektu jsem ověřil také uložení a zobrazení nového řádku. Scénáře jiných rolí, podmíněné varianty a nové formuláře v přehledech bez vstupu k formuláři zůstávají neověřené. Dříve popsané běžné operace s firmami, osobami, Diářem a Marketingem zde nejsou opakovány.

## Implementace s produkty, licencemi a objednávkami

V dalším profilu jsem ověřil odlišné formuláře a jejich vazby pouze prohlížením. Přehledy a formuláře byly otevřeny bez zadávání hodnot, výběru položek, uložení a spuštění zpracovacích akcí.

### Obchodní případy a produkty

- **Obchodní případy** jsou v tomto profilu samostatný databázový blok v horní navigaci. Stejná agenda je dostupná i na kartě organizace. Prázdný formulář obsahuje identifikaci, zákazníka, název, vlastníka, status a stav, termíny a odkaz na zakázkový list. Fáze jsou v samostatných panelech od zjištění potřeb a prezentace přes zápůjčku a nabídku až po objednávku, smlouvu, fakturaci a ztrátu případu. V ověřených panelech byly například kontakty k prezentaci, hodnota nabídky, následná kontrola doručení nabídky a číslo faktury.
- V detailu případu jsou dostupné karty **Produkty a služby**, **Objednávky**, **Dodací listy**, **Aktivity**, **Úkoly** a **Dokumenty**. Hlavní karta zobrazila také panely souvisejících produktů, objednávek a událostí. Ve výběru produktů se zobrazily části **Produkty z ceníku** a **Produkt mimo ceník**.
- **Produkty a služby** lze otevřít i jako vlastní blok. Formulář má název, zákazníka, status, termíny, vlastníka a pole **Další krok**. V jeho navigaci byl dostupný také plán prodeje. Běžný katalog produktů v agendě **Sklady** má vlastní vstup.
- V mřížce **Objednávky** na kartě firmy je sloupec **Obchodní případ**. Mřížka dále zobrazuje kontaktní osobu, termíny objednávky a dodání, platební údaje a související dokumenty včetně nabídky a dodacího listu. Založení ani vznik dodacího listu jsem neověřoval.

### Licence, podpora a postprocesory

| Karta u organizace | Ověřené údaje a vazby |
| --- | --- |
| **Licence** | Skupina, produkt, počet, typ licence, licenční číslo, konec AUC a uživatel licence. Nový formulář nabízí varianty licence v záhlaví. |
| **Support** | Pole **Licence** i **Produkt** mají vlastní výběr. Formulář dále obsahuje kontakt, typ a téma podpory, popis zadání a řešení a souhrn s číslem hlášení a dobou řešení. |
| **Postprocesory** | Formulář obsahuje údaje o AUC, řídicím systému, CNC stroji a CAM systému, informace k postprocesoru, termíny, kontakt a protokol. |

### Promo a kontakty kampaní

V bloku **Promo** je na kartě kampaně tabulka **Kampaně kontakty**. Formulář řádku má pole **Firma**, **Kontaktní osoba**, **Obchodní případ**, datum vložení do kampaně a výsledek. Pole **Obchodní případ** má tlačítko pro výběr. Karta **Kampaně kontakty** je dostupná také na organizaci.

### Objednávky SketchUp na domovské stránce a u osoby

Domovská stránka zobrazuje poslední objednávky a odkaz **Objednávky SketchUp** otevře samostatnou mřížku. Formulář nové objednávky má povinný **Subjekt**, identifikaci objednávky, měnu, částku, stav, termíny licence a oddělené části pro dodací a fakturační adresu. Šipka ve sloupci **Osoba** otevře kartu příslušné osoby. Na ní je samostatná karta **Objednávky SketchUp**. Karta **Bloky** u osoby zobrazuje také typ a roli souvisejícího záznamu.

### Uživatelské tabulky a reporty

- Formulář **Požadavky** v levé skupině **Agendy uživatele** obsahuje uživatele, stav, číslo požadavku, datum zadání, předmět, popis a příznak důležitosti.
- Formulář **Kurzy** obsahuje uživatele, datum, měnu, kurz a druh. Vliv kurzů na objednávky nebo fakturaci nebyl při prohlížení ověřen.
- Ve skupině **Reporty** byly dostupné **Obchodní případy** a **Prezentace**. Přehled prezentací zobrazuje volbu období a mřížku s uživatelem, obdobím a počtem prezentací.

## Implementace s technikou, pronájmem a servisem

Průzkum v dalším profilu zahrnoval otevření prázdných formulářů, karet existujících záznamů a jejich souvisejících tabulek. Žádné hodnoty jsem nezadával ani neukládal. Exporty, odeslání, generování dokladů a účetní přenosy jsem nespouštěl.

### Jak jsou agendy propojené

| Výchozí záznam | Ověřené vazby v rozhraní |
| --- | --- |
| **Stroje a zařízení** | Sdílený blok ve skupinách **Nová technika**, **Bazar**, **Půjčovna** a **Servis**. Rozlišuje majitele stroje, zákazníka jako centrálu a místo provozu. Šipka od centrály otevřela kartu příslušné firmy. Karty stroje zahrnují smlouvy, servisní smlouvy, servisní a nájemní zakázky, náhradní díly, motohodiny a převodky. **Motohodiny** zobrazují také typ a název související zakázky. |
| **Prodej – zakázky** | Formulář má zákazníka, místo provozu a výrobní číslo stroje. V detailu jsou karty **Stroje a zařízení**, **Servis - zakázky**, **Objednávky příslušenství** a **Smluvní ceny**. Formulář objednávky rozlišuje výrobní číslo a příslušenství a zobrazuje termín dodání. |
| **Nájem - zakázky** | Formulář propojuje nájemce, místo provozu, kontakt a stroj. Eviduje termíny, sazbu a účtované období, dopravu a počáteční a koncový stav motohodin. V detailu jsem otevřel karty **Stroje a zařízení** a **Fakturace**. Fakturace zobrazuje čísla smlouvy a objednávky, data dokladu, částku a údaje o záloze. |
| **Servis - smlouvy** | Formulář obsahuje zákazníka, výrobní číslo stroje, termíny a podmínky full servisu včetně limitů motohodin. Detail má karty **Stroje a zařízení** a **Předpisy faktury LTR**. Formulář předpisu obsahuje subjekt, vozík, smlouvu, období, nájemní dny, sazbu, částku a měnu. |
| **Servis - zakázky** | Formulář obsahuje výrobní číslo, zákazníka, místo provozu, stav motohodin, technika, způsob platby a údaje k pojištění. Na kartě zakázky jsem otevřel **Servisní výkaz** a **Objednávky dílů**. Výkaz eviduje technika, stroj, motohodiny, provedené práce, převzetí, způsob platby a část **Vyúčtování**. Formulář objednávky dílů je dostupný i z domovské stránky a má pole **Servisní zakázka** a **Číslo vozíku**. |
| **Servisní požadavky** | Samostatný vstup s identifikací požadavku, daty nahlášení a vyřízení, technikem a kontaktními údaji. V detailu jsou **Aktivity** a **Úkoly**. Automatické předání do servisní zakázky jsem prohlížením nepotvrdil. |

### Další ověřené formuláře

- **Stroje a zařízení** mají odlišnou konfiguraci od strojů v DEMO. Formulář obsahuje plánované a provedené kontroly, motohodiny, monitoring, bezpečnostní systém, záruky, leasing a údaje o servisu.
- **Příslušenství** je samostatný databázový blok v **Bazaru**, **Půjčovně** a **Servisu**. Má výrobní a evidenční číslo, místo provozu, skladovou pozici, revizi nebo kontrolu a samostatné panely záruk. V navigaci je také přehled **Příslušenství stroje**.
- **Odprodej - zakázky** evidují zákazníka, stroj, předání, platbu, majetek a záruku. **Odkup - zakázky** mají vlastní číslo odkupu, zákazníka, stroj, termín odkupu, zůstatkovou hodnotu a dopravu zpět.
- **Výběrová řízení** mají vlastní formulář se zákazníkem, obchodníkem, termíny, způsobem pořízení, počty podle kategorií a pravděpodobností.
- **Nabídky strojů** mají panely **Podrobnosti** a **Statusy**. Formulář obsahuje organizaci, kontaktní osobu, termíny, pravděpodobnost a dokument nabídky. **Nabídky pro zákazníka** mají vazby na stroj, centrálu, odběratele a kontaktní osobu a panel **Jednání** s událostí nabídky.

### Karta firmy, kontrakty a účetní přehledy

- **Firemní flotila** je tabulka u organizace. Eviduje mimo jiné třídu, pohon, nosnost, počet, způsob pořízení, konec nájmu a poskytovatele servisu. Samostatná karta **Stroje a zařízení** na firmě zpřístupňuje evidenci konkrétních strojů.
- **Kontrakty STR** a **Kontrakty LTR** jsou oddělené tabulky na kartě firmy. Ověřené formuláře obsahují číslo kontraktu, číslo smlouvy a objednávky, období, dodací adresu, částku a údaje pro fakturaci. Souhrnné pohledy **Položky kontraktů STR** a **Položky kontraktů LTR** zobrazují firmu, stroj, smlouvu, období, nájemní dny a sazbu. **Položky fakturace STR** mají sloupec **Smlouva** a údaje o výdeji, množství a jednotkové ceně.
- Na firmě jsou samostatně **Fakturace**, **Pohledávky** a **Slevy**. Formulář fakturace ukazuje odkaz na smlouvu i identifikátor POHODA. Tabulka pohledávek ukazuje číslo faktury, splatnost a zbývající částku. Uživatel má z domovské stránky navíc přehled **POHODA Komunikace** se stavem, přenosem, časy a sloupcem **Log**, a samostatný přehled **Slevy-import**. Přenos dokladů ani import slev nebyly součástí ověření.
- V **Reportech** byly otevřeny servisní služby a oba reporty jednání. Mají volbu období a další výběrová pole. Nabídka tabulkového exportu byla viditelná.

## Implementace s hlavními zakázkami, dopravou a půjčovnou

V horní liště jsou samostatné vstupy **Fakturace**, **Doprava**, **Půjčovna**, **Zakázky**, **Obchod** a **Sklady**. Levé menu v jednotlivých agendách rozlišuje bloky, jejich souhrnné **Přehledy** a uložené **Pohledy**. Pod konkrétním záznamem se navíc zobrazí **Karty**, které zpřístupňují související evidenci.

### Hlavní zakázka, zakázka a fakturace

- V agendě **Zakázky** otevřete blok **Hlavní zakázky** a dvojklikem na název přejděte na detail. Formulář hlavní zakázky obsahuje **Identifikaci**, **Název**, **Zákazníka** a panel **Souhrn zakázky**. Tabulka **Zakázky** na hlavní kartě obsahuje podřízené zakázky. Dvojklikem na název v této tabulce lze otevřít detail konkrétní zakázky.
- Na hlavní kartě konkrétní zakázky je pole **Nadřízená zakázka**, panel **Vyúčtování** a tabulky **Objednávky vydané** a **Objednávky OSVČ**. U vydané objednávky jsou například dodavatel, kontaktní osoba, předmět, forma úhrady, termín dodání a splatnost. Přehled objednávek OSVČ zobrazuje mimo jiné firmu, číslo a název zakázky, hodiny a datum vyúčtování.
- V levém menu zakázky jsou samostatné karty **Přijaté objednávky**, **Faktury přijaté**, **Faktury vydané**, **Zálohové přijaté**, **Zálohové vydané**, **Rozpis OSVČ**, **Hlavní zakázky** a **Obchod**. Stejné typy dokladů, vydané objednávky a evidence OSVČ jsou dostupné v souhrnných přehledech pod skupinou **Zakázky**, a to ze vstupů **Zakázky** i **Fakturace**.
- Na kartě organizace jsou rovněž přístupné karty **Zakázky**, **Zatřídění**, přijaté a vydané faktury a zálohy, vydané objednávky, objednávky OSVČ a rozpis OSVČ. Na hlavní kartě organizace je vidět také **Obchod**.

### Doprava, půjčovna, obchod a sklady

| Agenda | Ověřené formuláře a vazby v rozhraní |
| --- | --- |
| **Vozový park** | Karta vozidla obsahuje SPZ, interní číslo, správce, technické údaje, rozměry, STK a pojištění, dálniční známky a ceník pronájmu. Na hlavní kartě jsou tabulky **Pneumatiky** a **Povolenky**. Formulář povolenky obsahuje druh, platnost, trasu, cenu, měnu, dokument a pole **Úkol**. |
| **Mechanizace** | Karta stroje má evidenční číslo, uvedení do provozu, plánovanou TK, revize, technické údaje a ceník pronájmu. Na hlavní kartě jsou **Pneumatiky** a **Příslušenství**. U pneumatik se eviduje druh, rozměr, stav v milimetrech, pořízení, vyřazení a dodavatel. Formulář příslušenství obsahuje stav, typ, hmotnost, datum vložení a návod. Vozový park i Mechanizace zpřístupňují kartu a souhrnný přehled **Nabídky na dopravu**. Přehled je dostupný i z domovské stránky a ukazuje odběratele, kontakt, typ stroje, místo a termín pronájmu, cenu a PDF nabídky. |
| **Zápůjčky** | Karta zápůjčky spojuje zákazníka a kontaktní osobu s časy převzetí a vrácení, umístěním nářadí a půjčovným. **Zapůjčené nářadí** a **Příslušenství zápůjčky** jsou dvě tabulky na hlavní kartě a současně samostatné souhrnné přehledy ve skupině **Zápůjčky**. V tabulce příslušenství jsou například katalogové číslo, množství, jednotka a sloupce **Před** a **Po**. |
| **Pronájmy** | Samostatný blok ve skupině **Půjčovna**. Karta obsahuje číslo pronájmu, výrobní číslo stroje, nájemce, kontaktní osobu, místo provozu, období, počet dnů, měnu, parametry nájmu a dokumenty. |
| **Obchod** | Karta obchodu eviduje zákazníka, kontakt, projektového manažera, datum poptávky, plánované odevzdání a stav. Na hlavní kartě i v levém menu je **CN CENTRAL**. Formulář cenové nabídky má nabídkové číslo, stav, termíny, platnost, kurz, částky v EUR a Kč, odpovědnou osobu, hodiny a upozornění. **CN Central** je dostupný také z domovské stránky mezi reporty. |
| **Sklady** | V **Katalogu** jsou katalogové číslo, název, množství skladem a jednotka. Dvojklik na název otevře kartu produktu. Prohlédnutá karta nářadí obsahovala také druh, typ, skupinu, nákupní cenu, marži, prodejní ceny, typ ceny a platnost. Katalogové číslo se zobrazuje i u příslušenství zápůjčky. Výběr položky z katalogu ani změna skladového množství při zápůjčce nebyly ověřeny. |

Na domovské stránce jsem otevřel také **OSVČ - Souhrn** s uživatelem, obdobím, odpracovanou dobou a fakturací, **Kurzy** s datem a měnou a **Certifikáty** s uživatelem, typem certifikátu a datem. Ověření proběhlo prohlížením karet, přehledů a dostupných prázdných formulářů. Automatické převody mezi agendami, výpočty a změny stavů nebyly ověřeny.
