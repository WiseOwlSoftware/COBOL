// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding;

using Core = CobolParserCore;

// ⛔ THE PADDING CHARACTER CLAUSE'S OPERAND RULES, IN ONE PLACE: CapturePadding and
// ScreenPaddingDataName. The clause exists at COBOL-85
// (§1985:VII.2.7) and COBOL-2002 (§2002:12.3.4.10, obsolete there) and is deleted from 2014 (the version gate,
// VersionConformancePass.VisitPaddingCharacterClause). WiseOwl COBOL has no blocking model, so the padding character
// changes no I-O (§1985:VII.2.7.4 GR2: "If the PADDING CHARACTER clause is not applicable to the device type to which the
// file is assigned, the creation or recognition of padding characters does not occur"); the clause's syntax rules are
// still rules of the source program and are enforced, and the clause as written is part of an external file connector's
// entry identity (FileEntryIdentity).
// - Literal-1: §1985:VII.2.7.3 SR1 "Literal-1 must be a one-character nonnumeric literal", §2002:12.3.4.10.2 SR1 "a
// one-character alphanumeric literal". A figurative constant stands for one character here (its length is "determined by
// the compiler from context"); an ALL literal does only when its literal is one character.
// - Data-name-1: §1985:VII.2.7.3 SR3 "a one-character data item of the category alphanumeric" that "must not be defined
// in the Communication Section, the File Section, or the Report Section"; §2002:12.3.4.10.2 SR3 "defined in the
// working-storage, local-storage, or linkage section". The two name the same sections (COBOL-85 has no local-storage
// section). Its resolution (an undefined or ambiguous name) is the one clause-operand resolver's.
/// <summary>
/// The PADDING CHARACTER clause of the file control entry (§1985:VII.2.7, §2002:12.3.4.10): <see cref="FileControlBinder"/> hands it the
/// clause as it walks the SELECT entry, and data-name-1 is resolved and screened once the data division is built. The data binder
/// constructs one per unit (<see cref="DataBinder.PaddingClause"/>).
/// </summary>
internal sealed class PaddingClauseBinder(DataBinder host, EditionContext edition)
{
    private readonly DataBinder _host = host;

    private EditionContext Edition { get; } = edition;

    /// <summary>Capture the clause as written and screen literal-1 (data-name-1 is screened once resolved,
    /// <see cref="ScreenPaddingDataName"/>).</summary>
    internal PaddingCharacterSpec CapturePadding(Core.PaddingCharacterClauseContext clause)
    {
        if (clause.dataReference() is { } dref)
        {
            using var _ = Edition.At(dref);
            // A constant-name stands where the format specifies literal-1 (§2023:13.10.3 SR2; constant entries begin at 2002):
            // the word is literal-1 when the program declares it a constant, data-name-1 otherwise.
            var reading = _host.LiteralEnv.ReadConstant(dref);
            if (reading.Kind is ConstantReadingKind.Refused)
                return new PaddingCharacterSpec { Literal = dref.GetText(), At = Edition.Cursor };
            if (reading.Kind is not ConstantReadingKind.NotAConstant)
            {
                string? one = reading.Value.Category is PicCategory.Alphanumeric && reading.Value.Value.Length == 1
                    ? reading.Value.Value : null;
                if (one is null) ReportPaddingLiteral(dref.GetText(), $"the constant-name '{WrittenSource.Of(dref)}' stands for literal-1, ");
                return new PaddingCharacterSpec { Literal = one ?? dref.GetText(), At = Edition.Cursor };
            }
            // A symbolic-character is a figurative constant (§1985:IV.4.2.2.2.3 GR7; §2023:8.3.3.6.3 SR4), so it stands where the
            // format specifies literal-1 and is read before the word is tried as data-name-1.
            if (SymbolicCharacter(dref, _host.LiteralEnv) is { } symbolic)
                return new PaddingCharacterSpec { Literal = symbolic, At = Edition.Cursor };
            if (_host.LiteralEnv.IsSymbolicCharacter(dref.GetText()))   // a national symbolic-character: literal-1, but not alphanumeric
            {
                ReportPaddingLiteral(dref.GetText(), "");
                return new PaddingCharacterSpec { Literal = dref.GetText(), At = Edition.Cursor };
            }
            var dataName = _host.DataNameOperands.ClauseDataNameSubscripted(dref, "PADDING CHARACTER", SubscriptedClauseOperand.PaddingCharacter,
                _host.DataNameOperands.OperandSubscriptRule("", "", "", "")).Name;
            return new PaddingCharacterSpec { DataName = dataName, Written = dref, At = Edition.Cursor };
        }
        var lit = clause.literal();
        using var at = Edition.At(lit);
        if (lit.nonNumericLiteral()?.predefinedNull() is not null)
        {
            PredefinedNullRule.Report(Edition, "literal-1 of the PADDING CHARACTER clause, which shall be a one-character "
                + "alphanumeric literal (§1985:VII.2.7.3 SR1),");
            return new PaddingCharacterSpec { Literal = lit.GetText(), At = Edition.Cursor };
        }
        string? value = OneCharacter(lit, _host.LiteralEnv);
        if (value is null) ReportPaddingLiteral(ConcatFolder.Spelling(lit), "");
        return new PaddingCharacterSpec { Literal = value ?? lit.GetText(), At = Edition.Cursor };
    }

    /// <summary>The ONE report of literal-1's rule (COBOL6848), at the cursor the caller set; <paramref name="via"/> names a
    /// constant-name that stands for the literal.</summary>
    // COBOL-2014 removed the PADDING CHARACTER clause (§2014:E.2 item 19): from 2014 each message names the 2002 rule, the last
    // edition's that has the clause (docs/VERSION_TEST_MATRIX_DESIGN.md P2.3a, "An edition with no such rule" (a)).
    private void ReportPaddingLiteral(string written, string via) =>
        Edition.Error(DiagnosticCatalog.PaddingCharacterOperand, $"PADDING CHARACTER IS {written}: {via}literal-1 is not a "
            + "one-character " + (Edition.Edition.Cite(
                "nonnumeric literal (§1985:VII.2.7.3 SR1: \"Literal-1 must be a one-character nonnumeric literal.\")",
                "alphanumeric literal (ISO §2002:12.3.4.10.2 SR1: \"Literal-1 shall be a one-character alphanumeric literal.\")", y2002: "alphanumeric literal (ISO §2002:12.3.4.10.2 SR1: \"Literal-1 shall be a one-character alphanumeric literal.\")", y2014: "alphanumeric literal (ISO §2002:12.3.4.10.2 SR1: \"Literal-1 shall be a one-character alphanumeric literal.\")")));

    /// <summary>The one character literal-1 stands for, or null when it is not a one-character alphanumeric literal.</summary>
    private static string? OneCharacter(Core.LiteralContext lit, LiteralEnvironment env)
    {
        if (lit.nonNumericLiteral() is not { } nn) return null;   // a numeric literal
        if (nn.figurativeConstant() is { } fig)
        {
            // Format 6, ALL literal-1 or ALL constant-name (§2023:8.3.3.6.3 SR2), is read by its one reader and stands for one
            // character when its literal is one alphanumeric character.
            // A numeric constant-name is no literal-1 of ALL (§2023:8.3.3.6.3 SR2): FoldAllLiteral's best-effort value for it must not stand.
            if (fig.ALL() is not null && fig.cobolWord() is { } k && env.Constant(k) is { Category: not (PicCategory.Alphanumeric or PicCategory.National or PicCategory.Boolean) })
                return null;
            if (ConcatFolder.FoldAllLiteral(fig, env, report: null) is { } folded)
                return folded.Category is PicCategory.Alphanumeric && folded.Value.Length == 1 ? folded.Value : null;
            // Format 7, ALL symbolic-character-1, one or more of the character the symbolic-character names (§1985:IV.4.2.2.2.3
            // GR7): one character here, so the ALL is redundant.
            if (fig.ALL() is not null && fig.cobolWord()?.GetText() is { } word)
                return SymbolicCharacter(fig.cobolWord(), env);
            return ConcatFolder.FigurativeChar(fig, PicCategory.Alphanumeric, env) is { } c ? c.ToString() : null;
        }
        // NULL is an identifier, not a literal (§2023:8.4.3.10.3 SR1): the one refusal, not the literal-shape verdict.
        if (nn.predefinedNull() is not null) return null;
        // A concatenation, national or boolean literal is none.
        return QuotedLiteral.In(nn) is { Class: LiteralClass.Alphanumeric, Value: { Length: 1 } v } ? v : null;
    }

    /// <summary>The one character the written <paramref name="word"/> stands for when it names an alphanumeric symbolic-character,
    /// else null (a symbolic-character is a figurative constant, §1985:IV.4.2.2.2.3 GR7; a national one is no one-character
    /// alphanumeric literal, §2002:12.3.4.10.2 SR1).</summary>
    private static string? SymbolicCharacter(Antlr4.Runtime.ParserRuleContext word, LiteralEnvironment env) =>
        env.IsSymbolicCharacter(word.GetText()) && env.SymbolicOf(word) is { National: false } sym ? sym.Value : null;

    /// <summary>Resolve and screen the clause's data-name-1 once the data division is built; a clause that writes literal-1, and a file
    /// with no PADDING CHARACTER clause, have none.</summary>
    internal void ResolvePadding(FileModel file)
    {
        if (file.Padding is not { DataName: { } name } pad) return;
        pad.Item = _host.DataNameOperands.ResolveClauseOperand(name, "PADDING CHARACTER", pad.At, out _);
        ScreenPaddingDataName(pad);
    }

    /// <summary>Screen a resolved data-name-1 (an unresolved one was reported by its resolution).</summary>
    private void ScreenPaddingDataName(PaddingCharacterSpec pad)
    {
        if (pad.Item is not { } item) return;
        // COBOL-2002's data-name-1 is a user-defined word "including qualification and subscription if needed" (§2002:5.1.3) and
        // SR2 refuses no subscript (SubscriptedClauseOperand.PaddingCharacter), so the clause names the occurrence its subscripts
        // name, bound and screened by the one occurrence reading; a refusal leaves no item, and the rules below stay silent.
        if (_host.DataNameOccurrences.ResolveClauseOccurrence(item, SubscriptedClauseOperand.PaddingCharacter, pad.Written!, "PADDING CHARACTER",
                pad.DataName!.Value, pad.At) is not { } occurrence)
        {
            pad.Item = null;
            return;
        }
        pad.Occurrence = occurrence;
        // At COBOL-85 a table element is not nameable here: "Data-name-1 may be qualified" is the clause's only reference form
        // (§1985:VII.2.7.3 SR2), no subscript is written (CapturePadding refuses one, DataNameOperands.ScreenDataNameShape), and a table element
        // reference "must be subscripted" (§1985:IV.4.3.8.2.3 SR4): an item under an OCCURS clause has no reading.
        bool table = RecordLayout.IsSubjectToOccurs(item) && !SubscriptedClauseOperand.PaddingCharacter.AdmitsAt(Edition.Edition);
        string? fault = table
            ? "is subject to an OCCURS clause, so every reference to it is a table element reference that shall be subscripted, "
              + "yet the clause's data-name-1 may be qualified and takes no subscript "
              + Edition.Edition.Cite("(§1985:IV.4.3.8.2.3 SR4 and §1985:VII.2.7.3 SR2)", "(ISO §2002:8.4.1.2.2 SR5)", y2002: "(ISO §2002:8.4.1.2.2 SR5)", y2014: "(ISO §2002:8.4.1.2.2 SR5)")
            : !ItemCategory.IsAlphanumeric(item, Edition.Edition) ? $"is {ItemCategory.Face(item, Edition.Edition)}, not of the category alphanumeric"
            : item.ByteWidth != 1 || RecordTree.HasOdoOnOrBeneath(item)
                ? $"is {item.ByteWidth} character positions long, not a one-character data item"
            : item.Section is { } s and not (EntrySection.WorkingStorage or EntrySection.LocalStorage or EntrySection.Linkage)
                ? $"is defined in the {s.Words()}"
            : null;
        if (fault is null) return;
        using var _ = Edition.At(pad.At);
        Edition.Error(DiagnosticCatalog.PaddingCharacterOperand, $"PADDING CHARACTER IS "
            + $"{pad.DataName!.Value.Written}: data-name-1 {fault} "
            + (table ? "" : Edition.Edition.Cite(
                "(§1985:VII.2.7.3 SR3: \"Data-name-1 must be defined in the Data Division as a one-character data item of "
                  + "the category alphanumeric and must not be defined in the Communication Section, the File Section, or the "
                  + "Report Section.\")",
                "(ISO §2002:12.3.4.10.2 SR3: \"Data-name-1 shall be a one-character data item of category alphanumeric, "
                  + "defined in the working-storage, local-storage, or linkage section.\")", y2002: "(ISO §2002:12.3.4.10.2 SR3: \"Data-name-1 shall be a one-character data item of category alphanumeric, "
                  + "defined in the working-storage, local-storage, or linkage section.\")", y2014: "(ISO §2002:12.3.4.10.2 SR3: \"Data-name-1 shall be a one-character data item of category alphanumeric, "
                  + "defined in the working-storage, local-storage, or linkage section.\")")));
    }
}
