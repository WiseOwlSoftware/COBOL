// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Runtime.IO;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure;

/// <summary>The open mode INPUT | OUTPUT | I-O | EXTEND, the one grammar rule <c>openMode</c> that three operands reference:
/// the OPEN statement's mode (§2023:14.9.27.2), USE AFTER EXCEPTION ON INPUT|OUTPUT|I-O|EXTEND (Format 1,
/// <c>useOnTarget</c>) and PERFORM ... WHEN EXCEPTION INPUT|OUTPUT|I-O|EXTEND (Format 3, <c>performWhenModeList</c>). The
/// keywords are read here and nowhere else, as the runtime's <see cref="FileOpenMode"/>, which every consumer uses as it is:
/// <c>BoundOpenFile.Mode</c>, and <c>BoundDeclarative.Mode</c> and <c>BoundExceptionMatch.Mode</c> of the §2023:14.9.49.4 GR3b
/// tier.</summary>
internal static class OpenModeOperand
{
    /// <summary>The mode <paramref name="mode"/> writes.</summary>
    public static FileOpenMode Of(CobolParserCore.OpenModeContext mode) => mode switch
    {
        _ when mode.INPUT() is not null => FileOpenMode.Input,
        _ when mode.OUTPUT() is not null => FileOpenMode.Output,
        _ when mode.I_O() is not null => FileOpenMode.IO,
        _ when mode.EXTEND() is not null => FileOpenMode.Extend,
        _ => throw new InvalidOperationException($"openMode '{mode.GetText()}' is none of INPUT, OUTPUT, I-O, EXTEND"),
    };
}
