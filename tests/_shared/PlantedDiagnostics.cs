// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;

namespace WiseOwl.Cobol.Tests.Shared;

/// <summary>A diagnostic a test plants in an <see cref="EditionContext"/> to ask what the context does with a record (its position, its
/// region, whether it is counted), by a code and a text of the test's own. The compiler reports the arms of the catalog.</summary>
internal static class PlantedDiagnostics
{
    /// <summary>Plant an error.</summary>
    public static void Error(this EditionContext context, string code, string message) => Plant(context, DiagnosticSeverity.Error, code, message);

    /// <summary>Plant a warning.</summary>
    public static void Warning(this EditionContext context, string code, string message) => Plant(context, DiagnosticSeverity.Warning, code, message);

    private static void Plant(EditionContext context, DiagnosticSeverity severity, string code, string message) =>
        context.Report(new EditionDiagnostic(code, severity, "", message, "", ""));
}
