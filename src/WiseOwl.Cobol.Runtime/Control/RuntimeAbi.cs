// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime;

/// <summary>
/// The two versions a compiled COBOL module and the runtime it runs on must agree on
/// (docs/rearchitecture/DESIGN-external-repository.md §15.4). Each side of the activation boundary is
/// guarded by its own recorded version:
/// <list type="bullet">
///   <item><see cref="Version"/> — the RUNTIME side: this assembly's <c>AssemblyVersion</c> (the package version,
///     <c>Directory.Build.props</c>). Its MAJOR changes exactly when the public surface (<c>PublicAPI.Shipped.txt</c>)
///     or a codec's image layout changes incompatibly.</item>
///   <item><see cref="CallAbi"/> — the COMPILER side: the boundary layout the runtime adopts — each boundary item's
///     crossing arm and carrier type, the profile and width a unit registers for it, and the BY VALUE landing. A
///     compiler-only change there keeps the runtime's major and still makes a new caller and an old callee disagree,
///     so it is its own integer.</item>
/// </list>
/// Every module records both, as compiled against, in its <c>[assembly: CobolRepository(…)]</c> and in its
/// <c>__CobolModule.EnsureRegistered()</c>; <see cref="ProgramTable.RegisterModule"/> refuses a module whose major or
/// call ABI differs (<see cref="Skew"/>), however the module is reached. <c>RuntimeAbiPinDriftTests</c> pins both
/// beside the hash of the public surface and of the boundary-layout fixture, so neither half changes without its bump.
/// </summary>
public static class RuntimeAbi
{
    /// <summary>The runtime's own version: this assembly's <c>AssemblyVersion</c>.</summary>
    public static Version Version { get; } = typeof(RuntimeAbi).Assembly.GetName().Version
        ?? throw new InvalidOperationException("the WiseOwl COBOL runtime assembly carries no AssemblyVersion");

    /// <summary>The boundary layout this runtime adopts (§2023:15.4). Bumped whenever a compiler-side crossing decision
    /// changes: <c>ActivationCrossing.Of</c> (the compiler's one crossing classifier), <c>ActivatedFormalEmitter.FormalCarrierType</c>, the
    /// profile and width <c>CallEmitter.RegisterFormal</c> / <c>RegisteredReturning</c> register, the BY VALUE
    /// landing's arguments, or the text a description carries for the relations to compare (3: a restricted pointer's
    /// canonical signature identity and the DYNAMIC LENGTH structure's definition key; 4: a restricted
    /// prototype pointer's USAGE clause by the prototype it names, its signature class moved to the content restriction,
    /// and the pointer's §2023:8.5.3.1 type; 6: a prototype's signature identity describes a restricted
    /// pointer formal by the prototype its TO phrase names, so every content restriction whose signature holds one is
    /// spelled anew; 8: the BY CONTENT argument of a group whose OCCURS DEPENDING ON table is packed bits crosses at the
    /// length of its occurrences in use; 9: a method's formal, RETURNING item and property accessor cross in the form their description gives,
    /// <c>ActivationCrossing.MethodCrossesAsCharacters</c>, whatever the method stores, and the box of a universal INVOKE holds that form; 10: a module that holds an item with an over-punched
    /// sign states its sign encoding at its registration, <see cref="ModuleRepresentation"/>, and one that states none holds none).
    /// <para>A property, never a <c>const</c>: a constant's value is part of the shipped public surface the runtime major
    /// guards, so every call-ABI bump moved the runtime's public-API hash too and the two counters could not move apart.
    /// No module reads this member; a module records the number it was compiled with.</para></summary>
    public static int CallAbi { get; } = 10;

    /// <summary>Why a module compiled against <paramref name="runtimeVersion"/> and <paramref name="callAbi"/> cannot
    /// run on this runtime, or null when it can: the runtime MAJOR must equal this runtime's (a different major is a
    /// changed public surface or image layout, met later as a <c>MissingMethodException</c> inside the callee or as
    /// argument images the two sides lay out differently) and the call ABI must equal <see cref="CallAbi"/>. A minor,
    /// build or revision difference is compatible by the .NET versioning rule.</summary>
    public static string? Skew(string runtimeVersion, int callAbi)
    {
        if (!System.Version.TryParse(runtimeVersion, out var compiled))
            return $"it records the runtime version '{runtimeVersion}', which is not a version";
        if (compiled.Major != Version.Major)
            return $"it was compiled against WiseOwl COBOL runtime {compiled}, and this run unit runs runtime {Version} (a different major version)";
        if (callAbi != CallAbi)
            return $"it was compiled for call ABI {callAbi}, and this runtime adopts call ABI {CallAbi}";
        return null;
    }
}
