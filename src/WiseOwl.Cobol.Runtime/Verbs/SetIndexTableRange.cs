// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Exceptions;
using WiseOwl.Cobol.Runtime.Values.Tables;

namespace WiseOwl.Cobol.Runtime.Verbs;

/// <summary>
/// The COBOL-2002 table range of a SET of an index-name. COBOL-2002 makes an occurrence number outside the
/// table an invalid subscript of the SET statement (§2002:14.8.35.3 GR2a.1 for Format 1, GR3b for Format 2): the EC-BOUND-SUBSCRIPT
/// exception condition of §2002:8.4.1.2.3 GR2, the SET unsuccessful and the index unchanged. COBOL-2014 and later state the
/// implementor index range alone (<see cref="CobolIndex"/>), so the emitter calls this only where
/// <see cref="DialectBehavior.SetIndexOutsideTableStored"/> is not active. It is a statement's raise-and-decide, so it lives above the
/// values layer, which names no exception engine of its own: it raises through <see cref="ExceptionEngine"/> and
/// stores through <see cref="CobolIndex"/>.
/// </summary>
[GeneratedCodeCallable]
public static class SetIndexTableRange
{
    /// <summary>The COBOL-2002 table-range arm of SET format 1: the occurrence number an arithmetic-expression
    /// landed as is "a subscript … as described in 8.4.1.2" only inside 1 through <paramref name="highest"/>, the highest
    /// permissible occurrence number (§2002:14.8.35.3 GR2a.1, §2002:8.4.1.2.3 GR2); outside it the EC-BOUND-SUBSCRIPT exception
    /// condition exists, "the execution of the SET statement is unsuccessful and the content of the receiving operand is
    /// unchanged". <see langword="false"/> is that unsuccessful leg. With checking for EC-BOUND-SUBSCRIPT not enabled the 2002
    /// outcome is implementor-defined (§2002:B.1 item 51; determination D-SET-INDEX-UNCHECKED): the value is stored, so this
    /// returns <see langword="true"/> there. Emitted only where <see cref="DialectBehavior.SetIndexOutsideTableStored"/> is not active;
    /// later editions state the implementor index range alone (<see cref="CobolIndex.Accept"/>).</summary>
    /// <param name="occurrence">The occurrence number the SET statement gives.</param>
    /// <param name="highest">The highest permissible occurrence number of the table.</param>
    /// <param name="detail">The words that name the statement and the index in the message.</param>
    [GeneratedCodeCallable]
    public static bool WithinTable(long occurrence, long highest, string detail)
    {
        if (CobolTable.Permissible(occurrence, highest)) return true;
        RunUnit.Current.Exceptions.RaiseIfEnabled(CheckedCondition.BoundSubscript, OutsideTableDetail(occurrence, highest, detail, "§2002:14.8.35.3 GR2a.1"));
        return !RunUnit.Current.Exceptions.IsChecked(CheckedCondition.BoundSubscript);
    }

    /// <summary>The COBOL-2002 table-range arm of SET Format 2: the index incremented (UP BY) or decremented
    /// (DOWN BY) is "a valid subscript for the table" or "the EC-BOUND-SUBSCRIPT exception condition is set to exist, the execution
    /// of the SET statement is unsuccessful, and the content of the receiving operand is unchanged" (§2002:14.8.35.3 GR3b),
    /// so with checking enabled this returns <paramref name="index"/> itself on that leg. With checking not enabled the outcome is
    /// implementor-defined and this is <see cref="CobolIndex.Augment"/> (D-SET-INDEX-UNCHECKED). PERFORM VARYING and SEARCH, which the
    /// 2002 text gives no such rule, keep calling <see cref="CobolIndex.Augment"/> alone.</summary>
    /// <param name="index">The occurrence number the index has.</param>
    /// <param name="amount">The number of occurrences to move by.</param>
    /// <param name="down">True for DOWN BY, false for UP BY.</param>
    /// <param name="highest">The highest permissible occurrence number of the table.</param>
    /// <param name="detail">The words that name the statement and the index in the message.</param>
    [GeneratedCodeCallable]
    public static long AugmentWithinTable(long index, Int128 amount, bool down, long highest, string detail)
    {
        Int128 r = down ? (Int128)index - amount : (Int128)index + amount;
        if (RunUnit.Current.Exceptions.IsChecked(CheckedCondition.BoundSubscript) && (r < 1 || r > highest))
        {
            RunUnit.Current.Exceptions.RaiseIfEnabled(CheckedCondition.BoundSubscript, OutsideTableDetail(r, highest, detail, "§2002:14.8.35.3 GR3b"));
            return index;
        }
        return CobolIndex.Augment(index, amount, down, detail);
    }

    private static string OutsideTableDetail(Int128 occurrence, long highest, string detail, string rule) =>
        $"{detail} — the occurrence number {occurrence} is outside 1..{highest} (ISO {rule} / §2002:8.4.1.2.3 GR2)";
}
