// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>ONE clause of a file control entry that is not common to all four formats, with the formats whose
/// printed diagram carries it and the test for "this entry wrote it". SELECT and OPTIONAL are in every format and so
/// in no row; ASSIGN, in every format too, is <see cref="RequiredClause"/>'s (it is required, not merely carried).</summary>
/// <param name="Face">The clause as a diagnostic names it — the ONLY spelling of it.</param>
/// <param name="Carried">The §2023:12.4.5.1 formats that print the clause. <c>FileControlKeyRuleDriftTests</c>
/// re-derives every row's set from the printed diagrams, so the table cannot drift from the standard.</param>
/// <param name="Written">Whether this entry wrote the clause (in the sense of <paramref name="Carried"/>:
/// <c>ACCESS MODE IS RANDOM</c> is a different row from <c>ACCESS MODE IS SEQUENTIAL</c>, because Format 3 prints
/// only the second).</param>
internal readonly record struct EntryClause(string Face, FileFormats Carried, Func<FileModel, bool> Written);
