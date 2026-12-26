// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;

using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding;

using Core = CobolParserCore;
/// <summary>An INTEGER constant-name where a format specifies an INTEGER (ISO §2023:13.10.3 SR2, one job of the
/// constant-entry binder): every <c>integer-n</c> position the <c>integerOperand</c> grammar rule prints, the bare data reference
/// a "data-name-1 or integer-1" operand parsed a constant-name as (LINAGE), the identifier a PERFORM TIMES count parsed it as, and the repetition count of a PICTURE
/// character-string (SR2's second sentence). Each reads the constant through the symbol table and holds the substituted
/// value to the limits the written literal meets.</summary>
internal sealed partial class IntegerOperandConstants(EditionContext edition, SymbolTable symbols)
{
    /// <summary>The constants' substituted <c>integer-n</c> values, by operand node, so an operand the report binder
    /// reads once per repetition of its entry (§2023:13.18.38.4 GR10 replays the subtree) is judged, and reported, once.
    /// A null value is a refusal already reported.</summary>
    private readonly Dictionary<Antlr4.Runtime.ParserRuleContext, string?> _integerOperandTexts = new(ReferenceEqualityComparer.Instance);

    /// <summary>What a binder site that cannot proceed without a number reads for an <c>integer-n</c> operand
    /// <see cref="IntegerOperandValue"/> refused (and reported): the smallest nonzero integer, which no later range
    /// rule of the clause objects to, so one bad constant is one diagnostic and not a cascade. The compile has failed
    /// by then; the value reaches no output.</summary>
    internal const int RecoveredIntegerOperand = 1;

    /// <summary>The one reader of an <c>integer-n</c> position that admits a constant-name (the <c>integerOperand</c>
    /// grammar rule): the integer as
    /// written, or an INTEGER constant-name substituting it (ISO §2023:13.10.3 SR2, "constant-name-1 may be used anywhere
    /// that a format specifies a literal of the class and category of constant-name-1"; §2023:13.10.4 GR1/GR3, "as if
    /// literal-1 … were written where constant-name-1 is written"). Because the constant stands for the literal, the
    /// substituted value meets what the written literal meets: §2023:5.5 SR1's "unsigned and nonzero unless otherwise
    /// specified in the associated rules" (the clause's own exception, <see cref="IntegerOperandRules.Classify"/>)
    /// and the host limit (COBOL2427, which <c>IntegerOperandPass</c> raises for a literal pre-bind and which a
    /// constant can only meet here, where its value is known). Null (reported) for a non-integer, a signed, zero-
    /// where-nonzero, over-limit or unknown constant-name, and for a written literal <c>IntegerOperandPass</c> refused, which
    /// recovers as such a constant does.</summary>
    /// <param name="operand">The operand node of the clause that prints the <c>integer-n</c>.</param>
    /// <param name="where">The construct as the calling site names it, for a diagnostic.</param>
    internal int? IntegerOperandValue(Core.IntegerOperandContext operand, string where) =>
        IntegerOperandText(operand, where) is { } text ? IntegerOperandRules.HostValue(text) : null;

    /// <summary>The same reader for a clause whose <c>integer-n</c> is read at FULL width, not as an
    /// <see cref="int"/> (<see cref="IntegerOperandRules.FullValueSlots"/>: the DYNAMIC LENGTH LIMIT):
    /// the operand's integer as digits, the literal as written or the constant's canonical integer, with every refusal
    /// of <see cref="IntegerOperandValue"/> except the host limit, which a full-width slot does not have.</summary>
    internal string? IntegerOperandText(Core.IntegerOperandContext operand, string where) =>
        operand.integerLiteral() is not { } il ? ConstantIntegerText(operand, operand.cobolWord(), where)
            : IntegerOperandRules.ValueRefused(il, edition.DialectLevel) ? null
            : il.Digits();

    /// <summary>The value of a bare <c>dataReference</c> that names a constant (<see cref="ConstantEntryBinder.ConstantOf"/>) where the
    /// format prints "data-name-1 or integer-1" (LINAGE, ISO §2023:13.18.34.2): the grammar cannot tell the constant-name
    /// from a data-name, so it parsed the word as the data-name arm and the binder, which knows the constant table,
    /// reads it as the integer it substitutes (§2023:13.10.3 SR2, §2023:13.10.4 GR1) by the same reader as every
    /// <c>integerOperand</c>. Null when refused (and reported).</summary>
    internal int? ConstantOperandValue(Core.DataReferenceContext dref, string where) =>
        ConstantIntegerText(dref, dref.cobolWord(), where) is { } text
            ? IntegerOperandRules.HostValue(text) : null;

    /// <summary>A constant-name that stands for an <c>integer-n</c> (ISO §2023:13.10.3 SR2), asked once per operand node:
    /// the <c>integerOperand</c> grammar rule's cobolWord arm, the bare <c>dataReference</c> a clause that prints
    /// "data-name-1 or integer-1" (LINAGE) parsed the word as, and the identifier of a PERFORM TIMES count.
    /// <paramref name="operand"/> is the node the diagnostic
    /// anchors and the owning clause is read from; <paramref name="word"/> is the constant-name as written.</summary>
    internal string? ConstantIntegerText(Antlr4.Runtime.ParserRuleContext operand, Core.CobolWordContext word, string where)
    {
        if (_integerOperandTexts.TryGetValue(operand, out var known)) return known;
        return _integerOperandTexts[operand] = ConstantIntegerOperand(operand, word, where);
    }

    private string? ConstantIntegerOperand(Antlr4.Runtime.ParserRuleContext operand, Core.CobolWordContext written, string where)
    {
        using var atOperand = edition.At(written);
        string word = written.GetText();
        string what = "the OCCURS bound";
        if (IntegerOperandRules.OwnerOf(operand) is not Core.OccursClauseContext)
        {
            // The clause is named once, in the construct position of the sentence, so the operand reads as itself.
            what = "the integer operand";
            where = $"{where} ({IntegerOperandRules.ConstructName(operand)})";
        }
        if (symbols.Identify(written, NameClasses.Constant, report: true)?.Symbol is { } k)
        {
            // The one integer-literal reader: an integer constant beyond the host range is still an
            // INTEGER constant-name (a plain int.TryParse would refuse it as "not an INTEGER constant-name"). Substituted for
            // integer-n (§2023:13.10.4 GR1), it meets the limit the written literal meets: IntegerOperandPass screens a
            // literal pre-bind (COBOL2427), and a constant is known only here, so the same verdict is raised here
            // instead of handing a saturated bound to the layout, which would try to allocate it.
            if (k is { Category: PicCategory.Numeric, IntegerText: { } it }
                && HostIntegers.TryHostValue(it, out int kv, out bool beyondLimit))
            {
                // A full-width slot (DYNAMIC LENGTH LIMIT, PERFORM … TIMES, WRITE ADVANCING) has no host limit to pass: the same
                // exemption IntegerOperandRules.BeyondHostLimit gives the written literal.
                if (beyondLimit && !IntegerOperandRules.IsFullValueSlot(operand))
                {
                    edition.Error(IntegerOperandRules.BeyondLimit(where, $"{what} '{word}', the integer {it},", edition.Edition));
                    return null;
                }
                // §2023:5.5 SR1 ("unsigned": a signed literal is not an integer-n, so a constant that is one is not the
                // literal this position names, +5 as little as -5; "nonzero unless otherwise specified in the associated rules") the
                // clause's own exception is the one table IntegerOperandPass asks of a written literal.
                if (k.IsSigned)
                {
                    edition.Error(DiagnosticArms.ConstantEntryRule.StandsSignedLiteralIntegerNUnsigned, where, what, word, k.Text);
                    return null;
                }
                if (kv == 0 && IntegerOperandRules.Classify(operand, edition.DialectLevel).Kind
                        == IntegerSlotKind.NonZero)
                {
                    edition.Error(DiagnosticArms.IntegerOperandZero.StandsInteger0NonzeroNoRule, where, what, word);
                    return null;
                }
                return it;
            }
            edition.Error(DiagnosticArms.ConstantEntryRule.IntegerConstantNameOnlyIntegerConstant, where, what, word);
            return null;
        }
        if (symbols.Constants.IsFailedConstant(written)) return null;   // its own entry was reported
        if (ConstantEntryBinder.ConstantNamesExist(edition))
            edition.Error(DiagnosticArms.ConstantEntryRule.NotDefinedConstantNameIntegerN, where, what, word);
        else
            edition.Error(DiagnosticArms.ConstantEntryRule.NotIntegerLiteralIntegerNPosition, where, what, word, edition.Edition.Cite(
                      "(§1985:III.2, \"integer must be a numeric literal which is an integer\"), and COBOL-85 has no constant-name to stand for one",
                      $"({edition.Edition.CiteRule("§2023:5.5", "§2023:5.5", y2002: "§2002:5.4", y2014: "§2014:5.5")} 1)), and COBOL-85 has no constant-name to stand for one",
                      y2002: "(ISO §2002:5.4 SR1), and COBOL-85 has no constant-name to stand for one",
                      y2014: "(ISO §2014:5.5 SR1), and COBOL-85 has no constant-name to stand for one"));
        return null;
    }

    /// <summary>Expand integer constant-name repetition counts inside a PICTURE character-string (ISO
    /// §2023:13.10.3 SR2 second sentence, "if constant-name-1 is an integer, it may also be used to specify
    /// repetition in a picture character-string, as specified in 13.18.40"): each parenthesized word (a
    /// repetition position is otherwise an unsigned nonzero integer, §2023:13.18.40.3 SR6) is replaced by its constant's
    /// value. Called only when the unit defines constants, so a constant-free program's PICTURE strings are
    /// not touched.</summary>
    /// <param name="picture">The PICTURE character-string's token: each repetition word is identified where it is written in it.</param>
    /// <param name="where">The entry named in a diagnostic.</param>
    /// <param name="refused">Whether a repetition word names no usable integer constant: reported here (or at the constant's own refused
    /// entry), so the string states no size and the entry binds as a refused description (<see cref="PicInfo.Recovery"/>), which no later
    /// rule measures a VALUE literal or an operand against.</param>
    internal string ExpandPicConstants(Antlr4.Runtime.IToken picture, string where, out bool refused)
    {
        bool failed = false;
        string expanded = ParenthesizedRun().Replace(picture.Text,
            m =>
            {
                string word = m.Groups[1].Value;
                // The repetition word is a COBOL word as every other reference reads one: the §2023:8.3.2.1 shape
                // (letters, digits, hyphen, underscore, extended letters; no hyphen or underscore first or last)
                // holding at least one letter (§2023:8.3.2.2), so MAX_LEN and 2ND-LEN are constant-names and (5) is
                // an integer repetition this substitution leaves alone.
                if (!WiseOwl.Cobol.Editions.CobolCharacterRepertoire.IsWordShape(word)
                    || !word.Any(WiseOwl.Cobol.Editions.CobolCharacterRepertoire.IsLetter)) return m.Value;
                var repetition = new WrittenWord(picture, m.Groups[1].Index, m.Groups[1].Length);
                if (symbols.Identify(repetition, NameClasses.Constant, report: true)?.Symbol is { } k)
                {
                    // A signed literal keeps its sign, so X(K) with K AS +5 is refused as X(+5) is (§2023:13.10.4 GR1).
                    if (k is { Category: PicCategory.Numeric, IntegerText: { } it }) return "(" + (k.IsSigned ? k.Text : it) + ")";
                    failed = true;
                    edition.Error(DiagnosticArms.ConstantEntryRule.PictureRepetitionPositionIntegerConstantName, where, word);
                    return "(1)";
                }
                failed = true;
                if (!symbols.Constants.IsFailedConstant(repetition))
                    edition.Error(ConstantEntryBinder.ConstantNamesExist(edition)
                        ? DiagnosticArms.ConstantEntryRule.PictureRepetitionPositionNotDefinedConstant
                        : DiagnosticArms.ConstantEntryRule.PictureRepetitionPositionNotUnsignedInteger, where, word);
                return "(1)";
            });
        refused = failed;
        return expanded;
    }

    /// <summary>A parenthesized run of a PICTURE character-string, the candidate repetition position
    /// <see cref="ExpandPicConstants"/> reads (group 1 is its text, the blanks around it trimmed).</summary>
    [System.Text.RegularExpressions.GeneratedRegex(@"\(\s*([^()\s]+)\s*\)", System.Text.RegularExpressions.RegexOptions.CultureInvariant)]
    private static partial System.Text.RegularExpressions.Regex ParenthesizedRun();
}
