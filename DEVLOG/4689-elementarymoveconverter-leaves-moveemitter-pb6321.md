## Entry 4689 — 2026-12-11 18:55 PST — ElementaryMoveConverter leaves MoveEmitter (PB6321)

kb/Work PB6321 asked for the god class `MoveEmitter` (census R0-0048) to split into three types. `MovedRecordBuilder` left it in an earlier wave; this change moves the second: the one elementary MOVE conversion law.

**The mechanism.** `ElementaryMoveConverter(EmitContext, NumericRenderer)` now holds `ConvertSource`, `CharacterStore`, `GroupSenderImage`, `SendingCharacters`, `AllLiteralNumber`, `FillNumber`, `IsNumericOperand`, `SendersSign`, `RaisingImage` and `SenderContext`, with their text unchanged. The report's implicit-COMPUTE `rounding` and `raiseOnSizeError` stay explicit options of `ConvertSource`; no MOVE passes them. `MoveEmitter` keeps the statement (receivers, zero-length routing, overlap stores, the GR9 group move, element moves) and takes the converter by constructor. Callers changed in the same commit, no alias: `MovedRecordBuilder`, `ReportWriterEmitter`, `OoEmitter` (three `ConvertSource` calls through `UnitEmitters.Converter`) and `NumericMove` (`FillNumber`). `EmitFamilies` lists the new file in the Move family. The §8.3 row of DESIGN-architecture-review states the finished split.

**Neutrality.** `python scripts/arch/compare_oracle.py`: `=== ARCH-ORACLE: IDENTICAL - 24698 cases (baseline 350130d9b213, new 350130d9b213-dirty) ===`.

**1985 code reads.** `code_read_landing.py` named seven stored 1985 reads whose code moved (1985-GR-IV.4.2.2.2.3-1, -2, -L2.1, 1985-GR-IV.4.3.6-1, -2, 1985-GR-VI.5.6.4-1, -2). Their members' text had also changed since the old pins, so no re-site was lawful. Two independent agents re-read them at the new site: a reader (all CONFORMS, with probes at --std 85 and the 2023 contrasts) and a refuter. Records imported with `code_reads.py import --replace`.

**Inventory.** Nine anchors that named `MoveEmitter.cs#` plus a moved member (`SenderContext`, `GroupSenderImage`, `AllLiteralNumber`, `SendersSign`, `CharacterStore`) were re-sited by three `record_verdicts` batches (inventory, inventory-2002, inventory-1985). Prose of the design documents and of source comments that named `MoveEmitter.ConvertSource` and its siblings now names `ElementaryMoveConverter`.

**Drift tests that read the moved text** now read the converter: `ExactWideSettlementDriftTests` (the opt-in site), `FillNumberKindDriftTests`, `ReceivingStoreDriftTests`, `RefModMoveClassificationDriftTests`, `CarrierLandingFormTests`, and `ThrowArmRatchetDriftTests` (one pinned default arm moved with `CharacterStore`).

