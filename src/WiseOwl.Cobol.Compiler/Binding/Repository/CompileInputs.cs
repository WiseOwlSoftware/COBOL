// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Expressions;
using WiseOwl.Cobol.Frontend.Preprocessor;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Compiler.Binding.Repository;

/// <summary>
/// ⛔ THE ONE PLACE A <see cref="CompileState"/> IS PRODUCED (DESIGN-external-repository §6.1): the compile-time
/// inputs of one compilation group that change what its source means — the per-compilation <see cref="EditionContext"/> (the
/// edition and <c>--permissive</c>, <c>--sign-encoding</c>, <c>--numeric-display</c>, <c>--flag-extensions</c>), the
/// <c>&gt;&gt;COBOL-WORDS</c> map and the four directive folds and the compilation-variable table that
/// <see cref="BindSession"/> carries — gathered where the binder has them all, and asked for the state at one source line.
/// <para>The state at a line is the state a source element that begins on that line is bound under: the directives fold
/// strictly before the line (a directive occupies its own line and governs the text that follows, ISO §2023:7.3.4 GR5), so a skeleton
/// states the checking and propagation its definition was written under, not the group's last directive.</para>
/// <para><c>CompileStateDriftTests</c> holds the members of <c>CompilerDriver.Options</c> and <c>BindSession</c> against this
/// type and <see cref="CompileState"/>: a new option or directive state is red until it is a field here or is named as
/// changing no meaning.</para>
/// </summary>
internal sealed record CompileInputs(EditionContext Edition, CobolWordsMap Words, TurnState Turn, OnOffDirectiveState Propagate,
    OnOffDirectiveState RefModZeroLength, OnOffDirectiveState LeapSecond, DirectiveTimeline<CompilationVariableEvent> Variables)
{
    /// <summary>The state a source element beginning on <paramref name="line"/> (a resultant line, the parse tokens' frame) is
    /// compiled under.</summary>
    public CompileState At(int line) => new(Edition.DialectLevel, Edition.Permissive, Edition.SignEncoding, Edition.FlagExtensions,
        RepositoryVocabulary.Persisted(Edition.NumericDisplay), Words.DirectiveText, FoldsAt(line), VariablesAt(line));

    /// <summary>The state a parameterized definition is published under: <see cref="At"/> its first line, its compilation variables
    /// recorded with each change written inside the definition at the token it precedes (<see cref="RecordedVariables"/>; ISO §2023:7.3.11.4
    /// GR1: a definition governs the "text that follows" it, GR2 and GR3 end or replace it, and §2023:7.3.20.4 GR1/GR3 let a POP restore an
    /// earlier table). The table can change only at the line of a DEFINE or of a POP that revokes one; at each such line inside the
    /// definition the record states every name whose state the line changed, as it stands after the line.</summary>
    public CompileState AtDefinition(Antlr4.Runtime.ParserRuleContext definition)
    {
        var tokens = Oo.SkeletonText.Tokens(definition);
        int first = definition.Start.Line, last = tokens.Count == 0 ? first : tokens[^1].Line;
        var changeLines = Enumerable.Range(0, Variables.Count).SelectMany(i => new[] { Variables[i].Line, Variables.RevokedAt(i) })
            .Where(line => line >= first && line < last).Distinct().Order();
        var changes = new List<(int Ordinal, string Directive)>();
        var before = TableAt(first);
        foreach (int line in changeLines)
        {
            int ordinal = tokens.FindIndex(t => t.Line > line);   // the first token of the text that follows the directive
            var after = TableAt(line + 1);
            foreach (var (name, now) in after)
                if (!Equals(before.GetValueOrDefault(name), now))
                    changes.Add((ordinal, now is { Value: { } value } ? DefineLine(name, value) : $">>DEFINE {name} OFF"));
            before = after;
        }
        return At(first) with { CompilationVariables = RecordedVariables.Write(VariablesAt(first), changes) };
    }

    /// <summary><c>&gt;&gt;TURN</c>, <c>&gt;&gt;PROPAGATE</c>, <c>&gt;&gt;REF-MOD-ZERO-LENGTH</c> and <c>&gt;&gt;LEAP-SECOND</c> in
    /// force at <paramref name="line"/>, as the directive lines that state them (ISO §2023:7.3.25, §2023:7.3.21, §2023:7.3.23, §2023:7.3.17), in a
    /// fixed order: replayed over a default state they leave this one.</summary>
    private string FoldsAt(int line)
    {
        var text = new StringBuilder();
        foreach (var (ec, file, on, withLocation) in Turn.DirectivesInForceAt(line))
            text.Append(">>TURN ").Append(ec).Append(file is null ? "" : " " + file).Append(" CHECKING ")
                .Append(on ? (withLocation ? "ON WITH LOCATION" : "ON") : "OFF").Append('\n');
        if (Propagate.IsOnAt(line)) text.Append(">>PROPAGATE ON\n");
        if (!RefModZeroLength.IsUnspecifiedAt(line)) text.Append(RefModZeroLength.IsOnAt(line) ? ">>REF-MOD-ZERO-LENGTH ON\n" : ">>REF-MOD-ZERO-LENGTH OFF\n");
        if (LeapSecond.IsOnAt(line)) text.Append(">>LEAP-SECOND ON\n");
        return text.ToString();
    }

    /// <summary>The compilation variables defined at <paramref name="line"/> (ISO §2023:7.3.11.4 GR1), as <c>&gt;&gt;DEFINE</c> lines in
    /// the order their names were first defined: the value in force, as the literal that states it (each line stands alone, so the order
    /// reads nothing).</summary>
    private string VariablesAt(int line) =>
        string.Concat(TableAt(line).Where(e => e.Value is { Value: not null }).Select(e => DefineLine(e.Key, e.Value!.Value!) + "\n"));

    /// <summary>Every name a <c>&gt;&gt;DEFINE</c> before <paramref name="line"/> wrote, in the order the names were first defined, with
    /// the definition in force at the line, or null where the name is not defined there (OFF, a PARAMETER with no value, a POP).</summary>
    private OrderedDictionary<string, CompilationVariableEvent?> TableAt(int line)
    {
        var table = new OrderedDictionary<string, CompilationVariableEvent?>(CobolNames.Comparer);
        foreach (var e in Variables.Where(e => e.Line < line)) table.TryAdd(e.Name, Variables.DefinitionAt(e.Name, line));
        return table;
    }

    private static string DefineLine(string name, CtValue value) => $">>DEFINE {name} AS {Operand(value)} OVERRIDE";

    /// <summary>The literal that states <paramref name="value"/>: a name defined AS arithmetic-expression-1 "references the resultant value"
    /// of the expression (ISO §2023:7.3.11.4 GR6), evaluated at its DEFINE, so the record states that value and never the expression, whose
    /// operands may name other compilation variables (GR1: a name stands where "a literal of the category associated with the name is
    /// permitted"), which the record may state at other values. A nonnumeric literal keeps its form as written (<see cref="CtValue.WrittenLiteral"/>: a hexadecimal-alphanumeric literal stays one, §2023:7.3.10.3 SR2).</summary>
    private static string Operand(CtValue value) => value.WrittenLiteral ?? value.Category switch
    {
        CtCategory.Numeric => value.Text,
        CtCategory.Boolean => value.Bits!.ToString(),
        CtCategory.National => $"N\"{value.Text.Replace("\"", "\"\"")}\"",
        _ => $"\"{value.Text.Replace("\"", "\"\"")}\"",
    };
}
