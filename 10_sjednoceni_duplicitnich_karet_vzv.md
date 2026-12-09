# 10. Sjednocení duplicitních karet VZV

Ověřeno v CONTACT Web v261112 v agendě **Servis → Stroje a zařízení** (`04_STROJEAZARIZENI`). Karta stroje je projektem databázového bloku. Níže uvedený postup používá rozhraní CONTACT Web a převádí vazby na existující servisní zápisy, takže se zachovají původní záznamy.

## 1. Najděte dvojici a určete cílovou kartu

1. V seznamu **Stroje a zařízení** zadejte celé výrobní číslo do filtru sloupce **Výrobní číslo**. Ověřte shodu výrobního čísla, zákazníka a modelu. Jsou-li údaje v rozporu, vyjasněte identitu stroje před změnou.
2. Otevřete obě karty a poznamenejte si jejich ID. V adrese detailu má dvojice tvar `…/noteblocks/04_STROJEAZARIZENI/<CPCN>/<CN>/main`. Mezi výsledky lze přepnout šipkami v levém panelu. Pokud je cílová karta určená, použijte ji. Jinak ji vyberte podle úplnosti údajů a existujících vazeb, zejména na servisní zakázky.
3. Porovnejte **Hlavní kartu** včetně poznámky, dodatků a sekce **Servis - zakázky**. Zkontrolujte **Aktivity**, **Dokumenty**, **Galerii**, **Úkoly** a dostupné tabulky, např. **2.Náhradní díly**, **Motohodiny** a **Příslušenství stroje**. Použijte seznam jedinečných záznamů a dokumentů z obou karet jako kontrolu úplnosti. Doplňte chybějící ověřené údaje. Konflikty v údajích a vazby, které neumíte bezpečně převést, vyřešte před výmazem.

## 2. Převeďte existující servisní zápisy

1. Na duplicitní kartě otevřete **Karty → Aktivity**. U zápisu zvolte **Rozbalit** a klikněte na rozevřený detail. V editoru otevřete záložku odkazů na stroje, která se zobrazuje s ikonou agendy a názvem připojeného stroje.
2. Do vyhledávacího pole na této záložce zadejte celé výrobní číslo a stiskněte **Enter**. Ve výběru zaškrtněte cílovou kartu a ponechte zaškrtnutou i původní vazbu. Shodné výrobní číslo může vrátit obě karty. Rozlište je podle názvu zobrazeného při kontrole detailů a podle stávajícího zaškrtnutí. Jsou-li možnosti nerozlišitelné, vyjasněte výběr před uložením. Klikněte na **Uložit**.
3. Na cílové kartě ověřte, že se původní zápis zobrazil se správným datem a obsahem. Pak editor téhož zápisu otevřete znovu, zrušte zaškrtnutí pouze u duplicitní karty a uložte. Ověřte, že zápis na cílové kartě zůstal a ze seznamu aktivit duplicitní karty zmizel. Stejně postupujte u dalších zápisů. Při opakování nejdřív zkontrolujte, které vazby jsou už uložené.

## 3. Zachovejte přílohy

1. Na obou kartách otevřete **Karty → Dokumenty**. Stejný zobrazovaný název dokumentu ještě nepotvrzuje shodu souborů. Kliknutím na řádek otevřete detail a ověřte název souboru, případně jeho obsah. Při neověřené shodě zachovejte oba soubory.
2. V detailu zdrojového dokumentu klikněte na **Stáhnout** a počkejte, až CRM vydá soubor. Na cílové kartě v **Dokumentech** použijte **Přidat → Vyberte soubor → Uložit**. Před uložením zkontrolujte název a podle potřeby přeneste kategorii a poznámku. Ověřte nový řádek v dokumentech cílové karty. Nahraná kopie má vlastní datum a autora uložení.

## 4. Odstraňte ověřenou duplicitu

1. Před výmazem ověřte cílové ID a úplnost karty podle seznamu z prvního kroku. Ověřte také, že žádná vazba určená k zachování nezůstala dostupná pouze přes duplicitní kartu. Pro trvalý výmaz vyžádejte potvrzení konkrétního ID duplicitní karty.
2. Na detailu duplicitní karty zvolte v levém panelu **Smazat** (červený koš) → **Stroje a zařízení**. V dialogu **Smazat projekt** zkontrolujte kartu podle názvu a ID v adrese a potvrďte **Ano**.
3. V seznamu se stejným filtrem výrobního čísla ověřte jediný výsledek. Otevřete jej, zkontrolujte ID cílové karty a potvrďte přítomnost všech servisních zápisů, zakázek a příloh podle původního seznamu.
