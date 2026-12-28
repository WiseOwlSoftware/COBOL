// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Runtime.CompilerServices;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Frontend.Expressions;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Frontend.Preprocessor;

/// <summary>
/// One change to the compilation-variable table that a <c>&gt;&gt;DEFINE</c> directive made (ISO §2023:7.3.11):
/// on resultant line <paramref name="Line"/>, <paramref name="Name"/> came to reference
/// <paramref name="Value"/>, or, when <paramref name="Value"/> is null, ceased to be defined (§2023:7.3.11.4 GR2, the OFF
/// phrase; GR4, a PARAMETER the operating environment supplies no value for).
/// </summary>
/// <param name="Line">The 1-based resultant line of the DEFINE directive, the parser tokens' frame.</param>
/// <param name="Name">compilation-variable-name-1 as written.</param>
/// <param name="Value">The value the name references after the directive, or null when it is not defined.</param>
/// <param name="Written">The DEFINE operand as written (empty for OFF and PARAMETER), the "text represented by"
/// the name, which a directive literal slot screens with its own literal rules (§2023:7.3.10.3 SR2's "shall not be
/// specified in hexadecimal-alphanumeric format" is a rule about the written literal, not its value).</param>
/// <param name="Refused">True when the directive was refused (malformed, a compiler-directive word, or an operand
/// that did not evaluate; reported at the directive): the table did not change, so
/// <see cref="CompilationVariableTimeline.DefinitionAt"/> passes over the event, and
/// <see cref="CompilationVariableTimeline.StandingAt"/> reads it so a later use of the name fails silently
/// instead of reporting the name undefined. <paramref name="Value"/> and <paramref name="Written"/> are then empty.</param>
public sealed record CompilationVariableEvent(int Line, string Name, CtValue? Value, string Written, bool Refused = false);

/// <summary>
/// The question every non-conditional-compilation use of a compilation variable asks of the table's
/// <see cref="DirectiveTimeline{T}"/> (ISO §2023:7.3.11.4 GR1: "In text that follows a DEFINE directive specifying
/// compilation-variable-name-1 without the OFF phrase, compilation-variable-name-1 may be used … in any compiler
/// directive where a literal of the category associated with the name is permitted, … or in a constant entry where
/// the FROM phrase is specified"): which definition, if any, is in force at a given line. The table is a timeline,
/// never a final map, because GR1 scopes a definition to the text that follows it: a constant entry written between
/// <c>&gt;&gt;DEFINE X AS 1</c> and <c>&gt;&gt;DEFINE X AS 2 OVERRIDE</c> reads 1.
/// </summary>
public static class CompilationVariableTimeline
{
    /// <summary>The definition of <paramref name="name"/> in force at a construct on <paramref name="siteLine"/>: the
    /// most recent DEFINE of that name written before the site that was not refused (a refused one changed nothing)
    /// and not revoked by a <c>&gt;&gt;POP</c> (§2023:7.3.20.4
    /// GR1/GR3 restore the whole table, §2023:7.3.22.4 GR3), or null when that DEFINE specified OFF, supplied no PARAMETER
    /// value, or no DEFINE of the name precedes the site, the name's defined condition is then false (§2023:7.3.11.4
    /// GR2). The match ignores case: "COBOL basic letters appearing elsewhere within the compilation group are treated
    /// in a case-insensitive manner" (§2023:8.1.3.2 GR3a).</summary>
    public static CompilationVariableEvent? DefinitionAt(
        this DirectiveTimeline<CompilationVariableEvent> timeline, string name, int siteLine) =>
        timeline.Of(name).TryLastInEffectBefore(siteLine, ev => ev.Line, out var last, ev => !ev.Refused)
        && last.Value is not null ? last : null;

    /// <summary>The events of one name, a timeline of its own: a program can define any number of names.</summary>
    private static DirectiveTimeline<CompilationVariableEvent> Of(this DirectiveTimeline<CompilationVariableEvent> timeline, string name) =>
        s_byName.GetValue(timeline, all => all.By(ev => (string[])[ev.Name], CobolNames.Comparer))
            .GetValueOrDefault(name, DirectiveTimeline<CompilationVariableEvent>.Empty);

    private static readonly ConditionalWeakTable<DirectiveTimeline<CompilationVariableEvent>,
        Dictionary<string, DirectiveTimeline<CompilationVariableEvent>>> s_byName = [];

    /// <summary>What a use of <paramref name="name"/> at <paramref name="siteLine"/> stands on: its
    /// <see cref="DefinitionAt">definition</see> when it has one; else the refusal when the last directive in effect
    /// that wrote the name was refused (the use then fails silently, the refusal having been reported at its
    /// directive); else null, a name nobody defined, or whose last directive was OFF.</summary>
    public static CompilationVariableEvent? StandingAt(
        this DirectiveTimeline<CompilationVariableEvent> timeline, string name, int siteLine) =>
        timeline.DefinitionAt(name, siteLine)
        ?? (timeline.Of(name).TryLastInEffectBefore(siteLine, ev => ev.Line, out var last)
            && last.Refused ? last : null);

    /// <summary>The table the <c>&gt;&gt;DEFINE</c> directive lines <paramref name="directiveLines"/> state, read at the edition
    /// <paramref name="dialectLevel"/> by the one directive driver that wrote them, each event placed at <paramref name="siteOfLine"/> of
    /// its directive's 1-based line in <paramref name="directiveLines"/>. This is the compilation-variable table of a definition another
    /// compilation recorded (<c>RecordedVariables</c>; ISO §2023:7.3.11.4 GR1: the definition is in force in "text that follows" its DEFINE,
    /// and that text is the recorded definition's, never the reading group's).</summary>
    public static DirectiveTimeline<CompilationVariableEvent> FromDirectiveLines(string directiveLines, int dialectLevel, bool permissive,
        Func<int, int> siteOfLine)
    {
        if (directiveLines.Length == 0) return DirectiveTimeline<CompilationVariableEvent>.Empty;
        var bag = new DiagnosticBag();
        var edition = EditionInfo.Of(dialectLevel, permissive);
        var copy = new CopyProcessor([], bag, edition);
        var stated = TextManipulationDriver.Manipulate(MappedText.Identity(directiveLines, "<recorded compilation variables>"), copy,
            leaveDirectives: null, diagnostics: bag, sourcePath: null, edition, inputs: null, implicitOps: []);
        if (bag.HasErrors)
            throw new InvalidOperationException("the recorded compilation-variable lines do not read back: "
                + string.Join("; ", bag.Diagnostics.Where(d => d.IsError).Select(d => d.Message)));
        return DirectiveTimeline<CompilationVariableEvent>.Of([.. stated.CompilationVariables.Select(e => e with { Line = siteOfLine(e.Line) })]);
    }
}
