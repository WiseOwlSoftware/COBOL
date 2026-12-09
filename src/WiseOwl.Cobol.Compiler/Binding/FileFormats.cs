// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>The four general formats of ISO/IEC 1989:2023 §2023:12.4.5.1, as the set a clause is printed in.</summary>
[Flags]
internal enum FileFormats
{
    None = 0,

    /// <summary>Format 1 (indexed).</summary>
    Format1 = 1,

    /// <summary>Format 2 (relative).</summary>
    Format2 = 2,

    /// <summary>Format 3 (sequential).</summary>
    Format3 = 4,

    /// <summary>Format 4 (sort-merge): SELECT [OPTIONAL], ASSIGN and [ [ORGANIZATION IS] SEQUENTIAL ] — nothing else.</summary>
    Format4 = 8,
}
