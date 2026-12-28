// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Runtime.Control;

/// <summary>
/// The two versions a compiled COBOL module and the runtime it runs on must agree on.
/// Each side of the activation boundary is
/// guarded by its own recorded version:
/// <list type="bullet">
///   <item><see cref="Version"/>, the runtime side: this assembly's <c>AssemblyVersion</c> (its project file), a
///     count of the interface's changes and not the version of the package. Its major changes exactly when the public surface (<c>PublicAPI.Shipped.txt</c>)
///     or a codec's image layout changes incompatibly.</item>
///   <item><see cref="CallAbi"/>, the compiler side (the boundary layout the runtime adopts): each boundary item's
///     crossing arm and carrier type, the profile and width a unit registers for it, and the BY VALUE landing. A
///     compiler-only change there keeps the runtime's major and still makes a new caller and an old callee disagree,
///     so it is its own integer.</item>
/// </list>
/// Every module records both, as compiled against, in its <c>[assembly: CobolRepository(…)]</c> and in its
/// <c>__CobolModule.EnsureRegistered()</c>; <see cref="ProgramTable.RegisterModule(string, string, int, Action, Action[])"/> refuses a module whose major or
/// call ABI differs or whose minor is newer (<see cref="Skew"/>), however the module is reached. <c>RuntimeAbiPinDriftTests</c> pins both
/// beside the hash of the public surface and of the boundary-layout fixture, so neither half changes without its bump.
/// </summary>
public static class RuntimeAbi
{
    /// <summary>The runtime's own version: this assembly's <c>AssemblyVersion</c>.</summary>
    public static Version Version { get; } = typeof(RuntimeAbi).Assembly.GetName().Version
        ?? throw new InvalidOperationException("the Wise Owl COBOL runtime assembly carries no AssemblyVersion");

    /// <summary>The boundary layout this runtime adopts (§2023:15.4). Bumped whenever a compiler-side crossing decision
    /// changes: <c>ActivationCrossing.Of</c> (the compiler's one crossing classifier), <c>ActivatedFormalEmitter.FormalCarrierTreeType</c>, the
    /// profile and width <c>BoundaryItemNodes.RegisterFormal</c> / <c>RegisteredReturning</c> register, the BY VALUE
    /// landing's arguments, or the text a description carries for the relations to compare.
    /// <para>A property, never a <c>const</c>: a constant's value is part of the shipped public surface the runtime major
    /// guards, so every call-ABI bump would move the runtime's public-API hash too and the two counters could not move apart.
    /// No module reads this member; a module records the number it was compiled with.</para></summary>
    public static int CallAbi { get; } = 11;

    /// <summary>Why a module compiled against <paramref name="runtimeVersion"/> and <paramref name="callAbi"/> cannot
    /// run on this runtime, or null when it can: the runtime major must equal this runtime's (a different major is a
    /// changed public surface or image layout, met later as a <c>MissingMethodException</c> inside the callee or as
    /// argument images the two sides lay out differently), its minor must not be newer than this runtime's (each added
    /// public member raises it, and a module may use the member), and the call ABI must equal <see cref="CallAbi"/>.</summary>
    /// <param name="runtimeVersion">The version of the runtime assembly the module was compiled against.</param>
    /// <param name="callAbi">The value <see cref="CallAbi"/> had there.</param>
    public static string? Skew(string runtimeVersion, int callAbi)
    {
        if (!System.Version.TryParse(runtimeVersion, out var compiled))
            return $"it records the runtime version '{runtimeVersion}', which is not a version";
        if (compiled.Major != Version.Major)
            return $"it was compiled against interface {compiled} of the Wise Owl COBOL runtime, and this run unit's runtime has interface {Version} (a different major version): compile it again with this runtime's compiler";
        if (compiled.Minor > Version.Minor)
            return $"it was compiled against interface {compiled} of the Wise Owl COBOL runtime, and this run unit's runtime has the older interface {Version}, which can lack what it uses: run it with the runtime library of the compiler that compiled it, or compile it again with this runtime's compiler";
        if (callAbi != CallAbi)
            return $"it was compiled for call ABI {callAbi}, and this runtime adopts call ABI {CallAbi}";
        return null;
    }
}
