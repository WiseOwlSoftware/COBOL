// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Tests.Conformance.Interruption;

/// <summary>Cells that fail, at every back end, because of an open defect. A listed cell must fail: when its defect is fixed the matrix fails until the entry is removed.</summary>
/// <param name="Note">The note in <c>kb/Work</c>.</param>
/// <param name="Forms">The names of the forms.</param>
/// <param name="Cells">The cells of the forms.</param>
internal sealed record KnownFailure(string Note, IReadOnlyList<string> Forms, Func<Cell, bool> Cells)
{
    /// <summary>Whether the entry lists <paramref name="cell"/>.</summary>
    public bool Lists(Cell cell) => Forms.Contains(cell.Form.Name) && Cells(cell);
}

/// <summary>The known failures of the interruption matrix.</summary>
internal static class KnownFailures
{
    /// <summary>Every entry.</summary>
    public static readonly IReadOnlyList<KnownFailure> All =
    [
        // A nonfatal condition of item identification does not end an arithmetic statement that has the SIZE ERROR phrase.
        new("PB8201",
            [
                "COMPUTE-SIZE-ERROR", "SUBTRACT-SIZE-ERROR", "COMPUTE-ZERO-DIVIDE-SIZE-ERROR", "COMPUTE-ZERO-DIVIDE-ONE-RECEIVER", "DIVIDE-ZERO-DIVIDE-SIZE-ERROR",
                "COMPUTE-TRUNCATION-SIZE-ERROR",
            ],
            static c => c is { Point.Kind: PointKind.Raises, Handler: Handler.UseCompletes, Edition: < 2023 }),

        // A subscript out of range is detected where the item is accessed.
        new("PB8290", ["ADD-CORRESPONDING", "INVOKE", "STRING-RECEIVERS"], static c => c.Point is { Kind: PointKind.OutOfRange, Position: 1 }),
        new("PB8290", ["INSPECT-TALLYING", "UNSTRING", "UNSTRING-DELIMITER-COUNT"], static c => c.Point.Kind == PointKind.OutOfRange),

        // A later receiver is identified although the initial evaluation raised the size error.
        new("PB8291", ["COMPUTE-ZERO-DIVIDE", "COMPUTE-ZERO-DIVIDE-SIZE-ERROR", "DIVIDE-ZERO-DIVIDE-SIZE-ERROR"], static c => c.Point.Kind == PointKind.Operation),

        // CALL and INVOKE activate the element although an exception condition exists.
        new("PB8292", ["CALL", "CALL-NOT-FOUND-PHRASES", "CALL-NOT-FOUND-NOT-PHRASE", "INVOKE"],
            static c => c.Point.Kind == PointKind.Raises && (c.Handler == Handler.None || c is { Handler: Handler.UseCompletes, Edition: < 2023 })),

        // ALLOCATE evaluates its RETURNING item first.
        new("PB8293", ["ALLOCATE"], static _ => true),

        // A nonfatal condition in a SOURCE clause runs no exception procedure.
        new("PB8294", ["GENERATE", "TERMINATE"], static c => c.Point.Kind == PointKind.Raises && c.Handler is Handler.UseCompletes or Handler.UseResumesAt),

        // RESUME AT NEXT STATEMENT in a procedure of a SORT leaves the SORT.
        new("PB8295", ["SORT-RELEASE-FROM", "SORT-RETURN-INTO"], static c => c.Handler == Handler.UseResumesNext),
    ];

    /// <summary>The entry that lists <paramref name="cell"/>, or null.</summary>
    public static KnownFailure? Of(Cell cell) => All.FirstOrDefault(k => k.Lists(cell));
}
