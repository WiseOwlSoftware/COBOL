// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Frontend.Preprocessor;

/// <summary>
/// The resultant compilation group of the ISO §2023:6.5 logical conversion: one builder both reference
/// formats feed, each supplying only its per-line classifier (<see cref="FixedFormConverter"/> reads the indicator
/// area, <see cref="FreeFormConverter"/> takes the whole line). It owns what §2023:6.5 makes state of the in-order walk,
/// the resultant line list with its origins, the latest logical line (the join target of §2023:6.5 GR6 and §2023:6.5 GR8) and the
/// literal state that line ends in, so a continuation rule is written once for both formats:
/// <list type="bullet">
/// <item>§2023:6.5 GR2 a comment line or blank line is logically discarded: it keeps its slot as an empty line, is never the
/// join target and never touches the literal state ("Comment lines and blank lines may be interspersed among
/// lines containing the parts of a literal", §2023:6.3.5 / §2023:6.4.2).</item>
/// <item>§2023:6.5 GR3 an inline comment is replaced by spaces, on every line, a continuation line included.</item>
/// <item>§2023:6.5 GR4 a line ending in a floating literal continuation indicator ends its program text before the
/// indicator; §2023:6.5 GR8 the next line that is not a comment or blank line is its continuation line, whose content
/// after its initial quotation symbol is appended to the latest logical line. Free form has no other way to continue a
/// literal.</item>
/// <item>§2023:6.5 GR6 a fixed-form continuation line (hyphen in column 7) appends to the latest logical line, for a
/// continued literal from the character after the continuation's initial quotation symbol, otherwise from its first
/// non-space character.</item>
/// <item>§2023:6.2.3.2 SR4-SR6 and §2023:6.3.5 p4, p5 and p6 are checks of this state: one form of continuation per literal, no floating
/// indicator on a fixed continuation line, the first nonblank character of a continuation line is the opening
/// quotation symbol, a national literal only by the floating form, no multiple-character token split by a join.</item>
/// </list>
/// </summary>
internal sealed class LogicalLineBuilder(string file, ReferenceFormatDiagnostics gates, bool fixedForm, PhysicalLineRecord? kinds)
{
    /// <summary>Record what the physical line at <paramref name="site"/> is (<see cref="PhysicalLineKind"/>):
    /// the classifier records the indicator's answer first, and this builder overrides it where it decides
    /// the line is blank, a comment or a compiler directive. A conversion that keeps no kinds (a carried candidate,
    /// decided after COPY) records nothing.</summary>
    public void Classify(TextSite site, PhysicalLineKind kind)
    {
        if (kinds is not null) kinds.Kinds[site.Line - 1] = kind;
    }

    /// <summary>Record that the conversion discards the program text of the line at <paramref name="site"/> from its index
    /// <paramref name="at"/> on as <paramref name="cls"/> (an inline comment, a comment-entry), for the source listing only
    /// (<see cref="PhysicalLineRecord.Discarded"/>): text that never reaches the lexer.</summary>
    public void Discard(TextSite site, int at, SourceTextClass cls)
    {
        if (kinds?.Discarded is { } discarded) discarded.TryAdd(site.Line, (site.Col(at), cls));
    }

    private readonly List<string> _lines = [];
    private readonly List<List<OriginSpan>> _origins = [];   // per resultant line, where its characters came from

    /// <summary>The index in <see cref="_lines"/> of the latest logical line (the §2023:6.5 GR6 / §2023:6.5 GR8 join target) or -1
    /// before the first one.</summary>
    private int _latest = -1;

    /// <summary>The text of the latest logical line, as long as lines may still be appended to it: any number of continuation lines may follow (§2023:6.5 GR6), so
    /// each costs its own text. It is written to its slot of <see cref="_lines"/> when that is read (<see cref="Settle"/>).</summary>
    private readonly List<char> _joined = [];
    private bool _joinedSinceSettled;
    private ReadOnlySpan<char> LatestText => System.Runtime.InteropServices.CollectionsMarshal.AsSpan(_joined);

    /// <summary>How far the elements of the latest logical line are read (<see cref="ReportBrokenElement"/>): the words before the line, the length of its debugging-line
    /// carrier, and the reading; null before its first break outside a literal.</summary>
    private (string Before, int Carrier, ContinuedCharacterString.Reading Read)? _read;

    /// <summary>Writes the latest logical line to its slot.</summary>
    private void Settle()
    {
        if (_joinedSinceSettled) _lines[_latest] = LatestText.ToString();
        _joinedSinceSettled = false;
    }

    /// <summary>The literal state at the end of the latest logical line (carried across discarded lines).</summary>
    private LiteralState _literal;

    /// <summary>Whether the latest logical line is a compiler directive line, the §2023:7.3.3 SR2 indicator, then a
    /// compiler-directive word the catalog knows (the same recognition every directive stage uses). §2023:7.3.3 SR1: a
    /// directive is specified on one line, so such a line is never a join target.</summary>
    private bool _latestIsDirective;

    /// <summary>The debugging lines written since the latest logical line, while its literal awaited its continuation, that COBOL-2002
    /// lets no literal be continued past (<see cref="PassOver"/>): each line's slot, program text and place.</summary>
    private readonly List<PassedDebuggingLine> _passedOver = [];

    /// <summary>A debugging line of <see cref="_passedOver"/>: its slot in <see cref="_lines"/>, its program text, where that begins, and the
    /// column of its indicator.</summary>
    private readonly record struct PassedDebuggingLine(int Slot, string Carrier, string ProgramText, TextSite Site, int IndicatorColumn);

    /// <summary>Whether the latest logical line ended in a floating literal continuation indicator, so the next line
    /// that is not a comment or blank line is its continuation line (§2023:6.5 GR8), never a line a classifier reads.</summary>
    public bool AwaitsFloatingContinuation => _latest >= 0 && _literal.AwaitsFloating;

    /// <summary>How many resultant lines <see cref="ReadInto"/> has handed to the division cursor.</summary>
    private int _divisionRead;

    /// <summary>Whether the program text of a line holds text: its first non-space character begins at
    /// <paramref name="first"/> and is not the floating comment indicator. A blank line or a comment line is "logically
    /// discarded" (§2023:6.5 GR2): it keeps its slot, is never the join target of §2023:6.5 GR6 or §2023:6.5 GR8 and adds nothing to the latest
    /// logical line, so only a line that holds text can begin a new logical line or continue the latest one.</summary>
    public bool TryFirstText(string programText, out int first)
    {
        first = FirstNonSpace(programText);
        return first >= 0 && !CommentAt(programText, first);
    }

    /// <summary>Whether a comment begins at <paramref name="at"/> of <paramref name="text"/> (outside any literal): the
    /// floating comment indicator (§2023:6.2.3.1), which fixed form reads only from COBOL-2002 on
    /// (<see cref="ReferenceFormatDiagnostics.FixedFormReadsFloatingComments"/>), below it the characters are an ordinary
    /// text-word that text manipulation reads and the one gate after it refuses. The edition is always
    /// the gates' own: every conversion is built with them.</summary>
    private bool CommentAt(ReadOnlySpan<char> text, int at) => ReadsComments && CobolSourceText.CommentIndicatorAt(text, at);

    private bool ReadsComments => !fixedForm || gates.FixedFormReadsFloatingComments;

    /// <summary>Hand <paramref name="division"/> the resultant lines it has not read (the logical text, after §2023:6.5 has
    /// joined a continued word or literal and removed the comments) so the one rule for which division the text is in
    /// (<see cref="DivisionCursor"/>) never reads a half of a continued <c>PROCEDURE DIVI</c> /
    /// <c>-SION.</c> header. Call it where the next physical line, one <see cref="TryFirstText"/> says holds text, is
    /// about to be classified as a new logical line: every line read so far is then complete, unless the latest one
    /// still awaits its floating-indicator continuation (§2023:6.5 GR8), whose join the classifiers never ask the division
    /// about. Never for a blank or comment line: it is discarded, and a continuation line that follows it still
    /// joins the latest logical line (§2023:6.3.6 "A blank line may be written as any line of a compilation group"; §2023:6.5 GR6),
    /// which is therefore not yet complete. A debugging line is not read: it is source or commentary as the unit's
    /// WITH DEBUGGING MODE clause says, which is known only later.</summary>
    public void ReadInto(DivisionCursor division)
    {
        Settle();
        for (; _divisionRead < _lines.Count; _divisionRead++)
        {
            string line = _lines[_divisionRead];
            if (line.Length > 0 && !TextCarrier.DebugLine.IsLine(line)) division.Read(line);
        }
    }

    /// <summary>The resultant lines and, per line, where its characters came from: the physical
    /// line and column of each stretch, a continuation line's text joins its latest logical line, which keeps the
    /// line that began it as its name, and the joined text keeps its own line and column.</summary>
    public (List<string> Lines, List<LineOrigin> Origins) Result
    {
        get
        {
            Settle();
            var origins = new List<LineOrigin>(_origins.Count);
            for (int i = 0; i < _origins.Count; i++)
            {
                // A stretch a later scan cut away (an inline comment, trailing spaces) maps no character.
                var spans = _origins[i];
                int kept = 1;
                while (kept < spans.Count && spans[kept].ResultColumn < _lines[i].Length) kept++;
                origins.Add(new LineOrigin([.. spans.GetRange(0, kept)]));
            }
            return (_lines, origins);
        }
    }

    /// <summary>A logically discarded line (§2023:6.5 GR2): its slot stays, empty, so later lines keep their numbers; the
    /// latest logical line and its literal state are untouched.</summary>
    public void Discard(TextSite site)
    {
        _lines.Add("");
        _origins.Add([site.Span(file, 0, 0)]);
    }

    /// <summary>One physical line of a candidate comment-entry paragraph (<see cref="CommentEntryCarrier"/>): a slot of the
    /// logical text that every later stage reads as a comment, holding the line until
    /// <see cref="CommentEntryResolver"/> knows the division. It touches neither the latest logical line nor the literal
    /// state, as a discarded line does: the line is read for what it is only once that is decided.</summary>
    public void AddCarrier(string carrier, TextSite site)
    {
        _lines.Add(carrier);
        _origins.Add([site.Span(file, 0, 0)]);
    }

    /// <summary>A new logical line the classifier built itself (a comment-entry paragraph header) from the program text
    /// at <paramref name="site"/>: the §2023:6.5 GR6 join target from now on, outside any literal.</summary>
    public void Emit(string text, TextSite site) => Emit(text, site.Spans(file, 0, 0, text.Length), LiteralState.Outside, isDirective: false);

    /// <summary>A debugging line, the fixed indicator <c>D</c> or the floating indicator <c>&gt;&gt;D</c>, the one
    /// construct in two spellings (<see cref="TryEmitFloatingDebugging"/>), carried as <paramref name="carrier"/> (the
    /// <see cref="TextCarrier.DebugLine"/> and the line's program text) for <c>DebuggingLineRewriter</c> to keep or hide
    /// per source unit (docs/conformance D-DEBUG). Which of the two it is is decided after this
    /// walk, so the walk must read the line so that both readings agree on every other line:
    /// <list type="bullet">
    /// <item>a line of spaces is a blank line (§2023:6.5 GR2): discarded, never a join target, but its slot holds the bare
    /// carrier so the rewriter can decide the line;</item>
    /// <item>a line written while the latest logical line is inside a literal that needs its continuation (an open
    /// literal, or one a floating indicator continues) is passed over like a comment line, "Comment lines and blank
    /// lines may be interspersed among lines containing the parts of a literal" (§2023:6.3.5 p7), so the continuation line
    /// after it still continues the literal (GnuCOBOL reads the line as a comment unless
    /// <c>-fdebugging-line</c>). It stays in the output as a logical line of its own, after the line it interrupts, and
    /// is noted to the gates: once the unit's WITH DEBUGGING MODE is known, a line that is source there is a source
    /// line between the parts of a literal, which GnuCOBOL rejects and which is diagnosed (COBOL3473). From COBOL-2002 on the
    /// two readings do not differ: the conversion resolves continuation before a debugging line has the characteristics of a
    /// comment line, so the line is refused whatever the clause says (<see cref="PassOver"/>);</item>
    /// <item>any other debugging line is a new logical line and the join target from now on, so a continuation line
    /// after it continues the debugging line ("continuation of debugging lines is permitted").</item>
    /// </list></summary>
    public void EmitDebugging(string carrier, string programText, TextSite site, int indicatorColumn)
    {
        // The line is read like any source line (§2023:6.5 GR3, §2023:6.5 GR4): an inline comment is removed, a floating literal
        // continuation indicator ends it, and the literal state it ends in is tracked, so a continuation line after
        // it finds the literal it left open.
        var state = LiteralState.Outside;
        string kept = Scan(programText, 0, ref state, site, onFixedLiteralContinuation: false);
        CheckNoDirective(programText, site);
        if (CobolSpace.IsBlank(kept))
        {
            // A blank line, logically discarded (§2023:6.5 GR2): its slot stays and it touches neither the join target nor the
            // literal state. The slot holds the bare carrier and not an empty line: whether the line is
            // source or commentary is still the unit's WITH DEBUGGING MODE to say, and a blank debugging line may hold
            // text past margin R that only the mode tells apart (a statement that vanished, or the commentary of a
            // comment line), so the rewriter must be able to find the line to decide it.
            _lines.Add(carrier);
            _origins.Add([site.Span(file, 0, 0)]);
            return;
        }
        string text = carrier + (state.InLiteral ? kept : kept.TrimSpacesEnd());
        var spans = site.Spans(file, carrier.Length, 0, text.Length - carrier.Length);   // the carrier is written, not read
        if (_latest >= 0 && (_literal.AwaitsFloating || _literal.InLiteral && !_literal.PendingClose))
        {
            if (gates.ContinuationPrecedesDebuggingMode && PassOver(carrier, programText, site, indicatorColumn, text, spans)) return;
            gates.NoteDebuggingLineBetweenLiteralParts(file, site.Line, indicatorColumn);
            _lines.Add(text);
            _origins.Add(spans);
            return;
        }
        Emit(text, spans, state, isDirective: false);
    }

    /// <summary>A debugging line where a literal awaits its continuation, from COBOL-2002 on. The logical conversion joins the parts of a
    /// literal "before the application of replacing and conditional compilation actions" (§2002:6.4 p1), and a debugging line has the
    /// characteristics of a comment line only "After all COPY and REPLACE statements have been processed" (§2002:6.2.7 p3, §2002:6.3.4 p3).
    /// So to the conversion it is no comment line, with or without WITH DEBUGGING MODE: it is "the next line that is not a comment line or a
    /// blank line" (§2002:6.2.4 p5), and the line after it is not the continuation line. It cannot continue the literal of a source line
    /// either: §2002:6.4 GR5 makes it a new logical line. Hence:
    /// <list type="bullet">
    /// <item>a literal a floating indicator continues, on a source line: the line is refused (COBOL3473). Its text is dropped, so the one
    /// fault is reported once, and <see cref="ResolvePassedOver"/> reads the next line that holds text;</item>
    /// <item>a literal a floating indicator continues, on a DEBUGGING line: this line is its continuation line (§2002:6.1.2.1 SR6 is asked of
    /// it) and joins it, so both are comment without the clause. Under the clause both are source and §2002:6.4 GR5 makes two logical
    /// lines of them, so the line is noted and refused then;</item>
    /// <item>a literal left open on a source line, which only a fixed continuation indicator continues: the line is refused when such a
    /// continuation line follows it (<see cref="ContinueFixed"/>); without one the literal is not closed, which is the lexer's report.</item>
    /// </list>
    /// Returns false for a literal left open on a debugging line, which is read as it is below COBOL-2002. <paramref name="text"/> and
    /// <paramref name="spans"/> are the logical line of its own the debugging line is when nothing refuses it.</summary>
    private bool PassOver(string carrier, string programText, TextSite site, int indicatorColumn, string text, List<OriginSpan> spans)
    {
        Settle();
        bool latestIsDebugging = TextCarrier.DebugLine.IsLine(_lines[_latest]);
        if (latestIsDebugging && !_literal.AwaitsFloating) return false;
        var line = new PassedDebuggingLine(_lines.Count, carrier, programText, site, indicatorColumn);
        _lines.Add(carrier);
        _origins.Add([site.Span(file, 0, 0)]);
        if (latestIsDebugging)
        {
            gates.NoteDebuggingLineBetweenLiteralParts(file, site.Line, indicatorColumn);
            ContinueFloating(programText, FirstNonSpace(programText), site, fixedContinuation: false);
            return true;
        }
        if (_literal.AwaitsFloating) gates.OnDebuggingLineBetweenLiteralParts(file, site.Line, indicatorColumn, fixedForm);
        else
        {
            // Not refused yet: the line keeps its text until a fixed continuation line shows that the literal goes on past it.
            _lines[^1] = text;
            _origins[^1] = spans;
        }
        _passedOver.Add(line);
        return true;
    }

    /// <summary>The next line that holds text after debugging lines <see cref="PassOver"/> refused where a floating indicator continues the
    /// literal. One that begins with the literal's quotation symbol is read as its continuation, past the refused lines. Any other is no
    /// continuation line and is not reported as one: the first refused line stands where the continuation line belongs, so it is read as
    /// the continuation when it begins with that quotation symbol, and is reported for not doing so (COBOL2684, §2002:6.1.2.1 SR6)
    /// when it does not.</summary>
    private void ResolvePassedOver(char firstCharacter)
    {
        if (_passedOver.Count == 0 || !_literal.AwaitsFloating || firstCharacter == _literal.Quote) return;
        foreach (var line in _passedOver.ToArray())
        {
            if (!_literal.AwaitsFloating) return;
            int first = FirstNonSpace(line.ProgramText);
            if (line.ProgramText[first] == _literal.Quote)
                ContinueFloating(line.ProgramText, first, line.Site, fixedContinuation: false);
            else
            {
                gates.OnContinuationQuote(file, line.Site.Line, line.Site.Col(first), _literal.Quote);
                _literal = LiteralState.Outside;
            }
        }
    }

    /// <summary>ISO/IEC 1989:2002 clause 7.2.2 SR8 d): "A compiler directive may be specified anywhere in a compilation group
    /// ... except ... d) on a debugging line", COBOL8092 for a debugging line whose program text (the floating indicator
    /// already written as spaces) is a compiler-directive line. A fixed <c>D</c> line whose text begins <c>&gt;&gt;D</c> is
    /// the floating indicator on a fixed one (<see cref="CheckNoFloatingDebuggingOnFixedIndicator"/>), not a directive.</summary>
    private void CheckNoDirective(string programText, TextSite site)
    {
        if (!CompilerDirectiveLine.TryParse(programText, out _) || TryFloatingDebugging(programText, spaceFilled: true, out _)) return;
        gates.OnDirectiveOnDebuggingLine(file, site.Line, site.Col(FirstNonSpace(programText)));
    }

    /// <summary>The floating debugging indicator <c>&gt;&gt;D</c> (§2002:6.1.2 Table 1 row 4, "a debugging line when
    /// followed by at least one space character"; §2002:6.3.4 "A debugging line consists of a debugging indicator,
    /// optionally preceded by one or more space characters, followed by all successive character positions on the
    /// line"; §2002:6.1.2.1 SR7 "preceded on a line only by zero or more space characters"): where it stands in
    /// <paramref name="programText"/>, in either reference format, ISO/IEC 1989:2023 §2023:6.2.3.1 "Floating indicators
    /// may be used in fixed-form or free-form reference format".
    /// <paramref name="spaceFilled"/> is a fixed-form program-text area, which is space-filled to margin R
    /// (DOC-A.1-157): an indicator that ends the text is followed by spaces there, and in free form, which has no
    /// margin, it is not. The letter is read in either case, as the fixed indicator's is.</summary>
    public static bool TryFloatingDebugging(string programText, bool spaceFilled, out int at)
    {
        at = FirstNonSpace(programText);
        const string Indicator = CompilerDirectiveLine.Indicator + "D";
        if (at < 0 || !CobolNames.StartsWith(programText.AsSpan(at), Indicator)) return false;
        int next = at + Indicator.Length;
        return next < programText.Length ? programText[next] == ' ' : spaceFilled;
    }

    /// <summary>A line whose program text begins with the floating debugging indicator <c>&gt;&gt;D</c> is a
    /// debugging line, whichever reference format it is in: carried exactly as the fixed indicator's line is
    /// (<see cref="EmitDebugging"/>, docs/conformance D-DEBUG), so <c>DebuggingLineRewriter</c>, the
    /// PICMODE re-lex and the between-literal-parts rule treat the two spellings as one construct. The indicator is
    /// written as three spaces, so every character after it keeps its column. Gated by the registry row
    /// <c>floating-debugging-indicator-2002</c> (introduced 2002 with the floating indicators, obsolete at 2002,
    /// removed at 2014). Returns false, and does nothing, when the line is not one.</summary>
    public bool TryEmitFloatingDebugging(string programText, TextSite site, bool spaceFilled)
    {
        if (!TryFloatingDebugging(programText, spaceFilled, out int at)) return false;
        gates.OnFloatingDebuggingLine(file, site.Line, site.Col(at));
        EmitDebugging(TextCarrier.DebugLine.Text, string.Concat(programText.AsSpan(0, at), "   ", programText.AsSpan(at + 3)), site, site.Col(at));
        return true;
    }

    /// <summary>2002 clause 6.1.2.1 SR8: "A floating debugging indicator shall not be specified on a line that contains a
    /// fixed debugging indicator or a fixed continuation indicator": COBOL5770 for the fixed-form line whose
    /// indicator area holds <c>D</c> or the continuation hyphen and whose program text begins with <c>&gt;&gt;D</c>.
    /// The line is then read as its fixed indicator says.</summary>
    public void CheckNoFloatingDebuggingOnFixedIndicator(string programText, TextSite site)
    {
        if (TryFloatingDebugging(programText, spaceFilled: true, out int at))
            gates.OnFloatingDebuggingOnFixedIndicator(file, site.Line, site.Col(at));
    }

    /// <summary>One line of program text. <paramref name="text"/> is the program-text area, characters 8 through
    /// margin R of a fixed-form line, space-filled to margin R (DOC-A.1-157), or a whole free-form line, and
    /// <paramref name="site"/> where its first character stands in its physical line.
    /// <paramref name="fixedContinuation"/> is a fixed-form line whose indicator area holds the fixed continuation
    /// indicator; every other line is a source line, which is a continuation line all the same when the latest
    /// logical line ended in a floating literal continuation indicator (§2023:6.5 GR8).</summary>
    public void Add(string text, TextSite site, bool fixedContinuation)
    {
        if (fixedContinuation) gates.OnContinuation(file, site.Line);
        int first = FirstNonSpace(text);
        if (first < 0)
        {
            if (!fixedContinuation)
            {
                Classify(site, PhysicalLineKind.Blank);
                Discard(site);   // a blank line (§2023:6.3.6): discarded
            }
            else ContinueWithoutText(site);
            return;
        }
        if (CommentAt(text, first))
        {
            if (!fixedContinuation) Classify(site, PhysicalLineKind.Comment);
            ReportComment(text, first, site);
            Discard(site);                           // a comment line (§2023:6.5 GR2): discarded, never a join
            return;
        }
        // X3.23-1985: "Area A of a continuation line must be blank". A continuation line that continues
        // a directive is dropped below and diagnosed there.
        if (fixedContinuation && FixedFormLine.IsAreaAOffset(first) && !(_latest >= 0 && _latestIsDirective))
            gates.OnContinuationTextInAreaA(file, site.Line, site.Col(first));
        ResolvePassedOver(text[first]);
        if (_latest >= 0 && _latestIsDirective && (fixedContinuation || _literal.AwaitsFloating))
            DropDirectiveContinuation(site, site.Col(first));
        else if (_latest >= 0 && _literal.AwaitsFloating) ContinueFloating(text, first, site, fixedContinuation);
        else if (_latest >= 0 && fixedContinuation) ContinueFixed(text, first, site);
        else NewLine(text, site);
    }

    /// <summary>A line whose indicator area holds the hyphen and whose program-text area is all spaces. "A blank line is one that
    /// contains only space characters between margin C and margin R" (§2023:6.3.6; §2014:6.3.5; §2002:6.2.5; §1985:IV.7.2.3 "blank from
    /// margin C to margin R, inclusive"), and the indicator area lies between those margins, so this is no blank line to pass over: it
    /// is the continuation line.
    /// <list type="bullet">
    /// <item>A literal is being continued: the line's first nonblank character shall be the literal's quotation symbol, and it has
    /// none, whichever indicator says the literal goes on (COBOL2684). The literal stays open, so the line after it is read as the
    /// continuation the author meant and the one fault is reported once.</item>
    /// <item>The continued line ended on its literal's quotation symbol: nothing doubles it here, so it closed the literal, and a
    /// later continuation line follows a closed literal.</item>
    /// <item>Anything else is being continued (a word, a number, the text between complete words): the program-text area "may
    /// contain" all spaces under any indicator (§2023:6.3.4; §2014:6.3.3; §2002:6.2.3), and its content from the first nonblank
    /// character on, which is none, is appended (§2023:6.5 GR6b). The line is legal and adds nothing; the next continuation line
    /// still continues the latest logical line.</item>
    /// </list></summary>
    private void ContinueWithoutText(TextSite site)
    {
        if (_latest < 0 || _latestIsDirective || !_literal.InLiteral) return;
        if (_literal.PendingClose && !_literal.AwaitsFloating) _literal = LiteralState.Outside;
        else gates.OnContinuationWithoutQuote(file, site.Line, _literal.Quote);
    }

    /// <summary>§2023:7.3.3 SR1: a line that would continue a compiler directive line (a fixed-form hyphen in column 7, or
    /// the line after a floating literal continuation indicator that ended the directive) is diagnosed and not
    /// joined, so the directive keeps exactly what its own line says; the line takes its discarded slot, like a
    /// comment. A literal the directive left open is closed with it.</summary>
    private void DropDirectiveContinuation(TextSite site, int column)
    {
        gates.OnDirectiveContinued(file, site.Line, column);
        _literal = LiteralState.Outside;
        Discard(site);
    }

    /// <summary>§2023:6.5 GR5 / §2023:6.5 GR7: the program text is copied to the resultant group as a new logical line, after §2023:6.5 GR3
    /// (an inline comment is removed) and §2023:6.5 GR4 (a floating literal continuation indicator ends it). Trailing
    /// spaces are kept only while a literal is left open, where they are part of it (§2023:6.3.5).</summary>
    private void NewLine(string text, TextSite site)
    {
        var state = LiteralState.Outside;
        string kept = Scan(text, 0, ref state, site, onFixedLiteralContinuation: false);
        if (CobolSpace.IsBlank(kept))
        {
            Discard(site);
            return;
        }
        string line = state.InLiteral ? kept : kept.TrimSpacesEnd();
        bool directive = IsDirectiveLine(kept);
        if (directive && gates.HasCompilerDirectives) Classify(site, PhysicalLineKind.Directive);
        Emit(line, site.Spans(file, 0, 0, line.Length), state, directive);
    }

    /// <summary>Whether program text is a compiler directive line (§2023:7.3.3 SR2): the indicator preceded only by
    /// spaces, then a compiler-directive word.</summary>
    private static bool IsDirectiveLine(string text)
        => CompilerDirectiveLine.TryParse(text, out var directive) && CompilerDirectiveCatalog.IsDirective(directive.Word);

    /// <summary>§2023:6.5 GR8: the continuation line of a literal continued with a floating indicator. Its first nonblank
    /// character shall be the quotation symbol of the opening delimiter (§2023:6.2.3.2 SR6); the content after it is
    /// appended immediately to the right of the latest logical line, whose trailing spaces are literal content.</summary>
    private void ContinueFloating(string text, int first, TextSite site, bool fixedContinuation)
    {
        var state = _literal with { AwaitsFloating = false };
        // A hyphen in column 7 on the continuation line of a floating-continued literal is the second form of
        // continuation of that literal (§2023:6.2.3.2 SR4).
        if (fixedContinuation) gates.OnTwoContinuationForms(file, site.Line, FixedFormLine.IndicatorColumn);
        int contentAt = AfterOpeningQuote(text, first, state.Quote, site);
        string content = text[contentAt..];
        if (!fixedForm && PartIsEmpty(content, state.Quote))
            gates.OnEmptyLiteralPart(file, site.Line, site.Col(contentAt));
        Join(content, 0, state, site.At(contentAt), onFixedLiteralContinuation: fixedContinuation);
    }

    /// <summary>§2023:6.5 GR6: a fixed-form continuation line identified by the fixed continuation indicator.</summary>
    private void ContinueFixed(string area, int first, TextSite site)
    {
        var state = _literal;
        char firstChar = area[first];
        // The continued line ended on its literal's quotation symbol at margin R and the continuation does not begin
        // with one: that quotation symbol closed the literal, so this is the continuation of what follows it.
        if (state.PendingClose && firstChar != state.Quote) state = LiteralState.Outside;

        if (!state.InLiteral)
        {
            // §2023:6.5 GR6b: "the content of the program-text area, beginning with the first non-space character, is
            // appended immediately to the right of the last character in the latest logical line". Which element the break
            // divides is ContinuedCharacterString's answer, and what the edition says of breaking it is the gates'.
            TrimLatest();
            var head = LatestText;
            // §2023:7.3.3 SR1: the directive indicator on one line and its directive word, or the word's end, on the next is a
            // compiler directive that is not "specified on one line". That is the one fault of the join, which is kept, so the
            // directive the author meant is read. An indicator that is itself split is that fault (COBOL2496), below.
            bool completesDirective = gates.HasCompilerDirectives
                && head.TrimStart(' ').StartsWith(CompilerDirectiveLine.Indicator, StringComparison.Ordinal)
                && IsDirectiveLine(string.Concat(head, area.AsSpan(first)));
            if (completesDirective) gates.OnDirectiveContinued(file, site.Line, site.Col(first));
            else if (!head.IsEmpty)
            {
                char prev = head[^1];
                ReportBrokenElement(area[first..], site);
                // §2023:6.2.3.2 SR3 / §2023:6.3.5 p6: "All characters composing any multiple-character separator or
                // multiple-character indicator shall be specified on the same line", the join would spell a
                // token nobody wrote on one line.
                foreach (var indicator in MultipleCharacterFloatingIndicators)
                    if (prev == indicator[0] && area.AsSpan(first).StartsWith(indicator.AsSpan(1), StringComparison.Ordinal))
                        gates.OnSplitFloatingIndicator(file, site.Line, indicator);
                foreach (var token in MultipleCharacterSeparators)
                    if (prev == token[0] && area.AsSpan(first).StartsWith(token.AsSpan(1), StringComparison.Ordinal)
                        && (token != InvocationOperator || CanBeInvocationOperator(head, area.AsSpan(first))))
                        gates.OnSplitSeparator(file, site.Line, token);
            }
            Join(area[first..], 0, LiteralState.Outside, site.At(first), onFixedLiteralContinuation: false);
            _latestIsDirective |= completesDirective;
            return;
        }

        // The literal goes on past the debugging lines passed over since the line it was left open on: each is refused, its text dropped.
        foreach (var passed in _passedOver)
        {
            gates.OnDebuggingLineBetweenLiteralParts(file, passed.Site.Line, passed.IndicatorColumn, fixedForm);
            _lines[passed.Slot] = passed.Carrier;
            _origins[passed.Slot] = [passed.Site.Span(file, 0, 0)];
        }

        // A continued literal. §2023:6.3.5 p5: "National literals may be continued only with a floating literal
        // continuation indicator"; §2023:6.2.3.2 SR4: one form of continuation per literal.
        if (state.Opening.IsNational) gates.OnNationalFixedContinuation(file, site.Line);
        if (state.Form == ContinuationForm.Floating) gates.OnTwoContinuationForms(file, site.Line, FixedFormLine.IndicatorColumn);
        state = state with { Form = ContinuationForm.Fixed };

        if (state.PendingClose)
        {
            // The continued line ended on its literal's quotation symbol at margin R and the continuation's first
            // character is that quotation symbol: it is the second half of a doubled quotation symbol (content), and a
            // quotation symbol right after it is the continuation's own opening one, which is stripped.
            // The stripped opening quotation symbol leaves a seam in the content: the text after it is at its own column.
            bool stripped = first + 1 < area.Length && area[first + 1] == state.Quote;
            string content = stripped ? area[first] + area[(first + 2)..] : area[first..];
            Join(content, 1, state with { PendingClose = false }, site.At(first), onFixedLiteralContinuation: true,
                seam: stripped ? (1, site.At(first + 2)) : null);
            return;
        }
        int contentAt = AfterOpeningQuote(area, first, state.Quote, site);
        Join(area[contentAt..], 0, state, site.At(contentAt), onFixedLiteralContinuation: true);
    }

    /// <summary>Report the element the break between the latest logical line and
    /// <paramref name="tail"/> (what the hyphen's line appends to it) divides. The logical lines before it are read back to two
    /// words, which say whether a PICTURE character-string begins the latest one.</summary>
    private void ReportBrokenElement(string tail, TextSite site)
    {
        var (before, carrier, read) = _read ??= WordsBefore();
        var head = LatestText[carrier..];
        int from = read.At - before.Length;   // where the text still to be read begins in the latest logical line
        string rest = from >= 0 ? string.Concat(head[from..], tail) : string.Concat(before.AsSpan(read.At), head, tail);
        var (element, text) = ContinuedCharacterString.At(rest, before.Length + head.Length - read.At, ref read);
        _read = (before, carrier, read);
        gates.OnBrokenElement(file, site.Line, element, text);
    }

    /// <summary>The program text of the logical lines before the latest one, back to two words, and the length of the latest one's debugging-line carrier.</summary>
    private (string Before, int Carrier, ContinuedCharacterString.Reading Read) WordsBefore()
    {
        string before = "";
        for (int i = _latest - 1, words = 0; i >= 0 && words < 2; i--)
        {
            if (TextCarrier.At(_lines[i], 0) is { BodyIsProgramText: false } || IsDirectiveLine(_lines[i])) continue;
            string line = TextCarrier.DebugLine.Strip(_lines[i]);
            words += line.Split(' ', StringSplitOptions.RemoveEmptyEntries).Length;
            before = line + " " + before;
        }
        Settle();
        return (before, _lines[_latest].Length - TextCarrier.DebugLine.Strip(_lines[_latest]).Length, default);
    }

    private void TrimLatest()
    {
        int kept = LatestText.TrimEnd(' ').Length;
        if (kept == _joined.Count) return;
        _joined.RemoveRange(kept, _joined.Count - kept);
        _joinedSinceSettled = true;
    }

    /// <summary>The index in <paramref name="text"/> of the first character of a literal's continuation: the one after
    /// the continuation line's initial quotation symbol, which shall be <paramref name="quote"/> (§2023:6.2.3.2 SR6; §2023:6.3.5
    /// 2); §2023:6.4.2). A different first character is diagnosed (COBOL2684) and read the way the standard's rule would
    /// have it were it correct: another quotation symbol is dropped like the right one, anything else is content.</summary>
    private int AfterOpeningQuote(string text, int first, char quote, TextSite site)
    {
        char c = text[first];
        if (c == quote) return first + 1;
        gates.OnContinuationQuote(file, site.Line, site.Col(first), quote);
        return CobolSourceText.IsQuotationSymbol(c) ? first + 1 : first;
    }

    /// <summary>Append <paramref name="content"/> to the latest logical line after §2023:6.5 GR3
    /// and GR4 have been applied to the appended text, scanned from <paramref name="scanFrom"/> with
    /// <paramref name="state"/> carried in. <paramref name="site"/> is where the content's first character stands
    /// (the appended text keeps its own physical line and column) and <paramref name="seam"/>, when
    /// the content is not one run of its line, the index in it where the rest stands elsewhere.</summary>
    private void Join(string content, int scanFrom, LiteralState state, TextSite site,
        bool onFixedLiteralContinuation, (int At, TextSite Site)? seam = null)
    {
        string kept = Scan(content, scanFrom, ref state, site, onFixedLiteralContinuation);
        int head = _joined.Count;
        _joined.AddRange(kept.AsSpan());
        _joinedSinceSettled = true;
        if (!state.InLiteral) TrimLatest();
        // The stretches the head lost to a trim (or an earlier join that kept no character) map nothing now.
        var spans = _origins[_latest];
        for (int k = spans.Count - 1; k >= 0 && spans[k].ResultColumn >= head && (k > 0 || head == 0); k--) spans.RemoveAt(k);
        if (seam is { } cut && cut.At < kept.Length)
        {
            spans.AddRange(site.Spans(file, head, 0, cut.At));
            spans.AddRange(cut.Site.Spans(file, head + cut.At, 0, kept.Length - cut.At));
        }
        else spans.AddRange(site.Spans(file, head, 0, kept.Length));
        _literal = state;
        _passedOver.Clear();
    }

    /// <summary>§2023:6.5 GR3 and §2023:6.5 GR4 over a piece of program text, scanned from <paramref name="scanFrom"/> with
    /// <paramref name="state"/> carried in and left as it is at the end of the piece: an inline comment is removed,
    /// and a floating literal continuation indicator ends the program text before it (the literal stays open for the
    /// next line, §2023:6.5 GR8). Returns the text that remains. <paramref name="onFixedLiteralContinuation"/>: the piece stands on a
    /// line whose column 7 hyphen continues a literal, the "fixed literal continuation indicator" of §2023:6.2.3.2 SR5. A hyphen that
    /// continues anything else (§2023:6.5 GR6b; a COBOL word at 2002 and 2014, §2002:6.2.4 p2) is a fixed continuation indicator but
    /// not that one, so a literal written on its line may end in a floating indicator.</summary>
    private string Scan(string text, int scanFrom, ref LiteralState state, TextSite site, bool onFixedLiteralContinuation)
    {
        var stop = ScanProgramText(text.AsSpan(scanFrom), ref state, readsComments: ReadsComments);
        int at = scanFrom + stop.At;
        switch (stop.Kind)
        {
            case ScanStopKind.Comment:
                ReportComment(text, at, site);
                Discard(site, at, SourceTextClass.Comment);
                return text[..at];
            case ScanStopKind.FloatingContinuation:
                // The introduction gate is asked in fixed form only, as the floating comment indicator's is (see
                // ReportComment): free form is itself a 2002 introduction and this is its only continuation.
                if (fixedForm) gates.OnFloatingLiteralContinuation(file, site.Line, site.Col(at));
                if (stop.CommentFollows) gates.OnCommentAfterFloatingContinuation(file, site.Line, site.Col(at));
                // Never on a line whose hyphen continues a literal (§2023:6.2.3.2 SR5). A literal continued both ways (SR4) is found where
                // the second form is written: by ContinueFloating (a hyphen in column 7 after a floating indicator) and
                // by ContinueFixed (a hyphen after a literal a floating indicator continued before).
                if (onFixedLiteralContinuation) gates.OnFloatingOnFixedContinuation(file, site.Line, site.Col(at));
                // A literal opened in this text with no content before the indicator (a carried-in literal's part is
                // ContinueFloating's PartIsEmpty).
                if (!fixedForm && stop.LiteralStart >= 0 && scanFrom + stop.LiteralStart == at)
                    gates.OnEmptyLiteralPart(file, site.Line, site.Col(at));
                state = state with { AwaitsFloating = true, Form = ContinuationForm.Floating };
                return text[..at];
            case ScanStopKind.Directive:
                // §2023:7.3.3 SR2: a compiler directive is preceded only by spaces. The directive and the rest of the line
                // are not program text (they are what the author meant as a directive) so they are cut, and the
                // parser does not add a second, nameless error for the stray indicator.
                gates.OnDirectiveAfterProgramText(file, site.Line, site.Col(at));
                return text[..at];
            default:
                return text;
        }
    }

    /// <summary>A comment indicator recognized at <paramref name="at"/> of <paramref name="text"/> (whose place in
    /// the physical line is <paramref name="site"/>): the introduction gate, and §2023:6.2.3.2
    /// SR2 "The floating comment indicator of an inline comment shall be preceded by a separator space". The start of
    /// the program text is preceded by an implied space: §2023:6.3.5 "If there is no fixed continuation indicator in a
    /// line, a space is implied before the first nonblank character in the line", and in free form §2023:6.4.2 "The last
    /// nonblank character of each line is treated as if it were followed by a space".
    /// <para>The introduction gate is asked in fixed form only. Fixed form is the one reference format a COBOL-85
    /// source can be written in, and there the fixed indicators <c>*</c> and <c>/</c> are its comments; free form is
    /// itself a COBOL-2002 introduction that Wise Owl COBOL reaches below 2002 only through its documented
    /// <c>--source-format free|auto</c> selection (docs/conformance DOC-A.1-158), and a free-form
    /// source has no comment but the floating one, so gating it there would gate the extension's only comment rather
    /// than a construct.</para></summary>
    private void ReportComment(string text, int at, TextSite site)
    {
        if (fixedForm) gates.OnFloatingComment(file, site.Line, site.Col(at));
        if (at > 0 && text[at - 1] != ' ') gates.OnUnseparatedFloatingComment(file, site.Line, site.Col(at));
    }

    /// <summary>A new logical line: the §2023:6.5 GR6 / §2023:6.5 GR8 join target from now on.</summary>
    private void Emit(string text, List<OriginSpan> spans, LiteralState state, bool isDirective)
    {
        Settle();
        _joined.Clear();
        _joined.AddRange(text.AsSpan());
        _read = null;
        _lines.Add(text);
        _origins.Add(spans);
        _latest = _lines.Count - 1;
        _literal = state;
        _latestIsDirective = isDirective;
        _passedOver.Clear();
    }

    /// <summary>The multiple-character floating indicators whose characters are never literal content (§2023:6.2.3.1): the
    /// comment indicator and the compiler directive indicator. §2023:6.2.3.2 SR3 requires each on one line.</summary>
    private static readonly string[] MultipleCharacterFloatingIndicators =
        [CobolSourceText.CommentIndicator, CompilerDirectiveLine.Indicator];

    /// <summary>The multiple-character separator and the invocation operator that §2023:6.3.5 p6 requires on one line: the
    /// pseudo-text delimiter (§2023:8.3.5 SR6) and the invocation operator <c>::</c>, which §2023:8.3.5 7) names.</summary>
    private static readonly string[] MultipleCharacterSeparators = ["==", InvocationOperator];

    private const string InvocationOperator = "::";

    /// <summary>Whether two colons, one ending <paramref name="head"/> and one beginning <paramref name="next"/>, can be the invocation
    /// operator, "which shall be immediately preceded and followed by a separator space" (§2023:8.7.4), at an edition that has
    /// it. Two colons with text on both sides (<c>:A:</c> continued by <c>:B:</c>, the tags of a COPY REPLACING operand) are no
    /// operator but two separators, each on one line.</summary>
    private bool CanBeInvocationOperator(ReadOnlySpan<char> head, ReadOnlySpan<char> next) => gates.HasInvocationOperator
        && (head.Length == 1 || head[^2] == ' ' || next.Length == 1 || next[1] == ' ');

    /// <summary>The form of continuation a literal has been continued with so far (§2023:6.2.3.2 SR4: "A given literal shall
    /// not be continued with more than one form of continuation").</summary>
    private enum ContinuationForm { None, Fixed, Floating }

    /// <summary>The literal state at a point of program text: outside any literal (<see cref="Quote"/> is NUL), or inside
    /// one whose opening delimiter was <see cref="Opening"/>, with quotation symbol <see cref="Quote"/> (§2023:8.3.5 SR5); the
    /// opening delimiter says whether it is a national literal, which §2023:6.3.5 p5 lets only the floating form continue.
    /// <see cref="PendingClose"/> is set when the last character
    /// scanned was that quotation symbol, which either closes the literal or is the first half of a doubled quotation
    /// symbol: the next character decides, and in fixed form it may be on the continuation line.
    /// <see cref="AwaitsFloating"/> is set when the line ended in a floating literal continuation indicator, so the
    /// next line that is not a comment or blank line is the literal's continuation line (§2023:6.5 GR8).</summary>
    private readonly record struct LiteralState(char Quote, bool PendingClose, OpeningDelimiter Opening, ContinuationForm Form,
        bool AwaitsFloating)
    {
        public static LiteralState Outside => default;
        public bool InLiteral => Quote != '\0';
    }

    /// <summary>What ended a literal-aware scan of program text: its end, a floating comment indicator (§2023:6.2.3.1), a
    /// floating literal continuation indicator (§2023:6.2.3.1), or a compiler directive written after program text
    /// (§2023:7.3.3 SR2).</summary>
    private enum ScanStopKind { End, Comment, FloatingContinuation, Directive }

    /// <summary>Where and why <see cref="ScanProgramText"/> stopped. <see cref="At"/> is the index of the comment
    /// indicator, or of the quotation symbol of the continuation indicator, in the scanned text.
    /// <see cref="CommentFollows"/>: a comment indicator follows the continuation indicator on the line.
    /// <see cref="LiteralStart"/>: the index of the first content character of the literal the indicator continues, or -1
    /// when that literal was opened before the scanned text.</summary>
    private readonly record struct ScanStop(ScanStopKind Kind, int At, bool CommentFollows = false, int LiteralStart = 0);

    /// <summary>
    /// The §2023:6.5 conversion's literal-aware scan of a piece of program text: starting in
    /// <paramref name="state"/>, find the first floating comment indicator <c>*&gt;</c> that begins an inline comment
    /// or comment line (§2023:6.2.3.1) outside any literal, the floating literal continuation indicator (the opening
    /// quotation symbol followed by a hyphen) that ends the line inside a literal (§2023:6.2.3.1, §2023:6.5 GR4), or a compiler
    /// directive written after program text; leaving <paramref name="state"/> as it is at that point (or at the end of
    /// the text). Where a literal opens and closes, and what a comment indicator is, are
    /// <see cref="CobolSourceText"/>'s: a literal ends only at the quotation symbol that opened it, a
    /// doubled one being content, so a quotation symbol or <c>*&gt;</c> inside a literal is literal content, and a
    /// quotation symbol inside a comment never opens one. What this scan adds is the state a literal carries across a
    /// line end: a quotation symbol that ends the text either closed its literal or is the first half of a doubled one,
    /// and the next text's first character decides (<see cref="LiteralState.PendingClose"/>).
    /// </summary>
    private static ScanStop ScanProgramText(ReadOnlySpan<char> text, ref LiteralState state, bool readsComments)
    {
        int literalStart = state.InLiteral ? -1 : 0;   // -1: the literal was opened before this text
        int i = 0;
        if (state.PendingClose && text.Length > 0)
        {
            if (text[0] == state.Quote)
            {
                state = state with { PendingClose = false };   // a doubled quotation symbol: content
                i = 1;
            }
            else state = LiteralState.Outside;                  // the quotation symbol closed the literal
        }
        while (i < text.Length)
        {
            if (state.InLiteral)
            {
                int closing = CobolSourceText.ClosingDelimiterAt(text, i, state.Quote);
                if (closing == text.Length) break;              // the literal runs on past this text
                if (ContinuationIndicatorEnds(text, closing, out bool commentFollows))
                    return new ScanStop(ScanStopKind.FloatingContinuation, closing, commentFollows, literalStart);
                if (closing == text.Length - 1)
                {
                    state = state with { PendingClose = true }; // the next text's first character decides
                    break;
                }
                state = LiteralState.Outside;
                i = closing + 1;
            }
            else if (CobolSourceText.TryOpeningDelimiterAt(text, i, out var opening))
            {
                int quote = i + opening.PrefixLength;
                state = new LiteralState(text[quote], false, opening, ContinuationForm.None, false);
                literalStart = quote + 1;
                i = quote + 1;
            }
            else if (readsComments && CobolSourceText.CommentIndicatorAt(text, i))
                return new ScanStop(ScanStopKind.Comment, i);
            else if (CompilerDirectiveLine.IndicatorAt(text, i) && DirectiveAfterText(text, i))
                return new ScanStop(ScanStopKind.Directive, i);
            else i++;
        }
        return new ScanStop(ScanStopKind.End, text.Length);
    }

    /// <summary>Whether the compiler directive indicator at <paramref name="indicator"/> follows program text on its line
    /// and heads a compiler directive: the §2023:6.2.3.1 indicator "followed by a compiler-directive word - with or without an
    /// intervening space", the word being one the directive catalog knows (the same recognition every directive stage uses,
    /// <see cref="CompilerDirectiveLine"/>). A directive line proper (the indicator preceded only by spaces) is left
    /// alone: it is §2023:7.3's, not this pass's.</summary>
    private static bool DirectiveAfterText(ReadOnlySpan<char> text, int indicator)
    {
        // Program text before the indicator, but a line that begins with a directive is a directive line: what follows
        // its word is that directive's operand or comment-text (§2023:7.3.19.3 SR1: PAGE's "may contain any character"), so a
        // `>>` inside it is text, not a second directive.
        var before = text[..indicator].TrimStart(' ');
        return !before.IsEmpty && !before.StartsWith(CompilerDirectiveLine.Indicator, StringComparison.Ordinal)
               && CompilerDirectiveLine.TryParse(text[indicator..].ToString(), out var directive)
               && CompilerDirectiveCatalog.IsDirective(directive.Word);
    }

    /// <summary>Whether the quotation symbol at <paramref name="quote"/> and the hyphen after it are the floating literal
    /// continuation indicator that ends the line (§2023:6.4.2: "The continuation indicator may optionally be followed by one
    /// or more spaces", and, only to be diagnosed, by an inline comment, §2023:6.3.7.3). A hyphen followed by anything else
    /// is a closed literal and a minus sign, which the separator rule of §2023:8.3.5 SR5 reports.</summary>
    private static bool ContinuationIndicatorEnds(ReadOnlySpan<char> text, int quote, out bool commentFollows)
    {
        commentFollows = false;
        if (quote + 1 >= text.Length || text[quote + 1] != '-') return false;
        var rest = text[(quote + 2)..].TrimStart(' ');
        if (rest.IsEmpty) return true;
        return commentFollows = rest.StartsWith(CobolSourceText.CommentIndicator, StringComparison.Ordinal);
    }

    /// <summary>Whether a continuation line's content (the text after its initial quotation symbol) holds no literal
    /// content: it ends the literal at once, or continues it with the indicator at once (§2023:6.4.2 "At least one … of the
    /// literal content shall be specified on the continued line and on each continuation line").</summary>
    private static bool PartIsEmpty(string content, char quote)
    {
        if (content.Length == 0) return true;
        if (content[0] != quote) return false;
        return content.Length == 1 || content[1] != quote;
    }

    /// <summary>The index of the first non-space character of <paramref name="s"/>, or -1.</summary>
    internal static int FirstNonSpace(string s)
    {
        for (int i = 0; i < s.Length; i++)
            if (s[i] != ' ') return i;
        return -1;
    }
}
