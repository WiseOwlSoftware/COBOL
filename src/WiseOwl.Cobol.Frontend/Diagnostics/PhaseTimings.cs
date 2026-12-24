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
    /// <summary>Lowering the bound tree to the emit tree every back end prints (kb/Work PB6855).</summary>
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

/// <summary>Per-phase and per-bind-pass wall time of one compilation (<c>cobol --timings</c>). Off by default:
/// <see cref="Span"/> then reads one thread-static field and returns an empty struct. A phase's time is EXCLUSIVE: a span opened
/// inside another suspends it, so no time is counted twice. The rows do NOT sum to the total: the total's wall time runs from
/// <see cref="Start"/> and also holds the work outside every phase, and its JIT figures count from process start. The per-pass
/// rows are INCLUSIVE and sit inside Bind or Validate.</summary>
public sealed class PhaseTimings
{
    [ThreadStatic] private static PhaseTimings? _current;

    private readonly long[] _ticks = new long[Enum.GetValues<CompilePhase>().Length];
    private readonly long[] _jitTicks = new long[Enum.GetValues<CompilePhase>().Length];
    private readonly long[] _jitMethods = new long[Enum.GetValues<CompilePhase>().Length];
    private readonly Dictionary<string, long> _passTicks = new(StringComparer.Ordinal);
    private readonly List<string> _passOrder = [];
    private readonly Stack<Frame> _open = new();
    private readonly long _started = Stopwatch.GetTimestamp();

    private struct Frame { public CompilePhase Phase; public long Since; public long JitSince; public long MethodsSince; }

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

    /// <summary>True while a recording is active on this thread.</summary>
    public static bool Active => _current is not null;

    /// <summary>Span <paramref name="phase"/> until the result is disposed. Free when no recording is active.</summary>
    public static Span Begin(CompilePhase phase)
    {
        if (_current is not { } t) return default;
        t.Open(phase);
        return new Span(t, phase, null);
    }

    /// <summary>Span the bind pass <paramref name="name"/> (inclusive; inside a phase span) until the result is disposed.</summary>
    public static Span BeginPass(string name) => _current is { } t ? new Span(t, default, name, Stopwatch.GetTimestamp()) : default;

    private void Open(CompilePhase phase)
    {
        long now = Stopwatch.GetTimestamp();
        if (_open.TryPeek(out var parent)) Charge(parent, now);
        _open.Push(new Frame { Phase = phase, Since = now, JitSince = JitTicks(), MethodsSince = JitInfo.GetCompiledMethodCount() });
    }

    private void Charge(Frame f, long now)
    {
        int i = (int)f.Phase;
        _ticks[i] += now - f.Since;
        _jitTicks[i] += JitTicks() - f.JitSince;
        _jitMethods[i] += JitInfo.GetCompiledMethodCount() - f.MethodsSince;
    }

    private static long JitTicks() => JitInfo.GetCompilationTime().Ticks;

    private void Close()
    {
        long now = Stopwatch.GetTimestamp();
        Charge(_open.Pop(), now);
        if (_open.TryPop(out var parent)) _open.Push(parent with { Since = now, JitSince = JitTicks(), MethodsSince = JitInfo.GetCompiledMethodCount() });
    }

    private void ClosePass(string name, long since)
    {
        long elapsed = Stopwatch.GetTimestamp() - since;
        if (_passTicks.TryGetValue(name, out long total)) _passTicks[name] = total + elapsed;
        else { _passTicks[name] = elapsed; _passOrder.Add(name); }
    }

    /// <summary>Wall time since <see cref="Start"/>.</summary>
    public TimeSpan Elapsed => Stopwatch.GetElapsedTime(_started);

    /// <summary>The names of the bind passes recorded, in first-run order.</summary>
    public IReadOnlyList<string> PassNames => _passOrder;

    /// <summary>The phases that recorded any time or any span.</summary>
    public IReadOnlyList<CompilePhase> RecordedPhases => [.. Enum.GetValues<CompilePhase>().Where(p => _ticks[(int)p] > 0 || _jitMethods[(int)p] > 0)];

    /// <summary>One open span; disposing it closes the span.</summary>
    public readonly struct Span : IDisposable
    {
        private readonly PhaseTimings? _t; private readonly CompilePhase _phase; private readonly string? _pass; private readonly long _since;
        internal Span(PhaseTimings t, CompilePhase phase, string? pass, long since = 0) { _t = t; _phase = phase; _pass = pass; _since = since; }
        /// <summary>Close the span.</summary>
        public void Dispose()
        {
            if (_t is null) return;
            if (_pass is null) _t.Close(); else _t.ClosePass(_pass, _since);
        }
    }

    /// <summary>The table <c>--timings</c> prints: one row per phase (exclusive wall ms, JIT ms and methods compiled during it), then one
    /// row per bind pass.</summary>
    public string Render()
    {
        double Ms(long ticks) => ticks * 1000.0 / Stopwatch.Frequency;
        double total = Ms(Stopwatch.GetTimestamp() - _started);
        var sb = new StringBuilder();
        var ci = CultureInfo.InvariantCulture;
        sb.AppendLine("phase           wall ms   jit ms  jit methods");
        foreach (var p in Enum.GetValues<CompilePhase>())
            sb.AppendLine(string.Create(ci, $"{p,-14} {Ms(_ticks[(int)p]),9:F1} {_jitTicks[(int)p] / (double)TimeSpan.TicksPerMillisecond,8:F1} {_jitMethods[(int)p],12}"));
        sb.AppendLine(string.Create(ci, $"{"total",-14} {total,9:F1} {JitInfo.GetCompilationTime().TotalMilliseconds,8:F1} {JitInfo.GetCompiledMethodCount(),12}"));
        sb.AppendLine("bind passes (inclusive wall ms, inside Bind or Validate)");
        foreach (string name in _passOrder)
            sb.AppendLine(string.Create(ci, $"  {name,-48} {Ms(_passTicks[name]),8:F2}"));
        return sb.ToString();
    }
}
