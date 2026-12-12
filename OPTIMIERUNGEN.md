# Optimierungs-Backlog — Stand 12.12.2026

Gemessen mit `start.ps1 -Measure` (Kinokamera-Runde, XeSS-FG 2×, FSR Performance, intern
1920×1088) auf der Referenzmaschine des Ursprungs-Builds: Radeon RX 7900 XT (20 GB),
Intel i7-13700KF (16C/24T), 96 GB RAM, NVMe. Ausgewertet über `dt_us`
(Titel-Intervall) der Frame-Logs.

Die Mess-Logs selbst sind **nicht** Teil dieses Pakets; eigene Läufe entstehen mit
`start.cmd -Measure` in `logs\frames-*.csv`.

## Messwerte (Titel-Frames, nicht präsentierte Bilder)

| Lauf | fps | median | p90 | p95 | p99 | >33,4 ms | >40 ms |
|---|---|---|---|---|---|---|---|
| ohne FG (Referenz) | 28,8 | 33,34 | 39,18 | 42,95 | 54,07 | 46,75 % | 8,56 % |
| XeSS-FG + DRED | 29,8 | 33,50 | 40,00 | 44,08 | 53,33 | 53,94 % | 10,05 % |
| **XeSS-FG, DRED aus** | 29,3 | **33,38** | **38,31** | **41,92** | **51,00** | **49,24 %** | **7,03 %** |

- XeSS-FG kostet praktisch keine Titel-fps und liefert 30 presents → 60 pictures (2×).
- `gpu_wait_us` in allen Frames 0,00 ms: der Layer wartet nie auf die Karte. Der Titel ist
  GPU-gebunden — jede Qualitätserhöhung verlängert genau die Frames, die stören.
- `LARP_D3D12_DRED=set` war teuer: `dred_on()` prüft nur Anwesenheit, dann macht jeder
  Draw/Dispatch `format!` + UTF-16-Alloc + `SetMarker` + globalen Mutex
  (`host.rs:11538-11557`, 6 Aufrufstellen in `draw.rs`). **Entfernt** → p95 −2,16 ms.
  Deshalb steht der Schalter in `config\user.env` nur auskommentiert.

## Offene Hebel, nach belegter Wirkung

1. **`descriptor/stage.rs`: CHANGES-Log 4096 → 1<<18** + indiziertes Fenster (`changes_from`)
   + `MET_LOOK=4096`. Bei Streaming-Bursts (14 000–16 000 Buffer/Frame) läuft das Log über,
   dann Voll-Pass über 83 000–95 000 Slots („takes 0.1 s at best"). Größter Einzelposten.
2. **Sweep-Bündelung** (`stage.rs`): `retire()` je Eintrag → ein `retire_all`; heute 64
   Mutex-Runden je Sweep auch ohne Ende, Reaper-Pfad (Schwelle 32) greift nie.
3. **`draw.rs`: QueryInterface pro Mesh-Dispatch/Depth-Bounds** — Liste ist schon
   `ID3D12GraphicsCommandList7`. 0,1–0,3 ms.
4. **`draw.rs`: Heap-Pass** — 520 von 1 640 Slots unverändert, werden aber durch 5 Maps
   entfernt/neu eingefügt. 0,3–0,6 ms. (`Picked::same`)
5. **`draw.rs`: Root-Konstanten** — nur den geänderten Span senden (`constant_span`).
   0,2–0,6 ms.
6. **`pipeline/make.rs`: Priority-Inversion** — Worker auf LOWEST, Render-Thread wartet bis
   4 s; eine spätere Revision hebt ihn beim Warten (`boost_maker`, `boost_on_pop`).
7. **`pipeline/make.rs`: 4-ms-Budget** nicht für PSOs ausgeben, die noch in der Queue stehen
   (`waiting() > 32` → nicht warten).
8. **`larp-shader`: `LARP_UNIFORM_LOADS`** — 872 Zeilen aus einer späteren Revision, in einer
   Kopie kompiliert und 11/11 Exaktheitstests grün. Auf RX 7900 XT: 198 → 192 VGPR, 7 → 8 Wellen.
   Preis: einmalig 253 s Neutranslation (155 Ersatzshader).
9. **`rt.rs`: 256 Threads/Group** statt 64 in fünf Compute-Pässen (AMD-Vorgabe für RDNA3).
10. **`poolheap.rs: gone()`** — Frühausstieg wie in `member()` (gratis).

## Config-Notizen

- `LARP_ASYNC_COMPUTE` existiert nicht (0 Treffer im Binary); Async Compute ist in
  `subrender.rs:794` hart auf 0 gepatcht.
- `LARP_PIPELINE_WAIT_MS=4` ist exakt der kompilierte Default (`make.rs:624`); der Schalter
  steht trotzdem in `config\user.env`, weil er dann auch bei künftigen Binaries gilt.
- `LARP_COMPILE_ASYNC=1` existiert im Code (`make.rs:717`), ist aber nirgends dokumentiert:
  Draws warten dann nicht auf PSRs. A/B-Kandidat, nicht gesetzt.
- `LARP_DSTORAGE_WORKERS=8` ist bewusst gegen den Default (24 = alle Threads) gesetzt.
- `LARP_PRELOAD_THREADS=16` und `LARP_KEPT_MIPS_MB=3072` hängen an der Referenz-Hardware
  und stehen in `config\user.env` deshalb nur als auskommentierte Beispiele.

## Binary

Ausgeliefert wird genau eine Binärdatei: `bin\larp.exe`
(14 405 632 B, SHA-256 `0b7ebc6e…`, siehe `BUILD.txt`). Die im Entwicklungszweig
zusätzlich vorhandenen Varianten (Baseline ohne Patches, ältere Revisionen) sind **nicht**
enthalten; wer sie braucht, baut sie aus dem Quellbaum (siehe `NOTICE.md`).
