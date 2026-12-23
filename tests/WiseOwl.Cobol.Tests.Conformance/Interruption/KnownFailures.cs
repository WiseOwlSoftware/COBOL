// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Tests.Conformance.Interruption;

/// <summary>Cells that fail because of an open defect. A listed cell must fail: when its defect is fixed the matrix fails until the entry is removed.</summary>
/// <param name="Note">The note in <c>kb/Work</c>.</param>
/// <param name="Form">The form's name.</param>
/// <param name="Cells">The cells of the form.</param>
internal sealed record KnownFailure(string Note, string Form, Func<Cell, bool> Cells);

/// <summary>The known failures of the interruption matrix.</summary>
internal static class KnownFailures
{
    /// <summary>Every entry.</summary>
    public static readonly IReadOnlyList<KnownFailure> All = [];

    /// <summary>The entry that lists <paramref name="cell"/>, or null.</summary>
    public static KnownFailure? Of(Cell cell) => All.FirstOrDefault(k => k.Form == cell.Form.Name && k.Cells(cell));
}
