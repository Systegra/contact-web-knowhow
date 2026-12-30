# CONTACT Web – srovnání s konkurencí a návrhy dalšího vývoje

**Podklad k rozhodnutí o prioritách.** Vychází ze zkušeností s převodem půjčovny ATP z CP6, interní dokumentace a veřejných popisů konkurenčních produktů. Rozsah zahrnuje webového klienta, server a nástroje pro implementátory. Mobilní aplikace je mimo rozsah. Návrhy nemají schválené termíny ani odhady pracnosti.

## Hlavní závěr

CONTACT Web dokáže propojit obchod, provoz a vyúčtování v jednom systému. Největší příležitostí je snížit množství odborné práce potřebné k nastavení, přenosu a údržbě řešení. Při výběru priorit má smysl sledovat dvě otázky. Kolik práce ušetříme při každé další instalaci? Co dokáže uživatel vyřešit sám bez zásahu implementátora?

**Doporučených pět priorit v pořadí pro diskusi**

| Pořadí | Oblast | První ověřitelný výsledek |
|---|---|---|
| 1 | Verze a přenos konfigurace | Přenést pohledy mezi dvěma instalacemi, předem zobrazit rozdíly a bezpečně vrátit změnu. |
| 2 | Manažerské přehledy | Z ukazatele „Zakázky po termínu“ otevřít přesně ty záznamy, které tvoří jeho hodnotu. |
| 3 | Grafický editor automatizací | Bez psaní SQL nastavit připomenutí nabídky a dohledat, proč se pravidlo spustilo nebo přeskočilo. |
| 4 | Návrhář formulářů | Z jedné definice zakázky sestavit různé formuláře pro obchodníka, technika a účetní. |
| 5 | Editor vzorců a závislostí | Po změně množství přepočítat řádek, DPH, hlavičku i souhrn zakázky a zachovat výsledek po uložení. |

## Co jsme zjistili na ATP

**Silné stránky.** Dodatky, databázové bloky, uživatelské tabulky, podtabulky a vazby mezi agendami umožňují modelovat oborové procesy. Akce, SQL funkce a tiskové šablony propojují nabídku se zakázkou, dodávkou, nájmem, vratkou, vyúčtováním a soupisem prací. Ověřili jsme i částečné dodávky, průběžné účtování a obnovu vazeb při stornu. Zákazník může podle [popisu produktu](https://www.systegra.cz/home/) využít vlastní server nebo cloud.

**Doložené slabiny konkrétní instalace**

- Zachování šířek sloupců a výchozích pohledů podle uživatele vyžadovalo zásah do místního webového klienta. Aktualizace může tyto změny přepsat. Podrobnosti uvádí [převod pohledů z CP6](../Pujcovna/pohledy.md).
- Výpočty dnů, cen, DPH a součtů procházejí několika úrovněmi dat. Implementátor musí rozlišit výpočet při editaci, přepočet po uložení a obnovu po stornu. Základ popisují [funkce a procedury](../11_funkce_procedury_a_vypocty.md).
- Při přesunu položek do soupisu bylo potřeba evidovat původní vazby v `ATP_SP_Puvod`. Obecná historie změn by pomohla s dohledáním zásahů. Pro bezpečné storno je navíc nutné kontrolovat navazující doklady.
- Jedna změna může zasáhnout `ADDSET`, `TABSET`, `TABDEF`, `VIEWS`, SQL, uživatelské předvolby i [tiskové šablony](../12_tisk_pdf.md). Před nasazením je třeba znát jejich vzájemné závislosti.

**Co ještě ověřit.** Zkušenost s jedním profilem nelze zobecnit na všechny instalace. U každého návrhu nejprve určit, zda ho pokrývá standardní produkt, volitelný modul, zákaznická konfigurace nebo zda vyžaduje vývoj. Zvlášť prověřit rozsah API, auditování, grafických přehledů, portálu, vyhledávání a AI.

## Srovnání konkrétních funkcí

| Produkt a zdroj | Co nabízí | Co z toho využít v CONTACT Web |
|---|---|---|
| Raynet – [automatizace](https://raynet.cz/p/automatizace/), [analýzy](https://raynet.cz/know-how/analyzy-v-raynet-crm/) a [Make](https://raynet.cz/marketplace/aplikace/make/) | Pravidla pro opakované činnosti, přehled průchodu obchodních případů a napojení na další aplikace. | Umožnit správcům sestavit pravidla, sledovat prodlevy a propojit aplikace bez individuálního programu. |
| [eWay-CRM – projekty](https://kb.eway-crm.com/cs/dokumentace/3-eway-crm-outlook/4-moduly/projekty/popis-a-vyuziti-modulu-projekty) | Stavy a přechody podle typu projektu. | Přehledně zobrazit povolené přechody, podmínky, odpovědnosti a navazující akce. |
| [Microsoft Power Platform – Solutions](https://learn.microsoft.com/en-us/powerapps/developer/common-data-service/introduction-solutions) | Sdružování součástí řešení pro správu a přenos mezi prostředími. | Verzovat celé oborové řešení a před importem ukázat rozdíly i chybějící závislosti. |
| [Odoo – potvrzení nabídky](https://www.odoo.com/documentation/20.0/applications/sales/sales/send_quotations/get_signature_to_validate.html) | Zákazník může nabídku potvrdit podpisem na portálu. | Uchovat potvrzenou verzi nabídky a z ní jednou založit zakázku. |
| Rentman – [dostupnost](https://support.rentman.io/hc/en-us/articles/360013158280-Insight-in-Equipment-Availability) a [externí pronájem](https://support.rentman.io/hc/en-us/articles/360013771040-Solve-Equipment-Shortages-with-Subrentals) | Práce s plánovanými kapacitami, rezervacemi a chybějícím vybavením. | Upozornit na nedostatek v konkrétním termínu a nabídnout náhradu či jiný sklad. |
| [Booqable – nastavení produktů](https://help.booqable.com/en/articles/90053-how-to-adjust-product-settings) | Čas na přípravu mezi pronájmy. | Při výpočtu dostupnosti počítat s přepravou, čištěním a kontrolou zařízení. |

Pipedrive byl zmíněn jako další kandidát pro porovnání práce obchodníka. Konkrétní funkce zatím nebyly samostatně ověřeny.

## Doporučené etapy realizace

### 1. Stabilita a opakovatelné nasazení

- Začlenit šířky sloupců a osobní výchozí pohledy do standardního klienta. Ověřit otevření z hlavní i boční nabídky, přímé odkazy a ruční změnu pohledu.
- Připravit verzovaný balíček pro bloky, dodatky, tabulky, formuláře, pohledy, tisk, funkce, procedury, automatizace, přehledy a oprávnění. Oddělit dodávanou konfiguraci od místních úprav zákazníka.
- Před změnou pole vypsat závislé vzorce, funkce, šablony a pohledy. Při importu ověřit verze serveru a klienta, zobrazit konflikty a umožnit zkoušku bez zápisu. Při návratu chránit pozdější změny uživatelů.
- Doplnit diagnostiku akcí a SQL funkcí. Zobrazit okamžik spuštění, výsledek, chybu a související záznamy.

### 2. Každodenní práce s daty

- **Dashboardy podle rolí.** Zdroj může být agenda, tabulka, pohled nebo povolená funkce. Nastavit období, agregaci, barvy, aktualizaci a cílový seznam. Ukazatel i seznam musí respektovat stejná oprávnění. Začít obratem, nevyúčtovanými zakázkami, vytížeností a nabídkami bez reakce.
- **Formuláře.** Rozšířit skupiny a vodorovné rozložení o přetahování polí, více sloupců, sbalitelné sekce, karty, jednotky, nápovědu, vlastní tlačítka a podmíněnou viditelnost, povinnost a editovatelnost polí.
- **Pohledy.** U Kanbanu svázat přesun karty s povolenou akcí a kontrolou povinných údajů. Prověřit univerzální použití kalendáře, Ganttova diagramu, časové osy, mapy, galerie, stromu a kontingenční tabulky.
- **Dohledatelnost.** Na kartě zobrazit čas, autora, zdroj, původní a novou hodnotu a související doklady. Doplnit hledání napříč agendami, společný přehled úkolů a upozornění, kontrolu duplicit a slučování s náhledem vazeb.

### 3. Automatizace, výpočty a integrace

**Příklad pravidla.** Sedm dní po odeslání nabídky bez reakce zkontrolovat, že je stále otevřená. Založit obchodníkovi jeden úkol a zapsat událost. Po dalších pěti dnech podmínky ověřit znovu a případně upozornit vedoucího. Opakování po chybě nesmí vytvořit druhý úkol.

Editor má využít stávající `WEB_AfterPost`, `STORED_FUNCTION`, `ACTION`, `SetField`, `LoadFields` a `LoadRows`. Prověřit spouštění před uložením a po něm, změnou pole, stavu či podtabulky, časem, přijetím e-mailu nebo externím požadavkem. Nabídnout schvalování, vytvoření dokladu, přesun položek, PDF, oznámení a volání povolených funkcí.

**Vzorce.** Nabídnout výběr polí podle názvu, práci s daty, podmínky, zaokrouhlení, vyhledání hodnot a součty podtabulek. Závislosti vyhodnocovat v pořadí množství → cena řádku → DPH → hlavička → finance zakázky. Odhalit cykly a porovnat výsledek při editaci s výsledkem na serveru. Otestovat i smazání řádku a storno. Složitou logiku ponechat dostupnou přes SQL.

**Integrace.** Zmapovat existující rozhraní pro firmy, osoby, projekty, události, dokumenty, tabulky, produkty, pohledy a akce. Prověřit generování OpenAPI podle profilu a webhooky pro změny stavů, položek a dokumentů. Rozlišit hotová napojení od zakázkových. Kandidáty jsou Pohoda, Money, ABRA, Helios, Microsoft 365, Google Workspace, Make, n8n, Power Automate, Shoptet, WooCommerce, Ecomail, Signi a Power BI.

### 4. Spolupráce se zákazníkem a další oborová řešení

- **Zákaznický portál.** Začít připomínkováním a potvrzením konkrétní verze nabídky. Dále zpřístupnit stav zakázky, dokumenty, servisní požadavky, fotografie, prodloužení pronájmu a požadavek na vrácení. Ověřit oddělení dat jednotlivých zákazníků.
- **AI pro uživatele.** Hledání zakázek bez vratky, shrnutí historie zákazníka, zpracování e-mailů a PDF, návrhy odpovědí, úkolů a nabídek. Výsledky mají odkazovat na dostupné zdrojové záznamy.
- **AI pro implementátora.** Z popisu agendy připravit návrh konfigurace, testy a dokumentaci. Zobrazit rozdíly, po schválení vyzkoušet na kopii a nabídnout ověřené řešení do knihovny oborových balíčků.

## Pilot pro půjčovnu

[Profil ATP](../Pujcovna/README.md) umožňuje ověřit přínos na konkrétním provozu.

1. **Dostupnost v termínu.** Rozlišit aktuální sklad a budoucí dostupnost. U nabídky na deset kusů s osmi volnými ukázat dva chybějící kusy. Zohlednit servis, revize a přípravu mezi nájmy.
2. **Rezervace.** Rozlišit nezávaznou a závaznou rezervaci, druh zařízení a konkrétní evidenční číslo. Uvolnit propadlé rezervace, při prodloužení ukázat kolizi a možné náhrady. Vytíženost zobrazit podle kusu, druhu i skladu.
3. **Ekonomika zařízení.** Spojit pořizovací cenu, dny v nájmu a servisu, tržby, náklady na opravy a provoz, výnosnost a návratnost. U každého ukazatele popsat období a způsob výpočtu.
4. **Provozní kontroly.** Začít pohledy na nevrácená zařízení, nevyúčtovaný nájem, chybějící odečty a protokoly, překročení nabídky, prošlé revize, prázdné aktivní doklady a souběžná přiřazení jednoho zařízení.

První kontrolní seznamy a ekonomické výpočty lze zkusit sestavit pomocí stávajících pohledů a SQL. Pro grafické plánování a kontrolu souběžných rezervací nejprve ověřit možnosti klienta a serveru.

## Jak vyhodnotit přínos

Před pilotem změřit čas přenosu jedné konfigurace, počet ručních zásahů po aktualizaci a čas potřebný k dohledání nevyúčtovaných zakázek. Po pilotu zopakovat stejné úlohy nad stejnými daty. Výsledky použít při rozhodování o pořadí dalších prací.
