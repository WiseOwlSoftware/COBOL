// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Frontend.Expressions;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Frontend.Preprocessor;

/// <summary>
/// The compilation variables of one text-manipulation run (ISO §2023:7.3.11.4): the value each name references where the run stands,
/// the names whose DEFINE was refused, and the TIMELINE of the changes, which the later stages read. The conditional-compilation
/// directives read the table as it stands, so a copybook's <c>&gt;&gt;DEFINE</c> is visible to the text after it (§2023:7.2.1, step 2).
/// </summary>
internal sealed class CompilationVariableTable
{
    private readonly Dictionary<string, CtValue> _defines = new(CobolNames.Comparer);
    // the names whose last >>DEFINE in a compiled branch was REFUSED (malformed, a directive word, an
    // operand that did not evaluate): reported once at that directive, so a later operand naming one fails silently
    // instead of reporting "not a previously-defined compilation variable". Saved and restored with `_defines`.
    private readonly HashSet<string> _refusedDefines = new(CobolNames.Comparer);
    private readonly List<CompilationVariableEvent> _events = [];

    /// <summary>Every change a DEFINE made to the table, in encounter order;
    /// <see cref="CompilationVariableEvent.Line"/> is the 0-based line of the run's OUTPUT frame.</summary>
    public IReadOnlyList<CompilationVariableEvent> Events => _events;

    /// <summary>The value <paramref name="name"/> references, or null when it is not defined.</summary>
    public CtValue? ValueOf(string name) => _defines.GetValueOrDefault(name);

    /// <summary>A name that resolves to nothing because its own DEFINE was refused, and was reported there.</summary>
    public bool IsRefused(string name) => _refusedDefines.Contains(name);

    /// <summary><paramref name="name"/> references <paramref name="value"/> from here on.</summary>
    public void Define(string name, CtValue value) => _defines[name] = value;

    /// <summary><paramref name="name"/> is not defined from here on (§2023:7.3.11.4 GR2).</summary>
    public void Undefine(string name) => _defines.Remove(name);

    /// <summary>Record what the DEFINE directive at output-frame line <paramref name="line"/> did.</summary>
    public void Record(int line, DefineEffect effect)
    {
        // The live set the evaluator reads and the timeline the later stages read record the SAME fact:
        // this directive refused the name, or wrote it and ended any earlier refusal.
        if (effect.Refused) _refusedDefines.Add(effect.Name); else _refusedDefines.Remove(effect.Name);
        _events.Add(new CompilationVariableEvent(line, effect.Name,
            effect.Refused ? null : ValueOf(effect.Name), effect.Written, effect.Refused));
    }

    /// <summary>Move the events from the <paramref name="first"/> on to the lines <paramref name="moved"/> gives them.</summary>
    public void MoveEvents(int first, Func<int, int> moved)
    {
        for (int i = first; i < _events.Count; i++)
            _events[i] = _events[i] with { Line = moved(_events[i].Line) };
    }

    /// <summary>What a PUSH saves and a POP restores: every instance at once (§2023:7.3.22.4 GR3).</summary>
    public DirectiveValueCarrier<(Dictionary<string, CtValue> Defines, HashSet<string> Refused)> Carrier => new(
            () => (new Dictionary<string, CtValue>(_defines, CobolNames.Comparer), new HashSet<string>(_refusedDefines, CobolNames.Comparer)),
            saved =>
            {
                _defines.Clear(); foreach (var (k, v) in saved.Defines) _defines[k] = v;
                _refusedDefines.Clear(); _refusedDefines.UnionWith(saved.Refused);
            });
}
