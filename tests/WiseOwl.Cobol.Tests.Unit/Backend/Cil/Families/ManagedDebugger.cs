// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Reflection.Metadata;
using System.Reflection.Metadata.Ecma335;
using System.Reflection.PortableExecutable;
using System.Runtime.InteropServices;
using ClrDebug;
using WiseOwl.Cobol.Tests.Shared;

namespace WiseOwl.Cobol.Tests.Unit.Backend.Cil.Families;

/// <summary>What a debugger saw at the one stop of a debug session: the method it stopped in, the IL offset of the frame, the fields of <c>this</c> it evaluated by name,
/// and how many times the breakpoint was hit before the program ended.</summary>
/// <param name="Method">The stopped frame's method, as <c>Type::Name</c>.</param>
/// <param name="IlOffset">The stopped frame's IL offset.</param>
/// <param name="BreakpointOffset">The IL offset the breakpoint was bound at: the line's first visible sequence point.</param>
/// <param name="Fields">Each field evaluated, by name, as the boxed CLI primitive the debuggee held.</param>
/// <param name="Hits">The breakpoint's hits over the run.</param>
internal sealed record DebugStop(string Method, int IlOffset, int BreakpointOffset, IReadOnlyDictionary<string, object> Fields, int Hits);

/// <summary>
/// ⛔ A REAL DEBUGGER ENGINE OVER A COMPILED PROGRAM (kb/Work PB7250): the CLR's own debugging API, ICorDebug, the engine Visual Studio, vsdbg and netcoredbg drive,
/// reached through <c>dbgshim</c> (the Microsoft.Diagnostics.DbgShim package's native library for the host's runtime identifier) and the ClrDebug wrappers, which marshal
/// the interfaces by source-generated COM and so run on Windows and Linux alike (kb/Work PB7250, "Decision: the debugger engine"). A session does what a person at a debugger does:
/// <list type="number">
/// <item>launches <c>dotnet program.dll</c> suspended, registers for the runtime's start-up, resumes it, and attaches when the runtime starts;</item>
/// <item>compiles the program's module unoptimized, as a debugger does for the user's code by default;</item>
/// <item>sets a breakpoint at a SOURCE LINE: the PDB's first visible sequence point on that line of the document (the method and IL offset a debugger's breakpoint
/// binding resolves a line to), bound when the program's module loads;</item>
/// <item>at the stop, evaluates fields of <c>this</c> BY NAME: the debuggee module's own metadata (IMetaDataImport, as a debugger's evaluator reads it) gives the field of
/// the frame's class so named, and the frame's object gives its value;</item>
/// <item>lets the program run to its end.</item>
/// </list>
/// Every event is continued; an exception on the callback thread is carried to the caller. The session holds one slot of the host's child budget and is bounded by one
/// harness unit (<see cref="ObservationBudget.UnitMs"/>), after which the debuggee is terminated and the session fails.
/// </summary>
internal static class ManagedDebugger
{
    /// <summary>Run <paramref name="dll"/> under the debugger, stop at the first visible sequence point on line <paramref name="line"/> of the source document whose file
    /// name is <paramref name="document"/>, evaluate <paramref name="fields"/> of <c>this</c> there, and run the program to its end.</summary>
    public static DebugStop RunToLine(string dll, string document, int line, IReadOnlyList<string> fields)
    {
        dll = Path.GetFullPath(dll);
        (int methodToken, int ilOffset) = Breakpoint(dll, document, line);
        using ChildSlotHold slot = ChildSlotPool.Host.Acquire($"debug {dll} (test host pid {Environment.ProcessId})");
        var shim = new DbgShim(NativeLibrary.Load(DbgShimPath()));
        CreateProcessForLaunchResult launch = shim.CreateProcessForLaunch($"\"{DotnetHost()}\" \"{dll}\"", true, IntPtr.Zero, Path.GetDirectoryName(dll));

        var session = new Session(dll, methodToken, ilOffset, fields);
        CorDebug? cordebug = null;
        CorDebugProcess? process = null;
        Exception? attachFailure = null;
        HRESULT startup = HRESULT.E_FAIL;
        using var attached = new ManualResetEventSlim();
        // ⛔ THE DEBUGGER ATTACHES INSIDE THE CALLBACK, as netcoredbg does: dbgshim lets the runtime go on starting when the callback returns, so a debugger that attached
        // after it could miss the module's load and the line, and the session's result would depend on how fast the test's thread woke. The delegate is kept alive until
        // the callback has run, on a thread of dbgshim's own.
        PSTARTUP_CALLBACK onStartup = (pCordb, _, hr) =>
        {
            startup = hr;
            try
            {
                if (pCordb == IntPtr.Zero) return;
                cordebug = new CorDebug(ClrDebug.Extensions.GetObjectForIUnknown<ICorDebug>(pCordb));
                cordebug.Initialize();
                cordebug.SetManagedHandler(session.Callbacks);
                process = cordebug.DebugActiveProcess(launch.ProcessId, false);
            }
            catch (Exception e)
            {
                attachFailure = e;
            }
            finally
            {
                attached.Set();
            }
        };
        IntPtr registration = shim.RegisterForRuntimeStartup(launch.ProcessId, onStartup, IntPtr.Zero);
        shim.ResumeProcess(launch.ResumeHandle);
        shim.CloseResumeHandle(launch.ResumeHandle);
        try
        {
            if (!attached.Wait(ObservationBudget.UnitMs))
                throw new TimeoutException($"{dll}: the runtime did not start within {ObservationBudget.UnitMs} ms");
            GC.KeepAlive(onStartup);
            if (attachFailure is not null) throw new InvalidOperationException($"{dll}: the debugger did not attach at the runtime's start-up", attachFailure);
            if (process is null) throw new InvalidOperationException($"{dll}: dbgshim reported the runtime's start-up with {startup} and no ICorDebug");
            bool ended = session.Ended.Wait(ObservationBudget.UnitMs);
            if (!ended) process.TryTerminate(1);
            if (session.Failure is { } failure) throw new InvalidOperationException($"{dll}: the debugger failed at an event", failure);
            if (!ended) throw new TimeoutException($"{dll}: the program did not end under the debugger within {ObservationBudget.UnitMs} ms (stop: {session.Stop?.ToString() ?? "none"})");
            return (session.Stop ?? throw new InvalidOperationException($"{dll}: the program ended and never reached line {line} of {document}")) with { Hits = session.Hits };
        }
        finally
        {
            cordebug?.TryTerminate();
            shim.TryUnregisterForRuntimeStartup(registration);
            if (!session.Ended.IsSet) KillIfRunning(launch.ProcessId);
        }
    }

    /// <summary>End the debuggee a failed session left running (its exit was never reported, so its id is still its own).</summary>
    private static void KillIfRunning(int processId)
    {
        try
        {
            using var debuggee = System.Diagnostics.Process.GetProcessById(processId);
            if (!debuggee.HasExited) debuggee.Kill();
        }
        catch (ArgumentException)
        {
            // no process of that id: it has ended and been reaped
        }
    }

    /// <summary>The method and IL offset of the first visible sequence point on <paramref name="line"/> of <paramref name="document"/>: exactly one method's code is on it.</summary>
    private static (int MethodToken, int IlOffset) Breakpoint(string dll, string document, int line)
    {
        using var pe = new PEReader(new MemoryStream(File.ReadAllBytes(dll)));
        using var provider = MetadataReaderProvider.FromPortablePdbStream(new MemoryStream(File.ReadAllBytes(Path.ChangeExtension(dll, ".pdb"))));
        MetadataReader pdb = provider.GetMetadataReader();
        var found = new List<(int, int)>();
        foreach (MethodDebugInformationHandle handle in pdb.MethodDebugInformation)
        {
            foreach (SequencePoint point in pdb.GetMethodDebugInformation(handle).GetSequencePoints())
            {
                if (point.IsHidden || point.StartLine != line) continue;
                if (!string.Equals(Path.GetFileName(pdb.GetString(pdb.GetDocument(point.Document).Name)), document, StringComparison.OrdinalIgnoreCase)) continue;
                found.Add((MetadataTokens.GetToken(handle.ToDefinitionHandle()), point.Offset));
                break;
            }
        }
        return found.Count == 1 ? found[0]
            : throw new InvalidOperationException($"{dll}: {found.Count} methods have code on line {line} of {document}; a breakpoint there binds to exactly one");
    }

    /// <summary>The <c>dbgshim</c> native library the Microsoft.Diagnostics.DbgShim package deploys for the host's runtime identifier.</summary>
    private static string DbgShimPath()
    {
        string file = OperatingSystem.IsWindows() ? "dbgshim.dll" : OperatingSystem.IsMacOS() ? "libdbgshim.dylib" : "libdbgshim.so";
        string path = Path.Combine(AppContext.BaseDirectory, "runtimes", RuntimeInformation.RuntimeIdentifier, "native", file);
        return File.Exists(path) ? path : throw new FileNotFoundException($"no dbgshim for the runtime identifier {RuntimeInformation.RuntimeIdentifier} beside the tests", path);
    }

    /// <summary>The <c>dotnet</c> host that runs a program: the one the test run was started by (<c>DOTNET_HOST_PATH</c>), else the first on <c>PATH</c>.</summary>
    private static string DotnetHost()
    {
        if (Environment.GetEnvironmentVariable("DOTNET_HOST_PATH") is { Length: > 0 } host && File.Exists(host)) return host;
        string name = OperatingSystem.IsWindows() ? "dotnet.exe" : "dotnet";
        foreach (string directory in (Environment.GetEnvironmentVariable("PATH") ?? "").Split(Path.PathSeparator, StringSplitOptions.RemoveEmptyEntries))
            if (File.Exists(Path.Combine(directory, name))) return Path.Combine(directory, name);
        throw new FileNotFoundException("no dotnet host on PATH and no DOTNET_HOST_PATH", name);
    }

    /// <summary>One debug session's state, written by the debugger's callback thread and read by the caller once <see cref="Ended"/> is set.</summary>
    private sealed class Session
    {
        private readonly string _dll;
        private readonly int _methodToken;
        private readonly int _ilOffset;
        private readonly IReadOnlyList<string> _fields;

        public Session(string dll, int methodToken, int ilOffset, IReadOnlyList<string> fields)
        {
            _dll = dll;
            _methodToken = methodToken;
            _ilOffset = ilOffset;
            _fields = fields;
            Callbacks.OnLoadModule += (_, e) => Guard(() => OnLoadModule(e.Module));
            Callbacks.OnBreakpoint += (_, e) => Guard(() => OnBreakpoint(e.Thread));
            Callbacks.OnBreakpointSetError += (_, _) => Guard(() => throw new InvalidOperationException($"{_dll}: the breakpoint at IL offset {_ilOffset} did not bind"));
            Callbacks.OnExitProcess += (_, _) => Ended.Set();
            // every event is continued here, once, after its handler ran; a process that has ended takes no Continue
            Callbacks.OnAnyEvent += (_, e) =>
            {
                e.Continue = false;
                if (e.Kind != CorDebugManagedCallbackKind.ExitProcess) e.Controller.TryContinue(false);
            };
        }

        public CorDebugManagedCallback Callbacks { get; } = new();

        public ManualResetEventSlim Ended { get; } = new();

        public DebugStop? Stop { get; private set; }

        public int Hits { get; private set; }

        public Exception? Failure { get; private set; }

        private void Guard(Action handler)
        {
            try { handler(); }
            catch (Exception e) when (Failure is null) { Failure = e; }
        }

        private void OnLoadModule(CorDebugModule module)
        {
            if (!string.Equals(Path.GetFullPath(module.Name), _dll, StringComparison.OrdinalIgnoreCase)) return;
            // as Visual Studio ("Suppress JIT optimization on module load", on by default) and netcoredbg do for the user's code: the program's methods are
            // compiled unoptimized, so every sequence point has native code a breakpoint binds to (optimized, the JIT keeps only some, and a line breakpoint
            // fails to bind with BreakpointSetError whichever compiler wrote the IL)
            module.JITCompilerFlags = CorDebugJITCompilerFlags.CORDEBUG_JIT_DISABLE_OPTIMIZATION;
            module.GetFunctionFromToken((mdMethodDef)_methodToken).ILCode.CreateBreakpoint(_ilOffset).Activate(true);
        }

        private void OnBreakpoint(CorDebugThread thread)
        {
            Hits++;
            if (Stop is not null) return;
            var frame = (CorDebugILFrame)thread.ActiveFrame;
            CorDebugFunction function = frame.Function;
            var self = (CorDebugObjectValue)((CorDebugReferenceValue)frame.GetArgument(0)).Dereference();
            CorDebugClass type = self.Class;
            MetaDataImport metadata = type.Module.GetMetaDataInterface<MetaDataImport>();
            var values = new Dictionary<string, object>(StringComparer.Ordinal);
            foreach (string name in _fields)
                values.Add(name, Primitive(self.GetFieldValue(type.Raw, metadata.FindField(type.Token, name, IntPtr.Zero, 0))));
            string typeName = metadata.GetTypeDefProps(type.Token).szTypeDef;
            string methodName = metadata.GetMethodProps(function.Token).szMethod;
            Stop = new DebugStop($"{typeName}::{methodName}", frame.IP.pnOffset, _ilOffset, values, 0);
        }

        /// <summary>The value of a CLI primitive the debuggee holds, read from its bytes as its element type states.</summary>
        private static object Primitive(CorDebugValue value)
        {
            if (value is not CorDebugGenericValue generic) throw new InvalidOperationException($"a field of element type {value.Type} is no primitive value");
            byte[] bytes = new byte[generic.Size];
            GCHandle pin = GCHandle.Alloc(bytes, GCHandleType.Pinned);
            try { generic.GetValue(pin.AddrOfPinnedObject()); }
            finally { pin.Free(); }
            return value.Type switch
            {
                CorElementType.Boolean => bytes[0] != 0,
                CorElementType.I1 => (sbyte)bytes[0],
                CorElementType.U1 => bytes[0],
                CorElementType.I2 => BitConverter.ToInt16(bytes),
                CorElementType.U2 => BitConverter.ToUInt16(bytes),
                CorElementType.Char => BitConverter.ToChar(bytes),
                CorElementType.I4 => BitConverter.ToInt32(bytes),
                CorElementType.U4 => BitConverter.ToUInt32(bytes),
                CorElementType.I8 => BitConverter.ToInt64(bytes),
                CorElementType.U8 => BitConverter.ToUInt64(bytes),
                CorElementType.R4 => BitConverter.ToSingle(bytes),
                CorElementType.R8 => BitConverter.ToDouble(bytes),
                _ => throw new InvalidOperationException($"a field of element type {value.Type} is no primitive value"),
            };
        }
    }
}
