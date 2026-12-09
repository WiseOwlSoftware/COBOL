// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime;

/// <summary>⛔ THE RULES A CALL'S FAILED ACTIVATION CITES, AT THE EDITION THE CALL WAS COMPILED UNDER (kb/Work PB6712, PB6760; PB4950's
/// decision: a message issued for a program compiled at <c>--std 85</c> cites the 1985 rule). The activation boundary
/// (<see cref="ProgramTable.CallProgram"/>) has no edition of its own to choose a citation by, so the CALL site hands it the three it
/// can fail with, each chosen by the compiler's <c>EditionInfo.CiteRule</c> where the CALL is emitted (<c>CallEmitter.SiteRulesText</c>):
/// the program not located, the resources it needs not available, and the program already active without the RECURSIVE attribute,
/// and, for a call through a program-pointer, the pointer holding NULL.
/// A site that hands none (a COBOL-2023 CALL, a .NET host) is answered by COBOL-2023's rules, which are the
/// defaults below. At COBOL-85 the first two are one rule, §1985:X.5.2.4 GR3 ("the program specified by the CALL statement cannot be
/// made available for execution at that time"), and the third is §1985:X.5.2.4 GR15 ("a called program must not execute a CALL
/// statement that directly or indirectly calls the calling program").</summary>
/// <param name="notFound">The site's citation for the program not located, or null for COBOL-2023's.</param>
/// <param name="resources">The site's citation for the resources not available, or null for COBOL-2023's.</param>
/// <param name="recursiveCall">The site's citation for the active program without the RECURSIVE attribute, or null for COBOL-2023's.</param>
/// <param name="pointerNull">The site's citation for a program-pointer holding NULL, or null for COBOL-2023's (kb/Work PB6782).</param>
internal readonly struct CallSiteRules(string? notFound, string? resources, string? recursiveCall, string? pointerNull = null)
{
    /// <summary>The rule a CALL whose program cannot be located cites (§2023:14.9.4.4 GR3b by default).</summary>
    public string NotFound => notFound ?? "ISO §2023:14.9.4.4 GR3b — EC-PROGRAM-NOT-FOUND";

    /// <summary>The rule a CALL whose program's resources are not available cites (§2023:14.9.4.4 GR3c by default).</summary>
    public string Resources => resources ?? "ISO §2023:14.9.4.4 GR3c — EC-PROGRAM-RESOURCES";

    /// <summary>The rule a CALL of an active program without the RECURSIVE attribute cites (§2023:14.9.4.4 GR3f by default).</summary>
    public string RecursiveCall => recursiveCall ?? "ISO §2023:14.9.4.4 GR3f — EC-PROGRAM-RECURSIVE-CALL";

    /// <summary>The rule a CALL through a program-pointer holding the predefined address NULL cites (§2023:14.9.4.4 GR3b by default).</summary>
    public string PointerNull => pointerNull ?? "ISO §2023:14.9.4.4 GR3b — EC-PROGRAM-PTR-NULL";
}
