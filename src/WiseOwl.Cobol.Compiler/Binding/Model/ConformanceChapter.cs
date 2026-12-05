// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary>
/// ⛔ THE ONE CHOICE OF THE CONFORMANCE-FOR-PARAMETERS CHAPTER'S CLAUSES BY EDITION (kb/Work PB6717): §2002:14.7.1, §2014:14.8.1 or
/// §2023:14.8.2, the table <see cref="ArgumentConformance"/>'s and <see cref="ReturningConformance"/>'s reasons cite. The binder asks
/// it for a bind-time reason; the code generator asks it for the table the emitted universal INVOKE names
/// (<see cref="ConformanceClauses.Field"/>), so both halves cite the same edition's chapter. It lives in the binding model, below
/// both. The edition edges are <see cref="EditionInfo.Choose{T}"/>'s, written once; COBOL-85 has no object reference and no such
/// chapter, and its CALL USING asks the 2002 relation, whose number stands there.
/// </summary>
public static class ConformanceChapter
{
    /// <summary>The chapter's clauses as <paramref name="edition"/> numbers them.</summary>
    public static ConformanceClauses Of(EditionInfo edition) =>
        edition.Choose(ConformanceClauses.Iso2002, ConformanceClauses.Iso2023, ConformanceClauses.Iso2002, ConformanceClauses.Iso2014);
}
