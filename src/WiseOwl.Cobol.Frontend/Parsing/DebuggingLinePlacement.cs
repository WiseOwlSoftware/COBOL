// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;

namespace WiseOwl.Cobol.Frontend.Parsing;

/// <summary>
/// The paragraph a debugging line must follow, per edition. Each edition that has debugging lines says where
/// one may stand, and they name different paragraphs:
/// <list type="bullet">
/// <item>COBOL-85, §1985:VI.7.3: "A debugging line is only permitted in the separately compiled program after the
/// OBJECT-COMPUTER paragraph."</item>
/// <item>COBOL 2002, §2002:6.2.7 (either indicator): "A debugging line is permitted anywhere in a compilation unit after the
/// SOURCE-COMPUTER paragraph"; §2002:6.3.4 (free form) the same, "after the SOURCE-COMPUTER paragraph".</item>
/// </list>
/// COBOL 2014 removed debugging lines (§2014:E.2 item 19) and COBOL 2023 has none: there the line itself is the removed
/// construct (COBOL0902, an error, or under <c>--permissive</c> a warning), and no placement rule is asked, so
/// <see cref="DebuggingLinePlacements.At"/> answers null. A unit that has no such paragraph has nowhere "after" it in its Environment Division, and its
/// first place left is its Data or Procedure Division (<see cref="DebuggingLineRewriter"/> reads the same for both paragraphs).
/// </summary>
public enum DebuggingLinePlacement
{
    /// <summary>After the end of the unit's OBJECT-COMPUTER paragraph (§1985:VI.7.3; COBOL7060).</summary>
    AfterObjectComputer,

    /// <summary>After the end of the unit's SOURCE-COMPUTER paragraph (§2002:6.2.7, §2002:6.3.4; COBOL9469).</summary>
    AfterSourceComputer,
}

/// <summary>The edition's <see cref="DebuggingLinePlacement"/>: the one choice of the rule by edition.</summary>
public static class DebuggingLinePlacements
{
    /// <summary>The placement rule of <paramref name="edition"/>, or null where the edition has no debugging lines (removed from
    /// COBOL 2014: the removal gate is the diagnostic there, under <c>--permissive</c> too).</summary>
    public static DebuggingLinePlacement? At(EditionInfo edition) =>
        !ConstructRegistry.IsAvailable(edition, Constructs.DebuggingLineRemoved2014) ? null
        : edition.DebuggingLinesFollowObjectComputer ? DebuggingLinePlacement.AfterObjectComputer
        : DebuggingLinePlacement.AfterSourceComputer;
}
