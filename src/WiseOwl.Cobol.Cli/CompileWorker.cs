// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.CommandLine;
using System.Collections;
using System.Text;
using System.Text.Json;
using System.Text.Json.Serialization;

namespace WiseOwl.Cobol.Cli;

/// <summary>
/// ⛔ THE WARM COMPILE WORKER, <c>cobol serve</c> (kb/Work PB6808; docs/rearchitecture/DESIGN-test-build-ci.md §3.19.2): ONE .NET process that
/// answers many compile requests one after another, so a harness that compiles hundreds of programs pays the process's cold cost (the JIT of
/// Roslyn, ANTLR and this compiler: 1.8 s of CPU after ReadyToRun, 0.45 s once warm) once instead of once per program.
/// </summary>
/// <remarks>
/// <para><b>THE PROTOCOL.</b> One request per line on standard input, one answer per line on standard output, both UTF-8 JSON, strictly in
/// lockstep (the worker reads the next request only after it has written the answer to the last):
/// request <c>{"args": [...], "cwd": "...", "env": {...}}</c> and answer <c>{"exit": N, "stdout": "&lt;base64&gt;", "stderr": "&lt;base64&gt;"}</c>.
/// The two output streams travel as bytes, so what the harness reads is exactly what a cold <c>cobol</c> process writes to its redirected
/// pipes. A line that is not a request is answered with exit status <see cref="UsageExitCode"/> and a message on standard error; the worker
/// ends at the end of its standard input.</para>
/// <para><b>WHAT ONE REQUEST IS.</b> <c>args</c> are the arguments a cold <c>cobol</c> process would get, after its program name, and are parsed
/// by <see cref="Program.Parse"/>, the one route of every verb: the exit status and both streams are those of <c>cobol &lt;args&gt;</c> started in
/// <c>cwd</c> with exactly <c>env</c> as its environment (absent: the environment this worker was started with). The two process-global inputs
/// the compiler reads, the working directory and the environment, are set for the request and restored after it
/// (<see cref="Isolation"/>); the compiler reads them through <c>CompilationInputs</c> and nowhere else. Requests run serially, so one request's
/// state is never visible to another; parallelism is more workers, never more threads in one.</para>
/// <para><b>WHAT IS NOT SERVED.</b> <c>--run</c> (the compiled program would inherit the worker's protocol pipes: the harness runs a compiled program
/// as its own process) and a nested <c>serve</c>; each is answered with <see cref="UsageExitCode"/>, never run.</para>
/// <para><b>CRASH AND HANG.</b> A request that kills this process or never answers ends only itself: the harness sees the pipe close or its own
/// hang guard fire, replaces the worker and reports that one compile as having crashed or hung (run.py: NO VERDICT, exactly the verdict a cold
/// crash or hang gets). A fault the compiler can report (an exception of a compiler pass) is caught by <see cref="Program.RunGuarded"/> as in
/// every verb and answered with exit status <see cref="Program.InternalErrorExitCode"/>.</para>
/// </remarks>
internal static class CompileWorker
{
    /// <summary>The name of the verb.</summary>
    internal const string Name = "serve";

    /// <summary>The exit status of a request the worker refuses to serve: POSIX sysexits EX_USAGE, as <see cref="Program.LibraryRunExitCode"/>.</summary>
    internal const int UsageExitCode = 64;

    internal const string Description =
        "Serve compile requests, one JSON line per request on standard input and one JSON answer line on standard output, in one warm "
        + "process (the conformance harness's compile worker, DESIGN-test-build-ci.md section 3.19.2).";

    /// <summary>One request line: the arguments after the program name, the working directory, and the whole environment (null: the worker's own).</summary>
    internal sealed record Request(
        [property: JsonPropertyName("args")] string[]? Args,
        [property: JsonPropertyName("cwd")] string? Cwd,
        [property: JsonPropertyName("env")] Dictionary<string, string>? Env);

    /// <summary>One answer line.</summary>
    internal sealed record Answer(
        [property: JsonPropertyName("exit")] int Exit,
        [property: JsonPropertyName("stdout")] string Stdout,
        [property: JsonPropertyName("stderr")] string Stderr);

    /// <summary>The verb's own command tree (see <see cref="Program.Parse"/>): no argument and no option.</summary>
    internal static RootCommand BuildParser()
    {
        var serve = new Command(Name, Description);
        serve.SetAction(_ => Serve(Console.OpenStandardInput(), Console.OpenStandardOutput()));
        var root = new RootCommand(Description);
        root.Subcommands.Add(serve);
        return root;
    }

    /// <summary>Answer the requests of <paramref name="input"/> on <paramref name="output"/> until the input ends; 0.</summary>
    internal static int Serve(Stream input, Stream output)
    {
        using var reader = new StreamReader(input, Utf8, detectEncodingFromByteOrderMarks: false);
        using var writer = new StreamWriter(output, Utf8) { AutoFlush = true, NewLine = "\n" };
        // The process's own console writers are put back at the end: a request writes only to its own captures, and the real streams belong
        // to the protocol alone.
        var originalOut = Console.Out;
        var originalError = Console.Error;
        var isolation = Isolation.Capture();
        try
        {
            while (reader.ReadLine() is { } line)
            {
                if (line.Length == 0) continue;
                Answer answer = Handle(line, isolation);
                writer.WriteLine(JsonSerializer.Serialize(answer));
            }
        }
        finally
        {
            Console.SetOut(originalOut);
            Console.SetError(originalError);
        }
        return 0;
    }

    private static readonly UTF8Encoding Utf8 = new(encoderShouldEmitUTF8Identifier: false);

    /// <summary>One request line to its answer; nothing escapes but a fault that ends the process (the harness's crash path).</summary>
    private static Answer Handle(string line, Isolation isolation)
    {
        Request? request;
        try { request = JsonSerializer.Deserialize<Request>(line); }
        catch (JsonException e) { return Refused($"serve: the request is not a JSON object of args, cwd and env: {e.Message}"); }
        if (request?.Args is not { } args) return Refused("serve: the request has no args");
        if (args.Length > 0 && args[0] == Name) return Refused("serve: a worker does not serve a nested serve");
        if (args.Contains("--run", StringComparer.Ordinal))
            return Refused("serve: --run is not served: the compiled program would inherit the worker's protocol pipes; run it as its own process");

        using var stdout = new MemoryStream();
        using var stderr = new MemoryStream();
        using var outWriter = new StreamWriter(stdout, Utf8) { AutoFlush = true };
        using var errWriter = new StreamWriter(stderr, Utf8) { AutoFlush = true };
        int exit;
        try
        {
            isolation.Enter(request.Cwd, request.Env);
            Console.SetOut(outWriter);
            Console.SetError(errWriter);
            var configuration = new InvocationConfiguration { EnableDefaultExceptionHandler = false, Output = outWriter, Error = errWriter };
            exit = Program.RunGuarded(args, () => Program.Parse(args).Invoke(configuration), errWriter);
        }
        catch (Exception e) when (e is IOException or UnauthorizedAccessException or ArgumentException)
        {
            // The request's own working directory or environment could not be set (a directory that does not exist): that request is refused.
            return Refused($"serve: cannot enter the request's working directory or environment: {e.Message}");
        }
        finally
        {
            isolation.Leave();
        }
        return new Answer(exit, Convert.ToBase64String(stdout.ToArray()), Convert.ToBase64String(stderr.ToArray()));
    }

    private static Answer Refused(string message) =>
        new(UsageExitCode, "", Convert.ToBase64String(Utf8.GetBytes(message + "\n")));

    /// <summary>The two process-global inputs of a compile, the working directory and the environment: set exactly to a request's, restored to
    /// the worker's own after it (see <see cref="CompileWorker"/>).</summary>
    internal sealed class Isolation
    {
        private readonly string _cwd;
        private readonly Dictionary<string, string> _env;

        private Isolation(string cwd, Dictionary<string, string> env) => (_cwd, _env) = (cwd, env);

        /// <summary>The worker's own working directory and environment, as the baseline each request is restored to.</summary>
        internal static Isolation Capture() => new(Directory.GetCurrentDirectory(), CurrentEnvironment());

        private static Dictionary<string, string> CurrentEnvironment()
        {
            var env = new Dictionary<string, string>(EnvironmentComparer);
            foreach (DictionaryEntry e in Environment.GetEnvironmentVariables()) env[(string)e.Key] = (string?)e.Value ?? "";
            return env;
        }

        // The environment is case-insensitive on Windows and case-sensitive elsewhere: the dictionary must agree with the OS it describes.
        private static StringComparer EnvironmentComparer => OperatingSystem.IsWindows() ? StringComparer.OrdinalIgnoreCase : StringComparer.Ordinal;

        /// <summary>Make the process's working directory <paramref name="cwd"/> (the baseline's when null) and its environment exactly
        /// <paramref name="env"/> (the baseline's when null).</summary>
        internal void Enter(string? cwd, Dictionary<string, string>? env)
        {
            Directory.SetCurrentDirectory(cwd ?? _cwd);
            Apply(env ?? _env);
        }

        /// <summary>Restore the baseline.</summary>
        internal void Leave()
        {
            Directory.SetCurrentDirectory(_cwd);
            Apply(_env);
        }

        private static void Apply(Dictionary<string, string> target)
        {
            var wanted = new Dictionary<string, string>(target, EnvironmentComparer);
            var current = CurrentEnvironment();
            foreach (string name in current.Keys)
                if (!wanted.ContainsKey(name)) Environment.SetEnvironmentVariable(name, null);
            foreach ((string name, string value) in wanted)
                if (!current.TryGetValue(name, out string? now) || now != value) Environment.SetEnvironmentVariable(name, value);
        }
    }
}
