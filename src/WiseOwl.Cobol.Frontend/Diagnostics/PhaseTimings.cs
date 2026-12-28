// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Diagnostics;
using System.Globalization;
using System.Runtime;
using System.Text;

namespace WiseOwl.Cobol.Frontend.Diagnostics;

/// <summary>The compile pipeline's phases, in the order the driver runs them. The list is the contract of
/// <c>cobol --timings</c>: a phase is added here and spanned at the one place its work runs.</summary>
public enum CompilePhase
{
    /// <summary>Source decoding, reference-format normalization, COPY/REPLACE, directives, conditional compilation.</summary>
    Preprocess,
    /// <summary>Lexing and parsing (ANTLR).</summary>
    LexParse,
    /// <summary>Binding, every resolve and group pass except the edition gate.</summary>
    Bind,
    /// <summary>Validation: the edition/version conformance gate.</summary>
    Validate,
    /// <summary>Lowering the bound tree to the emit tree every back end prints.</summary>
    Lower,
    /// <summary>Printing the emit tree as C# text (the C# printer; no Roslyn).</summary>
    PrintCSharp,
    /// <summary>Roslyn: parse the generated C# and build the compilation.</summary>
    RoslynCompile,
    /// <summary>Roslyn: emit the PE and PDB.</summary>
    RoslynEmit,
    /// <summary>A CIL back end: admitting the emit tree and printing it as an IL module (the IL emitter; no Roslyn).</summary>
    PrintIl,
    /// <summary>A CIL back end: the writer (System.Reflection.Metadata or Cecil) encoding the module as the PE and portable PDB.</summary>
    WriteIl,
    /// <summary>Writing the <c>.g.cs</c> and packaging the runtime beside the assembly.</summary>
    Write,
    /// <summary>Building and writing the source listing.</summary>
    Listing,
}

/// <summary>Per-phase and per-bind-pass wall time, processor time and allocated bytes of one compilation (<c>cobol --timings</c>). Off by default:
/// <see cref="Span"/> then reads one thread-static field and returns an empty struct. A phase's time is exclusive: a span opened
/// inside another suspends it, so no time is counted twice. The rows do not sum to the total: the total's wall time runs from
/// <see cref="Start"/> and also holds the work outside every phase, and its JIT figures count from process start. The per-pass
/// rows are inclusive and sit inside Bind or Validate.</summary>
public sealed class PhaseTimings
{
    [ThreadStatic] private static PhaseTimings? _current;

    private readonly long[] _ticks = new long[Enum.GetValues<CompilePhase>().Length];
    private readonly long[] _cpuTicks = new long[Enum.GetValues<CompilePhase>().Length];
    private readonly long[] _bytes = new long[Enum.GetValues<CompilePhase>().Length];
    private readonly long[] _jitTicks = new long[Enum.GetValues<CompilePhase>().Length];
    private readonly long[] _jitMethods = new long[Enum.GetValues<CompilePhase>().Length];
    private readonly Dictionary<string, (long Ticks, long Bytes)> _passes = new(StringComparer.Ordinal);
    private readonly List<string> _passOrder = [];
    private readonly Stack<Frame> _open = new();
    private readonly Reading _started = Reading.Now();

    private struct Frame { public CompilePhase Phase; public Reading Since; }

    /// <summary>What the process has used up to one moment.</summary>
    private readonly record struct Reading(long Wall, long Cpu, long Bytes, long Jit, long Methods)
    {
        public static Reading Now() =>
            new(Stopwatch.GetTimestamp(), Environment.CpuUsage.TotalTime.Ticks, GC.GetTotalAllocatedBytes(), JitInfo.GetCompilationTime().Ticks, JitInfo.GetCompiledMethodCount());
    }

    /// <summary>Start recording on this thread; <see cref="Stop"/> ends it.</summary>
    public static PhaseTimings Start() => _current = new PhaseTimings();

    /// <summary>Stop recording on this thread.</summary>
    public void Stop() { if (ReferenceEquals(_current, this)) _current = null; }

    /// <summary>The recording active on this thread, or null.</summary>
    public static PhaseTimings? Current => _current;

    /// <summary>Go on with <paramref name="recording"/>, another thread's, on this one until the result is disposed: the other thread waits meanwhile.</summary>
    public static Continuation Continue(PhaseTimings? recording)
    {
        _current = recording;
        return default;
    }

    /// <summary>A recording continued on this thread; disposing it ends it here.</summary>
    public readonly struct Continuation : IDisposable
    {
        /// <summary>End the recording on this thread.</summary>
        public void Dispose() => _current = null;
    }

    /// <summary>Span <paramref name="phase"/> until the result is disposed. A phase starts only where the host has memory for it (<see cref="HostMemory.Require"/>); without a recording that
    /// is all this does.</summary>
    public static Span Begin(CompilePhase phase)
    {
        HostMemory.Require();
        if (_current is not { } t) return default;
        t.Open(phase);
        return new Span(t, null);
    }

    /// <summary>Span the bind pass <paramref name="name"/> (inclusive; inside a phase span) until the result is disposed.</summary>
    public static Span BeginPass(string name) => _current is { } t ? new Span(t, name, Stopwatch.GetTimestamp(), GC.GetTotalAllocatedBytes()) : default;

    private void Open(CompilePhase phase)
    {
        var now = Reading.Now();
        if (_open.TryPeek(out var parent)) Charge(parent, now);
        _open.Push(new Frame { Phase = phase, Since = now });
    }

    private void Charge(Frame f, Reading now)
    {
        int i = (int)f.Phase;
        _ticks[i] += now.Wall - f.Since.Wall;
        _cpuTicks[i] += now.Cpu - f.Since.Cpu;
        _bytes[i] += now.Bytes - f.Since.Bytes;
        _jitTicks[i] += now.Jit - f.Since.Jit;
        _jitMethods[i] += now.Methods - f.Since.Methods;
    }

    private void Close()
    {
        var now = Reading.Now();
        Charge(_open.Pop(), now);
        if (_open.TryPop(out var parent)) _open.Push(parent with { Since = now });
    }

    private void ClosePass(string name, long since, long bytesSince)
    {
        if (!_passes.TryGetValue(name, out var total)) _passOrder.Add(name);
        _passes[name] = (total.Ticks + Stopwatch.GetTimestamp() - since, total.Bytes + GC.GetTotalAllocatedBytes() - bytesSince);
    }

    /// <summary>The names of the bind passes recorded, in first-run order.</summary>
    public IReadOnlyList<string> PassNames => _passOrder;

    /// <summary>The phases that recorded any time or any span.</summary>
    public IReadOnlyList<CompilePhase> RecordedPhases => [.. Enum.GetValues<CompilePhase>().Where(p => _ticks[(int)p] > 0 || _jitMethods[(int)p] > 0)];

    /// <summary>One open span; disposing it closes the span.</summary>
    public readonly struct Span : IDisposable
    {
        private readonly PhaseTimings? _t; private readonly string? _pass; private readonly long _since; private readonly long _bytesSince;
        internal Span(PhaseTimings t, string? pass, long since = 0, long bytesSince = 0) { _t = t; _pass = pass; _since = since; _bytesSince = bytesSince; }
        /// <summary>Close the span.</summary>
        public void Dispose()
        {
            if (_t is null) return;
            if (_pass is null) _t.Close(); else _t.ClosePass(_pass, _since, _bytesSince);
        }
    }

    /// <summary>The table <c>--timings</c> prints: one row per phase (exclusive wall ms, the processor ms and MB allocated by the whole process, JIT ms and methods compiled during it), then one
    /// row per bind pass.</summary>
    public string Render()
    {
        double Ms(long ticks) => ticks * 1000.0 / Stopwatch.Frequency;
        double TimeMs(long ticks) => ticks / (double)TimeSpan.TicksPerMillisecond;
        double Mb(long bytes) => bytes / 1_000_000.0;
        var now = Reading.Now();
        var sb = new StringBuilder();
        var ci = CultureInfo.InvariantCulture;
        sb.AppendLine("phase           wall ms    cpu ms        MB   jit ms  jit methods");
        foreach (var p in Enum.GetValues<CompilePhase>())
            sb.AppendLine(string.Create(ci, $"{p,-14} {Ms(_ticks[(int)p]),9:F1} {TimeMs(_cpuTicks[(int)p]),9:F1} {Mb(_bytes[(int)p]),9:F2} {TimeMs(_jitTicks[(int)p]),8:F1} {_jitMethods[(int)p],12}"));
        sb.AppendLine(string.Create(ci, $"{"total",-14} {Ms(now.Wall - _started.Wall),9:F1} {TimeMs(now.Cpu - _started.Cpu),9:F1} {Mb(now.Bytes - _started.Bytes),9:F2} {TimeMs(now.Jit),8:F1} {now.Methods,12}"));
        sb.AppendLine("bind passes (inclusive wall ms and MB, inside Bind or Validate)");
        foreach (string name in _passOrder)
            sb.AppendLine(string.Create(ci, $"  {name,-48} {Ms(_passes[name].Ticks),8:F2} {Mb(_passes[name].Bytes),9:F2}"));
        return sb.ToString();
    }
}
