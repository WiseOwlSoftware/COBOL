// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Runtime.Exceptions;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>
/// ⛔ THE ONE FUNNEL FOR RESOLVING A WRITTEN EXCEPTION-NAME (kb/Work R05). Before it, the unknown-name
/// diagnostic (COBOL0711) and the introduction gate (COBOL0878) existed as FOUR verbatim copies each —
/// &gt;&gt;TURN (TurnState), the Format-3 USE builder (ProcedureTableBuilder), the exception-checking PERFORM's
/// WHEN list (EcBinder.ExceptionPerform), and RAISE / EXIT–GOBACK RAISING (EcBinder) — which is exactly the
/// shape under which R05's §2023:15.33 width advisory would have been added to one arm of six
/// (feedback_two_arm_dispatch; feedback_one_rule_one_place: the extraction IS the fix).
///
/// <para>The procedure-division-header RAISING phrase (§2023:14.2.2 SR7 — program, function and METHOD-ID headers
/// alike, through the ONE partition <c>RaisingPhrase.Partition</c>) resolves through
/// <see cref="ExceptionCatalog.TryGet"/> itself because an unresolved word may legally be a class-name or an
/// interface-name there (SR8/SR9) — it calls <see cref="Advise"/> directly on the names it accepts.</para>
/// </summary>
internal static class EcNameResolution
{
    /// <summary>Resolve a written exception-name: COBOL0711 when it is neither in the §2023:14.6.13.1 catalog nor
    /// a valid EC-USER- name; optionally COBOL0710 when a level-1/-2 name stands where
    /// only level-3 is legal (the RAISE/RAISING contexts — checked BEFORE the introduction gate so the level
    /// error keeps priority for a level-2 name of a later family); COBOL0878 when the name's family postdates
    /// the targeted edition. Otherwise <see cref="Advise"/> decides: it carries the §2023:15.33 width advisory AND the
    /// declined-facility postures (the EC-SCREEN refusal)
    /// and returns false when it refused.
    /// <para>⛔ <paramref name="level3"/> is the RAISING SITE, not a bool, because the rule it enforces has a
    /// DIFFERENT ordinal in each of the three statements that reach here (EXIT §2023:14.9.14.3 SR3 · GOBACK
    /// §2023:14.9.18.3 SR2 · RAISE §2023:14.9.29.3 SR1) and this one message prints it — see <see cref="EcRaiseSite"/>.</para></summary>
    public static bool TryResolve(EditionContext edition, string raw, string where, out EcInfo info,
        EcRaiseSite? level3 = null)
    {
        // The SR2 rule itself (is it a name, does the edition have it) is ExceptionNameRule's — the front end's
        // >>TURN stage asks the same two questions, and an omitted conditional-compilation branch never reaches
        // this binder.
        if (!ExceptionNameRule.TryGet(raw, where, edition.Edition, out info, out var unknown))
        {
            edition.Error(unknown.Descriptor, unknown.Message);
            return false;
        }
        // The EC-LOCALE family (Annex A.4.9 item 1) is LEGAL here: the locale module is claimed, so EC-LOCALE-MISSING,
        // EC-LOCALE-INVALID-PTR and EC-LOCALE-INCOMPATIBLE have live raise sites (SET LOCALE §2023:14.9.39.4 GR24 / GR21;
        // the IS LOCALE sequence §2023:8.8.4.2.11), so a program can >>TURN them on, name them in a USE declarative, or match
        // them in a WHEN phrase — as it can EC-ORDER-NOT-SUPPORTED. Refusing a name whose condition
        // this compiler raises would make the condition unobservable.
        // ⚠ THE EC-SCREEN FAMILY IS THE SAME SHAPE IN THE OTHER DIRECTION and is a row of the declined-facility
        // table Advise reads: Annex A.4.2 is Not claimed, those four names have no raise site
        // and no reader, and accepting them would make a >>TURN or RAISE compile against a facility that does not exist.
        // When the screen module is claimed, its row is deleted — one rule.
        if (level3 is { } site && info.Level != 3)
        {
            edition.Error(DiagnosticCatalog.RaisedExceptionNameNotLevel3, $"{where}: exception-name '{info.Name}' is a level-{info.Level} "
                + $"name; only a LEVEL-3 exception-name may be raised ({site.Citation(edition.Edition, EcRaiseRule.Level3)})");
            return false;
        }
        if (ExceptionNameRule.Window(info, edition.DialectLevel, where) is { } later)
        {
            edition.Error(later.Descriptor, later.Message);
            return false;
        }
        return Advise(edition, info, where);
    }

    /// <summary>The binder half of a name the FRONT END already resolved (<c>&gt;&gt;TURN</c>: the directive stage
    /// reports the §2023:7.3.25.3 SR2 diagnostics itself, compiled or omitted): look the canonical name up
    /// again for its row and apply <see cref="Advise"/>, which is policy and not syntax (declined-module postures, the
    /// §2023:15.33 width advisory). A name the stage let through always resolves; one that does not is a broken hand-off,
    /// never a user error, so it throws rather than vanish.</summary>
    public static bool AdviseResolved(EditionContext edition, string resolvedName, string where, out EcInfo info)
    {
        if (!ExceptionNameRule.TryGet(resolvedName, where, edition.Edition, out info, out var violation))
            throw new InvalidOperationException(
                $"{where}: the front end handed the binder an exception-name it never resolved: {violation.Message}");
        return Advise(edition, info, where);
    }

    /// <summary>One declined module's exception-name family: the name PREFIX it owns, plus the three strings the
    /// diagnostic needs. A record rather than three parallel arrays, and a TABLE rather than an if-chain,
    /// because the population is open — every A.3 or A.4 facility this compiler declines owns one (CLAUDE.md rule 5:
    /// prefer the shape that makes the NEXT case automatic).</summary>
    /// <param name="Annex">Where the edition in force lists the facility and defines its statements, chosen by
    /// <see cref="EditionInfo.Cite"/>: each edition's own text, never 2023's numbers read at an older edition (kb/Work PB7652).</param>
    /// <param name="License">The edition's ground for raising nothing for such a name, in its own words.</param>
    /// <param name="Constructing">Whether this compilation builds the module instead of refusing it: its names then resolve like any
    /// standard name. Null for a module with no construction switch.</param>
    private readonly record struct DeclinedEcFamily(string Prefix, DiagnosticDescriptor Descriptor,
                                                   string Facility, Func<EditionInfo, string> Annex,
                                                   Func<EditionInfo, string> License, string Documentation,
                                                   Func<EditionContext, bool>? Constructing = null);

    /// <summary>⛔ THE DECLINED-MODULE EXCEPTION-NAME TABLE. The prefixes name DISJOINT families — a row matches only
    /// its prefix followed by a hyphen or the end of the name (<see cref="DeclinedModuleOf"/>) — so no row can
    /// shadow another and the order is immaterial.
    /// <para>⛔ EACH ROW'S DESCRIPTOR IS ITS POSTURE, read in <see cref="Advise"/> through
    /// <see cref="EditionContext.Refuses"/>, the one rule <see cref="EditionContext.Declined"/> reports by at every
    /// other declined site: an <c>Error</c> row REFUSES the name, a <c>Warning</c> row ACCEPTS it inert and names the facility. There
    /// is no second table and no flag.</para>
    /// <para>WHY REFUSING THE NAME IS THE CONFORMING ANSWER for an OPTIONAL module, not over-strictness: §2023:14.6.13.1.1 says "The
    /// implementor is not required to raise any exception conditions for level-3 exception-names that are
    /// associated with optional language elements … that the implementor has not implemented" — and that is
    /// exactly the problem. These names had catalog entries and ZERO setting sites, so
    /// `&gt;&gt;TURN EC-VALIDATE CHECKING ON`, `RAISE EC-VALIDATE-CONTENT` and a `USE AFTER EXCEPTION CONDITION
    /// EC-FLOW-COMMIT` declarative all compiled CLEAN against a facility that does not exist — a silent promise
    /// the run unit can never keep. A.4.1 makes the module's exception conditions optional WITH the module, so
    /// declining the module declines its names.</para>
    /// <para>⛔ EC-SCREEN IS A ROW HERE, and that is the whole point of the table shape: ONE mechanism for "a declined
    /// module's exception-names" (a second predicate for the same job is the anti-pattern). The row carries its OWN
    /// descriptor: the screen module is refused under COBOL1707 (its statement surface's code, so the negative witnesses
    /// keep naming the construct). The descriptor also carries whether <c>--permissive</c> moves the refusal, so the row
    /// is the only place a module's posture is written down.</para>
    /// <para>A claimed module has no row: the A.4.14 (VALIDATE), A.4.3 and A.4.9 (EC-LOCALE-*) families are implemented,
    /// and so is the asynchronous messaging facility (Annex A.3 item 4, DESIGN-message-control.md), whose EC-MCS names
    /// are ordinary 2023 names raised by SEND and RECEIVE. Below 2023 a 2023 name is COBOL0878
    /// (<see cref="ExceptionNameRule.Window"/>).</para></summary>
    private static readonly DeclinedEcFamily[] DeclinedEcFamilies =
    [
        // Annex A.4.2 item 10 — the EC-SCREEN conditions in the RAISING phrases of EXIT and GOBACK, the
        // RAISING phrase of the procedure division header, the USE statement, the WHEN phrase of PERFORM,
        // RAISE and the TURN directive. Covers the level-2 EC-SCREEN and all four level-3 names. Its
        // descriptor is the SCREEN STATEMENT code (1707), not 1710: the module owns a code per division
        // surface and this is its procedure surface.
        // At COBOL-2002 the facility is no optional module but a processor-dependent element (§2002:B.3 item 1), which
        // §2002:3.1.5 lets an implementation leave unimplemented when it does not claim it.
        new("EC-SCREEN", DiagnosticCatalog.ScreenStatementUnsupported, "the screen handling module",
            e => e.Cite("ISO Annex A.4.2 item 10; §2023:14.9.1 / §2023:14.9.11 / §2023:14.9.39",
                "ISO Annex A.4.2 item 10; §2023:14.9.1 / §2023:14.9.11 / §2023:14.9.39",
                y2002: "ISO §2002:B.3 item 1; §2002:14.8.1 / §2002:14.8.10 / §2002:14.8.35",
                y2014: "ISO Annex A.4.1 item 10; §2014:14.9.1 / §2014:14.9.10 / §2014:14.9.35"),
            e => e.Cite("§2023:14.6.13.1.1 licenses raising nothing for such a name",
                "§2023:14.6.13.1.1 licenses raising nothing for such a name",
                y2002: "§2002:3.1.5 lets a processor-dependent element whose support is not claimed go unimplemented",
                y2014: "§2014:14.6.12.1 licenses raising nothing for such a name"),
            "WiseOwl COBOL's conformance statement, section 4 item 4", ScreenFacility.Constructing),
    ];

    /// <summary>The declined module owning <paramref name="name"/>, or null. Prefix-matched so a family's
    /// level-2 name and every level-3 name under it resolve to one row — including the open EC-IMP suffixes
    /// (§2023:14.6.13.1.1) a program may write for a declined module.</summary>
    private static DeclinedEcFamily? DeclinedModuleOf(string name)
    {
        foreach (var f in DeclinedEcFamilies)
            if (CobolNames.StartsWith(name, f.Prefix)
                && (name.Length == f.Prefix.Length || name[f.Prefix.Length] == '-'))
                return f;
        return null;
    }

    /// <summary>The §2023:15.33 width advisory (COBOL1636, Warning — legal source stays legal): §2023:15.33.3 RV1 fixes
    /// FUNCTION EXCEPTION-STATUS's value at 31 characters while COBOL-2023 words run to 63 (§2023:8.3.2.1) and the
    /// §2023:14.6.13.1.1 open-family suffixes are unbounded, so a level-3 name of 32..63 characters is LEGAL and
    /// indistinguishable from anything sharing its first 31 characters through that ONE function — checking,
    /// declarative selection and WHEN matching all use the full name (ExceptionState.LastName). The r1 width is
    /// implemented as written (EcFunctions.Status); this makes the collision visible at compile time instead of
    /// a documented-nowhere truncation (Phase-B F6). Below 2023 the word itself cannot reach here (the 31-char
    /// COBOL-2002 word limit rejects it first), so no edition guard is needed. One advisory per spelling —
    /// the same name legitimately appears at TURN + RAISE + USE in one program.</summary>
    /// <returns><see langword="false"/> when the name was REFUSED (a declined module whose row's descriptor
    /// <see cref="EditionContext.Refuses"/> it: EC-SCREEN always) — every caller must treat that as an unresolved name. An
    /// accepted row (a Warning row) is named and returns
    /// <see langword="true"/>.</returns>
    public static bool Advise(EditionContext edition, EcInfo info, string where = "exception-name")
    {
        // ⛔ EVERY DECLINED MODULE'S EXCEPTION-NAME REFUSAL LIVES HERE, NOT AT THE SIX WRITING SITES (each
        // module's Annex item names all six: the RAISING phrases of EXIT and GOBACK, the RAISING phrase of
        // the procedure division header, the USE statement, the WHEN phrase of PERFORM, RAISE, and the TURN
        // directive). Putting it in the resolution
        // funnel is what makes it cover all of them at once — and the header RAISING partition that calls Advise
        // DIRECTLY (RaisingPhrase.Partition) is exactly the arm a per-site check would miss
        // This is the shape the EC-LOCALE family has while A.4.9 is declined:
        // claiming that module and giving its names real raise sites removes its row.
        if (DeclinedModuleOf(info.Name) is { } declined && declined.Constructing?.Invoke(edition) != true)
        {
            // The row's descriptor decides under this compile's options, by the ONE rule EditionContext.Declined
            // reports with (EditionContext.Refuses), never by a local severity test and never by the annex that
            // lists the facility: an accepted name (a Warning row) is named and resolves; a refused one is named and does not.
            if (edition.Refuses(declined.Descriptor))
            {
                edition.Declined(declined.Descriptor,
                    $"the exception-name {info.Name} of {declined.Facility} ({declined.Annex(edition.Edition)}), written in "
                    + $"{where} — no statement in this implementation can set that condition, so checking for "
                    + "it, declaring a handler for it or matching it would be unreachable, and "
                    + $"{declined.Documentation} records the decline. {declined.License(edition.Edition)}, but not "
                    + "ACCEPTING it");
                return false;
            }
            edition.Declined(declined.Descriptor,
                $"the exception-name {info.Name} of {declined.Facility} ({declined.Annex(edition.Edition)}), written in "
                + $"{where}, is accepted, but no statement of that facility sets the condition here, so it "
                + $"exists only when a RAISE statement raises it ({declined.License(edition.Edition)}); "
                + $"{declined.Documentation} records the decline");
        }
        if (info.Level != 3 || info.Name.Length <= 31) return true;
        if (edition.Records.Any(d =>
                d.Code == DiagnosticCatalog.EcNameWiderThanStatus.Code && d.Message.Contains(info.Name, StringComparison.Ordinal))) return true;
        edition.Warning(DiagnosticCatalog.EcNameWiderThanStatus,
            $"exception-name {info.Name} is {info.Name.Length} characters long; FUNCTION EXCEPTION-STATUS "
            + "returns a 31-character value (ISO §2023:15.33.3 r1), so this name and any other sharing its first 31 "
            + "characters are indistinguishable through that function (checking and declarative selection use "
            + "the full name)");
        return true;
    }
}
