// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Lowering.Roslyn;

/// <summary>
/// The one spelling of the program class's own fields that other units' trees reach: the field that declares a member and every tree that reads it name it here, so the
/// declaration and the reads cannot drift apart (<see cref="LocalNames"/> is the same rule for a method's locals).
/// </summary>
internal static class MemberNames
{
    /// <summary>The name of a contained program class's field that holds its directly containing program's instance, where GLOBAL storage, a GLOBAL report's engine and a
    /// USE GLOBAL declarative live (§2023:13.18.27.4 GR2): <c>ProgramClassEmitter</c> declares it and every walk out of a contained program reads it.</summary>
    public const string OuterField = "__outer";

    /// <summary>The name of the field of a program class three or more levels inside others that holds the instance of a containing program farther out (<see cref="ContainerWalk"/>).</summary>
    public const string FartherField = "__farther";

    /// <summary>The name of the engine field of the report at <paramref name="reportIndex"/> (<c>ReportModel.CsIndex</c>), a member of its declaring program's class: a GLOBAL
    /// report (§2023:13.18.27.4 GR2) is one engine, owned by the program that declares it and reached from a contained program through <see cref="OuterField"/>.</summary>
    public static string ReportEngineField(int reportIndex) => $"__RPT_{reportIndex}";

    /// <summary>The name of the field of a unit's static storage (<see cref="StaticStorage"/>) that holds the state of the report at <paramref name="reportIndex"/>
    /// (<c>DataBindResult.UnitStaticWs</c>: a function, a recursive program). The report is a static item with its file connector (§2023:8.6.4), and
    /// each activation's engine is constructed over this one state.</summary>
    public static string ReportStateField(int reportIndex) => $"__RPT_{reportIndex}_State";

    /// <summary>The name of the engine field of the screen record numbered <paramref name="ordinal"/> (<c>ScreenModel.Ordinal</c>), a member of its declaring program's
    /// class: a GLOBAL screen record (§2023:13.18.27.4 GR2) is one engine, reached from a contained program through <see cref="OuterField"/>. The record's generated
    /// methods take the same stem (<see cref="ScreenMethod"/>).</summary>
    public static string ScreenEngineField(int ordinal) => $"__SCR_{ordinal}";

    /// <summary>The name of the method <paramref name="role"/> (Load, Store, Consistent, Operand, Unchanged) of the screen record numbered <paramref name="ordinal"/>.</summary>
    public static string ScreenMethod(int ordinal, string role) => $"__SCR_{ordinal}_{role}";

    /// <summary>The name of the class, nested in its unit's, of the unit's static items: one object in a run unit (<see cref="StaticStorage"/>, §2023:8.6.4).</summary>
    public const string StaticStorageClass = "__Statics";

    /// <summary>The name of the field of a unit's instance that holds the unit's object of <see cref="StaticStorageClass"/>.</summary>
    public const string StaticStorageField = "__statics";

    /// <summary>The name of the guard of a unit's one registration of its file connectors: a field of the storage the connectors belong to, the unit's static storage
    /// (<see cref="StaticStorageClass"/>) or its instance.</summary>
    public const string FilesRegisteredField = "__filesRegistered";

    /// <summary>The name of the field of a unit's static storage (<see cref="StaticStorage"/>) that holds the attribute settings of the screen record numbered
    /// <paramref name="ordinal"/> (<c>DataBindResult.UnitStaticWs</c>: a function, a recursive program). The attributes of screen items are static items
    /// (§2023:8.6.4), one copy in the run unit, and each activation's engine reads this one.</summary>
    public static string ScreenAttributesField(int ordinal) => $"__SCR_{ordinal}_Attributes";
}
