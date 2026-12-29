# TableToFile.exe – spuštění SQL skriptu a export dat z NexusDB

`TableToFile.exe` je nástroj pro příkazový řádek, který umožňuje externí aplikaci nebo dávkovému souboru pracovat s databází Contactu. Připojí se k zadanému profilu NexusDB, provede SQL skript a uloží výsledek dotazu do souboru. Volající aplikace tak může získat data bez vlastního připojení k NexusDB.

## Spuštění

Program očekává tři parametry v pevném pořadí.

```bat
TableToFile.exe "<profil NexusDB>" "<soubor SQL>" "<výstupní soubor>"
```

1. **Profil NexusDB** určuje server a databázi, nad kterou se skript provede. Příkladem místního připojení je `LOCAL://Local server\Demo`, síťového připojení `TCPIP://Databox@192.168.1.100\Demo`.
2. **Soubor SQL** obsahuje dotaz nebo posloupnost příkazů v jazyce SQL pro NexusDB.
3. **Cesta k výstupnímu souboru** určuje, kam program výsledek uloží. Podle přípony souboru zvolí formát exportu. Cílová složka musí existovat. Soubor stejného jména program při exportu přepíše.

Při spuštění bez parametrů program vypíše nápovědu.

## Příklad exportu počtu firem

Do souboru `C:\Export\PocetFirem.sql` uložte dotaz v kódování **Windows-1250 bez BOM**.

```sql
SELECT 'Firmy' AS AGENDA, COUNT(*) AS POCET
FROM FIRM;
```

V příkazovém řádku přejděte do složky s programem a spusťte export. Název `Demo` nahraďte názvem svého profilu.

```bat
TableToFile.exe "LOCAL://Local server\Demo" "C:\Export\PocetFirem.sql" "C:\Export\PocetFirem.csv"
```

Pokud tabulka `FIRM` obsahuje 123 záznamů, bude mít soubor `PocetFirem.csv` následující obsah.

```csv
"AGENDA";"POCET"
"Firmy";"123"
```

## Formáty výstupu

| Přípona | Způsob zápisu |
| --- | --- |
| `.csv` | První řádek obsahuje názvy sloupců. Hodnoty jsou v uvozovkách a odděluje je středník. Pokud dotaz nevrátí žádné řádky, soubor obsahuje pouze záhlaví. |
| `.raw` | Hodnoty se zapisují za sebou bez záhlaví a bez oddělovačů sloupců a řádků. V uvedeném příkladu vznikne `Firmy123`. |
| `.cotx` a ostatní přípony | Každý řádek obsahuje dvojice názvů sloupců a hodnot, například `"AGENDA=Firmy","POCET=123"`. |

CSV používá kódování **Windows-1250 bez BOM**. Uvnitř textových hodnot program zapisuje středník jako `%3B`, uvozovky jako `%22` a procento jako `%25`. Při načítání CSV nejprve rozdělte řádek na jednotlivá pole a teprve poté dekódujte jejich obsah. Text `Čaj%3B káva` tak přečtete jako `Čaj; káva`.

Pokud potřebujete při exportu zachovat sekundy u času nebo desetinná místa u částky, převeďte hodnotu na text přímo v dotazu, například `CAST(CASTKA AS VARCHAR(32)) AS CASTKA`.

## Skripty se zápisem do databáze

Skript může také měnit data pomocí příkazů `INSERT`, `UPDATE` nebo `DELETE`. Každé spuštění programu otevře novou databázovou relaci. Příkazy, které sdílejí dočasné tabulky nebo tvoří jednu transakci, proto patří do stejného skriptu. Na jeho konec zařaďte `SELECT`, který vrátí výsledek ke kontrole, například aktuální stav upraveného záznamu.

**Export může selhat i po úspěšném zápisu do databáze.** Pokud výstup chybí, před opakováním zápisu nejprve ověřte stav dat samostatným dotazem.

## Kontrola výsledku při automatickém spuštění

Po ukončení programu zkontrolujte návratový kód, zprávy ve výpisu a obsah nově vytvořeného souboru. Samotný kód `0` úspěšný export nezaručuje. Sledujte zejména zprávy označené `[#]` nebo `[!]`. U CSV ověřte také očekávané názvy a pořadí sloupců.

| Časté chybové kódy | Význam |
| --- | --- |
| `2` | Soubor SQL chybí nebo je prázdný. |
| `3` | Připojení k profilu NexusDB selhalo. |
| `4` | Provedení SQL skriptu selhalo. |
| `5` | Export do CSV selhal. Zkontrolujte cílovou cestu a zda skript vrací výsledek pomocí `SELECT`. |

Pro každé spuštění použijte vlastní výstupní soubor. Při souběžném zpracování se tak výsledky nepřepíšou a při chybě aplikace nenačte data z předchozího spuštění.
