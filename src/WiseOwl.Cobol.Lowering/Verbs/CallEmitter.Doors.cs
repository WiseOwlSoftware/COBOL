// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Verbs;

using static WiseOwl.Cobol.Lowering.Emit.EmitText;

/// <summary>The TEXT TWINS of the activation's rules (a door, DESIGN-emit-tree.md section 4): the boundary image and its write-back, the argument area, the presence
/// test and the figurative fill as C# text, for the callers not yet converted (the INVOKE lane, Report Writer, the activated element's formals, the module registrar);
/// each says the same rule as its node form in <c>CallArgumentNodes.cs</c>. Also the GOBACK, EXIT PROGRAM and RAISING forms <see cref="TerminationNodes"/> refuses,
/// which stay text until the Termination family builds them.</summary>
internal sealed partial class CallEmitter
{
    internal static string CallBool(bool b) => b ? "true" : "false";

    /// <summary>The emitted <c>NumProfile</c> storage of <paramref name="item"/>'s description states across the boundary,
    /// or null — the rule of <see cref="BoundaryProfile(Place, SignEncoding)"/>, for storage that is no place's: the .NET
    /// host entry's detached storage of a formal's description (<c>HostEntryEmitter</c>; DESIGN-external-repository
    /// §2023:4.3).</summary>
    internal static string? BoundaryProfile(DataItem? item, SignEncoding signEncoding) =>
        BoundaryProfileNode(item, signEncoding) is { } profile ? EmitHole.Text(profile) : null;

    /// <summary>The emitted §2023:8.5.1.12 ATOMS of a group place that has a table or a variable-length member
    /// (<c>CobolArg.Atoms</c>), or null when it has neither (its one §2023:8.5.1.12 fact is then its length,
    /// which the runtime reads off the carrier). A reference-modified view is character storage, never a group.</summary>
    internal static string? BoundaryAtoms(Place p, GroupAtomTable table) =>
        // A redefinition or cell VIEW of a group is that group's storage and states its atoms like any other (the
        // group a CALL claims onto a cell is one); a reference-modified one denotes no item.
        // A bit / national group crosses as its ELEMENTARY value, which has no image layout.
        p.DescribedItem is { IsAsIfElementary: false } item
        && VariableLengthCompatibility.GroupAtoms(item) is { } atoms
        && VariableLengthCompatibility.HasTableOrVariable(atoms)
            ? table.Ref(atoms)
            : null;

    /// <summary>⛔ THE STORAGE AREA OF A BY REFERENCE ARGUMENT — the C# expression of the cell area it
    /// occupies, or null when its storage is not a cell. ISO §2023:14.2.3 GR8: "If the argument is passed by reference,
    /// the activated runtime element operates as if the formal parameter occupies the same storage area as the argument."
    /// An argument whose class lives in a <c>StorageCell</c> — a group a CALL claims (<c>PtrBindBasedAndAddressablesPass</c>),
    /// an EXTERNAL, BASED or ADDRESS-OF-taken record, an area formal passed on — states the cell and the offset it begins
    /// at, the same pair <c>ADDRESS OF</c> renders (<c>PtrEmitter.AddressOfText</c>), and an area formal is laid over
    /// exactly those positions. A reference-modified operand is "a subset of the data item referenced by identifier-1" (§2023:8.4.3.3.4 GR5) beginning at its leftmost-position — the inner
    /// view's offset displaced by the checked zero-based start, as ADDRESS OF displaces it. A CALL states it as the
    /// <c>CobolArg</c>'s <c>Area</c> (<see cref="AreaArgument"/>) and an INVOKE passes it as the method formal's area
    /// parameter; a whole formal of the current source element answers through <see cref="ArgumentArea"/>.</summary>
    internal static string? AreaOf(Place p, GroupAtomTable table)
    {
        string? start = null, extent = null;
        if (p is RefModPlace rm)
        {
            if (rm.Inner is not RedefViewPlace) return null;
            // ⛔ A SLICE WHOSE LENGTH IS A RUN-TIME VALUE STATES ITS EVALUATED EXTENT (docs/CONFORMANCE.md D-RM1 a)). §2023:14.8.2.2 SR1 was proved on its MAXIMUM extent, so the evaluated slice
            // can be shorter than a group formal, and a formal laid over identifier-1 would then read and write the
            // positions past the slice. The area still states the slice (GR8 — every slice at least as long as the formal
            // is shared storage, so a second argument over the same positions sees the formal's stores), and its extent
            // lets the boundary (CobolArgAdapt.Area) give a SHORTER slice a fresh copy instead: the slice padded to the
            // formal's width, written back through the slice's own receiving store, truncated to it. A slice that states
            // no area at all broke GR8 for every run-time-length argument on the CALL and the INVOKE lanes alike.
            if (rm.StaticLength(rm.StaticInnerPositions) is null) extent = PlaceRenderer.SliceLength(rm);
            start = PositionRenderer.Render(rm.Start);
            p = rm.Inner;
        }
        // A bit item's positions are bits and a national one's two bytes each, so only an identity-coded view's start is
        // a character offset a reference-modified slice can be displaced by.
        if (FullAllocation(p) is not RedefViewPlace { Cell: { } cell } view
            || start is not null && view.Coding is not null) return null;
        // ⛔ A BIT ITEM HAS AN AREA TOO: its window is stated in BIT positions of the cell
        // (BitWindow.Offset, absolute in the cell), and §2023:14.9.4.3 SR6 — "identifier-2 shall be described such that
        // it is aligned on a byte boundary" — makes a BY REFERENCE bit item's first bit a whole number of characters
        // into the cell, so its area begins at that bit offset over the bits a character holds. The activated element's
        // bit-group area formal windows its bits at BitsPerCharacter × the area's offset (PlaceRenderer), the same unit.
        string at = view.Bit is { } bit
            ? $"({PositionRenderer.Render(bit.Offset)}) / {BitLayout.BitsPerCharacter}"
            : PositionRenderer.Render(view.Offset);
        string offset = start is null ? at : $"({at}) + ({start}) - 1";
        // ⛔ A VARIABLE-LENGTH GROUP'S AREA ALSO BEGINS AT A COMPONENT: its dynamic-length items and
        // dynamic-capacity tables are slots of the cell numbered from the group's first component ordinal
        // (VarGroupWindow.DynBase), so the area states that ordinal and the group's §2023:8.5.1.12 atoms, and a formal of the
        // same storage numbers its own components from there (CobolArgAdapt.Area). A group whose atoms cannot be stated
        // (one the binder already refused; a USAGE BIT run is one fixed atom) states no area: no
        // description could be shown to share its storage, so the formal holds a copy.
        if (view.Coding is VarGroupWindow g)
            return view.DescribedItem is { } group && VariableLengthCompatibility.GroupAtoms(group) is { } atoms
                ? RuntimeApi.ArgArea(PlaceRenderer.RenderPath(cell, AccessDir.Sending), offset, PositionRenderer.Render(g.DynBase), table.Ref(atoms))
                : null;
        return RuntimeApi.ArgArea(PlaceRenderer.RenderPath(cell, AccessDir.Sending), offset, extent: extent);
    }

    /// <summary>The area expression of a BY REFERENCE argument for any activation lane: a whole formal of the current
    /// source element passes on the area it occupies (<c>ElementEmissionScope.WholeFormalArea</c>), any other operand its own
    /// cell area (<see cref="AreaOf"/>); "null" when it has none.</summary>
    internal string ArgumentArea(Place p) => ctx.Element.WholeFormalArea(p) ?? AreaOf(p, ctx.Atoms) ?? "null";

    /// <summary>⛔ THE RECORD OF A KNOWN FORMAL FILLED FROM A BOOLEAN VALUE — the C# string
    /// expression a BY CONTENT boolean-expression-1 or boolean literal-2 (<paramref name="value"/>) crosses as into
    /// <paramref name="formal"/>, for the CALL and function lanes (<see cref="ArgCarrierText"/>) and the INVOKE lane alike.
    /// <para>⛔ ANY LENGTH IS TESTED FIRST, AND THE ORDER IS THE WHOLE POINT. §2023:13.18.2.3 SR1 admits the picture symbol '1'
    /// as well as 'N' and 'X', so a category-BOOLEAN formal can carry ANY LENGTH — and §2023:13.18.2.4 GR1b then makes n "the
    /// length of the corresponding argument", not the one symbol its PICTURE spells (measured: `01 AL PIC 1 ANY LENGTH`
    /// received B"1000" as B"1" while the category test came first). Otherwise §2023:14.8.2.3.3 rule 2d makes the crossing a MOVE
    /// with the argument as its sending operand, so the value is that MOVE's sender (<see cref="BoundBoolOperand"/>, at
    /// §2023:8.8.2 GR10's width) and the record is the MOVE's own (<see cref="MovedRecordBuilder.RecordValue"/>): the one receiving
    /// store of every category — a BOOLEAN receiver pads and truncates in boolean ZEROS (§2023:14.6.8.6), an ALPHANUMERIC or
    /// NATIONAL one in spaces with the boolean characters moved as-is (§2023:14.9.25.4 GR6a — "If the sending item is of class
    /// boolean, its boolean value shall be moved"), an alphanumeric-edited or national-edited one EDITS them (GR6 —
    /// `B"10"` into PIC XBX is "1 0"), and a JUSTIFIED one right-justifies — and a plain GROUP formal takes the characters
    /// as §2023:14.9.25.4 GR4's group move does, an alphanumeric copy to the group's image width, space-filled.
    /// There is no second store of a boolean beside the MOVE's (a hand-written one would skip the editing).
    /// A NUMERIC formal never reaches here: §2023:14.8.2.3.3 rule 2 a) refuses a boolean sender at bind (COBOL0828).</para></summary>
    internal string BooleanArgumentRecord(BoundBoolExpr value, DataItem formal)
    {
        var sender = new BoundBoolOperand(value, AtItemWidth: true);
        if (formal.IsAnyLength) return OperandText.AsString(sender, num);
        if (formal.IsPlainGroup)
            return RuntimeApi.StrStore(OperandText.AsString(sender, num), $"{BoundaryImageWidth(formal)}");
        return IsMovedFormal(formal)
            ? records.RecordValue(sender, formal)
            : throw new InvalidOperationException(
                $"CallEmitter.BooleanArgumentRecord: a BY CONTENT boolean argument reached formal '{formal.CobolName}', which no MOVE fills (bind refuses it)");
    }

    /// <summary>⛔ THE ONE VALUE OF A FIGURATIVE-CONSTANT / ALL-LITERAL ARGUMENT — the C#
    /// string expression every activation that knows its formal crosses: the Format-2 CALL and the user-defined
    /// function (<see cref="ArgText"/>) and the INVOKE (<c>OoEmitter</c>'s content-fill arm).
    /// <para>The rule is §2023:14.2.3 GR9's second branch: for "a program and the NESTED phrase", a prototyped program, "a
    /// method" or "a function", the allocated record is "a data item with the same description and the same number
    /// of bytes as the formal parameter, where the maximum length is used if the formal parameter is described as a
    /// variable-occurrence data item", and the argument is moved into it by "a MOVE statement" unless the formal is
    /// numeric (then "a COMPUTE statement"). A figurative constant moved to "a fixed-length data item" is "repeated
    /// character by character" to that item's character positions and truncated from the right (§2023:8.3.3.6.4 GR2) —
    /// so the value that crosses is the fill at the RECORD's width (<see cref="FigurativeFillWidth"/>), in the
    /// formal's own category for HIGH-/LOW-VALUE (a national formal reads the national sequence, §2023:8.3.3.6.4 GR1).
    /// Where no fixed width exists — no formal known (GR9's FIRST branch, whose record is "of the same length as the
    /// argument"), a numeric formal (the COMPUTE reads the value), an ANY LENGTH formal (whose record takes "the
    /// same … length as the argument") or a dynamic-length one (not a fixed-length item) — the figurative's length
    /// is the one §2023:8.3.3.6.4 GR3 b)/c) gives it: one character, or one occurrence of literal-1.</para>
    /// <para>The width is stated for a GROUP formal as well as an ELEMENTARY one: otherwise a GROUP formal would receive one
    /// occurrence that the callee space-pads (<c>CALL … AS NESTED USING BY CONTENT ALL "*"</c> into
    /// <c>01 G. 05 A PIC X(2). 05 B PIC X(2).</c> would display <c>*   </c>), and the INVOKE lane needs the same arm.</para></summary>
    internal static string FigurativeArgumentImage(BoundOperand fill, DataItem? formal, DataBindResult data)
    {
        int? width = FigurativeFillWidth(formal);
        return fill switch
        {
            // §2023:8.3.3.6.4 GR2's repetition is the ONE runtime rule EmitText.RepeatToWidth folds.
            BoundAllLiteral all => CsLiteral(width is { } w ? RepeatToWidth(all.Literal, w) : all.Literal),
            BoundFigurative fig =>
                $"new string({FigurativeLiterals.Literal(formal is null ? MoveClassifier.FillFor(fig, PicCategory.Alphanumeric) : MoveClassifier.FillFor(fig, formal))}, {width ?? 1})",
            _ => throw new ArgumentException(
                $"{fill.GetType().Name} is not a figurative constant or ALL literal", nameof(fill)),
        };
    }

    /// <summary>⛔ THE ONE RENDERING OF THE PRESENCE FACT (§2023:8.8.4.8.4 GR1): a C# boolean that is
    /// true when the formal's argument was omitted. The program arm tests its null carrier; the method arm reads
    /// its presence parameter. The §2023:8.8.4.8 condition, the CALL forward and the INVOKE forward all render it
    /// here, so no consumer spells either arm itself.</summary>
    public static string OmittedTest(OmittedProbe probe) => probe switch
    {
        OmittedProbe.Carrier c => $"{c.CarrierField}.IsNull",
        OmittedProbe.MethodFlag m => m.FlagParam,
    };

    /// <summary>The object reference <paramref name="value"/> of <paramref name="source"/> as a value of the crossing type
    /// <paramref name="crossing"/>: an item typed by a C# interface (an interface-name, or a class referenced through its class
    /// interface, <see cref="ObjectRefDescriptor.IsClrInterface"/>) converts to the universal type only explicitly (CS0266), though
    /// every object it references is one (§2023:3.175: a universal object reference "is not restricted to a specific class or interface").</summary>
    internal static string ObjectReferenceAs(DataItem source, string crossing, string value) =>
        crossing == ObjectRefDescriptor.UniversalClrName + "?" && source.Pic?.ObjectRef is { IsClrInterface: true } ? $"({crossing}){value}" : value;

    /// <summary>The string image a place contributes ACROSS THE CALL BOUNDARY. An occurs-depending group reads
    /// its FULL maximum-allocation image here, never the ODO window: BY REFERENCE "operates as if the [formal]
    /// occupies the same storage area as the argument" (ISO §2023:14.2.3 GR8 — the STORAGE is the maximum allocation)
    /// and a BY CONTENT copy is of the whole record (GR9); the current-extent window of §2023:13.18.38.4 GR8 is a
    /// SENDING-OPERAND rule for MOVE/compare/INSPECT, not a storage-aliasing rule (IC207A: CALL … USING TABLE-01
    /// with DN3=3 must still carry all 15 character positions in, and carry the callee's full table back out).
    /// Every call site of this helper (the BY REFERENCE carrier, BY CONTENT snapshot, callee copy-out, and
    /// RETURNING delivery) is such a boundary.
    /// <para>⛔ A GROUP CROSSES AS ITS STORAGE IMAGE, NOT AS ITS OPERAND VALUE (`01 G GROUP-USAGE BIT. 05 B1 PIC 1(4). 05 B2 PIC 1(4).` holding 11001010 and
    /// passed BY REFERENCE would otherwise arrive in the callee as 00110001 and come home as 00110000). §2023:14.2.3 GR8 makes the
    /// formal occupy "the same storage area as the argument", so the carrier is the group's character IMAGE —
    /// the exact inverse of the write half's <c>FromImage</c>. Routing through <c>OperandText.FieldImage</c>
    /// instead would deliver a BIT group's OPERAND value (§2023:13.18.29.4 GR1b's m boolean positions, <c>AsBits</c>)
    /// into a <c>FromImage</c> that reads ceil(m/8) PACKED characters — two alphabets, one carrier, silent
    /// argument corruption on legal source that §2023:14.9.4.3 SR6 explicitly admits ("If the BY REFERENCE phrase is
    /// specified or implied for an identifier-2 that is a bit data item, identifier-2 shall be described such
    /// that it is aligned on a byte boundary …", which a level-01 bit group satisfies by construction).
    /// <c>PlaceRenderer.GroupImage</c> is THE ONE reader and already owns all four arms — the Tier-B window, the
    /// <c>OdoGroupPlace</c> unwrap to the FULL allocation, the capability guard and the struct image — so this
    /// is now the exact mirror of <see cref="CallStringWrite"/>'s group arm, arm for arm.</para></summary>
    internal static string CallStringRead(Place p) =>
        // ⛔ A REFERENCE-MODIFIED OPERAND IS AN ELEMENTARY ALPHANUMERIC ITEM OVER THE SLICE (§2023:8.4.3.3.4 GR6),
        // whatever the inner item is — it must NOT take the group arm below. Its own substrate wrap
        // (GroupImagePlace / BitImagePlace / NumericImagePlace) is already inside the RefModPlace, so
        // `PlaceRenderer.Read` gives the slice and `PlaceRenderer.Write` splices it back: an exact pair. This
        // arm is stated FIRST and explicitly on BOTH halves because the alternative is invisible — widening the
        // read half's group test to `p.Item.IsGroup` (RefModPlace.Item forwards to the INNER item, so a
        // ref-modded group answers true) rendered `CobolStr.RefMod(G.AsImage(),1,3).AsImage()`, a backend
        // CS1061 on `string`, and the write half had been emitting the `.FromImage(` half of exactly that pair
        // since before this change (measured at cefa0e12: `CALL "S" USING G(1:3)` = one CS1061; with the group
        // test widened, two).
        p is RefModPlace ? OperandText.FieldImage(p)
        // ⛔ A BIT / NATIONAL GROUP CROSSES AS THE ELEMENTARY ITEM IT IS TREATED AS. §2023:14.8.2.1 /
        // §2023:14.8.3.1 NOTE: "A bit group or national group is treated as an elementary item", and §2023:14.8.2.3.2
        // "Additionally" b)/c) and §2023:14.8.3.3 "Additionally" 2)/3) pair it with an elementary bit / national item of
        // the same position count — so both ends of every such crossing must speak the ELEMENTARY alphabet, the
        // m boolean or m national positions of its §2023:13.18.29.4 GR1b/GR2b as-if picture. Its storage image speaks
        // another (ceil(m/8) packed characters; two bytes per national position), and while the comparator
        // refused every group ⇄ elementary pairing that difference was invisible; admitting the pairing on the
        // image made `CALL … RETURNING GN` deliver "ABCDE" as NUL-interleaved bytes. The FULL allocation, like
        // every boundary read here (§2023:14.2.3 GR8), so an occurs-depending wrapper is unwrapped.
        : IsAsIfGroupCrossing(p) ? PlaceRenderer.SendingGroupValue(FullAllocation(p))
        : p.Item.IsGroup
            ? PlaceRenderer.GroupImage(p)   // the FULL image (GR8 is a sending-operand rule, not a boundary one) — window or struct
        // ⛔ AN IMAGE-CARRIED NUMERIC LEAF CROSSES AS ITS STORAGE BYTES, for the same reason the
        // group arm above does: §2023:14.2.3 GR8 — "the activated runtime element operates as if the formal parameter
        // occupies the same storage area as the argument" — and GR9's first branch moves the argument "without
        // conversion". The window already HOLDS those bytes (zoned digits, radix-2, BCD, IEEE), so the read is the
        // window itself. It is not `OperandText.FieldImage` — the OPERAND (DISPLAY) text — because the other
        // half of the same channel, `CobolArgAdapt.Text`'s native-cell arm, delivers the STORAGE image: one carrier,
        // two alphabets would make `PIC S9(5) COMP-3` −42 reach a redefined COMP-3 formal as
        // bytes 00 00 0C and come home as garbage. The predicate is exactly the one the write half keys on.
        : IsImageCarriedNumeric(p)
            ? PlaceRenderer.Read(p)
            : OperandText.FieldImage(p);

    /// <summary>⛔ THE BY CONTENT READ of a character-image argument — <see cref="CallStringRead"/>, except that an
    /// OCCURS DEPENDING group sends only its current extent. ISO §2023:14.8.2.2 states the two lengths apart: "For an
    /// argument or formal parameter that is described as an occurs-depending group item passed by reference, the
    /// maximum length is used. For an occurs-depending group item passed by content, the length of the argument
    /// is determined by the rules of the OCCURS clause for a sending data item" — §2023:13.18.38.4 GR8's current-count
    /// part, which <see cref="PlaceRenderer.SendingGroupImage"/> owns. Both the CALL and the INVOKE BY CONTENT
    /// arms read through here (`CALL … USING BY CONTENT OG` with the ODO count
    /// at 2 of 5 delivers two occurrences, not all five).</summary>
    internal static string CallContentRead(Place p) =>
        // SendingGroupValue is the ONE sending dispatch: an alphanumeric group's current-extent image, a bit /
        // national group's current-extent boolean / national positions (the elementary alphabet).
        p is OdoGroupPlace ? PlaceRenderer.SendingGroupValue(p, "CALL BY CONTENT argument") : CallStringRead(p);

    /// <summary>⛔ A BOUNDARY COPY of a character image into its storage — the write half of a BY REFERENCE argument's view
    /// (<see cref="RefCarrier"/>, the typed INVOKE's argument store, the universal box's copy-out) and a formal's copy-in:
    /// <see cref="CallStringWrite"/>, except that a GROUP of a cell-backed class takes the image as the copy it is, which
    /// records no receiving reference (<see cref="PlaceRenderer.WriteGroupCopy"/>). The test is on the
    /// group's FULL allocation, the storage <see cref="CallStringWrite"/> itself stores into, so every group arm of it is
    /// covered: a plain group, an occurs-depending group (its <c>OdoGroupPlace</c> wrapper), and a bit
    /// or national group crossing as its elementary value (the as-if arm, whose store is the same view's coded write). A
    /// group's write half is a whole-image copy at the activated element's return, whichever occurrences it stored into, so
    /// recording it would make every occurrence a receiving reference; an ELEMENTARY or reference-modified argument's view
    /// is written per store, so its write half IS the activated element's receiving reference and keeps recording.</summary>
    internal static string BoundaryCopyWrite(Place p, string value) =>
        p.Item.IsGroup && FullAllocation(p) is RedefViewPlace v
            ? PlaceRenderer.WriteGroupCopy(v, value)
            : CallStringWrite(p, value);

    internal static string CallStringWrite(Place p, string value) =>
        // The boundary WRITE half of the §2023:14.2.3 GR8/GR9 full-allocation rule above: a group (including an
        // occurs-depending group — OdoGroupPlace.Write delegates to the full-width struct) distributes the whole
        // image through FromImage, never the GR8a current-extent splice.
        // ⛔ NO `&& p.Item.IsImageCapable` HERE — THE ONE WRITER OWNS THE GUARD (a second copy of it here
        // would be a two-arm dispatch). A capability test in this arm would let an
        // imageless group FALL THROUGH to the raw `PlaceRenderer.Write(p, value)` at the bottom, which
        // for a group MemberPlace renders `_G = <string>;` — a backend CS0029 (measured: a sub-program whose
        // `PROCEDURE DIVISION USING G` names a group with a USAGE POINTER leaf, compiled ALONE, so the
        // caller-side ArgText screen above gives it no cover). Its READ twin `CallStringRead` stages
        // the Tier-C loud through `OperandText.FieldImage`, so the two are kept in lockstep. Routing EVERY non-RedefViewPlace group to
        // `WriteFullGroupImage` makes the lockstep a STRUCTURAL fact — `WriteGroupImage`'s own arm order stages
        // the same loud — instead of something a drift test has to assert. All FIVE live callers inherit it with
        // no edit: ProgramEmitter's callee formal copy-in (ProgramEmitter.cs), the CALL BY REFERENCE cell
        // (CallEmitter.cs), the two INVOKE argument write-backs (OoEmitter.cs — the BY REFERENCE copy-out and
        // the RETURNING delivery), and ReportWriterEmitter's `CONTROL IS <group>` restore.
        // The RECEIVING twin of CallStringRead's first arm: a ref-modded operand splices its slice back
        // (§2023:8.4.3.3.4 GR6 — an elementary alphanumeric item over the slice), and takes NEITHER the group image
        // store NOR the numeric decode/re-encode below, whose predicates both read through to the INNER item.
        p is RefModPlace ? PlaceRenderer.Write(p, value)
        // The receiving twin of CallStringRead's bit / national group arm: the ONE as-if writer
        // (PlaceRenderer.Write's as-if arm — FromBits / FromNat) distributes the elementary value to the subordinates.
        : IsAsIfGroupCrossing(p) ? PlaceRenderer.Write(FullAllocation(p), value)
        : p.Item.IsGroup && p is not RedefViewPlace
            ? PlaceRenderer.WriteFullGroupImage(p, value, "CALL boundary copy")   // the FULL image — an ODO wrapper is unwrapped
        // ⛔ AN IMAGE-CARRIED NUMERIC LEAF: the boundary text IS its storage image, of EVERY byte form (the mirror
        // of CallStringRead's arm). §2023:14.6.5 delivers "the content of the data item" and
        // §2023:14.2.3 GR8: a BY REFERENCE formal "occupies the same storage area as the argument" — content in,
        // content out — so the text is stored as it stands, fitted to the item's character positions: no decode,
        // and so no value conversion to lose content that is not a valid representation (a RETURNING item
        // holding spaces would come home as 000). One arm serves every form: a zoned arm that stores the
        // text beside a BINARY/PACKED one that decodes it as DISPLAY digits and re-encodes it would be right
        // only while the channel carries operand text, and wrong for every native argument, whose adapter
        // delivers the storage image. A float leaf takes this arm rather than the raw write below.
        : IsImageCarriedNumeric(p)
            ? PlaceRenderer.Write(p, RuntimeApi.StrStore(value, $"{p.Item.ImageWidth}"))
            : PlaceRenderer.Write(p, value);

    /// <summary>Emit GOBACK (ISO §2023:14.9.18): move the RETURNING source into the header RETURNING item (GR2 — the
    /// activation result), stage a RAISING exception condition for the activator (the EC model — picked up at
    /// the activating statement's pickup, and never raised when the activator emitted none), then return to
    /// THIS program's activation entry (<see cref="DispatchState.ReturnToActivator"/>: directly, or by <see cref="ProgramReturn"/>),
    /// returning control to the activator (called program) or ending the run unit (main program, GR3).</summary>
    public bool EmitGoback(BoundGoback g)
    {
        var w = ctx.Writer;
        if (TerminationNodes.TryGoback(ctx, dispatch, ec, g, out var before, out var after))
        {
            foreach (var node in before) w.Node(node);
            if (g.ReturningMove is { } returning) move.Emit(returning);
            foreach (var node in after) w.Node(node);
            return true;
        }
        // §2023:14.9.18.4 GR6 — "If a GOBACK statement is executed within the range of a declarative procedure whose
        // USE statement contains the GLOBAL phrase and that USE statement is specified in the same program as
        // the GOBACK statement, the EC-FLOW-GLOBAL-GOBACK exception condition is set to exist." This is the
        // RUN-TIME half of the rule pair whose syntax half (§2023:14.9.18.3 SR1) the binder refuses; GR6 governs
        // LEGAL source — a GOBACK in an ordinary paragraph a global declarative PERFORMs — so it cannot be
        // decided at bind time. The raise is FIRST: the condition exists when the statement is
        // executed, and with checking enabled and no applicable handler §2023:14.6.13.1.3 #7 terminates the run unit
        // before the return happens. With checking off the helper returns and the GOBACK proceeds.
        // ⛔ CHECKING-GATED at EMIT, like every other raise site: with the name not enabled at this statement the
        // condition is not raised at all (§2023:14.6.13.1.1) and a declarative-bearing program that never names it
        // keeps byte-identical generated source — which also keeps the raise out of an EC-FREE group, whose
        // generated file carries no ExceptionState using.
        if (ctx.Element.InGlobalDeclarativeRangeTest is { } inGlobalRange && ec.EnabledHere("EC-FLOW-GLOBAL-GOBACK"))
            w.Line($"if ({inGlobalRange}) {RuntimeApi.Access.ExceptionStateFlowGlobalGobackError}({CsLiteral(TerminationNodes.GlobalGobackDetail)});");
        // §2002:14.8.17.3 GR1/GR3: a GOBACK in a function, or in a program under a calling element, "operates as if
        // executing" the EXIT FUNCTION / EXIT PROGRAM statement, so it also sets EC-FLOW-GLOBAL-EXIT (§2002:14.8.13.3 GR2). A
        // GOBACK in a main program operates as STOP (GR2) and sets nothing; `__asCalled` is true in every function activation.
        EmitFlowGlobalExit(TerminationNodes.GobackAsExit, calledOnly: true);
        // The move was BOUND by CallBinder.BindGoback into the header's RETURNING item. A RETURNING
        // source with no such item has no move: the binder folded it into Status (the main-program exit status),
        // emitted below with the written status phrase.
        if (g.ReturningMove is { } rm)
            move.Emit(rm);
        if (g.Raising is { } r)
            // §2023:14.9.18.4 GR3 (the P13 review C3 fix): in a program NOT under the control of a calling runtime
            // element, GOBACK operates as STOP and "a RAISING phrase, if specified, is ignored" — so the staging
            // (including the checking-off fatal termination arm) is __asCalled-gated, exactly like EmitExitProgram.
            using (w.Block("if (__asCalled)   // §2023:14.9.18.4 GR1b/GR3 — a main-program GOBACK ignores RAISING"))
                EmitRaisingStage(r, "GOBACK");
        // GOBACK … WITH {NORMAL|ERROR} STATUS [value] (§2023:14.9.18.4 GR10): the status reaches the OS ONLY in a main
        // program (GR3 — a called-program GOBACK returns to the activator, GR2, so its status phrase is inert);
        // guard on __asCalled, the same activation flag EmitExitProgram uses.
        if (g.Status is { } st)
            w.Line($"if (!__asCalled) {RuntimeApi.SetExitStatus(num.ExitStatus(st))};   // §2023:14.9.18.4 GR3/GR10 — a main program passes the status");
        w.Line($"{dispatch.ReturnToActivator(inMethod: false)}   // return to the activator; in a main program ≡ STOP (ISO §2023:14.9.18.4 GR2/GR3)");
        return true;
    }

    /// <summary>The EC-FLOW-GLOBAL-EXIT raise (§2002:14.8.13.3 GR2, §2014:14.9.13.3 GR2): "If an EXIT statement is executed within the
    /// range of a declarative procedure whose USE statement contains the GLOBAL phrase and that USE statement is specified in the same
    /// function, method, or program as the function format, method format, or program format EXIT statement respectively, the
    /// EC-FLOW-GLOBAL-EXIT exception condition is set to exist." The ONE test of "within the range" is
    /// <see cref="ElementEmissionScope.InGlobalDeclarativeRangeTest"/>, the same as GOBACK's GR6. ⛔ CHECKING-GATED at EMIT: <see cref="EcEmitter.EnabledHere"/>
    /// is false from 2023, whose binder declares no such raise (<c>DialectBehavior.FlowGlobalExitIsNeverSet</c>), so a 2023 program
    /// keeps byte-identical generated source. <paramref name="calledOnly"/> is a GOBACK's own gate: it is an EXIT only when it returns
    /// to an activator (a function always does; a program does while <c>__asCalled</c>).</summary>
    private void EmitFlowGlobalExit(string statement, bool calledOnly)
    {
        if (ctx.Element.InGlobalDeclarativeRangeTest is not { } inGlobalRange || !ec.EnabledHere("EC-FLOW-GLOBAL-EXIT"))
            return;
        string called = calledOnly ? "__asCalled && " : "";
        ctx.Writer.Line($"if ({called}({inGlobalRange})) {RuntimeApi.Access.ExceptionStateFlowGlobalExitError}({CsLiteral(TerminationNodes.GlobalExitDetail(statement))});");
    }

    /// <summary>Emit EXIT PROGRAM [RAISING …] (ISO §2023:14.9.14 Format 2): GR2 — in a program NOT under the control
    /// of a calling runtime element the statement is CONTINUE and "no exception condition is raised even if the
    /// RAISING phrase is specified", so BOTH the staging and the return are <c>__asCalled</c>-gated; GR3 — in a
    /// called program it returns per the GOBACK rules, staging the RAISING condition for the activator.</summary>
    public void EmitExitProgram(BoundExitProgram ep)
    {
        var w = ctx.Writer;
        // §2002:14.8.13.3 GR2 / §2014:14.9.13.3 GR2: FIRST, like GOBACK's GR6 — the condition exists when the statement
        // is executed, before GR6's return. __asCalled-gated: in a program not under a calling runtime element GR5 treats the statement as
        // CONTINUE and "No exception condition is raised" (§2002:14.8.13.3 GR5, §2014:14.9.13.3 GR5), the more specific rule.
        if (TerminationNodes.TryExitProgram(ctx, dispatch, ec, debug, ep, out var nodes))
        {
            foreach (var node in nodes) w.Node(node);
            return;
        }
        EmitFlowGlobalExit(TerminationNodes.ExitProgram, calledOnly: true);
        if (ep.Raising is null)
        {
            using (w.Block("if (__asCalled)   // ISO §2023:14.9.14.4 GR2: CONTINUE in a non-called program; GR3: return in a called one"))
            {
                debug.LandBeforeTransfer();   // the return is the transfer: the enclosing statements' after-statement debugging sections run first
                w.Line(dispatch.ReturnToActivator(inMethod: false));
            }
            return;
        }
        using (w.Block("if (__asCalled)   // GR2 — a non-called program raises nothing, even with RAISING"))
        {
            debug.LandBeforeTransfer();
            EmitRaisingStage(ep.Raising, "EXIT PROGRAM");
            w.Line($"{dispatch.ReturnToActivator(inMethod: false)}   // return to the activator (ISO §2023:14.9.14.4 GR3)");
        }
    }

    /// <summary>Stage a <c>RAISING</c> phrase's exception condition for the ACTIVATOR (ISO §2023:14.9.18.4 GR1b) /
    /// §2023:14.9.14.4 GR3 — consumed by the activating statement's pickup; the staging names the activating
    /// ACTIVATION, so when that activator emitted no pickup nothing else can take it.
    /// Staging is UNCONDITIONAL and raises nothing here.
    /// <para>⛔ IT DOES NOT BRANCH ON A BIND-TIME <c>Enabled</c> FLAG: THAT FLAG IS THIS ELEMENT'S OWN
    /// <c>&gt;&gt;TURN</c> STATE. GR1 b) names one element and it is the other one: "an exception
    /// condition is raised in the activating runtime element if checking for that exception condition is enabled
    /// in the activating runtime element". A branch on it would make a declarative in an activator that enables the condition never
    /// run when the callee has it off, and one in an activator that DISABLES it run when the callee has it
    /// on — both directions occur inside a single compilation group, which §2023:7.3.25.4 GR6/GR8 allow
    /// because a TURN directive scopes to the statements that FOLLOW IT IN THE COMPILATION GROUP. The disabled +
    /// fatal arm would additionally terminate the run unit from inside the CALLEE citing §2023:14.6.13.1.3 #8; that rule's
    /// latitude governs a fatal condition that already EXISTS, and GR1 b) stops one coming into existence in an
    /// unchecked activator at all — the same misapplication <c>ProgramTable.ApplyPropagationDefault</c>
    /// avoids on the runtime side.</para></summary>
    public void EmitRaisingStage(BoundRaising r, string verb)
    {
        var w = ctx.Writer;
        if (r.ObjectSource is { } os)
        {
            // The exception-OBJECT leg (§2023:14.9.18.4 GR1b.2; the EC-OO wave): objects are not TURN-gated
            // (§2023:7.3.25 takes names only); the activator's §2023:14.6.13.1.5 rules decide.
            w.Line($"{RuntimeApi.Access.ExceptionStateSetPropagatingObject}({RuntimeApi.AsExceptionObject(PlaceRenderer.Read(os))});   // {verb} RAISING identifier-1 — staged for the activator");
            return;
        }
        if (r.IsLast)
        {
            // §2023:14.9.18.4 GR1b.3: the name is the run-unit last exception status (GR1b3b — a clear status stages
            // nothing), and GR1b3a substitutes EC-RAISING-NOT-SPECIFIED for a level-3 EC-USER condition the
            // containing element's PD-header RAISING phrase does not name. That list crosses to the RUNTIME
            // because only the runtime knows which name is being propagated; the membership test is written
            // ONCE, there, over the names themselves.
            string names = r.PdRaising is { Count: > 0 } pdr
                ? $"new[] {{ {string.Join(", ", pdr.Select(CsLiteral))} }}"
                : "null";
            string loc = r.WithLocation
                ? $", {CsLiteral(r.StatementName!)}, {CsLiteral(r.Location!)}"
                : "";
            // An OBJECT status is admitted only when the header's RAISING phrase names its class or an interface it
            // implements (§2023:14.6.13.1.5 item 1 — the one census, ElementEmissionScope.PdRaisingObjectCsTypes); otherwise the GOBACK
            // is "as if EXCEPTION EC-OO-EXCEPTION were specified".
            w.Line($"{RuntimeApi.Access.ExceptionStateSetPropagatingLast}({ec.ObjectApplicableTest($"{RuntimeApi.Access.ExceptionStateExceptionObject}")}, {names}{loc});"
                + "   // RAISING LAST EXCEPTION (§2023:14.9.18.4 GR1b.3.a — the PD-header RAISING list is GR1b3a's operand; §2023:14.6.13.1.5 item 1 for an object)");
            return;
        }
        // kb/Work R07: the §2023:15.32.3 RV2 / §2023:15.30.3 RV2 operands travel WITH the staged condition and are applied by
        // the activator-side raise, when THIS name's TURN said WITH LOCATION. §2023:7.3.25.4 GR7 keys them on the
        // directive governing the SOURCE STATEMENT ("all information necessary to identify a source statement …
        // is made available to the run unit"), and that statement is this GOBACK/EXIT — so the RAISING element's
        // own fold is the right one here even though the RAISE happens in the activator. Without LOCATION the
        // two-arg call stages null-null and the activator's Set falls back to ITS ambient statement context,
        // which is the §2023:14.6.13.1.3 #6 reading: the condition is raised as if by a RAISE at the end of the
        // activating statement.
        w.Line(r.WithLocation
            ? $"{RuntimeApi.Access.ExceptionStateSetPropagating}({CsLiteral(r.EcName!)}, {(r.Fatal ? "true" : "false")}, "
              + $"{CsLiteral(r.StatementName!)}, {CsLiteral(r.Location!)});   // staged for the activator (§2023:14.9.18.4 GR1b)"
            : $"{RuntimeApi.Access.ExceptionStateSetPropagating}({CsLiteral(r.EcName!)}, {(r.Fatal ? "true" : "false")});   // staged for the activator (§2023:14.9.18.4 GR1b)");
    }
}
