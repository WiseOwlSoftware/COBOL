// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;

namespace WiseOwl.Cobol.Compiler.Binding.StatementRules;

/// <summary>The operand rule of the SET statement's condition-name format (§2023:14.9.39.2 Format 4): the name is a condition-name.</summary>
internal sealed class SetConditionRules(DataBinder data)
{
    /// <summary>⛔ ISO §2023:14.9.39.3 SR6 — "Condition-name-1 shall be associated with a conditional variable",
    /// the Format-4 <c>SET condition-name-1 … TO TRUE | FALSE</c> operand rule. COBOL has TWO kinds of
    /// condition-name (§2023:8.4.4): one associated with a CONDITIONAL VARIABLE (a level-88 entry) and one
    /// associated with the status of an EXTERNAL SWITCH (a SPECIAL-NAMES <c>ON STATUS IS</c> / <c>OFF STATUS
    /// IS</c> name, §2023:12.3.7). SR6 admits the first kind only — the second is set through Format 3,
    /// <c>SET mnemonic-name-1 TO ON|OFF</c>, whose SR5 requires an external switch "the status of which may be
    /// altered".
    /// <para>⛔ THE OLD MESSAGE DENIED THE FACT THE RULE TURNS ON. A switch-status name reached a
    /// <c>BoundUnsupported</c> reading "SET 'SW-ON' TO TRUE (not a condition-name)" — but SW-ON IS a
    /// condition-name; what it is not is a condition-name of a conditional VARIABLE, which is exactly what SR6
    /// says. Told it was not a condition-name at all, a user looks for a missing level-88 instead of reaching
    /// for Format 3. The rule's own discriminating case was also its silent one: it compiled clean and aborted
    /// the run unit.</para></summary>
    /// <param name="refText">The operand as written.</param>
    /// <param name="toTrue">Which phrase the group of <paramref name="refText"/> wrote: Format 4 prints
    /// <c>TO { TRUE | FALSE }</c> (§2023:14.9.39.2) and each group of a statement chooses its own, so the message
    /// quotes the one this operand's group wrote and never the other.</param>
    /// <param name="switchName">The implementor's external-switch name when the operand IS a switch-status
    /// condition-name, else null.</param>
    /// <param name="name">The operand's word, for the one query of what it is declared as; null for a
    /// special register (<see cref="ReferenceResolver.WrittenWordOf"/>), which names no word to look up.</param>
    /// <param name="nameAsWritten"><paramref name="name"/> as the programmer wrote it, the spelling a message prints.</param>
    /// <param name="qualifiers">The operand's qualifiers as written.</param>
    /// <param name="isProcedureName">Whether the operand's word names a paragraph or section (the binder holds the procedure table).</param>
    /// <returns>Always false: the operand is refused, HAVING REPORTED.</returns>
    public bool RejectSetConditionName(string refText, bool toTrue, string? switchName, string? name, string? nameAsWritten,
        IReadOnlyList<string> qualifiers, bool isProcedureName)
    {
        string set = $"SET '{refText}' TO {(toTrue ? "TRUE" : "FALSE")}";
        // A level-88 entry of a type declaration DOES declare the word, so "no level-88 entry declares
        // it" would be false: the one query says what it is.
        var declared = switchName is null && name is not null
            ? data.Symbols.Declared.OtherThanData(name, qualifiers, data.ActiveScope) : null;
        if (name is not null && declared is { Kind: DeclarationKind.TypeDeclarationCondition
                or DeclarationKind.TypeName or DeclarationKind.TypeDeclarationMember })
            data.Edition.Error(DiagnosticCatalog.UndefinedReference,
                $"{set} — '{refText}' {declared.Value.DeclaredAs(refText, nameAsWritten ?? name, data.Edition.Edition)}, so the reference "
                + $"identifies no resource ({EditionInfo.Designated(data.Edition.Edition.Citation())}), and {SetConditionRule(data.Edition.Edition)} requires a condition-name associated with "
                + "a conditional variable.");
        else if (switchName is not null)
            data.Edition.Error(DiagnosticCatalog.StatementOperandRule,
                $"{set} — '{refText}' IS a condition-name, but the SPECIAL-NAMES kind: it "
                + $"names the status of external switch {switchName} ("
                + data.Edition.Edition.Cite("§1985:VI.4.5.4 GR2). ",
                    "ISO §2023:12.3.7), and §2023:8.4.4.1 distinguishes that kind from the level-88 kind, which is the one associated "
                    + "with a conditional variable. ",
                    "ISO §2002:12.2.6), and §2002:8.4.3 distinguishes that kind from the level-88 kind, which is the one associated "
                    + "with a conditional variable. ",
                    "ISO §2014:12.3.6), and §2014:8.4.3 distinguishes that kind from the level-88 kind, which is the one associated "
                    + "with a conditional variable. ")
                + "\"" + data.Edition.Edition.Cite("Condition-name-1 must be associated with a conditional variable",
                    "Condition-name-1 shall be associated with a conditional variable",
                    y2002: "Condition-name-1 shall be associated with a conditional variable",
                    y2014: "Condition-name-1 shall be associated with a conditional variable") + "\" (" + SetConditionRule(data.Edition.Edition) + "), "
                + "so this operand is not admitted in Format 4. Set the switch through Format 3 — "
                + "SET <mnemonic-name> TO ON or OFF (SR5).");
        else if (data.Edition.NoteCauseReportedAtEntry(data.Forests.UnplacedEntryNamed(name)))
            return false;   // the entry may be the condition-name entry the statement needs: its level-number was refused
        else if (name is not null && WrongCategoryOf(name, qualifiers, declared, isProcedureName) is { } category)
            // ⛔ THE NAME IDENTIFIES A RESOURCE, AND IT IS NOT ONE THIS FORMAT TAKES. §1985:IV.4.3.8 asks that a reference
            // identify a resource (COBOL1639's rule); this one does, so "identifies no resource" would be false and would send the user to
            // the spelling. What is broken is SR6's category: the operand is the thing named here, and the format wants a condition-name.
            data.Edition.Error(DiagnosticCatalog.StatementOperandRule,
                $"{set} — '{refText}' is {category}, not a condition-name associated with a conditional variable, which "
                + $"{SetConditionRule(data.Edition.Edition)} requires of the operand of Format 4; the name identifies a resource, but one of "
                + "the wrong category."
                + (category.StartsWith("a mnemonic-name", StringComparison.Ordinal)
                    ? " A mnemonic-name of an external switch is set through Format 3, SET mnemonic-name TO ON or OFF." : ""));
        else
            data.Edition.Error(DiagnosticCatalog.UndefinedReference,
                $"{set} — '{refText}' is not a condition-name: no level-88 entry and no "
                + "SPECIAL-NAMES switch-status name in this source element declares it, so the reference "
                + $"identifies no resource ({EditionInfo.Designated(data.Edition.Edition.Citation())}), and {SetConditionRule(data.Edition.Edition)} requires a condition-name "
                + "associated with a conditional variable.");
        return false;
    }

    /// <summary>SET Format 4's rule that condition-name-1 is associated with a conditional variable, in the edition's own
    /// text (kb/Work PB4950).</summary>
    private static string SetConditionRule(EditionInfo edition) =>
        edition.CiteRule("§1985:VI.6.23.3 SR6", "§2023:14.9.39.3 SR6", "§2002:14.8.35.2 SR6", "§2014:14.9.35.2 SR6");

    /// <summary>The category a Format-4 operand IS when its word names a resource that is no condition-name, as a noun
    /// phrase: a procedure-name, what <paramref name="declared"/> or <see cref="Declarations.NearestDeclaration"/> says it is
    /// declared as (a data item, an index-name, an alphabet-name, a file-name ...), or a symbolic-character, which that query leaves out
    /// because other operand positions take it. Null when
    /// the word names nothing, so the caller's COBOL1639 stands. A type declaration's member is no resource until a group is defined
    /// using the type (§2023:13.18.58.4 GR1), so it is the caller's earlier arm, never a category here.</summary>
    private string? WrongCategoryOf(string name, IReadOnlyList<string> qualifiers, DeclarationFact? declared, bool isProcedureName)
    {
        if (isProcedureName) return "a procedure-name (a paragraph-name or section-name)";
        if ((declared ?? data.Symbols.Declared.NearestDeclaration(name, qualifiers)) is { } fact)
            return fact.ClassPhrase(data.Edition.Edition);
        return data.Symbols.DeclaresConfigurationName(NameClasses.SymbolicCharacter, name)
            ? "a symbolic-character (a SYMBOLIC CHARACTERS clause of the SPECIAL-NAMES paragraph)" : null;
    }
}
