// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Collections.Frozen;
using Antlr4.Runtime;
using Antlr4.Runtime.Misc;
using Antlr4.Runtime.Tree;
using WiseOwl.Cobol.Editions;

namespace WiseOwl.Cobol.Frontend.Parsing;

using Core = CobolParserCore;

/// <summary>The conditional phrases of ISO §2023:14.5.1 Table 12 that come as a <c>[NOT]</c> pair (and SEARCH's AT END),
/// one value per phrase keyword: the grammar spells all of them in one rule, <c>conditionalPhraseHead</c>.</summary>
public enum ConditionalPhraseFamily
{
    /// <summary><c>[NOT] ON SIZE ERROR</c> - ADD, COMPUTE, DIVIDE, MULTIPLY, SUBTRACT (§2023:14.7.5).</summary>
    SizeError,

    /// <summary><c>[NOT] ON EXCEPTION</c> - ACCEPT, CALL, DELETE (file), DISPLAY, RECEIVE, SEND.</summary>
    Exception,

    /// <summary><c>[NOT] ON OVERFLOW</c> - STRING, UNSTRING; and the 85-2014 CALL's <c>ON OVERFLOW</c>.</summary>
    Overflow,

    /// <summary><c>[NOT] INVALID KEY</c> - DELETE, READ, REWRITE, START, WRITE.</summary>
    InvalidKey,

    /// <summary><c>[NOT] AT END</c> - READ, RETURN; and SEARCH's <c>AT END</c>.</summary>
    AtEnd,

    /// <summary><c>[NOT] AT END-OF-PAGE</c> (or EOP): WRITE.</summary>
    EndOfPage,
}

/// <summary>One written conditional phrase: its <see cref="ConditionalPhraseFamily"/> and whether it is the NOT twin.
/// Two phrases are "the same phrase" in §2023:14.5.3.3's sense ("If all permitted occurrences of a phrase have already been
/// specified …") exactly when their kinds are equal.</summary>
public readonly record struct ConditionalPhraseKind(ConditionalPhraseFamily Family, bool Negated)
{
    /// <summary>The phrase's keywords as the standard prints them, optional words included: <c>NOT ON SIZE ERROR</c>,
    /// <c>AT END</c>, <c>INVALID KEY</c>.</summary>
    public string Words => (Negated ? "NOT " : "") + Family switch
    {
        ConditionalPhraseFamily.SizeError => "ON SIZE ERROR",
        ConditionalPhraseFamily.Exception => "ON EXCEPTION",
        ConditionalPhraseFamily.Overflow => "ON OVERFLOW",
        ConditionalPhraseFamily.InvalidKey => "INVALID KEY",
        ConditionalPhraseFamily.AtEnd => "AT END",
        ConditionalPhraseFamily.EndOfPage => "AT END-OF-PAGE",
        _ => throw new ArgumentOutOfRangeException(nameof(Family), Family, null),
    };
}

/// <summary>
/// The one reader of the <c>conditionalPhrases</c> rule. Every statement that owns Table 12 [NOT]
/// phrases holds one <see cref="Core.ConditionalPhrasesContext"/>; this class classifies its phrases and hands a binder
/// the imperative-statement of the phrase it asks for, so no binder walks the phrase's tokens or its position.
/// </summary>
public static class ConditionalPhrases
{
    /// <summary>The family a phrase keyword names, or null for a token that names none (the optional words ON, AT and
    /// KEY, ERROR, and anything else). The one token → family map, read by the parse-time predicate (from the token
    /// stream) and by <see cref="KindOf"/> (from the tree) alike.</summary>
    public static ConditionalPhraseFamily? FamilyOfHeadToken(int tokenType) => tokenType switch
    {
        CobolLexer.SIZE => ConditionalPhraseFamily.SizeError,
        CobolLexer.EXCEPTION => ConditionalPhraseFamily.Exception,
        CobolLexer.OVERFLOW => ConditionalPhraseFamily.Overflow,
        CobolLexer.INVALID => ConditionalPhraseFamily.InvalidKey,
        CobolLexer.END => ConditionalPhraseFamily.AtEnd,
        CobolLexer.END_OF_PAGE or CobolLexer.EOP => ConditionalPhraseFamily.EndOfPage,
        _ => null,
    };

    /// <summary>The tokens <see cref="FamilyOfHeadToken"/> names a family for.</summary>
    internal static readonly int[] HeadTokens =
        [CobolLexer.SIZE, CobolLexer.EXCEPTION, CobolLexer.OVERFLOW, CobolLexer.INVALID, CobolLexer.END, CobolLexer.END_OF_PAGE, CobolLexer.EOP];

    /// <summary>The kind of a parsed phrase.</summary>
    public static ConditionalPhraseKind KindOf(Core.ConditionalPhraseContext phrase)
    {
        var head = phrase.conditionalPhraseHead();
        for (int i = 0; i < head.ChildCount; i++)
            if (head.GetChild(i) is ITerminalNode t && FamilyOfHeadToken(t.Symbol.Type) is { } family)
                return new(family, phrase.NOT() is not null);
        throw new InvalidOperationException(
            $"conditionalPhraseHead '{WrittenSource.Of(head)}' holds no phrase keyword — the rule changed shape and "
            + nameof(FamilyOfHeadToken) + " must follow it");
    }

    /// <summary>The kind of the phrase the token stream holds next, or null when it holds none. Read-only over the
    /// stream: safe in ANTLR's repeated predictions.</summary>
    internal static ConditionalPhraseKind? KindAhead(ITokenStream stream) =>
        KindOfLeadingTokens(stream.LA(1), stream.LA(2), stream.LA(3));

    /// <summary>The one reading of a phrase's leading token types (<c>NOT</c>? then <c>ON</c>/<c>AT</c>? then the
    /// keyword) for the parse-time predicate and the error strategy alike; null when they open no phrase.</summary>
    internal static ConditionalPhraseKind? KindOfLeadingTokens(int first, int second, int third)
    {
        bool negated = first == CobolLexer.NOT;
        int next = negated ? second : first, after = negated ? third : second;
        int keyword = next is CobolLexer.ON or CobolLexer.AT ? after : next;
        return FamilyOfHeadToken(keyword) is { } family ? new(family, negated) : null;
    }

    /// <summary>The kinds of the phrases <paramref name="phrases"/> holds, in written order.</summary>
    public static IEnumerable<ConditionalPhraseKind> KindsOf(Core.ConditionalPhrasesContext? phrases) =>
        phrases is null ? [] : phrases.conditionalPhrase().Select(KindOf);

    /// <summary>The written phrase of <paramref name="kind"/>, or null. §2023:14.5.3.3 lets each be written at most once, so
    /// there is never a second.</summary>
    public static Core.ConditionalPhraseContext? Find(Core.ConditionalPhrasesContext? phrases, ConditionalPhraseKind kind) =>
        phrases?.conditionalPhrase().FirstOrDefault(p => KindOf(p) == kind);

    /// <summary>Whether any phrase of <paramref name="family"/> (either polarity) is written.</summary>
    public static bool HasFamily(Core.ConditionalPhrasesContext? phrases, ConditionalPhraseFamily family) =>
        KindsOf(phrases).Any(k => k.Family == family);

    /// <summary>The first written phrase of <paramref name="family"/> (either polarity), or null: the one a diagnostic
    /// about the family as a whole points at.</summary>
    public static Core.ConditionalPhraseContext? FirstOf(Core.ConditionalPhrasesContext? phrases, ConditionalPhraseFamily family) =>
        phrases?.conditionalPhrase().FirstOrDefault(p => KindOf(p).Family == family);
}

/// <summary>
/// ISO §2023:14.5.3.3's phrase association, decided here and nowhere else: "Any phrase encountered is the
/// next phrase of the most-recently preceding unterminated statement with which that phrase may be syntactically
/// associated. If all permitted occurrences of a phrase have already been specified for a given statement, a subsequent
/// occurrence of that phrase is not syntactically associated with that statement."
///
/// <para><b>How the grammar uses it.</b> <c>conditionalPhrases</c> is <c>({conditionalPhraseAssociates($ctx)}?
/// conditionalPhrase)*</c>, so the innermost open statement is asked first (ANTLR's greedy loop: "most-recently
/// preceding") and takes the phrase exactly when <see cref="Associates"/> says it may; otherwise its loop ends, its
/// statement ends, and the next enclosing owner is asked. A phrase may be syntactically associated with a statement when
/// it belongs to one of the statement's printed general formats together with everything the statement already wrote,
/// the phrases (READ's AT END and INVALID KEY are two formats, §2023:14.9.30.2) AND the other syntax elements that only
/// some of its formats print (<see cref="Selector"/>: READ NEXT, PREVIOUS or ADVANCING ON LOCK is Format 1 only and
/// KEY IS Format 2 only, §2023:14.9.30.2; WRITE ADVANCING is Format 1 only, §2023:14.9.51.2; a CALL that names a program prototype is
/// the program-prototype format, which prints no ON OVERFLOW, §2014:14.9.4.1; a COMPUTE boolean-expression that
/// is no arithmetic expression is Format 2, which prints no SIZE ERROR phrase, §2023:14.9.8.2), and is not one of the
/// phrases already written.
/// <see cref="Owners"/> holds the general formats, one row per owning grammar rule. A table of phrase brackets alone
/// would let an inner <c>READ g NEXT</c> take the enclosing READ's NOT INVALID KEY.</para>
///
/// <para><b>The superset reading, last of all, editions only.</b> The grammar parses the superset of every edition,
/// so a phrase that only an earlier edition's format prints (CALL's ON OVERFLOW, removed at 2023)
/// is still associated with its statement, for VersionConformancePass to refuse by name (COBOL0882), but only when no
/// enclosing open statement may take the phrase at the target edition, so the superset never moves a legal program's
/// phrase to the wrong statement. The superset relaxes the EDITION and nothing else: a phrase no format of any edition
/// admits beside what the statement already wrote (a NOT ON OVERFLOW on a CALL; a READ's INVALID KEY after its AT END,
/// or after its NEXT) associates with nothing and is a syntax error, COBOL2269 (<see cref="UnownedPhraseMessage"/>).</para>
///
/// <para><b>A format a name's category selects.</b> ACCEPT Format 3 and DISPLAY Format 2 differ from Format 1 by the
/// category of their operand (screen-name-1 where Format 1 writes identifier-1), and only they print the exception
/// phrases. Their phrases join the statement when what it wrote proves the format (<see cref="Format.ProvedBy"/>): its
/// operand is a screen-name the source element can write (<see cref="ScreenNameScopes"/>, which the parser fills as it
/// reads each screen description entry), or it has the positioning phrase. So in
/// <c>CALL "P" ON EXCEPTION ACCEPT SG NOT ON EXCEPTION …</c> the NOT phrase is the ACCEPT's when SG is a screen-name and
/// the CALL's when SG is a data item.</para>
/// </summary>
public static class ConditionalPhraseAssociation
{
    /// <summary>A syntax element of the owning statement that some of its general formats print and others do not, so
    /// that writing it rules those others out: <paramref name="Rule"/> is the element's grammar rule, and
    /// <paramref name="Words"/> names it as the standard prints it, for COBOL2269's message.
    /// <para>The element is looked for among the owner's own syntax only: its child rules, and the alternative each
    /// bracket child chose (one level down, READ's <c>readLockContentionPhrase</c> → <c>readAdvancingOnLock</c>), never
    /// inside an expression or a nested statement (a function argument may hold a boolean-expression).
    /// <c>ConditionalPhraseDriftTests</c> holds every selector to that depth in the grammar.</para>
    /// <para>The test is on what the SOURCE wrote, never on which alternative the parser took:
    /// <see cref="AlsoPrinted"/> (given the edition in force) answers true for a written element that ALSO reads as syntax of the formats the
    /// selector would rule out, and such an element selects nothing. For example, a sole figurative
    /// ZERO parses through COMPUTE's <c>booleanExpression</c> alternative but is a §2023:8.8.1.1 arithmetic expression, so
    /// judging by the alternative alone would refuse <c>COMPUTE X = ZERO ON SIZE ERROR …</c> and move a nested one's
    /// phrase outward.</para></summary>
    public sealed record Selector(int Rule, string Words)
    {
        /// <summary>Whether the written element (a context of <see cref="Rule"/>) also reads as syntax the formats
        /// that do not print this selector print, so writing it rules none of them out. Default: never.</summary>
        public Func<ParserRuleContext, AssociationFacts, bool> AlsoPrinted { get; init; } = static (_, _) => false;
    }

    /// <summary>What the association reads beside the statement's own syntax: the edition in force, which says what formats
    /// a statement has, and the screen-names the source element being parsed can write, which say whether an operand is
    /// screen-name-1.</summary>
    public readonly record struct AssociationFacts(EditionInfo Edition, ScreenNameScopes ScreenNames);

    /// <summary>One printed general format's phrase bracket: the phrases it admits in the order it prints them
    /// (<paramref name="Printed"/>), the construct that bounds the editions printing the format (null: every edition),
    /// and <see cref="Unprinted"/>, the selectors it does not print: a statement that wrote one of them is not written
    /// in this format, so this format's phrases are not its phrases.
    /// <para>The printed order binds only below COBOL-2002: "Clauses must be written in the sequence given in the
    /// general formats" (§1985:IV.2.1), and every 1985 format prints the positive phrase before its NOT twin; ISO/IEC
    /// 1989:2002 lets them be "specified in any order" (its Annex F.2 item 33, §2002:F.2; the choice indicators of
    /// §2023:5.2.6.4, and RETURN's §2023:14.9.34.3 SR4). <see cref="OutOfPrintedOrder"/> reads it, for the conformance pass to refuse
    /// below 2002 (<c>conditional-phrases-any-order-2002</c>).</para></summary>
    public sealed record Format(IReadOnlyList<ConditionalPhraseKind> Printed, string? Construct = null)
    {
        /// <summary>The phrases the format admits, for the association's membership tests.</summary>
        public FrozenSet<ConditionalPhraseKind> Phrases { get; } = Printed.ToFrozenSet();

        public IReadOnlyList<Selector> Unprinted { get; init; } = [];

        /// <summary>The syntax elements of which a statement written in this format has at least one, for a format told
        /// apart from the owner's other formats by the category of a name: ACCEPT Format 3 and DISPLAY Format 2 write
        /// <c>screen-name-1</c> exactly where Format 1 writes <c>identifier-1</c> (§2023:14.9.1.2, §2023:14.9.11.2). Empty:
        /// the format needs no proof. Non-empty and none written: the statement is not written in this format, so
        /// <c>DELETE FILE F ON EXCEPTION DISPLAY X NOT ON EXCEPTION …</c> keeps the NOT phrase the DELETE's when X is a
        /// data item, and gives it to the DISPLAY when X is a screen-name.</summary>
        public IReadOnlyList<Selector> ProvedBy { get; init; } = [];
    }

    /// <summary>A <c>[ phrase ] [ NOT phrase ]</c> pair, printed positive first.</summary>
    private static Format Pair(ConditionalPhraseFamily f, string? construct = null) =>
        new([new ConditionalPhraseKind(f, false), new ConditionalPhraseKind(f, true)], construct);

    private static Format Positive(ConditionalPhraseFamily f, string? construct = null) =>
        new([new ConditionalPhraseKind(f, false)], construct);

    // The selectors of the owners whose formats print different phrase brackets within one grammar rule.
    private static readonly Selector ReadDirection = new(Core.RULE_readDirection, "NEXT or PREVIOUS");
    private static readonly Selector ReadAdvancingOnLock = new(Core.RULE_readAdvancingOnLock, "ADVANCING ON LOCK");
    private static readonly Selector ReadKey = new(Core.RULE_readKey, "KEY IS");
    private static readonly Selector WriteAdvancing = new(Core.RULE_writeBeforeAfter, "BEFORE or AFTER ADVANCING");
    // A right side that parses as a booleanExpression yet is Format 1 at the edition in force (a sole figurative ZERO,
    // §2023:8.8.1.1; below COBOL-2002, where no Format 2 exists, every one) selects
    // neither COMPUTE format: ComputeFormats is the one reading, shared with ArithmeticBinder's re-route.
    private static readonly Selector BooleanCompute = new(Core.RULE_booleanExpression, "a boolean-expression")
    {
        AlsoPrinted = static (e, facts) => ComputeFormats.IsFormat1((Core.BooleanExpressionContext)e, facts.Edition),
    };
    // The two spellings of the program-prototype CALL (§2023:14.9.4.2 Format 2): the AS phrase, and program-prototype-name-1 alone in the
    // place of the target. Below COBOL-2002 neither exists: the AS phrase is refused by its own gate, and the word is identifier-1.
    private static readonly Selector CallAs = new(Core.RULE_callAsPhrase, "the AS phrase")
    {
        AlsoPrinted = static (_, facts) => !ConstructRegistry.IsAvailable(facts.Edition, Constructs.CallAsPhrase2002),
    };
    private static readonly Selector CallPrototype = new(Core.RULE_callTarget, "a program-prototype-name")
    {
        AlsoPrinted = static (e, facts) => !ConstructRegistry.IsAvailable(facts.Edition, Constructs.ProgramPrototypeName2002)
            || !ProgramPrototypeCall.NamesAPrototype((Core.CallTargetContext)e),
    };
    // ACCEPT Format 3 / DISPLAY Format 2 (screen) against the device formats (§2023:14.9.1.2, §2023:14.9.11.2). The screen format
    // writes one operand, screen-name-1 (a word, never a literal, a function-identifier or an inline invocation) and
    // none of FROM, UPON or NO ADVANCING, which only Format 1 prints; the positioning phrase only the screen format prints.
    private static readonly Selector AcceptFrom = new(Core.RULE_acceptSource, "FROM");
    private static readonly Selector DisplayUpon = new(Core.RULE_displayUpon, "UPON");
    private static readonly Selector DisplayNoAdvancing = new(Core.RULE_displayNoAdvancing, "WITH NO ADVANCING");
    private static readonly Selector DisplayLiteral = new(Core.RULE_literal, "a literal operand");
    private static readonly Selector DisplayFunction = new(Core.RULE_functionCall, "a function-identifier operand");
    private static readonly Selector DisplayInvocation = new(Core.RULE_inlineMethodInvocation, "an inline method invocation operand");
    // The first data-reference operand; it selects only when it is not the statement's sole operand.
    private static readonly Selector DisplaySecondOperand = new(Core.RULE_dataReference, "more than one operand")
    {
        AlsoPrinted = static (e, _) => e.Parent is Core.DisplayStatementContext display && OperandCount(display) == 1,
    };
    private static readonly Selector ScreenPosition = new(Core.RULE_screenPositionPhrase, "the AT / LINE / COLUMN phrase");
    // The statement's operand when its name is a screen-name: screen-name-1. A data-reference that names no screen is
    // the identifier-1 Format 1 prints and proves nothing. The name is the reference's first word, the one the
    // qualifiers follow (§2023:8.4.2.2.2 Format 5), as AcceptDisplayBinder.ScreenFormatOf reads it.
    private static readonly Selector ScreenName = new(Core.RULE_dataReference, "a screen-name as its operand")
    {
        AlsoPrinted = static (e, facts) => !(e.Parent is Core.DisplayStatementContext or Core.ReceivingIdentifierContext
            && facts.ScreenNames.Names((Core.DataReferenceContext)e)),
    };

    // An environment or command-line device, which the vendors' ACCEPT and DISPLAY give the exception phrases (a nonstandard extension,
    // §2023:4.2.10; ExtensionIds.AcceptFromEnvironment): there may be no such variable or no further argument.
    private static readonly Selector AcceptFromHost = new(Core.RULE_acceptSource, "FROM an environment or command-line device")
    {
        AlsoPrinted = static (e, facts) => e is Core.AcceptSourceContext source && source.ENVIRONMENT() is null
            && !(source.cobolWord() is { } word && facts.ScreenNames.NamesHostDevice(word.GetText())),
    };
    private static readonly Selector DisplayUponHost = new(Core.RULE_displayUpon, "UPON an environment or command-line device")
    {
        AlsoPrinted = static (e, facts) => !facts.ScreenNames.NamesHostDevice(((Core.DisplayUponContext)e).cobolWord().GetText()),
    };

    // The vendors' ACCEPT and DISPLAY at a screen position (a nonstandard extension; ExtensionIds.PositionedAccept, PositionedDisplay) take the exception phrases of the
    // screen format.
    private static readonly Selector PositionedAccept = new(Core.RULE_positionedAccept, "a screen position");
    private static readonly Selector PositionedDisplay = new(Core.RULE_positionedDisplay, "a screen position");

    /// <summary>The DISPLAY statement's operands (identifier-1 / literal-1 …). A loop over the children: it runs at
    /// phrase-keyword lookahead, so it allocates nothing.</summary>
    private static int OperandCount(Core.DisplayStatementContext display)
    {
        int n = 0;
        foreach (var c in display.children)
            if (c is Core.DataReferenceContext or Core.LiteralContext or Core.FunctionCallContext
                or Core.InlineMethodInvocationContext)
                n++;
        return n;
    }

    /// <summary>The owners: every grammar rule that writes <c>conditionalPhrases</c>, with its general formats' phrase
    /// brackets (the §2023:14.9 general formats, read against Table 12 by <c>ConditionalPhraseDriftTests</c>).</summary>
    public static readonly FrozenDictionary<int, IReadOnlyList<Format>> Owners = new Dictionary<int, IReadOnlyList<Format>>
    {
        // §2023:14.9.2 / §2023:14.9.44 / §2023:14.9.26 / §2023:14.9.12 / §2023:14.9.8: every format prints [| ON SIZE ERROR | NOT ON SIZE ERROR |].
        [Core.RULE_addStatement] = [Pair(ConditionalPhraseFamily.SizeError)],
        [Core.RULE_subtractStatement] = [Pair(ConditionalPhraseFamily.SizeError)],
        [Core.RULE_multiplyStatement] = [Pair(ConditionalPhraseFamily.SizeError)],
        [Core.RULE_divideStatement] = [Pair(ConditionalPhraseFamily.SizeError)],
        // §2023:14.9.8.2: Format 1 (arithmetic-compute) prints the pair; Format 2 (boolean-compute) prints no phrase, so a
        // COMPUTE whose right side is a boolean-expression and no arithmetic expression owns none. A right side both
        // formats print, a sole identifier (parsed as Format 1) or a sole figurative ZERO (parsed as Format 2,
        // BooleanCompute.AlsoPrinted), may be either format, so it owns the pair, and ArithmeticBinder re-routes it
        // by the receiver's class, naming the phrase COBOL1511 when the statement proves to be Format 2.
        [Core.RULE_computeStatement] = [Pair(ConditionalPhraseFamily.SizeError) with { Unprinted = [BooleanCompute] }],
        // §2023:14.9.4.2 Formats 1 and 2: [| ON EXCEPTION | NOT ON EXCEPTION |]; the 85-2014 format's [ ON OVERFLOW ] alone
        // (§1985:X.5.2.2 Format 1; §2002:14.8.4.1 and §2014:14.9.4.1 Format 1: no NOT ON OVERFLOW at any edition), removed at 2023
        // (Annex E.2 1c). That format prints { identifier-1 | literal-1 } and no AS: the program-prototype format (Format 3 at 2002 and 2014)
        // prints the EXCEPTION phrases only.
        [Core.RULE_callStatement] =
        [
            Pair(ConditionalPhraseFamily.Exception),
            Positive(ConditionalPhraseFamily.Overflow, Constructs.CallOnOverflowRemoved2023) with { Unprinted = [CallAs, CallPrototype] },
        ],
        // §2023:14.9.31.2, §2023:14.9.38.2, §2023:14.9.10.2 Format 2 (file).
        [Core.RULE_messagingReceiveStatement] = [Pair(ConditionalPhraseFamily.Exception)],
        [Core.RULE_messagingSendStatement] = [Pair(ConditionalPhraseFamily.Exception)],
        [Core.RULE_deleteFileStatement] = [Pair(ConditionalPhraseFamily.Exception)],
        // §2023:14.9.1.2 / §2023:14.9.11.2: only the screen format (ACCEPT Format 3, DISPLAY Format 2) prints the pair. A
        // statement is written in it when its operand is a screen-name or it has the positioning phrase, which only that
        // format prints. The device format of an environment or command-line device takes the pair too, by extension.
        [Core.RULE_acceptStatement] =
        [
            Pair(ConditionalPhraseFamily.Exception) with { Unprinted = [AcceptFrom], ProvedBy = [ScreenName, ScreenPosition] },
            Pair(ConditionalPhraseFamily.Exception) with { Unprinted = [ScreenPosition], ProvedBy = [AcceptFromHost] },
            Pair(ConditionalPhraseFamily.Exception) with { ProvedBy = [PositionedAccept] },
        ],
        [Core.RULE_displayStatement] =
        [
            Pair(ConditionalPhraseFamily.Exception) with
            {
                Unprinted = [DisplayLiteral, DisplayFunction, DisplayInvocation, DisplaySecondOperand, DisplayUpon, DisplayNoAdvancing],
                ProvedBy = [ScreenName, ScreenPosition],
            },
            Pair(ConditionalPhraseFamily.Exception) with { Unprinted = [ScreenPosition], ProvedBy = [DisplayUponHost] },
            Pair(ConditionalPhraseFamily.Exception) with { ProvedBy = [PositionedDisplay] },
        ],
        // §2023:14.9.30.2: Format 1 (sequential) { NEXT | PREVIOUS } … [ ADVANCING ON LOCK | … ] [| AT END | NOT AT END |];
        // Format 2 (random) … [ KEY IS … ] [| INVALID KEY | NOT INVALID KEY |]. NEXT is the default alternative of
        // Format 1's braces (§2023:5.2.6.3), so a READ that writes none of the selectors may be either format.
        [Core.RULE_readStatement] =
        [
            Pair(ConditionalPhraseFamily.AtEnd) with { Unprinted = [ReadKey] },
            Pair(ConditionalPhraseFamily.InvalidKey) with { Unprinted = [ReadDirection, ReadAdvancingOnLock] },
        ],
        // §2023:14.9.51.2: Format 1 (sequential) ADVANCING and the END-OF-PAGE pair, Format 2 (random) the INVALID KEY pair
        // and no ADVANCING.
        [Core.RULE_writeStatement] =
        [
            Pair(ConditionalPhraseFamily.EndOfPage),
            Pair(ConditionalPhraseFamily.InvalidKey) with { Unprinted = [WriteAdvancing] },
        ],
        // §2023:14.9.35.2, §2023:14.9.10.2 Format 1 (record), §2023:14.9.41.2.
        [Core.RULE_rewriteStatement] = [Pair(ConditionalPhraseFamily.InvalidKey)],
        [Core.RULE_deleteStatement] = [Pair(ConditionalPhraseFamily.InvalidKey)],
        [Core.RULE_startStatement] = [Pair(ConditionalPhraseFamily.InvalidKey)],
        // §2023:14.9.34.2: AT END [ NOT AT END ], SR4 either order.
        [Core.RULE_returnStatement] = [Pair(ConditionalPhraseFamily.AtEnd)],
        // §2023:14.9.43.2, §2023:14.9.48.2.
        [Core.RULE_stringStatement] = [Pair(ConditionalPhraseFamily.Overflow)],
        [Core.RULE_unstringStatement] = [Pair(ConditionalPhraseFamily.Overflow)],
        // §2023:14.9.37.2, both formats: [ AT END imperative-statement-1 ] and no NOT AT END.
        [Core.RULE_searchStatement] = [Positive(ConditionalPhraseFamily.AtEnd)],
        [Core.RULE_searchAllStatement] = [Positive(ConditionalPhraseFamily.AtEnd)],
    }.ToFrozenDictionary();

    /// <summary>§2023:14.5.3.3: whether the phrase <paramref name="next"/> is the next phrase of the statement that owns
    /// <paramref name="phrases"/>, the parse-time predicate's whole decision.</summary>
    public static bool Associates(Core.ConditionalPhrasesContext phrases, ConditionalPhraseKind next, AssociationFacts facts)
    {
        if (MayAssociate(phrases, next, facts, anyEditionConstruct: false)) return true;
        if (!MayAssociate(phrases, next, facts, anyEditionConstruct: true)) return false;
        // The reading of last resort, a format of another edition (the superset): only when no enclosing open statement
        // may take the phrase at the target edition, so it never moves a phrase away from a statement that may have it.
        for (RuleContext? a = phrases.Parent?.Parent; a is not null; a = a.Parent)
            if (a is Core.ConditionalPhrasesContext outer && MayAssociate(outer, next, facts, anyEditionConstruct: false))
                return false;
        return true;
    }

    /// <summary>The §2023:14.5.3.3 test proper: <paramref name="next"/> is not yet written, and one of the owner's general
    /// formats admits it together with every phrase already written, prints every <see cref="Selector"/> the statement
    /// wrote (read at the edition in force), and is proved by what the statement wrote (<see cref="Format.ProvedBy"/>).
    /// <paramref name="anyEditionConstruct"/> is the one way to ask for the superset: false admits only the formats printed
    /// at the edition in force (a <see cref="Format.Construct"/> that edition lacks rules the format out); true admits a
    /// format of any edition.</summary>
    public static bool MayAssociate(Core.ConditionalPhrasesContext phrases, ConditionalPhraseKind next, AssociationFacts facts,
        bool anyEditionConstruct)
    {
        var written = ConditionalPhrases.KindsOf(phrases).ToList();
        var owner = Owner(phrases);
        return !written.Contains(next)
            && AdmittingFormats(phrases, written, next, facts).Any(f =>
                (anyEditionConstruct || f.Construct is null || ConstructRegistry.IsAvailable(facts.Edition, f.Construct))
                && (f.ProvedBy.Count == 0 || f.ProvedBy.Any(s => Writes(owner, s, facts))));
    }

    /// <summary>Whether <paramref name="statement"/>, a statement of <paramref name="rule"/> the recovery left before its end, may take
    /// the phrase at token <paramref name="first"/> beside the conditional phrases the parse read of it and those at the tokens
    /// <paramref name="taken"/>, which the recovery gave it: "If all permitted occurrences of a phrase have already been specified for a
    /// given statement, a subsequent occurrence of that phrase is not syntactically associated with that statement" (§2023:14.5.3.3
    /// GR4). What else the statement wrote selects no format here, since the fault cut it short. True for a token that opens no
    /// conditional phrase: this rule says nothing of ELSE and WHEN.</summary>
    internal static bool TakesAnother(RuleContext statement, int rule, ITokenStream stream, IEnumerable<int> taken, int first)
    {
        if (KindAt(stream, first) is not { } next || !Owners.TryGetValue(rule, out var formats)) return true;
        var written = new HashSet<ConditionalPhraseKind>();
        foreach (var phrase in (statement as ParserRuleContext)?.GetRuleContexts<Core.ConditionalPhrasesContext>()
                     .SelectMany(p => p.conditionalPhrase()) ?? [])
            if (phrase.Start is { } start && KindAt(stream, start.TokenIndex) is { } kind) written.Add(kind);
        foreach (int index in taken)
            if (KindAt(stream, index) is { } kind) written.Add(kind);
        return !written.Contains(next) && formats.Any(f => f.Phrases.Contains(next) && written.All(f.Phrases.Contains));
    }

    /// <summary>The owner's formats (at any edition) that print <paramref name="next"/> beside every phrase in
    /// <paramref name="written"/> and print every selector the owner wrote.</summary>
    private static IEnumerable<Format> AdmittingFormats(Core.ConditionalPhrasesContext phrases,
        IReadOnlyCollection<ConditionalPhraseKind> written, ConditionalPhraseKind next, AssociationFacts facts)
    {
        var owner = Owner(phrases);
        return FormatsOf(owner.RuleIndex).Where(f => f.Phrases.Contains(next) && written.All(f.Phrases.Contains)
            && !f.Unprinted.Any(s => Writes(owner, s, facts)));
    }

    /// <summary>Whether the owner's own syntax writes <paramref name="selector"/>: holds its element, a child rule of
    /// the owner, or the alternative a child bracket rule chose (see <see cref="Selector"/>), and that element is not
    /// one the other formats also print (<see cref="Selector.AlsoPrinted"/>). The phrases and their imperative
    /// statements are never looked into.</summary>
    private static bool Writes(ParserRuleContext owner, Selector selector, AssociationFacts facts) =>
        Element(owner, selector.Rule) is { } element && !selector.AlsoPrinted(element, facts);

    /// <summary>The owner's own element of grammar rule <paramref name="rule"/>, or null. Loops, not LINQ: it runs at
    /// every phrase-keyword lookahead, so it allocates nothing.</summary>
    private static ParserRuleContext? Element(ParserRuleContext owner, int rule)
    {
        if (owner.children is not { } children) return null;
        foreach (var c in children)
        {
            if (c is not ParserRuleContext child || child is Core.ConditionalPhrasesContext) continue;
            if (child.RuleIndex == rule) return child;
            if (child.children is not { } grandchildren) continue;
            foreach (var g in grandchildren)
                if (g is ParserRuleContext chosen && chosen.RuleIndex == rule) return chosen;
        }
        return null;
    }

    /// <summary>Whether some general format of the rule, at some edition, prints the phrase <paramref name="kind"/>; false for a rule
    /// that owns no conditional phrase.</summary>
    public static bool Prints(int ownerRule, ConditionalPhraseKind kind) =>
        Owners.TryGetValue(ownerRule, out var formats) && formats.Any(f => f.Phrases.Contains(kind));

    /// <summary>A written phrase that follows a phrase its general format prints after it: <paramref name="Phrase"/> is
    /// the late one (<paramref name="Kind"/>), <paramref name="PrintedAfter"/> the phrase written before it that the
    /// format prints after it, and <paramref name="Statement"/> the owning statement's verb.</summary>
    public readonly record struct PrintedOrderBreach(
        Core.ConditionalPhraseContext Phrase, ConditionalPhraseKind Kind, ConditionalPhraseKind PrintedAfter, string Statement);

    /// <summary>The first written phrase of <paramref name="phrases"/> that no general format of its owner prints in the
    /// written order (<see cref="Format.Printed"/>), or null when some format that admits every written phrase prints
    /// them in that order. Edition-blind: the caller decides whether the order binds, "Clauses must be written in the
    /// sequence given in the general formats" (§1985:IV.2.1), relaxed by ISO/IEC 1989:2002 (Annex F.2 item 33, §2002:F.2).</summary>
    public static PrintedOrderBreach? OutOfPrintedOrder(Core.ConditionalPhrasesContext phrases)
    {
        var written = phrases.conditionalPhrase();
        if (written.Length < 2) return null;
        var kinds = Array.ConvertAll(written, ConditionalPhrases.KindOf);
        PrintedOrderBreach? first = null;
        foreach (var format in FormatsOf(OwnerRule(phrases)))
        {
            if (!kinds.All(format.Phrases.Contains)) continue;
            if (BreachIn(format) is not { } breach) return null;
            first ??= breach;
        }
        return first;

        PrintedOrderBreach? BreachIn(Format format)
        {
            for (int late = 1; late < kinds.Length; late++)
                for (int early = 0; early < late; early++)
                    if (Rank(format, kinds[early]) > Rank(format, kinds[late]))
                        return new(written[late], kinds[late], kinds[early], StatementName(phrases));
            return null;
        }
    }

    private static int Rank(Format format, ConditionalPhraseKind kind)
    {
        for (int i = 0; i < format.Printed.Count; i++)
            if (format.Printed[i] == kind) return i;
        throw new InvalidOperationException($"{kind.Words} is not printed by the format asked");
    }

    /// <summary>
    /// The COBOL2269 (statement-format-shape) message for a syntax error at a conditional phrase that no statement
    /// open there may take, or null when <paramref name="offending"/> opens no such phrase. Read from the parser state:
    /// the candidates are the statements still open at <paramref name="context"/> and the ones that ended just before
    /// the phrase (the rightmost descendants: the parse ended them because the phrase did not fit, §2023:14.5.3.3 GR2c) /
    /// 4) b)). The message names the innermost candidate whose formats print the phrase's family and says why it may not
    /// take this one: already written ("If all permitted occurrences of a phrase have already been specified …"), or
    /// printed by no format that prints what the statement wrote, or only by a format the statement is not written in, or
    /// printed by no format beside the phrases already written, or printed by none of its formats at all.
    /// </summary>
    public static string? UnownedPhraseMessage(ParserRuleContext? context, ITokenStream stream, IToken offending,
        AssociationFacts facts, Func<string, string, string, string, string> cite)
    {
        // §2023:14.5.3.3 (implicit scope termination) is §2014:14.5.2.2 and §2002:14.4.2.2, in the same words.
        string scope = WiseOwl.Cobol.Editions.EditionInfo.Designated(cite("§1985:IV.2.1", "§2023:14.5.3.3", "§2002:14.4.2.2", "§2014:14.5.2.2"));
        const string AlreadySpecified = ": \"If all permitted occurrences of a phrase have already been specified for a given statement, a "
            + "subsequent occurrence of that phrase is not syntactically associated with that statement\"";
        if (KindAt(stream, offending.TokenIndex) is not { } kind) return null;
        var candidates = Candidates(context);
        // Not this rule's error when a candidate may take the phrase: the parse failed for another reason.
        if (candidates.Any(p => MayAssociate(p, kind, facts, anyEditionConstruct: true)))
            return null;
        var owner = candidates.FirstOrDefault(p => FormatsOf(OwnerRule(p)).Any(f => f.Phrases.Any(k => k.Family == kind.Family)));
        if (owner is null) return null;
        var written = ConditionalPhrases.KindsOf(owner).ToList();
        string name = StatementName(owner);
        // The selectors that ruled out every format printing the phrase beside the phrases already written.
        var ownerContext = Owner(owner);
        var printing = FormatsOf(ownerContext.RuleIndex).Where(f => f.Phrases.Contains(kind) && written.All(f.Phrases.Contains)).ToList();
        var selectors = printing.SelectMany(f => f.Unprinted).Where(s => Writes(ownerContext, s, facts))
            .Select(s => s.Words).Distinct().ToList();
        // The elements a format printing the phrase is known by, of which the statement wrote none (Format.ProvedBy).
        var proofs = printing.SelectMany(f => f.ProvedBy).Select(s => s.Words).Distinct().ToList();
        string why = written.Contains(kind)
            ? $"this {name} statement already has its {kind.Words} phrase, and "
              + cite("§1985:IV.2.1: its general format prints the phrase once", "ISO §2023:14.5.3.3" + AlreadySpecified,
                  "ISO §2002:14.4.2.2" + AlreadySpecified, "ISO §2014:14.5.2.2" + AlreadySpecified)
            : selectors.Count > 0
                ? $"this {name} statement specifies {string.Join(" and ", selectors)}, and no general format of the "
                  + $"{name} statement that prints it also prints the {kind.Words} phrase, so the phrase may not be "
                  + $"syntactically associated with this statement ({scope})"
            : proofs.Count > 0
                ? $"this {name} statement specifies neither {string.Join(" nor ", proofs)}, and only the general format of the "
                  + $"{name} statement that has one of them prints the {kind.Words} phrase, so the phrase may not be "
                  + $"syntactically associated with this statement ({scope})"
            : Prints(OwnerRule(owner), kind)
                ? $"no general format of the {name} statement prints the {kind.Words} phrase beside the "
                  + string.Join(" and ", written.Select(w => w.Words)) + " phrase, so it may not be syntactically "
                  + $"associated with this statement ({scope})"
                : $"no general format of the {name} statement prints a {kind.Words} phrase, so it may not be "
                  + $"syntactically associated with this statement ({scope})";
        return $"{name} {kind.Words}: {why}; and no other statement open here may take it. "
            + cite("A phrase belongs to the statement whose general format prints it (§1985:IV.2.1)",
                "A phrase is the next phrase of the most-recently preceding unterminated statement with which it may be "
                + "syntactically associated (ISO §2023:14.5.3.3)",
                "A phrase is the next phrase of the most-recently preceding unterminated statement with which it may be "
                + "syntactically associated (ISO §2002:14.4.2.2)",
                "A phrase is the next phrase of the most-recently preceding unterminated statement with which it may be "
                + "syntactically associated (ISO §2014:14.5.2.2)")
            + ", and its imperative-statement ends at the next phrase of any containing statement.";
    }

    /// <summary>The conditional phrase (§2023:14.5.1 Table 12) that the token at <paramref name="index"/> begins, as the standard prints
    /// it: the [NOT] phrases, ELSE, and WHEN; or null.</summary>
    internal static string? PhraseAt(ITokenStream stream, int index) => stream.Get(index).Type switch
    {
        CobolLexer.ELSE => "ELSE",
        CobolLexer.WHEN => "WHEN",
        _ => KindAt(stream, index)?.Words,
    };

    /// <summary>The verb of the last statement that ended before <paramref name="token"/>, where the parse at <paramref name="context"/>
    /// stands, and whose general formats print <paramref name="phrase"/> (<see cref="PhraseAt"/>), or null: the statement the phrase
    /// would continue.</summary>
    internal static string? EndedStatementPrinting(ParserRuleContext? context, IToken token, string phrase)
    {
        for (var c = context; c is not null; c = c.Parent as ParserRuleContext)
        {
            string? last = null;
            for (var d = ParseTreeTail.LastRuleChildBefore(c, token); d is not null; d = ParseTreeTail.LastRuleChildBefore(d, token))
                if (Prints(d, phrase)) last = d.Start.Text.ToUpperInvariant();
            if (last is not null) return last;
        }
        return null;

        static bool Prints(ParserRuleContext node, string phrase) => phrase switch
        {
            "ELSE" => node is Core.IfStatementContext,
            "WHEN" => node is Core.EvaluateStatementContext or Core.SearchStatementContext or Core.SearchAllStatementContext,
            _ => node.GetRuleContexts<Core.ConditionalPhrasesContext>() is [_, ..]
                && FormatsOf(node.RuleIndex).Any(f => f.Phrases.Any(k => k.Words == phrase)),
        };
    }

    /// <summary>The statements a phrase written at a syntax error could be a phrase of: those still open at <paramref name="context"/>
    /// and those that ended just before it, innermost first.</summary>
    private static List<Core.ConditionalPhrasesContext> Candidates(ParserRuleContext? context)
    {
        var candidates = new List<Core.ConditionalPhrasesContext>();
        for (var c = context; c is not null; c = c.Parent as ParserRuleContext)
        {
            if (c is Core.ConditionalPhrasesContext open) candidates.Add(open);
            for (var d = ParseTreeTail.LastRuleChild(c); d is not null; d = ParseTreeTail.LastRuleChild(d))
                if (d is Core.ConditionalPhrasesContext ended) candidates.Add(ended);
        }
        return candidates;
    }

    /// <summary>The words of a phrase that no general format of a statement open at <paramref name="context"/> prints at
    /// <paramref name="edition"/> after <paramref name="previous"/>, when that is the NOT, ON or AT that opens a phrase; empty anywhere else.
    /// One rule spells the phrases of every statement, so a syntax error after the word finds all of them expected (after
    /// CALL ... ON, for instance, SIZE ERROR and, at 2023, the OVERFLOW that edition deleted), and the message names only those
    /// a statement open there prints.</summary>
    internal static IntervalSet WordsNotPrinted(ParserRuleContext? context, ITokenStream stream, IToken? previous, EditionInfo edition)
    {
        var none = new IntervalSet();
        if (previous?.Type is not (CobolLexer.NOT or CobolLexer.ON or CobolLexer.AT) || Candidates(context) is not { Count: > 0 } candidates)
            return none;
        bool negated = previous.Type == CobolLexer.NOT || TokenSpan.PreviousDefault(stream, previous.TokenIndex)?.Type == CobolLexer.NOT;
        var printed = candidates.SelectMany(p => FormatsOf(OwnerRule(p)))
            .Where(f => f.Construct is null || ConstructRegistry.IsAvailable(edition, f.Construct))
            .SelectMany(f => f.Phrases).Where(k => k.Negated == negated).Select(k => k.Family).ToHashSet();
        foreach (int keyword in ConditionalPhrases.HeadTokens)
            if (!printed.Contains(ConditionalPhrases.FamilyOfHeadToken(keyword)!.Value)) none.Add(keyword);
        if (!printed.Overlaps([ConditionalPhraseFamily.SizeError, ConditionalPhraseFamily.Exception, ConditionalPhraseFamily.Overflow])) none.Add(CobolLexer.ON);
        if (!printed.Overlaps([ConditionalPhraseFamily.AtEnd, ConditionalPhraseFamily.EndOfPage])) none.Add(CobolLexer.AT);
        return none;
    }

    /// <summary>The conditional phrase the default-channel tokens from <paramref name="index"/> spell, or null.</summary>
    private static ConditionalPhraseKind? KindAt(ITokenStream stream, int index)
    {
        Span<int> types = [TokenConstants.EOF, TokenConstants.EOF, TokenConstants.EOF];
        int n = 0;
        for (var t = TokenSpan.NextDefault(stream, index - 1); t is not null && n < types.Length; t = TokenSpan.NextDefault(stream, t.TokenIndex))
            types[n++] = t.Type;
        return ConditionalPhrases.KindOfLeadingTokens(types[0], types[1], types[2]);
    }

    /// <summary>The verb of the statement that owns <paramref name="phrases"/>: the nearest enclosing statement rule.</summary>
    private static string StatementName(Core.ConditionalPhrasesContext phrases)
    {
        for (RuleContext? c = phrases.Parent; c is not null; c = c.Parent)
            if (c is ParserRuleContext r && Core.ruleNames[r.RuleIndex].EndsWith("Statement", StringComparison.Ordinal))
                return r.Start.Text.ToUpperInvariant();
        return "the";
    }

    private static ParserRuleContext Owner(Core.ConditionalPhrasesContext phrases) =>
        phrases.Parent as ParserRuleContext ?? throw new InvalidOperationException(
            "conditionalPhrases has no owning rule context");

    private static int OwnerRule(Core.ConditionalPhrasesContext phrases) => Owner(phrases).RuleIndex;

    private static IReadOnlyList<Format> FormatsOf(int ownerRule) =>
        Owners.TryGetValue(ownerRule, out var formats) ? formats
            : throw new InvalidOperationException(
                $"grammar rule '{Core.ruleNames[ownerRule]}' writes conditionalPhrases but has no row in "
                + $"{nameof(ConditionalPhraseAssociation)}.{nameof(Owners)} — give it its general formats' phrases");
}
