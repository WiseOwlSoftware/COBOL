// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Diagnostics.CodeAnalysis;

namespace WiseOwl.Cobol.Runtime.Control;

/// <summary>
/// The runtime's feature switches: what an application's trimmer or
/// native-AOT compiler may remove from the runtime.
/// </summary>
internal static class RuntimeFeatures
{
    /// <summary>The name of the switch, as an application states it in its <c>runtimeconfig.json</c>
    /// (<c>configProperties</c>) or, to have the trimmer and the AOT compiler act on it, as a
    /// <c>RuntimeHostConfigurationOption</c> with <c>Trim="true"</c>.</summary>
    internal const string DynamicProbeSwitch = "WiseOwl.Cobol.Runtime.DynamicProbe";

    /// <summary>Whether the run unit may locate a program the registered modules do not carry by loading a sibling module
    /// from the application directory (<c>ProgramTable.ProbeSiblingModule</c>), and stand in for a
    /// module the code names and the application does not have (<see cref="ModuleStandIns"/>), and search beside the application for one the CLR
    /// does not find (<see cref="SiblingAssemblies"/>). This covers the reflection the runtime holds (<c>AssemblyLoadContext.LoadFromAssemblyPath</c>,
    /// <c>LoadFromStream</c>, <c>Assembly.GetType(string)</c> and the <c>EnsureRegistered</c> member's lookup are the trim analyzer's IL2026 and
    /// IL2075 sites), and so it is the one thing a trimmed
    /// or native-AOT application removes. On unless the application switches it off: a trimmed publish that keeps it roots
    /// the whole runtime and the assemblies of the .NET library a compiled program names (<see cref="TrimmerRoots"/>; a callee found at run time may use any member of them); an application that publishes trimmed or
    /// ahead of time and composes its run unit itself (§2023:11.4) sets the switch false and the probe is removed, so a CALL no
    /// registered module answers is EC-PROGRAM-NOT-FOUND with the reason. A native-AOT application must set it false: the default
    /// does not follow <c>RuntimeFeature.IsDynamicCodeSupported</c> (a trimmed self-contained application throws
    /// <c>TypeLoadException</c> on it), and one that leaves it on finds no assembly loader by path, which the probe reports as
    /// that EC-PROGRAM-NOT-FOUND (<c>SiblingModuleProbe.ProbeFaultReason</c>).</summary>
    [FeatureSwitchDefinition(DynamicProbeSwitch)]
    internal static bool DynamicProbe =>
        !AppContext.TryGetSwitch(DynamicProbeSwitch, out bool configured) || configured;

    /// <summary>The assemblies a trimmed application that keeps <see cref="DynamicProbe"/> names in <c>TrimmerRootAssembly</c> items: the runtime, and the assemblies of the .NET
    /// library that compiled programs refer to, with the one those forward to. The trimmer removes from each what the application itself does not use, a type as
    /// basic as <c>System.Object</c>'s forward in <c>System.Runtime</c> included, and no assembly beside the application can then be loaded.</summary>
    internal static readonly string[] TrimmerRoots =
        ["WiseOwl.Cobol.Runtime", "System.Runtime", "System.Private.CoreLib", "System.Collections", "System.Console", "System.Linq", "System.Memory"];
}
