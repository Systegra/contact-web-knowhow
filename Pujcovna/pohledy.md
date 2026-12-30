# Převod pohledů VIEWS z CP6 do CONTACT Web

Postup ověřený 30. 12. 2026 na místním zrcadle ATP. CP6 a web čtou stejnou tabulku `VIEWS`. K původní definici pohledu lze připojit webové sekce a zachovat jeho klíč i nastavení pro CP6. **Šířky sloupců v tomto řešení používají místní úpravu klienta.** Samotný přenos databáze proto nezaručuje stejný vzhled.

## 1. Rozlišit definice pohledů od předvoleb uživatelů

Před změnou zálohujte tabulku i používanou verzi webového klienta. V ATP byla záloha tabulky pojmenována `ATP_VIEWS_CP6_BAK`. Při dalším převodu použijte novou zálohu.

| Co kontrolovat | Jak postupovat |
|---|---|
| `CPCEX` a `CEX` | Dvojice určuje jeden záznam. Název se může opakovat v různých agendách. |
| `VIEWNAME` | `FIRMVIEWER` označuje firmy, `NOTEVIEW_<blok>` projekty jednoho bloku, `NOTEVIEWER` obecný projektový pohled a `TABLEVIEWER_<CPCT>_<CT>` uživatelskou tabulku. |
| `NAZEV`, `PUBLIC` | Ponechte název včetně předpon a původní viditelnost. Rozsah dat a dostupnost pohledu ověřte také pod běžným účtem. |
| `VIEW` | Převádějte pojmenované definice s `[VIEW]`. Ponechte zdrojovou část, k ní připojte webové sekce. Při opakování přeskočte záznamy s existujícím `[WEB.SQL]`, pokud je cíleně neaktualizujete. |
| Záznamy bez názvu | Sekce jednotlivých uživatelů s `View=…` určují výchozí pohled v CP6. Samostatnou funkci mají také `OVERVIEW_TABLE_…` se sekcí `[OVERVIEW]`. Tyto záznamy nepřevádějte jako nové pojmenované pohledy. |

## 2. Převést sloupce a šířky

V `[VIEW]` čtěte `VisibleColumns` a `ColumnWidths` společně podle pořadí. Nejprve vytvořte dvojice pole a šířka. Potom vyřaďte výběrový sloupec `CO_Selection` i jeho šířku, protože web vykreslí vlastní zaškrtávátka. Vynechání samotného názvu posune všechny šířky o jednu pozici.

Zkrácený příklad z Přehledu předmětů nájmů

```ini
[VIEW]
VisibleColumns=CO_Selection,CO_COLORStr,CS_IDENT_NOTE,CS_Subject1Str
ColumnWidths=55,87,100,282
SortFields=CO_EDDATE-
```

| Pole CP6 | Pole webu | Záhlaví | Šířka v px |
|---|---|---|---:|
| `CO_Selection` | výběr řádku webu | zaškrtávátko | řídí web |
| `CO_COLORStr` | `COLOR` | Stav | 87 |
| `CS_IDENT_NOTE` | `IDENT_NOTE` | Číslo projektu | 100 |
| `CS_Subject1Str` | `SUBJECT1_FIRMA` | Firma | 282 |

### Jak určit zdroj hodnoty

- `CO_…` obvykle označuje pole aktuálního záznamu. U tabulky ověřte `TABDEF.FIELDNAME`. Například `CO_NUMBER2` může znamenat množství nebo cenu podle konkrétní tabulky.
- `CS_…` odkazuje na nadřízený subjekt. V přehledu dokladů je číslo projektu v `NOTE.IDENT`, číslo dokladu v `TABROW.IDENT`. Pro odlišení použijte dva různé aliasy.
- `CA_N_…_4` a `CA_F_…_1` jsou dodatky projektů a firem. Definici hledejte v `ADDSET`, hodnotu v `ADDITION`. V ATP jsou dvojice ID definice a hodnoty `44/34` pro projekt a `41/31` pro firmu.
- `CT_<CPCM>_<CM>` nejprve vyhledejte v `TABDEF` příslušné tabulky. Při vyplněném `FIELDNAME` čtěte přímo `TABROW`. Ostatní hodnoty vyžadují podle typu `TABDATA`, `TABMEMO` nebo `TABFILES`.
- Pro spojení používejte obě části klíče a správné ID agendy. Volitelné údaje připojujte přes `LEFT JOIN`. Více hodnot stejného subjektu předem seskupte tak, aby jediná položka nevytvořila více řádků.
- Pokud historická definice chybí, zachovejte pozici a původní identifikátor sloupce. Zkontrolujte, zda se dochovaly hodnoty. Chybějící údaje nedoplňujte podle podobnosti názvu.

## 3. Zapsat webové sekce

Příklad ukazuje princip pro stav a číslo projektu u dodaných předmětů. Jde o výřez bez ostatních sloupců a bez klientského nastavení šířek.

```ini
[OPTIONS]
DisableCache=1
CP6Layout=1
[WEB.FIELDS]
CPCR=
CR=
CPCN=
CN=
NOTES_OWNER=
COLOR=Stav
IDENT_NOTE=Číslo projektu
[WEB.SQL]
SELECT r.CPCR AS "CPCR", r.CR AS "CR",
       n.CPCN AS "CPCN", n.CN AS "CN",
       n.NOTES_OWNER AS "NOTES_OWNER",
       CASE r.COLOR WHEN 16711680 THEN 'dodán' ELSE '' END AS "COLOR",
       n.IDENT AS "IDENT_NOTE"
FROM TABROW r
LEFT JOIN NOTE n ON n.CPCN=r.CPCX AND n.CN=r.CX
WHERE r.ID=4 AND r.CPCT=6060 AND r.CT=2 AND r.COLOR=16711680
ORDER BY r.EDDATE DESC
```

V `[WEB.FIELDS]` musí názvy odpovídat aliasům ve výsledku `[WEB.SQL]`. Prázdný popisek ponechá technický klíč pro navigaci. U viditelných polí zachovejte pořadí CP6 v definici i v dotazu. Pro formátování web rozlišuje například přípony `_DATE`, `_DATETIME`, `_USER`, `_ICON`, `_CATEGORY`, `_CHECKBOX`, `_TEXT` a `_FILE`.

### Co zajišťuje místní klient

`DisableCache=1` vypíná použití uložených dat pohledu. `CP6Layout=1` je místní označení převodu. V ATP se při nasazení z definic vytvořil soubor `layout.json` a jeho obsah se vložil do webového klienta. Klient vybírá rozložení podle `CPCEX_CEX` a názvu pohledu, kontroluje přítomnost `WEB.FIELDS` a ponechává přednost existujícímu `COLUMNS`. Pro každý datový sloupec používá `dataField`, `caption`, `width` a `type`. Díky tomu zobrazí záhlaví i u prázdné tabulky.

Po přejmenování pohledu, změně šířek nebo aktualizaci klienta zkontrolujte soulad rozložení s databází. U obecného `NOTEVIEWER` bylo potřeba doplnit oba seznamy pohledů, včetně **Pohledy → Možnosti**. Při otevření projektu z různých bloků se používá `NOTES_OWNER` daného řádku. Při odlišnostech vzhledu prověřte také uživatelské nastavení mřížky v prohlížeči.

## 4. Převést filtry a řazení

| Zdroj CP6 | Převod a kontrola |
|---|---|
| `Filter=Hex:…` | Zjistěte pole, operátor a hodnotu původního filtru. Ověřte význam proti konfiguraci konkrétní tabulky a vyjádřete podmínku ve `WHERE`. Původní zápis zůstane pro CP6. |
| Stav „dodán“ | U `6060_2` odpovídá `r.COLOR=16711680`. Stejná barva na hlavičce dokladu označuje otevřený dodací list. |
| „Nabídky aktuální“ | Historická hodnota „Nabídka“ byla v tabulce `26001_1` přiřazena dnešnímu stavu „Aktuální nabídka“ (`16777215`). Tabulka byla prázdná, proto zbývá ověřit význam na reálných řádcích. |
| `SortFields=CO_CRDATE-` | Koncové minus určuje sestupné řazení, například `ORDER BY n.CRDATE DESC`. Bez znaménka se řadí vzestupně. |
| `SortFields=CO_IconTypeStr-,CO_IDENT` | Zachovejte pořadí klíčů a směr každého zvlášť. U textových popisků zkontrolujte rozdíl mezi řazením podle popisku a číselného kódu. |
| Skryté řadicí pole | Přehled předmětů nájmů používá `ORDER BY r.EDDATE DESC`, i když datum změny není viditelným sloupcem. |

Filtr vložený do SQL omezuje už výsledek dotazu. Vymazání filtru v mřížce proto nezobrazí řádky vyloučené podmínkou `WHERE`.

## 5. Kontroly po převodu

- **Čísla.** Při čtení přes TableToFile se v tomto prostředí některé převody na `NUMERIC(18,4)` zobrazily prázdné. Pro výstup pohledů se osvědčilo `CAST(NULLIF(StringReplace(TRIM(d."VALUE"),',','.'),'') AS DOUBLE PRECISION)`. Kontrolní řádek zobrazil 30 dní × 390 Kč = 11 700 Kč. Jde o zobrazení hodnot, účetní výpočty se nemění.
- **Poznámky.** U starých polí `MEMO` a `POZN` pomohl textový náhled prvních 1 500 znaků. Místní klient převede RTF včetně českých znaků na první čitelný řádek. Původní poznámku ponechte celou.
- **Rozsah.** Ze 47 záznamů se rozšířilo 15 pojmenovaných pohledů. U všech 47 zůstaly zachované původní definice, klíče, názvy a příznaky viditelnosti. Dalších 32 záznamů zůstalo beze změny včetně dvou dříve funkčních webových pohledů. Výchozí volby uživatelů se převáděly samostatně v dalším kroku (oddíl 6).
- **Výsledky.** Všech 15 dotazů bylo spuštěno v databázi. Přehled dokladů vrátil 5 838 řádků, dodané předměty 254, nájmy 37, nabídky v bloku projektů 43, zařízení 379 a archiv nabídek 140. Počty platí pro testovací kopii k datu ověření.
- **Prohlížeč.** Ověřeny byly vybrané pohledy včetně nájmů, dokladů, dodaných předmětů, obecných projektů a prázdných starších nabídek. Porovnejte i konkrétní hodnoty, viditelnost sloupců a jejich šířky. Samotný počet řádků neodhalí prázdné číselné dodatky.

## 6. Výchozí pohledy jednotlivých uživatelů

**V ATP vyžaduje otevření výchozího pohledu úpravu webového klienta.** Klíče `CP6Default_…` jsou místní rozšíření. Převod zachycuje volby CP6 v okamžiku migrace. Pozdější změny v CP6 se automaticky nepřenášejí.

### Jak přiřadit pohled účtu

1. V záznamech `VIEWS` bez názvu vyhledejte v poli `VIEW` sekce `[<DOMNAME>]` s řádkem `View=…`. Agendu určuje `VIEWNAME` téhož záznamu. Sekce `[OVERVIEW]` vynechte.
2. Vyžadujte přesnou shodu s `USERSET.DOMNAME`. Neznámé účty vypište zvlášť. Nepřiřazujte jejich volby podle podobného jména.
3. Pro pojmenovanou volbu najděte právě jednu definici se stejným `VIEWNAME` a přesným `NAZEV` včetně předpony. V ATP musela mít `PUBLIC=1` a sekci `[WEB.SQL]`. Při chybějící nebo nejednoznačné shodě zápis zastavte. Ověřte také dostupnost pohledu pro daný účet.
4. Do sekce `[LISTS]` v `USERSET.SET_NOTE` vložte klíč `CP6Default_<VIEWNAME>`. Hodnotou je `CPCEX_CEX` cílového pohledu. Pro výslovnou volbu `<Výchozí>` zapište `DEFAULT`. Chybějící klíč ponechává původní chování klienta. Pole `USERSET.VIEWS` ani původní předvolby CP6 se při tomto převodu nemění.

Výřez nastavení správce v ATP

```ini
[LISTS]
CP6Default_FIRMVIEWER=6060_1
CP6Default_NOTEVIEW_01_OBCHODNIPRIPADY=25000_8
CP6Default_NOTEVIEW_02_PROJEKTY=6060_6
CP6Default_NOTEVIEW_04_STROJEAZARIZENI=1620_4
CP6Default_TABLEVIEWER_1620_2=1620_2
CP6Default_TABLEVIEWER_6060_2=25000_7
CP6Default_TABLEVIEWER_25000_1=DEFAULT
CP6Default_PRODUCTVIEWER=16990_9
```

U Předmětu nájmu označuje `6060_2` tabulku a `25000_7` její pohled. U Dokladů zakázky se oba klíče shodují jen náhodou. Hodnotu vždy přečtěte z definice pohledu.

### Jak klient otevírá agendy

- Při spuštění může přihlášená relace obsahovat staré předvolby. V ATP se proto při inicializaci načte aktuální nastavení přes `getExtendedUserset` pro přihlášené `DOMNAME`. Po kontrole identity klient obnoví pouze klíče s předponou `CP6Default_` a znovu sestaví nabídku pomocí `buildNavigationItems()`.
- V hlavní nabídce klient upraví odkaz i akci kliknutí pro firmy, projektové bloky a sklady. K základní cestě přidá `/view/<CPCEX>/<CEX>` pro platnou dvojici kladných čísel. Například Nájemní zakázky správce vedou na `#/noteblocks/02_PROJEKTY/view/6060/6`. Při `DEFAULT` vede odkaz na základní seznam.
- Samostatně ošetřete boční nabídku projektových bloků a přehledy tabulek přes `goToNotesTableOverview` a `goToFirmsTableOverview`. U projektové tabulky musí být znám také blok. Bez pojmenované volby se použije běžné otevření přehledu. Ruční výběr jiného pohledu a přímé odkazy na detail ponechte funkční.

### Ověření a návrat změn

Na zrcadle ATP bylo ze 44 voleb šesti profilů převedeno **28 voleb dvou existujících účtů**. Správce měl 12 pojmenovaných a 4 standardní volby, druhý účet jednu pojmenovanou a 11 standardních. Zbylých 16 voleb čtyř profilů bez odpovídajícího účtu zůstalo v CP6.

- Po zápisu znovu načtěte `SET_NOTE`. V ATP kontrola všech 28 voleb proti CP6 potvrdila i zachování ostatního obsahu. Automatický test porovnal cíle odkazů a kliknutí v hlavní nabídce pro oba účty.
- V prohlížeči otevřete agendu z nabídky bez ručního výběru pohledu. Zkontrolujte adresu, nadpis a po dokončení načítání také sloupce a data. Pod správcem byly ověřeny Firmy, Nabídky, Nájemní zakázky, Přístroje a zařízení, Sklady a z boční nabídky Doklady zakázky a Předmět nájmu. Po návratu ze Skladů se znovu otevřel Přehled nájmů.
- Druhý účet nebyl ověřen přihlášením v prohlížeči. Pro kontrolu rozdílů má u Nájemních zakázek otevřít standardní seznam a u Přístrojů a zařízení stejný pohled `1620_4` jako správce.

Před zápisem zálohujte `DOMNAME` a `SET_NOTE` dotčených účtů (v ATP `ATP_VIEW_DEFAULTS_BAK`) i aktuální klientský soubor `main.*.js` včetně předchozí úpravy šířek. Při zápisu i návratu ověřte shodu celého `SET_NOTE` s očekávanou verzí, aby nepřišly o změny provedené mezitím. Při opakování nevkládejte duplicitní klíče. V místní složce `output/zalohy/views-cp6/` jsou pro tuto instalaci `defaults-apply.sql`, `defaults-undo.sql` a `before-defaults.js`. Po aktualizaci webu přeneste úpravu do nové verze klienta a zopakujte test nabídky i šířek sloupců.

Související kapitoly najdete v [přehledu Půjčovny](README.md) a v [dokumentaci uživatelských tabulek](../03_uzivatelske_tabulky_a_master_detail.md).
