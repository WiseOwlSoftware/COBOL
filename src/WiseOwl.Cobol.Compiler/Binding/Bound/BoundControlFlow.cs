// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding.Bound;

/// <summary>The STOP RUN / GOBACK termination status phrase (ISO §2023:14.9.42 / §2023:14.9.18.2 — COBOL-2002 on STOP,
/// COBOL-2023 on GOBACK): <c>WITH {ERROR | NORMAL} STATUS [value]</c>. <paramref name="Error"/> selects the OS
/// error-vs-normal termination indication (§2023:14.9.42.4 GR2/GR3 · §2023:14.9.18.4 GR7/GR8); <paramref name="Value"/> is
/// the status VALUE passed to the operating system (§2023:14.9.42.4 GR5 · §2023:14.9.18.4 GR10), null when no <c>STATUS</c>
/// operand is given. On .NET the single observable is the process exit code (<see cref="Runtime.RunUnit.ExitStatus"/>
/// → <c>Environment.ExitCode</c>): the value wins when present, else ERROR ⇒ 1 / NORMAL ⇒ 0 (the documented
/// implementor mapping — <c>docs/CONFORMANCE.md</c> §4.2.16).</summary>
/// <remarks>⛔ <paramref name="Value"/> IS A <see cref="BoundOperand"/>, NOT A <see cref="BoundExpr"/>. §2023:14.9.42.2 writes the operand as <c>{identifier-1 | literal-1}</c> — it is NOT an
/// arithmetic-expression position — and §2023:14.9.42.3 SR2 admits "an integer data item or a data item with usage
/// display or usage national", while SR3's conditional ("If literal-1 IS numeric, it shall be an integer")
/// presupposes the non-numeric form. A <c>BoundExpr</c> carrier could hold none of that: the numeric funnel
/// rejected <c>STOP RUN WITH ERROR STATUS "ABEND"</c> and <c>STATUS &lt;PIC X item&gt;</c> alike with
/// COBOL0844, quoting §2023:8.8.1.1 — a rule that does not govern this position — at a programmer who had broken
/// nothing. The operand carrier is the shape the general format actually has.
/// <para>⚠ The widening is EMIT-NEUTRAL for every program that compiled before: for an integer literal
/// <c>Visit(BoundNumericLiteral)</c> and <c>Visit(BoundNumLiteral)</c> both reduce to
/// <c>EmitText.UnscaledLit</c>, and <c>Visit(BoundFieldOperand)</c> and <c>Visit(BoundNumRef)</c> are both
/// <c>FieldNum(Place)</c> — the same text, by construction rather than by inspection.</para></remarks>
public sealed record TerminationStatus(bool Error, BoundOperand? Value);

/// <summary><c>STOP RUN [ WITH {NORMAL|ERROR} STATUS [value] ]</c> (ISO §2023:14.9.42): terminate the run unit,
/// passing <see cref="Status"/> to the operating system as the process exit code. The edition gate
/// (StopRunStatus2002) reads the PARSE tree in the post-bind <see cref="Validation.VersionConformancePass"/>,
/// not this node.</summary>
public sealed record BoundStop(TerminationStatus? Status = null) : BoundStatement, IBoundTransfersControl;

/// <summary>STOP literal (X3.23-1985 §14 Format 2, deleted 2002; edition-gated ≥2002 by the validator): "the
/// literal is communicated to the operator" and, on resume, "execution continues with the next executable
/// statement". The greenfield realization (implementor latitude on the operator interaction): write the
/// literal to the operator channel — stderr, never the program's output stream — and continue immediately.
/// Replaces the silent bind-as-STOP-RUN mis-bind (the DEVLOG-578 latent bug; P2.6).</summary>
public sealed record BoundStopLiteral(string Text) : BoundStatement;

/// <summary><c>IF cond THEN then-stmts [ELSE else-stmts]</c>.</summary>
public sealed record BoundIf(
    BoundCondition Condition,
    IReadOnlyList<BoundStatement> Then,
    IReadOnlyList<BoundStatement> Else) : BoundStatement;

/// <summary>An inline <c>PERFORM … END-PERFORM</c> (a real loop over a bound body).</summary>
public sealed record BoundInlinePerform(BoundPerformControl Control, IReadOnlyList<BoundStatement> Body) : BoundStatement;

/// <summary>An out-of-line <c>PERFORM p [THRU q] [control]</c> — the resolved procedure <paramref name="Range"/>
/// (ISO §2023:14.9.28.4 GR4's specified set of statements), run per the <paramref name="Control"/> phrase via the G4
/// dispatcher (a recursive bounded <c>Dispatch(Range.Start, Range.End)</c>). The control phrase is carried in
/// EVERY case, the EMPTY range included: an empty specified set (a zero-paragraph section, §2023:14.4.2) still runs
/// GR13 a)'s initialization, GR9's count and GR10's tests — it just has no body and no transfer of control
/// (GR5), so the emitter emits the scaffold and never calls the dispatcher.</summary>
// SourceLine (on the transfer nodes below): the source line of the transferring statement — the X3.23-1985
// DEBUG-LINE value when the transfer reaches a debug subject (VCR Table 7 row 7.17; the causing statement, DB101A —
// PERF-ITERATION-TEST pins the PERFORM line :611-617, GO-TO-TEST the GO TO line :482-489, on every iteration). 0
// when the debug facility is inactive (never read then).
/// <para><paramref name="EntersDeclarative"/> — this PERFORM is written in the NONDECLARATIVE portion and its
/// range is a declarative procedure (§2023:14.9.49.3 SR4 admits exactly this reference). It is then the landing of
/// §2023:14.9.33.4 GR2b: "If the declarative was not executed because of an exception condition but was executed
/// instead by a PERFORM statement in the nondeclarative portion of the source element that referenced the
/// declarative procedure, the implicit CONTINUE statement immediately follows the last statement of the terminating
/// procedure referenced in that PERFORM statement" — the other arm of the ONE resume signal, whose exception arm
/// lands in <c>__RunUse</c>.</para>
public sealed record BoundOutOfLinePerform(PcRange Range, BoundPerformControl Control, int SourceLine = 0,
    bool EntersDeclarative = false) : BoundStatement;

/// <summary><c>GO TO p</c> — set the program counter to <paramref name="TargetPc"/> (ISO §2023:14.9.17 Format 1;
/// §2023:14.9.17.4 GR1 "control is transferred to procedure-name-1"). (§2023:14.9.20 — carried here and on the DEPENDING
/// node — is the INITIALIZE statement.)</summary>
public sealed record BoundGoTo(int TargetPc, int SourceLine = 0) : BoundStatement, IBoundTransfersControl;

/// <summary><c>GO TO p1 p2 … DEPENDING ON sel</c> — transfer to <c>Targets[sel-1]</c>; out-of-range falls through
/// to the next statement (ISO §2023:14.9.17 Format 2; §2023:14.9.17.4 GR2).</summary>
public sealed record BoundGoToDepending(BoundOperand Selector, IReadOnlyList<int> Targets, int SourceLine = 0) : BoundStatement;

/// <summary><c>EXIT PARAGRAPH</c> — transfer to the end of the current paragraph (fall through to the next).</summary>
public sealed record BoundExitParagraph(int SourceLine = 0) : BoundStatement, IBoundTransfersControl;

/// <summary><c>EXIT SECTION</c> (ISO §2023:14.9.14 Format 4, GR7) — transfer control to the "unnamed empty paragraph immediately
/// following the last paragraph of the current section, preceding any return mechanisms for that section": the paragraph at
/// <paramref name="EndParagraphPc"/> (<c>SectionInfo.EndParagraphPc</c>). Its completion is what a PERFORM of the section, or a SORT, MERGE
/// or USE procedure that ends with the section, returns from; the return of a PERFORM of the last NAMED paragraph comes before it.</summary>
public sealed record BoundExitSection(int EndParagraphPc, int SourceLine = 0) : BoundStatement, IBoundTransfersControl;

/// <summary><c>EXIT PERFORM [CYCLE]</c> — break (or continue, when CYCLE) the nearest inline PERFORM loop.</summary>
public sealed record BoundExitPerform(bool Cycle) : BoundStatement, IBoundTransfersControl;

/// <summary>CONTINUE AFTER arithmetic-expression-1 SECONDS (ISO §2023:14.9.9, COBOL-2023): a timed pause.
/// <paramref name="Seconds"/> is the interval; a value below zero is forced to 0 (GR1a) and, when
/// <paramref name="CheckLessThanZero"/> (EC-CONTINUE-LESS-THAN-ZERO checking was enabled at this statement),
/// sets the nonfatal EC-CONTINUE-LESS-THAN-ZERO (GR1b) before continuing; otherwise execution suspends for the
/// interval (GR1). Fractional seconds truncate (implicit COMPUTE without ROUNDED).</summary>
public sealed record BoundContinueAfter(BoundExpr Seconds, bool CheckLessThanZero) : BoundStatement;

/// <summary><c>NEXT SENTENCE</c> (ISO §2023:14.9.19.4 GR4 in an IF's THEN phrase and GR6 in its ELSE phrase — ONE
/// node for both, since the two rules state the same transfer and nothing downstream may diverge on the arm; also
/// §2023:14.9.37 as a SEARCH AT END/WHEN phrase — archaic per Annex F.1, legal at every edition): transfer to the
/// implicit CONTINUE following the current sentence's separator period.</summary>
public sealed record BoundNextSentence(int SourceLine = 0) : BoundStatement, IBoundTransfersControl;
