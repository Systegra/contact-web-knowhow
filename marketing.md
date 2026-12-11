# Marketing v CONTACT Web

Základní postupy byly ověřeny 10. 12. 2026 v profilu **DEMO Obchod**. Úprava newsletteru a testovací doručení do Outlooku byly ověřeny 11. 12. 2026 v provozním profilu. Na úvodní stránce **Marketing** jsou odkazy na **Emailové seznamy** a **Emaily** a přehledy naposledy navštívených seznamů a šablon. Levé menu dále obsahuje **Galerii** a **Automatické šablony**.

## Emailové seznamy

1. Otevřete **Emailové seznamy → Přidat → Emailový seznam**. Vyplňte povinný název a barvu. **Výběr** u barvy otevře zadání složek RGB a hexadecimálního kódu. Volbu potvrďte **OK** a seznam uložte.
2. Dvojklik v přehledu otevře seznam. **Opravit → Emailový seznam** znovu otevře nastavení názvu a barvy. V DEMO byla po uložení ověřena barva `#246B89`.
3. Zelené **+** v detailu otevře výběr osoby podle příjmení a jména. Dvojklik na nalezenou osobu otevře její e-mailové adresy. Zaškrtněte adresu a klikněte na **Uložit**. **Zpět** vrací výběr k osobám. V mřížce jsou **Subjekt**, **E-mail** a **Ostatní seznamy**. Řádek nabízí šipku k subjektu a koš.
4. V nabídce **⋯ → Exportovat do XLS** se přímo stáhne sešit `.xlsx`. V exportu zkušebního seznamu jsem ověřil adresu na doméně `example.com`. Přepínač **50** změnil velikost stránky mřížky.

## Emaily a editor

1. Zvolte **Emaily → Přidat → Email**. Formulář vyžaduje **Název**, **Předmět**, adresu **Od**, **Zobrazované jméno** a datum a čas **Odesílat od**. Ikona **Dnes** doplnila aktuální datum a čas.
2. **Editor** umožňuje napsat a formátovat tělo zprávy. Volba **Soubor** zobrazí výběr souboru, plochu pro přetažení a náhled načteného HTML. Pro českou diakritiku byl ověřen soubor v UTF-8. V editoru byly vyzkoušeny ovládací prvky formátování a historie změn. Tlačítko **Přidat značku** otevřelo seznam dodatků organizace a osoby. Nahrazení značky daty příjemce nebylo součástí ověření.
3. **Přidat odkaz na odhlášení newsletteru** otevře pole pro zobrazovaný text. Po **OK** byl v těle vidět odkaz s tímto textem. **Přidat obrázek** otevře Galerii s možností výběru a nahrání obrázku.
4. Po **Uložit** je e-mail v seznamu. Dalekohled otevře náhled těla, ve kterém jsem ověřil zkušební text a odhlašovací odkaz. Tlačítko **Kopírovat** otevřelo formulář s předvyplněným předmětem. Zrušení kopie může zobrazit potvrzení **Zrušit změny**. Dvojklik na řádek otevře detail se stavem, parametry a tělem. **Opravit → Email** otevře editační formulář.

## Příjemci a Akce

- V detailu e-mailu otevřete **Příjemci → Přidat → Příjemci z emailového seznamu**. Zaškrtněte požadovaný seznam a uložte výběr. Adresa ze zkušebního seznamu se zobrazila v mřížce příjemců.
- **Přidat → Příjemce** otevírá výběr jednotlivé osoby. **Přidat → Příjemci z výběru** otevřelo strom výběrů uživatele a veřejných výběrů. Tyto dva dialogy jsem otevřel a zavřel bez změny příjemců.
- Filtr pod sloupcem **E-mail** zúží mřížku podle zadaného textu. Ve sloupci **Odesláno** se eviduje výsledek rozesílky. Zkušební e-mail po ověření zůstal ve stavu **Neodeslaná**.
- Nabídka **Akce** obsahuje **Odeslat testovací email** a **Odeslat šablonu**. Testovací volba otevře dialog s povinným polem **Komu**, do kterého pro jednotlivý test zadejte jedinou adresu. Ověření doručení a omezení profilu DEMO popisuje [Testovací odeslání HTML e-mailu](#testovací-odeslání-html-e-mailu).

## Galerie

- **Vyberte soubor** otevře výběr souboru. Galerie nabízí také plochu pro přetažení. Zkušební PNG se po nahrání zobrazilo jako miniatura. **Obnovit** znovu načte obsah. Tlačítka **Zpět** a **Další** byla při jediné stránce neaktivní.
- Nabídka **⋮** na obrázku zobrazila **Nastavit jako hlavní** a **Smazat**. Obě položky byly zkontrolovány v nabídce. Hlavní obrázek jsem během zkoušky nepřepínal a mazání nepotvrzoval.
- V editoru e-mailu jsem přes **Přidat obrázek** vybral zkušební PNG. V náhledu formuláře se načetl obrázek o šířce 48 px. Úpravu zkušebního e-mailu s obrázkem jsem zavřel bez uložení.

## Automatické a hromadné šablony

- Stránka **Automatické šablony** zobrazuje dva oddělené přehledy. **Přidat → Automatická šablona** otevře formulář s povinným názvem a předmětem a volbami **Editor** a **Soubor**. Zkušební šablonu jsem uložil z editoru. Po dvojkliku byly v detailu vidět parametry a uložený text. **Opravit → Automatická šablona** otevřelo formulář, ve kterém se zobrazilo také pole **Kopie**.
- **Přidat → Hromadná šablona** v testu otevřelo formulář s názvem, předmětem a výběrem souboru. Zkušební soubor HTML se zobrazil před uložením i po opětovném otevření šablony.
- V agendě **Emaily → Přidat → Z hromadné šablony** vyberte položku z nabídky hromadných šablon. Po převzetí byly v novém e-mailu vyplněny předmět a tělo. Formulář vyžadoval doplnění názvu, adresy a jména odesílatele a času **Odesílat od**. Rozpracovaný e-mail jsem zavřel bez uložení.

## Nový e-mail z vlastního HTML souboru

1. Připravte samostatný soubor `.html` v UTF-8 s úplným dokumentem od deklarace `<!doctype html>` přes sekci `head` po `body`. Pro kompatibilitu s klasickým Outlookem pro Windows použijte jednosloupcové tabulkové rozvržení, klíčové styly přímo v prvcích a odsazení buněk `td`. Ukázka má maximální šířku 600 px a pro Outlook používá podmíněnou tabulku s pevnou šířkou. [Doporučení Microsoftu k vykreslování e-mailů](https://learn.microsoft.com/en-us/dynamics365/customer-insights/journeys/email-troubleshoot-rendering).
2. V **Marketing → Emaily** zvolte **Přidat → Email**, ve formuláři přepněte na **Soubor** a klikněte na **Vyberte soubor**. Po načtení zkontrolujte náhled. Vyplňte parametry e-mailu a klikněte na **Uložit**.
3. Dvojklikem otevřete nový záznam ze seznamu a zkontrolujte panel **Tělo**. V DEMO zůstalo po uložení zachované české kódování, tabulkové rozvržení, vložené styly i podmínky MSO.

Ověřeno na záznamu **DEMO – Prosincový servisní přehled z HTML**. Stejné HTML jsem vizuálně zkontroloval také v Outlooku pro macOS otevřením místního souboru `.eml`. Záznam v CONTACT Web zůstal **Neodeslaná**. Vykreslení v klasickém Outlooku pro Windows nebylo ověřeno.

## Úprava existujícího newsletteru z HTML

Pro založení samostatného newsletteru podle staršího e-mailu otevřete přehled **Marketing → Emaily** a na řádku předlohy zvolte **Kopírovat**. Kopie předvyplní předmět a tělo. Pro změnu již uloženého konceptu otevřete jeho detail a zvolte **Opravit → Email**. V režimu **Soubor** použijte **Vyberte soubor**, načtěte aktualizované HTML v UTF-8 a uložte. V úzkém okně se k akcím dostanete přes tlačítko se třemi tečkami vlevo nahoře, které otevře postranní panel.

Po novém načtení detailu ověřte v panelu **Tělo**, že se HTML vykresluje, tlačítko má správnou cílovou adresu a patička obsahuje odhlášení i obrázek pro trasování. Pokud má tlačítko samostatnou variantu VML pro Outlook, upravte adresu a text v HTML odkazu i ve variantě VML.

Při jednom založení šablony přes API se v náhledu zobrazily řetězce jako `?003C` místo vykresleného HTML, i když server vrátil ID záznamu. Nahrání původního souboru v režimu **Soubor** do stejného záznamu problém odstranilo. Uložení ověřte otevřením náhledu.

## Testovací odeslání HTML e-mailu

V detailu uloženého e-mailu otevřete **Akce → Odeslat testovací email**, do pole **Komu** zadejte testovací adresu a klikněte na **Odeslat**.

Dne 10. 12. 2026 CONTACT Web v profilu DEMO zobrazil potvrzení o odeslání na jedinou zadanou adresu. Ve schránce Outlooku se zpráva při kontrole neobjevila ani v nevyžádané poště. Potvrzení v aplikaci tedy samo o sobě neověřuje doručení.

Podle upřesnění uživatele není v DEMO nakonfigurovaný **MailSender.exe** se serverem SMTP. Toto omezení brání zneužití demoverze k rozesílání spamu. Uživatel potvrdil, že se mu HTML e-mail při jeho vlastní zkoušce zobrazil správně. Vzhled byl také samostatně ověřen místním otevřením souboru `.eml` v Outlooku pro macOS.

Dne 11. 12. 2026 jsem v provozním profilu ověřil test na jedinou adresu. Po potvrzení v CONTACT Web se zásilka objevila ve frontě e-mailů. Záznam ve frontě pak získal čas odeslání a doručená zpráva se objevila v Outlooku. Zákaznická šablona po tomto testu zůstala ve stavu **Neodeslaná**. Pro ověření doručení vyhledejte zprávu podle předmětu v cílové schránce.

## Trasování otevření a odhlášení z HTML

V ručním editoru **Přidat odkaz na odhlášení newsletteru** vloží odkaz s nastaveným zobrazovaným textem. V ukázce **Ukázka 1** jsem ověřil i systémový obrázek pro trasování otevření o velikosti 1 × 1 px.

Při přípravě externího HTML použijte prvky z daného profilu. Odhlašovací odkaz vede na `newsletter.contactweb.cz/unsubscribe`, obrázek pro trasování na `track.contactweb.cz/email`. Oba používají zástupné hodnoty `<!--MailSource.ID-->` a `<!--MailSource.TEMPLATE_ID-->` a identifikátor profilu. V atributu HTML se znaky `<` a `>` zapisují jako `&lt;` a `&gt;` a oddělovače parametrů jako `&amp;`, stejně jako ve zdroji ručního editoru.

Při importu v provozním profilu jsem ověřil rozdílné názvy parametrů identifikátoru profilu. Odhlašovací odkaz z editoru obsahoval `uid`, `campaignid`, `campaignName` a `firmId`. Obrázek pro trasování obsahoval `uid`, `campaignid` a `firmid`. U odhlašovacího odkazu použijte hodnotu `campaignName` odpovídající předmětu nové šablony a při vložení do URL ji zakódujte. Po uložení a novém načtení jsem v náhledu ověřil přítomnost obou prvků.

Oba prvky jsem vložil do patičky e-mailu **DEMO – Prosincový servisní přehled z HTML** a po uložení a novém načtení ověřil jejich zachování. V DEMO jsem ověřil import a uložení HTML. Vyhodnocení otevření a změna odběru při skutečné rozesílce se tímto testem neověřovaly. [Nový e-mail v manuálu](https://docs.contactweb.cz/marketing/nov-e-mail) · [Načítání obrázků u příjemce](https://docs.contactweb.cz/marketing/co-vidi-pijemce).

## Oznámení o pluginu pro ChatGPT

Volba **Viditelné v adresáři pracovního prostoru** zpřístupňuje plugin oprávněným členům daného pracovního prostoru v ChatGPT. Pro zákazníky mimo pracovní prostor se veřejný plugin publikuje samostatně po schválení OpenAI. Před oznámením dostupnosti ověřte instalaci z účtu mimo vlastní pracovní prostor. [Sdílení pluginů v ChatGPT](https://help.openai.com/en/articles/20001256-plugins-in-chatgpt) · [Veřejné publikování pluginu](https://developers.openai.com/plugins/deploy/submission).
