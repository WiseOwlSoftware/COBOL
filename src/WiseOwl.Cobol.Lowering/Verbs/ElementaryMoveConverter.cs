// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Globalization;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Verbs;


/// <summary>THE ONE ELEMENTARY MOVE CONVERSION (DESIGN-architecture-review §8.3): the C# expression a sending operand
/// converts to when stored into an elementary receiver, <see cref="Convert"/>, with the receiving half of a character store
/// (<see cref="CharacterStore"/>), the characters a sender delivers (<see cref="SendingCharacters"/>), the number a fill sends
/// (<see cref="AllLiteralNumber"/>, <see cref="FillNumber"/>) and the image a group sender gives a printable item
/// (<see cref="GroupSenderImage"/>). The MOVE statement (<see cref="MoveEmitter"/>), INITIALIZE (through it), the Report Writer, INVOKE
/// and CALL (<see cref="MovedRecordBuilder"/>) all call it by this name, so a rule of §2023:14.9.25.4 GR6 is written once. The report's
/// implicit COMPUTE reaches the rounding and the raising store through <see cref="Convert"/>'s explicit options, which no MOVE passes.</summary>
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
    internal EmitExpr SendingCharacters(BoundOperand source, DataItem receiver) => SendingCharacters(source, MoveClassifier.CharacterContext(receiver));

    /// <summary><see cref="SendingCharacters(BoundOperand, DataItem)"/> into a place: a reference-modified slice's context is its own class.</summary>
    internal EmitExpr SendingCharacters(BoundOperand source, Place receiver) => SendingCharacters(source, MoveClassifier.CharacterContext(receiver));

    private EmitExpr SendingCharacters(BoundOperand source, PicCategory context) =>
        Characters.AsString(source, deSign: true, category: context);

    /// <summary>The one node builder of an operand's characters.</summary>
    private OperandCharacters Characters => new(num);

    /// <summary>The unit's tree, which every conversion builds in.</summary>
    private TreeEmission Tree => ctx.RequiredTree("ElementaryMoveConverter");

    private EmitBuilder B => Tree.Builder;

    /// <summary>The builder every node of the conversion is built with, the current unit's (<see cref="TreeEmission.Builder"/>): a caller that builds outside the unit's statements
    /// (the module registrar's <c>MovedRecordBuilder.MovedRecord</c>) opens its family scope on it.</summary>
    internal EmitBuilder Builder => B;

    /// <summary>⛔ THE NUMERIC VALUE A FILL SENDS to a numeric or numeric-edited receiver — a digit-only <c>ALL "literal"</c> at every
    /// edition, and at every edition a HIGH-VALUE, LOW-VALUE or QUOTE whose character is a digit (a PROGRAM COLLATING
    /// SEQUENCE can make LOW-VALUE "5") — the one place the repeated string becomes a number, so the receiver's category and the
    /// edition's rule are decided once (the figurative being the same
    /// repeated string of one character as the ALL literal); <see langword="null"/> for any other source, which
    /// <c>MoveEmitter.FigurativeToNumericImageStore</c> then fills. §1985:VI.6.19.4 GR3 puts every figurative constant but ZERO and
    /// SPACE in category alphanumeric, so the 1985 arm below is the same for the figurative as for the ALL literal; a fill
    /// of a character that is no digit sends no number, and the value of a numeric item holding it is the implementor's.
    /// The string is repeated to a length by §2023:8.3.3.6.4 GR2 and the digit string it makes is an unsigned INTEGER by the
    /// move's own rule at every edition; the editions' texts differ in the length:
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
    /// point" (§2023:14.9.25.4 GR6 d 3 b). The digits are those of the operand the rule treats "as if it were an unsigned
    /// integer", aligned by decimal point: <c>ALL "12"</c> into <c>PIC 9(3)V99</c> is the integer 12121 and holds 121.00.
    /// §2002:G.1 item 2 states the result: ALL "9" into <c>PIC 99V99</c> gives "99.00 and not 99.99".</item>
    /// <item>A floating-point receiver, at every edition: its description gives no digit count, so the integer has as many digits as every integer of that length is
    /// held exactly (<see cref="PicInfo.FloatIntegerDigits"/>; docs/conformance/3.10): <c>ALL "5"</c> into FLOAT-SHORT is 5555555.</item>
    /// </list>
    /// A numeric-edited receiver is EDITED in both (§2023:14.9.25.4 GR6), through the numeric arm that edits a numeric sender
    /// - the image of the repeated characters was never an edited value. Up to 18 digit positions fold to a native
    /// <c>long</c>; more (COBOL-2002+ wide receivers, ISO §2023:8.3.3.3.2, and a 1985 edited picture) decode through the ONE
    /// deterministic digit decode (<c>FromAlphanumeric</c>, Int128 — numeric design D1).</summary>
    private NumX? AllLiteralNumber(BoundOperand source, DataItem target) => FillNumber(ctx, source, target) is { } fill
        ? fill.Digits.Length <= NumValue.LongDigits
            ? new NumX(B.Constant(Long, long.Parse(fill.Digits, CultureInfo.InvariantCulture)), fill.Scale)
            : new NumX(B.Call(RuntimeRefs.CobolNum.DigitMagnitude_String, null, B.Constant(Text, fill.Digits)), fill.Scale)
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
        int width = pic.IsFloat ? pic.FloatIntegerDigits
            : level1985
            ? edited ? pic.Length : pic.ZonedWidth
            : pic.IsFloatEdited ? pic.FloatSignificandDigits()
            : edited ? pic.DigitPositions : pic.Digits;
        // The sender is an unsigned INTEGER at every edition, so its scale is 0 (§1985:VI.6.19.4 GR4b, §2002:14.8.24.3 GR4b,
        // §2014:14.9.24.3 GR6d.3, §2023:14.9.25.4 GR6d.3); the move aligns it by decimal point.
        return (EmitText.RepeatToWidth(literal, Math.Max(width, 1)), 0);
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
    /// <paramref name="chars"/> (the sending operand's characters, a string, its operational sign
    /// already dropped, §2023:14.9.25.4 GR6a) into an elementary receiver of <paramref name="target"/>'s non-numeric
    /// description, at <paramref name="width"/> (an <c>int</c>: the PICTURE length, or an ANY LENGTH receiver's runtime length). ONE
    /// place for both the MOVE statement (<see cref="Convert"/>) and §2023:14.2.3 GR9's record at the activation boundary
    /// (<see cref="MovedRecordBuilder.MovedRecord"/>), so a receiving rule cannot be taught to one and not the other:
    /// <list type="bullet">
    ///   <item>a DYNAMIC-LENGTH receiver takes the characters whole (§2023:8.5.1.10.4 — <see cref="ReceivingStore.DynamicCharacters"/>);</item>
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
    /// </list>
    /// <para>⛔ THE BOOLEAN-RECEIVER STORE (<c>CobolBool.Store</c>) is the one every emitter that stores CHARACTERS into a boolean item asks (a storage-area store, a GR4 group
    /// move or a READ, asks <c>ReceivingStore.StorageCharacters</c>, which converts through <c>CobolBool.FromCharacters</c>). The determination, word for word in
    /// docs/DATA_MODEL_DESIGN.md D19 and docs/CONFORMANCE.md D-B5, pinned by the DOC AUDITS gate audit (<c>scripts/docchecks/design.py</c>):</para>
    /// <para>Every STORE into a boolean item converts its characters. That includes a GR4 group move (the decoded
    /// characters of a national or display receiver; a USAGE BIT receiver's bits are all valid) and a READ or RETURN into
    /// an elementary record area that no other description shares. A boolean item can still hold a character other than 0
    /// or 1 only through another description of the same storage, which no store into the item reaches: a group receiver
    /// (GR4 moves the group's bytes), a REDEFINES view, a record area shared with another record of its file or with a
    /// SAME RECORD AREA peer (a READ or RETURN fills the area's bytes), an APPLY COMMIT restore (ROLLBACK returns the
    /// saved image), or storage shared through a BY REFERENCE argument, EXTERNAL, BASED or ADDRESS OF. That
    /// content is undefined (§2023:14.6.13.2 GR1), and the boolean operators read such a position as zero.</para></summary>
    internal EmitExpr CharacterStore(DataItem target, EmitExpr chars, Func<EmitExpr> width)
    {
        var b = B;
        if (target.IsDynamicLength) return ReceivingStore.DynamicCharacters(b, target, chars);
        var pic = target.OperandPic!;
        if (pic.IsCharacterEdited)
            return b.Call(RuntimeRefs.CobolEdit.FormatSimpleInsertion, null, chars, b.Constant(Text, pic.EditMask!), NumericMove.EditRules(b, pic));
        switch (pic.Category)
        {
            case PicCategory.NumericEdited:
                return Edited(target, new NumX(b.Call(RuntimeRefs.CobolNum.FromAlphanumericSending, null, chars), 0), CobolRounding.Truncation, raiseOnSizeError: false);
            case PicCategory.Boolean:   // converts, then fits (D-B5): the ONE boolean store, CobolBool.Store
                if (!DialectBehaviors.IsActive(DialectBehavior.MoveToBooleanContentUnchecked, ctx.Data.DialectLevel))
                    chars = b.Call(RuntimeRefs.CobolBool.MoveSending, null, chars);   // §2002:14.8.24.3 GR4d
                return b.Call(RuntimeRefs.CobolBool.Store, null, chars, width(), b.Constant(Bool, target.Justified));
            case PicCategory.Alphanumeric or PicCategory.National:
                return AlphanumericMove.Fit(b, chars, width(), target.Justified);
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
    /// character image <see cref="GroupMove"/>'s group-to-elementary store stores for a fixed-length receiver — the sending image fitted
    /// to the item's storage area (§2023:14.6.8), then decoded from that area by <see cref="ReceivingStore.StorageCharacters(EmitBuilder, DataItem, EmitExpr, bool)"/> —
    /// stopping short of the store because a printable item has no storage: the characters ARE the printed field. Callers ask
    /// <see cref="MoveClassifier.IsGroupSender"/> first; <see cref="Convert"/> is the elementary-sender conversion.</summary>
    public EmitExpr GroupSenderImage(BoundOperand source, DataItem target) =>
        ReceivingStore.GroupMoveCharacters(B, target, StorageImage.GroupMoveSender(Tree, Characters, source, "group MOVE into"));

    /// <summary>The value a MOVE source converts to when stored into <paramref name="target"/>, in the item's storage form (the image of an item stored as its image).
    /// <paramref name="runtimeWidth"/> — the receiver's RUNTIME character count, an <c>int</c> built fresh at each ask, for an ANY LENGTH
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
    /// takes under checking (<c>NumericStoreEmitter.StoreArith</c>) — and a failed store throws the condition as a
    /// <c>CobolSizeError</c>, the expression-position shape <c>CobolNum.StoreOrRaise</c> already gives the fixed-point
    /// arm. A MOVE never passes it (§2023:14.6.8.2 GR4 truncates by rule, and MOVE is not in §2023:14.7.5's list of statements the
    /// size error condition may occur as a result of). It governs the receivers an implicit COMPUTE can have — numeric
    /// and numeric-edited (§2023:13.18.53.3 SR3) — and nothing else. It is the FINAL TRANSFER only: the operations that develop
    /// the result take the checked kernels from the render's own checking state (<c>NumericRenderer.Taken</c>, from <c>EcState.EnabledChecks</c>, which the
    /// report compose sets for its checked render — <c>ReportSectionEmitter.UnderPresentingChecking</c>), as every other
    /// receiver-less render does.</param>
    /// <param name="unroundedCompute">The conversion is an implicit COMPUTE without the ROUNDED phrase, so under ARITHMETIC IS STANDARD the standard intermediate data item
    /// is rounded to 31 digits as it is moved (<see cref="NumericRenderer.SidiMovedUnrounded"/>); a MOVE moves the value as it is.</param>
    /// <param name="receiverProfile">The numeric profile of <paramref name="target"/> when it is declared by another unit — a method's formal parameter, whose
    /// profile is its OWNER class's field (<c>OoEmitter.OwnerProfile</c>), not a field of the invoking program — or null to read it from this unit's place tree.</param>
    public EmitExpr Convert(BoundOperand source, DataItem target, Func<EmitExpr>? runtimeWidth = null,
        CobolRounding rounding = CobolRounding.Truncation, bool raiseOnSizeError = false, bool unroundedCompute = false, EmitExpr? receiverProfile = null)
    {
        var b = B;
        using var family = b.Family(EmitFamily.Move);
        var pic = target.OperandPic!;   // an elementary receiver's picture, or a bit / national group's as-if picture (D20)
        // The figurative's CATEGORY is the receiver's character context — §2023:14.9.25.4 GR7 Table 17, i.e. its Table 2
        // CLASS: a numeric-edited USAGE NATIONAL receiver makes HIGH-/LOW-VALUE NATIONAL.
        // A DYNAMIC LENGTH receiver (ISO §2023:8.5.1.10.4 / §2023:13.18.19): store the sender's DISPLAY image, replacing the
        // old content, with the new length = the SENDING length TRUNCATED ON THE RIGHT to the LIMIT and NO padding
        // (the minimum length is zero, §2023:13.18.19.4 GR1). A figurative constant OTHER THAN `ALL literal` has a
        // sending length of ONE character (§2023:8.3.3.6.4 GR3b) — so MOVE SPACE/ZERO/HIGH-VALUE/… each store a single
        // fill character (length 1), never length 0; a zero-length literal "" is a BoundStringLiteral whose characters
        // are "" (length 0 — honoring §2023:14.9.25.4 GR2's NOT-SPACE-substituted rule for the dynamic-length receiver).
        // SendingCharacters already gives every source's characters (a figurative as new string(fill, 1)), so the
        // dynamic store is exhaustive. A PIC X/N dynamic-length item carries no edit mask, so this precedes the
        // fixed-width figurative/ALL and numeric-edited paths below.
        if (target.IsDynamicLength)   // the ONE elementary character receiving store owns §2023:8.5.1.10.4
            return CharacterStore(target, SendingCharacters(source, target), () => b.Constant(IntType, 0));
        Func<EmitExpr> width = runtimeWidth ?? (() => b.Constant(IntType, pic.Length));   // the string-category store width (§2023:13.18.2.4 GR1)
        // ⛔ A WHOLE-WIDTH FILL GOES THROUGH THE EDITOR, NEVER AROUND IT, when the receiver edits. §2023:8.3.3.6.4 GR2
        // and §2023:14.9.25.4 GR6 are two different steps and both apply: the figurative / ALL-literal source is first
        // repeated "until the size of the resultant string is greater than or equal to the number of character
        // positions in the associated data item", and THEN the move performs "any editing specified for … the
        // receiving data item", so an INSERTION position still takes its own character — `MOVE SPACES TO
        // PIC XX/XX` yields `  /  ` (NIST NC223A INI-TEST-GF-1) and `MOVE ALL "X"` yields `XX/XX`. The two guards
        // below therefore share ONE predicate, PicInfo.IsCharacterEdited, and defer to the edited arm.
        // The OTHER exception is figurative ZERO into a numeric-edited receiver, which is the numeric value 0
        // EDITED into the mask ('ZZ9.99' shows '  0.00', not a zero-fill).
        if (source is BoundFigurative f && pic.Category is not PicCategory.Numeric
            && !(f.Kind is 'Z' && pic.Category is PicCategory.NumericEdited) && !pic.IsCharacterEdited
            && AllLiteralNumber(source, target) is null)   // a digit fill into a numeric-edited receiver is a value to edit
            // Category-aware fill: a national/boolean receiver's HIGH/LOW-VALUE reads its OWN sequence — the
            // explicit national PCS extremes when declared, else the D-N3 pin — never the ALPHANUMERIC
            // program collating sequence's extreme (§2023:8.3.3.6.4 GR6/GR7 over the national sequence).
            return Fill(MoveClassifier.FillFor(f, target), width());
        // ALL "literal" repeats the literal to the receiver width (ISO §2023:8.3.3.6.4 GR2). An ANY LENGTH
        // receiver's width exists only at runtime — repeat at runtime, then width-fit (§2023:13.18.2.4 GR1).
        // (A digit-only ALL into a numeric-EDITED receiver is a numeric value to edit, never the image: AllLiteralNumber.)
        if (source is BoundAllLiteral a && pic.Category is not PicCategory.Numeric && !pic.IsCharacterEdited
            && AllLiteralNumber(source, target) is null)
            return runtimeWidth is null
                ? LongText.Repeated(b, a.Literal, pic.Length)
                : AlphanumericMove.Fit(b, b.Call(RuntimeRefs.CobolString.Repeat, null, b.Constant(Text, a.Literal), runtimeWidth()), runtimeWidth(), justified: false);

        // ⭐ THE EDITED CHARACTER CATEGORIES — alphanumeric-edited and national-edited — take ONE arm, ABOVE the
        // per-category switch, because §2023:13.18.40.5 Table 7 gives them ONE type of editing between them ("Simple
        // insertion") and nothing else. ISO §2023:14.9.25.4 GR6 makes the editing part of every valid elementary move,
        // and GR6 a) the alignment: "When an alphanumeric, alphanumeric-edited, national, or national-edited data item
        // is a receiving operand, alignment and any necessary space filling shall take place as defined in 14.6.8".
        if (pic.IsCharacterEdited)
        {
            if (MoveClassifier.IsNationalGroupSender(source))   // GR6: "no editing or de-editing takes place"
                return AlphanumericMove.Fit(b, SendingCharacters(source, target), width(), target.Justified);
            // A figurative or ALL-literal source supplies the fill §2023:8.3.3.6.4 GR2 computes — repeated to the
            // receiver's size — as the EDIT's sending characters, which the data positions then consume in
            // order while each insertion position takes its own character. The figurative fill is the
            // CATEGORY-AWARE one, so a national-edited receiver's HIGH/LOW-VALUE reads the national sequence
            // (§2023:8.3.3.6.4 GR6/GR7), exactly as the whole-width guard above does.
            var edited = source switch
            {
                BoundFigurative ff => Fill(MoveClassifier.FillFor(ff, target), b.Constant(IntType, pic.Length)),
                BoundAllLiteral al => LongText.Repeated(b, al.Literal, pic.Length),
                _ => SendingCharacters(source, target),
            };
            return CharacterStore(target, edited, width);
        }

        switch (pic.Category)
        {
            // A NUMERIC source moving to a numeric-edited receiver is EDITED into the receiver's picture
            // (ISO §2023:14.9.25.4 GR6 — "any editing specified for … the receiving data item"; GR6 a) alignment);
            // an alphanumeric source stays a plain character move.
            case PicCategory.NumericEdited when IsNumericOperand(source, target):
                // A function whose value is on the exact wide form (an exact-family call over an argument expression past the
                // Int128 carrier) is kept exact here and TRANSFERRED at the mask's scale, so the edit sees
                // the value's own low-order digits and not its 34-digit image.
                var sent = AllLiteralNumber(source, target) ?? num.AsNum(source, SenderContext(target), SendingRef.MoveToNumeric, keepWide: true);
                return Edited(target, unroundedCompute ? num.SidiMovedUnrounded(sent) : sent, rounding, raiseOnSizeError);
            // An ELEMENTARY ALPHANUMERIC source into a numeric-edited receiver IS a legal move (§2023:14.9.25.3
            // Table 16): the sending characters are treated as an unsigned integer and EDITED into the mask
            // (§2023:14.9.25.4 GR5 — NC104A MOVE-TEST-F1-39: "12345" → $12,345.00), never a plain character copy.
            // (A GROUP sender never reaches here — GR4 makes that a group move, no editing.)
            // Every other sender into a numeric-edited, alphanumeric, national or boolean receiver is its characters
            // (a signed numeric source drops its operational sign, ISO §2023:14.9.25.4 GR6a) through the ONE receiving half.
            // Figurative ZERO into a boolean receiver already early-returned above as a '0' fill; the SR7-illegal
            // figurative shapes never reach emit (bind-rejected, MoveCategoryLegality).
            case PicCategory.NumericEdited or PicCategory.Alphanumeric or PicCategory.National or PicCategory.Boolean:
                return CharacterStore(target, SendingCharacters(source, target), width);
            case PicCategory.Numeric when pic.IsFloat:
                return FloatConverted(source, target, pic, raiseOnSizeError, receiverProfile);
            case PicCategory.Numeric:
                return FixedPointConverted(source, target, rounding, raiseOnSizeError, unroundedCompute, receiverProfile);
            default:
                throw new InvalidOperationException($"ElementaryMoveConverter.Convert: a {pic.Category} receiver has no elementary move ({target.CobolName})");
        }
    }

    /// <summary>A figurative constant's fill character repeated to <paramref name="width"/> positions (§2023:8.3.3.6.4 GR2).</summary>
    private EmitExpr Fill(char fill, EmitExpr width) => B.New(StringOfFill, B.Constant(CharType, fill), width);

    /// <summary>⛔ A NUMERIC VALUE EDITED INTO A NUMERIC-EDITED RECEIVER (§2023:14.9.25.4 GR6). A FLOATING-POINT numeric-edited receiver (D21) takes the sender's
    /// EXACT form — no alignment to a mask scale (it has none) — and the transfer's mode rounds the significand to the mask's digits: TRUNCATION for a MOVE
    /// (§2023:14.6.8.4 GR2), the clause's own for the report's rounded implicit COMPUTE. A wide value reaches it with every digit (<see cref="NumericRenderer.ExactWhole"/>): a significand holds up to
    /// 36 (§2023:13.18.40.3 SR15), past the SDIDI's 34. A fixed-point mask takes a scaled <c>Int128</c>: a NATIVE scaled sender passes at its own scale, the
    /// formatter's own alignment being the MOVE's truncation (§2023:14.6.8.2); every other carrier — a float, a STANDARD-DECIMAL intermediate, an unsigned-wide
    /// item — lands at the RECEIVER's fraction scale (<see cref="PicInfo.ReceiverScale"/>, never <c>pic.Scale</c>: a masked item's point is in the mask) through the ONE
    /// edited landing (<see cref="NumericRenderer.EditedLandingNode"/>), unchecked for a MOVE, which keeps the low-order digits past the carrier and carries an unsigned
    /// item's full container range (DOC-A.1-179). ⛔ The formatter's alignment only TRUNCATES, so a native sender whose fraction the receiver drops under any other
    /// mode — the report's rounded implicit COMPUTE, §2023:13.18.53.4 GR2 — lands through the edited landing with that mode too, where ROUNDED MODE IS PROHIBITED raises
    /// rule 7 (otherwise <c>SOURCE IS WS-F ROUNDED</c> would print 1.55 as 1 into Z9). Under <paramref name="raiseOnSizeError"/> the Try format raises
    /// (<see cref="RaisingImage"/>).</summary>
    internal EmitExpr Edited(DataItem target, NumX e, CobolRounding rounding, bool raiseOnSizeError)
    {
        var b = B;
        var pic = target.OperandPic!;
        if (pic.IsFloatEdited)
        {
            var wide = NumericMove.RoundedWithinIntermediate(ctx, NumericRenderer.ExactWhole(e), pic, rounding);
            return raiseOnSizeError
                ? RaisingImage(target, image => NumericMove.TryEditedFloat(b, wide, target, rounding, FloatUnderflow.IsSizeError(ctx, pic, phrase: false), image))
                : NumericMove.EditedFloat(b, wide, target, rounding);
        }
        int ems = pic.ReceiverScale();
        e = NumericRenderer.TransferWide(e, ems, rounding, checkedTransfer: raiseOnSizeError, unsignedWide: false, lowOrderBits: 0);
        bool nativeScaled = e.Carrier == NumXCarrier.Scaled && (rounding == CobolRounding.Truncation || e.Scale <= ems);
        var value = nativeScaled ? new NumValue(e.Node, e.Scale) : new NumValue(NumericRenderer.EditedLandingNode(e, ems, rounding, checkedLanding: raiseOnSizeError), ems);
        return raiseOnSizeError
            ? RaisingImage(target, image => NumericMove.TryEdited(b, value, target, image))
            : rounding == CobolRounding.Prohibited ? NumericMove.EditedOrProhibited(b, ctx.Names, value, target)
            : NumericMove.Edited(b, value, target);
    }

    /// <summary>The raising image of an edited receiver (<see cref="Convert"/>'s <c>raiseOnSizeError</c>): the arm's Try format into a fresh image local, whose false
    /// answer — a value further from zero than the item permits, one nearer to zero where the edition makes that a size error with no phrase
    /// (<see cref="FloatUnderflow"/>), or a PROHIBITED value it cannot represent exactly — throws EC-SIZE-TRUNCATION (§2023:14.7.5 no-phrase rules 4 and 5): <c>(TryFormat(…, out var image, …) ? image : throw CobolSizeError.Truncation(detail))</c>.</summary>
    private EmitExpr RaisingImage(DataItem target, Func<EmitExpr, EmitExpr> tryFormat)
    {
        var b = B;
        string detail = $"the value cannot be stored in the numeric-edited item {target.CobolName ?? "FILLER"}: it is further from zero "
            + "than its picture permits, or ROUNDED MODE IS PROHIBITED and it is inexact (ISO §2023:14.7.5 — EC-SIZE-TRUNCATION)";
        return NumericMove.ImageOrThrow(b, ctx.Names, tryFormat, b.Call(RuntimeRefs.CobolSizeError.Truncation, null, b.Constant(Text, detail)));
    }

    /// <summary>⛔ A FLOAT RECEIVER (COMP-1/2/FLOAT-*, D16) holds the algebraic value in a native float/double — no PICTURE, no scaled-integer store, no SIZE ERROR (an
    /// arithmetic ±Inf is a valid value; §2023:14.6.8.3 GR1). §2023:14.6.13.2 dash-3: the source read is EC-DATA-NOT-FINITE-EXEMPT only when sending and receiving share
    /// the SAME floating-point usage specification (a verbatim copy, endianness aside); a fixed source or a DIFFERENT float usage keeps the <c>CobolFloat.Sending</c> check.
    /// An implicit COMPUTE never lands here: its receiver is a printable item, and "only the DISPLAY or NATIONAL phrase may be specified in any USAGE clause associated
    /// with a report group item" (§2023:13.18.60.3 SR7), so no floating-point receiver exists.</summary>
    private EmitExpr FloatConverted(BoundOperand source, DataItem target, PicInfo pic, bool raiseOnSizeError, EmitExpr? receiverProfile)
    {
        var b = B;
        if (raiseOnSizeError)
            throw new InvalidOperationException($"ElementaryMoveConverter.Convert: a raising implicit COMPUTE into the floating-point item {target.CobolName} (kb/Work PB4031)");
        var carrier = new PrimitiveType(pic.IsSingle ? Primitive.Single : Primitive.Double);
        // ⛔ A SAME-USAGE FLOAT MOVE IS A COPY, NOT A CONVERSION. §2023:14.9.25.4 GR6c: "When the receiving data item is described with the same usage specification as
        // the sending operand, the data in the sending operand is transferred to the receiving data item without change" — NOTE 3 names NaN representations as what that
        // preserves. The algebraic path below widens a binary32 sender to binary64, which QUIETS a signaling NaN, so the copy reads the sender on its OWN carrier
        // (NumericRenderer.FloatCarrier) and re-encodes only the receiver's endianness, which is the one change GR6 c) permits.
        if (source is BoundFieldOperand { Place: var sendingPlace } && sendingPlace.Item.Pic is { IsFloat: true } sp && sp.Usage == pic.Usage)
            return StorageForm(NumericRenderer.FloatCarrier(Tree.Places, sendingPlace, SendingRef.SameUsageMove), target, receiverProfile);
        NumX value = AllLiteralNumber(source, target) ?? num.AsNum(source, ReceiverContext.None, SendingRef.MoveToNumeric, keepWide: true);
        if (!value.Exact) value = NumericRenderer.LowerWide(value);
        // §2023:14.9.25.4 GR6d.4a: "If the algebraic value of the sending operand is farther from zero than is permitted by the usage specifications of the receiving
        // data item, the EC-DATA-OVERFLOW exception condition is set to exist" — a FATAL condition (Table 13), MOVE-only. THE TEST IS ON THE ALGEBRAIC VALUE, so a
        // decimal sender is handed over WHOLE (an SDIDI reaches ±9.999…E+6144 and collapses to ±Infinity in ToDouble). A non-decimal sender cannot exceed binary64
        // (a fixed-point item caps at 31 digits, a float item is already binary64), so it keeps the double-domain single-precision check; a fixed-point sender converts
        // to binary32 in ONE rounding (narrowing its binary64 is a second one, and a value just above a binary32 midpoint lands on the midpoint).
        EmitExpr stored = value.Dec || value.Exact
            ? b.Convert(b.Call(value.Exact ? RuntimeRefs.CobolFloat.StoreExactChecked : RuntimeRefs.CobolFloat.StoreChecked, null, value.Node, b.Constant(Bool, pic.IsSingle)), carrier,
                pic.IsSingle ? ConversionKind.NumericNarrowUnchecked : ConversionKind.Identity)
            : pic.IsSingle
                ? value.Real
                    ? b.Call(RuntimeRefs.CobolFloat.StoreSingleChecked, null, NumericRenderer.RealOf(value))
                    : b.Call(RuntimeRefs.CobolFloat.StoreScaledSingleChecked, null, NumericRenderer.ScaledSingleNode(value))
                : b.Convert(NumericRenderer.RealOf(value), carrier, ConversionKind.Identity);
        // A WINDOWED float receiver (Tier-B / image-stored) re-encodes as its IEEE window bytes.
        return StorageForm(stored, target, receiverProfile);
    }

    /// <summary>A fixed-point numeric receiver. A digit-only ALL "literal" repeats across the RECEIVER's digit positions (ISO §2023:8.3.3.6.4 GR2 — repetition to the
    /// associated item's size, truncated from the right; §2023:14.9.25.4 GR6d.3.b — a figurative sending operand takes the receiver's digit count, fraction digits
    /// included), so every digit position holds the pattern: ALL "5" → PIC 9(3) stores 555; → PIC 9V9 stores 5.0, the integer 55 aligned by decimal point (<see cref="AllLiteralNumber"/>). A float SOURCE lands
    /// at the receiver scale (MOVE truncates toward zero — §2023:14.6.8.2 GR2/GR4) through the ordinary store; a function whose value is on the exact wide form is
    /// TRANSFERRED at the receiver's scale, unchecked as a MOVE is, so the store keeps the value's own low-order digits (§2023:14.6.8.2 4: "transferred to the receiving
    /// digits with zero fill or truncation on either end as required"); and every carrier stores through the ONE store (<see cref="NumericRenderer.StoreNode"/>), narrowed
    /// to the receiver's carrier (<see cref="NumValue.Narrowed"/>). ⛔ AT 1985 AND 2002 THE SIGN IS THE SENDING OPERAND'S (§1985:VI.6.19.4 GR4b.1): an image-carried
    /// sign holder is written with the sender's sign over a zero result (<see cref="SendersSign"/>).</summary>
    private EmitExpr FixedPointConverted(BoundOperand source, DataItem target, CobolRounding rounding, bool raiseOnSizeError, bool unroundedCompute, EmitExpr? receiverProfile)
    {
        var b = B;
        NumX n = AllLiteralNumber(source, target) ?? num.AsNum(source, SenderContext(target), SendingRef.MoveToNumeric, keepWide: true);
        if (unroundedCompute) n = num.SidiMovedUnrounded(n);
        SendersSignCapture? signed = SendersSignStore.KeepsSendersSign(ctx.Data.DialectLevel, source, target) ? SendersSign(source, ref n) : null;
        int scale = target.OperandPic!.ReceiverScale();   // the ONE receiver-scale rule
        n = NumericRenderer.TransferWide(n, scale, rounding, checkedTransfer: raiseOnSizeError, target.OperandPic!.IsUnsignedWideBinary,
            raiseOnSizeError || rounding == CobolRounding.Prohibited ? 0 : target.OperandPic!.NativeBinaryBits);
        var profile = receiverProfile ?? Tree.Places.Profile(target);
        var stored = NumValue.Narrowed(b, NumericRenderer.StoreNode(n, scale, profile, rounding, raiseOnSizeError), NumValue.NarrowedCarrier(target.Pic!));
        if (signed is { } s)
            return s.Wrap(b, b.Call(RuntimeRefs.CobolNum.FormatImageSendersSign, null, NumValue.Widened(b, stored) ?? stored, s.Negative, profile));
        // A whole-group-aliased numeric-DISPLAY receiver stores its character image, not the raw carrier.
        return StorageForm(stored, target, profile);
    }

    /// <summary>A native carrier value in the storage form of <paramref name="item"/> itself: its image when the item is stored as its image
    /// (<see cref="DataItem.StoreAsImage"/>, <see cref="NumValue.ImageOfCarrier"/>), else the carrier. The item-level form of <see cref="PlaceTree.CarrierForm"/>, for a
    /// conversion that answers a value for an ITEM (a record, a print item, a formal) rather than a store into a place; a store into a place asks the place.</summary>
    private EmitExpr StorageForm(EmitExpr carrier, DataItem item, EmitExpr? profile = null) =>
        item.StoreAsImage ? NumValue.ImageOfCarrier(B, carrier, item, profile ?? Tree.Places.Profile(item)) : carrier;

    /// <summary>The sending operand's sign, read once: <see cref="Negative"/> is the test, and <see cref="Wrap"/> encloses the whole store when the test reads a
    /// captured value.</summary>
    /// <param name="Negative">A boolean: the sender is negative.</param>
    /// <param name="Capture">The sending value and the local that captures it, or null when the test reads no captured value (a literal).</param>
    private readonly record struct SendersSignCapture(EmitExpr Negative, (EmitExpr Value, Local Variable)? Capture)
    {
        /// <summary>The store, inside the capture of the sending value when there is one: <c>(value is var v ? store : default!)</c>, whose pattern variable is
        /// definitely assigned wherever the store reads it.</summary>
        public EmitExpr Wrap(EmitBuilder b, EmitExpr store) =>
            Capture is var (value, variable) ? b.Conditional(b.IsPattern(value, b.VarPattern(), variable), store, b.Default(store.Type)) : store;
    }

    /// <summary>⛔ THE SIGN OF THE SENDING OPERAND OF A 1985 OR 2002 NUMERIC STORE (§1985:VI.6.19.4 GR4b.1; DESIGN-data-model §2.1.1), read from what the operand IS,
    /// never from the truncated value: a negative literal is negative at compile time; an image-carried sign holder's sign is the one its characters carry, a negative
    /// zero's included (<c>CobolNum.ImageIsNegative</c>, so a negative zero moved on stays negative); every other sender's is its value's. ⛔ THE SENDER IS READ ONCE
    /// (§1985:VI.6.19.4 GR2: a subscript, reference modifier or function-identifier "is evaluated only once"): the one read is CAPTURED and both the sign and the value
    /// read the capture (<paramref name="n"/> is rewritten to read it). An image sender's capture is its image, and its value is decoded from it by the one windowed
    /// reader the place's own numeric read uses (<see cref="NumericRenderer.WindowedNode"/>); any other sender's capture is its value.</summary>
    private SendersSignCapture SendersSign(BoundOperand source, ref NumX n)
    {
        var b = B;
        switch (source)
        {
            case BoundNumericLiteral:
                return new(b.Constant(Bool, true), null);   // SendersSignStore.SenderMayBeNegative admitted it: a minus sign and a non-zero digit
            // (a reference-modified sender never reaches here: it is alphanumeric, so SenderMayBeNegative refused it)
            case BoundFieldOperand { Place: not TableAllPlace and var place } when SendersSignStore.HoldsNegativeZero(place.Item):
            {
                var image = b.NewLocal(ctx.Names.Next(NameStems.SenderHeld), StringType);
                var profile = Tree.Places.Profile(place.Item);
                n = NumericRenderer.WindowedNode(b.Load(b.LocalAt(image)), place.Item, place.Item.Pic!, SendingRef.MoveToNumeric, WindowedRead.Arithmetic, profile);
                return new(b.Call(RuntimeRefs.CobolNum.ImageIsNegative, null, b.Load(b.LocalAt(image)), Tree.Places.Profile(place.Item)), (Tree.Places.Read(place), image));
            }
            default:
            {
                var variable = b.NewLocal(ctx.Names.Next(NameStems.SenderHeld), n.Node.Type);
                var value = n.Node;
                n = n with { Node = b.Load(b.LocalAt(variable)), WithPrecision = null };
                return new(b.Call(IsNegativeOf(value.Type), null, b.Load(b.LocalAt(variable))), (value, variable));
            }
        }
    }

    /// <summary>The <c>CobolNum.IsNegative</c> overload of a sending value's carrier.</summary>
    private static MethodRef IsNegativeOf(EmitType type) => type switch
    {
        PrimitiveType { Kind: Primitive.Int64 } => RuntimeRefs.CobolNum.IsNegative_Int64,
        PrimitiveType { Kind: Primitive.Int128 } => RuntimeRefs.CobolNum.IsNegative_Int128,
        PrimitiveType { Kind: Primitive.UInt64 } => RuntimeRefs.CobolNum.IsNegative_UInt64,
        PrimitiveType { Kind: Primitive.UInt128 } => RuntimeRefs.CobolNum.IsNegative_UInt128,
        PrimitiveType { Kind: Primitive.Double } => RuntimeRefs.CobolNum.IsNegative_Double,
        _ when EmitTypeText.Same(type, RuntimeRefs.Types.CobolDec) => RuntimeRefs.CobolNum.IsNegative_CobolDec,
        _ when EmitTypeText.Same(type, RuntimeRefs.Types.CobolWide) => RuntimeRefs.CobolNum.IsNegative_CobolWide,
        _ when EmitTypeText.Same(type, RuntimeRefs.Types.CobolExact) => RuntimeRefs.CobolNum.IsNegative_CobolExact,
        _ => throw new InvalidOperationException($"a 1985 or 2002 sign holder's sending value of type {EmitTypeText.Format(type)} has no CobolNum.IsNegative overload"),
    };

    private static readonly PrimitiveType StringType = new(Primitive.String);
    private static readonly PrimitiveType Text = StringType;
    private static readonly PrimitiveType IntType = new(Primitive.Int32);
    private static readonly PrimitiveType CharType = new(Primitive.Char);
    private static readonly PrimitiveType Bool = new(Primitive.Boolean);
    private static readonly PrimitiveType Long = new(Primitive.Int64);
    private static readonly CtorRef StringOfFill = new(StringType, [CharType, IntType]);

    /// <summary>The RECEIVER-SCALE context a numeric MOVE source renders under (RV-15.68.4-1 half 2).
    /// <c>Receiverless</c> STAYS TRUE — the float family keeps its deliberate binary64
    /// sending value (only a genuinely receiver-less render keeps a float in binary64, per
    /// <see cref="ReceiverContext"/>'s own doc; MOVE's float landing owns the <c>ToScaled</c> at the receiver
    /// scale) — but the SCALE and the Int128-headroom cap now carry the ACTUAL receiver, so an exact-family
    /// intrinsic source renders at the precision the receiver can store instead of the receiver-less floor.
    /// Measured: <c>MOVE FUNCTION NUMVAL-C("$0.123456789") TO PIC S9(4)V9(9)</c> stored 0.123456000 while
    /// COMPUTE stored the exact value — §2023:15.68.4 RV1 carries no channel qualification. The scale mirrors
    /// <c>NumericStoreEmitter.ScaleOf</c> (a numeric-edited receiver's scale is its MASK's) and the digits
    /// <c>ReceiverContext.Of</c>'s integer-digit rule (from <c>DigitPositions</c>, never the '9' count — under-counting
    /// breaks the saturation-is-visible invariant).</summary>
    internal static ReceiverContext SenderContext(DataItem target)
    {
        if (target.Pic is not { } pic) return ReceiverContext.None;
        // The ONE receiver-scale rule (PicInfo.ReceiverScale): pic.Scale alone is 0 for a format-2 LOCALE item,
        // which would silently truncate a fractional sender.
        int scale = pic.ReceiverScale();
        return ReceiverContext.None with { Scale = scale, IntegerDigits = Math.Max(0, pic.DigitPositions - scale) };
    }
}
