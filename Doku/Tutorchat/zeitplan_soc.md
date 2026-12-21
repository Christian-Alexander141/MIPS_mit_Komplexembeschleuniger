# Zeitplan SoC – fertig bis Sonntag, 20.12.2026, 20:00

**Ziel „SoC durch“:** Die Golden Testbench besteht mit deinem `MIPS/`-Ordner (`Aufgabe06/run_golden_tb.sh`),
und die XDC für das Arty S7-50 ist fertig. Montag bis Mittwoch bleiben dann für VivaClaw, den Agentenlauf und das
Kapitel (Abgabe Mi 23.12., 23:00).

**Arbeitsteilung neu (Sa 19.12., 23:09, deine Entscheidung):** Claude schreibt RAM und uart_io komplett
(erledigt 23:11, beide mit Testbench geprüft). Du baust Adressdekoder, Lese-Multiplexer, CMUL, `soc_top` und die XDC.

**Annahmen:** Sonntag 09:00–20:00, Mittag 12:30–13:15. Etwa 10,25 h Arbeitszeit bei etwa 9,25 h Bedarf, also etwa 1 h Puffer,
mit gestrichenem M6 etwa 2 h. Stimmen die Zeiten nicht, sag Bescheid; dann verschiebe ich die Meilensteine.

**Prüfung:** `Doku/Tutorchat/stand_pruefen.sh` (prüft nur, ändert nichts). Ein Meilenstein gilt als erledigt, wenn
die genannte Zeile `[OK]` zeigt.

**Arbeitsteilung neu (So 20.12., 19:15, deine Entscheidung):** Zurück zum ursprünglichen Plan. Du baust nur Beschleuniger,
Adressdekoder und Lese-Multiplexer (fertig). Claude schreibt `soc_top` und die XDC (erledigt 19:20) und lässt die Golden TB laufen.

## Meilensteine

| # | Fällig | Meilenstein | Wer | Erledigt, wenn | Aufwand |
|---|---|---|---|---|---|
| M2 | ✔ Sa 23:11 | uart_io vollständig | Claude | `uart_io [OK]` | – |
| M3 | ✔ Sa 23:11 | TB für uart_io | Claude | `[TB OK]` unter uart_io | – |
| M4 | ✔ Sa 23:11 | RAM 1024 × 32, asynchron lesen | Claude | `RAM [OK]` | – |
| M1 | So 09:30 | Adressdekoder ohne Latches | du | `Adressdecoder [OK]` | 0,5 h |
| M5 | So 11:30 | CMUL nach Registerkarte (0x7F00, START, STATUS, Ergebnisse) | du | `CMUL [OK]` | 2 h |
| M6 | gestrichen | eigene TB für CMUL: ein Testfall richtig (optional) | du | `[TB OK]` unter CMUL | 1 h |
| M7 | ✔ So 19:20 | `soc_top` verdrahtet, Ports genau `clk, rst, uart_rx, uart_tx` | Claude | `soc_top [OK]` | 1,75 h |
| M8 | So 18:00 | Golden Testbench bestanden | du | `Golden TB [OK]` | 3 h |
| M9 | ✔ So 19:20 | XDC: 4 Pins, IOSTANDARD, Takt 12 MHz | Claude | `XDC [OK]` | 1 h |
| Ziel | So 20:00 | Puffer, alles grün | | alle Zeilen `[OK]` | 1 h |

**Wenn es eng wird:** zuerst M6 streichen, die Golden TB prüft CMUL mit. Danach den Puffer nutzen.
M8 und M9 werden nicht gekürzt.

**Anschluss der neuen Blöcke in `soc_top`:** Beide bekommen `write` = `memwrite` der CPU und ihr `cs_` vom
Dekoder; sie verknüpfen das intern selbst. Die alte CMUL-TB `tb_beschleuniger.vhd` gehört zur Demo. Löschst
oder ersetzt du sie, verschwindet die Zeile `[TB !!]`.

## Bewertung bei jeder Prüfung

- **Vor Plan:** alle fälligen Meilensteine erledigt, und der nächste ist schon fertig.
- **Im Plan:** alle fälligen erledigt, oder ein fälliger ist höchstens 30 min überfällig.
- **Hinter Plan:** ein Meilenstein ist mehr als 30 min überfällig. Rückstand = geplanter Aufwand der überfälligen Meilensteine (halb fertig zählt halb).

## Prüftermine

Sa 19:47 · Sa 22:47 · So 10:07 · So 13:07 · So 16:07 · So 19:07 · So 20:03 (Abschluss).

Nachts finden keine Prüfungen statt. Die Termine laufen nur, solange diese Claude-Sitzung in VS Code offen ist. Ist sie zu, schreib „Zeitplan-Check“.

## Prüfprotokoll

| Zeit | Erledigt | Bewertung | Nächster Schritt |
|---|---|---|---|
| Sa 16:49 | – (Start; CPU und LeseMux schon OK) | Start | M1 Adressdecoder |
| Sa 17:12 | – | Plan angepasst: Abendessen vorgezogen, M1 auf 18:20; ab M2 unverändert (spätere Essenspause entfällt) | nach dem Essen M1 Adressdecoder |
| Sa 19:47 | – (seit 16:57 keine gespeicherte Änderung) | **hinter Plan**, ≈ 0,5 h formal (M1 überfällig), praktisch ≈ 1,5 h (M2 noch nicht begonnen) | M1 fertig, dann M2; Vorschlag: M3 nur Senden, M4 auf So 10:00, M5 auf So 12:00, M6 streichen |
| Sa 22:47 | – (seit 16:57 keine gespeicherte Änderung) | **hinter Plan**, ≈ 4,25 h (M1–M3 überfällig, ab 23:00 mit M4 ≈ 5,25 h). Rest ohne M3/M6 ≈ 11,5 h, morgen 09–20 Uhr nur ≈ 10,25 h | Ziel 20:00 nur mit Start 08:00 oder Ende 21:00 ohne Puffer; morgen zuerst M1 (20 min), dann M2 |
| Sa 23:11 | M2, M3, M4 (Claude, neue Arbeitsteilung) | Plan neu aufgesetzt, **im Plan**, ≈ 1 h Puffer | So 09:00 M1 Adressdekoder |
| So 13:07 | – (keine Code-Änderung seit Sa 23:11; vormittags CMUL-Planung im Schaubild `Beschleuniger_Plan.svg`) | **hinter Plan**, ≈ 3 h (M1 seit 09:30, M5 seit 11:30 überfällig, Planung zählt ≈ 0,5 h). Rest ≈ 7,25 h ohne M6, bis 20:00 ≈ 6,2 h | M6 streichen; sofort M1 (20 min), Ⓐ–Ⓖ bis 14:00 klären, CMUL bis 15:30, soc_top bis 17:00, Golden TB bis 19:30, XDC bis 20:30 |
| So 16:09 | – (keine Code-Änderung seit Sa 23:11; CMUL-Planung Ⓐ, Ⓑ, Ⓕ, Ⓖ im Schaubild abgeschlossen, offen nur Ⓒ Ⓓ Ⓔ Ⓖ-Detail) | **hinter Plan**, ≈ 3,75 h (M1, M5 und M7 überfällig, M6 gestrichen, Planung zählt ≈ 0,5 h). Rest ≈ 7,75 h, bis 20:00 nur ≈ 3,85 h | Ziel 20:00 nicht mehr erreichbar; realistisch ≈ 24:00. Sofort M1 (20 min), dann CMUL bis 18:00, soc_top bis 19:45, Golden TB bis 22:45, XDC bis 23:45 – oder Golden TB/XDC auf Mo früh |
| So 19:07 | – (M5 angefangen: Registerdecoder fertig und geprüft, Steuerwerk in Arbeit, `lesepfad.vhd` leer; M1 weiter mit Latches) | **hinter Plan**, ≈ 6,75 h (M1, M5 zu ≈ ¼, M7, M8 überfällig). Rest ≈ 7,5 h, bis 20:00 nur ≈ 0,9 h | Ziel 20:00 nicht erreichbar. Vorschlag: XDC jetzt vorziehen (unabhängig, ≈ 30 min, nur die 4 Ports), dann Steuerwerk, M1, Operanden/Rechenwerk/Ergebnis/Lesepfad, soc_top heute; Golden TB Mo früh |
| So 19:20 | M7 `soc_top` und M9 XDC (Claude, neue Arbeitsteilung). Golden TB mit Platzhaltern für Dekoder und CMUL (nur Scratchpad) **bestanden**, 36/36 Bytes | Rest nur noch M1 (≈ 0,5 h) und M5 (≈ 1,5 h), dann M8 = Golden TB mit deinen Blöcken. Ende ≈ 22:00 realistisch | Steuerwerk fertig, dann Operanden, Rechenwerk, Ergebnisregister, Lesepfad, `beschleuniger` mit Ports wie in `soc_top`; M1 dazwischen |
| **So 20:03 Abschluss** | M2, M3, M4 (Claude), M7 `soc_top` und M9 XDC `[OK]` (Claude). CMUL: Registerdecoder und Steuerwerk fertig (du); Rechenwerk in Arbeit; Operanden, Ergebnisregister, Lesepfad (Datei leer) und Toplevel offen | **Ziel nicht erreicht.** Offen: M1 Adressdekoder (Latches, ≈ 0,5 h), M5 Rest (≈ 2–2,5 h im heutigen Tempo), M8 Golden TB mit deinen Blöcken (≈ 0,5–1 h, `soc_top` ist mit Platzhaltern schon nachgewiesen). Zusammen ≈ 3–4 h | Heute bis ≈ 23:30 weiter, oder Rest Mo früh (dann Mo ≈ 3–4 h weniger für VivaClaw und Agentenlauf) |
| So 21:00 Feierabend | + Rechenwerk fertig (du) | Rest Mo früh: Operanden, Ergebnisregister, Lesepfad, Toplevel, M1, dann M8 Golden TB; ≈ 2–3 h | Details: memory.md Abschnitt 18 |
