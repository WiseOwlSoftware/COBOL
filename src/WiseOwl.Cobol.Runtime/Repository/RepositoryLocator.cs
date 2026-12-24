// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Concurrent;
using System.ComponentModel;

namespace WiseOwl.Cobol.Runtime.Repository;

/// <summary>One unit a <see cref="RepositoryLocator"/> found in a repository directory (DESIGN-external-repository §7.4):
/// the assembly that publishes it, the facts of that assembly's <see cref="CobolRepositoryAttribute"/> a caller needs before it
/// loads anything, and the unit's own row of the <c>Units</c> index.</summary>
[EditorBrowsable(EditorBrowsableState.Never)]
public sealed class RepositoryEntry
{
    internal RepositoryEntry(string path, Guid mvid, int schemaVersion, string runtimeVersion, int callAbi, string? registrar,
        RepositoryUnitRow unit, string assemblyName, SignEncoding? signEncoding)
    {
        AssemblyName = assemblyName;
        SignEncoding = signEncoding;
        Path = path;
        Mvid = mvid;
        SchemaVersion = schemaVersion;
        RuntimeVersion = runtimeVersion;
        CallAbi = callAbi;
        Registrar = registrar;
        Unit = unit;
    }

    /// <summary>The full path of the assembly file.</summary>
    public string Path { get; }

    /// <summary>The assembly's module version id: two entries with one are the same build.</summary>
    public Guid Mvid { get; }

    /// <summary>The repository schema the assembly's record follows.</summary>
    public int SchemaVersion { get; }

    /// <summary>The runtime version the assembly was compiled against (<see cref="RuntimeAbi.Skew"/> judges it).</summary>
    public string RuntimeVersion { get; }

    /// <summary>The call ABI the assembly was compiled for (<see cref="RuntimeAbi.Skew"/> judges it).</summary>
    public int CallAbi { get; }

    /// <summary>The full CLR name of the assembly's registrar type, or null when its record names none.</summary>
    public string? Registrar { get; }

    /// <summary>The unit's row in the assembly's <c>Units</c> index.</summary>
    public RepositoryUnitRow Unit { get; }

    /// <summary>The assembly's simple name (what another assembly's <c>AssemblyRef</c> names it by).</summary>
    public string AssemblyName { get; }

    /// <summary>The over-punch convention the assembly's module states, or null when it holds no item with an over-punched sign
    /// (<see cref="ModuleRepresentation"/> judges it).</summary>
    public SignEncoding? SignEncoding { get; }
}

/// <summary>The answer of a <see cref="RepositoryLocator"/> lookup: the entry, or none with the reason a file beside the
/// lookup's name was no answer. A reason is a plain miss's absence: a directory with no file that could carry the name has
/// none.</summary>
[EditorBrowsable(EditorBrowsableState.Never)]
public sealed class RepositoryFind
{
    internal RepositoryFind(RepositoryEntry? entry, string? collision, string? reason,
        RepositoryReadFailure failure = RepositoryReadFailure.None)
    {
        Entry = entry;
        Collision = collision;
        Reason = reason;
        Failure = failure;
    }

    /// <summary>The unit's entry, or null when no assembly of the directory publishes it.</summary>
    public RepositoryEntry? Entry { get; }

    /// <summary>The path of a SECOND, different assembly (another module version id) that publishes the same unit, or null.
    /// Two such assemblies are a collision (§7.4): <see cref="Entry"/> is the first, in ordinal path order, and neither is an
    /// answer a caller may use.</summary>
    public string? Collision { get; }

    /// <summary>Why a file the lookup read (the one named after the unit, which the lookup reads first) was no answer: it is
    /// not a managed assembly, carries no repository record or another schema's, is malformed or too large, or does not
    /// publish the unit. Null when the lookup met nothing worth saying. It is the caller's reason for a miss and means nothing
    /// when <see cref="Entry"/> is set.</summary>
    public string? Reason { get; }

    /// <summary>What was wrong with the file <see cref="Reason"/> names, as a typed outcome (the compiler's REPO diagnostics
    /// classify a miss by it, DESIGN-external-repository §14): <see cref="RepositoryReadFailure.None"/> when the file was a
    /// readable entry that does not publish the unit, or when there is no reason.</summary>
    public RepositoryReadFailure Failure { get; }

    internal static RepositoryFind Miss(string? reason, RepositoryReadFailure failure = RepositoryReadFailure.None) =>
        new(null, null, reason, failure);
}

/// <summary>
/// ⛔ THE ONE LOCATOR OF A COMPILED UNIT IN A REPOSITORY DIRECTORY (DESIGN-external-repository §7.4), over
/// <see cref="RepositoryIndex"/>: the run-time probe's way to a sibling module (<c>AppContext.BaseDirectory</c>, before it loads
/// anything) and, from slice 7, the compiler's to a <c>--repository</c> directory.
/// <list type="number">
///   <item><b>The named file.</b> <c>&lt;externalized name&gt;.dll</c> in the directory is read first; when its
///     <c>Units</c> index lists the unit it is the answer and nothing else is read, so <c>PAY.dll</c> beside
///     <c>PAY - Copy.dll</c> keeps working and a program whose name is its file's name costs one file read.</item>
///   <item><b>The directory index</b>, only on a miss: every <c>*.dll</c> of the directory (files only, no recursion, no
///     reparse point, sorted ordinally), each read once per process and remembered by its path, length and last write time as
///     the rows of its index, so a program whose assembly is not named after it is found too. A file that is not a managed
///     assembly, carries no repository record or another schema's, or is over <see cref="MaxFileBytes"/> is no entry and is
///     skipped.</item>
/// </list>
/// Two different assemblies (different module version ids) publishing one unit are a collision; identical copies are one
/// entry. Reading throws nothing: an unreadable file is a reason or a skip (§2023:15.2, §2023:15.3).
/// <para>It is public for the same reason <see cref="RepositoryIndex"/> is (the compiler cannot see the runtime's internals) and
/// is the compiler's and the probe's ABI, not an API for a hand-written caller.</para>
/// </summary>
[EditorBrowsable(EditorBrowsableState.Never)]
public static class RepositoryLocator
{
    /// <summary>The largest file the locator reads (§2023:15.2): 256 MiB. A larger one is skipped.</summary>
    public const long MaxFileBytes = 256L * 1024 * 1024;

    /// <summary>What reading one file of a directory established, by the file's path, length and last write time (a different
    /// length or time is another build of the file, and a build a caller proved gone is read again, <see cref="FindInFile"/>): the
    /// file is read once per build, not once per lookup (§7.4, §16).
    /// <paramref name="Problem"/> is the reason the file is no entry, in words, and <paramref name="Failure"/> the same as a
    /// typed outcome.</summary>
    private sealed record FileFacts(string Path, long Length, DateTime LastWriteUtc, string? Problem,
        RepositoryReadFailure Failure, Guid Mvid, int SchemaVersion, string RuntimeVersion, int CallAbi, string? Registrar,
        IReadOnlyList<RepositoryUnitRow> Units, string AssemblyName, IReadOnlyList<string> AssemblyReferences, SignEncoding? SignEncoding = null)
    {
        /// <summary>Does the file publish units this runtime reads (a managed assembly of the current schema,
        /// <see cref="RepositoryCompatibility.SchemaSkew"/>)?</summary>
        public bool IsEntry => Problem is null && RepositoryCompatibility.SchemaSkew(SchemaVersion) is null;
    }

    private static readonly ConcurrentDictionary<string, FileFacts> Cache = new(StringComparer.Ordinal);

    /// <summary>Locate the unit of <paramref name="kind"/> whose externalized name is <paramref name="externalizedName"/>
    /// (compared by the Annex C fold, <see cref="ExternalizedNames.Same"/>) in <paramref name="directory"/> (§7.4).</summary>
    /// <param name="directory">The repository directory.</param>
    /// <param name="kind">What the unit is.</param>
    /// <param name="externalizedName">The unit's externalized name.</param>
    /// <param name="excluding">A file the lookup never answers from: the assembly the compiler is producing, whose previous
    /// build is the information a compilation UPDATES and never resolves against (DESIGN-external-repository §9.3). Null at
    /// run time.</param>
    public static RepositoryFind Find(string directory, RepositoryUnitKind kind, string externalizedName, string? excluding = null)
    {
        string name = ExternalizedNames.Form(externalizedName);
        if (name.Length == 0) return RepositoryFind.Miss(null);
        var (reason, failure) = (default(string), RepositoryReadFailure.None);
        if (NamedFile(directory, name) is { } namedPath && !SameFile(namedPath, excluding) && FactsOf(namedPath) is { } named)
        {
            if (Carrying(named, f => RowOf(f, kind, name)) is { } found) return found;
            (reason, failure) = WhyNot(named, $"the {kind.Words()} {name}");
        }
        // The named file did not answer: the directory index, the one read of every file of the directory.
        return Answer(directory, f => RowOf(f, kind, name), reason, failure, excluding);
    }

    /// <summary>Locate the user-defined function — a definition or a function prototype — whose user-defined WORD is
    /// <paramref name="word"/> (§2023:8.3, the D-R3 word step: a function is reached by the word its FUNCTION-ID declares as well
    /// as by its externalized name) in the directory index. The word rows of the <c>Units</c> index answer it; there is no
    /// named file to try, because a file is named for an externalized name.</summary>
    /// <param name="directory">The repository directory.</param>
    /// <param name="word">The function's word as declared (compared by the Annex C fold).</param>
    /// <param name="excluding">A file the lookup never answers from (<see cref="Find"/>'s).</param>
    public static RepositoryFind FunctionByWord(string directory, string word, string? excluding = null)
    {
        string wanted = ExternalizedNames.Form(word);
        if (wanted.Length == 0) return RepositoryFind.Miss(null);
        return Answer(directory, f => WordRowOf(f, wanted), null, RepositoryReadFailure.None, excluding);
    }

    /// <summary><see cref="Find"/> over ONE named assembly file instead of a directory (the compiler's <c>--reference</c>,
    /// DESIGN-external-repository §8.6): the file's index answers, or the miss carries why the file is no answer.</summary>
    /// <param name="path">The assembly file.</param>
    /// <param name="kind">What the unit is.</param>
    /// <param name="externalizedName">The unit's externalized name.</param>
    /// <param name="replacedBuild">The module version id of a build the caller has PROVED the file does not hold (it reopened
    /// the file and read another id), or null. The facts this process holds for the file are keyed on its length and last write
    /// time, and a replacement of the same length written inside one tick of the file system's clock keeps both; facts that
    /// still name <paramref name="replacedBuild"/> are therefore read again from the file, never answered from.</param>
    public static RepositoryFind FindInFile(string path, RepositoryUnitKind kind, string externalizedName, Guid? replacedBuild = null)
    {
        string name = ExternalizedNames.Form(externalizedName);
        return name.Length == 0 ? RepositoryFind.Miss(null)
            : InFile(path, f => RowOf(f, kind, name), $"the {kind.Words()} {name}", replacedBuild);
    }

    /// <summary><see cref="FunctionByWord"/> over ONE named assembly file (the compiler's <c>--reference</c>).</summary>
    /// <param name="path">The assembly file.</param>
    /// <param name="word">The function's word as declared (compared by the Annex C fold).</param>
    public static RepositoryFind FunctionByWordInFile(string path, string word)
    {
        string wanted = ExternalizedNames.Form(word);
        return wanted.Length == 0 ? RepositoryFind.Miss(null) : InFile(path, f => WordRowOf(f, wanted), $"a function named {wanted}");
    }

    /// <summary>The <c>*.dll</c> files of <paramref name="directory"/> the directory index skips for exceeding
    /// <see cref="MaxFileBytes"/> (§2023:15.2: the compiler's REPO-1 lists them), in ordinal path order.</summary>
    /// <param name="directory">The repository directory.</param>
    public static IReadOnlyList<string> SkippedForSize(string directory) =>
        Listing(directory).Where(path => FactsOf(path) is { Length: > MaxFileBytes }).ToList();

    private static RepositoryFind InFile(string path, Func<FileFacts, RepositoryUnitRow?> carries, string what, Guid? replacedBuild = null)
    {
        if (FactsOf(path, replacedBuild) is not { } facts) return RepositoryFind.Miss($"'{path}' does not exist", RepositoryReadFailure.Unreadable);
        if (Carrying(facts, carries) is { } found) return found;
        var (reason, failure) = WhyNot(facts, what);
        return RepositoryFind.Miss(reason, failure);
    }

    /// <summary>Whether <paramref name="path"/> names the file <paramref name="excluding"/> names (full paths; a file system
    /// that folds case folds them).</summary>
    private static bool SameFile(string path, string? excluding) =>
        excluding is not null && string.Equals(System.IO.Path.GetFullPath(path), System.IO.Path.GetFullPath(excluding),
            OperatingSystem.IsWindows() || OperatingSystem.IsMacOS() ? StringComparison.OrdinalIgnoreCase : StringComparison.Ordinal);   // not a COBOL word: a file path

    /// <summary>The answer <paramref name="file"/> gives when it is an entry that carries the unit, else null.</summary>
    private static RepositoryFind? Carrying(FileFacts file, Func<FileFacts, RepositoryUnitRow?> carries) =>
        file.IsEntry && carries(file) is { } row ? new RepositoryFind(EntryOf(file, row), null, null) : null;

    /// <summary>Why a file read for a unit was no answer, in words and typed: its own problem, another schema, or a readable
    /// entry that does not carry <paramref name="what"/> (no failure).</summary>
    private static (string Reason, RepositoryReadFailure Failure) WhyNot(FileFacts file, string what) =>
        file.Problem is { } problem ? (problem, file.Failure)
        : RepositoryCompatibility.SchemaSkew(file.SchemaVersion) is { } skew
            ? ($"'{file.Path}': {skew}; recompile it", RepositoryReadFailure.OtherSchemaVersion)
        : ($"'{file.Path}' does not carry {what}", RepositoryReadFailure.None);

    private static RepositoryFind Answer(string directory, Func<FileFacts, RepositoryUnitRow?> carries, string? reason,
        RepositoryReadFailure failure, string? excluding)
    {
        RepositoryEntry? first = null;
        string? collision = null;
        foreach (string path in Listing(directory))
        {
            if (SameFile(path, excluding) || FactsOf(path) is not { IsEntry: true } facts || carries(facts) is not { } row) continue;
            var entry = EntryOf(facts, row);
            if (first is null) first = entry;
            else if (first.Mvid != entry.Mvid) { collision = entry.Path; break; }   // the same build twice is one entry
        }
        return first is null ? RepositoryFind.Miss(reason, failure) : new RepositoryFind(first, collision, null);
    }

    private static RepositoryUnitRow? RowOf(FileFacts file, RepositoryUnitKind kind, string name)
    {
        foreach (RepositoryUnitRow unit in file.Units)
            if (unit.Kind == kind && ExternalizedNames.Same(unit.ExternalizedName, name)) return unit;
        return null;
    }

    /// <summary>The first function row — a definition or a function prototype, each of which a later-compiled unit may name by
    /// the word it declares (§2023:8.4.6.7) — whose word is <paramref name="word"/>.</summary>
    private static RepositoryUnitRow? WordRowOf(FileFacts file, string word)
    {
        foreach (RepositoryUnitRow unit in file.Units)
            if (unit.Kind is RepositoryUnitKind.Function or RepositoryUnitKind.FunctionPrototype && ExternalizedNames.Same(unit.Word, word))
                return unit;
        return null;
    }

    private static RepositoryEntry EntryOf(FileFacts file, RepositoryUnitRow row) =>
        new(file.Path, file.Mvid, file.SchemaVersion, file.RuntimeVersion, file.CallAbi, file.Registrar, row, file.AssemblyName, file.SignEncoding);

    /// <summary>EVERY entry of <paramref name="directory"/> that carries the unit (<see cref="Find"/> answers the first and names a
    /// collision): the same unit published by several assemblies is the case of an expansion (DESIGN-external-repository §10.5),
    /// whose stale copy and current copy may sit side by side and are told apart by their key. In ordinal path order, the same
    /// build twice listed once.</summary>
    /// <param name="directory">The repository directory.</param>
    /// <param name="kind">What the unit is.</param>
    /// <param name="externalizedName">The unit's externalized name.</param>
    /// <param name="excluding">A file the lookup never answers from (<see cref="Find"/>'s).</param>
    public static IReadOnlyList<RepositoryEntry> FindAll(string directory, RepositoryUnitKind kind, string externalizedName, string? excluding = null)
    {
        string name = ExternalizedNames.Form(externalizedName);
        var all = new List<RepositoryEntry>();
        if (name.Length == 0) return all;
        foreach (string path in Listing(directory))
            if (!SameFile(path, excluding) && FactsOf(path) is { IsEntry: true } facts && RowOf(facts, kind, name) is { } row
                && !all.Exists(e => e.Mvid == facts.Mvid))
                all.Add(EntryOf(facts, row));
        return all;
    }

    /// <summary><see cref="FindAll"/> over ONE named assembly file (the compiler's <c>--reference</c>): the file's entry, or none.</summary>
    /// <param name="path">The assembly file.</param>
    /// <param name="kind">What the unit is.</param>
    /// <param name="externalizedName">The unit's externalized name.</param>
    public static IReadOnlyList<RepositoryEntry> FindAllInFile(string path, RepositoryUnitKind kind, string externalizedName)
    {
        string name = ExternalizedNames.Form(externalizedName);
        return name.Length > 0 && FactsOf(path) is { IsEntry: true } facts && RowOf(facts, kind, name) is { } row ? [EntryOf(facts, row)] : [];
    }

    /// <summary>EVERY unit every entry of <paramref name="directory"/> publishes, one listing for them all: what a comparison of a whole
    /// compilation group with the directory asks (DESIGN-external-repository §9.2), where one <see cref="FindAll"/> per unit would list
    /// it again for each. In ordinal path order, then the order of each file's <c>Units</c> index; the same build twice listed once.</summary>
    /// <param name="directory">The repository directory.</param>
    /// <param name="excluding">A file the lookup never answers from (<see cref="Find"/>'s).</param>
    public static IReadOnlyList<RepositoryEntry> Entries(string directory, string? excluding = null)
    {
        var all = new List<RepositoryEntry>();
        var seen = new HashSet<Guid>();
        foreach (string path in Listing(directory))
            if (!SameFile(path, excluding) && FactsOf(path) is { IsEntry: true } facts && seen.Add(facts.Mvid))
                all.AddRange(facts.Units.Select(row => EntryOf(facts, row)));
        return all;
    }

    /// <summary><see cref="Entries"/> over ONE named assembly file (the compiler's <c>--reference</c>): the units it publishes.</summary>
    /// <param name="path">The assembly file.</param>
    /// <param name="excluding">A file the lookup never answers from (<see cref="Find"/>'s).</param>
    public static IReadOnlyList<RepositoryEntry> EntriesInFile(string path, string? excluding = null) =>
        !SameFile(path, excluding) && FactsOf(path) is { IsEntry: true } facts ? [.. facts.Units.Select(row => EntryOf(facts, row))] : [];

    /// <summary>The assemblies of <paramref name="directory"/> that REFERENCE the assembly named <paramref name="assemblyName"/>,
    /// read from each file's <c>AssemblyRef</c> table and nothing loaded (§2023:10.5's stale-expansion scan: the groups compiled against
    /// a superseded expansion), as full paths in ordinal order.</summary>
    /// <param name="directory">The repository directory.</param>
    /// <param name="assemblyName">The referenced assembly's simple name.</param>
    /// <param name="excluding">A file never reported (<see cref="Find"/>'s).</param>
    public static IReadOnlyList<string> ReferencersOf(string directory, string assemblyName, string? excluding = null) =>
        [.. Listing(directory).Where(path => !SameFile(path, excluding) && ReferencesIn(path, assemblyName))];

    /// <summary>The path of the COBOL module of <paramref name="directory"/> whose assembly has the simple name <paramref name="assemblyName"/>, or null: the file of that name when
    /// it is one, as <see cref="Find"/> reads the file named after a unit first, else the first in ordinal path order. A module of another schema is one too: it is deployed, and its registration refuses it.</summary>
    /// <param name="directory">The repository directory.</param>
    /// <param name="assemblyName">The assembly's simple name.</param>
    /// <param name="collision">The path of a second, different assembly of the name, or null.</param>
    internal static string? FindAssembly(string directory, string assemblyName, out string? collision)
    {
        collision = null;
        bool Has(FileFacts file) => file.Problem is null && string.Equals(file.AssemblyName, assemblyName, StringComparison.OrdinalIgnoreCase);   // not a COBOL word: an assembly simple name, which the CLR compares ignoring case
        if (FactsOf(NamedFile(directory, assemblyName)) is { } named && Has(named)) return named.Path;
        FileFacts? first = null;
        foreach (string path in Listing(directory))
        {
            if (FactsOf(path) is not { } facts || !Has(facts)) continue;
            if (first is null) first = facts;
            else if (first.Mvid != facts.Mvid) { collision = facts.Path; break; }
        }
        return first?.Path;
    }

    /// <summary><see cref="ReferencersOf"/> over ONE named assembly file (the compiler's <c>--reference</c>).</summary>
    /// <param name="path">The assembly file.</param>
    /// <param name="assemblyName">The referenced assembly's simple name.</param>
    public static bool ReferencesIn(string path, string assemblyName) =>
        FactsOf(path) is { IsEntry: true } facts && facts.AssemblyReferences.Any(r => string.Equals(r, assemblyName, StringComparison.OrdinalIgnoreCase));   // not a COBOL word: an assembly simple name, which the CLR compares ignoring case

    /// <summary>The path of the file <paramref name="name"/> names, or null when the name cannot be a file's (an AS literal
    /// holding a separator or a character no file name has: the directory index finds such a unit by its row).</summary>
    private static string? NamedFile(string directory, string name) =>
        name.AsSpan().IndexOfAny(System.IO.Path.GetInvalidFileNameChars()) >= 0 ? null
        : System.IO.Path.Combine(directory, name + ".dll");

    /// <summary>The <c>*.dll</c> FILES directly in <paramref name="directory"/> (no recursion, no reparse point), sorted
    /// ordinally on the full path; none for a directory that is missing or unreadable.</summary>
    private static List<string> Listing(string directory)
    {
        var paths = new List<string>();
        try
        {
            foreach (var info in new DirectoryInfo(directory).EnumerateFiles("*.dll"))
                // "*.dll" also matches a longer extension on some file systems (8.3 short names): the extension is exact.
                if ((info.Attributes & FileAttributes.ReparsePoint) == 0
                    && string.Equals(info.Extension, ".dll", StringComparison.OrdinalIgnoreCase))   // not a COBOL word: a file extension
                    paths.Add(info.FullName);
        }
        catch (Exception e) when (e is IOException or UnauthorizedAccessException or ArgumentException) { }
        paths.Sort(StringComparer.Ordinal);
        return paths;
    }

    /// <summary>What <paramref name="path"/> is, or null when there is no such file or it is not a plain file (a reparse point
    /// is no repository entry, §2023:15.2). The facts are read once per build of the file: an equal length and last write
    /// time is taken as the same build, unless the cached facts are of <paramref name="replacedBuild"/>, which the caller has
    /// proved gone (a stamp is no proof against a same-length replacement inside one clock tick).</summary>
    private static FileFacts? FactsOf(string? path, Guid? replacedBuild = null)
    {
        if (path is null) return null;
        try
        {
            var info = new FileInfo(path);
            long length = info.Length;                                  // throws for a missing file
            if ((info.Attributes & FileAttributes.ReparsePoint) != 0) return null;
            DateTime written = info.LastWriteTimeUtc;
            if (Cache.TryGetValue(info.FullName, out var known) && known.Length == length && known.LastWriteUtc == written
                && (replacedBuild is not { } gone || known.Mvid != gone))
                return known;
            FileFacts facts = Read(info.FullName, length, written);
            Cache[info.FullName] = facts;
            return facts;
        }
        catch (Exception e) when (e is FileNotFoundException or DirectoryNotFoundException) { return null; }
        catch (Exception e) when (e is IOException or UnauthorizedAccessException or ArgumentException or NotSupportedException)
        {
            return new FileFacts(path, 0, default, $"'{path}': {e.Message}", RepositoryReadFailure.Unreadable, default, 0, "", 0, null, [], "", []);
        }
    }

    private static FileFacts Read(string path, long length, DateTime written)
    {
        FileFacts Unreadable(string problem, RepositoryReadFailure failure) =>
            new(path, length, written, problem, failure, default, 0, "", 0, null, [], "", []);
        if (length > MaxFileBytes)
            return Unreadable($"'{path}' is larger than {MaxFileBytes} bytes and was skipped", RepositoryReadFailure.TooLarge);
        RepositoryIndexOutcome outcome;
        try { outcome = RepositoryIndex.Open(path); }
        catch (Exception e) when (e is IOException or UnauthorizedAccessException)
        {
            return Unreadable($"'{path}': {e.Message}", RepositoryReadFailure.Unreadable);
        }
        if (outcome.Index is not { } index)
            return Unreadable(outcome.Failure switch
            {
                RepositoryReadFailure.NotManagedAssembly => $"'{path}' is not a managed assembly",
                RepositoryReadFailure.NoRepositoryRecord => $"'{path}' is not a WiseOwl COBOL module: it carries no CobolRepository record",
                RepositoryReadFailure.TooManyUnits => $"'{path}': the repository index is too large: {outcome.Detail}",
                _ => $"'{path}': the repository record is malformed: {outcome.Detail}",
            }, outcome.Failure);
        using (index)
            return new FileFacts(path, length, written, null, RepositoryReadFailure.None, index.Mvid, index.SchemaVersion,
                index.RuntimeVersion, index.CallAbi, index.Registrar, index.Units, index.AssemblyName, index.AssemblyReferences, index.SignEncoding);
    }
}
