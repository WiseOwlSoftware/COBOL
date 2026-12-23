// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Diagnostics;

namespace WiseOwl.Cobol.Frontend.Preprocessor;

/// <summary>
/// ⛔ THE SYNTAX OF THE TEXT IN THE FALSE PATH OF AN IF OR EVALUATE DIRECTIVE. "The following elements and the separators
/// required to distinguish them shall be syntactically correct in the initial source text and library text: COPY statements,
/// compiler directives, alphanumeric, boolean, and national literals, fixed and floating indicators, constant entries
/// specifying a FROM phrase" (§2002:7.1; §2014:7.2; §2023:7.2.1, the same words). The false path is part of the initial
/// text: step 1 lets its lines "be omitted from the expanded compilation group", which says what the group holds, not that
/// the text it was made from may break the rule. So the conditional-compilation driver hands each run of omitted lines here
/// (<c>ConditionalCompilationProcessor.Run.Render</c>), and the elements no other stage reads there are judged:
/// <list type="bullet">
/// <item>COPY statements, by the parse of an included one, without their library text
/// (<see cref="CopyProcessor.CheckOmittedCopyStatements"/>);</item>
/// <item>literal text-words (§2002:7.1.1.4 2)): closed, their content within the literal rules, and the separators required
/// before and after them written (<see cref="InitialTextLiterals.Of(in TextWord, EditionInfo)"/>); the text of an embedded
/// precompiler block is another language and holds none;</item>
/// <item>constant entries specifying a FROM phrase: compilation-variable-name-1 written after FROM, then the separator period
/// (§2002:13.9.1; §2014:13.10.1; §2023:13.10.2; <see cref="ConstantEntryFromPhrase"/>).</item>
/// </list>
/// The other two elements are judged where they already are, on every path: a compiler directive by the driver itself, which
/// parses the operands of a directive in an omitted branch without evaluating them, and the indicators by logical conversion,
/// which reads every line before conditional compilation begins. A debugging line is left alone: without WITH DEBUGGING
/// MODE it is a comment line, which the true path's screen does not read either.
/// </summary>
internal static class FalsePathSyntax
{
    /// <summary>Judge <paramref name="omitted"/>, a run of lines the driver omitted, reporting into <paramref name="diagnostics"/>.
    /// <paramref name="copy"/> is null when the driver runs without COPY processing (conditional compilation alone).</summary>
    public static void Check(MappedText omitted, CopyProcessor? copy, EditionInfo edition, DiagnosticBag diagnostics)
    {
        string text = omitted.Text;
        if (CobolSpace.IsBlank(text.AsSpan())) return;
        var copies = copy?.CheckOmittedCopyStatements(omitted) ?? [];
        var words = TextWordScanner.MatchWords(text, edition.HasCompilerDirectives);
        int nextCopy = 0;
        for (int i = 0; i < words.Count; i++)
        {
            var word = words[i];
            while (nextCopy < copies.Count && copies[nextCopy].End <= word.Start) nextCopy++;
            if (nextCopy < copies.Count && copies[nextCopy].Start <= word.Start) continue;   // judged by the statement's parse
            if (TextCarrier.DebugLine.HoldsLineAt(text, word.Start)) continue;
            if (InitialTextLiterals.EmbeddedBlockEnd(word, edition) is var blockEnd and > 0)
            {
                while (i + 1 < words.Count && words[i + 1].Start < blockEnd) i++;
            }
            else if (word.Kind == TextWordKind.Literal)
                foreach (var v in InitialTextLiterals.Of(word, edition))
                    diagnostics.ReportError(v.Descriptor.Code, v.Message + " — " + Rule(edition), omitted.LocateAt(v.At), default);
            else if (ConstantEntryFromPhrase.OperandIndex(words, i) is var operand and >= 0)
                CheckFromOperand(omitted, words, operand, edition, diagnostics);
        }
    }

    /// <summary>The FROM phrase whose operand is <c>words[operand]</c>: one COBOL word, the compilation-variable-name, then the
    /// separator period that ends the entry. A malformed one is the parse error the same entry draws on a compiled path.</summary>
    private static void CheckFromOperand(MappedText omitted, List<TextWord> words, int operand, EditionInfo edition,
        DiagnosticBag diagnostics)
    {
        string? complaint =
            operand >= words.Count ? "FROM is not followed by compilation-variable-name-1"
            : words[operand].Kind != TextWordKind.CharacterString || !CobolCharacterRepertoire.IsWordShape(words[operand].Value)
                || CobolWordRule.LetterViolation(words[operand].Value, "compilation-variable-name", edition) is not null
                ? $"FROM is followed by '{words[operand].Value}' where compilation-variable-name-1 is written"
            : operand + 1 >= words.Count || !words[operand + 1].IsSeparatorPeriod
                ? $"compilation-variable-name-1 '{words[operand].Value}' is not followed by the separator period that ends the entry"
            : null;
        if (complaint is null) return;
        int at = operand < words.Count ? words[operand].Start : words[operand - 1].Start;
        diagnostics.ReportError(DiagnosticDescriptors.COBOL0001.Code,
            $"the constant entry in the false path of a conditional-compilation directive is not syntactically correct: {complaint} "
            + $"({edition.Cite("§2023:13.10.2", "§2023:13.10.2", y2002: "§2002:13.9.1", y2014: "§2014:13.10.1")}) — " + Rule(edition),
            omitted.LocateAt(at), default);
    }

    /// <summary>The rule that reaches the false path, in the edition's numbering.</summary>
    private static string Rule(EditionInfo edition) =>
        InitialTextLiterals.Rule(edition) + "the false path of an IF or EVALUATE directive included";
}
