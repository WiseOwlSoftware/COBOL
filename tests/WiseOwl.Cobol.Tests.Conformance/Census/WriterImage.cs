// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using System.Diagnostics;
using System.Reflection.Metadata;
using System.Reflection.Metadata.Ecma335;
using System.Reflection.PortableExecutable;
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Tests.Shared;
using WiseOwl.Cobol.Tests.Unit.Backend.Cil;
using WiseOwl.Cobol.Tests.Unit.Backend.Cil.Families;

namespace WiseOwl.Cobol.Tests.Conformance.Census;

/// <summary>What a compiled program did when it ran in its compile's own scratch directory (the plan's D4): standard output and error with the platform newline folded to <c>\n</c>, the exit
/// code, and every file the run created or changed, by its path relative to the directory and the SHA-256 of its bytes.</summary>
internal sealed record RunFacts(int ExitCode, string Stdout, string Stderr, ImmutableSortedDictionary<string, string> Files);

/// <summary>
/// WHAT ONE WRITER'S COMPILE OF ONE CASE LEFT BEHIND (kb/Work PB6861): the driver's verdict, and for an image the facts the plan's promotion bar compares across writers: the decoded
/// view (the twin), ILVerify's findings, the public metadata surface and the sequence-point sets (D5), and the program's run (D4). Captured inside the observed compile's scratch
/// directory (<see cref="ArchOracle.ResultSink"/>), because the directory is removed with the observation.
/// </summary>
internal sealed class WriterImage
{
    /// <summary>The writer: <c>csharp</c>, <c>cecil</c> or <c>srm</c>.</summary>
    public required string Writer { get; init; }
    /// <summary>The driver's outcome (<c>CompilerDriver.Result.Status</c>), or <c>Crashed</c> when the compile threw.</summary>
    public required string Status { get; init; }
    /// <summary>The compile's errors and warnings, in the order the driver produced them.</summary>
    public IReadOnlyList<string> Diagnostics { get; init; } = [];
    /// <summary>The exception that escaped the compile, as <c>Type: message</c>; null when none did. An IL writer's crash on an admitted module is a finding of the promotion bar.</summary>
    public string? Crash { get; init; }
    /// <summary>The tree checker's findings when the crash was an <see cref="WiseOwl.Cobol.Lowering.Tree.EmitTreeCheckException"/> (a test host checks every lowering in throwing mode).</summary>
    public IReadOnlyList<string> TreeCheck { get; init; } = [];
    /// <summary>The image bytes; null when the compile wrote none (it failed, was check-only, or crashed).</summary>
    public byte[]? Dll { get; init; }
    /// <summary>The portable PDB beside <see cref="Dll"/>; null when there is none.</summary>
    public byte[]? Pdb { get; init; }
    /// <summary><see cref="IlDecodedView"/> of the image with its PDB; null without an image.</summary>
    public string? View { get; init; }
    /// <summary>Every ILVerify finding, tagged ones included (<see cref="IlFinding.Class"/>).</summary>
    public IReadOnlyList<IlFinding> Verify { get; init; } = [];
    /// <summary>The public metadata surface (<see cref="CilSurface.Of"/>): one line per public type and member.</summary>
    public IReadOnlyList<string> Surface { get; init; } = [];
    /// <summary>The visible sequence points: one line per method and distinct source span.</summary>
    public IReadOnlyList<string> VisiblePoints { get; init; } = [];
    /// <summary>The hidden sequence points: one line per method that has any, with their count (a hidden point has no span, so its offset is the only other datum and it is writer-specific).</summary>
    public IReadOnlyList<string> HiddenPoints { get; init; } = [];
    /// <summary>The run; null when the program was not run (<see cref="RunSkipped"/> says why).</summary>
    public RunFacts? Run { get; init; }
    /// <summary>Why <see cref="Run"/> is null: <c>library</c> (no runtimeconfig beside the image), <c>disabled</c> (the census was asked not to run), or the observer's refusal.</summary>
    public string? RunSkipped { get; init; }

    /// <summary>Whether the compile wrote an image.</summary>
    public bool HasImage => Dll is not null;

    /// <summary>The image of a compile that threw.</summary>
    public static WriterImage Crashed(string writer, Exception ex) => new()
    {
        Writer = writer,
        Status = "Crashed",
        Crash = $"{ex.GetType().Name}: {ex.Message.ReplaceLineEndings(" ")}{Where(ex)}",
        TreeCheck = ex is WiseOwl.Cobol.Lowering.Tree.EmitTreeCheckException check ? [.. check.Findings.Select(f => f.ToString())] : [],
    };

    /// <summary>Where the exception was thrown: its first stack frame, so a crash of the census's own reading of an image is told from a writer's.</summary>
    private static string Where(Exception ex) =>
        string.Join(" <- ", (ex.StackTrace ?? "").Split('\n').Take(4).Select(l => l.Trim())) is { Length: > 0 } frames ? $" [{frames}]" : "";

    /// <summary>Capture the compile <paramref name="r"/> whose outputs are in <paramref name="scratch"/>.</summary>
    public static WriterImage Capture(string writer, string scratch, CompilerDriver.Result r, bool run)
    {
        // Portable as the oracle's own observation is: a diagnostic may name the scratch directory, which differs from one compile to the next.
        string[] diagnostics = [.. r.Errors.Select(e => "error: " + ArchOracle.Portable(e, scratch)), .. r.Warnings.Select(w => "warning: " + ArchOracle.Portable(w, scratch))];
        string status = NoImageStatus(r) ?? r.Status.ToString();
        if (!r.Success || string.IsNullOrEmpty(r.OutputDll) || !File.Exists(r.OutputDll))
            return new WriterImage { Writer = writer, Status = status, Diagnostics = diagnostics };

        byte[] dll = File.ReadAllBytes(r.OutputDll);
        string pdbPath = Path.ChangeExtension(r.OutputDll, ".pdb");
        byte[]? pdb = File.Exists(pdbPath) ? File.ReadAllBytes(pdbPath) : null;
        var (visible, hidden) = SequencePointSets.Read(dll, pdb);
        string? skipped = null;
        RunFacts? facts = null;
        if (!run) skipped = "disabled";
        else if (!File.Exists(Path.ChangeExtension(r.OutputDll, ".runtimeconfig.json"))) skipped = "library";
        else facts = Execute(r.OutputDll, out skipped);
        return new WriterImage
        {
            Writer = writer,
            Status = status,
            Diagnostics = diagnostics,
            Dll = dll,
            Pdb = pdb,
            View = IlDecodedView.Decode(dll, pdb),
            Verify = IlVerifier.Verify(dll),
            Surface = CilSurface.Of(r.OutputDll),
            VisiblePoints = visible,
            HiddenPoints = hidden,
            Run = facts,
            RunSkipped = skipped,
        };
    }

    /// <summary>The census outcome of a compile the driver called a success that wrote no image (kb/Work PB6953): <see cref="CheckOnly"/> when the driver was asked only for the verdict (it names no
    /// output file), <see cref="NoImage"/> when it named an output and wrote none (a driver defect). Null when the compile failed or wrote its image: the driver's own outcome stands. Neither is a writer's
    /// <c>Success</c>, which is an image the promotion bar can compare.</summary>
    private static string? NoImageStatus(CompilerDriver.Result r) =>
        !r.Success ? null : string.IsNullOrEmpty(r.OutputDll) ? CheckOnly : File.Exists(r.OutputDll) ? null : NoImage;

    /// <summary>The status of a successful check-only compile: a verdict and no image.</summary>
    public const string CheckOnly = "CheckOnly";

    /// <summary>The status of a compile that reported success, named an output and wrote none.</summary>
    public const string NoImage = "NoImage";

    /// <summary>Run the image with no standard input, in a directory of its own, and read what it wrote: <c>dotnet &lt;dll&gt;</c>, as the witness harness runs one (<c>CilWitness.Run</c>). The
    /// directory is new and empty, so every file in it afterwards is the run's own output (the compile's scratch directory, which holds the image and its companions, is never listed).</summary>
    private static RunFacts? Execute(string dll, out string? skipped)
    {
        skipped = null;
        string directory = ScratchDirectory.Create("census-run-");
        try
        {
            var psi = new ProcessStartInfo("dotnet") { WorkingDirectory = directory };
            psi.ArgumentList.Add(dll);
            ProcessObservation observed;
            try { observed = ProcessObserver.ObserveOrThrow(psi, runDirectory: directory); }
            catch (Exception ex)
            {
                skipped = $"not observed: {ex.GetType().Name}";
                return null;
            }
            var files = Directory.EnumerateFiles(directory, "*", SearchOption.AllDirectories).ToImmutableSortedDictionary(
                f => Path.GetRelativePath(directory, f).Replace(Path.DirectorySeparatorChar, '/'), f => ArchOracle.Sha256(Convert.ToHexString(File.ReadAllBytes(f))), StringComparer.Ordinal);
            return new RunFacts(observed.ExitCode, observed.Stdout.Replace("\r\n", "\n"), observed.Stderr.Replace("\r\n", "\n"), files);
        }
        finally { ScratchDirectory.Remove(directory); }
    }
}

/// <summary>The sequence points of an image's portable PDB as comparable sets (the plan's D5, including HIDDEN points, the D1-refutation's objection 7: a debugger steps by the visible
/// points and skips the hidden ones, so a writer that moves a hidden point's coverage changes what stepping does).</summary>
internal static class SequencePointSets
{
    /// <summary>The visible and the hidden points of <paramref name="pdb"/>, by the method of <paramref name="dll"/> that owns them; both empty without a PDB.</summary>
    public static (IReadOnlyList<string> Visible, IReadOnlyList<string> Hidden) Read(byte[] dll, byte[]? pdb)
    {
        if (pdb is null) return ([], []);
        using var pe = new PEReader(ImmutableArray.Create(dll));
        MetadataReader md = pe.GetMetadataReader();
        using MetadataReaderProvider provider = MetadataReaderProvider.FromPortablePdbImage(ImmutableArray.Create(pdb));
        MetadataReader debug = provider.GetMetadataReader();
        var visible = new SortedSet<string>(StringComparer.Ordinal);
        var hidden = new SortedSet<string>(StringComparer.Ordinal);
        foreach (MethodDefinitionHandle handle in md.MethodDefinitions)
        {
            MethodDefinition method = md.GetMethodDefinition(handle);
            string owner = $"{CilMetadata.FullName(md, method.GetDeclaringType())}::{md.GetString(method.Name)}";
            int hiddenCount = 0;
            foreach (SequencePoint point in debug.GetMethodDebugInformation(handle.ToDebugInformationHandle()).GetSequencePoints())
            {
                if (point.IsHidden) hiddenCount++;
                else visible.Add($"{owner} ({point.StartLine},{point.StartColumn})-({point.EndLine},{point.EndColumn})");
            }
            if (hiddenCount > 0) hidden.Add($"{owner} hidden x{hiddenCount}");
        }
        return ([.. visible], [.. hidden]);
    }
}
