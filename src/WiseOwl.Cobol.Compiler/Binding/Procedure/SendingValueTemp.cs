// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound.Rules;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure;

/// <summary>
/// <b>The one materialization of a sending value</b>.
///
/// <para><b>The rule, in two verbs.</b> ISO §2023:14.9.25.4 GR1 (MOVE): "If identifier-1 is reference-modified,
/// subscripted, or is a function-identifier, the reference modifier, subscript, or function-identifier is
/// evaluated only once, immediately before data is moved to the first of the receiving operands", and the rule
/// then writes the required shape out as an equivalence, <c>MOVE a (b) TO b, c (b)</c> is "equivalent to:
/// MOVE a (b) TO temp / MOVE temp TO b / MOVE temp to c (b) … where 'temp' is an intermediate result item
/// provided by the implementor". ISO §2023:14.9.13.4 GR3 (EVALUATE): "At the beginning of the execution of the
/// EVALUATE statement, each selection subject is evaluated and assigned a value, a range of values, or a truth
/// value". Both sentences say one thing: <b>the sending value is materialized, once, before it is used.</b></para>
///
/// <para><b>Why it is one mechanism.</b> Without an intermediate result item, each verb would re-run the source
/// expression at every place it needed the value: MOVE once per receiver, EVALUATE once per selection pair and twice
/// per THRU. Every verb with one sender and many uses asks this class for an item rather than growing its own
/// hoist.</para>
///
/// <para><b>The item's description is the operand's own</b>, so the store into it is an identity move and the
/// equivalence is exact rather than approximate:</para>
/// <list type="bullet">
///   <item><b>A data item</b> (<see cref="BoundFieldOperand"/> over an undecorated place,
///     <see cref="BoundCurrentRecord"/>), the item's description, cloned. <c>CompilerTemps.Create</c>
///     copies the PICTURE and the description clauses at the root and deep-clones a group's subtree, and it does
///     not copy the root's OCCURS, which is exactly right: the sender <c>a (b)</c> is one occurrence, and the
///     temp holds one occurrence's value. A <b>group whose length is decided at run time</b> is frozen with its length (§2023:14.9.25.4 GR1, "The length of
///     the data item referenced by identifier-1 is evaluated only once"): the dynamic-length items and dynamic-capacity tables of a variable-length group
///     (§2023:8.5.1.12) take their current length and capacity from the group move that fills the clone (§2023:14.9.25.4 GR9, §2023:14.6.9.2), and
///     <see cref="FreezeOdoExtent"/> gives an <c>OCCURS … DEPENDING ON</c> table its control value.</item>
///   <item><b>A reference-modified data item</b>, §2023:8.4.3.3.4 GR6's "unique data item", which "has the same
///     class, category, and usage as that defined for identifier-1" with the three lettered exceptions
///     (<see cref="RefModPlace.Category"/> is the one reader of that rule). Its LENGTH is a run-time value, so
///     the temp is a run-time-length item (see below.</item>
///   <item><b>A function-identifier</b>) §2023:15.4: "The evaluation of a function produces a returned value in a
///     temporary elementary data item", and §2023:15.4.1: "When native arithmetic is in effect, the characteristics
///     and representation of the returned value are defined by the implementor". A NUMERIC result, and the value of an arithmetic
///     expression, has no description, so it is held in no item: <see cref="Hold"/> keeps it whole in a local of its own carrier
///     (<see cref="BoundHeldValue"/>). An alphanumeric / national / boolean result has a
///     run-time length and lands in a run-time-length item.</item>
/// </list>
///
/// <para><b>The run-time-length carrier</b> is a dynamic-length elementary item (§2023:8.5.1.10), because
/// §2023:8.5.1.10.4 states precisely the property the intermediate needs: "A dynamic-length elementary item that is
/// used as a sending operand or is reference-modified is treated as a fixed-length data item whose length is
/// the dynamic-length elementary item's current length." §2023:8.5.1.10.1's "may be category alphanumeric or
/// national" constrains what a programmer may declare with the §2023:13.18.19 DYNAMIC LENGTH clause; this item is
/// not declared by anyone (it is §2023:14.9.25.4 GR1's "intermediate result item provided by the implementor" and
/// §2023:15.4.1's implementor-defined representation) so a BOOLEAN slice's carrier keeps category boolean and the
/// emitter's category-aware store still sees the right class.</para>
///
/// <para><b>What is not materialized, and why each is a decision rather than an omission:</b></para>
/// <list type="bullet">
///   <item>A <b>literal</b> or <b>figurative constant</b>, GR1's antecedent names only a reference-modified,
///     subscripted or function-identifier operand, a literal's value cannot change, and a figurative /
///     <c>ALL "literal"</c> operand has no description of its own to clone: §2023:8.3.3.6.4 GR2 sizes it from the
///     receiver, so materializing it at one receiver's width would corrupt the others.</item>
///   <item>A <b>boolean expression</b> or an <b>error operand</b>, neither is a §2023:14.9.25 sending operand this
///     path can reach with more than one use (a boolean-expression sender is COMPUTE Format 2's channel), and
///     an error operand was already diagnosed.</item>
/// </list>
/// </summary>
internal sealed class SendingValueTemp(BinderContext ctx, OperandEvaluationWindow window)
{
    /// <summary>Materialize <paramref name="op"/>'s value into the implementor's intermediate result item and
    /// return the <see cref="Place"/> holding it, or <see langword="null"/> when the operand needs no
    /// materialization (a literal / figurative constant). The store registers as a statement-scoped PRE-op on the shared
    /// <c>ProcedureBindState.PendingPreOps</c>, which the <c>BindStatement</c> chokepoint drains into a
    /// <c>BoundSequence</c> ahead of the carrying statement, "immediately before data is moved to the first of
    /// the receiving operands" (§2023:14.9.25.4 GR1) and "at the beginning of the execution of the EVALUATE
    /// statement" (§2023:14.9.13.4 GR3) are the same position in the generated code.</summary>
    /// <param name="op">The sending operand / selection subject to freeze.</param>
    /// <param name="tag">A short source tag for the temp's synthesized names (diagnostics and readability only).</param>
    /// <param name="at">Where on the pending list the freeze belongs: the count of pre-ops registered when the
    /// operand finished binding, so the value is frozen after its own pre-ops (the function-bearing subscripts and
    /// activations it reads) and before those the statement's later operands registered, §2023:14.6.4's left-to-right
    /// order, which a receiving operand's function-bearing subscript would otherwise overtake.
    /// <see langword="null"/> appends, for a caller whose later operands register nothing.</param>
    internal Place? Materialize(BoundOperand op, string tag, int? at = null) =>
        window.RegisterAt(at, () => Freeze(op, tag));

    /// <summary>The value moved into a record of the formal parameter's description (§2023:14.2.3 GR9; §2023:14.8.2.3.3 rule 2 d): the item an INVOKE's numeric function argument
    /// crosses by. A DYNAMIC LENGTH formal, or a group read as one elementary item, takes the run-time-length carrier of its category, which holds every character of the value.
    /// An ANY LENGTH formal describes no item to move the value into.</summary>
    internal Place? MaterializeFor(BoundOperand op, DataItem formal, string tag) => window.RegisterAt(null, () => FreezeAs(op,
        formal is { IsGroup: false, IsDynamicLength: false } ? new TempModel(formal, DynLimit: 0)
            : CharacterCarrier("__SENDVAL-FORMAL", "__sendvalFormal", formal.OperandPic?.Category ?? PicCategory.Alphanumeric, UsageOf(formal), WiseOwl.Cobol.Runtime.Values.Text.CobolDynString.MaxLength),
        tag));

    /// <summary>Hold <paramref name="op"/>'s value, whole, for a later read of it as a value: the operand that stands for it from then on, or null when it needs no
    /// hold or has none (as <see cref="Materialize"/>). A data item, or a function's character value, is held in an item (<see cref="Materialize"/>): its description, or a
    /// run-time-length carrier's current length, says how much there is of it. A numeric expression or function value has no description, so no item is made for it: a
    /// statement local of the type of the carrier the value is computed on holds every digit of it (<see cref="BoundHeldValue"/>). <c>EVALUATE A / B</c> compares the
    /// quotient the arithmetic in force gives (ISO §2023:14.9.13.4 GR3c, GR4a.6), whatever its size.
    /// <para>A parenthesized data item is the item (<see cref="BoundComputedOperand.EnclosedOperand"/>) and is held as it is; a parenthesized literal needs no hold.</para></summary>
    /// <param name="op">The operand to hold.</param>
    /// <param name="tag">The word that tells the temporary's name from the others'.</param>
    /// <param name="at">The place among the statement's pre-operations where the hold runs, null for after those registered
    /// so far.</param>
    /// <param name="forFloatReceiver">A floating-point receiver takes the value (<see cref="BoundHeldValue.KeepsSignificance"/>).</param>
    /// <param name="extent">How much of a character operand the hold keeps, and where (<see cref="HeldExtent"/>).</param>
    internal BoundOperand? Hold(BoundOperand op, string tag, int? at = null, bool forFloatReceiver = false, HeldExtent extent = default)
    {
        switch (op)
        {
            case BoundComputedOperand { EnclosedOperand: { } enclosed } parenthesized:
                return Materialize(enclosed, tag, at) is { } item ? parenthesized with { Expr = new BoundNumRef(item) } : null;
            case BoundComputedOperand { Expr: BoundExprError }:
                return null;   // already diagnosed
            case BoundComputedOperand { Expr: not BoundIntrinsicCall { ResultCategory: not PicCategory.Numeric } } computed
                when !AlgebraicRanges.IsCounterRegister(computed.Expr):
                return computed with { Expr = HoldValue(computed.Expr, at, forFloatReceiver) };
            default:
                if (extent.InPlace && op is BoundFieldOperand { Place: var standing })
                {
                    if (IsItsOwnValue(standing)) return null;
                    if (IsReadWhole(standing)) return window.RegisterAt(at, () => Identified(standing)) is { } identified ? new BoundFieldOperand(identified) : null;
                }
                return window.RegisterAt(at, () => Model(op) is { } model ? FreezeAs(op, Extent(op, model, extent), tag) : null) is { } place ? new BoundFieldOperand(place) : null;
        }
    }

    /// <summary>What a statement needs of a held character operand.</summary>
    /// <param name="InPlace">Nothing stores into the operand's storage while the hold is read, so an item that is found without an evaluation needs no hold, and any other hold is the
    /// place of the characters and copies none of them (<see cref="DataItem.HeldInPlace"/>).</param>
    /// <param name="Positions">The most positions a reader takes, from the first: a hold that copies keeps no more. Zero for all of them.</param>
    internal readonly record struct HeldExtent(bool InPlace, int Positions = 0);

    /// <summary>Whether <paramref name="item"/>, whose storage stays as it is, is its own intermediate: its characters are read where they stand each time, and nothing but its
    /// current occurs-depending extent, which stays as well, is evaluated to find them.</summary>
    private static bool IsItsOwnValue(Place item) =>
        item.Item is { IsGroup: true } or { Pic.Category: PicCategory.Alphanumeric or PicCategory.National }
        && !ItemIdentification.IdentifiesAtRunTime(item is OdoGroupPlace extent ? extent.Inner : item);

    /// <summary>Whether <paramref name="item"/> is one whose hold as an item of its own description is a copy of the whole: a group, and a character-edited item. (A slice, and a long item of
    /// unedited characters, is held as the place of its characters, <see cref="Extent"/>.)</summary>
    private static bool IsReadWhole(Place item) => item is not RefModPlace && item.Item is { IsGroup: true } or { Pic.IsCharacterEdited: true };

    /// <summary><paramref name="standing"/>, whose storage stays as it is, with its subscripts evaluated once, by a step of the statement (§2023:14.9.25.4 GR1: a subscript "is evaluated only
    /// once, immediately before data is moved"); null when it has none to evaluate.</summary>
    private Place? Identified(Place standing)
    {
        var identification = new OperandIdentification(ctx.Data);
        var place = identification.Identify(standing);
        if (ReferenceEquals(place, standing)) return null;
        identification.Queue();
        return place;
    }

    /// <summary>The description <paramref name="model"/> of the intermediate of <paramref name="op"/>, narrowed to what the statement needs. Only characters are held so: a slice, an item whose
    /// length is a run-time value, and an unedited item of at least <see cref="Passes.PartwiseAreas.LeastPositions"/> positions, for which a copy costs more than the place. A boolean or
    /// numeric item is held as its content.</summary>
    private static TempModel Extent(BoundOperand op, TempModel model, HeldExtent extent)
    {
        if (op is not BoundFieldOperand || model.Item is not { IsGroup: false, Pic: { Category: PicCategory.Alphanumeric or PicCategory.National, IsCharacterEdited: false } pic }) return model;
        if (extent.InPlace && model.DynLimit > 0) return model with { InPlace = true };
        if (extent.InPlace && pic.Length >= Passes.PartwiseAreas.LeastPositions)
            return CharacterCarrier("__SENDVAL-PLACE", "__sendvalPlace", pic.Category, pic.Usage, pic.Length) with { InPlace = true };
        return extent.Positions > 0 && model.DynLimit > extent.Positions ? model with { DynLimit = extent.Positions } : model;
    }

    /// <summary>The step that evaluates <paramref name="value"/> into a local of the statement, registered at <paramref name="at"/> (as <see cref="Hold"/>'s), and the value it holds.</summary>
    private BoundHeldValue HoldValue(BoundExpr value, int? at = null, bool forFloatReceiver = false)
    {
        var state = ctx.Data.Procedure;
        var held = new BoundHeldValue(value, state.NextHeldValue(), state.ShowsValues.Over(false))
            { NativeArithmeticOperation = value.NativeArithmeticOperation, KeepsSignificance = forFloatReceiver };
        _ = window.RegisterAt(at, () => { state.PendingPreOps.Add(new BoundHoldValue(held)); return held; });
        return held;
    }

    /// <summary>Hold the sending operand of a MOVE to several receivers (ISO §2023:14.9.25.4 GR1's "temp"): <see cref="Hold"/>, but an item whose content its description may
    /// not admit, or may hold in more than one representation, is held as its CONTENT (<see cref="BoundHoldContent"/>), in an item of its own description. GR1 makes
    /// <c>MOVE a (b) TO b, c (b)</c> equivalent to <c>MOVE a (b) TO temp</c>, <c>MOVE temp TO b</c> and <c>MOVE temp to c (b)</c>, so each receiver is handed what a MOVE of the
    /// sending item to it alone would hand it: a group receiver the item's own characters, with "no conversion of data from one form of internal representation to another" (GR4),
    /// a receiver of the sender's own description its data "without change" (GR6c), and every other receiver the value, whose reference is then that receiver's own
    /// (§2023:14.6.13.2 GR2).</summary>
    /// <param name="op">The sending operand.</param>
    /// <param name="at">As <see cref="Hold"/>'s.</param>
    /// <param name="forFloatReceiver">As <see cref="Hold"/>'s.</param>
    /// <param name="extent">As <see cref="Hold"/>'s.</param>
    internal BoundOperand? HoldSender(BoundOperand op, int? at, bool forFloatReceiver, HeldExtent extent) =>
        op is BoundFieldOperand { Place: var item } && ContentMayBeInvalid(item)
            ? HoldContent(item, SenderTag, item.NamedItem.DisplayName, at) is { } held ? new BoundFieldOperand(held) : null
            : Hold(op, SenderTag, at, forFloatReceiver, extent);

    private const string SenderTag = "move";

    /// <summary>Hold an EVALUATE statement's selection subject (ISO §2023:14.9.13.4 GR3): <see cref="Hold"/>, but for an item whose content its description may not
    /// admit, a numeric, boolean or numeric-edited one, which is held as its CONTENT (<see cref="BoundHoldContent"/>). Each WHEN phrase then refers to that content under
    /// the rule of the condition it forms: a class condition tests it and is excepted from EC-DATA-INCOMPATIBLE (§2023:14.6.13.2 GR1, GR2), a relation or sign condition
    /// refers to its value and sets the condition if the content is not valid, and only when it is evaluated ("If the content of a sending operand is not referenced by a
    /// given execution of a statement, any incompatible data in that operand is not detected", §2023:14.6.13.2).
    /// <para><paramref name="assigned"/>: GR3a assigns identifier-1 "the value and class of the data item" at the beginning, a reference to its value whatever phrase is
    /// selected later. It is false where every object paired with the subject is a partial expression (or ANY, which reads nothing): "the corresponding selection subject is
    /// treated as though it were specified by the word TRUE" (§2023:14.9.13.3 SR8), and the subject is an operand of the conditions the objects stand for.</para></summary>
    /// <param name="op">The subject as bound.</param>
    /// <param name="written">The subject as the source writes it, which a diagnostic about the held item names.</param>
    /// <param name="assigned">Whether the statement refers to the subject's value at its beginning, so that invalid content
    /// is detected there.</param>
    /// <param name="checksContent">Checking for a condition the reference can set is enabled at the statement, so the reference GR3a makes is made.</param>
    /// <param name="standsUnchanged">Nothing stores into the subject's storage while the statement compares it.</param>
    internal BoundOperand? HoldSubject(BoundOperand op, string written, bool assigned, bool checksContent, bool standsUnchanged)
    {
        if (op is BoundComputedOperand { EnclosedOperand: BoundFieldOperand enclosed } parenthesized && ContentMayBeInvalid(enclosed.Place))
            return HoldSubjectContent(enclosed.Place, written, assigned, checksContent) is { } inside ? parenthesized with { Expr = new BoundNumRef(inside) } : null;
        if (op is not BoundFieldOperand { Place: var item } || !ContentMayBeInvalid(item)) return Hold(op, SubjectTag, extent: new HeldExtent(standsUnchanged));
        return HoldSubjectContent(item, written, assigned, checksContent) is { } held ? new BoundFieldOperand(held) : null;
    }

    private const string SubjectTag = "evaluate";

    /// <summary>An elementary operand whose content its description may not admit: §2023:14.6.13.2 GR1 to GR4 speak of a boolean, a numeric and a numeric-edited item. Asked of the
    /// operand as it is referenced: a slice of a boolean item is boolean, a slice of a numeric or numeric-edited one is characters (§2023:8.4.3.3.4 GR6), and the length, fixed or
    /// known at run time, is no part of the question.</summary>
    private static bool ContentMayBeInvalid(Place place) => place switch
    {
        TableAllPlace => false,
        RefModPlace slice => slice.Category == PicCategory.Boolean,
        _ => place.Item is { IsGroup: false, Pic: { Category: PicCategory.Numeric or PicCategory.Boolean or PicCategory.NumericEdited, Usage: not Usage.Index } },
    };

    /// <summary>The item of <paramref name="item"/>'s own description that takes its content at the place <paramref name="at"/> among the statement's pre-operations; null when
    /// it has no description to hold it by.</summary>
    private Place? HoldContent(Place item, string tag, string written, int? at) =>
        window.RegisterAt(at, () => OfPlace(item) is { } model ? FreezeAs(new BoundFieldOperand(item), model, tag, written, content: true) : null);

    private Place? HoldSubjectContent(Place item, string written, bool assigned, bool checksContent)
    {
        if (HoldContent(item, SubjectTag, written, at: null) is not { } held) return null;
        if (!assigned || !checksContent) return held;
        // The reference GR3a makes, under the check of the item's class. A numeric-edited item's value is referred to by a de-editing MOVE alone (§2023:14.6.13.2 GR4).
        if (held.Item.Pic!.Category == PicCategory.Numeric) _ = HoldValue(new BoundNumRef(held));
        else if (held.Item.Pic.Category == PicCategory.Boolean) _ = Freeze(new BoundFieldOperand(held), SubjectTag);
        return held;
    }

    /// <summary>The body of <see cref="Materialize"/>: the intermediate and its stores, appended.</summary>
    private Place? Freeze(BoundOperand op, string tag) =>
        Model(op) is { } model ? FreezeAs(op, model, tag) : null;

    /// <summary>A non-figurative literal held in an item of its own description: the implicit record
    /// of <c>WRITE FILE file-name-1 FROM literal-1</c> and <c>REWRITE FILE …</c>, which §2023:14.9.51.4 GR8c and
    /// §2023:14.9.35.4 GR9a (§2002:14.8.47.3 GR5c, §2002:14.8.33.3 GR8c) describe "as though implicit-record-1 were a record
    /// description entry … having the same class, category, usage, and length as literal-1". The returned place is the
    /// item the literal is MOVEd into (a pre-op, ahead of the carrying statement) and whose image the statement releases.
    /// <see cref="Materialize"/> leaves a literal alone: its callers hold a value against a later change, which
    /// a literal's cannot suffer. A zero-length literal is held in a dynamic-length item (§2023:8.5.1.10) whose current length
    /// is 0: §2023:14.9.51.4 GR14 sizes the record from the literal's own length and a length-0 record is legal.
    /// A boolean literal is <c>PIC 1(n)</c> with the USAGE DISPLAY a missing USAGE clause implies (§2023:13.18.24.4 GR2c,
    /// §2023:13.18.60.3 SR13b): one character position per digit, never the packed USAGE BIT.</summary>
    internal Place? MaterializeLiteral(BoundStringLiteral literal, string tag)
    {
        var (category, usage) = literal.Category switch
        {
            PicCategory.National => (PicCategory.National, Usage.National),
            PicCategory.Boolean => (PicCategory.Boolean, Usage.Display),
            _ => (PicCategory.Alphanumeric, Usage.Display),
        };
        var model = new DataItem
        {
            Level = 1, CobolName = "__LITERAL-MODEL", ClrName = "__literalModel",
            Pic = new PicInfo(category, usage, Length: Math.Max(literal.Value.Length, 1), Digits: 0, Scale: 0, Signed: false),
        };
        return window.RegisterAt(null, () => FreezeAs(literal, new TempModel(model, DynLimit: literal.Value.Length == 0 ? 1 : 0), tag));
    }

    /// <summary>The body of <see cref="Freeze"/> once the intermediate's description is known.</summary>
    /// <param name="op">The operand whose value is stored.</param>
    /// <param name="model">The description the intermediate takes.</param>
    /// <param name="tag">The word that tells the temporary's name from the others'.</param>
    /// <param name="written">As <see cref="CompilerTemps.Create"/>'s.</param>
    /// <param name="content">Hold the item's content, not its value (<see cref="BoundHoldContent"/>).</param>
    private Place? FreezeAs(BoundOperand op, TempModel model, string tag, string? written = null, bool content = false)
    {
        var temp = ctx.Data.Temps.Create(model.Item, "__SENDVAL-", "__sendval", tag, written);
        // GR1's other sentence, for a group whose extent is decided at run time: "The length of the data item
        // referenced by identifier-1 is evaluated only once, immediately before the data is moved to the first of
        // the receiving operands", and the paragraph after it names the mechanism, "The evaluation of the length
        // of identifier-1 or identifier-2 may be affected by the DEPENDING ON phrase of the OCCURS clause". The
        // clone carries the description, so it has to carry the control value too.
        if (!FreezeOdoExtent(temp, model.Item, tag)) return null;
        // The run-time-length attributes are not part of the cloned description (Temps.Create copies the
        // PICTURE and the description clauses); §2023:8.5.1.10 is a storage property, set here for the carrier shapes.
        // DynLimit 0 means "this clone is FIXED-length", not "a maximum size of zero": the two are different
        // facts and DynMaxSize carries only the second (§2023:8.5.1.10.1), so a fixed-length clone keeps the real
        // default rather than being stamped with a bound no rule gives it.
        temp.IsDynamicLength = model.DynLimit > 0;
        if (temp.IsDynamicLength) temp.DynMaxSize = model.DynLimit;
        temp.HeldInPlace = model.InPlace;
        if (ctx.Refs.Places.ResolveItem(temp) is not { } place) return null;
        // The store is a plain BoundMove, not a re-entry into MoveBinder.BindMoveOf: the statement's own syntax
        // rules (the SR5 edition gates, the Table-16 legality, SR2's strong-typing check, SR9's §2023:8.5.1.12
        // compatibility screen) are about the operands the programmer wrote and have already been applied to
        // them; re-running them against the implementor's intermediate would report the same source twice and,
        // for a strongly-typed sender, whose clone is a different strongly-typed item (it carries the type-name,
        // but is not the sender's declaration), report a violation that no rule
        // states. The move itself is an identity copy by construction (the temp's description is the sender's).
        // An index data item is stored by SET, never by MOVE. A USAGE INDEX item is class index, not
        // category numeric (§2023:13.16.3 SR10): §2023:14.9.39.4 GR2b is what stores a value into one, and a MOVE into it is not that
        // store: an index clone filled by a MOVE would hold no value, and `EVALUATE IDA WHEN I2 WHEN I1` would take
        // WHEN OTHER. The identity copy of an index data item into its own class-index clone is the SET it names.
        if (content && op is BoundFieldOperand { Place: var source })
        {
            if (model.Item.Pic is { Category: PicCategory.Numeric } && !ctx.Edition.OnTrial) ctx.Data.Temps.ContentClones.Add((temp, model.Item));
            ctx.Data.Procedure.PendingPreOps.Add(new BoundHoldContent(source, place));
        }
        else ctx.Data.Procedure.PendingPreOps.Add(IdentityStore(op, model.Item, place));
        return place;
    }

    /// <summary>The identity copy of <paramref name="op"/> into its own clone <paramref name="place"/>: a MOVE for
    /// every item MOVE can store unchanged, and the SET that names the copy for the classes MOVE does not store.
    /// <para>A numeric-edited item is copied as its CONTENT. A MOVE between two numeric-edited items de-edits and edits again
    /// (§2023:14.9.25.4 GR5), which changes content its picture would not produce ("007" in a PIC ZZ9 item becomes "  7")
    /// and sets EC-DATA-INCOMPATIBLE for it (§2023:14.6.13.2 GR4), although what reads the clone may refer to its characters alone. The
    /// MOVE that de-edits the clone, if one does, is the one that refers to its value.</para>
    /// <para>A class-pointer or object-reference item is stored by SET, never by MOVE, like an index data item. A pointer, program-pointer, function-pointer or object reference is not a
    /// MOVE operand (§2023:14.9.25.3 SR1: "The class of identifier-1 or identifier-2 shall not be index, message-tag,
    /// object, or pointer"); §2023:14.9.39 Format 7 (data-pointer), Format 8
    /// (function-pointer), Format 9 (program-pointer) and Format 5 (object-reference) are what store a value into
    /// one. A MOVE into the clone would store nothing: after `SET P TO ADDRESS OF B`, `EVALUATE P WHEN Q … WHEN P …`,
    /// a subject read by two arms and hence materialized (§2023:14.9.13.4 GR3), would compare a null clone and take
    /// WHEN OTHER.</para></summary>
    private static BoundStatement IdentityStore(BoundOperand op, DataItem model, Place place) =>
        (op, model.Pic?.Usage) switch
        {
            (BoundFieldOperand { Place: var src }, _) when model is { IsGroup: false, Pic.Category: PicCategory.NumericEdited } => new BoundHoldContent(src, place),
            (BoundFieldOperand { Place: var src }, Usage.Index) =>
                new BoundSetTo([new SetPlaceTarget(place)], new BoundNumRef(src), ValueIsArithmeticExpression: false),
            (BoundFieldOperand { Place: var src }, Usage.Pointer) =>
                new BoundSetPointer([new BoundPointerReceiver(place, null)], src, ToNull: false),
            (BoundFieldOperand { Place: var src }, Usage.ProgramPointer) =>
                new BoundSetProgramPointer([place], src, ToNull: false),
            (BoundFieldOperand { Place: var src }, Usage.FunctionPointer) =>
                new BoundSetFunctionPointer([place], src, ToNull: false) { IsInternalCopy = true },
            (BoundFieldOperand { Place: var src }, Usage.ObjectReference) =>
                new BoundSetObjectRef([place], src, SourceIsNull: false, SourceIsSelf: false),
            _ => new BoundMove(op, [place]),
        };

    /// <summary>
    /// <b>The truth-value arm: the condition→boolean bridge</b>. ISO §2023:14.9.13.4 GR3's
    /// stem assigns every selection subject its value "at the beginning of the execution of the EVALUATE
    /// statement", and GR3 e) says what a condition subject is assigned: "Any selection subject specified by
    /// condition-1 is assigned a truth value according to the rules for evaluating conditional expressions".
    /// <see cref="Materialize"/> holds a value, not a truth value (<see cref="BoundCondition"/>
    /// and <see cref="BoundBoolExpr"/> are separate hierarchies); this arm holds a condition subject's truth value, so the
    /// condition is not re-evaluated once per WHEN.
    /// <para>The intermediate result item for a truth value is a one-position boolean item: §2023:8.8.4.3.4 GR1
    /// ("Boolean-expression-1 evaluates true if the result of the expression is 1") reads exactly such an item, so
    /// the store (<c>IF condition-1 → B"1" ELSE B"0"</c>, a statement-scoped PRE-op on the same
    /// <c>ProcedureBindState.PendingPreOps</c> list, so it lands at the same "beginning of the execution" position as a
    /// value subject's store) and the read-back (<see cref="BoundBooleanCondition"/> over
    /// <see cref="BoundBoolRef"/>) are both ordinary nodes the emitter already renders. No new bound leaf.</para>
    /// <para>User-defined-function activations inside the condition stay on the pending list ahead of this
    /// store (they registered while the condition bound), so the statement hoist runs each of them once, before
    /// the truth value is computed from their temps: the exact §2023:8.4.3.2.4 GR1 cardinality for a window evaluated
    /// once per statement. A non-first AND, OR or XOR operand's activations were already attached per evaluation by
    /// <c>ConditionBinder.BindFlatSequence</c> and travel inside the stored condition (§2023:8.8.4.13 GR2).</para>
    /// <para>An already-diagnosed <see cref="BoundConditionError"/> is returned as it stands.</para>
    /// </summary>
    internal BoundCondition MaterializeTruth(BoundCondition truth, string tag)
    {
        if (truth is BoundConditionError) return truth;
        var model = new DataItem
        {
            Level = 1, CobolName = "__SENDTRUTH", ClrName = "__sendtruth",
            Pic = new PicInfo(PicCategory.Boolean, Usage.Display, Length: 1, Digits: 0, Scale: 0, Signed: false),
        };
        var temp = ctx.Data.Temps.Create(model, "__SENDTRUTH-", "__sendtruth", tag);
        if (ctx.Refs.Places.ResolveItem(temp) is not { } place) return truth;
        ctx.Data.Procedure.PendingPreOps.Add(new BoundIf(truth, [StoreBit(place, "1")], [StoreBit(place, "0")]));
        return new BoundBooleanCondition(new BoundBoolRef(place));

        static BoundStatement StoreBit(Place p, string bit) => new BoundComputeBoolean(new BoundBoolLiteral(bit), [p]);
    }

    /// <summary>The boolean-expression arm: store a boolean expression's value, of
    /// <paramref name="positions"/> boolean positions (§2023:8.8.2 GR10, "the number of boolean positions of the
    /// larger item referenced"), into an intermediate boolean item, as a PRE-op on the same
    /// <c>ProcedureBindState.PendingPreOps</c>, so a function argument that is a boolean expression is evaluated at its place
    /// in the argument list (§2023:8.4.3.2.4 GR2) and not after a later argument's activation changed an item it reads.
    /// The store is COMPUTE Format 2's (<see cref="BoundComputeBoolean"/>), the channel a boolean expression has
    /// and <see cref="Materialize"/> deliberately does not reach. Null when the item cannot be resolved.</summary>
    internal Place? MaterializeBoolean(BoundBoolExpr expr, int positions, string tag, int? at = null) =>
        window.RegisterAt(at, () => FreezeBoolean(expr, positions, tag));

    private Place? FreezeBoolean(BoundBoolExpr expr, int positions, string tag)
    {
        var model = new DataItem
        {
            Level = 1, CobolName = "__SENDBOOL", ClrName = "__sendbool",
            Pic = new PicInfo(PicCategory.Boolean, Usage.Display, Length: positions, Digits: 0, Scale: 0, Signed: false),
        };
        var temp = ctx.Data.Temps.Create(model, "__SENDBOOL-", "__sendbool", tag);
        if (ctx.Refs.Places.ResolveItem(temp) is not { } place) return null;
        ctx.Data.Procedure.PendingPreOps.Add(new BoundComputeBoolean(expr, [place]));
        return place;
    }

    /// <summary>
    /// <b>The extent freeze</b>: §2023:14.9.25.4 GR1's "The length of the data item referenced by identifier-1 is
    /// evaluated only once, immediately before the data is moved to the first of the receiving operands", for the
    /// one shape whose length is a run-time value the clone can hold: an <c>OCCURS … DEPENDING ON</c> table
    /// (§2023:13.18.38 Format 2) beneath the sending group. §2023:13.18.38.4 GR8a makes the group's extent "only that part
    /// of the table area that is specified by the value of the data item referenced by data-name-1", so the
    /// intermediate's own extent has to be pinned to data-name-1's value at the hoist, not to whatever the value
    /// has become after the first receiver was stored.
    ///
    /// <para><b>What it does.</b> For every cloned node whose model carries a resolved DEPENDING item, a second
    /// compiler temp is minted from data-name-1's own description, a store of data-name-1 into it is registered as
    /// a PRE-op <i>ahead of</i> the group store (<see cref="Materialize"/> adds the group store after this call
    /// returns, so the order is the rule's own: freeze the length, then move the data), and the clone's
    /// <see cref="OccursSpec.Depending"/> is repointed at it, which is what <c>PlaceBuilder.WrapIfOdoGroup</c>
    /// reads to build the GR8 extent slice, so the temp's every use inherits the frozen length with no second
    /// mechanism. The clone's <see cref="OccursSpec.DependingOperand"/> deliberately stays data-name-1 as written: it
    /// is a description-clause fact (the temp's description is identifier-1's, §2023:14.9.25.4 GR1), nothing re-resolves
    /// a name after <c>OdoResolvePass</c>, and the resolved item is the only thing the extent is read from.</para>
    ///
    /// <para><b>Case:</b> a 3-of-5 <c>OCCURS 1 TO 5 DEPENDING ON N</c> group into
    /// <c>N, Z</c> where <c>N</c> is the first receiver gives <c>Z=[1    ]</c> unfrozen (the second receiver sees a
    /// ONE-occurrence group) and gives <c>Z=[125  ]</c> once the extent is frozen.</para>
    ///
    /// <para>Returns <see langword="false"/> when data-name-1 cannot be resolved to a place of its own (it is
    /// within a table, so a reference to it needs subscripts this hoist has none of): the caller then leaves the
    /// operand un-materialized rather than freezing it at a length no rule gives.</para>
    /// </summary>
    private bool FreezeOdoExtent(DataItem temp, DataItem model, string tag)
    {
        if (model.OccursSpec is { Depending: { } dep } && temp.OccursSpec is { } clonedSpec)
        {
            if (ctx.Refs.Places.ResolveDepending(model.OccursSpec) is not { } depPlace) return false;
            var frozen = ctx.Data.Temps.Create(dep, "__SENDODO-", "__sendodo", tag);
            if (ctx.Refs.Places.ResolveItem(frozen) is not { } frozenPlace) return false;
            ctx.Data.Procedure.PendingPreOps.Add(new BoundMove(new BoundFieldOperand(depPlace), [frozenPlace]));
            clonedSpec.Depending = frozen;
            clonedSpec.DependingOccurrence = ClauseOccurrence.None;   // the frozen copy is one scalar, whatever occurrence the model's object was
        }
        // The clone is node-for-node the model's (CompilerTemps.CloneNode walks Children in order), so the
        // parallel walk is exact; the bound is defensive only.
        for (int i = 0; i < model.Children.Count && i < temp.Children.Count; i++)
            if (!FreezeOdoExtent(temp.Children[i], model.Children[i], tag)) return false;
        return true;
    }

    /// <summary>The held form of a table(ALL) function argument (ISO §2023:8.4.3.2.4 GR2, §2023:15.3): copy the elements
    /// <paramref name="all"/> enumerates into a compiler-temporary table of the element's own description, as a PRE-op placed at
    /// <paramref name="at"/> (<see cref="OperandEvaluationWindow.RegisterAt"/>), and answer the enumeration over that table. §2023:15.3 makes <c>T (ALL)</c> "as if each
    /// table element associated with that subscript position were specified" - a sequence of arguments, each evaluated where it
    /// stands in the list - so a later argument's activation may not be the first to read the table. The copy is
    /// <see cref="BoundHoldTableAll"/>: one flat level in enumeration order, whatever the number of ALL levels, of the product of
    /// the levels' maxima (an OCCURS DEPENDING level counts at most its maximum, so no allocation exceeds the table it copies),
    /// and, when a range is a run-time value, the number of elements the copy counted in a numeric temporary the held enumeration
    /// ranges over (<see cref="AllCount.Odo"/>). A dynamic-capacity level has no allocated maximum (and a product of maxima may pass what one
    /// fixed table holds), so either makes the held table a dynamic-capacity one whose capacity the copy sets (§2023:8.5.1.9). Null - nothing
    /// held - for an element <see cref="Model"/> gives no description.</summary>
    internal Place? MaterializeTableAll(TableAllPlace all, string tag, int? at = null) =>
        window.RegisterAt(at, () => FreezeTableAll(all, tag));

    private Place? FreezeTableAll(TableAllPlace all, string tag)
    {
        if (HoldTableAll(all, tag, copy: null) is not { } held) return null;
        ctx.Data.Procedure.PendingPreOps.Add(held.Hold);
        return held.Held;
    }

    /// <summary>The held form of <paramref name="all"/> (<see cref="MaterializeTableAll"/>) as its enumeration over the temporary table and the
    /// <see cref="BoundHoldTableAll"/> that fills it, for the caller to place: the pending list (<see cref="FreezeTableAll"/>), or a VALIDATE
    /// condition's evaluation steps, whose element store is <paramref name="copy"/> (given the source element's place and the held element's;
    /// null for the identity copy) and reads each element's default where one is established (§2023:13.18.17.4 GR1,
    /// <c>ValidateBinder.ReadOf</c>). A reference-modified argument views each element (<c>IntrinsicBinder</c>; §2023:8.4.3.3.4 GR5), so the
    /// whole elements are held and each held element is viewed the same way: a table of the modification's own description would be a
    /// table of run-time-length items. Null as <see cref="MaterializeTableAll"/> is.</summary>
    internal (TableAllPlace Held, BoundHoldTableAll Hold)? HoldTableAll(TableAllPlace all, string tag, Func<Place, Place, BoundStatement>? copy)
    {
        if (all.Element is RefModPlace refMod)
        {
            var whole = refMod.Inner is NumericImagePlace or GroupImagePlace or NatImagePlace or BitImagePlace ? ((PlaceDecorator)refMod.Inner).Inner : refMod.Inner;
            if (HoldTableAll(new TableAllPlace(whole, all.Indices, all.Counts), tag, copy) is not { } wholeHeld) return null;
            var heldCell = wholeHeld.Held.Element;
            var view = ctx.Refs.RefMods.RefModView(heldCell.Item, heldCell, new RefModSpec(refMod.Start, refMod.Length, refMod.AllowZeroLength));
            return (new TableAllPlace(view, wholeHeld.Held.Indices, wholeHeld.Held.Counts), wholeHeld.Hold);
        }
        long capacity = 1;
        bool dynamic = false;
        foreach (var level in all.Counts)
        {
            long max = level switch
            {
                AllCount.Fixed f => f.Occurs,
                AllCount.Odo o => o.MaxOccurs,
                AllCount.ReportDepending d => d.MaxOccurs,
                _ => 0,   // a dynamic-capacity level has no allocated maximum
            };
            // A level with no allocated maximum, or a product past what one fixed table holds, is held in a dynamic-capacity table.
            if (max < 1 || (capacity *= max) > int.MaxValue) { dynamic = true; break; }
        }
        var element = new BoundFieldOperand(all.Element);
        if (Model(element) is not { } model) return null;
        var table = ctx.Data.Temps.CreateTable(model.Item, dynamic ? null : (int)capacity, "__HELDALL-", "__heldall", tag, out var cell);
        cell.IsDynamicLength = model.DynLimit > 0;   // the run-time-length attributes are no part of the cloned description (Freeze)
        if (cell.IsDynamicLength) cell.DynMaxSize = model.DynLimit;
        var held = new LocalVector(new StatementLocal(StatementLocalRole.HeldTableAllIndices, table.Uid.Number));
        // A compiler temporary always resolves; returning null here would quietly leave the argument un-held, so it throws.
        if (ctx.Refs.Places.ResolveItemAt(cell, [new PositionLocalElement(held, 0)]) is not { } heldElement)
            throw new InvalidOperationException($"SendingValueTemp: the held table(ALL) cell '{cell.DisplayName}' did not resolve to a place");
        Place? count = null;
        AllCount heldCount;
        if (dynamic)
        {
            // A dynamic-capacity table's count is its current capacity, which the holder sets to the number of elements it counted.
            if (ctx.Refs.Places.CurrentOccurrenceCount(cell, []) is not { } capacityCount)
                throw new InvalidOperationException($"SendingValueTemp: the held dynamic-capacity table '{cell.DisplayName}' has no current-capacity count");
            heldCount = capacityCount;
        }
        else if (all.StaticCount is { } fixedCount) heldCount = new AllCount.Fixed((int)fixedCount);
        else
        {
            var numberModel = new DataItem
            {
                Level = 1, CobolName = "__HELDALLN", ClrName = "__heldalln",
                Pic = new PicInfo(PicCategory.Numeric, Usage.Display, Length: 10, Digits: 10, Scale: 0, Signed: false),
            };
            var number = ctx.Data.Temps.Create(numberModel, "__HELDALLN-", "__heldalln", tag);
            if (ctx.Refs.Places.ResolveItem(number) is not { } numberPlace)
                throw new InvalidOperationException($"SendingValueTemp: the held table(ALL) count '{number.DisplayName}' did not resolve to a place");
            (count, heldCount) = (numberPlace, new AllCount.Odo(numberPlace, 0, (int)capacity));
        }
        var heldAll = new TableAllPlace(heldElement, held, [heldCount]);
        return (heldAll, new BoundHoldTableAll(all, heldAll, count, copy?.Invoke(all.Element, heldElement) ?? IdentityStore(element, model.Item, heldElement)));
    }

    /// <summary>The intermediate result item's description: the cloned model plus, for a run-time-length
    /// carrier, its §2023:8.5.1.10 limit (0 = a fixed-length clone). Null when the operand is not materialized.</summary>
    private readonly record struct TempModel(DataItem Item, int DynLimit, bool InPlace = false);

    /// <summary>The one description derivation: every <see cref="BoundOperand"/> leaf is named, so a leaf
    /// added later is a compile error here rather than a silent fall-through to "no hoist".</summary>
    private TempModel? Model(BoundOperand op) => op switch
    {
        // §2023:8.3.3.6.4 GR2 sizes a figurative / ALL "literal" from the receiver, and §2023:14.9.25.4 GR1's antecedent
        // names neither; a literal's value cannot change. No description of their own ⇒ no intermediate.
        BoundNumericLiteral or BoundStringLiteral or BoundFigurative or BoundAllLiteral => null,
        BoundOperandError => null,                 // already diagnosed
        BoundPredefinedNull => null,               // §2023:8.4.3.10.1: a predefined address, no storage to change
        BoundBoolOperand => null,                  // the §2023:8.8.2 boolean-expression channel (COMPUTE Format 2)
        // An address-identifier is "a unique data item of class pointer" created at the reference
        // (§2023:8.4.3.11.4 GR1 / §2023:8.4.3.13.4 GR1): it has no storage an earlier store could change.
        BoundAddressOperand => null,
        BoundFieldOperand f => OfPlace(f.Place),
        BoundCurrentRecord cr => OfPlace(cr.Area),
        BoundComputedOperand c => OfComputed(c),
        // Every leaf of the closed hierarchy is named above and no discard arm stands beside them, so a new operand form is
        // CS8509 here, never a silent "no hoist".
    };

    /// <summary>A data item's intermediate: the item's own description, or §2023:8.4.3.3.4 GR6's "unique data item"
    /// for a reference-modified one.</summary>
    private TempModel? OfPlace(Place place)
    {
        // A reference modifier's LENGTH is an arithmetic expression (§2023:8.4.3.3.3 SR4) (a run-time value) so the
        // unique data item GR6 describes is carried by a run-time-length item, whose current length is the slice
        // length (§2023:8.5.1.10.4). Its class/category/usage are GR6's, read through the one reader.
        if (place is RefModPlace rm)
            return CharacterCarrier("__SENDVAL-REFMOD", "__sendvalRefMod", rm.Category, UsageOf(rm.Inner.Item),
                // The capacity is counted in the positions reference modification indexes (§2023:8.4.3.3.4 GR5a),
                // through the one reader, never in the item's character OCCUPANCY. A slice of a
                // USAGE BIT item may be up to its boolean-position count long and a slice of a DYNAMIC LENGTH item
                // up to its §2023:13.18.19.4 GR2 LIMIT, both of which ImageWidth answers with a smaller number (1 and 0),
                // which would make the intermediate truncate the value it exists to preserve. An ANY LENGTH item's
                // description fixes no bound at all (§2023:13.18.2.4 GR1b): its slice's capacity is the carrier's
                // ceiling, never the one position its PICTURE spells.
                limit: Math.Max(1, rm.MaximumInnerPositions));
        // A level-66 THROUGH item "defines an alphanumeric group item" (§2023:13.18.45.4 GR2), whose entry has no subordinates to clone: its intermediate is an
        // alphanumeric group of the storage bytes it spans, so a receiver of the held value is moved a group as it is from the item itself.
        if (place.Undecorated is RenamesPlace alias)
            return new TempModel(CompilerTemps.AlphanumericGroup(alias.Widths.Sum()), DynLimit: 0);
        var item = place.Item;
        // An ANY LENGTH item's PICTURE states one position and not its length: its description is "n repetitions of the picture symbol … where n is
        // the length of the corresponding argument" (§2023:13.18.2.4 GR1b), a run-time value, so its intermediate is the run-time-length carrier. A
        // clone of the PICTURE would hold its first character.
        if (item is { IsAnyLength: true, Pic: { } anyLength })
            return CharacterCarrier("__SENDVAL-ANYLENGTH", "__sendvalAnyLength", anyLength.Category, UsageOf(item), WiseOwl.Cobol.Runtime.Values.Text.CobolDynString.MaxLength);
        // A dynamic-length elementary sender is frozen exactly, by the carrier the standard defines for it:
        // §2023:8.5.1.10.4 ("A dynamic-length elementary item that is used as a sending operand … is treated as a
        // fixed-length data item whose length is the dynamic-length elementary item's current length") so the
        // intermediate is a dynamic-length item of the same limit, and GR1's "The length of the data item
        // referenced by identifier-1 is evaluated only once" holds for it.
        if (item is { IsDynamicLength: true, IsGroup: false })
            return new TempModel(item, DynLimit: Math.Max(1, item.DynMaxSize));
        // An alphanumeric-edited or national-edited sender is held as the characters it contains, never re-edited.
        // The identity copy into the intermediate is a MOVE, and a MOVE into an item whose PICTURE carries
        // insertion characters edits (§2023:14.9.25.4 GR6, "along with any editing specified for, or de-editing implied by"), so a
        // temp cloned with the sender's mask would put the already-inserted blank or slash through the mask a second
        // time, and `MOVE SXE (PIC XBX, "A B") TO RX RX2` would store "A" in both receivers where GR1 moves "the content
        // of the data item referenced by identifier-1" to each. The intermediate result item's description is the implementor's
        // (§2023:14.9.25.4 GR1, "temp is an intermediate result item provided by the implementor"), so it is the
        // unedited item of the sender's category, usage and length: the copy is exact and the second move reads
        // the same characters the sender holds. (The sender's own validity against each receiver was screened on the
        // written statement, §2023:14.9.25.3 SR6 and Table 16.)
        if (item.Pic is { IsCharacterEdited: true } edited)
            return new TempModel(new DataItem
            {
                Level = 1, CobolName = "__SENDVAL-UNEDITED", ClrName = "__sendvalUnedited",
                Pic = new PicInfo(edited.Category, edited.Usage, edited.Length, Digits: 0, Scale: 0, Signed: false),
            }, DynLimit: 0);
        return new TempModel(item, DynLimit: 0);
    }

    /// <summary>The intermediate result item of a function-identifier's returned value of a character category: an alphanumeric / national /
    /// boolean result has a run-time length (FUNCTION TRIM's is its argument's content, CONCAT's the sum of its
    /// arguments') and takes the §2023:8.5.1.10.4 carrier. A counter register is the data item its rules describe.</summary>
    private TempModel? OfComputed(BoundComputedOperand c)
    {
        // A counter register is the unsigned integer data item §2023:8.4.3.14.4 GR1 and §2023:8.4.3.15.4 GR1 describe, so its intermediate has
        // that description and moves its digits, never a function value's literal form.
        if (AlgebraicRanges.CounterRegisterDescription(c.Expr) is { } counter)
            return new TempModel(new DataItem { Level = 1, CobolName = "__SENDVAL-COUNTER", ClrName = "__sendvalCounter", Pic = counter }, DynLimit: 0);
        // §2023:15.2 classifies every function; the bound node carries the call's resolved category (BoundIntrinsicCall.ResultCategory, never the declared column, for the
        // twenty argument-typed rows). A numeric value has no description to be held by: Hold keeps it in its own carrier, and MaterializeFor moves it into a formal's.
        if (c.Expr is not BoundIntrinsicCall { ResultCategory: not PicCategory.Numeric and var cat })
            throw new InvalidOperationException("SendingValueTemp: a numeric value was to be materialized in an item; it is held in its own carrier (Hold)");
        return CharacterCarrier("__SENDVAL-FNS", "__sendvalFns", cat, CompilerTemps.CharacterUsage(cat), WiseOwl.Cobol.Runtime.Values.Text.CobolDynString.MaxLength);
    }

    /// <summary>The run-time-length carrier of characters (<see cref="CompilerTemps.CharacterCarrier"/>) and its §2023:8.5.1.10 limit: the intermediate of a reference-modified sender,
    /// an ANY LENGTH item and a character function's result.</summary>
    private static TempModel CharacterCarrier(string cobolName, string csName, PicCategory category, Usage usage, int limit) =>
        new(CompilerTemps.CharacterCarrier(cobolName, csName, category, usage), DynLimit: limit);

    /// <summary>The usage the §2023:8.4.3.3.4 GR6 unique data item inherits ("the same class, category, and usage as
    /// that defined for identifier-1"), through the one §2023:8.5.2.1 usage reader.
    /// <para>Not <c>inner.Pic?.Usage ?? Usage.Display</c>. §2023:8.4.3.3.3 SR5 permits reference modification of "a data item of class alphanumeric, boolean, or
    /// national", so identifier-1 may be a GROUP-USAGE NATIONAL group, whose <c>Pic</c> is null and whose usage
    /// is NATIONAL (§2023:13.18.29.4 GR2b), and the raw <c>Pic</c> read would give its intermediate usage DISPLAY beside
    /// the category NATIONAL <see cref="RefModPlace.Category"/> already answers: one item, two usages. The
    /// reader settles it once. DISPLAY remains the fallback for the shapes §2023:8.5.2.1 states no usage for (a
    /// strongly-typed or variable-length group), where GR6 still owes the intermediate one.</para></summary>
    private static Usage UsageOf(DataItem inner) => ItemCategory.UsageOf(inner) ?? Usage.Display;
}
