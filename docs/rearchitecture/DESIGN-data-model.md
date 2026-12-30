# DESIGN — Unified Data Model

> **Status:** LIVE. The `StorageForm` data model described here is the one in the tree. One carrier
> decision, `DataItem.IsStringCarrier` (`PicInfo.IsStringCarrier`, the category half, or `StoreAsImage`, the form's
> projection), stands under `DataItem.Carrier` / `PicInfo.Carrier`; every "is this leaf string-carried" consumer reads it, and
> `StorageForm` carries neither a type spelling nor an `IsCharacterImage` member.
>
> **The carrier is a typed fact, not a type name (kb/Work PB6849).** `Carrier` (`Binding/Model/Carrier.cs`: a `CarrierKind` and, for an object reference, the class's type, a `ClrTypeName`). `Carrier.KeyText` is the one frozen, printer-independent spelling table the type-identity key (`StrongTypeModel`) and the listing (`DataItem.ListedFieldType`) read; the lowering turns a carrier into the emit tree's type in `CarrierTypes.Of` (`Lowering/Tree/StorageEmitTypes.cs`) and the C# printer spells that type (`CSharpTypeText`). The key has the label `ClrType` for its carrier member.
>
> **Scope:** the typed-native storage model spanning `DataItem` / `PicInfo` / `Place` / `NumProfile`, from
> bind → emit → runtime. Companion designs (pass-pipeline, emitter decomposition, diagnostics registry, editions)
> are cross-referenced but owned elsewhere.
> **Upholds the hard invariants:** typed-native data only (byte[] confined to the file boundary);
> spec-first (ISO/IEC 1989:2023, cited by §); singular pattern; no-god-class;
> C# 15 / .NET 11; four-editions-in-one.

---

## 2. The design

### 2.0 One-paragraph thesis

**`StorageForm`** is a single, closed, computed discriminator that names *exactly how a value is stored*
(native int / native float / character image / Tier-B window / out-of-line table / dynamic-length string / object-ref /
pointer / index). It is computed **once**, by **`StorageFormPass`**, which runs after all facts (including
procedure-division whole-group use) are collected and is the only writer of `DataItem.Storage`. Every downstream reader
asks `Storage` or one of its projections (`StoreAsImage`, `Carrier`), never re-infers the form from
`(Pic, Class.Tier, IsDynamicTable)`, and no layer after the binder writes the data model. A numeric item under a group
that is used as a whole operand needs this: ISO §2023:14.9.25.4 MOVE GR4 fills the group "without consideration for the
individual elementary items", so the leaf can receive spaces a `long` cannot hold, and that use is known only after the
PROCEDURE DIVISION is bound. By emit time the form is known, so the lowering *chooses* the read or write expression
explicitly.

### 2.1 `StorageForm` — the canonical value-representation discriminator

`Binding/Model/StorageForm.cs`. A closed record with one case per physical representation. It is a
**value classification** (no C# strings, no emit logic) — the lowering interprets it.

```csharp
namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// The canonical storage representation of an elementary item or table element.
/// Computed ONCE by StorageFormPass. Closed set — a new representation is a new case,
/// and every switch over it is exhaustive (a missing arm is a COMPILE error).
public closed record StorageForm
{
    // `Width` is the item's character-image width (ElementaryImageWidth), recorded at construction: the byte-form width
    // for a BINARY, PACKED or float item, the digit count plus any separate-sign position (ISO §2023:13.18.52) for a
    // zoned item. It is load-bearing even for a NON-promoted native leaf: a group's image sums its native children's widths.
    /// Native scaled integer: long (≤18 digits) or Int128 (>18). NOT character-imageable as itself, but IS
    /// image-CAPABLE (its image in its byte form is derived on demand).
    public sealed record NativeInt(bool Wide, int Digits, int Width) : StorageForm { … }
    /// Native IEEE float (COMP-1/FLOAT-SHORT) or double. Its record-image bytes are the big-endian IEEE
    /// interchange encoding (§2023:13.18.60.4 GR13-GR15) — it participates like any other leaf.
    public sealed record NativeFloat(bool Single, int Width) : StorageForm { … }
    /// A C# string of exactly Width characters: alphanumeric / numeric-edited / national / boolean, OR a
    /// numeric leaf promoted to its image because a character channel uses it, such as a whole-group operand (§2023:14.9.25.4 GR4).
    /// Category is retained so the numeric pipeline decodes/encodes the images.
    public sealed record CharImage(int Width, PicCategory Category) : StorageForm { … }
    /// A Tier-B REDEFINES view that is not image-promoted: a typed (offset, width) window over the class's ONE shared
    /// character area. Every numeric usage has a pinned byte form, so it serves a mixed-USAGE view too.
    public sealed record TierBWindow(RedefinesClass Class, int Offset, int Width) : StorageForm { … }
    /// An out-of-line OCCURS DYNAMIC table (CobolDynTable<T>, D9); Element is the per-occurrence element's form.
    public sealed record DynamicTable(StorageForm Element) : StorageForm { … }
    /// A DYNAMIC LENGTH elementary item (§2023:8.5.1.10): a native string of varying length (below).
    public sealed record DynamicString(PicCategory Category, int MaxSize) : StorageForm { … }
    /// A .NET object reference, with the whole §2023:13.18.60.2 description.
    public sealed record ObjectRef(ObjectRefDescriptor Desc) : StorageForm { … }
    /// A data pointer (ManagedPointer), a program pointer, a function pointer and a message tag: managed identity carriers.
    public sealed record PointerRef : StorageForm { … }
    public sealed record ProgramPointerRef : StorageForm { … }
    public sealed record FunctionPointerRef : StorageForm { … }
    public sealed record MessageTagRef : StorageForm { … }
    /// A USAGE INDEX cell (long occurrence number). Its image is the 8-byte occurrence number.
    public sealed record IndexCell(int Width) : StorageForm { … }
}
```

**A dynamic-capacity table's ELEMENT is promoted by the same rule as any leaf.**
`DynamicTable(Element)` wraps the element's PROMOTED form: an elementary numeric table whose item a character channel
writes, or that sits under a whole-group operand, is `DynamicTable(CharImage(Numeric))` — a `CobolDynTable<string>`
— so an occurrence holds the spaces §2023:14.6.9.2 GR2 / §2023:14.6.9.4 leave in it and the negative zero §2023:14.9.22.4 GR4d
retains. `DataItem.StoreAsImage` asks the element form (a per-occurrence question, like `Carrier`), a
`DynTablePlace` is a channel and a whole-group operand like any other place (`UsageCollectionPass`), and a group
element's members are promoted through the ordinary whole-group recursion.

**A dynamic-length elementary item (§2023:8.5.1.10) is `StorageForm.DynamicString(Category, MaxSize)` — a native
`string`, never a byte image.** Its MAXIMUM SIZE is §2023:8.5.1.10.1's "smallest of" three candidates — the LIMIT phrase,
the largest integer the PREFIXED length field of its dynamic-length-structure-name can hold, and the implementor
maximum (`docs/CONFORMANCE.md` §7 DOC-A.1-62) — computed by the ONE producer `CobolDynString.MaxSizeOf` and carried
as `DataItem.DynMaxSize` to every store, SET SIZE and argument adapter. The structure the DYNAMIC LENGTH clause names
is a SPECIAL-NAMES declaration (§2023:12.3.7.2 dynamic-length-structure-clause), bound into
the symbol table's dynamic-length-structure-names (`ConfigurationNames.cs`; inherited by contained source elements,
§2023:8.4.6.1) as a
`Model/DynamicLengthStructure` and linked from the item as `DataItem.DynStructure`: it decides the PREFIXED candidate
(§2023:12.3.7.4 GR18 — SHORT PREFIXED 65535, SIGNED SHORT PREFIXED 32767, the 32-bit fields past the implementor
maximum), §2023:13.18.19.3 SR4's bound on the LIMIT phrase, and — as part of the DYNAMIC LENGTH clause — §2023:8.5.3.1's
same-type test. The layout itself (length field, GR19's binary-zero delimiter) is RECORDED on the model, not
materialized: §2023:8.5.1.10.3 leaves the item's location to the implementor, and no Wise Owl COBOL operation gives the item a
byte image a program can address (a variable-length group has no fixed record window — the record-area image of
one is the loud `ImagelessGroup` stage). A physical-structure-name is an implementor set Wise Owl COBOL leaves EMPTY
(§2023:12.3.7.3 SR32; determination D-DL3 in `docs/CONFORMANCE.md` §3), refused as COBOL2257.

**Key rule (unifies invariant #1 + #2):** `CharImage` is the ONE case that subsumes *every* string-stored leaf,
including a numeric-DISPLAY leaf promoted by whole-group use and an image-stored Tier-B binary/packed view. The
promotion happens **inside `StorageFormPass`**, never as a flag another layer sets.

Three questions about an item's image are pure functions, each with one home:

- `DataItem.IsCharacterImage` (`ImageCapability.cs`): is the storage a character image at every leaf — `IsStringCarrier` for a leaf, every child for a group.
- `DataItem.ImageWidth` (`DataItemLayout.cs`): owned by `RecordLayout` (§2.6).
- `DataItem.StoreAsImage`: the read-only projection "a numeric leaf stored as its image", `Storage is CharImage { Category: Numeric }` (of
  the element's form for a dynamic-capacity table). Before `StorageFormPass` has run it answers false; a binder that asks earlier uses
  `DataBinder.IsImageBackedEarly`, which reads the facts recorded so far.

#### 2.1.1 The sign of a zero result: the sender's sign, held by the image

**The rule, by each edition's own text.** §1985:VI.6.19.4 GR4b.1 and §2002:14.8.24.3 GR4b.1 say the same sentence: "When a
signed numeric item is the receiving item, the sign of the sending operand is placed in the receiving item." It names the
OPERAND, so `MOVE -100 TO S99` stores a NEGATIVE zero (`-00` under SIGN LEADING SEPARATE, `00-` trailing, the negative
over-punch of a plain `S99`): the digits truncate, the sign does not. §2014:14.9.24.3 GR6d.2.a and §2023:14.9.25.4 GR6d.2.a
say "the sign of the numeric value shall be represented in the receiving operand", and the numeric value is the SENDER's: GR6d.1
introduces it as what de-editing establishes of the sending operand, GR6d.2.a's next sentence keys the sign to "the sending
operand", and GR6d closes with "Alignment of the numeric value by decimal point, any necessary zero filling, any truncation of
digits", of which it is the input and not the result. So the four editions have one rule and nothing here asks the edition.

**What can hold it.** A native carrier holds a VALUE and a value has no negative zero; an image carrier
(`CharImage(Numeric)`, §2.1) holds the item's characters, a negative zero among them, exactly as it already holds the sign
INSPECT retains over a zero magnitude (§2023:14.9.22.4 GR4d. So the arm needs no new carrier, no sign flag beside a native
field and no byte substrate: it is (A) a store that writes the sender's sign into an image, and (B) the existing promotion
for the receivers that can be handed a negative zero.

**The sign holders.** A signed fixed-point item whose sign has a place apart from its digits gets the arm: the ZONED byte form (USAGE
DISPLAY, and NATIONAL from 2002), whose sign is a character or an over-punch, and PACKED-DECIMAL, whose sign nibble is C or D
(DOC-A.1-215). A BINARY item's two's complement has one zero, so it is no sign holder and never changes form. A FLOATING-POINT item is
none either, because it needs no image: its `float` or `double` has the negative zero of ISO/IEC 60559, and the converter's
floating-point arm places the sender's sign on a zero (`CobolFloat.SendersSign`). A numeric-edited receiver is not "a signed numeric
item"; its editing sign follows the stored value at every edition (D-EDIT-SIGN-ZERO).

**(A) The store.** Every statement whose text stores "according to the rules for the MOVE statement" reaches the ONE
numeric arm of `ElementaryMoveConverter.Convert` (the explicit MOVE and MOVE CORRESPONDING; INITIALIZE's REPLACING moves,
§1985:VI.6.17.4 GR2b; READ and RETURN INTO, §1985:VII.4.4.4 GR8b; WRITE, REWRITE and RELEASE FROM, §1985:VII.4.7.4 GR3a; the
report writer's SOURCE and SUM moves into a printable item, §1985:XIII.3.18.3 SR2 and §1985:XIII.3.19.4 GR4; VALIDATE's DESTINATION, §2023:13.18.18.4 GR6). When the receiver is a sign holder that is
image-carried and the sender may be negative, the image is written by `NumericImage.FormatImageSendersSign(stored, negative,
profile)`: the truncated value's own image, except that a zero value takes the SENDER's sign. The sender's sign is read
ONCE: a literal's at compile time, `-0` being negative; an image-carried sign holder's from its characters or its sign nibble
(`ZonedImage.ImageIsNegative`, so a negative zero moved on stays negative); a floating-point item's from its content, sign bit included;
that of MAX, MIN and MEDIAN, which return the content of an argument (§2023:15.59.4 RV1, §2023:15.63.4 RV1, §2023:15.61.1), from the
selected content (`DecimalFunctionRenderer.SelectedContent`); every other sender's from its value, captured as the store reads it. A
signed DISPLAY, NATIONAL or PACKED-DECIMAL item moved to one of its own description is a copy of its characters or bytes (`SendersSignStore.IsContentCopy`;
§2023:14.9.25.4 GR6c, "without change"). A
statement whose text does not send its store through the MOVE rules is unchanged: the arithmetic statements store a value
("this value is stored as the new value", §1985:VI.6.8.4 GR2; truncation "relative to the size provided for the resultant
identifier", §1985:VI.6.4.1), so a zero result is positive; ACCEPT's and UNSTRING's alphanumeric senders are unsigned
("If the sending operand is unsigned, a positive sign is generated"); SET stores an occurrence number.

**(B) The computed set.** `StorageFormPass` arm (7) promotes the native sign holders that can be
handed a negative zero: the receivers of a numeric store (`DataBindState.NumericStores`, collected by
`UsageCollectionPass` from every `BoundMove` and INITIALIZE store) whose sender may be negative and EITHER can lose all its
non-zero digits in the store (a digit position of the sender's picture, or of a literal's non-zero digits, lies outside the
receiver's digit window: high-order or low-order truncation) OR can itself be a negative zero (the literal `-0`; a floating-point item;
MAX, MIN or MEDIAN of such arguments; a sign holder that is image-carried, which a promoted receiver is, and which a READ, a group move or INSPECT can also leave negative over a zero
magnitude). The second clause is the closure: a promotion can make another store's sender a holder, so the arm runs to a
fixed point, re-classifying after each round. A function-identifier sender, and a numeric-edited sender whose mask holds a
sign (its de-edited value "which may be signed", §1985:VI.6.19.4 GR4b), may truncate to zero (their digit positions are not a
numeric picture's). A compiler temporary holds what its model holds, so the clone of an item that can hold a negative zero (the implementor's `temp` of §2023:14.9.25.4 GR1, a user function's returned item) follows it into the image; the temporary that holds an intrinsic function's value is described for that value, so the store into it truncates nothing and it stays native. Everything outside the set keeps its native carrier, because no store can give it a negative zero: its sender is
non-negative, or every digit the sender can have lands in the receiver and the sender cannot hold a negative zero, so the
stored value is zero only when the sender's value is zero, whose sign is positive at every edition.

**The boundaries of a method.** The other side of a method's boundary can be another compilation, which no fixed point sees, so
there the form is a function of the description: every formal, and each sign holder that is a RETURNING item or the subject of a
PROPERTY clause, is image-carried (`UsageCollectionPass.MethodFormalChannels`, over the classes and the interfaces' prototypes).

**What follows without code of its own.** DISPLAY shows an image item's characters, so it shows `-00`. A negative zero's
VALUE is zero: it compares equal to zero (§1985:VI.6.3.1.1.1, "Zero is considered a unique value regardless of the sign"),
the sign condition calls it ZERO and not NEGATIVE (§1985:VI.6.3.1.5), and arithmetic reads it as zero. A group that
contains it moves and is written as characters, so the record keeps the negative zero and READ restores it.

**A literal `-0`** is a negative sender: operational signs "are associated with signed numeric data items and signed numeric literals"
(§1985:IV.4.3.5, §2023:8.5.1.5). A sign holder whose VALUE clause holds `-0` is image-carried (`StorageFormPass` arm (9)) and its initial
image is written with the sign (`ValueInitializer`), and SET condition-name TO TRUE is a store of its literal like any other.

**The cost.** A sign holder outside the set keeps its native carrier and its arithmetic. One inside the set is image-carried, so an
arithmetic statement on it decodes and encodes its characters or its packed bytes at each store; the result is the same.

**The sender is read once.** §1985:VI.6.19.4 GR2 evaluates a subscript, reference modifier or function-identifier of the
sender "only once", so the store captures its one read of the sender and asks both the sign and the value of the capture:
an image sender's image (its value decoded by the one windowed reader), any other sender's rendered value. At 1985 no read
can have a side effect, since a subscript is "an integer, a data-name optionally followed by an integer with the operator
+ or -" or an index-name likewise (§1985:III.2), but the 2002 arm admits arithmetic expressions there.

### 2.2 The canonical `Place` lvalue model

`Place` (`Binding/Model/Place.cs`) is the ONE lvalue contract, a backend-neutral value that says WHERE a value stands; the
read and store nodes are built by `PlaceTree` in the lowering.

1. **One file, one decorator base.** `PlaceDecorator(Place Inner) : Place` forwards `Pic`/`Item`;
   the wrapping places (`NumericImagePlace`, `RefModPlace`, `GroupImagePlace`, …) derive from it. Leaf places (`MemberPlace`, `DynTablePlace`,
   `RedefViewPlace`, `CapacityRegisterPlace`) are direct. *(`RenamesPlace` stays direct too: it composes N spanned
   leaves with no single inner, and its `Pic`/`Item` are the level-66 ALIAS's own (§2023:13.18.45 — the alias is its own
   elementary view), so a forwarding base fits nothing it does; deriving it would have meant overriding every
   forwarded member, i.e. inheritance without reuse.)*
   **A `Place` answers TWO questions about the item, and they are not the same question.** ISO §2023:13.18.45.4 GR1
   writes them as two clauses of one sentence — "all of the data attributes of data-name-2 become the data
   attributes of data-name-1 **and the storage area occupied by data-name-2 becomes the storage area occupied by
   data-name-1**". `Place.Item` answers the attributes-and-storage half (what a decoration forwards).
   `Place.DenotedItem` answers WHICH DATA ITEM, and is `null` when the reference denotes one no data description
   entry declares: `RefModPlace` overrides it by §2023:8.4.3.3.4 GR5 ("Reference modification creates a unique data
   item that is a subset of the data item referenced by identifier-1"), and the non-THROUGH level-66 alias — which
   resolves to the RENAMED item's own place, because GR1 shares both attributes and storage — records itself in the
   init-only `Place.DenotesAs`, set by the ONE resolver. It is a property rather than another `Place` kind because
   nothing about the ACCESS changes; a new kind would have to be re-handled in every renderer arm to render
   identically. **Every rule of the form "shall BE the data item …" asks `DenotedItem`** (§2023:14.9.41.3 SR5's RELATIVE
   KEY identity and SR6's record key are the measured ones), and so does every "is this a WHOLE item" test, which
   is the same question negated. Which kinds forward and which override is stated with its reason beside the member.
   **A question about the operand's ATTRIBUTES that must not see through a reference modifier asks
   `Place.DescribedItem`** — `Item` for a whole declared item, `null` for a reference-modified view — never
   `DenotedItem`. The two differ exactly for the non-THROUGH alias: its identity is its own level-66
   entry, which has no members, while its description is the renamed item's (GR1). The code generator and the run-time
   activation descriptions (`Oo/ActivationDescriptions.cs`) ask only the description. A CALL
   argument `66 GT-ALIAS RENAMES GT` over a table group states a length, atoms and a description, so
   EC-PROGRAM-ARG-MISMATCH can compare it. The binder's attribute screens read it too (`MoveTable16.OperandItem` of
   an operand is the place's `DescribedItem`).

2. **The kind of `Place` follows from the item.** `PlaceBuilder.PlaceForItem` is the one builder: a Tier-B view gives a
   `RedefViewPlace`, a dynamic-capacity element a `DynTablePlace`, a level-66 THROUGH alias a `RenamesPlace` (without THROUGH, the
   renamed item's own place), and anything else a `MemberPlace`. A numeric item used as characters (reference modification
   among them) is wrapped in a `NumericImagePlace`.
3. **`CapacityRegisterPlace` is a read-only view.** An ordinary store into the CAPACITY register is refused when it is bound
   (COBOL1523); only SET Format 14 sets it.
4. **Structured places.** A place's path is an `AccessPath` of typed
   segments, and every subscript, reference-modifier position, view offset and component ordinal a typed `Position`
   (`PositionOffset` for the offsets and ordinals), rendered only by the code generator (DESIGN-binder-bound-tree.md §3.9). The binder assembles no emit-time C# for a place.

### 2.3 The REDEFINES tier model

The lattice is **3 tiers — A Alias ⊑ B StringCanonical ⊑ D Rejected** (`RedefinesModel.cs`, `enum
RedefinesTier`). A mixed-USAGE pun is not a separate representation: every
numeric usage has a pinned `NumericByteForm` (zoned, radix-2, BCD, IEEE, the index bytes), so a mixed-usage
class is an ORDINARY Tier-B byte-window class over the one character area.

- Tier classification produces `StorageForm` for each member: Tier-A view → the canonical's form; Tier-B view →
  `TierBWindow`; `Rejected` → a rejection diagnostic (no form emitted).
- **The Tier-A view rule has one home**: `DataItem.AliasCanonical` (the canonical a Tier-A view
  forwards to, else null), `DataItem.IsAliasView`, and for the canonical's side `DataItem.IsPlainMember` (no class,
  or a Tier-A canonical: reached as a typed member by its own name). The binder, the model and the emitter ask these;
  no other compiler file names `RedefinesTier.Alias`.
- **Tier A means ONE FIELD SERVES EVERY MEMBER, so the members must agree on the UNIT**.
  CLR carrier type and byte width do not say what the field HOLDS: a `USAGE BIT` leaf's carrier
  is its PICTURE 1(n) boolean positions while its `ImageWidth` is the `ceil(n/8)` bytes it occupies, so
  `01 A PIC X(1). 01 B REDEFINES A PIC 1(8) USAGE BIT.` agrees on both and B is no alias of A's one CHARACTER. The arm
  also requires bit-ness agreement and, between two bit leaves, an equal boolean-position count (and the same for national leaves).
- **Tier A also requires the same REPRESENTATION of the shared character positions** (§1985:VI.5.10.4 GR2,
  §1985:VI.6.3.1.2). Equal CLR type and byte width do not say how the characters read: `01 FA PIC 9(4). 01 FS REDEFINES FA
  PIC S9(4).` shares type and width, but after `MOVE -3 TO FS` the operational
  sign makes the unsigned view NOT NUMERIC. `ClassifyRedefinesClassesPass.SameCharacterRepresentation` therefore requires
  equal USAGE, byte form, digit count, sign presence and, when signed, sign kind (LEADING/TRAILING, SEPARATE); scale is
  not compared, since a numeric view carries its own scale over the shared digits. A mismatch is Tier B.
- **A Tier-B member that is a BIT item takes a BIT window, not a byte one** (§2023:13.18.44.4 GR1 states
  the association in BITS and §2023:14.6.8.6's NOTE says a usage-bit item "need not occupy an integral number of
  bytes"). `RedefViewPlace.Bit` carries the absolute bit offset + boolean-position count and
  `CobolBits.ReadWindow`/`WriteWindow` touch only those bits, which is what makes two same-level bit members that
  SHARE a byte independent receivers. The offsets come from `DataItem.ClassBitOffset`, and every window — in the
  resolver, the INITIALIZE cursor and the MOVE CORRESPONDING cursor — is built by the ONE factory
  `RedefViewPlace.For`. Full derivation in `docs/DATA_MODEL_DESIGN.md` D19.
- **A numeric item under a group VALUE stores its image when its native field cannot hold the literal's characters**
  (§2023:13.18.63.4 GR5, §1985:VI.5.15.6 GR3): `01 G VALUE "A4". 05 N PIC 9(2).` starts N at `A4`, whether or not a statement
  refers to G. `StorageFormPass` arm (8) asks `GroupValueLeaves.HeldAsImage`, which walks the area `GroupArea.Of` gives (the
  one area rule, in the model so that the binder and both initializers read it) and compares each numeric leaf's characters
  with what the runtime's own decode and encode return. `VALUE ZERO` over unsigned items therefore keeps the native field.
- **A class under a group VALUE is seeded from the group's AREA, whatever tier it is and wherever it is rooted**
  (§2023:13.18.63.4 GR5, §1985:VI.5.15.6 GR3). The area of a group VALUE governs every physical field
  below it: a class rooted AT the VALUE group is seeded by the image lane from the group's own area
  (`ImageInitializer.ImageInitOf` → `GroupArea.Of`), and a class rooted at a MEMBER takes the slice of the
  area over that member from the ONE positional walk (`FieldInitializer.ComposedInit` → `SliceInit`/`SliceBitInit` →
  `MemberFromSlice`): a Tier-A canonical's typed field decodes its slice like any typed member, a Tier-B canonical's
  backing is seeded from it by `ImageInitializer.BackingSeedOver`, and every redefiner takes no slice (it overlays
  its target's positions, §2023:13.18.44.4 GR1). The walk is TOTAL when an area exists — a member it cannot place
  is an internal error naming it, never the member's own default. A NATIONAL group's area is stored in a byte-addressed
  backing as two bytes per position (`ImageInitializer.AreaImageOf`, D-N1), as its leaves' are.
- `RedefinesClass.Tier`/`.Width` are written only through `RedefinesClass.Classify`. Classification lives in
  `ClassifyRedefinesClassesPass` + `ComputeTier`; the cell forcer (`DataBinder.ForceStringCanonical`, for EXTERNAL, BASED and
  ADDRESS OF storage) may classify a class again by design, and `PartwiseAreas.Claim` gives a long item a class of its own.
  The reason of a rejection is threaded to references by `RefResolution.Refusal`, and the loud backstop is
  `PlaceBuilder.PlaceForItem` returning null → the caller fails loud.
  - **One area per overlay nest.** `ClassifyRedefinesClassesPass.Run` dissolves a class whose ANCHOR lies
    inside another class's subtree into the outer class. The ancestor test is `DataItem.RedefinesTarget` (any redefiner: a
    written clause OR the file section's implicit redefinition of a second or later level-01 record), never the clause-text
    field `RedefinesTargetName`: a `05 H REDEFINES A` under the SECOND record of a multi-record FD is nested in the
    record-area class; a class of its own would make `A` its canonical and a view of the record area at once.
  - **A group with no whole-group image is a different thing from a REDEFINES class.** Every numeric leaf has an image
    (`DataItem.IsImageCapable`), so what remains outside is a variable-length group and a group with a pointer or
    object-reference leaf. Every site that needs the image of such a group takes its message from the ONE
    `Binding/Model/ImagelessGroup.Reason`, and asks the capability its own operation needs (`Place.ImageCapable`,
    `Place.TransferImageCapable`, `Place.RecordImageCapable`). `TierCRejectionTests` locks that every such shape is refused or
    fails loud through the one reason.
- **One representation per item, REDEFINES views included.** §2023:13.18.44.4 GR1 associates storage AT THE
  BIT ("the number of bits required by the data item"), GR2 grants EVERY entry's name unconditioned reference
  to that storage, §2023:13.18.60.4 GR2 makes representation a function of THE USAGE CLAUSE alone, §2023:13.18.44 and
  Annex A.2 contain NO undefined-result escape, and §2023:14.6.13.2 GR2 (EC-DATA-INCOMPATIBLE) presupposes the
  alias wrote the item's REAL storage. So a Tier-B class's geometry is byte-form end to end: `ElementaryImageWidth` returns
  `StorageWidth` for every pinned `NumericByteForm`, `AssignClassOffsets`/`RecordLayout` advance in those units, the backing
  is seeded with byte images, and a member reads and stores through `NumericImage.FormatImage`/`ParseImage` windows. A NATIONAL member
  is a window of two bytes per position (D-N1). This is what the conformance statement's items 205, 207, 208 and 211 promise.
- **What is rejected (Tier D), each screened per WRITTEN ENTRY** before the dissolve loop, so a nested entry's violation cannot escape
  into the outer class:
  - §2023:13.18.44.3 SR12/SR14: an object, message-tag, pointer or strongly-typed side (COBOL1697).
  - §2023:13.18.44.3 SR17: "Neither data-name-2 nor the subject of
    the entry shall be a variable-length group or a dynamic-length elementary item" — a SYMMETRIC rule, tested on BOTH sides by
    `VariableLengthCompatibility.DynamicLengthOrVariableLengthGroup` (COBOL1698). "Variable-length group" is §2023:8.5.1.12.1's defined term — a group with a dynamic-length
    elementary item or a dynamic-CAPACITY table subordinate — so the predicate is
    `RecordTree.HasVariableLengthSubordinate`, the standard's own definition, not a second walk.
    ⛔ **What prevents a disjoint storage from reaching a user's program is the fatal COBOL1698 diagnostic**, not the tier:
    `StorageFormPass.Classify` returns `DynamicString` for an `IsDynamicLength` item BEFORE it reads the tier, and a class
    dissolved by the nested-anchor loop never reaches the tier loop. The tier is a second, independent verdict
    (`RedefinesClassificationTests`).
  - §2023:13.18.44.3 SR5's FIRST sentence, "The
    data description entry for data-name-2 shall not contain an OCCURS clause", over EVERY OCCURS format, OCCURS DYNAMIC
    (Format 4) included: COBOL1701. Its FOURTH sentence ("Neither the original definition nor the redefinition shall include an occurs-depending table")
    is COBOL0855's.
  - The SUBJECT that is itself a dynamic-capacity table — the one side of the
    family no syntax rule names: COBOL1525, which cites what decides it, §2023:13.18.44.4 GR1's storage association
    against §2023:8.5.1.9.1's "may vary during execution".
- **One carriage gate for every surface.** Whether a leaf may stand in a shared area is the ONE allow-list predicate
  `RedefinesClassLayout.ByteWindowResidueOf` (`docs/DATA_MODEL_DESIGN.md` **D-BW1**), which each caller wraps in its own
  surface phrasing: REDEFINES, EXTERNAL, BASED + ALLOCATE, ADDRESS OF and the file record give one verdict per leaf, and a leaf
  kind added to the model is one edit.

### 2.4 `DataItem` — the declared description and the pass facts

`DataItem` holds an entry's **declared description** (`Level`, `CobolName`, `ClrName`, `Pic`, `OwnSign`, `OwnUsage`,
`RawValue`, `Occurs`, `OccursSpec`, `Justified`, `BlankWhenZero`, `Children`, `RedefinesTargetName`, `Renames`, `IsTypedef`,
`TypedefStrong`, `Parent`, …) and the **facts the passes compute** (`TypeName`/`StrongType` by `ExpandTypesPass`,
`RedefinesTarget` by the linking passes through `DataItem`'s one writer, `Class`/`ClassBitOffset`/`IsCanonical` by the REDEFINES
classification, `Storage` by `StorageFormPass`). The pipeline's declared phases (§2.5) keep a fact from being read before the pass that
computes it. Members that answer a question about the shape rather than hold a fact stand in files of their own: `ImageCapability.cs`
(which image an item has), `DataItemLayout.cs` (its widths), `ItemCategory.cs` (its category), `StrongTypeModel.cs` (its type).

**`StrongTypeModel` owns ISO §2023:8.5.3.1's same-type test, whole, and every rule that spends it asks THAT.** The clause
has two alternatives over typed ITEMS resting on one relation over type DECLARATIONS, so the model has two entry
points and nothing else:

- `EquivalentTypeDeclarations(a, b, edition)` — *"Two type declarations are considered equivalent when they have the same
  type-name, both have the same presence or absence of the EXTERNAL clause and the STRONG phrase, and for each
  elementary item in one type declaration there is a corresponding elementary item in the other type declaration,
  starting at the same relative byte or bit position and having the same length in bytes or bits"*, each
  corresponding pair carrying the same ALIGNED / BLANK WHEN ZERO / DYNAMIC LENGTH / JUSTIFIED / PICTURE / SIGN /
  SYNCHRONIZED / USAGE clauses. The STRONG / EXTERNAL conjunct is COBOL-2023's: §2002:8.5.3 p6 and §2014:8.5.3 state the
  equivalence without it, so the relation takes the edition and asks `IdentityPhrases`, the conjunct's one home, which
  `TypeIdentityKey` (the run-time identity of an activation description) asks too. It takes a declaration in EITHER form the model holds one: a TYPE-clause SUBJECT
  (whose subtree `ExpandType` cloned through the ONE `DescriptionCopier`, so it IS the declaration) or a
  `TypeDecls` TEMPLATE (also fully expanded — `ExpandTypes` completes every declaration first). Geometry comes from
  `BitLayout.StartBitWithin`, the ONE §2023:8.5.1.6.3 cursor walk; the clause list is §2023:8.5.3.1's own, one conjunct each;
  the PICTURE/SIGN/USAGE conjunct is `PicInfo`'s record equality (so a later analysis axis is included by
  construction), with §2023:8.5.3.1's currency / decimal-point / LOCALE exceptions falling out of the analysis the
  analyzer already performs.
- `SameType(a, b)` — the two alternatives. An item that IS its own `TypeAnchor` is *"described with a TYPE clause"*
  (alternative 1: equivalent declarations, nothing more); one that is not is *"described as a subordinate item in a
  type declaration"* (alternative 2: equivalent declarations **plus** the same relative position and length). A
  MIXED pair is covered by neither and is not of the same type.

⛔ **A TYPE-NAME MATCH IS ONE CONJUNCT OF ONE HALF, and a member-NAME PATH is no part of the rule at all.** A
predicate that is exactly those two things, licensed by §2023:8.5.3.1's informative NOTE read as the
criterion, is wrong in BOTH directions: it would ADMIT a MOVE between two non-equivalent same-named
declarations in different source elements (alphabetic characters deposited into two `PIC 9(3)` items, silently) and
REFUSE a legal move between two differently-named subgroups at the same relative position. Cross-source-element
equivalence is therefore not deferred — it is what the walk decides.

**The consumers, all on the one predicate:** §2023:14.9.25.3 SR2 (`MoveTable16.Validity`, and through `MoveBinder` every
implicit move — `… FROM`, `… INTO`), §2023:8.8.4.2.3 SR1 (`CheckRelationalOperands`, the ONE relation chokepoint) and
§2023:8.8.4.2.12 (`RelationPair.Classify` → `StrongGroupComparison`, which pairs the two operands' elementary items by
POSITION — the same correspondence this predicate proves — and compares them element by element), and the activation boundary's one sentence written three times — §2023:14.8.2.2 (arguments), §2023:14.8.3.2
(returning items), §2023:9.3.8.2.3 GR7 (interface conformance) — for an activation in
`ArgumentConformance.StrongTypeViolation` over the descriptions' `StrongType` identity (the §2023:8.5.3.1 key,
`StrongTypeModel.TypeIdentityKey`), asked in BOTH modes because §2023:14.8.2.2's sentence qualifies neither ), and in pair mode in `ActivationSignature.SignatureDifference`'s strong arm, reached from `OoConformance.SignatureDifference` (override and
prototype signatures). That last one also completes
§2023:8.5.1.12.1's *"Two fixed-length groups are always compatible, unless they are strongly typed and have different
type definitions"*, whose strong half `VariableLengthCompatibility` deliberately leaves to its caller.

#### 2.4.1 Restricted data-pointers — the strong-typing overlay's pointer half

Annex D.9.2.2 states the guarantee the whole strong-typing overlay exists to provide: a restricted data-pointer
"may contain only the predefined address NULL or the address of a data item of a specific type", and restricted
data-pointers "provide type safety by precluding the treatment of data of one type as data of another type … the
existing restrictions for enforcing the integrity of strongly-typed group items cannot be circumvented by the use
of addresses, pointers, and based items."

**The model has TWO sources, and only one of them involves grammar** (Annex D.9.2.2 items 1 and 2):

1. A data description entry `USAGE POINTER TO type-name-1` (§2023:13.18.60.2 general format; §2023:13.18.60.4 GR23). Carried
   on `PicInfo.RestrictedTypeName`, read by `StrongTypeModel.PointerRestriction`.
2. `ADDRESS OF identifier-1` where identifier-1 is a strongly-typed group item or another restricted data-pointer.
   Normative at §2023:8.4.3.11.4 GR2. **This source needs no grammar at all** and is
   `StrongTypeModel.AddressOfRestriction`'s. ⛔ "**The type of identifier-1**" is identifier-1's OWN
   type (`TypedItemType`): for a restricted data-pointer RP declared `TYPE PT` that is PT, never T-REC, the type the
   pointer's VALUE addresses (`PointerRestriction`, which answers a different question — what a pointer item may
   hold). One accessor, so `SET PP TO ADDRESS OF RP` (PP restricted to PT) is legal, `SET ADDRESS OF BS TO ADDRESS OF
   RP` (BS typed T-REC) is not, and SR19's data-name-1 side (`SET ADDRESS OF based …`) asks the same accessor.


A restriction carries a **`TypeRestriction`** — the type NAME the restriction is spelled with (§2023:13.18.60.4 GR23
states it as `type-name-1`) together with the type DECLARATION that name resolves to. A restriction is to a TYPE,
so `SameRestriction` is declaration equivalence and deliberately NOT `SameType`, whose second alternative answers
the different question of whether two OPERANDS occupy corresponding positions. The one exception is the type of
an item DESCRIBED AS A SUBORDINATE of a type declaration rather than with a TYPE clause (a strongly-typed group nested in
a strong record): by §2023:8.5.3.1's second alternative its type is the declaration plus its relative position and
length in it, carried as `TypeRestriction.Member`, and `SameRestriction` then also compares position and length
(through the same `SamePosition` `SameType` asks), so the address of a nested group is never "of the type of the whole
record". Within one
source element §2023:8.3.2.2 lets a user-defined word be only one type of user-defined word, so the name alone decides; ACROSS source elements two
declarations may share a name and differ, which is why the declaration travels with it —
`ExpandTypesPass.ResolveRestrictedTypes` (the tail of the ONE `ExpandTypes` pass) attaches it to
`PicInfo.RestrictedTypeDecl`, and `SameRestriction` compares names always and declarations whenever both sides
resolved to one. §2023:14.8.2.3.2's CALL screen is not scoped to the AS-NESTED loop.

**The declaration shape is not the obvious one.** §2023:13.18.60.3 SR18 — "If type-name-1 is specified, the TYPEDEF
clause shall be specified for the subject of the entry" — makes `01 P USAGE POINTER TO T.` itself nonconforming:
the restricted pointer is declared as a **type declaration** and reached through a TYPE clause. With §2023:8.5.3.1
("Elementary type definitions shall not be specified with the STRONG phrase") the only legal shape is a GROUP
strong typedef, a TYPEDEF'd `USAGE POINTER TO` entry, and a `TYPE` item of it, as the case
`conformance-suite/cases/13.18.60-USAGE/pb153_restricted_pointer` shows.

**Consumption screens** (all in the 0869 pointer band, where `PtrBinder` already reports every other §2023:14.9.39 /
§2023:14.9.3 operand rule): `PtrBinder.BindAllocate` — §2023:14.9.3.3 SR5 and its SR4 converse, in both the based form and
the CHARACTERS form (SR5 asks `StrongGroupType`, SR4 the weaker `TypedItemType`: SR5's antecedent is a STRONGLY-TYPED
GROUP, SR4's only a TYPED item, and conflating them rejects legal source); `PtrBinder.BindSetAddress` — §2023:14.9.39.3
SR19 and SR20 in **both** of its arms (`SET ADDRESS OF based TO ptr` and `SET ptr TO ADDRESS OF x` are separate code
paths); `CallBinder` — §2023:14.8.2.3.2's "If either is a restricted pointer, both shall be restricted and of the same
type", over EVERY Format-2 callee whose formals are bound (the clause carries no AS-NESTED qualification, and the
restriction now resolves to its own element's declaration).

`PtrBinder.BindSetAddress`'s `SET ADDRESS OF data-name-1` arm asks BOTH sentences of SR19 that name data-name-1, in
one method (`ScreenBasedReceiverRestriction`): data-name-1 strongly typed or a restricted pointer
needs a sender restricted to its type, and a RESTRICTED sender (a pointer item or `ADDRESS OF` a strong group)
needs data-name-1 to be a typed item of that type, because the statement has no identifier-5 to carry the
restriction — an untyped window would read the typed storage through no type. `PtrBinder.BindSetUpDown` adds SR24
(`StrongTypeModel.IsRestrictedToStrongType`): `SET … UP BY / DOWN BY` over a pointer restricted to a
type described with STRONG is refused; a pointer restricted to a weak type, or unrestricted, is legal.

⛔ **A leaf of a strong record has NO address at all** (§2023:8.4.3.11.3 SR2: its
address is not "unrestricted and legal"). `StrongTypeModel.IsStrongGroup` is true of a GROUP only, so
only the group's own address is a restricted data-pointer (§2023:8.4.3.11.4 GR2). The operand rules of
`ADDRESS OF identifier-1` live in ONE screen, `AddressOfOperandScreen`, reached from `AddressIdentifierBinder.BindDataAddress` —
therefore from every surface (SET sender, CALL / INVOKE argument, relation operand): SR1 second sentence (object /
factory working-storage and file section → COBOL2784; and, at COBOL 2002, an operand in the
communication section, the fifth data section §2002:8.4.2.11.2 SR1 does not list → COBOL2785), SR2/SR3/SR6 (object reference, leaf of a
strong group, CONSTANT RECORD, dynamic-length / dynamic-capacity shapes → COBOL2785; and below 2023 a strongly-typed group with no TYPE clause
of its own, §2014:8.4.2.11.2 SR5 and §2002:8.4.2.11.2 SR4, COBOL2785, `DialectBehavior.AddressOfSubordinateStrongGroupNeedsNoOwnTypeClause`) and SR4 (a bit item's literal
subscripts and byte alignment → COBOL2786, through `ParameterConformance.BitStartOf`, the one static-start walk
CALL, INVOKE and the function-identifier share; the edition's clause and how much of a reference modification must be
literal — leftmost position and length, as ADDRESS OF and every 2002 / 2014 rule ask, or the leftmost position alone, as
2023 CALL / INVOKE / function do — is the one `BitAlignmentRule.For` table). A reference-modified identifier-1 is legal (SR4 a) names it): the
resolver admits it through the same `ReadScreenedRefMod` as an ordinary reference, and the address is that of its
leftmost position (`BoundAddressOf.RefMod`, emitted through `CobolString.RefModStartOffset`, the same range test as
a read). The size that range test measures is identifier-1's CURRENT one (§2023:8.4.3.3.4 GR5): for a group holding an OCCURS
DEPENDING ON table that is the run-time extent §2023:13.18.38.4 GR8 gives it, carried as `AddressRefMod.CurrentExtent` (the
`OdoGroupPlace` the resolver built) and built by `PlaceTree.CurrentPositions`, whose three arms are the channels
`SendingGroupValue` reads, so the address and a read of the same reference cannot disagree. A reference
modifier with no leftmost-position is refused COBOL2876 by `RefModBinder.ReadRefMod`, the one reader of the captured
form, on every surface (§2023:8.4.3.3.2: only the length is bracketed); the receiving chokepoint records any unreported resolver
refusal on the refusal ledger, so a dropped receiver cannot compile clean.

### 2.5 The explicit bind pipeline (the pass contract)

`Binding/Passes/BindPipeline.cs` is the one ordered list of the bind passes: `Build` for the passes of one unit's data
division and `GroupTail` for those over the whole compilation. Each pass is an `IBindPass` (or a `GroupBindPass`) that declares the
`PassPhase` it `Requires` and the one it `Produces`, and the fact sets it appends to and reads; `ValidateDag` asserts at startup that no pass
reads a fact before its producing pass. `PassPhase` documents the phases. (The pipeline as a whole is
`DESIGN-binder-bound-tree.md`'s; this section fixes only the **data-model-relevant ordering**.)

1. **`SynthesizeImpliedPicturesPass`** — ISO §2023:13.16.3 SR9's VALUE-implied PICTURE (§2.7a). FIRST, and the placement
    is load-bearing in both directions: **before** the clone, over the WRITTEN entries, so a TYPEDEF template owns
    its implied PICTURE when its description is copied — §2023:13.18.57.4 GR3: "that implicit PICTURE clause becomes
    part of the description of the subject of the entry" (run after the clone, the subject's OWN
    VALUE would imply its picture instead, `01 W TYPE U VALUE "Q"` over `U VALUE "ABCD"` binding as X(1)); and
    **before** usage inheritance so the entry is already PICTURE-bearing when GR1 and the §2023:13.18.60.3 screens
    reach it. An entry still pending a TYPE / SAME AS reference is not picture-less in SR9's sense and waits for
    the copy.
2. `ExpandTypesPass` (the TYPE and SAME AS copies; produces TypeName/StrongType).
3. `UsageInheritancePass` (§2.7.1), then `CheckSignClausesPass` (§2.7.2) and `InheritSignClausesPass`.
4. `LinkRedefinitionsPass` (every REDEFINES subject linked before any item is measured), `ResolveRedefinesPass`, then
   `ClassifyRedefinesClassesPass` (Class/Tier/ClassOffset/IsCanonical/Width).
5. `CheckStrongTypeDeclarationsPass`.
6. `DynamicResolvePass`, then `OdoResolvePass` (OCCURS … DEPENDING ON may name a CAPACITY register).
7. The files, the reports, EXTERNAL and GLOBAL, the BASED and addressable cells.
8. **Procedure binding** (every unit's bound tree).
9. **`UsageCollectionPass`** — walks the BOUND tree and collects `WholeGroupReferenced`, the character channels and the numeric stores.
10. **`StorageFormPass`** — computes `DataItem.Storage` for every item: the promoted leaves, then the base form from
    `Pic`/`Usage`/tier/dynamic with the promotion applied, then the negative-zero receivers (§2.1.1).
11. `PlaceTablePass`, the edition gate, and the lowering, which reads `Storage` and writes nothing in the data model.

#### 2.5.1 The one data-description copy, driven by a closed rule set

⛔ **Both GR-1s state an EXCLUSION list, so the default is "carried".** ISO §2023:13.18.57.4 GR1 — the TYPE clause's
effect "is as though the data description identified by type-name-1 had been coded in place of the TYPE clause,
*excluding* the level-number, name, alignment, and the GLOBAL, SELECT WHEN, and TYPEDEF clauses" — and
§2023:13.18.49.4 GR1, the same sentence for SAME AS excluding only the level-number, name, CONSTANT RECORD, EXTERNAL,
GLOBAL, REDEFINES and SELECT WHEN. §2023:13.18.58.4 GR1 then reproduces a type declaration's SUBORDINATE entries whole.

**Why no copier lists its fields.** A list of fields in an object initializer inverts that default: a clause absent from
it is lost with no diagnostic and no site where the loss can be read. A copier that forgets `DataItem.GroupUsage` binds
`01 R TYPE T` over a `GROUP-USAGE NATIONAL` template as an alphanumeric group, with the wrong class and category and
`FUNCTION LENGTH` in the wrong unit (§2023:15.50.4 RV2 vs r3), and through §2023:13.16.4 GR1/GR2 re-categorizes every
group under it.

**The shape.**

1. **The rules.** `DescriptionRuleSet` says what becomes of each clause of the general format (`DataClauseKind`) for each
   receiver of a description (`DescriptionReceiver`: `TypeSubject`, `SameAsSubject`, `Member`, `Temporary`): `Carried`,
   `Excluded`, or `Composed` (given by the code that makes the receiver: the OCCURS and REDEFINES of a subordinate, and
   EXTERNAL through a type). Each receiver has one `switch` expression with an arm for every clause and no discard arm, so
   a clause added to the general format does not compile until each receiver answers (CS8509 as an error). The receivers
   differ in alignment (§2023:13.18.57.4 GR1 is the only GR-1 that excludes it, and the word names SYNCHRONIZED and
   ALIGNED) and in what a temporary leaves behind: VALUE, which the statement stores over before anything reads it, ANY
   LENGTH, BASED, PROPERTY and the validation-clauses, which say what the model is in its program.
2. **The copy.** `DescriptionCopier.Copy(from, to, receiver)` is the only place a clause travels, for all five carriers:
   the TYPE subject, the SAME AS subject, `CloneItem`'s reproduced subordinate, and the compiler temporary's root and
   subtree (`CompilerTemps.Create` / `CompilerTemps.CloneNode`). It asks the rule set about each clause and calls the
   copier of each carried one, which names the properties of `DataItem` that hold the clause. `DescriptionCopier.NewMember`
   makes a subordinate with its name, position and OCCURS clause.
3. **A property that no clause sets is not copied.** The identity of the item, its place in the tree, and what a pass
   resolves or computes are the copy's own.

A composed BASED clause is placement-screened at the copy site by `ScreenComposedBased` (COBOL2510); §2023:13.18.57.4 GR4
decides only whose clause applies.

`conformance:cases/8.5.2.5-Boolean-category/pb522_group_usage_travels_with_the_description` measures the clauses, each
against a byte-identical inline control.

`conformance:cases/_unassigned/pb888_compiler_temp_takes_the_whole_description` checks the temporary's arm: a user-defined
function returning a `GROUP-USAGE NATIONAL` group measures what its working-storage twin measures, and a
two-receiver MOVE of a national-group table element gives each receiver what the one-receiver MOVE gives.

### 2.6 `RecordLayout` — one physical-width authority

`Binding/Model/RecordLayout.cs` is the single owner of character offset/width geometry over the record tree
(`ImageWidth(item)`, `PhysicalWidth(item)`, `OffsetOf(item)`, `OccupiedBits(item)`). It also has `IsSubjectToOccurs(item)`, the one predicate for the
"shall not be subject to any OCCURS clauses" rules. The two key-operand rules read its offsets from
`FileKeyMatching.cs` — `KeyIndexOfKeyItem(...)` (ISO §2023:12.4.5.12.4 GR4's identical-byte-position
correspondence, which answers §2023:14.9.30.3 SR11 and §2023:14.9.41.3 SR6a) and `GenericKeyIndex(...)`
(§2023:14.9.41.3 SR6b's three conditions). Those two rules are two methods:
conflating them keeps SR6 b) 2.'s class/category/usage condition unwritable (it has no meaning for
READ) and lets SR11 accept a short item where the rule names the key itself.
The record-struct emitter, the image codec, SORT and keyed I-O consume `RecordLayout`; none has a layout of its own.
An item's offset in its record is walked ONCE, by `RecordLayout`'s private `WalkEveryIndexOne` (a redefiner at its target,
every other child after the `ExactPhysicalAdvance` of the children before it, and the children of a group that holds a bit item
where the bit walk `BitLayout.ChildStarts` places them, since bit items of one level share bytes, §2023:8.5.1.6.3): `OffsetInRootWithEveryIndexOne(item)` asks it
for one item, `OffsetsInRootWithEveryIndexOne(record)` for every item of a record at once,
`BitOffsetsInRootWithEveryIndexOne(record)` the same in bits, which is what the level-66
RENAMES THROUGH window and its tiling read (`Binding/Passes/RenamesWindowTiler.cs`: every offset, width and stride is in bits, and
the implicit filler of §2023:8.5.1.6.3 is in the window and in no part), and
`OffsetsInGroupWithEveryIndexOne(group)` for every item of a group measured from the group's own first byte, which is what
the 1985 standard-data-format layout reads (`ItemLength.StandardLayout`). No other source sums an item's
earlier siblings into an offset, nor advances a running offset by `OccupiedBytes`.
The storage an item takes with all its occurrences is `RecordLayout.OccupiedBits`, in bits (§2023:13.18.44.4 GR1): a bit item's
`BitLayout.RunBits`, any other item's bytes times its occurrences times eight. A REDEFINES class's width, the screen of
§2023:13.18.44.3 SR8 and a RENAMES window read it, or `OccupiedBytes`, its ceiling in bytes. The displacement of an occurrence is
`WindowScope.FixedLevelTerm` in bytes and `FixedLevelBitTerm` in bits; a bit item's window and its address (§2023:8.4.3.11) take the
second.
Which of a group's subordinates occupy storage of their own is `DataItem.StorageChildren` (its `Children` without a REDEFINES
entry, decided on the written clause, §2023:13.18.44.4 GR1): every walk over a group's storage reads it, `RecordLayout`'s group
sum `OverStorageChildren` among them, and none re-filters `Children` by the clause.

### 2.7 `PicInfo` / `PictureAnalyzer` / `NumProfile`

- `PicInfo` is a **pure analyzed-picture value record**; the PICTURE scanner is `Binding/PictureAnalyzer.cs`, and the usage words are
  `UsageKeywords`. A picture-less `USAGE NATIONAL` or `USAGE BIT` entry is a group header or a faulty elementary item, which is
  unknowable until the forest completes, so that state is `DataItem.Pending : PicPending {None, NationalUsage,
  BitUsage}` (entry bind writes it; the usage walk adjudicates and clears it). A refused PICTURE gives
  `PicInfo.Recovery(int)` — a plain value shared by the analyzer's inline recovery paths, the COBOL0881
  elementary arm, every refused USAGE × PICTURE pair (`ScreenUsageAgainstPicture` returns null and its callers, the
  inherited-usage one included, bind the recovery profile) and a digit-position count SR14 refuses
  (`ScreenPictureDigitCapacity`).
  **A recovery profile is never read as a description**: its category is a storage placeholder, so the
  §2023:8.5.2.1 category readers ask `PicInfo.AnalyzedCategory` (null for it), the VALUE screen
  (`ValueLiteralScreen.ValidateValueCategory`, the step every VALUE format takes) does not screen its literals, and its
  Table 16 position (`Table16Operand.IsRefused`) is no heading, so no MOVE is refused for it. One refused declaration
  draws one diagnostic, at its own entry.
  **Nor is it read as a size**: its length is a storage placeholder (one position when the PICTURE gave
  nothing usable), and a group that contains one has no declared size either. `RecordTree.HasRefusedDescription` is the one
  walk, and every size rule asks it: the reference-modification range (`RefModBinder.FixedPositionCount`,
  `RefModPlace.StaticInnerPositions`), an operand's compile-time width (`OperandWidth.KnownWidth`), a group VALUE's
  size (`ValueSubject.ForGroup`), REDEFINES SR8, a STRING pointer's capacity and the external-record agreement. The
  category screens that are not Table 2 readers stand down for it too (the INSPECT counter, the OCCURS DEPENDING object,
  the PERFORM TIMES count), and an undecidable class is no class index to SET's SR3 (`OperandClassScreen.IsDecidable`).
  **A description its edition gate refuses is a refused description**. Below the edition that
  introduced a national or boolean PICTURE, the floating-point edited PICTURE or a 2002/2014 usage, the entry is no
  description of the targeted edition, so its introduction gate (COBOL0900) is its one report.
  `DataDescriptionGates` holds the one mapping from a description to its construct (read by
  `VersionConformancePass.GateDataItem` to report the gate, and by the binder to stand down). `PictureAnalyzer.Analyze`
  and the picture-less usage synthesis bind such a description as `PicInfo.RefusedByGate`: the analysed profile marked
  `IsRecovery`, naming the gate (`RefusingGate`, which `PicInfo.ConstructId` answers), so every screen above treats it as
  having no category and no size, while statements that dispatch on its kind (a pointer, an object reference) still bind
  it. The rules written about the construct are not asked: the §2023:13.16.3 SR8/SR10 usage screens
  (`DataDescriptionGates.UsageRefused`), the floating-point shape rules, and the own rules of a 2002 clause (ANY LENGTH,
  DYNAMIC LENGTH, SAME AS, TYPE, ALIGNED, PROPERTY, the constant entry's operand), each guarded by
  `EditionContext.GateRefuses`.
  **A usage Wise Owl does not provide is a refused description**. FLOAT-DECIMAL-16, FLOAT-DECIMAL-34 and
  FLOAT-BINARY-128 (`UsageFamilies.IsNotProvided`) are reported by COBOL1564 at the USAGE clause, and
  `DataDescriptionGates.RefuseIfUnavailable`, the one step that also binds an edition-gated description, binds them as
  `PicInfo.NotProvided`: the analysed profile marked `IsRecovery`.
  **A storage area that holds a refused description has no layout, and neither its layout report nor a reference to it is a
  second diagnostic**. The reports that an area cannot be laid out (a file's shared record area, a file
  record, an EXTERNAL record's or a BASED item's cell) ask `RecordTree.AreaHasRefusedDescription` first. A reference that finds
  no place asks `EditionContext.IsEntryRefusalReported`, which the `IsRecovery` marker itself answers, so a refused
  description needs no ledger entry and the internal-error net (COBOL2362) stays for a refusal nobody reported.
  **A statement has no place for an item whose description tells nothing**. `PicInfo.IsPlaceholder` is a refused description that gives
  neither a category nor a usage: a refused PICTURE, an unknown TYPE or SAME AS, a missing PICTURE. A committed reference to such an item answers
  `RefOutcome.Reported` at the one chokepoint (`ReferenceResolver.Described`), and `Probe` answers null, so no statement binder holds a `Place` whose category it could
  read. `RefResolution.DescriptionRefused` says why, and `ReferenceResolver.NamedItem` answers a question about the name alone (which kind of thing it is, whether two references name
  one item). A description that is refused with its usage known (`PicInfo.RefusedByGate`, `PicInfo.NotProvided`) still resolves, because a statement illegal for that usage is a second
  mistake.
  - A binder that meets a refused operand binds the operands and the phrases beside it before it returns `BoundRejected`, so each reports its own fault. A rule about a pair stands down
    when one of the pair is refused; a rule about one operand is asked of the others. `SET` selects no format from a refused operand and blames no valid one.
  - `RefusedOperandSweepTests` holds the rule over every operand position the grammar gives a statement. It reads the positions from the parser's contexts, so a new statement or operand
    fails there until it has a form.
  **The rules that compare two declarations stand down for a refused side.** Parameter, returning-item and override conformance ask `ActivationDescriptions` whether a side is refused,
 and RELATIVE KEY and RECORD DEPENDING ON ask the item. A SEARCH ALL reads no keys from a refused KEY phrase.
  **An entry with a refused level-number keeps a place in its record**. `LevelNumberCst` holds the numbers §2023:13.18.33.3 admits. The entry's name is defined and its
  own clauses are judged (`DataItem.LevelRefused`), and `DataEntryBinder.BindEntries` places it by what it is:
  - An entry that describes an elementary item, or that has no entry below it, stands beside its neighbours: it opens no level and closes none, so the entry before it gains no subordinate.
  - The header of subordinate entries stands where the entry written after it can be subordinate to it (`HeaderLevel`), so its subordinates keep their group, their table and their record.
  - A record whose first entry is not at level 1 or 77 is reported once, at that entry (COBOL2771), and is read as a record.

  A clause whose placement depends on the level is not judged. The report section places a refused elementary entry the same way.
  **What a refused clause leaves undecided is asked at one place each**, and `EditionContext.IsEntryRefusalReported` answers for all of them:
  - `DataItem.DescriptionRefused`: two clauses of an entry contradict each other (a PICTURE beside a usage that has none, a PICTURE and subordinate entries, a SIGN or JUSTIFIED clause the PICTURE has
    no use for). `DataItem.IsUndescribed` joins it to the refused PICTURE, and no rule reads a category or a size of the item.
  - `DataItem.OccursRefused`: the item is bound as no table, and how many subscripts a reference to it or to a subordinate has is not known (`OccurrencesUndecidedBy`).
  - `FileModel.KindUndecided`: no file control entry specifies the file, or its clauses belong to entries of different organizations. A statement that names the file is rejected without a
    report of its own.
  - `FileModel.RecordClauseRefused`: no record description is compared with a size the clause does not state.
  **What a class inherits is undecided when its INHERITS clause was refused**. `OoClassSymbol.LineageUndecided` and `OoInterfaceSymbol.ClosureUndecided` answer for the
  class and for every one that inherits from it, and a rule that would report a method missing asks first.
  **A function whose type follows its arguments has none when they are refused**: `IntrinsicResultType.KnownWithRefusedArguments` states what is still known, and
  where nothing is, the call is a refused operand. The rule that all arguments be of one class leaves out an argument its own rule refused.

  **A literal its edition gate refuses is a refused literal**. Below COBOL-2002 a national or boolean
  literal (`N"…"`, `NX"…"`, `B"…"`, `BX"…"`) is no literal of the edition (§1985:IV.4.2.2.2), and its format gate
  (`LiteralScreen.GateFormat`, COBOL0900) is its one report. The mechanism is the description's, one level out.
  - **Bound operands.** A bound literal built from a written one carries `IsRefused`
    (`BoundStringLiteral.IsRefused`, `BoundAllLiteral.IsRefused`), set by its one constructor (`ConcatFolder.StringLiteral`,
    `ConcatFolder.AllLiteral`) from `LiteralScreen.EditionHasClass`. The operand classifiers answer "not statically
    decidable" for it, as they do for a recovery profile: `OperandClass.OperandCategory` null,
    `OperandClass.CandidateClasses` empty, `MoveTable16.SenderPosition` no Table 16 heading. So every rule they
    serve fails open: MOVE, the relation and EVALUATE checkpoints, INITIALIZE REPLACING, and the STRING, UNSTRING and
    INSPECT class rules. A reader that tests a literal's category directly asks the same flag: the UNSTRING delimiter, the
    program-name literal (`ProgramNameFault.RefusedLiteral`, the CALL binding quietly), and the arithmetic operand.
  - **Raw literal text.** The VALUE screens (`ValueLiteralScreen.ValidateValueCategory`, `ValueLiteralScreen.ScreenNumericEditedLiteralClass`)
    and the SPECIAL-NAMES operands (CLASS, ALPHABET, literal-9, CURRENCY) ask `LiteralScreen.EditionHasFormat`, which
    looks through `ALL`, and stand down.
- ⛔ **A refused declaration: one diagnostic, one mechanism with two faces.** The rule is that a declaration (or a literal)
  the binder refuses is reported once, where it is written, and nothing that depends on it reports again; a dependent that
  goes quiet must still be answered for, so a refusal no rule reported fails the compile under the internal-error net
  COBOL2362.
  - *The description face* — what a rule reads off the refused thing itself, through every copy of it. The refused marker
    rides the VALUE that describes it, because the description is copied (SAME AS, TYPE, an inherited usage, a re-worded
    literal) and an identity record could not follow the copies: `PicInfo.IsRecovery` on a data item's profile
    (`PicInfo.Recovery`, and `PicInfo.RefusedByGate`, the same profile naming the gate that refused it in `RefusingGate`),
    and `IsRefused` on a bound literal (`BoundStringLiteral`, `BoundAllLiteral`). The rest are views of that one marker, not
    records of their own: `RecordTree.HasRefusedDescription` is the subtree walk the size rules ask, `Table16Operand.IsRefused`
    is either marker seen from Table 16, and the operand classifiers answer "not statically decidable" for either. A rule
    that reads a refused description fails open; the net is the end of the group bind (`CompilationGroupBinder.Bind`): a group that
    recorded no error and still holds a refused description draws COBOL2362.
  - *The reference face* — what a reference to the declaration answers. ONE ledger on `EditionContext`, keyed by the
    declaration's IDENTITY (reference equality): `NoteEntryRefusalReported(entry)` at the one site that reports the refusal,
    and `NoteCauseReportedAtEntry(entries)` at a reference, which goes quiet (and counts as an error recorded for its
    statement) only when the ledger holds one of the declarations the reference's name resolves to; `IsEntryRefusalReported`
    asks without recording, for a probe. A name is never the key: the name table resolves the written word to its
    declarations in the reference's scope (the data items a qualifier names, the constant entries of a constant-name, the
    REPOSITORY entry of the class-, interface-, program- or function-specifier in force, the `BoundUnit` a function
    signature is read from, the SCREEN SECTION a COBOL-85 compilation refuses), so a refused declaration in one source element never silences a
    reference to another declaration of the same spelling. The entries: a `DataItem` (a REDEFINES or RENAMES entry, a leaf
    whose entry was refused, a subject whose SAME AS or TYPE composition was refused), a `DeclaredConstant`, a REPOSITORY entry
    (refused by its AS literal, §2023:12.3.8.3 SR2, or answered by no provider, REPO-1), a function `BoundUnit` without
    RETURNING (§2023:14.2.2 SR3), the SCREEN SECTION refused at COBOL-85 and a refused property method.
  - *Not part of the mechanism:* `EditionContext.GateRefuses(construct)` is a predicate on the edition and a construct —
    whether the construct's edition gate is an error at this edition — read BEFORE a description or literal is bound, to
    decide to bind it refused and to keep the construct's own rules from being asked. It records nothing about any
    declaration and answers no reference; the gate pass (`VersionConformancePass`, `LiteralScreen.GateFormat`) is what
    reports.

#### 2.7.1 `UsageInheritancePass` — ISO §2023:13.18.60.4 GR1 as an EQUIVALENCE

⛔ **The rule is not "a group's usage influences its leaves"; it is that the clause APPLIES TO each of them.** GR1
therefore states an equivalence, and the pass is built to make it true by construction rather than case by case:

```
01 G USAGE u.  05 A ⟨pic⟩.        ≡        01 G.  05 A ⟨pic⟩ USAGE u.
```

— the same item, so the same verdict, the same diagnostic CODE and the same width, for **every** member of the
`Usage` enum and every picture.

**ONE derivation, four consumers.** The pass is one pre-order walk (`UsageInheritanceWalk` →
`UsageInheritanceGroup` / `UsageInheritanceElementary`) over one derivation of an elementary item's EFFECTIVE
usage — its own clause, else the nearest enclosing one (a `GROUP-USAGE` clause's implied BIT/NATIONAL included,
§2023:13.18.29.3 SR2/SR3). That derivation feeds:

1. **the group-header shed** — GR1's "and not to the group itself". Entry bind cannot tell a picture-less
   elementary item from a group header (the subordinates are not parsed yet), so it synthesizes the usage's
   representation optimistically and records the fact on `DataItem.PicIsUsageSynthesized`; the walk carries that
   profile DOWN to each picture-less leaf and clears it from the header. **Derived from the fact, never from a
   list of shapes**, which would let a usage in no list fall through in SILENCE.
2. **the leaf's representation** — `ApplyEffectiveUsage`, which is also the ONE site the §2023:13.18.49.4 GR3 SAME-AS
   ancestor transform calls.
3. **the screens** — `UsagePictureScreen.ScreenUsageAgainstPicture` (§2023:13.18.60.3 SR3 / SR5 / SR12 / SR20), extracted
   from `Analyze` so the written-clause path and the inherited path run the SAME code, plus §2023:13.16.3 SR8's
   prohibition over the ONE set `UsageFamilies.IsPictureless` and §2023:13.18.60.3 SR2's equality check
   (`COBOL1927`, against the nearest enclosing WRITTEN clause). SR2's "usage" is a `UsageSpecification`: the
   representation the word names (`UsageFamilies.Representation`, which folds SR6's COMP/COMPUTATIONAL abbreviation,
   COMP-1 with FLOAT-SHORT, COMP-2 with FLOAT-LONG and this implementation's BINARY identification) and the phrase in
   effect (SIGNED or UNSIGNED, WITH NO SIGN, the byte order), written or the clause's default. The activation descriptions
   compare the same value; REDEFINES classes and group moves ask `PicInfo.SameStoredForm`, whether two items hold the same
   bytes for the same value. No comparison of two usages reads the `Usage` member alone. The fold of
   COMPUTATIONAL into BINARY for SR2's "same usage" is the register's determination, at every edition
   (`docs/conformance/7/DOC-A.1-208.md`: one manner of representation is one usage; `§1985:VI.5.14.3 SR2`; kb/Work PB5849).
4. **the clause's PHRASES** — `ApplyEffectiveNoSign`, the §2023:13.18.60.2 `PACKED-DECIMAL [ WITH NO SIGN ]` phrase.
   ⛔ **A phrase is part of the USAGE clause, not a clause of its own**, so GR1 hands it down with the word and
   the SAME site adjudicates both spellings: §2023:13.18.40.3 SR31's `'S'` prohibition (`COBOL1566`) and
   §2023:13.18.60.4 GR11's sign-free width (`PicInfo.PackedNoSign`). It runs AFTER `ApplyEffectiveUsage`, because its
   subject is the representation the item really takes. The phrase reaches it on `DataItem.OwnNoSign` — copied with
   the USAGE clause (`DescriptionCopier.CopyUsage`), so the TYPE / SAME AS copy carries it and the §2023:13.18.49.4 GR3 ancestor
   transform records it rather than applying it (one adjudication, in this pass, not two). Only the
   GENERAL-FORMAT half stays at entry bind: which usage WORD the phrase may be written on (`COBOL1565`),
   which is a fact about the written clause and needs no forest, decided with the clause's other optional phrases
   by the one table `UsagePhraseRules` through `UsageClauseRules.ScreenUsagePhrases`. The phrase is not a
   BindEntry local adjudicated against the entry's own PICTURE — which a group header has not got — because
   `01 GRP USAGE PACKED-DECIMAL WITH NO SIGN. 05 EG PIC 9(4).` would keep the 3-byte SIGNED layout and a subordinate
   `PIC S9(4)` would draw no diagnostic at all, at every nesting depth.

**What the shape buys.** A `Usage` member added to the enum inherits, sheds and is screened without anyone
touching this pass. The one hand-written table left is `UsageFamilies.IsPictureless`, and because it drives BOTH
arms a wrong entry in it is invisible to any behavioural test; its authority is §2023:13.16.3 SR8's own
sentence. The equivalence holds over the usage WORDS and over the clause's keyword-only PHRASES
(`UsageClausePhrases`, read off the §2023:13.18.60.2 figure; phrases carrying an operand are excluded by predicate,
since the two arms would not be the same program).

**Boundary.** A picture-less elementary item whose effective usage REQUIRES a picture (`01 G USAGE COMP. 05 A.`,
and the clause-less `01 G. 05 A.`) is NOT this pass's rule: that is §2023:13.16.3 SR8's second sentence, screened by
the `CheckPictureRequired` closing guard; its SR9 VALUE-implied exception is §2.7a, applied one pass EARLIER.

**Every written tree — the TYPE declarations too — and a copy answers for its declaration.** A TYPEDEF
template is off `Roots` but its clauses are source (§2023:4.3), and §2023:13.18.57.4 GR1 makes a TYPE subject "as though the data
description identified by type-name-1 had been coded in place", so the rules above hold of a declaration whether or not
anything references it. `UsageInheritancePass` therefore walks the roots and then every `DataForests.AllTypeDecls()`
template, so an unreferenced `TYPEDEF GROUP-USAGE NATIONAL` over a `GROUP-USAGE BIT` subgroup (§2023:13.18.29.3 SR3), a group usage
its member contradicts (§2023:13.18.60.3 SR2) or cannot describe (SR3), a `WITH NO SIGN` over a signed picture and a VALUE on an
INDEX member are reported, and a *valid* template with a picture-less group usage (`01 TG TYPEDEF USAGE
BINARY-LONG. 05 A.`) is accepted. The third spelling joins the equivalence above: `01 TG TYPEDEF USAGE u. 05 A ⟨pic⟩. 01 V TYPE TG.` gives the
verdict and the width of the written spellings, and the unreferenced declaration the same refusal.
A walked template and its subject are one description to the §2023:8.5.3.1 comparison (`StrongTypeModel`), which asks the
template form and the subject form of one declaration the same questions — a pointer restricted to a STRONG type holds the
TEMPLATE, the subject holds the copy, and a template whose members missed their group's USAGE or SIGN would be a different type
from its own subject (`SET P TO ADDRESS OF W` refused, COBOL0869). `InheritSignClauses` walks the templates for
the same reason.
⛔ **A copy takes the application of the walk, not its screens, where the fact is its declaration's.** Every TYPE and SAME AS
copy runs the walk too (it carries the usage its leaves must take), but a defect INSIDE the copy is reported where the
description is written — a template by this walk, a SAME AS source as the storage entry it is — so a declaration referenced
twice draws one diagnostic naming the declaration, not one per reference naming the subject
(`AnsweredByTypeDeclaration`; the screens are muted through `EditionContext.Muted`, which drops the report and keeps the
application). A fact whose clause came from OUTSIDE the copy (a group the subject is subordinate to, whose clause
implied the subject's GROUP-USAGE: `GroupUsagePairIsTheDeclarations`) is a fact of its
placement and the copy still reports it, and "not strongly typed" (§2023:13.18.29.3 SR1) is the composed subject's alone — a
TYPEDEF STRONG template is no typed item (§2023:8.5.3.1).
⛔ **The copies run BEFORE this pass, so they ask the ENTRY, not the completed form.** `DataItem.IsGroup` means "no PICTURE";
entry bind answers a picture-less usage with a profile before the subordinates are parsed, so `01 G USAGE BINARY-LONG.
05 A. 05 B.` is not an `IsGroup` until this pass sheds the profile. `ExpandTemplate`, `ExpandType` and `ExpandSameAsEntry`
ask `DataItem.HasSubordinates`: asking `IsGroup` would make a
SAME AS subject of such a group ONE elementary item a quarter of its source's size (a silent wrong answer). The same copies read the ANCESTORS of what they copy, and a picture-less leaf has none to
rewrite: `01 G USAGE BINARY-LONG. 05 E. 01 S SAME AS E.` is legal (§2023:13.18.49.3 SR7: E is elementary, so SR7 asks
`!HasSubordinates`, never `IsElementary`), and S takes G's usage by §2023:13.18.49.4 GR3 together with the profile entry bind
synthesized for G and its deferred NATIONAL / BIT mark (`PictureAsWrittenOf`, as the usage walk hands E them). The group
kind of that ancestor is asked of `ItemCategory.GroupKindsOf`, which answers from `DataItem.IsGroupEntry` (subordinates and
no PICTURE the program wrote), the same answer as `IsGroup` once this pass has run). A copy of a template this pass already completed (a contained program's TYPE clause over its
container's GLOBAL declaration, whose bind finished first) arrives with the profile already on its picture-less leaves
(`PicIsUsageSynthesized`), and the elementary arm leaves such an item alone.

#### 2.7.2 `CheckSignClauses` — ISO §2023:13.18.52.3 SR1/SR2, the SIGN clause's subject

SR1 admits a SIGN clause only on "a numeric data or screen description entry whose picture character-string
contains the symbol 'S'", "a numeric report group description entry whose picture character-string contains the
symbol 'S'", or "an alphanumeric group item, national group item, or strongly-typed group item"; SR2 requires "the
usage of an elementary item for which the SIGN clause is specified" to be display or national. **ONE
elementary-subject test** (`ClauseSubjectRules.SignClauseElementaryDefect`) is read by both entry kinds; the group bullet
reads the one group-kind classifier (`ItemCategory.GroupKindsOf`, so a `GROUP-USAGE BIT` group — declared or
inherited by §2023:13.16.4 GR1 — and a variable-length group are refused). The data-description arm is a POST-FOREST
pass after `UsageInheritancePass` (group-ness, the group kind and an inherited usage are all settled there) and
before `InheritSignClauses` (a refused clause is cleared and must not shed onto subordinates). ⛔ **Its subject is
the entry that WROTE the clause** (`DataItem.Writes(DataClauseKind.Sign)`), because `DataItem.OwnSign` is
also written by the TYPE copy (§2023:13.18.57.4 GR1) and the SAME AS ancestor transform (§2023:13.18.49.4 GR5); screening
those would report a template once per reference site and refuse a SAME AS of an alphanumeric item under a signed
group. The report arm screens the printable item where its picture is analyzed (`BindReportEntry`). The
§2023:13.16.3 SR19 LOCALE screen is a different rule.

#### 2.7a `SynthesizeImpliedPictures` — ISO §2023:13.16.3 SR9, the VALUE-implied PICTURE

⛔ **SR9 is APPLIED, never excused.** The rule says the PICTURE clause *may be omitted* when the data-item format
of the VALUE clause supplies a non-zero-length alphanumeric, boolean or national literal, and that a clause is
then *implied* — `X(length)` / `1(length)` / `N(length)`. So the compiler's obligation is to SYNTHESIZE that
clause, and the entry then stops being picture-less; the §2023:13.16.3 SR8 guard downstream is left with exactly SR8's
own population and needs no carve-out. (A carve-out for the figurative spellings would both
mis-derive `ALL literal-1`'s length — a silent wrong answer — and admit `ALL ""`, which SR9
excludes by name.)

**The design is one sentence: build the string the rule spells out, then go through the SAME door a written
clause goes through.** `PictureAnalyzer.Analyze` is called with the entry's OWN usage and SIGN clause and
`explicitUsage = "this entry wrote a USAGE clause"` — argument for argument what `BindEntry` passes — so from
that moment the item is indistinguishable from one whose source wrote `PICTURE X(n)`. §2023:13.18.60.4 GR1
inheritance, the §2023:13.18.60.3 SR3/SR5/SR12/SR20 screens, SIGN inheritance, the VALUE initializer and the emitter
all reach it through their existing single sites, each firing ONCE. The standard licenses this reading directly:
§2023:13.18.60.3 SR13a and SR20 are both written over the "explicit or **implicit** picture character-string".

**The two derivations it owns, and where they come from.**

| question | rule | answer |
|---|---|---|
| which arm | §2023:13.16.3 SR9 a/b/c | the literal's CLASS — `CobolLiteral.ClassOf`, the one §2023:8.3.3.2/§2023:8.3.3.4/§2023:8.3.3.5 table |
| what length | §2023:13.16.3 SR9, "as specified in 8.3.3" | `CobolLiteral.Decode(…).Length`, i.e. the literal's CHARACTERS (2 hex digits per alphanumeric character, 4 per national, 4 boolean characters per hex digit) |
| a figurative constant's length | §2023:8.3.3.6.4 GR3 b/c | ONE character, except `ALL literal-1`, which takes literal-1's length |
| a figurative constant's class | §2023:8.3.3.6.4 GR1, GR4 | national in a national context, boolean for the ZERO format in a bit context, else alphanumeric |

The figurative admission itself is the kb/Work PB828 adjudication, ratified in that note: §2023:8.3.3.1 makes a
figurative constant a literal and §2023:8.3.3.6 is a subclause OF §2023:8.3.3, so SR9's length reference resolves for it.

**Forest and idempotence.** The pass walks `CompositionForest()`, because SR9's subject is the entry AS COMPOSED:
a TYPEDEF template's own entry needs the implied clause (the SR8 guard reports over it) and so does the `TYPE`
clone (the emitter lays that one out). The edition gate fires once per SOURCE entry (`TypeAnchor is null`), and
an item that already has a `Pic` is skipped, so a forest that yields one item twice cannot double-report.

**Edition.** COBOL-85 had no such grant, so the construct row `value-implied-picture-2002` rejects below 2002
through the canonical `ConstructRegistry.Check` funnel (COBOL0900). SR9's boolean and national arms are gated
a second time and independently by `boolean-data-2002` / `national-data-2002`, the literal forms themselves being
2002 additions.

**The class→symbol table.** `ImpliedPictureTests.Sr9_ImpliedPictureText_MatchesTheStandardsThreeArms` re-reads SR9 a/b/c out of
`specs/ISO_COBOL_2023.md` on every run and asserts the class→symbol table, because a wrong symbol moves the synthesis and every behavioural expectation
together, so the standard's own sentence is the only independent oracle.
- `NumProfile` (runtime) stays the runtime projection of `PicInfo`. Binding does not build the runtime value struct: it
  states the profile as values (`PicInfo.ProfileValues`, each member's name and value), and the lowering builds the
  `NumProfile` initializer as one emit-tree node (`NumProfileTree.Of`), naming the runtime type and its members through the
  generated `RuntimeRefs` catalogue, so a `NumProfile` member rename breaks the Lowering build, not the generated compile.
  - **Where the boundary runs.** It separates BUILDING a runtime value struct (forbidden in Binding) from NAMING a runtime
    ENUM, which Binding does: `CobolEdit.EditRule` on `EditingRules`, and `PicInfo.ByteForm` / `PicInfo.Truncation`
    return `NumericByteForm` / `NumericTruncation`. Typing them makes a renamed member a compile error in one file.

### 2.8 Value-literal decoding

**Every** VALUE and figurative literal is recognized and decoded by ONE class, `CobolLiteral`
(`src/WiseOwl.Cobol.Frontend/Common/CobolLiteral.cs`: `Decode`, `ClassOf`, `AllLiteralText`), which the binder and the lowering both
reference: the one string-literal boundary, for the quotation-mark and the apostrophe delimiter alike.
