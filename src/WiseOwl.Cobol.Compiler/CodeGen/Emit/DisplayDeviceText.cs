// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.CodeGen.Emit;

/// <summary>⛔ THE ONE HOME OF DISPLAY'S GR1 DEVICE FORM (kb/Work PB6285; docs/rearchitecture/DESIGN-architecture-review.md §8.3, census
/// R0-0065), with <see cref="FunctionDeviceText"/> beside it for a numeric function's returned value: what <c>--numeric-display</c>
/// selects for an operand of a DISPLAY statement, and for no other statement.</summary>
internal static class DisplayDeviceText
{
    /// <summary>⛔ DISPLAY'S GR1 DEVICE CONVERSION of one operand (ISO §2023:14.9.11.4 GR1 — "Any conversion of data required
    /// between literal-1 or the data item referenced by identifier-1 and the device is defined by the implementor";
    /// Annex A.1 item 56, docs/CONFORMANCE.md DOC-A.1-56; kb/Work PB3505, owner decision PB3467). A fixed-point numeric
    /// ELEMENTARY item under <see cref="NumericDisplayForm.Decimal"/> shows its value with the decimal point at the scale
    /// and a signed item's leading sign (<c>CobolNum.DisplayDecimal</c>), the form of the program's decimal separator;
    /// under <see cref="NumericDisplayForm.Digits"/> it is the digit image. The returned value of a numeric FUNCTION is a
    /// temporary data item (§2023:15.4) and shows by the description its function gives it under <c>decimal</c>
    /// (<see cref="FunctionDeviceText"/>, DOC-A.1-92, kb/Work PB3514); under <c>digits</c> it keeps DOC-A.1-92's literal form.
    /// Every other operand — an alphanumeric or edited item, a group (its storage image), a float, a literal, a figurative —
    /// is <see cref="OperandText.AsTransferString"/>'s, whatever the option says.
    /// <para>⛔ DISPLAY ONLY. <see cref="OperandText.AsString"/> serves MOVE and the other character uses of a numeric item, whose
    /// results §2023:14.9.25.4 GR6 fixes, and keeps the digit image there; this method is the one place the option is read.</para></summary>
    public static string Of(BoundOperand op, NumericRenderer num, NumericDisplayForm form, string context) =>
        form is NumericDisplayForm.Decimal
        && op is BoundFieldOperand { Place: { Item.IsGroup: false, Item.Pic: { Category: PicCategory.Numeric, IsFloat: false } } and not RefModPlace } field
            ? OperandText.FieldDeviceImage(field.Place, num.UnitDecimalPointIsComma)
        // A numeric FUNCTION's returned value is a temporary data item (§2023:15.4) with an implementor-defined description (§2023:15.4.1),
        // shown by the description GnuCOBOL gives it (FunctionDeviceText, DOC-A.1-92; kb/Work PB3514). Under `digits` it keeps
        // DOC-A.1-92's literal form, like every operand the option leaves alone.
        : form is NumericDisplayForm.Decimal && FunctionDeviceText.Of(op, num) is { } function
            ? function
            : OperandText.AsTransferString(op, num, context);
}
