// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Globalization;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Values.Numeric;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Verbs;


/// <summary>The one elementary MOVE conversion: the C# expression a sending operand
/// converts to when stored into an elementary receiver, <see cref="Convert"/>, with the receiving half of a character store
/// (<see cref="CharacterStore"/>), the characters a sender delivers (<see cref="SendingCharacters(BoundOperand, DataItem)"/>), the number a fill sends
/// (<see cref="AllLiteralNumber"/>, <see cref="FillNumber"/>) and the image a group sender gives a printable item
/// (<see cref="GroupSenderImage"/>). The MOVE statement (<see cref="MoveEmitter"/>), INITIALIZE (through it), the Report Writer, INVOKE
/// and CALL (<see cref="MovedRecordBuilder"/>) all call it by this name, so a rule of §2023:14.9.25.4 GR6 is written once. The report's
/// implicit COMPUTE reaches the rounding and the raising store through <see cref="Convert"/>'s explicit options, which no MOVE passes.</summary>
internal sealed class ElementaryMoveConverter(EmitContext ctx, NumericRenderer num)
{
    /// <summary>The characters an elementary MOVE delivers to a character receiver: alphanumeric,
    /// alphanumeric-edited, national, national-edited, numeric-edited (the GR5 alphanumeric-sender read aside) and
    /// boolean, whole item or reference-modified slice. ISO §2023:14.9.25.4 GR6a: "If the sending
    /// operand is described as being signed numeric, the operational sign is not moved; if the operational sign
    /// occupies a separate character position, that character is not moved and the size of the sending operand is
    /// considered to be one less than its actual size." GR6's own lead sentence performs the alphanumeric-to-national
    /// conversion "before any alignment" (here the two character sets correspond one for one, so the characters are the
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

    /// <summary>The numeric value a fill sends to a numeric or numeric-edited receiver, a digit-only <c>ALL "literal"</c> at every
    /// edition, and at every edition a HIGH-VALUE, LOW-VALUE or QUOTE whose character is a digit (a PROGRAM COLLATING
    /// SEQUENCE can make LOW-VALUE "5"), the one place the repeated string becomes a number, so the receiver's category and the
    /// edition's rule are decided once (the figurative being the same
    /// repeated string of one character as the ALL literal); <see langword="null"/> for any other source, which
    /// the MOVE statement then stores as a fill image (<c>NumericMove.BuildFillImage</c>). §1985:VI.6.19.4 GR3 puts every figurative constant but ZERO and
    /// SPACE in category alphanumeric, so the 1985 arm below is the same for the figurative as for the ALL literal; a fill
    /// of a character that is no digit sends no number, and the value of a numeric item holding it is the implementor's.
    /// The string is repeated to a length by §2023:8.3.3.6.4 GR2 and the digit string it makes is an unsigned integer by the
    /// move's own rule at every edition; the editions' texts differ in the length:
    /// <list type="bullet">
    /// <item>COBOL-85: the string is repeated "until the size of the resultant string is greater than or equal to the number of
    /// character positions in the associated data item" (§1985:IV.4.2.2.2.3), so a SIGN SEPARATE item counts its sign position
    /// and a numeric-edited item every position of its picture, the decimal point and the insertion characters included;
    /// the figurative constant belongs to category alphanumeric (§1985:VI.6.19.4 GR3), and "data is moved as if the sending
    /// operand were described as an unsigned numeric integer" (§1985:VI.6.19.4 GR4 b 3), aligned "by decimal point"
    /// (GR4 b), so the digits are an integer, <c>ALL "12"</c> into <c>PIC 9(3)V99</c> holds 121.00, exactly as the nonnumeric
    /// literal "12121" does, and into <c>PIC ZZ9.99</c> the integer 121212 edits as 212.00.</item>
    /// <item>COBOL-2002 on: "the number of digits is the same as the number of digits in the receiving operand ... If the
    /// receiving item is not an integer, the number of digits includes both those to the right and the left of the decimal
    /// point" (§2023:14.9.25.4 GR6 d 3 b). The digits are those of the operand the rule treats "as if it were an unsigned
    /// integer", aligned by decimal point: <c>ALL "12"</c> into <c>PIC 9(3)V99</c> is the integer 12121 and holds 121.00.
    /// §2002:G.1 item 2 states the result: ALL "9" into <c>PIC 99V99</c> gives "99.00 and not 99.99".</item>
    /// <item>A floating-point receiver, at every edition: its description gives no digit count, so the integer has as many digits as every integer of that length is
    /// held exactly (<see cref="PicInfo.FloatIntegerDigits"/>; docs/conformance/3.10): <c>ALL "5"</c> into FLOAT-SHORT is 5555555.</item>
    /// </list>
    /// A numeric-edited receiver is edited in both (§2023:14.9.25.4 GR6), through the numeric arm that edits a numeric sender
    /// - the image of the repeated characters was never an edited value. Up to 18 digit positions fold to a native
    /// <c>long</c>; more (COBOL-2002+ wide receivers, ISO §2023:13.18.40.3 SR14, and a 1985 edited picture) decode through the one
    /// deterministic digit decode (<c>NumericText.DigitMagnitude</c>, Int128).</summary>
    private NumX? AllLiteralNumber(BoundOperand source, DataItem target) => FillNumber(ctx, source, target) is { } fill
        ? fill.Digits.Length <= NumValue.LongDigits
            ? new NumX(B.Constant(Long, long.Parse(fill.Digits, CultureInfo.InvariantCulture)), fill.Scale)
            : new NumX(B.Call(RuntimeRefs.NumericText.DigitMagnitude_String, null, B.Constant(Text, fill.Digits)), fill.Scale)
        : null;

    /// <summary>The unsigned digit string a fill sends to <paramref name="target"/> and the scale it is aligned at (<see cref="AllLiteralNumber"/>'s rule, whose
    /// documentation states it), or <see langword="null"/> when the fill sends no number: the one decision this converter and the numeric MOVE's nodes
    /// (<see cref="NumericMove"/>) both read. Up to 18 digits are a <c>long</c>; more are decoded by <c>NumericText.DigitMagnitude</c>.</summary>
    internal static (string Digits, int Scale)? FillNumber(EmitContext ctx, BoundOperand source, DataItem target)
    {
        // Whether the fill sends a number, and its digits, are the bound fact (MoveClassifier.SendsNumber through
        // FillNumberDigits); this repeats the digits to the width the edition gives.
        if (target.OperandPic is not { } pic || MoveClassifier.FillNumberDigits(source, target) is not { } literal) return null;
        bool level1985 = !DialectBehaviors.IsActive(DialectBehavior.FillNumberSpansReceiverDigits, ctx.Data.DialectLevel);
        bool edited = pic.Category is PicCategory.NumericEdited;
        int width = pic.IsFloat ? pic.FloatIntegerDigits
            : level1985
            ? edited ? pic.Length : pic.ZonedWidth
            : pic.IsFloatEdited ? pic.FloatSignificandDigits()
            : edited ? pic.DigitPositions : pic.Digits;
        // The sender is an unsigned integer at every edition, so its scale is 0 (§1985:VI.6.19.4 GR4b, §2002:14.8.24.3 GR4b,
        // §2014:14.9.24.3 GR6d.3, §2023:14.9.25.4 GR6d.3); the move aligns it by decimal point.
        return (EmitText.RepeatToWidth(literal, Math.Max(width, 1)), 0);
    }

    /// <summary>True when a MOVE source carries a numeric value for the §2023:14.9.25.4 GR5 editing path into a
    /// numeric-edited receiver: a numeric literal/expression, figurative ZERO, a numeric data item, or a
    /// numeric-edited data item (GR5 + GR6d.1, a numeric-edited sender is de-edited to its numeric value, which may be
    /// signed, before being re-edited into the receiver mask). A plain alphanumeric source is not numeric: it moves
    /// as characters (the §2023:14.9.25.3 Table-16 unsigned-integer edit at the fall-through arm).</summary>
    private bool IsNumericOperand(BoundOperand source, DataItem target) => source switch
    {
        BoundNumericLiteral or BoundComputedOperand => true,
        BoundFigurative { Kind: 'Z' } => true,
        BoundFigurative or BoundAllLiteral => MoveClassifier.SendsNumber(source, target),   // a fill whose characters are digits
        BoundFieldOperand f => f.Place.Item.Pic?.Category is PicCategory.Numeric or PicCategory.NumericEdited,
        _ => false,
    };

    /// <summary>The receiving half of an elementary MOVE of characters, the store of
    /// <paramref name="chars"/> (the sending operand's characters, a string, its operational sign
    /// already dropped, §2023:14.9.25.4 GR6a) into an elementary receiver of <paramref name="target"/>'s non-numeric
    /// description, at <paramref name="width"/> (an <c>int</c>: the PICTURE length, or an ANY LENGTH receiver's runtime length). One
    /// place for both the MOVE statement (<see cref="Convert"/>) and §2023:14.2.3 GR9's record at the activation boundary
    /// (<see cref="MovedRecordBuilder.MovedRecord"/>), so a receiving rule cannot be taught to one and not the other:
    /// <list type="bullet">
    ///   <item>a dynamic-length receiver takes the characters whole (§2023:8.5.1.10.4, <see cref="ReceivingStore.DynamicCharacters"/>);</item>
    ///   <item>an alphanumeric-edited or national-edited one edits them by simple insertion (§2023:13.18.40.5 Table 7), the mask
    ///     and the item's editing rules from the one PicInfo;</item>
    ///   <item>a numeric-edited one reads them as an unsigned integer and edits it (§2023:14.9.25.4 GR5, NC104A MOVE-TEST-F1-39:
    ///     "12345" → $12,345.00);</item>
    ///   <item>an alphanumeric or national one aligns them (§2023:14.6.8: left-justified, space-filled, a JUSTIFIED one
    ///     right-justified, §2023:13.18.32; national characters are stored as alphanumeric ones are, one for one);</item>
    ///   <item>a boolean one converts each character ('1' to boolean one, every other character to zero, determination
    ///     D-B5: §2023:14.6.8.6 transfers "after any necessary conversion" and no rule names the conversion
    ///     of a character that is not a boolean one) and then pads and left-fills with boolean zeros (§2023:14.6.8.6;
    ///     JUSTIFIED §2023:13.18.32.4 GR2), so DISPLAY of the item and the boolean operators over it agree.</item>
    /// </list>
    /// <para>The boolean-receiver store (<c>CobolBool.Store</c>) is the one every emitter that stores CHARACTERS into a boolean item asks (a storage-area store, a GR4 group
    /// move or a READ, asks <c>ReceivingStore.StorageCharacters</c>, which converts through <c>CobolBool.FromCharacters</c>). The next paragraph is the determination, word for word as in
    /// docs/conformance D-B5; the documentation audit (<c>scripts/docchecks/design.py</c>) checks that it stays so:</para>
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
            return b.Call(RuntimeRefs.CobolEdit.FormatSimpleInsertion, null, chars, ctx.Masks.Of(b, target));
        switch (pic.Category)
        {
            case PicCategory.NumericEdited:
                return Edited(target, new NumX(new NumNodes(b).FromAlphanumeric(chars, sending: true, wide: SendingRefRules.MoveTo(pic) is SendingRef.MoveToWideNumeric), 0), CobolRounding.Truncation, raiseOnSizeError: false);
            case PicCategory.Boolean:   // converts, then fits (D-B5): the one boolean store, CobolBool.Store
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

    /// <summary>The image a group sender gives a printable item. A report SOURCE identifier-1 "specifies the
    /// sending data item of the implicit MOVE statement" (§1985:XIII.3.18.3 SR2; §2023:13.18.53.4 GR1), and "any move that is
    /// not an elementary move is treated exactly as if it were an alphanumeric to alphanumeric elementary move, except that
    /// there is no conversion of data" (§1985:VI.6.19.4 GR5), so a group sender is never converted by the receiver's category:
    /// SOURCE a group holding <c>4X7</c> over <c>PIC 999</c> prints <c>4X7</c>, as <c>MOVE G TO N3</c> stores it. This is the
    /// character image <see cref="GroupMove"/>'s group-to-elementary store stores for a fixed-length receiver, the sending image fitted
    /// to the item's storage area (§2023:14.6.8), then decoded from that area by <see cref="ReceivingStore.StorageCharacters(EmitBuilder, DataItem, EmitExpr, bool)"/>,
    /// stopping short of the store because a printable item has no storage: the characters are the printed field. Callers ask
    /// <see cref="MoveClassifier.IsGroupSender"/> first; <see cref="Convert"/> is the elementary-sender conversion.</summary>
    public EmitExpr GroupSenderImage(BoundOperand source, DataItem target) =>
        ReceivingStore.GroupMoveCharacters(B, target, StorageImage.GroupMoveSender(Tree, Characters, source, "group MOVE into"));

    /// <summary>The value a MOVE source converts to when stored into <paramref name="target"/>, in the item's storage form (the image of an item stored as its image).
    /// <paramref name="runtimeWidth"/> - the receiver's runtime character count, an <c>int</c> built fresh at each ask, for an ANY LENGTH
    /// receiver (ISO §2023:13.18.2.4 GR1: the item behaves as n repetitions of its picture symbol where n is the
    /// activating argument's length, so a MOVE stores at the carrier's current length, never Pic.Length=1);
    /// null (every other receiver) keeps the compile-time width.</summary>
    /// <param name="source">The sending operand.</param>
    /// <param name="target">The elementary receiver, or a bit or national group that receives as one.</param>
    /// <param name="runtimeWidth">Builds the character count of an ANY LENGTH receiver, null for a receiver whose width is
    /// its PICTURE's.</param>
    /// <param name="rounding">The ROUNDING MODE of the transfer. A MOVE never passes it (§2023:14.6.8.2 GR4's
    /// alignment truncates by rule) and the default therefore preserves that. The one caller that does is the
    /// REPORT SECTION's implicit COMPUTE: §2023:13.18.53.4 GR2 ("If the ROUNDED phrase is specified, the implicit
    /// COMPUTE statement has the corresponding ROUNDED phrase") and §2023:13.18.54.4 GR4 ("the content of the sum
    /// counter is computed according to the general rules for the COMPUTE statement with the ROUNDED phrase").
    /// A rounded implicit transfer is still this conversion (the receiver's PICTURE governs the store either
    /// way) so the mode is threaded rather than a second conversion written.</param>
    /// <param name="raiseOnSizeError">The raising final transfer of that same implicit COMPUTE, when the statement that
    /// presents the item has EC-SIZE-TRUNCATION checking enabled: §2023:14.7.5's no-phrase rule 4 ("if the
    /// result of the arithmetic statement is a value further from zero than permitted for the associated resultant data
    /// item, the EC-SIZE-TRUNCATION exception condition is set to exist") and rule 5 (the PROHIBITED-inexact value). Each
    /// numeric arm then lands through its checked form and its Try store, the forms the arithmetic statement's store
    /// takes under checking (<c>NumericStoreEmitter.StoreArith</c>), and a failed store throws the condition as a
    /// <c>CobolSizeError</c>, the expression-position shape <c>FixedPointStore.StoreOrRaise</c> already gives the fixed-point
    /// arm. A MOVE never passes it (§2023:14.6.8.2 GR4 truncates by rule, and MOVE is not in §2023:14.7.5's list of statements the
    /// size error condition may occur as a result of). It governs the receivers an implicit COMPUTE can have, numeric
    /// and numeric-edited (§2023:13.18.53.3 SR3), and nothing else. It is the final transfer only: the operations that develop
    /// the result take the checked kernels from the render's own checking state (<c>NumericRenderer.Taken</c>, from <c>EcState.EnabledChecks</c>, which the
    /// report compose sets for its checked render, <c>ReportClauseEmitter.UnderPresentingChecking</c>), as every other
    /// receiver-less render does.</param>
    /// <param name="compute">The statement the conversion is: an implicit COMPUTE, whose sending operand takes the conversion the ARITHMETIC clause in force prescribes
    /// (<see cref="NumericRenderer.ComputeSent"/>), or a MOVE, which moves the value as it is.</param>
    /// <param name="receiverProfile">The numeric profile of <paramref name="target"/> when it is declared by another unit, a method's formal parameter, whose
    /// profile is its owner class's field (<c>InvokeArgumentEmitter.OwnerProfile</c>), not a field of the invoking program, or null to read it from this unit's place tree.</param>
    public EmitExpr Convert(BoundOperand source, DataItem target, Func<EmitExpr>? runtimeWidth = null,
        CobolRounding rounding = CobolRounding.Truncation, bool raiseOnSizeError = false, ImplicitCompute compute = ImplicitCompute.None, EmitExpr? receiverProfile = null)
    {
        var b = B;
        using var family = b.Family(EmitFamily.Move);
        // An implicit COMPUTE is an arithmetic statement, whose transfer is by the arithmetic of its operand (§2002:8.8.1.3): under ARITHMETIC IS STANDARD the value of
        // `SOURCE IS A + B` over FLOAT-LONG items is a binary64 that is edited as native arithmetic edits it. No receiver of one is of a native usage (FloatConverted).
        using var arithmetic = compute is ImplicitCompute.None ? null : (Scoped<bool>.RestoreScope?)ctx.NativeArithmeticOperation.Push(NativeOperands.IsNativeOperand(source));
        var pic = target.OperandPic!;   // an elementary receiver's picture, or a bit / national group's as-if picture
        // The figurative's category is the receiver's character context, §2023:14.9.25.4 GR7 Table 17, i.e. its Table 2
        // class: a numeric-edited USAGE NATIONAL receiver makes HIGH-/LOW-VALUE national.
        // A DYNAMIC LENGTH receiver (ISO §2023:8.5.1.10.4 / §2023:13.18.19): store the sender's DISPLAY image, replacing the
        // old content, with the new length = the sending length truncated on the right to the LIMIT and no padding
        // (the minimum length is zero, §2023:13.18.19.4 GR1). A figurative constant other than `ALL literal` has a
        // sending length of one character (§2023:8.3.3.6.4 GR3b), so MOVE SPACE/ZERO/HIGH-VALUE/… each store a single
        // fill character (length 1), never length 0; a zero-length literal "" is a BoundStringLiteral whose characters
        // are "" (length 0, honoring §2023:14.9.25.4 GR2's NOT-SPACE-substituted rule for the dynamic-length receiver).
        // SendingCharacters already gives every source's characters (a figurative as new string(fill, 1)), so the
        // dynamic store is exhaustive. A PIC X/N dynamic-length item carries no edit mask, so this precedes the
        // fixed-width figurative/ALL and numeric-edited paths below.
        if (target.HeldInPlace) return SendingCharacters(source, target);   // the place of the characters, which PlaceTree.Write takes
        if (target.IsDynamicLength)   // the one elementary character receiving store owns §2023:8.5.1.10.4
            return CharacterStore(target, SendingCharacters(source, target), () => b.Constant(IntType, 0));
        Func<EmitExpr> width = runtimeWidth ?? (() => b.Constant(IntType, pic.Length));   // the string-category store width (§2023:13.18.2.4 GR1)
        // A whole-width fill goes through the editor, never around it, when the receiver edits. §2023:8.3.3.6.4 GR2
        // and §2023:14.9.25.4 GR6 are two different steps and both apply: the figurative / ALL-literal source is first
        // repeated "until the size of the resultant string is greater than or equal to the number of character
        // positions in the associated data item", and then the move performs "any editing specified for … the
        // receiving data item", so an insertion position still takes its own character, `MOVE SPACES TO
        // PIC XX/XX` yields `  /  ` (NIST NC223A INI-TEST-GF-1) and `MOVE ALL "X"` yields `XX/XX`. The two guards
        // below therefore share one predicate, PicInfo.IsCharacterEdited, and defer to the edited arm.
        // The other exception is figurative ZERO into a numeric-edited receiver, which is the numeric value 0
        // edited into the mask ('ZZ9.99' shows '  0.00', not a zero-fill).
        if (source is BoundFigurative f && pic.Category is not PicCategory.Numeric
            && !(f.Kind is 'Z' && pic.Category is PicCategory.NumericEdited) && !pic.IsCharacterEdited
            && AllLiteralNumber(source, target) is null)   // a digit fill into a numeric-edited receiver is a value to edit
            // Category-aware fill: a national/boolean receiver's HIGH/LOW-VALUE reads its own sequence (the
            // explicit national PCS extremes when declared, else the implementor's fixed national characters) never the alphanumeric
            // program collating sequence's extreme (§2023:8.3.3.6.4 GR6/GR7 over the national sequence).
            return Fill(MoveClassifier.FillFor(f, target), width());
        // ALL "literal" repeats the literal to the receiver width (ISO §2023:8.3.3.6.4 GR2). An ANY LENGTH
        // receiver's width exists only at runtime: repeat at runtime, then width-fit (§2023:13.18.2.4 GR1).
        // (A digit-only ALL into a numeric-EDITED receiver is a numeric value to edit, never the image: AllLiteralNumber.)
        if (source is BoundAllLiteral a && pic.Category is not PicCategory.Numeric && !pic.IsCharacterEdited
            && AllLiteralNumber(source, target) is null)
            return runtimeWidth is null
                ? LongText.Repeated(b, a.Literal, pic.Length)
                : AlphanumericMove.Fit(b, b.Call(RuntimeRefs.CobolString.Repeat, null, b.Constant(Text, a.Literal), runtimeWidth()), runtimeWidth(), justified: false);

        // The edited character categories (alphanumeric-edited and national-edited) take one arm, above the
        // per-category switch, because §2023:13.18.40.5 Table 7 gives them one type of editing between them ("Simple
        // insertion") and nothing else. ISO §2023:14.9.25.4 GR6 makes the editing part of every valid elementary move,
        // and GR6 a) the alignment: "When an alphanumeric, alphanumeric-edited, national, or national-edited data item
        // is a receiving operand, alignment and any necessary space filling shall take place as defined in 14.6.8".
        if (pic.IsCharacterEdited)
        {
            if (MoveClassifier.IsNationalGroupSender(source))   // GR6: "no editing or de-editing takes place"
                return AlphanumericMove.Fit(b, SendingCharacters(source, target), width(), target.Justified);
            // A figurative or ALL-literal source supplies the fill §2023:8.3.3.6.4 GR2 computes (repeated to the
            // receiver's size) as the edit's sending characters, which the data positions then consume in
            // order while each insertion position takes its own character. The figurative fill is the
            // category-aware one, so a national-edited receiver's HIGH/LOW-VALUE reads the national sequence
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
            // A numeric source moving to a numeric-edited receiver is edited into the receiver's picture
            // (ISO §2023:14.9.25.4 GR6, "any editing specified for … the receiving data item"; GR6 a) alignment);
            // an alphanumeric source stays a plain character move.
            case PicCategory.NumericEdited when IsNumericOperand(source, target):
                // A function whose value is on the exact wide form (an exact-family call over an argument expression past the
                // Int128 carrier) is kept exact here and transferred at the mask's scale, so the edit sees
                // the value's own low-order digits and not its 34-digit image.
                var sent = AllLiteralNumber(source, target) ?? num.AsNum(source, ReceiverContext.SendingTo(target.Pic), SendingRefRules.MoveTo(target.Pic), keepWide: true);
                return Edited(target, Sent(sent, compute), rounding, raiseOnSizeError);
            // An elementary alphanumeric source into a numeric-edited receiver is a legal move (§2023:14.9.25.3
            // Table 16): the sending characters are treated as an unsigned integer and edited into the mask
            // (§2023:14.9.25.4 GR5, NC104A MOVE-TEST-F1-39: "12345" → $12,345.00), never a plain character copy.
            // (A group sender never reaches here, GR4 makes that a group move, no editing.)
            // Every other sender into a numeric-edited, alphanumeric, national or boolean receiver is its characters
            // (a signed numeric source drops its operational sign, ISO §2023:14.9.25.4 GR6a) through the one receiving half.
            // Figurative ZERO into a boolean receiver already early-returned above as a '0' fill; the SR7-illegal
            // figurative shapes never reach emit (bind-rejected, MoveCategoryLegality).
            case PicCategory.NumericEdited or PicCategory.Alphanumeric or PicCategory.National or PicCategory.Boolean:
                return CharacterStore(target, SendingCharacters(source, target), width);
            case PicCategory.Numeric when pic.IsFloat:
                return FloatConverted(source, target, pic, raiseOnSizeError, receiverProfile);
            case PicCategory.Numeric:
                return FixedPointConverted(source, target, rounding, raiseOnSizeError, compute, receiverProfile);
            default:
                throw new InvalidOperationException($"ElementaryMoveConverter.Convert: a {pic.Category} receiver has no elementary move ({target.CobolName})");
        }
    }

    /// <summary>A figurative constant's fill character repeated to <paramref name="width"/> positions (§2023:8.3.3.6.4 GR2).</summary>
    private EmitExpr Fill(char fill, EmitExpr width) => B.New(StringOfFill, B.Constant(CharType, fill), width);

    /// <summary>A numeric value edited into a numeric-edited receiver (§2023:14.9.25.4 GR6). A floating-point numeric-edited receiver takes the sender's
    /// exact form, no alignment to a mask scale (it has none), and the transfer's mode rounds the significand to the mask's digits: TRUNCATION for a MOVE
    /// (§2023:14.6.8.4 GR2), the clause's own for the report's rounded implicit COMPUTE. A wide value reaches it with every digit (<see cref="NumericRenderer.ExactWhole"/>): a significand holds up to
    /// 36 (§2023:13.18.40.3 SR15), past the SDIDI's 34. A fixed-point mask takes a scaled <c>Int128</c>: a native scaled sender passes at its own scale, the
    /// formatter's own alignment being the MOVE's truncation (§2023:14.6.8.2); every other carrier (a float, a standard-decimal intermediate, an unsigned-wide
    /// item) lands at the receiver's fraction scale (<see cref="PicInfo.ReceiverScale"/>, never <c>pic.Scale</c>: a masked item's point is in the mask) through the one
    /// edited landing (<see cref="NumericRenderer.EditedLandingNode"/>), unchecked for a MOVE, which keeps the low-order digits past the carrier and carries an unsigned
    /// item's full container range (DOC-A.1-179). The formatter's alignment only truncates, so a native sender whose fraction the receiver drops under any other
    /// mode (the report's rounded implicit COMPUTE, §2023:13.18.53.4 GR2) lands through the edited landing with that mode too, where ROUNDED MODE IS PROHIBITED raises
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
                ? RaisingImage(target, image => NumericMove.TryEditedFloat(ctx, b, wide, target, rounding, FloatUnderflow.IsSizeError(ctx, pic, phrase: false), image))
                : NumericMove.EditedFloat(ctx, b, wide, target, rounding);
        }
        int ems = pic.ReceiverScale();
        e = NumericRenderer.TransferWide(e, ems, rounding, checkedTransfer: raiseOnSizeError, unsignedWide: false, lowOrderBits: 0);
        bool nativeScaled = e.Carrier is ScaledCarrier && (rounding == CobolRounding.Truncation || e.Scale <= ems);
        var value = nativeScaled ? new NumValue(e.Node, e.Scale) : new NumValue(NumericRenderer.EditedLandingNode(e, ems, rounding, checkedLanding: raiseOnSizeError), ems);
        return raiseOnSizeError
            ? RaisingImage(target, image => NumericMove.TryEdited(ctx, b, value, target, image))
            : rounding == CobolRounding.Prohibited ? NumericMove.EditedOrProhibited(ctx, b, value, target)
            : NumericMove.Edited(ctx, b, value, target);
    }

    /// <summary>The raising image of an edited receiver (<see cref="Convert"/>'s <c>raiseOnSizeError</c>): the arm's Try format into a fresh image local, whose false
    /// answer, a value further from zero than the item permits, one nearer to zero where the edition makes that a size error with no phrase
    /// (<see cref="FloatUnderflow"/>), or a PROHIBITED value it cannot represent exactly, throws EC-SIZE-TRUNCATION (§2023:14.7.5 no-phrase rules 4 and 5): <c>(TryFormat(…, out var image, …) ? image : throw CobolSizeError.Truncation(detail))</c>.</summary>
    private EmitExpr RaisingImage(DataItem target, Func<EmitExpr, EmitExpr> tryFormat)
    {
        var b = B;
        string detail = $"the value cannot be stored in the numeric-edited item {target.CobolName ?? "FILLER"}: it is further from zero "
            + "than its picture permits, or ROUNDED MODE IS PROHIBITED and it is inexact (ISO §2023:14.7.5 — EC-SIZE-TRUNCATION)";
        return NumericMove.ImageOrThrow(b, ctx.Names, tryFormat, b.Call(RuntimeRefs.CobolSizeError.Truncation, null, b.Constant(Text, detail)));
    }

    /// <summary>A float receiver (COMP-1/2/float-*) holds the algebraic value in a native float/double, no PICTURE, no scaled-integer store, no SIZE ERROR (an
    /// arithmetic ±Inf is a valid value; §2023:14.6.8.3 GR1). §2023:14.6.13.2 dash-3: the source read is exempt from EC-DATA-NOT-FINITE only when sending and receiving share
    /// the same floating-point usage specification (a verbatim copy, endianness aside); a fixed source or a different float usage keeps the <c>CobolFloat.Sending</c> check.
    /// An implicit COMPUTE never lands here: its receiver is a printable item, and "only the DISPLAY or NATIONAL phrase may be specified in any USAGE clause associated
    /// with a report group item" (§2023:13.18.60.3 SR7), so no floating-point receiver exists.</summary>
    private EmitExpr FloatConverted(BoundOperand source, DataItem target, PicInfo pic, bool raiseOnSizeError, EmitExpr? receiverProfile)
    {
        var b = B;
        if (raiseOnSizeError)
            throw new InvalidOperationException($"ElementaryMoveConverter.Convert: a raising implicit COMPUTE into the floating-point item {target.CobolName}");
        var carrier = new PrimitiveType(pic.IsSingle ? Primitive.Single : Primitive.Double);
        // A same-usage float MOVE is a copy, not a conversion. §2023:14.9.25.4 GR6c: "When the receiving data item is described with the same usage specification as
        // the sending operand, the data in the sending operand is transferred to the receiving data item without change", NOTE 3 names NaN representations as what that
        // preserves. The algebraic path below widens a binary32 sender to binary64, which quiets a signaling NaN, so the copy reads the sender on its own carrier
        // (NumericRenderer.FloatCarrier) and re-encodes only the receiver's endianness, which is the one change GR6 c) permits.
        if (source is BoundFieldOperand { Place: var sendingPlace } && sendingPlace.Item.Pic is { IsFloat: true } sp && sp.Usage == pic.Usage)
            return StorageForm(NumericRenderer.FloatCarrier(Tree.Places, sendingPlace, SendingRef.SameUsageMove), target, receiverProfile);
        NumX value = AllLiteralNumber(source, target) ?? num.AsNum(source, ReceiverContext.SendingTo(pic), SendingRefRules.MoveTo(pic), keepWide: true);
        SendersSignCapture? signed = SendersSignStore.CanSendNegativeZero(source) ? SendersSign(source, ref value) : null;
        if (value.Carrier is not ExactCarrier) value = NumericRenderer.LowerWide(value);
        // §2023:14.9.25.4 GR6d.4a: "If the algebraic value of the sending operand is farther from zero than is permitted by the usage specifications of the receiving
        // data item, the EC-DATA-OVERFLOW exception condition is set to exist": a fatal condition (Table 13), MOVE-only. The test is on the algebraic value, so a
        // decimal sender is handed over whole (an SDIDI reaches ±9.999…E+6144 and collapses to ±Infinity in ToDouble). A non-decimal sender cannot exceed binary64
        // (a fixed-point item caps at 31 digits, a float item is already binary64), so it keeps the double-domain single-precision check; a fixed-point sender converts
        // to binary32 in one rounding (narrowing its binary64 is a second one, and a value just above a binary32 midpoint lands on the midpoint).
        EmitExpr stored = value.Carrier is SdidiCarrier or ExactCarrier
            ? b.Convert(b.Call(value.Carrier is ExactCarrier ? RuntimeRefs.CobolFloat.StoreExactChecked : RuntimeRefs.CobolFloat.StoreChecked, null, value.Node, b.Constant(Bool, pic.IsSingle)), carrier,
                pic.IsSingle ? ConversionKind.NumericNarrowUnchecked : ConversionKind.Identity)
            : pic.IsSingle
                ? value.Carrier is Binary64Carrier
                    ? b.Call(RuntimeRefs.CobolFloat.StoreSingleChecked, null, NumericRenderer.RealOf(value))
                    : b.Call(RuntimeRefs.CobolFloat.StoreScaledSingleChecked, null, NumericRenderer.ScaledSingleNode(value))
                : b.Convert(NumericRenderer.RealOf(value), carrier, ConversionKind.Identity);
        // The sign is the sender's over a zero too (§2023:14.9.25.4 GR6d.2.a): the item's binary64 or binary32 represents it, and the conversion by value does not.
        if (signed is { } s)
            stored = s.Wrap(b, b.Call(pic.IsSingle ? RuntimeRefs.CobolFloat.SendersSignSingle : RuntimeRefs.CobolFloat.SendersSign, null, stored, s.Negative));
        // A windowed float receiver (Tier-B / image-stored) re-encodes as its IEEE window bytes.
        return StorageForm(stored, target, receiverProfile);
    }

    /// <summary>The sending value as the statement <paramref name="compute"/> sends it.</summary>
    private NumX Sent(NumX value, ImplicitCompute compute) =>
        compute is ImplicitCompute.None ? value : num.ComputeSent(value, rounded: compute is ImplicitCompute.Rounded);

    /// <summary>A fixed-point numeric receiver. A digit-only ALL "literal" repeats across the receiver's digit positions (ISO §2023:8.3.3.6.4 GR2, repetition to the
    /// associated item's size, truncated from the right; §2023:14.9.25.4 GR6d.3.b, a figurative sending operand takes the receiver's digit count, fraction digits
    /// included), so every digit position holds the pattern: ALL "5" → PIC 9(3) stores 555; → PIC 9V9 stores 5.0, the integer 55 aligned by decimal point (<see cref="AllLiteralNumber"/>). A float SOURCE lands
    /// at the receiver scale (MOVE truncates toward zero, §2023:14.6.8.2 GR2/GR4) through the ordinary store; a function whose value is on the exact wide form is
    /// transferred at the receiver's scale, unchecked as a MOVE is, so the store keeps the value's own low-order digits (§2023:14.6.8.2 4: "transferred to the receiving
    /// digits with zero fill or truncation on either end as required"); and every carrier stores through the one store (<see cref="NumericRenderer.StoreNode"/>), narrowed
    /// to the receiver's carrier (<see cref="NumValue.Narrowed"/>). The sign is the sender's (§2023:14.9.25.4 GR6d.2.a, §1985:VI.6.19.4 GR4b.1): an image-carried
    /// sign holder is written with the sender's sign over a zero result (<see cref="SendersSign"/>).</summary>
    private EmitExpr FixedPointConverted(BoundOperand source, DataItem target, CobolRounding rounding, bool raiseOnSizeError, ImplicitCompute compute, EmitExpr? receiverProfile)
    {
        var b = B;
        if (SendersSignStore.IsContentCopy(source, target)) return NumericMove.ContentCopy(b, Tree.Places, ((BoundFieldOperand)source).Place);
        NumX n = Sent(AllLiteralNumber(source, target) ?? num.AsNum(source, ReceiverContext.SendingTo(target.Pic), SendingRefRules.MoveTo(target.Pic), keepWide: true), compute);
        SendersSignCapture? signed = SendersSignStore.KeepsSendersSign(source, target) ? SendersSign(source, ref n) : null;
        int scale = target.OperandPic!.ReceiverScale();   // the one receiver-scale rule
        n = NumericRenderer.TransferWide(n, scale, rounding, checkedTransfer: raiseOnSizeError, target.OperandPic!.IsUnsignedWideBinary,
            raiseOnSizeError || rounding == CobolRounding.Prohibited ? 0 : target.OperandPic!.NativeBinaryBits);
        var profile = receiverProfile ?? Tree.Places.Profile(target);
        var stored = NumValue.Narrowed(b, NumericRenderer.StoreNode(n, profile, rounding, raiseOnSizeError), NumValue.NarrowedCarrier(target.Pic!));
        if (signed is { } s)
            return s.Wrap(b, b.Call(RuntimeRefs.NumericImage.FormatImageSendersSign, null, NumValue.Widened(b, stored) ?? stored, s.Negative, profile));
        // A whole-group-aliased numeric-DISPLAY receiver stores its character image, not the raw carrier.
        return StorageForm(stored, target, profile);
    }

    /// <summary>A native carrier value in the storage form of <paramref name="item"/> itself: its image when the item is stored as its image
    /// (<see cref="DataItem.StoreAsImage"/>, <see cref="NumValue.ImageOfCarrier"/>), else the carrier. The item-level form of <see cref="PlaceTree.CarrierForm"/>, for a
    /// conversion that answers a value for an item (a record, a print item, a formal) rather than a store into a place; a store into a place asks the place.</summary>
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

    /// <summary>The sign of the sending operand of a numeric store (§2023:14.9.25.4 GR6d.2.a, §1985:VI.6.19.4 GR4b.1), read from what the operand is,
    /// never from the truncated value: a negative literal is negative at compile time; an image-carried sign holder's sign is the one its characters or its sign nibble carry, a
    /// negative zero's included (<c>ZonedImage.ImageIsNegative</c>, so a negative zero moved on stays negative); a floating-point item's is its content's, sign bit included
    /// (<c>NumericImage.IsNegativeContent</c>); a function that returns the content of an argument has that content's (<see cref="DecimalFunctionRenderer.SelectedContent"/>); every other
    /// sender's is its value's. The sender is read once
    /// (§2023:14.9.25.4 GR1, §1985:VI.6.19.4 GR2: a subscript, reference modifier or function-identifier "is evaluated only once"): the one read is captured and both the sign and the value
    /// read the capture (<paramref name="n"/> is rewritten to read it). An image sender's capture is its image, and its value is decoded from it by the one windowed
    /// reader the place's own numeric read uses (<see cref="NumericRenderer.WindowedNode"/>); any other sender's capture is its value.</summary>
    private SendersSignCapture SendersSign(BoundOperand source, ref NumX n)
    {
        var b = B;
        switch (source)
        {
            case BoundNumericLiteral:
                return new(b.Constant(Bool, true), null);   // SendersSignStore admitted it: it is written with a minus sign
            // (a reference-modified sender never reaches here: it is alphanumeric, so SenderMayBeNegative refused it)
            case BoundFieldOperand { Place: not TableAllPlace and var place } when SendersSignStore.HoldsNegativeZero(place.Item):
            {
                var image = b.NewLocal(ctx.Names.Next(NameStems.SenderHeld), StringType);
                var profile = Tree.Places.Profile(place.Item);
                n = NumericRenderer.WindowedNode(b.Load(b.LocalAt(image)), place.Item, place.Item.Pic!, SendingRef.MoveToNumeric, WindowedRead.Arithmetic, profile);
                return new(b.Call(RuntimeRefs.ZonedImage.ImageIsNegative, null, b.Load(b.LocalAt(image)), Tree.Places.Profile(place.Item)), (Tree.Places.Read(place), image));
            }
            default:
            {
                bool content = SendersSignStore.CanSendNegativeZero(source);
                if (source is BoundComputedOperand { IsNumericFunctionValue: true, Expr: BoundIntrinsicCall call } && num.Intrinsics.Decimals.SelectedContent(call) is { } selected) n = selected;
                var variable = b.NewLocal(ctx.Names.Next(NameStems.SenderHeld), n.Node.Type);
                var value = n.Node;
                n = n with { Node = b.Load(b.LocalAt(variable)), WithPrecision = null };
                var isNegative = content && value.Type is PrimitiveType { Kind: Primitive.Double } ? RuntimeRefs.NumericImage.IsNegativeContent : IsNegativeOf(value.Type);
                return new(b.Call(isNegative, null, b.Load(b.LocalAt(variable))), (value, variable));
            }
        }
    }

    /// <summary>The <c>NumericImage.IsNegative</c> overload of a sending value's carrier.</summary>
    private static MethodRef IsNegativeOf(EmitType type) => type switch
    {
        PrimitiveType { Kind: Primitive.Int64 } => RuntimeRefs.NumericImage.IsNegative_Int64,
        PrimitiveType { Kind: Primitive.Int128 } => RuntimeRefs.NumericImage.IsNegative_Int128,
        PrimitiveType { Kind: Primitive.UInt64 } => RuntimeRefs.NumericImage.IsNegative_UInt64,
        PrimitiveType { Kind: Primitive.UInt128 } => RuntimeRefs.NumericImage.IsNegative_UInt128,
        PrimitiveType { Kind: Primitive.Double } => RuntimeRefs.NumericImage.IsNegative_Double,
        _ when EmitTypeText.Same(type, RuntimeRefs.Types.CobolDec) => RuntimeRefs.NumericImage.IsNegative_CobolDec,
        _ when EmitTypeText.Same(type, RuntimeRefs.Types.CobolWide) => RuntimeRefs.NumericImage.IsNegative_CobolWide,
        _ when EmitTypeText.Same(type, RuntimeRefs.Types.CobolExact) => RuntimeRefs.NumericImage.IsNegative_CobolExact,
        _ => throw new InvalidOperationException($"a sign holder's sending value of type {EmitTypeText.Format(type)} has no NumericImage.IsNegative overload"),
    };

    private static readonly PrimitiveType StringType = new(Primitive.String);
    private static readonly PrimitiveType Text = StringType;
    private static readonly PrimitiveType IntType = new(Primitive.Int32);
    private static readonly PrimitiveType CharType = new(Primitive.Char);
    private static readonly PrimitiveType Bool = new(Primitive.Boolean);
    private static readonly PrimitiveType Long = new(Primitive.Int64);
    private static readonly CtorRef StringOfFill = new(StringType, [CharType, IntType]);
}
