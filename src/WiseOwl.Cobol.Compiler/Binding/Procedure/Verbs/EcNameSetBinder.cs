// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Runtime.Exceptions;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

using Core = CobolParserCore;
/// <summary>
/// The per-statement exception-name fold (CONDITIONS_EXCEPTIONS_DESIGN D10): the checked wrapper every bound statement
/// exits through (<see cref="EcWrap"/>), which filters the names <see cref="StatementRaiseDeclarations"/> declares for
/// the statement by the >>TURN state in force, the activator stamps and the statement's location. One of the types the
/// EC binding is split into (DESIGN-architecture-review §8.3).
/// </summary>
internal sealed class EcNameSetBinder(BinderContext ctx)
{

    // ── The per-statement TurnState fold (deep-dive D10) ─────────────────────────────────────────────────────

    /// <summary>Give every <see cref="IProfiledStatement"/> in <paramref name="node"/> the activating
    /// statement's own checking profile (§2023:14.9.18.4 GR1b). A no-op when nothing is enabled at the line — the
    /// zero-scaffolding gate: such a site emits byte-identical text.
    /// <para>BOTH container shapes are traversed, and both must be: a bind-time desugar hoists its activation
    /// into a <see cref="BoundSequence"/>, and <see cref="BoundImplicitSeries.Rewrap"/> keeps a multi-operand
    /// statement's SERIES outermost with that sequence as its FIRST member, so a
    /// sequence-only recursion would miss a function-identifier written in an operand of a multi-operand
    /// CLOSE / FREE / INITIALIZE / INITIATE / OPEN / TERMINATE — the activation would carry an empty profile
    /// and the condition it stages would never be raised here. <see cref="StatementRaiseDeclarations.DeclaredRaisableNames"/> traverses the
    /// same shapes for the same reason.</para></summary>
    private static BoundStatement StampActivators(BoundStatement node, EcCheckingProfile profile) =>
        profile.IsEmpty ? node
        : node switch
        {
            BoundSequence seq => seq with { Steps = [.. seq.Steps.Select(st => StampActivators(st, profile))] },
            BoundReceiverBrackets brackets => brackets.Mapped(st => StampActivators(st, profile)),
            BoundImplicitSeries ser =>
                new BoundImplicitSeries([.. ser.Members.Select(st => StampActivators(st, profile))]),
            BoundActivationSite site => site with { Inner = StampActivators(site.Inner, profile), CheckingProfile = profile },
            IProfiledStatement a => a.WithCheckingProfile(profile),
            _ => node,
        };

    /// <summary>Wrap <paramref name="bound"/> in <see cref="BoundEcChecked"/> when the TurnState enables any
    /// exception-name RELEVANT to its kind at this statement's line (§2023:7.3.25.4 GR6); otherwise return it
    /// untouched — the zero-scaffolding gate. The relevant set is the statement kind's raise points
    /// (the implemented families; names this implementation does not yet raise bind no wrapper — the
    /// §2023:14.6.13.1.1 unimplemented-element license, recorded in the deep-dive).
    /// <para>One statement is wrapped with no name enabled: one that a condition of its operands' identification ends (<see cref="IdentificationRuleOf"/>) and whose operands activate a runtime element. An exception object
    /// needs no TURN (§2023:14.6.13.1.5), so what an activation propagates can end that statement (<see cref="EcStatementInfo.IdentificationEndsStatement"/>) in a source
    /// that enables nothing; a group with no EC feature emits nothing for the wrapper.</para></summary>
    public BoundStatement EcWrap(Core.StatementContext s, BoundStatement bound)
    {
        var identification = IdentificationRuleOf(bound);
        // A condition an activation propagates into the statement is no name the statement declares, so such a statement needs its landing without one.
        bool activationEnds = identification is not IdentificationRule.StatementGoesOn && OperandActivates(bound);
        if (ctx.EcState.Turn.EnablesNothing && !activationEnds) return bound;
        int line = s.Start.Line;
        // §2023:14.9.18.4 GR1b — THE ACTIVATOR'S HALF, stamped here because here is the one exit every statement
        // funnels through. A condition a callee's GOBACK / EXIT … RAISING stages is raised in the ACTIVATING
        // runtime element only "if checking for that exception condition is enabled in the activating runtime
        // element", and RAISING LAST EXCEPTION picks the name at RUN time — so the activating statement carries
        // THIS element's §2023:7.3.25 state at THIS line into the run. The recursion reaches the activations a
        // desugar hoisted into a sequence (a user-function reference inside a COMPUTE); a new activating node
        // inherits the stamp by implementing IProfiledStatement, never by remembering to set a property.
        if (bound is IProfiledStatement or BoundSequence or BoundImplicitSeries or BoundActivationSite or BoundReceiverBrackets)   // the shapes a profile lands on
            bound = StampActivators(bound, ctx.EcState.Turn.ProfileAt(line));
        // ⛔ ONE ENUMERATION (CONDITIONS_EXCEPTIONS_DESIGN D13): the exception-names this statement
        // can raise come from DeclaredRaisableNames — the statement-shape rows, the operand rows and the ambient rows —
        // and this is the ONE place they are filtered by the TurnState at the statement's line (§2023:7.3.25.4 GR6). Nothing
        // else computes a statement's names, so a name added to a table is checkable by construction.
        var scope = new StatementRaiseDeclarations.EcRaiseScope(OmittedArgumentBinder.ElementKindOf(ctx.SourceElement), ctx.Data.State.Configuration.Classification is not null,
            ctx.Edition.Edition.Year);
        // ⛔ THE NAME THE EDITION'S TEXT RAISES: a table names a condition by its 2014/2023 spelling; at 2002 the
        // function's locate miss and the omitted-argument reference are EC-PROGRAM-NOT-FOUND and EC-PROGRAM-ARG-OMITTED
        // (ExceptionNameRule.NameInEdition), which is what a 2002 program can write in a TURN directive or a USE statement.
        var declared = StatementRaiseDeclarations.DeclaredRaisableNames(bound, scope)
            .Select(d => (Ec: ExceptionNameRule.NameInEdition(d.Ec, scope.EditionYear), d.File))
            .Distinct()   // a sequence's steps can re-contribute a family (two hoisted activations ⇒ ProgramNames twice)
            .ToList();
        var enabled = declared.Where(d => ctx.EcState.Turn.Enabled(d.Ec, d.File, line)).ToList();
        // What an open mode of a WHEN phrase enables is known when the condition is detected (§2023:14.9.28.4 GR14): the names travel with their modes.
        var inModes = declared.Select(d => (d.Ec, d.File, Modes: ctx.EcState.Turn.EnabledInModes(d.Ec, d.File, line))).Where(d => d.Modes.Modes != 0).ToList();

        if (enabled.Count == 0 && inModes.Count == 0 && !activationEnds) return bound;
        if (enabled.Count > 0 || inModes.Count > 0) ctx.EcState.Checked = true;
        // The names an after-verb hook raises: the EC-I-O family, of a file or of the run unit's files together (COMMIT, ROLLBACK), and what
        // else a statement pairs with its file (StatementRaiseDeclarations.KeySequenceRaise).
        if (inModes.Count > 0 || enabled.Any(e => e.File is not null || e.Ec.StartsWith("EC-I-O", StringComparison.Ordinal))) ctx.EcState.IoChecked = true;
        // §2023:15.32.3 RV3: the recorded name comes from Table 12's 'Statement name' column, resolved from the
        // statement KIND (the parse rule) — the first TOKEN gave GO where Table 12 requires GO TO, and no token
        // can repair it because TO is an optional word (`GO PARA.` never spells one). kb/Work R04.
        // WITH LOCATION is resolved PER (name, file) pair — §2023:15.32.3 RV1 keys the answer on the TURN option of
        // the condition that was RAISED, so one WITH LOCATION directive must not contaminate the statement's
        // other enabled conditions (kb/Work R06; the former statement-level Any() did exactly that).
        var info = new EcStatementInfo(
            [.. enabled.Select(e => (e.Ec, e.File,
                ctx.EcState.Turn.WithLocation(e.Ec, e.File, line)))],
            Table12StatementNames.NameOf(s), EcLocation(line))
        {
            Identification = identification,
            EnabledInModes = inModes,
        };
        // ⛔ THE WRAPPER DISTRIBUTES OVER AN IMPLICIT-STATEMENT SERIES, IT DOES NOT ENCLOSE IT. A multi-operand
        // CLOSE / FREE / INITIALIZE / INITIATE / OPEN / TERMINATE / VALIDATE *is* a separate statement per operand
        // (ISO §2023:14.9.6.4 GR10, §2023:14.9.15.4 GR2, §2023:14.9.20.4 GR3, §2023:14.9.21.4 GR5, §2023:14.9.27.4 GR20, §2023:14.9.46.4 GR4,
        // §2023:14.9.50.4 GR3), and each of those seven rules names the resumption point of a declarative's RESUME …
        // NEXT STATEMENT as "the next implicit … statement, if any" — the §2023:14.9.33.4 GR2a) escape ("unless
        // general rules associated with the applicable statement specify otherwise"). The checked wrapper IS the
        // statement site the `-2` action falls out of, so one wrapper around the whole series would put the
        // landing past the LAST operand: measured as a silent wrong answer on INITIALIZE.
        // Each member gets the SAME EcStatementInfo — one written statement, one >>TURN scope, one Table-12 name
        // and one §2023:15.30.3 RV2 location — because they are one statement's implicit expansion, not seven.
        return bound is BoundImplicitSeries ser
            ? new BoundImplicitSeries([.. ser.Members.Select(m => (BoundStatement)new BoundEcChecked(m, info))])
            : new BoundEcChecked(bound, info);
    }

    /// <summary>The rule the statement <paramref name="bound"/>, inside the wrappers its operands' evaluation steps give it, has of its own for a condition of its operands'
    /// identification. A step of an operand's evaluation is not the statement: the activation of a function in an operand is no CALL.</summary>
    private IdentificationRule IdentificationRuleOf(BoundStatement bound) => bound switch
    {
        { OperandEvaluation: true } => IdentificationRule.StatementGoesOn,
        IArithmeticStatement { SizeError: not null }
            when DialectBehaviors.IsActive(DialectBehavior.SizeErrorPhraseExcludesItemIdentification, ctx.Edition.Edition.Year) => IdentificationRule.ArithmeticCeases,
        // an activation with no operand identifies nothing
        BoundCallProgram { DynamicName: null, Args.Count: 0, Returning: null } or BoundInvoke { Receiver: null, Args: null or { Count: 0 }, Returning: null } => IdentificationRule.StatementGoesOn,
        BoundCallProgram or BoundInvoke or BoundInvokeUniversal => IdentificationRule.NothingActivated,
        BoundSequence sequence => sequence.Steps.Select(IdentificationRuleOf).FirstOrDefault(static rule => rule is not IdentificationRule.StatementGoesOn),
        BoundActivationSite site => IdentificationRuleOf(site.Inner),
        BoundReceiverBrackets brackets => IdentificationRuleOf(brackets.Inner),
        _ => IdentificationRule.StatementGoesOn,
    };

    /// <summary>Does evaluating <paramref name="bound"/>'s operands activate a function, a method or a property accessor? Such an activation is a step of the sequence around
    /// the statement, or in the bracket of the receiver it identifies.</summary>
    private static bool OperandActivates(BoundStatement bound) => bound switch
    {
        IProfiledStatement => bound.OperandEvaluation,
        BoundActivationSite or BoundReceiverBrackets => true,
        BoundSequence sequence => sequence.Steps.Any(OperandActivates),
        _ => false,
    };

    /// <summary>The §2023:15.30.3 RV2b location string: part 1 the element name — "as specified in the
    /// FUNCTION-ID, METHOD-ID, or PROGRAM-ID paragraph of the function, method, or program containing the
    /// statement", so a statement inside a METHOD names the method, not its class; part 2 the procedure field —
    /// (a) no paragraph-name and no section-name: empty ("; ; "), (b) a paragraph-name, plus " OF section" when
    /// the paragraph is within a section, (c) a section-name and no paragraph-name: the section-name alone
    /// (the paragraph-name-OMITTED paragraph carries the empty name, never a placeholder — ProcedureTableBuilder);
    /// part 3 the implementor-defined line identifier (docs/CONFORMANCE.md §4 determination) — the
    /// line of the statement's first token IN THE FILE THAT PHYSICALLY HOLDS IT: a bare number for the main
    /// source, <c>copybook-name(line)</c> for a statement inside COPY-incorporated text — <paramref name="line"/>
    /// is the RESULTANT (token) line, mapped here through the preprocessing chain's origin table.</summary>
    internal string EcLocation(int line)
    {
        var origin = ctx.Edition.OriginOf(line);
        string lineId = string.Equals(origin.File, ctx.Edition.SourceFile, StringComparison.Ordinal)
            ? origin.Line.ToString()
            : $"{Path.GetFileName(origin.File)}({origin.Line})";
        string para = ctx.BindCursor >= 0 && ctx.BindCursor < ctx.Table.Paragraphs.Count ? ctx.Table.Paragraphs[ctx.BindCursor].Cobol : "";
        string? sec = ctx.BindCursor >= 0 && ctx.BindCursor < ctx.Table.ParaSections.Count ? ctx.Table.ParaSections[ctx.BindCursor]?.Name : null;
        string proc = para.Length == 0
            ? sec ?? ""                                          // (c) the section alone, or (a) nothing at all
            : para + (sec is not null ? " OF " + sec : "");      // (b) paragraph [OF section]
        string element = ctx.CurrentMethodScope?.MethodName ?? ctx.EcState.ProgramName;
        return $"{element}; {proc}; {lineId}";
    }
}
