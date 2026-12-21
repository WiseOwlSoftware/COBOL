// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;

using WiseOwl.Cobol.Editions;

namespace WiseOwl.Cobol.Compiler.Binding.Validation;

/// <summary>
/// ⛔ <b>THE ONE WORDING AND SCOPE OF "THE OPERAND SHALL NOT BE THE FILE'S RECORD AREA"</b>. X3.23-1985 and
/// ISO/IEC 1989:2002 print it as a syntax rule of five statements — READ and RETURN: "The storage area associated with
/// identifier-1 and the record area associated with file-name-1 must not be the same storage area" (§1985:IX.4.5.3 SR1,
/// §1985:XI.4.3.3 SR1; §2002:14.8.29.2 SR2, §2002:14.8.32.2 SR1); WRITE, REWRITE and RELEASE: "Record-name-1 and identifier-1 must
/// not reference the same storage area" (§1985:IX.4.9.3 SR1, §1985:IX.4.6.3 SR1, §1985:XI.4.2.3 SR3; §2002:14.8.47.2 SR4,
/// §2002:14.8.33.2 SR1, §2002:14.8.30.2 SR2). The 1985 text repeats the READ, WRITE and REWRITE rules in each I-O module
/// (sequential VII, relative VIII, indexed IX), so the citation depends on the file's organization. ISO/IEC 1989:2014 drops all
/// five rules: its Annex E lists each phrase among the substantive changes not affecting existing programs (§2014:E.3 items 21,
/// 24, 25, 26 and 38: "Identifier-1 may now reference the same storage area as record-name-1"), and its READ INTO rule refers an
/// overlap to the overlapping-operand rules, the model COBOL-2023 keeps (§2023:14.6.10, §2023:14.9.30.4 NOTE 1: the result is
/// undefined and the program legal), so the rule ends at <c>Year &lt; 2014</c>. The decision it guards is
/// <see cref="StorageSharing.IsRecordAreaOf"/>, asked by
/// <c>StatementValidation.CheckPhraseOperandIsNotRecordArea</c> from the one MOVE binder that binds all five phrases.
/// </summary>
internal static class RecordAreaRule
{
    /// <summary>Whether the edition carries the rule: COBOL-85 and COBOL-2002 (§2014:E.3 drops it).</summary>
    [WiseOwl.Cobol.Runtime.EditionDerived]
    public static bool InForce(int editionYear) => editionYear < 2014;

    /// <summary>The syntax rule that forbids the operand for <paramref name="verb"/> on a file of <paramref name="organization"/>
    /// at <paramref name="editionYear"/>, with the sentence it prints — the 1985 wording uses "must", the 2002 one "shall".</summary>
    public static (string Cite, string Words) Describe(RecordAreaVerb verb, FileOrganization organization, int editionYear)
    {
        var edition = EditionInfo.Of(editionYear);
        // InForce ends at COBOL-2002, so the 2002 text (§2002:14.8.29.2 SR2 and its four siblings) is the last one printed.
        string must = edition.Cite("must", "shall", y2002: "shall", y2014: "shall");
        string words = verb is RecordAreaVerb.Read or RecordAreaVerb.Return
            ? $"The storage area associated with identifier-1 and the record area associated with file-name-1 {must} not be the "
              + "same storage area."
            : $"Record-name-1 and identifier-1 {must} not reference the same storage area.";
        string cite2002 = Cite2002(verb);
        // Not asked from COBOL-2014 on (InForce); the 2014 arm is the last text that printed the rule (P2.3a(c)).
        return (edition.CiteRemoved2014(Cite1985(verb, organization), cite2002, cite2002), words);
    }

    private static string Cite1985(RecordAreaVerb verb, FileOrganization organization)
    {
        // The module of the organization: sequential I-O is chapter VII, relative VIII, indexed IX; the sort-merge
        // module (XI) is organization-free. LINE SEQUENTIAL is no X3.23-1985 organization and reads as sequential.
        string module = organization switch { FileOrganization.Relative => "VIII", FileOrganization.Indexed => "IX", _ => "VII" };
        return verb switch
        {
            RecordAreaVerb.Read => $"§1985:{module}.4.{(module == "VII" ? 4 : 5)}.3 SR1",
            RecordAreaVerb.Write => $"§1985:{module}.4.{(module == "VII" ? 7 : 9)}.3 SR1",
            RecordAreaVerb.Rewrite => $"§1985:{module}.4.{(module == "VII" ? 5 : 6)}.3 SR1",
            RecordAreaVerb.Release => "§1985:XI.4.2.3 SR3",
            RecordAreaVerb.Return => "§1985:XI.4.3.3 SR1",
            _ => throw new ArgumentOutOfRangeException(nameof(verb), verb, null),
        };
    }

    private static string Cite2002(RecordAreaVerb verb) => verb switch
    {
        RecordAreaVerb.Read => "§2002:14.8.29.2 SR2",
        RecordAreaVerb.Release => "§2002:14.8.30.2 SR2",
        RecordAreaVerb.Return => "§2002:14.8.32.2 SR1",
        RecordAreaVerb.Rewrite => "§2002:14.8.33.2 SR1",
        RecordAreaVerb.Write => "§2002:14.8.47.2 SR4",
        _ => throw new ArgumentOutOfRangeException(nameof(verb), verb, null),
    };
}
