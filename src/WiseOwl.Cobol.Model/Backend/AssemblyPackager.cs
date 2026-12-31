// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Reflection.Metadata;
using System.Reflection.PortableExecutable;
using System.Runtime.InteropServices;
using WiseOwl.Cobol.Runtime.Repository;

namespace WiseOwl.Cobol.Compiler.Backend;

/// <summary>
/// Packages a successfully-emitted assembly into a runnable deployment (the side-effecting
/// packaging every back end shares; the C# back end's <c>Compile</c> stays pure C#→assembly): writes the
/// <c>.runtimeconfig.json</c> so the output launches via <c>dotnet &lt;name&gt;.dll</c>, and deploys
/// <c>WiseOwl.Cobol.Runtime.dll</c> next to it (left alone when it already is this runtime, else a copy) so the generated program's runtime calls resolve.
/// </summary>
public static class AssemblyPackager
{
    internal const string RuntimeFileName = "WiseOwl.Cobol.Runtime.dll";

    /// <summary>The ReadyToRun platform this process runs on, named as the build names it (<c>win-x64</c>,
    /// <c>linux-x64</c>, <c>osx-arm64</c>): operating-system family and processor architecture, which is exactly what
    /// decides whether a ReadyToRun image's native code is usable here (its PE machine field is the architecture
    /// combined with the operating system). It is not <see cref="RuntimeInformation.RuntimeIdentifier"/>, which a
    /// distribution-built .NET reports as e.g. <c>ubuntu.26.04-x64</c>, naming no image.</summary>
    internal static string ReadyToRunPlatform { get; } =
        (OperatingSystem.IsWindows() ? "win"
            : OperatingSystem.IsMacOS() ? "osx"
            : OperatingSystem.IsLinux() ? "linux"
            : OperatingSystem.IsFreeBSD() ? "freebsd"
            : null) is { } os
            ? os + "-" + RuntimeInformation.ProcessArchitecture.ToString().ToLowerInvariant()
            : RuntimeInformation.RuntimeIdentifier;   // an operating system the build cannot target names no image

    /// <summary>The Wise Owl COBOL runtime assembly the generated program calls (deployed alongside the compiler).
    /// Consumed by both halves of a back end: it references this file when it compiles or writes the program and
    /// <see cref="Package"/> deploys it at packaging time, so a program is compiled against the very file it runs
    /// with.
    /// <para>It is this platform's ReadyToRun image: the build
    /// precompiles the runtime for each platform in <c>CobolRuntimeReadyToRunIdentifiers</c> and lays each beside
    /// the compiler at <c>ReadyToRun/&lt;rid&gt;/</c>, because a COBOL program is its own process and would otherwise
    /// JIT-compile the runtime's methods at every start. On a platform the build precompiled nothing for, it is the
    /// portable assembly beside the compiler, the same source compiled by the JIT at run time, which is also what a
    /// build with <c>CobolRuntimeReadyToRun=false</c> deploys.</para>
    /// <para>It is a whole assembly or nothing is (<see cref="WholeAssembly"/>): a file a stopped build leaves torn is a
    /// <see cref="CompilerDeploymentException"/> naming it at the first read, which every back end's first compile makes,
    /// never a reference that compiles every program to errors on every runtime name. The image found is the one checked;
    /// a torn image is never passed over for the portable assembly, which would hide it.</para></summary>
    /// <exception cref="CompilerDeploymentException">The file is missing or not a whole assembly.</exception>
    /// <remarks>Public because the Conformance runner's compiled-program cache keys on this file. Resolved and checked once
    /// per process, at the first read, so a fault is the reader's exception and never a type initializer's.</remarks>
    public static string RuntimePath => s_runtimePath.Value;

    private static readonly Lazy<string> s_runtimePath =
        new(() => WholeAssembly(ResolveRuntimePath(), "runtime"), LazyThreadSafetyMode.ExecutionAndPublication);

    /// <summary>The directory of the compiler's deployment that holds the framework's reference assemblies.</summary>
    internal const string ReferenceAssemblyDirectoryName = "reference-assemblies";

    /// <summary>The framework REFERENCE assemblies a generated program is compiled against: the
    /// Microsoft.NETCore.App targeting pack the compiler was built against, which its build lays beside it at
    /// <c>reference-assemblies/</c> (WiseOwl.Cobol.Compiler.csproj). An emitted assembly therefore references
    /// <c>System.Runtime</c> and the other reference identities, as an assembly an ordinary MSBuild project builds
    /// does, so a .NET host project can reference it (DOC-A.1-141's host mechanism); compiled against the compiler's
    /// own implementation assemblies it would reference <c>System.Private.CoreLib</c>, which no host's reference set
    /// holds. Sorted by file name, so the reference set, and the deterministic assembly built from it, do not depend
    /// on the directory's enumeration order. Each is a whole assembly (<see cref="WholeAssembly"/>).</summary>
    /// <exception cref="CompilerDeploymentException">The deployment lacks the directory, the directory holds no
    /// assembly, or one of them is not whole: the compiler cannot compile a program without its reference set.</exception>
    /// <remarks>Public because the Conformance runner's compiled-program cache keys on these files and its host
    /// tests compile a .NET host against exactly this set.</remarks>
    public static IReadOnlyList<string> ReferenceAssemblyPaths => s_referenceAssemblyPaths.Value;

    private static readonly Lazy<IReadOnlyList<string>> s_referenceAssemblyPaths =
        new(ResolveReferenceAssemblyPaths, LazyThreadSafetyMode.ExecutionAndPublication);

    private static IReadOnlyList<string> ResolveReferenceAssemblyPaths()
    {
        string dir = Path.Combine(AppContext.BaseDirectory, ReferenceAssemblyDirectoryName);
        string[] files = Directory.Exists(dir)   // not a compilation input: the reference set is part of the compiler's own deployment
            ? Directory.GetFiles(dir, "*.dll")   // not a compilation input: the compiler's own deployment, keyed by the cache's tool files; not a COBOL word: a file-system pattern
            : [];
        if (files.Length == 0)
            throw new CompilerDeploymentException($"The Wise Owl COBOL compiler's deployment has no framework reference "
                + $"assemblies at {dir}: the compiler project's build lays them there. Build the compiler again, or reinstall the tool.");
        Array.Sort(files, StringComparer.Ordinal);
        foreach (string file in files)
            WholeAssembly(file, "framework reference assembly");
        return files;
    }

    /// <summary>Whether a program loads an assembly named <paramref name="name"/> of another origin, so that none it is compiled to can have the name: one of
    /// .NET's shared framework, which the host puts before the program's own, or the runtime library beside the program. The framework's
    /// implementation assemblies that no reference assembly names all begin with <c>System.Private.</c>. A name is compared without regard to case,
    /// as the host compares it.</summary>
    internal static bool IsLoadedInPlaceOf(string name) =>
        name.StartsWith("System.Private.", StringComparison.OrdinalIgnoreCase)   // not a COBOL word: an assembly's name
        || string.Equals(name, Path.GetFileNameWithoutExtension(RuntimeFileName), StringComparison.OrdinalIgnoreCase)   // not a COBOL word: an assembly's name
        || ReferenceAssemblyPaths.Any(path => Path.GetFileNameWithoutExtension(path.AsSpan()).Equals(name, StringComparison.OrdinalIgnoreCase));   // not a COBOL word: an assembly's name

    /// <summary>A file of the compiler's own deployment is read only when it is a whole assembly: <paramref name="path"/>
    /// when it is (<see cref="WhyNotWhole"/>), else a <see cref="CompilerDeploymentException"/> naming the file, what is wrong
    /// with it, how a file comes to be so and what replaces it. A build stopped while it wrote a file leaves it empty or cut
    /// short, with a write time newer than its inputs; a runtime reference read so would compile
    /// every program to an error on every name the runtime defines.</summary>
    /// <param name="path">The full path of a file the compiler ships with; returned unchanged when the file is
    /// whole.</param>
    /// <param name="role">What the file is to the compiler, in the message: <c>runtime</c>, <c>framework reference assembly</c>.</param>
    internal static string WholeAssembly(string path, string role) =>
        WhyNotWhole(path) is { } fault
            ? throw new CompilerDeploymentException($"The Wise Owl COBOL compiler's {role} {path} is not a whole assembly: {fault}. "
                + "A build or an install stopped while it wrote the file leaves it so. Build the compiler again, or reinstall the "
                + "tool, to replace it; no program is compiled against it.")
            : path;

    /// <summary>Why the file at <paramref name="path"/> is not a whole assembly, or null when it is: it exists and is not
    /// empty, its PE headers read, every section's raw data lies within its length (a file cut short ends inside one), and
    /// its metadata reads as an assembly's. Never its length alone: a torn file can have any length. A copy stopped part way
    /// can leave the whole length with bytes never written; when its headers and metadata survived it passes here, and the
    /// next build replaces it, since every build copy is by equality of size and write time.
    /// It reads the headers and the metadata, never the whole file.</summary>
    internal static string? WhyNotWhole(string path)
    {
        var file = new FileInfo(path);   // not a compilation input: the compiler's own deployment
        if (!file.Exists)
            return "the file does not exist";
        if (file.Length == 0)
            return "the file is 0 bytes";
        try
        {
            using FileStream stream = File.OpenRead(path);   // not a compilation input: the compiler's own deployment
            using var pe = new PEReader(stream);
            foreach (SectionHeader section in pe.PEHeaders.SectionHeaders)
            {
                long end = (long)section.PointerToRawData + section.SizeOfRawData;
                if (end > file.Length)
                    return $"the file is {file.Length} bytes and its section {section.Name} ends at byte {end}";
            }
            if (!pe.HasMetadata)
                return $"the file ({file.Length} bytes) holds no assembly metadata";
            return pe.GetMetadataReader().IsAssembly ? null : $"the file ({file.Length} bytes) holds a module, not an assembly";
        }
        catch (BadImageFormatException e)
        {
            return $"the file ({file.Length} bytes) is not a readable PE image ({e.Message})";
        }
        catch (Exception e) when (e is IOException or UnauthorizedAccessException)
        {
            return $"the file cannot be read ({e.Message})";
        }
    }

    private static string ResolveRuntimePath()
    {
        string image = Path.Combine(AppContext.BaseDirectory, "ReadyToRun", ReadyToRunPlatform, RuntimeFileName);
        return File.Exists(image)   // not a compilation input: the images are part of the compiler's own deployment
            ? image
            : Path.Combine(AppContext.BaseDirectory, RuntimeFileName);
    }

    /// <summary>Every file <see cref="Package"/> may write for an assembly at <paramref name="outputDllPath"/>, each with what it is.</summary>
    internal static IReadOnlyList<(string What, string Path)> FilesOf(string outputDllPath) =>
        [("its runtime configuration", RuntimeConfigPath(outputDllPath)), ("the runtime library", RuntimeBeside(outputDllPath))];

    private static string RuntimeConfigPath(string outputDllPath) => Path.GetFullPath(Path.ChangeExtension(outputDllPath, ".runtimeconfig.json"));

    private static string RuntimeBeside(string outputDllPath) => Path.Combine(Path.GetDirectoryName(Path.GetFullPath(outputDllPath))!, RuntimeFileName);

    /// <summary>Package the emitted assembly at <paramref name="outputDllPath"/>: runtimeconfig + runtime deploy.</summary>
    /// <param name="outputDllPath">The assembly already written; every file packaging adds goes into its directory.</param>
    /// <param name="library">The assembly is a library (a group with no main program):
    /// it is loaded into a host's process, never launched, so it has no runtimeconfig.json.</param>
    /// <returns>Every file packaging wrote, as full paths (the backend's output set).</returns>
    internal static IReadOnlyList<string> Package(string outputDllPath, bool library)
    {
        var written = new List<string>();
        if (!library) written.Add(WriteRuntimeConfig(outputDllPath));
        if (DeployRuntime(outputDllPath) is { } runtime) written.Add(runtime);
        return written;
    }

    /// <summary>Put <see cref="RuntimePath"/> next to the compiled program at <paramref name="outputDllPath"/>, as
    /// <c>WiseOwl.Cobol.Runtime.dll</c>, so it resolves at run time, and return its path (null when the
    /// program's directory is the compiler's own). A file already there that is this runtime (<see cref="IsDeployed"/>) is
    /// left alone, writing nothing; any other is replaced by a COPY of the compiler's image, renamed over it.
    /// <para>Never a hard link: a link shares its bytes with the compiler's own image, so any
    /// writer that opens the deployed file in place (a build tool's copy over it, a cache that materializes it with
    /// <c>File.Create</c>, the user's own program) rewrites the compiler's runtime, and a write torn by a crash or a kill
    /// leaves every later compile deploying a corrupt runtime. A copy is a file of its own whatever writes it.</para>
    /// <para>Public because the Conformance runner's compiled-program cache deploys the runtime of a cache hit through this
    /// same rule rather than writing a stored copy of it.</para></summary>
    public static string? DeployRuntime(string outputDllPath)
    {
        string dest = RuntimeBeside(outputDllPath);
        if (string.Equals(RuntimePath, dest, StringComparison.OrdinalIgnoreCase))   // not a COBOL word: two file-system paths
            return null;
        if (IsDeployed(dest))
            return dest;
        // Replaced by rename, never written in place: a program of the directory may be running on the old copy.
        OutputFileProtocol.Replace(dest, temporary =>
        {
            File.Copy(RuntimePath, temporary, overwrite: true);
            return true;
        });
        return dest;
    }

    /// <summary>Whether <paramref name="path"/> is where the runtime is deployed and holds this compiler's already, so that a compilation leaves it as it is.</summary>
    internal static bool IsRuntimeInPlace(string path) =>
        Path.GetFileName(path) == RuntimeFileName && (string.Equals(RuntimePath, path, StringComparison.OrdinalIgnoreCase) || IsDeployed(path));   // not a COBOL word: two file-system paths

    /// <summary>Whether <paramref name="dest"/> already is this compiler's runtime image: the same length, which tells the
    /// ReadyToRun image from the portable assembly of one build, and the same module version id, which tells one build
    /// from the next. Read from the two files' metadata through the repository's one build-identity reader
    /// (<see cref="RepositoryIndex.BuildOf"/>), never a hash of their bytes, so the question
    /// costs microseconds.</summary>
    private static bool IsDeployed(string dest)
    {
        try
        {
            var existing = new FileInfo(dest);   // not a compilation input: this compile's own output, asked only whether to rewrite it
            return existing.Exists && existing.Length == new FileInfo(RuntimePath).Length   // not a compilation input: the runtime is part of the compiler's own deployment
                && RepositoryIndex.BuildOf(dest) is { } build && build == s_runtimeBuild.Value;   // not a compilation input: this compile's own output copy of the runtime
        }
        catch (Exception e) when (e is IOException or UnauthorizedAccessException)
        {
            return false;   // not a file this process can read: it is replaced, which is what the caller does next
        }
    }

    /// <summary>The compiler's own runtime image's build; null (never equal to a deployed copy's) if it is not a managed assembly.</summary>
    private static readonly Lazy<Guid?> s_runtimeBuild = new(() => RepositoryIndex.BuildOf(RuntimePath), LazyThreadSafetyMode.ExecutionAndPublication);   // not a compilation input: the runtime is part of the compiler's own deployment

    /// <summary>
    /// Write the <c>.runtimeconfig.json</c> next to the emitted assembly so it is launchable via
    /// <c>dotnet &lt;name&gt;.dll</c>, targeting the same shared framework the compiler is running on.
    /// <para>The collector is not concurrent, because of recursion. Every collection scans the whole stack, a run unit's stack holds up to a hundred thousand activations
    /// (<c>ActivationStack</c>), and what each activation holds survives while it is active. The concurrent collector keeps the budget of its youngest generation small whatever
    /// survives, so the collections of a recursion are as many as its depth and each costs its depth; the other one lets that budget grow with what survives, and the time of a
    /// recursion then follows its depth. A run unit is one thread, which a collection on a thread of its own would not spare much. A .NET application that calls COBOL keeps
    /// its own configuration.</para>
    /// <para>A method that is called often is compiled again, optimized, at once. The .NET runtime starts to count calls only when no method has been called for the first time for 100 ms, and
    /// begins that wait anew whenever one is. A COBOL program of a second or two would spend most of its life in the code of the first, quick compilation. The setting is no
    /// documented one: the runtime reads it from this file (<c>src/coreclr/vm/eeconfig.cpp</c>), and one that no longer knows it runs the program as if it were not
    /// there.</para>
    /// </summary>
    private static string WriteRuntimeConfig(string outputDllPath)
    {
        var v = Environment.Version;
        string json = $$"""
        {
          "runtimeOptions": {
            "tfm": "net{{v.Major}}.{{v.Minor}}",
            "framework": {
              "name": "Microsoft.NETCore.App",
              "version": "{{v.Major}}.{{v.Minor}}.0"
            },
            "configProperties": {
              "System.GC.Concurrent": false,
              "System.Runtime.TieredCompilation.CallCountingDelayMs": 0
            }
          }
        }
        """;
        string path = RuntimeConfigPath(outputDllPath);
        OutputFileProtocol.Replace(path, temporary =>   // replaced by rename, as the assembly it configures is written
        {
            File.WriteAllText(temporary, json);
            return true;
        });
        return path;
    }
}
