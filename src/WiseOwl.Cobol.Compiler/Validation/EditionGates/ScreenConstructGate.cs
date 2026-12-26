// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Validation.EditionGates;

/// <summary>The edition gate of <c>CobolScreen.g4</c>: the SCREEN SECTION.</summary>
internal sealed class ScreenConstructGate(ConformanceWalk walk) : ConstructGate(walk)
{
    /// <inheritdoc/>
    public override void Register(ConstructGateMap map)
    {
        map.On<CobolParserCore.ScreenSectionContext>(CheckScreenSection);
    }

    /// <summary>The SCREEN SECTION (ISO §2023:13.9; §2002:13.8), a COBOL-2002 introduction. A screen description entry has no
    /// other context, so this one gate answers for every entry and clause of the section: below 2002 the binder binds none of
    /// them and the walk does not enter them.</summary>
    private Descent CheckScreenSection(CobolParserCore.ScreenSectionContext ctx)
    {
        Check(Constructs.ScreenSection2002, "the SCREEN SECTION");
        return ConstructRegistry.GateErrorCodeAt(Edition, Constructs.ScreenSection2002) is null ? Descent.Children : Descent.None;
    }
}
