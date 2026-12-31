// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Backend;

namespace WiseOwl.Cobol.Cli;

/// <summary>The resolved <c>cobol</c> options a parse produces (the DTO handed to <see cref="WiseOwl.Cobol.Compiler.CompilerDriver"/>).
/// Argument parsing is owned by <see cref="Program.BuildParser"/> via <c>System.CommandLine</c>: the
/// first-party parser handles the <c>--opt value</c> / <c>--opt=value</c> forms, arity and help uniformly, so no
/// option can consume a following flag as its value.</summary>
/// <param name="SourcePath">The COBOL source file to compile, the first of them when there are several.</param>
/// <param name="OutputPath">Output assembly path (<c>-o</c>); null = the source path with a <c>.dll</c> extension.</param>
/// <param name="NistTestName">NIST CCVS test name (<c>--nist</c>) enabling placeholder preprocessing; null = off.</param>
/// <param name="Edition">The targeted edition (<c>--std</c>, one of <see cref="Editions.EditionInfo.All"/>) with its strict/permissive
/// severity axis (<c>--permissive</c>, orthogonal to <c>--std</c>/<c>--nist</c>: accept constructs the targeted edition removed,
/// warning instead of rejecting, the documented migration mode). Built by
/// <see cref="Editions.EditionInfo.Of(int, bool, Editions.CompatibilityMode)"/> where the command line is resolved, so it is a validated edition from here on.</param>
/// <param name="CopyPaths">COPY copybook search directories (<c>--copy</c>), in order.</param>
/// <param name="Run">Run the compiled assembly after a successful compile (<c>--run</c>).</param>
/// <param name="SignEncoding">The DISPLAY over-punch convention (<c>--sign-encoding</c>) for a signed item whose
/// sign is not written SEPARATE CHARACTER: Annex A.1 items 177 and 178
/// (ISO §2023:13.18.52.4 GR4 / GR5 b). A representation axis, orthogonal to <paramref name="Edition"/>: every edition grants the identical latitude. Defaults to
/// <see cref="WiseOwl.Cobol.Runtime.Values.Numeric.SignEncoding.Ibm"/>: IBM / Micro Focus compatibility.</param>
/// <param name="SourceFormat">The reference format the source starts in (<c>--source-format</c>):
/// fixed form, ISO §2023:7.3.24.3 GR2's default, unless <c>free</c> or <c>auto</c> is selected.</param>
/// <param name="FlagExtensions">The §2023:4.2.10 warning mechanism (<c>--flag-extensions</c>): name every
/// use of a nonstandard extension in the compilation group with a COBOL2894 warning.</param>
/// <param name="NumericDisplay">The form DISPLAY gives a numeric operand (<c>--numeric-display</c>; ISO §2023:14.9.11.4 GR1, Annex A.1 item 56).
/// Defaults to
/// <see cref="WiseOwl.Cobol.Compiler.Binding.Model.NumericDisplayForm.Decimal"/>: the decimal point and a leading sign.</param>
/// <param name="RepositoryUpdate">Whether the compilation updates the external repository (<c>--repository-update on|off</c>;
/// ISO §2023:8.13). Defaults to on.</param>
/// <param name="RepositoryPaths">The external repository directories (<c>--repository</c>, in order); null for the output
/// directory.</param>
/// <param name="ReferencePaths">The assemblies searched after them (<c>--reference</c>, in order).</param>
/// <param name="RepositoryCheck">Whether a signature differing from the repository's is flagged (<c>--repository-check
/// on|off</c>; ISO §2023:8.13). Defaults to on.</param>
/// <param name="Listing">The source listing (<c>--listing</c>, <c>--listing-output</c>, <c>--listing-format</c>, <c>--listing-sections</c>, <c>--listing-page-length</c>,
/// <c>--listing-page-width</c>), or null for none. On by default at <c>--std 85</c>, which requires
/// one (§1985:IV.7.1); off by default at the later editions, which leave it to the implementor (§2023:7.3.18.3 GR1).</param>
/// <param name="Suppress">The warnings not reported (<c>--suppress</c>, repeatable): each a code, a
/// descriptor id or a family key (<see cref="WiseOwl.Cobol.Frontend.Diagnostics.WarningSuppression"/>). Null for none.</param>
/// <param name="ConformanceChecking">Whether the compilation checks the conformance rules of ISO §2023:14.8.2, 14.8.3 and 9.3.8.2.3
/// (<c>--conformance-checking on|off</c>, ISO §2023:4.2.2). Defaults to on.</param>
/// <param name="Timings">Print the per-phase timing table after the compile (<c>--timings</c>).</param>
/// <param name="Backend">The back end that generates the assembly (<c>--backend</c>, spelled by
/// <see cref="WiseOwl.Cobol.Compiler.Backend.BackendNames"/>); <see cref="Backends.Create"/> constructs it. Defaults
/// to <see cref="WiseOwl.Cobol.Compiler.Backend.BackendNames.Default"/>.</param>
/// <param name="RepositoryDefinitions">Whether a published class that is not FINAL carries its definition (<c>--repository-definitions
/// on|off</c>). Defaults to off.</param>
/// <param name="EmitTree">Write the lowered emit tree beside the assembly as <c>BASE.tree.txt</c> (<c>--emit-tree</c>, hidden); only with <c>--backend csharp</c>, and written by the C# printer.</param>
/// <param name="AdditionalSourcePaths">The further source files, compiled with the first into one module; null for none.</param>
/// <param name="MainProgram">The program the module starts (<c>--main</c>); null for the first program of the first source that has one.</param>
/// <param name="Library">Whether the module has no main program (<c>--library</c>).</param>
/// <param name="WarningsAsErrors">The warnings that refuse the compilation (<c>--warning-as-error</c>, repeatable), each a name of
/// <see cref="WiseOwl.Cobol.Frontend.Diagnostics.WarningPromotion"/>; null for none.</param>
/// <param name="WarningsNotAsErrors">The warnings that stay warnings whatever the option before names (<c>--warning-not-as-error</c>); null for none.</param>
/// <param name="BuildReportPath">Where the compilation's <see cref="BuildReport"/> is written (<c>--build-report</c>); null for nowhere.</param>
/// <param name="AssemblyAttributes">What the assembly states of itself (<c>--assembly-attribute</c>, repeatable); null for nothing.</param>
/// <param name="Resources">The files the assembly carries (<c>--resource</c>, repeatable); null for none.</param>
/// <param name="KeyFile">The key of the assembly's strong name (<c>--key-file</c>); null for none.</param>
/// <param name="Signing">How it is signed (<c>--public-sign</c>, <c>--delay-sign</c>).</param>
internal sealed record CliOptions(
    string SourcePath,
    string? OutputPath,
    string? NistTestName,
    WiseOwl.Cobol.Editions.EditionInfo Edition,
    IReadOnlyList<string> CopyPaths,
    bool Run,
    WiseOwl.Cobol.Runtime.Values.Numeric.SignEncoding SignEncoding = WiseOwl.Cobol.Runtime.Values.Numeric.SignEncoding.Ibm,
    WiseOwl.Cobol.Frontend.Preprocessor.InitialReferenceFormat SourceFormat =
        WiseOwl.Cobol.Frontend.Preprocessor.InitialReferenceFormat.Fixed,
    bool FlagExtensions = false,
    WiseOwl.Cobol.Compiler.Binding.Model.NumericDisplayForm NumericDisplay = WiseOwl.Cobol.Compiler.Binding.Model.NumericDisplayForm.Decimal,
    bool RepositoryUpdate = true,
    IReadOnlyList<string>? RepositoryPaths = null,
    IReadOnlyList<string>? ReferencePaths = null,
    bool RepositoryCheck = true,
    WiseOwl.Cobol.Listing.ListingRequest? Listing = null,
    IReadOnlyList<string>? Suppress = null,
    bool ConformanceChecking = true,
    bool Timings = false,
    WiseOwl.Cobol.Compiler.Backend.BackendId Backend = WiseOwl.Cobol.Compiler.Backend.BackendNames.Default,
    bool EmitTree = false,
    bool RepositoryDefinitions = false,
    IReadOnlyList<string>? AdditionalSourcePaths = null,
    string? MainProgram = null,
    bool Library = false,
    IReadOnlyList<string>? WarningsAsErrors = null,
    IReadOnlyList<string>? WarningsNotAsErrors = null,
    string? BuildReportPath = null,
    IReadOnlyList<string>? AssemblyAttributes = null,
    IReadOnlyList<string>? Resources = null,
    string? KeyFile = null,
    StrongNameSigning Signing = StrongNameSigning.Full);
