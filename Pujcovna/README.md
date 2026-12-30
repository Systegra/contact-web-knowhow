# Půjčovna

Půjčovna je konfigurovatelné řešení pro pronájem strojů, zařízení a příslušenství v Databox CONTACT. Zákaznické profily se liší podle vybavení, způsobu předávání, měření a účtování. Tato dokumentace zachycuje postupy z referenčního profilu pro vysoušení budov k 14. 12. 2026. Kapitola o nabídkách doplňuje výsledky zkoušek na kopii profilu z 22. 12. 2026.

| Kde začít | Obsah |
|---|---|
| [Profil a datový model](profil.md) | Agendy, karty, vazby na zákazníka a stroj, klíče tabulek, původní vzorce. |
| [Nabídky v CONTACT Web](nabidky.md) | Založení projektu a dokladu, číslování verzí, výběr z katalogu, přílohy, sleva a DPH. Postup při uložení samotné hlavičky. |
| [Doklady a účtování](doklady.md) | Provozní pravidla a testy, 23 akcí CP6, 17 sekcí SQL, stavové kódy, přiřazení po uložení a tiskové šablony. |
| [Pohledy VIEWS z CP6 do CONTACT Web](pohledy.md) | Mapování polí, šířky sloupců, filtry, řazení, úpravy klienta a kontrola výsledků. |
| [Migrace CP6 do CONTACT Web](migrace.md) | Akce bloků, práce s původními skripty, jejich závislosti a návrh přenosu do NexusDB. |

## Jak sledovat nájem

1. **Nabídka a zakázka.** Nabídka může být samostatný obchodní případ i typ dokladu. Při převodu zachovat návaznost na původní řádky.
2. **Dodací list.** Sledujeme konkrétní kus nebo množství, číslo zdrojového dokladu, skutečnou sazbu a období. U jednoho kusu může vzniknout několik navazujících účtovaných úseků.
3. **Průběžka.** Technik vidí všechny dosud dodané artikly zakázky na jednom pracovním dodacím listu. Při převzetí označí kus jako průběžně vrácený. Později vystavená vratka zachová skutečný den vrácení.
4. **Účtování.** U vráceného kusu se nájem uzavře. U nadále dodaného kusu se vyúčtovaný úsek oddělí a další začíná následující kalendářní den. **Zapůjčení i vrácení ve stejný den je jeden účtovaný den.**
5. **Soupis.** Zákazník dostává PDF s rozpisem vrácených zařízení k danému okamžiku.

Při výpočtu nesčítat všechny hlavičky zakázky. Stejné plnění se může objevit na původním dodacím listu, průběžce i soupisu. Ověřit shodu podle položky a období.

## Co přenést do dalšího profilu

Nejprve porovnat používané doklady, přiřazení akcí, sazby a pravidla pro termíny. Klíče polí, čísla stavů a šablony v příkladech patří referenčnímu profilu. Shodné číslo barvy může mít jiný význam u dokladu, stroje a služby.

## Náměty k dalšímu rozvoji

Odděleně od migrace lze posoudit kalendář dostupnosti, kontrolu překryvů a nevyúčtovaných období, hromadné vyúčtování, QR předávání, podpis, fotodokumentaci, servis a návratnost strojů. Pro zákaznický portál nejprve vymezit oprávnění. AI může vyhledávat odchylky a připravovat návrhy ke kontrole. Částky mají být reprodukovatelné z dat a výpočtových pravidel.

## Související kapitoly

- [Uživatelské tabulky a vazby](../03_uzivatelske_tabulky_a_master_detail.md)
- [Databázové bloky a projekty](../09_databazove_bloky_a_projekty.md)
- [Funkce, procedury a výpočty](../11_funkce_procedury_a_vypocty.md)
