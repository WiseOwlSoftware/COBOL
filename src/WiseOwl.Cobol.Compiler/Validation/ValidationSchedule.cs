// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.Passes;
using WiseOwl.Cobol.Frontend.Preprocessor;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Validation;

/// <summary>
/// THE VALIDATION SCHEDULE, in its two phases (docs/rearchitecture/DESIGN-architecture-review.md §8.1 layer 10 and DESIGN-architecture-review §8.3's
/// <c>CompilationGroupBinder</c> row). <see cref="Screen"/> is the pre-bind phase: the seven syntax screens that read only the raw parse tree, the edition, the directive sites and the logical
/// conversion's record of each line, run in
/// one fixed order before the group is bound. They run first because a malformed structure (a level-number outside its section's set,
/// a zero integer-n, a conditional statement as an imperative operand) would otherwise reach the binder and fail there, preempting
/// the screen's diagnostic; no <c>BoundCompilation</c> exists yet, so they are a phase of their own. <see cref="Run"/> is
/// the post-bind phase, after the group tail whose last pass is <see cref="EditionGate"/>.
/// </summary>
public static class ValidationSchedule
{
    /// <summary>Run the pre-bind syntax screens over <paramref name="tree"/>, reporting into <paramref name="edition"/> in the order
    /// the screens are written below; <paramref name="directiveSites"/> are the front end's directive sites
    /// (<see cref="DirectiveResults.DirectiveSites"/>). <paramref name="whenNames"/> takes part in the walk and reports nothing: it gathers what the binder asks
    /// before it binds, so that no walk of its own is made for it.</summary>
    internal static void Screen(CobolParserCore.CompilationUnitContext tree, EditionContext edition, IReadOnlyList<DirectiveSite> directiveSites, WhenPhraseNames whenNames)
    {
        // The LEVEL-NUMBER screen (ISO §2023:13.18.33.3) — run FIRST, before any binding. It is a pure SYNTAX rule
        // (a token plus the entry's section ancestry) and needs nothing the binder produces, while a level-number
        // outside its section's permitted set makes the storage tree it heads meaningless: `78 K VALUE 5.` would
        // bind as a memberless group nested under the preceding entry and survive to a RUN-time abort. Screening
        // first means the user sees the level-number error instead of that cascade, and no bind-time failure on the
        // malformed structure can preempt it. The post-bind passes run after binding only because they consume the bound
        // model; this one has no such reason to wait.
        // ⛔ ONE FUSED WALK for the four raw-tree screens (LevelNumberPass, AreaPlacementPass, IntegerOperandPass, ProcedureFormatPass):
        // they are independent of one another and of the binder, so the tree is walked once, each screen reporting into a
        // lane of its own, and the lanes are replayed below in the order the four separate walks reported in (FusedRuleWalk).
        var level = LevelNumberPass.For(edition);
        var area = AreaPlacementPass.For(edition);
        var integer = IntegerOperandPass.For(edition);
        var procedureFormat = ProcedureFormatPass.For(edition);
        var preBind = FusedRuleWalk.Run(edition, [tree],
            area is null ? [level, integer, procedureFormat, whenNames] : [level, area, integer, procedureFormat, whenNames]);
        int lane = 0;
        edition.Replay(preBind[lane++]);   // LevelNumberPass
        // COBOL-85's areas A and B: where each token begins its fixed-form line, against the item it
        // heads. Pre-bind for the level-number screen's reason — a pure syntax rule over the raw tree — and silent from
        // COBOL-2002 on, which has no areas (ISO §2023:6.3.1).
        if (area is not null) edition.Replay(preBind[lane++]);   // AreaPlacementPass
        // ISO §2023:5.5 SR1 — every integer-n is NONZERO unless an associated rule says otherwise. Pre-bind
        // for the level-number screen's reason: a pure syntax rule over the raw tree, and a zero OCCURS bound left to
        // the binder would reach Roslyn as CS0029 in generated C#.
        edition.Replay(preBind[lane++]);   // IntegerOperandPass
        // The procedure division's general-format screens the superset grammar leaves to a named refusal:
        // a conditional statement as an imperative-statement operand (§2023:14.5.1) and a body mixing
        // §2023:14.2.1 Format 1 and Format 2 (§2023:14.4.1). Pre-bind for the same reason: pure syntax over the raw tree.
        edition.Replay(preBind[lane++]);   // ProcedureFormatPass
        // ISO §2023:10.7.3 — every end marker against the definition it ends, and SR1's presence rule.
        // Pre-bind for the same reason: a pure syntax rule over the raw tree, asked once of EVERY definition the
        // source states (parameterized skeletons included) before the OO table renames anything.
        EndMarkerPass.Run(tree, edition);
        // §1985:IV.7.2.4 p1 — COBOL-85 places a comment line after the IDENTIFICATION DIVISION header; one written before it is an
        // accepted nonstandard extension, named under --flag-extensions. Pre-bind for the same reason: it needs the tree and the
        // logical conversion's record of each line, nothing the binder produces.
        CommentLinePlacementPass.Run(tree, edition);
        // WHERE a directive may be written, for the placement rules that need the parse tree:
        // PUSH ALL / POP ALL (§2023:7.3.22.3 SR3, §2023:7.3.20.3 SR3), FLAG-02 / FLAG-14 (§2023:7.3.14.3 SR1,
        // §2023:7.3.15.3 SR1) between clauses and statements; LEAP-SECOND / PROPAGATE outside every compilation unit
        // (§2023:7.3.17.3 SR1, §2023:7.3.21.3 SR1); a PUSH/POP naming one inherits its rule (§2023:7.3.20.3 SR2, §2023:7.3.22.3 SR2). Each
        // rule is data on the directive's the construct catalogue row; a pure position rule over the tree and the directive
        // sites, with no tree walk unless the source has a site the pass judges.
        DirectivePlacementPass.Run(tree, directiveSites, edition);
    }
    /// <summary>The EDITION GATE as the terminal pass of the group tail (<c>CompilationGroupBinder.GroupTail</c>): the two-arm
    /// <see cref="VersionConformancePass"/>. The parse-tree arm fires every syntactic introduction, removal and phrase gate on RECOGNITION; the
    /// bound-tree arm fires the genuinely semantic gates. It reports through the session's edition sink, so the bind's result carries every
    /// edition diagnostic for both a full compile and a <c>CheckOnly</c> verdict.</summary>
    internal static GroupBindPass EditionGate { get; } = new("VersionConformancePass", PassPhase.StorageComputed, PassPhase.EditionConformanceChecked,
        PassFacility.Always, static group => VersionConformancePass.Run(group, group.Session.Edition.Edition, group.Session.Edition));

    /// <summary>Run the post-bind passes over <paramref name="group"/>, once the group tail has run, in the order they are written below;
    /// <paramref name="flagEvents"/> are the front end's <c>&gt;&gt;FLAG</c> events (<see cref="DirectiveResults.FlagEvents"/>).</summary>
    internal static void Run(GroupBindContext group, DirectiveTimeline<FlagEvent> flagEvents)
    {
        var edition = group.Session.Edition;
        // The migration-flagging pass (ISO §2023:7.3.14 FLAG-02 / §2023:7.3.15 FLAG-14) — a SIBLING to the terminal
        // VersionConformancePass, run right after it: it is an orthogonal axis (directive-state-driven, always a
        // Warning, fires regardless of --std), so it is NOT a pass of the group tail. A no-op (no parse-tree walk)
        // when the source carries no >>FLAG directive — the zero-overhead invariant.
        FlagConformancePass.Run(group, FlagState.Build(flagEvents), edition);

        // The expression-formation pass (ISO §2023:8.8.1.2 Table 3 / §2023:8.8.2 Table 4) — a THIRD sibling on the same
        // "orthogonal axis ⇒ separate pass" precedent. It is not edition gating (the tables have no introducedIn:
        // an invalid symbol pair is invalid in 1985, 2002, 2014 and 2023 alike) and not directive-state flagging,
        // so neither existing pass's charter covers it. It walks the RAW parse tree once, never once per binding
        // site; the rule itself is the shared frontend ArithmeticFormationRules, which the compile-time
        // expression evaluator invokes on its own trees.
        // ⛔ ONE FUSED WALK of every text for the two post-bind raw-tree screens (this one and ClosedFormatPass),
        // each reporting into a lane of its own: the screens between them (the literal and word-character token screens)
        // keep their positions, and each lane is replayed at its screen's original place below.
        var formation = ExpressionFormationPass.For(edition);
        var closedScreen = ClosedFormatPass.For(edition);
        var postBind = FusedRuleWalk.Run(edition, group.Texts, [formation, closedScreen]);
        edition.Replay(postBind[0]);   // ExpressionFormationPass

        // The literal-syntax pass (ISO §2023:8.3.3.2.3 SR1/SR6, §2023:8.3.3.4.3 SR1, §2023:8.3.3.5.3 SR1/SR5) — a sibling on the
        // same footing: the length and hexadecimal-grouping rules are properties of the literal TOKEN, whatever
        // position it is written in, so they are asked once per token of the raw tree rather than once per
        // consuming funnel (which is how VALUE / CONSTANT / ALL / concatenation-operand literals escaped them).
        // Over every text the group compiles (GroupBindContext.Texts), the text of an expansion of a skeleton read from the
        // repository too, whose tokens name their DiagnosticRegion so a report is attributed as the group's other screens attribute it.
        foreach (var text in group.Texts)
            LiteralScreen.Run(text, edition.Edition, edition, gateFormats: true, edition.ClientWritten);

        // The word-character screen (ISO §2023:8.3.2.1, §2023:8.1.3.2 GR4, Annex B.3) — the character half of the COBOL-word rule is a
        // property of the word TOKEN, whatever position it is written in, so it is asked once per word of the tree rather
        // than once per name slot. A compilation whose frontend reported ANY error (a failed parse, or a parse beside a
        // separator, PICTURE or preprocessor error) never reaches the binder and was screened by the frontend over the
        // lexer's whole stream (the same body), so this is the clean frontend's half. Each text of the group is screened as
        // a compilation of its own, so the once-per-word rule is per text (a word an expansion's text raises is not hidden by the same word in
        // another text), the expansion of a skeleton read from the repository included.
        foreach (var text in group.Texts)
            WordCharacterScreen.RunOnTree(text, edition.Edition, edition, edition.ClientWritten);

        // The closed-general-format pass (ISO §2023:4.2.2) — a THIRD sibling on the same footing, and the one that
        // ends the grammar's last total sink. `genericClause : IDENTIFIER (IDENTIFIER|literal)*` was reached from
        // six sites spanning eight closed general formats and swallowed any word run the format did not define,
        // at every edition and every strictness; it now spells the error production at every site (`unrecognizedClause`,
        // or `unrecognizedDataClause` in the data division) and this pass
        // refuses each instance by name, naming the format and its § from ClosedFormats.ByContext (COBOL1941
        // for §2023:13.16.2, 1970 for the clause-list formats, 1971 for the paragraph-list ones). Runs at EVERY
        // edition: there is no edition below which the sink cannot fire.
        edition.Replay(postBind[^1]);   // ClosedFormatPass
    }
}
