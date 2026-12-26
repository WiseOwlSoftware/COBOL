// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;

namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary>What a file control entry may write beside its file-name (ISO §2023:12.4.5.1): the OPTIONAL phrase and the clauses, with the
/// PADDING CHARACTER clause of the earlier editions (§1985:VII.2.3.2).</summary>
public enum FileControlClause
{
    Optional, Assign, Organization, AccessMode, FileStatus, RecordKey, AlternateRecordKey, RelativeKey, Sharing, LockMode,
    CollatingSequence, PaddingCharacter, Reserve, RecordDelimiter,
}

/// <summary>One clause (or the OPTIONAL phrase) of a file control entry as the programmer wrote it, at <paramref name="At"/>.</summary>
public sealed record WrittenFileControlClause(FileControlClause Kind, string Written, DiagnosticCursor At);
