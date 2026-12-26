// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.StatementRules;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

using Core = CobolParserCore;

// The entire STRING/UNSTRING surface bound here — including NOT ON OVERFLOW and END-STRING/END-UNSTRING — is
// COBOL-85 (both verbs' phrases were complete by 1985); no edition gate applies. The post-85 deltas (class
// national operands, the zero-length-item rules, dynamic-length SIZE — §2023:14.9.43.4 GR1) are bound here and emitted
// by StringEmitter; the EC-OVERFLOW-STRING / EC-OVERFLOW-UNSTRING names (2002+, GR8b /
// GR16b) are raised through EcEmitter.EmitOverflow; the ON/NOT ON OVERFLOW control flow itself is
// edition-invariant.

/// <summary>The STRING/UNSTRING verb binder (P7 Step 10d — a real collaborator over
/// <see cref="BinderContext"/>, extracted from the <c>StatementBinder.StringUnstring</c> partial; the
/// operand spine is reached through transitional host edges until 10q). The SR rejections here are
/// CONTROL FLOW (each aborts the statement with a placeholder), so none is a statement rule of <c>Binding.StatementRules</c>.
/// The five bound records stayed in <c>Binding/Bound/BoundStringUnstring.cs</c>.</summary>
internal sealed class StringUnstringBinder(BinderContext ctx, StatementBindContext host)
{
    /// <summary>Bind STRING (ISO §2023:14.9.43). Each <c>stringSendingPhrase</c> carries ONE sender and optionally the
    /// DELIMITED phrase that closes its run; the phrase governs every phraseless sender back to the previous
    /// phrase, so the binder back-propagates each phrase to its run, and a trailing phraseless run — legal only
    /// immediately preceding INTO — is DELIMITED BY SIZE (SR9). The receiver is screened per SR4 (not
    /// reference-modified) and SR5 (not edited, no JUSTIFIED — JUSTIFIED is not yet modeled, so only the edited
    /// arm is checkable); the pointer per SR7 (elementary integer, no P — a non-zero scale covers both V and P).</summary>
    public BoundStatement BindString(Core.StringStatementContext st)
    {
        var phrases = st.stringSendingPhrase();
        int n = phrases.Length;
        var values = new BoundOperand[n];
        var delims = new BoundOperand?[n];
        var bySize = new bool[n];
        var hasPhrase = new bool[n];
        var order = host.OperandOrder.Operands(identificationStep: true);   // each sending operand and its delimiter, as written (§2023:14.6.4 GR7)
        for (int i = 0; i < n; i++)
        {
            int at = i;
            using var atOperand = ctx.Edition.At(phrases[i].strUnstrOperand());
            values[i] = order.Operand(() => StrUnstrOperand(phrases[at].strUnstrOperand(), "STRING sending operand"));
            if (BeginsWithAllWord(phrases[i].strUnstrOperand(), values[i]))   // SR2 — literal-1 shall not be a figurative beginning with the word ALL (a bare symbolic character is not)
                values[i] = BoundFailure.Report<BoundOperandError>(ctx.Edition, DiagnosticCatalog.StatementOperandRule,
                    $"STRING sending operand '{WrittenSource.Of(phrases[i].strUnstrOperand())}' is a figurative constant that "
                    + $"begins with the word ALL, which literal-1 {ctx.Edition.Edition.Cite("must not be", "shall not be", y2002: "shall not be", y2014: "shall not be")} ({ctx.Edition.Edition.CiteRuleByChain("§2023:14.9.43.3 SR2", y2002: "§2002:14.8.39.2 SR2", y2014: "§2014:14.9.39.2 SR2")})",
                    $"STRING sending ALL literal ({ctx.Edition.Edition.CiteRuleByChain("§2023:14.9.43.3 SR2", y2002: "§2002:14.8.39.2 SR2", y2014: "§2014:14.9.39.2 SR2")})");
            // ⛔ SR1 IS ONE SENTENCE ABOUT EVERY OPERAND OF THE STATEMENT, and it is enforced at ALL of its
            // three identifier positions.
            // `STRING P DELIMITED BY SIZE INTO A` over a USAGE POINTER sender would otherwise reach the emitter, which has no
            // character image for a class pointer, and `STRING <COMP> …` / `STRING <INDEX> …` / a NUMERIC
            // literal-1 would be accepted the same way. The receiver arm and the sending arm both carry the screen.
            if (Sr1Offence(values[i], ctx.Edition.Edition) is { } sendOffence)
                return Sr1Reject($"STRING sending operand '{WrittenSource.Of(phrases[i].strUnstrOperand())}'", sendOffence);
            if (Sr8Offence(values[i], ctx.Edition.Edition) is { } sendSr8)
                return Reject($"STRING sending operand '{WrittenSource.Of(phrases[i].strUnstrOperand())}' {sendSr8}");
            if (values[i] is BoundFieldOperand { Place: var sendPlace } && IsVariableLengthGroup(sendPlace))
                return Reject($"STRING sending operand '{WrittenSource.Of(phrases[i].strUnstrOperand())}': identifier-1 {StringVariableLengthOffence()}");
            if (phrases[i].delimitedByPhrase() is not { } dp) continue;
            hasPhrase[i] = true;
            if (dp.SIZE() is not null) { bySize[i] = true; continue; }
            using var atDelimiter = ctx.Edition.At(dp.strUnstrOperand());
            var d = order.Operand(() => StrUnstrOperand(dp.strUnstrOperand(), "STRING delimiter"));
            // SR2 — literal-2 shall not be an ALL figurative; the grammar's (ALL)? token is not in the ISO format.
            if (dp.ALL() is not null || BeginsWithAllWord(dp.strUnstrOperand(), d))
                d = BoundFailure.Report<BoundOperandError>(ctx.Edition, DiagnosticCatalog.StatementOperandRule,
                    $"STRING DELIMITED BY '{(dp.ALL() is not null ? "ALL " : "")}{WrittenSource.Of(dp.strUnstrOperand())}': the delimiter is a figurative constant that begins with "
                    + $"the word ALL, which literal-2 {ctx.Edition.Edition.Cite("must not be", "shall not be", y2002: "shall not be", y2014: "shall not be")} ({ctx.Edition.Edition.CiteRuleByChain("§2023:14.9.43.3 SR2", y2002: "§2002:14.8.39.2 SR2", y2014: "§2014:14.9.39.2 SR2")})",
                    $"STRING DELIMITED BY ALL literal ({ctx.Edition.Edition.CiteRuleByChain("§2023:14.9.43.3 SR2", y2002: "§2002:14.8.39.2 SR2", y2014: "§2014:14.9.39.2 SR2")})");
            if (Sr1Offence(d, ctx.Edition.Edition) is { } delimOffence)     // identifier-2 / literal-2 — SR1's second named position
                return Sr1Reject($"STRING DELIMITED BY '{WrittenSource.Of(dp.strUnstrOperand())}'", delimOffence);
            // SR3 — literal-2 shall not be a zero-length literal (§2023:8.3.3.1: contiguous delimiters). The run-time kernel
            // reads a zero-length delimiter as DELIMITED BY SIZE, which is GR3 b)'s rule for a zero-length IDENTIFIER-2
            // and is no licence for a zero-length literal-2.
            // At COBOL-85 no change record carries into this rule (the lineage records 2023's SR3 NEW), yet 1985 refuses the
            // literal: SR2 asks a nonnumeric literal, and the implementor allows "nonnumeric literals of 1 through 160
            // characters in length" (§1985:IV.4.2.2.2.1). So this citation is written by hand.
            if (IsZeroLengthLiteral(d))
                return Reject($"STRING DELIMITED BY {WrittenSource.Of(dp.strUnstrOperand())}: literal-2 is a zero-length literal "
                    + $"({ctx.Edition.Edition.CiteRule("§1985:VI.6.25.3 SR2; §1985:IV.4.2.2.2.1", "§2023:14.9.43.3 SR3",
                        y2002: "§2002:8.3.1.2.1.2 SR1", y2014: "§2014:14.9.39.2 SR3")}{ctx.Edition.Edition.Cite("", "; §2023:8.3.3.1", y2002: "", y2014: "; §2014:8.3.1.2")})");
            if (Sr8Offence(d, ctx.Edition.Edition) is { } delimSr8)
                return Reject($"STRING DELIMITED BY '{WrittenSource.Of(dp.strUnstrOperand())}' {delimSr8}");
            if (d is BoundFieldOperand { Place: var delimPlace } && IsVariableLengthGroup(delimPlace))
                return Reject($"STRING DELIMITED BY '{WrittenSource.Of(dp.strUnstrOperand())}': identifier-2 {StringVariableLengthOffence()}");
            delims[i] = d;
        }
        // Back-propagate each DELIMITED phrase over its preceding phraseless run (the general format attaches the
        // phrase AFTER the run); senders left with no phrase form the trailing run ⇒ SIZE (SR9).
        for (int i = n - 2; i >= 0; i--)
            if (!hasPhrase[i]) { delims[i] = delims[i + 1]; bySize[i] = bySize[i + 1]; hasPhrase[i] = hasPhrase[i + 1]; }
        var sendings = new List<BoundStringSending>(n);
        for (int i = 0; i < n; i++)
            sendings.Add(new BoundStringSending(values[i], delims[i], bySize[i] || delims[i] is null));

        // ⛔ EVERY RECEIVING OPERAND OF THIS STATEMENT RESOLVES AT THE RECEIVING CHOKEPOINT.
        // identifier-3 (INTO), identifier-4 (WITH POINTER), and UNSTRING's identifier-4/-5/-6/-7/-8 below are all
        // receivers — §2023:14.9.43.4 GR6 moves the characters into identifier-3 and has identifier-4 "increased by
        // one prior to the move of the next character"; §2023:14.9.48.4 GR13 increments identifier-7 "for each character
        // examined" and GR14 identifier-8 by "the number of identifier-4 receiving data items accessed" — so each
        // asks ReceivingOperandBinder.ResolveReceiving, where the
        // receiver-side rules live ONCE: §2023:8.4.3.15.3 SR1 admits PAGE-COUNTER (an integer-data-item context) and SR3
        // refuses LINE-COUNTER, §2023:13.10.4 GR1 refuses a constant-name, §2023:8.4.3.6.3 SR1 refuses EXCEPTION-OBJECT. The
        // sending resolver these sites used knew none of them.
        if (order.Receiving(() => host.Receiving.ResolveReceiving(st.stringIntoPhrase().receivingIdentifier())) is not { } into)
        {
            // The chokepoint reported it — not a deferral. The POINTER phrase and the ON OVERFLOW statements report their own faults.
            if (st.stringWithPointer()?.receivingIdentifier() is { } pointerBeside && host.Receiving.ResolveReceiving(pointerBeside) is { } besidePlace)
                _ = OperandClassScreen.Screen(ctx.Edition, OperandPositions.StringPointer, besidePlace, WrittenSource.Of(pointerBeside));
            _ = PhraseBlocks.Bind(st.conditionalPhrases(), ConditionalPhraseFamily.Overflow, b => host.Statements.BindBlocks([b]));
            return new BoundUnsupported("STRING INTO operand");
        }
        using var atInto = ctx.Edition.At(st.stringIntoPhrase().receivingIdentifier());
        string intoText = WrittenSource.Of(st.stringIntoPhrase().receivingIdentifier());
        // §2023:14.9.43.3 SR4–SR6, SR11 — bind-time rejections (each is refused at bind, not by a run-time loud stage on ILLEGAL
        // source: a statement that compiles clean would die when control reaches it).
        if (into is RefModPlace)
            return Reject($"STRING INTO '{intoText}': identifier-3 shall not be reference-modified ({ctx.Edition.Edition.CiteRuleByChain("§2023:14.9.43.3 SR4", y2002: "§2002:14.8.39.2 SR3", y2014: "§2014:14.9.39.2 SR4")})");
        if (into.Item.Pic is { } intoPic && ItemCategory.IsEditedCategory(intoPic))
            // SR5 excludes ANY edited item, so it asks the ONE reader of Table 2's three edited categories:
            // a private copy at this site would cover only the numeric-edited and alphanumeric-edited forms.
            return Reject($"STRING INTO '{intoText}': identifier-3 shall not reference an edited data item ({ctx.Edition.Edition.CiteRuleByChain("§2023:14.9.43.3 SR5", y2002: "§2002:14.8.39.2 SR4", y2014: "§2014:14.9.39.2 SR5")})");
        if (into.Item.Justified)
            return Reject($"STRING INTO '{intoText}': identifier-3 shall not be described with the JUSTIFIED clause ({ctx.Edition.Edition.CiteRuleByChain("§2023:14.9.43.3 SR5", y2002: "§2002:14.8.39.2 SR4", y2014: "§2014:14.9.39.2 SR5")})");
        if (StrongTypeModel.IsStrongGroup(into.Item))
            return Reject($"STRING INTO '{intoText}': identifier-3 shall not reference a strongly-typed group item ({ctx.Edition.Edition.CiteRuleByChain("§2023:14.9.43.3 SR6", y2002: "§2002:14.8.39.2 SR5", y2014: "§2014:14.9.39.2 SR6")})");
        if (IsVariableLengthGroup(into))
            return Reject($"STRING INTO '{intoText}': identifier-3 {StringVariableLengthOffence()}");
        // ⛔ DA7 — SR1 at BIND time. This check previously existed ONLY in StringEmitter as a run-time loud stage,
        // so `STRING … INTO <a COMP item>` compiled clean and crashed at the statement. It now asks the SAME
        // reader the two SENDING positions ask: one sentence, one predicate, three positions.
        var intoOperand = new BoundFieldOperand(into);
        if (Sr1Offence(intoOperand, ctx.Edition.Edition) is { } intoOffence)
            return Sr1Reject($"STRING INTO '{intoText}'", intoOffence);
        // ⛔ SR1's SECOND SENTENCE, and it is the same rule: "If any one of literal-1,
        // literal-2, identifier-1, identifier-2, or identifier-3 is of class national, then all shall be of
        // class national." It names FIVE operands and is enforced at all of them — `01 NN PIC N(2). 01 XX
        // PIC X(8). STRING NN DELIMITED BY SIZE INTO XX` must not compile clean and transcode silently. A rule
        // implemented at only some of its positions is a defect.
        // The ONE all-or-nothing predicate (UNSTRING SR3 and INSPECT SR4 state the same rule).
        CobolClass?[] stringClasses =
            [IntrinsicArgumentRules.ClassOf(intoOperand), .. values.Select(IntrinsicArgumentRules.ClassOf),
             .. delims.Select(d => d is null ? null : IntrinsicArgumentRules.ClassOf(d))];
        if (AllOrNothingClass.Violated(ctx.Edition.Edition, CobolClass.National, stringClasses))
        {
            string rule = ctx.Edition.Edition.CiteRuleFrom2002("§2002:14.8.39.2 SR1", "§2023:14.9.43.3 SR1", y2014: "§2014:14.9.39.2 SR1");
            return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.CharacterOperandClassMix, $"STRING INTO '{intoText}' "
                + AllOrNothingClass.Offence(CobolClass.National, rule) + $" ({rule})");
        }

        Place? pointer = null;
        if (st.stringWithPointer()?.receivingIdentifier() is { } pd)
        {
            using var atPointer = ctx.Edition.At(pd);
            if (order.Receiving(() => host.Receiving.ResolveReceiving(pd)) is not { } pp)
            {
                _ = PhraseBlocks.Bind(st.conditionalPhrases(), ConditionalPhraseFamily.Overflow, b => host.Statements.BindBlocks([b]));
                return new BoundUnsupported("STRING POINTER operand");   // identifier-4 is a receiver — the chokepoint reported it
            }
            if (!OperandClassScreen.Screen(ctx.Edition, OperandPositions.StringPointer, pp, WrittenSource.Of(pd)))
                return BoundRejected.Reported(ctx.Edition);
            if (PointerTooSmall(pp, into))
                return Reject($"STRING WITH POINTER '{WrittenSource.Of(pd)}': identifier-4 is too small to contain 1 plus the size of "
                    + $"identifier-3 '{intoText}' ({ctx.Edition.Edition.CiteRuleByChain("§2023:14.9.43.3 SR7", y2002: "§2002:14.8.39.2 SR6", y2014: "§2014:14.9.39.2 SR7")})");
            pointer = pp;
        }

        var (onOvf, notOvf) = PhraseBlocks.Bind(st.conditionalPhrases(), ConditionalPhraseFamily.Overflow, b => host.Statements.BindBlocks([b]));
        // StringEmitter identifies identifier-3 and identifier-4 at the start and stores each before ON OVERFLOW, so an
        // object-property receiver's accessors go there.
        ctx.Data.Procedure.ClaimInterleavedReceiver(into, pointer);
        // ⛔ §2023:14.6.4 GR7 — every identifier of the statement is identified ONCE, in source order (each sending and its delimiter,
        // identifier-3, identifier-4), as the statement's first operation, so a subscript naming the receiver or the pointer keeps the
        // value it had at the start. The identification point is a pre-op of the statement (BoundIdentify), after the activations of the
        // operands; a sending operand a later one's activation would overtake is held before it (OperandOrder.Sequence).
        var identification = new OperandIdentification(ctx.Data);
        var identifiedSendings = sendings.Select(x => x with
        {
            Value = identification.Identify(order.Of(x.Value)),
            Delimiter = identification.IdentifyOptional(order.Of(x.Delimiter)),
        }).ToList();
        var identifiedInto = identification.Identify(into);
        var identifiedPointer = identification.IdentifyOptional(pointer);
        identification.Queue();
        return new BoundStringStmt(identifiedSendings, identifiedInto, identifiedPointer, onOvf, notOvf)
        {
            // §2023:14.9.43.4 GR2 — a figurative literal-1 / literal-2 takes identifier-3's usage.
            CharacterCategory = IntrinsicArgumentRules.ClassOf(intoOperand) is CobolClass.National
                ? PicCategory.National : PicCategory.Alphanumeric,
        };
    }

    /// <summary>Whether an operand is a variable-length group (§2023:8.5.1.12), which §2023:14.9.43.3 SR11 bars from identifier-1, -2 and -3 of STRING
    /// and §2023:14.9.48.3 SR10 from identifier-1 to -5 of UNSTRING: the one question every one of those eight positions asks. The rules and the
    /// variable-length items are COBOL-2014's; no COBOL-2002 item has a variable length group's description.</summary>
    private static bool IsVariableLengthGroup(Place operand) => operand.Item.IsGroup && RecordTree.HasVariableLengthSubordinate(operand.Item);

    private string StringVariableLengthOffence() => "shall not specify a variable-length group "
        + $"({ctx.Edition.Edition.CiteRuleFrom2014("§2014:14.9.39.2 SR11", "§2023:14.9.43.3 SR11")}{ctx.Edition.Edition.CiteFrom2014("; §2014:8.5.1.9", "; §2023:8.5.1.12")})";

    private string UnstringVariableLengthOffence() => "shall not reference a variable-length group "
        + $"({ctx.Edition.Edition.CiteRuleFrom2014("§2014:14.9.44.2 SR10", "§2023:14.9.48.3 SR10")}{ctx.Edition.Edition.CiteFrom2014("; §2014:8.5.1.9", "; §2023:8.5.1.12")})";

    /// <summary>Bind UNSTRING (ISO §2023:14.9.48). The sender must be category alphanumeric or national (SR2 — a
    /// numeric [INCLUDING usage DISPLAY], numeric-edited, or boolean sender is rejected); each INTO target's data references arrive in
    /// order [receiver, DELIMITER IN?, COUNT IN?] keyed off the DELIMITER/COUNT tokens, both legal only under a
    /// DELIMITED phrase (SR7); COUNT IN / TALLYING are integer items (SR5) and the pointer per SR6. The grammar's
    /// ambiguous <c>DELIMITED ALL "0"</c> may parse as the figurative ALL-literal — SR1 forbids that figurative
    /// here, so the binder reads it as the UNSTRING ALL phrase over the plain literal.</summary>
    public BoundStatement BindUnstring(Core.UnstringStatementContext un)
    {
        // DA4: the sender is an identifier, so it may be a function-identifier (§2023:14.9.48.2 + §2023:8.4.3.1.2 Format 1).
        string senderText = WrittenSource.Of(un.sendingIdentifier());
        using var atSender = ctx.Edition.At(un.sendingIdentifier());
        var order = host.OperandOrder.Operands(identificationStep: true);   // identifier-1 and the delimiters, as written (§2023:14.6.4 GR7)
        var source = order.Operand(() => StrUnstrSender(un.sendingIdentifier(), $"UNSTRING source '{senderText}'"));
        // A refused operand refuses the statement, after the other operands are bound: each reports its own fault.
        BoundStatement? refusal = source is BoundOperandError ? new BoundUnsupported($"UNSTRING source '{senderText}'") : null;
        // ⛔ identifier-1 IS AN IDENTIFIER, NOT A LITERAL SLOT. §2023:13.10.3 SR2 lets a constant-name stand
        // "anywhere that a format specifies a literal", and the UNSTRING format specifies identifier-1 only (SR8: "the
        // data item referenced by identifier-1 is the sending operand") — whereas STRING's identifier-1/literal-1 and
        // both verbs' delimiter operands DO specify a literal, so StrUnstrSender, which serves all four positions,
        // substitutes the constant's literal there and is right to. This is the one position it must refuse: the
        // receiving side already does (COBOL1548), and without this the two arms disagree. A symbolic-character is a
        // literal by the same ONE alias resolution (a figurative constant, §2023:12.3.7.4 GR11a).
        // "Identifier-1 is a data item": 2023 says so in SR8, whose lineage record is 1985's GR2 ("represents the sending
        // area"); the 1985 rule that refuses a literal here is SR2 ("Identifier-1 ... must reference data items"), so the
        // citation is by hand.
        if (un.sendingIdentifier().dataReference() is { } aliasRef && host.Literal.LiteralAliasOf(aliasRef) is { } alias)
            return Reject(alias.Constant is not null
                ? $"UNSTRING sender '{senderText}' is a constant-name, which stands only where a format specifies a "
                    + $"literal; identifier-1 is a data item ({ctx.Edition.Edition.CiteRule("§1985:VI.6.27.3 SR2", "§2023:14.9.48.3 SR8", y2002: "§2002:14.8.44.2 SR8", y2014: "§2014:14.9.44.2 SR8")}{ctx.Edition.Edition.Cite("", "; §2023:13.10.3 SR2", y2002: "; §2002:13.9.2 SR2", y2014: "; §2014:13.10.2 SR2")})"
                : $"UNSTRING sender '{senderText}' is a symbolic-character, a figurative constant ({ctx.Edition.Edition.CiteRule("§1985:III.2", "§2023:12.3.7.4 GR11a", y2002: "§2002:12.2.6.3 GR11a", y2014: "§2014:12.3.6.3 GR11a")}); "
                    + $"identifier-1 is a data item ({ctx.Edition.Edition.CiteRule("§1985:VI.6.27.3 SR2", "§2023:14.9.48.3 SR8", y2002: "§2002:14.8.44.2 SR8", y2014: "§2014:14.9.44.2 SR8")})");
        // SR2 — identifier-1 (the sender) shall be category alphanumeric or national (a fixed-length group and a
        // reference-modified slice are alphanumeric-image senders and remain permitted). A numeric item — INCLUDING
        // usage DISPLAY, whose zoned image would otherwise be examined as characters — a numeric-edited item, or a
        // boolean item is not a permitted sender. The screen reads the CATEGORY off whichever shape arrived: a
        // field's PICTURE, or an intrinsic's §2023:15.2 result category.
        if (UnstringSenderCategory(source) is { } badCat)
            return Reject($"UNSTRING sender '{senderText}' is category {badCat} "
                + $"(identifier-1 shall reference a data item of category {UnstringCategories}, {ctx.Edition.Edition.CiteRuleByChain("§2023:14.9.48.3 SR2", y2002: "§2002:14.8.44.2 SR2", y2014: "§2014:14.9.44.2 SR2")})");
        if (source is BoundFieldOperand { Place: var sentPlace } && IsVariableLengthGroup(sentPlace))
            return Reject($"UNSTRING sender '{senderText}' {UnstringVariableLengthOffence()}");

        var delims = new List<BoundUnstringDelimiter>();
        if (un.unstringDelimiterPhrase() is { } dp)
            foreach (var item in dp.unstringDelimiterItem())
            {
                bool all = item.ALL() is not null;
                using var atDelimiter = ctx.Edition.At(item.strUnstrOperand());
                var v = order.Operand(() => StrUnstrOperand(item.strUnstrOperand(), "UNSTRING delimiter"));
                // SR1 — literal-1 and literal-2 shall be neither a figurative constant that begins with the word ALL
                // nor a zero-length literal. `ALL ALL ","` and `ALL ALL SPACES` are the ALL phrase
                // followed by exactly such a figurative; the fold below would otherwise read both ALLs as one.
                string delimText = WrittenSource.Of(item.strUnstrOperand());
                if (all && BeginsWithAllWord(item.strUnstrOperand(), v))
                    return Reject($"UNSTRING DELIMITED BY ALL: the delimiter '{delimText}' is a figurative constant that "
                        + $"begins with the word ALL, which literal-1 and literal-2 shall not be ({ctx.Edition.Edition.CiteRuleByChain("§2023:14.9.48.3 SR1", y2002: "§2002:14.8.44.2 SR1", y2014: "§2014:14.9.44.2 SR1")})");
                if (IsZeroLengthLiteral(v))
                    return Reject($"UNSTRING DELIMITED BY {(all ? "ALL " : "")}{delimText}: the delimiter is "
                        + $"a zero-length literal, which literal-1 and literal-2 shall not be ({ctx.Edition.Edition.CiteRuleByChain("§2023:14.9.48.3 SR1", y2002: "§2002:8.3.1.2.1.2 SR1", y2014: "§2014:14.9.44.2 SR1")}{ctx.Edition.Edition.Cite("", "; §2023:8.3.3.1", y2002: "", y2014: "; §2014:8.3.1.2")})");
                // SR1 names the LITERAL positions (category alphanumeric or national) and SR2 the identifier ones, in
                // the same clause. The sweep that screened only the sender left a numeric or edited DELIMITED BY
                // operand binding clean, and the literal arms were never asked at all.
                if (UnstringSenderCategory(v) is { } badDelim)
                    return Reject(v is BoundFieldOperand or BoundComputedOperand or BoundNumericLiteral { FunctionValue: true }   // a folded function is an identifier (SR2), not a literal
                        ? $"UNSTRING delimiter '{delimText}' is category {badDelim} (identifier-2 and identifier-3 shall "
                          + $"reference data items of category {UnstringCategories}, {ctx.Edition.Edition.CiteRuleByChain("§2023:14.9.48.3 SR2", y2002: "§2002:14.8.44.2 SR2", y2014: "§2014:14.9.44.2 SR2")})"
                        : $"UNSTRING delimiter '{delimText}' is a {badDelim} literal (literal-1 and literal-2 shall be "
                          + $"{ctx.Edition.Edition.Choose("nonnumeric literals", "literals of the category alphanumeric or national")}, {ctx.Edition.Edition.CiteRuleByChain("§2023:14.9.48.3 SR1", y2002: "§2002:14.8.44.2 SR1", y2014: "§2014:14.9.44.2 SR1")})");
                if (v is BoundFieldOperand { Place: var delimPlace } && IsVariableLengthGroup(delimPlace))
                    return Reject($"UNSTRING delimiter '{delimText}' {UnstringVariableLengthOffence()}");
                // ⛔ A FIGURATIVE ALL-LITERAL IS THE ALL PHRASE ONLY WHEN THE WORD ALL IS WRITTEN. The grammar
                // reads `DELIMITED BY ALL "0"` as the ALL figurative (BeginsWithAll), and SR1 forbids that figurative here, so
                // the binder reads it as the ALL phrase over the plain literal. A BARE symbolic-character is the same
                // BoundAllLiteral without the word (BeginsWithAll false, §2023:12.3.7.4 GR11): it is ONE
                // occurrence of its character, and GR7's collapse of contiguous delimiters belongs to the ALL phrase
                // alone, so two contiguous ones leave a receiving area space-/zero-filled (GR8).
                if (v is BoundAllLiteral allLit)
                {
                    v = new BoundStringLiteral(allLit.Literal) { Category = allLit.Category, IsRefused = allLit.IsRefused, NoValue = allLit.NoValue };
                    all |= allLit.BeginsWithAll;
                }
                delims.Add(new BoundUnstringDelimiter(v, all));
            }

        var areas = new List<(Place Target, Place? DelimiterIn, Place? CountIn)>();
        foreach (var t in un.unstringIntoPhrase().unstringIntoTarget())   // ONE INTO, then the receivers (§2023:14.9.48.2)
        {
            var drefs = t.receivingIdentifier();
            using var atInto = ctx.Edition.At(drefs[0]);
            var target = order.Receiving(() => host.Receiving.ResolveReceiving(drefs[0]));
            if (target is null) refusal ??= new BoundUnsupported("UNSTRING INTO operand");   // identifier-4 is a receiver — the chokepoint reported it
            // SR4 — identifier-4 shall be (usage display + category alphabetic/alphanumeric/numeric) or (usage
            // national + category national/numeric). A fixed-length group (SR10) and a reference-modified slice
            // are alphanumeric-image receivers and are exempt; edited, COMP/packed/COMP-5, index, and float
            // receivers are not permitted.
            // ⛔ DA7: a COMPILE-TIME diagnostic. The verdict was already correct and already computed HERE,
            // but returning only BoundUnsupported let the illegal program compile clean and throw when control
            // reached the UNSTRING. An alphanumeric or national group stays exempt — §2023:14.9.43.4 GR3a's
            // alphanumeric-MOVE semantics carry a group receiver, including one holding a BINARY/PACKED leaf
            // (V59) — but a BIT group is class and category boolean (§2023:13.18.29.4 GR1a) and a strongly-typed group's
            // category is its type-name (§2023:8.5.2.1), neither of which SR4's list admits (the receiver
            // arm does not exempt every group, as Sr2OffendingCategory's sender arm does not).
            if (target?.DenotedItem is not null
                && (target.Item.IsGroup
                    ? target.Item.GroupUsage is GroupUsage.Bit || StrongTypeModel.IsStrongGroup(target.Item)
                    : !UnstringReceiverAllowed(target.Item.Pic)))
            {
                return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.CharacterOperandUsage,
                    $"UNSTRING INTO '{WrittenSource.Of(drefs[0])}' requires "
                    + ctx.Edition.Edition.Cite(
                        "a usage-display alphabetic, alphanumeric or numeric receiver, a numeric one without the symbol P; "
                        + "edited, COMP, packed, index and float receivers have no character image (§1985:VI.6.27.3 SR3)",
                        UnstringReceiverSr4("§2023:8.5.2.1", "ISO §2023:14.9.48.3 SR4"),
                        y2002: UnstringReceiverSr4("§2002:8.5.2", "ISO §2002:14.8.44.2 SR4"),
                        y2014: UnstringReceiverSr4("§2014:8.5.2", "ISO §2014:14.9.44.2 SR4")));
            }
            bool hasDelim = t.DELIMITER() is not null, hasCount = t.COUNT() is not null;
            if ((hasDelim || hasCount) && un.unstringDelimiterPhrase() is null)
                return Reject("UNSTRING DELIMITER IN / COUNT IN: the DELIMITED BY phrase shall be specified when either "
                    + $"is written ({ctx.Edition.Edition.CiteRuleByChain("§2023:14.9.48.3 SR7", y2002: "§2002:14.8.44.2 SR7", y2014: "§2014:14.9.44.2 SR7")})");
            if (target is not null && IsVariableLengthGroup(target))
                return Reject($"UNSTRING INTO '{WrittenSource.Of(drefs[0])}' {UnstringVariableLengthOffence()}");
            int next = 1;
            Place? delimIn = null, countIn = null;
            if (hasDelim)
            {
                using var atDelimiterIn = ctx.Edition.At(drefs[next]);
                var d5 = order.Receiving(() => host.Receiving.ResolveReceiving(drefs[next]));
                if (d5 is null) refusal ??= new BoundUnsupported("UNSTRING DELIMITER IN operand");   // identifier-5 is a receiver — the chokepoint reported it
                // identifier-5 is SR2's fourth name — the delimiter RECEIVER shares the
                // category rule, not SR4's receiver list.
                if (d5 is not null && Sr2OffendingCategory(d5) is { } badD5)
                    return Reject($"UNSTRING DELIMITER IN '{WrittenSource.Of(drefs[next])}' is category {badD5} "
                        + $"(identifier-5 shall reference a data item of category {UnstringCategories}, "
                        + $"{ctx.Edition.Edition.CiteRuleByChain("§2023:14.9.48.3 SR2", y2002: "§2002:14.8.44.2 SR2", y2014: "§2014:14.9.44.2 SR2")})");
                if (d5 is not null && IsVariableLengthGroup(d5))
                    return Reject($"UNSTRING DELIMITER IN '{WrittenSource.Of(drefs[next])}' {UnstringVariableLengthOffence()}");
                delimIn = d5;
                next++;
            }
            if (hasCount)
            {
                using var atCountIn = ctx.Edition.At(drefs[next]);
                var c6 = order.Receiving(() => host.Receiving.ResolveReceiving(drefs[next]));
                if (c6 is null) refusal ??= new BoundUnsupported("UNSTRING COUNT IN operand");   // identifier-6 is a receiver — the chokepoint reported it
                else if (!OperandClassScreen.Screen(ctx.Edition, OperandPositions.UnstringCountIn, c6, WrittenSource.Of(drefs[next])))
                    return BoundRejected.Reported(ctx.Edition);
                countIn = c6;
            }
            if (target is not null) areas.Add((target, delimIn, countIn));
        }

        // ⛔ SR3: "If any of identifier-1, identifier-2, identifier-3, identifier-4, identifier-5,
        // literal-1, or literal-2 are of category national, then all shall be of category national" — the rule shape
        // STRING SR1 and INSPECT SR4 share, asked of the ONE predicate. identifier-6 (COUNT IN) is not named.
        // ⚖ A NUMERIC identifier-4 answers with its USAGE. SR4 admits a numeric receiver of usage display OR usage
        // national — "usage display and category alphabetic, alphanumeric, or numeric; or … usage national and
        // category national or numeric" — and read by CATEGORY alone SR3 would make the second arm unusable (a
        // numeric receiver is never category national, so no national sender could ever reach it), which no reading
        // of the two rules together supports. SR4's own pairing is the answer: a usage-national numeric receiver
        // stands with the national operands, a usage-display one with the others (DETERMINATION D-UN3,
        // docs/CONFORMANCE.md §3).
        CobolClass?[] sr3Classes =
        [
            IntrinsicArgumentRules.ClassOf(source),
            .. delims.Select(d => IntrinsicArgumentRules.ClassOf(d.Value)),
            .. areas.Select(a => a.Target.DenotedItem is not null && a.Target.Item.OperandPic is { Category: PicCategory.Numeric } np
                ? (CobolClass?)(np.Usage is Usage.National ? CobolClass.National : CobolClass.Alphanumeric)
                : IntrinsicArgumentRules.ClassOf(new BoundFieldOperand(a.Target))),
            .. areas.Where(a => a.DelimiterIn is not null).Select(a => IntrinsicArgumentRules.ClassOf(new BoundFieldOperand(a.DelimiterIn!))),
        ];
        if (AllOrNothingClass.Violated(ctx.Edition.Edition, CobolClass.National, sr3Classes))
        {
            string rule = ctx.Edition.Edition.CiteRuleFrom2002("§2002:14.8.44.2 SR3", "§2023:14.9.48.3 SR3", y2014: "§2014:14.9.44.2 SR3");
            return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.CharacterOperandClassMix, $"UNSTRING '{senderText}' "
                + AllOrNothingClass.Offence(CobolClass.National, rule) + $" ({rule})");
        }

        Place? pointer = null;
        if (un.unstringWithPointer()?.receivingIdentifier() is { } pd)
        {
            using var atPointer = ctx.Edition.At(pd);
            var pp = order.Receiving(() => host.Receiving.ResolveReceiving(pd));
            if (pp is null) refusal ??= new BoundUnsupported("UNSTRING POINTER operand");   // identifier-7 is a receiver — the chokepoint reported it
            else if (!OperandClassScreen.Screen(ctx.Edition, OperandPositions.UnstringPointer, pp, WrittenSource.Of(pd)))
                return BoundRejected.Reported(ctx.Edition);
            if (pp is not null && source is BoundFieldOperand { Place: var sizedSender } && PointerTooSmall(pp, sizedSender))
                return Reject($"UNSTRING WITH POINTER '{WrittenSource.Of(pd)}': identifier-7 is too small to contain 1 plus the size of "
                    + $"identifier-1 '{senderText}' ({ctx.Edition.Edition.CiteRuleByChain("§2023:14.9.48.3 SR6", y2002: "§2002:14.8.44.2 SR6", y2014: "§2014:14.9.44.2 SR6")})");
            pointer = pp;
        }
        Place? tallying = null;
        if (un.unstringTallying()?.receivingIdentifier() is { } td)
        {
            using var atTallying = ctx.Edition.At(td);
            var tp = order.Receiving(() => host.Receiving.ResolveReceiving(td));
            if (tp is null) refusal ??= new BoundUnsupported("UNSTRING TALLYING operand");   // identifier-8 is a receiver — the chokepoint reported it
            else if (!OperandClassScreen.Screen(ctx.Edition, OperandPositions.UnstringTallying, tp, WrittenSource.Of(td)))
                return BoundRejected.Reported(ctx.Edition);
            tallying = tp;
        }

        var (onOvf, notOvf) = PhraseBlocks.Bind(un.conditionalPhrases(), ConditionalPhraseFamily.Overflow, b => host.Statements.BindBlocks([b]));
        if (refusal is not null) return refusal;

        // ⛔ GR11 c) / d) ARE MOVES. "The characters examined … shall be treated as an elementary
        // national data item if identifier-1 is of category national, and otherwise as an elementary alphanumeric
        // data item, and shall be moved into the current receiving area according to the rules for the MOVE
        // statement" — so the statement's conceptual item is minted once, and every receiver's store is a MOVE
        // from it bound through the ONE move binder. The emitter carries no private copy of the MOVE rules
        // per receiver category: a copy is where ANY LENGTH, reference-modified and dynamic-length receivers
        // go missing. Bound AFTER every syntax screen above, so a refused statement mints nothing. The same
        // category is GR7's figurative-delimiter context (BoundUnstringStmt.CharacterCategory).
        var itemCategory =IntrinsicArgumentRules.ClassOf(source) is CobolClass.National
            ? PicCategory.National : PicCategory.Alphanumeric;
        var examined = ConceptualItem(itemCategory, "unstring");
        Place? delimiting = areas.Any(a => a.DelimiterIn is not null) ? ConceptualItem(itemCategory, "unsdelim") : null;
        var receivers = new List<BoundUnstringReceiver>(areas.Count);
        foreach (var (target, delimIn, countIn) in areas)
            receivers.Add(new BoundUnstringReceiver(
                target, delimIn, countIn,
                host.Move.BindMoveOf(new BoundFieldOperand(examined), [target], ImplicitMovePhrase.UnstringInto),
                delimIn is null ? null
                    : host.Move.BindMoveOf(new BoundFieldOperand(delimiting!), [delimIn], ImplicitMovePhrase.UnstringDelimiterIn),
                // GR8 — "zero-filled if it is described as numeric": a receiver DESCRIBED as numeric (a
                // reference-modified slice is the §2023:8.4.3.3.4 GR6 unique item, not the numeric description).
                target.DenotedItem is not null && target.Item.OperandPic is { Category: PicCategory.Numeric }
                    ? host.Move.BindMoveOf(new BoundFigurative('Z'), [target], ImplicitMovePhrase.UnstringInto)
                    : null));
        // StringEmitter identifies every receiver at the start and stores each before ON OVERFLOW; the
        // INTO and DELIMITER IN receivers are claimed by the implicit MOVEs that store them (MoveBinder.BindMoveOf).
        ctx.Data.Procedure.ClaimInterleavedReceiver([.. receivers.Select(r => r.CountIn), pointer, tallying]);
        // ⛔ §2023:14.6.4 GR7 — every identifier of the statement is identified ONCE, left to right (identifier-1, each DELIMITED BY
        // identifier, each receiving area's INTO / DELIMITER IN / COUNT IN, then WITH POINTER and TALLYING IN), as its first operation:
        // §2023:14.9.48.4 states no other timing, so `UNSTRING S INTO I UE(I)` stores into UE(1), the occurrence I named before the
        // first store changed it. The implicit MOVEs are retargeted onto the identified places.
        var identification = new OperandIdentification(ctx.Data);
        var identifiedSource = identification.Identify(order.Of(source));
        var identifiedDelims = delims.Select(d => d with { Value = identification.Identify(order.Of(d.Value)) }).ToList();
        var identifiedReceivers = new List<BoundUnstringReceiver>(receivers.Count);
        foreach (var r in receivers)
        {
            var target = identification.Identify(r.Target);
            var delimIn = identification.IdentifyOptional(r.DelimiterIn);
            var countIn = identification.IdentifyOptional(r.CountIn);
            identifiedReceivers.Add(new BoundUnstringReceiver(
                target, delimIn, countIn,
                r.Store.Retargeted([target]),
                r.DelimiterStore?.Retargeted([delimIn!]),
                r.ZeroFill?.Retargeted([target])));
        }
        var identifiedPointer = identification.IdentifyOptional(pointer);
        var identifiedTallying = identification.IdentifyOptional(tallying);
        identification.Queue();
        return new BoundUnstringStmt(identifiedSource, identifiedDelims, identifiedReceivers, identifiedPointer, identifiedTallying, onOvf, notOvf)
        {
            CharacterCategory = itemCategory, Examined = examined, Delimiting = delimiting,
        };

        Place ConceptualItem(PicCategory category, string tag) =>
            host.SendingValue.ConceptualCharacterItem(category, tag)
            ?? throw new InvalidOperationException($"UNSTRING: the {tag} conceptual item (ISO §2023:14.9.48.4 GR11) did not resolve");
    }

    /// <summary>Bind a STRING/UNSTRING SENDING operand position (exactly one of a function-identifier, a data
    /// reference, a literal, or a figurative constant per the grammar). A figurative word is the implicit
    /// ONE-character item (STRING GR2 / UNSTRING GR7); the callers screen the ALL-literal figurative per their SRs.
    /// <para>
    /// ⛔ DA4 — the function-identifier arm. §2023:14.9.43.2 and §2023:14.9.48.2 write these operands as identifier-N, and
    /// §2023:8.4.3.1.2 Format 1 makes <c>function-identifier-1</c> a FORMAT of an identifier, so a function is
    /// admissible in every one of them; §2023:8.4.3.2.3 SR1 excludes it only from a RECEIVING operand, which is why the
    /// INTO phrases do not route through here. Before this, <c>STRING FUNCTION ORD(C) DELIMITED BY SIZE INTO A</c>
    /// did not even PARSE ("no viable alternative at input 'FUNCTION'"), so DA2's string-context renderer could
    /// never be reached — the rejection happened a whole stage earlier.
    /// </para>
    /// <para>ONE helper serves all four sending positions (STRING identifier-1 and identifier-2, UNSTRING
    /// identifier-1 and the DELIMITED BY … OR … items), so this arm is written once rather than four times. The
    /// grammar names the two shapes — <c>strUnstrOperand</c> (identifier or literal) and its strict subset
    /// <c>sendingIdentifier</c> (identifier only) — so this takes ONE context parameter rather than a row of
    /// mutually-exclusive nullable ones that a caller could transpose.</para>
    /// </summary>
    private BoundOperand StrUnstrOperand(Core.StrUnstrOperandContext? op, string role)
        => op is null ? BoundFailure.Refused<BoundOperandError>(ctx.Edition, role)
        : op.sendingIdentifier() is { } snd ? StrUnstrSender(snd, role)
        : op.literal() is { } lit ? host.Literal.LiteralOperand(lit)
        : op.figurativeConstant() is { } fig ? host.Literal.FigurativeOperand(fig)
        : BoundFailure.Refused<BoundOperandError>(ctx.Edition, role);

    /// <summary>The narrower SENDER shape — an identifier only, no literal, as §2023:14.9.48.2's `UNSTRING identifier-1` prints it —
    /// screened for an INDEX-NAME (kb/Work R16): STRING/UNSTRING are none
    /// of §2023:13.18.38.3 SR7's five index-name contexts, and this funnel serves all four sending positions — the
    /// one place, so the diagnostic cannot cover three slots and miss the fourth. Before, the reference
    /// compiled clean and aborted at run time in the string channel.</summary>
    private BoundOperand StrUnstrSender(Core.SendingIdentifierContext sender, string role)
    {
        using var operandAt = ctx.Edition.At(sender);   // the operand's own position, not the statement's
        var op = host.SendingId.Bind(sender, role);
        return host.Operand.ScreenIndexNameOperand(op, WrittenSource.Of(sender), role)
            ? BoundFailure.Refused<BoundOperandError>(ctx.Edition, $"{role}: the index-name '{WrittenSource.Of(sender)}' (ISO §2023:13.18.38.3 r7)")
            : op;
    }

    /// <summary>⛔ ISO §2023:14.9.43.3 SR1 AS ONE PREDICATE — the OFFENCE phrase for a STRING operand, or
    /// <see langword="null"/> when the operand is admitted. The rule is ONE sentence with two halves and it
    /// reaches every operand position of the statement but identifier-4:
    /// <list type="bullet">
    /// <item>"All literals shall be described as alphanumeric, boolean, or national literals" — so a NUMERIC
    /// literal is not a STRING operand, in the sending position or the DELIMITED BY position.</item>
    /// <item>"all identifiers, except identifier-4, shall be described implicitly or explicitly as usage display
    /// or national" — identifier-4 is the POINTER, so identifier-1, identifier-2 AND identifier-3 are covered.
    /// A reference-modified operand answers with identifier-1's own usage, which is what §2023:8.4.3.3.4 GR6 gives
    /// the unique data item ("the same class, category, and usage as that defined for identifier-1").</item>
    /// </list>
    /// <para>An ALPHANUMERIC or NATIONAL GROUP is EXEMPT: §2023:8.5.2.1 treats an alphanumeric group as usage display,
    /// and §2023:14.9.43.4 GR3a defines the transfer "in accordance with the MOVE statement rules for
    /// alphanumeric-to-alphanumeric moves", which admit a group — including one holding a BINARY/PACKED leaf (V59).
    /// A BIT group is NOT: §2023:13.18.29.4 GR1b makes it an elementary item of usage bit.
    /// A STRONGLY-TYPED group is NOT: its class is its type-name and nothing gives it a usage, so SR1 reads the
    /// usage off its elementary items and refuses one holding a leaf that is neither display nor national.</para>
    /// <para>A FUNCTION-IDENTIFIER is described by its §2023:15.2 type, not by a data description entry (§2023:8.4.3.2.1 — "the
    /// unique data item that results from the evaluation of a function"): an alphanumeric function has "an implicit
    /// usage display" and a national function "an implicit usage national" and are admitted, a boolean function has
    /// "an implicit usage bit" and is refused, and the numeric, integer and index functions state no usage, so SR1's
    /// "described implicitly or explicitly as usage display or national" is not met (the choice is recorded in
    /// docs/CONFORMANCE.md). The folded FUNCTION LENGTH is one of them, and is
    /// refused as the function it is, not as a numeric literal.</para>
    /// <para>Edition-invariant: SR1 is unchanged at 85/2002/2014/2023.</para></summary>
    private static string? Sr1Offence(BoundOperand op, EditionInfo edition) => op switch
    {
        // ⛔ A FUNCTION-IDENTIFIER IS AN IDENTIFIER, SO IT IS ASKED THE USAGE HALF. §2023:15.2 gives only the
        // alphanumeric (display) and national functions a usage SR1 admits: a numeric or integer function states none and a
        // boolean one is usage bit, so `STRING FUNCTION INTEGER(N) …` was an under-rejection, and FUNCTION LENGTH(G), which
        // the binder FOLDS to a numeric literal, was refused as "a numeric literal" — a function-identifier is "the unique
        // data item that results from the evaluation of a function" (§2023:8.4.3.2.1), never a literal. One arm for the
        // call, the lowered tree and the fold; it precedes the literal arm so the fold never reaches it.
        _ when IntrinsicArgumentRules.FunctionIsNotDisplayOrNational(op, out var functionCategory) =>
            $"is {IntrinsicArgumentRules.FunctionUsageReason(functionCategory, edition)}, so it is not described as usage display or national; "
            + UsageRequirement(edition),
        BoundNumericLiteral => "is a numeric literal; " + edition.Cite("SR2 admits only nonnumeric literals",
            "SR1 admits only alphanumeric, boolean and national literals",
            y2002: "SR1 admits only alphanumeric, boolean and national literals",
            y2014: "SR1 admits only alphanumeric, boolean and national literals"),
        // ⛔ THE USAGE HALF IS THE ONE PREDICATE (with INSPECT SR1/SR2: ItemCategory.IsDisplayOrNationalUsage).
        // Re-deriving it from `Pic.Usage` guarded by !IsGroup would let a BIT GROUP — §2023:13.18.29.4 GR1b "treated
        // as though it were an elementary data item of usage bit" — fall to `_ => null` and compile clean, where INSPECT
        // refuses the same group under the word-identical sentence. Every shape is read by ItemCategory: an elementary
        // item, a bit or national group by its as-if usage, an alphanumeric group as display (§2023:8.5.2.1), and a
        // STRONGLY-TYPED group — whose class and category are its type-name and which the standard gives
        // no usage — by the elementary items it is made of: one holding a POINTER / OBJECT REFERENCE / BINARY ... leaf would be
        // compiled and then abort at run time in the Tier-C whole-group island.
        BoundFieldOperand { Place: { } p } when p.DenotedItem is not null
            && ItemCategory.UsageOutsideDisplayOrNational(p.Item) is { } outside =>
            UsageOffence(p.Item, outside, edition),
        // ⛔ A COUNTER REGISTER IS AN IDENTIFIER TOO: PAGE-COUNTER and LINE-COUNTER are "temporary
        // unsigned integer data items" (§2023:8.4.3.15.4 GR1) whose implicit description is a 32-bit binary integer
        // (AlgebraicRanges.CounterRegisterUsage), so SR1's "usage display or national" refuses them as it refuses a
        // declared BINARY item. The binder carries the register as a computed operand (it is runtime state), which
        // the field arm above never sees; LINAGE-COUNTER's PIC 9(d) is usage display and passes.
        BoundComputedOperand when InspectRules.CounterOutsideDisplay(op, edition) is { } counter => counter + "; " + UsageRequirement(edition),
        _ => null,
    };

    /// <summary>The phrase naming WHICH item keeps <paramref name="operand"/> from SR1's usage sentence: the operand
    /// itself (an elementary item, or a bit group that is one by §2023:13.18.29.4 GR1b) or the leaf a strongly-typed group
    /// holds. <paramref name="outside"/> comes from <see cref="ItemCategory.UsageOutsideDisplayOrNational"/>.</summary>
    private static string UsageOffence(DataItem operand, DataItem outside, EditionInfo edition)
    {
        string usage = ItemCategory.UsageOf(outside) is { } u ? UsageFamilies.UsageWord(u) : "(none)";
        string requirement = "which has no character image; " + UsageRequirement(edition);
        if (!ReferenceEquals(outside, operand))
            return $"is a strongly-typed group item holding '{outside.DisplayName}' of USAGE {usage}, "
                + requirement + ", and a strongly-typed group's usage is that of the elementary items it is made of "
                + $"({edition.CiteFrom2002("§2002:8.5.2", "§2023:8.5.2.1", y2014: "§2014:8.5.2")} gives only an alphanumeric group the usage of display)";
        return outside.IsGroup
            ? $"is a bit group item, an elementary item of USAGE {usage} ({edition.CiteRuleFrom2002("§2002:13.16.27.3 GR1", "§2023:13.18.29.4 GR1", y2014: "§2014:13.18.29.3 GR1")}), " + requirement
            : $"is an elementary item of USAGE {usage}, " + requirement;
    }

    /// <summary>The ONE report site for SR1's FIRST sentence (ISO §2023:14.9.43.3 — the usage / literal-kind rule) — so
    /// the three identifier positions and the two literal positions cannot drift onto different diagnostics for
    /// one sentence. The SECOND sentence (the all-national rule) is the rule shape UNSTRING SR3 and INSPECT SR4
    /// share, and reports through <see cref="AllOrNothingClass"/> as COBOL2306.</summary>
    private BoundStatement Sr1Reject(string where, string offence)
    {
        return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.CharacterOperandUsage,
            $"{where} {offence} ({ctx.Edition.Edition.CiteRuleByChain("§2023:14.9.43.3 SR1", y2002: "§2002:14.8.39.2 SR1", y2014: "§2014:14.9.39.2 SR1")})");
    }

    /// <summary>UNSTRING's receiver rule as the 2002 text and later word it, naming the edition's category clause
    /// (<paramref name="categoryClause"/>) and its own rule (<paramref name="rule"/>).</summary>
    private static string UnstringReceiverSr4(string categoryClause, string rule) =>
        "a usage-display alphabetic/alphanumeric/numeric or usage-national national/numeric receiver, a numeric one without the symbol P; "
        + "edited, COMP, packed, index, float and boolean (bit-group) receivers have no character image, "
        + $"and a strongly-typed group's category is its type-name ({categoryClause}) ({rule})";

    /// <summary>The usage sentence of STRING's identifier rule, as the edition in force words and numbers it: SR1 of the
    /// 2002 text and later ("shall be usage display or national"), SR2 of COBOL-85 ("must be described implicitly or
    /// explicitly as USAGE IS DISPLAY", which has no national usage).</summary>
    private static string UsageRequirement(EditionInfo edition) => edition.Cite(
        "SR2 requires every identifier except the POINTER to be described implicitly or explicitly as USAGE IS DISPLAY",
        "SR1 requires every identifier except the POINTER to be usage display or national",
        y2002: "SR1 requires every identifier except the POINTER to be usage display or national",
        y2014: "SR1 requires every identifier except the POINTER to be usage display or national");

    /// <summary>ISO §2023:14.9.48.3 SR2 — the OFFENDING category of an UNSTRING sender (as its printable name), or
    /// <see langword="null"/> when it is a permitted one. Reads the category off whichever operand shape the
    /// sender is: a FIELD's PICTURE (a group has none and is an alphanumeric-image sender, so it passes), or a
    /// numeric/boolean intrinsic's §2023:15.2 RESULT category. A string-class function (UPPER-CASE, TRIM,
    /// SUBSTITUTE …) is a permitted sender; FUNCTION ORD or a boolean function is not, for exactly the reason a
    /// numeric ITEM is not. An alphanumeric-EDITED or national-EDITED item (Category Alphanumeric/National WITH
    /// an EditMask — there is no *Edited enum member for them) is category alphanumeric-edited/national-edited,
    /// NOT the category alphanumeric/national SR2 names (a screen that matches the bare category passes
    /// them).</summary>
    private string? UnstringSenderCategory(BoundOperand source) => source switch
    {
        BoundFieldOperand f => Sr2OffendingCategory(f.Place),
        // ⛔ THE LITERAL ARMS OF §2023:14.9.48.3 SR1: "Literal-1 and literal-2 shall be literals of the
        // category alphanumeric or national" — a numeric literal (written, or a constant-name's) and a boolean one
        // (plain or ALL) offend. A function folded at bind (FUNCTION LENGTH) offends as the identifier it is, SR2's
        // category numeric, and its callers word it so. They fell to `_ => null` because this arm was written for
        // the IDENTIFIER positions of SR2 only, so `DELIMITED BY 5` split the sender on the digit.
        BoundNumericLiteral => "numeric",
        // The literal's category is asked of the ONE operand classifier, which answers none for a literal its edition gate
        // refuses (a B"…" below COBOL-2002 is its gate's alone; kb/Work PB7431).
        BoundStringLiteral or BoundAllLiteral when IntrinsicResultType.OperandCategory(source) is PicCategory.Boolean => "boolean",
        // ⛔ THE FUNCTION ARM OF THE ALPHABETIC FOLD: FUNCTION CONCAT over arguments that are all PIC A
        // returns a value of category ALPHABETIC (§2023:15.18.4 RV3), which the model carries as `ResultCategory`
        // Alphanumeric plus the `ResultIsAlphabetic` rider — the alphabetic result is none of SR2's two categories.
        BoundComputedOperand { Expr: BoundIntrinsicCall { ResultIsAlphabetic: true } } => "alphabetic",
        // ⛔ A COUNTER REGISTER IS A NUMERIC DATA ITEM (§2023:8.4.3.15.4 GR1 / §2023:8.4.3.14.4 GR1: "of class and category
        // numeric"), which SR2's "category alphanumeric or national" refuses as it refuses a declared PIC 9 item — the
        // binder carries it as a computed operand, which no arm here saw, so `UNSTRING PAGE-COUNTER …` split the
        // register's image.
        BoundComputedOperand { Expr: var register } when AlgebraicRanges.IsCounterRegister(register) => "numeric",
        // ⛔ THE SAME WHITELIST, ON THE OTHER ARM. This arm listed the categories it REFUSES
        // while its FIELD twin was being turned into the rule's own admit-list — two arms of one sentence, one
        // of them fixed, which is this repository's most reproducible defect shape. It is behaviour-identical
        // TODAY by construction (IntrinsicCatalog.CategoryOf is total over exactly National / Alphanumeric /
        // Boolean / Numeric, so the two spellings partition the same four values) and it stays right if that
        // mapping ever gains a fifth.
        BoundComputedOperand { Expr: BoundIntrinsicCall ic } when ic.ResultCategory is not
            (PicCategory.Alphanumeric or PicCategory.National) => ItemCategory.CategoryName(ic.ResultCategory),
        _ => null,
    };

    /// <summary>ISO §2023:14.9.48.3 SR2's category test as ONE predicate — the rule names identifier-1, -2, -3 AND
    /// -5 in a single sentence, so the sender, both delimiter operands and the DELIMITER IN receiver all ask
    /// this.
    /// <para>⛔ IT IS A WHITELIST, AND THAT IS THE RULE'S OWN SHAPE
    /// (<c>feedback_model_the_rule_shape_not_one_case</c>): SR2 says the operand "shall reference data items of
    /// category alphanumeric or national", so everything else offends BY CONSTRUCTION. Naming the
    /// categories it REFUSED — numeric, numeric-edited, boolean and the two edited forms — would let the four
    /// PICTURE categories the model adds beyond them (data-pointer, program-pointer, function-pointer and object
    /// reference) pass as if they were admitted: `UNSTRING P DELIMITED BY
    /// " " INTO B` over a USAGE POINTER sender would store "Cobo" — the first four characters of the CLR carrier's
    /// type name — and `UNSTRING A DELIMITED BY P` would compare every character against that type name and never
    /// find a delimiter. A blacklist is a list that a new category joins silently.</para>
    /// <para>A GROUP has no PICTURE and answers by its GROUP-USAGE: an ordinary group is "an alphanumeric group
    /// item" (§2023:13.18.29.4 GR3) and a national group is category national (GR2), both admitted; a BIT group is
    /// class and category BOOLEAN (GR1a) and is not.</para>
    /// <para>⛔ ELEMENTARY OPERANDS ASK THE ONE CATEGORY PREDICATE, <see cref="ItemCategory.IsAlphanumericOrNational(Place, EditionInfo)"/>.
    /// Category ALPHABETIC (PIC A) is a category of its own in §2023:8.5.2.1 Table 2, and SR2 names
    /// only alphanumeric and national, so a PIC A sender, delimiter or DELIMITER IN receiver offends — this screen
    /// does not match <c>PicCategory.Alphanumeric</c> directly, which the storage model also uses for PIC A (one
    /// string carrier), because that would admit it. The predicate reads the alphabetic rider the model keeps
    /// (<c>PicInfo.IsAlphabetic</c>) and the edited axes, and it takes the PLACE: a reference-modified operand is
    /// the §2023:8.4.3.3.4 GR6 unique data item, whose category is the item's own with the exhaustive GR6 a)-c)
    /// rewrites — alphabetic SURVIVES the slice (so <c>A(1:2)</c> over PIC A offends, kb/Work PB73) while a
    /// slice of a numeric or numeric-edited item is category alphanumeric (or national) and is a LEGAL operand,
    /// which a screen reading the inner item would refuse. SR4's identifier-4 is a different rule and keeps
    /// category alphabetic (<see cref="UnstringReceiverAllowed"/>).</para></summary>
    private string? Sr2OffendingCategory(Place place) => place.Item.Pic switch
    {
        // ⛔ A STRONGLY-TYPED GROUP is none of the three: §2023:8.5.2.1 — "Both the class and the category
        // of a strongly-typed group item are the type-name specified in the TYPE clause", and only the groups that
        // are NOT strongly typed are alphanumeric, boolean or national. SR2 admits category alphanumeric or
        // national only, so it offends by construction (it compiled and aborted at run time when it held a
        // pointer leaf, and quietly examined the image of one that did not).
        null when StrongTypeModel.IsStrongGroup(place.Item) =>
            $"'{StrongTypeModel.TypeAnchor(place.Item)?.TypeName ?? place.Item.DisplayName}' — the type-name of a strongly-typed group item ({ctx.Edition.Edition.CiteFrom2002("§2002:8.5.2", "§2023:8.5.2.1", y2014: "§2014:8.5.2")})",
        null => place.Item.GroupUsage is GroupUsage.Bit ? "boolean (a bit group, §2023:13.18.29.4 GR1a)" : null,
        // Every other category offends, named in §2023:8.5.2.1 Table 2's words through the ONE spelling.
        _ => ItemCategory.IsAlphanumericOrNational(place, ctx.Edition.Edition) ? null : ItemCategory.CategoryName(place),
    };

    /// <summary>A STRING / UNSTRING syntax-rule violation: reported at BIND (COBOL1651 — the compile fails) and
    /// staged loud as the backstop the caller returns (the stage alone would let illegal source compile
    /// clean and die at run time). ONE helper, so no rule site can forget the diagnostic half again.</summary>
    /// <summary>The categories SR2 admits in the edition in force: COBOL-85 has no category national.</summary>
    private string UnstringCategories => ctx.Edition.Edition.Choose("alphanumeric", "alphanumeric or national");

    private BoundStatement Reject(string message)
    {
        return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.StringUnstringOperandRule, message);
    }

    /// <summary>⛔ THE POINTER'S SIZE RULE: "Identifier-4 shall be described as an elementary numeric integer data
    /// item of sufficient size to contain a value equal to 1 plus the size of the data item referenced by identifier-3"
    /// (§2023:14.9.43.3 SR7; UNSTRING identifier-7 against identifier-1, §2023:14.9.48.3 SR6; §1985:VI.6.25.3 SR5 and
    /// §1985:VI.6.27.3 SR5 say the same). True when the size of <paramref name="sized"/> is a COMPILE-TIME quantity and the
    /// pointer cannot hold 1 plus it; the size of an ANY LENGTH / DYNAMIC LENGTH item or of a run-time slice is a run-time
    /// value, so the rule is not decidable here and nothing is refused. Nor is it where either item's description was refused
    /// (<see cref="RecordTree.HasRefusedDescription"/>): neither a size nor a capacity the program declared is there to compare
    /// (kb/Work PB7383).</summary>
    private static bool PointerTooSmall(Place pointer, Place sized)
    {
        if (RecordTree.HasRefusedDescription(pointer.Item) || RecordTree.HasRefusedDescription(sized.Item)) return false;
        int? size = sized is RefModPlace slice
            ? slice.StaticLength(slice.StaticInnerPositions)
            : sized.Item is { IsAnyLength: false, IsDynamicLength: false } fixedItem ? RefModPlace.PositionCount(fixedItem) : null;
        return size is { } n && pointer.Item.Pic is { } pic && !pic.CanHoldUnscaledValue(1L + n);
    }

    /// <summary>ISO §2023:14.9.43.3 SR2 / §2023:14.9.48.3 SR1 — "a figurative constant that begins with the word ALL", read off the
    /// WRITTEN operand: the ALL-literal node says so (<see cref="BoundAllLiteral.BeginsWithAll"/>, a bare symbolic
    /// character does not), but <c>ALL SPACES</c> / <c>ALL ZEROS</c> bind to a plain <see cref="BoundFigurative"/> that
    /// has lost the word, so the operand's first TOKEN is asked as well (the rule's own words: it "begins with" ALL;
    /// no data-name, function or literal can start with the reserved word). `STRING ALL SPACES …`
    /// must not compile clean.</summary>
    private static bool BeginsWithAllWord(Core.StrUnstrOperandContext? written, BoundOperand bound) =>
        bound is BoundAllLiteral { BeginsWithAll: true } || written?.Start?.Type == Core.ALL;

    /// <summary>ISO §2023:14.9.43.3 SR3 / §2023:14.9.48.3 SR1 — a delimiter LITERAL of zero length (§2023:8.3.3.1: contiguous opening
    /// and closing delimiters), written plain, hexadecimal or national, or as the operand of the ALL phrase. A
    /// figurative constant has no length of its own and is never one. ONE predicate for both verbs, so the rule cannot
    /// be implemented at one of its two statements.</summary>
    private static bool IsZeroLengthLiteral(BoundOperand op) =>
        op is BoundStringLiteral { IsZeroLength: true } or BoundAllLiteral { Literal.Length: 0, NoValue: false };

    /// <summary>⛔ STRING's integer rule as the edition in force numbers it: §1985:VI.6.25.3 SR6,
    /// §2002:14.8.39.2 SR7, §2014:14.9.39.2 SR8, §2023:14.9.43.3 SR8, each edition's own text ("it shall be described as an
    /// integer without the symbol 'P' in its picture character-string"). The ONE source of both the citation a refusal prints
    /// and the rule number its words name (<see cref="Sr8Offence"/>), so the two never disagree.</summary>
    private static string IntegerRule(EditionInfo edition) => edition.CiteRule("§1985:VI.6.25.3 SR6", "§2023:14.9.43.3 SR8",
        y2002: "§2002:14.8.39.2 SR7", y2014: "§2014:14.9.39.2 SR8");

    /// <summary>⛔ ISO §2023:14.9.43.3 SR8 — the OFFENCE phrase for a STRING identifier-1 / identifier-2 that is an
    /// ELEMENTARY NUMERIC data item and is not "an integer without the symbol 'P' in its picture character-string",
    /// closed by the rule's citation at the edition in force (<see cref="IntegerRule"/>), or <see langword="null"/>.
    /// SR8 asks this of identifier-1 / identifier-2 as SR7 does of identifier-4
    /// (<see cref="OperandPositions.StringPointer"/>); without it `STRING N DELIMITED BY SIZE` over <c>PIC 9V9</c> would send "12". A group, a
    /// reference-modified slice (the §2023:8.4.3.3.4 GR6 unique item is not the numeric description) and a literal are not
    /// "an elementary numeric data item" and pass; a non-DISPLAY/NATIONAL usage is refused by SR1.</summary>
    private static string? Sr8Offence(BoundOperand op, EditionInfo edition)
    {
        if (op is not BoundFieldOperand { Place: { } p } || p.DenotedItem is null || p.Item.IsGroup
            || p.Item.OperandPic is not { Category: PicCategory.Numeric, Scale: not 0 } pic)
            return null;
        string rule = IntegerRule(edition);
        string label = rule[(rule.LastIndexOf(' ') + 1)..];   // the rule designator the citation ends with
        return (pic.HasPScaling
                ? $"is an elementary numeric item whose picture contains the symbol P; {label} requires an integer without it"
                : $"is an elementary numeric item with digit positions to the right of the assumed decimal point; {label} requires an integer")
            + $" ({rule})";
    }

    /// <summary>ISO §2023:14.9.48.3 SR4 — the permitted UNSTRING INTO (identifier-4) receiver categories: usage display
    /// with category alphabetic/alphanumeric/numeric (alphabetic folds into <see cref="PicCategory.Alphanumeric"/>;
    /// <c>EditMask: null</c> excludes alphanumeric-edited), OR usage national with category national/numeric. A
    /// numeric receiver must be non-float and usage display or national — so a numeric-edited, COMP/packed/COMP-5,
    /// index, boolean, or float receiver is rejected. National is SR4-LEGAL and stays allowed (the emitter defers it
    /// separately). Callers exempt a group (SR10) and a reference-modified slice before consulting this.</summary>
    private static bool UnstringReceiverAllowed(PicInfo? pic) => pic is
        { Category: PicCategory.Alphanumeric, EditMask: null }
        // EditMask: null on the National arm too: SR4 names CATEGORY national, and a
        // national-edited picture (Category National WITH an EditMask) is category national-edited — the
        // alphanumeric arm screened its edited form while this arm admitted one. (Unreachable until Phase 4a
        // residue #2 lands — a national-edited ITEM is 0899 at declaration; shaped for that landing.)
        or { Category: PicCategory.National, EditMask: null }
        // SR4's last sentence: "Numeric items shall not be specified with the symbol 'P'" — a V alone is
        // not a P, so PIC 9V9 stays a legal receiver and PIC 99P / PP99 do not.
        or { Category: PicCategory.Numeric, IsFloat: false, Usage: Usage.Display or Usage.National, HasPScaling: false };
}
