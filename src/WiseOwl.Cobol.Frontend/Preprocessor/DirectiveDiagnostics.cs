// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Frontend.Expressions;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Frontend.Preprocessor;

/// <summary>The frontend diagnostic gateway: the shared evaluator's reports and a fragment syntax error route to
/// COBOL1619 (the directive-expression violation), except <see cref="CtDiagCode.DirectiveWordAsName"/>, which
/// keeps its own code; the §2023:7.3.11.3 SR2 redefinition is COBOL1618. <see cref="At"/> is set before each directive
/// (the source origin of the directive line, the copybook's own file and line when the directive
/// is inside copied text, never an index into the text being rendered).</summary>
internal sealed class DirectiveDiagnostics(DiagnosticBag bag, string? sourcePath, EditionInfo edition) : ICtDiagnostics
{
    /// <summary>The words a <c>&gt;&gt;COBOL-WORDS</c> directive of a compiled branch has named so far, upper-case. Such a
    /// directive may de-reserve a word (UNDEFINE, SUBSTITUTE; §2023:7.3.10.4 GR3, GR4), and it is resolved only after
    /// this stage, so a compilation-variable-name it names is not refused here for its §2023:8.9 reservation.</summary>
    private readonly HashSet<string> _cobolWordsNamed = new(StringComparer.Ordinal);

    /// <summary>Record the words the literals of a compiled <c>&gt;&gt;COBOL-WORDS</c> directive's operand name.</summary>
    public void NoteCobolWordsDirective(string operand)
    {
        for (int i = 0; i < operand.Length; i++)
            if (CobolSourceText.IsQuotationSymbol(operand[i]))
            {
                _cobolWordsNamed.Add(CobolNames.UpperFold(CobolSourceText.LiteralContent(operand, i, out int closing).Trim()));
                i = closing;
            }
    }

    /// <summary>True when <paramref name="name"/>, written as a compilation-variable-name, is a word the edition reserves
    /// (§2023:8.9) and no <c>&gt;&gt;COBOL-WORDS</c> directive named: a compilation-variable-name is a user-defined word
    /// (§2023:8.3.2.2.3), and "Reserved words shall not be used as user-defined words or system-names" (§2023:8.3.2.1 SR1).</summary>
    public bool IsReservedName(string name)
    {
        string upper = CobolNames.UpperFold(name);
        return !_cobolWordsNamed.Contains(upper) && ReservedWordSet.Default.RejectsAt(upper, edition.Year);
    }

    /// <summary>COBOL0901: <paramref name="name"/> (<see cref="IsReservedName"/>) written as a compilation-variable-name
    /// in <paramref name="where"/>, in the one §2023:8.9 sentence and at the word's own severity (an error, or a warning
    /// under <c>--permissive</c> for a word the edition added). True when it is an error, so the name takes no effect.</summary>
    public bool ReservedName(string name, string where)
    {
        string upper = CobolNames.UpperFold(name);
        var severity = EditionSeverityPolicy.For(ReservedWordSet.Default.UserWordVerdictAt(upper, edition.Year), edition);
        bag.Report(EditionCodes.ReservedWord, severity,
            ReservedWordSet.UserWordViolationMessage(name, CobolWordsMap.Empty, edition.Year) + $": {where} writes it as a "
            + "compilation-variable-name, which is a user-defined word ("
            + edition.CiteRuleFrom2002("§2002:8.3.1.1.1.5", "§2023:8.3.2.2.3", y2014: "§2014:8.3.1.1.1.4") + ")", OperandAt(name), default, toleratedByPermissive: severity == DiagnosticSeverity.Warning);
        return severity == DiagnosticSeverity.Error;
    }

    /// <summary>Where the directive being processed is: its file, physical line and column.</summary>
    public SourceLocation At = new SourceOrigin(sourcePath ?? "", 1).ToLocation(0);

    /// <summary>The construct gates' sink, which reports at <see cref="At"/>; null when the diagnostics have nowhere to go.</summary>
    public BagSink? Sink => bag is null ? null : new BagSink(bag, At);

    /// <summary>Where the directive being read and the words of its operand stand.</summary>
    public DirectivePosition Position { get; private set; } = new(new SourceOrigin(sourcePath ?? "", 1).ToLocation(0));

    /// <summary>The directive being processed is <paramref name="line"/>, whose indicator is at <paramref name="at"/>.</summary>
    public void StandOn(string line, LineOrigin origin, SourceLocation at)
    {
        At = at;
        _ = CompilerDirectiveLine.TryParse(line, out var directive);
        int indicator = CompilerDirectiveLine.IndicatorIndex(line);
        Position = new DirectivePosition(at, directive, offset => origin.Locate(indicator + offset));
    }

    /// <summary>Where the directive being processed writes <paramref name="name"/>, one of its operands: the first word of that
    /// spelling after the directive's own word, or the indicator when the line does not write it.</summary>
    private SourceLocation OperandAt(string name) => Position.Word(name) ?? At;

    /// <summary>Whether the edition's directives are judged in an omitted branch. COBOL-85 has no compiler directives, so there the
    /// refused line that opened the branch is the whole report.</summary>
    public bool JudgesOmittedText => edition.HasCompilerDirectives;

    public void Report(CtDiagCode code, string message, string about = "") => Emit(about,
        code == CtDiagCode.DirectiveWordAsName
            ? DiagnosticCatalog.DirectiveWordAsName.Code
            : DiagnosticCatalog.DirectiveExpressionViolation.Code, message);

    /// <summary>COBOL2650: a compilation-variable-name that is a §2023:8.12 compiler-directive word.</summary>
    public void DirectiveWordAsName(string name, string where, int edition, CompilerDirectiveWords.Site site) =>
        bag.ReportError(DiagnosticCatalog.DirectiveWordAsName.Code,
            $"'{name}' is a compiler-directive word ({EditionInfo.Designated(CompilerDirectiveWords.TableCitation(edition))}) and shall not be used as a "
            + $"compilation-variable-name in {where} ({EditionInfo.Designated(CompilerDirectiveWords.Citation(edition, site))})", OperandAt(name), default);

    /// <summary>COBOL2651: a DEFINE directive that does not match its general format.</summary>
    public void DefineMalformed(string complaint, string about) =>
        Emit(about, DiagnosticCatalog.DefineDirectiveMalformed.Code,
            $">>DEFINE is malformed: {complaint} — the general format is >>DEFINE compilation-variable-name-1 [AS] {{ {{ arithmetic-expression | "
            + edition.CiteFrom2002("literal | PARAMETER } [OVERRIDE] | OFF } (ISO §2002:7.2.9.1)",
                "boolean-expression | literal | PARAMETER } [OVERRIDE] | OFF } (ISO §2023:7.3.11.2)",
                y2014: "literal | PARAMETER } [OVERRIDE] | OFF } (ISO §2014:7.3.9.1)"));

    /// <summary>COBOL2698: a DISPLAY directive's UPON phrase names no available compile-time device, or breaks the
    /// choice-indicator discipline of its format.</summary>
    public void DisplayUpon(string complaint) =>
        Emit(DiagnosticCatalog.DisplayDirectiveUpon.Code,
            $">>DISPLAY UPON: {complaint} (ISO §2023:7.3.12.2, §2023:7.3.12.4 GR5)");

    /// <summary>COBOL2697: the directive at <see cref="At"/> stands within an unfinished COPY or REPLACE
    /// statement, which the message names by its line, with that of the pseudo-text delimiter that is open there.</summary>
    public void WithinStatement(OpenStatement statement) =>
        Emit(DiagnosticCatalog.DirectiveWithinTextManipulationStatement.Code,
            $"a compiler directive is specified within a {statement.Keyword} statement — the statement begins at line {statement.Begins.Line} "
            + (statement.PseudoTextOpens is { } opens ? $"and the pseudo-text that == opens at line {opens.Line} is not closed" : "and has no separator period")
            + $" before this line ({edition.CiteRuleFrom2002("§2002:7.2.2 SR8 b", "§2023:7.3.3 SR8 b", y2014: "§2014:7.3.2 SR8 b")})"
            + (statement.PseudoTextOpens is not null
                ? $"; the line stands inside pseudo-text, which {(statement.Keyword == "COPY"
                    ? edition.CiteFrom2002("§2002:7.1.2.2 SR13", "§2023:7.2.3.3 SR10", y2014: "§2014:7.2.2.2 SR12")
                    : edition.CiteFrom2002("§2002:7.1.3.2 SR11", "§2023:7.2.4.3 SR10", y2014: "§2014:7.2.3.2 SR10"))} "
                + "also forbids: \"Compiler directive lines shall not be specified within pseudo-text-1, pseudo-text-2, "
                + "partial-word-1, or partial-word-2\""
                : ""));

    public void Report1618(string name) => Emit(name, DiagnosticCatalog.DefineNoOverrideRedefinition.Code,
        $">>DEFINE: compilation variable '{name}' is redefined to a different value without the OVERRIDE "
        + "phrase (ISO §2023:7.3.11.3 SR2)");

    /// <summary>COBOL2649: a conditional-compilation directive breaks the structure of its general format.</summary>
    public void Structure(string message) =>
        Emit(DiagnosticCatalog.DirectiveStructureViolation.Code, message);

    /// <summary>COBOL9509: the word after the compiler directive indicator is no directive's; empty when there is none.</summary>
    public void UnknownDirective(string word) =>
        Emit(DiagnosticCatalog.UnknownCompilerDirective.Code,
            (word.Length == 0 ? "the compiler directive indicator >> is followed by no directive word"
                : word == "IMP" ? ">>IMP: the word IMP is reserved for a directive the implementor defines, and Wise Owl COBOL defines none"
                : $">>{word} is not a compiler directive")
            + " (ISO " + edition.CiteFrom2002("§2002:7.2.2", "§2023:7.3.3", y2014: "§2014:7.3.2")
            + (word == "IMP" ? " SR9" : " SR6") + ")");

    public void Malformed(string where, string text) => Emit(DiagnosticCatalog.DirectiveExpressionViolation.Code,
        $"{where}: malformed compile-time expression '{text}' (ISO " + edition.CiteFrom2002("§2002:7.2.5", "§2023:7.3.6", y2014: "§2014:7.3.5") + $" / " + edition.CiteFrom2002("§2002:7.2.6", "§2023:7.3.7", y2014: "§2014:7.3.6") + $" / " + edition.CiteFrom2002("§2002:7.2.7", "§2023:7.3.8", y2014: "§2014:7.3.7") + $")");

    /// <summary>Report the warning a frontend-inline flag option (b / c) draws at <paramref name="at"/>: the one
    /// <see cref="FlagOptions.Warning"/>, the compiler's <c>FlagConformancePass</c> reports for the bound options too.</summary>
    public void FlagWarning(FlagOption option, string where, SourceLocation at)
    {
        if (bag is not null) new BagSink(bag, at).Report(FlagOptions.Warning(option, where, edition));
    }

    /// <summary>COBOL1567 / COBOL2773 / COBOL2693: the word length, the word characters and the letter of a
    /// compilation-variable-name, a user-defined word (§2023:8.3.2.2.3), under the codes and in the text the tree-walk funnel and
    /// the declaration funnel use (<see cref="CobolWordRule"/> owns the rules).</summary>
    public void CompilationVariableName(string name)
    {
        foreach (var (code, violation, flag) in CobolWordRule.UserDefinedWordViolations(name, "compilation-variable-name", edition))
            bag.Report(code, DiagnosticSeverity.Error, violation, OperandAt(name), default, flag);
    }

    /// <summary>A report at the directive.</summary>
    public void Emit(string code, string message) =>
        bag.ReportError(code, message, At, default);

    /// <summary>A report about the word <paramref name="about"/> of the operand, at that word; at the directive for an empty one.</summary>
    private void Emit(string about, string code, string message) =>
        bag.ReportError(code, message, about.Length == 0 ? At : OperandAt(about), default);
}
