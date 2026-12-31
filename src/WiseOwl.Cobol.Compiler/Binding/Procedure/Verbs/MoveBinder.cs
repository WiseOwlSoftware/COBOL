// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using Antlr4.Runtime;
using WiseOwl.Cobol.Compiler.Binding.Bound.Rules;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Oo;
using WiseOwl.Cobol.Compiler.Binding.StatementRules;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Runtime.Values;
using WiseOwl.Cobol.Runtime.Values.Numeric;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

using Core = CobolParserCore;

/// <summary>
/// The syntax rules one verb's <c>… FROM {identifier-1 | literal-1}</c> phrase carries in addition to the MOVE
/// statement's own: one row per verb, read by <see cref="MoveBinder.BindFromPhrase"/>.
///
/// <para>The columns are sets and nullable clauses, not flags, because the three verbs' rules genuinely
/// differ and a scalar "the function must be alphanumeric" column would reject legal source: RELEASE
/// (§2023:14.9.32.3 SR2) and WRITE (§2023:14.9.51.3 SR4) admit an alphanumeric or national function, REWRITE
/// (§2023:14.9.35.3 SR9) also admits a BOOLEAN one, and only RELEASE (§2023:14.9.32.3 SR4) forbids a zero-length
/// literal-1. Adding the next FROM phrase is a row here, not another screen.</para>
/// </summary>
/// <param name="Statement">How the statement names itself in a diagnostic, <c>RELEASE … FROM</c>.</param>
/// <param name="MoveRule">The clause making the phrase an implicit MOVE, plus the clause subjecting
/// identifier-1/literal-1 to the MOVE statement's own syntax rules; at COBOL-85 the general rule of the verb's I-O module that
/// makes the FROM phrase a MOVE followed by the verb.</param>
/// <param name="FunctionCategories">The result categories a function-identifier in this position may have, or
/// <see langword="null"/> where the verb states no such rule.</param>
/// <param name="FunctionRuleCite">The quoted rule behind <paramref name="FunctionCategories"/>, as the edition being compiled
/// numbers and words it: ANSI X3.23a-1989 added the same restriction to each 1985 FROM rule ("If identifier-1
/// is a function-identifier, it must reference an alphanumeric function", the first sentence of the syntax rule that also
/// forbids the record area), so the rule is in force at every edition and only its wording and number change. The category
/// set needs no edition arm: the national and boolean functions the 2023 sets add do not exist below COBOL-2002 (COBOL1502).</param>
/// <param name="ZeroLengthLiteralRuleCite">The quoted rule forbidding a zero-length literal-1, or
/// <see langword="null"/> where the verb states none.</param>
/// <param name="AreaVerb">The verb's place in <c>RecordAreaRule</c>: identifier-1 shall not be the file's record area
/// at the editions before COBOL-2014.</param>
/// <param name="IntrinsicOnlyBefore2014">True where the verb's COBOL-2002 function rule restricts only an INTRINSIC function
/// ("If identifier-1 references an intrinsic function and the FILE phrase is …", §2002:14.8.33.2 SR8 and SR9) and states no
/// unconditional function rule beside it: a user-defined function is then a sender the MOVE rules alone judge, until COBOL-2014
/// restates the rule for "a function" (§2023:14.9.35.3 SR8 and SR9). WRITE's 2002 SR4 is unconditional
/// ("If identifier-1 is a function-identifier"), so its rows are false, as is RELEASE's.</param>
/// <param name="FilePhrase">The statement's own syntax rules of the FILE phrase, or <see langword="null"/> for a row without
/// it. WRITE and REWRITE state the same sentences under different numbers, and each cites its own.</param>
internal sealed record FromPhraseRules(
    string Statement,
    EditionCite MoveRule,
    PicCategory[]? FunctionCategories,
    EditionCite? FunctionRuleCite,
    EditionCite? ZeroLengthLiteralRuleCite,
    RecordAreaVerb AreaVerb,
    bool IntrinsicOnlyBefore2014 = false,
    FilePhraseCites? FilePhrase = null)
{
    /// <summary>The <see cref="ImplicitMovePhrase"/> every move of this verb's FROM phrase carries at <paramref name="dialectLevel"/>
    /// for a file of <paramref name="organization"/>, citing the MOVE rule as the edition numbers it: the twin of
    /// <c>IntoPhraseRules.PhraseAt</c>.</summary>
    public ImplicitMovePhrase PhraseAt(int dialectLevel, FileOrganization organization) =>
        new(Statement, MoveRule.At(dialectLevel, organization));

    /// <summary>The function sentence every 1985 FROM rule opens with since ANSI X3.23a-1989, identical in the five I-O and
    /// sort-merge clauses that state it (§1985:VII.4.7.3 SR1 and its siblings).</summary>
    private const string Alphanumeric1985 =
        "\"If identifier-1 is a function-identifier, it must reference an alphanumeric function.\"";

    /// <summary>RELEASE (ISO §2023:14.9.32): the only FROM phrase carrying the zero-length-literal rule.</summary>
    public static readonly FromPhraseRules Release = new(
        "RELEASE FROM",
        new("ISO §2023:14.9.32.4 GR4a; §2023:14.9.32.3 SR3", "§1985:XI.4.2.4 GR3",
            Iso2002: "ISO §2002:14.8.30.3 GR4a; §2002:14.8.30.2 SR3", Iso2014: "ISO §2014:14.9.30.3 GR4a; §2014:14.9.30.2 SR3"),
        [PicCategory.Alphanumeric, PicCategory.National],
        new("ISO §2023:14.9.32.3 SR2 — \"If identifier-1 is a function-identifier, it shall reference an alphanumeric or "
            + "national function.\"",
            "§1985:XI.4.2.3 SR3 — " + Alphanumeric1985,
            Iso2002: "ISO §2002:14.8.30.2 SR2 — \"If identifier-1 is a function-identifier, it shall reference an alphanumeric or "
            + "national function.\"",
            Iso2014: "ISO §2014:14.9.30.2 SR2 — \"If identifier-1 is a function-identifier, it shall reference an alphanumeric or "
            + "national function.\""),
        // COBOL-2002's RELEASE has no such rule: the literal's own length rule excludes a zero-length literal everywhere.
        new("ISO §2023:14.9.32.3 SR4 — \"Literal-1 shall not be a zero-length literal.\"",
            Iso2002: "ISO §2002:8.3.1.2.1.2 SR1 — \"The length of an alphanumeric literal, excluding the separators that delimit the "
            + "literal, shall be greater than zero and less than or equal to 160 alphanumeric character positions.\"",
            Iso2014: "ISO §2014:14.9.30.2 SR4 — \"Literal-1 shall not be a zero-length literal.\""),
        RecordAreaVerb.Release);

    /// <summary>WRITE (ISO §2023:14.9.51). §2023:14.9.51.3 SR4 is unconditional and stricter than the FILE-less SR11
    /// ("alphanumeric, boolean, or national"), so a conforming program satisfies both only inside SR4's set,
    /// which is what is enforced. The FILE phrase has its own row, <see cref="WriteFile"/>.</summary>
    public static readonly FromPhraseRules Write = new(
        "WRITE FROM",
        new("ISO §2023:14.9.51.4 GR5a; §2023:14.9.51.3 SR6", "§1985:VII.4.7.4 GR3", "§1985:VIII.4.9.4 GR3", "§1985:IX.4.9.4 GR3",
            Iso2002: "ISO §2002:14.8.47.3 GR3a; §2002:14.8.47.2 SR6", Iso2014: "ISO §2014:14.9.47.3 GR3a; §2014:14.9.47.2 SR6"),
        [PicCategory.Alphanumeric, PicCategory.National],
        new("ISO §2023:14.9.51.3 SR4 — \"If identifier-1 is a function-identifier, it shall reference an alphanumeric or "
            + "national function.\"",
            "§1985:VII.4.7.3 SR1 — " + Alphanumeric1985, "§1985:VIII.4.9.3 SR1 — " + Alphanumeric1985,
            "§1985:IX.4.9.3 SR1 — " + Alphanumeric1985,
            Iso2002: "ISO §2002:14.8.47.2 SR4 — \"If identifier-1 is a function-identifier, it shall reference an alphanumeric, "
            + "or national function.\"",
            Iso2014: "ISO §2014:14.9.47.2 SR4 — \"If identifier-1 is a function-identifier, it shall reference an alphanumeric or "
            + "national function.\""),
        null,
        RecordAreaVerb.Write);

    /// <summary>WRITE FILE file-name-1 FROM (ISO §2023:14.9.51.3 SR7 - SR10; §2002:14.8.47.2 SR7 - SR10): the FROM operand is the record
    /// itself, so its function class is SR10's set, "an alphanumeric or national function" - SR4's set, which holds without
    /// the FILE phrase, is the same.</summary>
    public static readonly FromPhraseRules WriteFile = new(
        "WRITE FILE FROM",
        new("ISO §2023:14.9.51.4 GR8", Iso2002: "ISO §2002:14.8.47.3 GR5", Iso2014: "ISO §2014:14.9.47.3 GR6"),
        [PicCategory.Alphanumeric, PicCategory.National],
        new("ISO §2023:14.9.51.3 SR10 — \"If identifier-1 references a function and the FILE phrase is "
            + "specified, identifier-1 shall reference an alphanumeric or national function.\"",
            Iso2002: "ISO §2002:14.8.47.2 SR10 — \"If identifier-1 references an intrinsic function and the FILE phrase is "
            + "specified, identifier-1 shall reference an alphanumeric or national function.\"",
            Iso2014: "ISO §2014:14.9.47.2 SR10 — \"If identifier-1 references a function and the FILE phrase is "
            + "specified, identifier-1 shall reference an alphanumeric or national function.\""),
        null,
        RecordAreaVerb.Write,
        FilePhrase: new(
            From: new("ISO §2023:14.9.51.3 SR7", Iso2002: "ISO §2002:14.8.47.2 SR7", Iso2014: "ISO §2014:14.9.47.2 SR7"),
            Literal: new("ISO §2023:14.9.51.3 SR7b", Iso2002: "ISO §2002:14.8.47.2 SR7b", Iso2014: "ISO §2014:14.9.47.2 SR7b"),
            ObjectReference: new("ISO §2023:14.9.51.3 SR8", Iso2002: "ISO §2002:14.8.47.2 SR8", Iso2014: "ISO §2014:14.9.47.2 SR8")));

    /// <summary>REWRITE FILE file-name-1 FROM (ISO §2023:14.9.35.3 SR7 - SR12; §2002:14.8.33.2 SR7 - SR12): SR8's set, narrower than
    /// SR9's (which admits a boolean function) because the FILE phrase is written.</summary>
    public static readonly FromPhraseRules RewriteFile = new(
        "REWRITE FILE FROM",
        new("ISO §2023:14.9.35.4 GR9", Iso2002: "ISO §2002:14.8.33.3 GR8", Iso2014: "ISO §2014:14.9.33.3 GR8"),
        [PicCategory.Alphanumeric, PicCategory.National],
        new("ISO §2023:14.9.35.3 SR8 — \"If identifier-1 references a function and the FILE phrase is "
            + "specified, identifier-1 shall reference an alphanumeric or national function.\"",
            Iso2002: "ISO §2002:14.8.33.2 SR8 — \"If identifier-1 references an intrinsic function and the FILE phrase is "
            + "specified, identifier-1 shall reference an alphanumeric or national function.\"",
            Iso2014: "ISO §2014:14.9.33.2 SR7 — \"If identifier-1 references a function and the FILE phrase is "
            + "specified, identifier-1 shall reference an alphanumeric or national function.\""),
        null,
        RecordAreaVerb.Rewrite,
        IntrinsicOnlyBefore2014: true,
        FilePhrase: new(
            From: new("ISO §2023:14.9.35.3 SR10", Iso2002: "ISO §2002:14.8.33.2 SR10", Iso2014: "ISO §2014:14.9.33.2 SR9"),
            Literal: new("ISO §2023:14.9.35.3 SR10b", Iso2002: "ISO §2002:14.8.33.2 SR10b", Iso2014: "ISO §2014:14.9.33.2 SR9b"),
            ObjectReference: new("ISO §2023:14.9.35.3 SR12", Iso2002: "ISO §2002:14.8.33.2 SR12", Iso2014: "ISO §2014:14.9.33.2 SR11")));

    /// <summary>REWRITE (ISO §2023:14.9.35). §2023:14.9.35.3 SR9's set is the wider one (it admits a boolean function)
    /// and it is the applicable rule where the FILE phrase (SR8's condition) is not written; the FILE phrase has its own row,
    /// <see cref="RewriteFile"/>.</summary>
    public static readonly FromPhraseRules Rewrite = new(
        "REWRITE FROM",
        new("ISO §2023:14.9.35.4 GR7a; §2023:14.9.35.3 SR6", "§1985:VII.4.5.4 GR4", "§1985:VIII.4.6.4 GR5", "§1985:IX.4.6.4 GR5",
            Iso2002: "ISO §2002:14.8.33.3 GR6a; §2002:14.8.33.2 SR6", Iso2014: "ISO §2014:14.9.33.3 GR6a; §2014:14.9.33.2 SR5"),
        [PicCategory.Alphanumeric, PicCategory.Boolean, PicCategory.National],
        new("ISO §2023:14.9.35.3 SR9 — \"If identifier-1 references a function and the FILE phrase is not specified, "
            + "identifier-1 shall reference an alphanumeric, boolean, or national function.\"",
            "§1985:VII.4.5.3 SR1 — " + Alphanumeric1985, "§1985:VIII.4.6.3 SR1 — " + Alphanumeric1985,
            "§1985:IX.4.6.3 SR1 — " + Alphanumeric1985,
            Iso2002: "ISO §2002:14.8.33.2 SR9 — \"If identifier-1 references an intrinsic function and the FILE phrase is not "
            + "specified, identifier-1 shall reference an alphanumeric, boolean, or national function.\"",
            Iso2014: "ISO §2014:14.9.33.2 SR8 — \"If identifier-1 references a function and the FILE phrase is not specified, "
            + "identifier-1 shall reference an alphanumeric, boolean, or national function.\""),
        null,
        RecordAreaVerb.Rewrite,
        IntrinsicOnlyBefore2014: true);
}

/// <summary>The citations of one statement's FILE phrase syntax rules: the FROM phrase it requires, literal-1's class, and no USAGE OBJECT REFERENCE item
/// in identifier-1's description.</summary>
internal sealed record FilePhraseCites(EditionCite From, EditionCite Literal, EditionCite ObjectReference);

/// <summary>The MOVE verb binder, a collaborator over <see cref="BinderContext"/>: the SR1 class errors, the
/// Table 16 legality checks, the figurative-fill and reference-modification storage marks
/// (<c>DataBindState.ImageForcedItems</c>, which <c>StorageFormPass</c> consumes) and the binding of the implicit
/// moves of the FROM and INTO phrases.</summary>
/// <remarks>
/// The MOVE figurative-constant edition gates (ISO/IEC 1989:2023 §2023:14.9.25.3 SR5): SR5 permits "an ALL "literal" figurative constant
/// (containing only digits) or an ALL symbolic-character (representing a digit)" to move "to an integer numeric item"; "in all other cases,
/// the move of an alphanumeric figurative constant (SPACE, QUOTE, HIGH-VALUE, LOW-VALUE, ALL "literal", or ALL
/// symbolic-character) to either a numeric item or a numeric-edited item is prohibited". Except for SPACE the
/// prohibition is new in 2023; those moves were permitted through ISO 2014 (Annex E.2 item 1 bullet 1, the removals
/// list), so the construct-catalogue row "move-alphanumeric-figurative-removed-2023" routes them: silent below 2023, error at
/// 2023 strict, warning at 2023 --permissive (the pre-removal semantics preserved). SPACE is prohibited at
/// every edition (§2002:14.8.24.2 SR5), so the MOVE chain refuses it at every edition, COBOL0819
/// (MoveValidity.FigurativeRefusal). The digit-only-ALL-to-integer
/// case is itself obsolete at 2023 (the SR5 NOTE; Annex F.2 item 2): row "move-all-digit-integer-obsolete-2023",
/// a 0903 warning at 2023 and later and silent below.
/// </remarks>
internal sealed class MoveBinder(BinderContext ctx, StatementBindContext host, CorrespondingBinder corr)
{
    private readonly IntoReceiverRules _intoRules = new(ctx.Edition);

    private int _elementLoopVar;   // program-unique §2023:14.6.9.2 element-loop ordinal (a StatementLocalRole.ElementMoveOccurrence local)

    public BoundStatement Bind(Core.MoveStatementContext move)
    {
        if (move.CORRESPONDING() is not null || move.CORR() is not null)   // Format 2: both tokens (§2023:14.9.25.3 SR11)
            return corr.Bind(CorrVerb.Move, move.sendingIdentifier(), move.receivingIdentifier(), CobolRounding.Truncation, rounded: false, null);
        // The message does not name "MOVE CORRESPONDING". The shape `MOVE <sending> CORRESPONDING id-3 TO
        // id-4` is one §2023:14.9.25.2 prints no format for. Format 2 is handled whole at the
        // CORRESPONDING test above, so what remains here is a defensive arm over the one printed receiving
        // shape, and it must not claim that a feature this binder implements is missing.
        if (move.sendingOperand() is not { } send || move.moveReceivingPhrase() is not { } targets)
            return BoundRejected.Report(ctx.Edition, DiagnosticArms.StatementFormatShape.Format1PrintsOneSendingOperand,
                WrittenSource.Of(move));
        BoundOperand source = host.SendingId.Bind(send, "MOVE source");
        // An index-name sending operand: MOVE is not among §2023:13.18.38.3 SR7's five index-name
        // contexts, the same judgment the SR1 arm below applies to class-index data items (COBOL0809).
        // Without it, a string-category receiver would abort at RUN time and a numeric one silently compute.
        if (send.sendingIdentifier()?.dataReference() is { } sdref)
        {
            using var sendingAt = ctx.Edition.At(sdref);   // the operand's own position, not the statement's
            source = host.Operand.IndexNameOperand(source, WrittenSource.Of(sdref), "a MOVE sending operand") ?? source;
        }
        // Identifier-1 is bound; what the receivers register from here on (a function-bearing subscript's temporary,
        // a user-defined function's activation) is their evaluation, which §2023:14.6.4 puts after the sender's. Each receiver
        // is identified immediately before the data is moved to it (§1985:VI.6.19.4 GR2; §2023:14.9.25.4 GR1), so its own
        // evaluation is its identification bracket, run at its store, not a pre-op of the statement.
        int senderPreOpsEnd = ctx.Data.Procedure.PendingPreOps.Mark();
        List<Place> resolved = [.. targets.receivingIdentifier().Select(host.Receiving.ResolveReceivingAtStore).OfType<Place>()];
        ctx.Data.State.ResolvedOperands.RecordPairs(move, [.. resolved.Select(receiver => new OperandPair(source, receiver))]);
        return BindMoveOf(source, resolved, senderPreOpsEnd: senderPreOpsEnd);
    }

    /// <summary><paramref name="holder"/>, an item of the compiler's own, set to <paramref name="value"/>, an integer, before the statement's own evaluation: the store
    /// is one of the statement's preceding operations. Null when the item could not be made, which is reported.</summary>
    internal Place? InItem(BoundOperand value, DataItem holder)
    {
        if (ctx.Refs.Places.ResolveItem(holder) is not { } item) return null;
        ctx.Data.Procedure.PendingPreOps.Add(BindMoveOf(value, [item], ImplicitMovePhrase.IndexOccurrence));
        return item;
    }

    /// <summary>The §2023:14.9.25.3 screens <see cref="BindMoveOf"/> asks of a pair (SR1's class check, then the validity chain), asked of an
    /// implicit move that a DATA DIVISION clause defines once per entry rather than once per statement that runs it: the DEFAULT and DESTINATION
    /// clauses (<see cref="ImplicitMovePhrase.ValidateDefault"/>, <see cref="ImplicitMovePhrase.ValidateDestination"/>), whose
    /// moves each VALIDATE statement then binds with <see cref="ImplicitMovePhrase.ValidityAskedByStatement"/>.</summary>
    public void ScreenImplicitMove(BoundOperand source, IReadOnlyList<Place> targets, ImplicitMovePhrase implicitOf)
    {
        MoveOperandClassChecks(source, targets, implicitOf);
        MoveCategoryLegality(source, targets, implicitOf);
    }

    /// <summary>
    /// <b>The one application of the MOVE statement's own RULES to a sender/receiver pair</b>: the explicit
    /// MOVE statement above, and every implicit move a phrase's rules define (<c>READ … INTO</c>,
    /// <c>RETURN … INTO</c>, <c>WRITE/REWRITE/RELEASE … FROM</c>), which reach it through
    /// <see cref="BindFromPhrase"/> / <see cref="BindIntoPhrase"/>.
    ///
    /// <para><b>Why it exists.</b> An implicit move constructed in the emitter
    /// (<c>move.Emit(new BoundMove(from, [rl.Record]))</c>) would sit downstream of every screen below AND of the storage
    /// facts the emitter's own output depends on. Two consequences: <c>RELEASE SRT-REC FROM
    /// WS-NUM</c> (a PIC 9(3) sender into a PIC A(8) record) would compile clean where the identical explicit
    /// <c>MOVE</c> draws COBOL0819; and <c>RELEASE SRT-NUM FROM QUOTE</c> would abort the RUN with an unhandled
    /// <c>NotImplementedCobolFeatureException</c>, because <see cref="DataBindState.ImageForcedItems"/> (a fact
    /// <c>StorageFormPass</c> consumes) is collected here and an emitter-built move would never pass through.
    /// §2023:14.9.32.4 GR4 makes <c>RELEASE record-name-1 FROM x</c> exactly <c>MOVE x TO record-name-1</c> followed
    /// by the same RELEASE, so "exactly" has to include the bind.</para>
    ///
    /// <para>Everything a MOVE's own rules impose lives in this one call, so a phrase added tomorrow inherits it
    /// by construction rather than by an edit. <paramref name="implicitOf"/> is null for the explicit statement
    /// and names the phrase otherwise, so each screen's diagnostic reports the statement that was written.</para>
    /// </summary>
    /// <param name="source">The sending operand.</param>
    /// <param name="targets">The receivers, in the order they are written.</param>
    /// <param name="implicitOf">The FROM or INTO phrase, or the REPLACING category, whose rules define the move; null for a
    /// MOVE statement.</param>
    /// <param name="senderPreOpsEnd">The pending pre-op count when the written sending operand finished binding,
    /// before any receiving operand was resolved (<see cref="Bind"/>); <see langword="null"/> for an implicit move,
    /// whose receivers the carrying statement resolved before its sender existed.</param>
    public BoundMove BindMoveOf(BoundOperand source, IReadOnlyList<Place> targets,
                                ImplicitMovePhrase? implicitOf = null, int? senderPreOpsEnd = null)
    {
        // The syntax screens RUN unless the statement has already asked the same question its own way.
        // INITIALIZE is the one such statement: §2023:14.9.20.3 SR4 asks the MOVE validity question
        // once per REPLACING category (ReplacingPhraseBinder.CheckReplacingMoveValidity, through the same chain), and
        // the §2023:14.9.20.4 GR6a/GR6c senders are valid by construction, so asking it again per receiver would
        // report one error twice. Everything below the screens (the freeze, the storage facts) runs for every
        // move, because an implicit move built anywhere else would miss them.
        if (implicitOf is not { ValidityAskedByStatement: true })
        {
            // The §2023:14.9.25.3 SR1 operand-class check (the SR5 edition gates are VersionConformancePass.GateMove).
            MoveOperandClassChecks(source, targets, implicitOf);
            // §2023:14.9.25.3 SR2 / SR6-SR8 / SR9 / SR10: the whole validity chain, MoveTable16.Validity, framed per
            // rule. SR9 rides it (every FROM / INTO phrase's "shall be valid … in a MOVE
            // statement" rule inherits it here), and so does SR2.
            MoveCategoryLegality(source, targets, implicitOf);
        }
        // MoveEmitter stores the receivers one at a time ("Item identification for identifier-2 is
        // performed immediately before the data is moved to the respective data item", §2023:14.9.25.4 GR1), so a receiver
        // that is an object property has its accessors placed around its store (ReceiverBracketEmitter.Receive). The claim
        // is made here, in the one constructor of a MOVE, so the written MOVE and every implicit move a phrase defines
        // (READ / RETURN … INTO, ACCEPT, UNSTRING … INTO, INITIALIZE) get it by construction: whichever statement emits
        // this node through MoveEmitter.Emit places the accessors around the store itself, which also keeps them from
        // running after the statement's own phrase bodies (`READ f INTO P NOT AT END DISPLAY P`). A claim whose node is
        // emitted any other way fails the compilation (ReceiverBracketEmitter.Emit), never drops the accessors.
        foreach (var target in targets) ctx.Data.Procedure.ClaimInterleavedReceiver(target);
        // A ref-mod slice store on a numeric-DISPLAY receiver needs image backing for ANY sender (§2023:8.4.3.3.4 GR6;
        // see MarkRefModStoreImage).
        MarkRefModStoreImage(targets);
        // §2023:14.9.25.4 GR1: "If identifier-1 is reference-modified, subscripted, or is a function-identifier,
        // the reference modifier, subscript, or function-identifier is evaluated only once, immediately before
        // data is moved to the first of the receiving operands", and the rule's own equivalence writes the
        // required shape out: MOVE a (b) TO b, c (b) ≡ MOVE a (b) TO temp / MOVE temp TO b / MOVE temp to c (b),
        // "where 'temp' is an intermediate result item provided by the implementor". The sending value is
        // frozen into that item here, the receiver side already conforms, since item
        // identification for identifier-2 happens immediately before each store (the per-target loop in
        // MoveEmitter is the receiver half of the same rule).
        // Only when there is more than one receiving operand, and that is a proof, not a shortcut: with a
        // single identifier-2 the source expression is rendered exactly once already, and the equivalence's own
        // first two steps collapse, temp's description is identifier-1's, so `MOVE a (b) TO temp / MOVE temp TO
        // b` applies the identity copy and then the same conversion `MOVE a (b) TO b` applies. The intermediate's
        // VALUE is unobservable at N = 1, and MOVE is the most executed verb in a COBOL program. Its ORDER is not:
        // the sender is evaluated before the receiver is identified, which decides the exception condition a
        // statement failing on both sides raises (§2023:14.9.49.4 GR11). That order is the emitter's to keep: each
        // store renders through PlaceIdentification.SenderFirst, which evaluates the sending value into a local
        // ahead of the receiver's address when both sides identify at run time. The one part of the
        // order no store can keep is what a receiver evaluates ahead of its store. Two arms, one question:
        //   • a pre-op (a function-bearing subscript's temporary, a user-defined function's activation) which runs
        //     before the statement does, so `MOVE X (1:L) TO T (FUNCTION SQRT (NEG))` raised the receiver's
        //     EC-ARGUMENT-FUNCTION ahead of the sender's EC-BOUND-REF-MOD;
        //   • an object-property receiver's accessor bracket, opened just before its store (ReceiverBracketEmitter.
        //     Receive): identifier-3's own pre-ops moved there (its Prelude), its evaluation into the identified-object
        //     temporary, the GET of a part store (ReceiverOpensAtRunTime), so `MOVE X (1:L) TO P OF
        //     R (I)` raised R's EC-BOUND-SUBSCRIPT first, and `MOVE X (1:L) TO Q OF R (1) (1:2)` ran Q's get method.
        // When a receiver has either and the sender's evaluation can be overtaken, the sender is frozen at N = 1 too,
        // placed where it finished binding (senderPreOpsEnd), ahead of every pre-op and so of every bracket.
        // And the second reason to freeze it, the same rule's other sentence: GR1's "If identifier-1 is a
        // zero-length item, it is as if literal-1 were specified as a zero-length literal" makes the sender's
        // LENGTH decide which value is stored, and "the length … is evaluated only once" then forbids reading a
        // reference modifier or a function-identifier twice to learn it. Materializing lands the value in
        // SendingValueTemp's dynamic-length carrier, whose length the emitted test reads off a field
        // (MoveClassifier.NeedsLengthFreeze names the shapes).
        bool receiverEvaluationOvertakesSender = senderPreOpsEnd is { } end
            && (ctx.Data.Procedure.PendingPreOps.AnyAfter(end)
                || targets.Any(t => ReceiverOpensAtRunTime(ctx.Data.Procedure, t, BoundStores.WholeReceiverStore(t))))
            && Bound.ItemIdentification.IdentifiesAtRunTime(source);
        if ((targets.Count > 1 || MoveClassifier.NeedsLengthFreeze(source, targets) || receiverEvaluationOvertakesSender)
            && host.SendingValue.HoldSender(source, senderPreOpsEnd, forFloatReceiver: targets.Any(t => t.Item.Pic is { IsFloatingPointReceiver: true }),
                SenderExtent(source, targets, senderPreOpsEnd)) is { } held)
            source = held;
        // §2023:14.6.9.2's element moves are bound here, beside the group move they follow, so every
        // GR9 move (the written MOVE and each implicit phrase move alike) carries them, and each is a MOVE this
        // method screened and storage-marked rather than one the emitter synthesizes.
        var move = new BoundMove(source, targets) { ImplicitOf = implicitOf, ElementMoves = ElementMovesOf(source, targets) };
        // The fill's storage fact is collected off the constructed node, so it is asked of the same per-target
        // store the emitter renders, including the sender §2023:14.9.25.4 GR2 substitutes.
        MarkFillImageStorage(move);
        return move;
    }

    /// <summary>How the held sender of a MOVE is kept: where its characters stand when no receiver can store into them and no receiver's identification runs
    /// anything, and otherwise as a copy of what the receivers take, which for receivers of a known number of character positions is the longest of them (§2023:14.6.8 truncates the
    /// rest).</summary>
    private SendingValueTemp.HeldExtent SenderExtent(BoundOperand source, IReadOnlyList<Place> targets, int? senderPreOpsEnd)
    {
        if (source is not BoundFieldOperand { Place: var sender }) return default;
        var procedure = ctx.Data.Procedure;
        bool stands = !ctx.Data.OperandChecking && !(senderPreOpsEnd is { } end && procedure.PendingPreOps.AnyAfter(end))
            && !targets.Any(t => StorageOverlap.MayShareStorage(sender, t) || sender is OdoGroupPlace { Depending: var count } && StorageOverlap.MayShareStorage(count, t)
                || ReceiverOpensAtRunTime(procedure, t, BoundStores.WholeReceiverStore(t)));
        int most = 0;
        foreach (var target in targets)
        {
            if (Positions(target) is not { } positions) return new(stands);
            most = Math.Max(most, positions);
        }
        return new(stands, most);

        static int? Positions(Place target) => target is RefModPlace slice
            ? slice.StaticLength(slice.StaticInnerPositions)
            : target.Item is { IsGroup: false, IsDynamicLength: false, IsAnyLength: false, Justified: false, Pic: { Category: PicCategory.Alphanumeric or PicCategory.National, IsCharacterEdited: false } pic }
                ? pic.Length : null;
    }

    // ── ISO §2023:14.6.9.2's element moves of a §2023:14.9.25.4 GR9 group move ─────────────────────────

    /// <summary>The §2023:14.6.9.2 element moves of a variable-length GROUP MOVE ("Correspondingly numbered elements
    /// are moved according to the rules of the MOVE statement specified in 14.9.25, MOVE statement") one
    /// <see cref="TableElementMove"/> per receiving operand GR9 governs (<see cref="MoveClassifier.VariableLengthGroupSender"/>,
    /// the antecedent the emitter's group transfer asks) and per corresponding table pair of that operand pair
    /// (<see cref="VariableLengthCompatibility.CorrespondingTables"/>, the same walk §2023:14.9.25.3 SR9 matched them by).
    /// <para>The group transfer (<c>CobolVarGroup</c>) moves each table as element images, and an image is the
    /// MOVE's result for exactly two shapes, which take no element move:</para>
    /// <list type="bullet">
    ///   <item>a GROUP element pair, §2023:14.9.25.4 GR4 makes a fixed-length group move an alphanumeric move
    ///     "without conversion", and §2023:8.5.1.12.3's matching made the two elements the same byte length;</item>
    ///   <item>an elementary pair with identical descriptions (<see cref="OoConformance.SignatureDifference"/>, the
    ///     one pair-mode identity, over the descriptions every relation reads), the conversion is then the
    ///     identity.</item>
    /// </list>
    /// <para>Every other elementary pair, any category pair §2023:14.9.25.3 admits, since §2023:8.5.1.12.3 compares only
    /// the elements' byte lengths ("Two corresponding tables match when the byte length of their elements is equal
    /// and their elements are compatible", and compatibility is defined for groups), gets the real elementary MOVE,
    /// bound by <see cref="BindMoveOf"/> over the two element places at a loop-local occurrence number, so its
    /// Table-16 legality is asked of the element pair (a refusal is a diagnostic at the MOVE the program wrote) and
    /// GR6's conversion is the one every MOVE uses.</para></summary>
    private IReadOnlyList<TableElementMove> ElementMovesOf(BoundOperand source, IReadOnlyList<Place> targets)
    {
        List<TableElementMove>? moves = null;
        for (int t = 0; t < targets.Count; t++)
        {
            if (MoveClassifier.VariableLengthGroupSender(source, targets[t]) is not { } send) continue;
            foreach (var (sSite, rSite) in VariableLengthCompatibility.CorrespondingTables(send.Item, targets[t].Item))
            {
                if (sSite.Table.IsGroup || rSite.Table.IsGroup) continue;                         // GR4: the image is the move
                if (OoConformance.SignatureDifference(sSite.Table, rSite.Table, "sending element", "receiving element", ctx.Edition.Edition)
                    is null) continue;                                                              // identity conversion
                (moves ??= []).Add(ElementMove(t, send, sSite, targets[t], rSite));
            }
        }
        return moves ?? [];
    }

    /// <summary>One corresponding pair's element move: the sending and receiving element places at the loop's
    /// occurrence number, each reached from its own group's resolved place through the one bind-time cursor
    /// (<see cref="PlaceCursor"/>, so a subscripted or qualified group keeps its subscripts), and the two current
    /// counts of §2023:14.6.9.1 (<see cref="OccurrenceCounts.Current"/>).</summary>
    private TableElementMove ElementMove(int target, Place send, VariableLengthCompatibility.TableSite sSite,
                                         Place recv, VariableLengthCompatibility.TableSite rSite)
    {
        MethodLocal v = new StatementLocal(StatementLocalRole.ElementMoveOccurrence, _elementLoopVar++);
        var s = ReachElement(send, sSite, v);
        var r = ReachElement(recv, rSite, v);
        if (s is not { } sReach || r is not { } rReach)
            return new TableElementMove(target, v, s?.Count, r?.Count, null,
                $"the element moves of the corresponding tables '{sSite.Table.DisplayName}' and "
                + $"'{rSite.Table.DisplayName}' of a variable-length group MOVE: a table reached through a storage "
                + $"form whose element places this implementation does not build ({ctx.Edition.Edition.CiteRuleFrom2014("§2014:8.5.1.6.3.5.1", "§2023:14.6.9.2")})");
        var elementMove = BindMoveOf(new BoundFieldOperand(sReach.Element), [rReach.Element], ImplicitMovePhrase.TableElement);
        return new TableElementMove(target, v, sReach.Count, rReach.Count, elementMove, null);
    }

    /// <summary>The one reach from a GROUP operand to one of its CORRESPONDING tables' elements:
    /// occurrence <paramref name="v"/> of the table at <paramref name="site"/> and the table's current count
    /// (§2023:14.6.9.1). A table of an ordinary group is reached from the group's resolved place down its ancestor chain
    /// (<see cref="TableCursor"/>); a table leaf in the span of a level-66 THROUGH alias is not a subordinate of the alias
    /// item (§2023:13.18.45.4 GR2, the alias "includes" the record's elementary items and owns none), so it is reached as
    /// the RECORD's table at the outer occurrences its span part names (<see cref="RenamesSpanPart.SubscriptsFor"/>),
    /// through the one item→place builder every verb operand uses. Null when no element place is built for the table's
    /// storage form.</summary>
    private (Place Element, AllCount Count)? ReachElement(Place group, VariableLengthCompatibility.TableSite site, MethodLocal v)
    {
        var table = site.Table;
        if (site.Part is { } part)
            return ctx.Refs.Places.ResolveItemAt(table, part.SubscriptsFor(new PositionLocal(v))) is { } element
                && OccurrenceCounts.Current(table, null, ctx.Refs.Places) is { } count
                ? (element, count) : null;
        return TableCursor(group, table) is { } cur && OccurrenceCounts.Current(table, cur.StoragePath, ctx.Refs.Places) is { } n
            ? (ElementPlace(cur, table, v), n) : null;
    }

    /// <summary>Does identifying this receiver EVALUATE anything when its accessors open? A claimed
    /// object-property receiver (<see cref="ProcedureBindState.ClaimInterleavedReceiver"/>) has its bracket opened just before its store
    /// (<c>ReceiverBracketEmitter.Receive</c>): identifier-3's <see cref="OoPendingPropertyOp.Prelude"/>, its evaluation
    /// into the identified-object temporary, and the GET of a part store (<c>PropertyAccessBinder.OoWrapPropertyOps</c>, which builds
    /// those steps from the same three members). True when any of them evaluates something at run time, so a statement
    /// whose rules evaluate its sending operand first (§2023:14.9.25.4 GR1) knows the bracket would overtake it. A receiver
    /// that is no claimed property opens nothing.</summary>
    private static bool ReceiverOpensAtRunTime(ProcedureBindState procedure, Place receiver, Bound.StoreKind kind)
    {
        // A data-item receiver whose identification evaluates something (a subscript lowered to a §2023:15.4 temporary) opens
        // its identification bracket at its store (ReceivingOperandBinder.ResolveReceivingAtStore).
        foreach (var identification in procedure.ReceiverIdentifications.Since(0))
            if (identification.Receiver.Names(receiver)) return true;
        foreach (var op in procedure.PropertyOps.Since(0))
            if (ReferenceEquals(op.Temp, receiver.Item))
                return op.Interleaved
                    && (op.Prelude.Count > 0
                        || op.IdentifiedReceiver is { } identified && Bound.ItemIdentification.IdentifiesAtRunTime(identified)
                        || op.GetsBefore(kind));
        return false;
    }

    /// <summary>The cursor at <paramref name="table"/> inside the resolved group <paramref name="group"/>: down the
    /// table's ancestor chain from the group (§2023:8.5.1.12's atoms flatten only scalar subordinate groups, so no OCCURS
    /// level lies between them). Null when the table is not a subordinate of the group's item or a storage form on
    /// the way has no cursor; a level-66 THROUGH alias's table leaves are never asked of it (<see cref="ReachElement"/>).</summary>
    private static PlaceCursor? TableCursor(Place group, DataItem table)
    {
        var chain = new Stack<DataItem>();
        DataItem? n = table;
        for (; n is not null && !ReferenceEquals(n, group.Item); n = n.Parent) chain.Push(n);
        PlaceCursor? cur = n is null ? null : PlaceCursor.Over(group);
        while (cur is not null && chain.Count > 0) cur = cur.Child(chain.Pop());
        return cur;
    }

    /// <summary>Occurrence <paramref name="v"/> of <paramref name="table"/> at its cursor: a dynamic-capacity
    /// table's element through its direction-specific accessor (a read is RefSending, a store
    /// RefReceiving, which within the current capacity never grows it), any other table through its OCCURS index.</summary>
    private static Place ElementPlace(PlaceCursor tableCursor, DataItem table, MethodLocal v) =>
        (table.IsDynamicTable ? tableCursor.DynamicElement(new PositionLocal(v)) : null)?.ToPlace() ?? tableCursor.Indexed(new PositionLocal(v)).ToPlace();

    // ── The … FROM and … INTO phrases ───────────────────────────────────────────────────────

    /// <summary>The function-identifier class restriction of a FROM phrase (<see cref="FromPhraseRules.FunctionCategories"/>): a SET per
    /// verb because the rules name different sets, RELEASE §2023:14.9.32.3 SR2 and WRITE §2023:14.9.51.3 SR4 admit "an
    /// alphanumeric or national function"; REWRITE §2023:14.9.35.3 SR9 admits "an alphanumeric, boolean, or national function"
    /// when the FILE phrase is not specified, and the FILE phrase's rows (<see cref="FromPhraseRules.WriteFile"/>,
    /// <see cref="FromPhraseRules.RewriteFile"/>) are the narrower set. A scalar "must be alphanumeric" column would reject legal
    /// source on the REWRITE arm. The category is read off the bound operand through the one operand-category reader
    /// (<see cref="OperandClass.OperandCategory"/>), so a folded integer function (FUNCTION LENGTH constant-folds to a
    /// numeric literal) still answers "numeric", not "unknown".
    /// <para>This is not Table 16's sender position: that position answers <see cref="PicCategory.Group"/>
    /// for an alphanumeric group, which is §2023:14.9.25.4 GR4's conversion-free copy and no category at all. A user-defined
    /// function's temporary item has the class and category of its RETURNING item (§2023:8.4.3.2.4 GR1), and an alphanumeric
    /// group item's category is alphanumeric (§2023:8.5.2.1), so <c>WRITE R FROM FUNCTION GRPF</c> over a group-returning
    /// function is "an alphanumeric function" and is admitted. A null category is an operand whose binding already reported
    /// its own error.</para>
    /// <para>A strongly-typed GROUP is not an alphanumeric GROUP. The operand-category
    /// reader answers Alphanumeric for it because §2023:15.3 AR2 treats it so as a function argument; here it is the function's
    /// result, whose class and category are its type-name (§2023:8.5.2.1), so a function returning one is no alphanumeric,
    /// boolean or national function and every FROM-phrase function rule refuses it (§2023:14.9.51.3 SR4, §2023:14.9.32.3 SR2,
    /// §2023:14.9.35.3 SR9). It is asked first, as the category screens ask it.</para></summary>
    private bool ScreenFromFunctionClass(BoundOperand source, Core.SendingOperandContext send, IToken? functionName, FromPhraseRules rules, FileModel file)
    {
        if (functionName is null || rules.FunctionCategories is not { } admitted || rules.FunctionRuleCite is not { } functionRule)
            return true;
        string category;
        if (source is BoundFieldOperand { Place.Item: var resultItem } && StrongTypeModel.StrongGroupType(resultItem).Name is { } typeName)
            category = typeName;
        else if (OperandClass.OperandCategory(source) is not { } cat || admitted.Contains(cat)) return true;
        else category = ItemCategory.CategoryName(cat);
        // §2002:14.8.33.2 SR8 / SR9 restrict only "an intrinsic function"; a user-defined function (a signature the unit's
        // functions hold) is judged by the verb's MOVE-validity rule alone until COBOL-2014 widens the rule to "a function"
        // (§2014:14.9.33.2 SR7 / SR8, §2023:14.9.35.3 SR8 / SR9).
        if (rules.IntrinsicOnlyBefore2014 && !ctx.Edition.Edition.FromPhraseRuleReachesEveryFunction && host.Intrinsic.SignatureOf(functionName) is not null)
            return true;
        ctx.Edition.Error(DiagnosticArms.FromPhraseFunctionClass.FunctionResultCategory, rules.Statement, WrittenSource.Of(send),
            functionRule.At(ctx.Edition.DialectLevel, file.Organization), category);
        return false;
    }

    /// <summary>
    /// Bind a <c>… FROM {identifier-1 | literal-1}</c> phrase into its implicit MOVE: WRITE (ISO §2023:14.9.51),
    /// REWRITE (§2023:14.9.35) and RELEASE (§2023:14.9.32) alike. Null when no FROM phrase is written.
    ///
    /// <para>The operand is bound, the verb's own phrase syntax rules are applied (<paramref name="rules"/>),
    /// and the move is then screened by <see cref="BindMoveOf"/> under the MOVE statement's rules, which is
    /// what each verb's "shall be valid as a sending operand in a MOVE statement specifying record-name-1 as
    /// the receiving operand" rule says to do (§2023:14.9.32.3 SR3 · §2023:14.9.35.3 SR6 · §2023:14.9.51.3 SR6).</para>
    ///
    /// <para>The operand is bound AND inspected here, in one place for the three verbs, each of which carries its own
    /// syntax rules; the move itself is built by the binder, not the emitter.
    /// This class is where a MOVE's rules live, so the sort binder does not reach
    /// across into the sequential I-O binder for it.</para>
    /// </summary>
    public BoundMove? BindFromPhrase(FromPhraseRules rules, FileModel file, Place record, Core.SendingOperandContext? send)
    {
        if (send is null) return null;   // no FROM phrase
        BoundOperand source = host.SendingId.Bind(send, rules.Statement, out var functionName);
        // identifier-1 shall not be the file's record area (§1985:IX.4.9.3 SR1 and siblings): the rule is the
        // verb's own, asked before the implicit MOVE's, exactly as BindIntoPhrase asks it through CheckIntoReceiver.
        if (source is BoundFieldOperand { Place: var sender })
            _intoRules.CheckPhraseOperandIsNotRecordArea(file, sender, rules.AreaVerb, rules.Statement);
        // §2023:8.4.3.1.2 Format 4: the per-verb FunctionCategories screen below is deliberately NOT
        // extended to an inline method invocation. §2023:14.9.51.3 SR4, §2023:14.9.35.3 SR9 and §2023:14.9.32.3 SR2 each restrict
        // "a FUNCTION-IDENTIFIER" by name, and none states a rule for an inline invocation, so what governs it is
        // the phrase's own implicit MOVE, which BindMoveOf applies.
        ScreenFromFunctionClass(source, send, functionName, rules, file);

        // ── §2023:14.9.32.3 SR4, "Literal-1 shall not be a zero-length literal." RELEASE's alone: neither
        // §2023:14.9.51.3 nor §2023:14.9.35.3 states it for the FROM phrase of WRITE / REWRITE, so it is carried on the
        // rules row rather than applied to every verb. The compiler already owns the predicate: it is the same
        // BoundStringLiteral test ControlFlowBinder applies to the STOP RUN / GOBACK status literal. ──
        if (rules.ZeroLengthLiteralRuleCite is { } zlCite && source is BoundStringLiteral { IsZeroLength: true })
            ctx.Edition.Error(DiagnosticArms.FromPhraseZeroLengthLiteral.FromPhrase, rules.Statement,
                zlCite.At(ctx.Edition.DialectLevel, file.Organization));

        return BindMoveOf(source, [record], rules.PhraseAt(ctx.Edition.DialectLevel, file.Organization));
    }

    /// <summary>
    /// <b>The one binding of the FILE phrase's implicit RECORD</b>, <c>WRITE FILE file-name-1 FROM x</c> and
    /// <c>REWRITE FILE file-name-1 FROM x</c>, Annex A.4.13's two items. §2023:14.9.51.4 GR8 and §2023:14.9.35.4 GR9
    /// (§2002:14.8.47.3 GR5, §2002:14.8.33.3 GR8) make the statement "MOVE identifier-1 TO implicit-record-1 / WRITE
    /// implicit-record-1", where implicit-record-1 is "as though … a record description entry subordinate to the file
    /// description entry having the same description as identifier-1" (a literal-1: "the same class, category, usage, and
    /// length as literal-1"; a function: the class, category, usage and length of the returned value). A MOVE between two
    /// items of one description is the identity copy, so what the statement releases is the image of identifier-1 itself:
    /// the returned <see cref="Place"/> IS the implicit record, and the verb binds as <c>WRITE</c> / <c>REWRITE</c> of it with
    /// no MOVE of its own. A function value and a reference-modified item are held in the intermediate result item
    /// <see cref="SendingValueTemp"/> provides (evaluated once), and a literal in an item of its own description
    /// (<see cref="SendingValueTemp.MaterializeLiteral"/>); both stores are pre-ops ahead of the statement.
    /// <para>Applies the FILE phrase's syntax rules, which the record-name arm does not carry: the FROM phrase is required
    /// (§2023:14.9.51.3 SR7, §2023:14.9.35.3 SR10, COBOL7351), literal-1 is an alphanumeric, boolean or national literal and no
    /// figurative constant, and identifier-1's description holds no USAGE OBJECT REFERENCE item (SR7 b), SR8, SR10 b), SR12,
    /// COBOL7352), a function is alphanumeric or national (SR10, SR8), and a bit item is statically byte-aligned (SR9, SR7,
    /// COBOL7353). identifier-1 shall be "valid as a sending operand in a MOVE statement" (SR7 a), SR10 a)): the SR1 class
    /// check of §2023:14.9.25.3 asked of it, since no receiver exists to pair it with.</para>
    /// Null when the statement is refused (the diagnostic is reported) or the operand has no description to hold.</summary>
    /// <param name="rules">The statement's rules of its FROM phrase.</param>
    /// <param name="file">The file file-name-1 names.</param>
    /// <param name="from">The FROM phrase.</param>
    /// <param name="sending">The operand of the FROM phrase as it is written, which a held record no longer shows (a reference-modified item's own entry); null
    /// when it was refused.</param>
    public Place? BindFilePhraseRecord(FromPhraseRules rules, FileModel file, Core.RecordFromPhraseContext? from, out BoundOperand? sending)
    {
        sending = null;
        if (from?.sendingOperand() is not { } send)
        {
            ctx.Edition.Error(DiagnosticArms.FilePhraseRequiresFrom.FileName1NoFromPhrase, rules.Statement[..^" FROM".Length],
                file.DisplayName, rules.FilePhrase!.From.At(ctx.Edition.DialectLevel, file.Organization));
            return null;
        }
        BoundOperand source = host.SendingId.Bind(send, rules.Statement, out var functionName);
        if (source is BoundOperandError) return null;   // already diagnosed
        sending = source;
        if (!ScreenFromFunctionClass(source, send, functionName, rules, file)) return null;
        // literal-1 "shall be an alphanumeric, boolean, or national literal and shall not be a figurative constant".
        if (source is BoundNumericLiteral { FunctionValue: false } or BoundFigurative or BoundAllLiteral or BoundPredefinedNull)
        {
            ctx.Edition.Error(DiagnosticArms.FilePhraseOperand.Literal1AlphanumericBooleanNationalLiteral, rules.Statement,
                WrittenSource.Of(send), rules.FilePhrase!.Literal.At(ctx.Edition.DialectLevel, file.Organization));
            return null;
        }
        // identifier-1 "shall not contain a data item described with a USAGE OBJECT REFERENCE clause" (SR8, SR12): asked before
        // the class check below, which would refuse an object-class item as no MOVE sender and so name the other rule.
        if (source is BoundFieldOperand { Place: var described } && ItemCategory.HoldsObjectReference(described.Item))
        {
            ctx.Edition.Error(DiagnosticArms.FilePhraseOperand.DescriptionIdentifier1IncludingSubordinateData, rules.Statement,
                WrittenSource.Of(send), rules.FilePhrase!.ObjectReference.At(ctx.Edition.DialectLevel, file.Organization));
            return null;
        }
        if (MoveTable16.SenderClassRefusal(source, ctx.Edition.Edition) is { } classRefusal)
        {
            ctx.Edition.Error(DiagnosticArms.MoveOperandClassNotAllowed.Identifier1ValidSendingOperandMove, classRefusal, rules.Statement);
            return null;
        }
        if (source is BoundFieldOperand { Place: var sender })
        {
            if (BitLayout.IsBitItem(sender.Item))
                host.Params.ScreenBitAlignment(sender, DiagnosticCatalog.FilePhraseBitAlignment, rules.Statement,
                    rules.AreaVerb is RecordAreaVerb.Rewrite ? BitAlignmentStatement.RewriteFile : BitAlignmentStatement.WriteFile);
            // A reference-modified operand is "a unique data item" of a run-time length (§2023:8.4.3.3.4 GR6), so it denotes no item and is held once.
            if (sender.DenotedItem is not null) return sender;
        }
        Place? held = source switch
        {
            BoundStringLiteral literal => host.SendingValue.MaterializeLiteral(literal, "filefrom"),
            _ => host.SendingValue.Materialize(source, "filefrom"),
        };
        if (held is null)
            ctx.Edition.Error(DiagnosticArms.FilePhraseOperand.OperandNoDescriptionImplicitRecordCan, rules.Statement,
                WrittenSource.Of(send), rules.MoveRule.At(ctx.Edition.DialectLevel, file.Organization));
        return held;
    }

    /// <summary>
    /// Bind a <c>… INTO identifier-1</c> phrase into its implicit MOVE, the sequential READ, the keyed READ and
    /// the sort RETURN (ISO §2023:14.9.30.4 GR4b and §2023:14.9.34.4 GR5b, which are the same sentence: "The current
    /// record is moved from the record area to the area specified by identifier-1 according to the rules for the
    /// MOVE statement without the CORRESPONDING phrase").
    ///
    /// <para>The sender is the record area sliced to its §2023:13.18.43.4 GR16 byte count, and (for a FORMAT 2
    /// <c>RECORD IS VARYING</c> file only) designated an alphanumeric group move by those same rules. That
    /// choice is <see cref="BoundCurrentRecord"/>'s and is built in one place;
    /// it is bound here, with the move it belongs to, because an operand is a bind-time object.</para>
    ///
    /// <para>The verb's own syntax rules for the phrase are applied FIRST (§2023:14.9.30.3 SR1/SR2 for READ and
    /// §2023:14.9.34.3 SR2/SR3 for RETURN, through <c>IntoReceiverRules.CheckIntoReceiver</c>)
    /// exactly as <see cref="BindFromPhrase"/> applies each FROM verb's own rules before handing the pair to
    /// <see cref="BindMoveOf"/>. Without this check they would be applied by no one: the operand would be resolved and never inspected, so a
    /// strongly-typed group could be filled from an alphanumeric record image, which nothing else in this
    /// compiler allows. The check runs here rather than at the three binders because this is the one place all
    /// three funnel through: the next INTO-bearing verb inherits it by construction.</para>
    ///
    /// <para>The move is bound even when the phrase is refused, because these are pure checks (the
    /// <see cref="IntoReceiverRules"/> contract) and the bound shape downstream (<c>BoundRead.IntoMove</c> and its
    /// siblings) stays what every emitter and drift test expects for a statement that was written.</para>
    /// </summary>
    public BoundMove BindIntoPhrase(FileModel file, Place area, Place receiver, IntoPhraseRules rules)
    {
        using var atReceiver = ctx.Edition.On(receiver);
        _intoRules.CheckIntoReceiver(file, receiver, rules);
        // §2023:13.18.43.4 GR16a reads the DEPENDING item; GR16 b) applies when the phrase is absent. Resolved
        // here, once, for all three INTO arms: the sequential READ, the keyed READ and the sort RETURN.
        Place? depending = file is { Varying.DependingOperand: not null, VaryingDependingItem: { } d }
            ? ctx.Refs.Places.ResolveOccurrence(d, file.VaryingDependingOccurrence) : null;
        // A FIXED-length file keeps the plain record-area operand: its current record is the whole area
        // (§2023:13.18.43.4 GR6, integer-1 bytes in every record), including the short-final-record '04' case of
        // §2023:14.9.30.4 GR14, where the area right of the last valid character is undefined rather than short.
        // Except where the RECORD clause sizes the record larger than every description (FileModel.
        // RecordClauseExceedsDescriptions): the area then holds only the leading description-wide part of
        // the record, and the current record the move sends is the clause's size (§2023:13.18.43.4 GR6; §1985:VII.3.8.4 GR3
        // with VII.4.4.4 GR8b), so it is the current record, designated an alphanumeric group move because it is no one
        // data item the descriptions define.
        bool formatTwo = file.Varying is { VaryingClause: true };
        BoundOperand sender = file.Varying is not null || file.RecordClauseExceedsDescriptions
            ? new BoundCurrentRecord(area, file, depending, formatTwo || file.RecordClauseExceedsDescriptions)
            : new BoundFieldOperand(area);
        return BindMoveOf(
            sender,
            [receiver], rules.PhraseAt(ctx.Edition.DialectLevel, file.Organization));
    }

    /// <summary>
    /// The §2023:14.9.25.3 SR1 operand-class check on one bound MOVE (Format 1): version-invariant, every sender and
    /// receiver kind. The SR5 figurative edition gates live in
    /// <c>VersionConformancePass.GateMove</c> and the pre-removal storage marking in
    /// <see cref="MarkFillImageStorage"/>, so what this method checks is one rule: "The class of identifier-1 or
    /// identifier-2 shall not be index, message-tag, object, or pointer."
    /// </summary>
    private void MoveOperandClassChecks(BoundOperand source, IReadOnlyList<Place> targets,
                                        ImplicitMovePhrase? implicitOf)
    {
        // The §2023:14.9.25.3 SR1 class check FIRST, version-invariant, every operand kind: "The class of
        // identifier-1 or identifier-2 shall not be index, message-tag, object, or pointer." A MOVE operand of
        // one of those classes is invalid at every edition, never an Annex-E removal (the 0902 row does not
        // call it "permitted through 2014").
        // SR1 reaches a function sender through §2023:15.2 GR6 ("Index functions.
        // These are of the class and category index.", MAX/MIN over index arguments is one). Its result's
        // storage category (Numeric) makes it look like a numeric sender here, so without the class reader
        // MOVE FUNCTION MAX(IX1 IX2) TO 9(n) would silently store an occurrence-number image (GR-15.2-6).
        // Both sender arms ask one reader: MoveTable16.SenderClassRefusal classifies
        // through OperandClass.ClassOf (the one §2023:8.5.2.1 Table-2 answer) so §2023:14.9.20.3 SR4's
        // hypothetical MOVE (INITIALIZE REPLACING) gets the identical verdict, and the index-name sender shape
        // is covered by construction.
        // The receiving arm asks the same reader, not a hand-written USAGE test: all of the index, message-tag, object and
        // pointer usages are live, so `MOVE P TO Y` over a USAGE POINTER sender would otherwise print
        // Y=[WiseOwl.Cobol] (the CLR carrier's type name) into an alphanumeric item, and `MOVE NULL TO P` would reach
        // Roslyn and surface CS0029 about generated C#. One rule, one core, asked of both positions.
        if (MoveTable16.SenderClassRefusal(source, ctx.Edition.Edition) is { } classRefusal)
        {
            string via = ImplicitMovePhrase.Via(ctx.Edition.Edition, implicitOf);
            if (source is BoundFieldOperand sIdx)
                ctx.Edition.Error(DiagnosticArms.MoveOperandClassNotAllowed.SendingItem, classRefusal,
                    SectionDataItem.IsCompilerTemporary(sIdx.Place.Item) && sIdx.Place.Item.WrittenName is null ? SectionDataItem.TemporaryPhrase : sIdx.Place.Item.DisplayName,
                    via);
            else
                ctx.Edition.Error(DiagnosticArms.MoveOperandClassNotAllowed.Sending, classRefusal, via);
        }
        foreach (var t in targets)
            if (MoveTable16.ReceiverClassRefusal(t, ctx.Edition.Edition) is { } recvRefusal)
                ctx.Edition.Error(DiagnosticArms.MoveOperandClassNotAllowed.Receiving, recvRefusal,
                    ImplicitMovePhrase.WhereOf(ctx.Edition.Edition, implicitOf, t.Item.DisplayName));

        // (The §2023:14.9.25.3 SR5 edition gates, MoveAllDigitIntegerObsolete2023 / MoveQuoteNumericObsolete2014 /
        // MoveAlphanumericFigurativeRemoved2023, live in the post-bind VersionConformancePass,
        // which re-derives the same classification from the bound MOVE's written source. The pre-removal storage
        // marking is MarkFillImageStorage, off the constructed node.)
    }

    /// <summary>
    /// Pre-removal fill storage (reachable at 85/2002/2014 + 2023 --permissive regardless of the SR5 gate, and at
    /// every edition through §2023:14.9.25.4 GR2): a NON-digit fill, SPACE/QUOTE/HIGH-VALUE/LOW-VALUE, an ALL literal
    /// with a non-digit, or the figurative SPACE GR2 substitutes for a zero-length literal, deposits the fill
    /// CHARACTERS as the receiver's character image (provisional; the pre-2023 fill, MOVE QUOTE TO
    /// PIC 9(3) leaves three quotation marks, IS NUMERIC is then false, and a later read decodes deterministically
    /// per §2023:14.6.13.2). Flag an eligible elementary numeric-DISPLAY receiver <c>StoreAsImage</c>: the same
    /// §2023:14.9.25.4 GR4 whole-group image substrate, never a parallel mechanism.
    /// <para>Eligibility is the node's own <see cref="MoveKind"/>, asked of the constructed
    /// <see cref="BoundMove"/>. It is not a hand-copy of <see cref="MoveClassifier"/>'s
    /// figurative-into-numeric test, that would be two statements of one rule, and the copy could not
    /// see the GR2/GR3 substitution the classifier applies, so <c>MOVE "" TO PIC 9(3)</c> would render a
    /// space image into an item with no image backing. What remains below is only the STORAGE-shape half the kind
    /// does not decide: a digit-only ALL stores its numeric value natively (it classifies Convert, so the kind
    /// already excludes it), a numeric-edited receiver is string-backed by nature (likewise not this kind), a
    /// Tier-B REDEFINES window / NumericImagePlace already writes its image, and a REDEFINES shared-storage alias
    /// keeps its (already-run) tier flag. <c>MoveEmitter</c> (through <c>NumericMove.BuildFillImage</c>) reads the same
    /// kind, which is what keeps the two ends in step.</para>
    /// </summary>
    private void MarkFillImageStorage(BoundMove move)
    {
        for (int i = 0; i < move.Targets.Count; i++)
        {
            var t = move.Targets[i];
            // Two reasons, one storage fact: the sender is the fill (a written figurative / non-digit ALL, or the
            // one §2023:14.9.25.4 GR2 substitutes for a zero-length literal), or the sender may be the fill at run
            // time (GR1's zero-length-item clause, the emitted store's zero arm writes the same image, so the
            // receiver has to be able to hold one whichever way the test goes).
            if (move.Stores[i].Kind is not MoveKind.FigurativeToNumericImage
                && MoveClassifier.ZeroLengthItemRoute(move.Stores[i].Sender, t) is null) continue;
            if (t is not (RedefViewPlace or NumericImagePlace) && t.OwnsStorageCell && IsCharacterImageNumeric(t.Item))
                ctx.Data.State.ImageForcedItems.Add(t.Item);   // the collected image fact
        }
    }

    /// <summary>ISO §2023:14.9.25.3 SR2, SR6-SR10 for one MOVE, per receiver: asked of <see cref="MoveTable16.Validity(BoundOperand, Place, EditionInfo)"/>
    /// and framed here under each rule's own diagnostic (COBOL1533 · COBOL1931 · COBOL0819). Version-
    /// invariant: SR5's edition rows are <c>VersionConformancePass</c>'s.</summary>
    private void MoveCategoryLegality(BoundOperand source, IReadOnlyList<Place> targets,
                                      ImplicitMovePhrase? implicitOf)
    {
        foreach (var t in targets)
        {
            // The whole §2023:14.9.25.3 validity question, asked of the one chain. This method does
            // not compose ShapeRefusal + Refusal by hand or skip GROUP receivers, nor ask SR2 and SR9 through
            // separate screens: several calls to answer one question is the shape that lets INITIALIZE and INVOKE ask a subset. The
            // rules live in MoveTable16.Validity, in SR order; what stays here is the explicit statement's
            // framing: each rule's own diagnostic code, and SR10's --permissive re-reading.
            // A GROUP receiver is asked too. Table 16 exempts it itself (§2023:14.9.25.4 GR4) and SR2/SR9 are
            // group rules; the one rule a skipped group receiver would hide is SR8, whose letter ("identifier-2 shall
            // reference a numeric or numeric-edited item") a group item does not satisfy. MOVE CORRESPONDING's
            // pairing filter reads it that way, and the written MOVE agrees with it.
            using var atReceiver = ctx.Edition.On(t);
            if (MoveTable16.Validity(source, t, ctx.Edition.Edition) is not { } refusal) continue;
            FrameMoveRefusal(refusal, source, Table16Operand.Of(t), t is RefModPlace, t.DescribedItem,
                             t.Item.DisplayName, implicitOf);
        }
    }

    /// <summary>The validity question of an implicit MOVE whose receiver is a position, not a data item: asked of
    /// the same screens and framed by the same code as the written MOVE. <c>GOBACK RETURNING x</c>
    /// with no header RETURNING item moves <c>x</c> to the run unit's exit status, an elementary integer with no
    /// description entry. Asking only §2023:14.9.25.3 SR1's class half of that MOVE would let a boolean operand
    /// that the header-RETURNING arm refuses (SR10, Table 16: boolean to numeric is "No") compile clean and
    /// abort at run time. The sender-class screen (SR1) and the whole
    /// aborted at run time. The sender-class screen (SR1) and the whole
    /// <see cref="MoveTable16.Validity(BoundOperand, Table16Operand, DataItem?, EditionInfo)"/> chain (SR2, SR6-SR10) are asked
    /// here, in the order <see cref="BindMoveOf"/> asks them of a place, and a refusal is reported under the
    /// rule's own diagnostic.</summary>
    /// <param name="source">The sending operand.</param>
    /// <param name="receiver">The Table-16 position of the conceptual receiving item.</param>
    /// <param name="receiverName">How a diagnostic names that receiver.</param>
    /// <param name="implicitOf">The phrase that made the move.</param>
    internal void ScreenImplicitMoveToPosition(BoundOperand source, Table16Operand receiver, string receiverName,
                                               ImplicitMovePhrase implicitOf)
    {
        MoveOperandClassChecks(source, [], implicitOf);
        if (MoveTable16.Validity(source, receiver, receiverItem: null, ctx.Edition.Edition) is { } refusal)
            FrameMoveRefusal(refusal, source, receiver, receiverIsView: false, receiverItem: null, receiverName, implicitOf);
    }

    /// <summary>One refused receiver of a MOVE, framed under its rule's own diagnostic (COBOL1533 · COBOL1931 ·
    /// COBOL0819): the framing shared by the written MOVE (per place) and an implicit move to a position
    /// (<see cref="ScreenImplicitMoveToPosition"/>), so the two cannot word one refusal differently.</summary>
    private void FrameMoveRefusal(MoveRefusal refusal, BoundOperand source, Table16Operand receiverPos,
                                  bool receiverIsView, DataItem? receiverItem, string? receiverName,
                                  ImplicitMovePhrase? implicitOf)
    {
        string where = ImplicitMovePhrase.WhereOf(ctx.Edition.Edition, implicitOf, receiverName);
        switch (refusal.Rule)
        {
            case MoveRule.StrongGroup:
                // StrongGroup is keyed on a strongly-typed group receiver, which is always a plain data item.
                ctx.Edition.Error(DiagnosticArms.StrongMoveMismatch.MoveStronglyTypedGroup, receiverItem!.DisplayName, refusal.Reason,
                    ImplicitMovePhrase.Via(ctx.Edition.Edition, implicitOf));
                break;
            case MoveRule.VariableLength:
            {
                // Name the operand that is the variable-length group: the receiver when it is one.
                var vl = receiverItem is not null && VariableLengthCompatibility.IsVariableLength(receiverItem)
                    ? receiverItem : MoveTable16.OperandItem(source)!;
                    using var atGroup = ctx.Edition.On(ReferenceEquals(vl, receiverItem) ? null : source);
                ctx.Edition.Error(DiagnosticArms.MoveVariableLengthIncompatible.RequiresTwoGroupsCompatibleSpecified, vl.DisplayName,
                    refusal.Reason, ImplicitMovePhrase.Via(ctx.Edition.Edition, implicitOf));
                break;
            }
            case MoveRule.SourceShape:
                ctx.Edition.Error(DiagnosticArms.MoveShapeInvalid.SourceShape, where, refusal.Reason);
                break;
            // Table 16 has no row for a sender of a class SR1 bars, which MoveOperandClassChecks has refused.
            case var _ when MoveTable16.SenderClassRefusal(source, ctx.Edition.Edition) is not null:
                break;
            default:
                Table16Framing(source, receiverPos, receiverIsView, where, refusal.Reason);
                break;
        }
    }

    /// <summary>SR10's framing: the two leniencies, a numeric-typed function into a character
    /// receiver (Table 16's Noninteger row; the docs/conformance item-92 text
    /// form) and a reference-modified ALPHABETIC view read as plain alphanumeric (GnuCOBOL's reading), accepted under --permissive with a warning when the lenient reading admits the move;
    /// every other refusal is an error on both axes. It re-asks TABLE 16 alone, and that is the rule: the lenient
    /// reading is defined against Table 16's cells, and the chain has already cleared SR2/SR8/SR9 to get here.</summary>
    private void Table16Framing(BoundOperand source, Table16Operand receiverPos, bool receiverIsView, string where, string refusal)
    {
        Table16Operand senderPos = MoveTable16.SenderPosition(source);
        // A numeric function-identifier in any of its trees (unfolded, folded, the run-time LENGTH sum): the one reader, so a folded and an
        // unfolded call of one function take one --permissive framing. A string-class function has no Noninteger row
        // for the leniency to relax, so it needs no flag.
        bool senderIsFunction = IntegerArgumentRules.NumericFunctionResult(source) is not null;
        bool senderIsView = source is BoundFieldOperand { Place: RefModPlace };
        if (ctx.Edition.Permissive
            && MoveValidity.Table16Refusal(Table16Operand.Lenient(senderPos, senderIsFunction, senderIsView).Heading,
                Table16Operand.Lenient(receiverPos, false, receiverIsView).Heading,
                MoveTable16.CitationsOf(ctx.Edition.Edition)) is null)   // only the verdict is read: no reason is shown
            ctx.Edition.Tolerated(senderIsFunction
                ? DiagnosticArms.MoveShapeInvalid.AcceptedUnderPermissiveFunctionLiteralText
                : DiagnosticArms.MoveShapeInvalid.AcceptedUnderPermissiveReadingReferenceModified, where, refusal);
        else
            ctx.Edition.Error(senderIsFunction && senderPos is { Category: PicCategory.Numeric, IsNonInteger: true }
                ? DiagnosticArms.MoveShapeInvalid.MoveInvalidNumericTypedFunctionNoninteger
                : DiagnosticArms.MoveShapeInvalid.MoveInvalid, where, refusal);
    }


    /// <summary>
    /// Ref-mod store backing: a MOVE into a reference-modified
    /// slice of a numeric USAGE-DISPLAY item writes CHARACTERS into the item's character positions
    /// (§2023:8.4.3.3.4 GR6, the unique result is an elementary alphanumeric item). Without image backing the resolver
    /// wraps <c>NumericImagePlace(long)</c> and the spliced image round-trips through the <c>long</c> on
    /// store, silently losing any non-digit deposit (<c>MOVE SPACE TO N(1:2)</c> would leave N's digits, and the
    /// observable result would flip with whether unrelated code elsewhere image-backed the item). Mark the
    /// underlying item <c>StoreAsImage</c> at bind time for every sender kind: digits round-trip either way,
    /// so the flag is safe, and the byte-semantics model (a ref-mod store is a character-cell write) is what
    /// §2023:14.6.8's fixed-width transfer implies. Same substrate + eligibility as the figurative pass; a Tier-B
    /// window already writes character images; a REDEFINES-class member keeps its (already-run) tier
    /// classification: the emitter's narrow loud guard covers that residue.
    /// </summary>
    private void MarkRefModStoreImage(IReadOnlyList<Place> targets)
    {
        foreach (var t in targets)
            if (t is RefModPlace { OwnsStorageCell: true } rm
                && IsCharacterImageNumeric(rm.Item))
                ctx.Data.State.ImageForcedItems.Add(rm.Item);   // the collected image fact
    }

    /// <summary>The one eligibility of both image marks above, a figurative fill and a reference-modified store:
    /// a numeric item whose USAGE is a CHARACTER form, DISPLAY or NATIONAL (§2023:13.18.60.4 GR7 / GR8, an
    /// alphanumeric or a national coded character set represents it), outside a REDEFINES class, never a float. Without usage
    /// NATIONAL a pre-2023 <c>MOVE LOW-VALUE TO</c> a <c>PIC 9 USAGE NATIONAL</c>
    /// item would reach the emitter's "without image-backed storage" guard and stop the run unit with
    /// NotImplementedCobolFeatureException. The mark is the carriage, not the image form.</summary>
    private static bool IsCharacterImageNumeric(DataItem item) =>
        item is { Class: null, Pic: { Category: PicCategory.Numeric, IsFloat: false, Usage: Usage.Display or Usage.National } };
}
