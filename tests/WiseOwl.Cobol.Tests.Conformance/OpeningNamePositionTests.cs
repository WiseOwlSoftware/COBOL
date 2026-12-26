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
/// names the operand or the clause at fault (<c>SEARCH ALL 'T': 'V (IX)' is not referenced …</c>), and stands on that one. It never stands on the first
/// word of the statement. The rule is asked of every error the conformance suites' refused programs draw, each at the latest edition that refuses it.
/// <para><b>The list only shrinks.</b> <c>diagnostic-positions.txt</c> holds the messages that do not stand there yet, one line for each
/// code and opening, up to the name, its quoted text and its
/// upper-case words blanked so that a second program for one rule adds none. A message that is not
/// listed fails, and so does a listed one that no longer occurs: remove its line, or run this class with
/// <c>WISEOWL_COBOL_UPDATE_SNAPSHOTS=1</c>, which removes lines and never adds one.</para>
/// </summary>
public sealed partial class OpeningNamePositionTests
{
    private static string ListFile => TestRepo.Tests("WiseOwl.Cobol.Tests.Conformance", "diagnostic-positions.txt");

    [Fact]
    public void EveryMessageThatOpensWithAName_StandsOnIt_ExceptTheListed()
    {
        var seen = new ConcurrentDictionary<string, string>(StringComparer.Ordinal);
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
                    seen.TryAdd($"{d.Code} {Shape(d.Message)}", $"{refusal.Id} at {edition}: ({at.Line + 1},{at.Column + 1}) {d.Message}");
            }
        });
        Assert.True(asked > 1000, $"only {asked} messages open with a name: the suites' refusals were not read");

        string[] listed = File.Exists(ListFile) ? File.ReadAllLines(ListFile) : [];
        if (Environment.GetEnvironmentVariable("WISEOWL_COBOL_UPDATE_SNAPSHOTS") == "1")
        {
            var kept = listed.Length == 0 ? seen.Keys : listed.Where(seen.ContainsKey);
            File.WriteAllText(ListFile, string.Concat(kept.Order(StringComparer.Ordinal).Select(line => line + "\n")));
            listed = File.ReadAllLines(ListFile);
        }

        string[] added = [.. seen.Where(s => !listed.Contains(s.Key)).Select(s => $"{s.Key}\n      {s.Value}").Order(StringComparer.Ordinal)];
        Assert.True(added.Length == 0, $"{added.Length} message(s) open with a name of their statement and do not stand on it. Position the rule: "
            + "`using var _ = edition.On(operand);` or `edition.At(context)` at the head of the method that asks it (WrittenPositions):\n   "
            + string.Join("\n   ", added.Take(25)));
        string[] gone = [.. listed.Where(line => !seen.ContainsKey(line))];
        Assert.True(gone.Length == 0, $"{gone.Length} listed message(s) stand on their name now, or occur no more. Remove the lines from {ListFile}:\n   "
            + string.Join("\n   ", gone.Take(25)));
    }

    /// <summary>The measure itself: what counts as standing on the name, by the position of A or B in a statement and of a clause in an entry.</summary>
    [Theory]
    [InlineData("B", 4, 21, false)]     // on the name
    [InlineData("B", 4, 8, true)]       // on the verb
    [InlineData("A", 4, 21, true)]      // on another operand
    [InlineData("A", 4, 21, false, "'A' is not admitted with 'B' (§1)")]         // on another operand the message names
    [InlineData("A", 4, 21, true, "'A' is not admitted (§1: \"B is\")")]         // which its rule, not the message, writes
    [InlineData("A", 4, 8, true, "MOVE 'A': not admitted")]                      // the verb is no operand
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

    [GeneratedRegex(@"'[^']*'|""[^""]*""|\b[A-Z0-9][A-Z0-9-]*\b")]
    private static partial Regex Variable();

    /// <summary>What makes one message of a rule: the words up to the name it opens with, with what differs from program to program blanked.</summary>
    private static string Shape(string message) =>
        BlankRun().Replace(Variable().Replace(message[..OpeningName().Match(message).Length], "_"), "_");

    [GeneratedRegex(@"_(?:[ :>]*_)+")]
    private static partial Regex BlankRun();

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
                    _words.Add((m.Value.ToUpperInvariant(), i + 1, m.Index + 1));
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

        /// <summary>Whether the statement or entry at the position writes <paramref name="name"/> and the position is neither that word nor another
        /// word, after the first of the statement or entry, that <paramref name="message"/> writes before the rule it cites.</summary>
        public bool IsMisplaced(string name, int line, int column, string message = "")
        {
            name = name.ToUpperInvariant();
            int at = _words.FindLastIndex(w => w.Line < line || (w.Line == line && w.Column <= column));
            if (at < 0 || _words[at].Text == name) return false;
            int first = at, last = at;
            while (first > 0 && !Begins(first) && _words[first - 1].Text != ".") first--;
            while (last + 1 < _words.Count && _words[last].Text != "." && !Begins(last + 1)) last++;
            if (!_inProcedure[first] && first < last && _words[first + 1].Text == name) return false;   // the subject of an entry
            if (at > first && Regex.IsMatch(message.Split('§')[0], $@"(?<![\w-]){Regex.Escape(_words[at].Text)}(?![\w-])", RegexOptions.IgnoreCase)) return false;
            return _words.FindIndex(first, last - first + 1, w => w.Text == name) >= 0;
        }

        private bool Begins(int word) => _inProcedure[word] && Verbs.Contains(_words[word].Text);

        private static readonly HashSet<string> Verbs = [.. ("ACCEPT ADD ALLOCATE ALTER CALL CANCEL CLOSE COMMIT COMPUTE CONTINUE DELETE DISABLE DISPLAY DIVIDE "
            + "ENABLE ENTER EVALUATE EXIT FREE GENERATE GO GOBACK IF INITIALIZE INITIATE INSPECT INVOKE MERGE MOVE MULTIPLY OPEN PERFORM PURGE RAISE READ "
            + "RECEIVE RELEASE RESUME RETURN REWRITE ROLLBACK SEARCH SEND SET SORT START STOP STRING SUBTRACT SUPPRESS TERMINATE UNLOCK UNSTRING USE "
            + "VALIDATE WRITE").Split(' ')];

        [GeneratedRegex(@"\*>|[A-Za-z]{0,2}""[^""]*""|[A-Za-z]{0,2}'[^']*'|(?<=\s)[+-]\d+|[A-Za-z0-9][\w-]*(\.(?=\w)[\w-]+)*|\.|[^\s\w]")]
        private static partial Regex Word();
    }
}
