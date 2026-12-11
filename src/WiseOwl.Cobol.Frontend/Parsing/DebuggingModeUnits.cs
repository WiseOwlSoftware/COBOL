// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;

namespace WiseOwl.Cobol.Frontend.Parsing;

/// <summary>⛔ THE ONE ANSWER TO "IS THIS SOURCE UNIT IN WITH DEBUGGING MODE?" — the units whose mode is on, as
/// <see cref="DebuggingLineRewriter"/> decided it (the only decider; kb/Work PB6242). The rewriter must decide before the parse
/// (which debugging lines and USE FOR DEBUGGING sections reach the parser depends on it), reads the SOURCE-COMPUTER paragraph
/// of each unit from the tokens and applies §2023:12.3.5.4 GR1 ("All clauses of the SOURCE-COMPUTER paragraph apply to the source unit in
/// which they are explicitly or implicitly specified and to any source unit contained within that source unit"): a unit
/// is on when it declares the mode or a unit that contains it is on. The binder asks this set rather than read the clause
/// again; §1985:XV.2.1.3 GR2 (without the mode a USE FOR DEBUGGING section is compiled as comment lines) is then
/// the same decision in the lines, the sections and the declarative binder.
/// <para>A unit is named by the character offset of its header token (<c>PROGRAM-ID</c>, <c>FUNCTION-ID</c>, <c>CLASS-ID</c>,
/// <c>INTERFACE-ID</c>, <c>METHOD-ID</c>) in the text the parse read; carrying a debugging line's carrier blanked keeps every offset.
/// Carried on the tree beside <see cref="TokenRetypes"/> (<c>CompilationUnitContext.DebuggingModeUnits</c>).</para></summary>
public sealed record DebuggingModeUnits(IReadOnlySet<int> HeaderOffsets)
{
    /// <summary>No unit is in the mode.</summary>
    public static DebuggingModeUnits None { get; } = new(new HashSet<int>());

    /// <summary>Whether <paramref name="unit"/> (a program, function, class, interface or method definition context, or a
    /// definition re-shaped from a contained program) is in WITH DEBUGGING MODE. False for a context with no header.</summary>
    public bool IsOn(ParserRuleContext unit) => HeaderOf(unit) is { } header && HeaderOffsets.Contains(header.StartIndex);

    private static IToken? HeaderOf(ParserRuleContext unit) => unit switch
    {
        CobolParserCore.ProgramUnitContext p => HeaderOf(p.identificationDivision()),
        CobolParserCore.NestedProgramContext p => HeaderOf(p.identificationDivision()),
        CobolParserCore.ClassDefinitionContext c => c.classIdParagraph()?.CLASS_ID()?.Symbol,
        CobolParserCore.InterfaceDefinitionContext i => i.INTERFACE_ID()?.Symbol,
        CobolParserCore.MethodDefinitionContext m => m.METHOD_ID()?.Symbol,
        _ => null,
    };

    private static IToken? HeaderOf(CobolParserCore.IdentificationDivisionContext? division) =>
        division?.identificationBody() is { } body
            ? body.programIdParagraph()?.PROGRAM_ID()?.Symbol ?? body.functionIdParagraph()?.FUNCTION_ID()?.Symbol
            : null;
}
