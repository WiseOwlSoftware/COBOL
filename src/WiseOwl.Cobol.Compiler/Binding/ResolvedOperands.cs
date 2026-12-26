// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using WiseOwl.Cobol.Compiler.Binding.Bound.Reports;
using WiseOwl.Cobol.Compiler.Binding.Bound.Rules;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using Core = WiseOwl.Cobol.Frontend.Parsing.CobolParserCore;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>
/// ⛔ WHAT THE PROCEDURE BINDER DECIDED, KEYED BY THE PARSE NODE IT DECIDED IT FOR (
/// docs/rearchitecture/DESIGN-architecture-review.md §8.3 (1), the <see cref="DataBindState.ActivationSites"/> shape): the model
/// object each written operand of a source element's procedure division resolved to, in the name scope it stands in
/// (§2023:8.4.2.2.1; a method's own names first, §2023:11.7.4 GR5), and each source element's effective procedure state.
/// Recorded at the binder's identification steps while the procedure division binds (<see cref="PassPhase"/>
/// ProcedureBound, <see cref="FactSetContract"/>), and read whole after binding by the post-bind pass that needs a
/// resolved fact of a parse node (<c>Validation.FlagConformancePass</c>), which therefore resolves nothing a second time
/// and enters no binder scope: a scope rule the binder learns is the reader's the day it lands.
/// <para>Append-only, like a <see cref="FactSet{T}"/>: a node records the one answer its identification gave, and the
/// identification is the same however often a statement binder asks it (a probe and the commit that follows it, a
/// format sniff and the bind) — the first answer stands.</para>
/// </summary>
internal sealed class ResolvedOperands : IOperandFacts
{
    private readonly AppendGate? _gate;
    private readonly Dictionary<Core.DataReferenceContext, DataItem> _items = new(ReferenceEqualityComparer.Instance);
    private readonly Dictionary<ParserRuleContext, DataItem> _results = new(ReferenceEqualityComparer.Instance);
    private readonly Dictionary<ParserRuleContext, IntrinsicReference> _intrinsics = new(ReferenceEqualityComparer.Instance);
    private readonly Dictionary<ParserRuleContext, IReadOnlyList<OperandPair>> _pairs = new(ReferenceEqualityComparer.Instance);
    private readonly Dictionary<Core.DataReferenceContext, Condition88> _conditions = new(ReferenceEqualityComparer.Instance);
    private readonly HashSet<Core.DataReferenceContext> _indexNames = new(ReferenceEqualityComparer.Instance);
    private readonly HashSet<Core.DataReferenceContext> _constants = new(ReferenceEqualityComparer.Instance);
    private readonly HashSet<Core.DataReferenceContext> _noReferences = new(ReferenceEqualityComparer.Instance);
    private readonly Dictionary<ParserRuleContext, FileModel> _files = new(ReferenceEqualityComparer.Instance);
    private readonly Dictionary<Core.ReportNameContext, ReportModel> _reports = new(ReferenceEqualityComparer.Instance);
    private readonly Dictionary<ParserRuleContext, ProcedureElement> _elements = new(ReferenceEqualityComparer.Instance);
    private readonly Dictionary<Core.ValueOperandContext, Core.ValueOperandContext> _insertedSubjects = new(ReferenceEqualityComparer.Instance);
    private readonly Dictionary<Core.ValueOperandContext, BoundOperand> _literals = new(ReferenceEqualityComparer.Instance);

    /// <summary>An empty record whose appends <paramref name="gate"/> checks (<see cref="FactSetKind.ResolvedOperands"/>).</summary>
    internal ResolvedOperands(AppendGate gate) => _gate = gate;

    /// <summary>The union of every forest's record (each source element's binder records its own), for a reader of the
    /// whole compilation group. Read-only: a union records nothing.</summary>
    public static ResolvedOperands Union(IEnumerable<ResolvedOperands> parts)
    {
        var union = new ResolvedOperands();
        foreach (var part in parts)
        {
            foreach (var (k, v) in part._items) union._items.TryAdd(k, v);
            foreach (var (k, v) in part._results) union._results.TryAdd(k, v);
            foreach (var (k, v) in part._intrinsics) union._intrinsics.TryAdd(k, v);
            foreach (var (k, v) in part._pairs) union._pairs.TryAdd(k, v);
            foreach (var (k, v) in part._conditions) union._conditions.TryAdd(k, v);
            union._indexNames.UnionWith(part._indexNames);
            union._constants.UnionWith(part._constants);
            union._noReferences.UnionWith(part._noReferences);
            foreach (var (k, v) in part._files) union._files.TryAdd(k, v);
            foreach (var (k, v) in part._reports) union._reports.TryAdd(k, v);
            foreach (var (k, v) in part._elements) union._elements.TryAdd(k, v);
            foreach (var (k, v) in part._insertedSubjects) union._insertedSubjects.TryAdd(k, v);
            foreach (var (k, v) in part._literals) union._literals.TryAdd(k, v);
        }
        return union;
    }

    private ResolvedOperands() => _gate = null;

    private void Require()
    {
        if (_gate is null) throw new InvalidOperationException("a union of ResolvedOperands records nothing (kb/Work PB6388)");
        _gate.Require(FactSetKind.ResolvedOperands);
    }

    // ── The appends: one per identification step of the procedure binder that decides the fact. ──

    /// <summary>The data item the written reference <paramref name="dref"/> identifies (<c>ReferenceResolver.Identify</c>,
    /// the subscript renderer's name position).</summary>
    internal void RecordItem(Core.DataReferenceContext dref, DataItem item)
    {
        Require();
        _items.TryAdd(dref, item);
    }

    /// <summary>The temporary data item that holds the value of <paramref name="activation"/>: a user-defined function's
    /// function-identifier, an inline method invocation or an object property (a data reference to the parser).</summary>
    internal void RecordResult(ParserRuleContext activation, DataItem temporary)
    {
        Require();
        _results.TryAdd(activation, temporary);
    }

    /// <summary>The intrinsic function <paramref name="reference"/> references, the word FUNCTION written or omitted, and its value
    /// (<c>IntrinsicBinder</c>).</summary>
    internal void RecordIntrinsic(ParserRuleContext reference, IntrinsicReference function)
    {
        Require();
        _intrinsics.TryAdd(reference, function);
    }

    /// <summary>The sending and receiving operands of <paramref name="statement"/> pair by pair: every receiver of a MOVE with its sender,
    /// or the corresponding items of a statement with the CORRESPONDING phrase, whose results "are the same as if" each pair were
    /// written in a separate statement (§2014:14.9.24.3 GR11).</summary>
    internal void RecordPairs(ParserRuleContext statement, IReadOnlyList<OperandPair> pairs)
    {
        Require();
        _pairs.TryAdd(statement, pairs);
    }

    /// <summary>The level-88 condition-name <paramref name="dref"/> names (<c>ConditionBinder.ConditionOf</c>).</summary>
    internal void RecordCondition(Core.DataReferenceContext dref, Condition88 condition)
    {
        Require();
        _conditions.TryAdd(dref, condition);
    }

    /// <summary><paramref name="dref"/> is written as an index-name (<c>NameResolution.ResolveIndexName</c>: some table declares
    /// the spelling an index-name of it in this scope).</summary>
    internal void RecordIndexName(Core.DataReferenceContext dref)
    {
        Require();
        _indexNames.Add(dref);
    }

    /// <summary><paramref name="dref"/>, written alone as a subscript, is a constant-name (§2023:13.10.3 SR2: it stands where
    /// the format specifies a literal).</summary>
    internal void RecordConstant(Core.DataReferenceContext dref)
    {
        Require();
        _constants.Add(dref);
    }

    /// <summary><paramref name="dref"/> is written as a data reference by the grammar and is no reference of its own: a keyword
    /// among the arguments of an intrinsic function (<c>IntrinsicBinder</c>), or the qualifier that ends a data name in front of
    /// an object-view, <c>A OF G AS C</c> (<c>ObjectPropertyResolver.ViewOfQualifiedItem</c>).</summary>
    internal void RecordNoReference(Core.DataReferenceContext dref)
    {
        Require();
        _noReferences.Add(dref);
    }

    /// <summary>The file a file-name operand (<c>fileName</c>, or the base word of a file-name written as a reference) names,
    /// or the file whose logical record a record-name operand (a <c>dataReference</c>) names.</summary>
    internal void RecordFile(ParserRuleContext operand, FileModel file)
    {
        Require();
        _files.TryAdd(operand, file);
    }

    /// <summary>The report a report-name operand names.</summary>
    internal void RecordReport(Core.ReportNameContext name, ReportModel report)
    {
        Require();
        _reports.TryAdd(name, report);
    }

    /// <summary>The procedure state of the source element whose definition <paramref name="element"/> is: a program unit's
    /// IDENTIFICATION DIVISION (the one node a contained program shares with the synthetic unit its binder is built over),
    /// or a method's definition.</summary>
    internal void RecordElement(ParserRuleContext element, ProcedureElement state)
    {
        Require();
        _elements.TryAdd(element, state);
    }

    /// <summary>The written subject the condition binder inserted before <paramref name="obj"/>, the object of a relation whose
    /// subject is omitted: an abbreviated combined relation (§2023:8.8.4.12.4 GR1 — "as if the last preceding stated subject were inserted in
    /// place of the omitted subject") or an EVALUATE relational partial-expression (§2023:14.9.13.3 SR8, the selection subject).</summary>
    internal void RecordInsertedSubject(Core.ValueOperandContext obj, Core.ValueOperandContext subject)
    {
        Require();
        _insertedSubjects.TryAdd(obj, subject);
    }

    /// <summary>The literal the operand <paramref name="operand"/> of a relation or of EVALUATE stands for: the one it writes, the one a
    /// constant-name is written for (§2023:13.10.4 GR1), or the one a concatenation expression is equivalent to (§2023:8.8.3.3 GR3).</summary>
    internal void RecordLiteral(Core.ValueOperandContext operand, BoundOperand literal)
    {
        Require();
        _literals.TryAdd(operand, literal);
    }

    // ── The reads, by node. ──

    /// <summary>Whether the bind recorded what <paramref name="dref"/> names, as anything: a data item, an activation, an intrinsic
    /// function, a condition-name, an index-name, a constant-name, no reference of its own or a file.</summary>
    public bool Records(Core.DataReferenceContext dref) =>
        _items.ContainsKey(dref) || _results.ContainsKey(dref) || _intrinsics.ContainsKey(dref) || _conditions.ContainsKey(dref)
        || _indexNames.Contains(dref) || _constants.Contains(dref) || _noReferences.Contains(dref) || _files.ContainsKey(dref)
        // A file-name written as a reference is recorded on its base word (RecordFile).
        || (dref.cobolWord() is { } word && _files.ContainsKey(word));

    /// <summary>The data item <paramref name="dref"/> identified, or null (no data item, or never bound).</summary>
    public DataItem? ItemOf(Core.DataReferenceContext dref) => _items.GetValueOrDefault(dref);

    /// <summary>The data item the operand <paramref name="operand"/> denotes: the one a reference identified, or the temporary an
    /// activation's value was held in. Null when it denotes none or was never bound.</summary>
    public DataItem? OperandItemOf(ParserRuleContext operand) =>
        (operand is Core.DataReferenceContext dref ? ItemOf(dref) : null) ?? _results.GetValueOrDefault(operand);

    /// <summary>Whether <paramref name="reference"/> is an activation, its value held in a temporary (<see cref="RecordResult"/>).</summary>
    public bool IsActivation(ParserRuleContext reference) => _results.ContainsKey(reference);

    /// <summary>The intrinsic function the reference <paramref name="reference"/> references and its value, or null.</summary>
    public IntrinsicReference? IntrinsicReferenceOf(ParserRuleContext reference) =>
        _intrinsics.TryGetValue(reference, out var function) ? function : null;

    /// <summary>The function of <see cref="IntrinsicReferenceOf"/>.</summary>
    public IntrinsicSig? IntrinsicOf(ParserRuleContext reference) => IntrinsicReferenceOf(reference)?.Function;

    /// <summary>The operand pairs of a MOVE statement or of a statement with the CORRESPONDING phrase; empty for any other.</summary>
    public IReadOnlyList<OperandPair> PairsOf(ParserRuleContext statement) => _pairs.GetValueOrDefault(statement) ?? [];

    /// <summary>The condition-name <paramref name="dref"/> named, or null.</summary>
    public Condition88? ConditionOf(Core.DataReferenceContext dref) => _conditions.GetValueOrDefault(dref);

    /// <summary>Whether <paramref name="dref"/> was written as an index-name.</summary>
    public bool IsIndexName(Core.DataReferenceContext dref) => _indexNames.Contains(dref);

    /// <summary>Whether <paramref name="dref"/> is a constant-name written as a subscript.</summary>
    public bool IsConstant(Core.DataReferenceContext dref) => _constants.Contains(dref);

    /// <summary>The file a file-name or record-name operand named, or null.</summary>
    public FileModel? FileOf(ParserRuleContext? operand) => operand is null ? null : _files.GetValueOrDefault(operand);

    /// <summary>The written subject inserted before the object <paramref name="obj"/> of a relation whose subject is omitted, or
    /// null (a stated relation, a refused one, or an operand that is no such object).</summary>
    public Core.ValueOperandContext? InsertedSubjectOf(Core.ValueOperandContext? obj) =>
        obj is null ? null : _insertedSubjects.GetValueOrDefault(obj);

    /// <summary>The literal a relation's or EVALUATE's operand stands for (a <see cref="BoundStringLiteral"/>, <see cref="BoundAllLiteral"/>
    /// or <see cref="BoundNumericLiteral"/>), or null for any other operand.</summary>
    public BoundOperand? LiteralOf(Core.ValueOperandContext operand) => _literals.GetValueOrDefault(operand);

    /// <summary>The report a report-name operand named, or null.</summary>
    public ReportModel? ReportOf(Core.ReportNameContext name) => _reports.GetValueOrDefault(name);

    /// <summary>The procedure state of the source element <paramref name="element"/> defines, or null.</summary>
    public ProcedureElement? ElementOf(ParserRuleContext element) => _elements.GetValueOrDefault(element);
}

/// <summary>A bound reference to an intrinsic function: the function, and its value as the operand it is.</summary>
internal readonly record struct IntrinsicReference(IntrinsicSig Function, BoundOperand Value);

/// <summary>One sending operand and one receiving operand of a statement.</summary>
internal readonly record struct OperandPair(BoundOperand Sending, Place Receiving);

/// <summary>A source element's effective procedure state, as its procedure binder bound it: the files its
/// statements reach (its own and its containers', <see cref="FileNames.FilesOfContainingChain"/>; a method's are its FACTORY
/// or OBJECT half's), its configuration (CURRENCY SIGN, DECIMAL-POINT IS COMMA), the OPTIONS paragraph in effect for its
/// body (a method's own, §2023:11.9.4 GR1, else its definition's), and the USE declaratives a statement of it can select: its own
/// and, for a contained program, those its containers write with the GLOBAL phrase (§2023:14.9.49.4 GR4; a method selects only
/// its own).</summary>
internal sealed record ProcedureElement(FileNames Files, ConfigurationSlice Configuration, OptionsModel Options,
    IReadOnlyList<BoundDeclarative> Declaratives);
