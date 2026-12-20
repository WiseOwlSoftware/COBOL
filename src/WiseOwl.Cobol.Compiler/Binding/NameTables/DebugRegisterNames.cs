// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Symbols;

namespace WiseOwl.Cobol.Compiler.Binding.NameTables;

/// <summary>The DEBUG-ITEM register names of ONE source element (docs/rearchitecture/DESIGN-architecture-review.md section 8.3
/// (10) step 8), over the element's <see cref="ElementEntries"/> and the implicit registers it activates.</summary>
internal sealed class DebugRegisterNames(ElementEntries entries, ImplicitRegisters registers, Func<int> takeUid)
{
    /// <summary>The X3.23-1985 DEBUG-ITEM special register and its members by name (§1985:XV.1.3.2: "The names of the subordinate
    /// data items in DEBUG-ITEM are also reserved words"), empty until a debugging section activates the family. The registers
    /// themselves, in the order of their implicit description, are <see cref="ImplicitRegisters.DebugRegisters"/>, a list keyed by nothing.</summary>
    private readonly Dictionary<CobolName, (DataItem Item, DebugRegisterMember Member)> _debugRegisters = [];

    /// <summary>Each register name's entry, made when the family is first activated: the standard declares the names implicitly
    /// (§1985:XV.3.2.4 GR10), so an entry stands at no position of the source, and a re-activation that widens DEBUG-CONTENTS makes a
    /// new item under the same name, never a second entry.</summary>
    private readonly Dictionary<DebugRegisterMember, SymbolId> _debugEntries = [];

    /// <summary>Activates the DEBUG-ITEM register family, or widens DEBUG-CONTENTS to <paramref name="contentsWidth"/>
    /// (<see cref="ImplicitRegisters.ActivateDebugRegisters"/>), and keys its names here, where a reference finds them
    /// (§1985:XV.3.2.4 GR10: "DEBUG-ITEM has the following implicit description").</summary>
    internal void Activate(int contentsWidth = Runtime.DebugItem.MinContentsWidth)
    {
        registers.ActivateDebugRegisters(takeUid, contentsWidth);
        _debugRegisters.Clear();
        foreach (var register in registers.DebugRegisters)
        {
            _debugRegisters[NameKeys.Key(register.Item.CobolName!)] = register;
            if (!_debugEntries.ContainsKey(register.Member))
                _debugEntries[register.Member] = entries.Enter(NameClass.DebugRegister, register.Item.CobolName!, default,
                    new NameDeclaration<DebugRegisterMember>(register.Member));
        }
    }

    /// <summary>The words of the DEBUG-ITEM family (§1985:XV.3.2.4 GR10's implicit description; §1985:XV.1.3.2 reserves
    /// them), whether or not this element activated the family.</summary>
    private static readonly HashSet<string> RegisterWords = new(StringComparer.Ordinal)
        { "DEBUG-ITEM", "DEBUG-LINE", "DEBUG-NAME", "DEBUG-SUB-1", "DEBUG-SUB-2", "DEBUG-SUB-3", "DEBUG-CONTENTS" };

    /// <summary>Whether the upper-folded <paramref name="word"/> names the DEBUG-ITEM register or one of its members at
    /// <paramref name="year"/>: an edition that reserves the family (COBOL-85; the debug module is gone from COBOL-2002,
    /// where the spelling is a user-defined word like any other).</summary>
    internal static bool IsRegisterWord(string word, int year) =>
        RegisterWords.Contains(word) && Editions.ReservedWordSet.Default.RejectsAt(word, year);

    /// <summary>The ONE wording of COBOL6442 (§1985:XV.3.2.3 SR11), for both sites that report it: the statement funnel,
    /// over a statement whose reference resolved to an activated register, and the name resolver, over a reference to the
    /// family in an element that activated none (no debugging section, or no WITH DEBUGGING MODE).</summary>
    internal const string OutsideDebuggingSectionMessage =
        "the statement references the DEBUG-ITEM special register or one of its members outside a debugging section; "
        + "X3.23-1985 USE FOR DEBUGGING syntax rule 11 restricts references to DEBUG-ITEM to references from within a debugging section";

    /// <summary>The DEBUG-ITEM register or member one word names, as the <see cref="DebugRegisterPlace"/> a reference reads, or
    /// null.</summary>
    internal (DebugRegisterPlace? Symbol, SymbolId Id) Named(CobolName key) =>
        _debugRegisters.TryGetValue(key, out var register)
            ? (new DebugRegisterPlace(register.Item, register.Member), _debugEntries[register.Member])
            : default;
}
