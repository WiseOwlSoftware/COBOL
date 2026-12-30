// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Frontend.Diagnostics;

/// <summary>The one split of a list of diagnostics by whether each fails the compilation, in the order they were reported.</summary>
public static class DiagnosticList
{
    /// <summary>The errors of <paramref name="diagnostics"/>.</summary>
    public static IReadOnlyList<Diagnostic> Errors(this IEnumerable<Diagnostic> diagnostics) => [.. diagnostics.Where(d => d.IsError)];

    /// <summary>Every diagnostic of <paramref name="diagnostics"/> that is no error.</summary>
    public static IReadOnlyList<Diagnostic> Warnings(this IEnumerable<Diagnostic> diagnostics) => [.. diagnostics.Where(d => !d.IsError)];
}
