// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Diagnostics.CodeAnalysis;
using System.Reflection;

namespace WiseOwl.Cobol.Runtime.Control;

/// <summary>The run-time locate step for a name no registered module carries (the
/// implementor-defined part of ISO §2023:14.9.4.4 GR3b and §2023:8.4.3.2.4 GR6b): the one reader of
/// <see cref="RuntimeFeatures.DynamicProbe"/> for a CALL, and the memo of every name it probed and why
/// a probe failed, which every not-found message carries (<see cref="NotLocatedReason"/>). A module it finds registers
/// through its one registration member into the run unit's <see cref="ProgramCatalog"/>.</summary>
internal sealed class SiblingModuleProbe(ProgramCatalog catalog)
{
    private readonly HashSet<string> _probedNames = new(ExternalizedNames.Comparer);
    /// <summary>Why the probe could not supply a name (a load failure, a module with no registrar, a refused module),
    /// keyed by <see cref="ProbeKey"/>, the externalized name and the kind of unit the lookup asked for: a program lookup and a function lookup of one name are two probes with two reasons ("does not carry the
    /// program X" is not "does not carry the function X"), and CALL and SET … TO ENTRY, which look up a program the
    /// same way, share one. Appended to the EC-PROGRAM-NOT-FOUND / EC-FUNCTION-NOT-FOUND message by every path that
    /// reports a miss (<see cref="NotLocatedReason"/>), so a module that is present but unusable is diagnosable
    /// rather than silent.</summary>
    private readonly Dictionary<string, string> _probeFailure = new(ExternalizedNames.Comparer);

    /// <summary>Ask the <see cref="Repository.RepositoryLocator"/> for the unit in <see cref="AppContext.BaseDirectory"/> (the
    /// file named after it first, then the directory's index, so a program whose assembly is not named after it is found too),
    /// read its record before anything is loaded, refuse a collision or a version skew with its reason, and only then load the
    /// assembly into the default <see cref="System.Runtime.Loader.AssemblyLoadContext"/> and invoke the <c>EnsureRegistered()</c>
    /// of the registrar the record names, the module's one way in (<see cref="ProgramCatalog.RegisterModule"/>).
    /// <para>Returns true when the module registered <paramref name="name"/> (the caller re-resolves). Every other
    /// outcome is false with its reason recorded, which the EC-PROGRAM-NOT-FOUND / EC-FUNCTION-NOT-FOUND message carries: no
    /// such file is the plain miss (no reason); a file that does not load, a module with no record, another schema, no
    /// registrar, a version skew, a collision, a registrar that fails (every registrar fault is
    /// <see cref="ProgramCatalog.RegisterModule"/>'s EC-PROGRAM-NOT-FOUND), or a module that does not carry the name. None
    /// escapes the activation: "not located" is the CALL's condition (§2023:14.9.4.4 GR3b). Probed names are cached, hit or
    /// miss: one probe per name and kind per run unit. With <see cref="RuntimeFeatures.DynamicProbe"/> off (a trimmed or
    /// native-AOT application, which composes its run unit itself, §2023:11.4) nothing is loaded and the reason says so.</para></summary>
    public bool TryRegister(string name, bool wantFunction)
    {
        if (!_probedNames.Add(ProbeKey(name, wantFunction))) return false;
        if (RuntimeFeatures.DynamicProbe) return LocateSiblingModule(name, wantFunction);
        return ProbeFailed(name, wantFunction,
            "the dynamic probe is disabled (trimmed or ahead-of-time application): the host registers every module it composes");
    }

    // Reflection, reached only when RuntimeFeatures.DynamicProbe is on:
    // the trimmer removes this method when an application switches the feature off, and an application that keeps it roots the
    // whole runtime and the .NET library's assemblies a program names (RuntimeFeatures.TrimmerRoots), so no member the located callee uses can have been trimmed. FeatureGuard(RequiresUnreferencedCode) cannot
    // state that to the analyzer (IL4000 refuses every body a runtime-configured switch can have), hence the suppression.
    [UnconditionalSuppressMessage("Trimming", "IL2026", Justification = "Behind RuntimeFeatures.DynamicProbe; an application that keeps the probe roots RuntimeFeatures.TrimmerRoots.")]
    [UnconditionalSuppressMessage("Trimming", "IL2075", Justification = "The registrar's type is found by the name its record gives; the callee is an untrimmed assembly deployed beside the application.")]
    private bool LocateSiblingModule(string name, bool wantFunction)
    {
        string kindWord = wantFunction ? "function" : "program";
        var found = Repository.RepositoryLocator.Find(AppContext.BaseDirectory,
            wantFunction ? Repository.RepositoryUnitKind.Function : Repository.RepositoryUnitKind.Program, name);
        if (found.Entry is not { } hit) return found.Reason is { } why && ProbeFailed(name, wantFunction, why);
        if (found.Collision is { } other)
            return ProbeFailed(name, wantFunction, $"'{hit.Path}' and '{other}' are different assemblies that both carry the {kindWord} {name}");
        if (Repository.RepositoryCompatibility.Skew(hit.SchemaVersion, hit.RuntimeVersion, hit.CallAbi) is { } skew)
            return ProbeFailed(name, wantFunction, $"'{hit.Path}': {skew}");
        if (ModuleStandIns.LateReason(hit.AssemblyName) is { } late) return ProbeFailed(name, wantFunction, $"'{hit.Path}': {late}");
        try
        {
            var asm = System.Runtime.Loader.AssemblyLoadContext.Default.LoadFromAssemblyPath(hit.Path);
            var ensure = string.IsNullOrEmpty(hit.Registrar) ? null
                : asm.GetType(hit.Registrar, throwOnError: true)!.GetMethod("EnsureRegistered", BindingFlags.Public | BindingFlags.Static, Type.EmptyTypes);
            if (ensure is null)
                return ProbeFailed(name, wantFunction, $"'{hit.Path}' has no registrar {(string.IsNullOrEmpty(hit.Registrar) ? "(none named)" : hit.Registrar)} with an EnsureRegistered() member");
            ensure.Invoke(null, null);   // → RegisterModule, the one way in
            return catalog.Outermost(name, wantFunction) is not null
                || ProbeFailed(name, wantFunction, $"'{hit.Path}' did not register the {kindWord} {name}");
        }
        catch (Exception e) when (ProbeFaultReason(hit.Path, e) is { } why)
        {
            return ProbeFailed(name, wantFunction, why);
        }
    }

    /// <summary>The reason a fault of the probe's load-and-register step is the CALL's "not located" condition (§2023:14.9.4.4 GR3b),
    /// or null when the fault is not one the probe classifies. IOException covers FileNotFoundException (a file removed between
    /// the listing and the load) and FileLoadException; a <see cref="ProgramCatalog.RegisterModule"/> refusal or a throwing
    /// registrar arrives as TargetInvocationException; ArgumentException is a registrar name Assembly.GetType cannot parse (a
    /// hand-made or damaged record); NotSupportedException (PlatformNotSupportedException included) is a platform with no assembly
    /// loader by path, a native-AOT application that left the <see cref="RuntimeFeatures.DynamicProbe"/> switch on, and its reason
    /// says what to do. A type or an assembly of the .NET library that is not there is what a trimmed application that did not root the library's assemblies
    /// gives (<see cref="RuntimeFeatures.TrimmerRoots"/>), and the reason says that.</summary>
    internal static string? ProbeFaultReason(string path, Exception e) => e switch
    {
        NotSupportedException => $"'{path}': this application cannot load an assembly by path (a native-AOT application): its host registers every module it composes and sets the switch {RuntimeFeatures.DynamicProbeSwitch} false",
        _ when IsPartOfTheNetLibrary(e.GetBaseException())
            => $"'{path}': {e.GetBaseException().Message.TrimEnd('.')}: the .NET library of this application does not have it; an application that is published trimmed and loads COBOL "
                + $"assemblies names {string.Join(", ", RuntimeFeatures.TrimmerRoots)} in TrimmerRootAssembly items, or registers the modules itself and sets the switch {RuntimeFeatures.DynamicProbeSwitch} false",
        _ when CodeLoadFaults.IsCodeLoadFailure(e) || e is System.IO.IOException or UnauthorizedAccessException or TargetInvocationException or ArgumentException
            => $"'{path}': {e.GetBaseException().Message}",
        _ => null,
    };

    /// <summary>Whether what <paramref name="absent"/> says is not there is a type or an assembly of the .NET library.</summary>
    private static bool IsPartOfTheNetLibrary(Exception absent) =>
        (absent switch { TypeLoadException type => type.TypeName, FileNotFoundException file => file.FileName, _ => null })?.StartsWith("System.", StringComparison.Ordinal) ?? false;

    /// <summary>The one key of the probe's two per-lookup tables (<see cref="_probedNames"/>, <see cref="_probeFailure"/>):
    /// the externalized name and the kind of unit asked for. §2023:8.4.6.3's first paragraph makes a
    /// program-name and a function-name different kinds of name, so a probe for one is not a probe for the other.</summary>
    private static string ProbeKey(string name, bool wantFunction) => $"{(wantFunction ? 'F' : 'P')}:{name}";

    private bool ProbeFailed(string name, bool wantFunction, string reason)
    {
        _probeFailure[ProbeKey(name, wantFunction)] = reason;
        return false;
    }

    /// <summary>The probe's reason a module beside the application could not supply <paramref name="name"/> as the kind
    /// of unit <paramref name="wantFunction"/> names, as a suffix for the not-found message the activation raises
    /// (empty when no module was found at all). The one source of that suffix for every not-found path: CALL, a
    /// function reference, and the three address-identifiers (<see cref="AddressNotLocated"/>).</summary>
    public string NotLocatedReason(string name, bool wantFunction) =>
        _probeFailure.TryGetValue(ProbeKey(ExternalizedNames.Form(name), wantFunction), out var reason)
            ? $"; the sibling module was not usable: {reason}" : "";

    /// <summary>The one wording of a miss on an address-identifier: ISO §2023:8.4.3.13.4 GR4 for a
    /// <c>PROGRAM</c> / <c>ENTRY</c> operand, §2023:8.4.3.12.4 GR4 for <c>FUNCTION</c> ("If the runtime system cannot locate
    /// the program [function], the EC-PROGRAM-NOT-FOUND [EC-FUNCTION-NOT-FOUND] exception condition is set to exist and
    /// the value of the address-identifier is the predefined address NULL") with the probe's reason, so every
    /// surface that raises it (<c>ADDRESS OF PROGRAM</c> as a CALL argument or an operand, <c>SET … TO ENTRY</c>,
    /// <c>ADDRESS OF FUNCTION</c>) tells the user why the module was not found.</summary>
    public string AddressNotLocated(string name, bool function) =>
        $"ADDRESS OF {(function ? "FUNCTION" : "PROGRAM")} '{ExternalizedNames.Form(name)}': "
        + $"the {(function ? "function" : "program")} could not be located{NotLocatedReason(name, function)}";

    /// <summary>The outermost unit a sibling module beside the application registers for <paramref name="name"/> (the
    /// implementor-defined locate step of ISO §2023:14.9.4.4 GR3b and §2023:8.4.3.2.4 GR6b):
    /// the module is found, loaded and registered, once per name and kind,
    /// and the unit is then looked up again among the outermost ones (§2023:8.4.6.3 SR3). Null when the probe supplied none,
    /// its reason recorded for the not-found message.</summary>
    internal ProgramNode? Outermost(string name, bool wantFunction) =>
        TryRegister(name, wantFunction) ? catalog.Outermost(name, wantFunction) : null;
}
