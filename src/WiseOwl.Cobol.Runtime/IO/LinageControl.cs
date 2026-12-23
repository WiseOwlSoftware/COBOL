// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.IO;

/// <summary>
/// ⛔ THE LINAGE LOGICAL PAGE OF ONE SEQUENTIAL FILE CONNECTOR (ISO §2023:13.18.34 / §2023:14.9.51.4 GR25g, GR26–28): the
/// page model, the LINAGE-COUNTER register, the end-of-page condition of the current WRITE, the §2023:13.18.34.4 GR6b 2
/// latch, and the ONE decision of how a WRITE moves the device on the page. Extracted from
/// <see cref="SequentialConnector"/> (docs/rearchitecture/DESIGN-architecture-review.md §8.3), which owns
/// one of these and keeps the record I-O, the file position and the §2023:9.1.13 I-O status: this type sets no status. It
/// reaches the medium only through <see cref="IDevice"/>, the connector's two travel primitives, so a margin line, a
/// page-fill line and an ADVANCING line stay the same bytes the connector writes for a file with no logical page.
/// <para>⛔ THE LINAGE FEATURE IS A PHYSICAL PAGE LAYOUT, NOT ONLY A COUNTER. §2023:13.18.34.4 GR1:
/// "The logical page size is the sum of the values referenced by each phrase except the FOOTING phrase" —
/// so the logical page IS top margin + page body + bottom margin (GR4: integer-3 "specifies the number of
/// lines in the top margin on the logical page"; GR5 the same for the bottom), and GR8 — "Each logical page
/// is contiguous to the next with no additional spacing provided" — lays those pages end to end on the
/// medium. GR8 forbids spacing ADDITIONAL to the logical page; it does not delete the margins the page is
/// defined to CONTAIN. Reading GR8 as "counter-only" left GR4 and GR5 with no content at all and made GR1's
/// "sum ... except the FOOTING phrase" a sum of one term, and it made §2023:14.9.51.4 GR25g / GR26 a) — "the
/// device is repositioned to the first line that may be written on the next logical page" — a plain one-line
/// advance or a bare form feed.</para>
/// <para>THE MODEL. This type tracks WHERE ON THE CURRENT LOGICAL PAGE the device sits, page-relative:</para>
/// <code>
///   physical page line 1 … _top          the top margin      (GR4)      — never written on
///   physical page line _top + c          page body line c    (GR2)      — c IS the LINAGE-COUNTER (GR7)
///   … + _pageBody + 1 … + _bottom        the bottom margin   (GR5)      — never written on
/// </code>
/// <para>so the device position is exactly <c>_top + LinageCounter</c> and needs no second variable — EXCEPT for the
/// one moment the two disagree: at the start of a page the counter already reads 1 while the top margin has
/// not yet reached the stream. <see cref="_topMarginPending"/> is that one bit, and materializing it is the
/// ONE thing every presentation and every advance does first (<see cref="EmitTopMarginIfPending"/>).</para>
/// <para>⛔ THE OPERAND VALUES ARRIVE WITH THE STATEMENT (a Func&lt;LinagePage&gt;?, called only at the GR6 b) times; null = the file has no LINAGE clause), and
/// ONE argument serves both operand forms — a literal operand renders a constant, a data-name operand renders
/// the EXECUTING element's field read (§2023:13.18.34.4 GR6a/GR6b). What this type keeps is the page MODEL most
/// recently determined, because GR6 says "the value applies to the next logical page"; it keeps no source, or
/// a shared connector would answer with whichever element/activation installed one last.</para>
/// </summary>
internal sealed class LinageControl(LinageControl.IDevice device)
{
    /// <summary>The medium a logical page travels: the owning connector's two travel primitives, so the page and the plain
    /// print stream write the same bytes for a line.</summary>
    internal interface IDevice
    {
        /// <summary>Move the device down <paramref name="lines"/> lines (never negative): a margin, a page fill or the
        /// step onto the next page — a computed amount, where a zero stays nothing.</summary>
        void AdvanceLines(int lines);

        /// <summary>The travel of one WRITE's own ADVANCING amount (zero is §2023:14.9.51.4 GR25c's overprint).</summary>
        void WriteTravel(int lines);
    }

    private int _pageBody;      // page size — the writable page-body line count (GR2)
    private int? _footing;      // footing start (GR3 — footing area = [footing, page size] inclusive); null = the
                                // FOOTING phrase is absent (GR1), which is NOT the value 0
    private int _top, _bottom;  // top/bottom margins (GR4/GR5) — lines OF the logical page (GR1), never written on

    /// <summary>⛔ "THIS CONNECTOR HAS A LIVE LOGICAL PAGE", written down ONCE. A page model exists only between
    /// an OPEN OUTPUT that established it (§2023:13.18.34.4 GR6b 1 and GR7 d) name that mode and no other) and the
    /// CLOSE that ends it (<see cref="EndLinagePage"/>), and GR6's value rules make the page size positive, so a
    /// zero body IS the absence of a page. Every arm of the connector that has to choose between the logical page and the
    /// plain print stream asks HERE rather than each spelling the test its own way, because two spellings of one predicate
    /// is how one of them ends up disagreeing.</summary>
    internal bool HasLogicalPage => _pageBody > 0;

    /// <summary>The current logical page's top margin (§2023:13.18.34.4 GR4) has not yet reached the medium: the
    /// device is on physical page line 1 while <see cref="LinageCounter"/> already reads 1 (body line 1).
    /// <para>⛔ THE MARGIN IS MATERIALIZED LAZILY, AT THE FIRST THING WRITTEN ON THE PAGE, and that is the one
    /// latitude this model takes — a latitude the standard GRANTS: §2023:14.9.27.4 GR18, <i>"If physical pages have
    /// meaning for the file, the positioning of the output medium with respect to physical page boundaries is
    /// implementor-defined following the successful execution of the OPEN statement, whether or not the LINAGE
    /// clause is specified"</i>. The standard fixes the LOGICAL position (GR7 d) sets the counter to one at OPEN
    /// OUTPUT, i.e. body line 1) and leaves the medium's own position open, and a stream file has no position
    /// other than the bytes in it: a file opened OUTPUT and closed with no WRITE released nothing
    /// (§2023:14.9.51.4 GR12), so it shall not acquire a page's worth of blank lines. Whenever a record IS presented
    /// the bytes are identical to the eager reading, and the surveyed implementation (GnuCOBOL,
    /// `flag_needs_top`) defers it the same way (feedback_follow_gnucobol_on_split_latitude).</para></summary>
    private bool _topMarginPending;

    /// <summary>The LINAGE-COUNTER register (ISO §2023:8.4.3.14): the line number at which the device is positioned
    /// within the current page body (§2023:13.18.34.4 GR7). Only this type (the I-O control system) modifies it (GR7b).</summary>
    internal long LinageCounter { get; private set; }

    /// <summary>The end-of-page condition of the most recent WRITE (ISO §2023:14.9.51.4 GR26): page overflow (GR26a) or
    /// printing/spacing within the footing area (GR26b). Reset at the start of every counter-advancing write.</summary>
    internal bool EndOfPage => EndOfPageCondition is not null;

    /// <summary>⛔ WHICH end-of-page condition, as the exception-name §2023:14.9.51.4 GR27a sets to exist for it —
    /// <i>"If the end-of-page condition was caused by the action in General rule 26a, the EC-I-O-EOP-OVERFLOW
    /// exception condition is set to exist. If the end-of-page condition was caused by the action in General rule
    /// 26b, the EC-I-O-EOP exception condition is set to exist."</i> The two arms are told apart HERE, where
    /// <see cref="PositionOnLogicalPage"/> decides them, so the name cannot be re-derived from a counter later and
    /// disagree; the connector's successful WRITE reports it beside the SUCCESSFUL status GR27 prescribes ("the WRITE
    /// statement is successful"), exactly as §2023:13.18.34.4 GR6b 2's EC-I-O-LINAGE rides its status.</summary>
    internal string? EndOfPageCondition { get; private set; }

    /// <summary>⛔ THE §2023:13.18.34.4 GR6b 2 LATCH — <i>"the LINAGE-COUNTER is set to 0 and remains at that value
    /// until the file is closed; and all subsequent WRITE statements referencing the file cause the
    /// EC-I-O-LINAGE exception condition to continue to exist until the file is closed"</i>. Set by
    /// <see cref="EvaluateLinage"/> when the operand values do not conform to GR6 b)'s two value rules, cleared
    /// only by <see cref="EndLinagePage"/> (CLOSE) — a fresh OPEN OUTPUT ends the file's open mode first, so
    /// "until the file is closed" and "cleared at CLOSE" are the same moment.
    /// <para>It is a SEPARATE bit from <see cref="HasLogicalPage"/> on purpose. A broken page has no geometry, so
    /// the model is zeroed with it; if the latch were read off the zeroed model, every later WRITE would take the
    /// plain print-stream arm — the arm for a file with NO LINAGE clause — and would SUCCEED, which is the one
    /// outcome GR6 b) 2's last clause forbids.</para></summary>
    internal bool Broken { get; private set; }

    /// <summary>An end-of-page condition is the CURRENT write's or none (§2023:14.9.51.4 GR27): cleared at the start of every
    /// WRITE and on every path out of a §2023:13.18.34.4 GR6b violation (an unsuccessful WRITE has none by construction).</summary>
    internal void ClearEndOfPage() => EndOfPageCondition = null;

    /// <summary>ISO §2023:13.18.34.4 GR6b 1 — establish the logical page model <i>"at the completion of an OPEN
    /// statement with the OUTPUT phrase"</i>, plus GR7 d)'s counter reset, with the page the EXECUTING element's own
    /// LINAGE clause evaluates to. Returns whether §2023:13.18.34.4 GR6b's value rules hold; the connector turns a
    /// violation into its I-O status (<see cref="SequentialConnector.BeginLinagePage"/>).</summary>
    internal bool Begin(LinagePage page)
    {
        Broken = false;             // a fresh OPEN OUTPUT re-determines the values (GR6 b) 1)
        LinageCounter = 1;                // GR7d — the counter is set to one at OPEN OUTPUT
        _topMarginPending = true;   // …and the device is at body line 1, i.e. past this page's top margin (GR4)
        EndOfPageCondition = null;
        return EvaluateLinage(page);
    }

    /// <summary>⛔ THE END OF THE LINAGE PAGE REGIME — the page model does NOT outlive the open mode that
    /// established it. §2023:13.18.34.4 GR6b 1 determines the values "at the completion of an OPEN statement with
    /// the OUTPUT phrase" and GR7 d) sets the counter there; no rule establishes one for any other open mode.
    /// Without this reset a connector CLOSEd after OPEN OUTPUT and reopened in ANY other mode kept the closed
    /// file's page size, margins and counter and laid the old page's geometry over the new open — a stale model
    /// driving real bytes. Cleared here, such a write finds no <see cref="HasLogicalPage"/> and takes the plain print
    /// stream, which is what a mode with no logical page owes. (⚠ The EXTEND case is not legal source anyway —
    /// §2023:14.9.27.3 SR2, "The EXTEND phrase shall be specified only if the access mode of the file connector
    /// referenced by file-name-1 is sequential and the LINAGE clause is not specified in the file description
    /// entry for file-name-1" — but that syntax rule is NOT diagnosed today, so the reset is what stands between
    /// that source and a stale page model; OPEN INPUT/I-O of a LINAGE file is legal and is covered by the same
    /// clearing.) The counter itself is left where the last write put it: §2023:8.4.3.14
    /// gives LINAGE-COUNTER no value for a closed file, and the next OPEN OUTPUT sets it (GR7 d).</summary>
    internal void EndLinagePage() =>
        (_pageBody, _footing, _top, _bottom, _topMarginPending, Broken) = (0, null, 0, 0, false, false);

    /// <summary>Adopt the LINAGE operand values for the (next) logical page (ISO §2023:13.18.34.4 GR6 b: at OPEN
    /// OUTPUT completion, during a WRITE ADVANCING PAGE, and during a page-overflow WRITE — <i>"the value applies
    /// to the next logical page"</i>), and APPLY GR6 b)'s two value rules. Returns whether the values conform.
    /// <list type="number">
    /// <item>§2023:13.18.34.4 GR6b 1 — <i>"The page size shall be greater than zero."</i></item>
    /// <item>§2023:13.18.34.4 GR6b 2 — <i>"The footing start shall be greater than zero and not greater than the
    ///   page size."</i> ⛔ APPLIED EXACTLY WHEN THE FOOTING PHRASE IS SPECIFIED: there is a
    ///   footing start to validate only when there is a FOOTING phrase, and GR1 — <i>"If the FOOTING phrase is
    ///   not specified, no end-of-page condition independent of the page overflow condition exists"</i> — is the
    ///   rule for the absent one. A specified phrase holding 0 is a VIOLATION, not an absence, which is why
    ///   <see cref="LinagePage.Footing"/> is nullable and this test is on the null-ness, never on the value.</item>
    /// </list>
    /// <para>⛔ A VIOLATION IS AN EXCEPTION CONDITION, NOT A PROCESS KILL. GR6 b) 2 continues:
    /// <i>"If the value does not conform to these two rules, the EC-I-O-LINAGE exception condition is set to
    /// exist. If execution continues after processing of this exception condition, it continues with the
    /// statement following the WRITE statement; the LINAGE-COUNTER is set to 0 and remains at that value until
    /// the file is closed; and all subsequent WRITE statements referencing the file cause the EC-I-O-LINAGE
    /// exception condition to continue to exist until the file is closed."</i> All three consequences are
    /// realized here and in the connector's <c>LinageViolationStatus</c>: the counter goes to 0, the page model is
    /// discarded, <see cref="Broken"/> latches until CLOSE, and the operation reports the I-O status
    /// and the exception-name that carry the condition to §2023:9.1.12's exception processing. The raise itself is
    /// NOT made here — it is the ONE EC-I-O channel every other I-O condition uses, the emitted
    /// <c>__IoCheckEc</c> hook after the verb (§2023:9.1.13.1 / §2023:14.6.13.1.3 #3), which owns the USE Format-1 and
    /// Format-3 tiers, the exception-checking PERFORM frames and the fatal default.</para></summary>
    private bool EvaluateLinage(LinagePage page)
    {
        var (body, footing, top, bottom) = page;
        if (!LinageValuesConform(page))
        {
            Break();
            return false;
        }
        (_pageBody, _footing, _top, _bottom) = (body, footing, top, bottom);
        Broken = false;   // reached with the latch set only at --std 85, where a conforming ADVANCING PAGE ends it (LinageViolationLatchesUntilClose)
        return true;
    }

    /// <summary>The state GR6 b) 2's continuation describes, in the order the sentence writes it: the counter is 0, the page has no
    /// geometry, and <see cref="Broken"/> holds until the file is closed. It is the state of operand values that violate the two
    /// rules, and of operands that gave no value because their evaluation set an exception condition to exist: neither
    /// gives a page size greater than zero (docs/conformance/3/D-IO-EVALUATED-CONDITION.md).</summary>
    internal void Break()
    {
        LinageCounter = 0;
        (_pageBody, _footing, _top, _bottom, _topMarginPending) = (0, null, 0, 0, false);
        Broken = true;
    }

    /// <summary>The operand values, read by running the statement's operands (<see cref="LinagePage"/>), which are program text: a
    /// condition their evaluation sets to exist goes on to the statement's exception processing with the page left as
    /// <see cref="Break"/> leaves it, and the connector sets the status as it passes.</summary>
    internal LinagePage Evaluated(Func<LinagePage> page)
    {
        try { return page(); }
        catch { Break(); throw; }
    }

    /// <summary>⛔ THE ONE STATEMENT OF GR6 b)'s TWO VALUE RULES — §2023:13.18.34.4 GR6b 1 "The page size shall be greater than
    /// zero" and GR6 b) 2 "The footing start shall be greater than zero and not greater than the page size" (§2002:13.16.32.3 GR6;
    /// §1985:VII.3.7.4 GR2 "The value must be greater than zero" and GR3 "The value must be greater than zero and not greater than integer-1"). The footing rule applies exactly when the FOOTING phrase is
    /// specified, so it tests the null-ness of <see cref="LinagePage.Footing"/>, never its value. Asked by
    /// <see cref="EvaluateLinage"/> at a page transition and by the connector's <see cref="SequentialConnector.RefuseOpenForLinage"/>
    /// before an OPEN.</summary>
    internal static bool LinageValuesConform(LinagePage page) =>
        page.Body > 0 && (page.Footing is not { } f || f > 0 && f <= page.Body);

    /// <summary>
    /// ⛔ THE ONE PLACE A WRITE MOVES THE DEVICE ON A LOGICAL PAGE — the physical travel AND the
    /// LINAGE-COUNTER, decided together because they are one rule: §2023:14.9.51.4 GR26a says what the counter
    /// does and where the device goes in the SAME sentence. <paramref name="lines"/> &lt; 0 = ADVANCING PAGE.
    /// Rules:
    /// <list type="bullet">
    /// <item>⛔ ADVANCING PAGE IS A PAGE OVERFLOW. §2023:13.18.34.4 GR7c 1 resets the counter to one
    ///   and says how: <i>"During the resetting of LINAGE-COUNTER to the value one, the value of LINAGE-COUNTER
    ///   is implicitly incremented to exceed the value specified by integer-1 or the data item referenced by
    ///   data-name-1"</i> — the counter passes the page size, which is §2023:14.9.51.4 GR26a)'s trigger (<i>"This
    ///   occurs when the associated LINAGE-COUNTER is equal to or exceeds the page size"</i>), and GR27 a) names
    ///   the condition EC-I-O-EOP-OVERFLOW. So ADVANCING PAGE takes the overflow arm below and has no arm of its
    ///   own: one transition (GR25 g)'s destination IS GR26 a)'s, <i>"the first line that may be written on the
    ///   next logical page"</i>), one reset (GR7 c) 1 / c) 4) and one end-of-page condition — which an
    ///   EC-I-O-EOP-OVERFLOW declarative, an exception-checking PERFORM's WHEN phrase and FUNCTION
    ///   EXCEPTION-STATUS see, and which keeps a NOT END-OF-PAGE imperative from running (GR28). §2023:14.9.51.3 SR18
    ///   bars only the AT END-OF-PAGE phrase beside ADVANCING PAGE (docs/CONFORMANCE.md §4, "DETERMINATION —
    ///   WRITE ADVANCING PAGE on a logical page is a page overflow"). ⛔ NOT a form feed: GR25 h) is the
    ///   form-feed arm and it is the NO-LINAGE case.</item>
    /// <item>ADVANCING n travels n lines and adds n (GR7c2/GR25a); a plain WRITE travels 1 and adds 1 (GR7c3 —
    ///   the caller passes 1). n = 0 is GR25 c)'s "no repositioning".</item>
    /// <item>Counter past the page body ⇒ page overflow (§2023:14.9.51.4 GR26a): the device is <i>"repositioned to the
    ///   first line that may be written on the next logical page"</i> — over the rest of THIS page's body, its
    ///   bottom margin and the next page's top margin, all of which are lines of the logical pages GR1 defines
    ///   and GR8 lays contiguously — and counter := 1 (GR7c4 — never a modulo carry), overflow end-of-page.</item>
    /// <item>Else, FOOTING specified and counter at/past the footing start ⇒ footing end-of-page (GR26b).</item>
    /// <item>⚖ <b>counter == page body IS AN ADJUDICATED BOUNDARY — do not "correct" either comparison to match
    ///   GR26's printed words.</b> Arm a) as printed fires at counter ≥ page size and arm b) is clamped to
    ///   counter &lt; page size; at counter == page size those cannot both hold with §2023:13.18.34.4 GR2 (all
    ///   page-size lines "may be written or spaced"), GR3 (the footing area is [footing, page size]
    ///   INCLUSIVE) or GR26's own lead sentence (the lines "do not fit within the current page body"). Under
    ///   the printed arm a) the line NUMBERED page size could never receive a record — an N-line body would
    ///   hold N−1 written lines forever, FOOTING phrase or not. The strict boundary below is
    ///   docs/CONFORMANCE.md §4, the DETERMINATION of the §2023:14.9.51.4 GR26a / GR26b boundary at LINAGE-COUNTER = page
    ///   size (kb/Work PB686), which carries the survey and the NIST SQ201M evidence; it is pinned at the
    ///   boundary by conformance-suite/cases/13.18.34-LINAGE/pb686_linage_gr26_boundary.cob (+ the 85 twin) on BOTH arms of the
    ///   FOOTING dispatch, and by LinageConformanceTests.Gr26ab_CounterEqualsBody_IsFootingEopNotOverflow.</item>
    /// <item>GR6b2/3: at the two page transitions — AFTER the overflow decision was made against the OLD page
    ///   body AND after all positioning on the current page (GR6 b) 2's own words: <i>"This occurs before the
    ///   device is positioned and after all positioning on the current page"</i>) — re-evaluate the operand
    ///   values; they apply to the NEXT logical page (§2023:13.18.34.4 GR6). <see cref="BeginNextLogicalPage"/> is
    ///   split along exactly that sentence.</item>
    /// </list>
    /// The AT END-OF-PAGE branch observes the POST-advance counter (SQ201M's footing lines print the triggering
    /// write's line number), which holds however the caller orders this against the record's presentation:
    /// §2023:14.9.51.4 GR25e and GR25f place the advance before or after the line, and both orders leave the same counter.
    /// </summary>
    /// <returns><see langword="false"/> when the travel crossed a page boundary whose re-evaluated LINAGE values
    /// violate §2023:13.18.34.4 GR6b — the caller shall then abandon the rest of the WRITE.</returns>
    internal bool PositionOnLogicalPage(int lines, Func<LinagePage> page)
    {
        EndOfPageCondition = null;   // reset at the start of every counter-advancing write (the legacy entry reset)
        // The device is on the page body only once this page's top margin is behind it (GR4); every travel and
        // every presentation materializes it first, so the two call sites agree by construction.
        EmitTopMarginIfPending();
        // ADVANCING PAGE (lines < 0) is the page-overflow arm, not one of its own: §2023:13.18.34.4 GR7c 1 increments
        // the counter "to exceed the value specified by integer-1" while resetting it, which is
        // GR26 a)'s trigger, and GR25 g)'s destination is GR26 a)'s. Otherwise ADVANCING n (n >= 0) or plain
        // WRITE (n = 1): the counter is incremented (GR7c2/c3) and the device travels the same n lines (GR25 a);
        // n = 0 is GR25 c)'s "no repositioning ... is performed").
        if (lines < 0 || LinageCounter + lines > _pageBody)
        {
            // Page overflow (§2023:14.9.51.4 GR26a): the line does not fit in the page body — the device repositions
            // to the first writable line of the succeeding page and the counter resets to 1 (GR7c4, and GR7c1
            // for ADVANCING PAGE) — never GR25 h)'s form feed, which is the arm for a file with NO LINAGE clause.
            // ⚖ STRICT `>`, NOT `>=` — the adjudicated boundary (docs/CONFORMANCE.md §4, kb/Work PB686). GR26a
            // as printed says "equal to or exceeds the page size"; `>=` here would push a record that lands on
            // the LAST body line onto the next page and make that line unwritable forever, against §2023:13.18.34
            // GR2. The doc comment above carries the full derivation and the survey.
            if (!BeginNextLogicalPage(page)) return false;   // GR6 b) 2 / b) 3's re-evaluation broke the page
            EndOfPageCondition = Exceptions.ExceptionCatalog.IoEopOverflow;   // §2023:14.9.51.4 GR27a — caused by GR26 a)
            return true;
        }
        device.WriteTravel(lines);
        LinageCounter += lines;
        if (_footing is { } footingStart && LinageCounter >= footingStart)
        {
            // Footing-area end-of-page (§2023:14.9.51.4 GR26b): FOOTING is specified and this WRITE prints or spaces
            // within the footing area (counter at/past the footing start, still within the page body).
            // ⚖ NO UPPER CLAMP — the adjudicated boundary (docs/CONFORMANCE.md §4, kb/Work PB686). GR26b as
            // printed adds "and is less than the page size"; honouring that clamp would exclude the page-size
            // line, which §2023:13.18.34.4 GR3 places INSIDE the footing area ("between the footing start and the
            // page size, inclusive"). The overflow arm above already took every counter past the body, so
            // reaching here means counter ≤ page body and the clamp has nothing left to exclude but GR3's own
            // last line. IBM Enterprise COBOL documents the footing condition with no upper clamp likewise.
            // ⛔ The test is on the PHRASE'S PRESENCE, not on a positive value: a specified
            // footing start is in (0, page size] by GR6 b) 2, which Evaluate has already enforced, so a
            // `_footing > 0` guard here would be re-deciding presence from a value — the sentinel collision.
            EndOfPageCondition = Exceptions.ExceptionCatalog.IoEop;   // §2023:14.9.51.4 GR27a — caused by GR26 b)
        }
        return true;
    }

    /// <summary>⛔ THE ONE PAGE TRANSITION, shared by §2023:14.9.51.4 GR25g's ADVANCING PAGE and GR26 a)'s page
    /// overflow because the standard writes the SAME destination for both — <i>"the first line that may be
    /// written on the next logical page"</i>. The travel is derived from the LOGICAL PAGE, never from the
    /// WRITE's own line count, and it is split in three along §2023:13.18.34.4 GR6b's own sentence
    /// (<i>"before the device is positioned and after all positioning on the current page"</i>):
    /// <list type="number">
    /// <item>all remaining positioning on the CURRENT page — its unwritten body lines plus its bottom margin
    ///   (GR5), against the OLD page model;</item>
    /// <item>the operand re-evaluation (GR6 b) 2 for ADVANCING PAGE, GR6 b) 3 for overflow), whose values
    ///   <i>"apply to the next logical page"</i>;</item>
    /// <item>one line onto the next page's first line — GR8's <i>"Each logical page is contiguous to the next
    ///   with no additional spacing provided"</i> is what makes it exactly one — leaving the device on page
    ///   line 1 with the NEW top margin still to be materialized, which is the same state OPEN OUTPUT leaves
    ///   (<see cref="Begin"/>). The two page starts are therefore ONE state, not two.</item>
    /// </list>
    /// The counter is reset here and nowhere else for a transition (§2023:13.18.34.4 GR7c 1 and c) 4).</summary>
    /// <returns><see langword="false"/> when step 2's re-evaluation found values that violate §2023:13.18.34.4 GR6b
    /// — step 3 does NOT happen (there is no next logical page to step onto), the counter is 0 rather than 1, and
    /// the caller abandons the rest of the WRITE. Step 1 has already happened, and correctly so: GR6 b) 2/3 place
    /// the re-evaluation <i>"after all positioning on the current page"</i>, and that positioning belonged to the
    /// page whose values were still valid.</returns>
    private bool BeginNextLogicalPage(Func<LinagePage> page)
    {
        // 1. the rest of THIS page. The narrowing is total: LINAGE-COUNTER is a long only because
        // §2023:8.4.3.14 gives the register the widest numeric carrier, and the clamped difference cannot
        // exceed _pageBody, an int.
        device.AdvanceLines((int)Math.Max(0, _pageBody - LinageCounter) + _bottom);
        if (!EvaluateLinage(Evaluated(page))) return false;                                   // 2. GR6 b) 2 / b) 3: the operands read now, and only now
        device.AdvanceLines(1);                                                // 3. onto the next page (GR8)
        LinageCounter = 1;
        _topMarginPending = true;
        return true;
    }

    /// <summary>Materialize the current logical page's top margin (§2023:13.18.34.4 GR4) — the <c>_top</c> lines
    /// between page line 1, where <see cref="Begin"/> and <see cref="BeginNextLogicalPage"/> leave
    /// the device, and body line 1, where <see cref="LinageCounter"/> already says it is. Idempotent, and
    /// called from BOTH the travel (<see cref="PositionOnLogicalPage"/>) and the connector's presentation of a record, so neither can
    /// reach the page body without it.</summary>
    internal void EmitTopMarginIfPending()
    {
        if (!_topMarginPending) return;
        _topMarginPending = false;
        device.AdvanceLines(_top);
    }

    /// <summary>The logical page as a ROLLBACK restores it (docs/rearchitecture/DESIGN-runtime-library.md 2.2.2.7): the
    /// counter, the pending top margin, the page model and the GR6 b) 2 latch, as the last COMMIT or the OPEN left them.</summary>
    internal readonly record struct State(long Counter, bool TopMarginPending, int PageBody, int? Footing, int Top, int Bottom,
        bool Broken);

    /// <summary>The page's state now, for the snapshot a later ROLLBACK restores.</summary>
    internal State Snapshot() => new(LinageCounter, _topMarginPending, _pageBody, _footing, _top, _bottom, Broken);

    /// <summary>Put the page back as <paramref name="state"/> describes it.</summary>
    internal void Restore(State state) =>
        (LinageCounter, _topMarginPending, _pageBody, _footing, _top, _bottom, Broken) =
        (state.Counter, state.TopMarginPending, state.PageBody, state.Footing, state.Top, state.Bottom, state.Broken);
}
