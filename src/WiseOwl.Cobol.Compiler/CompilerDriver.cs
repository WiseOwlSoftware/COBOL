// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Backend;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Runtime.Values.Numeric;

namespace WiseOwl.Cobol.Compiler;

/// <summary>
/// Drives the Wise Owl COBOL compile pipeline end-to-end: COBOL source → typed-native C# → a runnable .NET assembly.
/// This is the library entry point the CLI (<c>WiseOwl.Cobol.Cli</c>) and the tests call; it owns no console I/O and
/// no process control, returning a structured <see cref="Result"/> the caller maps to exit codes / assertions.
/// </summary>
public static class CompilerDriver
{
    /// <summary>Inputs to a single compilation.</summary>
    /// <param name="SourcePath">Path to the COBOL source file.</param>
    /// <param name="OutputPath">Output assembly path; defaults to the source path with a <c>.dll</c> extension.</param>
    /// <param name="NistTestName">When set, enables NIST CCVS placeholder preprocessing for that test.</param>
    /// <param name="Edition">The validated edition the compilation targets, with what it accepts beyond the standard
    /// (<see cref="Editions.EditionInfo"/>). Required: the driver has no default edition of its own. The
    /// command line builds it with <see cref="Editions.EditionInfo.Of(int, Editions.Acceptance, Editions.CompatibilityMode)"/> from <c>--std</c> (defaulting to
    /// <see cref="Editions.EditionInfo.Latest"/>),
    /// <c>--strict</c>, <c>--permissive</c> and <c>--compat</c>. A year outside <see cref="Editions.EditionInfo.All"/> is unrepresentable (the type's one constructor
    /// is behind <c>Of</c>), and a <c>default(EditionInfo)</c> is refused when the options are made. A construct newer than the edition is refused
    /// whatever is accepted.</param>
    /// <param name="CopyPaths">Directories searched for COPY copybooks, in order.</param>
    /// <param name="CheckOnly">Parse + bind + the version-conformance pass only: do not run the
    /// back end and write no <c>.dll</c>/<c>.g.cs</c>. Every edition-gating diagnostic (the "does this compile at
    /// edition X" question a sweep across editions asks) is produced by the front end and the bind, before the backend, so a check-only
    /// compile is verdict-equivalent to a full one for that question while skipping the backend: the dominant
    /// cost. Backend (C#-type) errors are not surfaced (they are not an edition-continuity concern).</param>
    /// <param name="SignEncoding">The DISPLAY over-punch convention for a signed item whose sign is not written
    /// SEPARATE CHARACTER (CLI <c>--sign-encoding</c>). ISO §2023:13.18.52.4
    /// GR4 leaves the representation to the implementor and GR5 b) the valid-sign set, Annex A.1 items 177 and
    /// 178. Both conventions are offered behind one option; null is its default, which <see cref="Options.SignEncodingInForce"/> answers. Orthogonal to
    /// the year of <paramref name="Edition"/>: every edition grants the same latitude.</param>
    /// <param name="SourceFormat">The reference format the compilation group starts in (CLI <c>--source-format</c>):
    /// fixed form, ISO §2023:7.3.24.3 GR2's default, unless free form or the documented auto-detection
    /// extension is selected (§2023:4.2.10 GR3, docs/conformance DOC-A.1-158).</param>
    /// <param name="FlagExtensions">The §2023:4.2.10 warning mechanism (CLI <c>--flag-extensions</c>):
    /// "An implementation shall provide a warning mechanism that optionally may be invoked by the user at compile time
    /// to indicate use of a nonstandard extension in a compilation group". When set, every use of a syntactically
    /// distinguishable extension of the register (<see cref="Editions.NonstandardExtensionRegister"/>) is named by a
    /// COBOL2894 warning. Orthogonal to <paramref name="Edition"/>.</param>
    /// <param name="NumericDisplay">The form DISPLAY gives a numeric operand (CLI <c>--numeric-display</c>).
    /// ISO §2023:14.9.11.4 GR1 leaves the device conversion to the implementor (Annex A.1
    /// item 56): the default is <see cref="Binding.Model.NumericDisplayForm.Decimal"/> (the decimal point and a leading
    /// sign, GnuCOBOL 3.2.0's default form) and <see cref="Binding.Model.NumericDisplayForm.Digits"/> keeps the digit image.
    /// Orthogonal to <paramref name="Edition"/>: every edition grants the same latitude.</param>
    /// <param name="RepositoryUpdate">Whether the compilation updates the external repository (CLI
    /// <c>--repository-update on|off</c>, default on; ISO §2023:8.13: "The implementor shall provide a mechanism that allows the
    /// user to specify whether to update the external repository when a compilation unit is compiled").
    /// ON is the state §2023:8.4.6.7 names ("if the external repository is updated"), in
    /// which a separately compiled unit binds against this group's signatures; OFF emits the unit index, the host
    /// entries and the registrar only, so the group runs and is locatable by name but no later compilation binds
    /// against it (§2023:7.1).</param>
    /// <param name="RepositoryPaths">The external repository's directories, in search order (CLI <c>--repository DIR</c>,
    /// repeatable): where a REPOSITORY specifier the compilation group cannot answer is
    /// looked for (ISO §2023:12.3.8.4 GR10c / GR11 c)). Null means the output directory. Annex A.1 item 66
    /// (docs/conformance DOC-A.1-66).</param>
    /// <param name="ReferencePaths">Assemblies searched after the directories, in order (CLI <c>--reference FILE.dll</c>,
    /// repeatable).</param>
    /// <param name="RepositoryCheck">Whether the compilation flags a unit whose signature differs from the information the
    /// external repository holds for it (CLI <c>--repository-check on|off</c>, default on; ISO §2023:8.13: "The implementor shall
    /// provide a mechanism that allows the user to specify whether to flag differences in prototypes and definitions in the
    /// compilation group from the information in the external repository"; REPO-9).</param>
    /// <param name="Listing">The source listing to produce, or null for
    /// none and no listing work at all. An output selection: it decides what the build writes, never what a source means. The
    /// per-edition default (on at <c>--std 85</c>, §1985:IV.7.1) is the command line's; the library default is no listing.</param>
    /// <param name="Suppress">The warnings the compilation does not report (CLI <c>--suppress NAME</c>, repeatable):
    /// each a diagnostic code, a catalog descriptor's id or its family key (<see cref="WarningSuppression"/>). An error is
    /// never muted. Null or empty reports every warning.</param>
    /// <param name="ConformanceChecking">Whether the compilation checks the set of conformance rules of ISO §2023:14.8.2 (Parameters),
    /// §2023:14.8.3 (Returning items) and §2023:9.3.8.2.3 (Conformance between interfaces) at compile time (CLI
    /// <c>--conformance-checking on|off</c>, default on). §2023:4.2.2: the warning mechanism "shall provide a suboption
    /// for selection or suppression of checking for violations of the set of conformance rules". Off asks none of those rules at bind
    /// time (<see cref="Binding.EditionContext.ConformanceChecking"/>), and the standard defines no
    /// result for a nonconforming activation.</param>
    /// <param name="RepositoryDefinitions">Whether each published class that is not FINAL carries its definition (CLI
    /// <c>--repository-definitions on|off</c>, default off): its source text after text manipulation, its
    /// REPOSITORY's resolutions and its <c>CompileState</c>, so that a module compiled later can bind it again as a copy in a subclass of several
    /// superclasses (§2002:9.3.9). The definition is the publisher's source, so carrying it is
    /// the publisher's choice. Read only under <paramref name="RepositoryUpdate"/>, which writes the records.</param>
    /// <param name="AdditionalSourcePaths">The further sources of a compilation of several (<c>cobol A.cob B.cob</c>), after
    /// <paramref name="SourcePath"/> in the order given: all of them are one compilation group and one module
    /// (docs/rearchitecture/DESIGN-USER-DOCUMENTATION.md §6.2). Null for none.</param>
    /// <param name="MainProgram">The program the module starts (<c>--main</c>), by its PROGRAM-ID or externalized name; null for the first program of the
    /// first source that has one.</param>
    /// <param name="Library">Whether the module has no main program whatever its programs are (<c>--library</c>).</param>
    /// <param name="WarningsAsErrors">The warnings that refuse the compilation (<c>--warning-as-error</c>), by the names of
    /// <see cref="WarningPromotion"/>; null for none.</param>
    /// <param name="WarningsNotAsErrors">The warnings that stay warnings whatever <paramref name="WarningsAsErrors"/> names
    /// (<c>--warning-not-as-error</c>); null for none.</param>
    /// <param name="AssemblyAttributes">What the assembly states of itself (<c>--assembly-attribute NAME=VALUE</c>), as
    /// <see cref="AssemblyAttributeOption"/> spells it; null for nothing. The assembly of an expansion states nothing, since it is the same
    /// whichever compilation writes it.</param>
    /// <param name="Resources">The files the assembly carries (<c>--resource [NAME=]FILE</c>), as <see cref="ResourceOption"/> spells them; null for none.</param>
    /// <param name="KeyFile">The file of the key the assembly's strong name has (<c>--key-file</c>); null for no strong name.</param>
    /// <param name="Signing">How the assembly is signed with it.</param>
    /// <param name="BuildReportPath">The file the host writes its report of the compilation to when it has ended (<c>--build-report</c>), an output
    /// like the others; null for none.</param>
    public sealed record Options(
        string SourcePath,
        Editions.EditionInfo Edition,
        string? OutputPath = null,
        string? NistTestName = null,
        IReadOnlyList<string>? CopyPaths = null,
        bool CheckOnly = false,
        SignEncoding? SignEncoding = null,
        Frontend.Preprocessor.InitialReferenceFormat SourceFormat = Frontend.Preprocessor.InitialReferenceFormat.Fixed,
        bool FlagExtensions = false,
        Binding.Model.NumericDisplayForm NumericDisplay = Binding.Model.NumericDisplayForm.Decimal,
        bool RepositoryUpdate = true,
        IReadOnlyList<string>? RepositoryPaths = null,
        IReadOnlyList<string>? ReferencePaths = null,
        bool RepositoryCheck = true,
        WiseOwl.Cobol.Listing.ListingRequest? Listing = null,
        IReadOnlyList<string>? Suppress = null,
        bool ConformanceChecking = true,
        bool RepositoryDefinitions = false,
        IReadOnlyList<string>? AdditionalSourcePaths = null,
        string? MainProgram = null,
        bool Library = false,
        IReadOnlyList<string>? WarningsAsErrors = null,
        IReadOnlyList<string>? WarningsNotAsErrors = null,
        IReadOnlyList<string>? AssemblyAttributes = null,
        IReadOnlyList<string>? Resources = null,
        string? KeyFile = null,
        StrongNameSigning Signing = StrongNameSigning.Full,
        string? BuildReportPath = null)
    {
        /// <summary>The edition, refused at the composition root when it names none: a
        /// <c>default(EditionInfo)</c> handed to the constructor or to a <c>with</c> expression throws here, before any
        /// compilation reads it, since <see cref="Editions.EditionInfo.Of(int, Editions.Acceptance, Editions.CompatibilityMode)"/> re-reads its year.</summary>
        public Editions.EditionInfo Edition { get; init => field = Named(value); } = Named(Edition);

        private static Editions.EditionInfo Named(Editions.EditionInfo edition) => Editions.EditionInfo.Of(edition.Year, edition.Acceptance, edition.Compatibility);

        /// <summary>The identity this compilation's one class or interface publishes as an expansion of a parameterized definition: set by
        /// the compilation of an expansion's own assembly (<see cref="ExpansionAssemblies"/>), whose source
        /// is the expansion's text and so cannot state the specifier that asked for it. Null for every compilation a user asks for.</summary>
        internal Binding.Model.ExpansionIdentity? PublishAs { get; init; }

        /// <summary>Where the bind lists each written data reference it recorded as nothing
        /// (<see cref="Binding.EditionContext.UnrecordedReferences"/>). Null for every compilation a user asks for.</summary>
        internal ICollection<string>? UnrecordedReferences { get; init; }

        /// <summary>Which tokens of the source the client wrote, for the compilation of an expansion's own assembly: the
        /// group that asked for the expansion screened them where it wrote them, so this compilation does not report one again at the
        /// EXPANDS entry. Every other compilation reads its own source, all of it its own.</summary>
        internal ClientWrittenTokens ClientWritten { get; init; } = ClientWrittenTokens.FlaggedOnly;

        // The members below are methods, not properties: they are derived from the options, never options themselves, and every
        // public property of this record is an input the compiled-program cache keys on and CompileStateDriftTests classifies.

        /// <summary>The over-punch convention of this compilation: the one <see cref="SignEncoding"/> asks for, else
        /// <see cref="Runtime.Values.Numeric.SignEncoding.Ibm"/> (IBM and Micro Focus store a sign so), and
        /// <see cref="Runtime.Values.Numeric.SignEncoding.Ascii"/> in the GnuCOBOL compatibility mode, whose programs come with data files that GnuCOBOL wrote.</summary>
        public SignEncoding SignEncodingInForce() => SignEncoding
            ?? (Edition.Compatibility == Editions.CompatibilityMode.GnuCobol ? Runtime.Values.Numeric.SignEncoding.Ascii : Runtime.Values.Numeric.SignEncoding.Ibm);

        /// <summary>The assembly this compilation writes: <see cref="OutputPath"/>, else the source path with a <c>.dll</c>
        /// extension.</summary>
        public string OutputDll() => OutputPath ?? Path.ChangeExtension(SourcePath, ".dll");

        /// <summary>The directory <see cref="OutputDll"/> is written in, where the runtime is deployed beside it and the default
        /// external repository is. Null when the path names no file in a directory: a device
        /// such as <c>NUL</c> (which a POSIX shell's <c>/dev/null</c> becomes on Windows), a volume root, or an empty path.
        /// <see cref="Compile"/> refuses such an output before anything else reads this.</summary>
        public string? OutputDirectory() =>
            OutputDll() is { } dll && !string.IsNullOrWhiteSpace(dll) ? DirectoryOf(dll) : null;

        /// <summary>The directory the file <paramref name="path"/> would be written in; null when the path names no file in a directory, a device such as
        /// <c>NUL</c> or a path no host can have.</summary>
        private static string? DirectoryOf(string path) =>
            Frontend.Common.CompilationInputs.FullPathOf(path) is { } full ? Path.GetDirectoryName(full) : null;

        /// <summary>Why a file cannot be written at <paramref name="path"/>, whichever output it is, or null when it can be tried: the one check that the assembly, the
        /// listing and the build report are held to before anything is compiled.</summary>
        /// <param name="what">What the path is, as the message names it (<c>output path</c>).</param>
        /// <param name="path">The path, as the user wrote it.</param>
        /// <param name="instead">What to do instead, when the path names no file.</param>
        public static string? PlaceFault(string what, string path, string instead = "give a file path")
        {
            string shown = Frontend.Common.UnreadableInputException.Shown(path);
            if (DirectoryOf(path) is null)
                return $"{what} '{shown}' names no file in a directory (a device such as NUL, or a volume root): {instead}";
            if (Path.EndsInDirectorySeparator(path) || Directory.Exists(path))
                return $"{what} '{shown}' names a directory, not a file: {instead}";
            for (string? ancestor = DirectoryOf(path); ancestor is not null && !Directory.Exists(ancestor); ancestor = Path.GetDirectoryName(ancestor))
                if (File.Exists(ancestor)) return $"{what} '{shown}' cannot be written: '{ancestor}' is a file, so the directory it would be written in cannot be created there";
            return null;
        }

        /// <summary>Every source of the compilation, in the order given.</summary>
        public IReadOnlyList<string> SourcePaths() => [SourcePath, .. AdditionalSourcePaths ?? []];

        /// <summary>The one check of the output operand before anything is compiled: why <see cref="OutputDll"/>
        /// cannot be a file the compilation writes, or null when it can be tried. It names no file in a directory (a device,
        /// a volume root, an empty path); it names a directory (`-o outdir`, `-o outdir/`), which the write would meet only after
        /// the whole compilation, as an access fault or an assembly with an empty name; or a directory it must be written in
        /// cannot be created because a file stands at that path. A fault the host raises only at the write (a read-only
        /// directory, a file another process holds) is still reported there, as <see cref="Outcome.OutputNotWritable"/>. A place the user
        /// names for the listing is held to the same.</summary>
        internal string? OutputPathFault()
        {
            string dll = OutputDll();
            if (PlaceFault("output path", dll, OutputDirectory() is null
                    ? "write the assembly to a file path (`cobol check-batch` checks sources without writing one)"
                    : $"give the assembly's file path (-o {Path.Combine(Path.TrimEndingDirectorySeparator(dll), Path.GetFileNameWithoutExtension(SourcePath) + ".dll")})") is { } fault)
                return fault;
            if (CheckOnly) return null;   // no assembly is written, so none needs a name
            // The assembly's own name is the file's. One the metadata of an assembly cannot hold ends the back end after the whole compilation, and the .NET host, which joins
            // the paths of a program's assemblies with a semicolon (a colon on Unix), starts nothing from a folder that holds one with that character.
            if (Path.GetFileNameWithoutExtension(dll) is var name && (string.IsNullOrWhiteSpace(name) || char.IsWhiteSpace(name[0]) || name.AsSpan().IndexOfAny(':', ';', '\\') >= 0))
                return $"output path '{dll}' gives the assembly the name '{name}': a name is not empty, does not begin with a space and has no colon, semicolon or backslash";
            // The .NET host resolves the name to its own assembly, or to the runtime beside the program, and never loads the program.
            if (AssemblyPackager.IsLoadedInPlaceOf(name))
                return $"output path '{dll}' gives the assembly the name '{name}', which is the name of an assembly of .NET or of the COBOL runtime: the .NET host would load that one in "
                    + "place of the program, so give the output another name (-o)";
            // The .NET host starts a file with one of two extensions (`dotnet noext` is a command of the SDK to it), and a CALL and the external
            // repository look for a .dll, so an assembly of another name is one nothing can use.
            if (Path.GetExtension(dll).ToLowerInvariant() is not (".dll" or ".exe"))
                return $"output path '{dll}' does not name an assembly: its file name ends in .dll (or .exe), or the .NET host cannot start it "
                    + $"(-o {dll}.dll)";
            if (Listing is not { WritesFiles: true, OutputBase: { } named }) return null;
            // The path is the listing's without its extension, so a directory of that name is no obstacle.
            return PlaceFault("listing output", Directory.Exists(named) && !Path.EndsInDirectorySeparator(named) ? named + ".lst" : named,
                "give the listing's path without its extension");
        }

        /// <summary>The files the options have the compilation read (<see cref="CompilationFiles"/>), with the host's report, which is written however
        /// the compilation ends; the driver adds those it learns of later, and <paramref name="inputs"/> those that are read.
        /// <para>The assembly itself is no reference, though <c>--reference</c> names it: an earlier build of the output is never part of the external repository the
        /// compilation reads (<see cref="Binding.Repository.RepositorySearchSpace"/>), whichever option holds it, so nothing of it is needed.</para></summary>
        internal CompilationFiles FilesRead(Frontend.Common.CompilationInputs inputs)
        {
            var files = new CompilationFiles(inputs);
            foreach (string source in SourcePaths()) files.Reads("the source file", source);
            foreach (string reference in (ReferencePaths ?? []).Where(r => OutputDirectory() is null || !Runtime.Repository.RepositoryLocator.SameFile(r, OutputDll()))) files.Reads("the referenced assembly", reference);
            foreach (string resource in Resources ?? []) files.Reads("the resource file", ResourceOption.Read(resource).File);
            if (KeyFile is { } key) files.Reads("the key file", key);
            if (BuildReportPath is { } report) files.Writes("the build report", report);
            return files;
        }

        /// <summary>Add the files the options have the compilation write; the driver adds the expansions written, which it learns of later.</summary>
        internal void AddFilesWritten(CompilationFiles files, CodeGenBackend backend)
        {
            if (!CheckOnly) files.WritesAssembly(backend, OutputDll(), CodeGenBackend.AssemblyItself);
            if (Listing is { } listing)
                foreach (string path in WiseOwl.Cobol.Compiler.Listing.ListingWriter.FilesOf(listing, OutputDll())) files.Writes("the listing", path);
        }

        /// <summary>The external repository's directories in search order: <see cref="RepositoryPaths"/>, else the output
        /// directory. The one place that default is written: the compilation and each
        /// expansion's own compilation read it here.</summary>
        internal IReadOnlyList<string> RepositoryDirectories() =>
            RepositoryPaths ?? [OutputDirectory() ?? throw new InvalidOperationException(
                $"the output '{OutputDll()}' names no directory; Compile refuses it before the repository is searched")];
    }

    /// <summary>Which phase a compilation reached (drives the CLI's exit code).</summary>
    public enum Outcome { Success, SourceNotFound, OutputNotWritable, FrontendError, BindError, BackendError, BackendRefused }

    /// <summary>The result of a compilation.</summary>
    /// <param name="Status">The phase reached / the failure category.</param>
    /// <param name="OutputDll">The output assembly path (set once an output location is known).</param>
    /// <param name="GeneratedSourcePath">The source text the back end generated (the C# back end's <c>.g.cs</c>); null when it wrote none.</param>
    public sealed record Result(
        Outcome Status,
        string OutputDll,
        string? GeneratedSourcePath)
    {
        /// <summary>True iff every output asked for was produced: the assembly, and the listing files when a listing was requested.</summary>
        public bool Success => Status == Outcome.Success;

        /// <summary>The assembly is a library: the group has no main program, so a .NET
        /// host loads it and calls its host entries, and nothing launches it.</summary>
        public bool Library { get; init; }

        /// <summary>The back end that produced (or refused) the assembly: the one the host composed. Null when no back end ran.</summary>
        public BackendId? Backend { get; init; }

        /// <summary>The compilation's ambient inputs: every file it read, every path it probed
        /// (found or not), every environment variable a directive consulted, and whether it read the clock. With
        /// <see cref="Options"/> and the compiler's own bits these are everything the output depends on: the
        /// dependency record an incremental build or a compiled-program cache keys on.</summary>
        public Frontend.Common.CompilationInputs Inputs { get; init; } = new();

        /// <summary>Every file this compilation wrote, as full paths (the <c>.g.cs</c>, the assembly, the packaged
        /// runtime config and runtime): empty when it wrote nothing.</summary>
        public IReadOnlyList<string> OutputFiles { get; init; } = [];

        /// <summary>What the compilation itself transferred to its operator, in order: the lines of every DISPLAY directive
        /// it processed (ISO §2023:7.3.12.4 GR1), each with the compiler stream it is written to. Present on
        /// every outcome the front end ran for; the CLI writes them before the diagnostics.</summary>
        public IReadOnlyList<Frontend.Diagnostics.CompileOutputLine> CompileOutput { get; init; } = [];

        /// <summary>Every diagnostic of the compilation, in the order of the source (<see cref="DiagnosticOrder.BySource"/>): the front
        /// end's, the binder's, each expansion's own compilation's (located at its EXPANDS entry) and the backend's, errors and warnings
        /// alike, then the faults of the command line and of the host (<see cref="Diagnostic.OfTheHost"/>: the source file is missing, an
        /// output was refused), which name no source and which the listing leaves out. A non-failing edition diagnostic (an obsolete or
        /// archaic element; a removed construct under <see cref="Editions.EditionInfo.Permissive"/> of <see cref="Options.Edition"/>) is a
        /// warning here on every outcome, success included, and the CLI prints it always. Required: every return of the driver states it.</summary>
        public required IReadOnlyList<Diagnostic> Diagnostics { get; init; }

        /// <summary>This result with each warning the options treat as an error as the error it is, so that every reader of it, the listing too, says the same.</summary>
        internal Result Promoted(Options options) =>
            this with { Diagnostics = WarningPromotion.Of(options.WarningsAsErrors, options.WarningsNotAsErrors, options.Edition).Applied(Diagnostics) };

        /// <summary>The vendor features the program uses that the options ask no report of. With the diagnostics that name one
        /// (<see cref="Diagnostic.NonstandardUse"/>) they are all that <c>--strict</c> would refuse of this program, known without a second compilation
        /// (<see cref="NonstandardUses"/>).</summary>
        public IReadOnlyList<Editions.EditionFlag> UnreportedExtensions { get; init; } = [];

        /// <summary>The name of each nonstandard use of an accepted program, what <c>--strict</c> would refuse of it, in ordinal order.</summary>
        public IReadOnlyList<string> NonstandardUses() =>
            [.. Diagnostics.Select(d => d.NonstandardUse).OfType<string>().Concat(UnreportedExtensions.Select(f => f.Construct))
                .Distinct(StringComparer.Ordinal).Order(StringComparer.Ordinal)];

        /// <summary>An output of the compilation is a file it reads, or two of them are one file (<see cref="CompilationFiles"/>), so nothing was
        /// written, the listing included, and the host writes no report (<see cref="Options.BuildReportPath"/>).</summary>
        public bool OutputsRefused { get; init; }

        /// <summary>The source listing, when <see cref="Options.Listing"/> asked for one and the
        /// source text was read; null otherwise. Present on every outcome that read the source, failures included.</summary>
        public WiseOwl.Cobol.Listing.ListingDocument? Listing { get; init; }
    }

    /// <summary>Compile <paramref name="options"/> to a runnable console assembly.</summary>
    /// <remarks>This is the listing's one exit: the body (<see cref="CompileCore"/>, every return point
    /// of the compilation) deposits each fact into a collector as its phase finishes, and the listing is built from whatever the
    /// collector holds, whichever return was taken. Without <see cref="Options.Listing"/> there is no collector and no listing
    /// work: the body alone.</remarks>
    /// <param name="options">What to compile and where the outputs go.</param>
    /// <param name="backend">The back end that renders the bound program (<see cref="CodeGenBackend"/>): the host
    /// composes it, since the compiler references no back end. A check-only compilation never calls it.</param>
    /// <param name="begun">The record of what the command has read before the compilation (its response files), which the compilation goes on with; null for a host
    /// that has read nothing.</param>
    public static Result Compile(Options options, CodeGenBackend backend, Frontend.Common.CompilationInputs? begun = null)
    {
        ArgumentNullException.ThrowIfNull(backend);
        var result = DeepStack.Run(() => CompileHere(options, backend, begun ?? new()));
        var unknown = WarningSuppression.Unknown([.. options.Suppress ?? [], .. options.WarningsAsErrors ?? [], .. options.WarningsNotAsErrors ?? []])
            .Distinct(StringComparer.OrdinalIgnoreCase).Select(name => Diagnostic.OfTheCommandLine($"no warning of this compiler is named {name}"));   // not a COBOL word: a diagnostic's name
        return result with { Diagnostics = [.. result.Diagnostics, .. unknown] };
    }

    /// <summary><see cref="Compile"/>, on the stack it runs on.</summary>
    private static Result CompileHere(Options options, CodeGenBackend backend, Frontend.Common.CompilationInputs inputs)
    {
        // The one ambient-input record of this compilation: every read below that is not the
        // options themselves (the source-existence probe, the default-library probe, the front end's source and
        // copybook reads, a directive's environment read, the emitter's WHEN-COMPILED clock) goes through it. A listing names
        // each file it lists by its digest, so only a compilation that writes one hashes what it reads.
        if (options.Listing is not { } request) return CompileReadable(options, backend, inputs, listing: null).Promoted(options);
        inputs.DigestsFiles = true;
        var facts = new WiseOwl.Cobol.Compiler.Listing.ListingFacts(request, inputs, options.SourcePath, options.OutputDll(),
            options.Edition, Frontend.Common.CompilationInputs.CompileClock);
        var result = CompileReadable(options, backend, inputs, facts).Promoted(options);
        if (facts.Frontend is null || result.OutputsRefused) return result;   // no source text was read: nothing to list; or no output may be written
        facts.DepositDiagnostics([.. result.Diagnostics.Where(d => !d.IsOfTheHost)]);   // every return carries them
        if (request.Sections.Contains(WiseOwl.Cobol.Listing.ListingSection.Options))
            facts.DepositOptions(OptionsSectionBuilder.Build(options, backend.Id));
        using var listingSpan = WiseOwl.Cobol.Frontend.Diagnostics.PhaseTimings.Begin(WiseOwl.Cobol.Frontend.Diagnostics.CompilePhase.Listing);
        if (WiseOwl.Cobol.Compiler.Listing.ListingWriter.Write(facts, ListingOutcomeOf(result.Status),
            result.Backend is { } used ? BackendNames.Of(used) : null) is not { } written) return result;
        return result with
        {
            // A listing is an output the user asked for: the host's refusal of one fails a compilation that had succeeded, as its refusal
            // of the assembly does. The listing itself names the outcome of the compilation it lists.
            Status = result.Success && written.Errors.Count > 0 ? Outcome.OutputNotWritable : result.Status,
            Listing = written.Document,
            OutputFiles = [.. result.OutputFiles, .. written.Files],
            Diagnostics = [.. result.Diagnostics, .. written.Errors],
        };
    }

    /// <summary>The outcome as the listing names it: every outcome that read the source, by its own name (the Unit assembly's
    /// <c>ListingOutcomeMapTests</c> holds it total).</summary>
    internal static WiseOwl.Cobol.Listing.ListingOutcome ListingOutcomeOf(Outcome outcome) => outcome switch
    {
        Outcome.Success => WiseOwl.Cobol.Listing.ListingOutcome.Success,
        Outcome.FrontendError => WiseOwl.Cobol.Listing.ListingOutcome.FrontendError,
        Outcome.BindError => WiseOwl.Cobol.Listing.ListingOutcome.BindError,
        Outcome.BackendError => WiseOwl.Cobol.Listing.ListingOutcome.BackendError,
        Outcome.BackendRefused => WiseOwl.Cobol.Listing.ListingOutcome.BackendRefused,
        Outcome.OutputNotWritable => WiseOwl.Cobol.Listing.ListingOutcome.OutputNotWritable,
        _ => throw new ArgumentOutOfRangeException(nameof(outcome), outcome, "an outcome that read no source has no listing"),
    };

    /// <summary>The front end the compilation of <paramref name="options"/> runs (the one construction, which the listing's
    /// no-work drift test reads): it records listing facts only when <paramref name="recordsListing"/>.</summary>
    internal static Frontend.Pipeline.FrontendDriver NewFrontend(Options options, Frontend.Common.CompilationInputs inputs, bool recordsListing)
    {
        // The implementor-defined default COBOL library (ISO §2023:7.2.3.4 GR3, "the implementor defines the
        // mechanism for identifying the default COBOL library"): in NIST mode it is the `copylib/` directory
        // sibling to the source's directory, so the SM COPY suite resolves its K*/KP*/ALTLB texts.
        // Appended AFTER caller-supplied paths so an explicit --copy outranks the convention.
        var copyPaths = new List<string>(options.CopyPaths ?? []);
        if (options.NistTestName is not null
            && Path.GetDirectoryName(Path.GetFullPath(options.SourcePath)) is { } srcDir
            && Path.GetFullPath(Path.Combine(srcDir, "..", "copylib")) is { } copylib
            && inputs.DirectoryExists(copylib))
            copyPaths.Add(copylib);
        return new Frontend.Pipeline.FrontendDriver(new Frontend.Pipeline.FrontendOptions
        {
            Inputs = inputs,
            NistTestName = options.NistTestName,
            Edition = options.Edition,
            // The preprocessor-level removal gates honor the same severity axis.
            InitialFormat = options.SourceFormat,   // §2023:7.3.24.3 GR2 fixed by default
            RecordsListing = recordsListing,   // No listing, no listing work
            CopySearchPaths = copyPaths,
        });
    }

    /// <summary><see cref="CompileCore"/>, whose inputs are there but may not be readable: another program holds a file, or the user may not read it. That is a fault of
    /// the command line, as a file that is not there.</summary>
    private static Result CompileReadable(Options options, CodeGenBackend backend, Frontend.Common.CompilationInputs inputs,
        WiseOwl.Cobol.Compiler.Listing.ListingFacts? listing)
    {
        try
        {
            return CompileCore(options, backend, inputs, listing);
        }
        catch (Frontend.Common.UnreadableInputException unreadable)
        {
            return new Result(Outcome.SourceNotFound, "", null) { Inputs = inputs, Diagnostics = [Diagnostic.OfTheHost(unreadable.Message)] };
        }
    }

    /// <summary>The compilation itself, every return point of it; <paramref name="listing"/> collects the listing's facts, or is
    /// null when none is asked for.</summary>
    private static Result CompileCore(Options options, CodeGenBackend backend, Frontend.Common.CompilationInputs inputs,
        WiseOwl.Cobol.Compiler.Listing.ListingFacts? listing)
    {
        // No output is a file the compilation reads, nor two outputs one file: asked of the files the options name before the source is
        // compiled, and again as the compilation learns of more, always before it writes one. The host's report comes first: it is written of a
        // compilation that ends at once too.
        var files = options.FilesRead(inputs);
        Result? OutputsRefused(IReadOnlyList<Frontend.Diagnostics.CompileOutputLine> compileOutput) =>
            files.Conflict is not { } conflict ? null
                : new Result(Outcome.OutputNotWritable, "", null)
                    { Inputs = inputs, OutputsRefused = true, CompileOutput = compileOutput, Diagnostics = [Diagnostic.OfTheHost(conflict)] };
        if (OutputsRefused([]) is { } reportOverAnInput) return reportOverAnInput;
        if (options.SourcePaths().Where(source => !inputs.FileExists(source)).ToList() is { Count: > 0 } missing)
            return new Result(Outcome.SourceNotFound, "", null)
                { Inputs = inputs, Diagnostics = [.. missing.Select(source => Diagnostic.OfTheHost($"source file not found: {Frontend.Common.UnreadableInputException.Shown(source)}"))] };
        var resources = (options.Resources ?? []).Select(ResourceOption.Read).ToList();
        if (resources.Where(r => !inputs.FileExists(r.File)).ToList() is { Count: > 0 } absent)
            return new Result(Outcome.SourceNotFound, "", null)
                { Inputs = inputs, Diagnostics = [.. absent.Select(r => Diagnostic.OfTheHost($"resource file not found: {r.File}"))] };
        ImmutableArray<AssemblyResource> carried = options.CheckOnly ? [] : [.. resources.Select(r => new AssemblyResource(r.Name, [.. inputs.ReadFile("the resource file", r.File)]))];
        StrongName? strongName = null;
        if (options.KeyFile is { } keyFile)
        {
            string? why = "there is no such file";
            if (inputs.FileExists(keyFile)) strongName = StrongName.Read(inputs.ReadFile("the key file", keyFile), options.Signing, out why);
            if (strongName is null)
                return new Result(Outcome.SourceNotFound, "", null) { Inputs = inputs, Diagnostics = [Diagnostic.OfTheHost($"the key file '{keyFile}' cannot sign the assembly: {why}")] };
        }
        // The output must be a file in a directory, since the runtime is deployed beside it and the default
        // external repository is that directory. A device (`-o NUL`, or `/dev/null` from a POSIX shell on Windows), a
        // volume root or a directory names none, and is refused here as a fault of the command line rather than failing deep
        // in the bind or at the write, after the whole compilation (Options.OutputPathFault).
        if (options.OutputPathFault() is { } fault)
            return new Result(Outcome.OutputNotWritable, "", null)
                { Inputs = inputs, Diagnostics = [Diagnostic.OfTheHost(fault)] };
        options.AddFilesWritten(files, backend);
        if (OutputsRefused([]) is { } namedTwice) return namedTwice;

        // Front-end: preprocess + parse.
        var suppression = WarningSuppression.Of(options.Suppress ?? []);
        var diagnostics = new DiagnosticBag { Suppression = suppression, Edition = options.Edition };
        var frontend = NewFrontend(options, inputs, recordsListing: listing is not null);
        var parsed = frontend.Parse(options.SourcePaths(), diagnostics);
        if (OutputsRefused(diagnostics.CompileOutput) is { } overLibraryText) return overLibraryText;
        var tree = parsed.Tree;
        listing?.DepositFrontend(parsed);   // the listed pass

        // Bind under the targeted edition, then emit typed-native C#. The bind phase
        // (CompilationGroupBinder.Bind) runs the declared manifest of passes, whose named terminal pass is the
        // one version-conformance pass, the sole edition gate: its parse-tree arm fires the
        // syntactic introduction/removal/phrase gates and the §2023:8.9 reserved-word funnel on recognition, its
        // bound-tree arm the semantic gates. So the returned BoundCompilation already carries every
        // edition diagnostic on the sink, for both a full compile and a CheckOnly verdict. Edition-gating
        // diagnostics (each edition is its own compiler: a construct the targeted edition lacks or forbids rejects the
        // program) are semantic errors, not runtime guards; they fail the compile here, before emit, since a removed
        // or not-yet-introduced construct may have no emit path at all (no code generation on an
        // errored tree). parsed.Directives carries the >>TURN directive events (ISO §2023:7.3.25) that build the
        // group's compile-time TurnState.
        // The edition sink of a bind: the program's own, and a check sink for a bind whose only output is its diagnostics (the other
        // reading of the debugging lines, OtherDebuggingReadingCheck), which publishes nothing and records nothing for a listing.
        Binding.EditionContext NewEdition(bool check) => new(options.Edition)
            {
                // Bind-time diagnostics and the bound tree's user-facing lines (DEBUG-LINE,
                // EXCEPTION-LOCATION) name the file and line the user edits, through the frontend's origin map.
                LineMap = parsed.LineMap,
                SourceFile = options.SourcePath,
                Sources = parsed.Sources,
                LaterSourcesAnswer = options.RepositoryUpdate,
                // The COBOL-85 area-placement rules read where each token begins its fixed-form line.
                Areas = parsed.Areas,
                // Below COBOL-2002 a COPY statement's text-name and library-name are user-defined words of the program.
                CopyNames = parsed.CopyNames,
                // The compilation's over-punch convention travels to the emitter on the same
                // per-compilation object the edition does (DataBinder.Edition → EmitContext.SignEncoding), so every
                // NumProfile and every signed class condition this compile emits states one convention.
                SignEncoding = options.SignEncodingInForce(),
                // The form DISPLAY gives a numeric operand rides the same per-compilation object, and is
                // read by the DISPLAY emitter alone (EmitContext.NumericDisplay).
                NumericDisplay = options.NumericDisplay,
                // The §2023:4.2.10 warning mechanism rides the same per-compilation object, and is read by
                // EditionContext.Extension alone.
                FlagExtensions = options.FlagExtensions,
                // --suppress rides the same object, and is asked by the one way a warning is kept.
                Suppression = suppression,
                // The §2023:4.2.2 conformance-checking suboption rides the same object, and is read by the
                // conformance checks alone (EditionContext.ConformanceChecking).
                ConformanceChecking = options.ConformanceChecking,
                // --repository-update rides the same per-compilation object to the binder, which writes each
                // published unit's record at the end of the bind. A check-only compile writes no module, so it publishes nothing.
                RepositoryUpdate = options.RepositoryUpdate && !options.CheckOnly && !check,
                // --repository-definitions rides with it: whether a published class carries its definition (RepositoryPublication).
                RepositoryDefinitions = options.RepositoryDefinitions,
                // The screens of the bind skip a word or literal the client wrote into this expansion's text.
                ClientWritten = options.ClientWritten,
                UnrecordedReferences = options.UnrecordedReferences,
                // The bind finishes the symbol table only for a listing that reads it.
                RecordsSymbols = !check && listing is not null && WiseOwl.Cobol.Compiler.Listing.ListingFacts.ReadsSymbols(listing.Request),
                RecordsNames = !check && listing is not null && WiseOwl.Cobol.Compiler.Listing.ListingFacts.ReadsNames(listing.Request),
                RecordsReferences = !check && listing is not null && WiseOwl.Cobol.Compiler.Listing.ListingFacts.ReadsReferences(listing.Request),
            };
        var edition = NewEdition(check: false);
        // The >>COBOL-WORDS directive's SR3/SR4 verdict (COBOL1623, ISO §2023:7.3.10.3) is judged here, on the directive stage's map
        // and before the frontend gate: it needs no parse tree, so a program that also fails to parse reports it beside the parse
        // errors instead of losing it behind them. When the program parses, the same diagnostics stay on the
        // edition's sink and go on to the bind.
        Validation.CobolWordsCategoryPass.Run(parsed.Directives.CobolWordsMap, edition);
        Validation.CobolWordsCategoryPass.RunOmitted(parsed.OmittedCobolWords, diagnostics);
        // The records of the diagnostics reported so far, and of <later> (an expansion's own compilation, the backend), in the order of
        // the source: the one list every return below carries as Result.Diagnostics.
        Diagnostic[] Reported(IEnumerable<Diagnostic>? later = null) =>
            DiagnosticOrder.BySource([.. diagnostics.Diagnostics, .. edition.Records, .. later ?? []]);
        // Under --source-format auto a refused source says which format it was read in and why: a wrong choice shows as
        // errors that have nothing to do with the program.
        void NoteDetectedFormat()
        {
            foreach (string source in options.SourcePaths())
                if (parsed.Listed.ReferenceFormats.TryGetValue(source, out var map) && map.Detection is { } detection)
                    diagnostics.ReportWarning(WiseOwl.Cobol.Editions.Diagnostics.DiagnosticCatalog.SourceFormatDetected.Code, detection.Account(),
                        new SourceLocation(source, 0, detection.FirstDissentingLine, 0), Frontend.Common.TextSpan.Empty);
        }
        if (tree is null || diagnostics.HasErrors)
        {
            NoteDetectedFormat();
            if ((tree ?? parsed.RecoveredTree) is { } refused) Validation.FaultedSourceScreens.Run(refused, edition, diagnostics.Diagnostics);
            // The directive stage's verdict and the screens' reports are found after the parse, and at one position each stands before
            // the parse error it can explain.
            diagnostics.AddBeforeEffects(edition.Records, from: 0);
            return new Result(Outcome.FrontendError, "", null)
                { Inputs = inputs, CompileOutput = diagnostics.CompileOutput, Diagnostics = DiagnosticOrder.BySource(diagnostics.Diagnostics) };
        }
        // The external repository (ISO §2023:8.13): the --repository directories, else the
        // output directory, then the --reference assemblies; the output itself is never resolved against.
        string outputDll = options.OutputDll();
        var repository = new Binding.Repository.RepositorySearchSpace(
            options.RepositoryDirectories(),
            DirectoriesNamed: options.RepositoryPaths is not null,
            options.ReferencePaths ?? [], outputDll, options.RepositoryCheck, inputs);
        WiseOwl.Cobol.Compiler.Binding.Bound.BoundCompilation bound;
        IReadOnlyList<string> repositoryFiles;
        try
        {
            var binder = new CompilationGroupBinder();
            using var bindSpan = WiseOwl.Cobol.Frontend.Diagnostics.PhaseTimings.Begin(WiseOwl.Cobol.Frontend.Diagnostics.CompilePhase.Bind);
            bound = binder.Bind(tree, edition, parsed.Directives, repository, options.PublishAs,   // ends with the conformance pass
                new Binding.MainProgramRule(options.MainProgram, options.Library));
            repositoryFiles = binder.RepositoryFilesUsed;
            // §1985:VI.7.3 under the binder's syntax rules: each other reading of the debugging lines whose parse was clean, bound
            // check-only (a COBOL-85 program with debugging lines only).
            OtherDebuggingReadingCheck.Run(parsed, edition, () => NewEdition(check: true), repository, options.SourcePath);
            // The finished symbol table, when the bind accepted the program (a refused program has none).
            if (binder.Symbols is { } symbols && !edition.HasErrors) listing?.DepositSymbols(symbols);
        }
        catch (Binding.Passes.DataDivisionRefused)
        {
            // A data item past the size limit (COBOL7641) ends the binding there, before any pass narrows its size:
            // the diagnostics reported so far are the answer.
            return new Result(Outcome.BindError, "", null)
                { Inputs = inputs, CompileOutput = diagnostics.CompileOutput, Diagnostics = Reported() };
        }
        foreach (string assembly in repositoryFiles) files.Reads("the assembly of the external repository", assembly);
        if (OutputsRefused(diagnostics.CompileOutput) is { } overARepositoryAssembly) return overARepositoryAssembly;   // a refused source has a listing and a report too
        if (edition.HasErrors)
        {
            NoteDetectedFormat();
            return new Result(Outcome.BindError, "", null)
                { Inputs = inputs, CompileOutput = diagnostics.CompileOutput, Diagnostics = Reported() };
        }

        // A main program that --main names and the sources do not define is a fault of the command line.
        if (options.MainProgram is { } main && bound.MainUnit is null)
            return new Result(Outcome.BindError, "", null)
                { Inputs = inputs, CompileOutput = diagnostics.CompileOutput, Diagnostics = [.. Reported(), Diagnostic.OfTheHost(NoSuchMain(main, bound))] };
        // An accepted source read under a detected fixed form says what that reading dropped.
        foreach (var dropped in Frontend.Parsing.MarginRCutScreen.DroppedUnderDetectedFormat(
                     parsed.Listed.ReferenceFormats, parsed.Areas, diagnostics.Diagnostics))
            diagnostics.ReportWarning(dropped.Code, dropped.Message, dropped.Location!.Value, dropped.Span);
        // A warning the compilation treats as an error refuses it here, before anything is written, as an error does.
        if (Reported().Any(WarningPromotion.Of(options.WarningsAsErrors, options.WarningsNotAsErrors, options.Edition).Promotes))
            return new Result(Outcome.BindError, "", null)
                { Inputs = inputs, CompileOutput = diagnostics.CompileOutput, Diagnostics = Reported() };

        // Check-only: every edition-gating diagnostic is now produced (parse + the bind manifest incl. its
        // terminal conformance pass), so the compile verdict is settled, the verdict already includes the pass's
        // edition diagnostics, and no C# text is ever built on this path. Skip the back end (emit and the
        // dll/g.cs writes, the dominant cost) since no runnable assembly is wanted (a sweep across editions,
        // CLI `check-batch`).
        if (options.CheckOnly)
            return new Result(Outcome.Success, "", null)
                { Inputs = inputs, CompileOutput = diagnostics.CompileOutput, Diagnostics = Reported(), UnreportedExtensions = [.. edition.UnreportedExtensions] };

        foreach (string assembly in bound.Expansions.All.Where(e => e.Where is Binding.Model.ExpansionWhere.Imported).Select(e => e.HoldingFile!))
            files.Reads("the assembly of the external repository", assembly);
        foreach (string own in bound.Expansions.ToWrite.Select(e => e.Placement.HoldingFile!))
            files.WritesAssembly(backend, own, $"the assembly of the expansion {Path.GetFileNameWithoutExtension(own)}");
        if (OutputsRefused(diagnostics.CompileOutput) is { } overAnAssembly) return overAnAssembly;

        // The back end (CodeGenBackend): render the bound tree and produce the assembly.
        // Everything after Bind sits behind the contract, and the host chose the implementation. Emit is unreachable when any
        // errors exist (above).
        // An expansion whose code names nothing of this group is compiled apart, into an assembly of its own that the
        // group then names a type of, so it is written before the group's module, which references it.
        // The write phase is where the file system answers. An output the host refuses
        // (`-o /dev/null` on Linux, whose `.g.cs` sibling cannot be created; a directory the user may not write) is a fault of
        // the command line, OutputNotWritable with the host's own words, never an unhandled exception. Only the two exception
        // types the file system raises are taken; anything else is the compiler's own failure and still propagates. An
        // expansion's own assembly is written by a nested Compile, which answers the same way: its Outcome travels back in
        // Written.Failure, so a refused write there is OutputNotWritable too and never a BackendError. What the phase gathered
        // before the host refused (the expansions' warnings, which the group's report has withdrawn, and the files already
        // written) stays in the result.
        ExpansionAssemblies.Written? expansion = null;
        try
        {
            expansion = ExpansionAssemblies.Write(bound.Expansions, options, edition, backend);
            if (expansion.Failure != Outcome.Success)
                return new Result(expansion.Failure, outputDll, expansion.GeneratedSourcePath)
                    { Inputs = inputs, CompileOutput = diagnostics.CompileOutput, OutputFiles = expansion.Files, Diagnostics = Reported(expansion.Diagnostics) };
            // The generated text is the same on every host whatever its culture (InvariantCultureScope).
            BackendArtifact artifact;
            using (InvariantCultureScope.Enter())
                artifact = backend.Emit(bound, new BackendOptions(
                    outputDll, Path.GetFileNameWithoutExtension(outputDll), edition.Edition, Inputs: inputs,
                    RepositoryReferences: [.. bound.Imported.Assemblies, .. bound.Expansions.ReferencedAssemblies],
                    DocumentRoot: SourceDocuments.RootOf(options.SourcePaths()),
                    Attributes: AssemblyAttributeOption.Read(options.AssemblyAttributes ?? []),
                    Resources: carried,
                    StrongName: strongName));
            if (!artifact.Success)
                return new Result(artifact.BeyondLimit ? Outcome.BindError : artifact.Refused ? Outcome.BackendRefused : Outcome.BackendError, outputDll, artifact.GeneratedSourcePath)
                    {
                        Inputs = inputs, CompileOutput = diagnostics.CompileOutput, OutputFiles = [.. expansion.Files, .. artifact.OutputFiles],
                        Diagnostics = Reported([.. expansion.Diagnostics, .. artifact.Diagnostics.Errors()]),
                        Backend = backend.Id,
                    };

            // The listing's object-code map reads the assembly and its PDB, which the backend names.
            listing?.DepositObjectCode(outputDll, artifact.PdbPath);
            return new Result(Outcome.Success, outputDll, artifact.GeneratedSourcePath)
            {
                Inputs = inputs, CompileOutput = diagnostics.CompileOutput, OutputFiles = [.. expansion.Files, .. artifact.OutputFiles],
                Library = artifact.Library, Diagnostics = Reported(expansion.Diagnostics), UnreportedExtensions = [.. edition.UnreportedExtensions],
                Backend = backend.Id,
            };
        }
        catch (Exception e) when (e is IOException or UnauthorizedAccessException)
        {
            return new Result(Outcome.OutputNotWritable, outputDll, null)
            {
                Inputs = inputs, CompileOutput = diagnostics.CompileOutput, OutputFiles = expansion?.Files ?? [],
                Diagnostics = Reported([.. expansion?.Diagnostics ?? [], Diagnostic.OfTheHost($"cannot write the output of '{outputDll}': {e.Message}")]),
            };
        }
    }

    private static string NoSuchMain(string name, WiseOwl.Cobol.Compiler.Binding.Bound.BoundCompilation bound)
    {
        var programs = Binding.MainProgramRule.Candidates(bound.Units).Select(p => p.WrittenName).ToList();
        return $"no program '{name}' to start (--main): "
            + (programs.Count == 0 ? "the sources define no program" : $"the sources define {string.Join(", ", programs)}");
    }
}
