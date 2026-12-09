// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.ComponentModel;

namespace WiseOwl.Cobol.Runtime.Repository;

/// <summary>
/// ⛔ THE ONE JUDGMENT OF WHETHER A REPOSITORY ENTRY IS USABLE BY THIS BUILD (DESIGN-external-repository §6.6, §15.4; kb/Work
/// PB6297), over the facts its assembly record carries: the repository schema it follows (<see cref="SchemaSkew"/>), then the
/// runtime major and the call ABI it was compiled for (<see cref="RuntimeAbi.Skew"/>). Each answer is the one sentence every
/// reader gives the user, so the locator, the compiler's reader, the previous-build check and the provider word one fact one way
/// and a change to the rule (§6.6: the reader implements one schema version) is made here once.
/// <para>The locator asks only the schema half (<see cref="RepositoryLocator"/>: a file of another schema is no entry, its
/// index rows follow a schema this build does not read); an entry whose runtime or call ABI is skewed IS an entry, located,
/// counted for a collision and reported by its reader as unusable, never skipped as a miss.</para>
/// <para>It is public for the reason <see cref="RepositoryIndex"/> is: the compiler cannot see the runtime's internals.</para>
/// </summary>
[EditorBrowsable(EditorBrowsableState.Never)]
public static class RepositoryCompatibility
{
    /// <summary>Why an entry whose record follows repository schema <paramref name="schemaVersion"/> cannot be read by this
    /// build, or null when it follows <see cref="CobolRepositoryAttribute.CurrentSchemaVersion"/>.</summary>
    public static string? SchemaSkew(int schemaVersion) =>
        schemaVersion == CobolRepositoryAttribute.CurrentSchemaVersion ? null
        : $"it carries repository schema {schemaVersion} and this build reads schema {CobolRepositoryAttribute.CurrentSchemaVersion}";

    /// <summary>Why an entry of schema <paramref name="schemaVersion"/>, compiled against <paramref name="runtimeVersion"/> for
    /// <paramref name="callAbi"/>, cannot be used by this build, or null when it can: the schema first, then the runtime major and
    /// the call ABI.</summary>
    public static string? Skew(int schemaVersion, string runtimeVersion, int callAbi) =>
        SchemaSkew(schemaVersion) ?? RuntimeAbi.Skew(runtimeVersion, callAbi);
}
