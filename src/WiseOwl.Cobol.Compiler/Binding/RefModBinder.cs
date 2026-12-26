// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime.Tree;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Expressions;
using WiseOwl.Cobol.Frontend.Parsing;

using WiseOwl.Cobol.Compiler.Binding.Model;


namespace WiseOwl.Cobol.Compiler.Binding;

using Core = CobolParserCore;

/// <summary>
/// ⛔ <b>REFERENCE MODIFICATION</b> (ISO §2023:8.4.3.3, DESIGN-architecture-review §8.3 (4)): "Reference modification
/// defines a unique data item by specifying an identifier, a leftmost position, and a length" (§2023:8.4.3.3.1). The rules a written
/// <c>(start:length)</c> is held to and the view it builds: the SR1 identifier exclusions (<see cref="RefModExclusion"/>), the SR3
/// count (<see cref="ScreenRefModCount"/>), the SR4 literal range screens (<see cref="LiteralRefModRangeViolation"/>,
/// <see cref="ScreenRefModLiterals"/>), reading the two positions (<see cref="ReadRefMod"/>, whose positions are bound by
/// <see cref="ReferenceResolver"/>'s subscript binder) and the GR5 view over the identifier's place (<see cref="RefModView"/>,
/// <see cref="RefModOf"/>, <see cref="ResolveItemRefMod"/>), plus the lexical read of what a data-division operand carries after
/// its base word (<see cref="ReadOperandSuffixes"/>).
/// </summary>
internal sealed class RefModBinder(ReferenceResolver refs, DataBinder data)
{
    /// <summary>⛔ §2023:8.4.3.3.3 SR3 — "Identifier-1 shall not be a reference-modification format identifier." The
    /// grammar cannot express it, so the written reference is COUNTED (<see cref="WrittenReference.RefModCount"/>, or the
    /// modifiers an inline invocation or a function result carries);
    /// ONE screen for every entry that reads a reference-modified identifier — <see cref="Resolve"/>,
    /// <see cref="ResolveForAddressOf"/>, a function result and an inline method invocation
    /// (<see cref="RefModOf"/>). <paramref name="writtenAt"/> is the node the report is keyed by. False having reported.</summary>
    internal bool ScreenRefModCount(int count, object writtenAt, string name)
    {
        if (count <= 1) return true;
        if (refs.ReportOnce(writtenAt))   // R30 purity: a probe never diagnoses
            data.Edition.Error(DiagnosticCatalog.RefModOfRefMod,
                $"'{name}' carries {count} reference modifications; a reference-modified item cannot itself "
                + $"be reference-modified ({data.Edition.Edition.CiteRule("§1985:IV.4.3.8.4.2", "§2023:8.4.3.3.3 SR3", "§2002:8.4.2.3.2 SR3", "§2014:8.4.2.3.2 SR3")}). Compose the positions into one modifier instead.");
        return false;
    }

    /// <summary>⛔ THE ONE ADMISSION OF A REFERENCE MODIFIER, from the written reference to the screened
    /// <see cref="RefModSpec"/> (the one admission <see cref="Resolve"/> and ADDRESS OF both read): §2023:8.4.3.3.3 SR1 — WHAT identifier-1 MAY BE (a bind-time rejection, COBOL1647, never
    /// a run-time NotImplemented nor a silent drop),
    /// the spec read off whichever carrier the lexer chose, and the LITERAL out-of-range screen (R60 —
    /// refused while checking is off, compiled with a warning while it is on, the run-time raise then
    /// being what the program asked for). <paramref name="described"/> is identifier-1's DESCRIPTION: the item its
    /// place stands for, not the name as written — for a no-THROUGH RENAMES alias that is data-name-2, whose
    /// attributes §2023:13.18.45.4 GR1 makes data-name-1's own. Null having reported, with the answer in
    /// <paramref name="refusal"/>.</summary>
    internal RefModSpec? ReadScreenedRefMod(WrittenReference reference, DataItem described,
        out RefResolution? refusal)
    {
        refusal = null;
        if (RefModExclusion(described, data.Edition.Edition) is { } why)
        {
            if (refs.ReportOnce(reference))   // R30 purity: a probe never diagnoses
                data.Edition.Error(DiagnosticCatalog.RefModIdentifierNotPermitted,
                    $"'{reference.Text}': reference modification of {why} is not permitted ({EditionInfo.Designated(RefModIdentifierRule(data.Edition.Edition))})");
            refusal = RefResolution.Refused(reference.Text);
            return null;
        }
        if (ReadRefMod(reference.RefModPart!, out bool deferred) is not { } spec)   // RefModCount > 0 ⇒ the first modifier is in hand
        {
            refusal = refs.SegmentFailure(reference.Text, deferred);   // a bound the materializer refused or deferred (§2023:8.4.3.3.3 SR4)
            // A REFUSED segment was reported by whoever refused it (the materializer, or ReadRefMod's omitted
            // leftmost-position), so the reference counts as diagnosed: a caller that asks (ADDRESS OF's binder) then
            // adds no second, misleading "mis-subscripted" error of its own.
            if (refusal.Outcome == RefOutcome.Reported) _ = refs.ReportOnce(reference);   // the report was made; only the ledger entry is taken
            return null;
        }
        if (!ScreenRefModLiterals(reference.Node, FixedPositionCount(described), spec, reference.Node.Start.Line, reference.Text))
        {
            refusal = RefResolution.Refused(reference.Text);
            return null;
        }
        return spec;
    }

    /// <summary>Reference-modify an ALREADY-RESOLVED place — §2023:8.4.3.1.4 GR1g)'s tail ("a reference modifier
    /// applies to the identifier on the left") over an identifier that is not a data-NAME reference. Its one
    /// caller today is the §2023:8.4.3.4 inline method invocation, whose §2023:8.4.3.4.4 GR1c temporary has no
    /// <c>dataReference</c> context of its own. It is a thin ENTRY, not a second reading: it runs the
    /// screens the syntactic path runs, in the same order — the §2023:8.4.3.3.3 SR3 count
    /// (<see cref="ScreenRefModCount"/>, over every modifier WRITTEN, so <c>obj :: "m" (1:5) (2:2)</c> is refused as
    /// <c>W (1:5) (2:2)</c> is), the SR1 exclusion (<see cref="RefModExclusion"/>), the SR4 literal range screen
    /// (<see cref="ScreenRefModLiterals"/>, over the temporary's own description) and the view
    /// (<see cref="RefModView"/>) — with the same COBOL1647.</summary>
    internal Place? RefModOf(Place inner, IReadOnlyList<Core.RefModPartContext> written, Antlr4.Runtime.ParserRuleContext writtenAt, string what)
    {
        if (!ScreenRefModCount(written.Count, writtenAt, what)) return null;
        if (RefModExclusion(inner.Item, data.Edition.Edition) is { } why)
        {
            data.Edition.Error(DiagnosticCatalog.RefModIdentifierNotPermitted,
                $"'{what}': reference modification of {why} is not permitted ({EditionInfo.Designated(RefModIdentifierRule(data.Edition.Edition))})");
            return null;
        }
        return ReadRefMod(written[0], out _) is { } spec && ScreenRefModLiterals(writtenAt, FixedPositionCount(inner.Item), spec, written[0].Start.Line, what)
            ? RefModView(inner.Item, inner, spec) : null;
    }

    /// <summary>⛔ THE ONE REFERENCE-MODIFICATION VIEW BUILDER: the SUBSTRATE wrap that turns an
    /// item's place into the §2023:8.4.3.3.4 GR5 unique data item, written down once for BOTH the syntactic path
    /// (<see cref="Resolve"/>, where the positions come off the source) and the DATA-DIVISION path
    /// (<see cref="ResolveItemRefMod"/>, where a clause carries integer literals). Before this factoring the wrap
    /// lived INSIDE the parse-context-keyed path, so the CONTROL clause — which §2023:13.18.16.3 SR4 expressly permits
    /// to be reference-modified — could not reach it and silently bound the WHOLE item instead.
    /// <para>Callers screen §2023:8.4.3.3.3 SR1 (<see cref="RefModExclusion"/>) first; a null here is an item whose
    /// substrate this backend cannot slice (a numeric item that is not usage DISPLAY), never a rule violation.</para></summary>
    internal Place? RefModView(DataItem item, Place inner, RefModSpec spec)
    {
        // Reference modification is over a character string. A GROUP (SR1 — "an alphanumeric group item" / "a group
        // item that is neither a strongly-typed group nor a variable-length group") is viewed through its character
        // IMAGE — the unique data item is an elementary alphanumeric item over the group's positions (§2023:8.4.3.3.4
        // GR6); a Tier-B view (RedefViewPlace) is already a character window. A NUMERIC USAGE-DISPLAY item is viewed
        // through its character image likewise (NC224A's TEST-1-DATA(3:) over PIC 9(6)); a numeric item of usage
        // NATIONAL (SR1 admits it) has no national image channel yet — the loud stage.
        if (item.IsGroup)
        {
            // ⛔ A BIT GROUP TAKES BIT POSITIONS, NOT CHARACTER POSITIONS. §2023:8.4.3.3.3 SR1's last
            // sentence admits a bit group as identifier-1 "treated as [an] elementary data item", §2023:13.18.29.4
            // GR1b makes that item PICTURE 1(m) of usage bit, and §2023:8.4.3.3.4 GR5a then says in so many words:
            // "If the usage of identifier-1 is bit, positions used in evaluation are bit positions". So it wraps
            // as its UNPACKED boolean string, never as AsImage()'s ceil(m/8) packed characters — the units the
            // boolean channel already counts (ConditionBinder's widths read OperandPic.Length, which is
            // ExtentBits) and the units RefModPlace.Category already reports.
            // ⛔ A NATIONAL GROUP TAKES ITS OWN NATIONAL POSITIONS, THE SAME WAY. It does not
            // wrap as GroupImagePlace, whose premise is that "a national leaf contributes ImageWidth = Length
            // character positions, never byte-doubled, so its AsImage() IS its national-position string". That
            // premise does not hold, because AsImage() is the BYTE image so a national leaf can ride a file record:
            // §2023:13.18.60.4 GR8 leaves the size of a national character to the implementor and D-N1 pins TWO
            // bytes, UTF-16BE. §2023:8.4.3.3.4 GR5a's "otherwise, positions used in evaluation are character
            // positions" means the item's OWN characters, so a national group wraps as its AsNat() string.
            // ⛔ A TIER-B WINDOW NEEDS NO WRAP IN EITHER UNIT, and for the BIT one that is a derived fact
            // rather than an untested omission: a
            // RedefViewPlace over a bit member reads its BOOLEAN CARRIER — CobolBits.ReadWindow over the class
            // backing — so the RefModPlace built below slices §2023:8.4.3.3.4 GR5a's bit positions structurally,
            // exactly as BitImagePlace's AsBits() does for a struct-stored bit group. Measured: with
            // `01 A PIC X(2). 01 BV REDEFINES A GROUP-USAGE BIT. 05 BV1 PIC 1(8). 05 BV2 PIC 1(8).` holding
            // B"0100100001001001", `BV(1:3)` is B"010" and `MOVE ALL B"0" TO BV(2:3)` zeroes positions 2-4.
            if (inner is not RedefViewPlace)
                inner = !item.IsAsIfElementary ? new GroupImagePlace(inner)
                    : item.GroupUsage is GroupUsage.Bit ? new BitImagePlace(inner)
                    : new NatImagePlace(inner);
        }
        else if (item.Pic?.Category is PicCategory.Numeric)
        {
            // ⛔ BOTH USAGES §2023:8.4.3.3.3 SR1 ADMITS — the SAME pair RefModExclusion above already
            // names, and this gate named only one of them: the exclusion test admitted `PIC 9(6) USAGE NATIONAL`
            // and then this arm returned null, so the operand fell through to the Tier-C runtime loud
            // ("a COBOL feature that is not yet implemented was reached at run time: reference 'RM(2:3)'"). The
            // wrap is the same for both, and §2023:8.4.3.3.4 GR3 is why: a usage-national item "is operated upon for
            // purposes of reference modification as if it were redefined as a data item of class and category
            // national of the SAME SIZE", and its size in national character positions is exactly the digit run
            // NumericImagePlace exposes (GR5a counts character positions; D-N1 makes one national position one
            // UTF-16 char). GR6c's category answer is already written — RefModPlace.CategoryOf — and this is
            // the arm that makes it reachable.
            if (item.Pic is not { IsCharacterFormNumeric: true }) return null;   // THE ONE character-form predicate
            // P5.7: the bind-time wrap decision reads the COLLECTED early facts (same mid-bind timing the
            // deleted flag had — MarkRefModStoreImage records the SAME item during this statement's bind).
            // (A view over engine state has no cell to be image-backed: Place.OwnsStorageCell.)
            if ((!inner.OwnsStorageCell || !data.IsImageBackedEarly(item)) && inner is not RedefViewPlace)
                inner = new NumericImagePlace(inner);
        }
        // National/boolean items reference-modify in their OWN character positions (§2023:8.4.3.3.4 GR1/GR5a — a
        // national position is one UTF-16 char, a bit position one '0'/'1' char, under D-N1/D-B1); alphanumeric,
        // alphabetic, alphanumeric-edited and numeric-edited items are character strings already.
        return new RefModPlace(inner, spec.Start, spec.Length) { AllowZeroLength = spec.AllowZeroLength };
    }

    /// <summary>A ref-mod view of an ALREADY-RESOLVED item whose leftmost-position and length are COMPILE-TIME
    /// INTEGERS — the DATA-DIVISION form. The three data-division clauses that admit a reference-modified operand
    /// all restrict it to integer literals for the same reason (ISO §2023:13.18.16.3 SR4 "Data-name-1 may be
    /// reference-modified. If it is, leftmost-position and length shall be integer literals."; §2023:13.18.54.3 SR8;
    /// §2023:13.18.57.3 SR10), so there is no expression to evaluate and no statement context to evaluate it in — the
    /// view is the SAME <see cref="RefModView"/> the procedure division builds, reached without a parse context.
    /// <para><paramref name="length"/> null is §2023:8.4.3.3.2's bracketed, omitted length — the slice runs to the
    /// rightmost position (§2023:8.4.3.3.4 GR5c last sentence). Null return: the item has no place, or §2023:8.4.3.3.3 SR1
    /// does not admit it (the CALLER rejects that at bind with COBOL1647 — this is the backstop).</para>
    /// <para>SR1 and the view read the PLACE's item, as <see cref="Resolve"/> does — a no-THROUGH level-66 alias is
    /// described by data-name-2 (§2023:13.18.45.4 GR1), never by its own entry.</para></summary>
    public Place? ResolveItemRefMod(DataItem item, IReadOnlyList<int> subscripts, int start, int? length, bool allowZeroLength = false) =>
        ResolveItemRefMod(item, ClauseOccurrence.Of(subscripts), start, length, allowZeroLength);

    /// <summary>The slice of the occurrence a clause operand's subscripts name, literal or read at run time (<see cref="ClauseOccurrence"/>).</summary>
    public Place? ResolveItemRefMod(DataItem item, ClauseOccurrence occurrence, int start, int? length, bool allowZeroLength = false) =>
        refs.Places.ResolveOccurrence(item, occurrence) is { } inner
            && RefModExclusion(inner.Item, data.Edition.Edition) is null
            ? RefModView(inner.Item, inner, new RefModSpec(new PositionConstant(start), length is { } l ? new PositionConstant(l) : null, allowZeroLength))
            : null;

    /// <summary>The citation of §2023:8.4.3.3.3 SR1 in the edition in force: COBOL-85 says "Data-name-1 must reference a data
    /// item whose usage is DISPLAY" (§1985:IV.4.3.8.4.3 SR1; kb/Work PB4950).</summary>
    internal static string RefModIdentifierRule(EditionInfo edition) =>
        edition.CiteByChain("§2023:8.4.3.3.3 SR1", y2002: "§2002:8.4.2.3.2 SR1", y2014: "§2014:8.4.2.3.2 SR1");

    /// <summary>ISO §2023:8.4.3.3.3 SR1, read as an EXCLUSION test: the reason <paramref name="item"/> may NOT be
    /// identifier-1 of a reference modification, or null when it may. Admitted: a boolean, national, alphanumeric or
    /// alphabetic item (bullets 1–4); a numeric-edited, an alphanumeric-edited and a national-edited item and a
    /// numeric item of usage DISPLAY or NATIONAL, each "not subordinate to a strongly-typed group item" (bullets 5 to 8, the same at
    /// the three editions — this model's <see cref="PicCategory.Alphanumeric"/> covers alphabetic and alphanumeric-edited and its
    /// <see cref="PicCategory.National"/> national-edited, so <see cref="PicInfo.IsCharacterEdited"/> tells bullets 6 and 7 from 2
    /// and 3, kb/Work PB7703); a group that is neither strongly typed nor variable-length (bullet 9; §2023:8.5.1.12 — a variable-length group
    /// has a dynamic-length item or a dynamic-capacity table subordinate to it). Everything else — a numeric item of
    /// BINARY / PACKED / COMP-5 / float usage, an index item, a pointer, an object reference — is excluded. Bit and
    /// national GROUPS are "treated as elementary" by SR1's last sentence, and GROUP-USAGE IS modelled:
    /// <c>AsIfPic</c> / <c>OperandPic</c> / <c>IsAsIfElementary</c> carry the
    /// as-if description, so this predicate's group bullet admits them for the right reason. Their SUBSTRATE then
    /// differs by usage: a bit group wraps as a <c>BitImagePlace</c> over its unpacked boolean string, because
    /// §2023:8.4.3.3.4 GR5a evaluates a bit item's positions as BIT positions, and a national group
    /// wraps as a <c>NatImagePlace</c> over its <c>AsNat()</c> national-position string — §2023:13.18.29.4 GR2b's as-if
    /// PICTURE N(m) counts national positions, which are not the same string as the
    /// group's byte image.</summary>
    internal static string? RefModExclusion(DataItem item, EditionInfo edition)
    {
        if (item.IsGroup)
            return StrongTypeModel.IsStrongGroup(item) ? "a strongly-typed group item"
                : DataItem.HasVariableLengthSubordinate(item)
                    ? $"a variable-length group item ({edition.CiteRuleFrom2014("§2014:8.5.1.9", "§2023:8.5.1.12")} — a dynamic-length item or a dynamic-capacity table is subordinate to it)"
                : null;
        // A leaf subordinate to a strongly-typed group (its own class/category still decides bullets 1–4).
        bool underStrong = StrongTypeModel.IsStronglyTyped(item);
        return item.Pic switch
        {
            null => "an item without character positions",
            { Category: PicCategory.Alphanumeric or PicCategory.National, IsCharacterEdited: true } p when underStrong =>
                $"{(p.Category is PicCategory.National ? "a national" : "an alphanumeric")}-edited item subordinate to a strongly-typed group item",
            { Category: PicCategory.Alphanumeric or PicCategory.National or PicCategory.Boolean } => null,
            { Category: PicCategory.NumericEdited } =>
                underStrong ? "a numeric-edited item subordinate to a strongly-typed group item" : null,
            { Category: PicCategory.Numeric, Usage: Usage.Index } => edition.Cite("an index data item (usage INDEX)",
                "an index data item (class index, ISO §2023:13.18.60)",
                y2002: "an index data item (class index, ISO §2002:13.16.58)",
                y2014: "an index data item (class index, ISO §2014:13.18.60)"),
            { Category: PicCategory.Numeric, Usage: Usage.Display or Usage.National, IsFloat: false } =>
                underStrong ? "a numeric item subordinate to a strongly-typed group item" : null,
            { Category: PicCategory.Numeric } p =>
                $"a numeric item of USAGE {UsageFamilies.UsageWord(p.Usage)} (SR1 admits usage "
                + edition.Cite("DISPLAY only", "DISPLAY or NATIONAL only", y2002: "DISPLAY or NATIONAL only", y2014: "DISPLAY or NATIONAL only") + ")",
            { Category: PicCategory.ObjectReference } => "an object reference",
            { Category: PicCategory.Pointer or PicCategory.ProgramPointer or PicCategory.FunctionPointer } => "a pointer",
            { } p => $"an item of category {ItemCategory.CategoryName(p)}",
        };
    }

    /// <summary>⛔ THE ONE COMPILE-TIME RANGE SCREEN of a reference modification (owner decision
    /// R60) — the bind-time half of <c>CobolString.RefModOutOfRange</c>, written for LITERAL positions. ISO §2023:8.4.3.3.4
    /// 5) b): leftmost-position is a position of the item, 1 through its size; 5) c): a specified length is a positive
    /// nonzero integer (zero only under REF-MOD-ZERO-LENGTH, §2023:7.3.23) and "The sum of leftmost-position and length
    /// minus the value one shall be less than or equal to the number of positions in the data item referenced by
    /// identifier-1". A violation is the fatal EC-BOUND-REF-MOD; §2023:14.6.13.1.3 GR8's last paragraph licenses the
    /// compiler to produce no code for one it detects while checking is not enabled, and GnuCOBOL (cobc/typeck.c,
    /// "offset of '%s' out of bounds" / "length of '%s' out of bounds") refuses it, so the caller reports
    /// <see cref="DiagnosticCatalog.RefModLiteralOutOfRange"/> there and the warning twin where checking is on.
    /// <para>The screen judges a reference against <paramref name="size"/>, the positions of identifier-1: a data item's
    /// <see cref="FixedPositionCount"/>, or a function result's static width (<c>IntrinsicBinder.ResultRefMod</c>),
    /// each null where only the run time knows it. <paramref name="start"/> /
    /// <paramref name="length"/> are null for a position that is not an integer literal; a bound is judged only when
    /// it is known, so <c>X(1:N)</c> is never screened and <c>X(7:N)</c> is refused on its start alone. A length
    /// literal that exceeds the whole item is refused whatever the start, because no start in 1..size can make it fit.
    /// Returns the violated clause's words, or null.</para></summary>
    internal static string? LiteralRefModRangeViolation(int size, Int128? start,
        Int128? length, bool omittedLength, bool allowZeroLength, EditionInfo edition)
    {
        if (start is { } s && (s < 1 || s > size))
            return $"leftmost-position {s} is not a position of the {size}-position item ("
                + edition.CiteRule("§1985:IV.4.3.8.4.4 GR4a", "§2023:8.4.3.3.4 GR5b", "§2002:8.4.2.3.3 GR5b", "§2014:8.4.2.3.3 GR5b") + ")";
        if (omittedLength || length is not { } len) return null;
        if (len == 0 && !allowZeroLength)
            return "a zero length is not a positive nonzero integer ("
                + LengthRule(edition) + (ConstructRegistry.IsAvailable(edition, Constructs.RefModZeroLength2023)
                    ? "; REF-MOD-ZERO-LENGTH is not on)" : ")");   // the directive that permits it begins in COBOL-2023 (kb/Work PB7772)
        // (written `len > size - s2 + 1`, never `s2 + len - 1 > size`: a literal near Int128's top would wrap the sum;
        // s2 is within 1..size here, so the rewritten form cannot overflow)
        if (len > 0 && (start is { } s2 ? len > size - s2 + 1 : len > size))
            return $"the reference modification ({(start is { } s3 ? s3.ToString() : "…")}:{len}) extends past the "
                + $"{size}-position item (" + LengthRule(edition) + ")";
        return null;
    }

    /// <summary>The length rule of the edition in force: §1985:IV.4.3.8.4.4 GR4b, §2002:8.4.2.3.3 GR5c, §2014:8.4.2.3.3 GR5c,
    /// §2023:8.4.3.3.4 GR5c.</summary>
    private static string LengthRule(EditionInfo edition) =>
        edition.CiteRule("§1985:IV.4.3.8.4.4 GR4b", "§2023:8.4.3.3.4 GR5c", "§2002:8.4.2.3.3 GR5c", "§2014:8.4.2.3.3 GR5c");

    /// <summary>The positions of <paramref name="item"/> when its size is a compile-time fact, else null: a DYNAMIC LENGTH item
    /// (§2023:8.5.1.10), an ANY LENGTH item (§2023:13.18.2) and an item with an OCCURS DEPENDING beneath it (or a dynamic table)
    /// have a run-time size, which is the run-time range test's. An item whose description (or a subordinate's) was refused
    /// has no size the program declared (<see cref="DataItem.HasRefusedDescription"/>), so its reference is not screened.</summary>
    internal static int? FixedPositionCount(DataItem item) =>
        item.IsDynamicLength || item.IsAnyLength || DataItem.HasOdoOnOrBeneath(item) || item.IsDynamicTable
        || DataItem.HasVariableLengthSubordinate(item) || DataItem.HasRefusedDescription(item)
            ? null
            : RefModPlace.PositionCount(item);

    /// <summary>The decimal-integer LITERAL a rendered position is, or null when it is anything else (a data-name
    /// read, an expression, a narrowing call) — the screen's "is this position known at compile time". A figurative
    /// ZERO is included: <see cref="BindPosition"/> reads it as <c>PositionConstant(0)</c>.</summary>
    private static Int128? LiteralPosition(Position? position) => position switch
    {
        PositionConstant { Value: >= 0 } c => c.Value,
        PositionWideConstant w when w.Value >= 0 => w.Value,   // past long: the screen names the literal itself
        _ => null,
    };

    /// <summary>Screen the literal positions of a reference modification of an identifier-1 of <paramref name="size"/> positions
    /// (null: a size only the run time knows, never screened) written at
    /// <paramref name="line"/> and report a violation once per written reference: the error
    /// (<see cref="DiagnosticCatalog.RefModLiteralOutOfRange"/>, the reference is refused — the caller returns
    /// false) where EC-BOUND-REF-MOD checking is not enabled, the warning twin where it is (the reference binds).
    /// Whether checking is enabled at the line is the statement site's answer (<see cref="IStatementSite.RefModCheckingAt"/>,
    /// which owns the statement-level TURN fold, overlays included); a data-division resolver has no site, and no
    /// statement exists there for a checking directive to govern, so it reads as not enabled. <paramref name="writtenAt"/> is
    /// the node the report is keyed by and, unless <paramref name="written"/> names it better (a function result's
    /// display), the text the message quotes. Every entry that reference-modifies a described item asks it — the
    /// syntactic path, an inline method invocation, a user-defined function result and an intrinsic function
    /// result whose width its definition fixes.</summary>
    internal bool ScreenRefModLiterals(Antlr4.Runtime.ParserRuleContext writtenAt, int? size, RefModSpec spec, int line,
        string? written = null)
    {
        if (refs.Probing || size is not { } positions) return true;   // R30 purity: a probe never diagnoses
        if (LiteralRefModRangeViolation(positions, LiteralPosition(spec.Start), LiteralPosition(spec.Length),
                spec.Length is null, spec.AllowZeroLength, data.Edition.Edition) is not { } why) return true;
        bool checking = refs.Site?.RefModCheckingAt(line) ?? false;
        if (refs.ReportOnce(writtenAt))
        {
            string at = $"'{written ?? WrittenSource.Of(writtenAt)}': {why}";
            if (checking) data.Edition.Warning(DiagnosticCatalog.RefModLiteralOutOfRangeChecked, at);
            else data.Edition.Error(DiagnosticCatalog.RefModLiteralOutOfRange, at);
        }
        return checking;
    }

    // ── The ONE reference-modification reader (ISO §2023:8.4.3.3.2) ───────────────────────────────────────────────
    // A ref-mod reaches the binder as ONE parse node, `refModPart : (LPAREN | FNARG_LPAREN | REF_LPAREN) refModSpec
    // (RPAREN | FNARG_RPAREN | REF_RPAREN)` — three paren flavours because the lexer types the paren before it can see
    // the colon: REF_LPAREN straight after a data name, FNARG_LPAREN straight after a ZERO-ARGUMENT
    // function name (§2023:8.4.3.2.3 SR6's catalog precondition) and LPAREN after a ')'. Internal because the
    // intrinsic binder reads the SAME node for a ref-modified FUNCTION RESULT (§2023:8.4.3.3.3 SR2) — a
    // second copy of this reader there is exactly the one-rule-two-places defect.

    /// <summary>Read a <c>refModPart</c>. Null when a start/length expression uses a form the segment renderer does not
    /// handle, so the caller fails loud rather than emitting a wrong slice — or on an OMITTED leftmost-position, which
    /// is reported HERE, in the one reader, so a sending operand, a receiving operand, an ADDRESS OF operand and a
    /// function result all name §2023:8.4.3.3.2. The grammar admits the omission
    /// (<c>refModSpec : leftmost=functionArgument? COLON …</c>) precisely so that it reaches this report rather than
    /// a raw parse error.</summary>
    /// <param name="rmp">The modifier as written.</param>
    /// <param name="deferred">Whether a null answer is a deferral: a bound's own operand is a deferred shape
    /// (<see cref="PositionBinder.BindPosition"/>).</param>
    internal RefModSpec? ReadRefMod(Core.RefModPartContext rmp, out bool deferred)
    {
        deferred = false;
        var spec = rmp.refModSpec();
        if (spec.leftmost is null)
        {
            // R30 purity: a probe never diagnoses; one report per written modifier (ReportOnce).
            if (refs.ReportOnce(rmp))
                data.Edition.Error(DiagnosticCatalog.RefModLeftmostPositionOmitted,
                    $"'{WrittenSource.Of(rmp).Trim()}': a reference modifier is written ( leftmost-position : "
                    + "[ length ] ) and only the length may be omitted, so the colon cannot lead ("
                    + data.Edition.Edition.CiteRule("§1985:IV.4.3.8.4.2", "§2023:8.4.3.3.2",
                        y2002: "§2002:8.4.2.3.1",
                        y2014: "§2014:8.4.2.3.1") + "). Write "
                    + "the leftmost position explicitly, for example (1:2).");
            return null;
        }
        // The length is bound whatever became of the leftmost position: each reports its own fault.
        var start = refs.Positions.BindPosition(new PositionSegment(WrittenListReader.LeafTokens(spec.leftmost), spec.leftmost), SegmentPosition.RefMod, out deferred);
        Position? rmLen = null;
        if (spec.length is { } lengthExpr)
        {
            rmLen = refs.Positions.BindPosition(new PositionSegment(WrittenListReader.LeafTokens(lengthExpr), lengthExpr), SegmentPosition.RefMod,
                out bool lengthDeferred);
            deferred |= lengthDeferred;
            if (rmLen is null) return null;
        }
        if (start is not { } rmStart) return null;
        // §2023:7.3.23 / §2023:8.4.3.3.4 GR5c: the ref-mod allows a zero-length result iff REF-MOD-ZERO-LENGTH is ON at
        // this site's source line (the group's compile-time directive fold; OFF everywhere by default).
        return new RefModSpec(rmStart, rmLen, data.RefModZeroLength.IsOnAt(rmp.Start.Line));
    }

    /// <summary>The subscript lists and the reference modifiers written on ONE data reference, in written order, on the base word
    /// and on every qualifier: a qualification carries its OWN tail, so <c>C IN G (1:3)</c> hangs the modifier off the
    /// qualification. The one walk of the suffixes: a caller that asks only whether one is written counts these, and
    /// <see cref="ReadOperandSuffixes"/> reads their values.</summary>
    internal static (IReadOnlyList<Core.SubscriptPartContext> Subscripts, IReadOnlyList<Core.RefModPartContext> RefMods) SuffixParts(
        WrittenReference reference)
    {
        List<Core.SubscriptPartContext> subscripts = [];
        List<Core.RefModPartContext> refMods = [];
        foreach (var part in reference.Parts)
        {
            if (part.Node is Core.SubscriptPartContext list) subscripts.Add(list);
            // A function object's result modifiers are the property value's (§2023:8.4.3.1.4 GR1g), none of this reference's own suffixes.
            else if (part.Node is Core.RefModPartContext { Parent: not Core.FunctionCallContext } modifier) refMods.Add(modifier);
        }
        return (subscripts, refMods);
    }

    /// <summary>The suffixes written on ONE data reference, read LEXICALLY — how many subscript lists and
    /// reference modifiers it carries, and, for a single ref-mod whose two positions are INTEGER LITERALS, their
    /// values. An integer constant-name is the literal it stands for: it "may be used anywhere that a format specifies a literal
    /// of the class and category of constant-name-1" (§2002:13.9.2 SR2, §2014:13.10.2 SR2, §2023:13.10.3 SR2).
    /// <para>This is the DATA-DIVISION read: the clauses that admit a reference-modified operand all restrict it
    /// to integer literals (ISO §2023:13.18.16.3 SR4, §2023:13.18.54.3 SR8, §2023:13.18.57.3 SR10), so no expression renderer and
    /// no procedure-phase state are involved. A position that is anything else — a data-name, an arithmetic
    /// expression, a figurative constant — comes back <see cref="RefModSuffixes.NonLiteral"/>, for the CLAUSE's own
    /// syntax rule to reject with its own diagnostic.</para></summary>
    /// <param name="reference">The operand as written.</param>
    /// <param name="constantOf">The constant a bare reference names (<see cref="ConstantEntryBinder.ConstantOf"/>), or null.</param>
    internal static RefModSuffixes ReadOperandSuffixes(WrittenReference reference, Func<WrittenReference, ConstantDef?> constantOf)
    {
        var (subscriptParts, refModParts) = SuffixParts(reference);
        // ⛔ THE SUBSCRIPTS' VALUES ARE READ HERE TOO, in written order: a clause that admits a
        // subscripted data-name-n (COBOL-2002, §2002:5.1.3 "including qualification and subscription if needed") fixes the
        // item at compile time, so it reads each subscript as the INTEGER LITERAL it must be — the same lexical reading
        // the reference modification's positions get — and a subscript that is not one (a data-name, an expression, ALL)
        // comes back as NonLiteral for the CLAUSE's own rule to refuse.
        List<int>? values = null;
        bool subscriptNonLiteral = false;
        void ReadSubscripts(Core.SubscriptPartContext part)
        {
            values ??= [];
            if (part.subscriptList() is not { } list) { subscriptNonLiteral = true; return; }
            foreach (var item in list.subscriptItem())
            {
                if (item.functionArgument() is { } arg && IntegerLiteralText(arg, constantOf) is { } text
                    && WiseOwl.Cobol.Compiler.Validation.IntegerOperandRules.TryHostValue(text, out int v, out _))
                    values.Add(v);   // a literal beyond the host range saturates, and no OCCURS count reaches it: the range screen refuses it
                else subscriptNonLiteral = true;
            }
        }
        foreach (var part in subscriptParts) ReadSubscripts(part);
        int refMods = refModParts.Count, subscripts = subscriptParts.Count;
        var written = new WrittenSubscripts(values ?? [], subscriptNonLiteral);
        if (refMods != 1) return new RefModSuffixes(refMods, subscripts, null, null, false, written);

        var (start, length, ok, beyond) = ReadLiteralPositions(refModParts[0], constantOf);
        return ok && beyond
            ? new RefModSuffixes(refMods, subscripts, null, null, false, written, BeyondHostLimit: true)
            : new RefModSuffixes(refMods, subscripts, ok ? start : null, ok ? length : null, !ok, written);
    }

    /// <summary>A <c>refModPart</c> as integer literals: each position shall be ONE integer literal (§2023:13.18.16.3 SR4
    /// and its twins), so its whole text is the value or the read fails; an omitted length — §2023:8.4.3.3.2's bracketed
    /// form — is the only omission permitted.
    /// ⛔ Read through THE ONE integer-literal reader, <see cref="WiseOwl.Cobol.Compiler.Validation.IntegerOperandRules.TryHostValue(string, out int, out bool)"/>:
    /// an int.TryParse would send an 11-digit literal to the "not an integer literal" branch, a false
    /// sentence; the reader answers "integer literal, beyond the host range" (<c>Beyond</c>) instead.</summary>
    private static (int Start, int? Length, bool Ok, bool Beyond) ReadLiteralPositions(
        Core.RefModPartContext rmp, Func<WrittenReference, ConstantDef?> constantOf)
    {
        var spec = rmp.refModSpec();
        if (spec.leftmost is null || IntegerLiteralText(spec.leftmost, constantOf) is not { } leftmost
            || !WiseOwl.Cobol.Compiler.Validation.IntegerOperandRules.TryHostValue(leftmost, out int start, out bool b0))
            return (0, null, false, false);
        if (spec.length is null) return (start, null, true, b0);
        return IntegerLiteralText(spec.length, constantOf) is { } length
            && WiseOwl.Cobol.Compiler.Validation.IntegerOperandRules.TryHostValue(length, out int len, out bool b1)
            ? (start, len, true, b0 || b1) : (0, null, false, false);
    }

    /// <summary>The text a subscript or a reference-modifier position is read as an integer literal from: the integer of the
    /// constant-name it is (null for a constant that is not an integer), else its own source text, which the integer-literal
    /// reader then accepts or refuses. Null for the figurative ZERO.</summary>
    private static string? IntegerLiteralText(Core.FunctionArgumentContext position, Func<WrittenReference, ConstantDef?> constantOf) =>
        WritesFigurativeZero(position) ? null
        : SoleOperand.DataRef(position.arithmeticExpression()) is { } word && constantOf(word) is { } constant ? constant.IntegerText
        : position.GetText();

    /// <summary>True when the position's source is the figurative ZERO (the <c>ZERO_ARITH</c> token the rewriter mints,
    /// whose text is "0"): §2023:13.18.16.3 SR4 and its twins want an INTEGER LITERAL, and ZERO is a figurative constant
    /// (§2023:8.8.1.1), so <see cref="ReadLiteralPositions"/> must not take its text for the literal <c>0</c>.</summary>
    private static bool WritesFigurativeZero(IParseTree position) =>
        WrittenListReader.LeafTokens(position).Exists(t => t.Type == Core.ZERO_ARITH);
}

/// <summary>What ONE data reference carries after its base word, read lexically by
/// <see cref="RefModBinder.ReadOperandSuffixes"/> for the DATA-DIVISION clauses.</summary>
/// <param name="RefMods">How many reference-modification carriers are written. More than one violates ISO
/// §2023:8.4.3.3.3 SR3 ("Identifier-1 shall not be a reference-modification format identifier").</param>
/// <param name="Subscripts">How many subscript carriers are written.</param>
/// <param name="Start">The leftmost-position integer literal, when exactly one ref-mod is written and both its
/// segments are integer literals; null otherwise.</param>
/// <param name="Length">The length integer literal — null both for "no readable ref-mod" and for §2023:8.4.3.3.2's
/// omitted, bracketed length, which <see cref="RefMods"/> and <see cref="Start"/> tell apart.</param>
/// <param name="NonLiteral">Exactly one ref-mod is written and a segment of it is NOT an integer literal — the
/// shape §2023:13.18.16.3 SR4 / §2023:13.18.54.3 SR8 / §2023:13.18.57.3 SR10 each reject.</param>
/// <param name="BeyondHostLimit">Exactly one ref-mod is written, both segments ARE integer literals, and one of them
/// lies beyond the host range. <see cref="Start"/> and <see cref="Length"/> are then null: a
/// clause that lays the slice out (the CONTROL prior-value copy, §2023:13.18.16.4 GR3) reports COBOL2427 through
/// <see cref="WiseOwl.Cobol.Compiler.Validation.IntegerOperandRules.BeyondLimitMessage"/> rather than allocate a saturated
/// bound.</param>
/// <param name="Subscript">The written subscripts' values, read lexically.</param>
internal readonly record struct RefModSuffixes(
    int RefMods, int Subscripts, int? Start, int? Length, bool NonLiteral, WrittenSubscripts Subscript,
    bool BeyondHostLimit = false);

/// <summary>The subscripts one data reference writes, in written order, as the integer literals a data-division clause
/// requires of them.</summary>
/// <param name="Values">The integer-literal subscripts, in written order (every subscript that WAS one).</param>
/// <param name="NonLiteral">A subscript is written that is not ONE integer literal — a data-name, an arithmetic expression,
/// ALL, or the figurative ZERO.</param>
internal readonly record struct WrittenSubscripts(IReadOnlyList<int> Values, bool NonLiteral)
{
}
