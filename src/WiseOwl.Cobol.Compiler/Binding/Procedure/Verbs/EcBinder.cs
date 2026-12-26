// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Runtime.Exceptions;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

using Core = CobolParserCore;

/// <summary>
/// The EC exception-condition binder (P7 Step 10r; ISO/IEC 1989:2023 §2023:14.6.13;
/// CONDITIONS_EXCEPTIONS_DESIGN D9–D12): configures the unit's EC bind state (its TurnState, directive sites and
/// PROGRAM-ID) and binds RESUME (§2023:14.9.33) and SET LAST EXCEPTION TO OFF (§2023:14.9.39 F13). State lives on
/// <see cref="BinderContext.EcState"/> (shared with the Declaratives half) and the bind cursor on
/// <see cref="BinderContext.BindCursor"/>. The rest of the EC binding is five types beside it
/// (DESIGN-architecture-review §8.3): <see cref="EcNameSetBinder"/> (the per-statement TurnState fold,
/// deep-dive D10, over the names <see cref="StatementRaiseDeclarations"/> declares), <see cref="RaisingBinder"/>
/// (RAISE and the GOBACK / EXIT RAISING phrase), <see cref="ExceptionPerformBinder"/> (the Format-3 PERFORM) and
/// <see cref="OmittedArgumentBinder"/> (the *-ARG-OMITTED rule's bind half).
/// </summary>
internal sealed class EcBinder(BinderContext ctx)
{
    /// <summary>Configure the EC bind context (called per bound unit — <see cref="CompilationGroupBinder"/> for program
    /// units, the OO bind half for class rosters):
    /// the compilation group's checking, its position-ruled directive sites (§2023:7.3.25.3 SR5 and its PUSH/POP
    /// siblings) and this unit's PROGRAM-ID name (the §2023:15.30.3 RV2 location element).</summary>
    public void ConfigureEc(GroupChecking checking, IReadOnlyList<Frontend.Preprocessor.DirectiveSite> sites,
        string programName)
    {
        ctx.EcState.Group = checking;
        ctx.EcState.Turn = checking.Directives;
        ctx.EcState.DirectiveSites = sites;
        ctx.EcState.ProgramName = programName;
    }

    /// <summary>Record a FUNCTION EXCEPTION-* binding (sets the group EC gate so the generated source carries
    /// the runtime using; called from the intrinsic bind when the catalog row is an Ec* runtime method).</summary>
    public void EcNoteFunction() => ctx.EcState.Functions = true;

    // ── RESUME (§2023:14.9.33) ────────────────────────────────────────────────────────────────────────────────────

    public BoundStatement BindResume(Core.ResumeStatementContext r)
    {
        // resume-statement-2002: the pass owns the edition gate (Exec Step E).
        // SR1 — RESUME may appear in a declarative OR a WHEN phrase of an exception-checking PERFORM (§2023:14.9.33.3
        // SR1). In a WHEN phrase it shall specify NEXT STATEMENT (XS-RESUME-OPERAND, COBOL1610) — the
        // ResumeSignal(targetPc) pc-jump path is bound ONLY for a declarative RESUME AT procedure-name.
        // ⛔ BOTH POSITIONS COME FROM THE ONE BIND-POSITION PROBE: `ctx.Enclosing` answers
        // "am I in a WHEN phrase?" and "which declarative am I in?" for EVERY placement rule, so RESUME's rule
        // and the EXIT / GOBACK rules that state the same two positions cannot drift apart — which they had,
        // RESUME being the only one of the family that asked at all.
        var where = ctx.Enclosing;
        // SR2 — not in a GLOBAL-phrase declarative — IS ASKED FIRST, the order
        // PlacementRules.RefusedInGlobalDeclarative gives GOBACK and EXIT. SR2 is a flat prohibition ("shall not be
        // specified in a declarative procedure for which the GLOBAL phrase is specified"): it has no exception for a
        // statement nested in a WHEN phrase inside that declarative, so the WHEN-phrase arm below must never be
        // reached for one. (A RESUME EXECUTED within a global declarative's dynamic scope is CONTINUE, GR1 —
        // EcEmitter.EmitResume; this is the STATIC case, which rejects.)
        if (where.Declarative is { Global: true })
        {
            return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.ResumeInGlobalDeclarative, "RESUME shall not be specified in a declarative procedure whose "
                + "USE statement carries the GLOBAL phrase (ISO §2023:14.9.33.3 SR2)");
        }
        if (where.InPerformWhen)
        {
            ctx.EcState.Resume = true;
            if (r.NEXT() is not null) return new BoundResume(DispatchResult.ResumeNext);
            return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.ResumeInWhenNotNextStatement, "RESUME in a WHEN phrase of an exception-checking PERFORM shall "
                + "specify NEXT STATEMENT (ISO §2023:14.9.33.3 SR1)");
        }
        if (where.Declarative is null)
        {
            // XS-RESUME-PLACEMENT (§2023:14.9.28.3): a RESUME in imperative-statement-1 or FINALLY of an F3 PERFORM
            // (neither a declarative nor a WHEN phrase) lands here too — the same "declarative or WHEN only" rule.
            // Only COBOL-2023 has the exception-checking PERFORM, so only its sentence names the WHEN phrase (§2023:14.9.33.3 SR1;
            // §2002:14.8.31.2 SR1 and §2014:14.9.31.2 SR1 say "only in a declarative").
            return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.ResumeOutsideDeclarativeOrWhen, "RESUME may be specified only in "
                + ctx.Edition.Edition.CiteFrom2002("a declarative (ISO §2002:14.8.31.2 SR1)",
                    "a declarative or a WHEN phrase of an exception-checking PERFORM (ISO §2023:14.9.33.3 SR1)",
                    y2014: "a declarative (ISO §2014:14.9.31.2 SR1)"));
        }
        ctx.EcState.Resume = true;
        if (r.NEXT() is not null) return new BoundResume(DispatchResult.ResumeNext);

        // SR3 — procedure-name-1 shall be in the NONdeclarative portion.
        var pn = r.procedureName()!;
        // An unresolvable procedure-name is the ONE operand resolution's verdict, reported at COMPILE time
        // — never a BoundUnsupported claiming WiseOwl COBOL has not implemented RESUME.
        using var atProcedure = ctx.Edition.At(pn);
        if (ctx.Table.ResolveProcedureOperand(pn, "RESUME AT", kind: ProcedureReferenceKind.Resume) is not { } target)
            return BoundRejected.Reported(ctx.Edition);
        // ⛔ THE RESOLUTION CARRIES THE SECTION, SO THE RULE ASKS THE RULE'S OWN QUESTION.
        // §2023:14.9.33.3 SR3 is written about the PORTION a procedure is in, which is a property of its SECTION
        // (§2023:14.3: the declaratives portion consists of sections), so the resolution hands over the section; pc
        // arithmetic such as `target.Start < ctx.Table.EntryPc` would re-derive "is this procedure declarative?" from the
        // layout choice that declarative paragraphs occupy the low pcs.
        if (target.IsDeclarative)
        {
            return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.ResumeAtDeclarativeProcedure, $"RESUME AT '{ProcedureNameShape.AsWritten(pn)}': the procedure shall be in the "
                + "nondeclarative portion of the program (ISO §2023:14.9.33.3 SR3)");
        }
        return new BoundResume(target.Range.Start);   // GR3 — as if GO TO procedure-name-1
    }

    // ── SET LAST EXCEPTION TO OFF (§2023:14.9.39 Format 13) ───────────────────────────────────────────────────────

    public BoundStatement BindSetLastException()
    {
        // set-last-exception-2002: the pass owns the edition gate (Exec Step E).
        ctx.EcState.Functions = true;   // touches the runtime last-exception register — the group EC gate
        return new BoundSetLastException();
    }
}
