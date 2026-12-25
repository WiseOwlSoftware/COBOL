// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Backend;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Compiler;

/// <summary>
/// Drives the WiseOwl COBOL compile pipeline end-to-end: COBOL source → typed-native C# → a runnable .NET assembly.
/// This is the library entry point the CLI (<c>WiseOwl.Cobol.Cli</c>) and the tests call; it owns no console I/O and
/// no process control, returning a structured <see cref="Result"/> the caller maps to exit codes / assertions.
/// </summary>
public static class CompilerDriver
{
    /// <summary>Inputs to a single compilation.</summary>
    /// <param name="SourcePath">Path to the COBOL source file.</param>
    /// <param name="OutputPath">Output assembly path; defaults to the source path with a <c>.dll</c> extension.</param>
    /// <param name="NistTestName">When set, enables NIST CCVS placeholder preprocessing for that test.</param>
    /// <param name="Edition">The validated edition the compilation targets, with its strict/permissive severity axis
    /// (<see cref="Editions.EditionInfo"/>). REQUIRED: the driver has no default edition of its own. The
    /// command line builds it with <see cref="Editions.EditionInfo.Of(int, bool)"/> from <c>--std</c> (defaulting to
    /// <see cref="Editions.EditionInfo.Latest"/>, owner decision DEVLOG 519; docs/VERSION_TEST_MATRIX_DESIGN.md §10 #2) and
    /// <c>--permissive</c>. A year outside <see cref="Editions.EditionInfo.All"/> is unrepresentable (the type's one constructor
    /// is behind <c>Of</c>), and a <c>default(EditionInfo)</c> is refused when the options are made. Permissive accepts constructs the targeted edition REMOVED, emitting a warning and the
    /// pre-removal semantics (the documented migration mode, VERSION_TEST_MATRIX_DESIGN §10 #1); strict (the default for every
    /// named <c>--std</c>) rejects them. Introduction gating is unaffected.</param>
    /// <param name="CopyPaths">Directories searched for COPY copybooks, in order.</param>
    /// <param name="CheckOnly">Parse + bind + the version-conformance pass ONLY — do NOT run the
    /// back end and write no <c>.dll</c>/<c>.g.cs</c>. Every edition-gating diagnostic (the "does this compile at
    /// edition X" question the INV-1 continuity sweep asks) is produced in Phase 1/2, BEFORE the backend, so a check-only
    /// compile is verdict-equivalent to a full one for that question while skipping the backend — the dominant
    /// cost. Backend (C#-type) errors are NOT surfaced (they are not an edition-continuity concern).</param>
    /// <param name="SignEncoding">The DISPLAY over-punch convention for a signed item whose sign is not written
    /// SEPARATE CHARACTER (CLI <c>--sign-encoding</c>). ISO §2023:13.18.52.4
    /// GR4 leaves the representation to the implementor and GR5 b) the valid-sign set — Annex A.1 items 177 and
    /// 178 — and the owner's answer is both conventions behind one option, defaulting to
    /// <see cref="Runtime.SignEncoding.Ibm"/> (IBM / Micro Focus compatibility). Orthogonal to
    /// <paramref name="Edition"/>: every edition grants the same latitude.</param>
    /// <param name="SourceFormat">The reference format the compilation group starts in (CLI <c>--source-format</c>):
    /// fixed form, ISO §2023:7.3.24.3 GR2's default, unless free form or the documented auto-detection
    /// extension is selected (§2023:4.2.10 GR3 — docs/CONFORMANCE.md DOC-A.1-158).</param>
    /// <param name="FlagExtensions">The §2023:4.2.10 warning mechanism (CLI <c>--flag-extensions</c>):
    /// "An implementation shall provide a warning mechanism that optionally may be invoked by the user at compile time
    /// to indicate use of a nonstandard extension in a compilation group". When set, every use of a syntactically
    /// distinguishable extension of the register (<see cref="Editions.NonstandardExtensionRegister"/>) is named by a
    /// COBOL2894 warning. Orthogonal to <paramref name="Edition"/>.</param>
    /// <param name="NumericDisplay">The form DISPLAY gives a numeric operand (CLI <c>--numeric-display</c>;
    /// owner decision PB3467). ISO §2023:14.9.11.4 GR1 leaves the device conversion to the implementor (Annex A.1
    /// item 56): the default is <see cref="Binding.Model.NumericDisplayForm.Decimal"/> (the decimal point and a leading
    /// sign, GnuCOBOL 3.2.0's default form) and <see cref="Binding.Model.NumericDisplayForm.Digits"/> keeps the digit image.
    /// Orthogonal to <paramref name="Edition"/>: every edition grants the same latitude.</param>
    /// <param name="RepositoryUpdate">Whether the compilation updates the external repository (CLI
    /// <c>--repository-update on|off</c>, default on; ISO §2023:8.13: "The implementor shall provide a mechanism that allows the
    /// user to specify whether to update the external repository when a compilation unit is compiled";
    /// DESIGN-external-repository §9.1). ON is the state §2023:8.4.6.7 names ("if the external repository is updated"), in
    /// which a separately compiled unit binds against this group's signatures; OFF emits the unit index, the host
    /// entries and the registrar only, so the group runs and is locatable by name but no later compilation binds
    /// against it (§2023:7.1).</param>
    /// <param name="RepositoryPaths">The external repository's directories, in search order (CLI <c>--repository DIR</c>,
    /// repeatable; DESIGN-external-repository §9.3): where a REPOSITORY specifier the compilation group cannot answer is
    /// looked for (ISO §2023:12.3.8.4 GR10c / GR11 c)). Null means the output directory. Annex A.1 item 66
    /// (docs/CONFORMANCE.md DOC-A.1-66).</param>
    /// <param name="ReferencePaths">Assemblies searched after the directories, in order (CLI <c>--reference FILE.dll</c>,
    /// repeatable).</param>
    /// <param name="RepositoryCheck">Whether the compilation flags a unit whose signature differs from the information the
    /// external repository holds for it (CLI <c>--repository-check on|off</c>, default on; ISO §2023:8.13: "The implementor shall
    /// provide a mechanism that allows the user to specify whether to flag differences in prototypes and definitions in the
    /// compilation group from the information in the external repository"; REPO-9, DESIGN-external-repository §9.2).</param>
    /// <param name="Listing">The source listing to produce (DESIGN-listing.md sections 4.2 and 8), or null for
    /// none and no listing work at all. An OUTPUT selection: it decides what the build writes, never what a source means. The
    /// per-edition default (on at <c>--std 85</c>, §1985:IV.7.1) is the command line's; the library default is no listing.</param>
    /// <param name="Suppress">The warnings the compilation does not report (CLI <c>--suppress NAME</c>, repeatable; owner
    /// decision D20): each a diagnostic code, a catalog descriptor's id or its family key (<see cref="WarningSuppression"/>). An error is
    /// never muted. Null or empty reports every warning.</param>
    /// <param name="ConformanceChecking">Whether the compilation checks the set of conformance rules of ISO §2023:14.8.2 (Parameters),
    /// §2023:14.8.3 (Returning items) and §2023:9.3.8.2.3 (Conformance between interfaces) at compile time (CLI
    /// <c>--conformance-checking on|off</c>, default on). §2023:4.2.2: the warning mechanism "shall provide a suboption
    /// for selection or suppression of checking for violations of the set of conformance rules". Off asks none of those rules at bind
    /// time (<see cref="Binding.EditionContext.ConformanceChecking"/>; docs/INTERPROGRAM_DESIGN.md D9), and the standard defines no
    /// result for a nonconforming activation.</param>
    /// <param name="RepositoryDefinitions">Whether each published class that is not FINAL carries its definition (CLI
    /// <c>--repository-definitions on|off</c>, default off; DESIGN-external-repository §0 item 10): its source text after text manipulation, its
    /// REPOSITORY's resolutions and its <c>CompileState</c>, so that a module compiled later can bind it again as a copy in a subclass of several
    /// superclasses (docs/OO_DESIGN.md, "A copy of an imported class"; §2002:9.3.9). The definition is the publisher's source, so carrying it is
    /// the publisher's choice (docs/OO_DESIGN.md, "A copy of an imported class", R1). Read only under <paramref name="RepositoryUpdate"/>, which writes the records.</param>
    public sealed record Options(
        string SourcePath,
        Editions.EditionInfo Edition,
        string? OutputPath = null,
        string? NistTestName = null,
        IReadOnlyList<string>? CopyPaths = null,
        bool CheckOnly = false,
        SignEncoding SignEncoding = SignEncoding.Ibm,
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
        bool RepositoryDefinitions = false)
    {
        /// <summary>The edition, refused at the composition root when it names none: a
        /// <c>default(EditionInfo)</c> handed to the constructor or to a <c>with</c> expression throws here, before any
        /// compilation reads it, since <see cref="Editions.EditionInfo.Of(int, bool)"/> re-reads its year.</summary>
        public Editions.EditionInfo Edition { get; init => field = Named(value); } = Named(Edition);

        private static Editions.EditionInfo Named(Editions.EditionInfo edition) => Editions.EditionInfo.Of(edition.Year, edition.Permissive);

        /// <summary>The identity this compilation's one class or interface PUBLISHES as an expansion of a parameterized definition: set by
        /// the compilation of an expansion's own assembly (<see cref="ExpansionAssemblies"/>, DESIGN-external-repository §10.5), whose source
        /// is the expansion's text and so cannot state the specifier that asked for it. Null for every compilation a user asks for.</summary>
        internal Binding.Model.ExpansionIdentity? PublishAs { get; init; }

        /// <summary>Where the bind lists each written data reference it recorded as nothing
        /// (<see cref="Binding.EditionContext.UnrecordedReferences"/>). Null for every compilation a user asks for.</summary>
        internal ICollection<string>? UnrecordedReferences { get; init; }

        /// <summary>Which tokens of the source the CLIENT wrote, for the compilation of an expansion's own assembly: the
        /// group that asked for the expansion screened them where it wrote them, so this compilation does not report one again at the
        /// EXPANDS entry. Every other compilation reads its own source, all of it its own.</summary>
        internal ClientWrittenTokens ClientWritten { get; init; } = ClientWrittenTokens.FlaggedOnly;

        /// <summary>The construction switch of the screen module (docs/rearchitecture/DESIGN-screen-facility.md section 8): on, the
        /// funnel <see cref="Binding.ScreenFacility"/> reports nothing and the screen binders run. No command-line option, environment
        /// variable or directive sets it, because the module is not claimed (§2023:A.4.1); only a test project does.</summary>
        internal bool ScreenUnderConstruction { get; init; }

        // The four below are METHODS, not properties: they are derived from the options, never options themselves, and every
        // public property of this record is an input the compiled-program cache keys on and CompileStateDriftTests classifies.

        /// <summary>The assembly this compilation writes: <see cref="OutputPath"/>, else the source path with a <c>.dll</c>
        /// extension.</summary>
        public string OutputDll() => OutputPath ?? Path.ChangeExtension(SourcePath, ".dll");

        /// <summary>The directory <see cref="OutputDll"/> is written in, where the runtime is deployed beside it and the default
        /// external repository is (DESIGN-external-repository §9.3). Null when the path names no file in a directory: a device
        /// such as <c>NUL</c> (which a POSIX shell's <c>/dev/null</c> becomes on Windows), a volume root, or an empty path.
        /// <see cref="Compile"/> refuses such an output before anything else reads this.</summary>
        public string? OutputDirectory() =>
            OutputDll() is { } dll && !string.IsNullOrWhiteSpace(dll) ? Path.GetDirectoryName(Path.GetFullPath(dll)) : null;

        /// <summary>⛔ THE ONE CHECK OF THE OUTPUT OPERAND before anything is compiled (kb/Work PB827): why <see cref="OutputDll"/>
        /// cannot be a file the compilation writes, or null when it can be tried. It names no file in a directory (a device,
        /// a volume root, an empty path); it names a directory (`-o outdir`, `-o outdir/`), which the write would meet only after
        /// the whole compilation, as an access fault or an assembly with an empty name; or a directory it must be written in
        /// cannot be created because a FILE stands at that path. A fault the host raises only at the write (a read-only
        /// directory, a file another process holds) is still reported there, as <see cref="Outcome.OutputNotWritable"/>.</summary>
        internal string? OutputPathFault()
        {
            string dll = OutputDll();
            if (OutputDirectory() is not { } directory)
                return $"output path '{dll}' names no file in a directory (a device such as NUL, or a volume root): "
                    + "write the assembly to a file path (`cobol check-batch` checks sources without writing one)";
            if (Path.EndsInDirectorySeparator(dll) || Directory.Exists(dll))
                return $"output path '{dll}' names a directory, not a file: give the assembly's file path "
                    + $"(-o {Path.Combine(Path.TrimEndingDirectorySeparator(dll), Path.GetFileNameWithoutExtension(SourcePath) + ".dll")})";
            for (string? ancestor = directory; ancestor is not null && !Directory.Exists(ancestor); ancestor = Path.GetDirectoryName(ancestor))
                if (File.Exists(ancestor))
                    return $"output path '{dll}' cannot be written: '{ancestor}' is a file, so the directory the assembly "
                        + "is written in cannot be created there";
            return null;
        }

        /// <summary>The external repository's directories in search order: <see cref="RepositoryPaths"/>, else the output
        /// directory (DESIGN-external-repository §9.3). The ONE place that default is written: the compilation and each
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
    /// <param name="GeneratedCsPath">The emitted <c>.g.cs</c> path (set once C# is generated).</param>
    /// <param name="Errors">Human-readable diagnostics for a non-success outcome.</param>
    /// <param name="Warnings">Non-failing edition diagnostics (obsolete/archaic 0903 flags; removed constructs
    /// under <see cref="Editions.EditionInfo.Permissive"/> of <see cref="Options.Edition"/>). Present on EVERY outcome, success included — the CLI prints them
    /// to stderr always (P2.1).</param>
    public sealed record Result(
        Outcome Status,
        string OutputDll,
        string? GeneratedCsPath,
        IReadOnlyList<string> Errors,
        IReadOnlyList<string> Warnings)
    {
        /// <summary>True iff the assembly was produced.</summary>
        public bool Success => Status == Outcome.Success;

        /// <summary>The assembly is a LIBRARY: the group has no main program (DESIGN-external-repository §7.2), so a .NET
        /// host loads it and calls its host entries, and nothing launches it.</summary>
        public bool Library { get; init; }

        /// <summary>The back end that produced (or refused) the assembly: the one a composite chose (<c>auto</c>; <see cref="BackendArtifact.Chosen"/>), else the one the host composed. Null when no back end ran.</summary>
        public BackendId? Backend { get; init; }

        /// <summary>Why <c>auto</c> chose <see cref="Backend"/> and not the IL writer (<see cref="BackendArtifact.ChosenReason"/>); null when it did not decline.</summary>
        public string? BackendReason { get; init; }

        /// <summary>The compilation's AMBIENT inputs: every file it read, every path it probed
        /// (found or not), every environment variable a directive consulted, and whether it read the clock. With
        /// <see cref="Options"/> and the compiler's own bits these are EVERYTHING the output depends on — the
        /// dependency record an incremental build or a compiled-program cache keys on.</summary>
        public Frontend.Common.CompilationInputs Inputs { get; init; } = new();

        /// <summary>Every file this compilation WROTE, as full paths (the <c>.g.cs</c>, the assembly, the packaged
        /// runtime config and runtime) — empty when it wrote nothing.</summary>
        public IReadOnlyList<string> OutputFiles { get; init; } = [];

        /// <summary>What the compilation itself transferred to its operator, in order — the lines of every DISPLAY directive
        /// it processed (ISO §2023:7.3.12.4 GR1), each with the compiler stream it is written to. Present on
        /// every outcome the front end ran for; the CLI writes them before the diagnostics.</summary>
        public IReadOnlyList<Frontend.Diagnostics.CompileOutputLine> CompileOutput { get; init; } = [];

        /// <summary>⛔ THE RECORD OF EVERY DIAGNOSTIC OF THE SOURCE (DESIGN-listing.md section 6.3), in the order each phase reported:
        /// the front end's, the binder's, each expansion's own compilation's (located at its EXPANDS entry) and the backend's, errors
        /// and warnings alike, each a <see cref="Diagnostic"/> with its code, severity, message and location. Every line of
        /// <see cref="Errors"/> and <see cref="Warnings"/> that reports one of them is its <see cref="Diagnostic.Render"/>; their other lines
        /// name no source (the source file is missing, the host refused an output) and have no record. Present on every outcome, and
        /// REQUIRED: every return of the driver states it, so a new outcome cannot leave the listing's records empty while its lines
        /// print errors (the listing reads only this, section 6.3).</summary>
        public required IReadOnlyList<Diagnostic> Diagnostics { get; init; }

        /// <summary>The source listing (DESIGN-listing.md section 4.6), when <see cref="Options.Listing"/> asked for one and the
        /// source text was read; null otherwise. Present on every outcome that read the source, failures included.</summary>
        public WiseOwl.Cobol.Listing.ListingDocument? Listing { get; init; }
    }

    /// <summary>Compile <paramref name="options"/> to a runnable console assembly.</summary>
    /// <remarks>⛔ THE LISTING'S ONE EXIT (DESIGN-listing.md section 4.6): the body (<see cref="CompileCore"/>, every return point
    /// of the compilation) deposits each fact into a collector as its phase finishes, and the listing is built from whatever the
    /// collector holds, whichever return was taken. Without <see cref="Options.Listing"/> there is no collector and no listing
    /// work: the body alone.</remarks>
    /// <param name="backend">The back end that renders the bound program (<see cref="CodeGenBackend"/>; kb/Work PB6832): the host
    /// composes it, since the compiler references no back end. A check-only compilation never calls it.</param>
    public static Result Compile(Options options, CodeGenBackend backend)
    {
        ArgumentNullException.ThrowIfNull(backend);
        return DeepStack.Run(() => CompileHere(options, backend));
    }

    /// <summary><see cref="Compile"/>, on the stack it runs on.</summary>
    private static Result CompileHere(Options options, CodeGenBackend backend)
    {
        // The ONE ambient-input record of this compilation: every read below that is not the
        // options themselves (the source-existence probe, the default-library probe, the front end's source and
        // copybook reads, a directive's environment read, the emitter's WHEN-COMPILED clock) goes through it. A listing names
        // each file it lists by its digest, so only a compilation that writes one hashes what it reads.
        if (options.Listing is not { } request) return CompileCore(options, backend, new Frontend.Common.CompilationInputs(), listing: null);
        var inputs = new Frontend.Common.CompilationInputs { DigestsFiles = true };
        var facts = new WiseOwl.Cobol.Compiler.Listing.ListingFacts(request, inputs, options.SourcePath, options.OutputDll(),
            options.Edition, Frontend.Common.CompilationInputs.CompileClock);
        var result = CompileCore(options, backend, inputs, facts);
        if (facts.Frontend is null) return result;   // no source text was read: nothing to list (DESIGN-listing.md section 4.6)
        facts.DepositDiagnostics(result.Diagnostics);   // every return carries them (DESIGN-listing.md section 6.3)
        if (request.Sections.Contains(WiseOwl.Cobol.Listing.ListingSection.Options))
            facts.DepositOptions(OptionsSectionBuilder.Build(options, backend.Id, result.Backend, result.BackendReason));
        using var listingSpan = WiseOwl.Cobol.Frontend.Diagnostics.PhaseTimings.Begin(WiseOwl.Cobol.Frontend.Diagnostics.CompilePhase.Listing);
        if (WiseOwl.Cobol.Compiler.Listing.ListingWriter.Write(facts, ListingOutcomeOf(result.Status),
            result.Backend is { } used ? BackendNames.Of(used) : null, result.BackendReason) is not { } written) return result;
        return result with
        {
            Listing = written.Document,
            OutputFiles = [.. result.OutputFiles, .. written.Files],
            Errors = [.. result.Errors, .. written.Errors],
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
        // The implementor-defined DEFAULT COBOL LIBRARY (ISO §2023:7.2.3.4 GR3 — "the implementor defines the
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
            DialectLevel = options.Edition.Year,
            // The preprocessor-level removal gates (VCR 2/4, W3 — DEVLOG 598) honor the same severity axis.
            Permissive = options.Edition.Permissive,
            InitialFormat = options.SourceFormat,   // §2023:7.3.24.3 GR2 fixed by default
            RecordsListing = recordsListing,   // DESIGN-listing.md section 9: no listing, no listing work
            CopySearchPaths = copyPaths,
        });
    }

    /// <summary>The compilation itself, every return point of it; <paramref name="listing"/> collects the listing's facts, or is
    /// null when none is asked for.</summary>
    private static Result CompileCore(Options options, CodeGenBackend backend, Frontend.Common.CompilationInputs inputs,
        WiseOwl.Cobol.Compiler.Listing.ListingFacts? listing)
    {
        if (!inputs.FileExists(options.SourcePath))
            return new Result(Outcome.SourceNotFound, "", null, [$"source file not found: {options.SourcePath}"], [])
                { Inputs = inputs, Diagnostics = [] };   // its line names no source, so it has no record
        // The output must be a file in a directory, since the runtime is deployed beside it and the default
        // external repository is that directory. A device (`-o NUL`, or `/dev/null` from a POSIX shell on Windows), a
        // volume root or a directory names none, and is refused here as a fault of the command line rather than failing deep
        // in the bind or at the write, after the whole compilation (Options.OutputPathFault).
        if (options.OutputPathFault() is { } fault)
            return new Result(Outcome.OutputNotWritable, "", null, [fault], [])
                { Inputs = inputs, Diagnostics = [] };   // a fault of the command line: no source position, no record

        // Phase 1 — front-end: preprocess + parse.
        var suppression = WarningSuppression.Of(options.Suppress ?? []);
        var diagnostics = new DiagnosticBag { Suppression = suppression, Edition = options.Edition };
        var frontend = NewFrontend(options, inputs, recordsListing: listing is not null);
        var parsed = frontend.Parse(options.SourcePath, diagnostics);
        var tree = parsed.Tree;
        listing?.DepositFrontend(parsed);   // the listed pass (DESIGN-listing.md section 4.4)
        // Frontend WARNINGS (the preprocessor 0902-permissive/0903 gates) ride Result.Warnings on every
        // outcome, merged ahead of the edition channel's — same contract as edition warnings.
        var feWarnings = diagnostics.Diagnostics.Where(d => !d.IsError).Select(d => d.ToString()!).ToList();

        // Phase 2 — BIND under the targeted EDITION, then emit typed-native C#. The Binder phase
        // (BinderDriver.Bind, P6) runs the DECLARED manifest whose NAMED TERMINAL pass is the
        // ONE version-conformance funnel (P3's two-arm pass — the SOLE edition gate: its parse-tree arm fires the
        // syntactic introduction/removal/phrase gates + the §2023:8.9 reserved-word funnel on RECOGNITION, its
        // bound-tree arm the genuinely-semantic gates), so the returned BoundCompilation already carries EVERY
        // edition diagnostic on the sink — for BOTH a full compile and a CheckOnly verdict. Edition-gating
        // diagnostics (the four-compilers rule: a construct the targeted edition lacks or forbids REJECTS the
        // program) are semantic errors, not runtime guards; they fail the compile here, BEFORE emit — a removed
        // or not-yet-introduced construct may have no emit path at all (exit criterion 9: no codegen on an
        // errored tree). parsed.Directives carries the >>TURN directive events (ISO §2023:7.3.25) that build the
        // group's compile-time TurnState (deep-dive D10).
        // The edition sink of a bind: the program's own, and a CHECK sink for a bind whose only output is its diagnostics (the other
        // reading of the debugging lines, OtherDebuggingReadingCheck), which publishes nothing and records nothing for a listing.
        Binding.EditionContext NewEdition(bool check) => new(options.Edition.Year, options.Edition.Permissive)
            {
                // Bind-time diagnostics and the bound tree's user-facing lines (DEBUG-LINE,
                // EXCEPTION-LOCATION) name the file and line the USER edits, through the frontend's origin map.
                LineMap = parsed.LineMap,
                SourceFile = options.SourcePath,
                // The COBOL-85 area-placement rules read where each token begins its fixed-form line.
                Areas = parsed.Areas,
                // Below COBOL-2002 a COPY statement's text-name and library-name are user-defined words of the program.
                CopyNames = parsed.CopyNames,
                // kb/Work PB803: the compilation's over-punch convention travels to the emitter on the SAME
                // per-compilation object the edition does (DataBinder.Edition → EmitContext.SignEncoding), so every
                // NumProfile and every signed class condition this compile emits states one convention.
                SignEncoding = options.SignEncoding,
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
                ScreenUnderConstruction = options.ScreenUnderConstruction,
                // DESIGN-listing.md section 9: the bind finishes the symbol table only for a listing that reads it.
                RecordsSymbols = !check && listing is not null && WiseOwl.Cobol.Compiler.Listing.ListingFacts.ReadsSymbols(listing.Request),
                RecordsNames = !check && listing is not null && WiseOwl.Cobol.Compiler.Listing.ListingFacts.ReadsNames(listing.Request),
                RecordsReferences = !check && listing is not null && WiseOwl.Cobol.Compiler.Listing.ListingFacts.ReadsReferences(listing.Request),
            };
        var edition = NewEdition(check: false);
        // ⛔ The >>COBOL-WORDS directive's SR3/SR4 verdict (COBOL1623, ISO §2023:7.3.10.3) is judged HERE, on the directive stage's map
        // and before the frontend gate: it needs no parse tree, so a program that also fails to parse reports it beside the parse
        // errors instead of losing it behind them. A directive that fails SR3/SR4 on a program that parses
        // reaches the bind with the same diagnostics on the edition's sink, as before.
        Validation.CobolWordsCategoryPass.Run(parsed.Directives.CobolWordsMap, edition);
        Validation.CobolWordsCategoryPass.RunOmitted(parsed.OmittedCobolWords, diagnostics);
        // The records of the diagnostics reported so far, and of <later> (an expansion's own compilation, the backend): the one list
        // every return below carries as Result.Diagnostics (DESIGN-listing.md section 6.3).
        Diagnostic[] Reported(IEnumerable<Diagnostic>? later = null) => [.. diagnostics.Diagnostics, .. edition.Records, .. later ?? []];
        if (tree is null || diagnostics.HasErrors)
            return new Result(Outcome.FrontendError, "", null,
                [.. diagnostics.Diagnostics.Where(d => d.IsError).Select(d => d.ToString()!), .. edition.Diagnostics], feWarnings)
                { Inputs = inputs, CompileOutput = diagnostics.CompileOutput, Diagnostics = Reported() };
        // The external repository (ISO §2023:8.13; DESIGN-external-repository §9.3): the --repository directories, else the
        // output directory, then the --reference assemblies; the output itself is never resolved against.
        string outputDll = options.OutputDll();
        var repository = new Binding.Repository.RepositorySearchSpace(
            options.RepositoryDirectories(),
            DirectoriesNamed: options.RepositoryPaths is not null,
            options.ReferencePaths ?? [], outputDll, options.RepositoryCheck, inputs);
        Binding.Model.BoundCompilation bound;
        try
        {
            var binder = new Binding.BinderDriver();
            using var bindSpan = WiseOwl.Cobol.Frontend.Diagnostics.PhaseTimings.Begin(WiseOwl.Cobol.Frontend.Diagnostics.CompilePhase.Bind);
            bound = binder.Bind(tree, edition, parsed.Directives, repository, options.PublishAs);   // Phase 2a — BIND (terminal = conformance pass)
            // §1985:VI.7.3 under the binder's syntax rules: each other reading of the debugging lines whose parse was clean, bound
            // check-only (a COBOL-85 program with debugging lines only).
            OtherDebuggingReadingCheck.Run(parsed, edition, () => NewEdition(check: true), repository, options.SourcePath);
            // The finished symbol table, when the bind accepted the program (DESIGN-listing.md section 4.3: a refused program has none).
            if (binder.Symbols is { } symbols && !edition.HasErrors) listing?.DepositSymbols(symbols);
        }
        catch (Binding.Passes.DataDivisionRefused)
        {
            // A data item past the size limit (COBOL7641) ends the binding there, before any pass narrows its size:
            // the diagnostics reported so far are the answer.
            return new Result(Outcome.BindError, "", null, edition.Diagnostics, [.. feWarnings, .. edition.Warnings])
                { Inputs = inputs, CompileOutput = diagnostics.CompileOutput, Diagnostics = Reported() };
        }
        if (edition.HasErrors)
            return new Result(Outcome.BindError, "", null, edition.Diagnostics, [.. feWarnings, .. edition.Warnings])
                { Inputs = inputs, CompileOutput = diagnostics.CompileOutput, Diagnostics = Reported() };

        // Check-only: every edition-gating diagnostic is now produced (parse + the bind manifest incl. its
        // terminal conformance pass), so the compile VERDICT is settled — the verdict already includes the pass's
        // edition diagnostics, and no C# text is ever built on this path. Skip emit AND Phase 3 (the back end's
        // backend + the dll/g.cs writes) — the dominant cost — since no runnable assembly is wanted (the INV-1
        // continuity sweep / CLI `check-batch`).
        if (options.CheckOnly)
            return new Result(Outcome.Success, "", null, [], [.. feWarnings, .. edition.Warnings])
                { Inputs = inputs, CompileOutput = diagnostics.CompileOutput, Diagnostics = Reported() };

        // Phases 2b + 3 — the BACK END (CodeGenBackend): render the bound tree and produce the assembly.
        // Everything after Bind sits behind the contract, and the host chose the implementation. Emit is unreachable when any
        // diagnostics exist (above).
        // Placement (a): an expansion whose code names nothing of this group is compiled apart, into an assembly of its own that the
        // group then names a type of (DESIGN-external-repository §10.5) — so it is written BEFORE the group's module, which references it.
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
            string[] warnings = [.. feWarnings, .. edition.Warnings, .. expansion.Warnings];
            if (expansion.Errors.Count > 0)
                return new Result(expansion.Failure, outputDll, expansion.GeneratedCsPath, expansion.Errors, warnings)
                    { Inputs = inputs, CompileOutput = diagnostics.CompileOutput, OutputFiles = expansion.Files, Diagnostics = Reported(expansion.Diagnostics) };
            // The generated text is the same on every host whatever its culture (InvariantCultureScope).
            BackendArtifact artifact;
            using (InvariantCultureScope.Enter())
                artifact = backend.Emit(bound, new BackendOptions(
                    outputDll, Path.GetFileNameWithoutExtension(outputDll), edition.Edition, Inputs: inputs,
                    RepositoryReferences: [.. bound.Imported.Assemblies, .. bound.Expansions.ReferencedAssemblies],
                    DocumentRoot: SourceDocuments.RootOf(options.SourcePath)));
            if (!artifact.Success)
                return new Result(artifact.BeyondLimit ? Outcome.BindError : artifact.Refused ? Outcome.BackendRefused : Outcome.BackendError, outputDll, artifact.GeneratedSourcePath,
                    artifact.Diagnostics.Where(d => d.IsError).Select(d => d.ToString()).ToList(), warnings)
                    {
                        Inputs = inputs, CompileOutput = diagnostics.CompileOutput, OutputFiles = [.. expansion.Files, .. artifact.OutputFiles],
                        Diagnostics = Reported([.. expansion.Diagnostics, .. artifact.Diagnostics.Where(d => d.IsError)]),
                        Backend = artifact.Chosen ?? backend.Id, BackendReason = artifact.ChosenReason,
                    };

            // DESIGN-listing.md section 6.9: the listing's object-code map reads the assembly and its PDB, which the backend names.
            listing?.DepositObjectCode(outputDll, artifact.PdbPath);
            return new Result(Outcome.Success, outputDll, artifact.GeneratedSourcePath, [], warnings)
            {
                Inputs = inputs, CompileOutput = diagnostics.CompileOutput, OutputFiles = [.. expansion.Files, .. artifact.OutputFiles],
                Library = artifact.Library, Diagnostics = Reported(expansion.Diagnostics),
                Backend = artifact.Chosen ?? backend.Id, BackendReason = artifact.ChosenReason,
            };
        }
        catch (Exception e) when (e is IOException or UnauthorizedAccessException)
        {
            return new Result(Outcome.OutputNotWritable, outputDll, null,
                [$"cannot write the output of '{outputDll}': {e.Message}"],
                [.. feWarnings, .. edition.Warnings, .. expansion?.Warnings ?? []])
                { Inputs = inputs, CompileOutput = diagnostics.CompileOutput, OutputFiles = expansion?.Files ?? [], Diagnostics = Reported(expansion?.Diagnostics) };
        }
    }
}
