// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.ComponentModel;
using System.Diagnostics;
using System.Runtime.InteropServices;
using System.Runtime.Versioning;
using System.Text;
using Microsoft.Win32.SafeHandles;
using WiseOwl.Cobol.Runtime.Screens;
using WiseOwl.Cobol.Tests.Shared;

namespace WiseOwl.Cobol.Tests.Unit.Screens;

/// <summary>
/// A process in a Windows pseudoconsole (<c>CreatePseudoConsole</c>): the harness of the real-terminal tests
/// (docs/rearchitecture/DESIGN-screen-facility.md section 6.4). The process has a console of the size given; what the test
/// sends is its keyboard; what the console host writes for the console's screen is read by an <see cref="Ecma48Screen"/>. The
/// host writes its own rendering of the screen and not the bytes the process wrote, so a test compares the interpreted screen.
/// Every wait has a limit, and disposing ends the process.
/// </summary>
[SupportedOSPlatform("windows")]
internal sealed class PseudoConsole : IDisposable
{
    private readonly Lock _gate = new();
    private readonly Ecma48Screen _screen;
    private readonly StringBuilder _received = new();
    private readonly nint _console;
    private readonly nint _process;
    private readonly FileStream _keyboard;
    private readonly FileStream _output;
    private readonly Thread _reader;

    /// <summary>Start <paramref name="commandLine"/> in a pseudoconsole of <paramref name="size"/>.</summary>
    public PseudoConsole(string commandLine, TerminalSize size, Func<int, int> cellsOf)
    {
        _screen = new Ecma48Screen(size, cellsOf);
        var attributesOfPipe = new SecurityAttributes { Length = Marshal.SizeOf<SecurityAttributes>(), InheritHandle = 0 };
        Check(CreatePipe(out nint keyboardRead, out nint keyboardWrite, ref attributesOfPipe, 0));
        Check(CreatePipe(out nint outputRead, out nint outputWrite, ref attributesOfPipe, 0));
        int result = CreatePseudoConsole(new Coord((short)size.Columns, (short)size.Lines), keyboardRead, outputWrite, 0, out _console);
        if (result != 0) throw new Win32Exception(result);
        CloseHandle(keyboardRead);
        CloseHandle(outputWrite);
        _keyboard = new FileStream(new SafeFileHandle(keyboardWrite, ownsHandle: true), FileAccess.Write, 1, isAsync: false);
        _output = new FileStream(new SafeFileHandle(outputRead, ownsHandle: true), FileAccess.Read, 1, isAsync: false);

        nint size1 = 0;
        InitializeProcThreadAttributeList(0, 1, 0, ref size1);
        nint attributes = Marshal.AllocHGlobal(size1);
        try
        {
            Check(InitializeProcThreadAttributeList(attributes, 1, 0, ref size1));
            Check(UpdateProcThreadAttribute(attributes, 0, PseudoConsoleAttribute, _console, nint.Size, 0, 0));
            var startup = new StartupInfoEx { AttributeList = attributes };
            startup.StartupInfo.Size = Marshal.SizeOf<StartupInfoEx>();
            // Standard handles are named, and none is given: the process takes the pseudoconsole's. Without the flag a parent whose
            // own standard handles are pipes (a test host) hands them to the process in place of the console.
            startup.StartupInfo.Flags = UseStandardHandles;
            Check(CreateProcessW(null, new StringBuilder(commandLine), 0, 0, false, ExtendedStartupInfoPresent, 0, null, ref startup,
                out ProcessInformation process));
            CloseHandle(process.Thread);
            _process = process.Process;
            DeleteProcThreadAttributeList(attributes);
        }
        finally
        {
            Marshal.FreeHGlobal(attributes);
        }
        _reader = new Thread(Read) { IsBackground = true, Name = "pseudoconsole output" };
        _reader.Start();
    }

    /// <summary>Everything the console host wrote, for a failure's message.</summary>
    public string Received
    {
        get { lock (_gate) return _received.ToString(); }
    }

    /// <summary>Look at the interpreted screen.</summary>
    public T Look<T>(Func<Ecma48Screen, T> read)
    {
        lock (_gate) return read(_screen);
    }

    /// <summary>Type on the console's keyboard.</summary>
    public void Send(string keys)
    {
        _keyboard.Write(Encoding.UTF8.GetBytes(keys));
        _keyboard.Flush();
    }

    /// <summary>Resize the console's window.</summary>
    public void Resize(TerminalSize size)
    {
        lock (_gate) _screen.Resize(size);
        int result = ResizePseudoConsole(_console, new Coord((short)size.Columns, (short)size.Lines));
        if (result != 0) throw new Win32Exception(result);
    }

    /// <summary>Wait until the interpreted screen satisfies <paramref name="condition"/>; false when <paramref name="limit"/> passes first.</summary>
    public bool WaitFor(Func<Ecma48Screen, bool> condition, TimeSpan limit)
    {
        var watch = Stopwatch.StartNew();
        while (true)
        {
            if (Look(condition)) return true;
            if (watch.Elapsed > limit) return false;
            Thread.Sleep(25);
        }
    }

    /// <summary>Wait for the process to end: its exit code, or null when <paramref name="limit"/> passes first.</summary>
    public uint? WaitForExit(TimeSpan limit)
    {
        if (WaitForSingleObject(_process, (uint)limit.TotalMilliseconds) != 0) return null;
        Check(GetExitCodeProcess(_process, out uint code));
        return code;
    }

    private void Read()
    {
        byte[] bytes = new byte[4096];
        char[] chars = new char[4096];
        Decoder decoder = Encoding.UTF8.GetDecoder();
        try
        {
            int read;
            while ((read = _output.Read(bytes, 0, bytes.Length)) > 0)
            {
                int count = decoder.GetChars(bytes, 0, read, chars, 0);
                lock (_gate)
                {
                    _received.Append(chars, 0, count);
                    _screen.Write(chars.AsSpan(0, count));
                }
            }
        }
        catch (Exception e) when (e is IOException or ObjectDisposedException)
        {
            // The pseudoconsole closed its end: there is no more output.
        }
    }

    public void Dispose()
    {
        if (WaitForSingleObject(_process, 0) != 0) TerminateProcess(_process, 1);
        ClosePseudoConsole(_console);   // the reader thread drains the output while the host closes
        _reader.Join(TimeSpan.FromSeconds(5));
        _keyboard.Dispose();
        _output.Dispose();
        CloseHandle(_process);
    }

    private static void Check(bool succeeded)
    {
        if (!succeeded) throw new Win32Exception(Marshal.GetLastWin32Error());
    }

    private const uint ExtendedStartupInfoPresent = 0x00080000;
    private const int UseStandardHandles = 0x00000100;
    private static readonly nint PseudoConsoleAttribute = 0x00020016;

    [StructLayout(LayoutKind.Sequential)]
    private struct Coord(short x, short y)
    {
        public short X = x;
        public short Y = y;
    }

    [StructLayout(LayoutKind.Sequential)]
    private struct SecurityAttributes
    {
        public int Length;
        public nint SecurityDescriptor;
        public int InheritHandle;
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
    private static extern bool CreatePipe(out nint read, out nint write, ref SecurityAttributes attributes, int size);

    [DllImport("kernel32.dll")]
    private static extern int CreatePseudoConsole(Coord size, nint input, nint output, uint flags, out nint console);

    [DllImport("kernel32.dll")]
    private static extern int ResizePseudoConsole(nint console, Coord size);

    [DllImport("kernel32.dll")]
    private static extern void ClosePseudoConsole(nint console);

    [DllImport("kernel32.dll", SetLastError = true)]
    [return: MarshalAs(UnmanagedType.Bool)]
    private static extern bool InitializeProcThreadAttributeList(nint list, int count, int flags, ref nint size);

    [DllImport("kernel32.dll", SetLastError = true)]
    [return: MarshalAs(UnmanagedType.Bool)]
    private static extern bool UpdateProcThreadAttribute(nint list, uint flags, nint attribute, nint value, nint size, nint previous, nint returnSize);

    [DllImport("kernel32.dll")]
    private static extern void DeleteProcThreadAttributeList(nint list);

    [DllImport("kernel32.dll", SetLastError = true, CharSet = CharSet.Unicode)]
    [return: MarshalAs(UnmanagedType.Bool)]
    private static extern bool CreateProcessW(string? application, StringBuilder commandLine, nint processAttributes, nint threadAttributes,
        [MarshalAs(UnmanagedType.Bool)] bool inheritHandles, uint flags, nint environment, string? directory, ref StartupInfoEx startup,
        out ProcessInformation process);

    [DllImport("kernel32.dll", SetLastError = true)]
    private static extern uint WaitForSingleObject(nint handle, uint milliseconds);

    [DllImport("kernel32.dll", SetLastError = true)]
    [return: MarshalAs(UnmanagedType.Bool)]
    private static extern bool GetExitCodeProcess(nint process, out uint code);

    [DllImport("kernel32.dll", SetLastError = true)]
    [return: MarshalAs(UnmanagedType.Bool)]
    private static extern bool TerminateProcess(nint process, uint code);

    [DllImport("kernel32.dll", SetLastError = true)]
    [return: MarshalAs(UnmanagedType.Bool)]
    private static extern bool CloseHandle(nint handle);
}
