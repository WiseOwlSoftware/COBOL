// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using Antlr4.Runtime.Misc;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Frontend.Common;

/// <summary>
/// ⛔ THE §2023:8.3.2.1 WORD-LENGTH CEILING, IN ONE PLACE — because it was in one place (the VersionConformancePass
/// <c>VisitCobolWord</c> funnel, which walks the MAIN parse tree) and that place cannot see DIRECTIVE-carried
/// words: a 44-character exception-name in <c>&gt;&gt;TURN</c> and a 44-character compilation-variable-name in
/// <c>&gt;&gt;DEFINE</c> both compiled clean at <c>--std 2002</c> while the same word in a RAISE statement was
/// correctly rejected (found by kb/Work R05's own conformance fact — the evidence ledger's "correctly rejected
/// with COBOL1567" was measured on the statement spelling only). §2023:8.3.2.1 covers every COBOL word — "a
/// compiler-directive word, a context-sensitive word, an intrinsic-function-name, a reserved word, a
/// system-name, or a user-defined word" — so the directive stages enforce the SAME rule through the SAME text,
/// reporting on their own channels. (&gt;&gt;COBOL-WORDS asks it of the fresh word of each entry — SR4 requires "a
/// COBOL word that meets the requirements for a user-defined data-name" — because a word no statement uses never
/// reaches the tree funnel.)
///
/// <para>The ceiling: 63 at COBOL-2023 (Annex E.3.3 item 11 — a RELAXATION, so firing below 2023 for a 32..63
/// word is a length error, not an introduction gate), 31 at 2002/2014, 30 at 1985. Above 63 is a hard cap at
/// every edition. The CHARACTER half of §2023:8.3.2.1 is here too: from 2002 each character outside the
/// basic repertoire must be where the edition's Annex B.3 permits it, and at every edition one that no Annex B holds is
/// refused (<see cref="CharacterViolation"/>, COBOL2773); the below-2002 gates of the underscore and
/// the extended letters are asked with it by <see cref="Parsing.WordCharacterScreen"/> over the lexer's words (parse or
/// no parse), not by the directive stages, because every <c>&gt;&gt;</c> directive is itself rejected
/// below 2002, so neither can reach a directive word.</para>
/// </summary>
public static class CobolWordRule
{
    /// <summary>The text the user wrote for a word token. The lexer writes a word in its edition's case-mapping spelling
    /// (<see cref="CobolNames.EditionSpelling"/>), which stands a character the edition does not fold for one no word may
    /// hold (<see cref="CobolNames.HasReservedSpelling"/>); the character rules judge the character the user wrote, so a word so
    /// spelled is read back from the input it was cut from. Every other token's text is its written text.</summary>
    public static string WrittenText(IToken token)
    {
        string text = token.Text;
        return CobolNames.HasReservedSpelling(text) && token.InputStream is { } input && token.StopIndex >= token.StartIndex
            ? input.GetText(Interval.Of(token.StartIndex, token.StopIndex))
            : text;
    }

    /// <summary>The text the user wrote for a parse-tree node that holds word tokens: the input from its first token to its last
    /// when a token of it is spelled with a <see cref="CobolNames.HasReservedSpelling"/> stand-in, else its token text. A name that
    /// leaves the compiler as an EXTERNAL name (the ASSIGN operand's host file name, <c>AssignTargetRule</c>) is read this way,
    /// because a stand-in character is a device of the one comparer and must not reach the host.</summary>
    public static string WrittenText(Antlr4.Runtime.ParserRuleContext node)
    {
        string text = node.GetText();
        return CobolNames.HasReservedSpelling(text) && node.Start is { } start && node.Stop is { } stop
            && start.InputStream is { } input && stop.StopIndex >= start.StartIndex
            ? input.GetText(Interval.Of(start.StartIndex, stop.StopIndex))
            : text;
    }

    /// <summary>The user-defined word <paramref name="word"/> (a token's or a node's text, the lexer's edition spelling) AS THE PROGRAMMER
    /// WROTE IT: the input from <paramref name="node"/>'s first token to its last when the word holds a character the edition spells
    /// otherwise (<see cref="CobolNames.EditionSpelling"/>: a stand-in, or a final sigma written as sigma), else <paramref name="word"/> itself.
    /// A word of basic characters has one spelling at every edition, so it reads and allocates nothing. The one reader of a printed
    /// name's spelling for a listing and a diagnostic.</summary>
    public static string WrittenSpelling(Antlr4.Runtime.ParserRuleContext? node, string word)
    {
        foreach (char c in word)
            if (c >= 0x80)
                return node is { Start: { StartIndex: >= 0 } start, Stop: { } stop } && stop.StopIndex >= start.StartIndex && start.InputStream is { } input
                    ? input.GetText(Interval.Of(start.StartIndex, stop.StopIndex))
                    : word;
        return word;
    }

    /// <summary><see cref="WrittenSpelling(ParserRuleContext?, string)"/> for the one token that is the word.</summary>
    public static string WrittenSpelling(IToken token, string word)
    {
        foreach (char c in word)
            if (c >= 0x80)
                return token is { StartIndex: >= 0 } && token.StopIndex >= token.StartIndex && token.InputStream is { } input
                    ? input.GetText(Interval.Of(token.StartIndex, token.StopIndex))
                    : word;
        return word;
    }

    /// <summary>The §2023:8.3.2.1 maximum COBOL-word length for a targeted edition.</summary>
    [EditionDerived]
    public static int MaxLength(int dialectLevel) =>
        EditionInfo.Of(dialectLevel).MaxWordLength;

    /// <summary>The COBOL1567 message when <paramref name="word"/> exceeds the ceiling; null when legal.
    /// One text for every reporting channel — the tree funnel and the directive stages. The length is counted in
    /// CHARACTERS, not UTF-16 units (<see cref="CobolCharacterRepertoire.LengthInCharacters"/>): a supplementary-plane
    /// letter is one character, a combining character is one of its own (§2023:8.1.3.2 GR4c).</summary>
    public static string? LengthViolation(string word, int dialectLevel)
    {
        int length = CobolCharacterRepertoire.LengthInCharacters(word);
        return length > MaxLength(dialectLevel)
            ? $"the COBOL word '{word}' is {length} characters, exceeding the "
              + $"{MaxLength(dialectLevel)}-character maximum for COBOL-{dialectLevel} "
              + EditionInfo.Of(dialectLevel).Cite(
                  "(§1985:IV.4.2.2.1 — \"a character-string of not more than 30 characters\")",
                  "(ISO §2023:8.3.2.1 — COBOL-2023 raised the limit to 63)",
                  y2002: "(ISO §2002:8.3.1.1 — \"a character-string of not more than 31 characters\")",
                  y2014: "(ISO §2014:8.3.1.1 — \"a character-string of not more than 31 characters\")")
            : null;
    }

    /// <summary>The COBOL2773 message when a character of <paramref name="word"/> is not where §2023:8.3.2.1 permits it: a
    /// hyphen or underscore as the first or last character (<see cref="CobolCharacterRepertoire.SeparatorPositionViolation"/>,
    /// every edition), or a character the edition's Annex B does not permit where it stands
    /// (<see cref="CobolCharacterRepertoire.Violation"/>); null when every character is legal. From COBOL
    /// 2002, which introduced extended letters, that is the edition's own Annex B. Below it there is no Annex B, and
    /// ANY character outside the basic repertoire is the construct gate <c>user-word-extended-letter-2002</c>, which
    /// the caller asks instead — except a character no edition's Annex B holds (U+00A0, the euro
    /// sign), which is no extended letter, so it is COBOL2773 at every target
    /// (<see cref="CobolCharacterRepertoire.ViolationAtEveryEdition"/>).</summary>
    public static string? CharacterViolation(string word, int dialectLevel) =>
        CobolCharacterRepertoire.SeparatorPositionViolation(word, dialectLevel)
        ?? (ConstructRegistry.IsAvailable(EditionInfo.Of(dialectLevel), Constructs.UserWordExtendedLetter2002)
            ? CobolCharacterRepertoire.Violation(word, dialectLevel)
            : CobolCharacterRepertoire.ViolationAtEveryEdition(word, dialectLevel));

    /// <summary>The COBOL2693 message when <paramref name="word"/>, a user-defined word of the type spelled
    /// <paramref name="type"/>, holds no letter; null when it holds one. "With the exception of section-names, paragraph-names, and
    /// level-numbers, each user-defined word shall contain at least one basic letter or extended letter" (§2023:8.3.2.2; §2014:8.3.1.1.1;
    /// §2002:8.3.1.1.1; §1985:IV.4.2.2.1.1), so the caller asks it of the other types. A letter is a basic letter or an extended letter:
    /// Annex B.1 makes every character of the repertoire beyond the basic ones an extended letter, a combining mark or another
    /// script's digit included (<see cref="CobolCharacterRepertoire.IsLetter"/>, not char.IsLetter). The one body for the
    /// declarations of a source unit and for the words of a compiler directive.</summary>
    public static string? LetterViolation(string word, string type, EditionInfo edition) =>
        word.Any(CobolCharacterRepertoire.IsLetter) ? null
            : $"the {type} '{word}' contains no letter — with the exception of section-names, paragraph-names "
              + "and level-numbers, each user-defined word shall contain at least one basic letter or extended letter "
              + $"({edition.CiteRule("§1985:IV.4.2.2.1.1", "§2023:8.3.2.2", y2002: "§2002:8.3.1.1.1", y2014: "§2014:8.3.1.1.1")})";

    /// <summary>Every violation of a directive-carried word that is a USER-DEFINED word of the type spelled <paramref name="type"/>, a
    /// compilation-variable-name: those of any COBOL word (<see cref="DirectiveWordViolations"/>) and the letter it shall contain
    /// (<see cref="LetterViolation"/>).</summary>
    public static IEnumerable<(string Code, string Message, EditionFlag? Flag)> UserDefinedWordViolations(string word, string type, EditionInfo edition)
    {
        foreach (var violation in DirectiveWordViolations(word, edition.Year)) yield return violation;
        if (LetterViolation(word, type, edition) is { } letter) yield return (DiagnosticCatalog.UserWordWithoutLetter.Code, letter, null);
    }

    /// <summary>True when <paramref name="word"/>'s character violation at <paramref name="dialectLevel"/> is one the
    /// COBOL 2002/2014 Annex B did not have — Annex E.2 item 4 deleted U+037A and made U+30FB medial at 2023 — so the
    /// word is the REMOVED construct <c>user-word-character-removed-2023</c> (COBOL0902; a warning that keeps the 2014
    /// rule under <c>--permissive</c>) rather than COBOL2773. A hyphen or underscore at an edge is no 2023 removal: the
    /// 2014 rule is violated too, so it asks <see cref="CharacterViolation"/> at 2014, not the Annex B table alone.</summary>
    public static bool RemovedAt2023(string word, int dialectLevel) =>
        ConstructRegistry.VerdictAt(EditionInfo.Of(dialectLevel), Constructs.UserWordCharacterRemoved2023) is { Availability: ConstructAvailability.Removed }
        && CharacterViolation(word, 2014) is null;

    /// <summary>Every §2023:8.3.2.1 violation of a DIRECTIVE-carried word (a <c>&gt;&gt;DEFINE</c> name, a <c>&gt;&gt;TURN</c>
    /// operand), whatever kind of word it is — the length and the Annex B characters — as (code, message), for the directive stages to report on
    /// their own channels. Every directive is itself a COBOL-2002 introduction, so the below-2002 extended-letter gate
    /// never applies to one. A 2023 removal (<see cref="RemovedAt2023"/>) carries the code and the edition flag of the verdict of
    /// registry row <c>user-word-character-removed-2023</c> (<see cref="ConstructRegistry.VerdictAt"/>), as the word screen's
    /// does (<see cref="Parsing.WordCharacterScreen"/>); the directive channels report errors only.</summary>
    public static IEnumerable<(string Code, string Message, EditionFlag? Flag)> DirectiveWordViolations(string word, int dialectLevel)
    {
        if (LengthViolation(word, dialectLevel) is { } length)
            yield return (DiagnosticCatalog.WordLengthExceeded.Code, length, null);
        if (CharacterViolation(word, dialectLevel) is not { } character) yield break;
        if (RemovedAt2023(word, dialectLevel)
            && ConstructRegistry.VerdictAt(EditionInfo.Of(dialectLevel), Constructs.UserWordCharacterRemoved2023) is { } removed)
            yield return (removed.Code, character, removed.Flag);
        else
            yield return (DiagnosticCatalog.WordCharacterNotPermitted.Code, character, null);
    }
}
