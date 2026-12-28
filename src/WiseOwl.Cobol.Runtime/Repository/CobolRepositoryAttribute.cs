// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Values.Numeric;

namespace WiseOwl.Cobol.Runtime.Repository;

/// <summary>
/// The assembly-level record every compiled COBOL module carries:
/// the versions it was compiled against and the registrar that registers its programs into a
/// run unit. The run-time probe reads it to find the module's one registration member,
/// <c>__CobolModule.EnsureRegistered()</c>, without guessing a type name, and refuses a module whose versions differ
/// from the running runtime's (<see cref="RuntimeAbi.Skew"/>).
/// <para>Like every attribute of the repository schema it is <c>sealed</c>, not inherited, takes its identity in one
/// constructor and every other fact as a named property of a primitive or <c>string</c> type, and references no
/// <c>System.Type</c>, so a reader decodes it from metadata without loading the assembly.</para>
/// </summary>
/// <param name="schemaVersion">The repository schema this record follows.</param>
/// <param name="runtimeVersion">The WiseOwl COBOL runtime version the module was compiled against
/// (<see cref="RuntimeAbi.Version"/> at its compile).</param>
/// <param name="callAbi">The boundary layout the module was compiled for (<see cref="RuntimeAbi.CallAbi"/> at its
/// compile).</param>
[method: GeneratedCodeCallable]
[GeneratedCodeCallable]
[AttributeUsage(AttributeTargets.Assembly, Inherited = false, AllowMultiple = false)]
public sealed class CobolRepositoryAttribute(int schemaVersion, string runtimeVersion, int callAbi) : Attribute
{
    /// <summary>The schema version the compiler writes. A reader implements exactly this version, and no compatibility layer reads
    /// another: the cure for a module of another version is recompiling. Part of this schema, beyond the attributes' own members, is the SUPER
    /// contract: a published class's types render every method under its non-virtual SUPER target name and declare a virtual SUPER
    /// entry per unqualified SUPER search, which an importing module calls and overrides, and the generated interfaces: each declares the methods its
    /// own class or interface defines and extends no other, and an importing module calls an inherited method through the interface that declares it.</summary>
    public const int CurrentSchemaVersion = 8;

    /// <summary>The repository schema this record follows.</summary>
    public int SchemaVersion { get; } = schemaVersion;

    /// <summary>The runtime version the module was compiled against.</summary>
    public string RuntimeVersion { get; } = runtimeVersion;

    /// <summary>The boundary layout the module was compiled for.</summary>
    public int CallAbi { get; } = callAbi;

    /// <summary>The full CLR name of the module's registrar type (<c>Cobol.&lt;S&gt;.__CobolModule</c>), whose public
    /// static <c>EnsureRegistered()</c> registers the module's programs into the current run unit.</summary>
    public string? Registrar { get; set; }

    /// <summary>The version of the compiler that wrote the module. Named in diagnostics, never compared.</summary>
    public string? CompilerVersion { get; set; }

    /// <summary>The ISO edition the module was compiled for (85, 2002, 2014 or 2023); 0 when the record does not say.
    /// Named in diagnostics, never compared.</summary>
    public int Edition { get; set; }

    /// <summary>Whether the module carries the signature attributes a later compilation binds against: true only
    /// for a build with <c>--repository-update on</c>. A module without them still runs and is locatable by name through
    /// <see cref="Units"/>; no later compilation can bind against it (REPO-8).</summary>
    public bool HasSignatures { get; set; }

    /// <summary>The over-punch convention the module was compiled with (<c>--sign-encoding</c>), written exactly when the module holds a
    /// numeric item whose operational sign shares a character position with a digit (ISO §2023:13.18.52.4 GR4): a run unit has one
    /// (<see cref="ModuleRepresentation"/>), so a compilation that holds such items under the other convention refuses the entry.</summary>
    public SignEncoding SignEncoding { get; set; }

    /// <summary>The index of every unit the assembly publishes, one element per unit in the order the compiler writes them, each
    /// <c>&lt;kind&gt;:&lt;externalized name&gt;:&lt;word&gt;</c> (<see cref="RepositoryIndex.EncodeUnit"/> writes it and
    /// <see cref="RepositoryIndex.TryDecodeUnit"/> reads it, the one definition of the encoding). A null array is an index
    /// that lists nothing.</summary>
    public string[]? Units { get; set; }
}
