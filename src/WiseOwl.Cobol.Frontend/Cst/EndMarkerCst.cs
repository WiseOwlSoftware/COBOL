// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Frontend.Cst;

using Core = CobolParserCore;

/// <summary>The end marker of a program or function definition as the source writes it. Where the source forgot one the tree holds the marker the parse was given in its place
/// (<see cref="MissingProgramMarkers"/>), and to every rule about markers that unit has none.</summary>
public static class EndMarkerCst
{
    /// <summary>The end marker <paramref name="unit"/> writes, or null.</summary>
    public static Core.EndProgramHeaderContext? WrittenEnd(this Core.ProgramUnitContext unit) => Written(unit.endProgramHeader());

    /// <summary>The end marker the contained program <paramref name="unit"/> writes, or null.</summary>
    public static Core.EndProgramHeaderContext? WrittenEnd(this Core.NestedProgramContext unit) => Written(unit.endProgramHeader());

    private static Core.EndProgramHeaderContext? Written(Core.EndProgramHeaderContext? end) =>
        end?.Start is { } start && VirtualTokens.IsVirtual(start) ? null : end;
}
