// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;

namespace WiseOwl.Cobol.Frontend.Preprocessor;

/// <summary>
/// The WiseOwl COBOL <c>&gt;&gt;PROPAGATE</c> directive stage (ISO/IEC 1989:2023 §2023:7.3.21): the directive controls
/// AUTOMATIC propagation of an unhandled exception condition to the activating runtime element (GR1/GR2 — as though
/// a <c>GOBACK RAISING LAST</c> were executed), scoped over the functions/methods/programs that follow in the
/// compilation group; the default is <c>PROPAGATE OFF</c> (GR4). This stage COLLECTS the ON/OFF toggles, each an
/// <see cref="OnOffDirectiveEvent"/>, into a <see cref="DirectiveTimeline{T}"/> (the PUSH/POP history of §2023:7.3.20 / §2023:7.3.22 replayed over them, like every other
/// line-scoped directive) and blanks each line, line-count preserving (the <c>&gt;&gt;TURN</c> H3 discipline). The
/// binder folds the timeline at each source element's first line (<c>OnOffDirectiveState</c>) and the emitter applies §2023:14.6.13.1.3 GR6 and
/// §2023:14.6.13.1.5's EXIT/GOBACK item 3 where the element's fatal default is decided (kb/Work PB1119).
/// <para><b>§2023:7.3.21.3 SR1 (the directive shall not be specified WITHIN a compilation unit) is judged by the ONE
/// placement pass</b> — the <c>propagate-directive-2002</c> row's <c>directivePlacement</c> data,
/// <c>DirectivePlacementPass</c> (COBOL2652, kb/Work PB1378) — not here: this pre-parse, line-based stage has no
/// compilation-unit-boundary model. For legal source the fold at an element's first line is also the state at its
/// containing compilation unit's first line, because no directive may intervene.</para>
/// <para>Its INTRODUCTION edition is COBOL-2002, QUOTED from the edition texts (kb/Work PB3965): §2002:7.2.17.2 SR1
/// "A PROPAGATE directive shall not be specified within a compilation unit" is the 2002 directive, COBOL-85 has no
/// compiler directives (§1985:IV.6.4.2.2.1), and §2002:F.2 lists the facility (its item 29: "to cause propagation
/// of an exception condition to an activating runtime element"); §2023:7.3.21 keeps it.</para>
/// </summary>
public static class PropagateDirectiveProcessor
{
    /// <summary>Process <paramref name="lines"/>: collect the toggle events and blank the directive lines.
    /// ⛔ It takes NO diagnostic channel: the EDITION question was answered once at the directive-recognition point
    /// by the <c>propagate-directive-2002</c> registry row (kb/Work PB725) and the OPERAND question by that row's
    /// <c>directiveOperand</c> column (kb/Work PB794), so this stage needs neither a dialect nor a bag.
    /// <paramref name="stackOps"/> are the PUSH/POP directives of the same text, replayed over the toggles
    /// (§2023:7.3.20 / §2023:7.3.22; kb/Work PB941). Line-count preserving.</summary>
    public static DirectiveTimeline<OnOffDirectiveEvent> Process(DirectiveLines lines, IReadOnlyList<DirectiveStackOp>? stackOps = null) =>
        OnOffDirectiveStage.Collect(lines, Keyword, Constructs.PropagateDirective2002, stackOps);

    /// <summary>The compiler-directive word this stage owns (ISO §2023:7.3.21; the <c>propagate-directive-2002</c>
    /// row's single <c>directiveWords</c> entry).</summary>
    private const string Keyword = "PROPAGATE";
}
