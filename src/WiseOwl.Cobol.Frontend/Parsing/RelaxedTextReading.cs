// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using Antlr4.Runtime;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;

namespace WiseOwl.Cobol.Frontend.Parsing;

/// <summary>
/// The relaxed rules of a compatibility mode that are about which tokens a format has (<see cref="RelaxedRules"/>): a form the grammar does not
/// read becomes the form it reads, in the token stream and before any parse, so the grammar holds the standard's formats alone and every
/// reader of the stream and of the tree sees one program. Nothing is done without a mode. Each form is a sequence of tokens no format of
/// any edition has, so a program the standard accepts is read as it stands; each is reported where it is written (COBOL3147).
/// </summary>
internal static class RelaxedTextReading
{
    /// <summary>Rewrite <paramref name="stream"/>, a filled stream no parse has consumed, and report each form to <paramref name="report"/>.</summary>
    internal static void Rewrite(CommonTokenStream stream, EditionInfo edition, Action<ScreenViolation> report)
    {
        if (edition.Compatibility == CompatibilityMode.None) return;
        new Reading(edition, report, [.. stream.GetTokens().Where(static t => t.Channel == TokenConstants.DefaultChannel)]).Run(stream);
    }

    /// <summary>One reading of one stream: its tokens of the default channel, and what is put between them.</summary>
    private sealed class Reading(EditionInfo edition, Action<ScreenViolation> report, List<IToken> tokens)
    {
        private readonly List<(int Before, IToken Token)> _inserted = [];

        internal void Run(CommonTokenStream stream)
        {
            for (int i = 0; i < tokens.Count; i++)
                switch (tokens[i].Type)
                {
                    case CobolLexer.LABEL: ReadLabelRecords(i); break;
                    case CobolLexer.ALTERNATE: ReadAlternateKey(i); break;
                    case CobolLexer.PROGRAM_ID: ReadProgramName(Is(i + 1, CobolLexer.DOT) ? i + 2 : i + 1, isHeader: true); break;
                    case CobolLexer.PROGRAM when Is(i - 1, CobolLexer.END): ReadProgramName(i + 1, isHeader: false); break;
                    case CobolLexer.DOT: if (IgnoresPeriod(i)) tokens.RemoveAt(i--); break;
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

        private void ReadLabelRecords(int label)
        {
            bool singular = Is(label + 1, CobolLexer.RECORD) && Is(label + 2, CobolLexer.ARE);
            if (!edition.Relaxes(RelaxedRules.LabelRecordAre) || !singular && !(Is(label + 1, CobolLexer.RECORDS) && Is(label + 2, CobolLexer.IS))) return;
            var verb = tokens[label + 2];
            Report(RelaxedRules.LabelRecordAre, verb, $"LABEL {tokens[label + 1].Text} {verb.Text}: the LABEL RECORDS clause is written "
                + "LABEL RECORD IS or LABEL RECORDS ARE (§1985:VII.3.6.2)");
            Retype(verb, singular ? CobolLexer.IS : CobolLexer.ARE, verb.Text);
        }

        private void ReadAlternateKey(int alternate)
        {
            if (!edition.Relaxes(RelaxedRules.AlternateKeyWithoutRecord) || !Is(alternate + 1, CobolLexer.KEY)) return;
            Report(RelaxedRules.AlternateKeyWithoutRecord, tokens[alternate], "ALTERNATE KEY is written without the word RECORD, which the format requires "
                + $"({edition.CiteRule("§1985:IX.2.6.2", "§2023:12.4.5.6.2", y2002: "§2002:12.3.4.5.1", y2014: "§2014:12.4.4.5.1")})");
            InsertBefore(tokens[alternate + 1], CobolLexer.RECORD, "RECORD");
        }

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
                    + $"({edition.CiteRule("§1985:VI.3.3.2", "§2023:11.8.2", y2002: "§2002:11.7.1", y2014: "§2014:11.8.1")})");
                string text = name.Text[1..^1], word = WordOf(text);
                if (isHeader && !text.Equals(word, StringComparison.OrdinalIgnoreCase))
                {
                    InsertBefore(name, CobolLexer.IDENTIFIER, word);
                    InsertBefore(name, CobolLexer.AS, "AS");
                }
                else Retype(name, CobolLexer.IDENTIFIER, word);
            }
            else if (name.Text.Length > 0 && char.IsAsciiLetter(name.Text[0]) && !ParserGrammarFacts.IsNameToken(name.Type)
                     && name.Type is not (CobolLexer.AS or CobolLexer.IS) && edition.Relaxes(RelaxedRules.ProgramNameReservedWord))
            {
                Report(RelaxedRules.ProgramNameReservedWord, name, $"the program-name {name.Text} is a reserved word, which is no user-defined word "
                    + $"({edition.CiteRule("§1985:IV.4.2.2.1.1", "§2023:8.3.2.1", y2002: "§2002:8.3.1.1", y2014: "§2014:8.3.1.1")})");
                Retype(name, CobolLexer.IDENTIFIER, name.Text);
            }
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

        /// <summary>A second period is taken out of the default channel, so that no format meets it.</summary>
        private bool IgnoresPeriod(int period)
        {
            if (!edition.Relaxes(RelaxedRules.RedundantPeriod) || !Is(period - 1, CobolLexer.DOT) || period >= 2 && HeadsAnEntryWithItsOwnPeriod(tokens[period - 2]))
                return false;
            Report(RelaxedRules.RedundantPeriod, tokens[period], "this separator period ends no statement and no entry: the one before it has ended it "
                + $"({edition.CiteRule("§1985:IV.4.2.1 SR3", "§2023:8.3.5 SR3", y2002: "§2002:8.3.2 SR3", y2014: "§2014:8.3.2 SR3")})");
            ((IWritableToken)tokens[period]).Channel = TokenConstants.HiddenChannel;
            return true;
        }

        /// <summary>The words whose own period a second period may follow, because the first ends the paragraph header and the second its empty entry.</summary>
        private static bool HeadsAnEntryWithItsOwnPeriod(IToken word) => word.Type is CobolLexer.SPECIAL_NAMES or CobolLexer.SOURCE_COMPUTER
            or CobolLexer.OBJECT_COMPUTER or CobolLexer.OPTIONS or CobolLexer.I_O_CONTROL or CobolLexer.REPOSITORY or CobolLexer.AUTHOR
            or CobolLexer.INSTALLATION or CobolLexer.DATE_WRITTEN or CobolLexer.DATE_COMPILED or CobolLexer.SECURITY or CobolLexer.REMARKS;

        private void ReadEmptyPerform(int end)
        {
            if (!edition.Relaxes(RelaxedRules.EmptyPerform) || !EndsAnEmptyPerform(end)) return;
            Report(RelaxedRules.EmptyPerform, tokens[end], "this inline PERFORM has no statement, and its format requires one "
                + $"({edition.CiteRule("§1985:VI.6.20.2", "§2023:14.9.28.2", y2002: "§2002:14.8.26.1", y2014: "§2014:14.9.28.1")})");
            InsertBefore(tokens[end], CobolLexer.CONTINUE, "CONTINUE");
        }

        /// <summary>Whether the END-PERFORM at <paramref name="end"/> ends an inline PERFORM that holds no statement: no statement begins between the
        /// two, and what follows PERFORM begins the inline format, END-PERFORM itself, a loop phrase, or a count of times.
        /// <c>PERFORM P UNTIL ... END-PERFORM</c>, which names a procedure, is another fault and stays refused.</summary>
        private bool EndsAnEmptyPerform(int end)
        {
            for (int i = end - 1; i >= 0; i--)
            {
                if (tokens[i].Type is CobolLexer.PERFORM or CobolParserCore.PERFORM_INLINE)
                    return tokens[i + 1].Type is CobolLexer.END_PERFORM or CobolLexer.UNTIL or CobolLexer.VARYING or CobolLexer.WITH or CobolLexer.TEST
                        || i + 2 < end && tokens[i + 2].Type == CobolLexer.TIMES;
                if (tokens[i].Type == CobolLexer.DOT || ParserGrammarFacts.StatementOpeners.Contains(tokens[i].Type)) return false;
            }
            return false;
        }
    }
}
