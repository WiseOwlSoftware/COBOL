// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Runtime.CompilerServices;
using Antlr4.Runtime;
using Antlr4.Runtime.Tree;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>
/// ⛔ THE ONE FUSED PARSE-TREE RULE WALK (kb/Work PB6816). Every raw-tree syntax screen that is independent of the others
/// registers its handlers with <see cref="RuleSetBuilder"/> and this class walks the tree ONCE for all of them, instead of each
/// screen making a walk of its own. A walk of the generated visitor costs, per rule node, a generic-virtual <c>Accept</c>, a
/// base <c>VisitXxx</c> virtual and the diagnostic cursor's push and pop; with seven or more screens per text that was the
/// binder's largest steady cost on a large program. Here a node is dispatched ONCE through an array indexed by rule index to
/// the handlers of the screens still active in its subtree, and the cursor is positioned once per node.
///
/// <para><b>Why it lives in the binding layer</b> (DESIGN-architecture-review §8.1, docs/rearchitecture/architecture-edges.json): the
/// walk, its participant seam and its lanes are infrastructure of <see cref="EditionContext"/>, whose <see cref="EditionContext.DeferTo"/>
/// and <see cref="EditionContext.Replay"/> fill and drain the lanes. Here the binder's driver and the validation screens both depend
/// DOWN on it; in the validation layer it made the binding layer reach up for it and the lanes reach across to the diagnostics layer.
/// Not to be confused with <see cref="ParseTreeWalk"/>, the binder's node enumerator.</para>
///
/// <para><b>Behavior-neutral by construction.</b> (1) A handler returns <c>true</c> to descend and <c>false</c> to prune ITS OWN
/// screen's subtree (the old <c>base.VisitChildren</c> / <c>return null</c>); other screens still descend. (2) The screens'
/// diagnostics must come out in the order the separate walks produced them, which interleaving would break: each screen reports
/// into its OWN <see cref="DeferredDiagnostics"/> lane (<see cref="EditionContext.DeferTo"/>), and the caller replays the lanes
/// in the screens' original order (<see cref="EditionContext.Replay"/>), splicing any screen that is not fused between them.
/// (3) Handlers of one node run in registration order, a specific rule's handlers before the every-rule ones.</para>
///
/// <para><b>What is NOT fused, and why</b> (docs/DESIGN.md §0.5, the binder deep-dive): a walk that needs an earlier walk's
/// COMPLETE result, or that is not a rule walk. <c>EndMarkerPass</c> and <c>DirectivePlacementPass</c> look only at unit headers
/// or directive sites (no whole-tree walk). The edition pass's parse arm (<c>VersionConformancePass.ParseArm</c>) is the group
/// tail's and reads the bound model, <c>FlagConformancePass</c> follows it, and the two token screens (<c>LiteralScreen</c>,
/// <c>WordCharacterScreen</c>) scan tokens, not rules. <c>BinderTreeWalkCountDriftTests</c> pins the walks that remain.</para>
/// </summary>
internal static class FusedRuleWalk
{
    /// <summary>The number of fused rule walks the CURRENT THREAD has started (a compile runs on one thread): a counter for
    /// <c>BinderTreeWalkCountDriftTests</c>, never read by the compiler.</summary>
    [ThreadStatic] internal static int WalksStarted;

    /// <summary>Walk each root once for <paramref name="participants"/>; returns one lane per participant, in order, holding the
    /// diagnostics it reported (nothing has reached the edition's log yet: replay each lane in the screens' original order).</summary>
    internal static DeferredDiagnostics[] Run(EditionContext edition, IEnumerable<ParserRuleContext> roots,
        params IRuleWalkParticipant[] participants)
    {
        if (participants.Length > 64) throw new ArgumentException("at most 64 participants (one bit each)", nameof(participants));
        var lanes = new DeferredDiagnostics[participants.Length];
        var builder = new RuleSetBuilder(edition);
        for (int i = 0; i < participants.Length; i++)
        {
            lanes[i] = new DeferredDiagnostics();
            builder.Begin(i, lanes[i]);
            participants[i].Register(builder);
        }
        var walker = builder.Build();
        ulong all = participants.Length == 64 ? ulong.MaxValue : (1UL << participants.Length) - 1;
        try
        {
            foreach (var root in roots)
            {
                WalksStarted++;
                using var _ = edition.At(root);
                walker.Visit(root, all);
            }
        }
        finally { edition.DeferTo = null; }
        return lanes;
    }

    /// <summary>One rule handler, with the screen's bit and lane it belongs to.</summary>
    internal readonly record struct Entry(ulong Bit, DeferredDiagnostics Lane, Func<ParserRuleContext, bool> Fn);

    /// <summary>One terminal handler.</summary>
    internal readonly record struct TerminalEntry(ulong Bit, DeferredDiagnostics Lane, Action<ITerminalNode> Fn);

    /// <summary>The built dispatch table and the recursive walk over it.</summary>
    internal sealed class Walker(EditionContext edition, Entry[]?[] byRule, Entry[] everyRule, TerminalEntry[] terminals)
    {
        internal void Visit(ParserRuleContext node, ulong mask)
        {
            ulong childMask = mask;
            var specific = byRule[node.RuleIndex];
            if (specific is not null)
                foreach (var e in specific)
                    if ((childMask & e.Bit) != 0 && !Invoke(e, node)) childMask &= ~e.Bit;
            foreach (var e in everyRule)
                if ((childMask & e.Bit) != 0 && !Invoke(e, node)) childMask &= ~e.Bit;
            if (childMask == 0) return;
            int n = node.ChildCount;
            for (int i = 0; i < n; i++)
            {
                var child = node.GetChild(i);
                if (child is ParserRuleContext rule)
                {
                    using var _ = edition.At(rule);
                    Visit(rule, childMask);
                }
                else if (terminals.Length > 0 && child is ITerminalNode terminal)
                    foreach (var t in terminals)
                        if ((childMask & t.Bit) != 0)
                        {
                            edition.DeferTo = t.Lane;
                            t.Fn(terminal);
                            edition.DeferTo = null;
                        }
            }
        }

        private bool Invoke(in Entry e, ParserRuleContext node)
        {
            edition.DeferTo = e.Lane;
            bool descend = e.Fn(node);
            edition.DeferTo = null;
            return descend;
        }
    }

    /// <summary>What a participant sees while registering.</summary>
    internal sealed class RuleSetBuilder
    {
        private readonly EditionContext _edition;
        private readonly List<(int RuleIndex, Entry Entry)> _specific = [];
        private readonly List<Entry> _every = [];
        private readonly List<TerminalEntry> _terminals = [];
        private ulong _bit;
        private DeferredDiagnostics _lane = null!;

        internal RuleSetBuilder(EditionContext edition) => _edition = edition;

        internal void Begin(int index, DeferredDiagnostics lane) { _bit = 1UL << index; _lane = lane; }

        /// <summary>Handle every context of type <typeparamref name="TCtx"/>; return true to descend.</summary>
        public void On<TCtx>(Func<TCtx, bool> handler) where TCtx : ParserRuleContext
        {
            // The rule index is a constant of the context class: read it off an uninitialized instance, once, here.
            int rule = ((ParserRuleContext)RuntimeHelpers.GetUninitializedObject(typeof(TCtx))).RuleIndex;
            _specific.Add((rule, new Entry(_bit, _lane, ctx => ctx is not TCtx typed || handler(typed))));
        }

        /// <summary>Handle every rule node (after the node's specific handlers); return true to descend.</summary>
        public void OnEveryRule(Func<ParserRuleContext, bool> handler) => _every.Add(new Entry(_bit, _lane, handler));

        /// <summary>Handle every terminal node (token or error node) below a node this screen still descends into.</summary>
        public void OnTerminal(Action<ITerminalNode> handler) => _terminals.Add(new TerminalEntry(_bit, _lane, handler));

        internal Walker Build()
        {
            var byRule = new Entry[]?[CobolParserCore.ruleNames.Length];
            foreach (var group in _specific.GroupBy(s => s.RuleIndex))
                byRule[group.Key] = [.. group.Select(g => g.Entry)];
            return new Walker(_edition, byRule, [.. _every], [.. _terminals]);
        }
    }
}

/// <summary>A screen that takes part in the fused walk: it registers its handlers and reports through the edition as ever (the
/// walk redirects the report into the screen's lane).</summary>
internal interface IRuleWalkParticipant
{
    void Register(FusedRuleWalk.RuleSetBuilder rules);
}

/// <summary>The diagnostics one screen reported during a fused walk, held back until the caller replays them in order.</summary>
internal sealed class DeferredDiagnostics
{
    internal readonly List<(WiseOwl.Cobol.Frontend.Diagnostics.Diagnostic Record, bool IsError, WiseOwl.Cobol.Editions.DiagnosticCursor Cursor)> Entries = [];
}
