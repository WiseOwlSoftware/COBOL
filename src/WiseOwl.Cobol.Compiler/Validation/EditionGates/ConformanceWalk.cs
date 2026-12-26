// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using Antlr4.Runtime.Tree;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Validation.EditionGates;

/// <summary>
/// The parse arm of the edition-conformance pass (<see cref="VersionConformancePass"/>): ONE walk of a text's tree, which hands each
/// node to the <see cref="ConstructGate"/> of the grammar fragment that defines its rule and then, unless the gate says otherwise,
/// visits its children. One walk and not one per gate, because diagnostics are reported in the order they are found and nothing
/// sorts them: a program's reports stand in tree order.
/// <para>It fires on RECOGNITION: an introduction gate must name its edition even when the construct ALSO has a semantic error. The
/// bound node it would have produced is dropped on that path; its parse node is always there. The walk runs after the bind, so such a
/// construct has both its edition diagnostic and its bind diagnostics, and both are true.</para>
/// <para>One walk per text: a repository text's reports are withdrawn when its expansion is compiled apart or imported, so what a
/// walk reports once (a refused construct of a statement, a reserved word) must not be shared across texts.</para>
/// </summary>
internal sealed class ConformanceWalk : CursorFollowingVisitor
{
    private readonly ConstructGateMap _checks = new();

    /// <summary>⛔ A FORMAT PHRASE WRITTEN TWICE IS ONE CONSTRUCT. A phrase or clause the
    /// general format allows once in a statement or entry, written twice there (GOBACK's <c>(raisingPhrase | statusPhrase)*</c>, a
    /// data description entry's clauses in any order), is one construct the edition lacks, whose repetition is the binder's own error
    /// (<c>ChoiceIndicators.AtMostOnce</c> counts the same parsed arrays); reporting it per copy drew one COBOL0879/COBOL0900 each.
    /// Every gate asks through <see cref="Check"/>, and the first refusal of a construct among the format phrases of one statement
    /// or entry (<see cref="PhraseOwnerOf"/>) is reported, a later one not. Any other occurrence is independent and refused where it
    /// stands: a subscript, a function call or a literal at another site, a construct of the statement's or entry's own rule.</summary>
    private readonly HashSet<(RuleContext Owner, string Construct)> _refused = [];

    /// <param name="edition">The targeted edition.</param>
    /// <param name="sink">The compilation's positioned diagnostic sink.</param>
    /// <param name="reservedWords">The group's effective reserved-word set.</param>
    /// <param name="cobolWords">The group's <c>&gt;&gt;COBOL-WORDS</c> overrides.</param>
    /// <param name="clientWritten">The words a client wrote into an expansion's text.</param>
    /// <param name="debuggingModes">The units of the text that are in WITH DEBUGGING MODE.</param>
    public ConformanceWalk(EditionInfo edition, IDiagnosticSink sink, ReservedWordSet reservedWords, CobolWordsMap cobolWords,
        ClientWrittenTokens clientWritten, DebuggingModeUnits debuggingModes) : base(sink)
    {
        Edition = edition;
        var words = new RemainingConstructGate(this, reservedWords, cobolWords, clientWritten);
        Gates =
        [
            new IdentificationConstructGate(this), new EnvironmentConstructGate(this, cobolWords),
            new DataConstructGate(this), new ProcedureConstructGate(this, words, debuggingModes),
            new ControlFlowConstructGate(this), new IoConstructGate(this), new ExpressionConstructGate(this),
            new OoConstructGate(this), new ReportWriterConstructGate(this), new ScreenConstructGate(this),
            new CommunicationConstructGate(this), new ValidationConstructGate(this), words,
        ];
        foreach (var gate in Gates) gate.Register(_checks);
    }

    /// <summary>The targeted edition.</summary>
    public EditionInfo Edition { get; }

    /// <summary>The gates of this walk, one per grammar fragment that defines a gated construct.</summary>
    internal IReadOnlyList<ConstructGate> Gates { get; }

    /// <summary>Ask the node's gate, then visit the children the gate leaves to the walk. Every <c>VisitXxx</c> of the generated visitor
    /// comes here, so no rule needs an override.</summary>
    public override object? VisitChildren(IRuleNode node) =>
        _checks.Check((ParserRuleContext)node) == Descent.Children ? base.VisitChildren(node) : null;

    /// <summary>Report <paramref name="constructId"/> at the node being visited when the edition does not have it
    /// (<see cref="ConstructRegistry.Check"/>), once among the format phrases of one statement or entry.</summary>
    public void Check(string constructId, string where)
    {
        if (PhraseOwnerOf(Current) is { } owner && !_refused.Add((owner, constructId))) return;
        ConstructRegistry.Check(Edition, Sink, constructId, where);
    }

    /// <summary>The statement or entry whose format phrase <paramref name="node"/> is, or null. A format phrase is a node of a
    /// <c>…Phrase</c> or <c>…Clause</c> grammar rule that is one of the statement's or entry's own phrases: between it and the
    /// nearest <c>…Statement</c> or <c>…Entry</c> rule node above it there is at most one node with more than one child (the
    /// phrase list, as an entry's <c>dataDescriptionBody</c>; a single-child node is an alternatives wrapper such as
    /// <c>dataDescriptionClause</c>). A phrase nested inside an operand, an expression or another phrase is not one.</summary>
    private static RuleContext? PhraseOwnerOf(RuleContext? node)
    {
        if (node is null) return null;
        string rule = node.GetType().Name;
        if (!rule.EndsWith("PhraseContext", StringComparison.Ordinal) && !rule.EndsWith("ClauseContext", StringComparison.Ordinal)) return null;
        bool list = false;
        for (var n = node.Parent; n is not null; n = n.Parent)
        {
            string name = n.GetType().Name;
            if (name.EndsWith("StatementContext", StringComparison.Ordinal) || name.EndsWith("EntryContext", StringComparison.Ordinal))
                return n;
            if (n.ChildCount > 1)
            {
                if (list) return null;
                list = true;
            }
        }
        return null;
    }
}
