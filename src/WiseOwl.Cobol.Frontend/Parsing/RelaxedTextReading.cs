// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using Antlr4.Runtime;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;

namespace WiseOwl.Cobol.Frontend.Parsing;

/// <summary>
/// The relaxed rules that are about which tokens a format has (<see cref="RelaxedRules"/>): a form the grammar does not
/// read becomes the form it reads, in the token stream and before any parse, so the grammar holds the standard's formats alone and every
/// reader of the stream and of the tree sees one program. A form is read only where the compilation accepts its rule's breach. Each form is a sequence of tokens no format of
/// any edition has, so a program the standard accepts is read as it stands; each is reported where it is written (COBOL3147).
/// </summary>
internal static class RelaxedTextReading
{
    /// <summary>Rewrite <paramref name="stream"/>, a filled stream no parse has consumed, and report each form to <paramref name="report"/>.</summary>
    internal static void Rewrite(CommonTokenStream stream, EditionInfo edition, Action<ScreenViolation> report)
    {
        var reading = new Reading(edition, report, [.. stream.GetTokens().Where(static t => t.Channel == TokenConstants.DefaultChannel || t.Type == CobolLexer.SEMICOLON)]);
        reading.SeparateListItems();
        reading.Run(stream);
    }

    /// <summary>One reading of one stream: its tokens of the default channel, and what is put between them.</summary>
    private sealed class Reading(EditionInfo edition, Action<ScreenViolation> report, List<IToken> tokens)
    {
        private readonly List<(int Before, IToken Token)> _inserted = [];

        /// <summary>The reserved words read as the program-names of PROGRAM-ID paragraphs: an end marker has such a name only where a program has it, so
        /// END PROGRAM DECLARATIVES is no end marker of a program.</summary>
        private readonly HashSet<string> _reservedNames = new(StringComparer.OrdinalIgnoreCase);

        internal void Run(CommonTokenStream stream)
        {
            for (int i = 0; i < tokens.Count; i++)
                switch (tokens[i].Type)
                {
                    case CobolLexer.LABEL or CobolLexer.DATA: ReadRecordsVerb(i); break;
                    case CobolLexer.COMMA: if (SeparatesOperands(i)) tokens.RemoveAt(i--); break;
                    case CobolLexer.CALL: ReadValuesByReference(i); break;
                    case CobolLexer.ALTERNATE: ReadAlternateKey(i); break;
                    case CobolLexer.IDENTIFICATION when Is(i + 1, CobolLexer.DIVISION): PassToProgramId(i + 2); break;
                    case CobolLexer.PROGRAM_ID when i == 0 || Is(i - 1, CobolLexer.DOT): ReadProgramName(Is(i + 1, CobolLexer.DOT) ? i + 2 : i + 1, isHeader: true); break;
                    case CobolLexer.PROGRAM when Is(i - 1, CobolLexer.END): ReadProgramName(i + 1, isHeader: false); break;
                    case CobolLexer.I_O_CONTROL: _inIoControl = true; break;
                    case CobolLexer.DIVISION: _inIoControl = false; break;
                    case CobolLexer.DOT: if (!_inIoControl && IgnoresPeriod(i)) tokens.RemoveAt(i--); break;
                    case CobolLexer.END_PERFORM: ReadEmptyPerform(i); break;
                }
            VirtualTokens.Insert(stream, _inserted);
        }

        private bool Is(int i, int type) => i >= 0 && i < tokens.Count && tokens[i].Type == type;

        private void Report(RelaxedRule rule, IToken at, string violation) => report(new(at, DiagnosticCatalog.RelaxedSourceForm, violation, rule));

        private void InsertBefore(IToken token, int type, string text) =>
            _inserted.Add((token.TokenIndex, VirtualTokens.At(new CommonToken(token), type, text)));

        private static void Retype(IToken token, int type, string text)
        {
            var writable = (IWritableToken)token;
            writable.Type = type;
            writable.Text = text;
        }

        private void ReadRecordsVerb(int label)
        {
            bool singular = Is(label + 1, CobolLexer.RECORD) && Is(label + 2, CobolLexer.ARE);
            if (!edition.Relaxes(RelaxedRules.LabelRecordAre) || !singular && !(Is(label + 1, CobolLexer.RECORDS) && Is(label + 2, CobolLexer.IS))) return;
            var verb = tokens[label + 2];
            Report(RelaxedRules.LabelRecordAre, verb, $"{tokens[label].Text} {tokens[label + 1].Text} {verb.Text}: the clause is written "
                + $"{tokens[label].Text} RECORD IS or {tokens[label].Text} RECORDS ARE ({(Is(label, CobolLexer.LABEL) ? "§1985:VII.3.6.2" : "§1985:VII.3.5.2")})");
            Retype(verb, singular ? CobolLexer.IS : CobolLexer.ARE, verb.Text);
        }

        private void ReadAlternateKey(int alternate)
        {
            if (!edition.Relaxes(RelaxedRules.AlternateKeyWithoutRecord) || !Is(alternate + 1, CobolLexer.KEY)) return;
            Report(RelaxedRules.AlternateKeyWithoutRecord, tokens[alternate], "ALTERNATE KEY is written without the word RECORD, which the format requires "
                + $"({edition.CiteRule("§1985:IX.2.5.2", "§2023:12.4.5.6.2", y2002: "§2002:12.3.4.5.1", y2014: "§2014:12.4.4.5.1")})");
            InsertBefore(tokens[alternate + 1], CobolLexer.RECORD, "RECORD");
        }

        /// <summary>The comment-entry paragraphs between the division header and the PROGRAM-ID paragraph leave the default channel.</summary>
        private void PassToProgramId(int at)
        {
            if (Is(at, CobolLexer.DOT)) at++;
            if (at >= tokens.Count || !HoldsACommentEntry(at) || !edition.Relaxes(RelaxedRules.ParagraphBeforeProgramId)) return;
            int end = tokens.FindIndex(at, static t => t.Type is CobolLexer.PROGRAM_ID or CobolLexer.DIVISION);
            if (!Is(end, CobolLexer.PROGRAM_ID)) return;
            Report(RelaxedRules.ParagraphBeforeProgramId, tokens[at], $"the {tokens[at].Text} paragraph stands before the PROGRAM-ID paragraph, which is the first "
                + "paragraph of the identification division (§1985:VI.3.2)");
            foreach (var token in tokens[at..end]) ((IWritableToken)token).Channel = TokenConstants.HiddenChannel;
            tokens.RemoveRange(at, end - at);
        }

        /// <summary>Whether the word at <paramref name="at"/> heads a paragraph that is a comment-entry. Where the program also declares the word, it is a name
        /// in the tokens, and it heads the paragraph where a period stands before it.</summary>
        private bool HoldsACommentEntry(int at) => tokens[at].Type is CobolLexer.AUTHOR or CobolLexer.INSTALLATION or CobolLexer.DATE_WRITTEN
                or CobolLexer.DATE_COMPILED or CobolLexer.SECURITY or CobolLexer.REMARKS
            || tokens[at].Type == CobolLexer.IDENTIFIER && Is(at - 1, CobolLexer.DOT)
                && tokens[at].Text.ToUpperInvariant() is "AUTHOR" or "INSTALLATION" or "DATE-WRITTEN" or "DATE-COMPILED" or "SECURITY" or "REMARKS";

        /// <summary>A name is a word. A literal whose characters make a word stands for it; any other gives the program a word made of its letters
        /// and digits, and its characters are the external name, as in the AS phrase. A reserved word is a name here, where only a name can
        /// stand.</summary>
        private void ReadProgramName(int at, bool isHeader)
        {
            if (at >= tokens.Count) return;
            var name = tokens[at];
            if (name.Type == CobolLexer.STRINGLIT && name.Text.Length > 2 && edition.Relaxes(RelaxedRules.ProgramNameLiteral))
            {
                Report(RelaxedRules.ProgramNameLiteral, name, $"the program-name {name.Text} is a literal, and the format has a word there "
                    + $"({edition.CiteRule("§1985:VI.3.3.2", "§2023:11.10.2", y2002: "§2002:11.9.1", y2014: "§2014:11.10.1")})");
                string text = name.Text[1..^1], word = WordOf(text);
                if (isHeader && !text.Equals(word, StringComparison.OrdinalIgnoreCase))
                {
                    InsertBefore(name, CobolLexer.IDENTIFIER, word);
                    InsertBefore(name, CobolLexer.AS, "AS");
                }
                else Retype(name, CobolLexer.IDENTIFIER, word);
            }
            else if (name.Text.Length > 0 && char.IsAsciiLetter(name.Text[0]) && !ParserGrammarFacts.IsNameToken(name.Type)
                     && name.Type is not (CobolLexer.AS or CobolLexer.IS) && edition.Relaxes(RelaxedRules.ProgramNameReservedWord)
                     && (isHeader ? _reservedNames.Add(name.Text) || true : _reservedNames.Contains(name.Text)))
                Retype(name, CobolLexer.IDENTIFIER, name.Text);   // the reserved-word gate reports it, as it does a word the grammar reads as a name
        }

        /// <summary>The word made of <paramref name="text"/>'s letters and digits, with a hyphen for each run of other characters between them.</summary>
        private static string WordOf(string text)
        {
            var word = new System.Text.StringBuilder(text.Length);
            foreach (char c in text)
                if (char.IsAsciiLetterOrDigit(c) || c == '_' && word.Length > 0) word.Append(c);
                else if (word.Length > 0 && word[^1] != '-') word.Append('-');
            string made = word.ToString().TrimEnd('-', '_');
            return made.Any(char.IsAsciiLetter) ? made : "P" + made;
        }

        /// <summary>The comma or semicolon that no space follows, in an argument list or a subscript list, becomes the token that separates two items:
        /// without one <c>MAX(A,-B)</c> has the one argument <c>A - B</c>. The lexer tells those lists from other parentheses. A semicolon anywhere
        /// else has left the default channel in the lexer, and leaves <c>tokens</c> here.</summary>
        internal void SeparateListItems()
        {
            int openLists = 0;
            for (int i = 0; i < tokens.Count; i++)
                switch (tokens[i].Type)
                {
                    case CobolLexer.FNARG_LPAREN or CobolLexer.REF_LPAREN: openLists++; break;
                    case CobolLexer.FNARG_RPAREN or CobolLexer.REF_RPAREN: openLists--; break;
                    case CobolLexer.COMMA or CobolLexer.SEMICOLON when openLists > 0 && IsSeparator(i):
                        Retype(tokens[i], CobolLexer.LIST_SEPARATOR, tokens[i].Text);
                        ((IWritableToken)tokens[i]).Channel = TokenConstants.DefaultChannel;
                        break;
                }
            tokens.RemoveAll(static t => t.Channel != TokenConstants.DefaultChannel);
        }

        /// <summary>The comma at <paramref name="comma"/> outside every list leaves the default channel, as every separator there does.</summary>
        private bool SeparatesOperands(int comma)
        {
            if (!IsSeparator(comma)) return false;
            ((IWritableToken)tokens[comma]).Channel = TokenConstants.HiddenChannel;
            return true;
        }

        /// <summary>Whether the comma or semicolon at <paramref name="separator"/>, which no space follows, is the separator and no decimal comma: an operand ends before
        /// it, and what follows it begins with no digit or no program of the source has a DECIMAL-POINT IS COMMA clause. <see cref="SeparatorRule"/> reports the
        /// missing space, except between two digits, where it takes the comma for a decimal point.</summary>
        private bool IsSeparator(int separator)
        {
            if (!edition.Relaxes(RelaxedRules.SeparatorSpaceAfterComma) || separator == 0 || separator + 1 >= tokens.Count) return false;
            IToken before = tokens[separator - 1], mark = tokens[separator], after = tokens[separator + 1];
            if (!EndsAnOperand(before.Type) || mark.StopIndex + 1 != after.StartIndex) return false;
            if (mark.Type == CobolLexer.SEMICOLON || !char.IsAsciiDigit(after.Text[0])) return true;
            if (_hasDecimalComma ??= tokens.Exists(static t => t.Type == CobolLexer.DECIMAL_POINT)) return false;
            if (char.IsAsciiDigit(before.Text[^1]) && before.StopIndex + 1 == mark.StartIndex)
                Report(RelaxedRules.SeparatorSpaceAfterComma, mark, $"the comma between {before.Text} and {after.Text} has no space after it, "
                    + $"and no DECIMAL-POINT IS COMMA clause makes it a decimal point ({edition.CiteRule("§1985:IV.4.2.1 SR2", "§2023:8.3.5 SR2", y2002: "§2002:8.3.2 SR2", y2014: "§2014:8.3.2 SR2")})");
            return true;
        }

        private bool? _hasDecimalComma;

        private static bool EndsAnOperand(int type) => TokenSpan.IsRightParenthesis(type) || IsLiteral(type)
            || ParserGrammarFacts.IsNameToken(type);

        private static bool IsLiteral(int type) => LiteralTokens.Types.Contains(type)
            || type is CobolLexer.INTEGERLIT or CobolLexer.DECIMALLIT or CobolLexer.SIGNED_INTEGERLIT or CobolLexer.SIGNED_DECIMALLIT;

        /// <summary>The number of tokens the literal at <paramref name="i"/> takes, its sign included, and 0 where no literal is.</summary>
        private int LiteralWidth(int i) =>
            i < tokens.Count && IsLiteral(tokens[i].Type) ? 1
            : (Is(i, CobolLexer.MINUS) || Is(i, CobolLexer.PLUS)) && i + 1 < tokens.Count && IsLiteral(tokens[i + 1].Type) ? 2 : 0;

        /// <summary>The number of tokens the argument at <paramref name="i"/> takes where it references no storage of the program, and 0 where it is anything else: a
        /// literal, a figurative constant, or a function-identifier with its argument list and its reference modifier.</summary>
        private int ValueWidth(int i)
        {
            if (Is(i, CobolLexer.ALL)) return i + 1 < tokens.Count && (IsLiteral(tokens[i + 1].Type) || IsFigurative(tokens[i + 1].Type)) ? 2 : 0;
            if (i < tokens.Count && IsFigurative(tokens[i].Type)) return 1;
            if (!Is(i, CobolLexer.FUNCTION)) return LiteralWidth(i);
            int end = i + 2, depth = 0;
            for (; end < tokens.Count; end++)
                if (TokenSpan.IsLeftParenthesis(tokens[end].Type)) depth++;
                else if (TokenSpan.IsRightParenthesis(tokens[end].Type)) depth--;
                else if (depth == 0) break;
            return end - i;
        }

        private static bool IsFigurative(int type) => type is CobolLexer.ZERO or CobolLexer.ZEROS or CobolLexer.ZEROES or CobolLexer.SPACE or CobolLexer.SPACES
            or CobolLexer.HIGH_VALUE or CobolLexer.HIGH_VALUES or CobolLexer.LOW_VALUE or CobolLexer.LOW_VALUES or CobolLexer.QUOTE_ or CobolLexer.QUOTES;

        /// <summary>BY REFERENCE before a literal, a figurative constant or a function-identifier, in a CALL that names no prototype, is read as BY CONTENT: a value is no storage
        /// of the program. An operand that follows it without a phrase of its own is still BY REFERENCE. The binder reports the value, as it reports one BY CONTENT.</summary>
        private void ReadValuesByReference(int call)
        {
            if (!edition.Relaxes(RelaxedRules.CallArgumentLiteral)) return;
            for (int i = call + 1; i < tokens.Count && !EndsArguments(tokens[i].Type); i++)
            {
                if (tokens[i].Type != CobolLexer.REFERENCE || ValueWidth(i + 1) == 0) continue;
                Retype(tokens[i], CobolLexer.CONTENT, tokens[i].Text);
                for (int width = 1; width > 0; i += width)
                    width = Is(i + 1, CobolLexer.AMPERSAND) || Is(i + 1, CobolLexer.COMMA) ? 1 : ValueWidth(i + 1);
                if (i + 1 < tokens.Count && ParserGrammarFacts.IsNameToken(tokens[i + 1].Type)) InsertBefore(tokens[i + 1], CobolLexer.REFERENCE, "REFERENCE");
            }

            static bool EndsArguments(int type) => type is CobolLexer.DOT or CobolLexer.END_CALL or CobolLexer.AS or CobolLexer.RETURNING
                || ParserGrammarFacts.StatementOpeners.Contains(type);
        }

        /// <summary>Whether the token being read is in the I-O-CONTROL paragraph, whose format prints a period for a group of clauses that may be empty (§2023:12.4.6.2).
        /// The grammar reads every period there, and the pass that counts them reports the one no format of the edition prints (<c>ClosedFormatPass</c>).</summary>
        private bool _inIoControl;

        /// <summary>A second period is taken out of the default channel, so that no format meets it.</summary>
        private bool IgnoresPeriod(int period)
        {
            if (!edition.Relaxes(RelaxedRules.RedundantPeriod) || !Is(period - 1, CobolLexer.DOT) || period >= 2 && HeadsAnEntryWithItsOwnPeriod(period - 2))
                return false;
            Report(RelaxedRules.RedundantPeriod, tokens[period], "this separator period ends no statement and no entry: the one before it has ended it "
                + $"({edition.CiteRule("§1985:IV.4.2.1 SR3", "§2023:8.3.5 SR3", y2002: "§2002:8.3.2 SR3", y2014: "§2014:8.3.2 SR3")})");
            ((IWritableToken)tokens[period]).Channel = TokenConstants.HiddenChannel;
            return true;
        }

        /// <summary>The words whose own period a second period may follow, because the first ends the paragraph header and the second its empty entry.</summary>
        private bool HeadsAnEntryWithItsOwnPeriod(int word) => tokens[word].Type is CobolLexer.SPECIAL_NAMES or CobolLexer.SOURCE_COMPUTER
            or CobolLexer.OBJECT_COMPUTER or CobolLexer.OPTIONS or CobolLexer.REPOSITORY || HoldsACommentEntry(word);

        private void ReadEmptyPerform(int end)
        {
            if (!edition.Relaxes(RelaxedRules.EmptyPerform) || !EndsAnEmptyPerform(end)) return;
            Report(RelaxedRules.EmptyPerform, tokens[end], "this inline PERFORM has no statement, and its format requires one "
                + $"({edition.CiteRule("§1985:VI.6.21.2", "§2023:14.9.28.2", y2002: "§2002:14.8.27.1", y2014: "§2014:14.9.27.1")})");
            InsertBefore(tokens[end], CobolLexer.CONTINUE, tokens[end].Text);   // the text is what a report of another fault finds here: nobody wrote CONTINUE
        }

        /// <summary>Whether the END-PERFORM at <paramref name="end"/> ends an inline PERFORM that holds no statement: no statement begins between the
        /// two, and what follows PERFORM begins the inline format, END-PERFORM itself, a loop phrase, or a count of times. A VARYING phrase with no
        /// UNTIL is a fault of its own.
        /// <c>PERFORM P UNTIL ... END-PERFORM</c>, which names a procedure, is another fault and stays refused.</summary>
        private bool EndsAnEmptyPerform(int end)
        {
            bool varies = false, tests = false;
            for (int i = end - 1; i >= 0; i--)
            {
                varies |= tokens[i].Type == CobolLexer.VARYING;
                tests |= tokens[i].Type == CobolLexer.UNTIL;
                if (tokens[i].Type is CobolLexer.PERFORM or CobolParserCore.PERFORM_INLINE)
                    return (tests || !varies) && (tokens[i + 1].Type is CobolLexer.END_PERFORM or CobolLexer.UNTIL or CobolLexer.VARYING or CobolLexer.WITH or CobolLexer.TEST
                        || i + 2 < end && tokens[i + 2].Type == CobolLexer.TIMES);
                if (tokens[i].Type == CobolLexer.DOT || ParserGrammarFacts.StatementOpeners.Contains(tokens[i].Type)) return false;
            }
            return false;
        }
    }
}
