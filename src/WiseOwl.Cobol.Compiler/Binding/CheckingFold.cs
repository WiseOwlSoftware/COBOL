// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Runtime.Exceptions;

namespace WiseOwl.Cobol.Compiler.Binding;

using Core = CobolParserCore;

/// <summary>⛔ THE ONE PRODUCER of the checking slices (§2023:8.3 (1)): <see cref="UnitChecking"/> for every program unit and
/// every class half, <see cref="MethodChecking"/> for every method, each folded from the group's <see cref="TurnState"/>
/// and its <c>&gt;&gt;PROPAGATE</c> <see cref="OnOffDirectiveState"/> at the element's own lines. <c>BinderDriver</c>'s unit loop runs it for EVERY unit (an
/// outermost program included) and its class loop for both halves and every method.</summary>
internal static class CheckingFold
{
    /// <summary>The checking slice of the program or function unit <paramref name="unit"/>.</summary>
    public static UnitChecking Unit(TurnState turn, OnOffDirectiveState propagate, Core.ProgramUnitContext unit)
    {
        // §2023:14.8.4.1: the ACTIVATED-element mask is the TurnState folded at the unit's first post-Identification division
        // header line ("which for activated runtime elements shall be before the Environment division").
        int divLine = unit.environmentDivision()?.Start.Line
            ?? unit.dataDivision()?.Start.Line
            ?? unit.procedureDivision()?.Start.Line
            ?? int.MaxValue;
        return new UnitChecking(
            ExternalCheckMask: ExternalMaskAt(turn, divLine),
            // §2023:14.9.4.4 GR3d — folded at the unit's PROCEDURE DIVISION HEADER, never at divLine: the
            // before-Environment-division point is §2023:14.8.4.1's rule for the EC-EXTERNAL conditions ALONE, and §2023:7.3.25.4
            // GR6 / GR8 scope a TURN to the "procedure division headers that follow".
            ArgMismatchChecking: turn.EnabledAtHeader("EC-PROGRAM-ARG-MISMATCH", unit.procedureDivision(), int.MaxValue),
            ExternalDescribe: ExternalDescribe(turn),
            OdoReferenceChecking: OdoReferenceChecking(turn),
            OperandBoundsChecking: OperandBoundsChecking(turn),
            OperandChecking: turn.AnyEnabledBeside(ExceptionCatalog.SizeErrorNames),
            FunctionChecking: turn.AnyEnabled,
            DataConversionChecking: DataConversionChecking(turn),
            // §2023:7.3.21.4 GR1/GR3, folded at the unit's first line (§2023:7.3.21.3 SR1: never inside a compilation unit, so a
            // contained program folds to its container's state). Its IDENTIFICATION DIVISION is the first line: a
            // CONTAINED unit's context is the synthetic one BinderDriver.Reparent builds, whose own Start is null.
            AutomaticPropagation: propagate.IsOnAt(unit.identificationDivision().Start.Line));
    }

    /// <summary>The checking slice of a class definition's OBJECT or FACTORY half: the two group-level gates only. The
    /// activated-element mask, the argument-mismatch gate and automatic propagation are each a METHOD's
    /// (<see cref="Method"/>), since the half activates nothing of its own.</summary>
    public static UnitChecking ClassHalf(TurnState turn) => UnitChecking.None with
    {
        ExternalDescribe = ExternalDescribe(turn),
        OdoReferenceChecking = OdoReferenceChecking(turn),
        OperandBoundsChecking = OperandBoundsChecking(turn),
        OperandChecking = turn.AnyEnabledBeside(ExceptionCatalog.SizeErrorNames),
        FunctionChecking = turn.AnyEnabled,
        DataConversionChecking = DataConversionChecking(turn),
    };

    /// <summary>The checking slice of the method <paramref name="method"/> of the class definition <paramref name="cls"/>.
    /// A PROPERTY accessor SYNTHESIZED from a PROPERTY clause (§2023:13.18.42) has no METHOD-ID in source and so no method
    /// context: its enclosing CLASS-ID line is the query point, since the accessor is part of that definition and has no
    /// source position of its own to disagree with. A written method with no procedure division answers at its METHOD-ID
    /// line (it has no header for a TURN to precede).</summary>
    public static MethodChecking Method(TurnState turn, OnOffDirectiveState propagate, OoMethodSymbol method, OoClassSymbol cls, SourceMap sources)
    {
        var written = method.Origin is OoSymbolOrigin.Source ? sources.Of(method) : null;   // only a written method has a METHOD-ID to ask
        int classLine = sources.Of(cls).Start.Line;
        int idLine = written?.Start.Line ?? classLine;
        int divLine = written is { } mc
            ? (mc.environmentDivision()?.Start ?? mc.dataDivision()?.Start ?? mc.procedureDivision()?.Start ?? mc.Stop).Line
            : classLine;
        return new MethodChecking(
            OoUniversalChecking: turn.EnabledAtHeader("EC-OO-UNIVERSAL", written?.procedureDivision(), idLine),
            ExternalCheckMask: ExternalMaskAt(turn, divLine),
            AutomaticPropagation: propagate.IsOnAt(idLine));
    }

    /// <summary>§2023:14.8.4.1's "enabled in both the activating and activated runtime elements", whose activated half is folded
    /// "before the Environment division": the <see cref="Runtime.ExternalChecks"/> bits of the EC-EXTERNAL conditions the
    /// group's TurnState has enabled at <paramref name="divLine"/>, the element's first division header after its
    /// identification. A program unit and a method both take it, so the two cannot answer the rule differently.</summary>
    private static int ExternalMaskAt(TurnState turn, int divLine)
    {
        int mask = 0;
        foreach (var (name, check) in ExternalConditions.All)
            if (turn.Enabled(name, null, divLine)) mask |= (int)check;
        return mask;
    }

    /// <summary>Any EC-EXTERNAL enabling event anywhere in the group (the zero-scaffolding gate of <see
    /// cref="UnitChecking.ExternalDescribe"/>).</summary>
    private static bool ExternalDescribe(TurnState turn) => ExternalConditions.Names.Any(turn.AnyEnabledFor);

    /// <summary>Any EC-BOUND-ODO enabling event anywhere in the group (§2023:13.18.38.4 GR7).</summary>
    private static bool OdoReferenceChecking(TurnState turn) => turn.AnyEnabledFor("EC-BOUND-ODO");

    /// <summary>Any EC-DATA-CONVERSION enabling event anywhere in the group (docs/CONFORMANCE.md DOC-A.1-31).</summary>
    private static bool DataConversionChecking(TurnState turn) => turn.AnyEnabledFor("EC-DATA-CONVERSION");

    /// <summary>Any enabling event anywhere in the group for a condition the bounds of an operand set: its subscripts (§2023:8.4.2.3.4 GR2), its
    /// reference modification (§2023:8.4.3.3.4 GR5c), its occurs-depending table (§2023:13.18.38.4 GR7).</summary>
    private static bool OperandBoundsChecking(TurnState turn) =>
        OdoReferenceChecking(turn) || turn.AnyEnabledFor("EC-BOUND-SUBSCRIPT") || turn.AnyEnabledFor("EC-BOUND-REF-MOD");
}
