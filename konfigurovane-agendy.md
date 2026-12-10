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

## Přehledy, reporty a Sklady

- V **Přehledech** byly dostupné **Obchodní případy**, **Provozní služby** a **Faktury DUEL**. Přehledy zobrazují mřížky napříč firmami. U **Provozních služeb** byly ověřeny sloupce **Firma**, **Období**, **Typ**, **Zahájení**, **Cena** a **Cena za období**. Formulář a rozpis služeb byly ověřeny na kartě firmy.
- V **Reportech** byly otevřeny obrazovky **Fakturace**, **Hotline**, **Náklady**, **Obchodní případy**, **Obrat** a **Události**. Zobrazují filtry období a výběrová pole pro skupiny, uživatele a další kritéria. U reportu Události byla vidět ikona tabulkového souboru.
- **Sklady → Katalog → Přidat → Produkt** otevře formulář s povinným názvem, katalogovým číslem a druhem. Ověřený formulář měl také typ, skupinu, jednotku, ceny v české měně a v eurech, marži, platnost, dodatečná pole a popis. Pod skupinou **Sklady** byla dostupná také samostatná skladová evidence s katalogovým číslem, názvem, množstvím skladem a jednotkou.

## Nastavení profilu a hranice ověření

Je-li pro roli dostupné **Nastavení profilu**, levé menu zpřístupňuje obecné nastavení, nastavení firem a osob, uživatelských agend a jednotlivých bloků. V nastavení bloků byl vidět panel **Kategorie**. **Nastavení uživatelů → Skupiny uživatelů** otevřelo přehled skupin.

U uvedených formulářů jsem ověřil otevření a rozložení. Výsledky akcí, scénáře jiných rolí, podmíněné varianty a nové formuláře v přehledech, ve kterých se vstup k formuláři nezobrazil, ověřené nejsou. Dříve popsané běžné operace s firmami, osobami, Diářem a Marketingem zde nejsou opakovány.
