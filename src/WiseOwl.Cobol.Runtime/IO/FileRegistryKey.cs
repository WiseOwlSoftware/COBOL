// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.IO;

/// <summary>
/// The one home of the file-connector key bands, which the compiler writes into a registry key and the runtime reads back
/// (a convention two layers share is declared in the layer both may read). The run-unit
/// <see cref="FileRegistry"/> is one namespace, so the compiler qualifies every declared file's key by its owner: a program's file
/// is <c>PROG</c> + <see cref="Separator"/> + name (a file connector is internal to its program, §2023:8.6.3), an EXTERNAL file is
/// <see cref="ExternalFileBand"/> + its externalized name (one connector per run unit, §2023:13.18.22.4 GR4a), and a class's file is the
/// class's run-unit key + <see cref="InstanceFileBand"/>, <see cref="FactoryFileBand"/> or <see cref="SortFileBand"/> + name. No COBOL word holds a colon
/// (§2023:8.3.2.1), so no band is ever part of a user name.
/// </summary>
public static class FileRegistryKey
{
    /// <summary>Between a program's registry key and the name of a file it declares.</summary>
    public const string Separator = "::";

    /// <summary>The run-unit EXTERNAL file connector's band (§2023:13.18.22.4 GR4a): every describer's key is this band and the
    /// file's externalized name, so they converge on one connector (<see cref="IsExternal"/>).</summary>
    public const string ExternalFileBand = "::EXT::";

    /// <summary>An OBJECT (instance) file's band: one connector per object (§2023:9.3.1), the base key a minted per-object
    /// suffix completes.</summary>
    public const string InstanceFileBand = "::INST::";

    /// <summary>A FACTORY file's band, for a host file and a sort-merge file alike: a factory object is an object too
    /// (§2023:9.3.14.2), so its host file's base key is completed per object as an instance file's is.</summary>
    public const string FactoryFileBand = "::FACT::";

    /// <summary>An OBJECT half's sort-merge file's band: an SD has no host connector (§2023:13.4.6), so its key is a static
    /// class-qualified name that no instance file's minted key can equal.</summary>
    public const string SortFileBand = "::SORT::";

    /// <summary>The prefix of the run-unit external cells an EXTERNAL file's record area lies in (§2023:13.18.22.4 GR4b): the
    /// cell of the file's character half is this prefix and the file's externalized name, an out-of-line record's adds
    /// <c>#k</c>. No externalized record name can begin with it, since a COBOL word has no colon.</summary>
    public const string ExternalRecordAreaPrefix = "FD::";

    /// <summary>True when <paramref name="key"/> names a run-unit EXTERNAL file connector (§2023:13.18.22.4 GR4a).</summary>
    /// <param name="key">The key of a file connector.</param>
    public static bool IsExternal(string key) => key.StartsWith(ExternalFileBand, StringComparison.Ordinal);
}
