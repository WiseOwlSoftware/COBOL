// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.StatementRules;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Validation;

/// <summary>
/// THE GENERAL-FORMAT SCREENS OF A SOURCE THE FRONT END REFUSED. Such a source is never bound, and the refusals the superset grammar
/// leaves to the bind would then surface only on the next compile. Those that read nothing but the written syntax are made here, so one
/// compile names them beside the syntax errors (ISO §2023:4.2.2: "violations of the general formats"): a closed general format's
/// residue, repetitions and separator periods (<see cref="ClosedFormatPass"/>), and an arithmetic statement no format prints
/// (<see cref="ArithmeticFormatShape"/>). A refusal that needs a declaration, a category or a name stays with the bind.
/// <para>They judge only what the parse read soundly (<see cref="ParseFaults"/>), and say nothing at a place the front end already
/// reported, so no word is named twice.</para>
/// </summary>
internal static class FaultedSourceScreens
{
    /// <summary>Screen <paramref name="tree"/>, reporting on <paramref name="edition"/>. <paramref name="reported"/> are the front end's
    /// diagnostics.</summary>
    internal static void Run(CobolParserCore.CompilationGroupContext tree, EditionContext edition, IReadOnlyList<Diagnostic> reported)
    {
        var faults = new ParseFaults(tree);
        var places = reported.Where(d => d.IsError).Select(PlaceOf).ToHashSet();
        var lanes = FusedRuleWalk.Run(edition, [tree], new ClosedFormatPass(edition, faults.Judges), new ArithmeticShapeScreen(edition, faults));
        foreach (var lane in lanes)
        {
            lane.Entries.RemoveAll(e => places.Contains(PlaceOf(e.Record)));
            edition.Replay(lane);
        }
    }

    private static (string? File, int? Line, int? Column) PlaceOf(Diagnostic diagnostic)
        => (diagnostic.Location?.FileName, diagnostic.Location?.Line, diagnostic.Location?.Column);

    private sealed class ArithmeticShapeScreen(EditionContext edition, ParseFaults faults) : IRuleWalkParticipant
    {
        public void Register(FusedRuleWalk.RuleSetBuilder rules)
        {
            rules.On<CobolParserCore.AddStatementContext>(Screen);
            rules.On<CobolParserCore.SubtractStatementContext>(Screen);
            rules.On<CobolParserCore.DivideStatementContext>(Screen);
        }

        private bool Screen(ParserRuleContext statement)
        {
            if (ArithmeticFormatShape.Of(statement) is not { } violation || !faults.Judges(statement)) return true;
            using var at = edition.At(violation.At ?? statement);
            edition.Error(violation.Message);
            return true;
        }
    }
}
