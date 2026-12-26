// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

using WiseOwl.Cobol.Editions.Diagnostics;
namespace WiseOwl.Cobol.Editions;

/// <summary>
/// THE roster of ISO §2023:7.3 compiler directives, keyed by the compiler-directive word that heads the line —
/// DERIVED from <see cref="ConstructRegistry.Entries"/>, never hand-written.
///
/// <para>ISO/IEC 1989:2023 §2023:7.3.2 gives one general format for every directive — <c>&gt;&gt;compiler-instruction</c>
/// — and §2023:7.3.3 SR6 says compiler-instruction opens with a compiler-directive word (§2023:8.12). So "which word may
/// head a <c>&gt;&gt;</c> line" and "from which edition" is ONE fact per directive, and it belongs in ONE table.
/// It does not live in several places at once (a flat <c>KnownIgnoredDirectives</c> set with no edition
/// column would silently accept words at <c>--std 85</c>, where COBOL has no compiler directives at all, and
/// hand-rolled <c>if (dialectLevel &lt; 2002)</c> tests would carry bespoke diagnostic codes): every row is gated
/// through <see cref="ConstructRegistry.Check"/>, so the whole §2023:E.2 item 5 family is gated alike.</para>
///
/// <para>Now a directive is ONE <c>tests/version-matrix/constructs/</c> row carrying
/// <c>directiveWords</c> plus a regen: the word becomes recognized, its introducing edition becomes enforced by
/// the one COBOL0900 producer, and the version matrix compiles its <c>source</c> at all four editions
/// automatically. <c>CompilerDirectiveCatalogDriftTests</c> keeps the roster honest against §2023:7.3 itself.</para>
/// </summary>
public static class CompilerDirectiveCatalog
{
    private static readonly Lazy<IReadOnlyDictionary<string, ConstructDialectStatus>> Map = new(() =>
    {
        var map = new Dictionary<string, ConstructDialectStatus>(CobolKeywords.Comparer);
        foreach (var e in ConstructRegistry.Entries)
            foreach (string w in e.DirectiveWords)
                if (!map.TryAdd(w, e))
                    throw new InvalidOperationException(
                        $"the construct catalogue: directive word '{w}' is claimed by both '{map[w].Id}' and '{e.Id}' — "
                        + "one word, one row (ISO §2023:7.3.3 SR6: a compiler-instruction opens with ONE "
                        + "compiler-directive word)");
        return map;
    });

    /// <summary>Every compiler-directive word the compiler recognizes, upper-case, ordered.</summary>
    public static IEnumerable<string> Words => Map.Value.Keys.Order(StringComparer.Ordinal);

    /// <summary>The registry row gating <paramref name="word"/>, or <see langword="null"/> when the word heads no
    /// recognized directive (<c>&gt;&gt;IFF</c>), which the conditional-compilation stage refuses by name.</summary>
    public static ConstructDialectStatus? Find(string word) => Map.Value.GetValueOrDefault(word);

    /// <summary>True when <paramref name="word"/> heads a recognized ISO §2023:7.3 compiler directive.</summary>
    public static bool IsDirective(string word) => Map.Value.ContainsKey(word);

    /// <summary>True when <paramref name="word"/> heads a compiler directive <paramref name="edition"/> has: introduced at or before
    /// it and not removed by it.</summary>
    public static bool IsInForce(string word, EditionInfo edition) =>
        Find(word) is { } row && row.Window.IsInForceAt(edition.Year);

    /// <summary>
    /// The ONE edition gate for a compiler-directive line (§2023:7.3.3 SR6 + §2023:7.3.2): reject <paramref name="word"/>
    /// below its introducing edition and after its removing one, through
    /// <see cref="ConstructRegistry.Check"/> — COBOL0900 for the introduction edge (error on both severity
    /// axes: no conforming source of the older edition can contain the line), COBOL0902 for a removal,
    /// COBOL0903 for an obsolete use. A no-op for an unrecognized word and for every edition at which the
    /// directive is available.
    /// </summary>
    public static void Check(string word, EditionInfo edition, IDiagnosticSink sink)
    {
        if (Map.Value.GetValueOrDefault(word) is { } row)
            ConstructRegistry.Check(edition, sink, row.Id, row.Display);
    }

    /// <summary>
    /// THE operand check for a compiler-directive line: §2023:7.3.3 SR6 composes compiler-instruction
    /// "as specified in the syntax of each directive", and for the ten directives whose syntax is a closed word
    /// set that specification is DATA on the row — <see cref="ConstructDialectStatus.DirectiveOperand"/>. One
    /// producer, <c>COBOL1911</c>, for the whole family: a directive line that violates its
    /// own printed general format is refused by the one rule, not accepted in silence or refused by a stage with a code
    /// of its own.
    ///
    /// <para>A no-op when the word heads no recognized directive (the parser names it), when a downstream stage
    /// owns the operand (<see cref="DirectiveOperandForm.Stage"/>), and — deliberately — when the directive is not
    /// available at <paramref name="edition"/>: <see cref="Check"/> has already said the line may not appear at
    /// all, and a second complaint about the operand of a directive this edition does not have adds noise, not
    /// information.</para>
    /// </summary>
    /// <param name="word">The compiler-directive word, from <see cref="CompilerDirectiveLine"/>.</param>
    /// <param name="operand">The operand text — trimmed, inline comment already removed by that same parse.</param>
    /// <remarks>The report's cursor names the word of the operand it is about, by its 1-based number as the column of line 1, and is the
    /// caller's own for a report about the directive as a whole: this library reads an operand and holds no source position.</remarks>
    public static void CheckOperand(string word, string operand, EditionInfo edition, IDiagnosticSink sink)
    {
        if (Map.Value.GetValueOrDefault(word) is not { } row) return;
        if (!row.Window.IsInForceAt(edition.Year)) return;
        if (row.DirectiveOperand is not { } syntax) return;
        // A word of a multi-word row whose own format writes no operand: §2023:7.3.3 SR3/SR4 — only spaces
        // and an optional inline comment may follow the directive, so ANY operand word is a violation, whatever the
        // row's Form says about the row's other words.
        if (operand.Length > 0 && syntax.NoOperandWords.Contains(word, CobolKeywords.Comparer))
        {
            using var atOperand = sink.At(1, 1);
            sink.Report(new EditionDiagnostic(
                Diagnostics.DiagnosticCatalog.DirectiveMalformedOperand.Code, DiagnosticSeverity.Error, row.Id,
                $">>{CobolKeywords.Spelling(word)} is malformed: '{operand}' follows it, but the general format writes no operand "
                + "and only space characters and an optional inline comment may follow a compiler directive "
                + "(ISO §2023:7.3.3 SR3/SR4; text-1 and text-2 begin on a new line)",
                row.Display, syntax.Citation));
            return;
        }
        // PRESENCE is the format's own fact and is checked here whoever reads the content: a Text row
        // checks nothing more, a Stage row's owner checks the rest, a Words row checks the closed set.
        int about = -1;   // the word the complaint is about; none for the operand's absence
        string? complaint = syntax.Form == DirectiveOperandForm.Words
            ? CheckWords(syntax, operand, edition, out about)
            : syntax.OperandRequired && operand.Length == 0
                ? "the operand is required and none is written"
                : null;
        if (complaint is null) return;

        // The row states COBOL-2023's citation; a row whose 2023 words COBOL-2002 does not all print states 2002's too. A
        // 2014 message is rewritten where it is recorded (EditionInfo.CitingInForce).
        string cited = edition.Cite(syntax.Citation2002 ?? syntax.Citation, syntax.Citation,
            y2002: syntax.Citation2002 ?? syntax.Citation, y2014: syntax.Citation);
        using var at = about < 0 ? sink.At(sink.Cursor) : sink.At(1, about + 1);
        sink.Report(new EditionDiagnostic(
            Diagnostics.DiagnosticCatalog.DirectiveMalformedOperand.Code, DiagnosticSeverity.Error, row.Id,
            // Only a closed word set has a list of what the format admits; another row's citation says what its operand is.
            $"{row.Display} is malformed: {complaint}" + (syntax.Form == DirectiveOperandForm.Words
                ? $" — the general format admits {syntax.Admissible(syntax.DirectiveName ? OperandDirectiveNames(syntax, edition) : null)}" : "")
            + $" ({cited})",
            row.Display, syntax.Citation));
    }

    /// <summary>
    /// The single operand WORD of a closed-word-set directive, upper-cased, with the general format's OPTIONAL
    /// words (§2023:5.2.3) dropped — the value the owning stage acts on. <c>&gt;&gt;SOURCE FORMAT IS FREE</c> and
    /// <c>&gt;&gt;SOURCE FREE</c> both yield <c>FREE</c>; a directive whose choice is omissible yields the empty
    /// string, which is the implied alternative (a bare <c>&gt;&gt;LEAP-SECOND</c> selects ON).
    ///
    /// <para>It exists so the optional-word list lives ONLY on the row: a
    /// reference-format stage that carried <c>(?:FORMAT\s+)?(?:IS\s+)?</c> in a regex of its own could leave a
    /// legal <c>&gt;&gt;SOURCE FORMAT FIXED *&gt; switch</c> unrecognized. Returns false when the word
    /// heads no closed-word-set directive or the operand is not a single word — in which case
    /// <see cref="CheckOperand"/> has already said so and the caller applies no state change.</para>
    /// </summary>
    public static bool TryOperandWord(string word, string operand, out string operandWord)
    {
        operandWord = "";
        if (Map.Value.GetValueOrDefault(word) is not { DirectiveOperand: { Form: DirectiveOperandForm.Words } s })
            return false;
        if (SignificantWords(s, operand, out _, out _) is not { Count: <= 1 } words) return false;
        operandWord = words.Count == 1 ? CobolKeywords.Spelling(words[0]) : "";
        return true;
    }

    /// <summary>The operand's words with the general format's OPTIONAL words dropped — §2023:5.2.3: an optional word
    /// "may be written to add clarity", and means nothing when it is. It stands where the format prints it (§2023:5.2.1 has the words
    /// of a format in the sequence it gives them): each at most once, in the row's order, ahead of the choice. Null when one stands
    /// elsewhere, <paramref name="misplaced"/>. ONE place, because <see cref="TryOperandWord"/> (what the owning stage acts on) and
    /// <see cref="CheckWords"/> (what the diagnostic screens) shall never disagree about which words count.</summary>
    private static List<string>? SignificantWords(DirectiveOperandSyntax syntax, string operand, out string misplaced, out int first)
    {
        misplaced = "";
        first = -1;   // the place of the first word returned, or of the misplaced one
        int at = -1;
        var words = new List<string>();
        int next = 0;   // the first optional word that may still be written
        foreach (string w in operand.SplitSpaces())
        {
            at++;
            int optional = 0;
            while (optional < syntax.OptionalWords.Count && !CobolKeywords.Same(syntax.OptionalWords[optional], w)) optional++;
            if (optional == syntax.OptionalWords.Count)
            {
                if (words.Count == 0) first = at;
                words.Add(w);
                continue;
            }
            if (optional < next || words.Count > 0) { misplaced = w; first = at; return null; }
            next = optional + 1;
        }
        return words;
    }

    /// <summary>The closed-word-set arm of <see cref="CheckOperand"/>: the optional words (§2023:5.2.3) may be written
    /// where the format prints them and are ignored; what remains shall be exactly one admissible word, or nothing when the general
    /// format leaves an alternative un-underlined. Returns null when the operand conforms.</summary>
    private static string? CheckWords(DirectiveOperandSyntax syntax, string operand, EditionInfo edition, out int about)
    {
        if (SignificantWords(syntax, operand, out string misplaced, out about) is not { } words)
            return $"'{misplaced}' stands out of the sequence of the general format, which writes {string.Join(", then ", syntax.OptionalWords)}, "
                + "each at most once, ahead of the operand";
        if (words.Count == 0)
            return syntax.ChoiceOmissible ? null : "no operand is written";
        if (words.Count > 1)
            return $"'{string.Join(' ', words)}' is more than one operand";

        string w = words[0];
        if (syntax.Choice.Contains(w, CobolKeywords.Comparer)) return null;
        if (syntax.DirectiveName && OperandDirectiveNames(syntax, edition).Contains(w, CobolKeywords.Comparer))
            return null;
        return $"'{w}' is not an admissible operand";
    }

    /// <summary>The compiler-directive names §2023:7.3.20.2 / §2023:7.3.22.2 admit as <c>directive-name</c>, DERIVED from
    /// the catalog: every recognized directive word except those §2023:7.3.20.3 SR1 / §2023:7.3.22.3 SR1 exclude. The
    /// exclusion names a DIRECTIVE, so excluding EVALUATE excludes its whole row — a <c>&gt;&gt;PUSH WHEN</c>
    /// names the EVALUATE directive by one of its own words and is excluded with it. A directive-name names a
    /// directive of the targeted EDITION: FLAG-85 and FLAG-NATIVE-ARITHMETIC were removed at 2023
    /// (Annex E.2 item 21), the only edition with PUSH and POP, so neither is a compiler directive there and neither
    /// is admissible — the rows available at the edition ARE the set, so a removed or not-yet-introduced row drops
    /// out by itself.</summary>
    private static IReadOnlyList<string> OperandDirectiveNames(DirectiveOperandSyntax syntax, EditionInfo edition)
    {
        var excluded = new HashSet<string>(CobolKeywords.Comparer);
        foreach (string name in syntax.ExcludedDirectives)
            foreach (string w in (Find(name)?.DirectiveWords ?? [name])) excluded.Add(w);   // the whole ROW, by one of its words
        return [.. Words.Where(w => !excluded.Contains(w)
                                    && Find(w)!.Window.IsInForceAt(edition.Year))];
    }

    /// <summary>The row ids of every directive whose STATE a <c>&gt;&gt;PUSH ALL</c> saves — ISO §2023:7.3.22.4 GR2:
    /// "the state of all of the directives other than EVALUATE, IF, PAGE, POP, or PUSH are saved".
    /// DERIVED, never hand-written: the catalog's rows minus the PUSH row's own
    /// <see cref="DirectiveOperandSyntax.ExcludedDirectives"/> (the §2023:7.3.22.3 SR1 list, which is the same five), so a
    /// new directive row joins the pushed set by existing. Ordered by row id.</summary>
    public static IReadOnlyList<string> PushableRows => PushableRowsLazy.Value;

    private static readonly Lazy<IReadOnlyList<string>> PushableRowsLazy = new(() =>
    {
        var push = Find("PUSH")?.DirectiveOperand
            ?? throw new InvalidOperationException("the construct catalogue: no PUSH directive row with a directiveOperand");
        var excluded = new HashSet<string>(StringComparer.Ordinal);
        foreach (string name in push.ExcludedDirectives)
            if (Find(name) is { } row) excluded.Add(row.Id);
        return [.. Map.Value.Values.Select(r => r.Id).Distinct().Where(id => !excluded.Contains(id))
                   .Order(StringComparer.Ordinal)];
    });

    /// <summary>The row id of the directive <paramref name="directiveName"/> names when it is a PUSH/POP
    /// <c>directive-name</c> operand (§2023:7.3.20.2 / §2023:7.3.22.2) — null when the word heads no directive or names one
    /// §2023:7.3.20.3 SR1 / §2023:7.3.22.3 SR1 exclude.</summary>
    public static string? PushableRowOf(string directiveName) =>
        Find(directiveName) is { } row && PushableRows.Contains(row.Id, StringComparer.Ordinal) ? row.Id : null;

    /// <summary>
    /// The same gate addressed by ROW ID rather than by word — for the one stage that must gate a directive it
    /// consumes before the shared recognition point ever sees it (<c>&gt;&gt;SOURCE FORMAT</c>, whose line the
    /// reference-format normalizer removes so it can switch the following segment's format). Keyed on
    /// <c>Constructs.X</c> so an unregistered id is a COMPILE error, never a string that quietly stops matching.
    /// </summary>
    public static void CheckRow(string constructId, EditionInfo edition, IDiagnosticSink sink)
    {
        var row = ConstructRegistry.Find(constructId)
            ?? throw new ArgumentException($"unregistered construct id '{constructId}'", nameof(constructId));
        ConstructRegistry.Check(edition, sink, row.Id, row.Display);
    }
}
