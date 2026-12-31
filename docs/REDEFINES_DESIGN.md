# Wise Owl COBOL — REDEFINES / RENAMES (storage overlay) (deep-dive design)

> **Status: LIVE / authoritative subsystem design** for the Wise Owl COBOL rewrite (COBOL -> idiomatic
> typed-native C# via Roslyn; no byte substrate). The condensed cross-referenced view is
> `docs/DESIGN.md` §4; THIS is the full design (decisions + rationale + C# mapping + hard
> problems + edge cases). The locked invariants and cross-cutting consistency live in the SSOT.

## Summary

Wise Owl COBOL stores a datum as its VALUE (PIC 9(4)→a long holding unscaled 1234; PIC X(4)→a 4-char string). REDEFINES (ISO 13.18.44) and RENAMES/level-66 (13.18.45) are byte-image REINTERPRETATION: a second, differently-typed VIEW over the same storage. Value model and byte image coincide only for trivial same-USAGE/same-layout puns; every hard case is hard because they diverge (a PIC 9(4) COMP punned as PIC XX is the two binary bytes, unrelated to the long's value; PIC X(20) punned as -9(9).9(9) reinterprets 20 char positions under an edit template). With NO shared byte[], two typed reps cannot both be live, stored, and coherent. THE ONE CORRECT COHERENCE ANSWER: they do not both exist. A "redefines class" (entries sharing a storage area) has exactly ONE stored backing — the canonical — and EVERY other view is computed over it: each reference to a view reads or stores its window of the backing (a `Place`, backend-neutral, so the three back ends render the same access). Never two stored fields per storage area (the incoherence trap; violates feedback_one_mechanism_per_job). IMPLEMENTED MODEL = 3 tiers, one per class, priority cascade D>B>A: A-Alias (every member elementary with the SAME CLR storage type AND image width: identical PIC+USAGE, or numeric-over-numeric of equal width where each view reinterprets the shared unscaled value via its own scale/NumProfile; plus RENAMES-without-THRU): one typed field, other names are pass-through accessors. B-StringCanonical (the whole class has a BYTE IMAGE — every leaf's storage is a pinned NumericByteForm or a character string): canonical = ONE `CharacterArea` of class-max width under the char==byte convention; each view = a typed (offset,width) accessor over it. The window holds the leaf's TRUE BYTES, not its digits: zoned characters for DISPLAY, radix-2 for BINARY/COMP-5/BINARY-*, BCD for PACKED-DECIMAL, big-endian IEEE for the float family, the 8-byte occurrence number for INDEX — §2023:13.18.60.4 GR4/GR11/GR13-GR15 leave each representation to the implementor and CONFORMANCE.md items 205-215 pin ours. Tier B is EVERY non-alias, non-rejected case, mixed-USAGE puns included: every numeric usage has a pinned NumericByteForm, so such a pun is an ordinary byte window and there is no separate byte[] tier. D-Reject loud (spec-forbidden/unmodelable: object/pointer/message-tag/strongly-typed rules 12/14; OCCURS DEPENDING ON / variable-length / dynamic-length rules 5/17): a diagnostic, which is conformant since these are already illegal. RENAMES folds into the same tiers as a COMPOSED view over EXISTING fields (it adds no storage; GR1 no-THRU = attribute inheritance = Tier A; GR2 THRU = alphanumeric group view = Tier B composition over the spanned leaves' display images). The THRU alias's CARRIER is one composed string, but the DATA ITEM is a GROUP item for every rule worded "group item": `ItemCategory.GroupKindsOf` answers Alphanumeric for it and `ItemCategory.IsGroupItem` is the category predicate (never the structural `DataItem.IsGroup`, which a level-66 entry fails for want of subordinates), and `VariableLengthCompatibility.AliasAtoms` gives it its §2023:8.5.1.12 layout from `RenamesInfo.Span`. Tier classification is a direct scan of the class's leaves over the lattice A⊑B⊑D (join=max tier). The model is `src/WiseOwl.Cobol.Model/Binding/Model/RedefinesModel.cs` (RenamesInfo / RedefinesTier / RedefinesClass) + `DataItem` (RedefinesTargetName / RedefinesTarget / Renames / Class / IsCanonical / Renames66); `RenamesEntryBinder` binds level 66, `ResolveRedefinesPass` resolves targets post-build, and `ClassifyRedefinesClassesPass.ComputeTier` classifies — Tiers A+B emit and Tier D rejects loud.

> **A window is the leaf's bytes, never a digit image (see D10).** A
> **fixed-point BINARY (COMP/COMP-4)** leaf is held in **radix 2** (ISO §2023:13.18.60 USAGE GR4 — "a radix of 2 is used
> to represent a numeric item"; the implementor fixes only alignment, byte width, and sign encoding WITHIN that
> radix, never a radix-10 character image), and a **PACKED-DECIMAL (COMP-3)** leaf in **packed BCD** (§2023:13.18.60
> GR11 — "a radix of 10 is used … each digit position shall occupy the minimum possible configuration in computer
> storage", two digits per byte). A character view over a BINARY/PACKED leaf reads that leaf's TRUE bytes (radix-2 / packed BCD),
> exactly as any conforming implementation and the external GnuCOBOL differential produce them; storing the leaf as
> a radix-10 zoned character image would collapse USAGE BINARY/PACKED into USAGE DISPLAY (the distinct per-usage
> radix mandates forbid it) and yield the wrong storage width and the wrong reinterpreted bytes. Each byte stands in the
> class's one area as the character the storage-byte law gives it (`StorageByte`).

## Decisions

### D1. One canonical stored backing per redefines class + every other view is computed over it — the spine.

**Rationale.** The only way two typed reps over one storage stay coherent WITHOUT a shared byte[] is for one to be stored and the others derived on access. A typed write through one name is therefore visible through every other.

**Rejected alternatives.** Materialize-on-demand for BOTH views (no single owner of truth → ambiguous which write wins). Keep a byte[] per RECORD (the rejected byte substrate).

### D2. Never emit two stored fields for one redefines class.

**Rationale.** feedback_one_mechanism_per_job (one canonical pattern per result) + correctness: with no shared storage, a write through one stored field would silently not appear through the other.

**Rejected alternatives.** "Store both, sync on every write": O(views) write fan-out, and the sync direction for a partial cross-field-overlap view is undefined.

### D3. Reject [FieldOffset]/StructLayout(Explicit) overlay outright (no exceptions).

**Rationale.** Cannot overlay a reference type (string) on a long; the dominant real pun is alphanumeric↔numeric which it cannot express; even long-over-long overlays VALUES not the byte REINTERPRETATION COBOL means; forces unsafe/blittable constraints; buys nothing Tier A doesn't already cover idiomatically.

**Rejected alternatives.** Use FieldOffset for the rare all-blittable-same-width class — not worth a second mechanism for a case Tier A handles.

### D4. Tier B canonical is a `CharacterArea` (one area of characters under the storage-byte law), not a string field or a byte[].

**Rationale.** A DISPLAY item's external image IS its characters, and every other usage's pinned bytes have a character each. The area is windowed in place: a view's read copies its own positions and its store writes them where they stand, so a loop over a redefined table is linear in the table. The area's image as one string is composed when a statement takes the whole area and is kept until the next store. `StorageCell` wraps the same struct, so every window rule is written once.

**Rejected alternatives.** A string field (each store through a view rebuilds the whole area). byte[] (forces encode/decode on every DISPLAY access for no benefit when content is already characters).

### D6. RENAMES folds into the same A/B tiers as a COMPOSED view over existing fields.

**Rationale.** RENAMES adds no storage (GR1/GR2); the spanned items already have canonical backings; the rename is an accessor that composes them via each leaf's existing read/write so heterogeneous (numeric-in-span) cases work generally.

**Rejected alternatives.** Give RENAMES its own backing — would duplicate storage and need syncing (the two-stored-fields trap again).

### D7. Tier selection is a direct leaf-scan over the class members, on the lattice A⊑B⊑D (join = max tier).

**Rationale.** `ClassifyRedefinesClassesPass` groups every redefining entry with the non-redefining anchor it ultimately overlays, dissolves a class whose anchor lies inside another class's subtree into the outer class (one shared area per overlay nest), and `ComputeTier` then scans the leaves of all members. Nothing has to propagate: a leaf's verdict depends only on the leaf and on the class's carrier, and the outer class's subtree walk assigns every nested item its window.

**Rejected alternatives.** A transitive-closure fixpoint over the record forest (it carries a per-item "is bytes" fact between classes, which no tier needs).

### D9. A view suppresses only its stored VALUE field; a numeric view STILL emits its NumProfile and carries its PICTURE's natural C# surface type.

**Rationale.** A store into a numeric view passes the view's own profile field (`_P_<n>`) to `FixedPointStore.Store` and `NumericImage.FormatImage`, and a read passes it to `NumericImage.ParseImage`; if ALL of a view's emit were suppressed, generated code would name a field that does not exist. Keeping the NumProfile + natural type lets the ordinary read/store/compare paths operate on a view unchanged.

**Rejected alternatives.** "Views emit nothing" (too absolute — breaks the emitter contract on the first numeric view targeted by arithmetic).

### D10. A fixed-point BINARY/PACKED leaf that shares a storage area with a differently-represented view stands in the Tier-B area as its true bytes, never as a digit image.

**Rationale.** USAGE BINARY is held in **radix 2** (§2023:13.18.60.4 GR4 — "a radix of 2 is used to represent a numeric item"; the implementor fixes only alignment, byte width, and sign encoding WITHIN that radix, not the radix itself), and USAGE PACKED-DECIMAL in **packed BCD** (§2023:13.18.60.4 GR11 — "a radix of 10 is used … each digit position shall occupy the minimum possible configuration in computer storage", two digits per byte). The leaf's window holds those bytes, through the one codec `NumericImage.FormatImage`/`ParseImage` with the leaf's own profile (`NumericByteForm`: radix-2 two's complement, BCD nibbles + sign, and likewise big-endian IEEE for a float leaf); a character view then reads the actual bytes exactly as any conforming implementation and the external GnuCOBOL differential produce them. A COMP/COMP-4 leaf occupies the picture-implied binary width (e.g. PIC S9(4) COMP → 2 bytes), a COMP-3 leaf its packed width (⌈(digits+1)/2⌉ bytes) — NOT a `Pic.Digits`-wide character window.

**Rejected alternatives.** Store the BINARY/PACKED leaf as a radix-10 zoned digit image — spec-wrong: it substitutes a character image for the mandated radix-2 / packed-BCD representation, collapsing USAGE BINARY/PACKED into USAGE DISPLAY (which the distinct per-usage radix mandates forbid), over-allocates the width (PIC S9(4) COMP would occupy 4 zoned characters, not 2 binary bytes), and yields the wrong bytes through every REDEFINES/RENAMES/group-move/file/SAME-RECORD-AREA view. A parallel "image profile" field beside `Pic` (two profiles for one storage — the area already carries the one true representation). A separate class-scoped byte[] canonical for mixed-USAGE classes (a second kind of backing for what the one area holds).

## C# mapping (the Roslyn backend's rendering)

> **Backend note (G4 dual backend, `CodeGenBackend`):** codegen sits behind `CodeGenBackend` over ONE
> backend-neutral bound tree (three back ends, each its own assembly (DESIGN-backend-abstraction §3)); the RoslynBackend (C# source) is primary/v1; a Cecil/CIL
> back end prints the same structured emit tree with its OWN private structure→branch lowering — NO shared
> branch-level IR (kb/Work PB6838); ALL COBOL semantics live in the binder/bound tree, and the lowering makes every
> code-generation decision once, in the emit tree (SSOT §18 #23). For this subsystem: the tier classification,
> `RedefinesClass`, and the one-canonical + computed-view semantics live in the backend-neutral
> binder/data model (`RedefinesModel.cs`, and `PlaceBuilder`, which builds the `Place` of every reference to a view). This section shows
> the C# the PRIMARY Roslyn backend prints; the CIL back ends print the
> emit tree lowered from the SAME model as IL. A view has no member of its own: each reference to it is the access to the canonical field
> or to its window. No REDEFINES semantics
> may exist only in the rendered C#; `BackingClrName` and friends are CLR names the model allocates once for every backend (DESIGN-backend-abstraction §2.4), not semantics.

TIER A (alias): 01 WS-COUNTER PIC 9(4). / 01 WS-COUNT-ALIAS REDEFINES WS-COUNTER PIC 9(4). →
  private long WS_COUNTER = 0L;   // the ONE stored field; the alias has no member, only its own NumProfile
  ADD 1 TO WS-COUNT-ALIAS → WS_COUNTER = (long)(FixedPointStore.Store(((Int128)(WS_COUNTER)) + ((Int128)(1L)), 0, _P_1));
RENAMES no-THRU (GR1) → data-name-2's own place.

TIER B (string canonical — IC101A CCVS pattern): 03 COMPUTED-A PIC X(20) VALUE SPACE. / 03 COMPUTED-N REDEFINES COMPUTED-A PIC -9(9).9(9). / 03 CM-18V0 REDEFINES COMPUTED-A. / 04 COMPUTED-18V0 PIC -9(18). →
  // ONE stored backing, class width = max over views = 20; ONLY the original's VALUE inits it (rule 9). It is a member of the
  // canonical's containing record struct (a field of the program class for a level-01 canonical).
  public CharacterArea _redef_COMPUTED_A;
  // The ORIGINAL is itself a VIEW over the backing (so exactly one stored member):
  DISPLAY COMPUTED-A → R1._redef_COMPUTED_A.Window(0 + 1, 20)
  // Alphanumeric view (off,len): read = Window(off + 1, len); store = StoreWindow(off + 1, len, …).
  // Numeric view: read = NumericImage.ParseImage…(Window(off + 1, len), _P_view); store = StoreWindow(off + 1, len, NumericImage.FormatImage(value, _P_view)).
  //   A USAGE BIT view uses BitWindow/StoreBitWindow and a national one NationalWindow/StoreNationalWindow.
  MOVE 5 TO COMPUTED-18V0 → R1._redef_COMPUTED_A.StoreWindow(0 + 1, 19, CobolEdit.Format((Int128)(5L), 0, …))
  // IMPORTANT: a view SUPPRESSES only its stored VALUE field; a NUMERIC view STILL EMITS its NumProfile, which every read and
  //   store of it names. Each view's C# surface type = its PICTURE's natural type (numeric→long, Int128 above 18 digits,
  //   alphanumeric/edited→string) so the ordinary read/store/compare paths work unchanged.
A MIXED-USAGE PUN IS THE SAME: 01 PUN. / 05 AS-TEXT PIC X(4). / 05 AS-NUM REDEFINES AS-TEXT PIC 9(8) COMP-5. →
  public CharacterArea _redef_AS_TEXT;   // class width 4
  DISPLAY AS-NUM → NumericImage.ParseImageSending(PUN._redef_AS_TEXT.Window(0 + 1, 4), _P_9)   // the four bytes, radix 2

RENAMES THRU (GR2 — NC252A: 66 RENAME1 RENAMES NAME1 THRU NAME3): composed over EXISTING fields, NOT a new backing.
  Each leaf enters as its cell's storage image (so HETEROGENEOUS spans work), and the alias has no member of its own:
  read  → image(NAME1A) + image(NAME1B) + image(NAME2) + image(NAME3A) + image(NAME3B)
  store → the value at the span's width in a local (`__ren`), each leaf taking its slice left to right (`PlaceTree.WriteRenames`)
  (an alphanumeric leaf is its field; a numeric leaf is NumericImage.FormatImage(field, _P_leaf), zoned digits or bytes by its USAGE.)
  ⛔ THE THROUGH ALIAS IS AN ALPHANUMERIC **GROUP ITEM**, not one composed elementary item, and statements whose rules turn on
  that distinction must read it that way. §2023:13.18.45.4 GR2: "When the THROUGH phrase is specified, data-name-1 defines an
  alphanumeric group item that includes all elementary items starting with data-name-2 …" — so in a MOVE it is NOT an
  elementary operand on EITHER side (§2023:14.9.25.4 GR4), which means no receiver-category editing when it sends and no GR6 a)
  operational-sign drop when it receives; `MoveClassifier.IsGroupPlace` is the one reader of that designation and
  `PlaceTree.WriteGroupImage` routes a group-image store into one through `WriteRenames`. The
  WITHOUT-THROUGH alias is the opposite by GR1 ("all of the data attributes of data-name-2 become the data attributes of
  data-name-1"), which is why `ReferenceResolver` forwards it to the renamed item's own place and builds no `RenamesPlace`
  at all — the Tier-A/Tier-B split above is exactly this rule split, and the two must stay in step.
  Both forms are built by `PlaceBuilder.PlaceForItem` (its `PlaceForRenames` arm) — the ONE item→place builder — so a
  level-66 reference takes the same tail as any other identifier: a reference-modified alias `RN(2:3)` is the §2023:8.4.3.3.4 GR5
  slice (a `RefModPlace` over the `RenamesPlace`, or over data-name-2's forwarded place), screened by §2023:8.4.3.3.3 SR1 against the
  PLACE's item (the THROUGH alias itself, an alphanumeric group; data-name-2 for the no-THROUGH form), and a zero-length slice
  raises EC-BOUND-REF-MOD unless REF-MOD-ZERO-LENGTH is on (§2023:7.3.23.3 GR1). The by-item entries (`ResolveItem`,
  `ResolveItemRefMod`, `ResolveByName`) reach it the same way.

MODEL (`src/WiseOwl.Cobol.Model/Binding/Model/RedefinesModel.cs` + `src/WiseOwl.Cobol.Model/Binding/Model/DataItem.cs`): DataItem carries string? RedefinesTargetName; DataItem? RedefinesTarget; RenamesInfo? Renames; RedefinesClass? Class; bool IsCanonical; and List<DataItem> Renames66 on the owning record.
  class RenamesInfo { required WrittenDataName FromOperand; WrittenDataName? ThruOperand; DataItem? From; DataItem? Thru; List<RenamesSpanPart> Span; bool IsAlias => ThruOperand is null; }
  enum RedefinesTier { Alias, StringCanonical, Rejected }
  class RedefinesClass { required DataItem Canonical; List<DataItem> Members; RedefinesTier Tier; int Width; string BackingClrName => "_redef_"+Canonical.ClrName; string? RejectReason; }
  DataBinder: binds the REDEFINES clause to RedefinesTargetName (resolved after the forest is built) through RedefinesDataName2, which
  screens the WRITTEN operand first — §2023:13.18.44.3 SR6 no qualifier (COBOL2915), SR5 no subscript and §2023:8.4.3.3.3 no reference-modifier
  (the one data-name-n screen, COBOL2024) — and keeps only the base data-name, never the reference's glued text;
  binds level 66 via `RenamesEntryBinder.BindRenames` —
  attached to the owning record's Renames66 list, NOT the storage tree; a post-build pass resolves REDEFINES/RENAMES targets, groups overlaid
  entries into RedefinesClasses, and runs ComputeTier (cascade D > B > A; a mixed-USAGE pun is an ordinary Tier-B byte-window class;
  a national member is a window of two bytes per position, `Place.NationalWindow`; the `Rejected` shapes, beside SR12/SR14 and SR17, are the §2023:13.18.44.3 SR5 sentence-1
  OCCURS-bearing OBJECT (COBOL1701, every OCCURS format), and the dynamic-table SUBJECT that §2023:13.18.44.4 GR1 /
  §2023:8.5.1.9.1 decide against (COBOL1525)).

## Hard problems

### Two differently-typed C# reps over one storage must stay coherent with NO shared byte[].

They do not both exist: ONE canonical stored backing per redefines class; every other view is computed over it. Tier picks the canonical (typed field / `CharacterArea`).

### Init rule (REDEFINES SR9): no view (redefiner) may carry VALUE; only the original's VALUE inits the canonical.

A view (`DataItem.IsCanonical` false) emits NO stored value field and NO initializer (only the canonical original initializes the backing). Prevents the naive per-field init from clobbering the original.

### A level-01 non-EXTERNAL original may be redefined by something LARGER (SR8 exception) — sizing from the original loses bytes.

Class width = MAX storage width across all views (RedefinesClass.Width); the backing is sized to the max, not the original.

### Partial cross-field overlap — a view can span field-1 + half of field-2 (offsets need not align to leaf boundaries).

Model every leaf as a window (offset,length[,usage]) over the concatenated image — the Tier B window model. A naive field↔field map cannot express it; offset/length windows can.

### Mixed-USAGE pun (PIC X over COMP/COMP-3/COMP-5/float) — a digit image cannot represent a binary or packed field's bytes.

The one `CharacterArea` holds the bytes, one character each under the storage-byte law; each leaf is a window over (offset,length) decoded by its own `NumericByteForm` (binary endian/width, packed nibbles, IEEE, DISPLAY+overpunch).

### Numeric view as an arithmetic target needs its NumProfile, but a view's stored field is suppressed.

Suppress only the stored VALUE field; STILL emit the view's NumProfile and give the view its PICTURE's natural surface type so arithmetic, reads and stores work unchanged on a view.

### RENAMES THRU over a heterogeneous span (a numeric leaf inside an alphanumeric group view).

Compose via each leaf's EXISTING read/write: read = concat each leaf's storage image (NumericImage.FormatImage for a numeric leaf, the field for an alphanumeric one); store = distribute the value left-to-right back into each leaf by its storage width. Not raw `+` on a long.

### Signed-DISPLAY overpunch: the byte image of S9(n) carries the sign as an overpunch on a digit, so a numeric view's encode/decode is not plain ASCII digits.

A numeric view's encode/decode is not plain ASCII digits — the sign rides as an overpunch on a digit. `ZonedImage` provides `FormatDisplaySigned` (overpunch + leading/trailing separate + binary-minus) and `ParseDisplay` (its full inverse incl. overpunch decode), so Tier-B numeric views are exact.

### Lossless byte↔char carrier for alphanumeric content that holds binary (0x00–0xFF).

The storage-byte law (`WiseOwl.Cobol.Runtime.Values.Text.StorageByte`): byte 0xFF ↔ U+FFFF (HIGH-VALUE), every other byte b ↔ (char)b. CROSS-CUTTING: it is the one convention of REDEFINES, whole-group-alphanumeric and file I/O (`DESIGN.md` §14.9).

### SYNCHRONIZED and alignment in the shared image.

Every byte is a natural boundary (DOC-A.1-195, DOC-A.1-197), so SYNCHRONIZED inserts no slack before an item of whole bytes; a USAGE BIT item takes bytes of its own. `BitLayout.ChildStarts`, the one placement walk, gives every window its offset in bits. A subject that needs a byte boundary over a data-name-2 that begins inside a byte breaks SR15 and draws COBOL2739.

### REDEFINES inside an OCCURS table element (SR5 forbids OCCURS on the subject/target but allows a redefine inside an element).

The overlay is PER ELEMENT: the array element type (the record struct for the OCCURS group) carries the backing, reached through the subscripted path. ODO anywhere in the class → Tier D.

## Edge cases

- Init only from the original (SR9): suppress initializers + stored value field on every non-canonical class member.
- Larger level-01 redefiner (SR8 exception): class width = max across views, not the original's width.
- Partial cross-field overlap: leaves are (offset,length) windows over the concatenated image.
- REDEFINES inside OCCURS (SR5): overlay is per array element; the element type carries the backing.
- Signed-DISPLAY overpunch (SR-numeric): numeric view encode/decode is not plain ASCII digits; handled by `ZonedImage.FormatDisplaySigned`/`ParseDisplay`.
- Alphanumeric view over binary content: rides the storage-byte law — shared with whole-group-alphanumeric + file I/O.
- Multiple redefinitions of one area (SR7): all redefiners name the original → one class, one canonical, anchored by following RedefinesTarget.
- Group redefiner over an elementary target and vice-versa: width/offsets over leaves; tier decided by the union of all leaves' usages.
- Nested REDEFINES (SR11: data-name-2 may be subordinate to an entry that contains a REDEFINES clause; SR7: every redefinition names the original definer): follow RedefinesTarget transitively to the true non-redefining anchor; one canonical.
- RENAMES single-group (NC252A RENAME3 RENAMES NAME2) → Tier A forwarding to the group's composite read.
- RENAMES sub-span (RENAME2 RENAMES NAME1A THRU NAME1B) → Tier B composition over just the spanned leaves; data-name-3 not subordinate to / not before data-name-2 (SR11) — binder validates a forward sibling range.
- RENAMES must immediately follow the record's last entry (SR2), qualified only by 01/FD/SD (SR3): attach 66 entries to the owning record, not into the storage tree.
- Group MOVE/compare of a redefines original: read = the canonical (field or area image), write normalizes through the canonical; a group comparison/CORR lowers field-wise and never RAISES the tier.
- EXTERNAL/GLOBAL with REDEFINES (GLOBAL GR3: only the subject is global): an EXTERNAL class is cell-backed (`RedefinesClass.IsCellBacked`): its storage is the run unit's one cell for the external record (`ExternalTable`), and every view windows that cell.
- Numeric view wider than 18 digits: parses to Int128 (the numeric subsystem's escape hatch), not long.
- Reference modification of a view: composes with the window's own offset (`CharacterArea.Slice`/`StoreSlice`).
- Tier D loud-reject classes, one screen per rule (§2023:13.18.44.3 SR5 has four sentences, so each screen names the sentence it enforces):
  - object/pointer/message-tag/strongly-typed — §2023:13.18.44.3 SR12/SR14, per written entry (COBOL1697). ⛔ SR14's "an item subordinate to a strongly-typed group item" has NO same-root exemption: a subject and its data-name-2 are siblings and so share one strong root, which made the disjunct vacuous, and the one way to meet it is a REDEFINES written inside a STRONG typedef template — §2023:13.18.58.4 GR3 makes it part of every TYPE subject, so it is rejected once per instance (COBOL1697; the RENAMES twin, §2023:13.18.57.3 SR3, was always unexempted). A REDEFINES inside a WEAK template stays legal, and so does one inside an UNUSED STRONG template: the template's level-1 entry carries TYPEDEF, not a TYPE clause, so nothing in it is strongly typed (§2023:8.5.3.1) until a TYPE subject assumes it. An EXTERNAL redefinition of a strong item (`01 P TYPE STRONG-T. 01 Q REDEFINES P …`, the subject outside data-name-2's strong subtree) breaks SR14 and §2023:13.18.57.3 SR4 alike; it is reported once, as SR4's COBOL5991 (CheckStrongTypeDeclarations, which also covers the implicit redefinitions), and the SR14 strong arms stand aside.
  - **Templates are screened as written.** A type declaration has no storage (§2023:13.18.58.4 GR2), but the §2023:13.18.44.3 rules hold of the source as written (§2023:4.3), used or not. `ResolveRedefines` resolves data-name-2 over `AllItems()` AND `TemplateItems()` (a template's subordinate members and the TYPE clones `ExpandTypes` composed inside it), so SR2-SR4/SR7/SR8/SR10's unresolved target, SR13, SR15 and SR16 reach a template; `ScreenRedefinesClause` (SR5 sentence 1, SR12, SR14, SR17) is asked of both populations by `ClassifyRedefinesClasses`, which builds a storage class only for the storage items; `CheckStrongTypeDeclarations`' explicit SR4 arm walks both. A clone screened in its template and in a TYPE subject reports one diagnostic when the text is the same (`EditionContext.RecordErrorOnce`).
  - data-name-2's own entry carries an OCCURS clause, ANY format — §2023:13.18.44.3 SR5 **sentence 1** (COBOL1701). Sentence 2 expressly permits data-name-2 to be SUBORDINATE to such an item, so the test is on its own entry.
  - an occurs-depending table in either definition — §2023:13.18.44.3 SR5 **sentence 4** (COBOL0855), whose population is wider than sentence 1's and owns the overlap.
  - either side a variable-length group (§2023:8.5.1.12.1) or a dynamic-length elementary item — §2023:13.18.44.3 SR17 (COBOL1698).
  - the SUBJECT that IS a dynamic-capacity table — no syntax rule names it; §2023:13.18.44.4 GR1's fixed association area against §2023:8.5.1.9.1 (COBOL1525).
  These are already illegal, so a diagnostic is conformant.
- **The NESTED object or message-tag leaf and its backstop.** `ComputeTier` keeps a Tier-D arm for an object or message-tag LEAF nested inside a member — which is NOT §2023:13.18.44.3 SR12/SR14's letter (those name the ENTRY-level items, per the drafting contrast with SR9's "nor any entry subordinate to it"). That leaf's real defect is in its own DECLARATION: **§2023:13.18.60.3 SR14** confines the five pointer/object usage phrases to an elementary item at level 1 (or 77) or one subordinate to a STRONG type declaration, so a nested pointer leaf under an ordinary group is nonconforming before REDEFINES is reached. That screen is `CheckUsageDeclarations` (`CheckUsageDeclarationsPass.cs`, COBOL1724), a declared bind pass running well ahead of `ClassifyRedefinesClasses` — and the backstop is therefore unreachable-by-construction on conforming source. ⛔ **It is KEPT, not deleted:** it remains the loud guard for the recovery paths, and without it such a leaf reaches the byte-window machinery as a silent zero-width Tier-B alias, which is the exact outcome the tier model exists to prevent. `PointerObjectClass` is THE ONE class predicate shared by both screens (pinned by `UsageDeclarationPlacementDriftTests`), so the REDEFINES rule's class list ("class object, message-tag, or pointer") and the USAGE rule's phrase list cannot drift apart — and it is the STORAGE predicate too, `SlotWindow.CarriedBySlot` ("does this member ride the area's managed slots rather than its bytes?"), which is the same population for the same reason.
- **A POINTER in a plain group rides a cell.** A compatibility mode accepts it (`RelaxedRules.PointerInGroup`, COBOL1724 as a warning; `DataItem.IsPointerOfPlainGroup`), and then its record may be redefined, or be one of several records of a file. The pointer's 8 positions are characters of the area, and its address is on the area's MANAGED SLOTS (D-SLOT in `DATA_MODEL_DESIGN.md`), which a `StorageCell` has and a REDEFINES class's plain stored `CharacterArea` does not. So `PtrBindBasedAndAddressablesPass` claims a cell for the root of each such class through the ONE forcer `ForceStringCanonical`, as ADDRESS OF does; `RedefinesClass.IsCellBacked` is the test. Characters stored over the pointer that are no address give the pointer's own condition when it is used, as a forged address does.
- **SR14 decides what a group with a pointer leaf can even BE.** A consequence worth stating here because it bounds this subsystem's input: on conforming source the ONLY way to write a group containing a pointer/object-class leaf is inside a `TYPEDEF STRONG` template. Every other spelling is rejected at the declaration, or, for a pointer in a compatibility mode, carried by a cell.

## ISO citations

- ISO/IEC 1989:2023 §2023:13.18.44 REDEFINES — SR4 (no lower level-number between target and subject)
- §2023:13.18.44.3 SR5 (no OCCURS on subject/target; no occurs-depending table either side)
- §2023:13.18.44.3 SR7 (multiple redefinitions of one area each name the original)
- §2023:13.18.44.3 SR8 (subject size ≤ target, except a level-01 non-EXTERNAL target may be redefined larger)
- §2023:13.18.44.3 SR9 (no VALUE on the subject or any subordinate, except level-88)
- §2023:13.18.44.3 SR10 (the new descriptions follow the target's area without intervening new areas)
- §2023:13.18.44.3 SR11 (data-name-2 may be subordinate to an entry that contains a REDEFINES clause)
- §2023:13.18.44.3 SR12 (REDEFINES not for class object/message-tag/pointer or a strongly-typed group)
- §2023:13.18.44.3 SR14 (data-name-2 not object/message-tag/pointer/strongly-typed or a member thereof)
- §2023:13.18.44.3 SR15 (required alignment of the subject must match the target's)
- §2023:13.18.44.3 SR17 (neither side a variable-length group or dynamic-length elementary item)
- §2023:13.18.44.4 GR1 (storage starts at the target's first bit; the larger of the two sizes wins; the target's own reference size is unchanged)
- §2023:13.18.44.4 GR2 (any of the names may reference the shared area)
- §2023:13.18.44.4 GR3 (under VALIDATE each redefinition is checked independently; PRESENT WHEN selects)
- §2023:13.18.45 RENAMES — SR2 (entries immediately follow the record's last data description entry)
- §2023:13.18.45.3 SR3 (data-name-1 qualification rules; none subject to OCCURS)
- §2023:13.18.45.3 SR4 (data-name-2/3 are elementary or groups in the same record, not the same name)
- §2023:13.18.45.3 SR5 (data-name-2/3 not level 1/66/77/88)
- §2023:13.18.45.3 SR7 (data-name-2/3 not subscripted)
- §2023:13.18.45.3 SR8 (range excludes object/message-tag/pointer/strongly-typed/variable-length/occurs-depending items)
- §2023:13.18.45.3 SR10 (the renamed area defines an integral number of bytes)
- §2023:13.18.45.3 SR11 (data-name-3 begins at/after data-name-2 and ends after it; data-name-3 not subordinate to data-name-2)
- §2023:13.18.45.4 GR1 (no-THRU: all attributes + storage of data-name-2 become data-name-1's)
- §2023:13.18.45.4 GR2 (THRU: data-name-1 is an alphanumeric group view spanning data-name-2's first elementary through data-name-3's last)
- §2023:13.18.27 GLOBAL GR3 (with REDEFINES, only the subject possesses the global attribute)
- §2023:14.9.25 MOVE rules (GR4 byte preservation for same-representation group moves)
- §2023:13.18.55 SYNCHRONIZED (alignment slack shifts offsets in the shared image)
- §2023:8.5.3 Types (strongly-typed item rules referenced by REDEFINES SR12/14)

## Per-edition behavior (G1 — four compilers in one executable)

Every edition-varying construct carries TWO co-equal obligations: (1) the complete per-edition ISO-spec behavior in every edition that HAS it; (2) the correct DIAGNOSTIC in every edition that LACKS it (not-yet-introduced or removed). Tests (NIST etc.) only VERIFY; they never SCOPE. REDEFINES (§2023:13.18.44) and level-66 RENAMES (§2023:13.18.45) exist in ALL four supported editions (ISO COBOL 1985 / 2002 / 2014 / 2023); the storage-overlay core and the 3-tier model are edition-stable, so this design applies unchanged at every `--std`. The edition-VARYING surface enters only through item categories the 2023 syntax rules reference that earlier editions lack: SR12/SR14 (class object / pointer / strongly-typed — 2002+; message-tag — 2023), SR17 (dynamic-length elementary items — 2014+), GR3 of §2023:13.18.44 (VALIDATE / PRESENT WHEN — 2002+). Under a `--std` lacking the category, the item is rejected at its DECLARATION by the owning subsystem's edition gate (per `VERSION_CHANGE_REFERENCE.md`), so this subsystem's `Rejected` verdict never fires there; where it does fire, the diagnostic must cite the rule as it exists in the TARGET edition, not blindly the 2023 SR number. The core rules, SR8's larger level-01 redefiner included, hold at COBOL-85 too (§1985:VI.5.10.3 SR6): one screen serves every edition, each diagnostic citing the target edition's own rule, and the conformance suite carries cases of both clauses under each edition's section.
