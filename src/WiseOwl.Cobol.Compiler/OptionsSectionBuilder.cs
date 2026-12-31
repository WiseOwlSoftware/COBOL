// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Globalization;
using System.Runtime.InteropServices;
using WiseOwl.Cobol.Compiler.Backend;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Listing;

namespace WiseOwl.Cobol.Compiler;

/// <summary>
/// The options section's one table: one row per public property of
/// <see cref="CompilerDriver.Options"/>, each with the command line's spelling of the option and of its value, and whether the
/// value is the option's default; the listing request expands into one row per property of <see cref="ListingRequest"/>; then the back end,
/// the compiler, the runtime, .NET and the operating system. It lives in the composition root because it alone may name the
/// compilation's options type (the listing builder is a layer below the composition root and does not reference it), and the driver
/// hands the rows to the listing as plain values.
/// <para>The Unit assembly's <c>OptionsSectionDriftTests</c> holds the table to the types: each public property of
/// <see cref="CompilerDriver.Options"/> and of <see cref="ListingRequest"/> is named by exactly one row, and setting that property
/// alone to a value other than its default makes exactly that row <see cref="ListingOptionOrigin.Specified"/>. A property added
/// to either type without a row, or a row that does not read its property, is red.</para>
/// </summary>
internal static class OptionsSectionBuilder
{
    /// <summary>One row of the table: the property it reads, the name it prints, and the spelling of a value of it. A row is
    /// <see cref="ListingOptionOrigin.Default"/> when its value is spelled as the default options' is, unless
    /// <paramref name="IsDefault"/> decides it: the source, which has no default; a default derived from another value (the
    /// output path), which is the default when the option was not given, whatever it derives to; and the listing, whose default is the
    /// edition's.</summary>
    /// <param name="Property">The name of the property of <see cref="CompilerDriver.Options"/> the row reads.</param>
    /// <param name="Name">The option as the listing prints it.</param>
    /// <param name="Value">The value as the listing prints it.</param>
    /// <param name="IsDefault">Whether the value is the default one, null for a row that compares it with the default
    /// options'.</param>
    /// <param name="DerivedFrom">The property a derived default is derived from (the output path's from the source path), whose
    /// change changes this row's value too; null for every other row.</param>
    internal sealed record Row(string Property, string Name, Func<CompilerDriver.Options, string> Value,
        Func<CompilerDriver.Options, bool>? IsDefault = null, string? DerivedFrom = null);

    /// <summary>A row of the listing request: the property of <see cref="ListingRequest"/> it reads.</summary>
    internal sealed record RequestRow(string Property, string Name, Func<ListingRequest, string> Value);

    /// <summary>The options a command line that names only its source compiles under: the latest edition (the CLI's
    /// <c>--std</c> default, <see cref="Editions.EditionInfo.Latest"/>), and every other option at its library default.</summary>
    private static readonly CompilerDriver.Options Defaults = new("", Editions.EditionInfo.Latest);

    private static readonly ListingRequest RequestDefaults = new();

    /// <summary>The command-line options <see cref="CompilerDriver.Options.Edition"/> carries, each a row of its own: the
    /// year (<c>--std</c>), what is accepted beyond the standard (<c>--strict</c>, <c>--permissive</c>) and the compatibility mode (<c>--compat</c>), named as
    /// the property path that reads them.</summary>
    internal const string EditionYear = nameof(CompilerDriver.Options.Edition) + "." + nameof(Editions.EditionInfo.Year);

    /// <inheritdoc cref="EditionYear"/>
    internal const string EditionStrict = nameof(CompilerDriver.Options.Edition) + "." + nameof(Editions.EditionInfo.Strict);

    /// <inheritdoc cref="EditionYear"/>
    internal const string EditionPermissive = nameof(CompilerDriver.Options.Edition) + "." + nameof(Editions.EditionInfo.Permissive);

    /// <inheritdoc cref="EditionYear"/>
    internal const string EditionCompatibility = nameof(CompilerDriver.Options.Edition) + "." + nameof(Editions.EditionInfo.Compatibility);

    /// <summary>The rows of <see cref="CompilerDriver.Options"/>, in the order the command line's help lists the options.</summary>
    internal static readonly IReadOnlyList<Row> Table =
    [
        new(nameof(CompilerDriver.Options.SourcePath), "source", o => o.SourcePath, _ => false),
        new(nameof(CompilerDriver.Options.AdditionalSourcePaths), "further sources", o => List(o.AdditionalSourcePaths)),
        new(nameof(CompilerDriver.Options.MainProgram), "--main", o => o.MainProgram ?? "the first program"),
        new(nameof(CompilerDriver.Options.Library), "--library", o => OnOff(o.Library)),
        new(nameof(CompilerDriver.Options.OutputPath), "--output", o => o.OutputDll(), o => o.OutputPath is null,
            nameof(CompilerDriver.Options.SourcePath)),
        new(nameof(CompilerDriver.Options.NistTestName), "--nist", o => o.NistTestName ?? "off"),
        new(EditionYear, "--std", o => string.Create(CultureInfo.InvariantCulture,
            $"{o.Edition.Year} ({o.Edition.StandardName})")),
        new(EditionStrict, "--strict", o => OnOff(o.Edition.Strict)),
        // A compatibility mode includes --permissive, so the row follows it.
        new(EditionPermissive, "--permissive", o => OnOff(o.Edition.Permissive),
            o => !o.Edition.Permissive || o.Edition.Compatibility != Editions.CompatibilityMode.None, EditionCompatibility),
        new(EditionCompatibility, "--compat", o => ClosedSetOption<Editions.CompatibilityMode>.SpellingOf(o.Edition.Compatibility)),
        new(nameof(CompilerDriver.Options.CopyPaths), "--copy", o => List(o.CopyPaths)),
        new(nameof(CompilerDriver.Options.SignEncoding), "--sign-encoding", o => ClosedSetOption<Runtime.Values.Numeric.SignEncoding>.SpellingOf(o.SignEncodingInForce()),
            o => o.SignEncoding is null, EditionCompatibility),
        new(nameof(CompilerDriver.Options.NumericDisplay), "--numeric-display",
            o => ClosedSetOption<Binding.Model.NumericDisplayForm>.SpellingOf(o.NumericDisplay)),
        new(nameof(CompilerDriver.Options.SourceFormat), "--source-format",
            o => ClosedSetOption<Frontend.Preprocessor.InitialReferenceFormat>.SpellingOf(o.SourceFormat)),
        new(nameof(CompilerDriver.Options.FlagExtensions), "--flag-extensions", o => OnOff(o.FlagExtensions)),
        new(nameof(CompilerDriver.Options.Suppress), "--suppress",
            o => Names(o.Suppress)),
        new(nameof(CompilerDriver.Options.WarningsAsErrors), "--warning-as-error", o => Names(o.WarningsAsErrors)),
        new(nameof(CompilerDriver.Options.WarningsNotAsErrors), "--warning-not-as-error", o => Names(o.WarningsNotAsErrors)),
        new(nameof(CompilerDriver.Options.ConformanceChecking), "--conformance-checking", o => OnOff(o.ConformanceChecking)),
        new(nameof(CompilerDriver.Options.RepositoryUpdate), "--repository-update", o => OnOff(o.RepositoryUpdate)),
        new(nameof(CompilerDriver.Options.RepositoryPaths), "--repository",
            o => o.RepositoryPaths is null ? "the output directory" : List(o.RepositoryPaths)),
        new(nameof(CompilerDriver.Options.ReferencePaths), "--reference", o => List(o.ReferencePaths)),
        new(nameof(CompilerDriver.Options.RepositoryCheck), "--repository-check", o => OnOff(o.RepositoryCheck)),
        new(nameof(CompilerDriver.Options.RepositoryDefinitions), "--repository-definitions", o => OnOff(o.RepositoryDefinitions)),
        new(nameof(CompilerDriver.Options.AssemblyAttributes), "--assembly-attribute", o => Names(o.AssemblyAttributes)),
        new(nameof(CompilerDriver.Options.Resources), "--resource", o => Names(o.Resources)),
        new(nameof(CompilerDriver.Options.KeyFile), "--key-file", o => o.KeyFile ?? "none"),
        new(nameof(CompilerDriver.Options.Signing), "--public-sign, --delay-sign", o => o.Signing switch
        {
            StrongNameSigning.Public => "--public-sign",
            StrongNameSigning.Delayed => "--delay-sign",
            _ => "none",
        }),
        new(nameof(CompilerDriver.Options.BuildReportPath), "--build-report", o => o.BuildReportPath ?? "none"),
        new(nameof(CompilerDriver.Options.CheckOnly), "check-only", o => OnOff(o.CheckOnly)),
        new(nameof(CompilerDriver.Options.Listing), "--listing", o => OnOff(o.Listing is not null), o => o.Listing is not null == o.Edition.RequiresSourceListing),
    ];

    /// <summary>The rows of the listing request (<see cref="CompilerDriver.Options.Listing"/>), after the row that says a listing
    /// is produced.</summary>
    internal static readonly IReadOnlyList<RequestRow> RequestTable =
    [
        new(nameof(ListingRequest.OutputBase), "--listing-output", r => r.OutputBase ?? "the output assembly's path without its extension"),
        new(nameof(ListingRequest.Formats), "--listing-format", r => string.Join(",", ListingOutput.Each(r.Formats).Select(ListingOutput.Spelling))),
        new(nameof(ListingRequest.Sections), "--listing-sections", r => r.Sections.ToString()),
        new(nameof(ListingRequest.PageLength), "--listing-page-length", r => r.PageLength.ToString(CultureInfo.InvariantCulture)),
        new(nameof(ListingRequest.PageWidth), "--listing-page-width", r => r.PageWidth.ToString(CultureInfo.InvariantCulture)),
    ];

    /// <summary>The options section of a compilation of <paramref name="options"/>: every row of the table, each
    /// <see cref="ListingOptionOrigin.Default"/> when its value is spelled as the default's is; then the back end, the compiler and the
    /// host. The back end is no property of the options, since the host composes it and hands it to the driver:
    /// <paramref name="backend"/> is the one composed.</summary>
    public static IReadOnlyList<ListingOption> Build(CompilerDriver.Options options, BackendId backend)
    {
        var rows = new List<ListingOption>(Table.Count + RequestTable.Count + 5);
        foreach (var row in Table)
        {
            string value = row.Value(options);
            bool isDefault = row.IsDefault?.Invoke(options) ?? value == row.Value(Defaults);
            rows.Add(new ListingOption(row.Name, value, isDefault ? ListingOptionOrigin.Default : ListingOptionOrigin.Specified));
        }
        if (options.Listing is { } request)
            foreach (var row in RequestTable)
            {
                string value = row.Value(request);
                rows.Add(new ListingOption(row.Name, value,
                    value == row.Value(RequestDefaults) ? ListingOptionOrigin.Default : ListingOptionOrigin.Specified));
            }
        rows.Add(new ListingOption("--backend", BackendNames.Of(backend),
            backend == BackendNames.Default ? ListingOptionOrigin.Default : ListingOptionOrigin.Specified));
        rows.Add(new ListingOption("compiler", Listing.ListingBuilder.CompilerVersion, ListingOptionOrigin.Host));
        rows.Add(new ListingOption("runtime", Listing.ListingBuilder.VersionOf(typeof(Runtime.Values.Numeric.SignEncoding).Assembly), ListingOptionOrigin.Host));
        rows.Add(new ListingOption(".NET", RuntimeInformation.FrameworkDescription, ListingOptionOrigin.Host));
        rows.Add(new ListingOption("operating system",
            $"{RuntimeInformation.OSDescription} ({RuntimeInformation.OSArchitecture})", ListingOptionOrigin.Host));
        return rows;
    }

    private static string OnOff(bool on) => on ? "on" : "off";

    /// <summary>A list of paths, in order, joined by the platform's path-list separator (the one the PATH variable uses).</summary>
    private static string Names(IReadOnlyList<string>? names) => names is { Count: > 0 } ? string.Join(",", names) : "none";

    private static string List(IReadOnlyList<string>? items) =>
        items is { Count: > 0 } ? string.Join(Path.PathSeparator, items) : "none";
}
