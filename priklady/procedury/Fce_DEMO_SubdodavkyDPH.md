# DEMO – součet subdodávek v rozpočtu zakázky

Po uložení řádku Subdodávek zapíše [funkce Fce_DEMO_SubdodavkyDPH](Fce_DEMO_SubdodavkyDPH.sql) do Rozpočtu součet sloupce **Celkem s DPH** za aktuální zakázku. Částka už obsahuje DPH. Znovu ji nenásobíme počtem.

Výpočet částky na každém řádku popisují [výpočty Subdodávek včetně DPH](DEMO_Sub_Vypocty.md). Najdete tam i konfiguraci polí a kontrolní SQL.

## Nastavení v NXManageru

V profilu DEMO patří do existující sekce `[BASE]` v `TABSET.BASE_SET` pro `CPCT=26001, CT=4, ID=4` tento klíč.

```ini
[BASE]
WEB_AfterPost=Fce_DEMO_SubdodavkyDPH
```

Zachovejte ostatní klíče a před změnou ověřte, zda tabulka už nemá jinou obsluhu události. U cílového pole `ADDSET.ID=44, CPCM=6060, CM=54` jsme odstranili původní volání této funkce přes `[STORED_FUNCTION] Name`. Starý výraz odkazoval na Cena CZK. V DEMO zůstal `Expression=[T_26001_4.Celkem s DPH]`. Samotné otevření zakázky dříve zobrazovalo uloženou částku. Přepočet spouští uložení subdodávky.

## Vazby a uložení

| Účel | Klíče v DEMO |
|---|---|
| Zakázka | `NOTE.NOTES_OWNER='02_PROJEKTY'`, `NOTE.CPCN/CN = TABLE_CPCX/TABLE_CX` |
| Řádky | `TABROW.ID=4, CPCT=26001, CT=4`, `CPCX/CX` odpovídají zakázce |
| Celkem s DPH | `TABDATA.ID=4, CPCM=6060, CM=41`, spojení na řádek přes oba klíče `CPCR/CR` |
| Suma subdodávek | `ADDITION.ID=34, CPCM=6060, CM=54, TYP=40`, stejná dvojice `CPCX/CX` |

Funkce přepočítá všechny odpovídající řádky. Při prázdném součtu vrátí agregace nulu. Pomocná funkce profilu `StringReplace` převádí desetinnou čárku na tečku před převodem na `numeric(18,2)` a zpět při zápisu. V DEMO má parametry i výsledek typu `varchar(50)`. Delší konfiguraci jí nepředávejte celou. Běžné `REPLACE` v ověřené verzi NexusDB nefungovalo.

Existující záznam se aktualizuje včetně `LASTEDIT, EDDATE, SYNDATE`. Pokud chybí, funkce ho založí včetně `CREATOR, CRDATE`. Používá přihlášeného uživatele a serverový čas. Číslo `CD` přiděluje v rámci `CPCD=6060` jako maximum plus jedna. Při souběžném zakládání může dojít ke kolizi. Před přenosem ověřte číslování, souběh zápisů, klíče, typy a pomocné funkce cílového profilu. SQL nahrazuje stejnojmennou rutinu.

## Ověření 14. 12. 2026

1. V transakci se dvěma zakázkami jsme ověřili UPDATE na 484 000 Kč (302 500 + 181 500) a INSERT na 12 100 Kč. Po ROLLBACK jsme zkontrolovali původní data.
2. V CONTACT Web jsme znovu uložili existující subdodávku s cenou 10 000 Kč a DPH 21 %. Chybějící dodatek vznikl v ADDITION a hlavní karta zobrazila 12 100 Kč. Kontrolní zakázka zůstala beze změny.
3. Při opakovaném testu zkontrolujte, že pro cílovou dvojici klíčů a dodatek existuje právě jeden řádek. Výsledek `1` sám nepotvrzuje zápis, protože funkce jej vrací i při přeskočení jiné agendy.

Ověřený spouštěč je uložení řádku. Chování po smazání, přesunu mezi zakázkami a souběžném vkládání nebylo testováno. Starší zakázky se hromadně nepřepočítaly.
