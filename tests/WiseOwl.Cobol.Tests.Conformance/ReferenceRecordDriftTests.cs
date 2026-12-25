// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Concurrent;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// ⛔ EVERY NAME A STATEMENT WRITES IS RECORDED BY ITS BIND (kb/Work PB9354). The rules that list where a data item may be referenced
/// explicitly (§2023:13.18.60.3 SR8-SR10) are asked once, of the record the statement's bind made of each reference it wrote
/// (<c>ExplicitReferenceRules</c>), so a binder that finds an item and records nothing lets the reference pass in silence. Every program
/// of the conformance suite, accepted and refused, is bound at the latest edition that names it, and each statement that binds without
/// an error must have recorded every reference it writes whose name a data item of the scope bears (a data item, or what else the name
/// was bound as).
/// </summary>
public sealed class ReferenceRecordDriftTests
{
    [Fact]
    public void EveryReferenceAStatementWrites_IsRecorded()
    {
        var latest = SuiteManifest.Manifest.Editions
            .SelectMany(e => e.Value.Values.Select(test => (Edition: e.Key, Test: test)))
            .GroupBy(x => x.Test.Id, StringComparer.Ordinal)
            .Select(g => g.MaxBy(x => Year(x.Edition)))
            .ToList();
        var missed = new ConcurrentBag<string>();
        var unbound = new ConcurrentBag<string>();
        var parallel = new ParallelOptions { MaxDegreeOfParallelism = 2 };
        Parallel.ForEach(latest, parallel, x =>
        {
            var found = new List<string>();
            var result = ConformanceSuiteRunner.CheckTest(x.Test, x.Edition, found);
            // A test that needs an element the compiler does not claim is not applicable to it, and may be refused.
            if (x.Test.Expect == "accept" && !result.Success && ConformanceSuiteRunner.WhyNotApplicable(x.Edition, x.Test) is null)
                unbound.Add($"{x.Test.Id} at {x.Edition}: {result.Errors.FirstOrDefault()}");
            foreach (string reference in found) missed.Add($"{x.Test.Id} at {x.Edition}: {reference}");
        });
        Parallel.ForEach(SuiteManifest.Manifest.Refusals.Values, parallel, refusal =>
        {
            string edition = refusal.RefuseAt.MaxBy(Year)!;
            var found = new List<string>();
            _ = ConformanceSuiteRunner.CheckRefusal(refusal, edition, found);
            foreach (string reference in found) missed.Add($"{refusal.Id} at {edition}: {reference}");
        });
        Assert.True(latest.Count > 1000, $"only {latest.Count} tests: the suites were not read");
        // An accepted program that does not bind here has statements nothing was asked of.
        Assert.True(unbound.IsEmpty && missed.IsEmpty,
            $"{missed.Count} reference(s) written in a bound statement are recorded as nothing. The binder that identifies the name "
            + "records it (ResolvedOperands):\n   " + string.Join("\n   ", missed.Order(StringComparer.Ordinal).Take(60))
            + $"\n{unbound.Count} accepted program(s) did not bind:\n   "
            + string.Join("\n   ", unbound.Order(StringComparer.Ordinal).Take(25)));
    }

    private static int Year(string edition) => edition == "85" ? 1985 : int.Parse(edition, System.Globalization.CultureInfo.InvariantCulture);
}
