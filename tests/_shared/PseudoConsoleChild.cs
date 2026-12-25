// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.ComponentModel;
using System.Runtime.InteropServices;
using System.Runtime.Versioning;
using System.Text;
using Microsoft.Win32.SafeHandles;

namespace WiseOwl.Cobol.Tests.Shared;

/// <summary>
/// A child process on a Windows pseudoconsole (ConPTY, <c>CreatePseudoConsole</c>) that the test owns, alive while the test
/// acts on it: the test types on its keyboard (<see cref="Send"/>), resizes its window (<see cref="Resize"/>) and is handed
/// what the console host writes for the console's screen as it comes. The child's standard handles are real console handles,
/// the developer's own terminal is never touched, and no window opens.
/// </summary>
/// <remarks>
/// <para>The host writes its own rendering of the console's screen as a VT stream in UTF-8, not the bytes the child wrote, and
/// it renders asynchronously: what the child wrote last is in the stream only after <see cref="Close"/>, which lets the host
/// finish and ends the stream.</para>
/// <para>The child is the root of a tree of its own, as every child a test starts is: only <c>CreateProcessW</c> gives it
/// the pseudoconsole, so it is started suspended and made a tree by <see cref="ChildTree.Adopt"/> before it runs. Disposing
/// kills what is left of the tree.</para>
/// </remarks>
[SupportedOSPlatform("windows")]
internal sealed class PseudoConsoleChild : IDisposable
{
    private const uint ProcThreadAttributePseudoconsole = 0x00020016;
    private const uint ExtendedStartupInfoPresent = 0x00080000;
    private const uint CreateSuspended = 0x00000004;
    private const uint ResumeFailed = 0xFFFF_FFFF;
    private const int StartfUseStdHandles = 0x00000100;

    private readonly FileStream _keyboard;
    private readonly FileStream _output;
    private readonly Thread _reader;
    private readonly nint _process;
    private nint _console;

    /// <summary>Start <paramref name="commandLine"/> (a full Windows command line) on a new pseudoconsole of
    /// <paramref name="columns"/> by <paramref name="lines"/>. <paramref name="received"/> is handed each block of the host's
    /// stream, on the one thread that reads it.</summary>
    public PseudoConsoleChild(string commandLine, string? workingDirectory, int columns, int lines, Action<ReadOnlySpan<byte>> received)
    {
        if (!CreatePipe(out SafeFileHandle keyboardRead, out SafeFileHandle keyboardWrite, 0, 0)) throw new Win32Exception();
        if (!CreatePipe(out SafeFileHandle outputRead, out SafeFileHandle outputWrite, 0, 0))
        {
            keyboardRead.Dispose();
            keyboardWrite.Dispose();
            throw new Win32Exception();
        }
        int result = CreatePseudoConsole(new Coord((short)columns, (short)lines), keyboardRead, outputWrite, 0, out _console);
        // The pseudoconsole holds its own duplicates of its ends of the pipes.
        keyboardRead.Dispose();
        outputWrite.Dispose();
        _keyboard = new FileStream(keyboardWrite, FileAccess.Write, 1, isAsync: false);
        _output = new FileStream(outputRead, FileAccess.Read, 1, isAsync: false);
        if (result != 0)
        {
            _keyboard.Dispose();
            _output.Dispose();
            throw new Win32Exception(result, "CreatePseudoConsole failed (HRESULT 0x" + result.ToString("X8") + ")");
        }

        nint attributes = 0;
        var process = default(ProcessInformation);
        try
        {
            nint size = 0;
            InitializeProcThreadAttributeList(0, 1, 0, ref size);   // the sizing call: it fails by design
            attributes = Marshal.AllocHGlobal(size);
            if (!InitializeProcThreadAttributeList(attributes, 1, 0, ref size)) throw new Win32Exception();
            if (!UpdateProcThreadAttribute(attributes, 0, (nint)ProcThreadAttributePseudoconsole, _console, nint.Size, 0, 0))
                throw new Win32Exception();
            var startup = new StartupInfoEx { AttributeList = attributes };
            startup.StartupInfo.Size = Marshal.SizeOf<StartupInfoEx>();
            // Standard handles are named, and none is given: the child takes the pseudoconsole's. Without the flag a parent
            // whose own standard handles are pipes (a test host) hands them to the child in place of the console.
            startup.StartupInfo.Flags = StartfUseStdHandles;
            if (!CreateProcessW(null, new StringBuilder(commandLine), 0, 0, false, ExtendedStartupInfoPresent | CreateSuspended, 0,
                    workingDirectory, ref startup, out process))
                throw new Win32Exception();
            _process = process.Process;
            try
            {
                nint thread = process.Thread;
                Tree = ChildTree.Adopt(process.ProcessId, () =>
                {
                    if (ResumeThread(thread) == ResumeFailed) throw new Win32Exception();
                });
            }
            catch
            {
                TerminateProcess(process.Process, 1);
                throw;
            }
        }
        catch
        {
            if (process.Process != 0) CloseHandle(process.Process);
            ClosePseudoConsole(_console);
            _keyboard.Dispose();
            _output.Dispose();
            throw;
        }
        finally
        {
            if (process.Thread != 0) CloseHandle(process.Thread);
            if (attributes != 0)
            {
                DeleteProcThreadAttributeList(attributes);
                Marshal.FreeHGlobal(attributes);
            }
        }

        // The console's output is drained on a thread of its own from the first byte: a full pipe would stall the child, and
        // closing the pseudoconsole waits for the pipe to be read to its end.
        _reader = new Thread(() =>
        {
            byte[] block = new byte[4096];
            try
            {
                int read;
                while ((read = _output.Read(block, 0, block.Length)) > 0) received(block.AsSpan(0, read));
            }
            catch (Exception e) when (e is IOException or ObjectDisposedException)
            {
                // The pseudoconsole closed its end, or the child was disposed under the read: there is no more output.
            }
        })
        { IsBackground = true, Name = "pseudoconsole output" };
        _reader.Start();
    }

    /// <summary>The child's tree: its wait, its kill and its end are the whole tree's.</summary>
    public ChildTree Tree { get; }

    /// <summary>The exit code of the tree's root, which has ended.</summary>
    public int ExitCode
    {
        get
        {
            if (!GetExitCodeProcess(_process, out uint code)) throw new Win32Exception();
            return (int)code;
        }
    }

    /// <summary>Type on the console's keyboard: text in UTF-8, and the control sequences of keys.</summary>
    public void Send(ReadOnlySpan<byte> keys)
    {
        _keyboard.Write(keys);
        _keyboard.Flush();
    }

    /// <summary>Resize the console's window.</summary>
    public void Resize(int columns, int lines)
    {
        int result = ResizePseudoConsole(_console, new Coord((short)columns, (short)lines));
        if (result != 0) throw new Win32Exception(result);
    }

    /// <summary>Close the console: the host writes what it has not rendered yet and its stream ends. True when the stream
    /// was read to its end within <paramref name="milliseconds"/>. A child still on the console is ended by its closing.</summary>
    public bool Close(int milliseconds)
    {
        if (_console != 0)
        {
            ClosePseudoConsole(_console);
            _console = 0;
        }
        return _reader.Join(milliseconds);
    }

    /// <inheritdoc/>
    public void Dispose()
    {
        using (SurvivingTree survivors = Tree.Kill(ProcessObserver.KillWaitMs))
        {
            if (!survivors.IsEmpty) HarnessLog.Record($"PSEUDOCONSOLE  its tree was killed and {survivors} still ran {ProcessObserver.KillWaitMs} ms later");
        }
        Close(ProcessObserver.KillWaitMs);
        _keyboard.Dispose();
        _output.Dispose();
        CloseHandle(_process);
        Tree.Dispose();
    }

    [StructLayout(LayoutKind.Sequential)]
    private struct Coord(short x, short y)
    {
        public short X = x;
        public short Y = y;
    }

    [StructLayout(LayoutKind.Sequential)]
    private struct StartupInfo
    {
        public int Size;
        public nint Reserved, Desktop, Title;
        public int X, Y, XSize, YSize, XCountChars, YCountChars, FillAttribute, Flags;
        public short ShowWindow, Reserved2Size;
        public nint Reserved2, StdInput, StdOutput, StdError;
    }

    [StructLayout(LayoutKind.Sequential)]
    private struct StartupInfoEx
    {
        public StartupInfo StartupInfo;
        public nint AttributeList;
    }

    [StructLayout(LayoutKind.Sequential)]
    private struct ProcessInformation
    {
        public nint Process, Thread;
        public int ProcessId, ThreadId;
    }

    [DllImport("kernel32.dll", SetLastError = true)]
    [return: MarshalAs(UnmanagedType.Bool)]
    private static extern bool CreatePipe(out SafeFileHandle read, out SafeFileHandle write, nint attributes, uint size);

    [DllImport("kernel32.dll")]
    private static extern int CreatePseudoConsole(Coord size, SafeFileHandle input, SafeFileHandle output, uint flags, out nint console);

    [DllImport("kernel32.dll")]
    private static extern int ResizePseudoConsole(nint console, Coord size);

    [DllImport("kernel32.dll")]
    private static extern void ClosePseudoConsole(nint console);

    [DllImport("kernel32.dll", SetLastError = true)]
    [return: MarshalAs(UnmanagedType.Bool)]
    private static extern bool InitializeProcThreadAttributeList(nint list, int count, int flags, ref nint size);

    [DllImport("kernel32.dll", SetLastError = true)]
    [return: MarshalAs(UnmanagedType.Bool)]
    private static extern bool UpdateProcThreadAttribute(nint list, uint flags, nint attribute, nint value, nint size, nint previous, nint returned);

    [DllImport("kernel32.dll")]
    private static extern void DeleteProcThreadAttributeList(nint list);

    [DllImport("kernel32.dll", SetLastError = true, CharSet = CharSet.Unicode)]
    [return: MarshalAs(UnmanagedType.Bool)]
    private static extern bool CreateProcessW(string? application, StringBuilder commandLine, nint processAttributes, nint threadAttributes,
        [MarshalAs(UnmanagedType.Bool)] bool inheritHandles, uint flags, nint environment, string? currentDirectory, ref StartupInfoEx startup,
        out ProcessInformation process);

    [DllImport("kernel32.dll", SetLastError = true)]
    private static extern uint ResumeThread(nint thread);

    [DllImport("kernel32.dll", SetLastError = true)]
    [return: MarshalAs(UnmanagedType.Bool)]
    private static extern bool GetExitCodeProcess(nint process, out uint exitCode);

    [DllImport("kernel32.dll", SetLastError = true)]
    [return: MarshalAs(UnmanagedType.Bool)]
    private static extern bool TerminateProcess(nint process, uint exitCode);

    [DllImport("kernel32.dll", SetLastError = true)]
    [return: MarshalAs(UnmanagedType.Bool)]
    private static extern bool CloseHandle(nint handle);
}
