// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound.Rules;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

using Core = CobolParserCore;

/// <summary>The PERFORM statement (ISO §2023:14.9.28): its three formats — out-of-line (Format 1), inline (Format 2) and,
/// through <see cref="ExceptionPerformBinder"/>, exception-checking (Format 3) — the one control-phrase resolver covering every
/// grammar shape (the NC106A/NC176A lesson), the TIMES count, the inline head's cardinality and the §2023:14.9.28.3 SR8
/// UNTIL EXIT placement. It composes <see cref="PerformVaryingBinder"/>, the VARYING phrase. <see cref="StatementBindContext"/> composes
/// it and its PERFORM arm calls <see cref="BindPerform"/>.</summary>
internal sealed class PerformBinder(BinderContext ctx, StatementBindContext host)
{
    private PerformVaryingBinder? _varying;
    /// <summary>The PERFORM statement's VARYING phrase.</summary>
    private PerformVaryingBinder Varying => _varying ??= new PerformVaryingBinder(ctx, host);

    /// <summary>PERFORM's own procedure-name rule, quoted, for the operand diagnostic — ONE sentence with the
    /// operand and rule number substituted, because §2023:14.9.28.3 SR12 and SR13 ARE one sentence written twice.</summary>
    private string PerformNameRule(string operand, int rule)
    {
        // §2002:14.8.27.2 and §2014:14.9.27.2 state the two rules as SR11 and SR12, one below 2023's SR12 and SR13.
        string In(string clause, int number) => $"\"{operand} shall be the name of either a paragraph or a section in the same source "
            + $"element as that in which the PERFORM statement is specified\" (ISO {clause} SR{number})";
        return ctx.Edition.Edition.Cite(
            "\"Procedure-name-1 and procedure-name-2 must not name sections or paragraphs in any other program in the run unit\" "
            + "(§1985:VI.6.21.4 GR13)", In("§2023:14.9.28.3", rule),
            y2002: In("§2002:14.8.27.2", rule - 1), y2014: In("§2014:14.9.27.2", rule - 1));
    }

    public BoundStatement BindPerform(Core.PerformStatementContext p)
    {
        var names = p.procedureName();
        if (names.Length == 0)
        {
            // ⛔ ONE CARDINALITY SCREEN FOR BOTH INLINE FORMATS, ABOVE THE FORMAT-2/FORMAT-3 SPLIT.
            // It is asked here — not inside either arm — because the question the two formats ask is the SAME
            // question with a different bound (Format 2: at most one; Format 3: none), and the Format-3 arm
            // (ExceptionPerformBinder.EcBindExceptionPerform) never asked it at all: that is this project's most reproducible defect
            // shape, a dispatch with two arms and only one ever fixed.
            CheckInlineHeadCardinality(p);
            // Format 3 (exception-checking, §2023:14.9.28.2 Format 3) — any WHEN phrase, or a [WITH] LOCATION head,
            // marks the inline PERFORM as exception-checking. Everything else is a Format-2 inline PERFORM.
            if (PerformFormat.IsFormat3(p))
                return host.ExceptionPerform.EcBindExceptionPerform(p);
            // §2023:14.9.28.2 Format 2. imperative-statement-1 binds INSIDE the enclosing-construct frame, so an
            // EXIT PERFORM written in it can see the PERFORM that gives it meaning (§2023:14.9.14.3 SR8 / §2023:14.9.14.4
            // GR5) — and one written OUTSIDE every PERFORM sees no frame and is refused. The control phrase is
            // bound first and outside the frame: it is the PERFORM's own operand, not part of its body.
            CheckUntilExitPlacement(p);
            var control = BindPerformControl(p);
            bool varyingOrTest = PerformFormat.SpecifiesVaryingOrTest(p);
            IReadOnlyList<BoundStatement> body;
            using (ctx.EnterConstruct(EnclosingConstruct.InlinePerform, varyingOrTest))
                body = host.Statements.BindBlocks([p.statementBlock()]);
            // §2023:14.9.28.3 SR8's out-of-line "under": every procedure this body performs and returns from is in this
            // PERFORM's range (§2023:14.9.28.4 GR1), so an UNTIL EXIT anywhere in those procedures is under it.
            if (varyingOrTest)
                ctx.UntilExit.AddBarringRanges(ProcedureReach.ReturningTransfersIn(body), ctx.SourceLine(p));
            return new BoundInlinePerform(control, body);
        }

        // Out-of-line: the resolved procedure range — a paragraph, a SECTION (its whole paragraph range, ISO
        // §2023:14.9.28.4 GR4 — first statement of its first paragraph through the last of its last), or the THRU
        // composition (GR4/GR5b — procedure-name-1's start through procedure-name-2's end).
        // ⛔ SR12 AND SR13 ARE TWO RULES WITH ONE SHAPE, AND THEY GO THROUGH THE ONE RESOLUTION.
        // "Procedure-name-1 [-2] shall be the name of either a paragraph or a section in the same source element
        // as that in which the PERFORM statement is specified" (ISO §2023:14.9.28.3 SR12, SR13) — decided here since
        // the first binder, but delivered as a BoundUnsupported, i.e. compiled into the program as a run-time
        // abort blaming WiseOwl COBOL for a gap. Each arm names its OWN rule number; fixing one and not the other is
        // the two-arm defect this project keeps finding.
        CheckUntilExitPlacement(p);   // §2023:14.9.28.3 SR8 — a phrase rule, decided whether or not the names resolve
        if (ctx.Table.ResolveProcedureOperand(names[0], "PERFORM", PerformNameRule("Procedure-name-1", 12),
                ProcedureReferenceKind.Perform) is not { } first)
            return BoundRejected.Reported(ctx.Edition);
        var range = first.Range;
        if ((p.THRU() is not null || p.THROUGH() is not null) && names.Length >= 2)
        {
            if (ctx.Table.ResolveProcedureOperand(names[1], "PERFORM THRU", PerformNameRule("Procedure-name-2", 13),
                    ProcedureReferenceKind.Perform) is not { } thru)
                return BoundRejected.Reported(ctx.Edition);
            // ⛔ SR11 — THE DECLARATIVES CONSTRAINT ON THE COMPOSED RANGE. It is checked HERE,
            // where BOTH ends are resolved and both still carry their owning sections, because the composition
            // below throws the sections away and leaves a pc pair no later pass can ask the question of.
            using var atThru = ctx.Edition.At(names[1]);
            if (!ctx.ProcedureReferences.CheckDeclarativesRange(
                    first, thru, ProcedureNameShape.AsWritten(names[0]), ProcedureNameShape.AsWritten(names[1]), "PERFORM"))
                return BoundRejected.Reported(ctx.Edition);
            // An INVERTED range (the THRU procedure physically precedes the first, reached by GO TO — GR6
            // "there is no necessary relationship between procedure-name-1 and procedure-name-2"; NIST NC102A
            // PFM-TEST-F1-10) is legal: the dispatcher returns when the exit procedure completes, wherever it is.
            range = range.Through(thru.Range);
        }

        // ⛔ ONE PATH, EMPTY SET INCLUDED. The specified set MAY be empty — procedure-name-1
        // (or the whole THRU composition) may name a section with ZERO paragraphs, which §2023:14.4.2 permits — and
        // GR4 DEFINES that set, so an empty set is a set. The control phrase is the PERFORM's OWN semantics
        // (GR8/GR9/GR10; GR13 a) sets every induction variable BEFORE any transfer of control), and the range only
        // says what the body does; returning a BoundNop here deleted the phrase along with the body, so no
        // condition was ever evaluated and no induction variable was ever set, while the byte-identical INLINE
        // form of the same phrase gave exactly the GR13 e) answer. Emptiness now rides the RANGE
        // (PcRange.IsEmpty) into the emitter, which emits the loop scaffold around an EMPTY body.
        // §2023:14.9.33.4 GR2b's PERFORM: written in the nondeclarative portion, referencing a declarative procedure
        // (SR11 has already put both THRU ends in the one declarative section). A PERFORM written INSIDE a
        // declarative is not it — a RESUME under that one belongs to whatever ran the enclosing declarative.
        bool entersDeclarative = first.IsDeclarative && ctx.Enclosing.Declarative is null;
        if (PerformFormat.SpecifiesVaryingOrTest(p))
            ctx.UntilExit.AddBarringRanges([range], ctx.SourceLine(p));   // §2023:14.9.28.3 SR8 — its range is "under" it
        Segmentation.CheckProcedures(ctx, range, "PERFORM", "§1985:XVI.3.3.2");
        return new BoundOutOfLinePerform(range, BindPerformControl(p), ctx.SourceLine(p), entersDeclarative);
    }

    /// <summary>⛔ ISO §2023:14.9.28.3 SR8, THE ONE SCREEN — "The UNTIL EXIT phrase shall not be specified in a PERFORM
    /// statement with or under a PERFORM statement with the VARYING phrase or either the TEST BEFORE or TEST AFTER
    /// phrase". Asked of every Format-1 and Format-2 PERFORM before its control phrase binds; a
    /// Format-3 PERFORM carries no loop-control phrase (COBOL2118). Three arms, one code (COBOL2954):
    /// <list type="bullet">
    ///   <item><b>with</b> — this statement also writes VARYING or a TEST phrase. The grammar spells EXIT in every
    ///     UNTIL of a PERFORM (<c>performUntilTarget</c>) so <c>WITH TEST BEFORE UNTIL EXIT</c> and
    ///     <c>VARYING … UNTIL EXIT</c> reach this rule instead of a bare COBOL0001;</item>
    ///   <item><b>under, lexically</b> — it is inside an inline PERFORM that writes one
    ///     (<see cref="EnclosingContext.UnderVaryingOrTestPerform"/>);</item>
    ///   <item><b>under, out of line</b> — its paragraph is reached from such a PERFORM's range: recorded here and
    ///     decided by <see cref="UntilExitPlacement.Report"/> once every procedure is bound.</item>
    /// </list>
    /// "Specified" in a TEST phrase means WRITTEN (<see cref="PerformFormat.SpecifiesVaryingOrTest"/>): SR1's
    /// assumed TEST BEFORE would otherwise make SR8 forbid every UNTIL EXIT.</summary>
    private void CheckUntilExitPlacement(Core.PerformStatementContext p)
    {
        if (!PerformFormat.SpecifiesUntilExit(p)) return;
        if (PerformFormat.SpecifiesVaryingOrTest(p))
            ctx.Edition.Error(DiagnosticCatalog.PerformUntilExitPlacement,
                "the UNTIL EXIT phrase is specified in a PERFORM statement with the VARYING phrase or a TEST BEFORE / "
                + "TEST AFTER phrase: \"The UNTIL EXIT phrase shall not be specified in a PERFORM statement with or "
                + "under a PERFORM statement with the VARYING phrase or either the TEST BEFORE or TEST AFTER phrase\" "
                + "(ISO §2023:14.9.28.3 SR8)");
        else if (ctx.Enclosing.UnderVaryingOrTestPerform)
            ctx.Edition.Error(DiagnosticCatalog.PerformUntilExitPlacement,
                "the UNTIL EXIT phrase is specified in a PERFORM statement under an inline PERFORM statement with the "
                + "VARYING phrase or a TEST BEFORE / TEST AFTER phrase: \"The UNTIL EXIT phrase shall not be specified "
                + "in a PERFORM statement with or under a PERFORM statement with the VARYING phrase or either the TEST "
                + "BEFORE or TEST AFTER phrase\" (ISO §2023:14.9.28.3 SR8)");
        else
            ctx.UntilExit.AddSite(ctx.BindCursor, ctx.Edition.Cursor);
    }

    /// <summary>§2023:14.9.28.2 Formats 2 and 3, rendered from the printed page 683 / PDF 712: Format 2 is
    /// <c>PERFORM [ times-phrase | until-phrase | varying-phrase ] imperative-statement-1 END-PERFORM</c> — ONE
    /// pair of square brackets over three STACKED alternatives, so at most ONE loop-control phrase — and Format 3
    /// prints <b>no</b> loop-control phrase at all (its head is <c>[ WITH LOCATION ]</c>).
    /// <para>The grammar keeps the head a LIST on the project's superset posture, so both violations arrive here
    /// as something the binder can NAME. Before this screen, a second phrase was silently deleted by
    /// <c>BindPerformControl</c>'s <c>FirstOrDefault()</c> and a Format-3 head's phrases by the Format-3 binder
    /// never asking for one: <c>PERFORM 3 TIMES UNTIL X &gt; 100</c> ran three times, <c>PERFORM UNTIL X &gt; 4
    /// 3 TIMES</c> ran five (the FIRST phrase always won), and <c>PERFORM 3 TIMES … WHEN EC-ALL …</c> ran its
    /// body ONCE — every one of them with no diagnostic at any <c>--std</c>.</para>
    /// <para>⛔ WHY AN ERROR AND NOT THE §2023:4.2.2 WARNING — the COBOL1970 reading, which this follows: §2023:4.2.2's
    /// second paragraph obliges an implementation to be ABLE to "indicate violations of the general formats",
    /// which is the floor; its FIRST paragraph fixes what may be ACCEPTED — "An implementation shall accept the
    /// syntax and provide the functionality for all standard language elements required by this Working Draft
    /// International Standard and the optional or processor-dependent language elements for which support is
    /// claimed" — and a second loop-control phrase is neither. Refused at every edition and every strictness:
    /// nothing in the format changed across 1985/2002/2014/2023 (Format 3 is 2023-only and gated separately by
    /// COBOL0900).</para></summary>
    private void CheckInlineHeadCardinality(Core.PerformStatementContext p)
    {
        if (p.performInlineHead() is not { } head) return;
        var options = head.performOptions();
        if (options.Length == 0) return;   // a [WITH] LOCATION head — Format 3's own, screened by COBOL1597

        if (PerformFormat.IsFormat3(p))
        {
            ctx.Edition.Error(DiagnosticCatalog.PerformFormat3LoopControlPhrase,
                $"an exception-checking (Format-3) PERFORM carries the loop-control phrase "
                + $"'{PhraseName(options[0])}', and ISO §2023:14.9.28.2 Format 3 prints none — its head is "
                + "[ WITH LOCATION ] and nothing else. Write the loop as an ordinary inline PERFORM and put the "
                + "exception-checking PERFORM inside it, or the other way round");
            return;
        }
        if (options.Length > 1)
            ctx.Edition.Error(DiagnosticCatalog.PerformInlineHeadMultipleControlPhrases,
                $"an inline PERFORM carries {options.Length} loop-control phrases "
                + $"({string.Join(", ", options.Select(PhraseName))}), and "
                + ctx.Edition.Edition.Cite(
                    "§1985:VI.6.21.2 prints the TIMES, UNTIL and VARYING phrases in three formats of their own (Formats 2, 3 and 4), so "
                    + "at most one may be specified. A VARYING phrase already carries its own UNTIL",
                    "ISO §2023:14.9.28.2 Format 2 prints ONE bracket over the three stacked alternatives times-phrase / until-phrase / "
                    + "varying-phrase, so at most one may be specified. A VARYING phrase already carries its own UNTIL",
                    y2002: "ISO §2002:14.8.27.1 Format 2 prints ONE bracket over the three stacked alternatives times-phrase / until-phrase / "
                    + "varying-phrase, so at most one may be specified. A VARYING phrase already carries its own UNTIL",
                    y2014: "ISO §2014:14.9.27.1 Format 2 prints ONE bracket over the three stacked alternatives times-phrase / until-phrase / "
                    + "varying-phrase, so at most one may be specified. A VARYING phrase already carries its own UNTIL"));
    }

    /// <summary>The phrase's own name as the general format prints it, for the cardinality diagnostic.</summary>
    private static string PhraseName(Core.PerformOptionsContext o) =>
        o.performTimes() is not null ? "times-phrase"
        : o.performUntil() is not null ? "until-phrase"
        : "varying-phrase";

    /// <summary>Bind the OPTIONAL control phrase (TIMES / UNTIL / VARYING) of a PERFORM. Per ISO §2023:14.9.28 the phrase
    /// is independent of the THRU range (general format: <c>PERFORM proc-1 [THRU proc-2] [times|until|varying]</c>),
    /// but the grammar exposes it in two shapes: a direct child (<c>PERFORM proc TIMES</c>, alternatives without
    /// THRU) or wrapped in <c>performOptions</c> (the <c>PERFORM proc THRU proc [performOptions]</c> alternative and
    /// the inline <c>performOptions+</c> form). Resolving only the direct child dropped the count/condition on a THRU
    /// range, silently running the range once instead of N times (§2023:14.9.28.4 GR9) — the NC106A/NC176A defect
    /// (DEVLOG 514). This one resolver handles every shape for both inline and out-of-line PERFORM.</summary>
    private BoundPerformControl BindPerformControl(Core.PerformStatementContext p)
    {
        // The optional control phrase appears in three tree shapes: a direct child (the out-of-line
        // `PERFORM proc TIMES` alternatives), the THRU form's `performOptions?`, or the inline head's
        // `performInlineHead performOptions…` (the Formats-2/3 merge moved the inline options under the head).
        // ⛔ THE `FirstOrDefault()` IS RECOVERY AFTER A REPORTED VIOLATION, NOT A CHOICE. The
        // §2023:14.9.28.2 Format-2 bracket admits ONE phrase, so a well-formed head has exactly one here; a head with
        // more has already been refused by CheckInlineHeadCardinality (COBOL2117) before this runs, and
        // binding the first phrase merely keeps the rest of the bind from cascading. It is not the ONLY
        // treatment: silently DELETING every phrase after the first from the bound tree would hide it from every later pass,
        // and `PERFORM 3 TIMES UNTIL X > 100` would run three times with no diagnostic at any --std.
        var opt = p.performOptions() ?? p.performInlineHead()?.performOptions().FirstOrDefault();
        if ((p.performTimes() ?? opt?.performTimes()) is { } t) return new PerformTimes(CountOperand(t));
        if ((p.performUntil() ?? opt?.performUntil()) is { } u)
        {
            // UNTIL EXIT (§2023:14.9.28.4 GR11, 2023): an infinite loop (a condition that never becomes true); escape
            // is the programmer's job (inline: EXIT PERFORM; out-of-line: GOBACK/STOP). Introduction-gated in the
            // pass; §2023:14.9.28.3 SR8's placement was screened by CheckUntilExitPlacement before this runs.
            if (u.performUntilTarget().condition() is not { } condition) return new PerformForever();
            // The UNTIL condition is evaluated per iteration (§2023:14.9.28.4 GR6/GR13), so a user-function
            // reference inside it activates per evaluation — the drained-suffix wrapper, never the
            // once-per-statement hoist (§2023:8.4.3.2.4 GR1/GR6a; §2023:8.8.4.13 GR2).
            var udfMark = host.Window.Mark;
            var cond = host.Cond.BindCondition(condition);
            return new PerformUntil(host.Window.AttachPerEvaluation(cond, udfMark), u.AFTER() is not null);
        }
        if ((p.performVarying() ?? opt?.performVarying()) is { } v) return Varying.BindVarying(v);
        return new PerformOnce();
    }

    /// <summary>The TIMES count (§2023:14.9.28.2 Format 2 — <c>{identifier-1 | integer-1}</c>): an integer literal, or an
    /// identifier in any format (<see cref="SendingIdentifierBinder"/>). §2023:14.9.28.3
    /// SR2 "Identifier-1 shall be an integer" is enforced HERE for every shape through the ONE integer classifier
    /// (<see cref="OperandClass.IsIntegerOperand"/>): a scale-0 numeric elementary item that is not USAGE
    /// INDEX, or a function whose resolved type is integer (§2023:15.2 type 5). Accepting a non-integer item would
    /// iterate its unscaled digits, and a function count would run once.</summary>
    private BoundOperand CountOperand(Core.PerformTimesContext t)
    {
        using var atCount = ctx.Edition.At(t);
        BoundOperand op =
            t.integerLiteral() is { } lit ? new BoundNumericLiteral(lit.Digits())
            // A constant-name is integer-1, and meets the rules its literal meets there (§2023:13.10.4 GR1).
            : t.sendingIdentifier().dataReference() is { } word && ctx.Data.Constants.ConstantOf(word) is not null
                ? ctx.Data.IntegerOperands.ConstantIntegerText(t.sendingIdentifier(), word.cobolWord(), "PERFORM") is { } digits
                    ? new BoundNumericLiteral(digits)
                    : BoundFailure.Refused<BoundOperandError>(ctx.Edition, $"PERFORM TIMES count '{WrittenSource.Of(word)}'")
            : host.SendingId.Bind(t.sendingIdentifier(), "PERFORM TIMES count");
        // A count whose description was refused at its entry has no category to ask SR2 of (kb/Work PB7383).
        if (op is not BoundOperandError and not BoundFieldOperand { Place.DenotedItem.Pic.IsRecovery: true }
            && !OperandClass.IsIntegerOperand(op))
            ctx.Edition.Error(DiagnosticCatalog.PerformTimesCountNotInteger,
                $"PERFORM TIMES count '{WrittenSource.Of(t.sendingIdentifier(), "")}' "
                + $"shall be an integer ({ctx.Edition.Edition.CiteRuleByChain("§2023:14.9.28.3 SR2", y2002: "§2002:14.8.27.2 SR2", y2014: "§2014:14.9.27.2 SR2")}) — "
                + ctx.Edition.Edition.Cite("an integer data item or an integer literal",
                    "an integer data item, an integer literal, or an integer-type function-identifier (§2023:15.2 type 5)",
                    y2002: "an integer data item, an integer literal, or an integer function-identifier (§2002:15.1)",
                    y2014: "an integer data item, an integer literal, or an integer function-identifier (§2014:15.2)"));
        return op;
    }
}
