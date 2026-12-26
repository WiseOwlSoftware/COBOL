// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;

using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding;

using Core = CobolParserCore;
/// <summary>⛔ AN INTEGER CONSTANT-NAME WHERE A FORMAT SPECIFIES AN INTEGER (ISO §2023:13.10.3 SR2, one job of the
/// constant-entry binder): every <c>integer-n</c> position the <c>integerOperand</c> grammar rule prints, the bare data reference
/// a "data-name-1 or integer-1" operand parsed a constant-name as (LINAGE), and the repetition count of a PICTURE
/// character-string (SR2's second sentence). Each reads the constant through the symbol table and holds the substituted
/// value to the limits the written literal meets.</summary>
internal sealed partial class IntegerOperandConstants(EditionContext edition, SymbolTable symbols)
{
    /// <summary>The constants' substituted <c>integer-n</c> values, by operand node — so an operand the report binder
    /// reads once per REPETITION of its entry (§2023:13.18.38.4 GR10 replays the subtree) is judged, and reported, once.
    /// A null value is a refusal already reported.</summary>
    private readonly Dictionary<Antlr4.Runtime.ParserRuleContext, string?> _integerOperandTexts = new(ReferenceEqualityComparer.Instance);

    /// <summary>What a binder site that cannot proceed without a number reads for an <c>integer-n</c> operand
    /// <see cref="IntegerOperandValue"/> refused (and reported): the smallest nonzero integer, which no later range
    /// rule of the clause objects to, so one bad constant is one diagnostic and not a cascade. The compile has failed
    /// by then; the value reaches no output.</summary>
    internal const int RecoveredIntegerOperand = 1;

    /// <summary>⛔ THE ONE READER OF AN <c>integer-n</c> POSITION THAT ADMITS A CONSTANT-NAME (the <c>integerOperand</c>
    /// grammar rule): the integer as
    /// written, or an INTEGER constant-name substituting it (ISO §2023:13.10.3 SR2 — "constant-name-1 may be used anywhere
    /// that a format specifies a literal of the class and category of constant-name-1"; §2023:13.10.4 GR1/GR3 — "as if
    /// literal-1 … were written where constant-name-1 is written"). Because the constant stands for the literal, the
    /// substituted value meets what the WRITTEN literal meets: §2023:5.5 SR1's "unsigned and nonzero unless otherwise
    /// specified in the associated rules" (the clause's own exception, <see cref="WiseOwl.Cobol.Compiler.Validation.IntegerOperandRules.Classify"/>)
    /// and the host limit (COBOL2427, which <c>IntegerOperandPass</c> raises for a literal pre-bind and which a
    /// constant can only meet here, where its value is known). Null (reported) for a non-integer, a negative or zero-
    /// where-nonzero, an over-limit or an unknown constant-name, and for a written literal <c>IntegerOperandPass</c> refused, which
    /// recovers as such a constant does.</summary>
    /// <param name="operand">The operand node of the clause that prints the <c>integer-n</c>.</param>
    /// <param name="where">The construct as the calling site names it, for a diagnostic.</param>
    internal int? IntegerOperandValue(Core.IntegerOperandContext operand, string where) =>
        IntegerOperandText(operand, where) is { } text ? WiseOwl.Cobol.Compiler.Validation.IntegerOperandRules.HostValue(text) : null;

    /// <summary>The same reader for a clause whose <c>integer-n</c> is read at FULL width, not as an
    /// <see cref="int"/> (<see cref="WiseOwl.Cobol.Compiler.Validation.IntegerOperandRules.FullValueSlots"/>: the DYNAMIC LENGTH LIMIT):
    /// the operand's integer as digits, the literal as written or the constant's canonical integer, with every refusal
    /// of <see cref="IntegerOperandValue"/> except the host limit, which a full-width slot does not have.</summary>
    internal string? IntegerOperandText(Core.IntegerOperandContext operand, string where) =>
        operand.integerLiteral() is not { } il ? ConstantIntegerText(operand, operand.cobolWord(), where)
            : WiseOwl.Cobol.Compiler.Validation.IntegerOperandRules.ValueRefused(il, edition.DialectLevel) ? null
            : il.Digits();

    /// <summary>The value of a BARE <c>dataReference</c> that names a constant (<see cref="ConstantEntryBinder.ConstantOf"/>) where the
    /// format prints "data-name-1 or integer-1" (LINAGE, ISO §2023:13.18.34.2) — the grammar cannot tell the constant-name
    /// from a data-name, so it parsed the word as the data-name arm and the binder, which knows the constant table,
    /// reads it as the integer it substitutes (§2023:13.10.3 SR2, §2023:13.10.4 GR1) by the same reader as every
    /// <c>integerOperand</c>. Null when refused (and reported).</summary>
    internal int? ConstantOperandValue(Core.DataReferenceContext dref, string where) =>
        ConstantIntegerText(dref, dref.cobolWord(), where) is { } text
            ? WiseOwl.Cobol.Compiler.Validation.IntegerOperandRules.HostValue(text) : null;

    /// <summary>⛔ A CONSTANT-NAME THAT STANDS FOR AN <c>integer-n</c> (ISO §2023:13.10.3 SR2), asked once per operand node
    /// — the <c>integerOperand</c> grammar rule's cobolWord arm, and the bare <c>dataReference</c> a clause that prints
    /// "data-name-1 or integer-1" (LINAGE) parsed the word as. <paramref name="operand"/> is the node the diagnostic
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
        if (WiseOwl.Cobol.Compiler.Validation.IntegerOperandRules.OwnerOf(operand) is not Core.OccursClauseContext)
        {
            // The clause is named once, in the construct position of the sentence, so the operand reads as itself.
            what = "the integer operand";
            where = $"{where} ({WiseOwl.Cobol.Compiler.Validation.IntegerOperandRules.ConstructName(operand)})";
        }
        if (symbols.Identify(written, NameClasses.Constant, report: true)?.Symbol is { } k)
        {
            // THE ONE integer-literal reader: an integer constant beyond the host range is still an
            // INTEGER constant-name — a TryParse here refused it as "not an INTEGER constant-name". Substituted for
            // integer-n (§2023:13.10.4 GR1), it meets the limit the written literal meets: IntegerOperandPass screens a
            // LITERAL pre-bind (COBOL2427), and a constant is known only here, so the same verdict is raised here
            // — never a saturated bound handed to the layout, which then tried to allocate it.
            if (k is { Category: PicCategory.Numeric, IntegerText: { } it }
                && WiseOwl.Cobol.Compiler.Validation.IntegerOperandRules.TryHostValue(it, out int kv, out bool beyondLimit))
            {
                // A FULL-WIDTH slot (DYNAMIC LENGTH LIMIT, PERFORM … TIMES) has no host limit to pass — the same
                // exemption IntegerOperandRules.BeyondHostLimit gives the written literal.
                if (beyondLimit && !WiseOwl.Cobol.Compiler.Validation.IntegerOperandRules.IsFullValueSlot(operand))
                {
                    edition.Error(DiagnosticCatalog.IntegerOperandBeyondLimit,
                        WiseOwl.Cobol.Compiler.Validation.IntegerOperandRules.BeyondLimitMessage(where, $"{what} '{word}', the integer {it},", edition.DialectLevel));
                    return null;
                }
                // §2023:5.5 SR1 — "unsigned": a signed literal is not an integer-n, so a constant that is one is not the
                // literal this position names, +5 as little as -5; "nonzero unless otherwise specified in the associated rules" — the
                // clause's own exception is the ONE table IntegerOperandPass asks of a written literal.
                if (k.IsSigned)
                {
                    edition.Error(DiagnosticCatalog.ConstantEntryRule, $"{where}: {what} '{word}' stands for the signed literal "
                        + $"{k.Text}: an integer-n shall be unsigned ({edition.Edition.CiteRule("§2023:5.5", "§2023:5.5", y2002: "§2002:5.4", y2014: "§2014:5.5")} 1), with {edition.Edition.Cite("§2023:13.10.4 GR1", "§2023:13.10.4 GR1", y2002: "§2002:13.9.3 GR1", y2014: "§2014:13.10.3 GR1")}'s substitution as if the "
                        + "literal were written)");
                    return null;
                }
                if (kv == 0 && WiseOwl.Cobol.Compiler.Validation.IntegerOperandRules.Classify(operand, edition.DialectLevel).Kind
                        == WiseOwl.Cobol.Compiler.Validation.IntegerSlotKind.NonZero)
                {
                    edition.Error(DiagnosticCatalog.IntegerOperandZero, WiseOwl.Cobol.Compiler.Validation.IntegerOperandRules.ZeroMessage(
                        where, $"{what} '{word}', which stands for the integer 0,", edition.DialectLevel));
                    return null;
                }
                return it;
            }
            edition.Error(DiagnosticCatalog.ConstantEntryRule, $"{where}: {what} '{word}' shall be "
                + $"an INTEGER constant-name ({edition.Edition.CiteRule("§2023:13.10.3 SR2", "§2023:13.10.3 SR2", y2002: "§2002:13.9.2 SR2", y2014: "§2014:13.10.2 SR2")} — only an integer constant may specify an integer-n "
                + "position)");
            return null;
        }
        if (symbols.Constants.IsFailedConstant(written)) return null;   // its own entry was reported
        edition.Error(DiagnosticCatalog.ConstantEntryRule, ConstantEntryBinder.ConstantNamesExist(edition)
            ? $"{where}: {what} '{word}' is not a defined constant-name — an integer-n position admits an integer "
              + $"literal or an integer constant-name ({edition.Edition.CiteRule("§2023:5.5", "§2023:5.5", y2002: "§2002:5.4", y2014: "§2014:5.5")} 1) / {edition.Edition.Cite("§2023:13.10.3 SR2", "§2023:13.10.3 SR2", y2002: "§2002:13.9.2 SR2", y2014: "§2014:13.10.2 SR2")})"
            : $"{where}: {what} '{word}' is not an integer literal — an integer-n position admits an integer literal "
              + edition.Edition.Cite(
                  "(§1985:III.2, \"integer must be a numeric literal which is an integer\"), and COBOL-85 has no constant-name to stand for one",
                  $"({edition.Edition.CiteRule("§2023:5.5", "§2023:5.5", y2002: "§2002:5.4", y2014: "§2014:5.5")} 1)), and COBOL-85 has no constant-name to stand for one",
                  y2002: "(ISO §2002:5.4 SR1), and COBOL-85 has no constant-name to stand for one",
                  y2014: "(ISO §2014:5.5 SR1), and COBOL-85 has no constant-name to stand for one"));
        return null;
    }

    /// <summary>Expand integer constant-name repetition counts inside a PICTURE character-string (ISO
    /// §2023:13.10.3 SR2 second sentence — "if constant-name-1 is an integer, it may also be used to specify
    /// repetition in a picture character-string, as specified in 13.18.40"): each parenthesized WORD (a
    /// repetition position is otherwise an unsigned nonzero integer, §2023:13.18.40.3 SR6) is replaced by its constant's
    /// value. Called only when the unit defines constants, so a constant-free program's PICTURE pipeline is
    /// byte-identical to before.</summary>
    /// <param name="picture">The PICTURE character-string's token: each repetition word is identified where it is written in it.</param>
    /// <param name="where">The entry named in a diagnostic.</param>
    /// <param name="diagnose">False for a MEASURING caller that reads the expanded string only for its width and
    /// leaves the diagnosis to the binder of the same entry, so one bad repetition word is reported once.</param>
    internal string ExpandPicConstants(Antlr4.Runtime.IToken picture, string where, bool diagnose = true)
    {
        return ParenthesizedRun().Replace(picture.Text,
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
                if (symbols.Identify(repetition, NameClasses.Constant, report: diagnose)?.Symbol is { } k)
                {
                    // A signed literal keeps its sign, so X(K) with K AS +5 is refused as X(+5) is (§2023:13.10.4 GR1).
                    if (k is { Category: PicCategory.Numeric, IntegerText: { } it }) return "(" + (k.IsSigned ? k.Text : it) + ")";
                    if (diagnose)
                        edition.Error(DiagnosticCatalog.ConstantEntryRule, $"{where}: '{word}' in the PICTURE "
                            + $"repetition position shall be an INTEGER constant-name ({edition.Edition.CiteRule("§2023:13.10.3 SR2", "§2023:13.10.3 SR2", y2002: "§2002:13.9.2 SR2", y2014: "§2014:13.10.2 SR2")})");
                    return "(1)";   // recovery shape — the compile has already failed
                }
                if (diagnose && !symbols.Constants.IsFailedConstant(repetition))
                    edition.Error(DiagnosticCatalog.ConstantEntryRule, ConstantEntryBinder.ConstantNamesExist(edition)
                        ? $"{where}: '{word}' in the PICTURE repetition position is not a defined constant-name (ISO "
                          + $"{edition.Edition.Cite("§2023:13.18.40.3 SR6", "§2023:13.18.40.3 SR6", y2002: "§2002:13.16.38.2 SR7", y2014: "§2014:13.18.40.2 SR6")} — a repetition count is an unsigned nonzero integer, or an integer "
                          + $"constant-name, {edition.Edition.Cite("§2023:13.10.3 SR2", "§2023:13.10.3 SR2", y2002: "§2002:13.9.2 SR2", y2014: "§2014:13.10.2 SR2")})"
                        : $"{where}: '{word}' in the PICTURE repetition position is not an unsigned integer (ISO "
                          + $"{edition.Edition.Cite("§2023:13.18.40.3 SR6", "§2023:13.18.40.3 SR6", y2002: "§2002:13.16.38.2 SR7", y2014: "§2014:13.18.40.2 SR6")} — a repetition count is an unsigned nonzero integer), and COBOL-85 has no "
                          + "constant-name to stand for one");
                return "(1)";
            });
    }

    /// <summary>A parenthesized run of a PICTURE character-string, the candidate repetition position
    /// <see cref="ExpandPicConstants"/> reads (group 1 is its text, the blanks around it trimmed).</summary>
    [System.Text.RegularExpressions.GeneratedRegex(@"\(\s*([^()\s]+)\s*\)", System.Text.RegularExpressions.RegexOptions.CultureInvariant)]
    private static partial System.Text.RegularExpressions.Regex ParenthesizedRun();
}
