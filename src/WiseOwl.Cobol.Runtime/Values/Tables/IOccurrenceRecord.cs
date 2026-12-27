// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.Values.Tables;

/// <summary>The generated record of a group that is, or is part of, a table occurrence and is not well formed at its default: it
/// holds a table, or a field held as characters (a character item, or a number held as its image).
/// <see cref="CobolTable.Empty{T}()"/> asks it for the empty occurrence that a subscript out
/// of range selects while checking for EC-BOUND-SUBSCRIPT is off (D-FATAL-UNCHECKED).</summary>
[GeneratedCodeCallable]
public interface IOccurrenceRecord
{
    /// <summary>Give each table of the record its occurrences, every one empty (a dynamic-capacity table has none), and each
    /// field held as characters no character.</summary>
    [GeneratedCodeCallable]
    void FormEmpty();
}
