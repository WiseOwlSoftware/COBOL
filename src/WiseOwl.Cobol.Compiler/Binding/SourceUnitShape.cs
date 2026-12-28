// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Cst;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding;

using Core = CobolParserCore;

/// <summary>The four unit kinds ISO §2023:10.6.1 gives a general format of their own (the class and interface
/// definitions are screened by the OO binder).</summary>
internal enum SourceUnitKind { ProgramDefinition, ProgramPrototype, FunctionDefinition, FunctionPrototype }

/// <summary>
/// The one screen of a SOURCE unit's shape: ISO §2023:10.6.1.
/// The grammar parses every PROGRAM-ID / FUNCTION-ID unit with one superset rule (<c>programUnit</c> /
/// <c>nestedProgram</c>: any division, <c>nestedProgram*</c>, an optional end marker of either keyword), because
/// ANTLR cannot make the four formats differ by the kind of the paragraph that opens them. What the formats say is
/// therefore read here, from <see cref="FormatOf"/>, for every unit kind, not only the two prototype kinds
/// asked: otherwise a function nested in a program, a function without its end marker, <c>END FUNCTION</c> closing a
/// program and a program that contains programs but owns no procedure division would all compile clean.
/// <para>The four formats differ in exactly the dimensions of <see cref="Format"/>: whether the unit can be a
/// contained program-definition, whether it has the <c>[ procedure-division [ program-definition ] … ]</c> slot,
/// which keyword closes it, and whether the end marker is bracketed. A fifth kind, or a fifth dimension, is one row
/// or one column of that table.</para></summary>
internal static class SourceUnitShape
{
    /// <summary>One row of §2023:10.6.1: <paramref name="Noun"/> names the kind in a message;
    /// <paramref name="MayBeContained"/>, the kind is a <c>program-definition</c> and so fits another program
    /// definition's contained slot; <paramref name="MayContain"/>, the format prints that slot;
    /// <paramref name="EndsWithProgram"/>, the end marker is <c>END PROGRAM</c> (else <c>END FUNCTION</c>);
    /// <paramref name="EndMarkerRequired"/>, the end marker is printed unbracketed.</summary>
    private sealed record Format(string Noun, bool MayBeContained, bool MayContain, bool EndsWithProgram,
        bool EndMarkerRequired, string? Introduction = null);

    private static Format FormatOf(SourceUnitKind kind) => kind switch
    {
        SourceUnitKind.ProgramDefinition => new("program definition", true, true, true, false),
        SourceUnitKind.ProgramPrototype => new("program prototype", false, false, true, true, Constructs.ProgramPrototype2002),
        SourceUnitKind.FunctionDefinition => new("function definition", false, false, false, true, Constructs.FunctionDefinition2002),
        SourceUnitKind.FunctionPrototype => new("function prototype", false, false, false, true, Constructs.FunctionPrototype2002),
        _ => throw new ArgumentOutOfRangeException(nameof(kind)),
    };

    /// <summary>A kind the edition gate already refuses is not asked again. A unit kind a later edition introduced
    /// (<see cref="Format.Introduction"/>) is refused whole by the version-conformance pass's error, so this edition has no format for
    /// it: the shape screen, and the §2023:10.6.2 SR4 body screen that shares the verdict, would only add a second and third error
    /// citing rules (§1985:X.2.5.4) of a construct that edition does not have. True when that gate's report is an error; a permissive
    /// edition's warning leaves the unit in force, and its shape is screened.</summary>
    internal static bool GateRefuses(SourceUnitKind kind, EditionContext edition) =>
        FormatOf(kind).Introduction is { } construct && ConstructRegistry.GateErrorCodeAt(edition.Edition, construct) is not null;

    /// <summary>The §2023:10.6.1 kind of a unit, from the two facts the binder reads off its identification paragraph.</summary>
    internal static SourceUnitKind KindOf(bool isFunction, bool isPrototype) =>
        (isFunction, isPrototype) switch
        {
            (false, false) => SourceUnitKind.ProgramDefinition,
            (false, true) => SourceUnitKind.ProgramPrototype,
            (true, false) => SourceUnitKind.FunctionDefinition,
            (true, true) => SourceUnitKind.FunctionPrototype,
        };

    /// <summary>Where the contained slot stands is an edition fact. ISO/IEC 1989:2002 and §2023:10.6.1 nest it
    /// inside the procedure-division bracket, `[ procedure-division [ program-definition ] … ]`; X3.23-1985 prints the two as
    /// separate brackets, `[ procedure-division ] [ source-program ] …` (§1985:X.2.3.1), so a COBOL-85 program with no
    /// procedure division may still contain programs.</summary>
    private static bool ContainedFollowProcedureDivision(EditionContext edition) => edition.Edition.ContainedProgramFollowsProcedureDivision;

    /// <summary>Screen one unit against its format. <paramref name="what"/> names the unit in the message
    /// (<c>FUNCTION-ID 'F'</c>); <paramref name="container"/> is the kind of the unit that contains it, or null for
    /// a unit of the compilation group itself.
    /// <para>The parse may give a unit without an end marker the units written after it (<c>MissingProgramMarkers</c>). The missing marker is then the fault, and that a
    /// function definition holds them, or is held, is no other: <paramref name="container"/> is null for a unit in one without a marker, and what a unit without its marker holds is not asked.</para></summary>
    internal static void Screen(string what, SourceUnitKind kind, SourceUnitKind? container, Core.ProgramUnitContext unit,
        EditionContext edition)
    {
        var format = FormatOf(kind);

        // The 1985 rule a program-definition arm rests on is the end program header's (§1985:X.2.5.4): GR2 says what the header
        // ends, GR1 where it is required.
        void Refuse(ParserRuleContext at, DiagnosticMessage message)
        {
            using var _ = edition.At(at);
            edition.Error(message);
        }

        // Positioned on the identification division: a contained unit's context is the synthetic programUnit
        // SourceUnitForest.Reparent builds, whose own Start token is null.
        ParserRuleContext at = (ParserRuleContext?)unit.identificationDivision() ?? unit;

        // The unit as a containee: only a program-definition fits the contained slot of a program definition.
        if (container is not null && !format.MayBeContained)
            Refuse(at, DiagnosticArms.SourceUnitFormat.SourceUnitCompilationGroupItselfProgram.With(what, format.Noun));

        // The unit as a container: only a program-definition prints the slot, and the slot is inside the
        // procedure-division bracket (`[ procedure-division [ program-definition ] … ]`) from 2002 on.
        // Where a unit lacks the end marker it must have, the units after it read as contained in it: the missing marker is the one error.
        var nested = unit.nestedProgram();
        foreach (var contained in nested)
            if (!format.MayContain && unit.WrittenEnd() is not null)
                Refuse(contained, DiagnosticArms.SourceUnitFormat.ContainsNoOtherSourceUnitFormat.With(what, format.Noun));
        if (format.MayContain && ContainedFollowProcedureDivision(edition) && nested.Length > 0 && unit.procedureDivision() is null)
            Refuse(nested[0], DiagnosticArms.SourceUnitFormat.ProgramDefinitionContainedProgramsFollowProcedure.With(what));

        // The end marker: required where the format prints it unbracketed, and the keyword is the format's own.
        if (unit.WrittenEnd() is not { } end)
        {
            if (format.EndMarkerRequired)
                Refuse(at, DiagnosticArms.SourceUnitFormat.EndMarkerRequiredFormatPrintsEnd.With(what, format.Noun,
                    format.EndsWithProgram ? "PROGRAM" : "FUNCTION"));
        }
        else if ((end.PROGRAM() is not null) != format.EndsWithProgram)
            Refuse(end, DiagnosticArms.SourceUnitFormat.EndCannotCloseFormatEndsEnd.With(what,
                format.EndsWithProgram ? "FUNCTION" : "PROGRAM", format.Noun, format.EndsWithProgram ? "PROGRAM" : "FUNCTION"));
    }
}
