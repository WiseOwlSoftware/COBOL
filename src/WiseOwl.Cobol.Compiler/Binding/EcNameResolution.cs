// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Runtime.Exceptions;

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
    /// the targeted edition. Otherwise <see cref="Advise"/> adds the §2023:15.33 width advisory.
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
        // this compiler raises would make the condition unobservable. The EC-SCREEN family is legal the same way: the screen
        // module is claimed (Annex A.4.2 item 10), and the ACCEPT and DISPLAY screen statements raise its names.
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
    /// again for its row and apply <see cref="Advise"/>, which is policy and not syntax (the §2023:15.33 width advisory). A name the stage let through always resolves; one that does not is a broken hand-off,
    /// never a user error, so it throws rather than vanish.</summary>
    public static bool AdviseResolved(EditionContext edition, string resolvedName, string where, out EcInfo info)
    {
        if (!ExceptionNameRule.TryGet(resolvedName, where, edition.Edition, out info, out var violation))
            throw new InvalidOperationException(
                $"{where}: the front end handed the binder an exception-name it never resolved: {violation.Message}");
        return Advise(edition, info, where);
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
    /// <returns><see langword="true"/>: every exception-name of the edition in force belongs to a module this implementation
    /// claims, so the advisory refuses none.</returns>
    public static bool Advise(EditionContext edition, EcInfo info, string where = "exception-name")
    {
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
