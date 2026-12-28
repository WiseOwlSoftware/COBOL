// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Diagnostics;

namespace WiseOwl.Cobol.Frontend.Preprocessor;

/// <summary>The reader of REPLACING operands, the one parser of the operand pairs of a COPY REPLACING phrase
/// (§2023:7.2.3.2) and of a format-1 REPLACE statement (§2023:7.2.4.2), with the screen of their syntax rules
/// (§2023:7.2.3.3, §2023:7.2.4.3) and the edition gates of their forms. What
/// it reads is a list of <see cref="Replacement"/>, which <see cref="ReplacingMatcher"/> applies.</summary>
internal static class ReplacingOperandReader
{
    /// <summary>The syntax rules on the content of REPLACING operands. They are written word for word twice, §2023:7.2.3.3
    /// (COPY) and §2023:7.2.4.3 (REPLACE), numbered differently, and checked by one screen,
    /// <see cref="ScreenOperandPair"/>; a row holds one statement's syntax-rule clause in each edition and its rule
    /// numbers, which differ by edition too.</summary>
    internal sealed record OperandRules(string Statement, string Clause, string Clause2002, string Clause2014,
        RuleNumber PseudoText1, RuleNumber PartialWord1, RuleNumber PartialWord2, RuleNumber Literal, RuleNumber Length,
        RuleNumber DirectiveLines, string LengthQuote, string LengthQuote2002, string PseudoText1Rule1985)
    {
        /// <summary>The citation of <paramref name="rule"/> at <paramref name="edition"/>, or <paramref name="rule1985"/>
        /// at COBOL-85.</summary>
        public string Cite(EditionInfo edition, RuleNumber rule, string rule1985) =>
            edition.Cite(rule1985, $"{Clause} SR{rule.Y2023}", y2002: $"{Clause2002} SR{rule.Y2002}",
                y2014: $"{Clause2014} SR{rule.Y2014}");
    }

    /// <summary>One syntax rule's number in each edition that has it: the 2002 text numbers the COPY rules from
    /// partial-word-1 on three higher than 2023 does, and the 2014 text two higher.</summary>
    internal readonly record struct RuleNumber(int Y2023, int Y2002, int Y2014);

    /// <summary>§2023:7.2.3.3 SR6, SR11, SR12, SR13, SR9, SR10; §2002:7.1.2.2 SR6, SR14, SR15, SR16, SR11, SR13; §2014:7.2.2.2
    /// SR6, SR13, SR14, SR15, SR11, SR12.</summary>
    internal static readonly OperandRules CopyOperandRules = new("COPY", "§2023:7.2.3.3", "§2002:7.1.2.2", "§2014:7.2.2.2",
        new(6, 6, 6), new(11, 14, 13), new(12, 15, 14), new(13, 16, 15), new(9, 11, 11), new(10, 13, 12),
        "The length of a text-word within pseudo-text and within library text shall be from 1 through 65,535 character positions",
        "The length of a text-word within pseudo-text and within library text shall be from 1 through 322 character positions",
        "§1985:XII.2.3 SR3");

    /// <summary>§2023:7.2.4.3 SR3, SR5, SR6, SR7, SR9, SR10; §2002:7.1.3.2 SR3, SR5, SR6, SR7, SR9, SR11; §2014:7.2.3.2 SR3,
    /// SR5, SR6, SR7, SR9, SR10.</summary>
    internal static readonly OperandRules ReplaceOperandRules = new("REPLACE", "§2023:7.2.4.3", "§2002:7.1.3.2", "§2014:7.2.3.2",
        new(3, 3, 3), new(5, 5, 5), new(6, 6, 6), new(7, 7, 7), new(9, 9, 9), new(10, 11, 10),
        "The length of a text-word within pseudo-text shall be from 1 through 65,535 characters",
        "The length of a text-word within pseudo-text shall be from 1 through 322 characters",
        "§1985:XII.3.3 SR3");

    /// <summary>Where a REPLACING phrase reports: its statement's operand rules and the statement's diagnostics, at
    /// source origins. One instance per statement, so the edition gate of the LEADING / TRAILING phrases
    /// reports once per statement. <paramref name="edition"/> is the edition the operands are judged at: the limit of a
    /// text-word (<see cref="EditionInfo.MaxTextWordLength"/>), what a text-word is made of
    /// (<see cref="EditionInfo.TextWordsAreCobolCharacters"/>) and the identifier operand's rules.</summary>
    internal sealed class OperandScreen(OperandRules rules, DiagnosticBag? diagnostics, MappedText mapped, EditionInfo edition)
    {
        private bool _partialWordGated;

        public OperandRules Rules { get; } = rules;

        /// <summary>The edition the operands are read at.</summary>
        public EditionInfo Edition => edition;

        /// <summary>The introduction gate of the partial-word phrases (<c>LEADING</c> / <c>TRAILING</c> partial-word-1
        /// BY partial-word-2 of §2023:7.2.3.2 and §2023:7.2.4.2) at the edition constructs row
        /// <see cref="Constructs.ReplacingPartialWord2002"/> names (COBOL0900 below it). COPY and
        /// REPLACE share the one parser of their operands, so this is the one place the gate is asked.</summary>
        public void PartialWord(in TextWord phrase)
        {
            if (diagnostics is null || _partialWordGated) return;
            _partialWordGated = true;
            ConstructRegistry.Check(edition, new BagSink(diagnostics, mapped.LocateAt(phrase.Start)),
                Constructs.ReplacingPartialWord2002, $"{Rules.Statement} REPLACING {phrase.Value.ToUpperInvariant()}");
        }

        /// <summary>COBOL9680: partial-word-2 of a COPY REPLACING phrase written without the pseudo-text delimiters. The LEADING and
        /// TRAILING phrases print one form for their second operand, <c>== partial-word-2 ==</c> (§2002:7.1.2.1, §2014:7.2.2.1,
        /// §2023:7.2.3.2); the identifier, literal and word operands of COBOL-2002 and COBOL-2014 stand in the braces of the other
        /// phrase. Below COBOL-2002 the phrase itself is refused (<see cref="PartialWord"/>).</summary>
        public void PartialWord2NotPseudoText(int at)
        {
            if (!ConstructRegistry.IsAvailable(edition, Constructs.ReplacingPartialWord2002)) return;
            string clause = edition.CiteFrom2002("§2002:7.1.2.1", "§2023:7.2.3.2", y2014: "§2014:7.2.2.1");
            diagnostics?.ReportError(Editions.Diagnostics.DiagnosticCatalog.CopyPartialWordNotPseudoText.Code,
                "COPY statement: the operand after BY of a LEADING or TRAILING phrase is not written between == delimiters. The general "
                + $"format prints one form for it, \"BY == partial-word-2 ==\" ({clause}); write ==word==, or ==== to delete the "
                + "matched characters", mapped.LocateAt(at), default);
        }

        /// <summary>COBOL7006: a word that may not be word-1 or word-2 of a COPY REPLACING phrase. Each
        /// edition that has the word operand forms bars a set: §1985:XII.2.3 SR6 "Word-1 or word-2 may be any single COBOL
        /// word except 'COPY'"; §2002:7.1.2.2 SR10 adds the compiler directive indicator <c>&gt;&gt;</c>, the floating debug
        /// indicator <c>&gt;&gt;D</c> and the comment indicator; §2014:7.2.2.2 SR10 drops the debug indicator. 2023 removed
        /// the word operand forms (COBOL0902), so the 2014 set applies there only where <c>--permissive</c> still accepts
        /// the removed form (a strict 2023 compile already refuses the operand once). The comment indicator <c>*&gt;</c>
        /// never reaches here: the scanner reads it as a comment, not a word. COPY only: a REPLACE statement takes no word
        /// operand at any edition (COBOL1641).</summary>
        public void CopyWord(in TextWord word)
        {
            if (diagnostics is null || Rules.Statement != "COPY" || ConstructRegistry.VerdictAt(edition, Constructs.CopyReplacingNonPseudoTextRemoved2023) is { Severity: Editions.Diagnostics.DiagnosticSeverity.Error }) return;
            bool isCopy = word.IsWord("COPY");
            bool isDirective = edition.HasCompilerDirectives && word.Span.Equals(">>", StringComparison.Ordinal);
            bool isDebug = ConstructRegistry.IsAvailable(edition, Constructs.FloatingDebuggingIndicator2002) && CobolKeywords.Same(word.Span, ">>D");
            if (!isCopy && !isDirective && !isDebug) return;
            const string y2014 = "§2014:7.2.2.2 SR10: \"Word-1 or word-2 may be any single COBOL word except 'COPY', the compiler "
                + "directive indicator, or the comment indicator\"";
            string rule = edition.Choose(
                "§1985:XII.2.3 SR6: \"Word-1 or word-2 may be any single COBOL word except 'COPY'\"",
                y2014,
                y2002: "§2002:7.1.2.2 SR10: \"Word-1 or word-2 may be any single COBOL word except 'COPY', the compiler directive "
                    + "indicator, the floating debug indicator, or the comment indicator\"",
                y2014: y2014);
            diagnostics.ReportError(Editions.Diagnostics.DiagnosticCatalog.CopyReplacingWordIsCopy.Code,
                $"COPY statement: '{word.Value}' is written as a REPLACING operand — {rule}",
                mapped.LocateAt(word.Start), default);
        }

        /// <summary>COBOL2572: an operand whose content breaks one of <see cref="Rules"/>. The rule's words are the same in
        /// 2002, 2014 and 2023; <paramref name="quoted1985"/> is COBOL-85's where it states one.</summary>
        public void Content(int at, RuleNumber rule, string quoted, string what, string? rule1985 = null, string? quoted1985 = null)
            => Content(at, Rules.Cite(edition, rule, rule1985 ?? $"{Rules.Clause} SR{rule.Y2023}"),
                edition.Choose(quoted1985 ?? quoted, quoted), what);

        private void Content(int at, string citation, string quoted, string what)
            => diagnostics?.ReportError(Editions.Diagnostics.DiagnosticCatalog.ReplacingOperandContent.Code,
                $"{Rules.Statement} statement: {what} — {citation}: \"{quoted}\"", mapped.LocateAt(at), default);

        /// <summary>The longest text-word the edition allows (<see cref="EditionInfo.MaxTextWordLength"/>).</summary>
        public int MaxTextWordLength => edition.MaxTextWordLength;

        /// <summary>COBOL2572: a text-word longer than the edition allows: 65,535 character positions (§2023:7.2.3.3 SR9,
        /// §2023:7.2.4.3 SR9), 322 at COBOL-2002 (§2002:7.1.2.2 SR11, §2002:7.1.3.2 SR9).
        /// <paramref name="place"/> names where the text-word is written.</summary>
        public void TextWordTooLong(int at, int length, string place)
        {
            bool copy = Rules.Statement == "COPY";
            Content(at, Rules.Cite(edition, Rules.Length, copy ? "§1985:XII.2.3 SR8" : "§1985:XII.3.3 SR6"),
                edition.Cite(copy
                        ? "The implementor must allow a length from 1 through 322 characters for a text word within pseudo-text and within library text"
                        : "The implementor must allow a length from 1 through 322 characters for a text word within pseudo-text",
                    Rules.LengthQuote, y2002: Rules.LengthQuote2002, y2014: Rules.LengthQuote),
                $"a text-word of {length} characters is written in {place}; the limit is {edition.MaxTextWordLength:N0}");
        }

        /// <summary>The character screen of a REPLACING operand, asked of every operand of COPY REPLACING and of REPLACE by
        /// <see cref="ScreenOperandPair"/>: the one place an operand's characters are judged, so no operand
        /// form carries a character another form refuses. What each form is made of decides the rule:
        /// <list type="bullet">
        /// <item><c>==pseudo-text==</c> (and partial-word) holds text-words: <see cref="TextWordCharacters"/>.</item>
        /// <item>word-1 / word-2 is a COBOL word, "Word-1 or word-2 may be any single COBOL word except 'COPY'"
        /// (§1985:XII.2.3 SR6; §2002:7.1.2.2 SR10; §2014:7.2.2.2 SR10), and identifier-1 / identifier-2 is made of COBOL
        /// words (data-names, qualifiers, a function-name) beside its separators and subscripts, so each of their words obeys
        /// the edition's COBOL-word character rule: at 1985 "Each character of a user-defined word is selected from the set of
        /// characters" (§1985:IV.4.2.2.1.1), from 2002 "Each character of a COBOL word that is not a special character word
        /// shall be selected from the set of basic letters, basic digits, extended letters, and the basic special characters
        /// hyphen and underscore" (§2002:8.3.1.1; §2014:8.3.1.1). That rule is stricter than the text-word's below 2014 and
        /// still holds from 2014, where a text-word takes any character of the coded set; it is the one rule the token walk
        /// asks of every program word and the COPY statement of its text-name (<see cref="Parsing.WordCharacterScreen.CheckWord"/>),
        /// asked of each word that holds a character beyond the basic letters, digits and hyphen (the token walk's own
        /// candidates), so an arithmetic operator or a signed integer of a subscript is never taken for a word.</item>
        /// <item>a literal is a text-word whatever its content (§1985:III.2, a text-word's item 2: "A literal including,
        /// in the case of nonnumeric literals, the opening quotation mark and the closing quotation mark"), which no
        /// character rule judges.</item>
        /// </list></summary>
        public void Characters(in Operand operand)
        {
            if (diagnostics is null) return;
            foreach (var e in operand.Elements)
            {
                if (e.Kind != TextWordKind.CharacterString) continue;
                if (operand.IsPseudoText)
                    TextWordCharacters(e);
                else if (e.Span.Contains('_') || e.Span.IndexOfAnyExceptInRange('\0', '\x7F') >= 0)
                    Parsing.WordCharacterScreen.CheckWord(e.Value, edition, new BagSink(diagnostics, mapped.LocateAt(e.Start)));
            }
        }

        /// <summary>COBOL2572: a text-word made of a character outside the COBOL character repertoire, below COBOL-2014: a
        /// text-word is "any other sequence of contiguous COBOL characters bounded by separators" (§2002:7.1.1.4 GR3; §1985:III.2 GRL4.3),
        /// so such characters form no text-word and no operand holds one. From 2014 a text-word is a sequence of
        /// characters "from the compile-time coded character set" (§2014:7.2.1.4 item 3), which the screen does not judge.</summary>
        private void TextWordCharacters(in TextWord word)
        {
            if (!edition.TextWordsAreCobolCharacters) return;
            foreach (var rune in word.Span.EnumerateRunes())
            {
                int codePoint = rune.Value;
                if (!CobolCharacterRepertoire.IsOutsideRepertoire(codePoint, edition.Year)) continue;
                Content(word.Start, edition.Cite("§1985:III.2", "§2023:7.2.2.5", y2002: "§2002:7.1.1.4", y2014: "§2014:7.2.1.4"),
                    edition.Cite("Any other sequence of contiguous COBOL characters except comment lines and the word 'COPY', bounded by separators",
                        "any other sequence of contiguous COBOL characters bounded by separators, except for: comments and the word 'COPY'",
                        y2002: "any other sequence of contiguous COBOL characters bounded by separators, except for: comments and the word 'COPY'",
                        // Not reached from 2014 (TextWordsAreCobolCharacters), whose text-word is made of the compile-time set.
                        y2014: "any other character or sequence of contiguous characters from the compile-time coded character set, bounded by separators"),
                    $"the text-word '{word.Value}' holds U+{codePoint:X4}, which is no character of the COBOL character repertoire");
                return;
            }
        }

        /// <summary>COBOL2572: a text-1 or text-2 identifier that breaks §2002:7.1.2.2 SR9 / §2014:7.2.2.2 SR9: it is, or holds in a
        /// subscript, a reference modifier or an argument, an identifier of a format the rule does not list or a function reference that
        /// is not intrinsic (<see cref="ReplacingIdentifierFormats"/>), or a subscript is an arithmetic expression
        /// (<see cref="ReplacingIdentifierSubscripts"/>). The operand is judged on its words; pseudo-text has no such rule.</summary>
        public void Identifier(IReadOnlyList<TextWord> words)
        {
            if (diagnostics is null || Rules.Statement != "COPY" || !edition.ReplacingIdentifierFormatsRestricted) return;
            const string from2014 = "§2014:7.2.2.2 SR9";   // the rule holds at 2002 and 2014 (ReplacingIdentifierFormatsRestricted)
            string citation = edition.Cite(from2014, from2014, y2002: "§2002:7.1.2.2 SR9", y2014: from2014);
            if (ReplacingIdentifierFormats.FirstOtherFormat(words, edition) is { } other)
                Content(other.Start, citation,
                    other.IsFunctionReference ? "Function identifiers in text-1 or text-2 shall be intrinsic function references only"
                    : other.Start == words[0].Start ? "Text-1 and text-2 shall be one of the following formats of identifiers: " + AdmittedFormats
                    : "The format of any identifier specified in subscripts, reference modifiers, or function arguments shall be: a "
                        + AdmittedFormats,
                    other.What + "; write the operand as ==pseudo-text==");
            if (ReplacingIdentifierSubscripts.FirstArithmeticSubscript(words, edition) is not var (start, end)) return;
            Content(start, citation,
                "If subscripting is specified, it shall not include any arithmetic expressions as subscripts with the exception of a "
                + "single literal or identifier, or an identifier plus or minus an integer",
                $"the subscript '{words[0].Source[start..end].TrimSpaces()}' is an arithmetic expression");
        }

        /// <summary>The five identifier formats of SR9, which the 2002 and 2014 texts print the same.</summary>
        private const string AdmittedFormats = "function-identifier, qualified-data-name-with-subscripts, reference-modification, "
            + "qualified-linage-counter, or qualified-report-counter";

        /// <summary>COBOL2573: a pseudo-text delimiter not separated as §2023:8.3.5 SR6 requires.</summary>
        public void Delimiter(int at, string what)
            => diagnostics?.ReportError(Editions.Diagnostics.DiagnosticCatalog.PseudoTextDelimiterPlacement.Code,
                $"{Rules.Statement} statement: {what} — " + Edition.Cite(
                    "§1985:IV.4.2.1 SR6: \"An opening pseudo-text delimiter must be immediately preceded by a space; a closing "
                    + "pseudo-text delimiter must be immediately followed by one of the separators space, comma, semicolon, or period\"",
                    "§2023:8.3.5 SR6: " + PseudoTextDelimiterWords, y2002: "§2002:8.3.2 SR6: " + PseudoTextDelimiterWords,
                    y2014: "§2014:8.3.2 item 6: " + PseudoTextDelimiterWords), mapped.LocateAt(at), default);

        /// <summary>The separator rule's words, which §2002:8.3.2 SR6, §2014:8.3.2 item 6 and §2023:8.3.5 SR6 print the same.</summary>
        private const string PseudoTextDelimiterWords =
            "\"An opening pseudo-text delimiter shall be immediately preceded by a space; a closing pseudo-text "
            + "delimiter shall be immediately followed by one of the separators space, comma, semicolon, or period\"";
    }

    /// <summary>Screen one operand pair against its statement's content rules. The characters of every
    /// operand, whatever its form, are asked of <see cref="OperandScreen.Characters"/>; the other content
    /// rules address <c>==pseudo-text==</c> alone, for the COPY forms that are not pseudo-text (identifier, literal, word,
    /// COBOL-85 through 2014) are single operands those rules do not address.</summary>
    private static void ScreenOperandPair(OperandScreen screen, in Operand from, in Operand to, ReplaceKind kind)
    {
        var r = screen.Rules;
        foreach (var operand in (ReadOnlySpan<Operand>)[from, to])
        {
            screen.Characters(operand);
            if (!operand.IsPseudoText) continue;
            foreach (var e in operand.Elements)
            {
                if (e.Kind == TextWordKind.DirectiveLine)
                    screen.Content(e.Start, r.DirectiveLines, "Compiler directive lines shall not be specified within "
                        + "pseudo-text-1, pseudo-text-2, partial-word-1, or partial-word-2",
                        "a compiler directive line is written inside a REPLACING operand");
                else if (e.End - e.Start > screen.MaxTextWordLength)
                    screen.TextWordTooLong(e.Start, e.End - e.Start, "pseudo-text");
            }
        }
        if (kind == ReplaceKind.Whole)
        {
            if (from.IsPseudoText && from.MatchWords.Count == 0)
                screen.Content(from.Start, r.PseudoText1, "Pseudo-text-1 shall contain one or more text-words, at least "
                    + "one of which shall be neither a separator comma nor a separator semicolon",
                    "pseudo-text-1 holds no text-word to match",
                    from.Elements.Count == 0 ? r.PseudoText1Rule1985 : r.Statement == "COPY" ? "§1985:XII.2.3 SR9" : "§1985:XII.3.3 SR7",
                    from.Elements.Count == 0 ? "Pseudo-text-1 must contain one or more text words"
                        : "Pseudo-text-1 must not consist entirely of a separator comma or a separator semicolon");
            return;
        }
        if (from.IsPseudoText && from.MatchWords.Count != 1)
            screen.Content(from.Start, r.PartialWord1, "Partial-word-1 shall consist of one text-word",
                $"partial-word-1 holds {from.MatchWords.Count} text-words");
        if (to.IsPseudoText && to.MatchWords.Count > 1)
            screen.Content(to.Start, r.PartialWord2, "Partial-word-2 shall consist of zero or one text-word",
                $"partial-word-2 holds {to.MatchWords.Count} text-words");
        foreach (var operand in (ReadOnlySpan<Operand>)[from, to])
            if (operand.IsPseudoText && operand.MatchWords.Find(e => e.Kind == TextWordKind.Literal) is { Source: not null } literal)
                screen.Content(literal.Start, r.Literal, "An alphanumeric, boolean, or national literal shall not be "
                    + "specified as partial-word-1 or partial-word-2", $"the literal {literal.Value} is a partial-word");
    }

    /// <summary>Parse the operands of a REPLACING phrase (COPY, §2023:7.2.3.2) or a format-1 REPLACE statement
    /// (§2023:7.2.4.2) into <paramref name="into"/>: one or more <c>[LEADING | TRAILING] operand BY operand</c> pairs, up
    /// to (not including) the separator period, each pair screened by <see cref="ScreenOperandPair"/>.
    /// <paramref name="nonPseudoText"/> is told of each operand that is not <c>==pseudo-text==</c> (COPY: the Annex
    /// E.2 removal gate; REPLACE: COBOL1641), except partial-word-2 of COPY, whose format never had another form
    /// (<see cref="OperandScreen.PartialWord2NotPseudoText"/>); <paramref name="nestedCopy"/> (COPY only) of each COPY word inside
    /// pseudo-text and of a COPY statement that begins where an operand or BY is expected (§2023:7.2.3.3 SR1;
    /// <see cref="BeginsCopyStatement"/>), which is the statement's error and ends the phrase; <paramref name="identifierOperand"/> (COPY only) of each operand that is an identifier
    /// and not a single word, qualified, subscripted, reference-modified or a function-identifier, the 2002 text-1 / text-2
    /// that §2002:7.1.2.2 SR9 calls archaic (a single word satisfies word-1's rule, §2002:7.1.2.2 SR10, and is never told).</summary>
    internal static void ParseReplacingOperands(StatementCursor c, List<Replacement> into, OperandScreen screen,
        Action<int>? nonPseudoText, Action<int>? nestedCopy, Action<int>? identifierOperand = null)
    {
        bool RefusedCopyStatement(in TextWord word, bool afterBy = false)
        {
            if (nestedCopy is null || !BeginsCopyStatement(c, word, afterBy)) return false;
            if (!c.HasError) nestedCopy(word.Start);
            c.MarkError();
            return true;
        }

        bool any = false;
        while (c.TryPeek(out var w) && !w.IsSeparatorPeriod)
        {
            if (RefusedCopyStatement(w)) return;
            // LEADING and TRAILING open the partial-word phrase only where partial-word-1 follows them, and partial-word-1
            // is always pseudo-text (§2023:7.2.3.2); elsewhere each is a word operand like any other COBOL word (§1985:XII.2.3 SR6 "may be any single COBOL word except", the edition with no partial-word phrase).
            ReplaceKind kind = ReplaceKind.Whole;
            if (IsPartialWordKeyword(w) && c.TryPeekAfter(w, out var afterKeyword) && RefusedCopyStatement(afterKeyword)) return;
            bool phrase = OpensPartialWordPhrase(c, w);
            if (phrase)
            {
                kind = w.IsWord("LEADING") ? ReplaceKind.Leading : ReplaceKind.Trailing;
                screen.PartialWord(w);
                c.Advance(w);
            }

            if (ReadOperand(c, screen, nonPseudoText, nestedCopy, identifierOperand, placed: false) is not { } from) return;
            bool more = c.TryPeek(out var by);
            if (more && RefusedCopyStatement(by)) return;
            if (!more || !by.IsWord("BY"))
            {
                c.Error(more ? by.Start : c.Pos, "BY and the replacement operand must follow each REPLACING operand");
                return;
            }
            c.Advance(by);
            if (c.TryPeek(out var second) && RefusedCopyStatement(second, afterBy: true)) return;
            // Only a whole replacement places its operand as text; partial-word-2 replaces characters inside the matched
            // text-word (§2023:7.2.3.4 GR9f, §2023:7.2.4.4 GR8f), so the separators beside its delimiters are not its own.
            bool copyPartialWord = phrase && screen.Rules.Statement == "COPY";
            if (ReadOperand(c, screen, copyPartialWord ? screen.PartialWord2NotPseudoText : nonPseudoText, nestedCopy,
                    copyPartialWord ? null : identifierOperand, placed: kind == ReplaceKind.Whole) is not { } to) return;
            if (!c.IsPastDirective(c.Pos)) ScreenOperandPair(screen, from, to, kind);
            any = true;
            // A replacement operand of COPY that holds the word COPY is refused where it is written (COBOL2451 or COBOL7006, and
            // COBOL0902 where 2023 has no word operand). Placed, it would draw COBOL2574 for the same COPY.
            if (nestedCopy is not null && to.Elements.Exists(e => e.IsWord("COPY"))) continue;
            into.Add(new Replacement(from.MatchWords, to.Written, to.IsPseudoText, kind,
                kind == ReplaceKind.Whole ? IntroducedLiterals(c, to) : null));
        }
        if (!any) c.Error(c.Pos, "the REPLACING phrase names no operands");
    }

    private static bool IsPartialWordKeyword(in TextWord word) => word.IsWord("LEADING") || word.IsWord("TRAILING");

    /// <summary>Whether <paramref name="word"/> opens the partial-word phrase: LEADING or TRAILING with pseudo-text after it.</summary>
    private static bool OpensPartialWordPhrase(StatementCursor c, in TextWord word) =>
        IsPartialWordKeyword(word) && c.TryPeekAfter(word, out var next) && next.Kind == TextWordKind.PseudoTextDelimiter;

    /// <summary>Whether <paramref name="word"/>, met in a REPLACING phrase outside pseudo-text, is a COPY that begins a COPY
    /// statement (§2023:7.2.3.3 SR1 forbids it there) and not the word COPY written as an operand (which §1985:XII.2.3 SR6,
    /// §2002:7.1.2.2 SR10 and §2014:7.2.2.2 SR10 forbid, <see cref="OperandScreen.CopyWord"/>). The general format
    /// decides: COPY is an operand where the words after it are the ones that follow an operand. After the first operand that
    /// is BY. After the second (<paramref name="afterBy"/>) it is the end of the phrase or the next pair, which pseudo-text,
    /// the partial-word phrase or an operand with its BY opens: <c>X BY COPY Y BY Z</c> is two pairs, and
    /// <c>X BY COPY Y</c> holds a COPY statement.</summary>
    private static bool BeginsCopyStatement(StatementCursor c, in TextWord word, bool afterBy)
    {
        if (!word.IsWord("COPY")) return false;
        bool more = c.TryPeekAfter(OperandWords(c, word)[^1], out var next);
        if (more && next.IsWord("BY")) return false;
        if (!afterBy) return true;
        if (!more || next.IsSeparatorPeriod || next.Kind == TextWordKind.PseudoTextDelimiter || OpensPartialWordPhrase(c, next))
            return false;
        return !(c.TryPeekAfter(OperandWords(c, next)[^1], out var by) && by.IsWord("BY"));
    }

    /// <summary>The literals replacement operand <paramref name="to"/> places into the resultant text, each with the
    /// character positions it takes and, for pseudo-text-2, whether it is written in area A (see
    /// <see cref="IntroducedLiteral"/>). Null when it holds none.</summary>
    private static List<IntroducedLiteral>? IntroducedLiterals(StatementCursor c, in Operand to)
    {
        List<IntroducedLiteral>? literals = null;
        foreach (var e in to.Elements)
            if (e.Kind == TextWordKind.Literal)
                (literals ??= []).Add(new IntroducedLiteral(e.Value, CharacterPositions.Count(e.Span),
                    to.IsPseudoText ? FixedFormLine.IsAreaAOffset(c.ProgramTextOffset(e.Start)) : null));
        return literals;
    }

    /// <summary>One REPLACING operand as read from its statement: its text as written (the content of
    /// <c>==pseudo-text==</c> without its delimiters, or the operand's own span) with the origins of the place it was
    /// written at (<see cref="Written"/>), where it starts, whether it is pseudo-text, and its elements as
    /// scanned in the statement, never re-scanned out of context, where the operand's first characters would sit at a line
    /// start (a <c>==&gt;&gt;PAGE==</c> written mid-line is a text-word, not a compiler directive line).</summary>
    internal readonly record struct Operand(MappedText Written, List<TextWord> Elements, int Start, bool IsPseudoText)
    {
        /// <summary>The text-words compared (§2023:7.2.3.4 GR9c / §2023:7.2.4.4 GR8c: no separator comma or semicolon and no
        /// compiler directive line, each is a single space).</summary>
        public List<TextWord> MatchWords => Elements.FindAll(e => !e.IsSpaceForMatching);
    }

    /// <summary>The content of a <c>==pseudo-text==</c> between its delimiters at <paramref name="from"/> and
    /// <paramref name="to"/>. Pseudo-text-1 is compared with separator runs ignored (§2023:7.2.3.4 GR9c.1), and partial-word-1
    /// and partial-word-2 are characters of one text-word (§2023:7.2.3.4 GR9f), so the separators beside their delimiters
    /// go. Pseudo-text-2 is placed, and its separator space is part of what it places
    /// (§1985:XII.2.3 SR4 "zero, one, or more text words" between the delimiters; §1985:XII.2.4 GR10, spaces being
    /// introduced "only between text words where there already exists a space"): the separators beside each of its
    /// delimiters place as one space, so <c>== ==</c> places a space and <c>====</c> nothing.</summary>
    private static MappedText PseudoTextContent(StatementCursor c, int from, int to, bool placed)
    {
        int start = from, end = to;
        while (start < end && CobolSpace.IsSeparator(c.Text[start])) start++;
        while (end > start && CobolSpace.IsSeparator(c.Text[end - 1])) end--;
        if (!placed) return c.Slice(start, end);
        // A debugging line of pseudo-text-2 opens with its carrier, which begins a line of its own: the line end ahead of it is
        // the separator, so no space is placed before it (the resultant line starts at the carrier).
        bool leading = start > from && !TextCarrier.DebugLine.IsAt(c.Text, start), trailing = end < to;
        if (!leading && !trailing) return c.Slice(start, end);
        var w = new OriginWriter();
        if (leading) w.Append(" ".AsSpan(), c.PointAt(from));
        w.AppendMapped(c.Slice(start, end));
        if (trailing && end > start) w.Append(" ".AsSpan(), c.PointAt(end));
        return w.Finish();
    }

    /// <summary>Read one REPLACING operand (see <see cref="Operand"/>): the content of a <c>==pseudo-text==</c>
    /// (bounded by the pseudo-text-delimiter text-words, so an <c>==</c> inside a literal does not end it; each
    /// delimiter's separation checked against §2023:8.3.5 SR6), or, the COBOL-85 / 2002 / 2014 COPY forms (removed by ISO
    /// 2023, Annex E.2 item 1), a literal, or an identifier / word: a word with its OF/IN qualifiers, or a
    /// function-identifier's FUNCTION function-name, and every balanced parenthesized group after it (subscripts,
    /// arguments, a reference modifier). Null (and a syntax error) when no operand is there.</summary>
    private static Operand? ReadOperand(StatementCursor c, OperandScreen screen, Action<int>? nonPseudoText,
        Action<int>? nestedCopy, Action<int>? identifierOperand, bool placed)
    {
        // An operand is read by its position: the general format alternates operand, the keyword BY,
        // operand, so a word BY where an operand stands is that operand, §1985:XII.2.3 SR6: word-1 or word-2 "may be any
        // single COBOL word except" COPY, and BY is a COBOL word.
        bool more = c.TryPeek(out var w);
        if (!more || w.IsSeparatorPeriod)
        {
            c.Error(more ? w.Start : c.Pos, "a REPLACING operand is missing");
            return null;
        }

        if (w.Kind == TextWordKind.PseudoTextDelimiter)
        {
            if (w.Start > 0 && !CobolSpace.IsSeparator(c.Text[w.Start - 1]))
                screen.Delimiter(w.Start, $"the opening == follows '{c.Text[w.Start - 1]}' with no space");
            c.Advance(w);
            var elements = new List<TextWord>();
            int? copy = null;   // the first COPY in the pseudo-text; where no delimiter closes it, that is the fault, and not what it holds
            while (c.TryTake(out var t))
            {
                if (t.Kind == TextWordKind.PseudoTextDelimiter)
                {
                    if (t.End < c.Text.Length && !c.IsPastDirective(t.Start))
                    {
                        char after = c.Text[t.End];
                        if (after is not (',' or ';' or '.') && !CobolSpace.IsSeparator(after))
                            screen.Delimiter(t.Start, $"the closing == is followed by '{after}'");
                        // A comma, semicolon or period is a separator only when a space follows it (§1985:IV.4.2.1 SR2).
                        else if (after is ',' or ';' or '.' && t.End + 1 < c.Text.Length && !CobolSpace.IsSeparator(c.Text[t.End + 1]))
                            screen.Delimiter(t.Start, $"the closing == is followed by '{after}' with no space after it, which makes it no separator");
                    }
                    if (copy is { } nested && !c.IsPastDirective(nested)) nestedCopy?.Invoke(nested);
                    return new Operand(PseudoTextContent(c, w.End, t.Start, placed), elements, w.Start, IsPseudoText: true);
                }
                if (t.IsWord("COPY")) copy ??= t.Start;
                elements.Add(t);
            }
            c.Error(w.Start, "the ==pseudo-text== has no closing delimiter");
            return null;
        }

        bool told = c.IsPastDirective(w.Start);
        if (told) c.MarkError();
        else
        {
            nonPseudoText?.Invoke(w.Start);
            if (w.Kind == TextWordKind.CharacterString) screen.CopyWord(w);
        }
        if (w.Kind == TextWordKind.Literal)
        {
            c.Advance(w);
            return new Operand(c.Slice(w.Start, w.End), [w], w.Start, IsPseudoText: false);
        }
        if (w.Kind != TextWordKind.CharacterString)
        {
            c.Error(w.Start, $"'{w.Value}' is not a REPLACING operand");
            return null;
        }

        // The verbatim span is returned with the text-words it holds: those are compared (GR4: "treated as pseudo-text
        // containing only identifier-1"), and as a replacement it is inserted as written.
        var words = OperandWords(c, w);
        while (c.Pos < words[^1].End && c.TryTake(out _)) { }
        if (!told)
        {
            screen.Identifier(words);
            if (words.Count > 1) identifierOperand?.Invoke(w.Start);
        }
        return new Operand(c.Slice(w.Start, c.Pos), words, w.Start, IsPseudoText: false);
    }

    /// <summary>The text-words of the operand outside pseudo-text that begins at <paramref name="first"/>, not consumed. A
    /// literal is one text-word. identifier-1/2 or word-1/2 is read in the identifier's general format: a data-name with its
    /// OF/IN qualifiers, then "a syntactically correct combination of qualifiers, subscripts, or reference modifiers"
    /// (§1985:IV.4.3.8.5.1, the identifier's format 2), e.g. TBL OF GRP (2) (1:1), or a function-identifier
    /// (its format 1, Amendment 1), FUNCTION function-name with its argument list and a reference modifier
    /// (§1985:IV.4.3.8.3.2), e.g. FUNCTION UPPER-CASE ("ab") (1:1). Every parenthesized group that
    /// follows belongs to the operand: no operand begins with a left parenthesis, so the next operand, BY or the
    /// period ends it. A plain word (including a signed number such as +2) is the degenerate single-text-word case.</summary>
    private static List<TextWord> OperandWords(StatementCursor c, in TextWord first)
    {
        var words = new List<TextWord> { first };
        if (first.Kind != TextWordKind.CharacterString) return words;
        if (first.IsWord("FUNCTION") && c.TryPeekAfter(first, out var name) && name.Kind == TextWordKind.CharacterString && !name.IsWord("BY"))
            words.Add(name);
        else
            while (c.TryPeekAfter(words[^1], out var q) && (q.IsWord("OF") || q.IsWord("IN")))
            {
                words.Add(q);
                if (c.TryPeekAfter(q, out var qualifier) && qualifier.Kind == TextWordKind.CharacterString) words.Add(qualifier);
            }
        while (c.TryPeekAfter(words[^1], out var open) && open.Kind == TextWordKind.Separator && open.Span[0] == '(')
        {
            words.Add(open);
            int depth = 1;
            while (depth > 0 && c.TryReadAfter(words[^1], out var t))
            {
                words.Add(t);
                if (t.Kind != TextWordKind.Separator) continue;
                if (t.Span[0] == '(') depth++;
                else if (t.Span[0] == ')') depth--;
            }
            if (depth != 0) break;   // the text ended inside the group: the statement's own end reports it
        }
        return words;
    }
}
