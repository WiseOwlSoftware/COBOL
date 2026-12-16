// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Lowering.Roslyn;

namespace WiseOwl.Cobol.Lowering.Verbs;

using static WiseOwl.Cobol.Lowering.Emit.EmitText;

/// <summary>THE ONE ELEMENTARY MOVE CONVERSION (DESIGN-architecture-review §8.3): the C# expression a sending operand
/// converts to when stored into an elementary receiver, <see cref="ConvertSource"/>, with the receiving half of a character store
/// (<see cref="CharacterStore"/>), the characters a sender delivers (<see cref="SendingCharacters"/>), the number a fill sends
/// (<see cref="AllLiteralNumber"/>, <see cref="FillNumber"/>) and the image a group sender gives a printable item
/// (<see cref="GroupSenderImage"/>). The MOVE statement (<see cref="MoveEmitter"/>), INITIALIZE (through it), the Report Writer, INVOKE
/// and CALL (<see cref="MovedRecordBuilder"/>) all call it by this name, so a rule of §2023:14.9.25.4 GR6 is written once. The report's
/// implicit COMPUTE reaches the rounding and the raising store through <see cref="ConvertSource"/>'s explicit options, which no MOVE passes.</summary>
internal sealed class ElementaryMoveConverter(EmitContext ctx, NumericRenderer num)
{
    /// <summary>⛔ THE CHARACTERS AN ELEMENTARY MOVE DELIVERS TO A CHARACTER RECEIVER — alphanumeric,
    /// alphanumeric-edited, national, national-edited, numeric-edited (the GR5 alphanumeric-sender read aside) and
    /// boolean, whole item or reference-modified slice. ISO §2023:14.9.25.4 GR6a: "If the sending
    /// operand is described as being signed numeric, the operational sign is not moved; if the operational sign
    /// occupies a separate character position, that character is not moved and the size of the sending operand is
    /// considered to be one less than its actual size." GR6's own lead sentence performs the alphanumeric-to-national
    /// conversion "before any alignment" (here the D-N4 character correspondence, so the characters are the
    /// same), and the receiving half then aligns them. Written once so the receivers cannot disagree about the
    /// sign. The receiver is the figurative constant's context (§2023:8.3.3.6.4 GR1), so a HIGH-VALUE or LOW-VALUE sent to a national
    /// receiver of any width, a dynamic-length one included, is the national sequence's (GR6, GR7).</summary>
    internal string SendingCharacters(BoundOperand source, DataItem receiver) => SendingCharacters(source, MoveClassifier.CharacterContext(receiver));

    /// <summary><see cref="SendingCharacters(BoundOperand, DataItem)"/> into a place: a reference-modified slice's context is its own class.</summary>
    internal string SendingCharacters(BoundOperand source, Place receiver) => SendingCharacters(source, MoveClassifier.CharacterContext(receiver));

    private string SendingCharacters(BoundOperand source, PicCategory context) =>
        OperandText.AsString(source, num, deSign: true, characterCategory: context);

    /// <summary>⛔ THE NUMERIC VALUE A FILL SENDS to a numeric or numeric-edited receiver — a digit-only <c>ALL "literal"</c> at every
    /// edition, and at every edition a HIGH-VALUE, LOW-VALUE or QUOTE whose character is a digit (a PROGRAM COLLATING
    /// SEQUENCE can make LOW-VALUE "5") — the one place the repeated string becomes a number, so the receiver's category and the
    /// edition's rule are decided once (the figurative being the same
    /// repeated string of one character as the ALL literal); <see langword="null"/> for any other source, which
    /// <c>MoveEmitter.FigurativeToNumericImageStore</c> then fills. §1985:VI.6.19.4 GR3 puts every figurative constant but ZERO and
    /// SPACE in category alphanumeric, so the 1985 arm below is the same for the figurative as for the ALL literal; a fill
    /// of a character that is no digit sends no number, and the value of a numeric item holding it is the implementor's.
    /// From 2002 a figurative constant is replicated in an unsigned integer of the receiver's DIGIT count (§2002:14.8.24.3
    /// GR4b, §2014:14.9.24.3 GR6d.3.b), so into <c>PIC 9(3)V99</c> LOW-VALUE "5" is 55555, stored 555.00; the
    /// ALL literal's 2002 question is separate. The string is repeated to a length by
    /// §2023:8.3.3.6.4 GR2 and the digit string it makes is a number by the move's own rule, and the two editions' texts differ in
    /// both lengths and what the number is:
    /// <list type="bullet">
    /// <item>COBOL-85: the string is repeated "until the size of the resultant string is greater than or equal to the number of
    /// character positions in the associated data item" (§1985:IV.4.2.2.2.3), so a SIGN SEPARATE item counts its sign position
    /// and a numeric-edited item every position of its picture, the decimal point and the insertion characters included;
    /// the figurative constant belongs to category alphanumeric (§1985:VI.6.19.4 GR3), and "data is moved as if the sending
    /// operand were described as an unsigned numeric integer" (§1985:VI.6.19.4 GR4 b 3), aligned "by decimal point"
    /// (GR4 b), so the digits are an INTEGER — <c>ALL "12"</c> into <c>PIC 9(3)V99</c> holds 121.00, exactly as the nonnumeric
    /// literal "12121" does, and into <c>PIC ZZ9.99</c> the integer 121212 edits as 212.00.</item>
    /// <item>COBOL-2002 on: "the number of digits is the same as the number of digits in the receiving operand ... If the
    /// receiving item is not an integer, the number of digits includes both those to the right and the left of the decimal
    /// point" (§2023:14.9.25.4 GR6 d 3 b), so the digits span the receiver's digit positions at its scale (for example
    /// <c>ALL "12"</c> into <c>PIC 9(3)V99</c> holds 121.21).</item>
    /// </list>
    /// A numeric-edited receiver is EDITED in both (§2023:14.9.25.4 GR6), through the numeric arm that edits a numeric sender
    /// - the image of the repeated characters was never an edited value. Up to 18 digit positions fold to a native
    /// <c>long</c>; more (COBOL-2002+ wide receivers, ISO §2023:8.3.3.3.2, and a 1985 edited picture) decode through the ONE
    /// deterministic digit decode (<c>FromAlphanumeric</c>, Int128 — numeric design D1).</summary>
    private NumX? AllLiteralNumber(BoundOperand source, DataItem target) => FillNumber(ctx, source, target) is { } fill
        ? fill.Digits.Length <= ArithmeticEmitter.LongDigits
            ? new NumX($"{long.Parse(fill.Digits)}L", fill.Scale)
            : new NumX(RuntimeApi.NumDigitMagnitude(CsLiteral(fill.Digits)), fill.Scale)
        : null;

    /// <summary>The unsigned digit string a fill sends to <paramref name="target"/> and the scale it is aligned at (<see cref="AllLiteralNumber"/>'s rule, whose
    /// documentation states it), or <see langword="null"/> when the fill sends no number: the one decision the text rendering and the numeric MOVE's nodes
    /// (<see cref="NumericMove"/>, kb/Work PB6872) both read. Up to 18 digits are a <c>long</c>; more are decoded by <c>CobolNum.DigitMagnitude</c>.</summary>
    internal static (string Digits, int Scale)? FillNumber(EmitContext ctx, BoundOperand source, DataItem target)
    {
        // WHETHER the fill sends a number, and its digits, are the bound fact (MoveClassifier.SendsNumber through
        // FillNumberDigits); this renders it.
        if (target.OperandPic is not { } pic || MoveClassifier.FillNumberDigits(source, target) is not { } literal) return null;
        bool level1985 = !DialectBehaviors.IsActive(DialectBehavior.FillNumberSpansReceiverDigits, ctx.Data.DialectLevel);
        bool edited = pic.Category is PicCategory.NumericEdited;
        // A figurative constant is an unsigned INTEGER at every edition (the 1985 character-position width, the 2002+ digit
        // count: §2002:14.8.24.3 GR4b, §2014:14.9.24.3 GR6d.3.b), aligned by decimal point; the ALL literal
        // of 2002+ spreads its digits over the receiver's scale.
        bool integerSender = level1985 || source is BoundFigurative;
        int width = level1985
            ? edited ? pic.Length : pic.ZonedWidth
            : edited ? pic.DigitPositions : pic.Digits;
        // The ONE receiver-scale rule (PicInfo.ReceiverScale): a masked edited receiver's is its mask's, a
        // LOCALE or numeric receiver's its PIC scale. An integer sender has scale 0.
        int scale = integerSender ? 0 : pic.ReceiverScale();
        return (EmitText.RepeatToWidth(literal, Math.Max(width, 1)), scale);
    }

    /// <summary>True when a MOVE source carries a NUMERIC VALUE for the §2023:14.9.25.4 GR5 editing path into a
    /// numeric-edited receiver: a numeric literal/expression, figurative ZERO, a numeric data item, OR a
    /// numeric-EDITED data item (GR5 + GR6d.1 — a numeric-edited sender is DE-EDITED to its numeric value, which may be
    /// signed, before being re-edited into the receiver mask). A plain alphanumeric source is NOT numeric — it moves
    /// as characters (the §2023:14.9.25.3 Table-16 unsigned-integer edit at the fall-through arm).</summary>
    private bool IsNumericOperand(BoundOperand source, DataItem target) => source switch
    {
        BoundNumericLiteral or BoundComputedOperand => true,
        BoundFigurative { Kind: 'Z' } => true,
        BoundFigurative or BoundAllLiteral => MoveClassifier.SendsNumber(source, target),   // a fill whose characters are digits
        BoundFieldOperand f => f.Place.Item.Pic?.Category is PicCategory.Numeric or PicCategory.NumericEdited,
        _ => false,
    };

    /// <summary>⛔ THE RECEIVING HALF OF AN ELEMENTARY MOVE OF CHARACTERS — the store of
    /// <paramref name="chars"/> (a C# string expression holding the sending operand's characters, its operational sign
    /// already dropped, §2023:14.9.25.4 GR6a) into an elementary receiver of <paramref name="target"/>'s non-numeric
    /// description, at <paramref name="width"/> (the PICTURE length, or an ANY LENGTH receiver's runtime length). ONE
    /// place for both the MOVE statement (<see cref="ConvertSource"/>) and §2023:14.2.3 GR9's record at the activation boundary
    /// (<see cref="MovedRecordBuilder.MovedRecord"/>), so a receiving rule cannot be taught to one and not the other:
    /// <list type="bullet">
    ///   <item>a DYNAMIC-LENGTH receiver takes the characters whole (§2023:8.5.1.10.4 — <see cref="ReceivingStore.Characters"/>);</item>
    ///   <item>an alphanumeric-edited or national-edited one edits them by simple insertion (§2023:13.18.40.5 Table 7), the mask
    ///     AND the item's EDITING rules from the one PicInfo;</item>
    ///   <item>a NUMERIC-EDITED one reads them as an unsigned integer and edits it (§2023:14.9.25.4 GR5 — NC104A MOVE-TEST-F1-39:
    ///     "12345" → $12,345.00);</item>
    ///   <item>an ALPHANUMERIC or NATIONAL one aligns them (§2023:14.6.8: left-justified, space-filled, a JUSTIFIED one
    ///     right-justified — §2023:13.18.32; the national substrate is the character one under the D-N4 correspondence);</item>
    ///   <item>a BOOLEAN one CONVERTS each character ('1' to boolean one, every other character to zero — determination
    ///     D-B5: §2023:14.6.8.6 transfers "after any necessary conversion" and no rule names the conversion
    ///     of a character that is not a boolean one) and then pads and left-fills with boolean ZEROS (§2023:14.6.8.6;
    ///     JUSTIFIED §2023:13.18.32.4 GR2), so DISPLAY of the item and the boolean operators over it agree.</item>
    /// </list></summary>
    internal string CharacterStore(DataItem target, string chars, string width)
    {
        if (target.IsDynamicLength) return ReceivingStore.Characters(target, chars, "");
        var pic = target.OperandPic!;
        if (pic.IsCharacterEdited) return RuntimeApi.EditFormatSimpleInsertion(chars, pic);
        switch (pic.Category)
        {
            case PicCategory.NumericEdited:
            {
                string unsignedInt = RuntimeApi.NumFromAlphanumeric(chars, sending: true);
                return RuntimeApi.EditFormatFor(pic, new NumX(unsignedInt, 0), unsignedInt, "0",
                    ArithmeticEmitter.BwzFlag(target) + ctx.EditCfg(pic));
            }
            case PicCategory.Boolean:   // converts, then fits (D-B5): the ONE boolean store, StrStoreBoolean
                return RuntimeApi.StrStoreBoolean(chars, width, target.Justified);
            case PicCategory.Alphanumeric or PicCategory.National:
                return ReceivingStore.Characters(target, chars, width);
            default:
                throw new InvalidOperationException(
                    $"ElementaryMoveConverter.CharacterStore: a {pic.Category} receiver is not a character receiver ({target.CobolName})");
        }
    }

    /// <summary>⛔ THE IMAGE A GROUP SENDER GIVES A PRINTABLE ITEM. A report SOURCE identifier-1 "specifies the
    /// sending data item of the implicit MOVE statement" (§1985:XIII.3.18.3 SR2; §2023:13.18.53.4 GR1), and "any move that is
    /// not an elementary move is treated exactly as if it were an alphanumeric to alphanumeric elementary move, except that
    /// there is no conversion of data" (§1985:VI.6.19.4 GR5), so a group sender is never converted by the receiver's category:
    /// SOURCE a group holding <c>4X7</c> over <c>PIC 999</c> prints <c>4X7</c>, as <c>MOVE G TO N3</c> stores it. This is the
    /// character image <see cref="MoveEmitter"/>'s group-to-elementary store stores for a fixed-length receiver — the sending image fitted
    /// to the item's storage area (§2023:14.6.8), then decoded from that area by <see cref="ReceivingStore.StorageCharacters"/> —
    /// stopping short of the store because a printable item has no storage: the characters ARE the printed field. Callers ask
    /// <see cref="MoveClassifier.IsGroupSender"/> first; <see cref="ConvertSource"/> is the elementary-sender conversion.</summary>
    public string GroupSenderImage(BoundOperand source, DataItem target)
    {
        string positions = $"{ReceivingStore.StoragePositions(target)}";
        string area = ReceivingStore.Characters(target,
            StorageImage.GroupMoveSender(source, num, "group MOVE into"), ReceivingStore.StorageBytes(target, positions));
        return ReceivingStore.StorageCharacters(target, area, positions);
    }

    /// <summary>The C# expression a MOVE source converts to when stored into <paramref name="target"/>.
    /// <paramref name="runtimeWidth"/> — the receiver's RUNTIME character count expression for an ANY LENGTH
    /// receiver (ISO §2023:13.18.2.4 GR1: the item behaves as n repetitions of its picture symbol where n is the
    /// activating argument's length, so a MOVE stores at the CARRIER's current length, never Pic.Length=1);
    /// null (every other receiver) keeps the compile-time width.</summary>
    /// <param name="rounding">The ROUNDING MODE of the transfer. A MOVE never passes it — §2023:14.6.8.2 GR4's
    /// alignment truncates by rule — and the default therefore preserves that. The ONE caller that does is the
    /// REPORT SECTION's implicit COMPUTE: §2023:13.18.53.4 GR2 ("If the ROUNDED phrase is specified, the implicit
    /// COMPUTE statement has the corresponding ROUNDED phrase") and §2023:13.18.54.4 GR4 ("the content of the sum
    /// counter is computed according to the general rules for the COMPUTE statement with the ROUNDED phrase").
    /// A rounded implicit transfer is still THIS conversion — the receiver's PICTURE governs the store either
    /// way — so the mode is threaded rather than a second conversion written.</param>
    /// <param name="raiseOnSizeError">The RAISING final transfer of that same implicit COMPUTE, when the statement that
    /// presents the item has EC-SIZE-TRUNCATION checking enabled: §2023:14.7.5's no-phrase rule 4 ("if the
    /// result of the arithmetic statement is a value further from zero than permitted for the associated resultant data
    /// item, the EC-SIZE-TRUNCATION exception condition is set to exist") and rule 5 (the PROHIBITED-inexact value). Each
    /// numeric arm then lands through its CHECKED form and its Try store — the forms the arithmetic statement's store
    /// takes under checking (<c>ArithmeticEmitter.StoreArith</c>) — and a failed store throws the condition as a
    /// <c>CobolSizeError</c>, the expression-position shape <c>CobolNum.StoreOrRaise</c> already gives the fixed-point
    /// arm. A MOVE never passes it (§2023:14.6.8.2 GR4 truncates by rule, and MOVE is not in §2023:14.7.5's list of statements the
    /// size error condition may occur as a result of). It governs the receivers an implicit COMPUTE can have — numeric
    /// and numeric-edited (§2023:13.18.53.3 SR3) — and nothing else. It is the FINAL TRANSFER only: the operations that develop
    /// the result take the checked kernels from the render's own checking state (<c>NumericRenderer.Taken</c>, from <c>EcState.EnabledChecks</c>, which the
    /// report compose sets for its checked render — <c>ReportWriterEmitter.UnderPresentingChecking</c>), as every other
    /// receiver-less render does.</param>
    public string ConvertSource(BoundOperand source, DataItem target, string? runtimeWidth = null,
        CobolRounding rounding = CobolRounding.Truncation, bool raiseOnSizeError = false)
    {
        var pic = target.OperandPic!;   // an elementary receiver's picture, or a bit / national group's as-if picture (D20)
        // The figurative's CATEGORY is the receiver's character context — §2023:14.9.25.4 GR7 Table 17, i.e. its Table 2
        // CLASS: a numeric-edited USAGE NATIONAL receiver makes HIGH-/LOW-VALUE NATIONAL.
        // A DYNAMIC LENGTH receiver (ISO §2023:8.5.1.10.4 / §2023:13.18.19): store the sender's DISPLAY image, replacing the
        // old content, with the new length = the SENDING length TRUNCATED ON THE RIGHT to the LIMIT and NO padding
        // (the minimum length is zero, §2023:13.18.19.4 GR1). A figurative constant OTHER THAN `ALL literal` has a
        // sending length of ONE character (§2023:8.3.3.6.4 GR3b) — so MOVE SPACE/ZERO/HIGH-VALUE/… each store a single
        // fill character (length 1), never length 0; a zero-length literal "" is a BoundStringLiteral whose AsString
        // is "" (length 0 — honoring §2023:14.9.25.4 GR2's NOT-SPACE-substituted rule for the dynamic-length receiver).
        // AsString already renders every source correctly (a figurative as new string(fill,1)), so the general
        // DynStore path is exhaustive. A PIC X/N dynamic-length item carries no edit mask, so this precedes the
        // fixed-width figurative/ALL and numeric-edited paths below.
        if (target.IsDynamicLength)   // the ONE elementary character receiving store owns §2023:8.5.1.10.4
            return CharacterStore(target, SendingCharacters(source, target), "");
        string wN = runtimeWidth ?? pic.Length.ToString();   // the string-category store width (§2023:13.18.2.4 GR1)
        // ⛔ A WHOLE-WIDTH FILL GOES THROUGH THE EDITOR, NEVER AROUND IT, when the receiver edits. §2023:8.3.3.6.4 GR2
        // and §2023:14.9.25.4 GR6 are two different steps and both apply: the figurative / ALL-literal source is first
        // repeated "until the size of the resultant string is greater than or equal to the number of character
        // positions in the associated data item", and THEN the move performs "any editing specified for … the
        // receiving data item", so an INSERTION position still takes its own character — `MOVE SPACES TO
        // PIC XX/XX` yields `  /  ` (NIST NC223A INI-TEST-GF-1) and `MOVE ALL "X"` yields `XX/XX`. The two guards
        // below therefore share ONE predicate, PicInfo.IsCharacterEdited, and defer to the switch's edited arm.
        // (A guard naming only the ALPHANUMERIC half would turn `MOVE SPACE TO PIC NN0NN` into five spaces where the zero
        // must survive, and a guard naming neither would store `XXXXX` for `MOVE ALL "X" TO PIC XX/XX`. One rule, two call sites.)
        // The OTHER exception is figurative ZERO into a numeric-edited receiver, which is the numeric value 0
        // EDITED into the mask ('ZZ9.99' shows '  0.00', not a zero-fill).
        if (source is BoundFigurative f && pic.Category is not PicCategory.Numeric
            && !(f.Kind is 'Z' && pic.Category is PicCategory.NumericEdited) && !pic.IsCharacterEdited
            && AllLiteralNumber(source, target) is null)   // a digit fill into a numeric-edited receiver is a value to edit
            // Category-aware fill: a national/boolean receiver's HIGH/LOW-VALUE reads its OWN sequence — the
            // explicit national PCS extremes when declared, else the D-N3 pin — never the ALPHANUMERIC
            // program collating sequence's extreme (§2023:8.3.3.6.4 GR6/GR7 over the national sequence).
            return $"new string({FigurativeLiterals.Literal(MoveClassifier.FillFor(f, target))}, {wN})";
        // ALL "literal" repeats the literal to the receiver width (ISO §2023:8.3.3.6.4 GR2). An ANY LENGTH
        // receiver's width exists only at runtime — repeat at runtime, then width-fit (§2023:13.18.2.4 GR1).
        // (A digit-only ALL into a numeric-EDITED receiver is a numeric value to edit, never the image: AllLiteralNumber.)
        if (source is BoundAllLiteral a && pic.Category is not PicCategory.Numeric && !pic.IsCharacterEdited
            && AllLiteralNumber(source, target) is null)
            return runtimeWidth is null
                ? CsLiteral(EmitText.RepeatToWidth(a.Literal, pic.Length))
                : RuntimeApi.StrStore(RuntimeApi.StrRepeat(CsLiteral(a.Literal), runtimeWidth), runtimeWidth);

        // ⭐ THE EDITED CHARACTER CATEGORIES — alphanumeric-edited and national-edited — take ONE arm, ABOVE the
        // per-category switch, because §2023:13.18.40.5 Table 7 gives them ONE type of editing between them ("Simple
        // insertion") and nothing else. Hoisting it here rather than writing a `case` per category is the point:
        // a case list is what the ACCEPT, STRING and MOVE arms each grew with only the alphanumeric half in it,
        // leaving a national-edited receiver with no renderer at all. ISO §2023:14.9.25.4 GR6 makes
        // the editing part of every valid elementary move, and GR6 a) the alignment: "When an alphanumeric,
        // alphanumeric-edited, national, or national-edited data item is a receiving operand, alignment and any
        // necessary space filling shall take place as defined in 14.6.8".
        if (pic.IsCharacterEdited)
        {
            // A figurative or ALL-literal source supplies the fill §2023:8.3.3.6.4 GR2 computes — repeated to the
            // receiver's size — as the EDIT's sending characters, which the data positions then consume in
            // order while each insertion position takes its own character. The figurative fill is the
            // CATEGORY-AWARE one, so a national-edited receiver's HIGH/LOW-VALUE reads the national sequence
            // (§2023:8.3.3.6.4 GR6/GR7), exactly as the whole-width guard above does.
            string aeSrc = source switch
            {
                BoundFigurative ff =>
                    $"new string({FigurativeLiterals.Literal(MoveClassifier.FillFor(ff, target))}, {pic.Length})",
                BoundAllLiteral al => CsLiteral(EmitText.RepeatToWidth(al.Literal, pic.Length)),
                _ => SendingCharacters(source, target),
            };
            return CharacterStore(target, aeSrc, wN);
        }

        switch (pic.Category)
        {
            // A NUMERIC source moving to a numeric-edited receiver is EDITED into the receiver's picture
            // (ISO §2023:14.9.25.4 GR6 — "any editing specified for … the receiving data item"; GR6 a) alignment);
            // an alphanumeric source stays a plain character move.
            case PicCategory.NumericEdited when IsNumericOperand(source, target):
                // A function whose value is on the exact wide form (an exact-family call over an argument expression past the
                // Int128 carrier) is kept exact here and TRANSFERRED at the mask's scale below, so the edit sees
                // the value's own low-order digits and not its 34-digit image.
                NumX e = AllLiteralNumber(source, target)
                    ?? num.AsNum(source, SenderContext(target), SendingRef.MoveToNumeric, keepWide: true);
                // A FLOATING-POINT numeric-edited receiver (D21) takes the sender's EXACT form — no alignment to a
                // mask scale (it has none) — and the transfer's mode rounds the significand to the mask's digits:
                // TRUNCATION for a MOVE (§2023:14.6.8.4 GR2), the clause's own for the report's rounded
                // implicit COMPUTE (not always truncation). A wide value reaches
                // it as the SDIDI (round-to-odd), which every mask of at most 32 digit positions rounds as the exact value.
                if (pic.IsFloatEdited)
                    return raiseOnSizeError
                        ? RaisingImage(target, img => RuntimeApi.EditTryFormatFloat(pic, NumericRenderer.LowerWide(e), rounding, img,
                            ArithmeticEmitter.BwzFlag(target) + ctx.EditCfg(pic)))
                        : RuntimeApi.EditFormatFloat(pic, NumericRenderer.LowerWide(e), rounding, ArithmeticEmitter.BwzFlag(target) + ctx.EditCfg(pic));
                // The edit Format takes a scaled Int128. A NATIVE scaled sender passes at its own scale: the formatter's
                // own alignment IS the MOVE's truncation (§2023:14.6.8.2). Every other carrier — a float,
                // a STANDARD-DECIMAL intermediate, an unsigned-wide item (each would be CS1503 through the formatter) — lands at the RECEIVER's fraction scale through the ONE edited landing
                // (NumericRenderer.EditedLanding), unchecked: a MOVE keeps the low-order digits past the carrier
                // and carries an unsigned item's full container range (DOC-A.1-179). NB the receiver
                // scale is the ONE PicInfo.ReceiverScale rule, NOT pic.Scale (a masked item's Scale is 0 — the point
                // is in the mask; a format-2 LOCALE item's IS pic.Scale).
                // ⛔ The formatter's alignment only TRUNCATES, so a native sender whose fraction the receiver drops under
                // any other mode — the report's rounded implicit COMPUTE, §2023:13.18.53.4 GR2 — lands through the ONE edited
                // landing with that mode too, where ROUNDED MODE IS PROHIBITED raises rule 7 (otherwise
                // `SOURCE IS WS-F ROUNDED` would print 1.55 as 1 into Z9).
                int ems = pic.ReceiverScale();
                e = NumericRenderer.TransferWide(e, ems, rounding, checkedTransfer: raiseOnSizeError);
                bool nativeScaled = e.Carrier == NumXCarrier.Scaled && (rounding == CobolRounding.Truncation || e.Scale <= ems);
                string editVal = nativeScaled ? e.Expr : NumericRenderer.EditedLanding(e, ems, rounding, checkedLanding: raiseOnSizeError);
                int editScale = nativeScaled ? e.Scale : ems;
                // The form dispatch (mask vs LOCALE) is EditFormatFor's / EditTryFormatFor's — never a call-site EditMask deref.
                return raiseOnSizeError
                    ? RaisingImage(target, img => RuntimeApi.EditTryFormatFor(pic, editVal, $"{editScale}", img,
                        ArithmeticEmitter.BwzFlag(target) + ctx.EditCfg(pic)))
                    : RuntimeApi.EditFormatFor(pic, e, editVal, $"{editScale}",
                        ArithmeticEmitter.BwzFlag(target) + ctx.EditCfg(pic));
            // An ELEMENTARY ALPHANUMERIC source into a numeric-edited receiver IS a legal move (§2023:14.9.25.3
            // Table 16): the sending characters are treated as an unsigned integer and EDITED into the mask
            // (§2023:14.9.25.4 GR5 — NC104A MOVE-TEST-F1-39: "12345" → $12,345.00), never a plain character copy.
            // (A GROUP sender never reaches here — GR4 makes that a group move, no editing: EmitGroupToElementaryMove.)
            // Every other sender into a numeric-edited, alphanumeric, national or boolean receiver is its characters
            // (a signed numeric source drops its operational sign, ISO §2023:14.9.25.4 GR6a) through the ONE receiving half.
            // Figurative ZERO into a boolean receiver already early-returned above as a '0' fill; the SR7-illegal
            // figurative shapes never reach emit (bind-rejected, MoveCategoryLegality).
            case PicCategory.NumericEdited or PicCategory.Alphanumeric or PicCategory.National or PicCategory.Boolean:
                return CharacterStore(target, SendingCharacters(source, target), wN);
            case PicCategory.Numeric:
                // A digit-only ALL "literal" repeats across the RECEIVER's digit positions (ISO §2023:8.3.3.6.4 GR2 —
                // repetition to the associated item's size, truncated from the right; §2023:14.9.25.4 GR6d.3.b — a
                // figurative sending operand takes the receiver's digit count, fraction digits included), so
                // every digit position holds the pattern: ALL "5" → PIC 9(3) stores 555; → PIC 9V9 stores 5.5
                // (unscaled 55 at scale 1 — legacy-oracle confirmed). Valid at EVERY edition for the
                // single-digit-ALL → integer case (§2023:14.9.25.3 SR5, obsolete-flagged 0903 at 2023 by the binder);
                // the non-integer / multi-character shapes are 0902-gated at 2023 and keep these pre-removal
                // semantics at 85/2002/2014 and under --permissive (ALL "57" → PIC 9(3) stores 575, the legacy
                // oracle's '85-obsolete-element behavior — provisional, ratified decision 1). This was the
                // BoundAllLiteral runtime-loud latent bug (W2 track A): the move compiled then died in AsNum.
                // A float RECEIVER (COMP-1/2/FLOAT-*, D16) holds the algebraic value in a native float/double —
                // no PICTURE, no scaled-integer store, no SIZE ERROR (an arithmetic ±Inf is a valid value; §2023:14.6.8.3
                // GR1). §2023:14.6.13.2 dash-3: the source read is EC-DATA-NOT-FINITE-EXEMPT only when sending and receiving
                // share the SAME floating-point usage specification (a verbatim copy, endianness aside — Usage enum
                // equality; endianness is a separate phrase, not a Usage value). A fixed source or a DIFFERENT float
                // usage (COMP-1↔COMP-2, and the reachable narrowing) keeps the CobolFloat.Sending wrap.
                if (pic.IsFloat)
                {
                    // An implicit COMPUTE never lands here: its receiver is a printable item, and "only the DISPLAY or
                    // NATIONAL phrase may be specified in any USAGE clause associated with a report group item"
                    // (§2023:13.18.60.3 SR7), so no floating-point receiver exists.
                    if (raiseOnSizeError)
                        throw new InvalidOperationException(
                            $"ConvertSource: a raising implicit COMPUTE into the floating-point item {target.CobolName} (kb/Work PB4031)");
                    bool sameUsage = source is BoundFieldOperand fsrc
                        && fsrc.Place.Item.Pic is { IsFloat: true } sp && sp.Usage == pic.Usage;
                    // ⛔ A SAME-USAGE FLOAT MOVE IS A COPY, NOT A CONVERSION. §2023:14.9.25.4 GR6c:
                    // "When the receiving data item is described with the same usage specification as the sending
                    // operand, the data in the sending operand is transferred to the receiving data item without
                    // change" — NOTE 3 names NaN representations as what that preserves. The algebraic path below
                    // widens a binary32 sender to binary64, which QUIETS a signaling NaN, so the copy reads the
                    // sender on its OWN carrier (a float stays a float end to end) and re-encodes only the
                    // receiver's endianness, which is the one change GR6 c) permits.
                    if (sameUsage)
                    {
                        string raw = NumericRenderer.FloatCarrierRead(((BoundFieldOperand)source).Place, SendingRef.SameUsageMove);
                        return NumericRenderer.StorageFormOf(raw, target);
                    }
                    NumX fsrcNum = num.AsNum(source, ReceiverContext.None, SendingRef.MoveToNumeric);
                    // §2023:14.9.25.4 GR6d.4a: "If the algebraic value of the sending operand is farther from zero than
                    // is permitted by the usage specifications of the receiving data item, the EC-DATA-OVERFLOW
                    // exception condition is set to exist" — a FATAL condition (Table 13), MOVE-only, armed by
                    // EcBinder. THE TEST IS ON THE ALGEBRAIC VALUE, so a decimal sender is handed over WHOLE:
                    // ⛔ an SDIDI sender reaches ±9.999…E+6144 and collapses to ±Infinity in ToDouble, so BOTH arms
                    // would miss it — a bare double cast rests on the premise "a
                    // double receiver cannot overflow from a finite double", which assumes a finite DOUBLE reaches it,
                    // and StoreSingleChecked's own finite-source guard is already false for it.
                    // `MOVE 1.0E+400 TO F` would store +Infinity with no condition raised, at every checking level.
                    // A non-decimal sender cannot exceed binary64 (a fixed-point item caps at 31 digits, a float
                    // item is already binary64), so it keeps the double-domain single-precision check.
                    string fval = fsrcNum.Dec
                        ? $"({pic.EmitType()})({RuntimeApi.FloatStoreDecChecked(fsrcNum.Expr, pic.IsSingle)})"
                        : pic.IsSingle
                            ? fsrcNum.Real
                                ? RuntimeApi.FloatStoreSingleChecked(NumericRenderer.Real(fsrcNum))
                                // A fixed-point sender converts to binary32 in ONE rounding: narrowing its
                                // binary64 is a second one, and a value just above a binary32 midpoint lands on the midpoint.
                                : RuntimeApi.FloatStoreScaledSingleChecked(NumericRenderer.ScaledSingle(fsrcNum))
                            : $"({pic.EmitType()})({NumericRenderer.Real(fsrcNum)})";
                    // A WINDOWED float receiver (Tier-B / image-stored — the Step D arm-1 dissolution) re-encodes
                    // as its IEEE window bytes.
                    return NumericRenderer.StorageFormOf(fval, target);
                }
                NumX n = AllLiteralNumber(source, target)
                    ?? num.AsNum(source, SenderContext(target), SendingRef.MoveToNumeric, keepWide: true);
                // ⛔ AT 1985 AND 2002 THE SIGN IS THE SENDING OPERAND'S (§1985:VI.6.19.4 GR4b.1): an image-carried
                // sign holder is written with the sender's sign over a zero result. The sign is read BEFORE the store
                // truncates, from the one read of the sender (SendersSign), so a store whose digits all truncate away keeps it.
                SendersSignCapture? signed = SendersSignStore.KeepsSendersSign(ctx.Data.DialectLevel, source, target)
                    ? SendersSign(source, ref n)
                    : null;
                // A float SOURCE lands into the fixed receiver via the runtime's ToScaled at the receiver scale (MOVE
                // truncates toward zero — §2023:14.6.8.2 GR2/GR4 implementor-defined) then the ordinary store funnel
                // (rescale identity ⇒ no double-rounding; the digit-capacity + SIZE ERROR check still applies).
                // The ONE receiver-scale rule (PicInfo.ReceiverScale), as every receiver of this emitter asks it.
                int recvScaleM = target.OperandPic!.ReceiverScale();
                // A function whose value is on the exact wide form (INTEGER (BIG * BIG * K3)) is TRANSFERRED at
                // the receiver's scale, unchecked as a MOVE is, so the store keeps the value's own low-order digits (§2023:14.6.8.2 4:
                // "transferred to the receiving digits with zero fill or truncation on either end as required") and never its
                // 34-digit image's.
                n = NumericRenderer.TransferWide(n, recvScaleM, rounding, checkedTransfer: raiseOnSizeError);
                // A STANDARD-DECIMAL intermediate stores through the SDIDI Store overload (the §2023:14.7 final
                // transfer), exactly as the arithmetic path does: a MOVE arm without the Dec case would make MOVE FUNCTION E a backend CS1503.
                // …and every carrier stores through the ONE store (NumericRenderer.StoreExpr), so
                // the Dec/float/native switch is written once for MOVE, the arithmetic store and INVOKE alike.
                string stored = ArithmeticEmitter.Narrow(
                    NumericRenderer.StoreExpr(n, recvScaleM, target.ProfileName, rounding, raiseOnSizeError), target);
                // A whole-group-aliased numeric-DISPLAY receiver stores its character image, not the raw long.
                if (signed is { } s)
                    return s.Wrap(RuntimeApi.NumFormatImageSendersSign(stored, s.Negative, target.ProfileName));
                return NumericRenderer.StorageFormOf(stored, target);
            default:
                return "default";
        }
    }

    /// <summary>The sending operand's sign, read once: <see cref="Negative"/> is the C# test, and
    /// <see cref="Wrap"/> encloses the whole store when the test reads a captured value.</summary>
    /// <param name="Negative">A C# boolean expression: the sender is negative.</param>
    /// <param name="Capture">The C# expression the sending value was rendered as and the variable that captures it, or null
    /// when the test reads no captured value (a literal, an image sender's characters).</param>
    private readonly record struct SendersSignCapture(string Negative, (string Value, string Variable)? Capture)
    {
        /// <summary>The store, inside the capture of the sending value when there is one: <c>(value is var v ? store : default!)</c>,
        /// whose pattern variable is definitely assigned wherever the store reads it.</summary>
        public string Wrap(string store) =>
            Capture is var (value, variable) ? $"({value} is var {variable} ? {store} : default!)" : store;
    }

    /// <summary>⛔ THE SIGN OF THE SENDING OPERAND OF A 1985 OR 2002 NUMERIC STORE (§1985:VI.6.19.4 GR4b.1;
    /// DESIGN-data-model §2.1.1), read from what the operand IS, never from the truncated value: a negative literal is negative at
    /// compile time; an image-carried sign holder's sign is the one its characters carry, a negative zero's included
    /// (<c>CobolNum.ImageIsNegative</c>, so a negative zero moved on stays negative); every other sender's is its value's.
    /// ⛔ THE SENDER IS READ ONCE (§1985:VI.6.19.4 GR2: a subscript, reference modifier or function-identifier "is evaluated
    /// only once"): the one read is CAPTURED and both the sign and the value read the capture (<paramref name="n"/> is
    /// rewritten to read it). An image sender's capture is its image, and its value is decoded from it by the one windowed
    /// reader the place's own numeric read uses (<see cref="NumericRenderer.WindowedNum"/>); any other sender's capture is
    /// its rendered value.</summary>
    private SendersSignCapture SendersSign(BoundOperand source, ref NumX n)
    {
        switch (source)
        {
            case BoundNumericLiteral:
                return new("true", null);   // SendersSignStore.SenderMayBeNegative admitted it: a minus sign and a non-zero digit
            // (a reference-modified sender never reaches here: it is alphanumeric, so SenderMayBeNegative refused it)
            case BoundFieldOperand { Place: not TableAllPlace and var place }
                when SendersSignStore.HoldsNegativeZero(place.Item):
            {
                string image = $"__sg{ctx.Names.NextStoreTmp()}";
                n = NumericRenderer.WindowedNum(image, place.Item, place.Item.Pic!, SendingRef.MoveToNumeric, WindowedRead.Arithmetic);
                return new(RuntimeApi.NumImageIsNegative(image, place.Item.ProfileName), (PlaceRenderer.Read(place), image));
            }
            default:
                string variable = $"__sg{ctx.Names.NextStoreTmp()}";
                string value = n.Expr;
                n = n with { Expr = variable, WithPrecision = null };
                return new(RuntimeApi.NumIsNegative(variable), (value, variable));
        }
    }

    /// <summary>The raising image of an edited receiver (<see cref="ConvertSource"/>'s <c>raiseOnSizeError</c>): the
    /// arm's Try format, whose false answer — a value further from zero than the item permits, or a PROHIBITED value it
    /// cannot represent exactly — throws EC-SIZE-TRUNCATION (§2023:14.7.5 no-phrase rules 4 and 5).</summary>
    private string RaisingImage(DataItem target, Func<string, string> tryFormat)
    {
        string img = $"__sv{ctx.Names.NextStoreTmp()}";
        return RuntimeApi.SizeRaisingImage(tryFormat(img), img,
            $"the value cannot be stored in the numeric-edited item {target.CobolName ?? "FILLER"}: it is further from zero "
            + "than its picture permits, or ROUNDED MODE IS PROHIBITED and it is inexact (ISO §2023:14.7.5 — EC-SIZE-TRUNCATION)");
    }

    /// <summary>The RECEIVER-SCALE context a numeric MOVE source renders under (RV-15.68.4-1 half 2).
    /// <c>Receiverless</c> STAYS TRUE — the float family keeps its deliberate binary64
    /// sending value (only a genuinely receiver-less render keeps a float in binary64, per
    /// <see cref="ReceiverContext"/>'s own doc; MOVE's float landing owns the <c>ToScaled</c> at the receiver
    /// scale) — but the SCALE and the Int128-headroom cap now carry the ACTUAL receiver, so an exact-family
    /// intrinsic source renders at the precision the receiver can store instead of the receiver-less floor.
    /// Measured: <c>MOVE FUNCTION NUMVAL-C("$0.123456789") TO PIC S9(4)V9(9)</c> stored 0.123456000 while
    /// COMPUTE stored the exact value — §2023:15.68.4 RV1 carries no channel qualification. The scale mirrors
    /// <c>ArithmeticEmitter.ScaleOf</c> (a numeric-edited receiver's scale is its MASK's) and the digits
    /// <c>ReceiverContext.Of</c>'s integer-digit rule (from <c>DigitPositions</c>, never the '9' count — under-counting
    /// breaks the saturation-is-visible invariant).</summary>
    private ReceiverContext SenderContext(DataItem target)
    {
        if (target.Pic is not { } pic) return ReceiverContext.None;
        // The ONE receiver-scale rule (RuntimeApi.ReceiverScaleOf): pic.Scale alone is 0 for a format-2 LOCALE item,
        // which would silently truncate a fractional sender.
        int scale = pic.ReceiverScale();
        return ReceiverContext.None with { Scale = scale, IntegerDigits = Math.Max(0, pic.DigitPositions - scale) };
    }
}
