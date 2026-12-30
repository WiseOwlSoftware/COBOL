// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Runtime.Exceptions;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>
/// The one funnel for resolving a written exception-name, so that the unknown-name diagnostic (COBOL0711), the
/// introduction gate (COBOL0878) and the §2023:15.33 width advisory are the same wherever a name is written:
/// &gt;&gt;TURN, the Format 3 USE statement, the exception-checking PERFORM's WHEN list, and RAISE / EXIT-GOBACK
/// RAISING.
///
/// <para>The procedure-division-header RAISING phrase (§2023:14.2.2 SR7, program, function and METHOD-ID headers
/// alike, through the one partition <c>RaisingPhrase.Partition</c>) resolves through
/// <see cref="ExceptionCatalog.TryGet"/> itself because an unresolved word may legally be a class-name or an
/// interface-name there (SR8/SR9), it calls <see cref="Advise"/> directly on the names it accepts.</para>
/// </summary>
internal static class EcNameResolution
{
    /// <summary>The level-2 name of the VALIDATE facility's exception-names (§2023:14.6.13.1.6 Table 13).</summary>
    private const string ValidateFamily = "EC-VALIDATE";

    /// <summary>Resolve a written exception-name: COBOL0711 when it is neither in the §2023:14.6.13.1 catalog nor
    /// a valid EC-USER- name; optionally COBOL0710 when a level-1/-2 name stands where
    /// only level-3 is legal (the RAISE/RAISING contexts, checked before the introduction gate so the level
    /// error keeps priority for a level-2 name of a later family); COBOL0878 when the name's family postdates
    /// the targeted edition. Otherwise <see cref="Advise"/> adds the obsolete-element warning and the §2023:15.33 width advisory.
    /// <para><paramref name="level3"/> is the RAISING site, not a bool, because the rule it enforces has a
    /// different ordinal in each of the three statements that reach here (EXIT §2023:14.9.14.3 SR3 · GOBACK
    /// §2023:14.9.18.3 SR2 · RAISE §2023:14.9.29.3 SR1) and this one message prints it, see <see cref="EcRaiseSite"/>.</para></summary>
    public static bool TryResolve(EditionContext edition, string raw, string where, out EcInfo info,
        EcRaiseSite? level3 = null)
    {
        // The SR2 rule itself (is it a name, does the edition have it) is ExceptionNameRule's: the front end's
        // >>TURN stage asks the same two questions, and an omitted conditional-compilation branch never reaches
        // this binder.
        if (!ExceptionNameRule.TryGet(raw, where, edition.Edition, out info, out var unknown))
        {
            edition.Error(unknown);
            return false;
        }
        // The EC-LOCALE family (Annex A.4.9 item 1) is legal here: the locale module is claimed, so EC-LOCALE-MISSING,
        // EC-LOCALE-INVALID-PTR and EC-LOCALE-INCOMPATIBLE have live raise sites (SET LOCALE §2023:14.9.39.4 GR24 / GR21;
        // the IS LOCALE sequence §2023:8.8.4.2.11), so a program can >>TURN them on, name them in a USE declarative, or match
        // them in a WHEN phrase, as it can EC-ORDER-NOT-SUPPORTED. Refusing a name whose condition
        // this compiler raises would make the condition unobservable. The EC-SCREEN family is legal the same way: the screen
        // module is claimed (Annex A.4.2 item 10), and the ACCEPT and DISPLAY screen statements raise its names.
        if (level3 is { } site && info.Level != 3)
        {
            edition.Error(DiagnosticArms.RaisedExceptionNameNotLevel3.ExceptionNameLevelNameOnlyLevel, where, info.Name, info.Level,
                site.Citation(edition.Edition, EcRaiseRule.Level3));
            return false;
        }
        if (ExceptionNameRule.Window(info, edition.DialectLevel, where) is { } later)
        {
            edition.Error(later);
            return false;
        }
        return Advise(edition, info, where);
    }

    /// <summary>The binder half of a name the front end already resolved (<c>&gt;&gt;TURN</c>: the directive stage
    /// reports the §2023:7.3.25.3 SR2 diagnostics itself, compiled or omitted): look the canonical name up
    /// again for its row and apply <see cref="Advise"/>, which is policy and not syntax (the obsolete-element warning and the
    /// §2023:15.33 width advisory). A name the stage let through always resolves; one that does not is a broken hand-off,
    /// never a user error, so it throws rather than vanish.</summary>
    public static bool AdviseResolved(EditionContext edition, string resolvedName, string where, out EcInfo info)
    {
        if (!ExceptionNameRule.TryGet(resolvedName, where, edition.Edition, out info, out var violation))
            throw new InvalidOperationException(
                $"{where}: the front end handed the binder an exception-name it never resolved: {violation.In(edition.Edition)}");
        return Advise(edition, info, where);
    }

    /// <summary>The warnings a legal exception-name draws where it is written: the obsolete-element warning and the width advisory.
    /// <para>The names of the VALIDATE facility, EC-VALIDATE and every name under it, "are an obsolete feature" at COBOL-2023
    /// (§2023:14.6.13.1.6, the note to Table 13; §2023:F.2 item 5), so each use draws the warning §2023:4.2.13 requires (COBOL0903,
    /// <see cref="Constructs.EcValidateNames2002"/>). COBOL-85 has no exception-name: the construct that writes one is refused there
    /// by its own gate, so the row is not asked a second time (as <see cref="ExceptionNameRule.Window"/> is not). EC-ALL covers
    /// the family without naming it and draws nothing.</para>
    /// <para>The §2023:15.33 width advisory (COBOL1636, Warning, legal source stays legal): §2023:15.33.3 RV1 fixes
    /// FUNCTION EXCEPTION-STATUS's value at 31 characters while COBOL-2023 words run to 63 (§2023:8.3.2.1) and the
    /// §2023:14.6.13.1.1 open-family suffixes are unbounded, so a level-3 name of 32..63 characters is legal and
    /// indistinguishable from anything sharing its first 31 characters through that one function, checking,
    /// declarative selection and WHEN matching all use the full name (LastExceptionStatus.Name). The r1 width is
    /// implemented as written (EcFunctions.Status); this makes the collision visible at compile time instead of
    /// a silent truncation. Below 2023 the word itself cannot reach here (the 31-char
    /// COBOL-2002 word limit rejects it first), so no edition guard is needed. One advisory per spelling:
    /// the same name legitimately appears at TURN + RAISE + USE in one program.</para></summary>
    /// <returns><see langword="true"/>: every exception-name of the edition in force belongs to a module this implementation
    /// claims, so the advisory refuses none.</returns>
    public static bool Advise(EditionContext edition, EcInfo info, string where = "exception-name")
    {
        if ((info.Level2Parent ?? info.Name) is ValidateFamily && edition.Edition.HasExceptionConditions)
            ConstructRegistry.Check(edition.Edition, edition.Sink, Constructs.EcValidateNames2002, $"{where} {info.Name}");
        if (info.Level != 3 || info.Name.Length <= 31) return true;
        if (edition.Records.Any(d =>
                d.Code == DiagnosticCatalog.EcNameWiderThanStatus.Code && d.Message.Contains(info.Name, StringComparison.Ordinal))) return true;
        edition.Warning(DiagnosticArms.EcNameWiderThanStatus.ExceptionNameCharactersLongFunctionException, info.Name, info.Name.Length);
        return true;
    }
}
