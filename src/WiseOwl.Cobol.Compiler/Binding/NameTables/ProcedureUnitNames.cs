// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding.NameTables;

/// <summary>
/// The outermost PROGRAM-ID and the FUNCTION-ID units of the compilation group by the name each declares, THE COMPILATION GROUP'S
/// TIER of the table beside its OO half, <see cref="ObjectClassNames"/> (docs/rearchitecture/DESIGN-listing.md section 6.7.1, "Step
/// 6b, remainder slice 5"; kb/Work PB5932). A definition or prototype is a source unit of the group, and a REPOSITORY
/// <c>PROGRAM word</c> or <c>FUNCTION word</c> entry of another source element names it by its WORD (§2023:12.3.8.3 SR14, SR10;
/// §2023:8.4.6.7), so the words are the group's, not one element's. A contained program is no unit of its own here: only a nested
/// CALL reaches it (§2023:14.9.4.3 SR15). An EXTERNALIZED name (§2023:12.3.8.4 GR10, GR11) is the operating environment's and no
/// COBOL word, so it is searched, not keyed here.
/// <para>Two questions are asked of the words, both of the one keyed table: which units carry a word (the candidates of
/// determination D-R3 steps 2 and 3, <see cref="GroupRepositoryProvider"/>), and the earlier function of the same sort (definition or
/// prototype) whose word a function repeats (COBOL1508, <c>BinderDriver.CheckFunctionUnits</c>).</para>
/// </summary>
internal sealed class ProcedureUnitNames
{
    /// <summary>The group's outermost programs and its functions under the name each declares, each list in source order. Programs and
    /// functions are two types of name (§2023:8.3.2.2), so one word may key both.</summary>
    private readonly Dictionary<(bool IsFunction, CobolName Name), List<BoundUnit>> _units = [];

    /// <summary>The units of <paramref name="units"/> (the group's, in source order), keyed by word: the table the
    /// same-word screen (<see cref="EarlierOfSameWord"/>) and the repository's word search (<see cref="Named"/>) read.</summary>
    internal ProcedureUnitNames(IReadOnlyList<BoundUnit> units)
    {
        foreach (var u in units)
            if (u.IsFunction || u.Parent is null)
            {
                var key = (u.IsFunction, NameKeys.Key(u.Name));
                if (!_units.TryGetValue(key, out var list)) _units[key] = list = [];
                list.Add(u);
            }
    }

    /// <summary>The group's functions (<paramref name="functions"/>) or outermost programs whose declared name is
    /// <paramref name="word"/>, in source order (none: empty): what a REPOSITORY entry of that word may name. The word reaches the
    /// group through the repository's providers as text (<see cref="IRepositoryProvider"/>), so this is the one keyed answer to which
    /// units carry it; the provider reads it in §2023:12.3.8.4 GR10's and GR11's own order (a) then b)) and never compares a unit's
    /// word itself (kb/Work PB5932, listing step 6b-r5 review round 1).</summary>
    internal IReadOnlyList<BoundUnit> Named(string word, bool functions) =>
        _units.TryGetValue((functions, NameKeys.Key(word)), out var list) ? list : [];

    /// <summary>The first function unit, in source order, of the function <paramref name="unit"/>'s own sort (a definition for a
    /// definition, a prototype for a prototype) whose user-function-name is <paramref name="unit"/>'s, when that is an EARLIER unit
    /// than <paramref name="unit"/>: the word is then repeated. A prototype and a definition of one word are the pair §2023:10.6.2
    /// SR3 legislates for, so the sorts are never compared with each other.</summary>
    internal BoundUnit? EarlierOfSameWord(BoundUnit unit)
    {
        foreach (var u in Named(unit.Name, functions: true))
            if (u.IsPrototype == unit.IsPrototype)
                return ReferenceEquals(u, unit) ? null : u;
        return null;
    }
}
