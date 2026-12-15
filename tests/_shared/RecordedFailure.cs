// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text.Json;
using System.Text.RegularExpressions;

namespace WiseOwl.Cobol.Tests.Shared;

/// <summary>How a recorded WiseOwl failure fails: the kind of its bucket (<c>conformance-suite/harness/measurements.py#bucket_of</c>,
/// DESIGN-conformance-suite.md §5), which is what a runner holds a recorded test to.</summary>
internal enum FailureKind
{
    /// <summary>Not a failure: the test passed, or the profile does not apply.</summary>
    None,
    /// <summary>A positive test whose source WiseOwl refuses (<c>refused-legal: </c>).</summary>
    RefusedLegal,
    /// <summary>A positive test that runs and prints other than its expected output (<c>output-differs: </c>).</summary>
    OutputDiffers,
    /// <summary>A flagged test whose violation WiseOwl accepts (<c>accepted-must-reject: </c>).</summary>
    AcceptedMustReject,
    /// <summary>The compiler crashed on the source (<c>abend: </c>).</summary>
    Abend,
    /// <summary>The program or the compile did not finish (<c>hang: </c>).</summary>
    Hang,
    /// <summary>The program wrote past the harness's output limit (<c>runaway: </c>); the in-process runner observes it as a program that does not finish.</summary>
    Runaway,
}

/// <summary>
/// ⛔ ONE TEST'S RECORDED WISEOWL FAILURE, AS THE WISEOWL MANIFEST CARRIES IT (DESIGN-conformance-suite.md §5, kb/Work PB7194, PB7195, PB7228):
/// the file <c>conformance-suite/measurements/wiseowl/&lt;edition&gt;/&lt;test id&gt;.json</c>, which <c>generate.py</c> reads (through
/// <c>measurements.py</c>, the one reader of the files) and folds into the manifest entry as <c>recorded-failure</c>. A runner holds the
/// test to this FAILURE, never to a pass: the recorded kind must still happen, and a test that now passes is a stale record.
/// </summary>
/// <param name="Verdict"><c>FAIL</c> or <c>NO VERDICT</c>.</param>
/// <param name="Bucket">The mechanical key of the failure, <c>&lt;kind&gt;: &lt;detail&gt;</c>.</param>
/// <param name="Cause"><c>unclassified</c>, <c>test-defect</c> or <c>wiseowl-defect</c>.</param>
/// <param name="Note">The kb/Work note that holds a <c>wiseowl-defect</c>; null for the other causes.</param>
internal sealed record RecordedFailure(string Verdict, string Bucket, string Cause, string? Note)
{
    /// <summary>The prefix of a bucket of each kind, in the order <c>measurements.py</c>'s <c>FAILURE_KINDS</c> lists them.</summary>
    internal static readonly (string Prefix, FailureKind Kind)[] Kinds =
    [
        ("refused-legal: ", FailureKind.RefusedLegal), ("output-differs: ", FailureKind.OutputDiffers),
        ("accepted-must-reject: ", FailureKind.AcceptedMustReject), ("abend: ", FailureKind.Abend),
        ("hang: ", FailureKind.Hang), ("runaway: ", FailureKind.Runaway),
    ];

    private static readonly string[] Causes = ["unclassified", "test-defect", "wiseowl-defect"];

    private static readonly Regex NoteId = new(@"^PB\d+$", RegexOptions.CultureInvariant);

    /// <summary>The kind of this failure: its bucket's prefix.</summary>
    internal FailureKind Kind => Kinds.First(k => Bucket.StartsWith(k.Prefix, StringComparison.Ordinal)).Kind;

    /// <summary>Whether WiseOwl translates the source: false for a failure in its translation (it refuses the source, crashes or
    /// hangs on it), whose test has no bound program, so a test that binds every accepted program leaves it out
    /// (<c>measurements.py</c>'s <c>UNPARSED_BUCKETS</c>).</summary>
    internal bool Translates => Kind is not (FailureKind.RefusedLegal or FailureKind.Abend or FailureKind.Hang);

    /// <summary>Read the manifest's <c>recorded-failure</c> object, under the rules of <c>measurements.py#load_failures</c>: a
    /// <c>FAIL</c> or <c>NO VERDICT</c>, a bucket of a known kind, a cause of the three, and a note exactly for a <c>wiseowl-defect</c>.
    /// A record of another shape throws, so a runner never judges against a default.</summary>
    internal static RecordedFailure Parse(JsonElement e)
    {
        string verdict = e.GetProperty("verdict").GetString()!, bucket = e.GetProperty("bucket").GetString()!,
            cause = e.GetProperty("cause").GetString()!;
        string? note = e.TryGetProperty("note", out JsonElement n) ? n.GetString() : null;
        if (verdict is not ("FAIL" or "NO VERDICT"))
            throw new InvalidOperationException($"a recorded failure's verdict is FAIL or NO VERDICT, not '{verdict}'");
        if (!Kinds.Any(k => bucket.StartsWith(k.Prefix, StringComparison.Ordinal)))
            throw new InvalidOperationException($"a recorded failure's bucket '{bucket}' opens with none of {string.Join(" ", Kinds.Select(k => k.Prefix.TrimEnd()))}");
        if (!Causes.Contains(cause))
            throw new InvalidOperationException($"a recorded failure's cause '{cause}' is none of {string.Join(", ", Causes)}");
        if ((cause == "wiseowl-defect") != (note is not null) || (note is not null && !NoteId.IsMatch(note)))
            throw new InvalidOperationException($"a recorded failure's note goes with the cause wiseowl-defect and only with it, and is a PB id: cause '{cause}', note '{note}'");
        return new RecordedFailure(verdict, bucket, cause, note);
    }
}
