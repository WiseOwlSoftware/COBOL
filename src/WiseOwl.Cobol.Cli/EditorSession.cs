// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.ComponentModel;
using System.Diagnostics;
using System.Text;

namespace WiseOwl.Cobol.Cli;

/// <summary>The runs of an editor's command for <see cref="VsCodeCommand"/>: where the user reads what is asked and what went wrong, and
/// how long a run may take.</summary>
internal sealed class EditorSession(TextWriter output, TextWriter error, TimeSpan limit)
{
    /// <summary>How long the rest of the output may take once the command has ended. A helper it leaves running can hold the pipes open for good.</summary>
    private static readonly TimeSpan Rest = TimeSpan.FromSeconds(5);

    internal TextWriter Output => output;

    internal TextWriter Error => error;

    /// <summary>What <paramref name="command"/>, the full path of a program, prints; null, with its complaint on <see cref="Error"/>, when it
    /// does not start, fails or does not end. It gets no input: a question it asks finds the end of the input, where it would
    /// otherwise wait for an answer to words nobody sees.</summary>
    internal string? Run(string command, params string[] arguments)
    {
        output.WriteLine($"Asking {command} ({arguments[0]}).");
        output.Flush();
        try
        {
            StringBuilder printed = new(), complaint = new();
            using var process = new Process { StartInfo = Call(command, arguments) };
            process.Start();
            process.StandardInput.Close();
            Thread[] readers = [Reader(process.StandardOutput, printed), Reader(process.StandardError, complaint)];
            if (!process.WaitForExit(limit))
            {
                process.Kill(entireProcessTree: true);
                process.WaitForExit(Rest);
                error.WriteLine($"cobol: {command} {arguments[0]} did not end within {limit.TotalMinutes:0.##} minutes and was stopped.");
                return null;
            }
            foreach (Thread reader in readers) reader.Join(Rest);
            if (process.ExitCode == 0) return Text(printed);
            error.WriteLine($"cobol: {command} {arguments[0]} ended with status {process.ExitCode}: {(Text(complaint) + Text(printed)).Trim()}");
        }
        catch (Win32Exception refused)
        {
            error.WriteLine($"cobol: {command} did not start: {refused.Message}");
        }
        return null;

        // A thread of its own for each stream: what the command printed is there when it has ended, however busy the thread pool is.
        // An answer that came late would read as an editor without extensions.
        static Thread Reader(StreamReader stream, StringBuilder text)
        {
            var reader = new Thread(() =>
            {
                char[] part = new char[1024];
                for (int read; (read = stream.Read(part)) > 0;)
                    lock (text) text.Append(part, 0, read);
            })
            { IsBackground = true };
            reader.Start();
            return reader;
        }

        static string Text(StringBuilder text)
        {
            lock (text) return text.ToString();
        }
    }

    /// <summary>The start of <paramref name="command"/> that hands it each of <paramref name="arguments"/> as it is. A .cmd file is run by cmd.exe,
    /// which reads the line by rules of its own: outside quotation marks <c>&amp;</c> ends a command, and <c>%NAME%</c> is replaced inside
    /// them too. So every part stands in quotation marks, which no path of Windows holds, and after each <c>%</c> comes
    /// <c>%cd:~,%</c>, which cmd.exe replaces by nothing, so that no name follows the <c>%</c>.</summary>
    private static ProcessStartInfo Call(string command, string[] arguments)
    {
        var start = new ProcessStartInfo { RedirectStandardInput = true, RedirectStandardOutput = true, RedirectStandardError = true };
        if (OperatingSystem.IsWindows() && Path.GetExtension(command).ToUpperInvariant() is ".CMD" or ".BAT")
        {
            string[] parts = [command, .. arguments];
            if (Array.Find(parts, p => p.AsSpan().ContainsAny("\"\r\n")) is { } part) throw new ArgumentException($"cmd.exe cannot be given {part}", nameof(arguments));
            start.FileName = Path.Combine(Environment.SystemDirectory, "cmd.exe");
            start.Arguments = $"/d /e:on /v:off /s /c \"{string.Join(' ', parts.Select(p => $"\"{p.Replace("%", "%%cd:~,%", StringComparison.Ordinal)}\""))}\"";
        }
        else
        {
            start.FileName = command;
            foreach (string argument in arguments) start.ArgumentList.Add(argument);
        }
        return start;
    }
}
