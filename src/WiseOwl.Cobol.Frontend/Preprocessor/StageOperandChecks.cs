// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Diagnostics;

namespace WiseOwl.Cobol.Frontend.Preprocessor;

/// <summary>The directives of one compilation that conditional compilation left out, as far as a rule is asked of them outside the
/// check-only entries of <see cref="StageOperandChecks"/>.</summary>
/// <param name="edition">The targeted edition; COBOL-85 has no compiler directives, so nothing is judged there.</param>
/// <param name="isReservedName">Whether a word written where a compilation-variable-name may stand is a reserved word, which is none.</param>
public sealed class OmittedDirectives(EditionInfo edition, Func<string, bool> isReservedName)
{
    private readonly List<OmittedCobolWords> _cobolWords = [];

    /// <summary>The well-formed COBOL-WORDS directives, for the compiler to judge the categories of their words.</summary>
    public IReadOnlyList<OmittedCobolWords> CobolWords => _cobolWords;

    /// <summary>Whether <paramref name="word"/> is a reserved word and so no compilation-variable-name (§2023:8.3.2.1 SR1).</summary>
    public bool IsReservedName(string word) => edition.HasCompilerDirectives && isReservedName(word);

    /// <summary>Records a well-formed COBOL-WORDS directive at <paramref name="at"/>.</summary>
    public void NoteCobolWords(CobolWordsOp op, SourceLocation at)
    {
        if (edition.HasCompilerDirectives) _cobolWords.Add(new OmittedCobolWords(op, at));
    }
}

/// <summary>
/// The syntax-only operand check of every directive whose operand a downstream stage parses.
/// ISO §2023:7.2.1 requires compiler directives to be "syntactically correct in the initial source text and library text",
/// and the false path of a <c>&gt;&gt;IF</c> or <c>&gt;&gt;EVALUATE</c> is part of that text. The conditional-compilation
/// driver therefore asks every directive line's operand in an omitted branch too (the closed-word rows through
/// <see cref="CompilerDirectiveCatalog.CheckOperand"/>, the directives the driver itself evaluates through its own arms)
/// and for the directives a later stage owns (a row whose <see cref="DirectiveOperandSyntax.Form"/> is
/// <see cref="DirectiveOperandForm.Stage"/> and whose <see cref="DirectiveOperandSyntax.Owner"/> is not the driver) it
/// asks the owning stage's check-only entry, registered here. The driver consumes such a line in an omitted branch, so the
/// stage that would parse it never sees it: without this check <c>&gt;&gt;TURN GARBAGE ON</c> would compile clean there.
/// <para>A check-only entry parses the operand exactly as the stage does for a compiled line, reports what the stage
/// reports on its own channel, and applies nothing: it reads no timeline and changes no state. <b>One entry per owner
/// stage</b>; the owner is named by the catalog row (<c>directiveOperand.owner</c> in <c>tests/version-matrix/constructs/</c>), so a new
/// Stage row whose owner is neither the driver nor registered here fails
/// <c>CompilerDirectiveCatalogDriftTests.EveryStageOwner_HasACheckOnlyEntryOrIsTheDriver</c>, and the next case is the
/// entry and nothing else.</para>
/// </summary>
public static class StageOperandChecks
{
    /// <summary>The conditional-compilation driver, which evaluates (and so already parses) the operands of its own
    /// directives in every branch.</summary>
    public const string Driver = nameof(TextManipulationRun);

    /// <summary>A check-only entry: the directive word, its operand, the targeted dialect level, and where to report.</summary>
    private delegate void Check(string word, string operand, int dialectLevel, DiagnosticBag diagnostics, DirectivePosition position,
        OmittedDirectives omitted);

    private static readonly IReadOnlyDictionary<string, Check> ByOwner = new Dictionary<string, Check>
    {
        [nameof(TurnDirectiveProcessor)] = (_, operand, dialectLevel, bag, position, _) =>
            TurnDirectiveProcessor.CheckOperand(operand, dialectLevel, bag, position),
        [nameof(FlagDirectiveProcessor)] = (word, operand, dialectLevel, bag, position, _) =>
            FlagDirectiveProcessor.CheckOperand(word, operand, EditionInfo.Of(dialectLevel), bag, position),
        [nameof(CobolWordsDirectiveProcessor)] = (_, operand, _, bag, position, omitted) =>
        {
            if (CobolWordsDirectiveProcessor.CheckOperand(operand, bag, position.At, omitted.IsReservedName) is { } op)
                omitted.NoteCobolWords(op, position.At);
        },
    };

    /// <summary>The owner stages that have a check-only entry (the drift test's population).</summary>
    public static IEnumerable<string> Owners => ByOwner.Keys;

    /// <summary>Ask the stage that owns <paramref name="word"/>'s operand to syntax-check it, reporting to
    /// <paramref name="diagnostics"/>. A no-op for a word whose row declares no stage operand, and for one the driver
    /// itself parses. <paramref name="omitted"/> receives what a later stage judges.</summary>
    public static void CheckOmitted(string word, string operand, int dialectLevel, DiagnosticBag diagnostics, DirectivePosition position,
        OmittedDirectives omitted)
    {
        if (CompilerDirectiveCatalog.Find(word)?.DirectiveOperand is { Form: DirectiveOperandForm.Stage, Owner: { } owner }
            && owner != Driver
            && ByOwner.TryGetValue(owner, out var check))
            check(word, operand, dialectLevel, diagnostics, position, omitted);
    }
}
