// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Diagnostics;
using static WiseOwl.Cobol.Frontend.Preprocessor.ReplacingMatcher;
using static WiseOwl.Cobol.Frontend.Preprocessor.ReplacingOperandReader;
using static WiseOwl.Cobol.Frontend.Preprocessor.StatementCursor;

namespace WiseOwl.Cobol.Frontend.Preprocessor;

/// <summary>The REPLACE statement (§2023:7.2.4), step 3 of text manipulation (§2023:7.2.1): its statements found and
/// parsed in the COPY-expanded text, the states of §2023:7.2.4.4 GR4-GR7, the scope each edition gives them, and the
/// line map of the text it makes (DESIGN-architecture-review §8.3).</summary>
internal static class ReplaceStatementProcessor
{
    /// <summary>
    /// Step 3 of text manipulation (§2023:7.2.1): the REPLACE statements of the conditionally-processed compilation group
    /// are applied in order, over its §2023:7.2.2.5 text-words. A REPLACE statement is recognized wherever the character-
    /// string REPLACE stands as a text-word (§2023:7.2.4.3 SR1 "A REPLACE statement may be specified anywhere in source text
    /// or in library text that a character-string or a separator, other than the closing delimiter of a literal, may
    /// appear" — never only as the first word of a line), parsed in its §2023:7.2.4.2 general format
    /// (format 1 <c>REPLACE [ALSO] operands… .</c>, format 2 <c>REPLACE [LAST] OFF .</c>), and fed to the
    /// <see cref="ReplaceStates"/> machine of §2023:7.2.4.4 GR4–GR7. The text between two REPLACE statements
    /// is replaced by the operands of the statement ACTIVE there (GR8 "begins with the text immediately following the
    /// REPLACE statement"). MAPPED: a REPLACE statement's own text vanishes from the resultant text, the
    /// kept text keeps its origins, and a replacement's lines take the origin of the line its match started on.
    /// <para>A non-pseudo-text operand (kb/Work R39) draws COBOL1641: REPLACE's operands were never literals in any
    /// ISO edition (§2023:7.2.4.2; §2023:7.2.4.3 SR7). <paramref name="edition"/> gates the ALSO and LAST phrases at their introducing edition (constructs row
    /// replace-also-last-2002), a REPLACE that follows no separator period below 2002 (replace-anywhere-2002), and ends a
    /// statement's scope at the edition's own boundary (<see cref="EditionInfo.ReplaceScopeEndsWithSeparatelyCompiledProgram"/>);
    /// the diagnostics are reported only when <paramref name="diagnostics"/> is given (the line-map replay passes none).</para>
    /// <para><paramref name="matched"/>, when given, is told the offset in <paramref name="mapped"/> at which each replacing
    /// action's match begins: the source listing's record of the lines REPLACE changed (DESIGN-listing.md section 4.4).</para>
    /// </summary>
    internal static MappedText ApplyReplaceStatements(MappedText mapped, EditionInfo edition,
        DiagnosticBag? diagnostics = null, IReadOnlyDictionary<string, ReferenceFormatMap>? formats = null,
        Action<int>? matched = null)
    {
        string text = mapped.Text;
        var w = new OriginWriter();
        var states = new ReplaceStates();
        int pos = 0;

        // The scope of a REPLACE statement: the edition's own end — the separately compiled program
        // (§1985:XII.3.4 GR3) before 2002, the compilation group (§2002:7.1.3.3 GR5; §2023:7.2.4.4 GR5) from it. The ends are
        // offsets in the text, so the text between two REPLACE statements is applied in the pieces each scope leaves.
        int[] scopeEnds = edition.ReplaceScopeEndsWithSeparatelyCompiledProgram ? SeparatelyCompiledProgramEnds(text, edition) : [];
        int nextEnd = 0;
        // Step 2b substituted each constant entry's compilation variable before this step runs (§2002:7.1; §2014:7.2;
        // §2023:7.2.1), so the FROM operands are no text-words for these replacing actions to match.
        var substituted = ConstantEntryFromPhrase.SubstitutedOperands(text, edition);

        void ApplyActive(int from, int to)
        {
            for (; nextEnd < scopeEnds.Length && scopeEnds[nextEnd] <= to; nextEnd++)
            {
                if (scopeEnds[nextEnd] > from)
                {
                    w.AppendMapped(ApplyReplacements(mapped.Slice(from, scopeEnds[nextEnd] - from), states.Active,
                        ReplaceResultRule, edition, TextCarrier.DebugLine.HoldsLineAt(text, from), diagnostics, formats, Shifted(matched, from),
                        Within(substituted, from)));
                    from = scopeEnds[nextEnd];
                }
                states.EndScope();
            }
            if (to > from)
                w.AppendMapped(ApplyReplacements(mapped.Slice(from, to - from), states.Active, ReplaceResultRule, edition,
                    TextCarrier.DebugLine.HoldsLineAt(text, from), diagnostics, formats, Shifted(matched, from),
                    Within(substituted, from)));
        }

        while (pos < text.Length)
        {
            int replaceIdx = FindStatementKeyword(text, pos, "REPLACE", edition, glued => diagnostics?.ReportError(
                Editions.Diagnostics.DiagnosticCatalog.TextManipulationStatementSyntax.Code,
                "REPLACE is glued to the character-string before it (no space follows the period, comma or semicolon), "
                + "so it forms no REPLACE statement — " + ReplacePrecedingRule(edition), mapped.LocateAt(glued), default));
            if (replaceIdx < 0)
            {
                ApplyActive(pos, text.Length);
                break;
            }

            ApplyActive(pos, replaceIdx);

            // The statement is parsed over text-words (§2023:7.2.4.2 general format) through its separator period — a
            // period INSIDE pseudo-text is a text-word of the operand, never the statement's end.
            var statement = new StatementCursor(mapped, replaceIdx + "REPLACE".Length, diagnostics, "REPLACE",
                edition.Cite("§1985:XII.3.2", "§2023:7.2.4.2", y2002: "§2002:7.1.3.1", y2014: "§2014:7.2.3.1"), formats, edition);
            // §2023:7.2.4.3 SR2: "A REPLACE statement shall be preceded by a space except when it is the first statement in
            // a compilation group" — REPLACE directly after a parenthesis, a colon, a literal or a pseudo-text delimiter.
            if (replaceIdx > 0 && !CobolSpace.IsSeparator(text[replaceIdx - 1]))
                statement.Error(replaceIdx, $"REPLACE is not preceded by a space (it follows '{text[replaceIdx - 1]}') — "
                    + ReplacePrecedingRule(edition));

            // §1985:XII.3.3 SR1: "It must be preceded by a separator period except when it is the first statement in a
            // separately compiled program" — the rule §2002:7.1.3.2 SR1 relaxed (the constructs row replace-anywhere-2002).
            if (diagnostics is not null && !ConstructRegistry.IsAvailable(edition, Constructs.ReplaceAnywhere2002)
                && !FollowsSeparatorPeriod(text, pos, replaceIdx, edition))
                ConstructRegistry.Check(edition, new BagSink(diagnostics, mapped.LocateAt(replaceIdx)),
                    Constructs.ReplaceAnywhere2002, "REPLACE does not follow a separator period — §1985:XII.3.3 SR1: "
                    + "\"It must be preceded by a separator period except when it is the first statement in a separately "
                    + "compiled program\"");

            void Gate(in TextWord phrase)
            {
                if (diagnostics is not null)
                    ConstructRegistry.Check(edition, new BagSink(diagnostics, mapped.LocateAt(phrase.Start)),
                        Constructs.ReplaceAlsoLast2002, $"REPLACE {phrase.Value.ToUpperInvariant()}");
            }

            statement.TryPeek(out var first);
            if (first.IsWord("LAST") || first.IsWord("OFF"))
            {
                // Format 2 (off): REPLACE [LAST] OFF.
                bool last = first.IsWord("LAST");
                if (last)
                {
                    Gate(first);
                    statement.Advance(first);
                }
                if (statement.TryPeek(out var off) && off.IsWord("OFF")) statement.Advance(off);
                else statement.Error(statement.Pos, "REPLACE LAST is followed by OFF");
                if (!statement.HasError) states.Off(last);
            }
            else
            {
                // Format 1 (replacing): REPLACE [ALSO] operands… .
                bool also = first.IsWord("ALSO");
                if (also)
                {
                    Gate(first);
                    statement.Advance(first);
                }
                var operands = new List<Replacement>();
                ParseReplacingOperands(statement, operands, new OperandScreen(ReplaceOperandRules, diagnostics, mapped, edition),
                    nestedCopy: null,
                    nonPseudoText: p =>
                {
                    if (statement.HasError || diagnostics is null) return;   // one report per REPLACE statement
                    statement.MarkError();
                    diagnostics.ReportError(
                        Editions.Diagnostics.DiagnosticCatalog.ReplaceOperandNotPseudoText.Code,
                        "a REPLACE statement operand is not pseudo-text — REPLACE admits "
                        + edition.Cite("==pseudo-text== operands only, in every ISO edition (§1985:XII.3.2: "
                                + "{ ==pseudo-text-1== BY ==pseudo-text-2== }). Write ==operand== (empty ==== deletes)",
                            "==pseudo-text== (and ==partial-word== under LEADING/TRAILING) operands only, in every ISO edition "
                                + "(§2023:7.2.4.2; §2023:7.2.4.3 SR7 bars literals as partial-words). Write ==operand== "
                                + "(empty ==== deletes)",
                            y2002: "==pseudo-text== (and ==partial-word== under LEADING/TRAILING) operands only, in every ISO edition "
                                + "(§2002:7.1.3.1; §2002:7.1.3.2 SR7 bars literals as partial-words). Write ==operand== "
                                + "(empty ==== deletes)",
                            y2014: "==pseudo-text== (and ==partial-word== under LEADING/TRAILING) operands only, in every ISO edition "
                                + "(§2014:7.2.3.1; §2014:7.2.3.2 SR7 bars literals as partial-words). Write ==operand== "
                                + "(empty ==== deletes)"),
                        mapped.LocateAt(p), default);
                });
                states.Replacing(operands, also);
            }
            statement.ExpectSeparatorPeriod();
            pos = statement.Pos;
        }

        return w.Finish();
    }

    /// <summary>The states of the REPLACE statements met so far (§2023:7.2.4.4 GR4): the ACTIVE statement's operands (null
    /// when none is active) and the last-in first-out queue of INACTIVE ones; a canceled statement is simply gone.
    /// A single flat operand list would be cleared by every REPLACE, and ALSO / LAST could not be
    /// represented.</summary>
    private sealed class ReplaceStates
    {
        private readonly Stack<IReadOnlyList<Replacement>> _inactive = new();
        private IReadOnlyList<Replacement>? _active;

        /// <summary>The operands of the active REPLACE statement, in the order they are compared; empty when none is
        /// active.</summary>
        public IReadOnlyList<Replacement> Active => _active ?? [];

        /// <summary>A format 1 REPLACE statement, <paramref name="also"/> when it has the ALSO phrase.</summary>
        public void Replacing(IReadOnlyList<Replacement> operands, bool also)
        {
            if (_active is not null && also)
            {
                // GR7 a): "1. the active REPLACE statement is made inactive and is pushed into the queue of inactive
                // REPLACE statements. 2. The current REPLACE statement is expanded into a single REPLACE statement …
                // having as its operands all the operands of the current statement followed by the operands of the most
                // recent statement pushed into the queue of inactive REPLACE statements."
                _inactive.Push(_active);
                _active = [.. operands, .. _active];
                return;
            }
            // GR6 a): with none active it "is placed in the active state … The ALSO phrase, if specified, has no
            // effect"; GR7 b): without ALSO it "cancels the active REPLACE statement and cancels any REPLACE statements
            // in the queue of inactive REPLACE statements. Then the current REPLACE statement is placed in the active
            // state."
            _inactive.Clear();
            _active = operands;
        }

        /// <summary>The end of the scope every statement met so far is in effect to (§1985:XII.3.4 GR3 "the end of the
        /// separately compiled program"; §2002:7.1.3.3 GR5 and §2023:7.2.4.4 GR5 "the end of the compilation group"): the
        /// active statement and the queue of inactive ones are all gone.</summary>
        public void EndScope()
        {
            _active = null;
            _inactive.Clear();
        }

        /// <summary>A format 2 REPLACE statement, <paramref name="last"/> when it has the LAST phrase.</summary>
        public void Off(bool last)
        {
            // GR6 b): with none active "A format 2 REPLACE statement has no effect." GR7 c): LAST "cancels the active
            // REPLACE statement and pops the last statement that was pushed into the queue of inactive REPLACE
            // statements, if any. The popped statement, if any, is placed in the active state." GR7 d): without LAST it
            // "cancels the active REPLACE statement and cancels all REPLACE statements in the queue".
            if (_active is null) return;
            _active = last && _inactive.TryPop(out var popped) ? popped : null;
            if (!last) _inactive.Clear();
        }
    }

    /// <summary>Whether the REPLACE keyword at <paramref name="replaceIdx"/> of the COPY-expanded text is the first text of
    /// that text or follows a separator period (§1985:XII.3.3 SR1). The question is asked of the RESULTANT text's
    /// text-words, whatever file each came from: a COPY statement and its separator period are not part of
    /// it, so a REPLACE that begins library text follows what preceded the COPY statement (<c>DISPLAY "X" COPY LIBR.</c>
    /// puts it after <c>"X"</c>), and a comment, a comment-entry carrier or a debugging line's carrier is a space to the
    /// scan (<see cref="TextWordScanner.TryNext"/>), never the text before it. <paramref name="from"/> is where the text
    /// between statements begins: the start of the text, or just past the previous REPLACE statement, which ends with its
    /// separator period — so no text-word between the two is a REPLACE that follows one.</summary>
    private static bool FollowsSeparatorPeriod(string text, int from, int replaceIdx, EditionInfo edition)
    {
        bool any = false;
        TextWord last = default;
        for (int p = from; TextWordScanner.TryNext(text, ref p, out var word, edition.HasCompilerDirectives) && word.Start < replaceIdx;)
            if (!word.IsSpaceForMatching) (any, last) = (true, word);
        return !any || last.IsSeparatorPeriod;
    }

    /// <summary>The offsets just past each <c>END PROGRAM name.</c> header that ends a SEPARATELY COMPILED program — one
    /// not contained in another — read as text-words, so pseudo-text and literals are never
    /// mistaken for a header. A program begins at its PROGRAM-ID paragraph and the header closes the innermost one open.</summary>
    private static int[] SeparatelyCompiledProgramEnds(string text, EditionInfo edition)
    {
        var ends = new List<int>();
        var words = TextWordScanner.Scan(text, edition.HasCompilerDirectives);
        int open = 0;
        for (int i = 0; i < words.Count; i++)
        {
            var word = words[i];
            if (word.Kind == TextWordKind.PseudoTextDelimiter)
            {
                while (++i < words.Count && words[i].Kind != TextWordKind.PseudoTextDelimiter) { }
            }
            else if (word.Kind == TextWordKind.CharacterString && word.IsWord("PROGRAM-ID") && i + 1 < words.Count
                && words[i + 1].IsSeparatorPeriod)
                open++;
            else if (word.Kind == TextWordKind.CharacterString && word.IsWord("END") && i + 3 < words.Count
                && words[i + 1].IsWord("PROGRAM") && words[i + 3].IsSeparatorPeriod)
            {
                if (open > 0) open--;
                if (open == 0) ends.Add(words[i + 3].End);
                i += 3;
            }
        }
        return [.. ends];
    }

    /// <summary>A match observer for a slice that begins at <paramref name="from"/> of the text <paramref name="matched"/>
    /// observes: the slice's offsets shifted to that text's. Null when there is no observer (no listing).</summary>
    private static Action<int>? Shifted(Action<int>? matched, int from) => matched is null ? null : at => matched(from + at);

    /// <summary>The substituted FROM operands (<see cref="ConstantEntryFromPhrase.SubstitutedOperands"/>) of a slice that
    /// begins at <paramref name="from"/>, asked by the slice's own offsets. Null when the text holds none.</summary>
    private static Func<int, bool>? Within(IReadOnlySet<int> substituted, int from) =>
        substituted.Count == 0 ? null : at => substituted.Contains(from + at);

    /// <summary>Where each line of <paramref name="text"/> lands in the text <see cref="ApplyReplaceStatements"/>
    /// makes of it: element <c>i</c> is the 0-based RESULTANT line holding input line <c>i</c>. A
    /// kept line maps to itself shifted by the lines REPLACE removed above it; a line REPLACE removed (a REPLACE
    /// statement's own) or joined into a replacement maps to the resultant line where that text now starts — the
    /// replacement's first line, which takes the origin of the line its match started on. The identity when the
    /// text holds no REPLACE statement. The same pass run over line-index origins, without diagnostics, so it can
    /// never disagree with the real one.</summary>
    internal static int[] ReplaceLineMap(string text, EditionInfo edition)
    {
        var inputOrigins = MappedText.Identity(text, "").Lines;   // origin Line = 1-based input line
        var map = new int[inputOrigins.Length];
        if (FindStatementKeyword(text, 0, "REPLACE", edition) < 0)
        {
            for (int i = 0; i < map.Length; i++) map[i] = i;
            return map;
        }
        var resultant = ApplyReplaceStatements(new MappedText(text, inputOrigins), edition).Lines;
        int j = 0;
        for (int i = 0; i < map.Length; i++)
        {
            while (j + 1 < resultant.Length && resultant[j + 1].Origin.Line - 1 <= i) j++;
            map[i] = j;
        }
        return map;
    }

    /// <summary>The rule that says where a REPLACE statement may stand, with its words, in the edition in force: §2023:7.2.4.3 SR2
    /// ("preceded by a space") from COBOL-2002, §1985:XII.3.3 SR1 ("preceded by a separator period") at COBOL-85.</summary>
    private static string ReplacePrecedingRule(EditionInfo edition) => edition.Cite(
        "§1985:XII.3.3 SR1: \"It must be preceded by a separator period except when it is the first statement in a separately "
        + "compiled program\"",
        "§2023:7.2.4.3 SR2: " + ReplacePrecedingWords, y2002: "§2002:7.1.3.2 SR2: " + ReplacePrecedingWords,
        y2014: "§2014:7.2.3.2 SR2: " + ReplacePrecedingWords);

    /// <summary>§2023:7.2.4.3 SR2's words, which §2002:7.1.3.2 SR2 and §2014:7.2.3.2 SR2 print the same.</summary>
    private const string ReplacePrecedingWords =
        "\"A REPLACE statement shall be preceded by a space except when it is the first statement in a compilation group\"";
}
