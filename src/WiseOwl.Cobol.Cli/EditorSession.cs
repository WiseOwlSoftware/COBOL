// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.ComponentModel;
using System.Diagnostics;

namespace WiseOwl.Cobol.Cli;

/// <summary>The runs of an editor's command for <see cref="VsCodeCommand"/>: where the user reads what is asked and what went wrong, and
/// how long a run may take.</summary>
internal sealed class EditorSession(TextWriter output, TextWriter error, TimeSpan limit)
{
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
            using var process = Process.Start(Call(command, arguments))!;
            process.StandardInput.Close();
            var printed = process.StandardOutput.ReadToEndAsync();
            var complaint = process.StandardError.ReadToEndAsync();
            if (!Task.WaitAll([printed, complaint, process.WaitForExitAsync()], limit))
            {
                process.Kill(entireProcessTree: true);
                error.WriteLine($"cobol: {command} {arguments[0]} did not end within {limit.TotalMinutes:0.##} minutes and was stopped.");
                return null;
            }
            if (process.ExitCode == 0) return printed.Result;
            error.WriteLine($"cobol: {command} {arguments[0]} ended with status {process.ExitCode}: {(complaint.Result + printed.Result).Trim()}");
        }
        catch (Win32Exception refused)
        {
            error.WriteLine($"cobol: {command} did not start: {refused.Message}");
        }
        return null;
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
