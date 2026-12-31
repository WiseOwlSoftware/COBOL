// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound.Rules;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Editions.Intrinsics;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

using Core = CobolParserCore;

/// <summary>LENGTH and BYTE-LENGTH (§2023:15.50, §2023:15.14): the content of argument-1 is not read, so its length is a literal, or an
/// expression over the lengths that only the run time knows. Its item is identified all the same, which tests its subscripts (<see cref="Identified"/>).</summary>
internal sealed class LengthBinder(BinderContext ctx, StatementBindContext host, IntrinsicArgumentBinder arguments, IntrinsicCallTail tail)
{
    /// <summary>The catalog's row of FUNCTION BYTE-LENGTH, whose value <c>LENGTH OF identifier</c> is at every edition.</summary>
    internal static readonly IntrinsicSig ByteLength =
        IntrinsicCatalog.TryGet("BYTE-LENGTH", out var row) ? row : throw new InvalidOperationException("the intrinsic catalog has no BYTE-LENGTH");

    /// <summary>The value of <c>LENGTH OF identifier</c> (the nonstandard extension <c>ExtensionIds.LengthOf</c>): the bytes the identifier occupies, so the fold FUNCTION
    /// BYTE-LENGTH has (<see cref="BindLengthFold"/>) and not FUNCTION LENGTH's, which counts a national item's characters and a bit item's positions. The operand is the
    /// identifier it is, a function-identifier included. A table element written without its subscripts is one element, as IBM Enterprise COBOL and GnuCOBOL
    /// have it: no occurrence of a fixed-length element is longer than another.</summary>
    internal BoundExpr BindLengthOf(Core.LengthOfPhraseContext phrase)
    {
        ctx.Edition.Extension(ExtensionIds.LengthOf, WrittenSource.Of(phrase));
        using var measured = ctx.Data.Procedure.ShowsValues.Push(true);
        if (phrase.dataReference() is { } dref && UnsubscriptedElement(dref) is { } element)
            return tail.Folded(ByteLength, [], new BoundNumLiteral(element.ByteWidth.ToString(System.Globalization.CultureInfo.InvariantCulture)));
        var written = (Antlr4.Runtime.ParserRuleContext)phrase.GetChild(phrase.ChildCount - 1);
        List<BoundOperand> operand = [host.SendingId.BindFormat(written, "LENGTH OF")];
        if (host.Operand.ScreenIndexNameOperand(operand[0], WrittenSource.Of(written), "LENGTH OF"))
            return BoundFailure.Refused<BoundExprError>(ctx.Edition, "LENGTH OF");
        return tail.Folded(ByteLength, operand, Identified(ByteLength, operand, BindLengthFold(ByteLength, operand, bytes: true)));
    }

    /// <summary>The fixed-length table element <paramref name="dref"/> names with no subscript, or null for every other reference.</summary>
    private DataItem? UnsubscriptedElement(Core.DataReferenceContext dref)
    {
        WrittenReference reference = dref;
        if (reference.Head is null || ctx.Refs.NamedItem(reference) is not { IsTableElement: true } item || HasRuntimeLength(item) || item.IsAnyLength || item.IsDynamicLength)
            return null;
        return ctx.Refs.ResolveTableOperand(reference) is { SubscriptCount: 0, IsReferenceModified: false } operand ? operand.Item : null;
    }

    /// <summary>FUNCTION LENGTH (§2023:15.50.4) and FUNCTION BYTE-LENGTH (§2023:15.14.4) are one fold: which
    /// argument shapes fold at compile time, which route to the run-time body and how an inadmissible argument is reported is one
    /// rule with two units, positions (<paramref name="bytes"/> false) and bytes (true). A repair to an arm applies to both units. An arm asks the unit only where the count
    /// differs; the literal admission is the one per-function rule (§2023:15.50.3 AR1 admits a boolean literal, §2023:15.14.3 AR1
    /// does not).
    /// <para>LENGTH: the argument's length in character positions. A literal or a
    /// fixed-size item folds to its compile-time size: <c>ItemLength.Positions</c> gives the character-position
    /// count (digits + a separate-sign position for numerics, §2023:13.18.52; PICTURE length otherwise; the leaf-sum
    /// for groups; P positions occupy none). A nested string-function argument keeps a runtime <c>.Length</c>
    /// over its rendered fixed-width image (the image length is the count). Reference-modified, occurs-depending and variable-length arguments have runtime lengths
    /// (§2023:15.50.4 rules 4/7), computed at run time.</para>
    /// <para>BYTE-LENGTH (§2023:15.14.4 RV1): the same shapes counted in bytes: an alphanumeric literal is 1 byte per
    /// character, a national literal 2 (D-N1), a fixed data item its <see cref="DataItemLayout.extension(DataItem).ByteWidth"/> (the pinned per-usage
    /// widths), and the run-time shapes take the run-time body, whose ByteLength arm counts bytes.</para></summary>
    private BoundExpr BindLengthFold(IntrinsicSig sig, List<BoundOperand> args, bool bytes) => args[0] switch
    {
        // A zero-length literal has length zero (§2023:8.5.4, "a data item or a literal whose … length at runtime is
        // zero"; §2023:15.50.4 RV2/r3 count its positions, §2023:15.14.4 RV1 its bytes): there is no Math.Max(1, …) clamp,
        // so `""` and `N""` answer 0.
        BoundStringLiteral s when !bytes => new BoundNumLiteral(s.Value.Length.ToString()),
        BoundStringLiteral { Category: PicCategory.National } s => new BoundNumLiteral((PicInfo.BytesPerPositionOf(Usage.National) * s.Value.Length).ToString()),
        BoundStringLiteral { Category: PicCategory.Alphanumeric } s => new BoundNumLiteral(s.Value.Length.ToString()),
        // A BYTE-LENGTH literal of any OTHER class, in practice a BOOLEAN literal. §2023:15.14.3 AR1 admits "an alphanumeric or
        // national literal" and stops there, where §2023:15.50.3 AR1 admits "an alphanumeric, national, or boolean literal": the one
        // admission the two functions do not share.
        BoundStringLiteral => tail.InadmissibleArgument(sig,
            $"is a literal of a class {tail.ArgumentClause(sig, "§2023:15.14.3 AR1")} does not admit — it takes an alphanumeric or national literal "
            + "(a boolean literal is admissible to FUNCTION LENGTH, " + IntrinsicCitations.BareRule(ctx.Edition.Edition, "§2023:15.50.3 AR1") + ", but not here)", tail.ArgumentClause(sig, "§2023:15.14.3 AR1")),
        // A reference-modified argument is legal and its LENGTH is the runtime channel's answer. §2023:15.50.3 AR1 admits "a data item of any class or category", and §2023:8.4.3.3.3 SR5 makes a
        // reference-modified item a data item, so `FUNCTION LENGTH(WS-NAME(1:5))` is conforming source.
        // `IntrinsicRenderer`'s Length arm renders its argument through the one
        // string channel, and a ref-modified place renders as the substring, so the runtime `.Length` over that
        // image is §2023:15.50.4's character-position count, for the literal `(1:5)` form and the runtime `(I:L)` form
        // alike, and the omitted-length `(I:)` form comes out right because the substring already ends where the
        // item does.
        BoundFieldOperand { Place: RefModPlace } => new BoundIntrinsicCall(sig, args, PicCategory.Numeric) { Arithmetic = ctx.Options.Arithmetic },
        // A group whose LENGTH is a runtime value, an OCCURS DEPENDING table beneath it (§2023:15.50.4 RV4b),
        // dynamic-length elementary items or dynamic-capacity tables beneath it (r7, the §2023:8.5.1.12.1
        // variable-length group), in any combination, is one arm and one builder, so a dynamic-length leaf sitting beside the table is counted with it (separate arms would under-count with no
        // diagnostic). The builder derives every subordinate's place from the group's own path, so a subscripted
        // group works too, and names the one shape it will not sum (a runtime-length item inside a table
        // element, a per-occurrence loop) instead of miscounting it.
        BoundFieldOperand g when g.Place.Item.IsGroup && HasRuntimeLength(g.Place.Item) =>
            VariableLengthGroupSum(sig, g, bytes),
        // An ANY LENGTH item's length exists only at runtime (ISO §2023:13.18.2.4 GR1, n = the length of the
        // corresponding argument): never the compile-time fold, always the runtime .Length over the carrier
        // (the same BoundIntrinsicCall channel a nested string-function argument uses).
        BoundFieldOperand { Place.Item.IsAnyLength: true } =>
            new BoundIntrinsicCall(sig, args, PicCategory.Numeric) { Arithmetic = ctx.Options.Arithmetic },
        // A dynamic-length item's LENGTH is its current length in bytes (ISO §2023:15.50.4 RV6, unlike the
        // character-position count of rules 2/3), never a compile-time fold. A PIC X item has one byte per character
        // position, so the runtime .Length over the native string is the answer (the ANY LENGTH channel); a PIC N
        // (national) item has 2 (D-N1), read from the storage channel.
        // BYTE-LENGTH's run-time body (the renderer's ByteLength arm) counts the storage bytes already (§2023:15.14.4 RV5), so only
        // LENGTH asks the doubling.
        BoundFieldOperand { Place.Item: { IsDynamicLength: true, Pic.Usage: Usage.National } } =>
            new BoundIntrinsicCall(sig, args, PicCategory.Numeric) { Arithmetic = ctx.Options.Arithmetic, LengthInBytes = !bytes },
        BoundFieldOperand { Place.Item.IsDynamicLength: true } =>
            new BoundIntrinsicCall(sig, args, PicCategory.Numeric) { Arithmetic = ctx.Options.Arithmetic },
        // §2023:15.50.4 RV1, an elementary boolean item's LENGTH is in boolean positions, not in the character
        // positions it occupies: "If argument-1 is a bit group item, an elementary boolean data item, a boolean
        // literal, or a type declaration for a boolean item, the returned value is an integer equal to the length
        // of argument-1 in boolean positions." For a USAGE BIT item the occupancy is ceil(n/8), so reading the
        // item's width would answer 1 for `PIC 1(8) USAGE BIT` instead of 8.
        // Boolean positions and occupied positions differ for a bit item, so r1 and r3 are two rules and r1 needs its own arm.
        // Both usages come here: a DISPLAY-form boolean item (§2023:13.18.60.3 SR13(b)) is equally "an elementary
        // boolean data item", and for it the answer is unchanged because occupancy is the boolean-position count.
        // BYTE-LENGTH counts the bytes the item occupies (§2023:15.14.4 RV1), the fixed fold below.
        BoundFieldOperand { Place.Item: { IsElementary: true, Pic.Category: PicCategory.Boolean } b } when !bytes =>
            new BoundNumLiteral(b.Pic!.Length.ToString()),
        // The fixed fold, ItemLength.Positions: §2023:15.50.4 RV2 gives an elementary
        // usage-national item its national positions; r3 gives everything else, an alphanumeric group, a
        // DISPLAY leaf, a COMP/PACKED leaf, an INDEX/POINTER/COMP-1/COMP-2 carrier, its length "in alphanumeric
        // character positions", which under the 1-byte-per-position model is its byte width (a POINTER is 8, and a
        // group of X(3) and N(2) is 7).
        BoundFieldOperand f => new BoundNumLiteral((bytes ? f.Place.Item.ByteWidth : ItemLength.Positions(f.Place.Item)).ToString()),
        // A function-identifier is the data item its §2023:15.2 type describes, whatever that type is:
        // §2023:15.50.3 AR1's "a data item of any class or category" admits it (§2023:8.4.3.2.1). The arm covers every result type, not only the
        // three string types, so an integer, numeric or index result does not fall to the catch-all below, which
        // calls it "a numeric literal".
        // Asked of the binder's statement, never the tree's shape: the expression binder drops grouping
        // parentheses, so `(FUNCTION ABS(N))` - an arithmetic expression (§2023:8.8.1.1), no data item - binds to the same call the sole
        // function does, and a tree-shape arm would admit it (and the boolean `(FUNCTION BOOLEAN-OF-INTEGER(5 4))`, a boolean expression
        // enclosed in parentheses, §2023:8.8.2) where `(X9)` and `(FUNCTION TRIM(X9))` are refused. FunctionValue is set through
        // OperandOf only for a function written unparenthesized (IsSoleFunctionIdentifier), whatever tree the call lowered to: the BoundBinary a
        // variable-length group's LENGTH lowers to is a function-identifier too, and its temporary is the run-time LENGTH's.
        BoundComputedOperand { FunctionValue: true } or BoundNumericLiteral { FunctionValue: true } =>
            FunctionResultLength(sig, args, bytes),
        // An address-identifier creates "a unique data item of class pointer" (§2023:8.4.3.11.4 GR1 / §2023:8.4.3.13.4 GR1), so
        // r1's "a data item of any class or category" admits it, and its length is the pointer item's r3 length:
        // the same carrier width a USAGE POINTER / PROGRAM-POINTER item folds to above.
        BoundAddressOperand => new BoundNumLiteral(DataItemLayout.PointerByteWidth.ToString(System.Globalization.CultureInfo.InvariantCulture)),
        // A figurative constant is a legal LENGTH argument, and the arm below refuses only the
        // NUMERIC literal. One arm standing for two rules would enforce neither:
        // §2023:15.50.3 AR1 restricts a literal argument to "an alphanumeric, national, or boolean literal", which
        // excludes a NUMERIC literal, but says nothing about figurative constants, and §2023:8.3.3.6.3 SR1 admits one
        // "whenever 'literal' appears in a format" except where the literal is restricted to NUMERIC (a) or a
        // syntax rule prohibits it (b). Neither exception applies, and §2023:8.3.3.6.4 GR1 makes SPACE/QUOTE an
        // alphanumeric character value here: precisely what r1 permits. So `FUNCTION LENGTH(SPACE)` is legal.
        // The length is §2023:8.3.3.6.4 GR3's, the "length not specified by the context" case that a bare argument is:
        //   (b) a figurative other than ALL literal-1 is one character;
        //   (c) otherwise, the length of literal-1.
        // Both are compile-time constants, so they fold exactly like the literal arm above rather than reaching
        // the runtime channel.
        BoundFigurative => new BoundNumLiteral("1"),                                     // §2023:8.3.3.6.4 GR3b
        BoundAllLiteral a => new BoundNumLiteral(a.Literal.Length.ToString()),           // §2023:8.3.3.6.4 GR3c
        // A counter register (LINAGE-/LINE-/PAGE-COUNTER) is a data item, "a temporary unsigned integer data item"
        // (§2023:8.4.3.14.4 GR1 / §2023:8.4.3.15.4 GR1), so §2023:15.50.3 AR1's "a data item of any class or category" admits it;
        // it does not fall to the default arm below, which would refuse it as "a numeric literal". Its
        // length is that of its implicit description (docs/conformance, "the counter registers' declared
        // description"): d positions for LINAGE-COUNTER's PIC 9(d) USAGE DISPLAY item, the 4 bytes of a 32-bit
        // binary integer for LINE-/PAGE-COUNTER, AlgebraicRanges.CounterRegisterByteLength.
        BoundComputedOperand { CounterRegisterValue: true, Expr: var reg } when AlgebraicRanges.CounterRegisterByteLength(reg) is { } regBytes =>
            new BoundNumLiteral(regBytes.ToString(System.Globalization.CultureInfo.InvariantCulture)),
        // An argument that already failed to bind (a nested call the binder rejected) is already loud, no
        // second, misattributed report ("is a numeric literal") on top of it.
        // The function's type is Integer whatever it is given, so the call stays one: only an operand Wise Owl COBOL has not built is carried.
        BoundOperandError { IsUnbuilt: true } e => BoundFailure.Carry<BoundExprError>(e.Feature, e.IsUnbuilt),
        BoundOperandError or BoundComputedOperand { Expr: BoundExprError { IsUnbuilt: false } } =>
            new BoundIntrinsicCall(sig, args, PicCategory.Numeric) { Arithmetic = ctx.Options.Arithmetic },
        // A numeric literal is not a valid LENGTH argument: §2023:15.50.3 AR1 admits only "an alphanumeric,
        // national, or boolean literal" (a numeric *data item* is allowed as "a data item of any class or
        // category", handled by the BoundFieldOperand arm above).
        // A boolean expression (a B-operator argument) is neither an identifier nor a literal:
        // §2023:15.50.3 AR1 admits an item, a literal, a based entry or a type-name; name what was written, never
        // "a numeric literal".
        BoundBoolOperand when bytes => tail.InadmissibleArgument(sig,
            $"is a boolean expression, which {tail.ArgumentClause(sig, "§2023:15.14.3 AR1")} does not admit — it takes an alphanumeric or national "
            + "LITERAL, a based entry, a type-name, or a DATA ITEM of any class", tail.ArgumentClause(sig, "§2023:15.14.3 AR1")),
        BoundBoolOperand => tail.InadmissibleArgument(sig,
            $"is a boolean expression, which {tail.ArgumentClause(sig, "§2023:15.50.3 AR1")} does not admit — it takes an alphanumeric, national or "
            + "boolean LITERAL, a based entry, a type-name, or a DATA ITEM of any class (write the expression's "
            + "result to a boolean item and take its LENGTH)", tail.ArgumentClause(sig, "§2023:15.50.3 AR1")),
        _ when bytes => tail.InadmissibleArgument(sig,
            $"is {WrittenForm(args[0])}, which {tail.ArgumentClause(sig, "§2023:15.14.3 AR1")} does not admit — it takes an alphanumeric or national "
            + "literal, a based entry, a type-name, or a DATA ITEM of any class (a numeric ITEM is fine)",
            tail.ArgumentClause(sig, "§2023:15.14.3 AR1")),
        _ => tail.InadmissibleArgument(sig,
            $"is {WrittenForm(args[0])}, which {tail.ArgumentClause(sig, "§2023:15.50.3 AR1")} does not admit — it takes "
            + ctx.Edition.Edition.Choose("a nonnumeric literal or a data item of any class or category (a numeric ITEM is fine)",
                "an alphanumeric, national or boolean literal, a based entry, a type-name, or a DATA ITEM of any class (a numeric ITEM is fine)"),
            tail.ArgumentClause(sig, "§2023:15.50.3 AR1")),
    };

    /// <summary>What a LENGTH / BYTE-LENGTH argument that reached the catch-all was, in the words the diagnostic
    /// names it with: the catch-all names each shape it receives instead of saying "a numeric literal" for all of them, so an arithmetic
    /// expression (<c>FUNCTION LENGTH(A + B)</c>) draws no message about a literal nobody wrote.
    /// Only these shapes can get there: every data item, counter register, figurative, ALL literal, boolean expression and
    /// string literal has an arm above, and so does every function-identifier the length folds measure. A parenthesized
    /// function, <c>(FUNCTION ABS(N))</c>, or counter register, <c>(LINAGE-COUNTER)</c>, is the arithmetic expression it is written
    /// as and, when the function returns a boolean, the boolean expression (§2023:8.8.2) - never the function-identifier or the data item.
    /// Every function-identifier has an arm, the <see cref="BoundBinary"/> of a variable-length group's own
    /// LENGTH included, so none reaches here.</summary>
    private static string WrittenForm(BoundOperand arg) => arg switch
    {
        BoundNumericLiteral { FunctionValue: false } => "a numeric literal",
        BoundComputedOperand { Expr: BoundIntrinsicCall { ResultCategory: PicCategory.Boolean } } => "a boolean expression",
        _ => "an arithmetic expression",
    };

    /// <summary>The one arm for a function-identifier argument of LENGTH and BYTE-LENGTH. §2023:8.4.3.2.1:
    /// "A function-identifier references the unique data item that results from the evaluation of a function", and
    /// §2023:15.4 places the returned value in "a temporary elementary data item" of the §2023:15.2 type's class and category,
    /// so §2023:15.50.3 AR1 / §2023:15.14.3 AR1's "a data item of any class or category" admits every function result, and its
    /// length is that item's, by the type:
    /// <list type="bullet">
    /// <item>Alphanumeric (§2023:15.2 GR1, implicit usage display), national (item 3, implicit usage national) and
    /// boolean (item 2, implicit usage bit): a runtime length, the result's string image. LENGTH counts its
    /// positions (§2023:15.50.4 RV1 boolean positions, r2 national positions, r3 alphanumeric positions); BYTE-LENGTH counts
    /// its bytes, which the renderer's ByteLength arm turns into 1 per alphanumeric position, 2 per national position
    /// (D-N1) and ceil(positions / 8) per boolean (§2023:15.14.4 RV4, the item "does not occupy an integral number of
    /// bytes").</item>
    /// <item>Integer (item 5), numeric (item 4): a runtime length too, the bytes of the §2023:15.4 temporary
    /// (<c>FunctionValueField.ByteLength</c>, rendered through <c>FunctionDeviceText.Field</c>). §2023:15.4.1 leaves "the
    /// characteristics and representation of the returned value" to the implementor under native arithmetic, and
    /// Wise Owl COBOL takes those of GnuCOBOL 3.2.0: the temporary is one item that DISPLAY shows and LENGTH
    /// measures: a copy of the argument ABS, MAX, MIN, an odd MEDIAN and a single MEAN return, a fixed-width integer
    /// (DATE-OF-INTEGER, DAY-OF-INTEGER), or the item the value describes (a 4-byte or 8-byte binary item, or its DISPLAY digits).
    /// So <c>FUNCTION LENGTH(FUNCTION ABS(S))</c> is the size of S, not a fixed S9(30) for every
    /// numeric function (docs/conformance DOC-A.1-92). Its length is §2023:15.50.4 RV3's alphanumeric
    /// positions / §2023:15.14.4 RV1's bytes, the same number for a non-national item.</item>
    /// <item>Index (item 6): a class-index item (§2023:8.5.2.8 GR2), whose length is the index carrier's, the same
    /// <see cref="PicInfo.IndexItem"/> a USAGE INDEX data item has.</item>
    /// </list></summary>
    /// <remarks>The argument is a <see cref="BoundComputedOperand"/> over the call (or over the <see cref="BoundBinary"/> sum of a
    /// variable-length group's LENGTH), or the literal the binder folded a
    /// constant function to (<see cref="BoundNumericLiteral.FunctionValue"/>, <c>FUNCTION LENGTH(FUNCTION LENGTH(X))</c>);
    /// the fold's value is an integer or numeric one, so it takes the numeric arm: a folded literal is the numeric
    /// literal's own field (<c>FunctionDeviceText.Field</c>).</remarks>
    private BoundExpr FunctionResultLength(IntrinsicSig sig, List<BoundOperand> args, bool bytes)
    {
        // An INDEX result is the index carrier, a compile-time constant. Every other result, string or numeric, is measured at run time.
        if (args[0] is BoundComputedOperand { Expr: BoundIntrinsicCall fn } && fn.ResultType is IntrinsicType.Index)
        {
            var item = new DataItem { Level = 1, CobolName = "__FN-RESULT", ClrName = "__fnResult", Pic = PicInfo.IndexItem };
            return new BoundNumLiteral((bytes ? item.ByteWidth : ItemLength.Positions(item)).ToString());
        }
        return new BoundIntrinsicCall(sig, args, PicCategory.Numeric) { Arithmetic = ctx.Options.Arithmetic };   // the renderer measures the result image (string) or the temporary (FunctionDeviceText)
    }

    /// <summary>
    /// FUNCTION LENGTH (§2023:15.50.2): argument-1 plus the optional PHYSICAL keyword.
    /// </summary>
    /// <remarks>
    /// <para><b>PHYSICAL is a keyword, not an argument</b>, and the generic argument path would count it as one:
    /// `FUNCTION LENGTH(WS-G PHYSICAL)` (conforming source) would be rejected with "COBOL1504: FUNCTION LENGTH
    /// takes 1 argument(s); 2 given". Consumed here exactly as ANYCASE is for the NUMVAL-C
    /// family, so no grammar change is needed: a bare word already parses as an argument context.</para>
    /// <para><b>What it returns is an implementor determination, and §2023:15.50.4 RV8 is the one that makes it
    /// small.</b> r8's closing sentence: <i>"If argument-1 is physically located where it is defined, LENGTH
    /// returns the same value that would be returned had the PHYSICAL argument not been specified."</i> Wise Owl COBOL
    /// determines that a variable-length group is physically located where it is defined: the rule asks about argument-1,
    /// the group, whose storage is the record its description entry defines. Its dynamic-capacity tables and dynamic-length
    /// items hold their content outside the record (A.1 item 61), which moves them and not the group, and r7 counts them at
    /// their current capacity and length. So PHYSICAL returns the r7 value, and r8's middle sentence ("the returned value
    /// includes only the length of the implementor-defined pointer") has no group to speak of. Recorded in
    /// <c>docs/conformance</c> per §2023:4.2.16.</para>
    /// <para>The keyword is therefore accepted and semantically transparent: rejecting it
    /// would reject legal source.</para>
    /// </remarks>
    internal BoundExpr BindLengthFamily(IntrinsicSig sig, IReadOnlyList<Core.FunctionArgumentContext> argCtxs)
    {
        bool physical = false, isByte = sig.Id == IntrinsicFunction.ByteLength;
        using var measured = ctx.Data.Procedure.ShowsValues.Push(true);
        var operands = new List<BoundOperand>();
        DataItem? typeArg = null;
        for (int i = 0; i < argCtxs.Count; i++)
        {
            var a = argCtxs[i];
            using var _ = ctx.Edition.At(a);
            // Positional: §2023:15.50.2 / §2023:15.14.2 print `argument-1 [ PHYSICAL ]`,
            // and PHYSICAL is not a reserved word (§2023:8.10 has no row; reserved-words.json r2023: false), so the
            // word is the keyword only in the keyword's position, after argument-1, last, once. Anywhere
            // else it is an ordinary word: `LENGTH(PHYSICAL)` measures a data item named PHYSICAL (an unordered
            // swallow would consume the user's data-name and degrade the call to zero arguments).
            if (arguments.KeywordWordOf(a) == "PHYSICAL" && operands.Count == 1 && !physical && i == argCtxs.Count - 1)
            {
                physical = true;
                // PHYSICAL is a 2014 introduction: the printed 2002 format is `( argument-1 )`, and below
                // 2014 the word is an ordinary user word (reserved-words.json r85/r2002 false), so the construct gate
                // answers here, once for LENGTH and BYTE-LENGTH, exactly as TRIM's argument-2 and EXCEPTION-FILE's argument do.
                ConstructRegistry.Check(ctx.Edition.Edition, ctx.Edition.Sink, Constructs.LengthPhysicalArgument2014,
                    $"the PHYSICAL phrase of FUNCTION {sig.Name}");
                continue;
            }
            // A type-name argument (§2023:15.50.3 AR1 / §2023:15.14.3 AR1): the length of the type
            // declaration, for a subordinate OCCURS DEPENDING, "the rules of the OCCURS clause for a receiving
            // data item" (§2023:15.50.4 RV4a / §2023:15.14.4 RV2a): the maximum the template's widths hold when data-name-1 is
            // inside the type (§2023:13.18.38.4 GR8b), data-name-1's value when it is outside (GR8a; TypeDeclarationLength).
            if (arguments.TypeNameArgument(a) is { } t) { typeArg = t; operands.Add(new BoundNumericLiteral("0").PlacedAt(a)); continue; }   // a placeholder for the arity count
            operands.Add(arguments.BindArgOperand(a, sig));
        }
        if (operands.Count != 1)
        {
            string format = IntrinsicCitations.Rule(ctx.Edition.Edition, isByte ? "§2023:15.14.2" : "§2023:15.50.2");
            // the phrase is 2014's (§2002:15.39.1, §2014:15.46.1)
            ctx.Edition.Error(DiagnosticArms.IntrinsicFunctionFormInvalid.FunctionTakesArgument1PhysicalOperand, sig.Name, format,
                operands.Count);
            return BoundFailure.Refused<BoundExprError>(ctx.Edition, $"FUNCTION {sig.Name} arity");
        }
        if (typeArg is not null)
        {
            using var _ = ctx.Edition.On(operands[0]);
            // §2023:15.3's second trailing sentence: "If any function permits a type
            // declaration as an argument, the type declaration shall not describe a variable-length group."
            if (IsVariableLengthGroup(typeArg))
            {
                ctx.Edition.Error(DiagnosticArms.IntrinsicArgumentClass.TypeDeclarationDescribesVariableLengthGroup, sig.Name,
                    typeArg.DisplayName, IntrinsicCitations.Rule(ctx.Edition.Edition, "§2023:15.3"));
                return BoundFailure.Refused<BoundExprError>(ctx.Edition, $"FUNCTION {sig.Name} type argument");
            }
            return tail.Folded(sig, operands, RecordTree.HasOdoBeneath(typeArg)
                ? TypeDeclarationLength(sig, typeArg, isByte)
                : new BoundNumLiteral((isByte ? typeArg.ByteWidth : ItemLength.Positions(typeArg)).ToString()));
        }
        // The §2023:15.3 screen, after this binder's own arity check as the generic path orders it. A fold
        // builds no call, so it is the one phrase arm that does not end in PhraseCall.
        tail.CheckArgumentClasses(sig, operands);
        using var argument = ctx.Edition.On(operands[0]);
        _ = physical;   // §2023:15.50.4 RV8 / §2023:15.14.4 RV7, see the remarks: transparent under this implementation's determination.
        // Through Folded, like every fold: a folded literal carries its function's §2023:15.2 type and name, which the
        // function-identifier screens (IntegerArgumentRules.NumericFunctionResult, §2023:8.4.3.2.3 SR11/SR12) read. This binder returns
        // before the generic path's LENGTH / BYTE-LENGTH arms, which therefore do not exist.
        return tail.Folded(sig, operands, Identified(sig, operands, BindLengthFold(sig, operands, bytes: isByte)));
    }

    /// <summary>The length <paramref name="fold"/> after the identification of argument-1 (§2023:14.6.4, whose order of steps has the subscripts, and which exempts no
    /// function's argument): a subscript outside its table is EC-BOUND-SUBSCRIPT (§2023:8.4.2.3.4 GR2) although the length does not depend on it. A length read from
    /// the item at run time tests them itself, and a compilation group that enables none of the conditions keeps the literal.</summary>
    private BoundExpr Identified(IntrinsicSig sig, List<BoundOperand> args, BoundExpr fold) =>
        fold is BoundNumLiteral length && args[0] is BoundFieldOperand { Place: var place } && ctx.Data.OperandBoundsChecking && ItemIdentification.BoundsTests(place).Any()
            && HostIntegers.TryHostValue(length.Text, out int described)
            ? new BoundIntrinsicCall(sig, args, PicCategory.Numeric) { Arithmetic = ctx.Options.Arithmetic, DescribedLength = described }
            : fold;

    /// <summary>Does this group have a DYNAMIC LENGTH elementary item somewhere beneath it? (§2023:15.50.4 r7b.)
    /// Recursive, because r7 says "all subordinate", not "all immediate children".</summary>
    private static bool HasDynamicLengthLeaf(DataItem g) =>
        g.StorageChildren.Any(c => c.IsDynamicLength || (c.IsGroup && HasDynamicLengthLeaf(c)));

    /// <summary>Does this group have a dynamic-capacity table beneath it? (§2023:15.50.4 RV7c / §2023:15.14.4 r6c.)</summary>
    private static bool HasDynamicCapacityTable(DataItem g) =>
        g.StorageChildren.Any(c => c.IsDynamicTable || (c.IsGroup && HasDynamicCapacityTable(c)));

    /// <summary>The §2023:8.5.1.12.1 definition, verbatim: "A variable-length group is a group item whose data
    /// description has at least one dynamic-length elementary item or dynamic-capacity table as a subordinate
    /// item. All other group items are referred to as fixed-length groups.", an OCCURS DEPENDING group is a
    /// fixed-length group (its maximum is fixed), so the §2023:15.3 prohibitions do not reach it; using
    /// <see cref="HasRuntimeLength"/> here would over-reject the §2023:15.50.4 RV4a typedef leg.
    /// <para>Delegates to the one predicate (§2023:13.18.44.3 SR17
    /// bars a dynamic item under REDEFINES, so no redefines-skip is needed on legal source).
    /// <see cref="HasDynamicLengthLeaf"/>/<see cref="HasDynamicCapacityTable"/> stay: they serve
    /// <see cref="HasRuntimeLength"/>, which answers a layout question, not the §2023:8.5.1.12.1 classification.</para></summary>
    internal static bool IsVariableLengthGroup(DataItem g) =>
        VariableLengthCompatibility.IsVariableLength(g);

    /// <summary>Is this group's length a runtime value, an OCCURS DEPENDING table (§2023:15.50.4 RV4b / §2023:15.14.4 RV2b),
    /// or a dynamic-length elementary item or dynamic-capacity table (r7 / r6, the §2023:8.5.1.12.1 variable-length
    /// group) anywhere beneath it? The one predicate behind the folds' group arm and <see cref="OperandWidth.KnownWidth"/>.</summary>
    internal static bool HasRuntimeLength(DataItem g) =>
        RecordTree.HasOdoBeneath(g) || HasDynamicLengthLeaf(g) || HasDynamicCapacityTable(g);

    /// <summary>
    /// The length of a group whose length is a runtime value, as one expression, §2023:15.50.4 RV4b + r7 (LENGTH) /
    /// §2023:15.14.4 RV2b + r6 (BYTE-LENGTH): the fixed subordinates, plus the current extent of an OCCURS
    /// DEPENDING table (r4b, "the rules of the OCCURS clause for a sending data item", §2023:13.18.38.4 GR8), plus the
    /// current length of every dynamic-length elementary item (r7b), plus every dynamic-capacity table's current
    /// capacity × its element width (r7c). An alphanumeric group's unit is bytes (its r3 "alphanumeric character
    /// positions" are its bytes, and r6 makes a dynamic-length item's length a byte count); for LENGTH a bit group
    /// is counted in boolean positions and a national group in national character positions.
    /// </summary>
    /// <remarks>
    /// <para>The fixed part is <see cref="DataItemLayout.extension(DataItem).ByteWidth"/> (one width walk, the one every layout depends on)
    /// corrected for what that walk cannot know: it counts an ODO table at its maximum (integer-2), a
    /// dynamic-capacity table as one occurrence and a dynamic-length leaf as zero, so the builder subtracts the
    /// first two and adds the runtime term for each. Two independent width walks would be two things to keep in
    /// agreement.</para>
    /// <para>Every subordinate's place is derived from the group's own access path (a member segment per level),
    /// so a group that is itself a table element or a nested member sums correctly, nothing is re-resolved by
    /// name from the root. The ODO term reads data-name-1 through the <see cref="OdoGroupPlace"/> the resolver
    /// already wrapped the operand in.</para>
    /// <para>The shape not summed, and what it becomes: a runtime-length item inside the element of an OCCURS
    /// DEPENDING or dynamic-capacity table, its total is a per-occurrence loop over run-time storage that no
    /// term-by-term expression writes down (the standard's own phrase for r7c, "based on their current capacity",
    /// defines only the fixed-element case; a FIXED table of such elements is summed per occurrence below). Its
    /// length is the length of the group's own current image (<see cref="BoundIntrinsicCall.OverCurrentImage"/>,
    /// the same composer DISPLAY uses, so LENGTH(G) equals the displayed width) - for a struct-resident group
    /// and, through the cell's own composition, for a cell-backed one (an EXTERNAL record, an ADDRESS-OF-taken
    /// record); a group neither can take is reported by name as not built, never as an
    /// under-count. A group holding USAGE BIT items takes the same paths: its ByteWidth is
    /// the §2023:8.5.1.6.3 layout extent, and each runtime-length subordinate it holds is a whole-byte item on byte
    /// boundaries, so subtracting its counted extent leaves the fixed part exactly; the OCCURS DEPENDING table of
    /// bit elements, whose occurrences share bytes, is counted in bit positions
    /// (<see cref="BoundOdoExtent.PositionsPerCharacter"/>), and a bit GROUP's LENGTH is those positions
    /// (§2023:15.50.4 RV1) rather than the bytes they occupy. The occurrences of a table with an ALIGNED subject or member
    /// are padded to whole bytes (§2023:13.18.1.4 GR2): the positions are counted a stride apart with the last occurrence's padding given back
    /// (<see cref="BitLayout.TableBits"/>, <see cref="BoundOdoExtent.TrailingWidth"/>), so the answer is the one the same
    /// table fixed at that many occurrences has.</para>
    /// </remarks>
    private BoundExpr VariableLengthGroupSum(IntrinsicSig sig, BoundFieldOperand op, bool bytes) =>
        GroupLengthSum(sig, op.Place.Undecorated.Item, op, bytes);

    /// <summary>The length of a type declaration that holds an OCCURS DEPENDING table (§2023:15.50.4 RV4a / §2023:15.14.4 RV2a: "in
    /// accordance with the rules of the OCCURS clause for a receiving data item"): <see cref="GroupLengthSum"/> over the type's
    /// template, which has no data, so each table's extent is the one §2023:13.18.38.4 GR8 gives a receiving operand, by where
    /// its data-name-1 lies.</summary>
    private BoundExpr TypeDeclarationLength(IntrinsicSig sig, DataItem type, bool bytes) => GroupLengthSum(sig, type, null, bytes);

    /// <summary>The length of <paramref name="group"/> as one expression: the operand <paramref name="op"/>'s
    /// (<see cref="VariableLengthGroupSum"/>), or with no operand a type declaration's (<see cref="TypeDeclarationLength"/>).</summary>
    private BoundExpr GroupLengthSum(IntrinsicSig sig, DataItem group, BoundFieldOperand? op, bool bytes)
    {
        string rules = bytes ? IntrinsicCitations.BareRule(ctx.Edition.Edition, "§2023:15.14.4 RV2") + "; " + IntrinsicCitations.BareRule(ctx.Edition.Edition, "§2023:15.14.4 RV6") : IntrinsicCitations.BareRule(ctx.Edition.Edition, "§2023:15.50.4 RV4") + "; " + IntrinsicCitations.BareRule(ctx.Edition.Edition, "§2023:15.50.4 RV7");
        OdoGroupPlace? odo = op?.Place as OdoGroupPlace;
        // The storage place, every decoration peeled: the switch two lines down is over storage forms, so peeling
        // only one layer would let a nested decoration fall into its `_ => null`. A type declaration has none.
        Place? inner = op?.Place.Undecorated;
        AccessPath? basePath = inner switch { MemberPlace m => m.Path, DynTablePlace d => d.Path, _ => null };
        // A group with an entry that was refused (an OCCURS DEPENDING table inside a table) has no length the program declared:
        // the refusal at the entry is the one diagnostic.
        BoundExprError Stage(string what) => ctx.Edition.NoteCauseReportedAtEntry(RecordTree.SelfAndDescendantsOf(group))
            ? BoundFailure.Refused<BoundExprError>(ctx.Edition, $"FUNCTION {sig.Name} of '{group.DisplayName}'")
            : BoundFailure.Unbuilt<BoundExprError>(ctx.Edition, $"FUNCTION {sig.Name} of '{group.DisplayName}': {what} ({EditionInfo.Designated(rules)})");
        // A table of variable-length elements (an OCCURS DEPENDING or dynamic-capacity table
        // whose occurrences each hold a runtime-length member) is a per-occurrence loop over run-time storage the
        // term-by-term sum below cannot write down. The group's own CurrentImage composes exactly that extent (A.1
        // item 57: LENGTH(G) equals the displayed width), so the length is the image's, through the one composer
        // DISPLAY uses (a bit-bearing group included); a group the composer cannot take, or a place
        // none of the composer's storage forms reaches, stays the named stage.
        BoundExpr ImageOrStage(string what) =>
            op is not null && group.CurrentExtentTransferImageCapable
                && inner is MemberPlace or DynTablePlace or RedefViewPlace { Coding: VarGroupWindow }
                ? new BoundIntrinsicCall(sig, [op], PicCategory.Numeric) { Arithmetic = ctx.Options.Arithmetic, OverCurrentImage = true }
                : Stage(what);

        // A bit-bearing group is laid out, not summed (§2023:8.5.1.6.3), and its layout is
        // what makes the fixed part computable: DataItem.ByteWidth already folds the bit runs (BitLayout.ExtentBits),
        // and every runtime-length subordinate is a whole-byte item that starts on a byte boundary and leaves the
        // next item on one (BitLayout.SharesByteWith: a dynamic-capacity table shares no byte, a non-bit item
        // advances to its natural boundary), so taking its counted extent out of the byte total leaves exactly the
        // fixed part. Only an OCCURS DEPENDING table of bit elements breaks that, its occurrences pack into
        // shared bytes, and it is counted in bit positions below (the OdoGroupPlace unit).
        // §2023:15.50.4 RV1: a bit group's length is its boolean positions, not bytes, the unit the table term is built in.
        bool bitPositions = !bytes && group.GroupUsage is GroupUsage.Bit;
        // §2023:15.50.4 RV2: a national group's length is its national character positions (2 bytes each, D-N1), the
        // unit its table term is built in. Neither a bit nor a national group can be variable-length (§2023:13.18.29.3
        // SR1), so an OCCURS DEPENDING table is the only runtime part either can hold.
        bool nationalPositions = !bytes && group.GroupUsage is GroupUsage.National;
        long fixedPart = bitPositions || nationalPositions ? ItemLength.Positions(group) : group.ByteWidth;
        long dynamicBytes = 0;   // the bytes of dynamic-capacity tables subtracted so far (one occurrence each)
        BoundExpr? runtime = null;
        void Add(BoundExpr e) => runtime = runtime is null ? e : new BoundBinary(runtime, '+', e);
        BoundExpr? failure = null;

        // A component of a cell-backed group has no member path: it is reached by the one group cursor
        // over the group's window (ViewCursor), whose per-occurrence step is the one per-OCCURS-level law
        // (WindowScope.Cross), so its table's cell segment, its component ordinal and its dynamic slot are
        // the ones a resolved reference to the same component is given, never a third reading of the ordinal law.
        ViewCursor? entry = inner is RedefViewPlace { Coding: VarGroupWindow } window ? ViewCursor.Over(window) : null;

        void Walk(DataItem g, AccessPath? path, ViewCursor? view)
        {
            foreach (var c in g.StorageChildren)
            {
                if (failure is not null) return;
                var cPath = path?.Add(new MemberSegment(c));
                var cView = view?.Child(c) as ViewCursor;
                if (c.IsDynamicTable)
                {
                    // r7c / r6c: the current capacity × the element width. ByteWidth counted one occurrence.
                    if (HasRuntimeLength(c) || (c.IsElementary && c.IsDynamicLength))
                    { failure = ImageOrStage($"the dynamic-capacity table '{c.DisplayName}' has a runtime-length element — a per-occurrence sum"); return; }
                    // A cell-backed group's table is a component of the cell: its path is the one
                    // the group cursor gives it (ViewCursor.StoragePath: the scope's cell at the table's ordinal).
                    var tablePath = cPath ?? cView?.StoragePath;
                    if (tablePath is null || c.OccursSpec?.CapacityRegister is not { } reg)
                    { failure = Stage($"the dynamic-capacity table '{c.DisplayName}' could not be addressed"); return; }
                    fixedPart -= c.ByteWidth;
                    dynamicBytes = RecordLayout.ItemSize(RecordLayout.Plus(dynamicBytes, c.ByteWidth));
                    Add(new BoundBinary(new BoundNumRef(new CapacityRegisterPlace(tablePath, reg)), '*',
                                        new BoundNumLiteral(c.ByteWidth.ToString())));
                }
                else if (c.OccursSpec is { DependingOperand: not null } spec)
                {
                    // r4b / r2b: the ODO table's current extent: data-name-1's clamped count × the element
                    // width (EC-BOUND-ODO outside integer-1..integer-2, §2023:13.18.38.4 GR7). ByteWidth counted the
                    // maximum. data-name-1's place is the one the resolver wrapped the operand with (SR22 makes
                    // the table the record's trailing part, so the operand is the OdoGroupPlace).
                    // Where data-name-1 lies decides the extent of a group with no data (§2023:15.50.4 RV4a / §2023:15.14.4 RV2a:
                    // "the rules of the OCCURS clause for a receiving data item"): inside the group, §2023:13.18.38.4 GR8b's
                    // "maximum length of the group"; outside it, GR8a's "value of the data item referenced by data-name-1",
                    // which GR8a gives a receiving operand and a sending one alike. An unresolved data-name-1 answers the maximum.
                    // A type declaration's data-name-1 is read as the declaration is written (DataBinder.DeclarationDepending).
                    DataItem? dataName1 = op is null ? ctx.Data.DeclarationDepending(c) : spec.Depending;
                    bool dependsWithin = dataName1 is null || OdoModel.IsWithin(dataName1, group);
                    // A type declaration's template has no data: inside, the maximum its widths already hold stands. So it does for a
                    // data-name-1 the OCCURS clause refused (OccursSpec.Depending), which the entry reported: the length is no second fault.
                    if (op is null && dependsWithin || dataName1 is null) continue;
                    if (HasRuntimeLength(c))
                    { failure = ImageOrStage($"the OCCURS DEPENDING table '{c.DisplayName}' has a runtime-length element — a per-occurrence sum"); return; }
                    // The resolver wraps every ODO group operand (struct member or class-tier window) in data-name-1's place; a
                    // type declaration's data-name-1, outside the type, is an item of its own.
                    if ((op is null ? ctx.Refs.Places.ResolveOccurrence(dataName1!, spec.DependingOccurrence) : odo?.Depending) is not { } depending)
                    { failure = Stage($"the OCCURS DEPENDING table '{c.DisplayName}' has no resolvable data-name-1 place"); return; }
                    int elem = c.ByteWidth, max = RecordLayout.Occurrences(c);
                    // r4a / r2a: a BASED entry not associated with actual data whose data-name-1 is inside it answers the
                    // maximum (GR8b): the entry's data-address field guards the ODO term. One whose data-name-1 is outside
                    // reads data-name-1 whether or not the entry is associated (GR8a).
                    string? basedAddress = dependsWithin ? group.Class?.BasedPointerField : null;   // null for a non-BASED class
                    if (group.HasBitDescendant)
                    {
                        // §2023:8.5.1.6.3, in a bit-bearing group the table's occurrences may share bytes with each other
                        // and with the items before it, so the extent is counted in bit positions exactly as the
                        // OdoGroupPlace counts the group's own image (OdoModel.WrapGroup): the table's placement
                        // offset plus count × stride (BitLayout.StartBitOf / StrideBits, never total − elem × max,
                        // which would charge rule 4's trailing filler to the prefix). A character-counted group
                        // takes the ceiling (§2023:15.50.4 RV9 / §2023:15.14.4 RV4); a bit group's LENGTH is the positions.
                        int prefixBits = BitLayout.StartBitOf(group, c), strideBits = BitLayout.StrideBits(c);
                        if (prefixBits < 0)
                        { failure = Stage($"the OCCURS DEPENDING table '{c.DisplayName}' follows an overlay chain whose layout is not modelled"); return; }
                        // A table whose occurrences stride whole bytes (an ALIGNED table or member, §2023:13.18.1.4 GR2) has
                        // its occurrences a stride apart and the last one's padding is not part of the extent
                        // (BitLayout.TableBits; §2023:8.5.1.6.3 generates filler "as needed to advance alignment to a required
                        // natural boundary for the next item"), in boolean positions (§2023:15.50.4 RV1) and in characters
                        // alike: such a table can begin mid-byte, and then its stride-counted end lies a byte past its
                        // real one. So the runtime term
                        // gives it back once an occurrence exists (BoundOdoExtent.TrailingWidth), before any ceiling, and
                        // the maximum the constant part is taken from is the table's TableBits.
                        int trailingBits = BitLayout.TrailingFillerBits(c);
                        long endBits = RecordLayout.Plus(prefixBits, RecordLayout.Product(max, strideBits)) - trailingBits;
                        // The dynamic-capacity tables found so far each sit in the prefix as one occurrence (whole bytes,
                        // on byte boundaries): their runtime terms add the full capacity, so the prefix counts none.
                        fixedPart += bitPositions ? 0 : dynamicBytes;
                        fixedPart -= bitPositions ? endBits : BitLayout.Characters(endBits);
                        Add(new BoundOdoExtent(depending, spec.Min, max,
                                prefixBits - (bitPositions ? 0 : RecordLayout.ItemSize(RecordLayout.Product(dynamicBytes, BitLayout.BitsPerCharacter))), strideBits,
                                trailingBits, bitPositions ? 1 : BitLayout.BitsPerCharacter)
                            { BasedAddress = basedAddress });
                    }
                    else
                    {
                        if (nationalPositions) elem = ItemLength.Positions(c);
                        fixedPart -= RecordLayout.Product(elem, max);
                        Add(new BoundOdoExtent(depending, spec.Min, max, 0, elem, 0) { BasedAddress = basedAddress });
                    }
                }
                else if (c.Occurs is { } times)
                {
                    // A fixed table: wholly inside ByteWidth, unless an occurrence carries a runtime length.
                    // Then each occurrence is its own variable-length group (§2023:8.5.1.12.1: a dynamic-length item
                    // "as a subordinate item" is not exempted by a table above it), and the table's length is the
                    // sum of its occurrences', the walk is repeated per occurrence, over the occurrence's own
                    // access path, and ByteWidth already counted each occurrence's dynamic items as zero. The
                    // same member kind the current-extent composer calls a NestedTable (GroupImageCodec), so
                    // DISPLAY, LENGTH and the boundary agree about which groups have a current extent.
                    bool perOccurrence = c.IsGroup && !RecordTree.HasOdoBeneath(c)
                                         && HasRuntimeLength(c) && (cPath is not null || cView is not null);
                    if (perOccurrence)
                    {
                        for (int i = 1; i <= times && failure is null; i++)
                            Walk(c, cPath?.Add(new FixedTableSegment(new PositionConstant(i), c)), cView?.Indexed(new PositionConstant(i)) as ViewCursor);
                    }
                    else if (HasRuntimeLength(c) || c.IsDynamicLength)
                    { failure = ImageOrStage($"the table '{c.DisplayName}' has a runtime-length element — a per-occurrence sum"); return; }
                }
                else if (c.IsDynamicLength)
                {
                    // r7b / r6b, the current length of the leaf, in bytes: LENGTH reads a national leaf's storage
                    // channel (LengthInBytes, r6's byte count); BYTE-LENGTH is the storage image already.
                    // A cell-backed group's dynamic-length subordinate (an EXTERNAL record, an ADDRESS-OF-taken
                    // record) has no member path: its content rides the cell's dynamic slot, and
                    // its place is the group cursor's (ViewCursor.ToPlace, through the one window builder), at its
                    // ordinal relative to the group's own first component.
                    Place? cPlace = cPath is not null ? new MemberPlace(cPath, c) : cView?.ToPlace();
                    if (cPlace is null) { failure = Stage($"the dynamic-length subordinate '{c.DisplayName}' could not be addressed"); return; }
                    Add(new BoundIntrinsicCall(sig, [new BoundFieldOperand(cPlace)], PicCategory.Numeric)
                            { Arithmetic = ctx.Options.Arithmetic, LengthInBytes = !bytes && c.Pic is { Usage: Usage.National } });
                }
                else if (c.IsGroup) Walk(c, cPath, cView);
            }
        }
        Walk(group, basePath, entry);
        if (failure is not null) return failure;
        if (fixedPart < 0) return Stage("its fixed extent is negative (an internal width disagreement)");
        BoundExpr sum = new BoundNumLiteral(fixedPart.ToString());
        return runtime is null ? sum : new BoundBinary(sum, '+', runtime);
    }
}
