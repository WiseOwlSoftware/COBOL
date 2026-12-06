// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding;              // EditionContext
using WiseOwl.Cobol.Compiler.Binding.Passes;       // GroupBindContext
using WiseOwl.Cobol.Editions;             // ConstructRegistry, Constructs — the facility's introducing edition
using WiseOwl.Cobol.Editions.Diagnostics; // DiagnosticCatalog
using WiseOwl.Cobol.Frontend.Parsing;   // CobolParserCore
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Compiler.Validation;

/// <summary>
/// THE ONE PLACE A DECLINED ANNEX-A.4 OPTIONAL ELEMENT IS REFUSED BY NAME (COBOL1708) — a
/// sibling to <see cref="VersionConformancePass"/> and <see cref="FlagConformancePass"/>, run right after them
/// from <c>BinderDriver</c>.
///
/// <para>WHY A SEPARATE PASS AND NOT AN ARM OF THE VERSION PASS. Edition gating answers "does this construct
/// exist in the edition you targeted"; this answers "does this implementation claim support for this optional
/// module". They are orthogonal — an A.4 decline fires at EVERY edition the element exists in, never depends on
/// <c>--std</c> beyond that, and its severity comes from the strict/permissive seam rather than from
/// <see cref="Editions.ConstructAvailability"/>. Folding it into <c>VersionConformancePass</c> would give that
/// pass two answers to two different questions, which is the shape
/// <c>docs/rearchitecture/DESIGN-version-conformance-pipeline.md</c> exists to prevent (its ParseArm reports
/// through <c>ConstructRegistry.Check</c> and nothing else).</para>
///
/// <para>WHY A PARSE-TREE WALK AND NOT A BINDER HOOK. A declined clause has no bound node — that is what
/// declining it means — so there is no binder arm to hang it on, and the binder's own entry paths would drop it
/// silently in exactly the places it matters most: <c>DataBinder.BindEntry</c> returns early for levels 66 and
/// 88, and <c>BindCondition</c> returns early for an UNNAMED level-88, which is precisely the §2023:13.16.2 Format-4
/// validation entry (<c>88 [condition-name-2] value-clause .</c>). A walk over the parse tree sees the written
/// syntax whether or not anything binds it.</para>
///
/// <para>⛔ ADDING A DECLINED CONSTRUCT: add its rule to <c>Grammar/Core/CobolDeclined.g4</c> and, if it is an
/// ENTRY POINT there (a rule no other rule in that file references), an <c>OnXxx</c> handler registered here.
/// <c>DeclinedFacilityDriftTests</c> derives that obligation FROM the grammar file, so a new entry-point rule
/// with no handler fails the build rather than parsing into silence — the failure mode a hand-maintained list
/// would have re-created. Alternatives added UNDER <c>validationClause</c> need no code at all: the message
/// names the clause from its own leading keywords.</para>
///
/// <para>UNDER <c>--permissive</c> these downgrade to warnings through the ONE declined-element seam
/// (<c>EditionContext.Declined</c>, whose <c>DiagnosticDescriptor.PermissiveInert</c> fact says so) —
/// the same seam every
/// removed construct uses, and the program compiles with the declined element simply ABSENT: a level-88 whose
/// only content was the format-5 VALID phrase keeps its ordinary format-3 reading, an unnamed format-4 entry
/// contributes nothing. That is the migration mode's documented bargain, not a silent wrong answer: the warning
/// names the facility at every site.</para>
/// </summary>
internal sealed class DeclinedFacilityPass(EditionContext edition) : IRuleWalkParticipant
{
    private readonly EditionContext _edition = edition;

    /// <summary>Words that lead a clause but carry no identity — §2023:5.2.3 optional words, not underlined in the
    /// printed general formats. Dropped when composing the clause's name from its own leading keywords, so
    /// <c>DEFAULT IS "AB"</c> is reported as the DEFAULT clause rather than the "DEFAULT IS" clause.</summary>
    private static readonly HashSet<string> Connectives =
        new(CobolNames.Comparer) { "IS", "ARE" };

    /// <summary>The screen for the fused post-bind walk of every text of the group (an expansion's text read from the repository too, kb/Work
    /// PB4483, PB6816), or null below COBOL-2002.</summary>
    public static DeclinedFacilityPass? For(EditionContext edition)
    {
        // Below COBOL-2002 the facility does not exist, so there is nothing to decline. Its syntax still parses there
        // (the union grammar, kb/Work PB5007) and VersionConformancePass's parse arms (VisitValidationClause,
        // VisitValidateValidPhrase) refuse it with COBOL0900 naming COBOL-2002; telling a COBOL-85 program that this
        // implementation declines an optional element of an edition it does not target would be a second, wrong
        // answer to the same clause. The edge is the registry row's, so the gate and this skip cannot disagree.
        return ConstructRegistry.IsAvailable(edition.Edition, Constructs.ValidationClauses2002) ? new DeclinedFacilityPass(edition) : null;
    }

    /// <summary>The handlers of the fused post-bind walk. The PROCEDURE DIVISION handler prunes: every declined construct this pass refuses is a DATA
    /// DIVISION clause, so the procedure body — much the largest part of a real compilation unit — cannot contain
    /// one. The VALIDATE STATEMENT (§2023:14.9.50; kb/Work PB5577) and MCS SEND/RECEIVE (kb/Work PB4700) are implemented and bind to nodes
    /// of their own (<c>ValidateBinder</c>, <c>MessagingBinder</c>), so no statement is declined.
    /// <para>⚠ VERIFIED AGAINST THE GRAMMAR, not assumed, because the skip would be a SILENT hole if any data
    /// division hung below a procedure division. It does not: <c>nestedProgram*</c> is a SIBLING of
    /// <c>procedureDivision</c> in <c>programUnit</c>, not a child; a METHOD's <c>dataDivision?</c> is a
    /// sibling of its <c>procedureDivision?</c> inside <c>methodDefinition</c>; and the FACTORY / OBJECT
    /// paragraphs spell their method list with the LITERAL tokens <c>PROCEDURE DIVISION DOT
    /// methodDefinition*</c> rather than the <c>procedureDivision</c> rule, so this handler never fires
    /// there. <c>conformance:wiseowl/cases/8.4.3.8-SELF-and-SUPER/oo-multi-base-super</c> and the OO corpus exercise the method path.</para></summary>
    public void Register(FusedRuleWalk.RuleSetBuilder rules)
    {
        rules.On<CobolParserCore.ProcedureDivisionContext>(_ => false);
        rules.On<CobolParserCore.ValidationClauseContext>(OnValidationClause);
        rules.On<CobolParserCore.ValidateValidPhraseContext>(OnValidateValidPhrase);
    }

    /// <summary>The rule contexts this pass REFUSES WHOLE — exactly the entry-point rules of
    /// <c>Grammar/Core/CobolDeclined.g4</c>, each with its <c>OnXxx</c> handler below.
    /// <c>DeclinedFacilityDriftTests.TheDeclinedRoots_AreTheGrammarsEntryPoints</c> derives the same set from the
    /// grammar file, so a new declined construct cannot join the grammar without joining this set.</summary>
    internal static readonly IReadOnlySet<Type> DeclinedConstructRoots = new HashSet<Type>
    {
        typeof(CobolParserCore.ValidationClauseContext),
        typeof(CobolParserCore.ValidateValidPhraseContext),
    };

    /// <summary>True when <paramref name="node"/> IS a construct refused whole: its context type is one of
    /// <see cref="DeclinedConstructRoots"/> and it is not a validation clause whose stage is built (<see cref="IsBuilt"/>).
    /// ⛔ THE ONE ANSWER to "is this syntax a construct refused whole?", for any other pass that must not diagnose inside
    /// one. The §2023:8.9 funnel's walk (<c>VersionConformancePass.ParseArm.VisitChildren</c>; kb/Work PB764, PB6819) asks it
    /// of each node it would descend into and does not enter one, so no word inside reaches the funnel; a caller handed a
    /// word from outside a walk asks <see cref="EnclosingDeclinedConstruct"/>. There is no syntax of OURS inside a declined
    /// A.4 construct to diagnose: §2023:4.2.7 makes the element one an implementation "may, but need not, implement", and
    /// A.4.1 admits its syntax "only when support … is claimed" — so one diagnostic per declined construct (the handler
    /// below, which does not descend) is the whole posture. The §2023:13.18.62.2 ON group's FORMAT / CONTENT / RELATION
    /// were the sharpest case: the funnel printed "'FORMAT' is a reserved word … cannot be used as a user-defined word"
    /// beside COBOL1708, a false statement next to the true one.
    /// <para>⛔ NOT §2023:4.2.6: that clause's "not required to diagnose syntax errors within this unsupported syntax"
    /// is written of Annex A.3 PROCESSOR-DEPENDENT elements, and these rules are Annex A.4 optional ones (kb/Work
    /// PB709).</para></summary>
    internal static bool IsDeclined(Antlr4.Runtime.Tree.IParseTree node) =>
        DeclinedConstructRoots.Contains(node.GetType()) && !(node is CobolParserCore.ValidationClauseContext v && IsBuilt(v));

    /// <summary>The declined construct enclosing <paramref name="node"/>, or null: <see cref="IsDeclined"/> asked of each
    /// ancestor, for a caller handed a node from outside a walk (<c>FormatWordDriftTests</c>). A walk asks
    /// <see cref="IsDeclined"/> of the node it would enter instead.</summary>
    internal static Antlr4.Runtime.RuleContext? EnclosingDeclinedConstruct(Antlr4.Runtime.RuleContext node)
    {
        for (var a = node.Parent; a is not null; a = a.Parent)
            if (IsDeclined(a)) return a;
        return null;
    }

    /// <summary>True for a clause of the validation group whose stage is BUILT, so it is this implementation's syntax and is neither
    /// declined nor exempt from the passes that diagnose syntax: DEFAULT (§2002:13.16.16) and DESTINATION (§2002:13.16.17), stage two of
    /// docs/rearchitecture/DESIGN-validate-facility.md (kb/Work PB5577), bound by <c>ValidateBinder</c>. The other alternatives stay declined
    /// until their stages land.</summary>
    internal static bool IsBuilt(CobolParserCore.ValidationClauseContext ctx) =>
        ctx.validateDefaultClause() is not null || ctx.validateDestinationClause() is not null;

    /// <summary>The §2023:13.16.2 "validation-clauses" group of the DECLINED A.4.14 VALIDATE facility: CLASS
    /// (§2023:13.18.11), DEFAULT (§2023:13.18.17), DESTINATION (§2023:13.18.18), INVALID (§2023:13.18.31), PRESENT WHEN format 2
    /// (§2023:13.18.41), VARYING's validation leg (§2023:13.18.64) and VALIDATE-STATUS / VAL-STATUS (§2023:13.18.62).
    /// <para>⚠ CLASS is the one the annex does not list. It joins the group by owner decision (kb/Work PB375,
    /// 2026-09-02) on §2023:13.16.2's own ground — the printed Format-1 validation-clauses block opens with
    /// <c>[ class-clause ]</c> and maps it to "13.18.11, CLASS clause" — and because §2023:13.18.11.1 gives the
    /// clause no content outside the module. It needed no arm here, which is the derived namer working.</para>
    /// <para>⚠ PRESENT WHEN and VARYING are SHARED with report writer, which IS supported (Annex A.4.11 items 14
    /// and 20; <c>docs/CONFORMANCE.md</c> §5 records report writer as Partial with both implemented). The two
    /// legs are told apart by WHERE the clause is written, not by how — so the report-writer forms have their
    /// own grammar rules (<c>reportPresentWhenClause</c> / <c>reportVaryingClause</c>) and never reach here.
    /// A change that made this arm reachable from a report group description entry would silently decline a
    /// claimed facility; <c>conformance:cases/_unassigned/declined_rw_present_varying_control</c> is the witness that it has
    /// not.</para></summary>
    private bool OnValidationClause(CobolParserCore.ValidationClauseContext ctx)
    {
        if (IsBuilt(ctx)) return false;   // DEFAULT and DESTINATION bind (ValidateBinder; kb/Work PB5577)
        _edition.Declined(DiagnosticCatalog.ValidateDataDivisionClauseUnsupported,
            $"the {ClauseName(ctx)} clause of the §2023:13.16.2 validation-clauses group");
        return false;   // nothing below a declined A.4 clause is diagnosed (§2023:4.2.7 / A.4.1: the element's
                       // syntax is not this implementation's) — one diagnostic per clause
    }

    /// <summary>The §2023:13.18.63.2 Format-5 content-validation entry's own tail — <c>[IS|ARE] {INVALID|VALID}
    /// [WHEN condition-1]</c> — which is what turns an ordinary level-88 VALUE list into the A.4.14 item-7
    /// construct. Its own rule rather than a <c>validationClause</c> alternative because it is a PHRASE of the
    /// VALUE clause, whose formats 1–4 are fully supported: only this tail is declined.</summary>
    private bool OnValidateValidPhrase(CobolParserCore.ValidateValidPhraseContext ctx)
    {
        _edition.Declined(DiagnosticCatalog.ValidateDataDivisionClauseUnsupported,
            "the VALUE clause's content-validation entry (ISO §2023:13.18.63 format 5 — the "
            + $"'{(ctx.VALID() is not null ? "VALID" : "INVALID")}' phrase; §2023:13.16.2 format 4, Annex A.4.14 "
            + "item 7); the ordinary condition-name VALUE formats 1, 3 and 4 are unaffected");
        return false;
    }

    /// <summary>Name the clause from its OWN leading keywords — the terminals before the first sub-rule, minus
    /// the §2023:5.2.3 optional connectives. Derived rather than switched so a new alternative added to
    /// <c>validationClause</c> is named correctly with no code change here (CLAUDE.md rule 5: prefer the shape
    /// that makes the next case automatic). Yields CLASS · DEFAULT · DESTINATION · INVALID WHEN · PRESENT WHEN ·
    /// VARYING · VALIDATE-STATUS · VAL-STATUS.
    /// <para>⛔ THE GRAMMAR CONTRACT THIS RESTS ON, stated because it is invisible from here and was first
    /// tested by the CLASS clause: an alternative of <c>validationClause</c> must put its OPERANDS in a
    /// sub-rule, never inline as terminals. Every alternative before CLASS took operands that were already
    /// sub-rules (<c>literal</c>, <c>dataReference</c>, <c>condition</c>), so the contract had never been
    /// exercised; CLASS's operands are the reserved words NUMERIC / ALPHABETIC / ALPHABETIC-LOWER /
    /// ALPHABETIC-UPPER, and inlining them would have produced "the CLASS NUMERIC clause" — a diagnostic that
    /// renames the clause after whatever the user wrote. <c>validateClassOperand</c> exists for that reason and
    /// <c>DeclinedFacilityTests.ClassClause_IsNamedByItsClauseWord_NotByItsOperand</c> makes the contract
    /// fail loudly rather than silently.</para></summary>
    internal static string ClauseName(CobolParserCore.ValidationClauseContext ctx)
    {
        var words = new List<string>();
        // The single child is the matched alternative's own context; its leading terminals are the keywords.
        var alt = ctx.GetChild(0);
        for (int i = 0; i < alt.ChildCount; i++)
        {
            if (alt.GetChild(i) is not Antlr4.Runtime.Tree.ITerminalNode t) break;
            string w = t.GetText().ToUpperInvariant();
            if (!Connectives.Contains(w)) words.Add(w);
        }
        return words.Count > 0 ? string.Join(' ', words) : alt.GetText().ToUpperInvariant();
    }
}
