// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Editions;

namespace WiseOwl.Cobol.Compiler.Binding;

using Core = CobolParserCore;
using WiseOwl.Cobol.Runtime;

/// <summary>
/// ⛔ THE ONE READER OF THE ASSIGN CLAUSE'S TO-PHRASE LIST — ISO/IEC 1989:2023 §2023:12.4.5.1 (every format writes
/// <c>ASSIGN [TO] {device-name-1 | literal-1} …</c>, the ellipsis on the inner brace pair) under WiseOwl COBOL's
/// §2023:12.4.5.2 SR5 determination, <c>docs/CONFORMANCE.md</c> §7 row <c>DOC-A.1-71</c>.
/// <para><b>What the standard leaves open.</b> SR5: "The meaning and rules for the allowable specification of
/// device-name-1 and the value of literal-1 are defined by the implementor." The general format admits a LIST,
/// and SR5 is the only rule that says which lists are allowable and what one means — so a list the determination
/// does not allow is refused BY NAME, here, citing SR5 and the determination. Refusing it in the grammar, whose one-operand <c>assignTarget</c> would answer the second operand with COBOL0308 "a data-name is
/// expected here", would be a parse error for a general format the standard prints.</para>
/// <para><b>The determination</b> (CLAUDE.md rule 1's precedence: ISO leaves it to the implementor → follow
/// GnuCOBOL, whose documented form is a device word followed by ONE file name, e.g. <c>ASSIGN TO DISK
/// TEXTFILE-NAME</c>):</para>
/// <list type="bullet">
///   <item>ONE operand — device-name-1 or literal-1 IS the physical file's name (item 71's mapping,
///   <c>CobolFile.ResolveHostPath</c>). A word that names a constant entry is literal-1 (<see cref="WordText"/>).</item>
///   <item>TWO operands — the first shall be a device-name-1 naming a DEVICE CLASS this implementation
///   provides, <see cref="DeviceClasses"/>; the second (device-name-1 or literal-1) is the physical file's name.
///   Both classes denote a file of the host file system, so the class word selects nothing further. The leading
///   word is read as the class even when the program declares a constant of that spelling: the only allowable
///   two-operand list is class + name, and the constant reading would be a list of two names, which is refused.</item>
///   <item>Anything else — three or more operands, a literal before another operand, or a leading word that
///   is not a provided device class — is COBOL2256.</item>
/// </list>
/// <para>⛔ THREE OF THE REFUSALS ARE DEFERRED, NOT REPORTED: the figurative-constant and numeric-literal arms of SR4 and the list
/// of COBOL2256 are the 2023 rules of an entry whose format the 1985 sort-merge entry does not share — §1985:XI.2.3.2
/// prints <c>ASSIGN TO {implementor-name-1 | literal-1} …</c> and §1985:XI.2.3.3 carries no restriction of literal-1 — and
/// whether the entry is a sort-merge file's is known only when its SD is read, after this reader has run. They are
/// recorded on <see cref="FileModel.EntryShapeFindings"/> and <see cref="FileControlKeyScreen.Screen"/>, which knows the kind and
/// the edition, reports them.</para>
/// </summary>
internal static class AssignTargetRule
{
    /// <summary>The device classes a two-operand TO phrase may lead with. Each denotes a file of the host file
    /// system named by the operand that follows. KEYBOARD / DISPLAY-style console devices are NOT provided: a
    /// file connector here is always a host file, so such a word would promise a device it cannot deliver. Each is an
    /// implementor-name, so the table is a source of <see cref="ImplementorNameRegistry"/>.</summary>
    internal static readonly IReadOnlySet<string> DeviceClasses =
        new HashSet<string>(CobolNames.Comparer) { "DISK", "PRINTER" };

    /// <summary>The target the TO phrase identifies — the text <c>FileModel.AssignTarget</c> carries to the
    /// runtime — reporting COBOL2256 for a list the determination does not allow. On a refused list the LAST
    /// operand is returned so binding continues on a plausible shape under an already-failed compile.</summary>
    public static string Resolve(EditionContext edition, LiteralEnvironment env, Core.AssignTargetContext[] targets,
        FileModel file)
    {
        if (targets.Length == 1) return Text(edition, env, targets[0], file);
        var first = targets[0];
        bool deviceLed = first.cobolWord() is not null && DeviceClasses.Contains(first.GetText());
        if (targets.Length == 2 && deviceLed) return Text(edition, env, targets[1], file);
        using (edition.At(targets[1]))
            file.EntryShapeFindings.Add(new(DiagnosticCatalog.AssignTargetListNotAllowed, edition.Cursor,
                $"SELECT {file.DisplayName}: the ASSIGN clause's TO phrase lists {targets.Length} operands ("
                + string.Join(" ", targets.Select(t => WrittenSource.Of(t))) + "); ", "SR5", " leaves the "
                + "allowable specification of device-name-1 and literal-1 to the implementor, and this "
                + "implementation allows ONE operand naming the file, or a device class ("
                + string.Join(" or ", DeviceClasses.Order(StringComparer.Ordinal)) + ") followed by ONE operand "
                + "naming the file (WiseOwl COBOL's conformance statement, section 7, DOC-A.1-71)"
                + (targets.Length == 2 ? (IsLiteral(first)
                    ? " — here the first operand is a literal, not a device class"
                    : $" — here '{WrittenSource.Of(first)}' is not a device class this implementation provides") : "")));
        return Text(edition, env, targets[^1], file);
    }

    /// <summary>Whether an operand is a LITERAL for the two-operand message. The grammar parses the token NULL as the predefined NULL at every edition
    /// (<see cref="Text"/>), so a nonnumeric-literal context holding it is no literal: it is the reserved identifier from COBOL-2002 and the word
    /// implementor-name-1 at COBOL-85, where §1985:IV.4.2.2.1 leaves it free (§1985:VII.2.3.3 SR3).</summary>
    private static bool IsLiteral(Core.AssignTargetContext t) =>
        t.numericLiteral() is not null || t.nonNumericLiteral() is { } nn && nn.predefinedNull() is null;

    /// <summary>The physical name one operand gives. literal-1 is screened against §2023:12.4.5.2 SR4 — "an alphanumeric
    /// literal ... neither a figurative constant nor a zero-length literal" — and decoded (a §2023:8.8.3 concatenation
    /// expression folds to its equivalent literal, §2023:8.8.3.3 GR3; the hexadecimal-alphanumeric X"..." is an alphanumeric
    /// literal, §2023:8.3.3.2.2). A refused literal yields "" under an already-failed compile. A WORD is read by
    /// <see cref="WordText"/>.</summary>
    private static string Text(EditionContext edition, LiteralEnvironment env, Core.AssignTargetContext t, FileModel file)
    {
        if (t.numericLiteral() is { } num)
        {
            // A numeric literal is no alphanumeric literal (SR4), and like the figurative constant that refusal belongs to the
            // entry's FORMAT: §1985:XI.2.3.3 has no rule making literal-1 nonnumeric, so Screen decides.
            using (edition.At(num))
                file.EntryShapeFindings.Add(new(DiagnosticCatalog.AssignLiteralShape, edition.Cursor,
                    $"ASSIGN TO {WrittenSource.Of(num)}: literal-1 shall be an alphanumeric literal (", "SR4", ")"));
            return "";
        }
        if (t.nonNumericLiteral() is not { } nn) return WordText(edition, env, t.cobolWord(), CobolWordRule.WrittenText(t.cobolWord()));
        // ⛔ NULL IS A RESERVED WORD ONLY WHERE THE EDITION RESERVES IT. The grammar parses the token as the
        // predefined NULL at every edition, but where it is free (COBOL-85: §1985:IV.4.2.2.1, reserved words and system-names
        // form disjoint sets, and NULL is not in the 1985 reserved-word list) it is implementor-name-1, a system-name whose
        // allowable content the implementor defines (§1985:VII.2.3.3 SR3) — the word reads as any other, so NULL names the
        // file as NULLS does.
        if (nn.predefinedNull() is not null && UnreservedKeywordReference.IsFreeAt("NULL", edition))
            return WordText(edition, env, nn, CobolWordRule.WrittenText(nn));
        void Refuse(string why, bool zeroLength = false) =>
            Report(edition, nn, $"ASSIGN TO {WrittenSource.Of(nn)}: literal-1 {why} ("
                + EditionInfo.Designated(zeroLength ? edition.Edition.Cite("§1985:IV.4.2.2.2.1", "§2023:12.4.5.2 SR4",
                    y2002: "§2002:12.3.4.2 SR4",
                    y2014: "§2014:12.4.4.2 SR4") : Sr4(edition, Rule1985Of(file))) + ")");
        string value;
        if (nn.concatenationExpression() is { } ce)
        {
            var folded = ConcatFolder.Fold(ce, edition, env);
            if (folded.Category != PicCategory.Alphanumeric) { Refuse("shall be an alphanumeric literal, and this concatenation expression is not one"); return ""; }
            value = folded.Value;
        }
        else if (nn.predefinedNull() is not null)
        {
            // NULL is an identifier, not a literal (§2023:8.4.3.10.3 SR1) — the ONE refusal, not the literal-shape verdict.
            using var _ = edition.At(nn);
            PredefinedNullRule.Report(edition, "literal-1 of the ASSIGN clause, which shall be an alphanumeric "
                + $"literal ({edition.Edition.CiteRuleFrom2002("§2002:12.3.4.2 SR4", "§2023:12.4.5.2 SR4", y2014: "§2014:12.4.4.2 SR4")}),");
            return "";
        }
        else if (nn.figurativeConstant() is not null)
        {
            // §2023:12.4.5.2 SR4's figurative-constant arm is a rule of the entry's FORMAT, and the 1985 sort-merge entry
            // carries none (§1985:XI.2.3.3): the file's kind is not known until its SD is read, so Screen decides.
            using (edition.At(nn))
                file.EntryShapeFindings.Add(new(DiagnosticCatalog.AssignLiteralShape, edition.Cursor,
                    $"ASSIGN TO {WrittenSource.Of(nn)}: literal-1 shall not be a figurative constant (", "SR4", ")"));
            return "";
        }
        else
        {
            if (QuotedLiteral.In(nn) is not { Class: LiteralClass.Alphanumeric } literal)
            {
                Refuse("shall be an alphanumeric literal");
                return "";
            }
            value = literal.Value;
        }
        if (value.Length == 0) { Refuse("shall not be a zero-length literal", zeroLength: true); return ""; }
        return value;
    }

    /// <summary>⛔ ONE WORD, TWO ADMISSIBLE READINGS. A word at an ASSIGN operand is device-name-1 — a
    /// system-name — and is ALSO literal-1 when it names a constant entry (§2023:13.10.3 SR2: "constant-name-1 may be used
    /// anywhere that a format specifies a literal of the class and category of constant-name-1"). §2023:8.3.2.1 SR4 lets one
    /// word be a system-name and a user-defined word, and §2023:12.4.5.2 SR5 leaves "the meaning and rules for the allowable
    /// specification of device-name-1 and the value of literal-1" to the implementor; neither says which reading wins.
    /// <para>⚠ DETERMINATION (CLAUDE.md rule 1: ISO leaves it to the implementor → GnuCOBOL, which substitutes the
    /// declared constant for an ASSIGN operand): <b>the program's own declaration of the word wins</b> — the answer the
    /// SPECIAL-NAMES positions that admit both readings already give (the LOCALE clause's external-locale-name-1,
    /// <c>SpecialNamesBinder.LocaleBind</c>; the ALPHABET clause's code-name, <c>SpecialNamesBinder.AlphabetCodeName</c>). A word that
    /// names no constant entry is device-name-1: its own spelling. The constant is "as if literal-1 … were written"
    /// (§2023:13.10.4 GR1), so it meets §2023:12.4.5.2 SR4 as a written literal does: alphanumeric, not zero-length (a constant
    /// never stands for a figurative constant: §2023:13.10.3 SR6 refuses that at the entry). A constant whose own entry was
    /// refused reported there, so the operand recovers silently.</para></summary>
    private static string WordText(EditionContext edition, LiteralEnvironment env, Antlr4.Runtime.ParserRuleContext word,
        string spelling)
    {
        var reading = env.ReadConstant(word);
        switch (reading.Kind)
        {
            case ConstantReadingKind.NotAConstant: ScreenDeviceName(edition, word, spelling); return spelling;
            case ConstantReadingKind.Refused: return "";
        }
        string? fault = reading.Value.Category is not PicCategory.Alphanumeric
            ? $"shall be an alphanumeric literal; the constant-name '{spelling}' stands for a "
                + $"{ItemCategory.CategoryName(reading.Value.Category)} literal"
            : reading.Value.Value.Length == 0 ? $"shall not be a zero-length literal; the constant-name '{spelling}' stands for a zero-length literal"
            : null;
        if (fault is null) return reading.Value.Value;
        Report(edition, word, $"ASSIGN TO {spelling}: literal-1 {fault} ({edition.Edition.CiteRuleFrom2002("§2002:12.3.4.2 SR4", "§2023:12.4.5.2 SR4", y2014: "§2014:12.4.4.2 SR4")}; "
            + $"{edition.Edition.CiteFrom2002("§2002:13.9.2 SR2", "§2023:13.10.3 SR2", y2014: "§2014:13.10.2 SR2")} admits a "
            + "constant-name only where a literal of its class and category is specified, and "
            + $"{edition.Edition.CiteFrom2002("§2002:13.9.3 GR1", "§2023:13.10.4 GR1", y2014: "§2014:13.10.3 GR1")} makes it "
            + "\"as if literal-1 … were written\")");
        return "";
    }

    /// <summary>⛔ A WORD OF ANOTHER TYPE IS NO device-name-1: from COBOL-2002 a system-name belongs to one of the types device-name, feature-name and
    /// switch-name (§2023:8.3.2.3.1), and the format admits a device-name or a literal here. Which words are the implementation's feature-names (of
    /// SPECIAL-NAMES and of the RECORD DELIMITER clause) and switch-names is <see cref="ImplementorNameRegistry"/>'s. COBOL-85 has one type for all three,
    /// implementor-name (§1985:IV.4.2.2.1.2), so the word is admitted there.</summary>
    private static void ScreenDeviceName(EditionContext edition, Antlr4.Runtime.ParserRuleContext word, string spelling)
    {
        if (!edition.Edition.SystemNameTypesAreDisjoint) return;
        string? type = ImplementorNameRegistry.Lookup(spelling)?.Position switch
        {
            ImplementorNamePosition.SwitchName => ImplementorNames.KindWord(SystemNameKind.Switch),
            ImplementorNamePosition.FeatureName or ImplementorNamePosition.RecordDelimiterName => ImplementorNames.KindWord(SystemNameKind.Feature),
            _ => null,
        };
        if (type is null) return;
        using var _ = edition.At(word);
        edition.Error(DiagnosticCatalog.AssignNameOfAnotherType, $"ASSIGN TO {spelling}: '{spelling}' is a {type} of this implementation, and device-name-1 shall "
            + $"be a device-name ({edition.Edition.CiteFrom2002("§2002:8.3.1.1.2", "§2023:8.3.2.3.1", y2014: "§2014:8.3.1.1.2")}: \"a given system-name shall not belong to "
            + "more than one of the following types of system-names: device-name, feature-name, and switch-name\"); a file of that name is assigned by "
            + $"the literal: ASSIGN TO \"{spelling}\"");
    }

    /// <summary>The rule that literal-1 of the ASSIGN clause is an alphanumeric literal and no figurative constant, in the edition in
    /// force (kb/Work PB4950): §2023:12.4.5.2 SR4, and at COBOL-85 <paramref name="rule1985"/>, the SR3 of the module whose file
    /// control entry the file's is (<see cref="Rule1985Of(FileOrganization)"/>) — "Literal-1 must be a nonnumeric literal and must
    /// not be a figurative constant".</summary>
    private static string Sr4(EditionContext edition, string rule1985) =>
        edition.Edition.Cite(rule1985, SyntaxRule2023("SR4"), y2002: SyntaxRule2002("SR4"), y2014: SyntaxRule2014("SR4"));

    /// <summary>The file control entry's syntax rule <paramref name="rule"/> ("SR4") in the edition in force, or
    /// <paramref name="rule1985"/> at COBOL-85; 2002, 2014 and 2023 number its SR4 and SR5 alike.</summary>
    public static string SyntaxRule(EditionInfo edition, string rule1985, string rule) =>
        edition.CiteRule(rule1985, SyntaxRule2023(rule), y2002: SyntaxRule2002(rule), y2014: SyntaxRule2014(rule));

    private static string SyntaxRule2023(string rule) => $"§2023:12.4.5.2 {rule}";

    private static string SyntaxRule2002(string rule) => $"§2002:12.3.4.2 {rule}";

    private static string SyntaxRule2014(string rule) => $"§2014:12.4.4.2 {rule}";

    /// <summary>⛔ THE 1985 RULE OF THE ASSIGN CLAUSE IS ITS MODULE'S: §1985:VII.2.3.3 SR3 for a sequential file,
    /// §1985:VIII.2.3.3 SR3 for a relative and §1985:IX.2.3.3 SR3 for an indexed one, each "Literal-1 must be a nonnumeric literal
    /// and must not be a figurative constant. The meaning and rules for the allowable content of implementor-name-1 and the value
    /// of literal-1 are defined by the implementor." It was §1985:VII.2.3.3 SR3 for every organization. The organization is
    /// known when the entry has been read, which is why a format-level finding records the text around its rule and the
    /// later edition's rule, and the rule is chosen where it is reported (<see cref="FileControlKeyScreen.Screen"/>).</summary>
    internal static string Rule1985Of(FileOrganization organization) => organization switch
    {
        FileOrganization.Relative => "§1985:VIII.2.3.3 SR3",
        FileOrganization.Indexed => "§1985:IX.2.3.3 SR3",
        _ => "§1985:VII.2.3.3 SR3",
    };

    /// <summary>The 1985 rule of a file's ASSIGN clause: a report file's module rule (§1985:XIII.2.3.3 SR3, "Literal-1 must be a
    /// nonnumeric literal and must not be a figurative constant") or its organization's.</summary>
    internal static string Rule1985Of(FileModel file) => file.IsReportFile ? "§1985:XIII.2.3.3 SR3" : Rule1985Of(file.Organization);

    /// <summary>The ONE report of an ASSIGN operand's literal-1 shape (COBOL2645), anchored at the operand.</summary>
    private static void Report(EditionContext edition, Antlr4.Runtime.ParserRuleContext at, string message)
    {
        using var _ = edition.At(at);
        edition.Error(DiagnosticCatalog.AssignLiteralShape, message);
    }
}
