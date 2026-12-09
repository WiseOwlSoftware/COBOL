// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Backend.Cil.Families;

/// <summary>One thing of the program the CIL lowering does not compile yet (kb/Work PB6834): the family, the shape within
/// it when the family is partly lowered, and where the program wrote it.</summary>
/// <param name="Family">The construct family.</param>
/// <param name="Shape">What of the family the program uses, in a few words; null when the whole family is refused.</param>
/// <param name="At">Where it is written; null for a property of the compilation as a whole.</param>
public sealed record CilRefusal(EmitFamily Family, string? Shape, StatementSpan? At)
{
    /// <summary>The CIL back ends' own diagnostic code for a refusal. It is a back end's identifier, as Roslyn's <c>CS</c>
    /// codes are the C# back end's (<see cref="Diagnostic.Code"/>): the catalog's <c>COBOL</c> codes are about the source
    /// under an edition, and a refusal says nothing against the source.</summary>
    public const string Code = "CIL0001";

    /// <summary>The refusal as the seam's diagnostic: an error that names the back end, the family and the back end that
    /// compiles the program today.</summary>
    public Diagnostic ToDiagnostic(BackendId backend)
    {
        EmitFamilyRow row = EmitFamilies.Of(Family);
        string what = Shape is null ? row.Title : $"{row.Title}: {Shape}";
        SourceLocation? location = At is { } at ? new SourceLocation(at.File, 0, at.Line - 1, at.Column - 1) : null;
        return new Diagnostic(Code, DiagnosticSeverity.Error,
            $"the {BackendNames.Of(backend)} back end does not compile {what} yet; compile this program with --backend csharp",
            location, default);
    }
}
