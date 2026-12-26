// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Frontend.Preprocessor;

/// <summary>
/// The reference format a compilation group starts in, before any <c>&gt;&gt;SOURCE FORMAT</c> directive: the CLI's
/// <c>--source-format</c>. ISO §2023:7.3.24.3 GR2: "The default reference format of a compilation group is fixed form",
/// so <see cref="Fixed"/> is the default at every entry point. <see cref="Free"/> and <see cref="Auto"/> are the
/// implementor-defined mechanism §2023:4.2.10 GR3 requires for selecting a nonstandard behavior of a required language
/// element ("provided that standard-conforming behavior is also implemented and that an implementor-defined mechanism
/// exists for selection of the nonstandard behavior"); GnuCOBOL likewise defaults to fixed and
/// selects free form by a compiler flag. docs/conformance DOC-A.1-158 documents the three.
/// <para>A <c>&gt;&gt;SOURCE FORMAT</c> directive switches the format whichever selection started it (§2023:7.3.24.3 GR1);
/// library text starts in the format in effect for its COPY statement (§2023:7.3.24.3 GR3).</para>
/// </summary>
public enum InitialReferenceFormat
{
    /// <summary>Fixed form: the standard's default (§2023:7.3.24.3 GR2).</summary>
    Fixed,

    /// <summary>Free form from the first line: a stated selection, as if the text began with
    /// <c>&gt;&gt;SOURCE FORMAT FREE</c>, and available at every edition.</summary>
    Free,

    /// <summary>The documented extension: the initial format is detected from the text's structure
    /// (<see cref="LogicalLineConverter.IsFixedForm"/>), a heuristic that can misjudge conforming fixed-form source,
    /// so it is never the default.</summary>
    Auto,
}

/// <summary>What an initial reference format means to the text's readers.</summary>
public static class InitialReferenceFormats
{
    /// <summary>The initial format as the §2023:6.5 walker takes it: fixed?, or null to detect it.</summary>
    public static bool? InitialFixed(this InitialReferenceFormat format) => format switch
    {
        InitialReferenceFormat.Fixed => true,
        InitialReferenceFormat.Free => false,
        _ => null,
    };
}
