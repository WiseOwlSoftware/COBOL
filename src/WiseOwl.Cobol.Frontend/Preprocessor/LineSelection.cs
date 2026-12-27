// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Expressions;
using WiseOwl.Cobol.Runtime.Values.Numeric;

namespace WiseOwl.Cobol.Frontend.Preprocessor;

/// <summary>
/// Line selection: the nesting of the
/// <c>&gt;&gt;IF/&gt;&gt;ELSE/&gt;&gt;END-IF</c> (ISO §2023:7.3.16) and
/// <c>&gt;&gt;EVALUATE/&gt;&gt;WHEN/&gt;&gt;END-EVALUATE</c> (§2023:7.3.13) directives of one text-manipulation run, which decides
/// whether the lines of the text now being read are in a compiled branch. The operands are read and evaluated by
/// <see cref="DirectiveEvaluator"/>; every violation of a directive's general format is reported here (COBOL2649).
/// </summary>
internal sealed class LineSelection(EditionInfo edition, FlagState.Scan flagScan, DirectiveEvaluator evaluator, DirectiveDiagnostics diag)
{
    private readonly Stack<Frame> _stack = new();
    // the library-text identity of the text now being walked (1 = the source text, then one
    // fresh id per incorporated copybook), which every frame records when it opens.
    private int _textCounter;
    private int _currentText;

    // The EVALUATE and IF directives' general formats and syntax rules at the edition in force, without the "ISO " prefix.
    private string EvaluateFormat => edition.CiteFrom2002("§2002:7.2.10.1", "§2023:7.3.13.2", y2014: "§2014:7.3.10.1");

    private string EvaluateRule(string sr) =>
        edition.CiteFrom2002($"§2002:7.2.10.2 {sr}", $"§2023:7.3.13.3 {sr}", y2014: $"§2014:7.3.10.2 {sr}");

    private string IfFormat => edition.CiteFrom2002("§2002:7.2.13.1", "§2023:7.3.16.2", y2014: "§2014:7.3.14.1");

    private string IfRule(string sr) =>
        edition.CiteFrom2002($"§2002:7.2.13.2 {sr}", $"§2023:7.3.16.3 {sr}", y2014: $"§2014:7.3.14.2 {sr}");

    /// <summary>Whether a line written here is in a compiled branch of every directive open around it.</summary>
    public bool Emitting => _stack.Count == 0 || _stack.Peek().Emitting;

    /// <summary>Begin a text. §2023:7.3.16.3 SR7 / §2023:7.3.13.3 SR9: every text the driver renders (the source text and
    /// each incorporated copybook) is one library text, and the directives opened in it shall be closed in it. Returns its
    /// identity (1 for the source text) and that of the text around it, which <see cref="LeaveText"/> takes back.</summary>
    public (int Text, int Outer) EnterText()
    {
        int outer = _currentText;
        _currentText = ++_textCounter;
        return (_currentText, outer);
    }

    /// <summary>End the text <paramref name="textId"/> and return to <paramref name="outerText"/>. A directive opened in this text
    /// and still open at its end is unclosed: the source text is a compilation group's end, a copybook's end is the end of its
    /// library text (§2023:7.3.16.3 SR7, §2023:7.3.13.3 SR9). It is popped, so the text that follows the COPY is judged against
    /// the frames it opened itself.</summary>
    public void LeaveText(int textId, int outerText)
    {
        while (_stack.Count > 0 && _stack.Peek().TextId == textId)
        {
            var open = _stack.Pop();
            diag.At = open.Start;
            diag.Structure($"the >>{(open.Kind == FrameKind.If ? "IF" : "EVALUATE")} opened at {DescribeStart(open)} is not closed "
                + $"by >>{(open.Kind == FrameKind.If ? "END-IF" : "END-EVALUATE")} in the same "
                + (textId == 1 ? "source text" : "library text")
                + (open.Kind == FrameKind.If ? $" (ISO {IfFormat}, {IfRule("SR7")})"
                    : $" (ISO {EvaluateFormat}, {EvaluateRule("SR9")})"));
        }
        _currentText = outerText;
    }

    /// <summary>A line that is no directive line, <paramref name="trimmed"/>, stands here.</summary>
    public void MeetText(string trimmed)
    {
        // §2023:7.3.13.2: `>> EVALUATE` is followed directly by its first `>> WHEN`, text-1 belongs to a WHEN phrase,
        // so program text between the two belongs to no phrase of the format (a blank line is no text, a blank debugging line included).
        if (!LogicalLineConverter.HoldsNoProgramText(trimmed) && _stack.Count > 0 && _stack.Peek() is { Phase: FramePhase.EvaluateBeforeWhen } before
            && !before.TextBeforeWhenReported)
        {
            before.TextBeforeWhenReported = true;
            diag.Structure($"text follows the >>EVALUATE opened at {DescribeStart(before)} before its first >>WHEN — "
                + "text-1 belongs to a >>WHEN phrase and the general format writes no text between "
                + $">>EVALUATE and its first >>WHEN (ISO {EvaluateFormat})");
        }
    }

    /// <summary><c>&gt;&gt;IF</c> at <paramref name="at"/>, its operand <paramref name="rest"/>.</summary>
    public void OpenIf(string rest, SourceLocation at)
    {
        bool parentActive = Emitting;
        bool cond = evaluator.EvaluateCceText(rest, ">>IF", compiled: parentActive) && parentActive;   // an omitted one is asked its rules (§2023:7.2.1), and selects nothing
        _stack.Push(new Frame { Kind = FrameKind.If, Phase = FramePhase.IfThen, TextId = _currentText,
            ParentActive = parentActive, Emitting = cond, BranchTaken = cond, Start = at });
    }

    /// <summary><c>&gt;&gt;ELSE</c>.</summary>
    public void Else()
    {
        if (PhraseFrame(FrameKind.If, "ELSE") is { } ifFrame)
        {
            if (ifFrame.Phase == FramePhase.IfElse)
                diag.Structure($">>ELSE: the >>IF opened at {DescribeStart(ifFrame)} already has its >>ELSE — "
                    + $"the general format writes at most one (ISO {IfFormat})");
            else
            {
                ifFrame.Phase = FramePhase.IfElse;
                ifFrame.Emitting = ifFrame.ParentActive && !ifFrame.BranchTaken;   // the ELSE body emits only if no prior branch did
            }
        }
    }

    /// <summary><c>&gt;&gt;END-IF</c>.</summary>
    public void EndIf()
    {
        if (PhraseFrame(FrameKind.If, "END-IF") is not null) _stack.Pop();
    }

    /// <summary><c>&gt;&gt;EVALUATE</c> at <paramref name="at"/>, its selection subject <paramref name="rest"/>: Format 1 is
    /// <c>&gt;&gt;EVALUATE selection-subject</c>, Format 2 <c>&gt;&gt;EVALUATE TRUE</c>.</summary>
    public void OpenEvaluate(string rest, SourceLocation at)
    {
        bool parentActive = Emitting;
        var f = new Frame { Kind = FrameKind.Evaluate, Phase = FramePhase.EvaluateBeforeWhen, TextId = _currentText,
            ParentActive = parentActive, Emitting = false, BranchTaken = false,
            Start = at, EvaluateFlagOn = flagScan.IsOn(FlagOption.Flag14Evaluate) };   // FLAG-14 c anchor (§2023:7.3.15.4 GR4c)
        string subj = rest.TrimSpaces();
        if (CobolKeywords.Same(subj, "TRUE")) f.TruthForm = true;
        else f.Subject = evaluator.EvaluateOperandText(subj, ">>EVALUATE", compiled: parentActive);
        _stack.Push(f);
    }

    /// <summary><c>&gt;&gt;WHEN</c>, its operand <paramref name="rest"/>, on the line <paramref name="line"/> of
    /// <paramref name="origin"/> whose indicator is at <paramref name="at"/>.</summary>
    public void When(string rest, string line, LineOrigin origin, SourceLocation at)
    {
        if (PhraseFrame(FrameKind.Evaluate, "WHEN") is { } evalFrame)
        {
            string obj = rest.TrimSpaces();
            // §2023:7.3.13.3 SR5/SR6: `>>WHEN OTHER` is specified entirely on its line, OTHER and nothing else.
            bool isOther = DirectivePhrase.Begins(obj, "OTHER", out string afterOther);
            if (isOther)
            {
                if (afterOther.Length > 0)
                {
                    diag.At = origin.Locate(line.LastIndexOf(afterOther, StringComparison.Ordinal));   // at the text itself
                    diag.Structure($">>WHEN OTHER: '{afterOther}' follows OTHER on the directive line — "
                        + ">>WHEN OTHER shall be specified entirely on its line and text-2 shall begin on a new line "
                        + $"(ISO {EvaluateRule("SR5, SR6")})");
                    diag.At = at;
                }
                if (evalFrame.Phase == FramePhase.EvaluateOther)
                    diag.Structure($">>WHEN OTHER: the >>EVALUATE opened at {DescribeStart(evalFrame)} already has its "
                        + $">>WHEN OTHER — the general format writes at most one, after every >>WHEN (ISO {EvaluateFormat})");
            }
            else if (evalFrame.Phase == FramePhase.EvaluateOther)
                diag.Structure($">>WHEN: follows the >>WHEN OTHER of the >>EVALUATE opened at {DescribeStart(evalFrame)} — "
                    + $">>WHEN OTHER is the last phrase before >>END-EVALUATE (ISO {EvaluateFormat})");
            // FLAG-14 c EVALUATE: record the syntactic presence of a >>WHEN / >>WHEN OTHER (independent of which
            // branch emits), GR4 c flags a directive containing both.
            if (isOther) evalFrame.SawWhenOther = true; else evalFrame.SawWhen = true;
            if (isOther)
            {
                evalFrame.Phase = FramePhase.EvaluateOther;
                evalFrame.Emitting = evalFrame.ParentActive && !evalFrame.BranchTaken;     // OTHER fires only if nothing matched
                evalFrame.BranchTaken |= evalFrame.Emitting;                               // a mis-ordered later WHEN cannot re-select
            }
            else
            {
                if (evalFrame.Phase == FramePhase.EvaluateBeforeWhen) evalFrame.Phase = FramePhase.EvaluateWhen;
                // §2023:7.3.13.3 SR3/SR11/SR12/SR14-16 are properties of every >>WHEN of the directive, not of the
                // branch §2023:7.3.13.4 GR4 selects: the operand is parsed and category-checked
                // whenever the directive itself is being compiled; only the emit decision is gated on an earlier match.
                // A directive in an omitted branch is asked them of its written form, and selects nothing.
                bool compiled = evalFrame.ParentActive;
                bool match = evalFrame.TruthForm
                    ? evaluator.EvaluateCceText(obj, ">>WHEN", compiled)   // Format 2: constant-conditional-expression
                    : MatchWhen(ref evalFrame.Subject, obj, compiled);   // Format 1: subject = object [THRU object3]
                evalFrame.Emitting = match && evalFrame.ParentActive && !evalFrame.BranchTaken;
                if (evalFrame.Emitting) evalFrame.BranchTaken = true;
            }
        }
    }

    /// <summary><c>&gt;&gt;END-EVALUATE</c>.</summary>
    public void EndEvaluate()
    {
        if (PhraseFrame(FrameKind.Evaluate, "END-EVALUATE") is { } endFrame)
        {
            // The braces of >>WHEN carry an ellipsis: one is written at least, and >>WHEN OTHER is another phrase.
            if (!endFrame.SawWhen)
                diag.Structure($">>END-EVALUATE: the >>EVALUATE opened at {DescribeStart(endFrame)} has no >>WHEN "
                    + $"{(endFrame.SawWhenOther ? "before its >>WHEN OTHER " : "")}— "
                    + $"the general format writes one or more (ISO {EvaluateFormat})");
            // FLAG-14 c EVALUATE (§2023:7.3.15.4 GR4 c; E.2 item 8): flag the directive when it carried both a >>WHEN
            // and a >>WHEN OTHER and FLAG-14 EVALUATE was ON at the >>EVALUATE line.
            if (endFrame.SawWhen && endFrame.SawWhenOther && endFrame.EvaluateFlagOn)
                diag.FlagWarning(FlagOption.Flag14Evaluate, "the >>EVALUATE directive", endFrame.Start);
            _stack.Pop();
        }
    }

    /// <summary>The frame a phrase directive (<c>&gt;&gt;ELSE</c>, <c>&gt;&gt;END-IF</c>, <c>&gt;&gt;WHEN</c>,
    /// <c>&gt;&gt;END-EVALUATE</c>) belongs to (the top frame when it is of <paramref name="kind"/>) or null after
    /// reporting that there is none (§2023:7.3.16.2 / §2023:7.3.13.2: a phrase follows its own opening directive). A phrase
    /// written in a different library text from its opening directive is reported too, but the frame is still
    /// returned so the stack keeps the nesting the source wrote (§2023:7.3.16.3 SR7, §2023:7.3.13.3 SR9).</summary>
    private Frame? PhraseFrame(FrameKind kind, string word)
    {
        string opener = kind == FrameKind.If ? "IF" : "EVALUATE";
        if (_stack.Count == 0 || _stack.Peek().Kind != kind)
        {
            diag.Structure($">>{word} has no open >>{opener} directive to belong to"
                + (_stack.Count > 0 ? $" (the innermost open directive is the >>{(_stack.Peek().Kind == FrameKind.If ? "IF" : "EVALUATE")} "
                    + $"opened at {DescribeStart(_stack.Peek())})" : "")
                + (kind == FrameKind.If ? $" (ISO {IfFormat})" : $" (ISO {EvaluateFormat})"));
            return null;
        }
        var f = _stack.Peek();
        if (f.TextId != _currentText)
            diag.Structure($">>{word} is written in a different library text from the >>{opener} opened at {DescribeStart(f)} — "
                + "the phrases of one directive shall all be in the same library text or all in source text"
                + (kind == FrameKind.If ? $" (ISO {IfRule("SR7")})" : $" (ISO {EvaluateRule("SR9")})"));
        return f;
    }

    private static string DescribeStart(Frame f) => $"{f.Start.FileName} line {f.Start.Line + 1}";

    /// <summary>Format-1 WHEN match (§2023:7.3.13.4 GR4): subject == object, or (with THROUGH/THRU) the subject in the
    /// inclusive numeric range [object, object3] (SR12, a range requires numeric operands). Non-numeric equality
    /// is category-aware and length-sensitive (GR7).</summary>
    /// <param name="subject">The selection subject. One a compilation-variable-name in left-out text decides takes the category of
    /// the first object that has one, since every object is of the subject's category (§2023:7.3.13.3 SR11).</param>
    /// <param name="whenText">The operand text of the WHEN directive: one object, or two joined by THROUGH or THRU.</param>
    /// <param name="compiled">The directive is in a compiled branch; the operand of one that is not is asked the rules of its written
    /// form alone.</param>
    private bool MatchWhen(ref CtValue? subject, string whenText, bool compiled)
    {
        var (loText, hiText) = DirectivePhrase.SplitAt(whenText, "THROUGH", "THRU");   // the range phrase (§2023:7.3.13.2)
        if (subject is null)
        {
            // The subject broke a rule (already reported), so there is none to compare with; the objects are asked their own
            // rules all the same.
            evaluator.EvaluateOperandText(loText, ">>WHEN", compiled: false);
            if (hiText is not null) evaluator.EvaluateOperandText(hiText, ">>WHEN", compiled: false);
            return false;
        }
        if (evaluator.EvaluateOperandText(loText, ">>WHEN", compiled) is not { } lo) return false;
        // §2023:7.3.13.3 SR11: all selection subjects and objects shall be of the same category.
        if (subject.IsOfAnotherCategoryThan(lo))
        {
            diag.Report(CtDiagCode.DirectiveRule,
                $">>WHEN: a selection object shall be of the same category as the selection subject (ISO {EvaluateRule("SR11")})");
            return false;
        }
        if (subject.Category == CtCategory.Unread) subject = CtValue.Unread(lo.Category);
        if (hiText is null) return subject.RelationalEquals(lo);   // GR4a: subject == object (boolean right-extends, §2023:8.8.4.2.8)
        if (evaluator.EvaluateOperandText(hiText, ">>WHEN", compiled) is not { } hi) return false;
        // GR4b / SR12: an inclusive numeric range.
        if (subject.IsNonNumeric || lo.IsNonNumeric || hi.IsNonNumeric)
        {
            diag.Report(CtDiagCode.DirectiveRule, $">>WHEN: a THROUGH range requires numeric operands (ISO {EvaluateRule("SR12")})");
            return false;
        }
        if (subject.Category == CtCategory.Unread) subject = CtValue.Unread(CtCategory.Numeric);   // SR12 says so
        if (!subject.HasValue || !lo.HasValue || !hi.HasValue) return false;
        return CobolDec.Compare(subject.Number, lo.Number) >= 0 && CobolDec.Compare(subject.Number, hi.Number) <= 0;
    }

    private enum FrameKind { If, Evaluate }

    /// <summary>Where a frame is in its general format, §2023:7.3.16.2: <c>IF [ELSE] END-IF</c>;
    /// §2023:7.3.13.2: <c>EVALUATE WHEN… [WHEN OTHER] END-EVALUATE</c>. Every phrase directive is judged against the
    /// phase of the frame it arrives at, so a second <c>&gt;&gt;ELSE</c> or a <c>&gt;&gt;WHEN</c> after
    /// <c>&gt;&gt;WHEN OTHER</c> is a phase that has no arrow out, not a special case.</summary>
    private enum FramePhase { IfThen, IfElse, EvaluateBeforeWhen, EvaluateWhen, EvaluateOther }

    /// <summary>One <c>&gt;&gt;IF…&gt;&gt;END-IF</c> or <c>&gt;&gt;EVALUATE…&gt;&gt;END-EVALUATE</c> nesting level.</summary>
    private sealed class Frame
    {
        public FrameKind Kind;
        public FramePhase Phase;
        public int TextId;          // the library text (source text or one copybook incorporation) the directive was opened in: §2023:7.3.16.3 SR7 / §2023:7.3.13.3 SR9
        public bool TextBeforeWhenReported;   // the one "text between EVALUATE and its first WHEN" complaint per directive
        public bool ParentActive;   // is the enclosing context emitting? (a nested directive inside an omitted branch stays omitted)
        public bool Emitting;       // is this branch's text currently being included?
        public bool BranchTaken;    // IF: the IF arm was taken (drives ELSE); EVALUATE: some WHEN already matched (drives later WHEN/OTHER)
        public bool TruthForm;      // EVALUATE: true for Format 2 (>>EVALUATE TRUE), where each WHEN carries a constant-conditional-expression
        public CtValue? Subject;    // EVALUATE Format 1: the selection-subject value
        // FLAG-14 c EVALUATE (§2023:7.3.15.4 GR4c): flag a >>EVALUATE directive that carries both a >>WHEN and a
        // >>WHEN OTHER, syntactic presence (independent of which branch emits). Captured at the >>EVALUATE line.
        public bool SawWhen;
        public bool SawWhenOther;
        public SourceLocation Start;   // where the opening directive is (its source file, physical line and column)
        public bool EvaluateFlagOn;   // FLAG-14 EVALUATE was ON at the >>EVALUATE directive's line (the GR2 anchor)
    }
}
