// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text.RegularExpressions;

namespace WiseOwl.Cobol.Tests.Shared;

/// <summary>The sections of a driver's standard output (DESIGN-conformance-suite.md §3, §5): the driver prints
/// <c>*TEST &lt;id&gt;</c> before it CALLs a test and <c>*DONE</c> after the last, so the text of a test's run lies between
/// its header and the next header (or <c>*DONE</c>). The same splitter as <c>conformance-suite/harness/casefile.py</c>'s
/// <c>split_sections</c> and <c>closed</c>, both held to <c>conformance-suite/harness/sections-fixture.json</c>
/// (<c>ConformanceSuiteRunnerDriftTests</c>).</summary>
internal static class DriverSections
{
    private static readonly Regex s_header = new(@"\*TEST ([A-Za-z0-9][A-Za-z0-9_-]*)\n", RegexOptions.CultureInvariant);
    private static readonly Regex s_done = new(@"\*DONE(?:\n|$)", RegexOptions.CultureInvariant);

    /// <summary>The section of <paramref name="id"/> in <paramref name="stdout"/> (CR LF read as LF), and whether the run reached
    /// the end of it: null when the driver never printed the test's header; a section is closed when another header, or
    /// <c>*DONE</c>, follows it. A header that falls mid-line splits the line there; an id printed twice keeps its first section.</summary>
    internal static (string? Section, bool Closed) Of(string stdout, string id)
    {
        string text = stdout.Replace("\r\n", "\n");
        MatchCollection headers = s_header.Matches(text);
        Match? done = s_done.Match(text, headers.Count > 0 ? headers[^1].Index + headers[^1].Length : 0) is { Success: true } d ? d : null;
        for (int n = 0; n < headers.Count; n++)
        {
            if (headers[n].Groups[1].Value != id) continue;
            int stop = n + 1 < headers.Count ? headers[n + 1].Index : done?.Index ?? text.Length;
            bool closed = n + 1 < headers.Count || done is not null;
            return (text[(headers[n].Index + headers[n].Length)..stop], closed);
        }
        return (null, false);
    }
}
