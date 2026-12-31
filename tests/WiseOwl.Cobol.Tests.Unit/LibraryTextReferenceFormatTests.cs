// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Frontend.Preprocessor;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// The reference format library text starts in: "The default reference format of library text is the
/// reference format that was in effect for the COPY statement that resulted in processing of this library text"
/// (§2023:7.3.24.3 GR3), asked of the <see cref="ReferenceFormatMap"/> the §2023:6.5 walker records for the text holding the COPY.
/// </summary>
public sealed class LibraryTextReferenceFormatTests
{
    private static ReferenceFormatMap MapOf(string text, bool? initialFixed = null)
    {
        LogicalLineConverter.NormalizeToFreeFormMapped(text, new ReferenceFormatDiagnostics(EditionInfo.Of(2023), new DiagnosticBag()), "t.cob",
            initialFixed, out var formats);
        return formats;
    }

    [Fact] // 1): a SOURCE FORMAT directive states the format from the next line on — and the COPY there hands it on.
    public void StatedFormat_IsHandedOnFromTheLineAfterTheDirective()
    {
        var map = MapOf("       >>SOURCE FORMAT FIXED\n       COPY A.\n       >>SOURCE FORMAT FREE\nCOPY B.\n");
        Assert.Equal((true, false), map.LibraryTextFormatAt(2));
        Assert.Equal((false, false), map.LibraryTextFormatAt(4));
    }

    [Fact] // a DETECTED format is handed on marked as detected: the library text is then read by its own lines first
    public void DetectedFormat_IsHandedOnAsDetected()
    {
        Assert.Equal((true, true), MapOf("000100 IDENTIFICATION DIVISION.\n000200 COPY A.\n").LibraryTextFormatAt(2));
        Assert.Equal((false, true), MapOf("IDENTIFICATION DIVISION.\nCOPY A.\n").LibraryTextFormatAt(2));
    }

    [Fact] // 3): library text that INHERITED its initial format hands that format on to a COPY inside it, free included.
    public void InheritedFormat_IsHandedOn()
    {
        Assert.Equal((false, false), MapOf("COPY A.\n", initialFixed: false).LibraryTextFormatAt(1));
        Assert.Equal((true, false), MapOf("       COPY A.\n", initialFixed: true).LibraryTextFormatAt(1));
    }
}
