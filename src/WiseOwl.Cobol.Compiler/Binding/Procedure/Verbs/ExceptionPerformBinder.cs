// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime.Tree;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Editions;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

using Core = CobolParserCore;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Runtime.IO;

/// <summary>
/// The exception-checking (Format-3) PERFORM binder (ISO §2023:14.9.28 Format 3, COBOL-2023). Produces a
/// <see cref="BoundExceptionPerform"/> and emits the Format-3 syntax-rule and cross-statement-ban diagnostics
/// (COBOL1597-1617). The edition gate (COBOL0900, below 2023) is the version-conformance pass's
/// (<c>ControlFlowConstructGate.CheckPerformStatement</c>), not here.
/// </summary>
internal sealed class ExceptionPerformBinder(BinderContext ctx, StatementBindContext host)
{
    /// <summary>Bind an inline PERFORM that carries a WHEN / FINALLY phrase or a LOCATION head (§2023:14.9.28 Format 3).
    /// imp-1 binds under the GR14 implicit-TURN overlay (the WHEN-named ECs enabled over its extent); imp-2/3/4
    /// bind inside an <see cref="EnclosingConstruct.PerformWhen"/> frame (RESUME NEXT STATEMENT is legal there,
    /// §2023:14.9.33.3 SR1); imp-5 (FINALLY) binds inside a <see cref="EnclosingConstruct.PerformFinally"/> frame
    /// instead, because RESUME is not admitted in a FINALLY phrase. imp-2..5 bind under GR14's TURN OFF ALL.
    /// <para>The whole statement (imp-1, every handler and the FINALLY phrase) binds inside one
    /// <see cref="EnclosingConstruct.ExceptionCheckingPerform"/> frame, which is what §2023:14.9.14.3 SR8 and
    /// §2023:14.9.14.4 GR4 ask about: an EXIT PERFORM written anywhere in it exits this PERFORM.</para></summary>
    public BoundStatement EcBindExceptionPerform(Core.PerformStatementContext p)
    {
        ctx.EcState.F3Perform = true;   // this unit installs the F3-frame interceptor (emitter gate, §2023:14.9.28)
        using var f3Frame = ctx.EnterConstruct(EnclosingConstruct.ExceptionCheckingPerform);

        var whenPhrases = p.performWhenPhrase();
        bool withLocation = p.performInlineHead()?.performLocationPhrase()?.LOCATION() is not null;

        // COBOL1597: at least one ordinary WHEN. The outer brace is a required group in the
        // §2023:14.9.28.2 Format-3 general format. WHEN OTHER / WHEN COMMON / FINALLY alone is not admitted.
        if (whenPhrases.Length == 0)
            ctx.Edition.Error(DiagnosticArms.ExceptionPerformWhenRequired.ExceptionCheckingFormat3PerformRequires);

        // Resolve each WHEN's operands (mode / exception-name / file) → the descriptor header, the GR14 overlay
        // enables, and the SR14/SR15 operand census.
        var headers = new List<(FileOpenMode? Mode, List<BoundExceptionSelector> Ops)>();
        var overlay = new List<(string Ec, FileModel? File)>();
        var census = new List<WhenOperandSite>();
        foreach (var w in whenPhrases)
            headers.Add(ResolveWhenOperands(w, overlay, census));
        int modes = headers.Aggregate(0, (mask, header) => header.Mode is { } mode ? mask | 1 << (int)mode : mask);

        CheckSr14Sr15(census);

        // GR14 overlay, part 1 of 2: imp-1 binds with the WHEN-named ECs implicitly enabled over its extent
        // (WITH LOCATION iff the PERFORM specifies LOCATION). Popped after imp-1: and then replaced by the
        // TURN OFF ALL floor below, which is GR14's other half. imp-2..5 do not bind against the base state.
        var savedTurn = ctx.EcState.Turn;
        // imp-1's line ≈ the PERFORM statement's line (imp-1's statements are at ≥ this line, pre-PERFORM
        // directives at < it): the GR14 synthetic is placed here so a pre-PERFORM >>TURN OFF loses to it.
        ctx.EcState.Turn = savedTurn.WithImplicitEnable(overlay, modes, withLocation, p.Start.Line);
        ctx.EcState.Group?.Record(p.statementBlock(), ctx.EcState.Turn);
        var imp1 = host.Statements.BindBlocks([p.statementBlock()]);
        ctx.EcState.Turn = savedTurn;

        CheckCrossStatementBans(p);   // parse-subtree walks: order-independent; run once for both paths below

        // An exception-checking PERFORM inside an OO method binds its handler pc-ranges exactly like a program's:
        // AddF3Handler records ctx.CurrentMethodScope so ProcedureDivisionBinder.BindMethodRoster stamps each method's
        // contiguous handler sub-range, and MethodEmitter declares the method's local __RunUse/__RunF3 functions and a
        // __MDispatch that reaches that range.

        // The imp-2/3/4 (WHEN / OTHER / COMMON) bodies bind in lexical context inside a PerformWhen frame (where RESUME
        // NEXT STATEMENT is legal) and are redirected into synthetic pc-range paragraphs run by the
        // reused __RunUse; imp-5 (FINALLY) stays inline.
        //
        // They bind under turn off all, not under the base state. §2023:14.9.28.4 GR14: "An implicit PUSH ALL
        // followed by TURN OFF ALL is assumed at the END of imperative-statement-1. Immediately preceding the END
        // PERFORM phrase, there is an implicit POP ALL …", and imp-2..5 all run between those two points, so no
        // checking is in effect inside them (§2023:14.6.13.1.1: "if checking for an exception that occurs is not
        // enabled, no exception condition is raised"). Restoring the base state here would let a pre-PERFORM
        // `>>TURN ec ON` reach every handler body, and EcWrap would wrap handler statements in BoundEcChecked that
        // the standard says cannot fire. (GR21, on an exception raised in imp-2..5 not transferring control back
        // into them, is about re-entry, not checking.)
        //
        // The floor is spliced at the first handler's line (the END-PERFORM line when there is no WHEN), so a
        // `>>TURN` written inside a handler still sorts after it and still wins: GR14 disables, it does not
        // freeze. Restored to savedTurn after imp-5 so GR22 governs what survives the PERFORM.
        int performId = ctx.EcState.NextF3PerformId();
        int line = p.Start.Line;
        int handlerLine = whenPhrases.Length > 0 ? whenPhrases[0].Start.Line : p.Stop.Line;
        ctx.EcState.Turn = savedTurn.WithAllDisabledFrom(handlerLine);
        foreach (var body in whenPhrases.Select(w => w.statementBlock()).Append(p.performWhenOther()?.statementBlock())
            .Append(p.performWhenCommon()?.statementBlock()).Append(p.performFinally()?.statementBlock()))
            if (body is not null) ctx.EcState.Group?.Record(body, ctx.EcState.Turn);
        var whens = new List<BoundExceptionMatch>();
        var handlers = new List<BoundStatement>();
        for (int i = 0; i < whenPhrases.Length; i++)
        {
            int pc = BindHandler([whenPhrases[i].statementBlock()], performId, line, handlers);
            whens.Add(new BoundExceptionMatch(headers[i].Mode, headers[i].Ops, pc));
        }
        int? otherPc = p.performWhenOther() is { } o ? BindHandler([o.statementBlock()], performId, line, handlers) : null;
        int? commonPc = p.performWhenCommon() is { } c ? BindHandler([c.statementBlock()], performId, line, handlers) : null;
        IReadOnlyList<BoundStatement>? final = null;
        if (p.performFinally() is { } f)
        {
            using var finallyFrame = ctx.EnterConstruct(EnclosingConstruct.PerformFinally);
            final = host.Statements.BindBlocks([f.statementBlock()]);
        }
        ctx.EcState.Turn = savedTurn;   // GR14's implicit POP ALL precedes END-PERFORM; GR22 governs from here

        return new BoundExceptionPerform(imp1, whens, otherPc, commonPc, final, withLocation, performId, HandlerExitsOf(handlers));
    }

    /// <summary>Bind one handler body (imp-2/3/4) inside a <see cref="EnclosingConstruct.PerformWhen"/> frame and
    /// register it as a synthetic pc-range paragraph. The frame is what §2023:14.9.33.3 SR1 / §2023:14.9.14.3 SR6 /
    /// §2023:14.9.18.3 SR5 mean by "a WHEN phrase"; one method, so the three handler kinds cannot acquire three
    /// different answers to it. The bound body joins <paramref name="handlers"/>, which the PERFORM reads for the statements that leave them.</summary>
    private int BindHandler(Core.StatementBlockContext[] body, int performId, int line, List<BoundStatement> handlers)
    {
        using var whenFrame = ctx.EnterConstruct(EnclosingConstruct.PerformWhen);
        var bound = host.Statements.BindBlocks(body);
        handlers.AddRange(bound);
        return ctx.Table.AddF3Handler(bound, performId, line);
    }

    /// <summary>One statement of each kind in the handler <paramref name="bodies"/> (imp-2/3/4) that leaves them for the text the PERFORM is
    /// written in (<see cref="BoundExceptionPerform.HandlerExits"/>): an EXIT PARAGRAPH or EXIT SECTION at any depth, and
    /// an EXIT PERFORM outside every nested PERFORM, whose own it is otherwise (§2023:14.9.14.4 GR4, GR5 a). (NEXT SENTENCE needs an IF or
    /// SEARCH without its END phrase, a conditional statement, which a phrase that takes an imperative-statement cannot hold.) A nested exception-checking
    /// PERFORM's own handler exits are its children, so what leaves them leaves these too.</summary>
    private static List<BoundStatement> HandlerExitsOf(IEnumerable<BoundStatement> bodies)
    {
        var exits = new List<BoundStatement>();
        Collect(bodies, nestedPerform: false);
        return exits;

        void Collect(IEnumerable<BoundStatement> statements, bool nestedPerform)
        {
            foreach (var s in statements)
            {
                if ((s is BoundExitParagraph or BoundExitSection || (s is BoundExitPerform && !nestedPerform))
                    && !exits.Exists(e => e.GetType() == s.GetType()))
                    exits.Add(s);
                Collect(s.StatementChildren(), nestedPerform || s is BoundInlinePerform or BoundExceptionPerform);
            }
        }
    }

    /// <summary>Resolve one when phrase's operands. The mode form (WHEN EXCEPTION INPUT|OUTPUT|I-O|EXTEND) answers
    /// the mode, which the caller enables over imp-1 for the files in it. The name/file forms resolve each exception-name against the
    /// §2023:14.6.13.1 catalog at ANY level (the USE §2023:14.9.49.4 GR3a-3g tiers select by level, not the RAISE level-3-only rule),
    /// enforce SR16 (a FILE-paired name shall begin EC-I-O), and the per-name edition window. Contributes GR14
    /// overlay enables and the SR14/SR15 census.</summary>
    private (FileOpenMode? Mode, List<BoundExceptionSelector> Ops) ResolveWhenOperands(
        Core.PerformWhenPhraseContext w, List<(string, FileModel?)> overlay, List<WhenOperandSite> census)
    {
        var ops = new List<BoundExceptionSelector>();

        // Alt 1: WHEN EXCEPTION { INPUT | OUTPUT | I-O | EXTEND | file-name-1… }
        if (w.performWhenModeList() is { } ml)
        {
            if (ml.openMode() is { } mode)
            {
                // The match is made where §2023:14.9.28.4 GR17 puts it, at the raise site, through the USE tiers ("The rules for
                // determining a match are specified in General rules 3a to 3g of the USE statement"): ExceptionPerformEmitter emits
                // this form as the GR3b arm whose test is ExceptionSelectionEmitter.OpenModeTest. The phrase enables EC-I-O for the
                // files in its mode alone (TurnState.WithImplicitEnable), so it adds no name to the overlay.
                return (OpenModeOperand.Of(mode), ops);
            }
            foreach (var fn in ml.fileName())
                if (ResolveWhenFile(fn) is { } f)
                {
                    ops.Add(BoundExceptionSelector.ForFile(f));
                    overlay.Add(("EC-I-O", f));
                    census.Add(new(null, f, fn.Start, fn.Start));
                }
            return (null, ops);
        }

        // Alt 2: WHEN { exception-name-1 | exception-name-2 FILE file-name-2… }…, each operand resolved by the one resolver the
        // USE statement's Format 3 shares (§2023:14.9.28.4 GR17).
        foreach (var item in w.performWhenEcList()!.exceptionSelectionOperand())
            ExceptionSelectionOperands.Resolve(ctx, item, $"WHEN '{WrittenSource.Of(item.cobolWord())}'",
                refuseFilePairing: (operand, info) =>
                {
                    // SR16 (COBOL1601): if file-name-2 is specified, exception-name-2 shall begin 'EC-I-O'.
                    using var at = ctx.Edition.At(operand);
                    ctx.Edition.Error(DiagnosticArms.ExceptionPerformFilePairingNotIo.WhenExceptionNamePairedFileDoes, info.Name);
                },
                resolveFile: ResolveWhenFile,
                select: (selector, at) =>
                {
                    ops.Add(selector);
                    overlay.Add((selector.Ec!, selector.File));
                    census.Add(new(selector.Ec, selector.File, at, item.cobolWord().Start));
                });
        return (null, ops);
    }

    private FileModel? ResolveWhenFile(Antlr4.Runtime.ParserRuleContext written)
    {
        if (ctx.Symbols.IdentifyFile(written, report: true) is { } file) return file;
        string name = WrittenSource.Of(written);
        ctx.Edition.Error(DiagnosticArms.PerformWhenFileUnknown.WhenNamesUnknownFile, name);
        return null;
    }

    /// <summary>One WHEN operand as the SR14/SR15 census counts it: the exception-name (the catalog's own spelling) and/or the
    /// file its file-name identified, the token a repeated file-name is reported at and the one a repeated exception-name is
    /// (<paramref name="NameAt"/>): the operand itself, not the PERFORM that contains it. Two file-names are the same file-name when they identify the same file, so the census keeps the file, not its
    /// spelling: the comparison of written names is the symbol table's.</summary>
    private readonly record struct WhenOperandSite(string? Ec, FileModel? File, Antlr4.Runtime.IToken At, Antlr4.Runtime.IToken NameAt);

    /// <summary>SR14 (COBOL1599): a file-name shall not appear more than once across the WHEN phrases
    /// unless every instance is paired with an exception-name (§2023:14.9.28.3 SR14). SR15 (COBOL1600): an
    /// exception-name shall appear only once unless each occurrence pairs a different file-name (§2023:14.9.28.3
    /// SR15). Each rule is a predicate over one name's instances; a group that breaks it is reported once, at its
    /// <see cref="FirstOffender"/>.</summary>
    private void CheckSr14Sr15(List<WhenOperandSite> census)
    {
        // SR14: group by file-name; a file that appears more than once with any bare (unpaired) instance is illegal.
        foreach (var g in census.Where(c => c.File is not null).GroupBy(c => c.File!))   // the file, by identity
            if (FirstOffender(g, inst => inst.Count <= 1 || inst.All(c => c.Ec is not null)) is { } offender)
            {
                using var at = ctx.Edition.At(offender.At);
                ctx.Edition.Error(DiagnosticArms.ExceptionPerformFileNameRepeated.FileNameSpecifiedMoreThanOnce,
                    CobolNames.UpperFold(g.Key.CobolName));
            }

        // SR15: an exception-name may repeat only "in conjunction with different file-names". A repeat is illegal
        // if any occurrence is bare (no file, not "in conjunction with a file-name"), or two occurrences share a
        // file. A bare occurrence's null is not a licensing "distinct file-name" (so the same name bare and FILE-paired is
        // rejected, not just bare twice).
        foreach (var g in census.Where(c => c.Ec is not null).GroupBy(c => c.Ec!, StringComparer.Ordinal))   // the catalog's spelling
            if (FirstOffender(g, inst => inst.Count <= 1 || (inst.All(c => c.File is not null)
                    && inst.Select(c => c.File!).Distinct().Count() == inst.Count)) is { } offender)
            {
                using var at = ctx.Edition.At(offender.NameAt);
                ctx.Edition.Error(DiagnosticArms.ExceptionPerformExceptionNameRepeated.ExceptionNameSpecifiedMoreThanOnce,
                    g.Key.ToUpperInvariant());
            }
    }

    /// <summary>The operand at which one name's WHEN instances first break <paramref name="legal"/>, read in source
    /// order: the instances before it obey the rule, so it is the one that breaks it.
    /// SR14 and SR15 only grow more violated as instances are added, so a group is illegal exactly when it has an
    /// offender. "The second instance" is not the offender: in WHEN EC-I-O FILE F1 / FILE F2 / FILE F1 the second is
    /// legal and the third breaks SR15. Null when the whole group obeys the rule.</summary>
    private static WhenOperandSite? FirstOffender(IEnumerable<WhenOperandSite> instances,
        Func<IReadOnlyList<WhenOperandSite>, bool> legal)
    {
        var ordered = instances.OrderBy(c => c.At.TokenIndex).ToList();
        for (int n = 2; n <= ordered.Count; n++)
            if (!legal(ordered.GetRange(0, n))) return ordered[n - 1];
        return null;
    }

    /// <summary>One reporter for every cross-statement ban: each statement of type
    /// <typeparamref name="TStmt"/> in <paramref name="region"/> that <paramref name="offends"/> is reported under
    /// <paramref name="rule"/> at that statement. The bans run after imperative-statement-1 has bound, so the
    /// diagnostic cursor is back at the PERFORM: a ban that reported at the cursor would print the PERFORM's line and
    /// column, and two offending statements in one PERFORM would be one de-duplicated report. A new ban is one more call, and positions
    /// itself.</summary>
    private void Ban<TStmt>(IEnumerable<IParseTree> region, Func<TStmt, bool> offends,
        DiagnosticArm rule) where TStmt : Antlr4.Runtime.ParserRuleContext
    {
        foreach (var stmt in region.SelectMany(BannedKindsIn).OfType<TStmt>().Where(offends))
        {
            using var at = ctx.Edition.At(stmt);
            ctx.Edition.Error(rule);
        }
    }

    /// <summary>The statements of the kinds the bans ask about in the tree read last, in the order they are written, and the part of them each statement block holds. One walk of the tree
    /// answers for every exception-checking PERFORM in it, so a PERFORM within another is not read again for each one around it.</summary>
    private (IParseTree Root, List<IParseTree> Statements, Dictionary<IParseTree, Range> Blocks)? _bannedKinds;

    private List<IParseTree> BannedKindsIn(IParseTree block)
    {
        var root = block;
        while (root.Parent is { } parent) root = parent;
        if (_bannedKinds is not { } read || !ReferenceEquals(read.Root, root)) _bannedKinds = read = ReadBannedKinds(root);
        return read.Statements[read.Blocks[block]];
    }

    private static (IParseTree, List<IParseTree>, Dictionary<IParseTree, Range>) ReadBannedKinds(IParseTree root)
    {
        var statements = new List<IParseTree>();
        var blocks = new Dictionary<IParseTree, Range>(ReferenceEqualityComparer.Instance);
        var pending = new Stack<(IParseTree Node, int From)>();
        pending.Push((root, -1));
        while (pending.TryPop(out var next))
        {
            if (next.From >= 0)
            {
                blocks.Add(next.Node, next.From..statements.Count);
                continue;
            }
            switch (next.Node)
            {
                case Core.StatementBlockContext:
                    pending.Push((next.Node, statements.Count));
                    break;
                case Core.InitiateStatementContext or Core.TerminateStatementContext or Core.ValidateFacilityStatementContext or Core.DeleteFileStatementContext
                    or Core.CloseStatementContext or Core.InitializeStatementContext or Core.MergeStatementContext or Core.OpenStatementContext or Core.SortStatementContext
                    or Core.GoToStatementContext or Core.RaiseStatementContext:
                    statements.Add(next.Node);
                    break;
            }
            for (int i = next.Node.ChildCount - 1; i >= 0; i--) pending.Push((next.Node.GetChild(i), -1));
        }
        return (root, statements, blocks);
    }

    /// <summary>The cross-statement bans (§2023:14.9.28 + the cited sibling-statement SRs), by lexical region over the
    /// PARSE subtree of the Format-3 PERFORM. Region A = imperative-statement-1; region B = the whole PERFORM;
    /// region C = the WHEN phrases (imp-2/3/4); region D = imperative-statement 2..5.</summary>
    private void CheckCrossStatementBans(Core.PerformStatementContext p)
    {
        // Region content (statement-block subtrees).
        var regionA = new IParseTree[] { p.statementBlock() };
        var whenBodies = p.performWhenPhrase().Select(w => (IParseTree)w.statementBlock())
            .Concat(p.performWhenOther() is { } o ? [o.statementBlock()] : (IParseTree[])[])
            .Concat(p.performWhenCommon() is { } c ? [c.statementBlock()] : (IParseTree[])[]).ToList();   // region C
        var finallyBody = p.performFinally() is { } f ? new IParseTree[] { f.statementBlock() } : [];
        var regionD = whenBodies.Concat(finallyBody).ToList();
        var regionB = regionA.Concat(regionD).ToList();

        // ── Region B (whole PERFORM) ──
        // EXIT PERFORM CYCLE (§2023:14.9.14.3 SR8 sentence 2) is not checked here. SR8 is one syntax rule about the
        // EXIT PERFORM statement ("may be specified only in an inline or exception-checking PERFORM statement. The CYCLE
        // phrase shall not be specified within an exception-checking PERFORM statement") and it is enforced
        // whole at the one site that binds that statement, ControlFlowBinder.BindExit, against the enclosing
        // construct stack (ctx.Enclosing.InExceptionCheckingPerform). Splitting it would leave sentence 1 with no home:
        // an EXIT PERFORM outside every PERFORM would compile clean and emit a bare `break;` that spins the
        // pc dispatcher forever.
        Ban<Core.InitiateStatementContext>(regionB, s => s.reportName().Length > 1, DiagnosticArms.ExceptionPerformInitiateMultiReport.InitiateNamingMoreThanOneReport);
        Ban<Core.TerminateStatementContext>(regionB, s => s.reportName().Length > 1, DiagnosticArms.ExceptionPerformTerminateMultiReport.TerminateNamingMoreThanOneReport);
        Ban<Core.ValidateFacilityStatementContext>(regionB, s => s.dataReference().Length > 1, DiagnosticArms.ExceptionPerformValidateMultiIdentifier.ValidateNamingMoreThanOneIdentifier);

        // ── Region A (imperative-statement-1 only) ──
        // DELETE FILE naming more than one file (§2023:14.9.10.3 SR4).
        Ban<Core.DeleteFileStatementContext>(regionA, s => s.fileName().Length > 1, DiagnosticArms.ExceptionPerformDeleteFileMulti.DeleteFileNamingMoreThanOne);
        Ban<Core.CloseStatementContext>(regionA, s => s.closeFilePhrase().Length > 1, DiagnosticArms.ExceptionPerformCloseMultiFile.MultiFileCloseNotAppearImperative);
        // §2023:14.9.20.3 SR2 and §2023:14.9.27.3 SR3 count the metavariable's occurrences, not repeated values.
        // "Identifier-1 shall be specified only once" and "An OPEN statement that
        // specifies file-name-1 more than once" speak of the FORMAT TERM, which the general format repeats with
        // its ellipsis, the statement's own general rules use the same words for the multi-operand form:
        // §2023:14.9.20.4 GR3 "If more than one identifier-1 is specified in an INITIALIZE statement" and §2023:14.9.27.4
        // GR20 "If more than one file-name is specified in an OPEN statement", each expanding into separate
        // implicit statements. That is the family's shape, CLOSE (§2023:14.9.6.3 SR3), DELETE FILE (§2023:14.9.10.3 SR4),
        // INITIATE, TERMINATE and VALIDATE all ban the multi-operand statement, and its purpose: an unsuccessful
        // implicit statement transfers control to the WHEN phrase and abandons the rest. A check grouping
        // the operands' parse text for duplicates would let `INITIALIZE N M` and `OPEN OUTPUT F1 F2` compile,
        // and one item spelled two ways (`N OF G` / `N IN G`) would slip past even the duplicate reading. A
        // duplicate is still rejected: it is one case of "more than once".
        Ban<Core.InitializeStatementContext>(regionA, s => s.initializeOperandList().receivingIdentifier().Length > 1, DiagnosticArms.ExceptionPerformInitializeMulti.InitializeNamingMoreThanOneIdentifier);
        Ban<Core.MergeStatementContext>(regionA, _ => true, DiagnosticArms.ExceptionPerformMerge.MergeNotAppearImperativeStatement1);
        // Counted over every open-mode group: the outer ellipsis repeats the whole group, so file-name-1 is
        // specified more than once whenever the statement names two file-names in any groups (see above).
        Ban<Core.OpenStatementContext>(regionA, s => s.openClause().Sum(oc => oc.openFileSpec().Length) > 1, DiagnosticArms.ExceptionPerformOpenMulti.OpenNamingMoreThanOneFile);
        // SR3 is printed under the `FORMAT 1` HEADING (§2023:14.9.40.3: SR3-SR12 are Format 1, SR13-SR15 Format 2), so the
        // ban is on the FILE-format SORT; a table SORT is legal here and no other rule restricts where it may appear.
        // The parse node is shared by both formats and the split is semantic (SortBinder.IsFileFormat).
        Ban<Core.SortStatementContext>(regionA, s => SortBinder.IsFileFormat(ctx, s), DiagnosticArms.ExceptionPerformFileSort.SortNotAppearImperativeStatement1);

        // ── Region C (WHEN phrases) ──
        Ban<Core.GoToStatementContext>(whenBodies, _ => true, DiagnosticArms.ExceptionPerformGoToInWhen.GoNotAppearWhenPhraseException);

        // ── Region D (imperative-statement 2..5) ──
        Ban<Core.RaiseStatementContext>(regionD, _ => true, DiagnosticArms.ExceptionPerformRaiseOutsideImp1.RaiseAppearOnlyImperativeStatement1);

        // ── Region E (imperative-statement-5, the FINALLY phrase) ──
        // §2023:14.9.28.4 GR16: "There shall be no statements that include a transfer of control out of the PERFORM
        // statement within imperative-statement-5". Every such statement is statically visible in
        // the subtree: a GO TO (a procedure-name never lies inside a statement), an EXIT naming a paragraph,
        // section, program, method or function, a GOBACK, a NEXT SENTENCE, and a STOP RUN, "control is transferred
        // to the operating system" (§2023:14.9.42.4 GR6); §2023:14.6.3 names STOP beside EXIT PROGRAM and GOBACK as the
        // statements that transfer control outside the source element, and a GOBACK in a main program "operates as
        // if executing a STOP statement" (§2023:14.9.18.4 GR3), so the two cannot take different verdicts. EXIT PERFORM
        // stays admitted: GR16's third sentence gives it the implicit CONTINUE after END-PERFORM.
        foreach (var transfer in finallyBody.SelectMany(TransfersOut))
        {
            using var at = ctx.Edition.At(transfer);   // the statement, not the PERFORM
            ctx.Edition.Error(DiagnosticArms.ExceptionPerformFinallyTransferOut.TransfersControlOutPerformStatementWritten,
                WrittenSource.Of(transfer));
        }

        CheckDirectiveBans(p);   // region B, by LINE: a directive is not in the parse tree
    }

    /// <summary>The three compiler-directive bans on region B (the whole PERFORM), as one lexical-containment
    /// test:
    /// <list type="bullet">
    /// <item>ISO §2023:7.3.25.3 SR5, "A TURN directive shall not be specified within an exception processing PERFORM
    /// statement."</item>
    /// <item>ISO §2023:7.3.22.3 SR4, "The PUSH directive shall not be specified within an exception checking PERFORM
    /// statement."</item>
    /// <item>ISO §2023:7.3.20.3 SR4, "The POP directive shall not be specified within an exception checking PERFORM
    /// statement."</item>
    /// </list>
    /// <para>A flat ban, reported as a warning. It covers the whole statement
    /// (imperative-statement-1 included, not only the handler phrases) because Annex D.16.4 uses "exception-
    /// processing PERFORM statement" for the PUSH/POP ban that is stated normatively as "exception checking", so
    /// the two phrasings are read as synonyms. The program still
    /// compiles: §2023:4.2.2 requires only "a warning mechanism that optionally may be invoked by the user at compile
    /// time to indicate violations of the general formats" for a syntax rule of this kind, and §2023:14.9.28.4 GR14's
    /// semantics are implemented for the accepted case.</para>
    /// <para>The test is by line. A compiler directive is removed by the preprocessor and is
    /// in no parse tree, so "lexically within this statement" is a question about positions, which is why the
    /// sites are recorded on the final text (<c>DirectiveSiteProcessor</c>), the one frame where a directive line
    /// and a token line are the same number. One predicate, three directive words: a fourth directive with a
    /// position rule is one entry in <c>DirectiveSiteProcessor.PositionRuled</c> plus one row below.</para></summary>
    private void CheckDirectiveBans(Core.PerformStatementContext p)
    {
        if (ctx.EcState.DirectiveSites.Count == 0) return;
        int first = p.Start.Line, last = p.Stop.Line;
        foreach (var site in ctx.EcState.DirectiveSites)
        {
            if (site.Line < first || site.Line > last) continue;
            var ban = Array.Find(DirectiveBans,
                b => CobolNames.Same(b.Word, site.Word));
            if (ban.Word is null) continue;   // a position-ruled word this statement's rules do not ban
            // Nested Format-3 PERFORMs contain the same directive line; the rule is about the directive, so it
            // is one violation and one warning, reported by whichever bind reaches it first.
            if (!ctx.EcState.ReportedDirectiveBans.Add(site.Line)) continue;
            using var _ = ctx.Edition.At(site.Line, 0);   // the directive is what breaks the rule, not the PERFORM
            ctx.Edition.Warning(DiagnosticArms.DirectiveInExceptionCheckingPerform.AssumesImplicitPushAllFollowedTurn, site.Word,
                ctx.Edition.LineWords(site.Line), ban.Text, EditionInfo.Designated(ban.Clause), ban.Rule);
        }
    }

    /// <summary>One row per banned directive: the three syntax rules as data, each with its own clause and
    /// its own words, so the diagnostic quotes the rule the programmer broke rather than an intersection of the
    /// three. One predicate serves all three, but each keeps its own sentence.</summary>
    private static readonly (string Word, string Clause, string Rule, string Text)[] DirectiveBans =
    [
        ("TURN", "§2023:7.3.25.3", "SR5",
            "A TURN directive shall not be specified within an exception processing PERFORM statement"),
        ("PUSH", "§2023:7.3.22.3", "SR4",
            "The PUSH directive shall not be specified within an exception checking PERFORM statement"),
        ("POP", "§2023:7.3.20.3", "SR4",
            "The POP directive shall not be specified within an exception checking PERFORM statement"),
    ];

    /// <summary>The statements in <paramref name="node"/>'s subtree that transfer control out of an enclosing PERFORM
    /// statement (§2023:14.9.28.4 GR16's family): GO TO, EXIT PARAGRAPH / SECTION / PROGRAM / METHOD / FUNCTION, GOBACK,
    /// NEXT SENTENCE and STOP RUN (§2023:14.9.42.4 GR6). A bare EXIT (Format 1, no operation), EXIT PERFORM and the
    /// obsolete STOP literal (which resumes at the next statement) are not members.</summary>
    private static IEnumerable<Antlr4.Runtime.ParserRuleContext> TransfersOut(IParseTree node) =>
        ParseTreeWalk.Descendants(node).OfType<Antlr4.Runtime.ParserRuleContext>().Where(s => s switch
        {
            Core.GoToStatementContext or Core.GobackStatementContext or Core.NextSentenceStatementContext => true,
            Core.StopStatementContext stop => stop.RUN() is not null,
            Core.ExitStatementContext e => e.PARAGRAPH() is not null || e.SECTION() is not null
                || e.PROGRAM() is not null || e.methodKeyword() is not null || e.FUNCTION() is not null,
            _ => false,
        });
}
