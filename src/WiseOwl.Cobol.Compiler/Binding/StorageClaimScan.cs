// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using Antlr4.Runtime;
using Antlr4.Runtime.Tree;
using WiseOwl.Cobol.Frontend.Expressions;
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Runtime.Control;

namespace WiseOwl.Cobol.Compiler.Binding;

using Core = CobolParserCore;

/// <summary>A <c>dataAddressIdentifier</c> head (ISO §2023:8.4.3.11): the data-name and the OF/IN qualifiers written after it, as
/// written (<see cref="WrittenQualifiedName"/>: the symbol table identifies it).</summary>
internal readonly record struct AddressTarget(WrittenQualifiedName Written);

/// <summary>The data-name head of one operand an activation may pass BY REFERENCE (or, <paramref name="SlotsOnly"/>, a BY CONTENT
/// operand or RETURNING receiver claimed only when its values ride managed slots).</summary>
internal readonly record struct ByReferenceOperand(WrittenQualifiedName Written, bool Invoke, bool SlotsOnly);

/// <summary>How a statement refers to an item whose storage it treats part by part (<see cref="PartReference"/>).</summary>
internal enum PartUse
{
    /// <summary>It reads a part.</summary>
    Read,
    /// <summary>It stores a part.</summary>
    Stored,
    /// <summary>It sends the whole item, which is part of its storage when the item is an occurs-depending group (§2023:13.18.38.4 GR8).</summary>
    SentWhole,
}

/// <summary>A reference by which a statement treats an item part by part (<see cref="StorageClaimScan.PartReferences"/>): the <paramref name="Written"/> head of the item, and
/// the <paramref name="Use"/> the statement makes of it.</summary>
internal readonly record struct PartReference(WrittenQualifiedName Written, PartUse Use);

/// <summary>The one walk of a compilation's parse tree for the storage-claim operands. The pointer pass
/// (<c>PtrBindBasedAndAddressablesPass</c>) and the linkage pass (<c>LinkageBinder.CallBindLinkage</c>) ask, of each source
/// element, which data-names a data-address-identifier (<c>ADDRESS OF x</c>, ISO §2023:8.4.3.11) takes and which operands an
/// activation may pass BY REFERENCE (§2023:14.9.4.4 GR5, §2023:14.9.23.4 GR6), and a containing element asks the same of every
/// program it contains, because a contained program references the container's GLOBAL names without describing them again
/// (§2023:13.18.27.4 GR2) and the storage they name is the container's. Answering each question by walking the subtree would
/// re-walk every contained program's whole subtree from every container above it (N×(N+1)/2 program walks for a chain of N
/// nested programs).
/// <para>So this walks the tree once, with an explicit stack, and records the operands in document order together with the span of
/// them under every <c>environmentDivision</c>, <c>dataDivision</c>, <c>procedureDivision</c> and <c>nestedProgram</c> (the regions anything
/// asks about) so a question is a slice. Every division but the identification division holds references, so every one of them can hold an activation:
/// the data division in a report's SOURCE, SUM and PRESENT WHEN clauses, a screen's operands and the VALIDATE clauses, the environment division in the
/// subscripts of a FILE-CONTROL clause's operand (§2023:8.4.2.3.2). An element's own regions are <see cref="DivisionsOf"/>'s.</para>
/// <para> The tree is found from the region (its root is the top of its parent chain, and every
/// region of one compilation shares it), so no element needs to be told which walk is its own.</para>
/// <para>The walk reads every form of an activation through the reader its binder uses, so the two cannot take different operands
/// for its arguments: a CALL's modes are <see cref="CallArgumentModes"/>'s, an INVOKE argument and an inline method invocation's
/// are <see cref="InvocationArg"/>'s, a function-identifier's list without the word FUNCTION is <see cref="FunctionSuffixes"/>'s. The
/// binder closes the loop from the other side: <c>OperandIdentification.IdentifyShared</c>, which every activation's BY REFERENCE
/// argument passes, stops the compilation on one whose storage no claim put in a cell, so a form this walk does not know is an
/// internal error and never a formal over a copy.</para>
/// <para>One instance lives per compilation (<see cref="BindSession.ClaimScans"/>), because the per-unit binders share one
/// parse tree; an instance built apart (a binder made outside a session) simply walks for itself.</para></summary>
internal sealed class StorageClaimScan
{
    private readonly Dictionary<IParseTree, TreeScan> _byRoot = new(ReferenceEqualityComparer.Instance);

    /// <summary>The regions of one source element that hold references of its own, in document order: its environment, data and procedure divisions, those
    /// it has.</summary>
    public static IEnumerable<ParserRuleContext> DivisionsOf(Core.EnvironmentDivisionContext? environment, Core.DataDivisionContext? data,
        Core.ProcedureDivisionContext? procedure)
    {
        if (environment is not null) yield return environment;
        if (data is not null) yield return data;
        if (procedure is not null) yield return procedure;
    }

    /// <summary>The data-address-identifier heads under <paramref name="region"/>, a division (<see cref="DivisionsOf"/>) or a
    /// <c>nestedProgram</c> (a contained program's whole subtree), in document order. SET Format 7's receiving
    /// <c>ADDRESS OF data-name-1</c> (the grammar's <c>setToReceiver</c> rule, not a <c>dataAddressIdentifier</c>) is never yielded:
    /// it names a BASED item.</summary>
    public IEnumerable<AddressTarget> AddressTargets(IParseTree region)
    {
        var scan = ScanOf(region, out var span);
        for (int i = span.AddressStart; i < span.AddressEnd; i++) yield return scan.Addresses[i];
    }

    /// <summary>The operands under <paramref name="region"/> (as <see cref="AddressTargets"/>) an activation may pass BY REFERENCE, in
    /// document order: each argument an INVOKE statement passes BY REFERENCE (§2023:14.9.23.4 GR6a.1) and each of an inline method
    /// invocation, which §2023:8.4.3.4.4 GR1 defines as that statement, each CALL USING operand the one pass-mode
    /// rule (<see cref="CallArgumentModes"/>: §2023:14.9.4.4 GR5 in Format 1, GR9 in Format 2) may pass BY REFERENCE, and each argument
    /// of a function-identifier, with or without the word FUNCTION, whose name <paramref name="activatesFunction"/> says is a user-defined
    /// function's or a function-pointer's: its identifier argument is passed by reference whenever
    /// its formal is, a fact of the function's header, not of the reference, so every one is a candidate. Only an operand that is
    /// one identifier (§2023:14.9.4.4 GR8, <see cref="ActivationArguments.Reduce(Core.LiteralContext?, Core.DataReferenceContext?, Core.BooleanExpressionContext?, Core.ArithmeticExpressionContext?)"/>) is recorded: a subscript, a reference
    /// modifier's operands or an arithmetic expression's terms are sending operands of the reference, never passed, and an expression
    /// argument is passed by content. Also recorded, <see cref="ByReferenceOperand.SlotsOnly"/>: each CALL USING
    /// operand passed BY CONTENT and each CALL RETURNING receiver, claimed only when it is a group whose values ride managed slots,
    /// which crosses only as an area.
    /// <para>A Format-2 CALL's formals are bound after this claim, so a keyword-less identifier of a Format-2 CALL is claimed as
    /// GR9 a) 1. passes it to a BY REFERENCE formal, whatever phrase an earlier argument wrote: a claim the formal
    /// turns out not to need costs a cell, a missing one breaks §2023:14.2.3 GR8's one storage area.</para>
    /// <para>Two facts are the asking element's, which is why the walk records the operands they decide untested: whether a name
    /// activates a user-defined function (<paramref name="activatesFunction"/>, §2023:8.4.3.2.2: a function-prototype-name of
    /// §2023:8.4.6.6 or a function-pointer data item), and whether the bare word a CALL without the AS phrase names is a program-prototype-name, which makes
    /// it Format 2 (<paramref name="isProgramPrototype"/>, §2023:8.4.6.8; §2023:14.9.4.2 spelling (b), <c>CallBinder.BindCall</c>).</para></summary>
    public IEnumerable<ByReferenceOperand> ByReferenceOperands(IParseTree region, Func<IToken, bool> activatesFunction,
        Func<string, bool> isProgramPrototype)
    {
        var scan = ScanOf(region, out var span);
        for (int i = span.OperandStart; i < span.OperandEnd; i++)
        {
            var entry = scan.Operands[i];
            if (entry.Function is { } function)
            {
                if (!activatesFunction(function.Name)) continue;
                foreach (var head in function.Heads) yield return new ByReferenceOperand(head, Invoke: false, SlotsOnly: false);
                continue;
            }
            var claim = entry.Asked is not { } asked || asked.NamesContainingProgram || isProgramPrototype(asked.Word)
                ? entry.Claim : entry.Otherwise;
            if (claim is { } operand) yield return operand;
        }
    }

    /// <summary>The data-name heads under <paramref name="region"/> (as <see cref="AddressTargets"/>) whose characters a statement treats part by part, in document order: each
    /// reference-modified identifier (§2023:8.4.3.3), identifier-3 of a STRING statement (§2023:14.9.43.4 GR7), identifier-1 of an UNSTRING statement
    /// (§2023:14.9.48.4 GR11) and data-name-3 of a SET statement (§2023:14.9.39.4 GR39). Where an OCCURS DEPENDING ON clause has been written, also every whole operand that is
    /// not a receiving one (<see cref="PartUse.SentWhole"/>).</summary>
    public IEnumerable<PartReference> PartReferences(IParseTree region)
    {
        var scan = ScanOf(region, out var span);
        for (int i = span.PartStart; i < span.PartEnd; i++) yield return scan.Parts[i];
    }

    // ── The question of a containing program ──
    // A contained program's reference reaches an item of a container only by a global name (§2023:8.4.6.2.1, §2023:13.18.27.4 GR2), so a container asks for its own global names, and each answer is found by the name:
    // it costs what the container declares and what names it, not what the programs it contains write. A reference written alike in several places answers once, at the first of them.

    /// <summary>The distinct data-address-identifier heads under <paramref name="contained"/>, the programs one program directly contains, whose data-name is among <paramref name="names"/>, in document order.</summary>
    public IEnumerable<WrittenQualifiedName> ContainedAddressTargets(Core.NestedProgramContext[] contained, IEnumerable<CobolName> names) =>
        ScanOf(contained, out var span) is { } scan ? scan.AddressesByName.Under(span.AddressStart, span.AddressEnd, names) : [];

    /// <summary>The distinct operands under <paramref name="contained"/> (as <see cref="ContainedAddressTargets"/>) an activation may pass BY REFERENCE (<see cref="ByReferenceOperands"/>).</summary>
    public IEnumerable<ByReferenceOperand> ContainedByReferenceOperands(Core.NestedProgramContext[] contained, IEnumerable<CobolName> names, Func<IToken, bool> activatesFunction,
        Func<string, bool> isProgramPrototype)
    {
        if (ScanOf(contained, out var span) is not { } scan) yield break;
        foreach (var operand in scan.OperandsByName.Under(span.OperandStart, span.OperandEnd, names))
        {
            if (operand.Function is { } function && !activatesFunction(function)) continue;
            if ((operand.AskedWord is not { } word || isProgramPrototype(word) ? operand.Claim : operand.Otherwise) is { } claim) yield return claim;
        }
    }

    /// <summary>The distinct data-names the APPLY COMMIT clauses under <paramref name="contained"/> (as <see cref="ContainedAddressTargets"/>) make subject to commit and rollback (ISO
    /// §2023:12.4.6.3.3): every operand of a clause, and SR9's FILE STATUS, LINAGE and RECORD DEPENDING operands of the program that writes one. A file-name
    /// among them identifies no data item, and an operand of a file the clause does not name costs a cell and no more.</summary>
    public IEnumerable<WrittenQualifiedName> ContainedCommitOperands(Core.NestedProgramContext[] contained, IEnumerable<CobolName> names) =>
        ScanOf(contained, out var span) is { } scan ? scan.CommitsByName.Under(span.CommitStart, span.CommitEnd, names) : [];

    /// <summary>The distinct references of <see cref="PartReferences"/> under <paramref name="contained"/> (as <see cref="ContainedAddressTargets"/>).</summary>
    public IEnumerable<PartReference> ContainedPartReferences(Core.NestedProgramContext[] contained, IEnumerable<CobolName> names) =>
        ScanOf(contained, out var span) is { } scan ? scan.PartsByName.Under(span.PartStart, span.PartEnd, names) : [];

    /// <summary>The walk that holds <paramref name="contained"/>, and the span from the first of the programs to the last, which stand one after the other; null when there is none.</summary>
    private TreeScan? ScanOf(Core.NestedProgramContext[] contained, out Span span)
    {
        span = default;
        if (contained.Length == 0) return null;
        var scan = ScanOf(contained[0], out var first);
        ScanOf(contained[^1], out var last);
        span = new(first.AddressStart, last.AddressEnd, first.OperandStart, last.OperandEnd, first.CommitStart, last.CommitEnd, first.PartStart, last.PartEnd);
        return scan;
    }

    /// <summary>One operand by the name it writes, with what the asking element decides: <paramref name="Claim"/> when <paramref name="AskedWord"/> is null or a program prototype there, else
    /// <paramref name="Otherwise"/>; nothing when <paramref name="Function"/> activates no function there.</summary>
    private readonly record struct NamedOperand(ByReferenceOperand? Claim, ByReferenceOperand? Otherwise = null, string? AskedWord = null, IToken? Function = null);

    /// <summary>The recorded references of one list by the data-name they write: each distinct written form once, with the places in the list it is written at.</summary>
    private sealed class ByName<T>
    {
        private readonly Dictionary<CobolName, List<(T Reference, List<int> At)>> _forms = [];
        private readonly Dictionary<string, List<int>> _places = new(StringComparer.OrdinalIgnoreCase);

        /// <summary>Records <paramref name="reference"/>, which writes <paramref name="head"/> at <paramref name="at"/> in the list. <paramref name="facts"/> spells what tells it from another reference of the
        /// same written name.</summary>
        public void Add(WrittenQualifiedName head, int at, T reference, string facts = "")
        {
            string form = $"{head.Name} {string.Join(' ', head.QualifierWords)}|{facts}";
            if (!_places.TryGetValue(form, out var places))
            {
                _places[form] = places = [];
                if (!_forms.TryGetValue(NameKeys.Key(head.Name), out var forms)) _forms[NameKeys.Key(head.Name)] = forms = [];
                forms.Add((reference, places));
            }
            if (places.Count == 0 || places[^1] != at) places.Add(at);
        }

        /// <summary>The forms of <paramref name="names"/> written in the half-open range, by where each is first written there.</summary>
        public IEnumerable<T> Under(int start, int end, IEnumerable<CobolName> names)
        {
            if (start == end || _forms.Count == 0) return [];
            List<(int At, T Reference)> found = [];
            foreach (var name in names)
            {
                if (!_forms.TryGetValue(name, out var forms)) continue;
                foreach (var (reference, at) in forms)
                {
                    int first = at.BinarySearch(start);
                    if (first < 0) first = ~first;
                    if (first < at.Count && at[first] < end) found.Add((at[first], reference));
                }
            }
            return found.OrderBy(static f => f.At).Select(static f => f.Reference);
        }
    }

    /// <summary>Whether the compilation <paramref name="region"/> is in describes a FUNCTION-POINTER data item at all. A container claims
    /// for a contained program before that program's data division is bound, so it cannot know which of its names are
    /// function-pointers; where the compilation has none, no name is one.</summary>
    public bool DescribesFunctionPointer(IParseTree region) => ScanOf(region, out _).DescribesFunctionPointer;

    /// <summary>How many parse trees this instance has walked: one per compilation, however many elements ask and in whatever
    /// order, the figure a test pins, so the cost stays a count and never a clock.</summary>
    internal int TreesWalked => _byRoot.Count;

    private TreeScan ScanOf(IParseTree region, out Span span)
    {
        var root = region;
        while (root.Parent is { } up) root = up;
        if (!_byRoot.TryGetValue(root, out var scan)) _byRoot[root] = scan = TreeScan.Walk(root);
        if (!scan.Spans.TryGetValue(region, out span))
            throw new InvalidOperationException(
                $"StorageClaimScan was asked about a {region.GetType().Name}; only an environment, data or procedure division or a contained program is a region");
        return scan;
    }

    /// <summary>The operands under one region, as half-open index ranges into the walk's lists.</summary>
    private readonly record struct Span(int AddressStart, int AddressEnd, int OperandStart, int OperandEnd, int CommitStart, int CommitEnd,
        int PartStart, int PartEnd);

    /// <summary>One recorded operand: its <paramref name="Claim"/> when nothing is <paramref name="Asked"/> or the asked word holds,
    /// else <paramref name="Otherwise"/>; null is no claim. Or one recorded <paramref name="Function"/>-identifier.</summary>
    private readonly record struct Entry(ByReferenceOperand? Claim, ByReferenceOperand? Otherwise = null, AskedWord? Asked = null,
        WrittenFunction? Function = null);

    /// <summary>A reference that is a function-identifier with arguments when the asking element says <paramref name="Name"/> activates a
    /// function: a written FUNCTION, or a data reference followed by a parenthesized list, which is a subscript list when the name is
    /// a table's. Its arguments are read only once the name is judged, so a subscripted reference costs one entry.</summary>
    private readonly record struct WrittenFunction(IToken Name, IEnumerable<Core.FunctionArgumentContext> Arguments)
    {
        /// <summary>The heads of the arguments that are one identifier.</summary>
        public IEnumerable<WrittenQualifiedName> Heads => Arguments
            .Select(static argument => Head(ActivationArguments.Reduce(null, null, argument.booleanExpression(), argument.arithmeticExpression()).Reference)).OfType<WrittenQualifiedName>();
    }

    /// <summary>A CALL's bare target word, which only the asking element can judge.
    /// <para><paramref name="NamesContainingProgram"/>: the CALL's target word is the program-name of a program contained in the
    /// asking element that contains the CALL (the CALL's own program among them). §2023:8.4.6.8 makes "the program-name of a
    /// containing program definition" a program-prototype-name of the referencing source element, and the asker's own scope
    /// (<see cref="PrototypeNames.DeclaresPrototypeName"/>) holds only the asker and the programs containing it. Without this fact, a
    /// container asking about a contained program's <c>CALL INNERP</c> inside INNERP would answer Format 1 while INNERP's own CALL
    /// bind selects Format 2 and passes the keyword-less GLOBAL item BY REFERENCE, which would then have no cell. The REPOSITORY half
    /// needs no such fact: a contained program has no configuration section of its own (§2023:12.3.3 SR1) and inherits its
    /// container's.</para></summary>
    private readonly record struct AskedWord(string Word, bool NamesContainingProgram);

    private sealed class TreeScan
    {
        public readonly List<AddressTarget> Addresses = [];
        public readonly List<Entry> Operands = [];
        public readonly List<WrittenQualifiedName> Commits = [];
        public readonly List<PartReference> Parts = [];
        public readonly Dictionary<IParseTree, Span> Spans = new(ReferenceEqualityComparer.Instance);
        public bool DescribesFunctionPointer { get; private set; }
        private bool _describesOccursDepending;

        private ByName<WrittenQualifiedName>? _addressesByName, _commitsByName;
        private ByName<PartReference>? _partsByName;
        private ByName<NamedOperand>? _operandsByName;

        public ByName<WrittenQualifiedName> AddressesByName => _addressesByName ??= Named(Addresses.Select(static a => a.Written));
        public ByName<WrittenQualifiedName> CommitsByName => _commitsByName ??= Named(Commits);

        private static ByName<WrittenQualifiedName> Named(IEnumerable<WrittenQualifiedName> written)
        {
            var named = new ByName<WrittenQualifiedName>();
            foreach (var (at, head) in written.Index()) named.Add(head, at, head);
            return named;
        }

        public ByName<PartReference> PartsByName
        {
            get
            {
                if (_partsByName is not null) return _partsByName;
                _partsByName = new();
                foreach (var (at, part) in Parts.Index()) _partsByName.Add(part.Written, at, part, part.Use.ToString());
                return _partsByName;
            }
        }

        public ByName<NamedOperand> OperandsByName
        {
            get
            {
                if (_operandsByName is not null) return _operandsByName;
                _operandsByName = new();
                foreach (var (at, entry) in Operands.Index())
                {
                    if (entry.Function is { } function)
                    {
                        foreach (var head in function.Heads)
                            _operandsByName.Add(head, at, new(new ByReferenceOperand(head, Invoke: false, SlotsOnly: false), Function: function.Name), $"in {function.Name.Text}");
                        continue;
                    }
                    var named = entry.Asked is { NamesContainingProgram: false } asked ? new NamedOperand(entry.Claim, entry.Otherwise, asked.Word) : new NamedOperand(entry.Claim);
                    if ((named.Claim ?? named.Otherwise) is { } operand) _operandsByName.Add(operand.Written, at, named, $"{Facts(named.Claim)} {Facts(named.Otherwise)} {named.AskedWord}");
                }
                return _operandsByName;

                static string Facts(ByReferenceOperand? claim) => claim is not { } made ? "-" : $"{made.Invoke}{made.SlotsOnly}";
            }
        }

        /// <summary>How many programs round the node the walk stands at have each program-name, the outermost one aside.</summary>
        private readonly Dictionary<CobolName, int> _containing = [];

        private void Enter(Core.NestedProgramContext program, int by)
        {
            if (program.identificationDivision()?.identificationBody()?.programIdParagraph()?.programName()?.GetText() is { } name)
                _containing[NameKeys.Key(name)] = _containing.GetValueOrDefault(NameKeys.Key(name)) + by;
        }

        /// <summary>A region's closing: popped after every node under it, it fixes the region's span.</summary>
        private readonly record struct Frame(IParseTree Node, bool Closing, int AddressStart = 0, int OperandStart = 0, int CommitStart = 0, int PartStart = 0);

        public static TreeScan Walk(IParseTree root)
        {
            var scan = new TreeScan();
            var pending = new Stack<Frame>();
            pending.Push(new Frame(root, false));
            while (pending.Count > 0)
            {
                var frame = pending.Pop();
                var node = frame.Node;
                if (frame.Closing)
                {
                    if (node is Core.NestedProgramContext left) scan.Enter(left, -1);
                    scan.Spans[node] = new Span(frame.AddressStart, scan.Addresses.Count, frame.OperandStart, scan.Operands.Count,
                        frame.CommitStart, scan.Commits.Count, frame.PartStart, scan.Parts.Count);
                    continue;
                }
                if (node is Core.EnvironmentDivisionContext or Core.DataDivisionContext or Core.ProcedureDivisionContext or Core.NestedProgramContext)
                    pending.Push(new Frame(node, true, scan.Addresses.Count, scan.Operands.Count, scan.Commits.Count, scan.Parts.Count));
                if (node is Core.NestedProgramContext entered) scan.Enter(entered, 1);
                scan.Record(node);
                for (int i = node.ChildCount - 1; i >= 0; i--) pending.Push(new Frame(node.GetChild(i), false));
            }
            return scan;
        }

        private void Record(IParseTree node)
        {
            if (node is Core.DataReferenceContext part) RecordParts(part);
            switch (node)
            {
                case Core.OccursClauseContext occurs when occurs.DEPENDING() is not null:
                    _describesOccursDepending = true;
                    break;

                case Core.DataAddressIdentifierContext { } dai when dai.dataReference() is { } target:
                    // The head name + its OF/IN qualifiers for every operand shape: a subscripted operand forces the same containing
                    // record, the occurrence displacement is a bind-time offset over the one cell, never separate storage.
                    if (WrittenQualifiedName.Of(target) is { } head) Addresses.Add(new AddressTarget(head));
                    break;

                case Core.InvokeUsingContext invokeUsing:
                    foreach (var argument in invokeUsing.invokeArgument()) RecordInvocationArgument(InvocationArg.OfInvokeArgument(argument));
                    break;

                case Core.InlineInvocationSegmentContext segment when segment.argumentList() is { } arguments:
                    foreach (var argument in arguments.argument()) RecordInvocationArgument(InvocationArg.OfInlineArgument(argument));
                    break;

                case Core.FunctionCallContext fc when fc.functionArgList() is { } fargs && fc.functionName() is { } fname:
                    Operands.Add(new Entry(null, Function: new WrittenFunction(fname.Start, fargs.functionArgument())));
                    break;

                // §2023:8.4.3.2.3 SR2: the word FUNCTION omitted, of the reference itself or of the object of a property.
                case Core.DataReferenceContext dref when ((WrittenReference)dref).FromLastWord() is { Head: { } word } function
                        && FunctionSuffixes.TryRead(function, out var suffixes) && suffixes.Arguments is { } list:
                    Operands.Add(new Entry(null, Function: new WrittenFunction(word.Start,
                        FunctionSuffixes.ItemsOf(list).Select(static item => item.functionArgument()).OfType<Core.FunctionArgumentContext>())));
                    break;

                case ITerminalNode { Symbol.Type: Core.FUNCTION_POINTER }:
                    DescribesFunctionPointer = true;
                    break;

                case Core.CallReturningPhraseContext ret:
                    if (ret.receivingIdentifier()?.dataReference() is { } returned && Head(returned) is { } rh)
                        Operands.Add(new Entry(new ByReferenceOperand(rh, Invoke: false, SlotsOnly: true)));
                    break;

                case Core.NestedProgramContext nested when nested.environmentDivision()?.inputOutputSection() is { } io
                        && io.ioControlParagraph()?.ioControlClause().Any(static c => c.applyCommitClause() is not null) == true:
                    RecordCommitOperands(io);
                    if (nested.dataDivision()?.fileSection() is { } files) RecordCommitOperands(files);
                    break;

                case Core.CallStatementContext call when call.callUsingPhrase() is { } phrase:
                    RecordCallArguments(call, phrase);
                    break;
            }
        }

        /// <summary>The head of <paramref name="reference"/> when a statement treats its item part by part: the reference is modified, at whichever of its names the modifier is
        /// written, or it is identifier-3 of a STRING, identifier-1 of an UNSTRING or data-name-3 of a SET SIZE.</summary>
        private void RecordParts(Core.DataReferenceContext reference)
        {
            bool strung = reference.Parent is Core.ReceivingIdentifierContext { Parent: Core.StringIntoPhraseContext };
            bool unstrung = reference.Parent is Core.SendingIdentifierContext { Parent: Core.UnstringStatementContext };
            // the SET of a size is written with or without SIZE OF (§2023:14.9.39.2 Format 16)
            bool resized = reference.Parent is Core.SetReceivingIdentifierContext { Parent: Core.SetSizeStatementContext } or Core.SetToReceiverContext;
            if (!strung && !unstrung && !resized && !reference.dataReferenceSuffix().Any(static s => s.refModPart() is not null))
            {
                if (_describesOccursDepending && reference.Parent is not Core.ReceivingIdentifierContext && Head(reference) is { } whole) Parts.Add(new PartReference(whole, PartUse.SentWhole));
                return;
            }
            bool stored = resized || reference.Parent is Core.ReceivingIdentifierContext
                || reference.Parent is Core.SendingIdentifierContext { Parent: Core.InspectStatementContext inspect }
                    && (inspect.inspectReplacingPhrase() is not null || inspect.inspectConvertingPhrase() is not null);
            if (Head(reference) is { } head) Parts.Add(new PartReference(head, stored ? PartUse.Stored : PartUse.Read));
        }

        /// <summary>The data references written directly in an APPLY COMMIT, FILE STATUS, LINAGE or RECORD clause under <paramref name="node"/>.</summary>
        private void RecordCommitOperands(IParseTree node)
        {
            for (int i = 0; i < node.ChildCount; i++)
            {
                var child = node.GetChild(i);
                if (child is not Core.DataReferenceContext reference) RecordCommitOperands(child);
                else if (node is Core.ApplyCommitClauseContext or Core.FileStatusClauseContext or Core.LinageClauseContext or Core.LinageFootingPhraseContext
                             or Core.LinageLinesAtTopPhraseContext or Core.LinageLinesAtBottomPhraseContext or Core.RecordClauseContext
                         && Head(reference) is { } head) Commits.Add(head);
            }
        }

        /// <summary>An INVOKE argument (§2023:14.9.23.2) or an inline method invocation's (§2023:8.4.3.4.2): BY REFERENCE, or written with
        /// no BY phrase, which §2023:14.9.23.4 GR6a.1 passes BY REFERENCE whenever the formal is BY REFERENCE and the argument is an
        /// identifier.</summary>
        private void RecordInvocationArgument(InvocationArg argument)
        {
            if (!argument.ByContentWritten && !argument.ByValueWritten && Head(argument.Reduced.Reference) is { } head)
                Operands.Add(new Entry(new ByReferenceOperand(head, Invoke: true, SlotsOnly: false)));
        }

        /// <summary>A CALL's USING operands, each claimed by the mode <see cref="CallArgumentModes"/> gives it. Format 2 is selected by
        /// the AS phrase, or, with it omitted, by a bare target word that names a program prototype (§2023:14.9.4.2), which the asking
        /// element judges; a keyword-less identifier whose claim the two formats answer differently is recorded with both.</summary>
        private void RecordCallArguments(Core.CallStatementContext call, Core.CallUsingPhraseContext phrase)
        {
            bool asPhrase = call.callAsPhrase() is not null;
            AskedWord? prototypeWord = !asPhrase && call.callTarget()?.sendingOperand()?.sendingIdentifier()?.dataReference() is { } target
                && CallTargetResolver.BarePrototypeWord(target) is { } word
                    ? new AskedWord(word.GetText(), NamesContainingProgram: _containing.GetValueOrDefault(NameKeys.Key(word.GetText())) > 0)
                    : null;
            var carried = CobolPassMode.Reference;   // GR5: "the BY REFERENCE phrase is assumed" before the first phrase
            foreach (var arg in phrase.callArgument())
            {
                var carriedIn = carried;
                carried = CallArgumentModes.CarriedAfter(arg, carried);
                if (arg.callByReference() is { } r)
                {
                    if (Head(r.receivingIdentifier()?.dataReference()) is { } rh) Operands.Add(new Entry(Claim(rh, CobolPassMode.Reference)));
                    continue;
                }
                if (arg.callByContent() is { } c)
                {
                    if (Head(ActivationArguments.Reduce(c.expressionArgument()).Reference) is { } ch)
                        Operands.Add(new Entry(Claim(ch, CobolPassMode.Content)));
                    continue;
                }
                if (arg.callByValue() is not null
                    || Head(ActivationArguments.Reduce(arg.expressionArgument()).Reference)
                        is not { } h)
                    continue;
                // Format 2's corresponding formal is not bound yet, so the formal asked is the one that claims most: BY REFERENCE.
                var format2 = Claim(h, CallArgumentModes.KeywordLessIdentifier(formatTwo: true, carriedIn, formalByValue: false));
                var format1 = Claim(h, CallArgumentModes.KeywordLessIdentifier(formatTwo: false, carriedIn, formalByValue: null));
                Operands.Add(asPhrase ? new Entry(format2)
                    : prototypeWord is null || format1 == format2 ? new Entry(format1)
                    : new Entry(format2, format1, prototypeWord));
            }
        }

        /// <summary>The claim a CALL operand passed in <paramref name="mode"/> makes: BY REFERENCE claims its cell, BY CONTENT only when
        /// its values ride managed slots, BY VALUE none (the value crosses).</summary>
        private static ByReferenceOperand? Claim(WrittenQualifiedName head, CobolPassMode mode) => mode switch
        {
            CobolPassMode.Reference => new ByReferenceOperand(head, Invoke: false, SlotsOnly: false),
            CobolPassMode.Content => new ByReferenceOperand(head, Invoke: false, SlotsOnly: true),
            _ => null,
        };
    }

    private static WrittenQualifiedName? Head(Core.DataReferenceContext? operand) =>
        operand is null ? null : WrittenQualifiedName.Of(operand);
}
