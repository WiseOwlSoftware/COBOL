// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Runtime;
using static WiseOwl.Cobol.Frontend.Preprocessor.ReplacingMatcher;

namespace WiseOwl.Cobol.Frontend.Preprocessor;

/// <summary>A cursor over the text-words of one COPY or REPLACE statement: the parser of their general formats
/// (§2023:7.2.3.2 / §2023:7.2.4.2) reads through it. Separator commas and semicolons "may be used anywhere the separator
/// space is used" (§2023:8.3.5 SR2), so <see cref="TryPeek"/> steps over them. Only a statement's first syntax error is
/// reported; recovery (<see cref="ExpectSeparatorPeriod"/>) skips to the statement's separator period.
/// <para>A literal that its line ends inside is reported where it is consumed. The text-word scanner makes
/// an open literal run to the end of its line, as the lexer does. A literal may stay open at a line's end only where a
/// continuation line continues it (ISO §2023:6.3.5 SR1, §2023:6.4.2), and the reference-format stage has joined every
/// such literal, so a COPY or REPLACE statement holding an open one has lost the rest of its line. Every text-word the
/// statement consumes passes <see cref="Advance"/> or <see cref="TryTake"/>, so the literal is reported there, once, with
/// the code and the words the lexer's own screen uses (COBOL5563, <c>LiteralScreen.ReportUnterminated</c>), and it is the
/// statement's first error: nothing else is reported for the text it swallowed.</para>
/// <para>The same place asks the rest of the literal's rules: the statement leaves the text before the lexer reads it, so the
/// literals of its operands and of its pseudo-text are judged here (<see cref="InitialTextLiterals"/>), the separators beside them
/// at every edition, for §1985:IV.4.2.1 SR5 names the pseudo-text delimiters among them.</para>
/// <para>For the same reason the source listing learns from here what each word of the statement was read as: with
/// <paramref name="recordsWords"/> every word consumed is one of <see cref="Words"/>.</para></summary>
/// <param name="mapped">The text that holds the statement.</param>
/// <param name="pos">The position just past the statement's keyword.</param>
/// <param name="diagnostics">Where the statement's errors are reported; null reports none.</param>
/// <param name="statement">The statement's keyword, COPY or REPLACE.</param>
/// <param name="clause">The clause that prints the statement's general format.</param>
/// <param name="formats">The reference format of each file.</param>
/// <param name="edition">The edition in force.</param>
/// <param name="recordsWords">Whether a listing asks for <see cref="Words"/>.</param>
internal sealed class StatementCursor(MappedText mapped, int pos, DiagnosticBag? diagnostics, string statement,
    string clause, IReadOnlyDictionary<string, ReferenceFormatMap>? formats, EditionInfo edition, bool recordsWords = false)
{
    /// <summary>
    /// Find the next COPY or REPLACE statement (<paramref name="keyword"/>) from <paramref name="startPos"/> (a
    /// position between statements): the next text-word that is that character-string (§2023:7.2.2.3 "A character-string is
    /// either a text-word or the word 'COPY'"). Both statements may appear anywhere a character-string may (§2023:7.2.3.3 SR1
    /// / §2023:7.2.4.3 SR1), after a level number (77 COPY K1W03.), after a data-name (01 TST-TEST COPY K101A.), inside a
    /// statement (ADD COPY K1P01. TO …), after another statement on the same line (DISPLAY X. REPLACE …), and because
    /// the search walks <see cref="TextWordScanner"/> words it can never match inside a literal, a comment, a compiler
    /// directive line, or a longer word (COPYSECT-1, REPLACE-FLAG).
    /// <para>A keyword glued behind a period, comma or semicolon (<c>PIC X.COPY BK.</c>) is not a text-word at all,
    /// those characters separate only when a space follows (§2023:8.3.5 SR2 and SR3), so it is not a statement; it is the
    /// SR2 mistake ("shall be preceded by a space"), and <paramref name="onGlued"/> is told where it is so the caller
    /// can name the rule instead of leaving the downstream parser to trip over the word.</para>
    /// </summary>
    internal static int FindStatementKeyword(string text, int startPos, string keyword, EditionInfo edition, Action<int>? onGlued = null)
    {
        int pos = startPos;
        while (TextWordScanner.TryNext(text, ref pos, out var word, edition.HasCompilerDirectives))
        {
            if (word.IsWord(keyword)) return word.Start;
            if (onGlued is not null && word.Kind == TextWordKind.CharacterString && word.Span.Length > keyword.Length
                && CobolKeywords.EndsWith(word.Span, keyword)
                && word.Span[^(keyword.Length + 1)] is '.' or ',' or ';')
                onGlued(word.End - keyword.Length);
        }
        return -1;
    }

    /// <summary>The COPY or REPLACE statement that <paramref name="text"/> ends inside (its keyword and its position)
    /// or null when every statement the text starts is finished. A statement ends at its separator period (§2023:7.2.3.4 GR6,
    /// the REPLACE general formats of §2023:7.2.4.2 both end with their period), and a period inside pseudo-text is a text-word of the operand and ends nothing, so
    /// the walk is the statements' own: the same <see cref="TextWordScanner"/> words, a statement opened by the keyword
    /// <see cref="FindStatementKeyword"/> finds, the pseudo-text delimiters toggling. The text-manipulation driver asks it of the
    /// text before each compiler directive line (§2023:7.3.3 SR8b): "within a source text manipulation statement", so the question has one answer for COPY and REPLACE alike. <c>InPseudoText</c> says the text ends
    /// between a pair of pseudo-text delimiters: the place §2023:7.2.3.3 SR10 / §2023:7.2.4.3 SR10 bar a directive line from appearing.</summary>
    internal static (string Keyword, int Start, bool InPseudoText)? OpenStatementAt(string text, EditionInfo edition)
    {
        int pos = 0;
        string? keyword = null;
        int start = -1;
        bool inPseudoText = false;
        while (TextWordScanner.TryNext(text, ref pos, out var word, edition.HasCompilerDirectives))
        {
            if (keyword is null)
            {
                if (word.IsWord("COPY")) (keyword, start) = ("COPY", word.Start);
                else if (word.IsWord("REPLACE")) (keyword, start) = ("REPLACE", word.Start);
            }
            else if (word.Kind == TextWordKind.PseudoTextDelimiter) inPseudoText = !inPseudoText;
            else if (!inPseudoText && word.IsSeparatorPeriod) keyword = null;
        }
        return keyword is null ? null : (keyword, start, inPseudoText);
    }

        public string Text { get; } = mapped.Text;

        /// <summary>Each word the statement consumed and what it was read as, in the order written, its keyword first; null when
        /// no listing asks.</summary>
        public List<StatementWord>? Words { get; } = recordsWords
            ? [new StatementWord(pos - statement.Length, pos, KeywordClass(statement, edition))] : null;

        /// <summary>The position just past the last text-word consumed.</summary>
        public int Pos { get; private set; } = pos;

        /// <summary>True once the statement has drawn an error (reported here or by the caller).</summary>
        public bool HasError { get; private set; }

        /// <summary>The next text-word, not consumed, stepping over separator commas and semicolons and compiler
        /// directive lines (<see cref="TextWord.IsSpaceForMatching"/>, each stands where a separator space may).</summary>
        public bool TryPeek(out TextWord word) => PeekFrom(Pos, out word);

        /// <summary>The text-word after <paramref name="word"/> (one <see cref="TryPeek"/> returned), not consumed, stepping
        /// over what <see cref="TryPeek"/> steps over.</summary>
        public bool TryPeekAfter(in TextWord word, out TextWord next) => PeekFrom(word.End, out next);

        /// <summary>The text-word of any kind after <paramref name="word"/>, not consumed.</summary>
        public bool TryReadAfter(in TextWord word, out TextWord next)
        {
            int p = word.End;
            return TextWordScanner.TryNext(Text, ref p, out next, edition.HasCompilerDirectives);
        }

        private bool PeekFrom(int p, out TextWord word)
        {
            while (TextWordScanner.TryNext(Text, ref p, out word, edition.HasCompilerDirectives))
                if (!word.IsSpaceForMatching) return true;
            return false;
        }

        /// <summary>The next text-word of any kind, consumed: how a pseudo-text body is read.</summary>
        public bool TryTake(out TextWord word)
        {
            int p = Pos;
            if (!TextWordScanner.TryNext(Text, ref p, out word, edition.HasCompilerDirectives)) return false;
            Pos = p;
            Record(word, SourceTextClass.PseudoText);
            ScreenLiteral(word, pseudoText: true);
            return true;
        }

        /// <summary>Consume <paramref name="word"/>, which <see cref="TryPeek"/> returned: a word of the statement's general format,
        /// or, when <paramref name="readAs"/> says so, a name or an operator the format holds there.</summary>
        public void Advance(in TextWord word, SourceTextClass? readAs = null)
        {
            // The separator commas and semicolons TryPeek stepped over are read too.
            for (int p = Pos; Words is not null && TextWordScanner.TryNext(Text, ref p, out var passed, edition.HasCompilerDirectives)
                && passed.Start < word.Start;)
                Record(passed, readAs);
            Pos = word.End;
            Record(word, readAs);
            ScreenLiteral(word, pseudoText: false);
        }

        /// <summary>Record <paramref name="word"/> as read: a character-string as <paramref name="readAs"/>, or without it as a word of
        /// the general format; a literal and a separator as what each is. A compiler directive line is a line of its own kind, and
        /// the words skipped after an error were read as nothing.</summary>
        private void Record(in TextWord word, SourceTextClass? readAs)
        {
            if (Words is null || HasError || word.Kind == TextWordKind.DirectiveLine) return;
            Words.Add(new StatementWord(word.Start, word.End, word.Kind switch
            {
                TextWordKind.CharacterString => readAs ?? KeywordClass(word.Value, edition),
                TextWordKind.Literal => CobolNames.UpperFold(TextWordScanner.DecomposeLiteral(word.Value).Prefix) switch
                {
                    "N" or "NX" => SourceTextClass.NationalLiteral,
                    "B" or "BX" => SourceTextClass.BooleanLiteral,
                    _ => SourceTextClass.AlphanumericLiteral,
                },
                _ => SourceTextClass.Separator,
            }));
        }

        /// <summary>The class of a keyword of the two general formats: reserved at the edition in force, or else a word the format
        /// recognizes by its spelling.</summary>
        private static SourceTextClass KeywordClass(string word, EditionInfo edition) =>
            ReservedWordSet.Default.RejectsAt(CobolNames.UpperFold(word), edition.Year)
                ? SourceTextClass.ReservedWord : SourceTextClass.ContextWord;

        private void ScreenLiteral(in TextWord word, bool pseudoText)
        {
            if (HasError || word.Kind != TextWordKind.Literal) return;
            foreach (var v in InitialTextLiterals.OfStatement(word, edition, pseudoText))
            {
                diagnostics?.Report(v.Code, v.Severity, v.Message, mapped.LocateAt(v.At), default, v.Flag);
                HasError |= v.Code == Editions.Diagnostics.DiagnosticCatalog.LiteralUnterminated.Code;
            }
        }

        /// <summary>Report a syntax error (the statement's first only).</summary>
        public void Error(int at, string message)
        {
            if (HasError) return;
            HasError = true;
            diagnostics?.ReportError(Editions.Diagnostics.DiagnosticCatalog.TextManipulationStatementSyntax.Code,
                $"{statement} statement: {message} ({clause})", mapped.LocateAt(Math.Min(at, Math.Max(0, Text.Length - 1))),
                default);
        }

        /// <summary>The 0-based offset into the program-text area of the character text position <paramref name="at"/> was
        /// written at, tabs expanded (<see cref="ReplacingMatcher.ProgramTextOffsetAt"/>).</summary>
        public int ProgramTextOffset(int at) => ProgramTextOffsetAt(formats, mapped.LocateAt(at));

        /// <summary>The statement's text from <paramref name="from"/> up to <paramref name="to"/>, with the origins of the
        /// place it was written at.</summary>
        public MappedText Slice(int from, int to) => mapped.Slice(from, to - from);

        /// <summary>The origin of the place text position <paramref name="at"/> was written at, for text the caller writes in
        /// its stead (<see cref="MappedText.PointAt"/>).</summary>
        public LineOrigin PointAt(int at) => mapped.PointAt(at);

        /// <summary>Record that the caller reported an error of its own, so no syntax error follows it.</summary>
        public void MarkError() => HasError = true;

        /// <summary>Consume the terminating separator period; anything else there is an error, recovered by
        /// skipping to the next separator period (or the end of the text).</summary>
        public void ExpectSeparatorPeriod()
        {
            if (TryPeek(out var w) && w.IsSeparatorPeriod) { Advance(w); return; }
            if (TryPeek(out w))
                Error(w.Start, $"'{w.Value}' is out of place — the general format allows no more phrases here, "
                    + "and the statement ends with a separator period");
            else
                Error(Pos, "the statement has no terminating separator period");
            while (TryTake(out w))
                if (w.IsSeparatorPeriod) return;
        }
    }

/// <summary>One word of a COPY or REPLACE statement as the statement's parse read it.</summary>
/// <param name="Start">Its first character's position in the text the statement was read from.</param>
/// <param name="End">The position just past its last character.</param>
/// <param name="Class">What it was read as.</param>
internal readonly record struct StatementWord(int Start, int End, SourceTextClass Class);
