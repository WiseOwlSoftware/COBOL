// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Concurrent;
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// ⛔ A MESSAGE STANDS ON THE NAME IT OPENS WITH (kb/Work PB9225). A message that begins by quoting a name written in the statement, or in the
/// entry, it stands in is about that name, so its line and column are that name's; or it opens with the operand its statement is known by and then
/// names the operand or the clause at fault (<c>SEARCH ALL 'T': 'V (IX)' is not referenced …</c>), and stands on that one. It stands on the first
/// word of the statement only when its sentence is about the statement (<c>a RETURN statement of 'S' stands outside …</c>). The rule is asked of
/// every error the conformance suites' refused programs draw, each at the latest edition that refuses it, and it has no exception list.
/// </summary>
public sealed partial class OpeningNamePositionTests
{
    [Fact]
    public void EveryMessageThatOpensWithAName_StandsOnIt()
    {
        var misplaced = new ConcurrentBag<string>();
        int asked = 0;
        Parallel.ForEach(SuiteManifest.Manifest.Refusals.Values, new ParallelOptions { MaxDegreeOfParallelism = 2 }, refusal =>
        {
            string edition = refusal.RefuseAt.MaxBy(e => e == "85" ? 1985 : int.Parse(e, System.Globalization.CultureInfo.InvariantCulture))!;
            var source = new SourceWords(SuiteSource.Text(refusal, refusal.Source), refusal.SourceFormat);
            foreach (var d in ConformanceSuiteRunner.CompileRefusal(refusal, edition).Diagnostics)
            {
                if (!d.IsError || d.Location is not { } at || Path.GetFileName(at.FileName) != refusal.Id + ".cob") continue;
                if (OpeningName().Match(d.Message) is not { Success: true } opening) continue;
                Interlocked.Increment(ref asked);
                if (source.IsMisplaced(opening.Groups[1].Value, at.Line + 1, at.Column + 1, d.Message))
                    misplaced.Add($"{d.Code} {refusal.Id} at {edition}: ({at.Line + 1},{at.Column + 1}) {d.Message}");
            }
        });
        Assert.True(asked > 1000, $"only {asked} messages open with a name: the suites' refusals were not read");
        Assert.True(misplaced.IsEmpty, $"{misplaced.Count} message(s) open with a name of their statement and do not stand on it. Position the rule: "
            + "`using var _ = edition.On(operand);` or `edition.At(context)` at the head of the method that asks it (WrittenPositions):\n   "
            + string.Join("\n   ", misplaced.Order(StringComparer.Ordinal).Take(25)));
    }

    /// <summary>The measure itself: what counts as standing on the name, by the position of A or B in a statement and of a clause in an entry.</summary>
    [Theory]
    [InlineData("B", 4, 21, false)]     // on the name
    [InlineData("B", 4, 8, true)]       // on the verb
    [InlineData("A", 4, 21, true)]      // on another operand
    [InlineData("A", 4, 21, false, "'A' is not admitted with 'B' (§1)")]         // on another operand the message names
    [InlineData("A", 4, 21, true, "'A' is not admitted (§1: \"B is\")")]         // which its rule, not the message, writes
    [InlineData("A", 4, 8, true, "MOVE 'A': not admitted")]                      // the verb is no operand
    [InlineData("A", 4, 8, false, "MOVE 'A' is not admitted in a declarative")]  // the sentence is about the statement
    [InlineData("A", 4, 8, false, "a MOVE statement of 'A' stands in a declarative")]
    [InlineData("A", 4, 8, true, "MOVE sender 'A' is not admitted")]             // about its operand
    [InlineData("C", 4, 8, false)]      // the statement does not write the name
    [InlineData("D", 4, 8, false)]      // the next statement does
    [InlineData("A", 2, 8, false)]      // the entry's own name: the message may stand at the entry or at the clause at fault
    [InlineData("A", 2, 15, false)]
    [InlineData("PIC", 2, 8, true)]     // a clause the entry writes
    public void TheMeasure_AsksTheStatementOrEntryTheMessageStandsIn(string name, int line, int column, bool misplaced, string message = "")
    {
        var source = new SourceWords("       DATA DIVISION.\n       01  A  PIC 9.\n       PROCEDURE DIVISION.\n       MOVE A TO    B MOVE D TO A.\n", "fixed");
        Assert.Equal(misplaced, source.IsMisplaced(name, line, column, message));
    }

    /// <summary>A word that stands for another is named by the one it stands for: a condition-name by its conditional variable, a constant-name by its
    /// literal. A quotation cut short names the word it is cut in, a separator period and an end marker are named as such, and a character outside
    /// the basic plane is one column.</summary>
    [Theory]
    [InlineData("T", 6, 26, false, "SEARCH ALL 'T': the key 'K' is not referenced")]     // on IS-K, a condition-name of K
    [InlineData("T", 6, 26, true, "SEARCH ALL 'T': the key 'M' is not referenced")]
    [InlineData("C", 7, 17, false, "SET 'C' TO -1: shall be positive")]                  // on N, the constant -1
    [InlineData("C", 7, 17, true, "SET 'C' TO 1: shall be negative")]
    [InlineData("C", 7, 17, false, "it ends after 'SET C TO N…'")]                       // cut in a word that begins as N does
    [InlineData("C", 7, 17, true, "it ends after 'SET C T…'")]
    [InlineData("C", 7, 23, false, "a separator period follows 'SET C TO N'")]
    [InlineData("C", 7, 23, true, "'C' is not admitted")]
    [InlineData("P", 8, 8, false, "PROGRAM-ID 'P': END FUNCTION cannot close a program definition")]
    [InlineData("P", 8, 8, true, "PROGRAM-ID 'P': END METHOD cannot close a program definition")]
    [InlineData("𐀍B", 9, 12, false)]                                                      // on the name
    [InlineData("𐀍B", 9, 17, true)]
    [InlineData("ZZ", 9, 15, false)]
    public void TheMeasure_KnowsWhatAWordIsNamedBy(string name, int line, int column, bool misplaced, string message = "")
    {
        var source = new SourceWords("       DATA DIVISION.\n       01  K  PIC 9.\n       88  IS-K VALUE 1.\n       01  N1 CONSTANT AS -1.\n"
            + "       PROCEDURE DIVISION.\n       SEARCH ALL T WHEN IS-K.\n       SET C TO N1    .\n       END FUNCTION P.\n       01  𐀍B ZZ .\n", "fixed");
        Assert.Equal(misplaced, source.IsMisplaced(name, line, column, message));
    }

    /// <summary>The sequence number area is no part of the entry: a message at a marked entry stands at the entry of its subject.</summary>
    [Theory]
    [InlineData("<<     ")]
    [InlineData("000100 ")]
    public void TheMeasure_ReadsNoWordInTheSequenceNumberArea(string area)
    {
        var source = new SourceWords($"       DATA DIVISION.\n{area}01  A  PIC 9.\n", "fixed");
        Assert.False(source.IsMisplaced("A", 2, 8));
        Assert.True(source.IsMisplaced("PIC", 2, 8));
    }

    /// <summary>An entry after the procedure division of an earlier source unit is an entry, not a statement.</summary>
    [Theory]
    [InlineData("A", 5, 8, false)]      // the entry's own name
    [InlineData("PIC", 5, 8, true)]     // a clause the entry writes
    [InlineData("A", 7, 8, true)]       // on the verb of the second unit's statement
    public void TheMeasure_ReadsTheDivisionsOfEachSourceUnit(string name, int line, int column, bool misplaced)
    {
        var source = new SourceWords("       PROCEDURE DIVISION.\n       END FUNCTION F.\n       PROGRAM-ID. P.\n       DATA DIVISION.\n       01  A  PIC 9.\n"
            + "       PROCEDURE DIVISION.\n       MOVE 1 TO A.\n", "fixed");
        Assert.Equal(misplaced, source.IsMisplaced(name, line, column));
    }

    /// <summary>A name in quotes within the first words of a message; a longer quotation is known by its first word.</summary>
    [GeneratedRegex(@"^[^']{0,60}'((?=[\w-]*[A-Za-z])[A-Za-z0-9][\w-]*)[^']*'")]
    private static partial Regex OpeningName();

    /// <summary>The words of a source text by line and column, and the statement or entry each is in.</summary>
    private sealed partial class SourceWords
    {
        private readonly List<(string Text, int Line, int Column)> _words = [];
        /// <summary>For each word, whether a procedure division holds it: a source may hold several source units, each with its own divisions.</summary>
        private readonly bool[] _inProcedure;

        public SourceWords(string text, string format)
        {
            string[] lines = text.Split('\n');
            for (int i = 0; i < lines.Length; i++)
            {
                string line = lines[i].TrimEnd('\r');
                if (format == "fixed")
                {
                    if (line.Length > 72) line = line[..72];
                    if (line.Length > 6 && line[6] is '*' or '/') continue;
                    line = line.Length > 6 ? new string(' ', 6) + line[6..] : "";   // the sequence number area, where the suite marks a line `<<`
                }
                foreach (Match m in Word().Matches(line))
                {
                    if (m.Value == "*>") break;
                    // a column is a character position (ISO §2023:6.3.1), which a character of two UTF-16 units is one of
                    _words.Add((m.Value.ToUpperInvariant(), i + 1, m.Index - line[..m.Index].Count(char.IsLowSurrogate) + 1));
                }
            }
            _inProcedure = new bool[_words.Count];
            bool procedure = false;
            for (int i = 0; i < _words.Count; i++)
            {
                if (i + 1 < _words.Count && _words[i + 1].Text == "DIVISION") procedure = _words[i].Text == "PROCEDURE";
                else if (_words[i].Text is "PROGRAM-ID" or "FUNCTION-ID" or "CLASS-ID" or "INTERFACE-ID" or "METHOD-ID" or "FACTORY" or "OBJECT"
                    && i > 0 && _words[i - 1].Text == "." && i + 1 < _words.Count && _words[i + 1].Text == ".") procedure = false;   // its division header is optional
                _inProcedure[i] = procedure;
            }
        }

        /// <summary>Whether the statement or entry at the position writes <paramref name="name"/> and the position is neither that word nor one
        /// that <paramref name="message"/> names before the rule it cites (<see cref="Names"/>).</summary>
        public bool IsMisplaced(string name, int line, int column, string message = "")
        {
            name = name.ToUpperInvariant();
            int at = _words.FindLastIndex(w => w.Line < line || (w.Line == line && w.Column <= column));
            if (at < 0 || _words[at].Text == name) return false;
            int first = at, last = at;
            while (first > 0 && !Begins(first) && _words[first - 1].Text != ".") first--;
            while (last + 1 < _words.Count && _words[last].Text != "." && !Begins(last + 1)) last++;
            int subject = first < last && _words[first + 1].Text == "OPTIONAL" ? first + 2 : first + 1;   // SELECT OPTIONAL file-name-1
            if (!_inProcedure[first] && subject <= last && _words[subject].Text == name) return false;    // the subject of an entry
            if (Names(message.Split('§')[0], at, first)) return false;
            return _words.FindIndex(first, last - first + 1, w => w.Text == name) >= 0;
        }

        /// <summary>Whether <paramref name="said"/> names the word <paramref name="at"/> of the statement or entry that begins at
        /// <paramref name="first"/>. The word that begins one is named by a sentence about the whole: about a statement, <c>VERB 'x' is …</c> and
        /// <c>a VERB statement of 'x' is …</c>, not <c>VERB 'x': …</c>, which only says where the message is; about an end marker, its two words.</summary>
        private bool Names(string said, int at, int first)
        {
            string word = _words[at].Text;
            if (word == ".") return Says(said, "separator period");
            if (at == first)
                return word == "END" ? at + 1 < _words.Count && Says(said, $"END {_words[at + 1].Text}")
                    : Begins(at) && Regex.IsMatch(said, $@"(?<![\w-]){word}(?: statement)?(?: of| for)? '[^']*'(?!:)");
            return StandsFor(word).Prepend(word).Any(w => Says(said, w))
                || CutWord().Matches(said).Any(cut => word.StartsWith(cut.Value, StringComparison.OrdinalIgnoreCase));
        }

        private static bool Says(string said, string words) =>
            Regex.IsMatch(said, $@"(?<![\w-]){Regex.Escape(words)}(?![\w-])", RegexOptions.IgnoreCase);

        /// <summary>What the entries that declare <paramref name="word"/> make it stand for: the conditional variable of a condition-name (ISO
        /// §2023:13.16.3 SR23), the literal of a constant-name (§2023:13.10.4 GR1).</summary>
        private IEnumerable<string> StandsFor(string word)
        {
            string variable = "";
            for (int i = 1; i + 2 < _words.Count; i++)
            {
                if (_inProcedure[i] || _words[i - 1].Text != "." || !_words[i].Text.All(char.IsAsciiDigit)) continue;
                string level = _words[i].Text, declared = _words[i + 1].Text;
                if (level != "88") variable = declared;
                else if (declared == word) yield return variable;
                if (declared == word && _words[i + 2].Text == "CONSTANT")
                    yield return _words.Skip(i + 3).First(w => w.Text is not ("IS" or "GLOBAL" or "AS")).Text;
            }
        }

        /// <summary>The part before the ellipsis of the word a quotation is cut in.</summary>
        [GeneratedRegex(@"(?<![\w-])[\w-]+(?=…)")]
        private static partial Regex CutWord();

        private bool Begins(int word) => _inProcedure[word] && Verbs.Contains(_words[word].Text);

        private static readonly HashSet<string> Verbs = [.. ("ACCEPT ADD ALLOCATE ALTER CALL CANCEL CLOSE COMMIT COMPUTE CONTINUE DELETE DISABLE DISPLAY DIVIDE "
            + "ENABLE ENTER EVALUATE EXIT FREE GENERATE GO GOBACK IF INITIALIZE INITIATE INSPECT INVOKE MERGE MOVE MULTIPLY OPEN PERFORM PURGE RAISE READ "
            + "RECEIVE RELEASE RESUME RETURN REWRITE ROLLBACK SEARCH SEND SET SORT START STOP STRING SUBTRACT SUPPRESS TERMINATE UNLOCK UNSTRING USE "
            + "VALIDATE WRITE").Split(' ')];

        [GeneratedRegex(@"\*>|[A-Za-z]{0,2}""[^""]*""|[A-Za-z]{0,2}'[^']*'|(?<=\s)[+-]\d+|(?:\w|[\uD800-\uDBFF][\uDC00-\uDFFF])(?:[\w-]|[\uD800-\uDBFF][\uDC00-\uDFFF])*(\.(?=\w)[\w-]+)*|\.|[^\s\w]")]
        private static partial Regex Word();
    }
}
