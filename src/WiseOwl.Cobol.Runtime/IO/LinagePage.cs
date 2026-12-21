// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.IO;

/// <summary>
/// The four LINAGE clause operand VALUES as the runtime element executing a statement sees them (ISO §2023:13.18.34
/// GR6): page size (GR2), footing start (GR3 — <see langword="null"/> = the FOOTING phrase is absent, GR1), top
/// margin (GR4) and bottom margin (GR5).
/// <para>⛔ THE ABSENT FOOTING PHRASE IS ABSENT IN THE MODEL, NOT ZERO. One integer slot cannot
/// carry both "the footing start" and "there is no FOOTING phrase": with 0 encoding the second, GR6 b) 2's
/// value rule — <i>"The footing start shall be greater than zero and not greater than the page size"</i> — can
/// never be applied to the first, so a specified <c>WITH FOOTING AT</c> whose data item holds 0 was
/// indistinguishable from no FOOTING phrase at all and silently took GR1's no-end-of-page reading, which is the
/// rule for an ABSENT phrase. The TOP and BOTTOM slots are NOT the same case and stay <c>int</c>: GR1 says
/// their values ARE zero when the phrase is absent, so there is nothing for a sentinel to collide with.</para>
/// <para>⛔ THIS TRAVELS WITH THE STATEMENT AND IS NEVER STORED ON THE CONNECTOR. GR6 b) fixes the times the
/// operand values are read — <i>"the value is the content of the data item referenced by the associated
/// data-name at the following times when the indicated statement references the associated file: 1. At the
/// completion of an OPEN statement with the OUTPUT phrase. 2. During the execution of a WRITE statement that is
/// specified with the ADVANCING PAGE phrase. 3. During the execution of a WRITE statement that causes a page
/// overflow condition."</i> — and every one of those times is a STATEMENT, executed by one runtime element in
/// one activation. A file connector is not: an EXTERNAL one is a single object shared by every describing
/// runtime element in the run unit (§2023:13.18.22.4 GR4a), and a RECURSIVE unit's internal one is unit-scoped
/// across activations (§2023:8.6.4 / §2023:14.6.2.3.3). A connector-held evaluator closure would therefore answer with
/// whichever element/activation installed it LAST rather than the one executing the statement.</para>
/// <para>The statement passes a <c>Func&lt;LinagePage&gt;</c>, not the values, and the runtime calls it only at those three
/// times (<see cref="LinageControl"/>'s OPEN OUTPUT and next-page steps). Evaluating the operands at every OPEN and WRITE would
/// identify a subscripted operand (COBOL-2002 admits one, §2002:13.16.32.2 SR1) at statements that do not reference it, and
/// raise EC-BOUND-SUBSCRIPT there (kb/Work PB7522). The delegate still arrives with the statement, so it is the executing
/// element's.</para>
/// <para>What the connector DOES keep is the page model most recently established — GR6's <i>"When a value is
/// determined for the page size, top margin, footing start, and bottom margin, the value applies to the next
/// logical page"</i> — see <see cref="LinageControl"/>, the connector's logical page. That is a page property, not an
/// operand source.</para>
/// </summary>
/// <param name="Body">Page size — the number of lines that may be written or spaced on the logical page
/// (§2023:13.18.34.4 GR2, integer-1 / data-name-1).</param>
/// <param name="Footing">The line number within the page body at which the footing area begins (GR3,
/// integer-2 / data-name-2); <see langword="null"/> when the WITH FOOTING phrase is absent (GR1 — no end-of-page
/// condition independent of page overflow). A PRESENT phrase evaluating to 0 is a GR6 b) 2 violation, which is
/// exactly the distinction this nullability exists to make.</param>
/// <param name="Top">The top margin (GR4, integer-3 / data-name-3); 0 when the phrase is absent (GR1).</param>
/// <param name="Bottom">The bottom margin (GR5, integer-4 / data-name-4); 0 when absent (GR1).</param>
[method: GeneratedCodeCallable]
[GeneratedCodeCallable]
public readonly record struct LinagePage(int Body, int? Footing, int Top, int Bottom);
