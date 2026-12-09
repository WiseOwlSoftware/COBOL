// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;

namespace WiseOwl.Cobol.Compiler.Binding.NameTables;

/// <summary>The END-marker checks of §2023:10.7.3: questions of the parse tree, asked before any element's table exists.</summary>
internal static class EndMarkerNames
{
    /// <summary>Does an end marker's name repeat the name its source unit's header declares (§2023:10.7.3 SR2 and SR4 to SR9: END
    /// PROGRAM for a program, SR2, and a program prototype, SR8; END CLASS, SR4; END METHOD, SR5; END INTERFACE, SR6; END
    /// FUNCTION for a user function, SR7, and a function prototype, SR9)? A question of the parse tree, asked before any element's table exists
    /// (as <see cref="PreBindConstants.Identify"/> is), and answered with the table's one name equality: two written words, both
    /// declarations, compared here so that no pass outside the namespace compares COBOL names (docs/rearchitecture/DESIGN-listing.md
    /// section 6.7.1, "Equality of COBOL names is private too").</summary>
    internal static bool Agrees(ParserRuleContext endName, ParserRuleContext declared) =>
        NameKeys.Key(endName.GetText()) == NameKeys.Key(declared.GetText());

    /// <summary>Does an END PROGRAM or END FUNCTION marker name one of <paramref name="programs"/> (the program-names of the
    /// source units of one nesting chain: the containers still open, or the programs the unit contains)? The marker then stands
    /// where another unit's belongs (§2023:10.7.3 SR3, §1985:X.2.5.3 SR3: the markers out of order).</summary>
    internal static bool NamesAny(ParserRuleContext endName, IEnumerable<ParserRuleContext> programs)
    {
        var key = NameKeys.Key(endName.GetText());
        return programs.Any(p => NameKeys.Key(p.GetText()) == key);
    }
}
