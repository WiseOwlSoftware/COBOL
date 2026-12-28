// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.CommandLine;
using System.Collections;
using System.Text;
using System.Text.Json;
using System.Text.Json.Serialization;

namespace WiseOwl.Cobol.Cli;

/// <summary>
/// The warm compile worker, <c>cobol serve</c>: one .NET process that
/// answers many compile requests one after another, so a harness that compiles hundreds of programs pays the process's cold cost (the JIT of
/// Roslyn, ANTLR and this compiler: 1.8 s of CPU after ReadyToRun, 0.45 s once warm) once instead of once per program.
/// </summary>
/// <remarks>
/// <para><b>The protocol.</b> One request per line on standard input, one answer per line on standard output, both UTF-8 JSON, strictly in
/// lockstep (the worker reads the next request only after it has written the answer to the last):
/// request <c>{"args": [...], "cwd": "...", "env": {...}}</c> and answer <c>{"exit": N, "stdout": "&lt;base64&gt;", "stderr": "&lt;base64&gt;"}</c>.
/// The two output streams travel as bytes, so what the harness reads is exactly what a cold <c>cobol</c> process writes to its redirected
/// pipes. A request may also carry <c>"limit"</c>, the most bytes each output stream may hold, and an answer <c>"refused"</c> (why the request
/// was not served) or <c>"overflowed"</c> (an output passed the limit). A line that is not a request is answered with exit status
/// <see cref="UsageExitCode"/> and a message on standard error; the worker ends at the end of its standard input, or after an answer that carries
/// <c>"last": true</c>.</para>
/// <para><b>What one request is.</b> <c>args</c> are the arguments a cold <c>cobol</c> process would get, after its program name, and are parsed
/// by <see cref="Program.Parse"/>, the one route of every verb: the exit status and both streams are those of <c>cobol &lt;args&gt;</c> started in
/// <c>cwd</c> with exactly <c>env</c> as its environment (absent: the environment this worker was started with). The two process-global inputs
/// the compiler reads, the working directory and the environment, are set for the request and restored after it
/// (<see cref="Isolation"/>); the front end and binder read them through <c>CompilationInputs</c>. Requests run serially, so one request's
/// state is never visible to another; parallelism is more workers, never more threads in one.</para>
/// <para><b>What a request cannot change.</b> The .NET runtime reads some variables once, when the process starts, and caches what it read:
/// <c>TZ</c> (<c>TimeZoneInfo.Local</c> on Linux), <c>LANG</c> and the other locale variables (the initial culture), and the <c>DOTNET_*</c>
/// settings (<c>DOTNET_SYSTEM_GLOBALIZATION_INVARIANT</c>). A request's <c>env</c> sets them for its compile's own reads but cannot change what the
/// runtime cached, so a request whose values of these differ from the worker's start environment is not the cold command's. run.py starts its
/// workers in, and sends every request, one base environment (its own, plus the adapter's <c>WISEOWL_COBOL_*</c> and per-file names), so the
/// two agree there.</para>
/// <para><b>What is not served.</b> <c>--run</c> (the compiled program would inherit the worker's protocol pipes: the harness runs a compiled program
/// as its own process) and a nested <c>serve</c>; each is answered with <see cref="UsageExitCode"/>, never run.</para>
/// <para><b>Crash and hang.</b> A request that kills this process or never answers ends only itself: the harness sees the pipe close or its own
/// hang guard fire, replaces the worker and reports that one compile as having crashed or hung (run.py: no verdict, exactly the verdict a cold
/// crash or hang gets). A fault the compiler can report (an exception of a compiler pass) is caught by <see cref="Program.RunGuarded"/> as in
/// every verb and answered with exit status <see cref="Program.InternalErrorExitCode"/>. A request there was no memory for is answered with
/// <see cref="Program.OutOfMemoryExitCode"/> and <c>"last"</c>, and the worker ends: a type whose initializer ran out of memory stays failed for the
/// life of its process, so what it answered next would say nothing of the source. The harness starts another.</para>
/// </remarks>
internal static class CompileWorker
{
    /// <summary>The name of the verb.</summary>
    internal const string Name = "serve";

    /// <summary>The exit status of a request the worker refuses to serve: POSIX sysexits EX_USAGE, as <see cref="Program.LibraryRunExitCode"/>.</summary>
    internal const int UsageExitCode = 64;

    internal const string Description =
        "Serve compile requests, one JSON line per request on standard input and one JSON answer line on standard output, in one warm "
        + "process (the conformance harness's compile worker).";

    /// <summary>One request line: the arguments after the program name, the working directory, and the whole environment (null: the worker's own).</summary>
    internal sealed record Request(
        [property: JsonPropertyName("args")] string[]? Args,
        [property: JsonPropertyName("cwd")] string? Cwd,
        [property: JsonPropertyName("env")] Dictionary<string, string>? Env,
        [property: JsonPropertyName("limit")] long? Limit = null);

    /// <summary>One answer line. <c>Refused</c> names why the request was not served (and <c>Exit</c> is <see cref="UsageExitCode"/>): a refusal is
    /// not a compile's verdict, so the harness must never read it as one. <c>Overflowed</c> is a request whose output passed its <c>limit</c> and was
    /// ended there, as the harness ends a cold process that prints without end.</summary>
    internal sealed record Answer(
        [property: JsonPropertyName("exit")] int Exit,
        [property: JsonPropertyName("stdout")] string Stdout,
        [property: JsonPropertyName("stderr")] string Stderr,
        [property: JsonPropertyName("refused")] string? Refused = null,
        [property: JsonPropertyName("overflowed")] bool Overflowed = false)
    {
        /// <summary>The worker ends after this answer: its process ran out of memory (<see cref="Program.OutOfMemoryExitCode"/>).</summary>
        [JsonPropertyName("last")]
        public bool Last => Exit == Program.OutOfMemoryExitCode;
    }

    /// <summary>The verb's own command tree (see <see cref="Program.Parse"/>): no argument and no option.</summary>
    internal static RootCommand BuildParser()
    {
        var serve = new Command(Name, Description);
        serve.SetAction(_ => Serve(Console.OpenStandardInput(), Console.OpenStandardOutput()));
        var root = new RootCommand(Description);
        root.Subcommands.Add(serve);
        return root;
    }

    /// <summary>Answer the requests of <paramref name="input"/> on <paramref name="output"/> until the input ends or an answer is the last; 0.</summary>
    internal static int Serve(Stream input, Stream output)
    {
        using var reader = new StreamReader(input, Utf8, detectEncodingFromByteOrderMarks: false);
        using var writer = new StreamWriter(output, Utf8) { AutoFlush = true, NewLine = "\n" };
        // The real standard output belongs to the protocol alone: between requests the console writers go nowhere (a stray write would
        // corrupt an answer line), during one they are the request's captures, and the process's own are put back at the end.
        var originalOut = Console.Out;
        var originalError = Console.Error;
        RouteConsole(TextWriter.Null, TextWriter.Null);
        var isolation = Isolation.Capture();
        try
        {
            while (reader.ReadLine() is { } line)
            {
                if (line.Length == 0) continue;
                Answer answer = Handle(line, isolation);
                writer.WriteLine(JsonSerializer.Serialize(answer));
                if (answer.Last) break;
            }
        }
        finally
        {
            RouteConsole(originalOut, originalError);
        }
        return 0;
    }

    /// <summary>The one place the worker sets the process's console writers: <c>cobol serve</c>
    /// is its process, entered only through <see cref="Program.Parse"/> from the CLI's <c>Main</c>, so the console is its own to route.</summary>
    private static void RouteConsole(TextWriter output, TextWriter error)
    {
        Console.SetOut(output);
        Console.SetError(error);
    }

    private static readonly UTF8Encoding Utf8 = new(encoderShouldEmitUTF8Identifier: false);

    /// <summary>One request line to its answer; nothing escapes but a fault that ends the process (the harness's crash path).</summary>
    private static Answer Handle(string line, Isolation isolation)
    {
        Request? request;
        try { request = JsonSerializer.Deserialize<Request>(line); }
        catch (Exception e) when (e is JsonException or InvalidOperationException)   // the second: a string that is no text (half of a surrogate pair)
        {
            return Refused($"serve: the request is not a JSON object of args, cwd and env: {e.Message}");
        }
        if (request?.Args is not { } args) return Refused("serve: the request has no args");
        if (args.Contains(null!)) return Refused("serve: an argument of the request is null");
        if (args.Length > 0 && args[0] == Name) return Refused("serve: a worker does not serve a nested serve");

        long limit = request.Limit ?? DefaultOutputLimit;
        using var stdout = new CappedStream(limit);
        using var stderr = new CappedStream(limit);
        using var outWriter = new StreamWriter(stdout, Utf8) { AutoFlush = true };
        using var errWriter = new StreamWriter(stderr, Utf8) { AutoFlush = true };
        try { isolation.Enter(request.Cwd, request.Env); }
        catch (Exception e) when (e is IOException or UnauthorizedAccessException or ArgumentException)
        {
            // The request's own working directory or environment could not be set (a directory that does not exist): that request is refused.
            isolation.Leave();
            return Refused($"serve: cannot enter the request's working directory or environment: {e.Message}");
        }
        int exit = 0;
        bool runs = false;
        try
        {
            RouteConsole(outWriter, errWriter);
            var configuration = new InvocationConfiguration { EnableDefaultExceptionHandler = false, Output = outWriter, Error = errWriter };
            exit = Program.RunGuarded(args, () =>
            {
                // The parse the command runs, so no spelling of `--run` slips past, one in a response file neither.
                var parse = Program.Parse(args);
                runs = Program.RunsTheProgram(parse);
                return runs ? UsageExitCode : parse.Invoke(configuration);
            }, errWriter);
        }
        catch (IOException) when (stdout.Overflowed || stderr.Overflowed)
        {
            // The output passed its limit: the capture refused the write, which ended the compile (a cold process is ended at the same point).
        }
        finally
        {
            isolation.Leave();
            RouteConsole(TextWriter.Null, TextWriter.Null);
        }
        if (runs) return Refused("serve: --run is not served: the compiled program would inherit the worker's protocol pipes; run it as its own process");
        return new Answer(exit, Convert.ToBase64String(stdout.ToArray()), Convert.ToBase64String(stderr.ToArray()),
            Overflowed: stdout.Overflowed || stderr.Overflowed);
    }

    /// <summary>The most a request's output stream may hold when the request names no limit: the harness's own, 64 MiB (run.py <c>OUTPUT_LIMIT</c>).</summary>
    private const long DefaultOutputLimit = 64L * 1024 * 1024;

    /// <summary>A request's captured output: refuses a write that would pass its limit (an <see cref="IOException"/>, which ends the compile that
    /// printed without end) and says so.</summary>
    private sealed class CappedStream(long limit) : MemoryStream
    {
        public bool Overflowed { get; private set; }

        public override void Write(byte[] buffer, int offset, int count)
        {
            if (Length + count > limit)
            {
                Overflowed = true;
                throw new IOException($"the output passed {limit} bytes");
            }
            base.Write(buffer, offset, count);
        }

        // The span overload is routed to the array overload, so no write gets past the limit.
        public override void Write(ReadOnlySpan<byte> buffer) => Write(buffer.ToArray(), 0, buffer.Length);

        public override void WriteByte(byte value) => Write([value], 0, 1);
    }

    private static Answer Refused(string message) =>
        new(UsageExitCode, "", Convert.ToBase64String(Utf8.GetBytes(message + "\n")), Refused: message);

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
        private static StringComparer EnvironmentComparer => OperatingSystem.IsWindows() ? StringComparer.OrdinalIgnoreCase : StringComparer.Ordinal;   // not a COBOL word: an environment variable name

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
