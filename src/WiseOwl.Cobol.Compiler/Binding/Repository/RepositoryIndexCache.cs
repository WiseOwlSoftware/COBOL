// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Oo;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Runtime.Repository;

namespace WiseOwl.Cobol.Compiler.Binding.Repository;

/// <summary>
/// ⛔ THE EXTERNAL REPOSITORY'S PROVIDER (ISO §2023:12.3.8.4 GR10c / GR11 c), §2023:8.13; DESIGN-external-repository §8.0, §8.2 step
/// 3, §2023:8.3, §2023:8.6): what the compiled assemblies of the search space publish, read through the runtime's
/// <see cref="RepositoryLocator"/> (which file publishes a unit) and the compiler's <see cref="RepositoryReader"/> (its record),
/// and bound into the throw-away forest by <see cref="RepositoryCodec.Decode"/>, which gives each decoded restricted pointer
/// the identity of its prototype's signature (§2023:6.4). Nothing is loaded: the reads are prefetched metadata (§2023:15.1).
/// <list type="bullet">
/// <item><b>Search order (§2023:8.6).</b> Every location in order; in a location the definition before the prototype of the name.
/// The FIRST entry wins. A later entry from another build (another module version id) whose signature differs is REPO-2;
/// the same build in two places is one entry.</item>
/// <item><b>Every reader outcome is reported (§14).</b> An unreadable file the search names for the unit is REPO-3, a malformed
/// or oversized record REPO-4, a description the codec cannot rebuild REPO-5, another schema, runtime major or call ABI REPO-7,
/// an entry built with <c>--repository-update off</c> REPO-8, an object reference to a class or interface identity no class of
/// the group has REPO-11, and a named location that does not exist REPO-10. A query that drew one of them answers nothing and
/// <see cref="Refused"/> says so, so the resolver does not add REPO-1. Each finding is reported once, at the specifier that
/// first asked (every answer is cached).</item>
/// <item><b>Zero cost when unused (§16).</b> Nothing is listed or opened until the first question; a group whose specifiers the
/// group answers asks none, except for the look for a shadow (D-R3 step 3), which opens only an entry of ANOTHER externalized
/// name and reports nothing of it. A question marks the compilation's input record
/// (<see cref="Frontend.Common.CompilationInputs.ReadsRepository"/>); a quiet look at the output directory, which stands in when no
/// place is named, marks it only when an entry there answers (<see cref="ByWord"/>, <see cref="Publishing"/>).</item>
/// </list>
/// The repository has no source order, so <c>position</c> is ignored (§8.0).
/// <para>This type is the search and its caches: the locations, the by-name, by-word and answer caches, the load with its re-locate
/// and the reports of a file's fault. Two readers sit over it: the class and interface import (<see cref="ImportedOoSymbols"/>, the
/// group's <see cref="IOoImporter"/>) and the output directory's expansion files (<see cref="ExpansionFileInspector"/>).</para>
/// </summary>
internal sealed class RepositoryIndexCache : IRepositoryProvider
{
    private readonly RepositorySearchSpace _space;
    private OoClassTable? _table;
    private readonly EditionContext _edition;
    private readonly string? _output;
    private readonly List<Location> _locations = [];
    private bool _consulted;
    private readonly Dictionary<(string Path, Guid Mvid), Loaded?> _loaded = [];
    private readonly Dictionary<(RepositoryFamily Family, string Name), Hit?> _byName = [];
    private readonly Dictionary<(RepositoryFamily Family, string Word, string? OtherThan), IReadOnlyList<Hit>> _byWord = [];
    private readonly Dictionary<Location, IReadOnlyList<RepositoryEntry>> _listed = [];
    private readonly Dictionary<(RepositoryFamily Family, string Name), IReadOnlyList<string>> _reasons = [];
    private readonly HashSet<(RepositoryFamily Family, string Name)> _refused = [];
    private readonly HashSet<(RepositoryFamily Family, string Word)> _refusedWords = [];
    private readonly Dictionary<(string Path, RepositoryUnitKind Kind, string Name), Hit?> _answers = [];

    /// <param name="space">The search space.</param>
    /// <param name="edition">Where the findings are reported.</param>
    public RepositoryIndexCache(RepositorySearchSpace space, EditionContext edition)
    {
        _space = space;
        _edition = edition;
        _output = space.OutputPath is { } output ? Path.GetFullPath(output) : null;
        // REPO-10 is a fault of the command line, stated before any source position: an existence probe per named place (no
        // listing, so the zero-cost rule holds), recorded as an input of the compilation. The output directory, which stands
        // in when no --repository is written, is not probed: a missing one is an empty repository (the locator lists nothing
        // there), nothing is read from it before a question, and a question marks the record (§16) — so whether it exists
        // decides nothing a compilation that asks no question produces, and the compilation itself creates it.
        foreach (var directory in space.Directories)
        {
            string full = Path.GetFullPath(directory);
            if (!space.DirectoriesNamed || space.Inputs.DirectoryExists(full)) _locations.Add(new Location(full, IsDirectory: true));
            else
                edition.Error(DiagnosticCatalog.RepositoryLocationUnavailable,
                    $"--repository '{directory}': no such directory, so the external repository cannot be read there");
        }
        foreach (var reference in space.References)
        {
            string full = Path.GetFullPath(reference);
            if (space.Inputs.FileExists(full)) _locations.Add(new Location(full, IsDirectory: false));
            else
                edition.Error(DiagnosticCatalog.RepositoryLocationUnavailable,
                    $"--reference '{reference}': no such file, so the external repository cannot be read there");
        }
    }

    /// <summary>One place of the search space: a directory (§7.4's named file, then its index) or one assembly file.</summary>
    internal sealed record Location(string Path, bool IsDirectory)
    {
        public RepositoryFind Find(RepositoryUnitKind kind, string name, string? excluding) =>
            IsDirectory ? RepositoryLocator.Find(Path, kind, name, excluding) : RepositoryLocator.FindInFile(Path, kind, name);

        public IReadOnlyList<RepositoryEntry> FindAll(RepositoryUnitKind kind, string name, string? excluding) =>
            IsDirectory ? RepositoryLocator.FindAll(Path, kind, name, excluding) : RepositoryLocator.FindAllInFile(Path, kind, name);

        public IReadOnlyList<RepositoryEntry> Entries(string? excluding) =>
            IsDirectory ? RepositoryLocator.Entries(Path, excluding) : RepositoryLocator.EntriesInFile(Path, excluding);

        public IReadOnlyList<string> ReferencersOf(string assemblyName, string? excluding) =>
            IsDirectory ? RepositoryLocator.ReferencersOf(Path, assemblyName, excluding)
            : RepositoryLocator.ReferencesIn(Path, assemblyName) ? [Path] : [];

        public string Describe => IsDirectory ? $"the directory '{Path}'" : $"the assembly '{Path}'";
    }

    /// <summary>What <see cref="Load"/> read: the records (by unit kind and folded externalized name), and the <paramref name="Entry"/> whose build they are (the located one, or
    /// the one located again after another build replaced it).</summary>
    private sealed record Loaded(RepositoryEntry Entry, IReadOnlyDictionary<(RepositoryUnitKind Kind, string Name), RepositoryRecord> Records);

    /// <summary>A unit an entry publishes: its record, where it was found (<paramref name="Origin"/>, <paramref name="Registrar"/>
    /// the entry's registrar type, which names the module's namespace) and — for a program or a function, whose record is
    /// decoded as soon as it is found — the <paramref name="Decoded"/> signature. A class's or an interface's record is decoded when
    /// it is IMPORTED (<see cref="ImportedOoSymbols.Class"/>), because decoding names other classes, which must be able to name this one.</summary>
    internal sealed record Hit(RepositoryRecord Record, DecodedRecord? Decoded, RepositoryEntryOrigin Origin, string? Registrar)
    {
        /// <summary>The decoded signature of a program or a function.</summary>
        public CalleeSignature Signature => Decoded!.Signature;
    }

    /// <summary>The entries that answered a question of this compilation, each with the position of the source that asked first: the modules it
    /// is compiled against (<see cref="RepresentationCheck"/>). An entry only compared or looked at is not one.</summary>
    internal IReadOnlyList<(RepositoryEntryOrigin Origin, WiseOwl.Cobol.Editions.DiagnosticCursor At)> Used => _used;
    private readonly List<(RepositoryEntryOrigin Origin, WiseOwl.Cobol.Editions.DiagnosticCursor At)> _used = [];

    /// <summary>Where the findings are reported.</summary>
    internal EditionContext Edition => _edition;

    /// <summary>The search space this cache reads.</summary>
    internal RepositorySearchSpace Space => _space;

    /// <summary>The full path of the assembly this compilation produces, never consulted for resolution; null when it has none.</summary>
    internal string? Output => _output;

    /// <summary>The places of the search space, in search order (§2023:8.6).</summary>
    internal IReadOnlyList<Location> Locations => _locations;

    /// <summary>Remember that the by-name question for <paramref name="name"/> drew a finding of its own (<see cref="Refused"/>).</summary>
    internal void Refuse(RepositoryFamily family, string name) => _refused.Add(Key(family, name));

    /// <inheritdoc/>
    public ProgramAnswer? Program(string externalizedName, int position) =>
        ByName(RepositoryFamily.Program, externalizedName) is { } hit ? ProgramAnswerOf(hit) : null;

    /// <inheritdoc/>
    public FunctionAnswer? Function(string externalizedName, int position) =>
        ByName(RepositoryFamily.Function, externalizedName) is { } hit ? FunctionAnswerOf(hit) : null;

    /// <inheritdoc/>
    public IEnumerable<ProgramAnswer> ProgramsByWord(string word, int position, string? otherThan) =>
        ByWord(RepositoryFamily.Program, word, otherThan).Select(ProgramAnswerOf);

    /// <inheritdoc/>
    public IEnumerable<FunctionAnswer> FunctionsByWord(string word, int position, string? otherThan) =>
        ByWord(RepositoryFamily.Function, word, otherThan).Select(FunctionAnswerOf);

    /// <summary>True when the questions for a specifier — <paramref name="externalizedName"/> by name (D-R3 step 1) and, for one
    /// that writes no literal, <paramref name="word"/> by word (step 2; null when it was not asked) — drew a finding of their own (REPO-3, -4, -5, -7, -8, -10, -11), so
    /// the resolver reports no REPO-1 beside it.</summary>
    public bool Refused(RepositoryFamily family, string? word, string externalizedName) =>
        RefusedByName(family, externalizedName) || word is not null && _refusedWords.Contains(Key(family, word));

    /// <summary>True when the by-name question for <paramref name="externalizedName"/> drew a finding of its own.</summary>
    internal bool RefusedByName(RepositoryFamily family, string externalizedName) => _refused.Contains(Key(family, externalizedName));

    /// <summary>What REPO-1 says was searched for <paramref name="externalizedName"/>: every location in order, why a file named
    /// after the unit was no answer, and the files the directory index skipped for their size (§2023:15.2).</summary>
    public string Searched(RepositoryFamily family, string externalizedName)
    {
        if (_locations.Count == 0) return "no external repository is named (no --repository directory or --reference file, and no output directory)";
        var parts = new List<string> { "searched: " + string.Join(", ", _locations.Select(l => l.Describe)) };
        if (_reasons.TryGetValue(Key(family, externalizedName), out var reasons)) parts.AddRange(reasons);
        foreach (var location in _locations.Where(l => l.IsDirectory))
            if (RepositoryLocator.SkippedForSize(location.Path) is { Count: > 0 } skipped)
                parts.Add($"skipped for exceeding {RepositoryLocator.MaxFileBytes} bytes: {string.Join(", ", skipped)}");
        return string.Join("; ", parts);
    }

    /// <summary>The record of every entry of the search space that publishes a unit <paramref name="wanted"/> accepts, in search order
    /// (DESIGN-external-repository §8.6), the build this compilation replaces excluded: what <c>--repository-check</c> compares the group's
    /// units against beside that previous build (DESIGN-external-repository §9.2 (b)). A quiet look: an entry that cannot be read or carries
    /// no signatures is no fault of a compilation that does not use it, and the same build in two places is one entry.
    /// <para>A named place (<c>--repository</c>, <c>--reference</c>) is a repository read whatever it holds. The output directory,
    /// which stands in when none is named, is one only when an entry there answers, so a compilation that finds none keeps an input
    /// record that says it read no repository (DESIGN-external-repository §9.2, "Recorded inputs").</para></summary>
    public IReadOnlyList<(string Path, RepositoryRecord Record)> Publishing(Func<RepositoryUnitRow, bool> wanted)
    {
        var records = new List<(string, RepositoryRecord)>();
        var seen = new HashSet<(Guid, RepositoryUnitKind, string)>();
        foreach (var location in _locations)
        {
            if (!location.IsDirectory || _space.DirectoriesNamed) Consult();
            foreach (var entry in Listed(location))
            {
                if (!wanted(entry.Unit)) continue;
                Consult();
                var (kind, name) = (entry.Unit.Kind, CobolNames.Fold(entry.Unit.ExternalizedName));
                if (seen.Add((entry.Mvid, kind, name)) && Load(entry, report: false) is { } loaded
                    && loaded.Records.TryGetValue((kind, name), out var record))
                    records.Add((loaded.Entry.Path, record));
            }
        }
        return records;
    }

    private static (RepositoryFamily, string) Key(RepositoryFamily family, string name) => (family, CobolNames.Fold(name));

    private static ProgramAnswer ProgramAnswerOf(Hit hit) => new(hit.Record.ExternalizedName, hit.Signature, hit.Origin);

    private static FunctionAnswer FunctionAnswerOf(Hit hit) =>
        new(new UserFunctionSignature(hit.Record.Name, hit.Record.ExternalizedName, hit.Decoded!.Returning, hit.Decoded.Formals,
            DefinitionCompiledHere: false), hit.Origin);

    /// <summary>The unit kinds a question of <paramref name="family"/> is answered by, in the order a location is searched: a
    /// definition before the prototype of its name.</summary>
    private static RepositoryUnitKind[] KindsOf(RepositoryFamily family) => family switch
    {
        RepositoryFamily.Function => [RepositoryUnitKind.Function, RepositoryUnitKind.FunctionPrototype],
        RepositoryFamily.Class => [RepositoryUnitKind.Class, RepositoryUnitKind.Expansion],
        RepositoryFamily.Interface => [RepositoryUnitKind.Interface, RepositoryUnitKind.Expansion],
        RepositoryFamily.ParameterizedClass => [RepositoryUnitKind.ParameterizedClass],
        RepositoryFamily.ParameterizedInterface => [RepositoryUnitKind.ParameterizedInterface],
        _ => [RepositoryUnitKind.Program, RepositoryUnitKind.ProgramPrototype],
    };

    internal static string KindWord(RepositoryFamily family) => family switch
    {
        RepositoryFamily.Function => "function", RepositoryFamily.Class => "class", RepositoryFamily.Interface => "interface",
        RepositoryFamily.ParameterizedClass => "parameterized class", RepositoryFamily.ParameterizedInterface => "parameterized interface", _ => "program",
    };

    internal void Consult()
    {
        if (_consulted) return;
        _consulted = true;
        _space.Inputs.RecordRepositoryRead();
    }

    /// <summary>GR10 c) / GR11 c): the first entry of the search space publishing the name (§2023:8.6), decoded; REPO-2 for a later
    /// different entry whose signature differs.</summary>
    internal Hit? ByName(RepositoryFamily family, string externalizedName)
    {
        var key = Key(family, externalizedName);
        if (_byName.TryGetValue(key, out var cached)) return cached;
        Consult();
        var entries = new List<RepositoryEntry>();
        var reasons = new List<string>();
        RepositoryFind? typedMiss = null;
        foreach (var location in _locations)
            foreach (var kind in KindsOf(family))
            {
                var find = location.Find(kind, externalizedName, _output);
                if (find.Entry is { } entry)
                {
                    Add(entries, entry);
                    if (find.Collision is { } collision && RepositoryLocator.FindInFile(collision, kind, externalizedName).Entry is { } other)
                        Add(entries, other);
                }
                else if (find.Reason is { } reason)
                {
                    reasons.Add(reason);
                    if (find.Failure is not (RepositoryReadFailure.None or RepositoryReadFailure.NoRepositoryRecord or RepositoryReadFailure.TooLarge))
                        typedMiss ??= find;
                }
            }
        Hit? hit = null;
        if (entries.Count > 0)
        {
            hit = Answer(entries[0], report: true);
            // An expansion is a class or an interface by what its record holds: a factory type makes it a class (§2023:6.1 ClassRecord).
            if (hit?.Record is { Kind: RepositoryUnitKind.Expansion, Class: { } expanded }
                && (expanded.FactoryType is null) != (family == RepositoryFamily.Interface))
                return _byName[key] = null;
            if (hit is null) _refused.Add(key);
            else
                foreach (var later in entries.Skip(1))
                    if (Answer(later, report: false) is { } shadowed && FirstDifference(hit, shadowed) is { } difference)
                        _edition.Warning(DiagnosticCatalog.RepositoryEntryShadowedDiffers,
                            $"{hit.Origin.Describe(KindWord(family))} is used; {shadowed.Origin.Describe(KindWord(family))} "
                            + $"comes later in the search order and differs in {difference} (ISO §2023:8.13)");
        }
        else if (typedMiss is not null)
        {
            ReportFileFault(typedMiss.Failure, typedMiss.Reason!);
            _refused.Add(key);
        }
        _reasons[key] = reasons;
        _byName[key] = hit;
        return hit;

        static void Add(List<RepositoryEntry> entries, RepositoryEntry entry)
        {
            if (!entries.Exists(e => e.Mvid == entry.Mvid)) entries.Add(entry);   // one build in two places is one entry (§2023:8.6)
        }
    }

    /// <summary>Every unit <paramref name="location"/> publishes, the build this compilation replaces excluded: one listing for the word
    /// searches and the comparison of the group (<see cref="Publishing"/>) together.</summary>
    private IReadOnlyList<RepositoryEntry> Listed(Location location) =>
        _listed.TryGetValue(location, out var entries) ? entries : _listed[location] = location.Entries(_output);

    /// <summary>D-R3's repository arms (DESIGN-external-repository §8.3): every unit of <paramref name="family"/> whose recorded
    /// WORD, the one its identification division declares, is <paramref name="word"/>, in search order: place by place, a
    /// definition before a prototype, as the search by name has it. An expansion has none: its word belongs to the REPOSITORY
    /// paragraph that made it (§2023:9.3.12), so another paragraph reaches it by its externalized name alone.
    /// <list type="bullet">
    /// <item><paramref name="otherThan"/> null — step 2. The word is how a specifier without a literal names a unit whose
    /// externalized name it does not write, so the entry is the specifier's answer and one that cannot be read here is reported as
    /// the by-name search reports it.</item>
    /// <item><paramref name="otherThan"/> set — step 3's shadow look, after step 1 selected the unit externalized
    /// <paramref name="otherThan"/>. An entry externalized <paramref name="otherThan"/> is that unit again (or a stale copy of
    /// it) and is skipped BEFORE it is opened; the rest are decoded quietly, because GR10 b) and GR11 b) ignore what the repository
    /// holds for a unit the group answered, and an unreadable entry that merely might shadow it is no fault of this compilation.</item>
    /// </list></summary>
    internal IReadOnlyList<Hit> ByWord(RepositoryFamily family, string word, string? otherThan)
    {
        var key = (family, CobolNames.Fold(word), otherThan is null ? null : CobolNames.Fold(otherThan));
        if (_byWord.TryGetValue(key, out var cached)) return cached;
        bool report = otherThan is null;
        var hits = new List<Hit>();
        var seen = new HashSet<(Guid, RepositoryUnitKind, string)>();
        bool asked = false;   // the first entry in search order is the specifier's answer, as in ByName: only its faults are the specifier's
        foreach (var location in _locations)
        {
            if (report || !location.IsDirectory || _space.DirectoriesNamed) Consult();
            foreach (var kind in KindsOf(family))
            {
                if (kind == RepositoryUnitKind.Expansion) continue;
                foreach (var entry in Listed(location))
                {
                    var unit = entry.Unit;
                    if (unit.Kind != kind || !ExternalizedNames.Same(unit.Word, word)
                        || !report && ExternalizedNames.Same(unit.ExternalizedName, otherThan!)
                        || !seen.Add((entry.Mvid, kind, CobolNames.Fold(unit.ExternalizedName))))
                        continue;
                    Consult();
                    bool answer = report && !asked;
                    asked = true;
                    if (Answer(entry, answer) is { } hit) hits.Add(hit);
                    else if (answer) _refusedWords.Add(Key(family, word));
                }
            }
        }
        return _byWord[key] = hits;
    }

    /// <summary>The unit <paramref name="entry"/> publishes, decoded, or null (with the finding reported when
    /// <paramref name="report"/>) when the entry cannot answer.</summary>
    internal Hit? Answer(RepositoryEntry entry, bool report)
    {
        var unit = entry.Unit;
        var key = (entry.Path, unit.Kind, CobolNames.Fold(unit.ExternalizedName));
        if (_answers.TryGetValue(key, out var known))
        {
            if (known is not null && report && !_used.Exists(u => u.Origin == known.Origin)) _used.Add((known.Origin, _edition.Cursor));
            return known;
        }
        Hit? hit = null;
        if (Load(entry, report) is { } loaded)
        {
            if (!loaded.Records.TryGetValue((unit.Kind, CobolNames.Fold(unit.ExternalizedName)), out var record))
            {
                if (report)
                    _edition.Error(DiagnosticCatalog.RepositoryEntryMalformed,
                        $"the repository entry '{entry.Path}' lists {unit.Kind.Words()} \"{unit.ExternalizedName}\" in its index and carries no record of it (ISO §2023:8.13)");
            }
            else
            {
                // The build the records were read from (Load's re-locate), never the one the search first met.
                var read = loaded.Entry;
                var origin = new RepositoryEntryOrigin(read.Path, read.Mvid, unit.Kind, record.ExternalizedName, read.AssemblyName, read.SignEncoding);
                if (unit.Kind is RepositoryUnitKind.Class or RepositoryUnitKind.Interface or RepositoryUnitKind.Expansion
                    or RepositoryUnitKind.ParameterizedClass or RepositoryUnitKind.ParameterizedInterface)
                    hit = new Hit(record, null, origin, read.Registrar);   // decoded when imported (Class), once it can be named; a skeleton is source
                else if (Decode(read.Path, record, report) is { } decoded)
                    hit = new Hit(record, decoded, origin, read.Registrar);
            }
        }
        // A refused answer is remembered only when it was reported, so a quiet look (a later entry's REPO-2 compare) never
        // hides the finding from the question that names that entry first.
        if (hit is not null || report) _answers[key] = hit;
        if (hit is not null && report) _used.Add((hit.Origin, _edition.Cursor));
        return hit;
    }

    /// <summary>The entry's records, or null (the finding reported when <paramref name="report"/>): another runtime major or
    /// call ABI, another schema, no signatures, an unreadable or malformed record (§14, §2023:15.4).
    /// <para>⛔ THE RECORDS ARE THE LOCATED BUILD'S, OR THE ENTRY IS LOCATED AGAIN (DESIGN-external-repository §7.5). The locator read the file's header and let it go (no lingering handle), and this opens it again to decode the
    /// signatures: a build that replaced the file between the two reads is another build (another module version id), whose
    /// compatibility, collisions and signatures the locator never judged. So a reopened index of another module version id is
    /// never read as the located entry: the file is located again (<see cref="RepositoryLocator.FindInFile"/>, told the located build is
    /// gone, so it reads the new build even when the replacement kept the file's length and last write time), and that entry is judged and loaded as any other; <see cref="Loaded.Entry"/> says which build answered.
    /// <paramref name="relocated"/> stops a file that is replaced again meanwhile from being chased: it is reported unreadable,
    /// to be compiled again.</para></summary>
    private Loaded? Load(RepositoryEntry entry, bool report, bool relocated = false)
    {
        var key = (entry.Path, entry.Mvid);
        if (_loaded.TryGetValue(key, out var known)) return known;
        Loaded? loaded = null;
        if (RepositoryCompatibility.Skew(entry.SchemaVersion, entry.RuntimeVersion, entry.CallAbi) is { } skew)
        {
            if (report)
                _edition.Error(DiagnosticCatalog.RepositoryEntryVersionSkew,
                    $"the repository entry '{entry.Path}' cannot be used: {skew}; recompile it ({InformationRule})");
        }
        else
        {
            RepositoryIndexOutcome opened;
            try { opened = RepositoryIndex.Open(entry.Path); }
            catch (Exception e) when (e is IOException or UnauthorizedAccessException)
            {
                opened = new RepositoryIndexOutcome(null, RepositoryReadFailure.Unreadable, $"'{entry.Path}': {e.Message}");
            }
            if (opened.Index is not { } index)
            {
                if (report) ReportFileFault(opened.Failure, opened.Detail ?? $"'{entry.Path}'");
            }
            else if (index.Mvid != entry.Mvid)
            {
                index.Dispose();
                var again = RepositoryLocator.FindInFile(entry.Path, entry.Unit.Kind, entry.Unit.ExternalizedName, replacedBuild: entry.Mvid);
                if (!relocated && again.Entry is { } replacement && replacement.Mvid != entry.Mvid)
                    loaded = Load(replacement, report, relocated: true);
                else if (report)
                    ReportFileFault(again.Entry is null ? again.Failure : RepositoryReadFailure.Unreadable,
                        again.Entry is null ? again.Reason! : $"'{entry.Path}' was replaced while this compilation read it; compile again");
            }
            else
                using (index)
                {
                    var outcome = RepositoryReader.Read(index);
                    if (outcome.Failure is RepositoryReadFailure.None)
                        loaded = new Loaded(entry, outcome.Records.ToDictionary(r => (r.Kind, CobolNames.Fold(r.ExternalizedName))));
                    else if (report)
                        switch (outcome.Failure)
                        {
                            case RepositoryReadFailure.NoSignatures:
                                _edition.Error(DiagnosticCatalog.RepositoryEntryWithoutSignatures,
                                    $"the repository entry '{entry.Path}' was compiled with --repository-update off and carries no "
                                    + $"signature for {entry.Unit.Kind.Words()} \"{entry.Unit.ExternalizedName}\"; recompile it with "
                                    + "--repository-update on (ISO §2023:8.13)");
                                break;
                            case RepositoryReadFailure.OtherSchemaVersion:
                                _edition.Error(DiagnosticCatalog.RepositoryEntryVersionSkew,
                                    $"the repository entry '{entry.Path}' cannot be read: {outcome.Detail}; recompile it ({InformationRule})");
                                break;
                            default:
                                ReportFileFault(outcome.Failure, $"'{entry.Path}': {outcome.Detail}");
                                break;
                        }
                }
        }
        if (loaded is not null || report) _loaded[key] = loaded;
        return loaded;
    }

    /// <summary>A file the search read that cannot answer, by its typed outcome: REPO-3 for a file that is no readable managed
    /// assembly or no repository entry, or a readable entry the located unit has left (<see cref="RepositoryReadFailure.None"/>:
    /// the file was replaced by a build that does not carry it), REPO-7 for another schema, REPO-4 otherwise (a
    /// malformed or oversized record or index).</summary>
    private void ReportFileFault(RepositoryReadFailure failure, string reason)
    {
        switch (failure)
        {
            case RepositoryReadFailure.NotManagedAssembly or RepositoryReadFailure.Unreadable or RepositoryReadFailure.NoRepositoryRecord
                or RepositoryReadFailure.TooLarge:
                _edition.Error(DiagnosticCatalog.RepositoryEntryUnreadable, $"{reason}: it cannot be read as a repository entry (ISO §2023:8.13)");
                break;
            case RepositoryReadFailure.None:   // a readable entry that does not carry the unit: another build, never a damaged file
                _edition.Error(DiagnosticCatalog.RepositoryEntryUnreadable,
                    $"{reason}: the file was replaced while this compilation read it; compile again (ISO §2023:8.13)");
                break;
            case RepositoryReadFailure.OtherSchemaVersion:
                _edition.Error(DiagnosticCatalog.RepositoryEntryVersionSkew, $"{reason} ({InformationRule})");
                break;
            default:
                _edition.Error(DiagnosticCatalog.RepositoryEntryMalformed, $"{reason} (ISO §2023:8.13)");
                break;
        }
    }

    private static string? FirstDifference(Hit chosen, Hit shadowed) =>
        chosen.Decoded is not null && shadowed.Decoded is not null
            ? PrototypeSignatures.FirstDifference(chosen.Signature, shadowed.Signature)
            : chosen.Record != shadowed.Record ? "its record" : null;

    /// <summary>Tell the provider the class table the identities of the records it decodes resolve in (§2023:8.7): the group's, the
    /// one the class importer is asked through. Idempotent, and set before any record that names an object reference is decoded.</summary>
    public void UseClassTable(OoClassTable table) => _table ??= table;

    internal OoClassTable Table => _table ?? throw new InvalidOperationException(
        "the repository provider decoded a record before it was given the group's class table (RepositoryIndexCache.UseClassTable)");

    /// <summary>The record bound into its throw-away forest (§2023:6.3), every class and interface identity it names decoded to the
    /// importing group's name for it (<see cref="RepositoryCodec.Names"/>, which imports a class the repository publishes), or null
    /// with REPO-11 (an identity nothing answers) or REPO-5 (a description the codec cannot rebuild) reported when
    /// <paramref name="report"/>.</summary>
    internal DecodedRecord? Decode(string path, RepositoryRecord record, bool report)
    {
        var unanswered = new List<(bool Interface, string Identity)>();
        var names = RepositoryCodec.Names(record, Table, unanswered, import: true);
        if (unanswered.Count > 0)
        {
            if (report)
                foreach (var (isInterface, identity) in unanswered)
                    Unanswered($"the repository entry '{path}' describes {record.ExternalizedName}'s object reference to", isInterface, identity);
            return null;
        }
        try { return RepositoryCodec.Decode(record, names); }
        catch (RepositoryRecordException e)
        {
            if (report)
                _edition.Error(DiagnosticCatalog.RepositoryDescriptionUnbuildable,
                    $"the repository entry '{path}': {e.Message} (ISO §2023:8.13)");
            return null;
        }
    }

    /// <summary>REPO-11: <paramref name="what"/> names a class or interface identity that no class or interface of the
    /// compilation group is and no entry of the external repository publishes (ISO §2023:12.3.8.4 GR6).</summary>
    internal void Unanswered(string what, bool isInterface, string identity) =>
        _edition.Error(DiagnosticCatalog.RepositoryIdentityUnanswered,
            $"{what} the {(isInterface ? "interface" : "class")} \"{identity}\", which no {(isInterface ? "interface" : "class")} of this "
            + "compilation group defines and no entry of the external repository publishes ("
            + _edition.Edition.CiteRuleFrom2002("§2002:12.2.7.3 GR6", "§2023:12.3.8.4 GR6", y2014: "§2014:12.3.7.3 GR6") + ")");

    /// <summary>The rule of the information the external repository holds beside a signature: 8.13's "any other information that the
    /// implementor requires" and its implementor-defined item, at the edition in force.</summary>
    private string InformationRule =>
        _edition.Edition.CiteRuleFrom2002("§2002:8.13; Annex B.1 item 48", "§2023:8.13; Annex A.1 item 67", y2014: "§2014:8.13; Annex A.1 item 60");
}
