// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.Repository;

/// <summary>
/// The assembly-level record every compiled COBOL module carries (docs/rearchitecture/DESIGN-external-repository.md
/// §2023:6.2): the versions it was compiled against and the registrar that registers its programs into a
/// run unit. The run-time probe reads it to find the module's one registration member,
/// <c>__CobolModule.EnsureRegistered()</c>, without guessing a type name, and refuses a module whose versions differ
/// from the running runtime's (<see cref="RuntimeAbi.Skew"/>).
/// <para>Like every attribute of the repository schema it is <c>sealed</c>, not inherited, takes its identity in one
/// constructor and every other fact as a named property of a primitive or <c>string</c> type, and references no
/// <c>System.Type</c>, so a reader decodes it from metadata without loading the assembly (§6).</para>
/// </summary>
/// <param name="schemaVersion">The repository schema this record follows (§6.6).</param>
/// <param name="runtimeVersion">The WiseOwl COBOL runtime version the module was compiled against
/// (<see cref="RuntimeAbi.Version"/> at its compile).</param>
/// <param name="callAbi">The boundary layout the module was compiled for (<see cref="RuntimeAbi.CallAbi"/> at its
/// compile).</param>
[method: GeneratedCodeCallable]
[GeneratedCodeCallable]
[AttributeUsage(AttributeTargets.Assembly, Inherited = false, AllowMultiple = false)]
public sealed class CobolRepositoryAttribute(int schemaVersion, string runtimeVersion, int callAbi) : Attribute
{
    /// <summary>The schema version the compiler writes today (§6.6). A reader implements exactly one version. Version 2
    /// adds <see cref="Units"/>, <see cref="HasSignatures"/>, <see cref="CompilerVersion"/> and
    /// <see cref="Edition"/> to version 1's <see cref="Registrar"/> and the unit and description attributes; no compatibility
    /// layer reads version 1, whose cure is recompiling. Version 3 records a class's every superclass
    /// (<see cref="CobolUnitAttribute.Superclasses"/>, which replaced version 2's one <c>BaseIdentity</c>) and whether it is
    /// carried (<see cref="CobolUnitAttribute.Carried"/>); no layer reads version 2 either. Version 4 is the SUPER
    /// contract: a published class's types render every method under its non-virtual SUPER target name and declare a virtual SUPER
    /// entry per unqualified SUPER search, which an importing module calls and overrides, and a class records the superclass its
    /// type derives from (<see cref="CobolUnitAttribute.EmittedBase"/>); a version-3 module has neither, and no layer reads it. Version 5 carries
    /// definitions: a skeleton's source and compile state move to <see cref="CobolDefinitionAttribute"/>, which a published class that is not
    /// FINAL also carries under <c>--repository-definitions on</c>, and every such class is <see cref="CobolUnitAttribute.Carried"/>
    /// (referenced through its class interfaces); no layer reads version 4. Version 6 records USAGE COMPUTATIONAL as its own
    /// <see cref="RepositoryUsage.Computational"/>, which version 5 recorded as <see cref="RepositoryUsage.Binary"/>; no layer
    /// reads version 5. Version 7 records
    /// <see cref="SignEncoding"/>, which version 6 did not say; no layer reads version 6.</summary>
    public const int CurrentSchemaVersion = 7;

    /// <summary>The repository schema this record follows.</summary>
    public int SchemaVersion { get; } = schemaVersion;

    /// <summary>The runtime version the module was compiled against.</summary>
    public string RuntimeVersion { get; } = runtimeVersion;

    /// <summary>The boundary layout the module was compiled for.</summary>
    public int CallAbi { get; } = callAbi;

    /// <summary>The full CLR name of the module's registrar type (<c>Cobol.&lt;S&gt;.__CobolModule</c>), whose public
    /// static <c>EnsureRegistered()</c> registers the module's programs into the current run unit (§2023:4.5, §2023:11.2).</summary>
    public string? Registrar { get; set; }

    /// <summary>The version of the compiler that wrote the module. Named in diagnostics, never compared (§2023:5.4 item 2).</summary>
    public string? CompilerVersion { get; set; }

    /// <summary>The ISO edition the module was compiled for (85, 2002, 2014 or 2023); 0 when the record does not say.
    /// Named in diagnostics, never compared (§2023:5.4 item 2).</summary>
    public int Edition { get; set; }

    /// <summary>Whether the module carries the signature attributes a later compilation binds against (§2023:7.1): true only
    /// for a build with <c>--repository-update on</c>. A module without them still runs and is locatable by name through
    /// <see cref="Units"/>; no later compilation can bind against it (REPO-8).</summary>
    public bool HasSignatures { get; set; }

    /// <summary>The over-punch convention the module was compiled with (<c>--sign-encoding</c>), written exactly when the module holds a
    /// numeric item whose operational sign shares a character position with a digit (ISO §2023:13.18.52.4 GR4): a run unit has one
    /// (<see cref="ModuleRepresentation"/>), so a compilation that holds such items under the other convention refuses the entry.</summary>
    public SignEncoding SignEncoding { get; set; }

    /// <summary>The index of every unit the assembly publishes, one element per unit in the record order of §2023:6.5, each
    /// <c>&lt;kind&gt;:&lt;externalized name&gt;:&lt;word&gt;</c> (§2023:5.4 item 3; <see cref="RepositoryIndex.EncodeUnit"/> writes it and
    /// <see cref="RepositoryIndex.TryDecodeUnit"/> reads it, the one definition of the encoding). A null array is an index
    /// that lists nothing.</summary>
    public string[]? Units { get; set; }
}
