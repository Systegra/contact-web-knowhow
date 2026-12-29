# Nabídky v CONTACT Web

Ověřeno 22. 12. 2026 na kopii [referenčního profilu půjčovny](profil.md) v CONTACT Web v261125, CONTACT 6.5 a NexusDB. Číselné klíče, stavy a pravidla sčítání v této kapitole patří tomuto profilu.

**Nabídka má dvě úrovně.** Projekt v bloku Nabídky nese číslo obchodního případu. Jednotlivé verze nabídky jsou řádky v tabulce Doklady zakázky. Každá verze má vlastní nájem, služby a PDF.

## Od projektu k prvnímu dokladu

1. V seznamu **Nabídky** klikněte na zelené **Přidat** a v rozbalené nabídce vyberte **Nabídky**. Zkontrolujte status, provozovnu, termín a plánovaný počet dnů. Uložte projekt.
2. Na kartě projektu klikněte na **+** u **Dokladů zakázky**. V CP6 mohl první doklad otevřít příkaz **Nová** v `AfterPost` projektu. V testované konfiguraci webu ho uživatel otevírá ručně.
3. Zkontrolujte žlutý typ **Nabídka**. Pokud pole Provozovna obsahuje text `dp.Provozovna`, vyberte skutečnou hodnotu ze seznamu. Pokud je **Nabídka PDF** při prvním uložení povinná, na kartě **Přílohy** přiložte soubor s jedinečným názvem. Takto proběhla první zkouška. [Automatický tisk](#tisk-uložené-nabídky) byl ověřen zvlášť na uloženém dokladu.
4. V **Předmětu nájmu** zaškrtněte produkt v katalogu, zadejte množství a potvrďte výběr. V detailu řádku zkontrolujte **Dny**, ceníkovou cenu, slevu nebo individuální cenu a sazbu DPH. Stejným způsobem vložte do **Služeb** například dopravu.
5. Uložte hlavičku jednou. Po novém načtení zkontrolujte číslo dokladu, přílohu, obě podtabulky, součty a nabídkovou cenu projektu. V tomto řešení se částky počítají po zápisu. Nuly během pořizování samy o sobě neprokazují chybu.

## Tisk uložené nabídky

Ověřeno 28. 12. 2026 v CONTACT Web v261125 na kopii profilu. Před prvním testem uschovejte původní PDF. Opakovaným tiskem se aktualizuje příloha téže verze.

1. Uložte změny položek a v **Dokladech zakázky** otevřete správnou verzi podle čísla dokladu. Vyberte **Tisk → Nabídka**.
2. Vyčkejte na potvrzení o vygenerování dokumentu. Doklad znovu otevřete a z **Přílohy → Nabídka PDF** (`25000_29`) stáhněte PDF.
3. Porovnejte [Předmět nájmu a Služby](../12_tisk_pdf.md#podtabulky-nabídky) s položkami daného dokladu. V testu vyšel nájem 500 Kč a služba 400 Kč. PDF uvádělo **900 Kč bez DPH, 189 Kč DPH a 1 089 Kč s DPH**. Druhý tisk nevytvořil další vazbu na přílohu.
4. V obou tabulkách chybí katalogové číslo. U nájmu se tiskne jednotková cena po slevě, ceníková cena se vynechává. Zkrácené záhlaví **Množ.** při zachování **Množství** ve formuláři vyžadovalo ve verzi v261125 místní úpravu. Klient v261229 už [podporuje ExportName přímo v tisku](../12_tisk_pdf.md#exportname-v-tisku-nabídky).

Pokud příkaz chybí, prověřte registraci šablony a barvu dokladu. Pokud se PDF neuloží, zkontrolujte podle [návodu pro tisk do PDF](../12_tisk_pdf.md#tisk-nabídky-do-pdf) název v `WebTemplates`, instalaci LibreOffice na serveru, cílovou složku a vazbu na přílohu.

## Číslo projektu, číslo dokladu a barva

| Údaj | Ověřené nastavení a chování |
|---|---|
| Projekt | `[IDENT]` s `Expression=[YY]-[N.4]` a `Range=NOTES_OWNER,YEAR`. Číselná řada je oddělená podle bloku a roku. Priorita není součástí výrazu. |
| Typ dokladu | Funkce v `[STORED_FUNCTION]` pole Barva v `TABDEF` (1620/6) přijímá `CPCX int, CX int, COLOR varchar(60)`. Pro `NOTE.NOTES_OWNER='01_OBCHODNIPRIPADY'` a `ICONTYPE=57` vrátí při chybějící barvě `#FFFF00` ve sloupci `result`. V databázi odpovídá žluté `COLOR=65535`. V testu bylo nastaveno `AcceptCustomValue=1` a funkce ponechala již zadanou barvu ve formátu `#…`. |
| Doklad | Dočasný výraz `[N.3]` může ve formuláři vystřídat text `AUTOINCREMENT`. Po zápisu funkce složí `NOTE.IDENT`, pomlčku a `TABROW.PORADI`. Například projektu `26-0002` odpovídá první doklad `26-0002-1`. |

Při chybějícím pořadí vyhledejte nejvyšší pořadí **ostatních hlaviček stejné tabulky a projektu** a přičtěte 1. Pokud takto sestavené číslo už existuje, pokračujte k dalšímu volnému. Při zkoušce existoval doklad s koncovkou `-1` a pořadím 0. Samotné maximum by proto nestačilo. Při editaci zachovejte již přidělené pořadí a číslo. Před nasazením pro více uživatelů prověřte souběžné přidělování.

## Nastavení tabulek a výpočtů

- **Doklady zakázky 1620/2.** V `TABDEF.BASE_SET` v sekci `[BASE]` nastavte u součtových polí `Skupina=Celkem`. Další skupiny jsou Dodávka, Faktura a Přílohy. Zachovejte podmínky viditelnosti podle barvy, například pro číslo dodacího listu. Skupina určuje členění formuláře.
- **Předmět nájmu 6060/2 a Služby 25000/1.** Pro nabídky bez kontroly skladové zásoby se osvědčilo toto nastavení `TABSET.BASE_SET` u obou podtabulek. Před přenosem zkontrolujte, které další typy dokladů tabulky sdílejí. `GoBellowStock=1` umožňuje vybrat libovolné množství bez ohledu na stav skladu a vypíná automatický odečet zásoby.

```ini
[BASE]
ShowLines=1
ParentDelete=1
ProductCount=0
GoBellowStock=1
```

**Přepočet po uložení.** Do existující sekce `[BASE]` v `TABSET.BASE_SET` hlavičky i obou podtabulek přidejte `WEB_AfterPost=NazevFunkce`. Nahraďte název skutečnou funkcí. Případné další funkce ponechte v témže klíči oddělené čárkou. V testu ServerIS předával `TABLE_CPCR int`, `TABLE_CR int`, `TABLE_CPCX int`, `TABLE_CX int` a `LOGGEDUSER_DOMNAME varchar(100)`. Viz [parametry funkce a čítače](../11_funkce_procedury_a_vypocty.md).

1. Při uložení hlavičky použijte její `CPCR/CR`. Při samostatné editaci položky načtěte `PARENT_CPCR/PARENT_CR`. U vlastníka musí odpovídat `TABROW.CPCX/CX` dvojici `NOTE.CPCN/CN`. Zkontrolujte i typ tabulky a obě části vazby na rodiče. Samotný projekt může mít více dokladů.
2. Pro aktivní nabídku načtěte její žluté řádky nájmu a služeb. Znovu spočítejte celé součty z uložených řádků, aby opakované volání nepřičetlo stejné plnění dvakrát.
3. V nabídce má přednost zadaný počet dnů. Při prázdné nebo nulové hodnotě používá zdejší funkce platné období položky včetně obou krajních dnů. Při shodných nebo chybějících datech použije v tomto případě nenulový plán projektu, jinak jeden den. V testu katalog předvyplnil obě data stejným dnem i u třídenního projektu. Ověřený třídenní výsledek vychází z ručně zadaných dnů. Pro skutečné účtování nájmu platí [pravidla podle období](doklady.md).
4. Slevu za kus a den vypočtěte z ceníkové ceny a procenta, zaokrouhlete na haléře a odečtěte od ceníku. Bez procentní slevy má přednost ruční jednotková cena, jinak ceník. Základ nájmu je počet dnů × množství × jednotková cena. U služby je to počet × cena. Základ i DPH zaokrouhlete za každý řádek na haléře.
5. Do hlavičky uložte samostatně nájem, služby, celkem bez DPH, součet řádkové DPH a celkem s DPH. Nabídková cena projektu zde sčítá částky bez DPH z otevřených i uzavřených nabídek (`65535` a `9501436`). Při jiném způsobu verzování ověřte, zda se mají verze sčítat.

## Když se uloží jen hlavička

**Než znovu kliknete na Uložit, ověřte, zda už hlavička existuje.** Na testované kopii se po přenosu PDF objevila chyba HTTP 400. Zůstal záznam hlavičky i odkaz na přílohu, ale klient už nepokračoval zápisem položek. Vynucené opakování může vytvořit druhou hlavičku.

- Porovnejte `[DOCUMENT] ExportDir` v definici pole PDF s `DocumentDir` služby ServerIS. Zjistěte, jaká cesta po dosazení značek skutečně vznikne a zda do ní může služba zapisovat. V testu se dynamické podadresáře nevytvořily.
- Vyzkoušejte na kopii existující zapisovatelnou složku a jedinečný název PDF. V tomto uspořádání se povinná příloha i obě podtabulky uložily napoprvé. Ověřte soubor na disku nebo jeho stažení, samotný řádek v `TABFILES` nestačí. Nastavení pole sdílí CP6 i web.
- Ověřte také [typy procentních polí a vazby](../03_uzivatelske_tabulky_a_master_detail.md). Pokud po přímém SQL zápisu zůstane při dalším ukládání načítání nebo chybí dodatek, porovnejte čítače s posledními uloženými klíči.

## Kontrolní případy

Všechny ceny v Kč, sazba 21 %, kurz 1. Částky po uložení byly porovnány na webu, v databázi a u obou cenových scénářů také v CP6.

| Případ | Základ | DPH | S DPH |
|---|---:|---:|---:|
| 2 kusy × 1 den × individuální cena 250 | 500,00 | 105,00 | 605,00 |
| 1 cesta za 400 | 400,00 | 84,00 | 484,00 |
| Společné první uložení nájmu, dopravy a PDF | **900,00** | **189,00** | **1 089,00** |
| 2 kusy × 3 dny × 124 se slevou 10 %, po slevě 111,60 za kus a den | **669,60** | **140,62** | **810,22** |

Při samostatné změně množství z 2 na 3 a zpět u nájmu za 124 Kč na jeden den s dopravou za 400 Kč se základ dokladu změnil z 648 na 772 Kč a zpět. Stejný rozdíl se promítl do ceny projektu. Ověřte také, že jiná verze nabídky zůstala beze změny.

**Meze zkoušky.** První společné uložení bylo ověřeno s ručně přiloženým PDF. Tisk na uloženém řádku nepotvrzuje, že lze založit doklad s prázdnou povinnou přílohou. Souběh více uživatelů, mazání řádků, zrušení již použité slevy, jiné měny a přechod na další druhy dokladů vyžadují samostatné testy. Další kroky popisuje [migrace akcí CP6](migrace.md).
