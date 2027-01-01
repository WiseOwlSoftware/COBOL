// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Frontend.Preprocessor;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>The logical conversion of one text as a test asks it (<see cref="LogicalLineConverter.NormalizeToFreeFormMapped"/>): the
/// free-form text and its origins, without the record of the formats the text was read in.</summary>
internal static class FreeFormText
{
    public static string Of(string source, ReferenceFormatDiagnostics gates, string sourcePath,
        InitialReferenceFormat initial = InitialReferenceFormat.Fixed) => Mapped(source, gates, sourcePath, initial).Text;

    public static MappedText Mapped(string source, ReferenceFormatDiagnostics gates, string sourcePath,
        InitialReferenceFormat initial = InitialReferenceFormat.Fixed) =>
        LogicalLineConverter.NormalizeToFreeFormMapped(source, gates, sourcePath, initial.InitialFixed(), out _);
}

/// <summary>Text manipulation of one free-form text as a test asks it (<see cref="TextManipulationDriver.Manipulate"/>): the first run, with
/// no implicit op of an exception-checking PERFORM, and its resultant text alone.</summary>
internal static class ManipulatedText
{
    /// <summary>A text that names no library text.</summary>
    public static string Of(string text, IReadOnlySet<string>? leaveDirectives = null, DiagnosticBag? diagnostics = null,
        string? sourcePath = null, int dialectLevel = 2023, Acceptance acceptance = Acceptance.Default) =>
        Of(text, new CopyProcessor([], diagnostics ?? new DiagnosticBag(), EditionInfo.Of(dialectLevel, acceptance)), leaveDirectives, diagnostics, sourcePath,
            dialectLevel, acceptance);

    public static string Of(string text, CopyProcessor copyProcessor, IReadOnlySet<string>? leaveDirectives, DiagnosticBag? diagnostics,
        string? sourcePath, int dialectLevel, Acceptance acceptance = Acceptance.Default) =>
        Mapped(MappedText.Identity(text, sourcePath ?? "<source>"), copyProcessor, leaveDirectives, diagnostics, sourcePath, dialectLevel,
            acceptance).Text;

    public static MappedText Mapped(MappedText text, CopyProcessor copyProcessor, IReadOnlySet<string>? leaveDirectives,
        DiagnosticBag? diagnostics, string? sourcePath, int dialectLevel, Acceptance acceptance = Acceptance.Default, CompilationInputs? inputs = null) =>
        TextManipulationDriver.Manipulate(text, copyProcessor, leaveDirectives, diagnostics ?? new DiagnosticBag(), sourcePath,
            EditionInfo.Of(dialectLevel, acceptance), inputs,
            implicitOps: []).Text;
}
