// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.CommandLine;
using System.Text;
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Frontend.Diagnostics;

namespace WiseOwl.Cobol.Cli;

/// <summary>
/// The one place a diagnostic meets its reference page: <c>cobol --explain CODE</c>
/// prints the page, and every diagnostic line the command prints carries the page's address.
/// <para>The pages are embedded. Each page of the diagnostics reference (one Markdown file per code, <c>cobolNNNN.md</c>,
/// written by <c>scripts/docs/ref_diagnostics.py</c> from the descriptors and filled by writers) is a resource of this assembly,
/// so <c>--explain</c> prints the page of the build that reported the code: no install path to probe, no network, and no second
/// copy of the text to drift from the published one. A page set that misses a code is caught by <c>DiagnosticHelpTests</c>.</para>
/// <para>The address is presentation. It is appended to the printed line (<see cref="Annotate"/>), never stored in the
/// <see cref="Diagnostic"/> record, so the listing, the record's tests and every other reader of a diagnostic see its code and
/// message alone.</para>
/// </summary>
internal static partial class DiagnosticHelp
{
    /// <summary>The verb that prints a diagnostic's reference page, chosen by the first word (<see cref="Program.Parse"/>).</summary>
    internal const string ExplainName = "--explain";

    /// <summary>The one base of every diagnostic page's address: the preview documentation's diagnostics reference.</summary>
    internal const string BaseUrl = "https://www.wiseowlsoftware.com/cobol/docs/next/reference/diagnostics/";

    /// <summary>The exit status of <c>--explain</c> given no code, or a code with no page: POSIX sysexits EX_USAGE.</summary>
    internal const int UsageExitCode = 64;

    private const string ResourcePrefix = "WiseOwl.Cobol.Cli.DiagnosticPages.";

    private static readonly Lazy<IReadOnlyDictionary<string, string>> Resources = new(() =>
        typeof(DiagnosticHelp).Assembly.GetManifestResourceNames()
            .Where(n => n.StartsWith(ResourcePrefix, StringComparison.Ordinal) && n.EndsWith(".md", StringComparison.Ordinal))
            .Select(n => (Code: n[ResourcePrefix.Length..^".md".Length].ToUpperInvariant(), Name: n))
            .Where(r => PageCode().IsMatch(r.Code))
            .ToDictionary(r => r.Code, r => r.Name, StringComparer.Ordinal));

    /// <summary>Every code that has a page.</summary>
    internal static IEnumerable<string> Codes => Resources.Value.Keys;

    /// <summary>Whether <paramref name="code"/> has a page (a back end's own code has none, and a fault of the host has no code).</summary>
    internal static bool HasPage(string code) => Resources.Value.ContainsKey(code);

    /// <summary>The address of <paramref name="code"/>'s page (<c>COBOL1639</c> → <c>…/diagnostics/cobol1639/</c>).</summary>
    internal static string UrlOf(string code) => BaseUrl + code.ToLowerInvariant() + "/";

    /// <summary>The code a user wrote, as the pages name it: case ignored, and a bare number is a COBOL code (<c>1639</c> →
    /// <c>COBOL1639</c>); null when it is no code shape at all.</summary>
    internal static string? Normalize(string written)
    {
        string w = written.Trim().ToUpperInvariant();
        if (BareNumber().IsMatch(w)) return "COBOL" + w.PadLeft(4, '0');
        return AnyCode().IsMatch(w) ? w : null;
    }

    /// <summary>The page of <paramref name="code"/> as Markdown, or null when it has none.</summary>
    internal static string? Page(string code)
    {
        if (!Resources.Value.TryGetValue(code, out var name)) return null;
        using var stream = typeof(DiagnosticHelp).Assembly.GetManifestResourceStream(name)!;
        using var reader = new StreamReader(stream, Encoding.UTF8);
        return reader.ReadToEnd();
    }

    /// <summary><c>cobol --explain CODE</c>: prints the page of <paramref name="written"/> for a terminal, then its address, and
    /// answers 0; a code with no page is a usage error (<see cref="UsageExitCode"/>) that says what to write.</summary>
    internal static int Explain(string written, TextWriter output, TextWriter error)
    {
        string? code = Normalize(written);
        string? page = code is null ? null : Page(code);
        if (page is null)
        {
            error.WriteLine($"cobol: '{written}' is not a Wise Owl COBOL diagnostic code; a code reads COBOLnnnn, as in COBOL1639. "
                + $"The diagnostics reference lists every code: {BaseUrl}");
            return UsageExitCode;
        }
        output.Write(ForTerminal(page));
        output.WriteLine();
        output.WriteLine($"Online: {UrlOf(code!)}");
        return 0;
    }

    /// <summary>The command <c>cobol --explain CODE</c>, its own command tree (<see cref="Program.Parse"/> chooses it by the first
    /// word, as it chooses each batch verb's).</summary>
    internal static RootCommand BuildParser(TextWriter? output = null, TextWriter? error = null)
    {
        var codeOption = new Option<string>(ExplainName)
        {
            Description = "Print the reference page of a diagnostic code (COBOL1639, or 1639) and its address in the online "
                + "diagnostics reference.",
            Required = true,
            HelpName = "CODE",
        };
        var root = new RootCommand("Print the reference page of a Wise Owl COBOL diagnostic.") { codeOption };
        root.SetAction(parse => Explain(parse.GetValue(codeOption)!, output ?? Console.Out, error ?? Console.Error));
        return root;
    }

    [GeneratedRegex("^[A-Z]+[0-9]{4}$")] private static partial Regex PageCode();
    [GeneratedRegex("^[0-9]{1,4}$")] private static partial Regex BareNumber();
    [GeneratedRegex("^[A-Z]+[0-9]+$")] private static partial Regex AnyCode();
    [GeneratedRegex(@"\A---\n(?<head>.*?)\n---\n", RegexOptions.Singleline)] private static partial Regex FrontMatter();
    [GeneratedRegex("^title: \"?(?<t>.*?)\"?$", RegexOptions.Multiline)] private static partial Regex Title();
    [GeneratedRegex("<!--.*?-->", RegexOptions.Singleline)] private static partial Regex Comment();
    [GeneratedRegex(@"<a id=""[^""]*""></a>")] private static partial Regex Anchor();
    [GeneratedRegex(@"\[(?<text>[^\]]*)\]\([^)\s]*\)")] private static partial Regex Link();
    [GeneratedRegex(@"\\([\\`*_{}\[\]()#+\-.!|<>&])")] private static partial Regex Escape();
    [GeneratedRegex("&(lt|gt|amp);")] private static partial Regex Entity();
    [GeneratedRegex("[ \t]+\n")] private static partial Regex TrailingBlanks();
    [GeneratedRegex("\n{3,}")] private static partial Regex BlankRun();

    /// <summary>A page's Markdown as plain text for a terminal: its title first, the writer markers, anchors and link targets gone
    /// (a link keeps its text), and no run of blank lines.</summary>
    internal static string ForTerminal(string markdown)
    {
        string text = markdown.Replace("\r\n", "\n");
        string title = "";
        if (FrontMatter().Match(text) is { Success: true } head)
        {
            title = Title().Match(head.Groups["head"].Value).Groups["t"].Value;
            text = text[head.Length..];
        }
        text = Comment().Replace(text, "");
        text = Anchor().Replace(text, "");
        text = Link().Replace(text, m => m.Groups["text"].Value);
        text = Escape().Replace(text, "$1");
        text = Entity().Replace(text, m => m.Groups[1].Value switch { "lt" => "<", "gt" => ">", _ => "&" });
        text = TrailingBlanks().Replace(text, "\n");
        text = BlankRun().Replace(text, "\n\n").Trim('\n');
        return (title.Length > 0 ? title + "\n\n" : "") + text + "\n";
    }

    /// <summary>The printed line of each of a compilation's diagnostics (<see cref="Diagnostic.Render"/>), followed on the same line by the
    /// address of its code's page when it has one: <c>hello.cob(7,12): error COBOL1639: … (https://…/diagnostics/cobol1639/)</c>. A
    /// code with no page (a backend's own) and a fault with no code are printed as they are.</summary>
    internal static IEnumerable<string> Annotate(IEnumerable<Diagnostic> diagnostics) =>
        diagnostics.Select(d => HasPage(d.Code) ? $"{d} ({UrlOf(d.Code)})" : d.ToString());
}
