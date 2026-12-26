// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Preprocessor;

namespace WiseOwl.Cobol.Compiler.Validation;

/// <summary>What the rules of <see cref="FlagConformancePass"/> share: the FLAG directives' fold, the facts the binder resolved, the procedure
/// state of the element being walked, and the one way a flag is reported.</summary>
internal sealed class FlagContext(FlagState state, EditionInfo edition, IDiagnosticSink sink, ResolvedOperands resolved)
{
    private EditionInfo Edition { get; } = edition;

    private IDiagnosticSink Sink { get; } = sink;

    /// <summary>⛔ THE RULES RESOLVE NOTHING (they know no name set either). Every detector that
    /// needs a model fact — the FILE a WRITE targets (m WRITE-END-OF-PAGE: LINAGE), the REPORT a TERMINATE names (FLAG-02 f:
    /// VARYING), the data item and the condition-name a FLAG-14 e/f test references (I-O-STATUS-04/07: a FILE STATUS item,
    /// a level-88 on one), the operands of d MOVE-TO-SAME-NAME and the receivers of e RANGE-EXCEPTION-FOR-INDEX — reads
    /// what the PROCEDURE BINDER resolved that operand node to, in the name scope it stands in (§2023:8.4.2.2.1,
    /// §2023:8.4.6.2.1, a method's own names first §2023:11.7.4 GR5): DataBindState.ResolvedOperands, keyed by parse node.
    /// A detector then reads the ROLE off the resolved object: the FileModel's Linage, the ReportModel's HasVarying, a DataItem
    /// that IS (reference identity) some visible file's FileStatusItem. They build no unit, method,
    /// OPTIONS or declarative scope of their own and resolve no operand a second time; a scope rule the binder learns is
    /// theirs the day it lands.</summary>
    public ResolvedOperands Resolved { get; } = resolved;

    /// <summary>The procedure state of the source element whose text the walk is in (the binder's record of it: its files, its
    /// configuration, the OPTIONS paragraph in effect for its body and its own USE declaratives), entered as the walk enters
    /// the element's subtree and restored on exit, so a contained program or a method reads its own. Null only outside every
    /// source element the binder bound.</summary>
    public ProcedureElement? Procedure { get; set; }

    /// <summary>Whether <paramref name="option"/> is flagging at <paramref name="line"/> (GR2: a directive governs the text after it).</summary>
    public bool IsOnAt(int line, FlagOption option) => state.IsOnAt(line, option);

    /// <summary>Emit the option's warning (the ONE <see cref="FlagOptions.Warning"/>) if it is flagging at
    /// <paramref name="line"/>, positioned where the sink's cursor stands (the walk follows the construct).</summary>
    public void Flag(FlagOption option, int line, string where)
    {
        if (IsOnAt(line, option)) Sink.Report(FlagOptions.Warning(option, where, Edition));
    }

    /// <summary><see cref="Flag"/> for a construct that is NOT a parse node of the walk — a compiler directive (the
    /// <c>&gt;&gt;TURN</c> of FLAG-02 b), known only by its resultant-text line: the warning is positioned AT that line
    /// (column 0, the directive's own start — the form <c>TurnState.Build</c> positions its directive diagnostics
    /// in). Without a position the warning carries no location and two identical unlocated warnings collapse into one.</summary>
    public void FlagAtLine(FlagOption option, int line, string where)
    {
        using var _ = Sink.At(line, 0);
        Flag(option, line, where);
    }

    /// <summary><see cref="Flag"/> positioned at <paramref name="site"/> — a construct the walk reaches through its
    /// enclosing condition or EVALUATE, whose own start (a later line of a multi-line condition) is the place to point.</summary>
    public void FlagAt(ParserRuleContext site, FlagOption option, string where)
    {
        using var _ = Sink.At(site);
        Flag(option, site.Start.Line, where);
    }
}
