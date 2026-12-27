// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Values;

namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary>One operand's position in ISO §2023:14.9.25.3 Table 16: the axes the table actually keys on, which are
/// finer than <see cref="PicCategory"/>. Alphabetic and alphanumeric-edited are separate rows/columns there but
/// share <see cref="PicCategory.Alphanumeric"/> here, and the numeric row splits on integer-vs-noninteger.</summary>
/// <param name="Category">The §2023:8.5.2.1 category.</param>
/// <param name="IsAlphabetic">PIC A (Table 16's Alphabetic row and column).</param>
/// <param name="IsEdited">Carries an edit mask: the Alphanumeric-edited and National-edited rows, which Table 16
/// prints separately from their plain categories. Both columns pair the edited form with the plain one
/// ("Alphanumeric-edited, Alphanumeric" and "National, National-edited"), which is why only the rows read this.</param>
/// <param name="IsNonInteger">A numeric operand with digits right of the decimal point, Table 16 splits the
/// numeric row into Integer and Noninteger and they differ in three columns.</param>
/// <param name="IsRefused">The operand is an item whose description was already refused (<see cref="PicInfo.IsRecovery"/>),
/// or a literal its edition gate refused (<see cref="BoundStringLiteral.IsRefused"/>): its <paramref name="Category"/> is not
/// a category the program's edition gives it, so it is no heading of the table and no MOVE involving it is refused by
/// Table 16.</param>
/// <param name="IsIndex">The operand is of class index, which §2023:14.9.25.3 SR1 bars from a MOVE and the table has no
/// heading for.</param>
public readonly record struct Table16Operand(
    PicCategory Category, bool IsAlphabetic = false, bool IsEdited = false, bool IsNonInteger = false, bool IsRefused = false,
    bool IsIndex = false)
{
    /// <summary>The one mapping of these axes to the table's printed headings (<see cref="Table16Category"/>), which
    /// the one table reads (<see cref="MoveValidity.Table16Refusal"/>, in the runtime because §2023:9.3.6 match rule 7 asks
    /// it at run time too). The alphabetic rider wins over an edit mask (a PIC A item is Table 16's
    /// Alphabetic row and column whatever else it carries); a group, every class SR1 governs (class index is one, <see cref="IsIndex"/>, whatever storage category its item has) and a refused description (<see cref="IsRefused"/>) are no heading.</summary>
    public Table16Category Heading => IsRefused || IsIndex ? Table16Category.None : Category switch
    {
        PicCategory.Alphanumeric => IsAlphabetic ? Table16Category.Alphabetic
            : IsEdited ? Table16Category.AlphanumericEdited : Table16Category.Alphanumeric,
        PicCategory.National => IsEdited ? Table16Category.NationalEdited : Table16Category.National,
        PicCategory.Numeric => IsNonInteger ? Table16Category.NumericNoninteger : Table16Category.NumericInteger,
        PicCategory.NumericEdited => Table16Category.NumericEdited,
        PicCategory.Boolean => Table16Category.Boolean,
        _ => Table16Category.None,
    };

    /// <summary>The Table-16 position of a described item, its own picture, or a bit / national group's as-if
    /// picture (§2023:13.18.29.4 GR1b/GR2b: a national group is Table 16's NATIONAL row, never the GR4 group
    /// exemption); an alphanumeric group is the GR4 conversion-free copy. A level-66 THROUGH item is one of those groups
    /// (§2023:13.18.45.4 GR2: "data-name-1 defines an alphanumeric group item"), although its entry carries the composed PICTURE of the
    /// characters it spans.</summary>
    public static Table16Operand Of(DataItem item) =>
        item.Renames is { IsAlias: false } || item.OperandPic is not { } p ? new Table16Operand(PicCategory.Group) : Of(p);

    /// <summary>The Table-16 position of a PICTURE: the one reading of its axes, for an item (<see cref="Of(DataItem)"/>)
    /// and for the entry whose description exists only as an analysed PICTURE (a report group entry's subject,
    /// <c>MoveTable16.NumericSenderRefusal</c>).</summary>
    public static Table16Operand Of(PicInfo p) =>
        new(p.Category, p.IsAlphabetic, p.EditMask is not null || p.LocaleEdit is not null,
            p.Category is PicCategory.Numeric && (p.IsFloat || p.Scale > 0), IsRefused: p.IsRecovery, IsIndex: p.Usage is Usage.Index);

    /// <summary>The Table-16 position of a place, the entry every MOVE/INVOKE crossing must use, because a
    /// reference-modified view carries only part of the inner item's finer flags: §2023:8.4.3.3.4
    /// GR6 gives the unique data item "the same class, category, and usage as that defined for identifier-1"
    /// except the exhaustive lettered rewrites, alphanumeric-edited → alphanumeric, national-edited → national,
    /// numeric / numeric-edited → alphanumeric or national, so a view is never edited and never numeric (
    /// <c>MOVE AE-ITEM(1:2) TO a-boolean</c> is alphanumeric → boolean "Yes", refused), but it is
    /// still alphabetic over a PIC A item and boolean over a boolean one (GR2's
    /// "as if redefined … alphanumeric" governs the ref-mod operation, not the result, the 85 lineage kept the
    /// two rules apart, so <c>MOVE A-ITEM(1:2) TO a-boolean</c> and <c>MOVE B4(1:1) TO PIC 9</c> are the "No"
    /// cells their unsliced twins are). The category routes through the one GR6 reader
    /// (<see cref="RefModPlace.CategoryOf"/>) and the alphabetic rider reads the inner PICTURE; a ref-mod view
    /// over a GROUP is an elementary alphanumeric item (GR6's lead sentence), never Group-exempt.</summary>
    public static Table16Operand Of(Place p) => p switch
    {
        RefModPlace rm => new Table16Operand(rm.Category, IsAlphabetic: rm.Inner.Item.Pic is { IsAlphabetic: true }),
        _ => Of(p.Item),
    };

    /// <summary>The antecedent of ISO §2023:14.9.25.3 SR8 ("a data item described with usage binary-char, binary-short, binary-long, or
    /// binary-double"): the one reading of it, which the universal crossing's description carries too
    /// (<see cref="ItemDescriptions"/>, <see cref="ActivationDescription.BinaryWidth"/>).</summary>
    public static bool IsBinaryWidth(DataItem item) =>
        item.Pic is { } p && UsageFamilies.IsFixedWidthBinary(p.Usage);

    /// <summary>The <c>--permissive</c> reading of a position: the leniencies GnuCOBOL
    /// extends: a numeric-typed function treated as the Integer row (its literal
    /// text moves to a character receiver) and a reference-modified view read as plain alphanumeric (an alphabetic
    /// slice loses its row). Never the strict axis; the caller warns when only this reading admits the move.</summary>
    public static Table16Operand Lenient(Table16Operand op, bool isFunction, bool isRefModView) =>
        op with
        {
            IsNonInteger = op.IsNonInteger && !isFunction,
            IsAlphabetic = op.IsAlphabetic && !isRefModView,
        };
}
