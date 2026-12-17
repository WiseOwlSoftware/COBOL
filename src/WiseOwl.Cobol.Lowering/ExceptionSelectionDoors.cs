// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Lowering.Roslyn;

namespace WiseOwl.Cobol.Lowering;

using static WiseOwl.Cobol.Lowering.Emit.EmitText;

/// <summary>⛔ The text tests of the tier rule (<see cref="EmitFamilies.Doors"/>), for the object-oriented Format-3 PERFORM's text matcher (<c>ExceptionPerformDoors.cs</c>); they die with it.</summary>
internal static partial class ExceptionSelectionEmitter
{
    /// <summary>The C# test that selects <paramref name="s"/>, as text.</summary>
    public static string TestText(BoundExceptionSelector s) => Select(s,
        (left, right) => $"{left} && {right}",
        () => $"{RuntimeApi.Access.ExceptionCatalogIsIoName}(__ec)",
        () => $"__f == {FileKeyExpr(s.File!)}",
        () => $"__ec == {CsLiteral(s.Ec!)}",
        () => $"{RuntimeApi.Access.ExceptionCatalogUnderLevel2}(__ec, {CsLiteral(s.Ec!)})",
        () => "true");

    /// <summary>The C# test of a WHEN phrase's open-mode tier, as text.</summary>
    public static string OpenModeTestText(int modeIndex, int declaredModes) =>
        $"{RuntimeApi.Access.ExceptionCatalogIsIoName}(__ec) && __f is not null && {RuntimeApi.FileUseModeOf("__f", declaredModes)} == {modeIndex}";
}
