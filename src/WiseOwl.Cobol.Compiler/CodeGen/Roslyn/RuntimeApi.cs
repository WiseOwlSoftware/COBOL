// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Globalization;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.CodeGen.Emit;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Runtime.Exceptions;
using WiseOwl.Cobol.Runtime.Globalization;
using WiseOwl.Cobol.Runtime.IO;
using WiseOwl.Cobol.Compiler.CodeGen.DataDivision;
using WiseOwl.Cobol.Compiler.CodeGen.Verbs;

namespace WiseOwl.Cobol.Compiler.CodeGen.Roslyn;

/// <summary>
/// The typed, <c>nameof</c>-anchored façade over the emitted runtime surface (P7 Step 4b;
/// DESIGN-codegen-backend §3): every C# fragment that names a runtime member routes through here, so a runtime
/// rename breaks THIS file at compile time instead of silently mis-emitting text. The guard test
/// (<c>tests/WiseOwl.Cobol.Tests.Characterization/RuntimeApiGuardTests.cs</c>) forbids a bare <c>Cobol*.</c> access in
/// every other CodeGen file but the anchored writers it names: the incremental migration ended with kb/Work PB2302 (step 1 of
/// the RuntimeApi extract), which routed the last three renderers here.
/// </summary>
internal static class RuntimeApi
{
    // ── The CALL-site exception carrier (ISO §2023:14.9.4.4 GR3h/GR3i; kb/Work PB233). Its two classification
    //    predicates are asked in BOTH directions, and both route here so the runtime member is named once:
    //    at COMPILE time to split the statement's enabled name set into catch arms, and as EMITTED TEXT in the
    //    arm that must test the raised name at run time. ──

    /// <summary>ISO §2023:14.9.4.4 GR3h item 1's family partition — "if the exception condition is any of the
    /// EC-PROGRAM or EC-EXTERNAL exception conditions" — asked at COMPILE time over one enabled name.</summary>
    public static bool CallEcIsProgramOrExternal(string ec) => CobolCallException.IsProgramOrExternal(ec);

    /// <summary>The EMITTED form of the same predicate, over a caught exception's <c>EcName</c> — the arm that
    /// takes item 1's families when checking for the raised name is NOT enabled.</summary>
    public static string CallEcIsProgramOrExternalText(string ecNameExpr) =>
        $"{nameof(CobolCallException)}.{nameof(CobolCallException.IsProgramOrExternal)}({ecNameExpr})";

    /// <summary>Can a <see cref="CobolCallException"/> actually raise <paramref name="ec"/>? A COMPILE-time
    /// question: an enabled name with no raise site on this carrier would contribute a catch-filter disjunct
    /// that can never be true (<see cref="CobolCallException.CarriedNames"/>).</summary>
    public static bool CallEcIsCarried(string ec) => CobolCallException.CanCarry(ec);

    /// <summary>A COBOL-85 relation or sign condition over a computed operand: false when the expression raises a size error
    /// (<c>CobolSizeError.FalseWhenRaised</c>, kb/Work PB5501).</summary>
    public static string SizeErrorFalse(string condition) =>
        $"{nameof(CobolSizeError)}.{nameof(CobolSizeError.FalseWhenRaised)}(() => {condition})";

    /// <summary>Boolean NOT — ISO §2023:8.8.4.5 boolean expressions (the D-B1 '0'/'1' string substrate).</summary>
    public static string BoolNot(string operand) => $"{nameof(CobolBool)}.{nameof(CobolBool.Not)}({operand})";

    /// <summary>The alphabet-name class condition's membership test (ISO §2023:8.8.4.4.4 GR3 a; kb/Work PB109):
    /// <c>CobolClass.IsInCodedSet(arg, CobolClass.CodedSetKind.&lt;kind&gt;)</c>.</summary>
    public static string ClassInCodedSet(string arg, string kind) =>
        $"{nameof(CobolClass)}.{nameof(CobolClass.IsInCodedSet)}({arg}, {nameof(CobolClass)}.{nameof(CobolClass.CodedSetKind)}.{kind})";

    /// <summary>A boolean dyadic op (AND/OR/XOR/EXCLUSIVE-OR family) — <c>CobolBool.{method}(l, r)</c>.
    /// <paramref name="method"/> is the runtime method NAME (validated by the anchors below at compile time
    /// via <see cref="BoolOpName"/>).</summary>
    public static string BoolOp(string method, string l, string r) => $"{nameof(CobolBool)}.{method}({l}, {r})";

    /// <summary>The literal-optimized variant <c>CobolBool.{method}All(operand, bits)</c>.</summary>
    public static string BoolOpAll(string method, string operand, string bitsLiteral) =>
        $"{nameof(CobolBool)}.{method}All({operand}, {bitsLiteral})";

    /// <summary>Compile-time anchor for the boolean dyadic method names the binder selects: renaming
    /// <c>CobolBool.And/Or/Xor</c> breaks this member, not the emitted text.</summary>
    public static string BoolOpName(char op) => op switch
    {
        '|' => nameof(CobolBool.Or),
        '^' => nameof(CobolBool.Xor),
        _ => nameof(CobolBool.And),   // '&' and the (unreachable) default — the pre-4b table's shape
    };

    /// <summary>A boolean shift/rotate (ISO §2023:8.8.2 GR8, 2023) — <c>CobolBool.Shift{Left|Right}[Circular](v, k)</c>.</summary>
    public static string BoolShift(WiseOwl.Cobol.Compiler.Binding.Bound.BoolShiftKind kind, string operand, string count) => kind switch
    {
        WiseOwl.Cobol.Compiler.Binding.Bound.BoolShiftKind.Left => $"{nameof(CobolBool)}.{nameof(CobolBool.ShiftLeft)}({operand}, {count})",
        WiseOwl.Cobol.Compiler.Binding.Bound.BoolShiftKind.Right => $"{nameof(CobolBool)}.{nameof(CobolBool.ShiftRight)}({operand}, {count})",
        WiseOwl.Cobol.Compiler.Binding.Bound.BoolShiftKind.LeftCircular => $"{nameof(CobolBool)}.{nameof(CobolBool.ShiftLeftCircular)}({operand}, {count})",
        _ => $"{nameof(CobolBool)}.{nameof(CobolBool.ShiftRightCircular)}({operand}, {count})",
    };

    // ── Numeric (CobolNum) ──

    /// <summary>Decode a zoned/separate-sign DISPLAY image per the receiver's profile — <c>CobolNum.ParseDisplay</c>.</summary>
    public static string NumParseDisplay(string image, string profile) =>
        $"{nameof(CobolNum)}.{nameof(CobolNum.ParseDisplay)}({image}, {profile})";

    /// <summary>ACCEPT's device transfer into a fixed-point numeric receiver under the decimal device form, converted to the
    /// receiver's unscaled value — <c>AcceptSource.DeviceNumeric</c> (ISO §2023:14.9.1.4 GR1; kb/Work PB3513).
    /// <paramref name="size"/> is the receiver's character-position count, an <c>int</c> expression.</summary>
    public static string AcceptDeviceNumeric(string profile, string size, bool commaMode) =>
        $"{nameof(AcceptSource)}.{nameof(AcceptSource.DeviceNumeric)}({profile}, {size}, {(commaMode ? "true" : "false")})";

    /// <summary>An unsigned integer's DISPLAY image zero-padded to a fixed digit width —
    /// <c>CobolNum.FormatUnsignedDisplay</c> (the ACCEPT temporal conceptual-item image, ISO §2023:14.9.1.4 GR7–GR12).</summary>
    public static string NumFormatUnsignedDisplay(string value, int digits) =>
        $"{nameof(CobolNum)}.{nameof(CobolNum.FormatUnsignedDisplay)}({value}, {digits})";

    /// <summary>The text image of an intrinsic FUNCTION's returned value (ISO §2023:15.4 temporary item;
    /// characteristics implementor-defined under native arithmetic, §2023:15.4.1) — <c>CobolNum.FormatFunctionText</c>.
    /// The literal form, so a folded intrinsic and a computed one are indistinguishable (DA2).</summary>
    /// <paramref name="deSign"/> carries §2023:14.9.25.4 GR6a (the operational sign is not moved to an alphanumeric
    /// receiver / text comparison) — the same flag <c>FieldAsString</c> honours for a signed FIELD operand.
    /// <paramref name="commaMode"/> is the decimal separator the image is written with (kb/Work PB2507): the
    /// referencing unit's DECIMAL-POINT IS COMMA mode for a call, the materialized temporary's own for a place —
    /// REQUIRED, so no emit site can forget it.
    public static string NumFormatFunctionText(string value, int scale, bool deSign, bool commaMode) =>
        $"{nameof(CobolNum)}.{nameof(CobolNum.FormatFunctionText)}({value}, {scale}{FunctionTextFlags(deSign, commaMode, ", ")})";

    /// <summary>The same text image for a value on the exact wide intermediate (kb/Work PB3953) —
    /// <c>CobolNum.FormatWideFunctionText</c>: every digit of the <c>CobolWide</c> <paramref name="value"/> at <paramref name="scale"/>.</summary>
    public static string WideFunctionText(string value, int scale, bool deSign, bool commaMode) =>
        $"{nameof(CobolNum)}.{nameof(CobolNum.FormatWideFunctionText)}({value}, {scale}{FunctionTextFlags(deSign, commaMode, ", ")})";

    /// <summary><c>CobolNum.FormatExactFunctionText</c>: every digit of the run-time-scaled <c>CobolExact</c> <paramref name="value"/>.</summary>
    public static string ExactFunctionText(string value, bool deSign, bool commaMode) =>
        $"{nameof(CobolNum)}.{nameof(CobolNum.FormatExactFunctionText)}({value}{FunctionTextFlags(deSign, commaMode, ", ")})";

    /// <summary>The DIGITS-ONLY characters a numeric value's text sends to a group - <c>CobolNum.GroupDigits</c> (ISO §2023:14.9.25.4 GR4;
    /// kb/Work PB3613, docs/CONFORMANCE.md D-B4). The same method the compiler calls on a numeric literal's text.</summary>
    public static string NumGroupDigits(string text) =>
        $"{nameof(CobolNum)}.{nameof(CobolNum.GroupDigits)}({text})";

    /// <summary>The same text image for a STANDARD-DECIMAL intermediate — <c>CobolDec.ToFunctionText</c>.</summary>
    public static string DecFunctionText(string value, bool deSign, bool commaMode) =>
        $"({value}).{nameof(CobolDec.ToFunctionText)}({FunctionTextFlags(deSign, commaMode, "")})";

    /// <summary>The trailing <c>deSign</c> / <c>commaMode</c> arguments of a function-text call, each written only when
    /// set (an unflagged call keeps its byte-stable emission); <paramref name="lead"/> precedes a non-empty list.</summary>
    private static string FunctionTextFlags(bool deSign, bool commaMode, string lead) => (deSign, commaMode) switch
    {
        (false, false) => "",
        (true, false) => lead + "true",
        (false, true) => lead + "commaMode: true",
        (true, true) => lead + "true, commaMode: true",
    };

    /// <summary>The numeric MOVE-rules store (decimal alignment, truncation/zero-fill) — <c>CobolNum.Store</c>,
    /// or <c>CobolNum.StoreU</c> when the VALUE expression is on the unsigned-wide lane (<c>NumX.U</c> — a
    /// 16-byte unsigned COMP-5 read or the HIGHEST-ALGEBRAIC fold literal, kb/Work R10). The lane is picked by
    /// NAME, never by overload: an int constant converts implicitly to both Int128 and UInt128, so a same-name
    /// pair makes every <c>Store(0, …)</c>-shaped emission a CS0121 ambiguity.</summary>
    public static string NumStore(string value, string scale, string profile, bool u = false) =>
        $"{nameof(CobolNum)}.{(u ? nameof(CobolNum.StoreU) : nameof(CobolNum.Store))}({value}, {scale}, {profile})";

    /// <summary>Render an unscaled value as the receiver's DISPLAY image — <c>CobolNum.FormatDisplay</c>
    /// (<c>FormatDisplayU</c> for a UInt128-carrier read — see <see cref="NumStore"/> on lane-by-name).
    /// ⛔ This is the CHARACTER rendering (what a DISPLAY statement shows). For the bytes an item occupies in a
    /// record, a file, a SORT key or a REDEFINES backing, use <see cref="NumFormatImage"/> — for a BINARY or
    /// PACKED item the two differ, and that difference is V59.</summary>
    public static string NumFormatDisplay(string value, string profile, bool u = false) =>
        $"{nameof(CobolNum)}.{(u ? nameof(CobolNum.FormatDisplayU) : nameof(CobolNum.FormatDisplay))}({value}, {profile})";

    /// <summary>The DECIMAL DEVICE FORM of a numeric item — <c>CobolNum.DisplayDecimal</c> (<c>DisplayDecimalU</c> for a
    /// UInt128-carrier read, by name as <see cref="NumFormatDisplay"/> is): what DISPLAY shows of the item under
    /// <c>--numeric-display decimal</c>, the default (ISO §2023:14.9.11.4 GR1, DOC-A.1-56; kb/Work PB3505). The
    /// <paramref name="value"/> is a native carrier read or an item's character image (the runtime has an overload per
    /// carrier, as <c>FormatDisplay</c> has); <paramref name="commaMode"/> is the unit's decimal separator
    /// (DECIMAL-POINT IS COMMA). The digit-image arm is <see cref="NumFormatDisplay"/>.</summary>
    public static string NumDisplayDecimal(string value, string profile, bool commaMode, bool u = false) =>
        $"{nameof(CobolNum)}.{(u ? nameof(CobolNum.DisplayDecimalU) : nameof(CobolNum.DisplayDecimal))}({value}, {profile}, {(commaMode ? "true" : "false")})";

    // ── A numeric function's returned value under DISPLAY's decimal device form (kb/Work PB3514, DOC-A.1-92) ─────────────

    /// <summary>The device text of a returned value carried as a scaled integer - <c>CobolNum.DeviceFunctionText(unscaled, scale, commaMode)</c>:
    /// the temporary's description derived from the value (GnuCOBOL 3.2.0's <c>cob_alloc_field</c>).</summary>
    public static string FunctionDeviceTextScaled(string unscaled, int scale, bool commaMode) =>
        $"{nameof(CobolNum)}.{nameof(CobolNum.DeviceFunctionText)}({unscaled}, {scale}, {(commaMode ? "true" : "false")})";

    /// <summary>The same for an SDIDI returned value - <c>CobolNum.DeviceFunctionText(value, commaMode)</c>.</summary>
    public static string FunctionDeviceTextDec(string value, bool commaMode) =>
        $"{nameof(CobolNum)}.{nameof(CobolNum.DeviceFunctionText)}({value}, {(commaMode ? "true" : "false")})";

    /// <summary>The element type of a selecting function's argument array (<c>FunctionValueField</c>).</summary>
    public const string FunctionFieldType = nameof(FunctionValueField);

    /// <summary>The characters DISPLAY writes for a <c>FunctionValueField</c> expression.</summary>
    public static string FunctionFieldText(string field, bool commaMode) =>
        $"({field}).{nameof(FunctionValueField.DeviceText)}({(commaMode ? "true" : "false")})";

    /// <summary>An argument that is a data item: the temporary copies the item's description, and has the item's length in
    /// <paramref name="positions"/> (FUNCTION LENGTH) and <paramref name="bytes"/> (FUNCTION BYTE-LENGTH).</summary>
    public static string FunctionFieldOfItem(string value, string profile, int positions, int bytes) =>
        $"{nameof(FunctionValueField)}.{nameof(FunctionValueField.OfItem)}({value}, {profile}, {positions}, {bytes})";

    /// <summary>An argument that is a numeric literal: the temporary copies the literal's field.</summary>
    public static string FunctionFieldOfLiteral(string value, int digits, int scale, bool signed) =>
        $"{nameof(FunctionValueField)}.{nameof(FunctionValueField.OfLiteral)}({value}, {digits}, {scale}, {(signed ? "true" : "false")})";

    /// <summary>A result that is an unsigned DISPLAY integer of a fixed digit count (DATE-OF-INTEGER, DAY-OF-INTEGER).</summary>
    public static string FunctionFieldOfDigits(string value, int digits) =>
        $"{nameof(FunctionValueField)}.{nameof(FunctionValueField.OfDigits)}({value}, {digits})";

    /// <summary>A result or argument the value alone describes.</summary>
    public static string FunctionFieldOfValue(string value) =>
        $"{nameof(FunctionValueField)}.{nameof(FunctionValueField.OfValue)}({value})";

    /// <summary>A binary64 function result.</summary>
    public static string FunctionFieldOfFloat(string value) =>
        $"{nameof(FunctionValueField)}.{nameof(FunctionValueField.OfFloat)}({value})";

    /// <summary>A binary64 the program computed, which is no approximation: ordered by its exact value lifted in <paramref name="mode"/>.</summary>
    public static string FunctionFieldOfBinary64(string value, string mode) =>
        $"{nameof(FunctionValueField)}.{nameof(FunctionValueField.OfBinary64)}({value}, {mode})";

    /// <summary>A floating-point item argument: its exact value as the one SDIDI lift gives it, its profile (the bytes the copy has), and the
    /// image its own DISPLAY writes, and the item's <paramref name="bytes"/>.</summary>
    public static string FunctionFieldOfFloatItem(string exactValue, string profile, string image, int bytes) =>
        $"{nameof(FunctionValueField)}.{nameof(FunctionValueField.OfFloatItem)}({exactValue}, {profile}, {image}, {bytes})";

    /// <summary>The length of a <c>FunctionValueField</c> expression - what FUNCTION LENGTH (positions, §2023:15.50.4) or, with
    /// <paramref name="bytes"/>, FUNCTION BYTE-LENGTH (§2023:15.14.4 RV1) of a numeric or integer function call answers (kb/Work PB3951).</summary>
    public static string FunctionFieldLength(string field, bool bytes) =>
        $"({field}).{(bytes ? nameof(FunctionValueField.ByteLength) : nameof(FunctionValueField.Length))}";

    /// <summary>ABS: the argument's description holding the magnitude.</summary>
    public static string FunctionFieldAbs(string field) => $"({field}).{nameof(FunctionValueField.Abs)}()";

    /// <summary>MAX over argument fields (<paramref name="arguments"/>: the comma list or one array expression).</summary>
    public static string FunctionFieldMax(string arguments) => $"{nameof(FunctionValueField)}.{nameof(FunctionValueField.Max)}({arguments})";

    /// <summary>MIN over argument fields.</summary>
    public static string FunctionFieldMin(string arguments) => $"{nameof(FunctionValueField)}.{nameof(FunctionValueField.Min)}({arguments})";

    /// <summary>MEDIAN over argument fields; <paramref name="mode"/> lifts a binary64 mean as COMPUTE lifts it (kb/Work PB4924).</summary>
    public static string FunctionFieldMedian(string mode, string arguments) =>
        $"{nameof(FunctionValueField)}.{nameof(FunctionValueField.Median)}({mode}, {arguments})";

    /// <summary>MEDIAN over argument fields under a standard arithmetic mode: the mean is the SDIDI's, rounded as <paramref name="mode"/> says.</summary>
    public static string FunctionFieldMedianStandard(string mode, string arguments) =>
        $"{nameof(FunctionValueField)}.{nameof(FunctionValueField.MedianStandard)}({mode}, {arguments})";

    /// <summary>Encode an unscaled value as the BYTES the item occupies at a byte boundary — the record/group
    /// image, a file record, a SORT key window, a Tier-B REDEFINES backing (<c>CobolNum.FormatImage</c>,
    /// DESIGN §14.4). Zoned items render exactly as <see cref="NumFormatDisplay"/>; BINARY and PACKED
    /// render their radix-2 / BCD bytes.</summary>
    public static string NumFormatImage(string value, string profile) =>
        $"{nameof(CobolNum)}.{nameof(CobolNum.FormatImage)}({value}, {profile})";

    /// <summary>The 1985 and 2002 image store of a sign holder: <see cref="NumFormatImage"/>, except that a zero value takes the
    /// SENDING operand's sign <paramref name="senderNegative"/> (<c>CobolNum.FormatImageSendersSign</c>, §1985:VI.6.19.4 GR4b.1;
    /// kb/Work PB5852).</summary>
    public static string NumFormatImageSendersSign(string value, string senderNegative, string profile) =>
        $"{nameof(CobolNum)}.{nameof(CobolNum.FormatImageSendersSign)}({value}, {senderNegative}, {profile})";

    /// <summary>Is a sending value negative, on whichever carrier it is rendered (<c>CobolNum.IsNegative</c>)?</summary>
    public static string NumIsNegative(string value) =>
        $"{nameof(CobolNum)}.{nameof(CobolNum.IsNegative)}({value})";

    /// <summary>The sign a zoned image CARRIES, a negative zero's included (<c>CobolNum.ImageIsNegative</c>).</summary>
    public static string NumImageIsNegative(string image, string profile) =>
        $"{nameof(CobolNum)}.{nameof(CobolNum.ImageIsNegative)}({image}, {profile})";

    /// <summary>The magnitude digits of a signed ZONED image that is the de-signed source of an alphanumeric MOVE or compare
    /// (<c>CobolNum.DeSignImage</c>, ISO §2023:14.9.25.4 GR6a): decoded and re-emitted when the image is valid, copied as it stands when it
    /// is not (a numeric item still holding spaces). <paramref name="sending"/> selects the §2023:14.6.13.2 GR2 checked lane, as for
    /// <see cref="NumParseImage"/>.</summary>
    public static string NumDeSignImage(string image, string profile, int digits, bool sending) =>
        $"{nameof(CobolNum)}.{(sending ? nameof(CobolNum.DeSignImageSending) : nameof(CobolNum.DeSignImage))}({image}, {profile}, {digits})";

    /// <summary>Decode an item's record-image bytes back to its unscaled value — <c>CobolNum.ParseImage</c>, the
    /// inverse of <see cref="NumFormatImage"/>.
    /// <para>⛔ <paramref name="sending"/> HAS NO DEFAULT, deliberately (the "caller names the landing" shape
    /// <see cref="FloatToScaled"/> uses): a windowed decode is either a SENDING reference of the item's content,
    /// which ISO §2023:14.6.13.2 GR2 makes EC-DATA-INCOMPATIBLE-checkable, or it is not — and a new call site that
    /// silently inherited "not" is precisely how rule 2 came to have no raise site at all (kb/Work PB230).
    /// <c>true</c> emits <c>CobolNum.ParseImageSending</c>, which tests the content against the numeric class
    /// condition under checking and is otherwise identical.</para></summary>
    public static string NumParseImage(string image, string profile, bool sending) =>
        $"{nameof(CobolNum)}.{(sending ? nameof(CobolNum.ParseImageSending) : nameof(CobolNum.ParseImage))}({image}, {profile})";

    /// <summary>The table SORT (ISO §2023:14.9.40 Format 2) — <c>CobolTable.SortInPlace(occurrences, comparison)</c>
    /// over the table's CURRENT occurrences (GR20; kb/Work PB1174): the stable <c>OrderBy</c> §2023:14.9.40.4 GR19c/GR3c
    /// want, with the framework array sort's comparer-exception wrapper undone so a key comparison's fatal COBOL
    /// exception condition still reaches the statement guard (kb/Work PB230).</summary>
    public static string TableSortInPlace(string occurrences, string comparison) =>
        $"{nameof(CobolTable)}.{nameof(CobolTable.SortInPlace)}({occurrences}, {comparison})";

    /// <summary>The current occurrences of a table as a span: a fixed or OCCURS DEPENDING table's array prefix of
    /// <paramref name="count"/> elements, or a dynamic-capacity table's <c>CurrentOccurrences</c>.</summary>
    public static string TableCurrentOccurrences(string table, string? count) => count is null
        ? $"{table}.{nameof(CobolDynTable<int>.CurrentOccurrences)}"
        : $"global::System.MemoryExtensions.AsSpan({table}, 0, {count})";

    /// <summary>The checked read of a BOOLEAN sending operand — <c>CobolBool.Sending(value)</c>: raises the fatal
    /// EC-DATA-INCOMPATIBLE for content that is not all <c>'0'</c>/<c>'1'</c> under checking (ISO §2023:14.6.13.2
    /// rule 1), else returns the value. The boolean twin of <see cref="FloatSending"/>.</summary>
    public static string BoolSending(string value) =>
        $"{nameof(CobolBool)}.{nameof(CobolBool.Sending)}({value})";

    /// <summary>⛔ THE ONE NUMERIC CLASS CONDITION over a numeric item's stored image —
    /// <c>CobolNum.IsNumericImage</c> (ISO §2023:8.8.4.4.4 GR3 n)1, keyed on the item's byte form). Emitted by the class
    /// condition itself, and called from inside <see cref="NumParseImage"/>'s checked lane, because §2023:14.6.13.2
    /// rule 2 defines its own test BY REFERENCE to this one — one rule, one place (kb/Work PB230).</summary>
    public static string NumIsNumericImage(string image, string profile) =>
        $"{nameof(CobolNum)}.{nameof(CobolNum.IsNumericImage)}({image}, {profile})";

    /// <summary>⛔ THE BOOLEAN CLASS CONDITION — <c>CobolClass.IsBoolean</c> (ISO §2023:8.8.4.4.4 GR3e): "the
    /// condition is true if the content of the data item referenced by identifier-1 consists entirely of the
    /// boolean values '0' and '1'", with GR1's zero-length FALSE already on it. Anchored here rather than
    /// emitted bare because it is the class condition's NEWEST alternative (kb/Work PB590); its three ALPHABETIC siblings are
    /// <see cref="ClassIsAlphabetic"/>, <see cref="ClassIsAlphabeticUpper"/> and <see cref="ClassIsAlphabeticLower"/> (kb/Work PB2302).</summary>
    public static string ClassIsBoolean(string value) =>
        $"{nameof(CobolClass)}.{nameof(CobolClass.IsBoolean)}({value})";

    /// <summary>⛔ THE FLOATING-POINT CLASS CONDITIONS — <c>CobolFloatClass.Is</c> over a float carrier read (ISO
    /// §2023:8.8.4.4.4 GR3 g)–m) and n) 1. b.; kb/Work PB225). <paramref name="carrier"/> is the item's OWN
    /// <c>float</c>/<c>double</c> field, never a widened value: a binary32 → binary64 widening quiets a signaling
    /// NaN.</summary>
    public static string FloatClass(string carrier, FloatClassTest test) =>
        $"{nameof(CobolFloatClass)}.{nameof(CobolFloatClass.Is)}({carrier}, {nameof(FloatClassTest)}.{test})";

    /// <summary>The <see cref="FloatClass"/> twin for a float item stored as its IEEE window image —
    /// <c>CobolFloatClass.IsImage</c>, which reads the image's raw bits.</summary>
    public static string FloatClassImage(string image, string profile, FloatClassTest test) =>
        $"{nameof(CobolFloatClass)}.{nameof(CobolFloatClass.IsImage)}({image}, {profile}, {nameof(FloatClassTest)}.{test})";

    /// <summary>NUMERIC over a COMPUTED numeric operand's value (ISO §2023:8.8.4.4.4 GR3n.1.c; kb/Work PB1401) —
    /// <c>CobolValueClass.IsNumeric</c>: the operand is evaluated and its content is a valid value by
    /// construction. <paramref name="dec"/> is the operand lifted to its decimal form.</summary>
    public static string ValueClassIsNumeric(string dec) =>
        $"{nameof(CobolValueClass)}.{nameof(CobolValueClass.IsNumeric)}({dec})";

    /// <summary>FARTHEST-FROM-ZERO / NEAREST-TO-ZERO over a COMPUTED numeric operand's value (ISO §2023:8.8.4.4.4 GR3g)
    /// / m)) — <c>CobolValueClass.IsExtreme</c>, which takes the value ONCE. <paramref name="negative"/> is
    /// <c>null</c> for a description that cannot hold a sign.</summary>
    public static string ValueClassIsExtreme(string dec, string positive, string? negative) =>
        $"{nameof(CobolValueClass)}.{nameof(CobolValueClass.IsExtreme)}({dec}, {positive}, {negative ?? "null"})";

    /// <summary>IN-ARITHMETIC-RANGE over a COMPUTED numeric operand's value (ISO §2023:8.8.4.4.4 GR3l) —
    /// <c>CobolValueClass.IsInArithmeticRange</c> against the mode's intermediate extremes.</summary>
    public static string ValueClassIsInArithmeticRange(string dec, string farthest, string nearest) =>
        $"{nameof(CobolValueClass)}.{nameof(CobolValueClass.IsInArithmeticRange)}({dec}, {farthest}, {nearest})";

    /// <summary>
    /// The C# initializer of the runtime <see cref="NumProfile"/> of a numeric item described by <paramref name="pic"/>
    /// (threaded into every numeric store so arithmetic obeys the receiver's PICTURE+USAGE). Emitted once per numeric
    /// item as a static readonly field. The backend spells it from the model's typed facts; the model carries no C#
    /// (kb/Work PB3252, DESIGN-backend-abstraction §1.2).
    /// <para>⛔ THE PROFILE CARRIES A COMPILE OPTION (kb/Work PB803): the over-punch convention (<c>--sign-encoding</c>,
    /// Annex A.1 items 177/178) is a property of the COMPILED PROGRAM, and this is the ONE place a <c>NumProfile</c>
    /// of a data item is written, so a required parameter here is what makes every emitted profile state the
    /// program's convention.</para>
    /// <para>⛔ Invariant culture: a negative scale (<c>PIC 99P</c>) printed U+2212 under sv-SE (kb/Work PB3257's
    /// sibling), which is no C# token.</para>
    /// </summary>
    /// <param name="signEncoding">The compilation's over-punch convention (<c>EmitContext.SignEncoding</c>).</param>
    public static string NumProfileOf(PicInfo pic, SignEncoding signEncoding) => string.Create(CultureInfo.InvariantCulture,
        $"new {nameof(NumProfile)} {{ Digits = {pic.Digits}, FractionDigits = {pic.Scale}, "
        + $"Signed = {(pic.Signed ? "true" : "false")}, SignKind = {nameof(NumericSign)}.{pic.SignKind}, "
        + $"Truncation = {nameof(NumericTruncation)}.{pic.Truncation}, ByteForm = {nameof(NumericByteForm)}.{pic.ByteForm}, "
        // HIGH-ORDER-RIGHT (§2023:13.18.60.4 GR19b via §2023:11.9.8, kb/Work PB164 wave 2) — stated only when set, so
        // the emitted profile of every big-endian item (the documented default) is byte-identical to before.
        + $"StorageLength = {pic.StorageWidth}{(pic.FloatLittleEndian ? ", FloatLittleEndian = true" : "")}"
        // Likewise the over-punch convention: SignEncoding.Ibm is the documented default (kb/Work PB803), so an
        // ordinary compile's emitted profiles are byte-identical to those from before the option existed.
        + $"{(signEncoding is SignEncoding.Ibm ? "" : $", SignEncoding = {nameof(SignEncoding)}.{signEncoding}")} }}");

    /// <summary>The rule-2 checked sending read on the STRING channel — <c>CobolNum.SendingImage</c>: a ZONED
    /// window is handed on VERBATIM (its stored image is its text), having first been tested against the numeric
    /// class condition under checking. <paramref name="sending"/> false is the raw read, for an exempt context
    /// (§2023:14.6.13.2 GR2's class-condition and VALIDATE dashes — <see cref="Emit.SendingRef"/>).</summary>
    public static string NumSendingImage(string image, string profile, bool sending) =>
        sending ? $"{nameof(CobolNum)}.{nameof(CobolNum.SendingImage)}({image}, {profile})" : image;

    /// <summary>The FLOAT decode lane (kb/Work PB164 wave 2) — the IEEE bit reinterpretation (the Int128 lane would
    /// numerically CONVERT).</summary>
    /// <param name="binary32Carrier">NO DEFAULT, so every site states which value it wants (kb/Work PB961).
    /// <c>true</c> — the item is binary32 (<c>PicInfo.IsSingle</c>) and the read is a STORE, COPY, class test or
    /// DISPLAY of its content: <c>CobolNum.ParseImageSingle</c>, a <c>float</c> with no binary64 between, because
    /// a binary32 → binary64 widening QUIETS a signaling NaN (§2023:14.9.25.4 GR6c) — a same-usage transfer is
    /// "without change"). <c>false</c> — a binary64 item, or an ARITHMETIC read of either width, where the
    /// widening is the operation: <c>CobolNum.ParseImageFloat</c>, a <c>double</c>.</param>
    public static string NumParseImageFloat(string image, string profile, bool binary32Carrier) =>
        binary32Carrier
            ? $"{nameof(CobolNum)}.{nameof(CobolNum.ParseImageSingle)}({image}, {profile})"
            : $"{nameof(CobolNum)}.{nameof(CobolNum.ParseImageFloat)}({image}, {profile})";

    /// <summary>The UNSIGNED decode (the Step D arm-1 dissolution) — a UInt128-carried window decodes to its container
    /// value, bit-identically through the signed lane. There is no 8-byte (<c>ulong</c>) twin: <c>ParseBinaryImage</c>
    /// already returns an unsigned item's full width as a non-negative <c>Int128</c>, so <c>NumericRenderer</c>'s
    /// generic StoreAsImage arm decodes a <c>PIC 9(10..18) COMP-5</c> window identically (kb/Work PB164, the Step D
    /// review; the unused twin was deleted by kb/Work PB2181).</summary>
    /// <param name="sending">As <see cref="NumParseImage"/> — no default, so a new site states whether it is a
    /// §2023:14.6.13.2 GR2 sending reference.</param>
    public static string NumParseImageU128(string image, string profile, bool sending) =>
        $"{nameof(CobolNum)}.{(sending ? nameof(CobolNum.ParseImageU128Sending) : nameof(CobolNum.ParseImageU128))}({image}, {profile})";

    /// <summary>The FLOAT encode lane (kb/Work PB164 wave 2) — distinctly named because FormatImage overloads on a
    /// float would make integer call sites ambiguous.</summary>
    /// <param name="binary32">NO DEFAULT (kb/Work PB961): the RECEIVING item's width, <c>PicInfo.IsSingle</c>. A
    /// binary32 item encodes through <c>CobolNum.FormatImageSingle</c> after an explicit <c>(float)</c> — a no-op on
    /// a <c>float</c> value, the item's own narrowing on a <c>double</c> one — so a binary32 value never widens on
    /// its way to its own bytes (a widening quiets a signaling NaN, which ISO §2023:14.9.39.4 GR35 and §2023:14.9.25.4
    /// GR6 c) both forbid). The choice is keyed on the ITEM, never on the value's C# type, so a new site cannot
    /// pick the wrong lane by passing the right-looking expression.</param>
    public static string NumFormatImageFloat(string value, string profile, bool binary32) =>
        binary32
            ? $"{nameof(CobolNum)}.{nameof(CobolNum.FormatImageSingle)}((float)({value}), {profile})"
            : $"{nameof(CobolNum)}.{nameof(CobolNum.FormatImageFloat)}({value}, {profile})";

    // ── Strings (CobolString) ──

    /// <summary>The alphanumeric MOVE-rules store (left-justify, right space-fill/truncate) —
    /// <c>CobolString.Store</c>.</summary>
    public static string StrStore(string value, string width) =>
        $"{nameof(CobolString)}.{nameof(CobolString.Store)}({value}, {width})";

    /// <summary>The DYNAMIC LENGTH receiving store (ISO §2023:8.5.1.10.4 — replace, truncate on the right at the
    /// maximum size, NO padding) — <c>CobolDynString.Store</c>. <paramref name="limit"/> is the item's
    /// §2023:8.5.1.10.1 MAXIMUM SIZE (<c>DataItem.DynMaxSize</c>, from <c>CobolDynString.MaxSizeOf</c>) — always a real
    /// character count, never the "-1 = no LIMIT phrase" sentinel it used to be (kb/Work PB463).</summary>
    public static string DynStore(string value, string limit) =>
        $"{nameof(CobolDynString)}.{nameof(CobolDynString.Store)}({value}, {limit})";

    /// <summary>SET [SIZE OF] data-name TO n (ISO §2023:14.9.39 Format 16) — set the current length of a dynamic-length
    /// item, space-filling grown positions (GR39); the negative→0 (GR37) and clamp-to-maximum (GR38) legs raise the
    /// nonfatal EC-STORAGE-NOT-AVAIL through the engine's own (ambient flag, name) pair, so the raise reaches a USE
    /// declarative (§2023:14.6.13.1.4 #3) instead of only setting the status. <paramref name="newLen"/> is the
    /// arithmetic-expression-5 value on the carrier it evaluated on, a binary64 or a <c>CobolDec</c>, so the GR37
    /// sign test and the toward-zero truncation read the value in its own domain —
    /// <c>CobolDynString.SetSize(current, newLen, limit)</c>.</summary>
    public static string DynSetSize(string current, string newLen, string limit) =>
        $"{nameof(CobolDynString)}.{nameof(CobolDynString.SetSize)}({current}, {newLen}, {limit})";

    /// <summary>The scaled-integer amount of SET SIZE (kb/Work PB464): the <c>Int128</c> or <c>UInt128</c> unscaled
    /// value and its scale, so the runtime takes the sign, the whole part and the fraction from the exact value —
    /// <c>CobolDynString.SetSize(current, unscaled, scale, limit)</c>.</summary>
    public static string DynSetSizeScaled(string current, string unscaledOfCarrierType, string scale, string limit) =>
        $"{nameof(CobolDynString)}.{nameof(CobolDynString.SetSize)}({current}, {unscaledOfCarrierType}, {scale}, {limit})";

    /// <summary>CONTINUE AFTER n SECONDS (ISO §2023:14.9.9.4 GR1) — the timed pause for an interval carried as ONE value: a
    /// binary64 or a standard-decimal <c>CobolDec</c>. A negative interval sets the nonfatal
    /// EC-CONTINUE-LESS-THAN-ZERO when checking is enabled — <c>CobolTiming.ContinueAfter(seconds, check)</c>.</summary>
    public static string ContinueAfter(string seconds, string checkLessThanZero) =>
        $"{nameof(CobolTiming)}.{nameof(CobolTiming.ContinueAfter)}({seconds}, {checkLessThanZero})";

    /// <summary>The scaled-integer interval (kb/Work PB1529): the <c>Int128</c> or <c>UInt128</c> unscaled value and its
    /// scale, so the runtime takes the sign and the saturated whole seconds from the exact value —
    /// <c>CobolTiming.ContinueAfter(unscaled, scale, check)</c>.</summary>
    public static string ContinueAfterScaled(string unscaledOfCarrierType, string scale, string checkLessThanZero) =>
        $"{nameof(CobolTiming)}.{nameof(CobolTiming.ContinueAfter)}({unscaledOfCarrierType}, {scale}, {checkLessThanZero})";

    /// <summary>The interval of CONTINUE AFTER's value carried as ONE value (a binary64 or a standard-decimal <c>CobolDec</c>) — the shared
    /// <c>CobolTiming.Interval(seconds)</c> a RECEIVE's wait reads (DESIGN-message-control.md §0 Q5).</summary>
    public static string TimingInterval(string seconds) =>
        $"{nameof(CobolTiming)}.{nameof(CobolTiming.Interval)}({seconds})";

    /// <summary>The scaled-integer interval — <c>CobolTiming.Interval(unscaled, scale)</c>.</summary>
    public static string TimingIntervalScaled(string unscaledOfCarrierType, string scale) =>
        $"{nameof(CobolTiming)}.{nameof(CobolTiming.Interval)}({unscaledOfCarrierType}, {scale})";

    /// <summary>The asynchronous messaging facility's statements (ISO §2023:14.9.38 SEND, §2023:14.9.31 RECEIVE; kb/Work PB4744): one call of
    /// <c>AsyncMessaging</c> each, returning the <c>MessageOutcome</c> the statement stores and dispatches from.</summary>
    public static string AsyncSendToServer(string server, string image, string extents, string slots, string checking) =>
        $"{nameof(AsyncMessaging)}.{nameof(AsyncMessaging.SendToServer)}({server}, {image}, {extents}, {slots}, {checking})";

    public static string AsyncSendResponse(string to, string image, string extents, string slots, string raising, string raisingLast, string checking) =>
        $"{nameof(AsyncMessaging)}.{nameof(AsyncMessaging.SendResponse)}({to}, {image}, {extents}, {slots}, {raising}, {raisingLast}, {checking})";

    /// <summary>The slots a SEND carries beside its image: every message tag of an elementary tag or a group's leaf vector beside its token (<c>AsyncMessaging.SlotsOf</c>,
    /// kb/Work PB4744, PB4957).</summary>
    public static string AsyncSlotsOf(string area) => $"{nameof(AsyncMessaging)}.{nameof(AsyncMessaging.SlotsOf)}({area})";

    /// <summary>A received area's leaf vector with each tag its positions decoded to resolved against the message's slots (<c>AsyncMessaging.Resolved</c>, kb/Work PB4957).</summary>
    public static string AsyncResolved(string leaves, string slots) => $"{nameof(AsyncMessaging)}.{nameof(AsyncMessaging.Resolved)}({leaves}, {slots})";

    public static string AsyncReceive(string from, string capacity, string wait, string checking) =>
        $"{nameof(AsyncMessaging)}.{nameof(AsyncMessaging.Receive)}({from}, {capacity}, {wait}, {checking})";

    /// <summary>An elementary message tag's content: its positions of the received image, resolved against the message's slots (<c>AsyncMessaging.TagOf</c>, kb/Work PB4957).</summary>
    public static string AsyncTagOf(string image, string slots) => $"{nameof(AsyncMessaging)}.{nameof(AsyncMessaging.TagOf)}({image}, {slots})";

    /// <summary>The size an unbounded RECEIVE's area took after its store (<c>AsyncMessaging.Received</c>; §2023:14.6.11 GR7).</summary>
    public static string AsyncReceived(string tag, string size) => $"{nameof(AsyncMessaging)}.{nameof(AsyncMessaging.Received)}({tag}, {size})";

    /// <summary>A RECEIVE's wait, spelled so a rename of the kinds breaks here.</summary>
    public static string MessageWaitOf(MessageWaitKind kind, string seconds = "0") =>
        $"new {nameof(MessageWait)}({nameof(MessageWaitKind)}.{kind}, {seconds})";

    /// <summary>Set the run-unit termination status passed to the OS as the process exit code (ISO §2023:14.9.42.4 GR5 /
    /// §2023:14.9.18.4 GR10) — <c>RunUnit.SetExitStatus(status)</c>.</summary>
    public static string SetExitStatus(string status) =>
        $"{nameof(RunUnit)}.{nameof(RunUnit.SetExitStatus)}({status})";

    /// <summary>The CURRENT run unit's factory object of a class (ISO §2023:9.3.14.2 — created before its first
    /// reference by a run unit; kb/Work PB1069) — <c>RunUnit.Current.FactoryObject&lt;F&gt;()</c>, where
    /// <paramref name="factoryCs"/> is the generated factory type.</summary>
    public static string FactoryObject(string factoryCs) =>
        $"{nameof(RunUnit)}.{nameof(RunUnit.Current)}.{nameof(RunUnit.FactoryObject)}<{factoryCs}>()";

    // ── Editing (CobolEdit) ──

    /// <summary>Edit a numeric value into a PICTURE mask — <c>CobolEdit.Format</c>. <paramref name="cfgArgs"/> is
    /// the per-item editing-config suffix (<see cref="Emit.EmitContext.EditCfg"/>), possibly empty.</summary>
    public static string EditFormat(string value, string scale, string maskLiteral, string cfgArgs) =>
        $"{nameof(CobolEdit)}.{nameof(CobolEdit.Format)}({value}, {scale}, {maskLiteral}{cfgArgs})";

    /// <summary>THE edited MOVE-semantics store keyed on the receiver's picture (data-model design D21 / kb/Work PB66 —
    /// the form dispatch lives HERE, never at a call site): a floating-point numeric-edited receiver takes
    /// <c>CobolEdit.FormatFloatStore</c> (TRUNCATION) over the sender's exact form (an unscaled Int128 + scale, a CobolDec, or a
    /// binary64 — §2023:14.9.25.4 GR6 item 4: overflow → EC-DATA-OVERFLOW + the pinned saturated image, underflow → zero);
    /// a fixed-point one the classic <c>CobolEdit.Format</c> over the value ALIGNED at the mask's scale
    /// (<paramref name="alignedFixed"/> — the caller's rescale, which a floating-point form never needs).</summary>
    public static string EditFormatFor(PicInfo pic, Emit.NumX value, string alignedFixed, string alignedScale, string cfgArgs)
    {
        // A format-2 (LOCALE) receiver edits through CobolLocaleEdit (§2023:13.18.40.5 GR9–r15; PB64 T6) — the arm
        // sits FIRST because a locale item has NO EditMask and the deref below is reachable-null for it. Its
        // cfgArgs carry at most the blankWhenZero: flag — EmitContext.EditCfg produces "" for a locale item
        // (no currencyString:, no commaMode: — §2023:13.18.40.5 GR9 / §2023:12.3.7.4 GR14) and EditsArg "" (no EDITING).
        if (pic.LocaleEdit is { } le)
            return $"{nameof(CobolLocaleEdit)}.{nameof(CobolLocaleEdit.Format)}({alignedFixed}, {alignedScale}, "
                + $"{Emit.EmitText.CsLiteral(le.Picture)}, {LocaleTagArg(le.Locale)}, {le.Size}{cfgArgs})";
        if (!pic.IsFloatEdited) return EditFormat(alignedFixed, alignedScale, Emit.EmitText.CsLiteral(pic.EditMask!), cfgArgs);
        // MOVE semantics: the floating-point form truncates (§2023:14.6.8.4 GR2). The arithmetic no-phrase store
        // names the receiver's own mode through EditFormatFloat instead (kb/Work PB2638).
        return EditFormatFloat(pic, value, CobolRounding.Truncation, cfgArgs);
    }

    /// <summary>The floating-point numeric-edited form's UNCHECKED store — <c>CobolEdit.FormatFloatStore</c> over the
    /// sender's exact form, the significand's dropped digits rounded by <paramref name="mode"/>. The CALLER names
    /// the landing (kb/Work PB2638): a MOVE is TRUNCATION (§2023:14.6.8.4 GR2, <see cref="EditFormatFor"/>), and the
    /// no-phrase arithmetic store and the report's rounded implicit COMPUTE (<c>MoveEmitter.ConvertSource</c>) are the
    /// receiver's §2023:14.7.4.3 mode, where an inexact PROHIBITED raises <see cref="CobolSizeError.ProhibitedInexact"/>
    /// (rule 7, kb/Work PB3990) for the caller's keep to catch.</summary>
    public static string EditFormatFloat(PicInfo pic, Emit.NumX value, CobolRounding mode, string cfgArgs)
    {
        var (store, _, args) = FloatEditEntry(value);
        return $"{nameof(CobolEdit)}.{store}({args}, {Emit.EmitText.CsLiteral(pic.EditMask!)}, {RoundingText(mode)}{cfgArgs})";
    }

    /// <summary>The floating-point numeric-edited form's entry (unchecked and checked method names and the leading
    /// value arguments) for a value's carrier — ONE choice for <see cref="EditFormatFloat"/> and
    /// <see cref="EditTryFormatFloat"/>, total over <see cref="Emit.NumXCarrier"/> (the <see cref="FloatResultantEntry"/>
    /// shape). The unsigned-wide carrier takes its own distinctly named entries (kb/Work PB2163's sibling sweep: it
    /// fell to the scaled arm and handed a <c>UInt128</c> to the <c>Int128</c> overload, CS1503 on a MOVE or an
    /// arithmetic store of a 16-byte unsigned COMP-5 item into a floating-point edited receiver).</summary>
    private static (string Store, string Try, string Args) FloatEditEntry(Emit.NumX value) => value.Carrier switch
    {
        // An engine-produced approximation (a function's returned value, a non-integer power) is its SHORTEST ROUND-TRIP
        // decimal - 0.3 is +3.0000000000000000E-01, not the binary expansion's +2.9999999999999998E-01 - exactly as
        // beside an operator (CobolDec.FromApproximation, kb/Work PB1606); only a floating-point DATA ITEM is read by its
        // exact binary value (the Binary64 arm below).
        Emit.NumXCarrier.Binary64 when value.Approximate =>
            (nameof(CobolEdit.FormatFloatStore), nameof(CobolEdit.TryFormatFloat), DecFromApproximation(value.Expr)),
        Emit.NumXCarrier.Binary64 or Emit.NumXCarrier.Sdidi =>
            (nameof(CobolEdit.FormatFloatStore), nameof(CobolEdit.TryFormatFloat), value.Expr),
        Emit.NumXCarrier.UnsignedWide =>
            (nameof(CobolEdit.FormatFloatStoreU), nameof(CobolEdit.TryFormatFloatU), $"{value.Expr}, {value.Scale}"),
        Emit.NumXCarrier.Scaled =>
            (nameof(CobolEdit.FormatFloatStore), nameof(CobolEdit.TryFormatFloat), $"{value.Expr}, {value.Scale}"),
        var c => throw new InvalidOperationException($"no floating-point edited entry for the {c} carrier"),
    };

    /// <summary>A locale-name reference rendered for a runtime call: the L1-normalized tag as a string literal,
    /// or <c>null</c> for the current-locale form (the runtime resolves the category's current locale at use —
    /// §2023:13.18.40.5 GR11 / §2023:14.6.6 GR6). The ONE renderer of a <see cref="Binding.Model.LocaleRef"/> argument.</summary>
    public static string LocaleTagArg(Binding.Model.LocaleRef locale) =>
        locale.Tag is { } t ? Emit.EmitText.CsLiteral(t) : "null";

    /// <summary>The format-2 (LOCALE) receiver's ARITHMETIC store (§2023:14.7.5 — false = the size error condition,
    /// receiver unchanged; the capacity is the picture's integer digit positions, DISTINCT from EC-LOCALE-SIZE,
    /// which is §2023:13.18.40.5 GR14 b's character-truncation condition inside the edit itself):
    /// <c>CobolLocaleEdit.TryFormat</c>. The EditTryFormatFloat shape.</summary>
    public static string EditTryFormatLocale(PicInfo pic, string alignedFixed, string alignedScale, string imgVar, string cfgArgs)
    {
        var le = pic.LocaleEdit!;
        return $"{nameof(CobolLocaleEdit)}.{nameof(CobolLocaleEdit.TryFormat)}({alignedFixed}, {alignedScale}, "
            + $"{Emit.EmitText.CsLiteral(le.Picture)}, {LocaleTagArg(le.Locale)}, {le.Size}, out var {imgVar}{cfgArgs})";
    }

    /// <summary>A format-2 (LOCALE) sender's DE-EDIT read (§2023:14.9.25.4 GR5/GR6 d over §2023:14.6.13.2 GR4) — the
    /// <c>CobolLocaleEdit.DeEdit</c> call under the locale current NOW; the scale is the picture's.</summary>
    public static string LocaleDeEdit(PicInfo pic, string read, bool blankWhenZero)
    {
        var le = pic.LocaleEdit!;
        return $"{nameof(CobolLocaleEdit)}.{nameof(CobolLocaleEdit.DeEdit)}({read}, {Emit.EmitText.CsLiteral(le.Picture)}, "
            + $"{LocaleTagArg(le.Locale)}{(blankWhenZero ? ", blankWhenZero: true" : "")})";
    }

    /// <summary>A format-2 (LOCALE) item's VALUE-clause initializer — a RUNTIME <c>CobolLocaleEdit.Format</c>
    /// call, never a baked image: §2023:13.18.40.5 GR11 + §2023:14.6.6 GR6 make the locale the one current AT THE TIME of
    /// editing, so no compile-time image exists. The ONE producer for the field initializer, the group-image
    /// composer and the level-88 membership value.</summary>
    public static string LocaleEditCompose(PicInfo pic, Int128 unscaled, int scale, bool blankWhenZero)
    {
        var le = pic.LocaleEdit!;
        return $"{nameof(CobolLocaleEdit)}.{nameof(CobolLocaleEdit.Format)}({Emit.EmitText.IntLiteral(unscaled.ToString())}, {scale}, "
            + $"{Emit.EmitText.CsLiteral(le.Picture)}, {LocaleTagArg(le.Locale)}, {le.Size}{(blankWhenZero ? ", blankWhenZero: true" : "")})";
    }

    /// <summary>The CORRECTLY-ROUNDED scaled-value→double conversion — <c>CobolFloat.ScaledToDouble</c> (kb/Work
    /// PB115; the ONE conversion <c>NumericRenderer.Real</c> emits for a scaled float-lane argument).</summary>
    public static string ScaledToDouble(string unscaled, int scale) =>
        $"{nameof(CobolFloat)}.{nameof(CobolFloat.ScaledToDouble)}({unscaled}, {scale})";

    /// <summary>The CORRECTLY-ROUNDED scaled-value→binary32 conversion, ONE rounding — <c>CobolFloat.ScaledToSingle</c>
    /// (kb/Work PB1110), the twin of <see cref="ScaledToDouble"/> for a binary32 receiver.</summary>
    public static string ScaledToSingle(string unscaled, int scale) =>
        $"{nameof(CobolFloat)}.{nameof(CobolFloat.ScaledToSingle)}({unscaled}, {scale})";

    /// <summary>The checked store of an already single-converted fixed-point MOVE sender —
    /// <c>CobolFloat.StoreScaledSingleChecked</c> (ISO §2023:14.9.25.4 GR6d.4a; kb/Work PB1110).</summary>
    public static string FloatStoreScaledSingleChecked(string converted) =>
        $"{nameof(CobolFloat)}.{nameof(CobolFloat.StoreScaledSingleChecked)}({converted})";

    /// <summary>The floating-point form's ARITHMETIC store (§2023:14.7.5 cases 3/4 — false = the size error condition,
    /// receiver unchanged; also §2023:14.7.4.3 GR7's PROHIBITED-inexact): <c>CobolEdit.TryFormatFloat</c> over the
    /// result's exact form, the significand rounded by the receiver's <paramref name="mode"/> (kb/Work PB2638).</summary>
    public static string EditTryFormatFloat(PicInfo pic, Emit.NumX value, CobolRounding mode, string imgVar, string cfgArgs)
    {
        var (_, tryName, args) = FloatEditEntry(value);
        return $"{nameof(CobolEdit)}.{tryName}({args}, {Emit.EmitText.CsLiteral(pic.EditMask!)}, out var {imgVar}, {RoundingText(mode)}{cfgArgs})";
    }

    /// <summary>A floating-point literal as the EXACT standard-decimal operand (ISO §2023:8.8.1.5.2 GR1 — the literal's
    /// value, significand × 10^exponent, lifted through the ONE range-checking funnel <c>CobolDec.FromParsed</c>; a
    /// 35/36-digit significand rounds to decimal128's 34 under the intermediate rounding mode). Under STANDARD-DECIMAL
    /// arithmetic this replaces the binary64 form a floating literal takes natively (D16), so a 20-digit significand or
    /// a 4-digit exponent reaches the intermediate exactly (kb/Work PB99).</summary>
    public static string DecFromParsedLiteral(Int128 sig, int exp10, string modeExpr) =>
        $"CobolDec.FromParsed({Emit.EmitText.IntLiteral(sig.ToString())}, {exp10}, {modeExpr})";

    /// <summary>The compile-time floating-point edited image of a VALUE literal (<c>CobolEdit.FormatFloatStore</c> at
    /// compile time with the MOVE landing, TRUNCATION — the same runtime, so the baked initial content is what a
    /// MOVE of the literal would store).</summary>
    public static string EditComposeFloat(Int128 sig, int exp10, string picture, bool blankWhenZero, bool commaMode,
        IReadOnlyList<CobolEdit.EditRule>? edits = null) =>
        CobolEdit.FormatFloatStore(new CobolDec(sig, exp10), picture, CobolRounding.Truncation, blankWhenZero, commaMode, edits?.ToArray());

    /// <summary>The trailing <c>edits:</c> named argument for a numeric-edited store carrying PICTURE EDITING
    /// phrases (ISO §2023:13.18.40.2 Format 1) — the resolved render rules serialized as a
    /// <c>CobolEdit.EditRule[]</c>. Empty for every non-editing item, so the generated code of an ordinary program
    /// is byte-identical. ⛔ Edited stores do NOT append it themselves: <see cref="Emit.EmitContext.EditCfg"/>
    /// carries it, so every fixed- AND floating-point edited call site gets it from the one producer (kb/Work PB866).
    /// <para>literal-2 / literal-3 / literal-1 travel as STRING literals (§2023:13.18.40.3 SR9 allows 50 characters)
    /// and the FLOATING flag travels beside them, because §2023:13.18.40.5 GR6 makes an extended editing sign
    /// control symbol a floating insertion symbol and only the binder saw the character-string that decides it
    /// (kb/Work PB491).</para></summary>
    public static string EditsArg(IReadOnlyList<CobolEdit.EditRule>? rules)
    {
        if (rules is null || rules.Count == 0) return "";
        static string Ch(char c) => Microsoft.CodeAnalysis.CSharp.SymbolDisplay.FormatLiteral(c, quote: true);
        static string Str(string s) => Microsoft.CodeAnalysis.CSharp.SymbolDisplay.FormatLiteral(s, quote: true);
        string items = string.Join(", ", rules.Select(r =>
            $"new {nameof(CobolEdit)}.{nameof(CobolEdit.EditRule)}({Ch(r.Char1)}, {Str(r.Neg)}, {Str(r.Pos)}, "
            + $"{(r.SimpleInsertion ? "true" : "false")}, {(r.Floating ? "true" : "false")})"));
        return $", edits: new {nameof(CobolEdit)}.{nameof(CobolEdit.EditRule)}[] {{ {items} }}";
    }

    /// <summary>Place sending characters into an ALPHANUMERIC-EDITED or NATIONAL-EDITED mask's positions
    /// (ISO §2023:13.18.40.5 Table 7 — both categories' ONLY editing is SIMPLE INSERTION; rule 3 places the insertion
    /// character at the symbol's own position) — <c>CobolEdit.FormatSimpleInsertion</c>.
    /// <para>⛔ It takes the <see cref="PicInfo"/>, never a bare mask: the mask and the item's PICTURE EDITING
    /// rules are rendered TOGETHER from the one item, which is what keeps a new emit site from doing what all
    /// three existing ones did — pass the mask and drop <see cref="PicInfo.EditingRules"/>, so
    /// <c>PIC XXTXX EDITING "T" IS ":"</c> rendered the mask LETTER (kb/Work PB490; §2023:13.18.40.4 GR7 names
    /// character-1 as an alphanumeric-edited constituent, and GR10 names it identically for national-edited).
    /// This is the character-category twin of <see cref="EditFormatFor"/>, which owns the numeric-edited form
    /// dispatch for the same reason. ⛔ ONE entry point for BOTH edited character categories, deliberately: an
    /// <c>…Alphanumeric</c> name is how the national arm came to have no renderer at all (kb/Work PB492).</para></summary>
    public static string EditFormatSimpleInsertion(string value, PicInfo pic) =>
        $"{nameof(CobolEdit)}.{nameof(CobolEdit.FormatSimpleInsertion)}({value}, "
        + $"{Emit.EmitText.CsLiteral(pic.EditMask!)}{EditsArg(pic.EditingRules)})";

    /// <summary>The §2023:14.9.25.4 GR6d 3 read of an ALPHANUMERIC or NATIONAL sending operand in a numeric context —
    /// an unsigned integer over the operand's rightmost 31 character positions. <paramref name="sending"/> selects
    /// the MOVE-rules CHECKED form (<c>CobolNum.FromAlphanumericSending</c>, GR6 d) 1's EC-DATA-INCOMPATIBLE); the
    /// answer for a given reference is <c>SendingRef.AlphanumericChecked()</c>'s, never a call-site bool literal
    /// invented on the spot.
    /// <para>⛔ <paramref name="sending"/> HAS NO DEFAULT, deliberately — the same lesson
    /// <c>SendingRefRules.FloatChecked</c> was rewritten for: a default of <c>false</c> would let a call site
    /// added later inherit the UNCHECKED read by omission, which is how a raise the standard requires goes
    /// missing without anyone deciding it should. Every caller answers.</para>
    /// <para>⛔ NOT the decode of a NUMERIC item's own character image — that is <see cref="NumDigitMagnitude"/>,
    /// which applies no size rule (kb/Work PB426).</para></summary>
    public static string NumFromAlphanumeric(string image, bool sending) =>
        $"{nameof(CobolNum)}.{(sending ? nameof(CobolNum.FromAlphanumericSending) : nameof(CobolNum.FromAlphanumeric))}({image})";

    /// <summary>Decode a digit image's magnitude with NO size rule (non-digits contribute no digit, §2023:14.6.13.2) —
    /// <c>CobolNum.DigitMagnitude</c>. For an image whose size its own data description already fixes: a numeric
    /// item's character image, or §2023:14.9.25.4 GR6d 3 b)'s figurative replication across the RECEIVER's digit
    /// positions.</summary>
    public static string NumDigitMagnitude(string image) =>
        $"{nameof(CobolNum)}.{nameof(CobolNum.DigitMagnitude)}({image})";

    /// <summary>A signed numeric DISPLAY item's replaced digit image re-signed with the sign the item's CURRENT image
    /// carries, a zero magnitude included — <c>CobolNum.RetainSign</c> (ISO §2023:14.9.22.4 GR4 d; kb/Work PB1128).
    /// <paramref name="digits"/> is the replaced digit run, <paramref name="current"/> the item's image before the
    /// statement.</summary>
    public static string NumRetainSign(string digits, string current, string profile) =>
        $"{nameof(CobolNum)}.{nameof(CobolNum.RetainSign)}({digits}, {current}, {profile})";

    /// <summary>The §2023:15.3 integer-argument landing (PB22) — <c>CobolIntrinsics.IntegerArg</c>, which RAISES on a
    /// value outside the <c>long</c> range instead of letting an unchecked cast wrap it past the function's own
    /// range guard. A double-typed twin takes a distinct name, not an overload — an
    /// integer literal converts to both carriers and would be a CS0121 ambiguity).</summary>
    public static string IntegerArg(string value) =>
        $"{nameof(CobolIntrinsics)}.{nameof(CobolIntrinsics.IntegerArg)}({value})";

    /// <summary>The CLAMPING binary64 intake of a total integer argument whose function answers the same past a bound —
    /// <c>CobolIntrinsics.IntegerArgSaturatingReal</c>: its integer on the <c>Int128</c> carrier, clamped rather than
    /// raised past the carrier. Only <c>IntrinsicRenderer.IntArgWideSaturating</c> may emit it (kb/Work PB254, PB651).</summary>
    public static string IntegerArgSaturatingReal(string value) =>
        $"{nameof(CobolIntrinsics)}.{nameof(CobolIntrinsics.IntegerArgSaturatingReal)}({value})";

    /// <summary>The SDIDI twin of <see cref="IntegerArgSaturatingReal"/> — <c>CobolIntrinsics.IntegerArgSaturatingDec</c>,
    /// for the same arms and emitted from the same one renderer member.</summary>
    public static string IntegerArgSaturatingDec(string value) =>
        $"{nameof(CobolIntrinsics)}.{nameof(CobolIntrinsics.IntegerArgSaturatingDec)}({value})";

    /// <summary>The §2023:15.3 type-6 intake of an SDIDI operand that STAYS on the SDIDI — <c>CobolIntrinsics.IntegerArgUnboundedDec</c>:
    /// the integrality test, then the integer as a <c>CobolDec</c>, never landed on <c>Int128</c> (an SDIDI integer
    /// reaches far past it). Only <c>IntrinsicRenderer.RawArg</c> emits it (kb/Work PB651).</summary>
    public static string IntegerArgUnboundedDec(string value) =>
        $"{nameof(CobolIntrinsics)}.{nameof(CobolIntrinsics.IntegerArgUnboundedDec)}({value})";

    /// <summary>⛔ THE RUN-TIME CHECK OF AN UNDECIDED INTEGER ARGUMENT (kb/Work PB5889), one landing per carrier kind of
    /// <see cref="IntegerArgOf"/> and the wide and run-time-scaled exact forms: <c>CobolIntrinsics.CheckedIntegerArgument*</c>, which
    /// returns the value unchanged after naming <paramref name="site"/>'s function and argument if it is not an integer.</summary>
    public static string CheckedIntegerArgument(IntegerArgCarrier carrier, string value, int scale, IntegerArgumentSite site) => carrier switch
    {
        IntegerArgCarrier.Real => $"{nameof(CobolIntrinsics)}.{nameof(CobolIntrinsics.CheckedIntegerArgumentReal)}({value}, {site})",
        IntegerArgCarrier.Dec => $"{nameof(CobolIntrinsics)}.{nameof(CobolIntrinsics.CheckedIntegerArgumentDec)}({value}, {site})",
        IntegerArgCarrier.Scaled => $"{nameof(CobolIntrinsics)}.{nameof(CobolIntrinsics.CheckedIntegerArgumentScaled)}({value}, {scale}, {site})",
        _ => throw new ArgumentOutOfRangeException(nameof(carrier)),
    };

    /// <summary>The check of <see cref="CheckedIntegerArgument"/> on the exact wide carrier at <paramref name="scale"/>.</summary>
    public static string CheckedIntegerArgumentWide(string value, int scale, IntegerArgumentSite site) =>
        $"{nameof(CobolIntrinsics)}.{nameof(CobolIntrinsics.CheckedIntegerArgumentWide)}({value}, {scale}, {site})";

    /// <summary>The check of <see cref="CheckedIntegerArgument"/> on the run-time-scaled exact form.</summary>
    public static string CheckedIntegerArgumentExact(string value, IntegerArgumentSite site) =>
        $"{nameof(CobolIntrinsics)}.{nameof(CobolIntrinsics.CheckedIntegerArgumentExact)}({value}, {site})";

    /// <summary>Where a run-time integer check stands (kb/Work PB5889): the function and the argument's 1-based position, rendered as
    /// the check's trailing arguments. What a failure does is the activation's edition's, decided at run time by the one answer to
    /// every broken argument rule (<c>ExceptionEngine.ArgumentError</c>, kb/Work PB6019), never by the site. A function name is a
    /// catalogued intrinsic name (letters, digits and hyphens), so it needs no escape.</summary>
    internal readonly record struct IntegerArgumentSite(string Function, int Argument)
    {
        public override string ToString() => $"\"{Function}\", {Argument}";
    }

    /// <summary>The §2023:15.3 type-6 intake for a value on ONE of the operand carriers, keyed by carrier KIND — the ONE
    /// family of landings the renderer's bounded (<c>long</c>) and total (<c>Int128</c>) integer arguments share,
    /// so the integrality rule (kb/Work PB1526) is asked on every carrier and a new carrier is a compile error in
    /// the one caller, not a missed arm. <paramref name="wide"/> is the body's declared <c>Int128</c> carrier
    /// (kb/Work PB254); a scale-0 fixed-point operand is integral by construction, so the bounded lane narrows
    /// it with <c>IntegerArg</c> and the wide lane passes it through raw.</summary>
    public static string IntegerArgOf(IntegerArgCarrier carrier, string value, int scale, bool wide) => carrier switch
    {
        IntegerArgCarrier.Real => $"{nameof(CobolIntrinsics)}.{(wide ? nameof(CobolIntrinsics.IntegerArgWideReal) : nameof(CobolIntrinsics.IntegerArgReal))}({value})",
        IntegerArgCarrier.Dec => $"{nameof(CobolIntrinsics)}.{(wide ? nameof(CobolIntrinsics.IntegerArgWideDec) : nameof(CobolIntrinsics.IntegerArgDec))}({value})",
        IntegerArgCarrier.Scaled when scale != 0 =>
            $"{nameof(CobolIntrinsics)}.{(wide ? nameof(CobolIntrinsics.IntegerArgWideScaled) : nameof(CobolIntrinsics.IntegerArgScaled))}({value}, {scale})",
        IntegerArgCarrier.Scaled => wide ? value : IntegerArg(value),
        _ => throw new ArgumentOutOfRangeException(nameof(carrier)),
    };

    /// <summary>The position intake for a subscript or reference-modifier bound that is an arithmetic EXPRESSION —
    /// <c>CobolPosition&lt;use&gt;.Value*</c> over the value on its OWN carrier, so
    /// §2023:8.4.2.3.4 GR1b / §2023:8.4.3.3.4 GR5)c)'s integrality test reads the exact intermediate (kb/Work PB1890).
    /// Keyed by the same carrier kinds as <see cref="IntegerArgOf"/>; the result is the position's exact integer on the
    /// 38-digit segment temporary's capacity (saturated by sign past it, kb/Work PB2695) — a table subscript's is an
    /// <c>Int128</c>, narrowed to <c>long</c> only by the subscript read, so its diagnostic names the true value.</summary>
    public static string PositionValueOf(IntegerArgCarrier carrier, string value, int scale, bool refMod) => carrier switch
    {
        IntegerArgCarrier.Real => $"{PositionOf(refMod)}.{nameof(CobolPosition<PositionUse.Subscript>.ValueReal)}({value})",
        IntegerArgCarrier.Dec => $"{PositionOf(refMod)}.{nameof(CobolPosition<PositionUse.Subscript>.ValueDec)}({value})",
        IntegerArgCarrier.Scaled => $"{PositionOf(refMod)}.{nameof(CobolPosition<PositionUse.Subscript>.Value)}({value}, {scale})",
        _ => throw new ArgumentOutOfRangeException(nameof(carrier)),
    };

    /// <summary>⛔ THE ONE SPELLING OF THE POSITION READ'S USE (kb/Work PB2645): <c>CobolPosition&lt;PositionUse.Subscript&gt;</c>
    /// (§2023:8.4.2.3.4 GR1b, EC-BOUND-SUBSCRIPT) or <c>CobolPosition&lt;PositionUse.RefMod&gt;</c> (§2023:8.4.3.3.4 GR5,
    /// EC-BOUND-REF-MOD) — the one runtime read, specialized by the Table 13 condition its use raises.</summary>
    private static string PositionOf(bool refMod) =>
        $"{nameof(CobolPosition)}<{nameof(PositionUse)}.{(refMod ? nameof(PositionUse.RefMod) : nameof(PositionUse.Subscript))}>";

    /// <summary>The operand carriers an integer-argument intake is total over (<see cref="IntegerArgOf"/>): the
    /// exact scaled <c>Int128</c>, the SDIDI, and binary64 — the unsigned-wide lane funnels into the first through
    /// <c>NumericRenderer.DeU</c> before it reaches the intake.</summary>
    public enum IntegerArgCarrier { Scaled, Dec, Real }


    /// <summary>⛔ THE argument-1 domain screen (ISO §2023:15.3 AR14; kb/Work PB952) — <c>CobolIntrinsics.DomainScaled</c>
    /// / <c>DomainDec</c> / <c>DomainReal</c> over the operand on its OWN carrier, returning the binary64 the body
    /// computes on. The carrier picks the overload by NAME (an integer expression converts to Int128 and to double
    /// alike — CS0121): the exact scaled integer at its scale, the SDIDI, or a binary64 that is already the value.
    /// A UInt128 operand (a 16-byte unsigned COMP-5, scale 0) is its own double's integer, which no correctly-rounded
    /// conversion moves across −1, 0 or +1, so it takes the binary64 arm.</summary>
    public static string DomainArg(Emit.NumX x, WiseOwl.Cobol.Compiler.Binding.IntrinsicDomain domain, string function, string rule)
    {
        string tail = DomainTail(domain, function, rule);
        return x.Dec ? $"{nameof(CobolIntrinsics)}.{nameof(CobolIntrinsics.DomainDec)}({x.Expr}, {tail})"
            : x.Real || x.U ? $"{nameof(CobolIntrinsics)}.{nameof(CobolIntrinsics.DomainReal)}({Emit.NumericRenderer.Real(x)}, {tail})"
            : $"{nameof(CobolIntrinsics)}.{nameof(CobolIntrinsics.DomainScaled)}((Int128)({x.Expr}), {x.Scale}, {tail})";
    }

    /// <summary>The SAME screen over an SDIDI operand whose body takes the carrier UNNARROWED
    /// (<c>IntrinsicRenderer.WholeRangeBodies</c>; kb/Work PB999) — <c>CobolIntrinsics.DomainDecAdmitted</c>, which
    /// shares <c>DomainDec</c>'s predicate and returns the admitted <c>CobolDec?</c> (null = rejected) instead of
    /// its binary64.</summary>
    public static string DomainArgAdmitted(Emit.NumX x, WiseOwl.Cobol.Compiler.Binding.IntrinsicDomain domain, string function, string rule) =>
        x.Dec
            ? $"{nameof(CobolIntrinsics)}.{nameof(CobolIntrinsics.DomainDecAdmitted)}({x.Expr}, {DomainTail(domain, function, rule)})"
            : throw new InvalidOperationException("DomainArgAdmitted screens an SDIDI operand only");

    /// <summary>The SAME screen over an EXACT WIDE operand (<c>NumX.Wide</c>) whose body takes it unnarrowed (kb/Work PB4075) —
    /// <c>CobolIntrinsics.DomainWideAdmitted</c>, sharing the predicate of <see cref="DomainArgAdmitted"/>'s and returning the
    /// admitted <c>CobolWide?</c> (null = rejected).</summary>
    public static string DomainWideAdmitted(string wide, int scale, WiseOwl.Cobol.Compiler.Binding.IntrinsicDomain domain, string function, string rule) =>
        $"{nameof(CobolIntrinsics)}.{nameof(CobolIntrinsics.DomainWideAdmitted)}({wide}, {scale}, {DomainTail(domain, function, rule)})";

    private static string DomainTail(WiseOwl.Cobol.Compiler.Binding.IntrinsicDomain domain, string function, string rule) =>
        $"{nameof(CobolIntrinsics)}.{nameof(CobolIntrinsics.ArgumentDomain)}.{domain}, "
        + $"{Emit.EmitText.CsLiteral(function)}, {Emit.EmitText.CsLiteral(rule)}";

    /// <summary>The receiver-bound STORE alignment, in the landing's own form and with NO default — the caller
    /// says which store it is, exactly as <see cref="FloatToScaled"/> does for the float carrier (kb/Work PB77).
    /// The UNCHECKED landing is <c>CobolNum.RescaleStoreCap</c>: the LOW-ORDER digits of the result aligned at
    /// the receiver's scale, which is the determination <c>CONFORMANCE.md</c> DOC-A.1-70 documents for the
    /// §2023:14.7.5 no-phrase rule-4 size error (§2023:14.6.13.1.3 GR8). The CHECKED landing is
    /// <c>CobolNum.RescaleChecked</c>, which raises the §2023:14.7.5 case-3 size error for the statement's
    /// ON SIZE ERROR / EC-SIZE machinery so storing rule 2 leaves the receiver unchanged.</summary>
    public static string NumRescaleStore(string value, string fromScale, string toScale, CobolRounding mode, bool checkedPath) =>
        $"{nameof(CobolNum)}.{(checkedPath ? nameof(CobolNum.RescaleChecked) : nameof(CobolNum.RescaleStoreCap))}({value}, {fromScale}, {toScale}, {RoundingText(mode)})";

    /// <summary>The unsigned-wide lane of <see cref="NumRescaleStore"/> — <c>CobolNum.RescaleCheckedU</c> or
    /// <c>CobolNum.RescaleStoreCapU</c>, the same two landing forms with no default (kb/Work PB2163's sibling sweep:
    /// the edited landing handed the <c>UInt128</c> to the <c>Int128</c> kernels, CS1503).</summary>
    public static string NumRescaleStoreU(string value, string fromScale, string toScale, CobolRounding mode, bool checkedPath) =>
        $"{nameof(CobolNum)}.{(checkedPath ? nameof(CobolNum.RescaleCheckedU) : nameof(CobolNum.RescaleStoreCapU))}({value}, {fromScale}, {toScale}, {RoundingText(mode)})";

    /// <summary>The scaled division at a result scale — <c>CobolNum.Divide</c>, one kernel in every context: it raises a
    /// zero divisor (§2023:14.7.5 case 2) and a PROHIBITED-inexact quotient (§2023:14.7.4.3 GR7) whether or not checking is
    /// enabled (kb/Work PB1605, PB3990).</summary>
    public static string NumDivide(string a, string aScale, string b, string bScale, string resultScale, CobolRounding mode) =>
        $"{nameof(CobolNum)}.{nameof(CobolNum.Divide)}({a}, {aScale}, {b}, {bScale}, {resultScale}, {RoundingText(mode)})";

    /// <summary>The checked numeric store — <c>CobolNum.TryStore</c> (false = capacity/PROHIBITED failure; the
    /// receiver stays unchanged, §2023:14.7.5). <paramref name="argsFragment"/> is the pre-shaped value/scale/profile
    /// argument run (fixed, Real-landed, or SDIDI overload); <paramref name="u"/> picks the unsigned-wide
    /// <c>TryStoreU</c> lane by NAME (see <see cref="NumStore"/>).</summary>
    public static string NumTryStore(string argsFragment, CobolRounding mode, string outVar, bool u = false) =>
        $"{nameof(CobolNum)}.{(u ? nameof(CobolNum.TryStoreU) : nameof(CobolNum.TryStore))}({argsFragment}, {RoundingText(mode)}, out var {outVar})";

    /// <summary>The unchecked rounded store — the <c>CobolNum.Store</c> overload taking a rounding mode
    /// (<c>StoreU</c> on the unsigned-wide lane — see <see cref="NumStore"/>).</summary>
    public static string NumStoreRounded(string argsFragment, CobolRounding mode, bool u = false) =>
        $"{nameof(CobolNum)}.{(u ? nameof(CobolNum.StoreU) : nameof(CobolNum.Store))}({argsFragment}, {RoundingText(mode)})";

    /// <summary>The RAISING store — <c>CobolNum.StoreOrRaise</c> (<c>StoreUOrRaise</c> on the unsigned-wide
    /// lane, by NAME). The EXPRESSION-position sibling of <see cref="NumTryStore"/>, for a §2023:14.7.5 case-3
    /// overflow at a store that has no ON SIZE ERROR flag to latch because it is not inside an arithmetic
    /// statement: the §2023:14.2.3 GR9/GR10 argument crossings of a CALL and an INVOKE (kb/Work PB640).</summary>
    public static string NumStoreOrRaise(string argsFragment, CobolRounding mode, bool u = false) =>
        $"{nameof(CobolNum)}.{(u ? nameof(CobolNum.StoreUOrRaise) : nameof(CobolNum.StoreOrRaise))}"
        + $"({argsFragment}, {RoundingText(mode)})";

    /// <summary>The unsigned-wide → Int128 funnel — <c>CobolNum.Widen</c> (kb/Work R10: loud beyond the
    /// documented native intermediate, never a silent wrap).</summary>
    public static string NumWiden(string value) =>
        $"{nameof(CobolNum)}.{nameof(CobolNum.Widen)}({value})";

    /// <summary>An algebraic-value comparison with an unsigned-wide side — <c>CobolNum.CompareU</c> (kb/Work
    /// R10). The overload set covers U-vs-U and either mixed order; operands are passed with their own scales.</summary>
    public static string NumCompareU(string a, string aScale, string b, string bScale) =>
        $"{nameof(CobolNum)}.{nameof(CobolNum.CompareU)}({a}, {aScale}, {b}, {bScale})";

    /// <summary>The Int128-lane exact non-widening comparison at each operand's own scale —
    /// <c>CobolNum.Compare</c> (fix-queue PB65: the common-scale alignment wrapped at 39 aligned digits).</summary>
    public static string NumCompareScaled(string a, string aScale, string b, string bScale) =>
        $"{nameof(CobolNum)}.{nameof(CobolNum.Compare)}({a}, {aScale}, {b}, {bScale})";

    /// <summary>The escape-CHECKED widening rescale — <c>CobolNum.RescaleEscape</c> (fix-queue PB65: a
    /// value-semantics alignment past the Int128 intermediate is the size-error condition, never a wrap).</summary>
    public static string NumRescaleEscape(string value, string fromScale, string toScale, CobolRounding mode) =>
        $"{nameof(CobolNum)}.{nameof(CobolNum.RescaleEscape)}({value}, {fromScale}, {toScale}, {RoundingText(mode)})";

    /// <summary>An SDIDI intermediate landed to an unscaled value — the instance <c>CobolDec.ToUnscaled</c> (the
    /// UNCHECKED §2023:14.7 final transfer: MOVE, alignment, an arithmetic store with no size-error checking).</summary>
    public static string DecToUnscaled(string decExpr, string scale, CobolRounding mode) =>
        $"({decExpr}).{nameof(CobolDec.ToUnscaled)}({scale}, {RoundingText(mode)})";

    /// <summary>The SIZE-ERROR-CHECKED sibling — <c>CobolDec.ToUnscaledChecked</c> (kb/Work PB74): a magnitude past
    /// the Int128 carrier raises <c>CobolSizeError</c> EC-SIZE-TRUNCATION for the statement's ON SIZE ERROR /
    /// EC-SIZE machinery instead of returning the low-order digits. The checked numeric-EDITED transfer in
    /// <c>ArithmeticEmitter.StoreArith</c> rides this; the numeric receiver's <c>TryStore(CobolDec)</c> calls it directly.</summary>
    public static string DecToUnscaledChecked(string decExpr, string scale, CobolRounding mode) =>
        $"({decExpr}).{nameof(CobolDec.ToUnscaledChecked)}({scale}, {RoundingText(mode)})";

    /// <summary>⛔ The catch arm of §2023:14.7.4.3 GR7 in an arithmetic statement with no SIZE ERROR phrase and checking off
    /// (kb/Work PB3990; <c>ArithmeticEmitter.KeepsOnProhibitedInexact</c>): it takes <see cref="CobolSizeError.ProhibitedInexact"/>'s
    /// condition alone, filtered on <see cref="CobolSizeError.IsProhibitedInexact"/>, and does nothing, so the resultant
    /// keeps its content and execution continues (docs/CONFORMANCE.md DOC-A.1-70). <paramref name="exceptionVar"/> is the
    /// caught exception's emitted name.</summary>
    public static string ProhibitedInexactKeepCatch(string exceptionVar) =>
        $"catch ({nameof(CobolSizeError)} {exceptionVar}) when ({exceptionVar}.{nameof(CobolSizeError.IsProhibitedInexact)}) {{ }}";

    /// <summary>Is a data-address / pointer expression the NULL pointer? The runtime's null is the
    /// <c>ManagedPointer.Null</c> SINGLETON, never a C# null — a bare <c>is null</c> test is always false on it (kb/Work
    /// PB80: the LENGTH r4a association guard read an unallocated BASED entry as associated).</summary>
    public static string PtrIsNull(string ptrExpr) => $"({ptrExpr} is null || {ptrExpr}.{nameof(ManagedPointer.IsNull)})";

    /// <summary>The algebraic sign of an SDIDI intermediate as an <c>int</c> (−1/0/+1) — <c>Int128.Sign</c> over the
    /// significand, which carries the value's sign exactly at every exponent (a sign condition over a
    /// STANDARD-DECIMAL expression, or over a native integer power — kb/Work PB84, NIST NC250A).</summary>
    public static string DecSign(string decExpr) =>
        $"{nameof(Int128)}.{nameof(Int128.Sign)}(({decExpr}).{nameof(CobolDec.Sig)})";

    /// <summary>The INTERMEDIATE landing — <c>CobolDec.ToUnscaledIntermediate</c> (kb/Work PB69): an SDIDI value
    /// entering the Int128 carrier as an argument, an arithmetic operand, a subscript … A magnitude the carrier
    /// cannot hold at the scale raises EC-SIZE-OVERFLOW (§2023:14.7.5 case 5 — the implementor-defined intermediate
    /// range IS checked, A.1 item 179), never the modular low-order digits.</summary>
    public static string DecToUnscaledIntermediate(string decExpr, string scale, CobolRounding mode) =>
        $"({decExpr}).{nameof(CobolDec.ToUnscaledIntermediate)}({scale}, {RoundingText(mode)})";

    /// <summary>SDIDI exponentiation (ISO §2023:8.8.1.5.4; P10 Step 12) — <c>CobolDec.Pow</c>. <paramref name="mode"/>
    /// is the pre-rendered INTERMEDIATE ROUNDING fragment (<c>CobolRounding.X</c>).</summary>
    public static string DecPow(string baseOperand, string expOperand, string mode, bool standardIntermediate = false) =>
        $"{nameof(CobolDec)}.{(standardIntermediate ? nameof(CobolDec.PowStandard) : nameof(CobolDec.Pow))}({baseOperand}, {expOperand}, {mode})";

    /// <summary>The FINAL TRANSFER of a native product past the Int128 carrier — <c>CobolDec.MulAtScale</c> (kb/Work PB1143,
    /// review finding N1): the exact product rounded once to <paramref name="resultScale"/> with <paramref name="mode"/>,
    /// as an unscaled Int128 at that scale. <paramref name="checkedTransfer"/> is the statement's ON SIZE ERROR /
    /// EC-SIZE checking (PROHIBITED raises only when it is on).</summary>
    public static string DecMulAtScale(string left, int leftScale, string right, int rightScale, int resultScale,
                                       CobolRounding mode, bool checkedTransfer) =>
        $"{nameof(CobolDec)}.{nameof(CobolDec.MulAtScale)}({left}, {leftScale}, {right}, {rightScale}, {resultScale}, "
        + $"{RoundingText(mode)}, {(checkedTransfer ? "true" : "false")})";

    /// <summary>A NESTED native quotient formed on the SDIDI — <c>CobolDec.DivTruncatedToOdd</c>: the quotient truncated at
    /// <paramref name="resultScale"/>, held to 34 digits by round-to-odd, the same value the scaled and wide lanes form
    /// (kb/Work PB3538 review finding R2-1).</summary>
    public static string DecDivTruncatedToOdd(string leftOperand, string rightOperand, int resultScale) =>
        $"{nameof(CobolDec)}.{nameof(CobolDec.DivTruncatedToOdd)}({leftOperand}, {rightOperand}, {resultScale})";

    /// <summary>The trailing significand argument of the two final-transfer quotients: a FLOATING-POINT EDITED receiver's significand digits
    /// (kb/Work PB4975), omitted for every other receiver (0, the callee's default).</summary>
    private static string FloatSignificandArg(int floatSignificandDigits) => floatSignificandDigits > 0 ? $", {floatSignificandDigits}" : "";

    /// <summary>The FINAL-TRANSFER native quotient of two SDIDI values — <c>CobolDec.DivFinal</c>: round-to-odd at 34 digits, so the
    /// receiver's one rounding is the exact quotient's (kb/Work PB4641); PROHIBITED screens it as every SDIDI intermediate is. A
    /// floating-point edited receiver whose significand passes 32 digits widens the reduction to its significand plus two (PB4975).</summary>
    public static string DecDivFinal(string leftOperand, string rightOperand, string modeExpr, int floatSignificandDigits) =>
        $"{nameof(CobolDec)}.{nameof(CobolDec.DivFinal)}({leftOperand}, {rightOperand}, {modeExpr}{FloatSignificandArg(floatSignificandDigits)})";

    /// <summary>The negation of an SDIDI value, its operand evaluated once — <c>CobolDec.Negate</c>.</summary>
    public static string DecNegate(string operand) => $"{nameof(CobolDec)}.{nameof(CobolDec.Negate)}({operand})";

    // ── An SDIDI value WITH THE PRECISION its operands carry, when only the run time knows it (CobolDecWithPrecision,
    //    kb/Work PB3538 review finding R3-1) — the form a nested quotient reads the precision of.

    /// <summary>An SDIDI value whose precision is the fraction digits it is held at — <c>CobolDecWithPrecision.Own</c>.</summary>
    public static string DecOwnPrecision(string value) =>
        $"{nameof(CobolDecWithPrecision)}.{nameof(CobolDecWithPrecision.Own)}({value})";

    /// <summary>An SDIDI value paired with the precision the compiler knows.</summary>
    public static string DecWithKnownPrecision(string value, int precision) =>
        $"new {nameof(CobolDecWithPrecision)}({value}, {precision})";

    /// <summary>A sum, difference or product of two precision-carrying values — <c>CobolDecWithPrecision.Add</c> /
    /// <c>Sub</c> / <c>Mul</c> at the INTERMEDIATE ROUNDING mode.</summary>
    public static string DecWithPrecisionOperation(char op, string left, string right, string modeExpr) =>
        $"{nameof(CobolDecWithPrecision)}.{op switch
        {
            '+' => nameof(CobolDecWithPrecision.Add),
            '-' => nameof(CobolDecWithPrecision.Sub),
            '*' => nameof(CobolDecWithPrecision.Mul),
            _ => throw new ArgumentOutOfRangeException(nameof(op), op, "a precision-carrying operation is +, - or *"),
        }}({left}, {right}, {modeExpr})";

    /// <summary>The negation of a precision-carrying value — <c>CobolDecWithPrecision.Negate</c>.</summary>
    public static string DecWithPrecisionNegate(string operand) =>
        $"{nameof(CobolDecWithPrecision)}.{nameof(CobolDecWithPrecision.Negate)}({operand})";

    /// <summary>A NESTED native quotient over an operand whose precision only the run time knows —
    /// <c>CobolDecWithPrecision.DivTruncatedToOdd</c>: the same truncated quotient as <see cref="DecDivTruncatedToOdd"/>, at
    /// the working scale <c>CobolNum.NestedQuotientScale</c> takes from <paramref name="receiverScale"/> and the operands'
    /// run-time precision.</summary>
    public static string DecWithPrecisionDivTruncatedToOdd(string left, string right, int receiverScale) =>
        $"{nameof(CobolDecWithPrecision)}.{nameof(CobolDecWithPrecision.DivTruncatedToOdd)}({left}, {right}, {receiverScale})";

    /// <summary>The SDIDI value of a precision-carrying expression.</summary>
    public static string DecWithPrecisionValue(string pair) => $"{pair}.{nameof(CobolDecWithPrecision.Value)}";

    // ── The EXACT WIDE intermediate (CobolWide, kb/Work PB1900) — one spelling per operation, so the renderer never
    //    writes the runtime type's member names out for itself.

    /// <summary>The widest magnitude, in decimal digits, the exact wide form holds (<c>CobolWide.MaxDigits</c>): the bound the
    /// renderer's digit analysis selects the form against.</summary>
    public const int WideMaxDigits = CobolWide.MaxDigits;

    /// <summary>An <c>Int128</c>-lane value lifted into the exact wide form (same unscaled magnitude; the caller tracks the scale).</summary>
    public static string WideFrom(string int128Expr) => $"{nameof(CobolWide)}.{nameof(CobolWide.From)}({int128Expr})";

    /// <summary>An unsigned-wide (<c>UInt128</c>) value lifted into the exact wide form (<c>CobolWide.FromUnsigned</c>).</summary>
    public static string WideFromUnsigned(string uint128Expr) => $"{nameof(CobolWide)}.{nameof(CobolWide.FromUnsigned)}({uint128Expr})";

    /// <summary>The §2023:15.3 type-6 intake of an exact wide argument (kb/Work PB3953): its integer at scale 0, on the wide form, behind
    /// the one integrality test (<c>CobolIntrinsics.IntegerArgWide</c>).</summary>
    public static string IntegerArgWide(string wide, int scale) =>
        $"{nameof(CobolIntrinsics)}.{nameof(CobolIntrinsics.IntegerArgWide)}({wide}, {scale})";

    /// <summary>The device text of a returned value carried on the exact wide form (kb/Work PB3953) -
    /// <c>CobolNum.DeviceFunctionText(value, scale, commaMode)</c>.</summary>
    public static string FunctionDeviceTextWide(string wide, int scale, bool commaMode) =>
        $"{nameof(CobolNum)}.{nameof(CobolNum.DeviceFunctionText)}({wide}, {scale}, {(commaMode ? "true" : "false")})";

    /// <summary>A result or argument the value alone describes, carried on the exact wide form (kb/Work PB3953):
    /// <c>FunctionValueField.OfWide</c>.</summary>
    public static string FunctionFieldOfWide(string wide, int scale) =>
        $"{nameof(FunctionValueField)}.{nameof(FunctionValueField.OfWide)}({wide}, {scale})";

    /// <summary>The exact product of two wide values (the caller adds the scales).</summary>
    public static string WideMul(string left, string right) =>
        $"{nameof(CobolWide)}.{nameof(CobolWide.Mul)}({left}, {right})";

    /// <summary>The exact power of a wide value to a compile-time integer exponent ≥ 1 (the caller multiplies the scale by
    /// <paramref name="exponent"/>; kb/Work PB2617).</summary>
    public static string WidePow(string wide, int exponent) =>
        $"{nameof(CobolWide)}.{nameof(CobolWide.Pow)}({wide}, {exponent})";

    /// <summary>The quotient of two wide values TRUNCATED at <paramref name="resultScale"/> (<c>CobolWide.DivTruncated</c>):
    /// a nested quotient whose digit bound passes the Int128 lane (kb/Work PB3538).</summary>
    public static string WideDivTruncated(string left, int leftScale, string right, int rightScale, int resultScale) =>
        $"{nameof(CobolWide)}.{nameof(CobolWide.DivTruncated)}({left}, {leftScale}, {right}, {rightScale}, {resultScale})";

    /// <summary>A wide value aligned UP by <paramref name="digits"/> decimal places (× 10^digits).</summary>
    public static string WideUp(string wide, int digits) =>
        digits == 0 ? wide : $"{nameof(CobolWide)}.{nameof(CobolWide.Up)}({wide}, {digits})";

    /// <summary>The exact sum (<paramref name="subtract"/> false) or difference of two wide values at one scale.</summary>
    public static string WideAdditive(string left, bool subtract, string right) =>
        $"{nameof(CobolWide)}.{(subtract ? nameof(CobolWide.Sub) : nameof(CobolWide.Add))}({left}, {right})";

    public static string WideNegate(string wide) => $"{nameof(CobolWide)}.{nameof(CobolWide.Negate)}({wide})";

    /// <summary>The exact comparison (−1/0/+1) of two scaled wide values.</summary>
    public static string WideCompare(string left, int leftScale, string right, int rightScale) =>
        $"{nameof(CobolWide)}.{nameof(CobolWide.Compare)}({left}, {leftScale}, {right}, {rightScale})";

    /// <summary>The FINAL TRANSFER of an exact wide value: rounded once from <paramref name="scale"/> to
    /// <paramref name="toScale"/> with <paramref name="mode"/>, as an unscaled Int128 at <paramref name="toScale"/>
    /// (<c>CobolWide.ToUnscaled</c>; <paramref name="checkedTransfer"/> as <see cref="DecMulAtScale"/>).</summary>
    public static string WideToUnscaled(string wide, int scale, int toScale, CobolRounding mode, bool checkedTransfer) =>
        $"({wide}).{nameof(CobolWide.ToUnscaled)}({scale}, {toScale}, {RoundingText(mode)}, {(checkedTransfer ? "true" : "false")})";

    /// <summary>A wide value lowered to the SDIDI by round-to-odd (<c>CobolWide.ToDec</c>).</summary>
    public static string WideToDec(string wide, int scale) => $"({wide}).{nameof(CobolWide.ToDec)}({scale})";

    /// <summary>A wide value as binary64 (<c>CobolWide.ToDouble</c>).</summary>
    public static string WideToDouble(string wide, int scale) => $"({wide}).{nameof(CobolWide.ToDouble)}({scale})";

    // ── The EXACT VALUE of a native operand (CobolExact, kb/Work PB4111, PB4568, PB4575): the intake of the native SDIDI lane's
    //    …Exact bodies, one spelling per carrier, and the run-time-scaled exact carrier (NumX.Exact) of an expression in which an
    //    exact wide intermediate meets an SDIDI-carried operand. A precision is written only where it is not the scale (or, for an
    //    SDIDI value, the places it is held at): the runtime's default is that rule.

    /// <summary>The runtime type of an exact value, for an emitted <c>CobolExact[]</c> (a table(ALL) enumeration) or a snapshot.</summary>
    public const string ExactType = nameof(CobolExact);

    private static string PrecisionArg(int? precision, int? unlessItIs = null) =>
        precision is { } p && p != unlessItIs ? $", {p}" : "";

    /// <summary>A scaled <c>Int128</c> value's exact value (<c>CobolExact.From</c>), with the fraction digits its operands carry.</summary>
    public static string ExactFrom(string int128Expr, int scale, int precision) =>
        $"{nameof(CobolExact)}.{nameof(CobolExact.From)}({int128Expr}, {scale}{PrecisionArg(precision, scale)})";

    /// <summary>An unsigned 16-byte value's exact value (<c>CobolExact.FromUnsigned</c>).</summary>
    public static string ExactFromUnsigned(string uint128Expr, int scale) =>
        $"{nameof(CobolExact)}.{nameof(CobolExact.FromUnsigned)}({uint128Expr}, {scale})";

    /// <summary>An exact wide intermediate's exact value (<c>CobolExact.FromWide</c>), with its precision as <see cref="ExactFrom"/>.</summary>
    public static string ExactFromWide(string wide, int scale, int precision) =>
        $"{nameof(CobolExact)}.{nameof(CobolExact.FromWide)}({wide}, {scale}{PrecisionArg(precision, scale)})";

    /// <summary>An SDIDI value's exact value at its own exponent (<c>CobolExact.FromDec</c>), with the precision the compiler knows
    /// (<c>null</c>: the places the value is held at).</summary>
    public static string ExactFromDec(string dec, int? precision = null) =>
        $"{nameof(CobolExact)}.{nameof(CobolExact.FromDec)}({dec}{PrecisionArg(precision)})";

    /// <summary>An SDIDI value whose precision only the run time knows, from its <c>CobolDecWithPrecision</c> spelling.</summary>
    public static string ExactFromDecWithPrecision(string withPrecision) =>
        $"{nameof(CobolExact)}.{nameof(CobolExact.FromDec)}({withPrecision})";

    /// <summary>The native sum, difference or product of two exact values (<c>CobolExact.Add</c> / <c>Sub</c> / <c>Mul</c>): exact on
    /// the wide form and, past it, on the arbitrary-precision one (kb/Work PB4592) - no intermediate rounding is left to take.</summary>
    public static string ExactOperation(char op, string left, string right) =>
        $"{nameof(CobolExact)}.{op switch
        {
            '+' => nameof(CobolExact.Add),
            '-' => nameof(CobolExact.Sub),
            '*' => nameof(CobolExact.Mul),
            _ => throw new ArgumentOutOfRangeException(nameof(op), op, "an exact operation is +, - or *"),
        }}({left}, {right})";

    /// <summary>The NESTED native quotient of two exact values (<c>CobolExact.DivTruncated</c>): truncated at the working scale the
    /// run time derives from <paramref name="receiverScale"/> and the precision the values carry.</summary>
    public static string ExactDivTruncated(string left, string right, int receiverScale) =>
        $"{nameof(CobolExact)}.{nameof(CobolExact.DivTruncated)}({left}, {right}, {receiverScale})";

    /// <summary>The FINAL-TRANSFER native quotient of two exact values, the SDIDI of the exact quotient's round-to-odd 34 digits
    /// (<c>CobolExact.DivToOdd</c>, kb/Work PB4599), screened by <paramref name="modeExpr"/> when it is PROHIBITED.</summary>
    public static string ExactDivToOdd(string left, string right, string modeExpr, int floatSignificandDigits) =>
        $"{nameof(CobolExact)}.{nameof(CobolExact.DivToOdd)}({left}, {right}, {modeExpr}{FloatSignificandArg(floatSignificandDigits)})";

    /// <summary>The SUBSIDIARY quotient of a native <c>DIVIDE ... REMAINDER</c> over exact values (<c>CobolExact.SubsidiaryQuotient</c>,
    /// kb/Work PB4640): the exact quotient truncated at identifier-3's <paramref name="scale"/>.</summary>
    public static string ExactSubsidiaryQuotient(string left, string right, int scale) =>
        $"{nameof(CobolExact)}.{nameof(CobolExact.SubsidiaryQuotient)}({left}, {right}, {scale})";

    /// <summary>The FINAL TRANSFER of a native quotient of two exact values into a fixed-point resultant, landed from the exact quotient
    /// rounded once at <paramref name="scale"/> in <paramref name="mode"/> (<c>CobolExact.QuotientAtScale</c>, kb/Work PB4701).</summary>
    public static string ExactQuotientAtScale(string left, string right, int scale, CobolRounding mode, bool checkedTransfer) =>
        $"{nameof(CobolExact)}.{nameof(CobolExact.QuotientAtScale)}({left}, {right}, {scale}, {RoundingText(mode)}, {(checkedTransfer ? "true" : "false")})";

    /// <summary>The negation of an exact value (<c>CobolExact.Negate</c>).</summary>
    public static string ExactNegate(string exact) => $"{nameof(CobolExact)}.{nameof(CobolExact.Negate)}({exact})";

    /// <summary>An exact value raised to an <c>Int128</c> integer exponent (<c>CobolExact.Pow</c>): the exact power, reduced once
    /// wherever a consumer lowers it (kb/Work PB4587).</summary>
    public static string ExactPow(string exact, string int128Exponent) =>
        $"{nameof(CobolExact)}.{nameof(CobolExact.Pow)}({exact}, {int128Exponent})";

    /// <summary>An exact value raised to a non-integer exponent (<c>CobolExact.PowReal</c>, kb/Work PB4923): the binary64 approximation in
    /// the kind of its operands; <paramref name="taken"/> is the enabled range conditions' spelling, or null for the unchecked power;
    /// <paramref name="negativeBaseRealRoots"/> the COBOL-85 negative-base rule (kb/Work PB5186).</summary>
    public static string ExactPowReal(string exact, string exponent, string? taken, bool negativeBaseRealRoots) =>
        $"{nameof(CobolExact)}.{nameof(CobolExact.PowReal)}({exact}, {exponent}{(taken is null ? "" : ", " + taken)}"
        + $"{(negativeBaseRealRoots ? ", negativeBaseRealRoots: true" : "")})";

    /// <summary>The arithmetic operator <c>**</c> on the binary64 carrier (<c>CobolPower.Binary64</c>, kb/Work PB2628), screened by
    /// §2023:8.8.1.2 GR6; <paramref name="taken"/> is the enabled range conditions' spelling (<c>CobolPower.Binary64Checked</c>), or
    /// null for the unchecked power.</summary>
    public static string Binary64Pow(string b, string exponent, string? taken) => taken is null
        ? $"{nameof(CobolPower)}.{nameof(CobolPower.Binary64)}({b}, {exponent})"
        : $"{nameof(CobolPower)}.{nameof(CobolPower.Binary64Checked)}({b}, {exponent}, {taken})";

    /// <summary>A float ITEM's content as an exact value, every digit of its binary expansion (<c>CobolExact.FromBinary64</c>, kb/Work PB4730).</summary>
    public static string ExactFromBinary64(string doubleExpr) =>
        $"{nameof(CobolExact)}.{nameof(CobolExact.FromBinary64)}({doubleExpr})";

    /// <summary>An engine's approximation (a function's binary64 returned value) on the exact lane: its shortest round-trip decimal,
    /// remembering the binary64 (<c>CobolExact.FromApproximation</c>, kb/Work PB4730).</summary>
    public static string ExactFromApproximation(string doubleExpr) =>
        $"{nameof(CobolExact)}.{nameof(CobolExact.FromApproximation)}({doubleExpr})";

    /// <summary>The FINAL TRANSFER of an exact value into a FLOAT receiver (<c>FloatResultant.FromExact</c>, kb/Work PB4730): rounded ONCE
    /// into the binary64 (<paramref name="single"/>: binary32) item by <paramref name="mode"/> from every digit of the value; a checked
    /// transfer raises the size error a value past the format's range is (<c>FromExactOrRaise</c>).</summary>
    public static string ExactToBinary64(string exact, CobolRounding mode, bool single, bool checkedTransfer) =>
        $"{nameof(FloatResultant)}.{(checkedTransfer ? nameof(FloatResultant.FromExactOrRaise) : nameof(FloatResultant.FromExact))}"
        + $"({exact}, {RoundingText(mode)}, {(single ? "true" : "false")})";

    /// <summary>The FINAL TRANSFER of an exact value (<c>CobolExact.ToUnscaled</c>), as <see cref="WideToUnscaled"/>.</summary>
    public static string ExactToUnscaled(string exact, int toScale, CobolRounding mode, bool checkedTransfer) =>
        $"({exact}).{nameof(CobolExact.ToUnscaled)}({toScale}, {RoundingText(mode)}, {(checkedTransfer ? "true" : "false")})";

    /// <summary>An exact value lowered to the SDIDI by round-to-odd (<c>CobolExact.Image</c>).</summary>
    public static string ExactImage(string exact) => $"({exact}).{nameof(CobolExact.Image)}";

    /// <summary>The same lowering with the precision the value carries (<c>CobolExact.ImageWithPrecision</c>).</summary>
    public static string ExactImageWithPrecision(string exact) => $"({exact}).{nameof(CobolExact.ImageWithPrecision)}";

    /// <summary>An exact value as binary64 (<c>CobolExact.ToDouble</c>).</summary>
    public static string ExactToDouble(string exact) => $"({exact}).{nameof(CobolExact.ToDouble)}()";

    /// <summary>The exact comparison (−1/0/+1) of two exact values (<c>CobolExact.Compare</c>; §2023:8.8.4.2.4).</summary>
    public static string ExactCompare(string left, string right) =>
        $"{nameof(CobolExact)}.{nameof(CobolExact.Compare)}({left}, {right})";

    /// <summary>The §2023:15.3 type-6 intake of an exact value (<c>CobolIntrinsics.IntegerArgExact</c>).</summary>
    public static string IntegerArgExact(string exact) =>
        $"{nameof(CobolIntrinsics)}.{nameof(CobolIntrinsics.IntegerArgExact)}({exact})";

    /// <summary>A result or argument the value alone describes, carried as an exact value (<c>FunctionValueField.OfExact</c>).</summary>
    public static string FunctionFieldOfExact(string exact, string mode) =>
        $"{nameof(FunctionValueField)}.{nameof(FunctionValueField.OfExact)}({exact}, {mode})";

    /// <summary>The exact §2023:15.27.3 RV3 FUNCTION E constant under a standard mode — <c>CobolDec.E</c> (kb/Work R18).</summary>
    public static string DecE => $"{nameof(CobolDec)}.{nameof(CobolDec.E)}";

    /// <summary>The exact §2023:15.73.3 RV3 FUNCTION PI constant under a standard mode — <c>CobolDec.Pi</c> (kb/Work R18).</summary>
    public static string DecPi => $"{nameof(CobolDec)}.{nameof(CobolDec.Pi)}";

    /// <summary>An exact fixed-point value lifted into SDIDI form — <c>CobolDec.From(unscaled, scale)</c>.</summary>
    public static string DecFrom(string unscaled, string scale) =>
        $"{nameof(CobolDec)}.{nameof(CobolDec.From)}({unscaled}, {scale})";

    /// <summary>A fixed-point value of UNBOUNDED width lifted into SDIDI form as a STANDARD-DECIMAL operand —
    /// <c>CobolDec.FromParsed(unscaled, -scale, mode)</c>, which rounds a significand past the SDIDI's 34 digits under
    /// the INTERMEDIATE ROUNDING mode (ISO §2023:8.8.1.5.2 GR1; kb/Work PB2918). <see cref="DecFrom"/> is the exact lift for
    /// an operand proven to fit.</summary>
    public static string DecLiftRounded(string unscaled, int scale, string modeExpr) =>
        $"{nameof(CobolDec)}.{nameof(CobolDec.FromParsed)}({unscaled}, {-scale}, {modeExpr})";

    /// <summary>The unsigned-wide twin of <see cref="DecLiftRounded"/> — <c>CobolDec.FromUnsigned</c>.</summary>
    public static string DecLiftRoundedUnsigned(string unsigned, int scale, string modeExpr) =>
        $"{nameof(CobolDec)}.{nameof(CobolDec.FromUnsigned)}({unsigned}, {scale}, {modeExpr})";

    /// <summary>A value as the standard intermediate data item of ARITHMETIC IS STANDARD holds it — <c>CobolDec.ToSidi</c>:
    /// truncated to 32 significant digits, in the 10^-999 to 10^1000 - 10^968 range (§2002:8.8.1.3.1.1; kb/Work PB5575),
    /// inexact being a size error under INTERMEDIATE ROUNDING IS PROHIBITED (<paramref name="modeExpr"/>).</summary>
    public static string DecToSidi(string value, string modeExpr) => $"{value}.{nameof(CobolDec.ToSidi)}({modeExpr})";

    /// <summary>The arithmetic a decimal intrinsic body evaluates its equivalent arithmetic expression in — <c>DecArithmetic</c>: the
    /// 32-digit standard intermediate data item of ARITHMETIC IS STANDARD (<paramref name="standardIntermediate"/>, §2002:8.8.1.3)
    /// or the 34-digit SDIDI (§2023:8.8.1.5.2), each operation at <paramref name="modeExpr"/> (kb/Work PB5575).</summary>
    public static string DecArithmeticOf(string modeExpr, bool standardIntermediate) =>
        $"{nameof(DecArithmetic)}.{(standardIntermediate ? nameof(DecArithmetic.Standard) : nameof(DecArithmetic.Sdidi))}({modeExpr})";

    /// <summary>A standard intermediate data item ROUNDED to 31 digits — <c>CobolDec.ToSidiRounded</c> — where the rounding rules
    /// of standard arithmetic apply (§2002:8.8.1.3.1.3: a comparison, a function argument with no equivalent expression, a move
    /// to a resultant without ROUNDED).</summary>
    public static string DecToSidiRounded(string value, string modeExpr) => $"{value}.{nameof(CobolDec.ToSidiRounded)}({modeExpr})";

    /// <summary>The §2023:8.8.1.5.1 implementor-defined float→SDIDI conversion of a floating-point DATA ITEM's value -
    /// <c>CobolDec.FromBinary64</c>: the binary64's exact value rounded once to 34 digits under the INTERMEDIATE
    /// ROUNDING mode (§2023:8.8.1.5.2 GR1; kb/Work PB1606).</summary>
    public static string DecFromBinary64(string doubleExpr, string modeExpr) =>
        $"{nameof(CobolDec)}.{nameof(CobolDec.FromBinary64)}({doubleExpr}, {modeExpr})";

    /// <summary>The lift of a binary64 that is an implementor-defined APPROXIMATION (a §2023:15.4.1 function's returned
    /// value, a non-integer power) - <c>CobolDec.FromApproximation</c>, the shortest round-trip decimal.</summary>
    public static string DecFromApproximation(string doubleExpr) =>
        $"{nameof(CobolDec)}.{nameof(CobolDec.FromApproximation)}({doubleExpr})";

    /// <summary>The capacity-checked edited format — <c>CobolEdit.TryFormat</c> (false = the aligned value's
    /// significant digits exceed the mask, §2023:14.7.5 case 3).</summary>
    public static string EditTryFormat(string value, string scale, string maskLiteral, string imgVar, string cfgArgs) =>
        $"{nameof(CobolEdit)}.{nameof(CobolEdit.TryFormat)}({value}, {scale}, {maskLiteral}, out var {imgVar}{cfgArgs})";

    /// <summary>The capacity-checked twin of <see cref="EditFormatFor"/> for a FIXED-POINT edited receiver, keyed on the
    /// receiver's picture the same way: a format-2 (LOCALE) item's <see cref="EditTryFormatLocale"/>, else the mask's
    /// <see cref="EditTryFormat"/>. A floating-point edited receiver takes <see cref="EditTryFormatFloat"/> over the
    /// value's exact form instead (it is never aligned), so it has no arm here.</summary>
    public static string EditTryFormatFor(PicInfo pic, string alignedFixed, string alignedScale, string imgVar, string cfgArgs)
    {
        if (pic.IsFloatEdited)
            throw new InvalidOperationException("EditTryFormatFor: a floating-point edited receiver takes EditTryFormatFloat");
        return pic.LocaleEdit is not null
            ? EditTryFormatLocale(pic, alignedFixed, alignedScale, imgVar, cfgArgs)
            : EditTryFormat(alignedFixed, alignedScale, Emit.EmitText.CsLiteral(pic.EditMask!), imgVar, cfgArgs);
    }

    /// <summary>A Try store as an EXPRESSION that raises: <paramref name="tryCall"/>'s image when it answers true, else
    /// a thrown EC-SIZE-TRUNCATION <c>CobolSizeError</c> carrying <paramref name="detail"/> — the edited receivers'
    /// counterpart of <see cref="NumStoreOrRaise"/>, for a final transfer that has no SIZE ERROR flag to latch (a report
    /// printable item's implicit COMPUTE under the presenting statement's checking, kb/Work PB4031).</summary>
    public static string SizeRaisingImage(string tryCall, string imgVar, string detail) =>
        $"({tryCall} ? {imgVar} : throw new {nameof(CobolSizeError)}({Emit.EmitText.CsLiteral(detail)}, \"EC-SIZE-TRUNCATION\"))";

    /// <summary>The presenting statement's EC-SIZE enablement as the report compose reads it at run time —
    /// <c>ExceptionState.SizeChecksEnabled</c> (kb/Work PB4031, PB4092): the <see cref="SizeChecks"/> it passes to every
    /// checked operator it runs, and, compared with <c>SizeChecks.None</c>, the selector of its checked renders.</summary>
    public const string SizeChecksEnabled =
        $"{nameof(Runtime.Exceptions.ExceptionState)}.{nameof(Runtime.Exceptions.ExceptionState.SizeChecksEnabled)}";

    /// <summary>A compile-time <see cref="SizeChecks"/> as C# source — <c>SizeChecks.Overflow | SizeChecks.Underflow</c>
    /// (kb/Work PB4092): the argument a checked operator takes, naming the conditions the statement takes.</summary>
    public static string SizeChecksText(SizeChecks checks) =>
        string.Join(" | ", checks.ToString().Split(", ").Select(n => $"{nameof(SizeChecks)}.{n}"));

    /// <summary>The presenting statement's EC-SIZE-TRUNCATION enablement as the report compose reads it at run time —
    /// <c>ExceptionState.SizeTruncationChecking</c> (kb/Work PB4031).</summary>
    public const string SizeTruncationChecking =
        $"{nameof(Runtime.Exceptions.ExceptionState)}.{nameof(Runtime.Exceptions.ExceptionState.SizeTruncationChecking)}";

    /// <summary>A boolean ITEM operand of an item-width-carrying expression (ISO §2023:14.9.8.4 GR3; kb/Work PB589) —
    /// <c>CobolBool.Item(v)</c>: it contributes its own run-time positions to the width.</summary>
    public static string BoolItem(string value) => $"{nameof(CobolBool)}.{nameof(CobolBool.Item)}({value})";

    /// <summary>A boolean LITERAL / figurative operand of an item-width-carrying expression — <c>CobolBool.Literal(v)</c>:
    /// positions in the value, none in the GR3 width.</summary>
    public static string BoolLiteral(string value) => $"{nameof(CobolBool)}.{nameof(CobolBool.Literal)}({value})";

    /// <summary>The §2023:14.9.8.4 GR3 value of an item-width-carrying expression — <c>CobolBool.ToItemWidth(v)</c>.</summary>
    public static string BoolToItemWidth(string sized) => $"{nameof(CobolBool)}.{nameof(CobolBool.ToItemWidth)}({sized})";

    /// <summary>Alphanumeric/national THROUGH-range membership under the effective collating sequence —
    /// <c>CobolString.ThruMember(read, lo, hi{collate})</c>: sets the nonfatal EC-RANGE-INVALID and returns false when
    /// <c>lo</c> collates after <c>hi</c> (§2023:14.7.8 GR2), else the inclusive bound test. <paramref name="collate"/>
    /// is the trailing collating-arg fragment (empty for the default, <c>, __COLLATE</c> / <c>, __COLLATE_NAT</c>
    /// otherwise) selecting the matching <c>Compare</c> overload.</summary>
    public static string ThruMember(string read, string lo, string hi, string collate) =>
        $"{nameof(CobolString)}.{nameof(CobolString.ThruMember)}({read}, {lo}, {hi}{collate})";

    /// <summary>The same carrier when one or both range ends is a FIGURATIVE SEED —
    /// <c>CobolString.ThruMemberFig(read, lo, hi, loFig:, hiFig:{collate})</c>, which sizes each figurative end to
    /// <c>read</c>'s own runtime character-position count (ISO §2023:8.3.3.6.4 GR2) before §2023:14.7.8 GR2's inversion
    /// test. A SEPARATE runtime name for the same reason <c>CompareFig</c> is one beside <c>Compare</c> — the
    /// collating overload set stays collapsed to its two sequence channels. The flags are named so the generated
    /// text says which end carries the seed (kb/Work PB401).</summary>
    public static string ThruMemberFig(string read, string lo, string hi, bool loFig, bool hiFig, string collate) =>
        $"{nameof(CobolString)}.{nameof(CobolString.ThruMemberFig)}({read}, {lo}, {hi}, "
        + $"loFig: {(loFig ? "true" : "false")}, hiFig: {(hiFig ? "true" : "false")}{collate})";

    /// <summary>The emitted-text reference to a <see cref="CobolRounding"/> value — <c>nameof</c>-anchored so a
    /// member rename breaks HERE, never the generated text.</summary>
    public static string RoundingText(CobolRounding mode) => $"{nameof(CobolRounding)}.{mode}";

    /// <summary>A floating-point intermediate landed to a scaled integer at a target fraction scale for a STORE — the
    /// CHECKED <c>CobolFloat.ToScaled</c> (RAISES the size error past the carrier — an ON SIZE ERROR / EC-SIZE
    /// store; never a saturated sentinel, kb/Work PB2967) or the UNCHECKED <c>CobolFloat.ToScaledUnchecked</c> (the
    /// low-order digits — a MOVE, §2023:14.6.8.2 GR4; the no-phrase store; INVOKE BY CONTENT). The caller names the LANDING
    /// (kb/Work PB77) — there is no default, so a new site has to say which store it is. An INTERMEDIATE consumer
    /// (no store, no capacity check) takes <see cref="FloatToScaledIntermediate"/>.
    /// <para>⛔ <paramref name="approximation"/> IS THE VALUE'S KIND, AND THERE IS NO DEFAULT FOR THE SAME REASON (kb/Work
    /// PB4516): <c>NumX.Approximate</c> - an engine-produced approximation (a function's returned value, a non-integer
    /// power), which lands by its shortest round-trip decimal (<c>CobolFloat.ToScaledApproximation*</c>) - against a
    /// floating-point DATA ITEM's content, which lands by its exact binary value. The kind decides the landing's NAME here,
    /// in the one place that spells it.</para></summary>
    public static string FloatToScaled(string value, bool approximation, string scale, CobolRounding mode, bool checkedLanding) =>
        $"{nameof(CobolFloat)}.{(approximation, checkedLanding) switch
        {
            (false, true) => nameof(CobolFloat.ToScaled),
            (false, false) => nameof(CobolFloat.ToScaledUnchecked),
            (true, true) => nameof(CobolFloat.ToScaledApproximation),
            (true, false) => nameof(CobolFloat.ToScaledApproximationUnchecked),
        }}({value}, {scale}, {RoundingText(mode)})";

    /// <summary>A floating-point operand landed for an INTERMEDIATE consumer — an alignment, an argument, a subscript
    /// (<c>NumericRenderer.Align</c> / <c>AlignRoundedUp</c>): <c>CobolFloat.ToScaledIntermediate</c>, the landing that
    /// raises EC-SIZE-OVERFLOW past the carrier, as the SDIDI's <c>DecToUnscaledIntermediate</c> does — never a
    /// sentinel a later comparison or selection would mistake for a value (kb/Work PB77, PB2967, PB3019).</summary>
    public static string FloatToScaledIntermediate(string value, bool approximation, string scale, CobolRounding mode) =>
        $"{nameof(CobolFloat)}.{(approximation ? nameof(CobolFloat.ToScaledApproximationIntermediate) : nameof(CobolFloat.ToScaledIntermediate))}({value}, {scale}, {RoundingText(mode)})";

    /// <summary>An arithmetic value transferred into a FLOATING-POINT resultant identifier under the receiver's
    /// §2023:14.7.4.3 mode — <c>FloatResultant</c>'s entry for the value's carrier (binary64, SDIDI, scaled signed or
    /// unsigned-wide). With <paramref name="tryOut"/> it is the CHECKED form, a <c>bool</c> (false = the size error
    /// condition: past the format's range, or PROHIBITED and inexact) that declares the landed binary64 as
    /// <paramref name="tryOut"/>; without it, the unchecked no-phrase landing's <c>double</c>. A binary32 receiver's
    /// landed value is exactly representable, so the caller's <c>(float)</c> cast is exact (kb/Work PB1196).</summary>
    public static string FloatResultantStore(Emit.NumX value, CobolRounding mode, bool single, string? tryOut = null)
    {
        var (method, args) = FloatResultantEntry(value);
        string tail = $"{RoundingText(mode)}, {(single ? "true" : "false")}";
        return tryOut is null
            ? $"{nameof(Runtime.FloatResultant)}.{method}({args}, {tail})"
            : $"{nameof(Runtime.FloatResultant)}.Try{method}({args}, {tail}, out double {tryOut})";
    }

    /// <summary>The RAISING form of <see cref="FloatResultantStore"/> — an EXPRESSION that lands the value and throws
    /// the EC-SIZE-TRUNCATION size error when it is further from zero than the float format permits (§2023:14.7.5 case 3 +
    /// no-phrase rule 4): the store of an argument crossing that has no SIZE ERROR phrase to offer, compiled when
    /// EC-SIZE-TRUNCATION checking is enabled at the activating statement (kb/Work PB1114).</summary>
    public static string FloatResultantStoreOrRaise(Emit.NumX value, CobolRounding mode, bool single)
    {
        var (method, args) = FloatResultantEntry(value);
        return $"{nameof(Runtime.FloatResultant)}.{method}OrRaise({args}, {RoundingText(mode)}, {(single ? "true" : "false")})";
    }

    /// <summary>The <c>FloatResultant</c> entry (method stem and leading arguments) for a value's carrier — ONE choice
    /// for the checked, unchecked and raising renderings.</summary>
    private static (string Method, string Args) FloatResultantEntry(Emit.NumX value) => value switch
    {
        { Real: true } => (nameof(Runtime.FloatResultant.FromReal), value.Expr),
        { Dec: true } => (nameof(Runtime.FloatResultant.FromDec), value.Expr),
        { U: true } => (nameof(Runtime.FloatResultant.FromUnsignedScaled), $"(UInt128)({value.Expr}), {value.Scale}"),
        _ => (nameof(Runtime.FloatResultant.FromScaled), $"(Int128)({value.Expr}), {value.Scale}"),
    };

    /// <summary>The checked read of a standard-float SENDING operand — <c>CobolFloat.Sending(value)</c>: raises the
    /// fatal EC-DATA-NOT-FINITE for a NaN/±Infinity content under checking (ISO §2023:14.6.13.2 GR3), else returns the
    /// value. Wrapped at both float read chokepoints (the numeric-value read and the string-image read); the exempt
    /// sites (class/sign condition, same-usage MOVE) emit the raw read instead.</summary>
    public static string FloatSending(string value) =>
        $"{nameof(CobolFloat)}.{nameof(CobolFloat.Sending)}({value})";

    /// <summary>A float value's DISPLAY image — <c>CobolFloat.Display(value)</c> (invariant-culture shortest
    /// round-trip, §2023:14.9.11.4 GR1 implementor-defined).</summary>
    public static string FloatDisplay(string value) =>
        $"{nameof(CobolFloat)}.{nameof(CobolFloat.Display)}({value})";

    /// <summary>A float carrier's value FROM ITS INTERCHANGE BITS — <c>CobolFloat.FromBinary32Bits</c> /
    /// <c>FromBinary64Bits</c> over an unsigned hex literal (binary32 in the low 32 bits of <paramref name="bits"/>).
    /// The SET Format-15 canonical values (ISO §2023:14.9.39.4 rules 33–35, <c>IeeeSpecials.Bits</c>) are spelled ONLY
    /// through this: an opaque runtime call, because an inline <c>BitConverter</c> reinterpretation of a constant
    /// is a JIT floating constant, and the JIT's binary64 constant quiets a binary32 signaling NaN (kb/Work
    /// PB961).</summary>
    public static string FloatFromBits(ulong bits, bool single) =>
        single
            ? $"{nameof(CobolFloat)}.{nameof(CobolFloat.FromBinary32Bits)}(0x{(uint)bits:X8}u)"
            : $"{nameof(CobolFloat)}.{nameof(CobolFloat.FromBinary64Bits)}(0x{bits:X16}UL)";

    /// <summary>The checked store of a MOVE algebraic value into a SINGLE-precision float receiver —
    /// <c>CobolFloat.StoreSingleChecked(src)</c>: raises the fatal EC-DATA-OVERFLOW when a finite source overflows to
    /// ±Infinity under checking (ISO §2023:14.9.25.4 GR6d.4.a), else returns the cast value.</summary>
    public static string FloatStoreSingleChecked(string src) =>
        $"{nameof(CobolFloat)}.{nameof(CobolFloat.StoreSingleChecked)}({src})";

    /// <summary>The checked store of a STANDARD-DECIMAL MOVE algebraic value into a float receiver —
    /// <c>CobolFloat.StoreChecked(dec, single)</c>. The SDIDI is handed over WHOLE, because the range test is on
    /// the algebraic value and a <c>ToDouble</c> would have already collapsed it to ±Infinity (ISO §2023:14.9.25.4
    /// GR6 d)4.a; kb/Work PB271).</summary>
    public static string FloatStoreDecChecked(string dec, bool single) =>
        $"{nameof(CobolFloat)}.{nameof(CobolFloat.StoreChecked)}({dec}, {(single ? "true" : "false")})";

    /// <summary>⛔ THE BOOLEAN-receiver store (§2023:14.6.8.6 — "after any necessary conversion", boolean-ZERO pad, explicit
    /// justification) — <c>CobolBool.Store</c>: each sending character converts to a boolean position ('1' to one, every
    /// other character to zero, determination D-B5, kb/Work PB3666) and the result is fitted with boolean zeros. Every
    /// emitter that stores CHARACTERS into a boolean item asks THIS (a storage-area store, a GR4 group move or a READ, asks
    /// <c>ReceivingStore.StorageCharacters</c>, which converts through <c>BoolFromCharacters</c>). The determination, word
    /// for word in docs/DATA_MODEL_DESIGN.md D19 and docs/CONFORMANCE.md D-B5, pinned by
    /// the DOC AUDITS gate audit (<c>scripts/docchecks/design.py</c>):
    /// <para>Every STORE into a boolean item converts its characters. That includes a GR4 group move (the decoded
    /// characters of a national or display receiver; a USAGE BIT receiver's bits are all valid) and a READ or RETURN into
    /// an elementary record area that no other description shares. A boolean item can still hold a character other than 0
    /// or 1 only through another description of the same storage, which no store into the item reaches: a group receiver
    /// (GR4 moves the group's bytes), a REDEFINES view, a record area shared with another record of its file or with a
    /// SAME RECORD AREA peer (a READ or RETURN fills the area's bytes), an APPLY COMMIT restore (ROLLBACK returns the
    /// saved image), or storage shared through a BY REFERENCE argument, EXTERNAL, BASED or ADDRESS OF. That
    /// content is undefined (§2023:14.6.13.2 GR1), and the boolean operators read such a position as zero.</para></summary>
    public static string StrStoreBoolean(string value, string width, bool justifiedRight) =>
        $"{nameof(CobolBool)}.{nameof(CobolBool.Store)}({value}, {width}, justifiedRight: {(justifiedRight ? "true" : "false")})";

    /// <summary>The boolean-position conversion alone (<c>CobolBool.FromCharacters</c>, D-B5): for a store whose
    /// fitting is another rule's (a reference-modified slice's splice, a STRING image that already carries every
    /// untouched position), so only the characters need converting.</summary>
    public static string BoolFromCharacters(string chars) =>
        $"{nameof(CobolBool)}.{nameof(CobolBool.FromCharacters)}({chars})";

    // ── INSPECT (CobolInspect; ISO §2023:14.9.22) ──

    /// <summary>The tallying pass — <c>CobolInspect.Tally</c>. Array-literal fragments are pre-rendered by the caller.</summary>
    public static string InspectTally(string image, string kinds, string pats, string befs, string afts, string backward,
        bool beforeFromLeftmost) =>
        $"{nameof(CobolInspect)}.{nameof(CobolInspect.Tally)}({image}, new int[] {{ {kinds} }}, " +
        $"new string?[] {{ {pats} }}, new string?[] {{ {befs} }}, new string?[] {{ {afts} }}, {backward}"
        + BeforeFromLeftmostArgument(beforeFromLeftmost) + ")";

    /// <summary>The named argument that selects the pre-2023 BEFORE rule of <c>CobolInspect</c> (kb/Work PB5120), or
    /// nothing at COBOL-2023, whose rule is the runtime's default.</summary>
    private static string BeforeFromLeftmostArgument(bool beforeFromLeftmost) =>
        beforeFromLeftmost ? ", beforeFromLeftmost: true" : "";

    /// <summary>The replacing pass — <c>CobolInspect.Replace</c>. <paramref name="figs"/> is the comma-separated
    /// per-operand figurative-replacement flags, or null when no replacement is figurative (the runtime's default).</summary>
    public static string InspectReplace(string image, string kinds, string pats, string reps, string befs, string afts, string backward,
        string? figs, bool beforeFromLeftmost) =>
        $"{nameof(CobolInspect)}.{nameof(CobolInspect.Replace)}({image}, new int[] {{ {kinds} }}, new string?[] {{ {pats} }}, " +
        $"new string?[] {{ {reps} }}, new string?[] {{ {befs} }}, new string?[] {{ {afts} }}, {backward}"
        + (figs is null ? "" : $", figurative: new bool[] {{ {figs} }}")
        + BeforeFromLeftmostArgument(beforeFromLeftmost) + ")";

    /// <summary>CONVERTING — <c>CobolInspect.Convert</c>. <paramref name="toFigurative"/> marks a figurative
    /// literal-5, which the runtime repeats to the from-set's size.</summary>
    public static string InspectConvert(string image, string from, string to, string before, string after, string backward,
        bool toFigurative, bool beforeFromLeftmost) =>
        $"{nameof(CobolInspect)}.{nameof(CobolInspect.Convert)}({image}, {from}, {to}, {before}, {after}, {backward}"
        + (toFigurative ? ", toFigurative: true" : "")
        + BeforeFromLeftmostArgument(beforeFromLeftmost) + ")";

    /// <summary>Compile-time anchor for the tally-kind discriminators the emitter selects.</summary>
    public static string InspectTallyKindText(Binding.Bound.InspectTallyKind k) => k switch
    {
        Binding.Bound.InspectTallyKind.All => $"{nameof(CobolInspect)}.{nameof(CobolInspect.TallyAll)}",
        Binding.Bound.InspectTallyKind.Leading => $"{nameof(CobolInspect)}.{nameof(CobolInspect.TallyLeading)}",
        _ => $"{nameof(CobolInspect)}.{nameof(CobolInspect.TallyCharacters)}",
    };

    /// <summary>Compile-time anchor for the replace-kind discriminators the emitter selects.</summary>
    public static string InspectReplaceKindText(Binding.Bound.InspectReplaceKind k) => k switch
    {
        Binding.Bound.InspectReplaceKind.All => $"{nameof(CobolInspect)}.{nameof(CobolInspect.ReplaceAll)}",
        Binding.Bound.InspectReplaceKind.First => $"{nameof(CobolInspect)}.{nameof(CobolInspect.ReplaceFirst)}",
        Binding.Bound.InspectReplaceKind.Leading => $"{nameof(CobolInspect)}.{nameof(CobolInspect.ReplaceLeading)}",
        _ => $"{nameof(CobolInspect)}.{nameof(CobolInspect.ReplaceCharacters)}",
    };

    // ── STRING / UNSTRING (CobolStringOps; ISO §2023:14.9.43 / §2023:14.9.48) ──

    /// <summary>One sending operand's transfer into the STRING working image — <c>CobolStringOps.StringTransfer</c>
    /// (advances the pointer, latches the overflow flag by ref).</summary>
    public static string StrTransfer(string acc, string src, string delim, string ptrVar, string ovfVar) =>
        $"{nameof(CobolStringOps)}.{nameof(CobolStringOps.StringTransfer)}({acc}, {src}, {delim}, ref {ptrVar}, ref {ovfVar})";

    /// <summary>One receiving area's extraction — <c>CobolStringOps.UnstringExtract</c> (out-vars for the examined
    /// field, the matched delimiter's content and its position in the DELIMITED list, −1 for none; the call's value
    /// is −1 = not acted upon; <paramref name="initiating"/> is the first receiving area's).</summary>
    public static string UnstringExtract(string src, string dels, string noDelimSize,
        string ptrVar, string fldVar, string dlmVar, string matchedVar, bool initiating) =>
        $"{nameof(CobolStringOps)}.{nameof(CobolStringOps.UnstringExtract)}({src}, {dels}, {noDelimSize}, " +
        $"ref {ptrVar}, out var {fldVar}, out var {dlmVar}, out var {matchedVar}, {(initiating ? "true" : "false")})";

    /// <summary>The contiguous repeats of a matched ALL delimiter — <c>CobolStringOps.UnstringSkipRun</c>, run after the
    /// receiving area's INTO store (D-UNS2).</summary>
    public static string UnstringSkipRun(string src, string dels, string alls, string matchedVar, string ptrVar) =>
        $"{nameof(CobolStringOps)}.{nameof(CobolStringOps.UnstringSkipRun)}({src}, {dels}, {alls}, {matchedVar}, ref {ptrVar});";

    /// <summary>The JUSTIFIED-right alphanumeric store (§2023:14.9.25.4 GR6c) — <c>CobolString.Store</c> with
    /// <c>justifiedRight: true</c>.</summary>
    public static string StrStoreJustified(string value, string width) =>
        $"{nameof(CobolString)}.{nameof(CobolString.Store)}({value}, {width}, justifiedRight: true)";

    /// <summary>The ONE alignment dispatch for a character store (§2023:14.9.25.4 GR6/GR6c via §2023:13.18.32): a
    /// JUSTIFIED receiver right-justifies (left space-fill / left truncation), otherwise left-justified with
    /// right space-fill / right truncation. Every emitter storing a character image into an
    /// alphanumeric/national receiver routes here — MOVE, STRING, the INVOKE formal copy-back, ACCEPT
    /// temporal (kb/Work PB139's one-rule-one-place extraction of six hand-rolled ternaries).</summary>
    public static string StrStoreAligned(string value, string width, bool justified) =>
        justified ? StrStoreJustified(value, width) : StrStore(value, width);

    // ── Pointers (CobolPtr; ISO §2023:14.9.39 F7/F10, §2023:14.9.3, §2023:14.9.15) ──

    /// <summary>Displace a pointer by n character positions — <c>CobolPtr.UpBy</c> (GR18's null trap and GR20's
    /// implementor-range guard inside).</summary>
    public static string PtrUpBy(string ptr, string amount) =>
        $"{nameof(CobolPtr)}.{nameof(CobolPtr.UpBy)}({ptr}, {amount})";

    /// <summary>THE SET pointer UP/DOWN BY amount landing over an EXACT scaled fixed-point amount —
    /// <c>CobolPtr.UpByAmount</c>. The amount keeps its scale and its FULL magnitude all the way in, so GR19's
    /// integrality test sees the fraction and GR20's range test sees the magnitude that an emitter-side
    /// <c>(long)</c> narrowing wrapped away (kb/Work PB465).</summary>
    public static string PtrUpByAmount(string ptr, string scaled, string scale, bool down) =>
        $"{nameof(CobolPtr)}.{nameof(CobolPtr.UpByAmount)}({ptr}, {scaled}, {scale}, {(down ? "true" : "false")})";

    /// <summary>The SDIDI lane of <see cref="PtrAllocate"/> — <c>CobolPtr.AllocateDec</c> (kb/Work PB5619): the ceiling and the
    /// storage-not-available outcomes run on the value's own exponent.</summary>
    public static string PtrAllocateDec(string decExpr, string fillCharLiteral, string notAvailVar) =>
        $"{nameof(CobolPtr)}.{nameof(CobolPtr.AllocateDec)}({decExpr}, {fillCharLiteral}, out {notAvailVar})";

    /// <summary>The STANDARD-DECIMAL lane of <see cref="PtrUpByAmount"/> — <c>CobolPtr.UpByAmountDec</c> (kb/Work PB5619).</summary>
    public static string PtrUpByAmountDec(string ptr, string dec, bool down) =>
        $"{nameof(CobolPtr)}.{nameof(CobolPtr.UpByAmountDec)}({ptr}, {dec}, {(down ? "true" : "false")})";

    /// <summary>ALLOCATE — <c>CobolPtr.Allocate</c> over the FULL Int128 size (no emitter-side narrowing —
    /// the PB22 wrap family), with the GR6/GR8 fill character and the GR5 not-available out-flag.
    /// <paramref name="nullImageOffsets"/> are the based item's pointer-member positions, seeded with the NULL
    /// image (GR9; kb/Work PB1071) - empty for the CHARACTERS form.</summary>
    public static string PtrAllocate(string sizeInt128, string fillCharLiteral, string notAvailVar,
                                     IReadOnlyCollection<int>? nullImageOffsets = null) =>
        $"{nameof(CobolPtr)}.{nameof(CobolPtr.Allocate)}({sizeInt128}, {fillCharLiteral}, out {notAvailVar}"
        + (nullImageOffsets is { Count: > 0 } ? $", [{string.Join(", ", nullImageOffsets)}])" : ")");

    /// <summary>ALLOCATE with a native-float expression — <c>CobolPtr.AllocateReal</c> (GR1's round-UP on
    /// the double; kb/Work PB151).</summary>
    public static string PtrAllocateReal(string sizeDouble, string fillCharLiteral, string notAvailVar) =>
        $"{nameof(CobolPtr)}.{nameof(CobolPtr.AllocateReal)}({sizeDouble}, {fillCharLiteral}, out {notAvailVar})";

    /// <summary>The NATIVE-FLOAT lane of <see cref="PtrUpByAmount"/> — <c>CobolPtr.UpByAmountReal</c>, whose
    /// GR19 integrality test runs on the <c>double</c> itself (kb/Work PB151) and whose out-of-carrier leg is
    /// GR20's, not GR19's (kb/Work PB465).</summary>
    public static string PtrUpByAmountReal(string ptr, string amountDouble, bool down) =>
        $"{nameof(CobolPtr)}.{nameof(CobolPtr.UpByAmountReal)}({ptr}, {amountDouble}, {(down ? "true" : "false")})";

    /// <summary>FREE a pointer's cell — <c>CobolPtr.Free</c> (three-way per GR1; not-alloc out-flag).</summary>
    public static string PtrFree(string ptr, string notAllocVar) =>
        $"{nameof(CobolPtr)}.{nameof(CobolPtr.Free)}({ptr}, out {notAllocVar})";

    // ── Indexes (CobolIndex; ISO §2023:14.9.39.4 GR2a.1, GR3, GR4 a), GR29 · §2023:13.18.38.4 GR2 — kb/Work PB459) ──

    /// <summary>THE SET-family amount landing over an EXACT scaled fixed-point amount —
    /// <c>CobolIndex.TryAmount</c>. The amount keeps its scale all the way in, so the integrality test
    /// (GR2 a) 1. a / GR3 / GR29) sees the fraction an emitter-side <c>(long)</c> narrowing would have
    /// destroyed. <see langword="false"/> is "the execution of the SET statement is unsuccessful".</summary>
    public static string IndexTryAmount(string scaled, string scale, SetAmountRule rule, string detail, string outVar) =>
        $"{nameof(CobolIndex)}.{nameof(CobolIndex.TryAmount)}({scaled}, {scale}, "
        + $"{nameof(SetAmountRule)}.{rule}, {EmitText.CsLiteral(detail)}, out long {outVar})";

    /// <summary>The NATIVE-FLOAT lane of <see cref="IndexTryAmount"/> — <c>CobolIndex.TryAmountReal</c>, whose
    /// integrality test runs on the <c>double</c> itself (the <c>CobolPtr.UpByReal</c> shape, kb/Work PB151).</summary>
    public static string IndexTryAmountReal(string amountDouble, SetAmountRule rule, string detail, string outVar) =>
        $"{nameof(CobolIndex)}.{nameof(CobolIndex.TryAmountReal)}({amountDouble}, "
        + $"{nameof(SetAmountRule)}.{rule}, {EmitText.CsLiteral(detail)}, out long {outVar})";

    /// <summary>The STANDARD-DECIMAL lane of <see cref="IndexTryAmount"/> — <c>CobolIndex.TryAmountDec</c> (kb/Work PB5619).</summary>
    public static string IndexTryAmountDec(string dec, SetAmountRule rule, string detail, string outVar) =>
        $"{nameof(CobolIndex)}.{nameof(CobolIndex.TryAmountDec)}({dec}, "
        + $"{nameof(SetAmountRule)}.{rule}, {EmitText.CsLiteral(detail)}, out long {outVar})";

    /// <summary>THE guarded index augment — <c>CobolIndex.Augment</c> (§2023:14.9.39.4 GR4a): a result outside the
    /// implementor index range raises EC-RANGE-INDEX and returns the index UNCHANGED.</summary>
    public static string IndexAugment(string index, string amount, bool down, string detail) =>
        $"{nameof(CobolIndex)}.{nameof(CobolIndex.Augment)}({index}, {amount}, {(down ? "true" : "false")}, "
        + $"{EmitText.CsLiteral(detail)})";

    // ── More strings / tables ──

    /// <summary>A reference-modification slice — <c>CobolString.RefMod</c> (1-based start, length).
    /// <paramref name="allowZeroLength"/> (the REF-MOD-ZERO-LENGTH directive, §2023:7.3.23) emits the named argument only
    /// when true, so every existing site stays byte-identical.</summary>
    public static string StrRefMod(string s, string start, string len, bool allowZeroLength = false) =>
        $"{nameof(CobolString)}.{nameof(CobolString.RefMod)}({s}, {start}, {len}{(allowZeroLength ? ", allowZeroLength: true" : "")})";

    /// <summary>The checked ZERO-BASED offset of a reference modifier's leftmost position — <c>CobolString.RefModStartOffset</c>,
    /// for an operand that needs the position, not the slice (<c>ADDRESS OF identifier-1(leftmost:length)</c>, kb/Work
    /// PB1407). <paramref name="size"/> is the C# <c>int</c> expression of identifier-1's positions: a literal for a
    /// fixed item, the CURRENT extent for an occurs-depending group (kb/Work PB1969), or
    /// <see cref="UnknownRefModSize"/> where only the run-time knows them.</summary>
    public static string StrRefModStartOffset(string start, string len, string size, bool allowZeroLength = false) =>
        $"{nameof(CobolString)}.{nameof(CobolString.RefModStartOffset)}({start}, {len}, {size}"
        + $"{(allowZeroLength ? ", allowZeroLength: true" : "")})";

    /// <summary>The size expression of an item whose positions the bind cannot supply (an ANY LENGTH item): only the
    /// lower bound of its reference modifier is checked.</summary>
    public const string UnknownRefModSize = "int.MaxValue";

    /// <summary>The OMITTED-length ref-mod sentinel (<c>identifier(start:)</c> "to the end") as an emit expression —
    /// routed through the façade (the P7 Step 4b ratchet) so a rename of the runtime const breaks HERE at compile time.
    /// Distinct from −1 so a specified negative length raises EC-BOUND-REF-MOD (review C14).</summary>
    public static string OmittedRefModLength => $"{nameof(CobolString)}.{nameof(CobolString.OmittedRefModLength)}";

    /// <summary>⛔ THE ONE EMIT of a COBOL integer VALUE narrowed to a host <c>int</c> (kb/Work PB1033): the
    /// runtime's saturating <see cref="CobolNum.Position32"/>, never a C# <c>(int)</c> cast, which WRAPS a value
    /// past the carrier back into range. <paramref name="integerExpr"/> is an integer-valued expression — the
    /// integer landing <c>NumericRenderer.Align(…, 0)</c> or a scale-0 field read. An expression that is already
    /// an <c>int</c> literal is emitted as written.</summary>
    public static string HostInt32(string integerExpr) =>
        int.TryParse(integerExpr, System.Globalization.NumberStyles.AllowLeadingSign, provider: null, out _)
            ? integerExpr
            : $"{nameof(CobolNum)}.{nameof(CobolNum.Position32)}({integerExpr})";

    /// <summary>The <see cref="HostInt32"/> twin for a host <c>long</c> — <see cref="CobolNum.Position(Int128)"/>,
    /// the runtime's ONE saturating narrowing to <c>long</c>.</summary>
    public static string HostInt64(string integerExpr) =>
        $"{nameof(CobolNum)}.{nameof(CobolNum.Position)}((Int128)({integerExpr}))";

    /// <summary>A COBOL integer LITERAL narrowed to a host <c>int</c> at COMPILE time, through the SAME
    /// <see cref="CobolNum.Position32"/> the run-time narrowing uses — a C# <c>(int)(4294967297)</c> is not a
    /// wrap but a backend error (CS0221), and a 20-digit literal is CS1021.</summary>
    public static string HostInt32Literal(string literal) =>
        CobolNum.Position32(CobolNum.IntegerLiteralValue(literal)).ToString();

    /// <summary>The <see cref="HostInt32Literal"/> twin for a host <c>long</c>.</summary>
    public static string HostInt64Literal(string literal) =>
        CobolNum.Position(CobolNum.IntegerLiteralValue(literal)).ToString() + "L";

    // The ref-mod positions are integer-valued COBOL expressions and the runtime takes them as `Occurrence`, the
    // saturating long that carries the exact value of a position past it (kb/Work PB2938), so the range test names
    // the position the program holds; C# converts the rendered `long` (or the `Occurrence` a position read returns)
    // implicitly, and NO narrowing to `int` happens before the runtime's range test. An omitted length renders the
    // distinct sentinel above rather than −1. Both rules live HERE and nowhere else: a ref-mod attaches to a storage
    // PLACE (PlaceRenderer, readable and writable), to a ref-modified FUNCTION RESULT (IntrinsicRenderer, read-only —
    // §2023:8.4.3.3.3 SR2) and to a slice's evaluated length (PlaceRenderer.SliceLength — an ACCEPT receiver's transfer
    // width and a CALL / INVOKE argument's area extent), and they must agree.

    /// <summary>The leftmost-position argument of the runtime's range-checked reference modification, from the typed
    /// start position (§2023:8.4.3.3.4 GR5b). A value past the carrier saturates inside the position read, so it stays
    /// out of range and raises EC-BOUND-REF-MOD (item 5c) rather than wrapping onto a position inside the item
    /// (kb/Work PB1033), and its exact value reaches the detail (kb/Work PB2938).</summary>
    public static string RefModStart(Position start) => PositionRenderer.Render(start);

    /// <summary>The length argument from the typed length position, or the OMITTED sentinel when the "to the end" form
    /// was written (§2023:8.4.3.3.4 GR5c). A specified length passes through <see cref="CobolString.SpecifiedRefModLength"/>,
    /// which can never be the omitted sentinel and keeps the exact value for the detail.</summary>
    public static string RefModLength(Position? length) =>
        length is null ? OmittedRefModLength
        : length.Int32Literal is >= 0
            ? PositionRenderer.Render(length)
            : $"{nameof(CobolString)}.{nameof(CobolString.SpecifiedRefModLength)}({PositionRenderer.Render(length)})";

    /// <summary>A reference-modification slice over an already-rendered VALUE, from the model's
    /// <see cref="RefModSpec"/>. The value form has no splice counterpart: §2023:8.4.3.2.3 SR1 makes a
    /// function-identifier a non-receiving operand, so a ref-modified function result is read-only.</summary>
    public static string StrRefMod(string s, RefModSpec rm) =>
        StrRefMod(s, RefModStart(rm.Start), RefModLength(rm.Length), rm.AllowZeroLength);

    /// <summary>Splice <paramref name="rhs"/> into <paramref name="s"/> at a 1-based start/length, preserving the
    /// rest of the width — <c>CobolString.SpliceInto</c>. <paramref name="pad"/> is the optional fill-char argument
    /// (a C# <c>char</c> literal, e.g. boolean-zero <c>'0'</c>); null emits the default space fill.</summary>
    public static string StrSpliceInto(string s, string start, string len, string rhs, string? pad = null,
        bool allowZeroLength = false, bool repeat = false) =>
        $"{nameof(CobolString)}.{nameof(CobolString.SpliceInto)}({s}, {start}, {len}, {rhs}"
        + $"{(pad is null ? "" : $", pad: {pad}")}{(allowZeroLength ? ", allowZeroLength: true" : "")}"
        + $"{(repeat ? ", repeat: true" : "")})";

    /// <summary>⛔ A COMPILER-CHOSEN WINDOW over a character image — <c>CobolString.Window</c>; the emit for every
    /// slice the compiler computes (a REDEFINES view, an occurs-depending group's current extent, an INVOKE/CALL
    /// boundary prefix, a READ … INTO current record) as opposed to a reference modification the PROGRAM wrote,
    /// which is <see cref="StrRefMod(string, string, string, bool)"/>. The first is lenient by design (a short
    /// image pads); the second ends the run unit on a range violation (kb/Work PB1707, R60).
    /// <c>RuntimeApiWindowDriftTests</c> holds the two lists apart.</summary>
    public static string StrWindow(string s, string start, string len) =>
        $"{nameof(CobolString)}.{nameof(CobolString.Window)}({s}, {start}, {len})";

    /// <summary>The receiving twin of <see cref="StrWindow"/> — <c>CobolString.WindowInto</c>;
    /// <paramref name="pad"/> is an optional C# <c>char</c> literal (boolean-zero <c>'0'</c>), null = space.</summary>
    public static string StrWindowInto(string s, string start, string len, string rhs, string? pad = null) =>
        $"{nameof(CobolString)}.{nameof(CobolString.WindowInto)}({s}, {start}, {len}, {rhs}"
        + $"{(pad is null ? "" : $", pad: {pad}")})";

    /// <summary>⛔ THE IN-PLACE OVERLAPPING MOVE (ISO §2023:14.6.10 GR1; kb/Work PB1910, docs/CONFORMANCE.md D-OVL2) — the
    /// receiver's storage image after a numeric DISPLAY sender is converted into it, in place:
    /// <c>OverlappingMove.DisplayToDisplay</c>. <paramref name="receiverAt"/> is the receiver's first byte minus the
    /// sender's (a compile-time constant, <c>MoveOverlap.Classify</c>'s).</summary>
    public static string OverlapDisplayToDisplay(string sender, string receiver, int receiverAt, string fromProfile, string toProfile) =>
        $"{nameof(OverlappingMove)}.{nameof(OverlappingMove.DisplayToDisplay)}({sender}, {receiver}, {receiverAt}, {fromProfile}, {toProfile})";

    /// <summary>An alphanumeric sender converted into a numeric DISPLAY receiver, in place
    /// (<c>OverlappingMove.AlphanumericToDisplay</c>); <paramref name="commaIsPoint"/> is the unit's DECIMAL-POINT IS COMMA.</summary>
    public static string OverlapAlphanumericToDisplay(string sender, string receiver, int receiverAt, string toProfile, bool commaIsPoint) =>
        $"{nameof(OverlappingMove)}.{nameof(OverlappingMove.AlphanumericToDisplay)}({sender}, {receiver}, {receiverAt}, {toProfile}, {(commaIsPoint ? "true" : "false")})";

    /// <summary>A PACKED-DECIMAL sender converted into a numeric DISPLAY receiver, in place (<c>OverlappingMove.PackedToDisplay</c>).</summary>
    public static string OverlapPackedToDisplay(string sender, string receiver, int receiverAt, string fromProfile, string toProfile) =>
        $"{nameof(OverlappingMove)}.{nameof(OverlappingMove.PackedToDisplay)}({sender}, {receiver}, {receiverAt}, {fromProfile}, {toProfile})";

    /// <summary>A numeric DISPLAY sender converted into a PACKED-DECIMAL receiver, in place (<c>OverlappingMove.DisplayToPacked</c>).</summary>
    public static string OverlapDisplayToPacked(string sender, string receiver, int receiverAt, string fromProfile, string toProfile) =>
        $"{nameof(OverlappingMove)}.{nameof(OverlappingMove.DisplayToPacked)}({sender}, {receiver}, {receiverAt}, {fromProfile}, {toProfile})";

    /// <summary>The three-way alphanumeric comparison — <c>CobolString.Compare</c>. <paramref name="weightsArg"/>
    /// is the trailing collation argument (", __COLLATE" — the program's CobolCollation carrier), possibly empty.</summary>
    public static string StrCompare(string a, string b, string weightsArg) =>
        $"{nameof(CobolString)}.{nameof(CobolString.Compare)}({a}, {b}{weightsArg})";

    /// <summary>⚠ NOT a text fragment — the COMPILE-TIME FOLD of ISO §2023:8.3.3.6.4 GR2, evaluated by calling the very
    /// function the emitted code would call (<c>CobolString.FigToWidth</c>). A figurative sized against a VALUE
    /// clause or a fixed-width receiver folds to a constant at compile time while a relation condition sizes it at
    /// runtime (kb/Work PB297); those two answers must be the same answer, and one implementation is how that is
    /// guaranteed rather than asserted. It lives HERE, in the one CodeGen file the P7 Step 4b ratchet lets name the
    /// runtime, for the reason the façade exists at all: a runtime rename breaks exactly this file.</summary>
    public static string FigToWidthFold(string seed, int width) => CobolString.FigToWidth(seed, width);

    /// <summary>The three-way comparison of a relation whose <paramref name="figIsLeft"/> side is a FIGURATIVE
    /// SEED — <c>CobolString.CompareFig</c> sizes it to the OTHER operand's own runtime character-position count
    /// (ISO §2023:8.3.3.6.4 GR2 over §2023:8.4.3.3.4 GR5; kb/Work PB297). <paramref name="weightsArg"/> is the trailing
    /// pad/collation argument (", pad: '0'" or ", __COLLATE"), possibly empty.</summary>
    public static string StrCompareFig(string a, string b, bool figIsLeft, string weightsArg) =>
        $"{nameof(CobolString)}.{nameof(CobolString.CompareFig)}({a}, {b}, "
        + $"figIsLeft: {(figIsLeft ? "true" : "false")}{weightsArg})";

    /// <summary>A NUMERIC item read as a position through its own profile (the checked §2023:14.6.13.2 GR2 read, kb/Work
    /// PB41: the item's value, never its unscaled storage) — <c>CobolPosition&lt;use&gt;.Read(x, profile)</c>:
    /// <c>PlaceRenderer.CountRead</c>'s OCCURS DEPENDING count and <c>PositionRenderer</c>'s subscript and
    /// reference-modifier reads.</summary>
    public static string PositionRead(string expr, string profile, bool refMod) =>
        $"{PositionOf(refMod)}.{nameof(CobolPosition<PositionUse.Subscript>.Read)}({expr}, {profile})";

    /// <summary>A NON-numeric <c>--permissive</c> position operand's digit decode (COBOL0844) —
    /// <c>CobolPosition.Digits(x)</c>, whatever the position's use.</summary>
    public static string PositionDigits(string expr) => $"{nameof(CobolPosition)}.{nameof(CobolPosition.Digits)}({expr})";

    /// <summary>An integer literal past <c>long</c> as a position — <c>Occurrence.OfLiteral</c>: the saturated <c>long</c>
    /// every accessor positions by, with the literal's exact text for the diagnostic (kb/Work PB2938).</summary>
    public static string OccurrenceOfLiteral(string integerText) =>
        $"{nameof(Occurrence)}.{nameof(Occurrence.OfLiteral)}({EmitText.CsLiteral(integerText)})";

    /// <summary>A fixed table's initial elements — <c>CobolTable.Fill&lt;T&gt;(count, (int param) =&gt; element)</c>,
    /// the element composed afresh per occurrence (kb/Work PB1722).</summary>
    public static string TableFill(string elementType, int count, string param, string element) =>
        $"{nameof(CobolTable)}.{nameof(CobolTable.Fill)}<{elementType}>({count}, (int {param}) => {element})";

    /// <summary>The INITIALIZE … TO VALUE occurrence test over one Format-2 phrase's rank range —
    /// <c>CobolTable.InSpan(rank, lo, hi, modulus, residue)</c> (kb/Work PB1722).</summary>
    public static string TableInSpan(string rank, long lo, long hi, int modulus, int residue) =>
        $"{nameof(CobolTable)}.{nameof(CobolTable.InSpan)}({rank}, {lo}L, {hi}L, {modulus}, {residue})";

    /// <summary>A FIXED OCCURS element access — the ref-returning <c>CobolTable.At(path, oneBasedIndex)</c>
    /// (ISO §2023:8.4.2.3.4 GR2 — a benign out-of-range occurrence, subscript-checking off in COBOL-85).</summary>
    public static string TableAt(string path, string oneBasedIndex) =>
        $"{nameof(CobolTable)}.{nameof(CobolTable.At)}({path}, {oneBasedIndex})";

    /// <summary>An OCCURS DEPENDING element access that also tests data-name-1 against integer-1..integer-2 at the
    /// reference (ISO §2023:13.18.38.4 GR7, EC-BOUND-ODO; kb/Work PB1268) — <c>CobolTable.At(path, index, count, min,
    /// max)</c>.</summary>
    public static string TableAtOdo(string path, string oneBasedIndex, string count, int minOccurs, int maxOccurs) =>
        $"{nameof(CobolTable)}.{nameof(CobolTable.At)}({path}, {oneBasedIndex}, {count}, {minOccurs}, {maxOccurs})";

    /// <summary>A Tier-B window's subscript tested against its table's range — <c>CobolTable.Subscript</c> (ISO §2023:8.4.2.3.4 GR2;
    /// with <paramref name="odo"/> also §2023:13.18.38.4 GR7), the value of the subscript as a <c>long</c> (kb/Work PB5762, PB5605).</summary>
    public static string WindowSubscript(string oneBasedIndex, int highest, (string Count, int Min, int Max)? odo) =>
        odo is { } o
            ? $"{nameof(CobolTable)}.{nameof(CobolTable.Subscript)}({oneBasedIndex}, {highest}, {o.Count}, {o.Min}, {o.Max})"
            : $"{nameof(CobolTable)}.{nameof(CobolTable.Subscript)}({oneBasedIndex}, {highest})";

    /// <summary>The current POSITION extent of an occurs-depending GROUP operand (ISO §2023:13.18.38.4 GR8) — the fixed
    /// prefix plus data-name-1's clamped value × the element width — <c>CobolTable.OdoExtent</c>. The unit is the
    /// group's own (bit positions for a subtree holding USAGE BIT leaves, character positions otherwise; kb/Work
    /// PB173) — the CHARACTER channel uses <see cref="TableOdoExtentChars"/>.</summary>
    public static string TableOdoExtent(string occ, int minOccurs, int maxOccurs, int fixedUnits, int elemUnits) =>
        $"{nameof(CobolTable)}.{nameof(CobolTable.OdoExtent)}({occ}, {minOccurs}, {maxOccurs}, {fixedUnits}, {elemUnits})";

    /// <summary>The same extent where the LAST occurrence's <paramref name="trailingUnits"/> of filler (a bit table's
    /// with an ALIGNED subject or member, §2023:13.18.1.4 GR2) is not counted — <c>CobolTable.OdoExtentTrimmed</c>, the extent in POSITIONS the bit
    /// channel and FUNCTION LENGTH of a bit group read (kb/Work PB3156).</summary>
    public static string TableOdoExtentTrimmed(string occ, int minOccurs, int maxOccurs, int fixedUnits, int elemUnits,
        int trailingUnits) =>
        $"{nameof(CobolTable)}.{nameof(CobolTable.OdoExtentTrimmed)}({occ}, {minOccurs}, {maxOccurs}, {fixedUnits}, {elemUnits}, {trailingUnits})";

    /// <summary>The current CHARACTER extent of an occurs-depending GROUP operand — <see cref="TableOdoExtentTrimmed"/>
    /// rounded up to whole characters (<c>CobolTable.OdoExtentChars</c>; the trailing filler is given back before the
    /// ceiling, kb/Work PB3167). Identity when the positions ARE characters, so the image channel has ONE arm rather
    /// than a units branch (kb/Work PB173).</summary>
    public static string TableOdoExtentChars(
        string occ, int minOccurs, int maxOccurs, int fixedUnits, int elemUnits, int trailingUnits, int positionsPerChar) =>
        $"{nameof(CobolTable)}.{nameof(CobolTable.OdoExtentChars)}"
        + $"({occ}, {minOccurs}, {maxOccurs}, {fixedUnits}, {elemUnits}, {trailingUnits}, {positionsPerChar})";

    /// <summary>A table(ALL) intrinsic argument's enumeration (ISO §2023:15.3; kb/Work PB62) — <c>CobolTable.AllArgs&lt;T&gt;</c>
    /// over one range lambda per ALL level (each <c>Func&lt;long[], long&gt;</c>, the index vector in) and the element
    /// lambda; yields the <c>T[]</c> a <c>params ReadOnlySpan&lt;T&gt;</c> body takes (kb/Work PB2636).</summary>
    public static string TableAllArgs(string csType, IEnumerable<string> countLambdas, string elementLambda, string? leadLambda = null) =>
        $"{nameof(CobolTable)}.{nameof(CobolTable.AllArgs)}<{csType}>(new Func<long[], long>[] {{ {string.Join(", ", countLambdas)} }}, {elementLambda}"
        + (leadLambda is null ? ")" : $", {leadLambda})");

    /// <summary>The storage image of a whole table, its current occurrences in storage order — <c>CobolTable.AllImage</c>
    /// (X3.23-1985 USE FOR DEBUGGING general rule 24 c; kb/Work PB4855).</summary>
    public static string TableAllImage(IEnumerable<string> countLambdas, string elementLambda) =>
        $"{nameof(CobolTable)}.{nameof(CobolTable.AllImage)}(new Func<long[], long>[] {{ {string.Join(", ", countLambdas)} }}, {elementLambda})";

    /// <summary>The statement that ends the reference when a held table(ALL) argument's copy found no occurrence —
    /// <c>CobolTable.RequireOccurrences(count)</c> (ISO §2023:15.3 AR14; kb/Work PB4162).</summary>
    public static string TableRequireOccurrences(string count) =>
        $"{nameof(CobolTable)}.{nameof(CobolTable.RequireOccurrences)}({count});";

    /// <summary>The intrinsic argument list assembled from written operands and enumerations, in source order —
    /// <c>CobolTable.ArgConcat&lt;T&gt;</c>.</summary>
    public static string TableArgConcat(string csType, IEnumerable<string> parts) =>
        $"{nameof(CobolTable)}.{nameof(CobolTable.ArgConcat)}<{csType}>({string.Join(", ", parts)})";

    /// <summary>Bind an evaluated value to a name inside an expression — <c>CobolTable.With(value, name => body)</c>
    /// (an enumerated argument list read twice: MEAN's sum and count, a leading positional argument and its tail).</summary>
    public static string With(string value, string name, string body) =>
        $"{nameof(CobolTable)}.{nameof(CobolTable.With)}({value}, {name} => {body})";

    // ── Keyed file I/O (CobolFile; ISO §2023:14.9.10/.30/.35/.41/.51) ──

    /// <summary>Register a RELATIVE connector — <c>CobolFile.RegisterRelative</c>. <paramref name="varyArgs"/> is
    /// the optional trailing ", min, max" record-bounds fragment (§2023:13.18.43.4 GR9/GR10), possibly empty;
    /// <paramref name="edition"/> is the compiling program's <c>--std</c> (see <see cref="EditionArg"/>).</summary>
    public static string FileRegisterRelative(string name, string assign, int width, string optional, int access, int keyDigits, string varyArgs, int edition, string? selectName = null) =>
        $"{nameof(CobolFile)}.{nameof(CobolFile.RegisterRelative)}({name}, {assign}, {width}, {optional}, {access}, {keyDigits}{varyArgs}{SelectNameArg(selectName)}{EditionArg(edition)})";

    /// <summary>Bytes per national character position — <c>NationalImage.BytesPerNational</c> (ISO §2023:13.18.60.4 GR8
    /// leaves a national character's storage size to the implementor; D-N1 pins TWO, UTF-16BE). Re-exported
    /// through the façade for the same reason every emitted fragment routes here (the P7 Step 4b ratchet,
    /// <c>RuntimeApiGuardTests</c>): an emitter that needs the SIZE must not name the runtime member itself, or
    /// a rename stops breaking exactly one file. Used where a national POSITION count and a BYTE count meet —
    /// the §2023:14.9.41.4 GR13 START length, the national group's ODO extent, the record codec's per-occurrence
    /// stride (kb/Work PB327).</summary>
    public const int BytesPerNational = NationalImage.BytesPerNational;

    /// <summary>Declare the connector's record area NATIONAL — <c>CobolFile.RegisterNationalArea</c>, emitted
    /// right after the registration (the <see cref="FileRegisterSharing"/> pattern) for exactly the files whose
    /// record area is of category national, so §2023:14.9.30.4 GR15's short-record fill is the NATIONAL space
    /// (kb/Work PB327).</summary>
    public static string FileRegisterNationalArea(string name) =>
        $"{nameof(CobolFile)}.{nameof(CobolFile.RegisterNationalArea)}({name})";

    /// <summary>Declare the connector's RECORD clause as carrying a DEPENDING phrase —
    /// <c>CobolFile.RegisterRecordLengthFromDepending</c>, emitted right after the registration (the
    /// <see cref="FileRegisterNationalArea"/> pattern) for exactly those files (§2023:14.9.51.4 GR21/GR22; kb/Work
    /// PB1191).</summary>
    public static string FileRegisterRecordLengthFromDepending(string name) =>
        $"{nameof(CobolFile)}.{nameof(CobolFile.RegisterRecordLengthFromDepending)}({name})";

    /// <summary>Declare the connector's input-output area count — <c>CobolFile.RegisterReserve</c>, emitted right after
    /// the registration (the <see cref="FileRegisterNationalArea"/> pattern) for exactly the files whose file control
    /// entry writes the RESERVE clause (ISO §2023:12.4.5.14.3 GR1; kb/Work PB643).</summary>
    public static string FileRegisterReserve(string name, int areas) =>
        $"{nameof(CobolFile)}.{nameof(CobolFile.RegisterReserve)}({name}, {areas})";

    /// <summary>Declare the connector's RERUN clause of the integer-1 RECORDS form — <c>CobolFile.RegisterRerunRecords</c>,
    /// emitted right after the registration (the <see cref="FileRegisterReserve"/> pattern) for exactly the files such a
    /// clause names (§1985:VII.2.12.4 GR2 d; kb/Work PB5198). <paramref name="device"/> and <paramref name="file"/> are
    /// C# string literals.</summary>
    public static string FileRegisterRerunRecords(string name, long every, string device, string file) =>
        $"{nameof(CobolFile)}.{nameof(CobolFile.RegisterRerunRecords)}({name}, {every}L, {device}, {file})";

    /// <summary>Declare the connector's §2023:13.18.13 CODE-SET conversion — <c>CobolFile.RegisterCodeSet</c>,
    /// emitted right after the registration (the <see cref="FileRegisterNationalArea"/> pattern) for exactly the
    /// files whose CODE-SET clause names a coded character set whose correspondence with the native one is NOT
    /// the identity. <paramref name="toNative"/> is the §2023:12.3.7.4 GR7 i correspondence rendered as a char[]
    /// literal: the whole table is a COMPILE-TIME artifact of the named alphabet, exactly as a collating
    /// sequence's weights are, so the runtime holds no code page (kb/Work PB793).</summary>
    public static string FileRegisterCodeSet(string name, string toNative) =>
        $"{nameof(CobolFile)}.{nameof(CobolFile.RegisterCodeSet)}({name}, {toNative})";

    /// <summary>The file's record format registration (ISO §2023:13.18.24 FORMAT clause, §2023:13.18.51 SELECT WHEN clause; kb/Work PB5578):
    /// <c>CobolFile.RegisterRecordFormat</c> over the <c>RecordFormat</c> construction expression <paramref name="format"/>.</summary>
    public static string FileRegisterRecordFormat(string name, string format) =>
        $"{nameof(CobolFile)}.{nameof(CobolFile.RegisterRecordFormat)}({name}, {format})";

    /// <summary>The OPENING of the SELECT WHEN selector registration, <c>CobolFile.RegisterRecordSelector(name, lambdaHeader</c>: the lambda's
    /// body and closing <c>});</c> are written by the caller, which compiles the clauses' conditions into it.</summary>
    public static string FileRegisterRecordSelector(string name, string lambdaHeader) =>
        $"{nameof(CobolFile)}.{nameof(CobolFile.RegisterRecordSelector)}({name}, {lambdaHeader}";

    /// <summary>The SELECT-spelled file-name (ISO §2023:15.28.4 RV1c/r2b — kb/Work PB63) as the registration's trailing
    /// named argument; empty when the caller has none.</summary>
    private static string SelectNameArg(string? selectName) => selectName is null ? "" : $", selectName: {selectName}";

    /// <summary>⛔ THE COMPILING PROGRAM'S ISO EDITION as the registration's trailing named argument — the
    /// <c>--std</c> year (85 / 2002 / 2014 / 2023) this compilation targets, which becomes
    /// <c>FileConnector.Edition</c> and is the argument every RUNTIME-side per-edition behaviour gate passes to
    /// <c>DialectBehaviors.IsActive</c> (kb/Work PB344). It rides on the REGISTRATION, beside
    /// <c>selectName</c>/<c>optional</c>, because the rule that governs a file's records is the one the source
    /// element that DESCRIBED the file was compiled under — a run unit may link programs from separate
    /// compilations, so it can be neither a process-wide setting nor a property of the registry.
    /// <para>It is ALWAYS rendered, at every edition including the default: a registration whose edition is
    /// invisible in the generated text is exactly the state PB344 found (no edition reached the runtime at
    /// all), and an emitted named argument is what makes a wrong one readable in a <c>--emit-cs</c> dump.</para></summary>
    private static string EditionArg(int edition) => $", edition: {edition}";

    /// <summary>Register an INDEXED connector — <c>CobolFile.RegisterIndexed</c> (the prime key's byte windows per
    /// §2023:12.4.5.12, <see cref="KeySegments"/>, plus the optional §2023:12.4.5.7 prime-key collating sequence — a
    /// CobolCollation expression; <paramref name="weights"/> is "null" for native, emitted as a named argument so a
    /// no-clause file's registration carries no collation argument).</summary>
    public static string FileRegisterIndexed(string name, string assign, int width, string optional, int access, string primeKey, string varyArgs, int edition, string weights = "null", string? selectName = null) =>
        $"{nameof(CobolFile)}.{nameof(CobolFile.RegisterIndexed)}({name}, {assign}, {width}, {optional}, {access}, {primeKey}{varyArgs}{(weights == "null" ? "" : $", primeCollation: {weights}")}{SelectNameArg(selectName)}{EditionArg(edition)})";

    /// <summary>Register one ALTERNATE RECORD KEY (§2023:12.4.5.6) by its byte windows (<see cref="KeySegments"/>) —
    /// <c>CobolFile.AddAlternateKey</c>, with its optional §2023:12.4.5.7 collating weights and §2023:12.4.5.6.4 GR6 SUPPRESS
    /// WHEN value ("null" = absent, each emitted as a named argument so a plain alternate key's registration
    /// carries neither).</summary>
    public static string FileAddAlternateKey(string name, string key, string dups, string weights = "null", string suppress = "null") =>
        $"{nameof(CobolFile)}.{nameof(CobolFile.AddAlternateKey)}({name}, {key}, {dups}{(weights == "null" ? "" : $", collation: {weights}")}{(suppress == "null" ? "" : $", suppress: {suppress}")})";

    /// <summary>A record key as the connector takes it — the array of its <c>KeySegment</c> byte windows in order
    /// (ISO §2023:12.4.5.12.4 GR2 / §2023:12.4.5.6.4 GR2: the SOURCE phrase's key is the concatenation of its data-name-2
    /// operands; data-name-1's is one window). Each window is (byte offset, byte width, layout expression), the
    /// layout "null" for a window at a fixed position.</summary>
    public static string KeySegments(IEnumerable<(int Offset, int Width, string Layout)> windows) =>
        "new " + nameof(KeySegment) + "[] { " + string.Join(", ", windows.Select(w =>
            $"new({w.Offset}, {w.Width}{(w.Layout == "null" ? "" : $", {w.Layout}")})")) + " }";

    /// <summary>Position a relative connector to the RELATIVE KEY item's RRN — <c>CobolFile.SetRelativeKey</c>.</summary>
    public static string FileSetRelativeKey(string name, string rrn) =>
        $"{nameof(CobolFile)}.{nameof(CobolFile.SetRelativeKey)}({name}, {rrn})";

    // ⛔ THERE IS NO UNGOVERNED RENDERER FOR A RECORD VERB, AND THERE MUST NEVER BE ONE AGAIN (kb/Work PB683).
    // READ, WRITE, REWRITE and DELETE each have EXACTLY ONE renderer here — FileReadShared / FileWriteShared /
    // FileRewriteShared / FileDeleteShared, and FileReadKeyedShared for the Format-2 random read (kb/Work
    // PB338 collapsed its two halves — an ungoverned ReadKeyed plus a post-read status patch — into that ONE
    // governed entry) — because whether a connector is open FOR FILE SHARING is a RUN-TIME fact: ISO §2023:9.1.15,
    // "The SHARING phrase on an OPEN statement overrides the SHARING clause in the file control entry for
    // establishing the sharing mode". No property of the file control entry or of the statement can see it, so
    // an emitter that CHOOSES between a governed and an ungoverned entry is guessing. It guessed wrong for every
    // connector opened `SHARING WITH READ ONLY` / `NO OTHER` by the OPEN's own phrase, which then read a record
    // another connector had locked with '00' where §2023:14.9.30.4 GR9/GR10 b) require '51'. So there is nothing to
    // choose: render the governed one and let the runtime, one layer down, decide where the OPEN is visible.
    // ⛔ AND THE RUNTIME NO LONGER "FALLS THROUGH TO THE PLAIN BODY" ON A `_connectorShares` MISS — that
    // sentence stood here while it was the SAME defect one layer down (kb/Work PB669): a connector with no
    // SHARING and no LOCK MODE clause never consulted the physical file's lock table, so it read, rewrote and
    // DELETED records another connector held locked. `FileRegistry.ShareOf` now gives a miss the
    // §2023:12.4.5.9.4 GR1b.2 implementor default and the governed body runs for EVERY connector; only lock
    // ACQUISITION is still gated, by `LocksEffective`.
    // ⛔ The same rule holds for a verb's SHAPE: the ADVANCING phrase rides INSIDE FileWriteShared as a
    // `WriteAdvance` argument. FileWriteAdvancing/FileWriteBeforeAndAfter existed as separate renderers, and
    // because neither entry has a lock or RETRY parameter, `WRITE R AFTER ADVANCING 1 LINE WITH LOCK` — one
    // legal statement of §2023:14.9.51.2 Format 1 — silently lost both phrases. (The descriptor carries ONE amount
    // and the GR25 e)/f) placement: §2023:14.9.51.2 prints one ADVANCING operand — kb/Work PB712.)

    /// <summary>The ONE governed FORMAT-2 (random) keyed READ (§2023:9.1.16 / §2023:14.9.30.4 GR9–GR12) —
    /// <c>CobolFile.ReadKeyedShared</c> (I-O status result, out image). It OWNS the physical retrieval, so
    /// nothing may render a bare <c>ReadKeyed</c> and then patch its status: §2023:14.9.30.4 GR10 a)/d) require the
    /// file position indicator and the key of reference to be UNCHANGED on a record operation conflict, which a
    /// post-read adjustment cannot deliver (kb/Work PB338).</summary>
    public static string FileReadKeyedShared(string name, int keyIndex, string keyImage, string lockRef,
        string ignoringLock, string retryKind, string retryAmount, string imgVar, string? areaExtents = null) =>
        $"{nameof(CobolFile)}.{nameof(CobolFile.ReadKeyedShared)}({name}, {keyIndex}, {keyImage}, {lockRef}, {ignoringLock}, {retryKind}, {retryAmount}, out var {imgVar}{AreaExtentsArg(areaExtents)})";

    /// <summary>⛔ THE ONE SPELLING of the record area's EXTENT TABLE argument (determination D-FRA (v); kb/Work
    /// PB1053) on every <c>CobolFile</c> entry that takes a record-area image: a NAMED trailing argument, so it can
    /// follow whichever optional arguments an entry has; nothing at all when the record is not a variable-length
    /// group (<see cref="Emit.OperandText.RecordAreaExtents"/> answered null).</summary>
    private static string AreaExtentsArg(string? areaExtents) => areaExtents is null ? "" : $", areaExtents: {areaExtents}";

    /// <summary>The WRITE / REWRITE statement's record category argument (§2023:14.9.51.4 GR21 / GR22, §2023:14.9.35.4 GR17):
    /// named, and present only for a NATIONAL record, the alphanumeric one being the parameter's default.</summary>
    private static string NationalRecordArg(bool nationalRecord) => nationalRecord ? ", nationalRecord: true" : "";

    private static string NamedEntryArg(string? namedEntry) => namedEntry is null ? "" : $", namedEntry: {namedEntry}";

    /// <summary>The ONE governed FORMAT-1 READ, every organization (§2023:9.1.16 / §2023:14.9.30.4 GR9–GR12 + the GR22
    /// ADVANCING ON LOCK skip-scan) — <c>CobolFile.ReadShared</c> (I-O status result, out image). Both READ
    /// emitters render this call: the keyed one takes the status straight, the sequential one wraps it in
    /// <see cref="FileReadSharedOk"/> for its bool contract.</summary>
    public static string FileReadShared(string name, string previous, string lockRef, string advancingOnLock,
        string ignoringLock, string retryKind, string retryAmount, string imgVar) =>
        $"{nameof(CobolFile)}.{nameof(CobolFile.ReadShared)}({name}, {previous}, {lockRef}, {advancingOnLock}, {ignoringLock}, {retryKind}, {retryAmount}, out var {imgVar})";

    /// <summary>The governed Format-1 READ as a BOOL — "a record was made available" is the I-O status's first
    /// character being '0' (§2023:9.1.13.2, through <see cref="IoStatusClass"/>), the same contract as the plain <c>FileRead</c>.</summary>
    public static string FileReadSharedOk(string name, string previous, string lockRef, string advancingOnLock,
        string ignoringLock, string retryKind, string retryAmount, string imgVar) =>
        $"{IoStatusClass.Successful(FileReadShared(name, previous, lockRef, advancingOnLock, ignoringLock, retryKind, retryAmount, imgVar))}";

    /// <summary>⛔ THE ONE WRITE, any organization and any print-control shape (§2023:14.9.51.4 GR10/GR11) —
    /// <c>CobolFile.WriteShared</c>. <paramref name="pageArg"/> is the executing element's LINAGE page
    /// (§2023:13.18.34.4 GR6b) — see <see cref="LinagePageExpr"/>; <paramref name="advance"/> is the statement's
    /// ADVANCING phrases as a <c>WriteAdvance</c> descriptor (omitted = none), never a separate entry
    /// (kb/Work PB683). <paramref name="nationalRecord"/> — record-name-1's category (§2023:14.9.51.4 GR21 / GR22) — is
    /// rendered only when true, so every alphanumeric WRITE renders as it always did (kb/Work PB1191).</summary>
    public static string FileWriteShared(string name, string image, string lenArg, string lockRef, string retryKind,
        string retryAmount, string pageArg, string? advance = null, string? areaExtents = null, bool nationalRecord = false, string? namedEntry = null) =>
        $"{nameof(CobolFile)}.{nameof(CobolFile.WriteShared)}({name}, {image}, {lenArg}, {lockRef}, {retryKind}, {retryAmount}, {pageArg}{(advance is null ? "" : $", {advance}")}{AreaExtentsArg(areaExtents)}{NationalRecordArg(nationalRecord)}{NamedEntryArg(namedEntry)})";

    /// <summary>Governed REWRITE for a sharing-active file, any organization (§2023:14.9.35.4 GR11/GR12) — <c>CobolFile.RewriteShared</c>.</summary>
    public static string FileRewriteShared(string name, string image, string lenArg, string lockRef, string retryKind, string retryAmount,
        string? areaExtents = null, bool nationalRecord = false, string? namedEntry = null) =>
        $"{nameof(CobolFile)}.{nameof(CobolFile.RewriteShared)}({name}, {image}, {lenArg}, {lockRef}, {retryKind}, {retryAmount}{AreaExtentsArg(areaExtents)}{NationalRecordArg(nationalRecord)}{NamedEntryArg(namedEntry)})";

    /// <summary>Governed DELETE RECORD for a sharing-active file (§2023:14.9.10.4 GR6/GR7) — <c>CobolFile.DeleteShared</c>.</summary>
    public static string FileDeleteShared(string name, string areaImage, string retryKind, string retryAmount,
        string? areaExtents = null) =>
        $"{nameof(CobolFile)}.{nameof(CobolFile.DeleteShared)}({name}, {areaImage}, {retryKind}, {retryAmount}{AreaExtentsArg(areaExtents)})";

    /// <summary>DELETE FILE with a RETRY phrase (§2023:14.9.10.4 GR15 — the '62' re-attempt) — <c>CobolFile.DeleteFile</c>.</summary>
    public static string FileDeleteFileRetry(string name, string retryKind, string retryAmount, string overridden) =>
        $"{nameof(CobolFile)}.{nameof(CobolFile.DeleteFile)}({name}, {retryKind}, {retryAmount}, {overridden})";

    /// <summary>The connector's current relative slot number — <c>CobolFile.RelativeSlot</c>.</summary>
    public static string FileRelativeSlot(string name) =>
        $"{nameof(CobolFile)}.{nameof(CobolFile.RelativeSlot)}({name})";

    /// <summary>DELETE FILE (Format 2, every organization) — <c>CobolFile.DeleteFile</c>.</summary>
    public static string FileDeleteFile(string name, string overridden) =>
        $"{nameof(CobolFile)}.{nameof(CobolFile.DeleteFile)}({name}, {overridden})";

    /// <summary>START FIRST/LAST — <c>CobolFile.StartFirstLast</c>.</summary>
    public static string FileStartFirstLast(string name, string last) =>
        $"{nameof(CobolFile)}.{nameof(CobolFile.StartFirstLast)}({name}, {last})";

    /// <summary>START on a relative file (§2023:14.9.41.4 GR9/GR10 — numeric RRN comparison) — <c>CobolFile.StartRelative</c>.</summary>
    public static string FileStartRelative(string name, string opLiteral, string rrn) =>
        $"{nameof(CobolFile)}.{nameof(CobolFile.StartRelative)}({name}, {opLiteral}, {rrn})";

    /// <summary>START on an indexed file (§2023:14.9.41.4 GR17 — leftmost-LENGTH key comparison) — <c>CobolFile.StartIndexed</c>.</summary>
    /// <param name="recordAreaImage">The FD's RECORD AREA image — §2023:14.9.41.4 GR17a sets the search key up "by
    /// moving the relevant parts of the record area into a temporary data area", so the connector slices the key
    /// of reference out of the area exactly as the random READ and DELETE do (kb/Work PB355). NOT data-name-1's
    /// own rendering: that agreed with the rule only until <paramref name="len"/> reached past it.</param>
    /// <param name="len">A <see cref="StartKeyLength"/> expression (<see cref="StartKeyLengthScaled"/> /
    /// <see cref="StartKeyLengthReal"/> / <see cref="StartKeyLengthWidth"/>) — never a pre-narrowed <c>int</c>
    /// (kb/Work PB357).</param>
    public static string FileStartIndexed(string name, int keyIndex, string opLiteral, string recordAreaImage, string len,
        string? areaExtents = null) =>
        $"{nameof(CobolFile)}.{nameof(CobolFile.StartIndexed)}({name}, {keyIndex}, {opLiteral}, {recordAreaImage}, {len}{AreaExtentsArg(areaExtents)})";

    /// <summary>START WITH LENGTH arithmetic-expression-1 on the exact fixed-point lane (§2023:14.9.41.4 GR14 —
    /// <c>StartKeyLength.OfScaled</c>): the scaled <c>Int128</c> and its scale travel intact, so the connector's
    /// integrality and range test sees the value the source computed.</summary>
    public static string StartKeyLengthScaled(string scaled, string scale, int unitWidth) =>
        $"{nameof(StartKeyLength)}.{nameof(StartKeyLength.OfScaled)}((global::System.Int128)({scaled}), {scale}, {unitWidth})";

    /// <summary>The STANDARD-DECIMAL lane of <see cref="StartKeyLengthScaled"/> — <c>StartKeyLength.OfDec</c> (kb/Work PB5619).</summary>
    public static string StartKeyLengthDec(string dec, int unitWidth) =>
        $"{nameof(StartKeyLength)}.{nameof(StartKeyLength.OfDec)}({dec}, {unitWidth})";

    /// <summary>The native-float lane of <see cref="StartKeyLengthScaled"/> — <c>StartKeyLength.OfReal</c>.</summary>
    public static string StartKeyLengthReal(string value, int unitWidth) =>
        $"{nameof(StartKeyLength)}.{nameof(StartKeyLength.OfReal)}((double)({value}), {unitWidth})";

    /// <summary>No WITH LENGTH phrase — GR17 b)'s "or else the length of data-name-1" (<c>StartKeyLength.OfWidth</c>).</summary>
    public static string StartKeyLengthWidth(int storageWidth) =>
        $"{nameof(StartKeyLength)}.{nameof(StartKeyLength.OfWidth)}({storageWidth})";

    // ⛔ NO MODE-SPECIFIC "IMPLICIT OPEN" RENDERER LIVES HERE. `FileOpenInput` / `FileOpenOutput` used to, for
    // the SORT/MERGE USING and GIVING transfers alone, and their whole defect was the parameter they did NOT
    // take: §2023:14.9.40.4 GR12a/GR15 a) and §2023:14.9.24.4 GR7a/GR12 a) each render the initiation "as if an OPEN
    // statement with the … SHARING WITH READ ONLY / SHARING WITH NO OTHER phrase had been executed", and an
    // entry point with no sharing parameter silently dropped every one of them (kb/Work PB714). The implicit
    // opens now render through the SAME two entries an explicit OPEN does — <see cref="FileOpen"/> for the
    // "without a SHARING phrase" arm and <see cref="FileOpenShared"/> for a phrase-bearing one — so the DRIFT IS
    // COMPILE-ENFORCED: there is no phrase-less implicit-open renderer left for a new call site to reach.

    /// <summary>The guard of a program's IMPLICIT CLOSE (§2023:14.9.5.4 GR9 — only a connector "that is open") —
    /// <c>CobolFile.IsOpen</c>; the CLOSE behind it is <see cref="FileClose(string, Binding.Bound.BoundCloseKind)"/>.</summary>
    public static string FileIsOpen(string name) =>
        $"{nameof(CobolFile)}.{nameof(CobolFile.IsOpen)}({name})";

    /// <summary>Register a SEQUENTIAL/LINE-SEQUENTIAL connector — <c>CobolFile.Register</c>.
    /// <paramref name="varyArgs"/> is the optional trailing ", min, max" bounds fragment;
    /// <paramref name="edition"/> is the compiling program's <c>--std</c> (see <see cref="EditionArg"/>).</summary>
    public static string FileRegister(string name, string assign, string width, string lineSeq, string optional, int edition, string varyArgs = "", string? selectName = null, int recordMax = 0, bool printFile = false) =>
        $"{nameof(CobolFile)}.{nameof(CobolFile.Register)}({name}, {assign}, {width}, {lineSeq}, {optional}{varyArgs}{SelectNameArg(selectName)}{EditionArg(edition)}"
        + (recordMax > 0 ? $", recordMax: {recordMax}" : "")
        + (printFile ? ", printFile: true)" : ")");

    /// <summary>Register a REPORT FILE connector — <c>CobolFile.RegisterReport</c>: a file with no record description,
    /// whose <paramref name="lineWidth"/> is the widest hosted RD's line width (kb/Work PB677).</summary>
    public static string FileRegisterReport(string name, string assign, string lineWidth, string optional, int edition, string? selectName = null) =>
        $"{nameof(CobolFile)}.{nameof(CobolFile.RegisterReport)}({name}, {assign}, {lineWidth}, {optional}{SelectNameArg(selectName)}{EditionArg(edition)})";

    /// <summary>⛔ THE PER-STATEMENT OPERANDS OF THE RUNTIME ELEMENT EXECUTING A FILE STATEMENT — the
    /// <c>assign, assignDynamic, page</c> argument triple every OPEN entry takes (kb/Work PB673). ISO
    /// §2023:12.4.5.3 GR3 a)/b) associate the connector using the specification "in the source unit that specifies" /
    /// "in the runtime element that executes" the OPEN, SORT or MERGE, and §2023:13.18.34.4 GR6b 1 reads the LINAGE
    /// operands at the completion of an OPEN OUTPUT — so these are the STATEMENT'S arguments, never state
    /// installed on a connector that a whole run unit may share (§2023:13.18.22.4 GR4a).</summary>
    public static string ExecutingElementArgs(string assign, bool assignDynamic, string pageArg) =>
        $"{assign}, {(assignDynamic ? "true" : "false")}, {pageArg}";

    /// <summary>The executing element's LINAGE operand values as a <c>LinagePage</c> (§2023:13.18.34.4 GR6: page size,
    /// footing start, top margin, bottom margin — a literal operand renders a constant per GR6 a), a data-name
    /// operand the element's own field read per GR6 b)). <c>null</c> when the FD carries no LINAGE clause; a
    /// <c>null</c> <paramref name="footing"/> is §2023:13.18.34.4 GR1's ABSENT FOOTING phrase, which is not the value
    /// zero (kb/Work PB525 — see <see cref="LinagePage"/>).</summary>
    public static string LinagePageExpr(string body, string footing, string top, string bottom) =>
        $"new {nameof(LinagePage)}({body}, {footing}, {top}, {bottom})";

    /// <summary>Mark a connector sharing-active (Phase 4d M2-FILE-1) — <c>CobolFile.RegisterSharing</c>.</summary>
    public static string FileRegisterSharing(string name, string argsFragment) =>
        $"{nameof(CobolFile)}.{nameof(CobolFile.RegisterSharing)}({name}, {argsFragment})";

    /// <summary>An OPEN statement's being-opened scope (§2023:14.9.49.4 GR6 b)–e)) — <c>CobolFile.BeginOpen</c>.</summary>
    public static string FileBeginOpen(string name, Binding.Bound.BoundOpenMode mode) =>
        $"{nameof(CobolFile)}.{nameof(CobolFile.BeginOpen)}({name}, {FileOpenModeExpr(mode)})";

    /// <summary>A CLOSE statement's scope (§2023:14.9.49.4 GR6 b)–e); kb/Work PB5261) — <c>CobolFile.BeginClose</c>.</summary>
    public static string FileBeginClose(string name) =>
        $"{nameof(CobolFile)}.{nameof(CobolFile.BeginClose)}({name})";

    /// <summary>The end of an OPEN's or a CLOSE's scope — <c>CobolFile.EndModeScope</c>.</summary>
    public static string FileEndModeScope(string name) =>
        $"{nameof(CobolFile)}.{nameof(CobolFile.EndModeScope)}({name})";

    /// <summary>The sharing-governed OPEN (Table 19 → status 61) — <c>CobolFile.OpenShared</c>.</summary>
    public static string FileOpenShared(string name, string argsFragment) =>
        $"{nameof(CobolFile)}.{nameof(CobolFile.OpenShared)}({name}, {argsFragment})";

    /// <summary>The mode-specific plain OPEN — anchored over <c>CobolFile.Open{Input,Output,Extend,IO}</c>.
    /// <para><paramref name="tape"/> = the file-name's §2023:14.9.27.2 tape phrase, which routes to the ONE
    /// written-form entry <c>CobolFile.OpenTape</c> instead (§2023:14.9.27.4 GR11 for NO REWIND, the COBOL-85
    /// backward retrieval for REVERSED — the runtime owns the medium test and the positioning, exactly as it
    /// owns Table 14's for CLOSE). The mode still travels, so the runtime never has to re-derive it
    /// (kb/Work PB317, kb/Work PB668).</para></summary>
    public static string FileOpen(string name, Binding.Bound.BoundOpenMode mode,
        Binding.Bound.BoundOpenTapePhrase tape, string elementArgs)
    {
        if (tape is not Binding.Bound.BoundOpenTapePhrase.None)
            return $"{nameof(CobolFile)}.{nameof(CobolFile.OpenTape)}({name}, {FileOpenModeExpr(mode)}, {OpenTapePhraseExpr(tape)}, {elementArgs})";
        return $"{nameof(CobolFile)}.{mode switch
        {
            Binding.Bound.BoundOpenMode.Output => nameof(CobolFile.OpenOutput),
            Binding.Bound.BoundOpenMode.Extend => nameof(CobolFile.OpenExtend),
            Binding.Bound.BoundOpenMode.IO => nameof(CobolFile.OpenIO),
            _ => nameof(CobolFile.OpenInput),
        }}({name}, {elementArgs})";
    }

    /// <summary>⛔ THE ONE rendering of a bound tape phrase as the runtime <c>OpenTapePhrase</c> member — the
    /// plain entry and the sharing entry share it, because §2023:14.9.27.2 puts the SHARING/RETRY phrases and the
    /// per-file-name tape phrase in one general format and a statement may write both (kb/Work PB317/PB668).
    /// The two enums are deliberately separate types — the bound tree is backend-neutral — and this is the ONE
    /// seam between them, so a new tape phrase is a member on each side and one arm here.</summary>
    public static string OpenTapePhraseExpr(Binding.Bound.BoundOpenTapePhrase tape) =>
        $"{nameof(OpenTapePhrase)}.{tape switch
        {
            Binding.Bound.BoundOpenTapePhrase.NoRewind => nameof(OpenTapePhrase.NoRewind),
            Binding.Bound.BoundOpenTapePhrase.Reversed => nameof(OpenTapePhrase.Reversed),
            _ => nameof(OpenTapePhrase.None),
        }}";

    /// <summary>⛔ THE ONE rendering of a bound open mode as the runtime <c>FileOpenMode</c> member — the
    /// sharing entry, the tape-phrase entry and any future one share it, so a new mode cannot reach one caller
    /// and miss another (the emitter used to carry its own copy of this switch inline).</summary>
    public static string FileOpenModeExpr(Binding.Bound.BoundOpenMode mode) =>
        $"{nameof(FileOpenMode)}.{mode switch
        {
            Binding.Bound.BoundOpenMode.Output => nameof(FileOpenMode.Output),
            Binding.Bound.BoundOpenMode.Extend => nameof(FileOpenMode.Extend),
            Binding.Bound.BoundOpenMode.IO => nameof(FileOpenMode.IO),
            _ => nameof(FileOpenMode.Input),
        }}";

    /// <summary>The written-form CLOSE entry — one per Table 14 row (§2023:14.9.6.4 GR3) plus WITH LOCK, anchored
    /// over <c>CobolFile.Close{,WithLock,ReelUnit,ReelUnitForRemoval,NoRewind}</c>. The runtime resolves the
    /// row against the file's §2023:14.9.6.4 GR2 category; the emitter names the FORM the program wrote.</summary>
    public static string FileClose(string name, Binding.Bound.BoundCloseKind kind) =>
        $"{nameof(CobolFile)}.{kind switch
        {
            Binding.Bound.BoundCloseKind.WithLock => nameof(CobolFile.CloseWithLock),
            Binding.Bound.BoundCloseKind.ReelUnit => nameof(CobolFile.CloseReelUnit),
            Binding.Bound.BoundCloseKind.ReelUnitForRemoval => nameof(CobolFile.CloseReelUnitForRemoval),
            Binding.Bound.BoundCloseKind.NoRewind => nameof(CobolFile.CloseNoRewind),
            Binding.Bound.BoundCloseKind.Normal => nameof(CobolFile.Close),
            // ⛔ NOT a silent fall-through to the plain CLOSE. A written form with no entry here would emit a
            // Table 14 row the program did not write — the exact shape that let REEL/UNIT FOR REMOVAL ride
            // REEL/UNIT's entry for two waves (kb/Work PB235). Only an out-of-range cast reaches this.
            _ => throw new ArgumentOutOfRangeException(nameof(kind), kind, "no CobolFile CLOSE entry for this written form"),
        }}({name})";

    /// <summary>UNLOCK — <c>CobolFile.Unlock</c> (records flag = UNLOCK RECORDS).</summary>
    public static string FileUnlock(string name, string records) =>
        $"{nameof(CobolFile)}.{nameof(CobolFile.Unlock)}({name}, {records})";

    /// <summary>The LINAGE end-of-page probe (§2023:13.18.34) — <c>CobolFile.EndOfPage</c>.</summary>
    public static string FileEndOfPage(string name) =>
        $"{nameof(CobolFile)}.{nameof(CobolFile.EndOfPage)}({name})";

    /// <summary>The connector's two-character I-O status — <c>CobolFile.Status</c>.</summary>
    public static string FileStatus(string name) =>
        $"{nameof(CobolFile)}.{nameof(CobolFile.Status)}({name})";

    /// <summary>Terminate the run unit on a fatal I-O status that nothing covers (a file with no FILE STATUS clause
    /// and no applicable USE procedure; A.1 item 103) — <c>CobolFile.TerminateOnUncoveredFatalStatus</c>.
    /// <paramref name="verbLiteral"/> is the statement's name as a C# string literal.</summary>
    public static string TerminateOnUncoveredFatalStatus(string name, string verbLiteral) =>
        $"{nameof(CobolFile)}.{nameof(CobolFile.TerminateOnUncoveredFatalStatus)}({name}, {verbLiteral})";

    // ── COMMIT AND ROLLBACK (ISO §2023:9.1.18; kb/Work PB3338) — TransactionEmitter's calls ───────────────────────────────
    //    Each names the facade by its FULL name: a COMMIT or ROLLBACK statement acts on the run unit's clauses whatever
    //    element executes it (§2023:14.9.7.1), and an APPLY COMMIT clause may name only data items, so an element that
    //    emits these calls need not describe a file, and the file-I/O namespace import is emitted only for one that does.
    private const string TransactionFacade = "global::WiseOwl.Cobol.Runtime.IO." + nameof(CobolFile);

    /// <summary>Activate the element's APPLY COMMIT clause — <c>CobolFile.ActivateApplyCommit</c>.</summary>
    public static string ActivateApplyCommit(string keyedFilesArray, string save, string restore, string storeStatus) =>
        $"{TransactionFacade}.{nameof(CobolFile.ActivateApplyCommit)}(this, {keyedFilesArray}, {save}, {restore}, {storeStatus})";

    /// <summary>Retire the element instance's clause (canceled, or an INITIAL program returned) — <c>CobolFile.RetireApplyCommit</c>.</summary>
    public static string RetireApplyCommit() => $"{TransactionFacade}.{nameof(CobolFile.RetireApplyCommit)}(this)";

    // ── The communication facility (ISO/IEC 1989:2002 Annex A.2; kb/Work PB4677). ──

    private static string MessageControlFacade =>
        $"global::{typeof(global::WiseOwl.Cobol.Runtime.Communication.MessageControl).FullName}";

    /// <summary>The type of a program instance's per-CD state (<c>CdActivation</c>).</summary>
    public static string CdActivationType => $"global::{typeof(global::WiseOwl.Cobol.Runtime.Communication.CdActivation).FullName}";

    /// <summary>A value of a run-time enumeration of the facility, spelled so a rename breaks here.</summary>
    public static string CommunicationEnum<T>(T value) where T : struct, System.Enum => $"global::{typeof(T).FullName}.{value}";

    public static string McsAcceptMessageCount(string area) =>
        $"{MessageControlFacade}.{nameof(global::WiseOwl.Cobol.Runtime.Communication.MessageControl.AcceptMessageCount)}({area})";

    public static string McsEnable(string cd, string format, string path, string area, string key) =>
        $"{MessageControlFacade}.{nameof(global::WiseOwl.Cobol.Runtime.Communication.MessageControl.Enable)}({cd}, {format}, {path}, {area}, {key})";

    public static string McsDisable(string cd, string format, string path, string area, string key) =>
        $"{MessageControlFacade}.{nameof(global::WiseOwl.Cobol.Runtime.Communication.MessageControl.Disable)}({cd}, {format}, {path}, {area}, {key})";

    public static string McsPurge(string cd, string format, string area) =>
        $"{MessageControlFacade}.{nameof(global::WiseOwl.Cobol.Runtime.Communication.MessageControl.Purge)}({cd}, {format}, {area})";

    /// <summary>The characters in standard data format (§1985:IV.4.3.4) of the group whose storage image is <paramref name="storage"/>,
    /// composed from its layout (<see cref="ItemLength.StandardLayout"/>) by <c>CobolStandardData.Image</c> (kb/Work PB5378).</summary>
    public static string StandardDataImage(string storage, IReadOnlyList<ItemLength.StandardPart> layout) =>
        $"{nameof(CobolStandardData)}.{nameof(CobolStandardData.Image)}({storage}, {StandardParts(layout)})";

    /// <summary>The characters in standard data format of an elementary binary or packed item whose DISPLAY image is <paramref name="image"/>
    /// (<c>CobolStandardData.Characters</c>, kb/Work PB5378): the same characters <see cref="StandardDataImage"/> gives the item inside a group.</summary>
    public static string StandardDataCharacters(string image, string profile) =>
        $"{nameof(CobolStandardData)}.{nameof(CobolStandardData.Characters)}({image}, {profile})";

    private static string StandardParts(IReadOnlyList<ItemLength.StandardPart> parts) =>
        $"new {nameof(StandardDataPart)}[] {{ {string.Join(", ", parts.Select(StandardPart))} }}";

    private static string StandardPart(ItemLength.StandardPart part) =>
        $"new {nameof(StandardDataPart)}({part.Offset}, {part.Width}"
        + (part.Converted is { } item ? $", profile: {item.ProfileName}" : "")
        + (part.Count != 1 ? $", count: {part.Count}" : "")
        + (part.Members is { } members ? $", members: {StandardParts(members)}" : "")
        + ")";

    public static string McsSend(string cd, string format, string area, string text, string indicator) =>
        $"{MessageControlFacade}.{nameof(global::WiseOwl.Cobol.Runtime.Communication.MessageControl.Send)}({cd}, {format}, {area}, {text}, {indicator})";

    public static string McsIndicatorOf(string image) =>
        $"{MessageControlFacade}.{nameof(global::WiseOwl.Cobol.Runtime.Communication.MessageControl.IndicatorOf)}({image})";

    public static string McsReceive(string cd, string format, string area, bool segment, string into, bool noData) =>
        $"{MessageControlFacade}.{nameof(global::WiseOwl.Cobol.Runtime.Communication.MessageControl.Receive)}({cd}, {format}, {area}, {(segment ? "true" : "false")}, {into}, {(noData ? "true" : "false")})";

    public static string McsInitialArea(string cd, string format, string area) =>
        $"{MessageControlFacade}.{nameof(global::WiseOwl.Cobol.Runtime.Communication.MessageControl.InitialArea)}({cd}, {format}, {area})";

    /// <summary>The COMMIT statement — <c>CobolFile.Commit</c>; the refused file's connector name or null.</summary>
    public static string Commit() => $"{TransactionFacade}.{nameof(CobolFile.Commit)}()";

    /// <summary>The ROLLBACK statement — <c>CobolFile.Rollback</c>; the refused file's connector name or null.</summary>
    public static string Rollback() => $"{TransactionFacade}.{nameof(CobolFile.Rollback)}()";

    /// <summary>§2023:14.6.13.1.3 GR8's question, asked at the raise — <c>CobolFile.RollbackDueOnFatal</c>.</summary>
    public static string RollbackDueOnFatal(string name, string checkingEnabled) =>
        $"{TransactionFacade}.{nameof(CobolFile.RollbackDueOnFatal)}({name}, {checkingEnabled})";

    /// <summary>§2023:14.6.13.1.3 GR8's unconditional ROLLBACK statement — <c>CobolFile.RollbackOnFatal</c>.</summary>
    public static string RollbackOnFatal() => $"{TransactionFacade}.{nameof(CobolFile.RollbackOnFatal)}()";

    /// <summary>A refused COMMIT/ROLLBACK on another element's file with no FILE STATUS item — <c>CobolFile.TerminateOnRefusalWithoutStatusItem</c>.</summary>
    public static string TerminateOnRefusalWithoutStatusItem(string name, string verbLiteral) =>
        $"{TransactionFacade}.{nameof(CobolFile.TerminateOnRefusalWithoutStatusItem)}({name}, {verbLiteral})";

    /// <summary>The EC-I-O level-3 exception-name the connector's last I-O operation set to exist (§2023:9.1.13.1's
    /// status correspondence, or a name the operation's own rule gave) — <c>CobolFile.IoConditionName</c>.</summary>
    public static string FileIoConditionName(string name) =>
        $"{nameof(CobolFile)}.{nameof(CobolFile.IoConditionName)}({name})";

    /// <summary>The one open mode a USE open-mode switch selects on, from the set of modes (a bit mask of ordinals) the unit
    /// declares a procedure for — <c>CobolFile.UseModeOf</c>.</summary>
    public static string FileUseModeOf(string name, int declaredModes) =>
        $"{nameof(CobolFile)}.{nameof(CobolFile.UseModeOf)}({name}, {declaredModes})";

    /// <summary>The just-read record's frame length — <c>CobolFile.LastReadLength</c>.</summary>
    public static string FileLastReadLength(string name) =>
        $"{nameof(CobolFile)}.{nameof(CobolFile.LastReadLength)}({name})";

    /// <summary>A READ's ODO-too-long outcome — <c>CobolFile.ReadExceedsRecordMaximum</c> (§2023:9.1.13.6 item 4 b);
    /// kb/Work PB1513): sets '34' on the connector and yields the status.</summary>
    public static string FileReadExceedsRecordMaximum(string name) =>
        $"{nameof(CobolFile)}.{nameof(CobolFile.ReadExceedsRecordMaximum)}({name})";

    /// <summary>The logical record a WRITE / REWRITE / RELEASE released, at its released length —
    /// <c>CobolFile.ReleasedRecord</c> (§2023:14.9.51.4 GR4, §2023:14.9.35.4 GR6, §2023:14.9.32.4 GR3; kb/Work PB1195).</summary>
    public static string FileReleasedRecord(string image, string length) =>
        $"{nameof(CobolFile)}.{nameof(CobolFile.ReleasedRecord)}({image}, {length})";

    /// <summary>The record the last successful READ made available, at its own length —
    /// <c>CobolFile.CurrentRecord</c> (determination D-FRA; kb/Work PB981).</summary>
    public static string FileCurrentRecord(string name) =>
        $"{nameof(CobolFile)}.{nameof(CobolFile.CurrentRecord)}({name})";

    /// <summary>The extent table the current record was sent with — <c>CobolFile.CurrentRecordExtents</c>
    /// (determination D-FRA (v); kb/Work PB1053).</summary>
    public static string FileCurrentRecordExtents(string name) =>
        $"{nameof(CobolFile)}.{nameof(CobolFile.CurrentRecordExtents)}({name})";

    // ── SORT / MERGE (CobolSort; ISO §2023:14.9.40 / §2023:14.9.24) ──

    /// <summary>Initialize the per-SD store — <c>CobolSort.Init</c> — with the statement's key descriptors (the store
    /// orders runs while the release phase fills its memory limit, kb/Work PB3339) and its two collating sequences,
    /// snapshotted at statement start (ISO §2023:14.6.6 GR5: a locale switch during the SORT/MERGE has no effect on them).</summary>
    public static string SortInit(string sd, string keys, string weights, string natWeights) =>
        $"{nameof(CobolSort)}.{nameof(CobolSort.Init)}({sd}, {keys}, {weights}, {natWeights})";

    /// <summary>Register the statement as the run unit's active format 1 SORT, with its scope's declaratives (or
    /// <c>null</c>), for §2023:14.9.40.4 GR17 — <c>CobolSort.RegisterFormat1Sort</c> (kb/Work PB1177; <c>EcEmitter.SortUseScope</c>).</summary>
    public static string SortRegisterFormat1Sort(string sd, string useScope) =>
        $"{nameof(CobolSort)}.{nameof(CobolSort.RegisterFormat1Sort)}({sd}, {useScope})";

    /// <summary>The implicit USING release of one record image — <c>CobolSort.Release</c>, with the size the
    /// record had when READ and the sort-merge file's record range (the EC-SORT-MERGE-RELEASE test, §2023:14.9.40.4
    /// GR12 b) / §2023:14.9.24.4 GR7b), and the record's EXTENT TABLE when a variable-length group record is released
    /// (D-FRA (v); kb/Work PB1053).</summary>
    public static string SortRelease(string sd, string image, string readSize, int min, int max, string? extents = null, string? slots = null) =>
        $"{nameof(CobolSort)}.{nameof(CobolSort.Release)}({sd}, {image}, {readSize}, {min}, {max}{(extents is null ? "" : $", extents: {extents}")}{(slots is null ? "" : $", slots: {slots}")})";

    /// <summary>The SORT/MERGE statement's association of its own sort-merge file — <c>CobolSort.AssociationMade</c>
    /// (§2023:12.4.5.3 GR3b; kb/Work PB1097). <paramref name="assign"/> is data-name-1's content.</summary>
    public static string SortAssociationMade(string assign) =>
        $"{nameof(CobolSort)}.{nameof(CobolSort.AssociationMade)}({assign})";

    /// <summary>The EC-SORT-MERGE-FILE-OPEN test for one USING/GIVING file — <c>CobolSort.FileNotOpen</c>
    /// (§2023:14.9.40.4 GR9, §2023:14.9.24.4 GR7 / GR12).</summary>
    public static string SortFileNotOpen(string sd, string file) =>
        $"{nameof(CobolSort)}.{nameof(CobolSort.FileNotOpen)}({sd}, {file})";

    /// <summary>The RELEASE STATEMENT — <c>CobolSort.ReleaseStatement</c> (§2023:14.9.32.4 GR1's phase test, then GR2).
    /// The implicit USING release (§2023:14.9.40.4 GR12b) renders <see cref="SortRelease"/> instead.
    /// <paramref name="min"/>..<paramref name="max"/> is the record range §2023:13.18.43.4 GR14 / GR19 test,
    /// <paramref name="size"/> the GR13 a) DEPENDING ON value (null: the image's own length, GR13 b)/c)) and
    /// <paramref name="extents"/> the record's extent table (D-FRA (v); kb/Work PB1053) and
    /// <paramref name="slots"/> the leaf vector of a record holding managed slots (kb/Work PB4772);
    /// <paramref name="rangeFailsStatement"/> makes a record outside the range unsuccessful with checking off too
    /// (COBOL-85, §1985:VII.3.8.4 GR10; kb/Work PB5124).</summary>
    public static string SortReleaseStatement(string sd, string image, int min, int max, string? size = null, string? extents = null,
        string? slots = null, bool rangeFailsStatement = false) =>
        $"{nameof(CobolSort)}.{nameof(CobolSort.ReleaseStatement)}({sd}, {image}, {min}, {max}{(size is null ? "" : $", size: {size}")}{(extents is null ? "" : $", extents: {extents}")}{(slots is null ? "" : $", slots: {slots}")}{(rangeFailsStatement ? ", rangeFailsStatement: true" : "")})";

    /// <summary>The RETURN STATEMENT — <c>CobolSort.ReturnStatement</c> (§2023:14.9.34.4 GR1 + GR3's phase and at-end
    /// tests, then GR3's retrieval). The implicit GIVING return renders <see cref="SortReturn"/> instead.</summary>
    public static string SortReturnStatement(string sd, string imgVar) =>
        $"{nameof(CobolSort)}.{nameof(CobolSort.ReturnStatement)}({sd}, out var {imgVar})";

    /// <summary>Enter a SORT's INPUT PROCEDURE (<c>output: false</c>) or a SORT/MERGE's OUTPUT PROCEDURE
    /// (<c>output: true</c>) — <c>CobolSort.EnterProcedure</c>, the phase the two verbs' GR1 test.</summary>
    public static string SortEnterProcedure(string sd, bool output) =>
        $"{nameof(CobolSort)}.{nameof(CobolSort.EnterProcedure)}({sd}, output: {(output ? "true" : "false")})";

    /// <summary>§2023:14.9.40.4 GR17's question after a declarative of the scope <paramref name="useScope"/> ends —
    /// <c>CobolSort.AfterUseProcedure</c>: the action back, or the SORT termination signal when a not-normal completion
    /// happened while a format 1 SORT is active (kb/Work PB1177).</summary>
    public static string SortAfterUseProcedure(string useScope, string action) =>
        $"{nameof(CobolSort)}.{nameof(CobolSort.AfterUseProcedure)}({useScope}, {action})";

    /// <summary>§2023:14.9.40.4 GR17's question when a declarative of the scope <paramref name="useScope"/> ends in EXIT
    /// PROGRAM or GOBACK — <c>CobolSort.UseProcedureExited</c>, a declining exception filter (kb/Work PB1177).</summary>
    public static string SortUseProcedureExited(string useScope) =>
        $"{nameof(CobolSort)}.{nameof(CobolSort.UseProcedureExited)}({useScope})";

    /// <summary>§2023:14.9.40.4 GR17's question at an activating site (a CALL, an INVOKE) once the activation has returned, its
    /// RETURNING item is delivered and its propagation pickup has run — <c>CobolSort.AfterActivationReturn</c> (kb/Work
    /// PB1177, PB3246; emitted by <c>CallEmitter.EmitActivationReturned</c>, the one tail of the CALL and INVOKE lanes).
    /// Fully qualified, as <see cref="SortTerminationSignalType"/> is: every activating site asks it, and a group whose classes
    /// declare no file has no <c>using</c> of the I-O namespace (the PB922 reason).</summary>
    public static string SortAfterActivationReturn { get; } =
        $"global::WiseOwl.Cobol.Runtime.IO.{nameof(CobolSort)}.{nameof(CobolSort.AfterActivationReturn)}()";

    /// <summary>The split form of <see cref="SortAfterActivationReturn"/> for a site that emits a propagation pickup (kb/Work
    /// PB3246, review R1-1): <c>CobolSort.TakeActivationReturnTermination</c> takes THIS activation's request out of the run
    /// unit's pending slot before the pickup can run a declarative that activates again.</summary>
    public static string SortTakeActivationReturnTermination { get; } =
        $"global::WiseOwl.Cobol.Runtime.IO.{nameof(CobolSort)}.{nameof(CobolSort.TakeActivationReturnTermination)}()";

    /// <summary>Act on the request <see cref="SortTakeActivationReturnTermination"/> took into the local <paramref name="taken"/>
    /// - <c>CobolSort.TerminateAfterActivation</c>.</summary>
    public static string SortTerminateAfterActivation(string taken) =>
        $"global::WiseOwl.Cobol.Runtime.IO.{nameof(CobolSort)}.{nameof(CobolSort.TerminateAfterActivation)}({taken})";

    /// <summary>The declining filter an activation's end notes a SORT termination with —
    /// <c>SortTerminationSignal.EndsActivation</c> over the local <paramref name="flag"/> (kb/Work PB1177).</summary>
    public static string SortTerminationEndsActivation(string flag) =>
        $"{SortTerminationSignalType}.{nameof(Runtime.Exceptions.SortTerminationSignal.EndsActivation)}(ref {flag})";

    /// <summary>The C# type a format 1 SORT statement's landing catches — <c>SortTerminationSignal</c> (§2023:14.9.40.4 GR17),
    /// fully qualified so the emission does not depend on the conditional <c>using</c> (the PB922 reason).</summary>
    public static string SortTerminationSignalType { get; } =
        $"global::WiseOwl.Cobol.Runtime.Exceptions.{nameof(Runtime.Exceptions.SortTerminationSignal)}";

    /// <summary>The sequence phase — <c>CobolSort.Sort</c> (stable; GR8; the keys are <see cref="SortInit"/>'s).</summary>
    public static string SortSort(string sd, string dupsInOrder) =>
        $"{nameof(CobolSort)}.{nameof(CobolSort.Sort)}({sd}, {dupsInOrder})";

    /// <summary>The k-way merge — <c>CobolSort.Merge</c> (GR4 — file order breaks ties; the keys are <see cref="SortInit"/>'s).</summary>
    public static string SortMerge(string sd) =>
        $"{nameof(CobolSort)}.{nameof(CobolSort.Merge)}({sd})";

    /// <summary>Open a new pre-sorted USING stream — <c>CobolSort.NextInput</c>.</summary>
    public static string SortNextInput(string sd) => $"{nameof(CobolSort)}.{nameof(CobolSort.NextInput)}({sd})";

    /// <summary>Close the SD store — <c>CobolSort.Close</c>.</summary>
    public static string SortClose(string sd) => $"{nameof(CobolSort)}.{nameof(CobolSort.Close)}({sd})";

    /// <summary>Rewind the return cursor (each GIVING file gets the FULL result, GR15) — <c>CobolSort.Rewind</c>.</summary>
    public static string SortRewind(string sd) => $"{nameof(CobolSort)}.{nameof(CobolSort.Rewind)}({sd})";

    /// <summary>Pull the next record in key order — <c>CobolSort.Return</c> (bool, out image).</summary>
    public static string SortReturn(string sd, string imgVar) =>
        $"{nameof(CobolSort)}.{nameof(CobolSort.Return)}({sd}, out var {imgVar})";

    /// <summary>The just-returned record's length (§2023:13.18.43.4 GR15) — <c>CobolSort.LastReturnedLength</c>.</summary>
    public static string SortLastReturnedLength(string sd) =>
        $"{nameof(CobolSort)}.{nameof(CobolSort.LastReturnedLength)}({sd})";

    /// <summary>The just-returned record's image at its own length — <c>CobolSort.LastReturnedImage</c> (kb/Work PB5785): the
    /// record a RETURN … INTO sends where the SD's RECORD clause sizes it larger than every description.</summary>
    public static string SortLastReturnedImage(string sd) =>
        $"{nameof(CobolSort)}.{nameof(CobolSort.LastReturnedImage)}({sd})";

    /// <summary>The just-returned record's extent table — <c>CobolSort.LastReturnedExtents</c> (determination D-FRA
    /// (v); kb/Work PB1053).</summary>
    public static string SortLastReturnedExtents(string sd) =>
        $"{nameof(CobolSort)}.{nameof(CobolSort.LastReturnedExtents)}({sd})";

    /// <summary>The just-returned record's managed-slot values — <c>CobolSort.LastReturnedSlots</c> (kb/Work PB4772): the
    /// leaf vector the record was released with, which a record with no character image takes back whole.</summary>
    public static string SortLastReturnedSlots(string sd) =>
        $"{nameof(CobolSort)}.{nameof(CobolSort.LastReturnedSlots)}({sd})";

    /// <summary>The short-record right-fill of a SORT/MERGE transfer (§2023:14.9.40.4 GR7 / GR16, §2023:14.9.24.4 GR2 / GR13;
    /// kb/Work PB1140) — <c>CobolSort.FillTo</c>. <paramref name="national"/> is
    /// <c>FileModel.ShortRecordFillNational</c> of the file the record moves to; <paramref name="extents"/> is the
    /// returned record's extent table on the GIVING side (null on the USING side, whose record has none).</summary>
    public static string SortFillTo(string image, string width, string national, string? extents = null) =>
        $"{nameof(CobolSort)}.{nameof(CobolSort.FillTo)}({image}, {width}, {national}{(extents is null ? "" : $", {extents}")})";

    /// <summary>The C# expression for whether the short-record fill of a SORT/MERGE transfer INTO <paramref name="file"/> is national
    /// (§2023:14.9.40.4 GR7, GR16; §2023:14.9.24.4 GR2, GR13): a literal where the file's one record description decides it
    /// (<c>FileModel.ShortRecordFillNational</c>), and the run-time answer where several record description entries carry SELECT WHEN clauses and
    /// "the rules of the SELECT WHEN clause are applied to the record to select its description" (<c>CobolFile.SelectedRecordIsNational</c>).</summary>
    public static string ShortRecordFillNational(FileModel file, string fileKey, string image) =>
        file.TranslatesByRecord && file.HasSelectWhen && file.Records.Count > 1
            ? $"{nameof(CobolFile)}.{nameof(CobolFile.SelectedRecordIsNational)}({fileKey}, {image})"
            : file.ShortRecordFillNational ? "true" : "false";

    /// <summary>The <c>CobolSort.Key[]</c> array literal over per-key "new(…)" element fragments.</summary>
    public static string SortKeyArray(IEnumerable<string> keyElements) =>
        $"new {nameof(CobolSort)}.{nameof(CobolSort.Key)}[] {{ {string.Join(", ", keyElements)} }}";

    /// <summary>⛔ THE ONE MAPPING between the binder's <see cref="Binding.CollatingClass"/> and the runtime's
    /// <c>CobolSort.KeyClass</c> — the two enumerations state the SAME ISO rule (§2023:14.9.40.4 GR5 / §2023:14.9.24.4 GR5
    /// select a key's comparator by the key's class) on the two sides of the emitted-text boundary, and this
    /// exhaustive switch is what makes a member added to one and not the other a COMPILE error here rather than a
    /// silently mis-emitted comparator.</summary>
    public static string SortKeyClass(Binding.CollatingClass cls)
    {
        string member = cls switch
        {
            Binding.CollatingClass.Alphanumeric => nameof(CobolSort.KeyClass.Alphanumeric),
            Binding.CollatingClass.National => nameof(CobolSort.KeyClass.National),
            Binding.CollatingClass.Boolean => nameof(CobolSort.KeyClass.Boolean),
            Binding.CollatingClass.Numeric => nameof(CobolSort.KeyClass.Numeric),
            _ => throw new ArgumentOutOfRangeException(nameof(cls), cls, "unmapped collating class"),
        };
        return $"{nameof(CobolSort)}.{nameof(CobolSort.KeyClass)}.{member}";
    }

    // ── Report Writer (CobolReport; ISO §2023:13.14–§2023:13.18) ──

    /// <summary>A fresh, empty line of the report at <paramref name="reportIndex"/> — <c>CobolReport.NewLine</c>.
    /// Emitted inside the declaring program's line compose, so the engine is this program's own (depth 0).</summary>
    public static string ReportNewLine(int reportIndex) =>
        $"{ReportEngine(reportIndex)}.{nameof(CobolReport.NewLine)}()";

    /// <summary>Place a printable item's image at its COLUMN (§2023:13.18.14) — <c>CobolReport.Place</c>, which tests the
    /// §2023:13.18.14.4 GR4 column overlap and GR5 page width as it places (kb/Work PB1188).</summary>
    public static string ReportPlace(int reportIndex, string lineVar, int column, string image) =>
        ReportPlace(reportIndex, lineVar, column.ToString(), image);

    /// <summary>The variable-column form of <see cref="ReportPlace(int,string,int,string)"/> — a relative (PLUS)
    /// COLUMN operand places against the line's horizontal counter (§2023:13.18.14.4 GR8).</summary>
    public static string ReportPlace(int reportIndex, string lineVar, string columnExpr, string image) =>
        $"{ReportEngine(reportIndex)}.{nameof(CobolReport.Place)}({lineVar}, {columnExpr}, {image})";

    /// <summary>Is slot <paramref name="slot"/> of report group <paramref name="groupIndex"/>'s presence snapshot
    /// present — <c>CobolReport.IsPresent</c> (§2023:13.18.41.4 GR2; kb/Work PB1272). Emitted inside the declaring
    /// program's line compose (depth 0).</summary>
    public static string ReportIsPresent(int reportIndex, int groupIndex, int slot) =>
        $"{ReportEngine(reportIndex)}.{nameof(CobolReport.IsPresent)}({groupIndex}, {slot})";

    /// <summary>The per-program-instance engine field of the report at <paramref name="reportIndex"/>
    /// (<c>ReportModel.CsIndex</c>) — the ONE spelling of that field, so the emitter and the place renderer
    /// cannot drift apart.
    /// <para><paramref name="depth"/> is the containment distance to the DECLARING program (0 = this one): a GLOBAL
    /// report (ISO §2023:13.18.27.4 GR2; kb/Work PB369) is one engine, owned by the program that declares it and reached
    /// from a contained program through the <c>__outer</c> chain.</para></summary>
    public static string ReportEngine(int reportIndex, int depth = 0) => $"{OuterChain(depth)}__RPT_{reportIndex}";

    /// <summary>Ask the engine of the report at <paramref name="reportIndex"/> whether sum counter
    /// <paramref name="counterId"/> may be moved to its printable item — false (and EC-REPORT-SUM-SIZE raised) while
    /// its size error indicator is set (ISO §2023:13.18.54.4 GR4; kb/Work PB1130). Emitted inside the declaring program's
    /// line compose, so the engine is this program's own (depth 0).</summary>
    public static string ReportSumPresentable(int reportIndex, int counterId) =>
        $"{ReportEngine(reportIndex)}.{nameof(CobolReport.SumPresentable)}({counterId})";

    /// <summary>The instance-chain prefix from a contained program's class to its <paramref name="depth"/>-th
    /// container (<c>__outer.</c> repeated; empty for 0) — the ONE spelling of the walk the generated contained
    /// classes expose (ProgramEmitter: <c>private readonly Outer __outer</c>).</summary>
    public static string OuterChain(int depth) => depth == 0 ? "" : string.Concat(Enumerable.Repeat("__outer.", depth));

    /// <summary>Read a report counter (ISO §2023:8.4.3.15.4 GR1 — "PAGE-COUNTER and LINE-COUNTER reference temporary
    /// unsigned integer data items of class and category numeric, which are maintained for each report"): the
    /// engine's <c>PageCounter</c> / <c>LineCounter</c>. THE ONE SPELLING — the numeric renderer's sending
    /// <c>BoundReportCounterRef</c> and the place renderer's receiving <c>ReportPageCounterPlace</c> both read
    /// through here, so the two directions cannot name different members (kb/Work PB429).</summary>
    public static string ReportCounterRead(int reportIndex, int depth, bool isPage) =>
        $"{ReportEngine(reportIndex, depth)}.{(isPage ? nameof(CobolReport.PageCounter) : nameof(CobolReport.LineCounter))}";

    /// <summary>Assign PAGE-COUNTER from the procedure division (ISO §2023:8.4.3.15.3 SR1; SR3 bars LINE-COUNTER and
    /// ONLY LINE-COUNTER from the receiving side) — <c>CobolReport.SetPageCounter</c>.</summary>
    public static string ReportPageCounterWrite(int reportIndex, int depth, string valueExpr) =>
        $"{ReportEngine(reportIndex, depth)}.{nameof(CobolReport.SetPageCounter)}((long)({valueExpr}));";

    /// <summary>The argument list that ADDRESSES one SUM counter for <c>CobolReport.SumImage</c> /
    /// <c>SetSumImage</c> — THE ONE SPELLING, so a read and a write of the same reference cannot select different
    /// counters. With no <paramref name="subscripts"/> it is the counter's id (GR1's identity: an entry occurrence,
    /// kb/Work PB882). With subscripts it is a REPEATING entry's family (kb/Work PB1271): the first id of the family's
    /// block, the extent of each OCCURS level (outermost first) and the one-based subscript values, which the engine
    /// turns into the occurrence's id with §2023:8.4.2.3.4 GR2's EC-BOUND-SUBSCRIPT test. The two lists are collection
    /// expressions over <c>ReadOnlySpan</c> parameters, so the access allocates nothing.</summary>
    public static string ReportSumAddress(int counterId, IReadOnlyList<int> extents, IReadOnlyList<string> subscripts) =>
        subscripts.Count == 0
            ? counterId.ToString()
            : $"{counterId}, [{string.Join(", ", extents.Select(e => e.ToString()))}], "
              + $"[{string.Join(", ", subscripts)}]";

    /// <summary>Read a SUM counter's content as its character image under its GR1 profile <paramref name="profile"/>
    /// (ISO §2023:13.18.54.4 GR1/GR4) — <c>CobolReport.SumImage</c>. <paramref name="counterAddress"/> is
    /// <see cref="ReportSumAddress"/>'s. The counter's register is an image-carried numeric item
    /// (<c>DataItem.StoreAsImage</c>; kb/Work PB2553), so every consumer reads it as it reads any such item.</summary>
    public static string ReportSumImage(int reportIndex, int depth, string counterAddress, string profile) =>
        $"{ReportEngine(reportIndex, depth)}.{nameof(CobolReport.SumImage)}({counterAddress}, {profile})";

    /// <summary>A report writer OCCURS … DEPENDING repetition count (ISO §2023:13.18.38.4 GR13) —
    /// <c>CobolReport.DependingCount</c> over data-name-1's integer value, evaluated once.</summary>
    public static string ReportDependingCount(string valueExpr, int minOccurs, int maxOccurs) =>
        $"{nameof(CobolReport)}.{nameof(CobolReport.DependingCount)}({valueExpr}, {minOccurs}, {maxOccurs})";

    /// <summary>The prior-control key of a floating-point CONTROL item (ISO §2023:13.18.16.4 GR3; kb/Work PB1234) —
    /// <c>CobolReport.FloatControlKey</c>, the item's exact bit pattern, over its OWN carrier value
    /// (<paramref name="carrier"/> is a <c>float</c> or a <c>double</c> expression; the overload follows it).</summary>
    public static string ReportFloatControlKey(string carrier) =>
        $"{nameof(CobolReport)}.{nameof(CobolReport.FloatControlKey)}({carrier})";

    /// <summary>The value a floating-point CONTROL item's key holds, on the item's own carrier —
    /// <c>CobolReport.FloatControlSingle</c> / <c>FloatControlDouble</c> (the GR4 a) restore half).</summary>
    public static string ReportFloatControlValue(string key, bool single) =>
        $"{nameof(CobolReport)}.{(single ? nameof(CobolReport.FloatControlSingle) : nameof(CobolReport.FloatControlDouble))}({key})";

    /// <summary>The break test of a floating-point CONTROL item — <c>CobolReport.FloatControlEqual</c> as a method
    /// group for the engine's equality delegate.</summary>
    public static string ReportFloatControlEqual => $"{nameof(CobolReport)}.{nameof(CobolReport.FloatControlEqual)}";

    /// <summary>The break test of an image-carried NUMERIC CONTROL item — <c>CobolReport.NumericControlEqual</c> over the
    /// two saved character images and the item's profile (§1985:XIII.3.7.4 GR3 a; kb/Work PB5782).</summary>
    public static string ReportNumericControlEqual(string a, string b, string profile) =>
        $"{nameof(CobolReport)}.{nameof(CobolReport.NumericControlEqual)}({a}, {b}, {profile})";

    /// <summary>A report VARYING FROM/BY value landed as the Int128 integer ISO §2023:13.18.64.4 GR1 makes the counter,
    /// raising EC-REPORT-VARYING for a noninteger value (GR5) — <c>CobolReport.VaryingInteger</c>. The argument
    /// list is the value's own lane: <c>(unscaled, scale, detail)</c> for fixed point, <c>(value, detail)</c> for
    /// a float or a standard-decimal intermediate (kb/Work PB1305).</summary>
    public static string ReportVaryingInteger(string args) =>
        $"{nameof(CobolReport)}.{nameof(CobolReport.VaryingInteger)}({args})";

    /// <summary>Alter a SUM counter's content from the procedure division (ISO §2023:13.18.54.4 GR12) —
    /// <c>CobolReport.SetSumImage</c>: the character image the writing statement stored through the counter's GR1
    /// profile <paramref name="profile"/>, kept as stored (kb/Work PB2553). <paramref name="counterAddress"/> is
    /// <see cref="ReportSumAddress"/>'s.</summary>
    public static string ReportSumStoreImage(int reportIndex, int depth, string counterAddress, string image, string profile) =>
        $"{ReportEngine(reportIndex, depth)}.{nameof(CobolReport.SetSumImage)}({counterAddress}, {image}, {profile});";

    /// <summary>Decode a DISPLAY image back into a native numeric leaf, preserving unset positions from the
    /// current value — <c>CobolNum.StoreDisplay</c>.</summary>
    public static string NumStoreDisplay(string image, string profile, string current) =>
        $"{nameof(CobolNum)}.{nameof(CobolNum.StoreDisplay)}({image}, {profile}, {current})";

    /// <summary>Decode a spliced RECORD IMAGE back into a numeric leaf — <c>CobolNum.StoreImage</c>, the write
    /// half of <see cref="NumFormatImage"/> (the <paramref name="current"/> dummy selects the storage form's
    /// conversion, exactly as <see cref="NumStoreDisplay"/> does).</summary>
    public static string NumStoreImage(string image, string profile, string current) =>
        $"{nameof(CobolNum)}.{nameof(CobolNum.StoreImage)}({image}, {profile}, {current})";

    // ── Inter-program ABI (CobolArgAdapt / CobolPassMode; interprogram design D1/D2) — Step 9-final sweep ──

    /// <summary>A LINKAGE formal's numeric carrier adoption — <c>CobolArgAdapt.Num&lt;T&gt;</c> over the
    /// formal's OWN carrier type (kb/Work R12 — the cell type is the field type, so a wide or unsigned formal's
    /// carrier-typed reads compile and carry the full container range).</summary>
    public static string ArgAdaptNum(string args, int position, string profile, string scale, string carrier = "long") =>
        $"{nameof(CobolArgAdapt)}.{nameof(CobolArgAdapt.Num)}<{carrier}>({args}, {position}, {profile}, {scale})";

    /// <summary>A LINKAGE formal's text carrier adoption — <c>CobolArgAdapt.Text</c>. <paramref name="groupAtoms"/>
    /// is a GROUP formal's §2023:8.5.1.12 atoms expression (kb/Work PB965, PB2280), null for any other formal;
    /// <paramref name="unbound"/> is the factory of the formal's unbound value, which an OMITTED argument's carrier
    /// reads (kb/Work PB992, PB2671).</summary>
    public static string ArgAdaptText(string args, int position, string width, string? groupAtoms, string unbound) =>
        $"{nameof(CobolArgAdapt)}.{nameof(CobolArgAdapt.Text)}({args}, {position}, {width}, {groupAtoms ?? "null"}, {unbound})";

    /// <summary>A DYNAMIC LENGTH formal's text carrier adoption — <c>CobolArgAdapt.DynText</c> (ISO §2023:13.18.19;
    /// §2023:14.2.3 GR9's second-regime dynamic-length record — kb/Work PB165).</summary>
    public static string ArgAdaptDynText(string args, int position, string limit) =>
        $"{nameof(CobolArgAdapt)}.{nameof(CobolArgAdapt.DynText)}({args}, {position}, {limit})";

    // ── The VARIABLE-LENGTH GROUP boundary carrier (ISO §2023:8.5.1.12; kb/Work PB204). A third crossing form
    //    beside the native cell and the character image, because a variable-length group has neither a fixed
    //    record window nor an invertible flat image — see CobolVarGroup.

    /// <summary>The C# type of the variable-length-group boundary carrier.</summary>
    public static string VarGroupType => nameof(CobolVarGroup);

    /// <summary>A variable-length record type's contiguous-image layout — <c>CobolContiguousLayout.Of(…)</c> over its
    /// component list, the ONE builder a cell-backed group's layout calls too (kb/Work PB2746) and the ONE object that both
    /// decomposes a record read back (determination D-FRA; kb/Work PB981) and locates a key a variable-length member
    /// precedes (D-KWV; kb/Work PB1025). Emitted once per record type as the static field
    /// <see cref="ContiguousLayoutField"/>.</summary>
    public static string ContiguousLayoutOfComponents(int runWidth, IEnumerable<int> fixedAt, IEnumerable<int> maxSize,
        IEnumerable<int> layoutCodes, IEnumerable<int> tableWidth, OdoTail odo) =>
        $"{nameof(CobolContiguousLayout)}.{nameof(CobolContiguousLayout.Of)}({runWidth}, {IntSpan(fixedAt)}, {IntSpan(maxSize)}, "
        + $"{IntSpan(layoutCodes)}, {IntSpan(tableWidth)}, {OdoTailOf(odo)})";

    /// <summary>The content a dynamic-length component receives from component <paramref name="ordinal"/> of the carrier
    /// <paramref name="carrier"/> — <c>CobolVarGroup.ReceivedDyn</c> (§2023:8.5.1.10.4; the whole content for a formal's
    /// copy-in, kb/Work PB1937; <paramref name="national"/> decodes the UTF-16BE image first, kb/Work PB3441).</summary>
    public static string VarGroupReceivedDyn(string carrier, int ordinal, int maxSize, string storageExpr, bool national) =>
        $"{carrier}.{nameof(CobolVarGroup.ReceivedDyn)}({ordinal}, {maxSize}, {storageExpr}{(national ? ", national: true" : "")})";

    /// <summary>Store component <paramref name="ordinal"/> of <paramref name="carrier"/> into the dynamic-capacity table
    /// <paramref name="tableExpr"/> — <c>CobolVarGroup.StoreTableComponent</c> (§2023:14.6.9.2 recreation when carried,
    /// §2023:14.6.9.4 space fill when not; kb/Work PB393, PB2746).</summary>
    public static string VarGroupStoreTableComponent(string carrier, int ordinal, string tableExpr, int elementWidth, int unit,
                                                     string storeLambda) =>
        $"{carrier}.{nameof(CobolVarGroup.StoreTableComponent)}({ordinal}, {tableExpr}, {elementWidth}, {unit}, {storeLambda})";

    /// <summary>Store the NESTED component <paramref name="ordinal"/> of <paramref name="carrier"/> into the table of
    /// variable-length group elements <paramref name="tableExpr"/> — <c>CobolVarGroup.StoreGroupTableComponent</c> (kb/Work
    /// PB2496, PB2746).</summary>
    public static string VarGroupStoreGroupTableComponent(string carrier, int ordinal, string tableExpr, string storeLambda) =>
        $"{carrier}.{nameof(CobolVarGroup.StoreGroupTableComponent)}({ordinal}, {tableExpr}, {storeLambda})";

    /// <summary>The carrier of a fixed-OCCURS table of variable-length group elements: every occurrence's
    /// <c>AsVarImage()</c> concatenated, fixed runs and components in occurrence order (<c>CobolVarGroup.Concat</c>).</summary>
    public static string VarGroupConcat(string carriersExpr) =>
        $"{nameof(CobolVarGroup)}.{nameof(CobolVarGroup.Concat)}({carriersExpr})";

    /// <summary>The carrier of the first <paramref name="countExpr"/> occurrences of an OCCURS DEPENDING table of
    /// variable-length group elements (<c>CobolTable.ConcatVarImages</c>, kb/Work PB244): every occurrence's
    /// <paramref name="carrierLambda"/> (its <c>AsVarImage</c>) concatenated, fixed runs and components in
    /// occurrence order — <see cref="VarGroupConcat"/> at the count a statement's operand names.</summary>
    public static string TableConcatVarImages(string tableExpr, string countExpr, string carrierLambda) =>
        $"{nameof(CobolTable)}.{nameof(CobolTable.ConcatVarImages)}({tableExpr}, {countExpr}, {carrierLambda})";

    /// <summary>The current-extent image of an OCCURS DEPENDING table whose elements are variable-length groups
    /// (<c>CobolTable.ConcatImages</c>, kb/Work PB244): the first <paramref name="countExpr"/> occurrences of
    /// <paramref name="tableExpr"/>, each rendered by the element lambda <paramref name="imageLambda"/>.</summary>
    public static string TableConcatImages(string tableExpr, string countExpr, string imageLambda) =>
        $"{nameof(CobolTable)}.{nameof(CobolTable.ConcatImages)}({tableExpr}, {countExpr}, {imageLambda})";

    /// <summary>A dynamic-length ELEMENTARY RECORD's image framed by its DYNAMIC LENGTH STRUCTURE — ISO §2023:12.3.7.4 GR18
    /// length field, data, GR19 delimiter (<c>CobolDynStructure.FrameWith</c>; kb/Work PB1094). A group record frames
    /// each member through its layout (<c>RecordExtents.MediumImage</c>) instead.</summary>
    public static string DynStructureFrame(int code, string contentExpr) =>
        $"{nameof(CobolDynStructure)}.{nameof(CobolDynStructure.FrameWith)}({code}, {contentExpr})";

    /// <summary>The inverse of <see cref="DynStructureFrame"/> — the data of the READ record
    /// (<c>CobolDynStructure.UnframeWith</c>).</summary>
    public static string DynStructureUnframe(int code, string recordExpr) =>
        $"{nameof(CobolDynStructure)}.{nameof(CobolDynStructure.UnframeWith)}({code}, {recordExpr})";

    /// <summary>The static field of a variable-length group's record struct that holds its
    /// <see cref="ContiguousLayoutOfComponents"/> layout.</summary>
    public const string ContiguousLayoutField = "__contiguous";

    /// <summary>The instance property that exposes <see cref="ContiguousLayoutField"/> through a record VALUE, so a
    /// key registration can name it from the record's place without knowing the struct's type name.</summary>
    public const string ContiguousLayoutProperty = "__Contiguous";

    /// <summary><paramref name="record"/>'s layout, read through its place — a SORT/MERGE key or an indexed key a
    /// variable-length member precedes (kb/Work PB1025).</summary>
    public static string ContiguousLayoutOf(string record) => $"{record}.{ContiguousLayoutProperty}";

    /// <summary>A carrier's <c>Elements</c> as a list of one entry per component (null for a plain one) — what a group
    /// splices in for a nested variable-length group's carrier (kb/Work PB2496): <c>CobolVarGroup.ElementList</c>.</summary>
    public static string VarGroupElementList(string carrier) => $"{carrier}.{nameof(CobolVarGroup.ElementList)}";

    /// <summary>A carrier's <c>Created</c> as one entry per component — what an enclosing group splices beside
    /// <see cref="VarGroupElementList"/> when it flattens a nested carrier into its own (kb/Work PB2690).</summary>
    public static string VarGroupCreatedList(string carrier) => $"{carrier}.{nameof(CobolVarGroup.CreatedList)}";

    /// <summary>The empty carrier value (an unbound formal's seed).</summary>
    public static string VarGroupEmpty => $"{nameof(CobolVarGroup)}.{nameof(CobolVarGroup.Empty)}";

    /// <summary>A variable-length group's FIXED RUN from its window image — <c>CobolVarGroup.RunOf</c>, the one fixed-run
    /// rule (ISO §2023:8.5.1.12.3); <paramref name="dynTable"/> is each component's table element width, 0 for a dynamic-length
    /// item.</summary>
    public static string VarGroupRunOf(string window, IEnumerable<int> dynFixedAt, IEnumerable<int> dynTable) =>
        $"{nameof(CobolVarGroup)}.{nameof(CobolVarGroup.RunOf)}({window}, {IntSpan(dynFixedAt)}, {IntSpan(dynTable)})";

    /// <summary>The inverse of <see cref="VarGroupRunOf"/> — <c>CobolVarGroup.WindowOf</c>: a fixed run laid back around
    /// the tables' reservations of <paramref name="window"/>.</summary>
    public static string VarGroupWindowOf(string run, string window, IEnumerable<int> dynFixedAt, IEnumerable<int> dynTable) =>
        $"{nameof(CobolVarGroup)}.{nameof(CobolVarGroup.WindowOf)}({run}, {window}, {IntSpan(dynFixedAt)}, {IntSpan(dynTable)})";

    /// <summary>A carried dynamic-capacity table's occurrence images — <c>CobolVarGroup.Occurrences</c>.</summary>
    public static string VarGroupOccurrences(string content, int elementWidth) =>
        $"{nameof(CobolVarGroup)}.{nameof(CobolVarGroup.Occurrences)}({content}, {elementWidth})";

    /// <summary>Component <paramref name="ordinal"/>'s content in a carrier — <c>CobolVarGroup.Dyn</c>.</summary>
    public static string VarGroupDyn(string carrier, string ordinal) => $"{carrier}.{nameof(CobolVarGroup.Dyn)}({ordinal})";

    /// <summary>Component <paramref name="ordinal"/>'s occurrence carriers — <c>CobolVarGroup.ElementCarriersAt</c>.</summary>
    public static string VarGroupElementCarriersAt(string carrier, string ordinal) =>
        $"{carrier}.{nameof(CobolVarGroup.ElementCarriersAt)}({ordinal})";

    /// <summary>A carrier's fixed run — <c>CobolVarGroup.Fixed</c>.</summary>
    public static string VarGroupFixed(string carrier) => $"{carrier}.{nameof(CobolVarGroup.Fixed)}";

    /// <summary>A FIXED-length group's record image as a §2023:8.5.1.12 carrier in its OWN shape — no components, the whole
    /// image its fixed run (kb/Work PB2496); a statement pairs it with a variable-length group by the two shapes
    /// (<see cref="VarGroupReshape"/>, <see cref="VarGroupCompare"/>).</summary>
    public static string VarGroupOfImage(string image) => $"new {nameof(CobolVarGroup)}({image}, [])";

    /// <summary>A FIXED-length group's record image <paramref name="image"/> (of shape <paramref name="imageShape"/>) as the
    /// carrier of the variable-length group shape <paramref name="to"/> (ISO §2023:8.5.1.12.3 sentence 3 / §2023:14.6.9.1 — its
    /// table is treated as a dynamic-capacity table of its fixed or DEPENDING count) — <c>CobolVarGroup.FromImage</c>
    /// (kb/Work PB393, PB2690).</summary>
    public static string VarGroupFromImage(string image, string imageShape, string to) =>
        $"{nameof(CobolVarGroup)}.{nameof(CobolVarGroup.FromImage)}({image}, {imageShape}, {to})";

    /// <summary>The ISO §2023:8.8.4.2.17 comparison of two compatible groups' carriers, each in its own shape —
    /// <c>CobolVarGroup.Compare</c>, &lt;0 / 0 / &gt;0; <paramref name="collateArg"/> is the <c>, __COLLATE</c> suffix or
    /// empty (kb/Work PB1467, PB2496).</summary>
    public static string VarGroupCompare(string left, string leftShape, string right, string rightShape,
                                         string collateArg) =>
        $"{nameof(CobolVarGroup)}.{nameof(CobolVarGroup.Compare)}({left}, {leftShape}, {right}, {rightShape}{collateArg})";

    /// <summary>The inverse of <see cref="VarGroupFromImage"/> — a variable-length carrier (of shape <paramref name="from"/>)
    /// as the record image of <paramref name="totalWidth"/> characters of the fixed group of shape
    /// <paramref name="imageShape"/>: <c>CobolVarGroup.ToImage</c>.</summary>
    public static string VarGroupToImage(string carrier, string from, string imageShape, int totalWidth) =>
        $"{nameof(CobolVarGroup)}.{nameof(CobolVarGroup.ToImage)}({carrier}, {from}, {imageShape}, {totalWidth})";

    /// <summary>A fixed-length formal's store back over a variable-length argument's storage (§2023:14.2.3 GR8;
    /// kb/Work PB965) — <c>CobolVarGroup.OverlayImage</c>; <paramref name="received"/> is the receiving references the
    /// activated element made through the formal (kb/Work PB2690).</summary>
    public static string VarGroupOverlayImage(string current, string currentShape, string image, string imageShape,
        string received) =>
        $"{nameof(CobolVarGroup)}.{nameof(CobolVarGroup.OverlayImage)}({current}, {currentShape}, {image}, {imageShape}, {received})";

    /// <summary>A variable-length formal's carrier stored back over a fixed-length argument's record image (§2023:14.2.3 GR8;
    /// kb/Work PB2690) — <c>CobolVarGroup.OverlaidImage</c>.</summary>
    public static string VarGroupOverlaidImage(string currentImage, string imageShape, string view, string viewShape) =>
        $"{nameof(CobolVarGroup)}.{nameof(CobolVarGroup.OverlaidImage)}({currentImage}, {imageShape}, {view}, {viewShape})";

    /// <summary>A variable-length group's carrier rebuilt in the shape of another, compatible one (ISO §2023:8.5.1.12;
    /// kb/Work PB480) — <c>CobolVarGroup.Reshape</c>.</summary>
    public static string VarGroupReshape(string carrier, string from, string to) =>
        $"{nameof(CobolVarGroup)}.{nameof(CobolVarGroup.Reshape)}({carrier}, {from}, {to})";

    /// <summary>A variable-length view's store back over the variable-length storage it views (ISO §2023:14.2.3 GR8;
    /// kb/Work PB480) — <c>CobolVarGroup.Overlay</c>; <paramref name="received"/> is <see cref="VarGroupOverlayImage"/>'s.</summary>
    public static string VarGroupOverlay(string current, string view, string currentShape, string viewShape, string received) =>
        $"{nameof(CobolVarGroup)}.{nameof(CobolVarGroup.Overlay)}({current}, {view}, {currentShape}, {viewShape}, {received})";

    /// <summary>A DETACHED variable-length carrier cell (BY CONTENT / BY VALUE, §2023:14.2.3 GR9/GR10).</summary>
    public static string VarGroupCell(string value) => $"ManagedPointer<{VarGroupType}>.Cell({value})";

    /// <summary>An ALIASING variable-length carrier over the caller's storage (BY REFERENCE, §2023:14.2.3 GR8).</summary>
    public static string VarGroupOverField(string get, string set) =>
        $"ManagedPointer<{VarGroupType}>.OverField(() => {get}, __v => {{ {set} }})";

    /// <summary>A LINKAGE formal's variable-length carrier adoption — <c>CobolArgAdapt.VarGroup</c>.</summary>
    public static string ArgAdaptVarGroup(string args, int position, string formalAtoms) =>
        $"{nameof(CobolArgAdapt)}.{nameof(CobolArgAdapt.VarGroup)}({args}, {position}, {formalAtoms})";

    /// <summary>The BY VALUE / BY CONTENT twin — <c>CobolArgAdapt.VarGroupValue</c> (§2023:14.2.3 GR9/GR10).</summary>
    public static string ArgAdaptVarGroupValue(string args, int position, string formalAtoms) =>
        $"{nameof(CobolArgAdapt)}.{nameof(CobolArgAdapt.VarGroupValue)}({args}, {position}, {formalAtoms})";

    // ── The MANAGED-SLOT boundary carrier (class pointer / class object-reference; kb/Work PB663). The FOURTH
    //    crossing form: its value is a managed reference with no byte image, so neither the native numeric cell
    //    nor the character image can carry it — see CobolArgAdapt.Slot.

    /// <summary>A LINKAGE formal of class pointer or object-reference adopting the caller's carrier —
    /// <c>CobolArgAdapt.Slot&lt;T&gt;</c> over the formal's OWN <c>PicInfo.ClrType</c> (ISO §2023:14.2.3 GR8's
    /// "same storage area"; §2023:14.8.2.3.2 forces the same category/class on both sides, so T matches).</summary>
    public static string ArgAdaptSlot(string args, int position, string carrier) =>
        $"{nameof(CobolArgAdapt)}.{nameof(CobolArgAdapt.Slot)}<{carrier}>({args}, {position})";

    /// <summary>The BY VALUE / BY CONTENT twin — <c>CobolArgAdapt.SlotValue&lt;T&gt;</c> (ISO §2023:14.2.3 GR10's
    /// detached record, filled by "a SET statement" when the formal is of class object or pointer).</summary>
    public static string ArgAdaptSlotValue(string args, int position, string carrier) =>
        $"{nameof(CobolArgAdapt)}.{nameof(CobolArgAdapt.SlotValue)}<{carrier}>({args}, {position})";

    /// <summary>A BY VALUE numeric formal's DETACHED value-copy cell (ISO §2023:14.2.3 GR10 — stores never reach
    /// the caller) — <c>CobolArgAdapt.NumValue&lt;T&gt;</c> over the formal's carrier (see
    /// <see cref="ArgAdaptNum"/>).</summary>
    public static string ArgAdaptNumValue(string args, int position, string profile, string scale, string carrier = "long") =>
        $"{nameof(CobolArgAdapt)}.{nameof(CobolArgAdapt.NumValue)}<{carrier}>({args}, {position}, {profile}, {scale})";

    /// <summary>A BY VALUE image-carried formal's DETACHED value-copy cell (§2023:14.2.3 GR10, image form) —
    /// <c>CobolArgAdapt.TextValue</c>. <paramref name="profile"/> / <paramref name="scale"/> are the FORMAL's
    /// description (the record GR10's COMPUTE fills — kb/Work PB873), <c>"null"</c> / <c>"0"</c> for a formal
    /// with no numeric description; <paramref name="unbound"/> is the factory of the formal's unbound value, which an
    /// OMITTED argument's carrier reads (kb/Work PB2671).</summary>
    public static string ArgAdaptTextValue(string args, int position, string width, string profile, string scale,
        string? groupAtoms, string unbound) =>
        $"{nameof(CobolArgAdapt)}.{nameof(CobolArgAdapt.TextValue)}({args}, {position}, {width}, {profile}, {scale}, {groupAtoms ?? "null"}, {unbound})";

    /// <summary>The §2023:8.5.1.12 atoms argument of a TABLE-LESS group formal — the empty array, which the adapter
    /// reads as <c>GroupCompatibility.FixedRun(width)</c> (kb/Work PB965, PB2280); allocation-free at every activation.</summary>
    public const string NoTableGroupAtoms = "global::System.Array.Empty<GroupAtom>()";

    /// <summary>The ACTIVATING element's §2023:14.2.3 GR9/GR10 argument crossing — <c>CobolArgAdapt.LandForFormal</c>
    /// wrapped around a built <c>CobolArg</c> (kb/Work PB640). <paramref name="carrier"/> is the FORMAL's
    /// <c>PicInfo.ClrType</c> and <paramref name="profile"/> / <paramref name="scale"/> come from the same
    /// <c>PicInfo</c>, so the landing's rescale target and its capacity discipline cannot disagree;
    /// <paramref name="checking"/> is this statement's <c>&gt;&gt;TURN EC-SIZE</c> state, which selects the
    /// raising kernel exactly as the arithmetic store's <c>checkedLanding</c> does.</summary>
    public static string ArgLandForFormal(string arg, string profile, string scale, string carrier, bool checking) =>
        $"{nameof(CobolArgAdapt)}.{nameof(CobolArgAdapt.LandForFormal)}<{carrier}>({arg}, {profile}, {scale}, "
        + $"checking: {(checking ? "true" : "false")})";

    /// <summary>The argument-present probe (OMITTED handling, §2023:14.2.3) — <c>CobolArgAdapt.Present</c>.</summary>
    public static string ArgAdaptPresent(string args, int position) =>
        $"{nameof(CobolArgAdapt)}.{nameof(CobolArgAdapt.Present)}({args}, {position})";

    /// <summary>The storage of an AREA formal (§2023:14.2.3 GR8; kb/Work PB2087) — <c>CobolArgAdapt.Area</c>: the argument's
    /// own cell area when it can hold <paramref name="areaWidth"/> positions BY REFERENCE, else a fresh cell.</summary>
    public static string ArgAdaptArea(string args, int position, int areaWidth, bool byValueFormal, string formalShape, string fresh) =>
        $"{nameof(CobolArgAdapt)}.{nameof(CobolArgAdapt.Area)}({args}, {position}, {areaWidth}, {(byValueFormal ? "true" : "false")}, {formalShape}, {fresh})";

    /// <summary>The storage of a METHOD's area formal (§2023:14.2.3 GR8; kb/Work PB2087) — <c>CobolArgAdapt.Area</c>'s one
    /// decision over the method ABI's area parameter and presence: the argument's own area when it can hold
    /// <paramref name="areaWidth"/> positions and the formal can be laid over it, else a fresh cell.
    /// <paramref name="formalShape"/> is a variable-length formal's atoms ("null" for every other formal) and
    /// <paramref name="fresh"/> the factory of the category-default cell every area formal takes when it is not laid
    /// over its argument (kb/Work PB2094, PB2671; <c>DataEmitter.AreaFormalShape</c>).</summary>
    public static string ArgAdaptAreaOf(string sharedArea, string present, int areaWidth, string formalShape, string fresh) =>
        $"{nameof(CobolArgAdapt)}.{nameof(CobolArgAdapt.Area)}({sharedArea}, {present}, {areaWidth}, {formalShape}, {fresh})";

    /// <summary>The storage of an AREA formal at the main-program entry (ISO §2023:13.7.4 GR3/GR5; kb/Work PB2671) —
    /// <c>CobolArgAdapt.Unbound</c>: <paramref name="carrier"/> unchanged when an earlier Call set it, else a fresh area
    /// from <paramref name="fresh"/>, the formal's category-default cell.</summary>
    public static string ArgAdaptUnboundArea(string carrier, int areaWidth, string formalShape, string fresh) =>
        $"{nameof(CobolArgAdapt)}.{nameof(CobolArgAdapt.Unbound)}({carrier}, {areaWidth}, {formalShape}, {fresh})";

    /// <summary>The storage area a carrier-resident BY REFERENCE formal occupies (§2023:14.2.3 GR8; kb/Work PB2089) —
    /// <c>CobolArgAdapt.ArgumentArea</c>: its argument's <c>CobolArg.Area</c>, or null.</summary>
    public static string ArgAdaptArgumentArea(string args, int position) =>
        $"{nameof(CobolArgAdapt)}.{nameof(CobolArgAdapt.ArgumentArea)}({args}, {position})";

    /// <summary>Is an area formal's storage its argument's own (kb/Work PB2087)? — <c>CobolArgAdapt.Aliased</c>.</summary>
    public static string ArgAdaptAliased(string args, int position, string area) =>
        $"{nameof(CobolArgAdapt)}.{nameof(CobolArgAdapt.Aliased)}({args}, {position}, {area})";

    /// <summary>The storage area of a cell-backed argument (kb/Work PB2087): a data pointer at <paramref name="offset"/>
    /// characters into <paramref name="cell"/> — the <c>CobolArg.Area</c> an area formal is laid over. A variable-length
    /// group's area also states the component ordinal it begins at and its §2023:8.5.1.12 atoms (<paramref name="dynBase"/>,
    /// <paramref name="shape"/>; kb/Work PB2094), so a formal of the same storage numbers its components from there. A
    /// reference-modified slice whose length is a run-time value states that evaluated length as <paramref name="extent"/>
    /// (<c>CellPointer.Extent</c>; kb/Work PB2077), so a formal is laid over it only when it fits within the slice.</summary>
    public static string ArgArea(string cell, string offset, string? dynBase = null, string? shape = null, string? extent = null) =>
        (dynBase, extent) switch
        {
            (null, null) => $"new {nameof(CellPointer)}({cell}, {offset})",
            (null, { } e) => $"new {nameof(CellPointer)}({cell}, {offset}) {{ {nameof(CellPointer.Extent)} = {e} }}",
            ({ } d, null) => $"new {nameof(CellPointer)}({cell}, {offset}) {{ {nameof(CellPointer.DynBase)} = (int)({d}), {nameof(CellPointer.Shape)} = {shape} }}",
            // A variable-length group cannot be reference-modified (§2023:8.4.3.3.3 SR1), so no area states both.
            _ => throw new InvalidOperationException("an area states a component base or a slice extent, never both"),
        };

    /// <summary>A text carrier that READS <paramref name="read"/> each time it is asked and stores nowhere — the BY CONTENT
    /// carrier of a group whose record crosses as its detached area (kb/Work PB3139): only a formal that cannot be laid
    /// over that record reads it, and §2023:14.2.3 GR9's record never stores back into the argument.</summary>
    public static string ReadOnlyTextView(string read) =>
        $"ManagedPointer<string>.OverField(() => {read}, static _ => {{ }})";

    /// <summary>The BY CONTENT record of a group whose values ride managed slots (§2023:14.2.3 GR9; kb/Work PB1940) —
    /// <c>CobolArgAdapt.ContentRecord</c>: a detached copy of <paramref name="width"/> positions of <paramref name="area"/>
    /// and of its <paramref name="components"/> variable-length components (kb/Work PB3139).</summary>
    public static string ArgAdaptContentRecord(string area, int width, int components) =>
        $"{nameof(CobolArgAdapt)}.{nameof(CobolArgAdapt.ContentRecord)}({area}, {width}, {components})";

    /// <summary>The RETURNING delivery of a group whose values ride managed slots (§2023:14.6.5; kb/Work PB1940) —
    /// <c>CobolArgAdapt.StoreReturnArea</c>: the returning item's area <paramref name="source"/> — its positions and its
    /// <paramref name="components"/> variable-length components (kb/Work PB3139) — into the receiver's.</summary>
    public static string ArgAdaptStoreReturnArea(string ret, string source, int width, int components) =>
        $"{nameof(CobolArgAdapt)}.{nameof(CobolArgAdapt.StoreReturnArea)}({ret}, {source}, {width}, {components})";

    /// <summary>RETURNING delivery into the caller's item (§2023:14.6.5) — <c>CobolArgAdapt.StoreReturn</c>.
    /// <paramref name="description"/> is the SENDING item's description when it has one — its
    /// <c>NumProfile</c> field, or a variable-length group's atoms array (kb/Work PB962/PB965, PB2280).</summary>
    public static string ArgAdaptStoreReturn(string ret, string value, string? description = null) =>
        $"{nameof(CobolArgAdapt)}.{nameof(CobolArgAdapt.StoreReturn)}({ret}, {value}{(description is null ? "" : $", {description}")})";

    /// <summary>The initial image of an ANY LENGTH RETURNING item (§2023:13.18.2.4 GR1b) — <c>CobolArgAdapt.ReturningSeed</c>:
    /// The initial character is <see cref="AnyLengthFill"/>; the PICTURE length is used when the activation has no
    /// receiver (kb/Work PB1167).</summary>
    public static string ArgAdaptReturningSeed(string ret, PicInfo pic) =>
        $"{nameof(CobolArgAdapt)}.{nameof(CobolArgAdapt.ReturningSeed)}({ret}, {AnyLengthFill(pic)}, {pic.Length})";

    /// <summary>The C# char literal of an ANY LENGTH item's initial character — a clear bit for a boolean item, a
    /// space otherwise (the alphanumeric and national initial state). ONE spelling for the program ABI's
    /// <see cref="ArgAdaptReturningSeed"/> and the method ABI's <c>__retLen</c> seed (kb/Work PB1167).</summary>
    public static string AnyLengthFill(PicInfo pic) => pic.Category is PicCategory.Boolean ? "'0'" : "' '";

    /// <summary>A fixed-length group returning item with a table — <c>CobolArgAdapt.StoreReturnGroup</c>: its
    /// image plus its §2023:8.5.1.12 atoms (kb/Work PB965, PB2280).</summary>
    public static string ArgAdaptStoreReturnGroup(string ret, string image, string atoms) =>
        $"{nameof(CobolArgAdapt)}.{nameof(CobolArgAdapt.StoreReturnGroup)}({ret}, {image}, {atoms})";

    /// <summary>The emitted-text reference to a <see cref="CobolPassMode"/> value — <c>nameof</c>-anchored like
    /// <see cref="RoundingText"/>, so a member rename breaks HERE, never the generated text.</summary>
    public static string PassModeText(CobolPassMode mode) => $"{nameof(CobolPassMode)}.{mode}";

    /// <summary><c>CobolArg.Unstated</c> — a boundary item with no fixed character length (kb/Work PB1040): the ONE
    /// spelling the emitters compare a <c>CallEmitter.BoundaryLength</c> against.</summary>
    public const int UnstatedBoundaryLength = CobolArg.Unstated;

    /// <summary>A registered formal that states nothing (<see cref="BoundaryItem"/>): neither compared nor landed, and present
    /// only so the registered array stays positional.</summary>
    public const string UnstatedBoundaryItem = "new " + nameof(BoundaryItem) + "(null)";

    /// <summary>The registered CARRIER of a numeric formal (<see cref="WiseOwl.Cobol.Runtime.CarrierLanding{T}"/>; kb/Work PB2549):
    /// <paramref name="clrType"/> is the formal's <c>PicInfo.ClrType</c>, the type argument <see cref="ArgLandForFormal"/>
    /// lands with.</summary>
    public static string CarrierLanding(string clrType) =>
        $"{nameof(WiseOwl.Cobol.Runtime.CarrierLanding)}<{clrType}>.{nameof(WiseOwl.Cobol.Runtime.CarrierLanding<long>.Instance)}";

    /// <summary>The registered RECORD BUILDER of a non-numeric elementary formal (<see cref="WiseOwl.Cobol.Runtime.MoveLanding"/>;
    /// kb/Work PB2587): a static lambda over the sending operand <paramref name="parameter"/> whose body
    /// <paramref name="record"/> is the receiving half of §2023:14.2.3 GR9's MOVE (<c>MoveEmitter.MovedRecord</c>).</summary>
    public static string MoveLandingNew(string parameter, string record) =>
        $"new {nameof(MoveLanding)}(static {parameter} => {record})";

    /// <summary>A <see cref="MoveSending"/> member of the sending operand <paramref name="sending"/> (kb/Work PB2587) — the one
    /// spelling of the record builder's reads.</summary>
    public static string MoveSendingCharacters(string sending) => $"{sending}.{nameof(MoveSending.Characters)}";

    /// <inheritdoc cref="MoveSendingCharacters"/>
    public static string MoveSendingGroup(string sending) => $"{sending}.{nameof(MoveSending.Group)}";

    /// <inheritdoc cref="MoveSendingCharacters"/>
    public static string MoveSendingFill(string sending) => $"{sending}.{nameof(MoveSending.Fill)}";

    /// <inheritdoc cref="MoveSendingCharacters"/>
    public static string MoveSendingNumeric(string sending) => $"{sending}.{nameof(MoveSending.Numeric)}";

    /// <summary>The sending value aligned at <paramref name="scale"/> — <see cref="MoveSending.AtScale"/>.</summary>
    public static string MoveSendingAtScale(string sending, int scale) => $"{sending}.{nameof(MoveSending.AtScale)}({scale})";

    /// <summary>The sending value's exact decimal, for a floating-point edited receiver — <see cref="MoveSending.ExactValue"/>.</summary>
    public static string MoveSendingExactValue(string sending) => $"{sending}.{nameof(MoveSending.ExactValue)}";

    /// <summary>A sending operand the activating element states for its argument (<see cref="MoveSending"/>; kb/Work PB2587):
    /// <paramref name="characters"/> always, the flags and the value only when set, so the common case reads as itself.
    /// <paramref name="computed"/> marks a numeric function's returned value that the binder folded to a literal
    /// (<see cref="MoveSending.Computed"/>, kb/Work PB3969).
    /// <para>⛔ <paramref name="image"/> IS REQUIRED, AND NULL IS AN ANSWER (kb/Work PB3587): it is the sender's representation
    /// when that is not its characters (<see cref="MoveSending.StorageImage"/>; <c>OperandText.StorageImageIfDiffers</c>), so a
    /// producer of a sending operand cannot be written without deciding whether a plain-group formal reads something else.</para></summary>
    public static string MoveSendingNew(string characters, string? image, bool group = false, bool fill = false,
        (string Unscaled, int Scale)? value = null, string? real = null, bool computed = false)
    {
        var parts = new List<string> { characters };
        if (image is not null) parts.Add($"{nameof(MoveSending.StorageImage)}: {image}");
        if (group) parts.Add($"{nameof(MoveSending.Group)}: true");
        if (fill) parts.Add($"{nameof(MoveSending.Fill)}: true");
        if (value is not null || real is not null) parts.Add($"{nameof(MoveSending.Numeric)}: true");
        if (value is { } v) parts.Add($"{nameof(MoveSending.Unscaled)}: (Int128)({v.Unscaled}), {nameof(MoveSending.Scale)}: {v.Scale}");
        if (real is not null) parts.Add($"{nameof(MoveSending.Real)}: (double)({real})");
        if (computed) parts.Add($"{nameof(MoveSending.Computed)}: true");
        return $"new {nameof(MoveSending)}({string.Join(", ", parts)})";
    }

    /// <summary>An argument evaluated into its cell, with its sending operand read back from that cell —
    /// <see cref="CobolArgAdapt.WithValueSending"/> (kb/Work PB2587).</summary>
    public static string ArgWithValueSending(string arg, string? storageImage, bool approximate) =>
        $"{nameof(CobolArgAdapt)}.{nameof(CobolArgAdapt.WithValueSending)}({arg}{(storageImage is null ? "" : ", " + storageImage)}{(approximate ? ", approximate: true" : "")})";

    /// <summary>An SDIDI value crossing at its own exponent — <see cref="CobolArgAdapt.SdidiValue"/> (kb/Work PB3677):
    /// <paramref name="mode"/> is the C# text of the pass mode, <paramref name="dec"/> the <c>CobolDec</c> expression.</summary>
    public static string ArgSdidiValue(string mode, string dec, SignEncoding signEncoding) =>
        $"{nameof(CobolArgAdapt)}.{nameof(CobolArgAdapt.SdidiValue)}({mode}, {dec}, {nameof(SignEncoding)}.{signEncoding})";

    /// <summary>The carrier of the predefined NULL written as a CALL / function-activation argument (kb/Work PB1630;
    /// <see cref="PredefinedNullArgument"/> states the rule).</summary>
    public static string PredefinedNullArgumentCarrier =>
        $"{nameof(PredefinedNullArgument)}.{nameof(PredefinedNullArgument.Instance)}";

    // ── Run-unit lifecycle (CobolFile) ──

    /// <summary>Run-unit file-subsystem init (the entry wrapper's Main) — <c>CobolFile.Init</c>. (The matching
    /// §2023:14.6.11 run-unit-termination implicit CLOSE is runtime-side — <see cref="Runtime.ProgramTable.RunModule"/>'s
    /// finally — so a separately-compiled module's open files are closed even when this main group declares none.)</summary>
    public static string FileInit() => $"{nameof(CobolFile)}.{nameof(CobolFile.Init)}()";

    /// <summary>The entry wrapper's one run-unit statement: <c>ProgramRegistry.RunModule(registrar.EnsureRegistered,
    /// mainPath)</c> (kb/Work PB2846) — the module's registration member and its main program's path literal (a module
    /// with no main is a library and has no entry wrapper, DESIGN-external-repository §7.2), handed to the runtime
    /// boundary that owns the §2023:14.6.11 / §2023:14.6.12 run-unit termination, so the module's own registration is inside it.</summary>
    public static string RunModule(string registrarEnsureRegistered, string mainPathLiteral) =>
        $"{nameof(ProgramRegistry)}.{nameof(ProgramRegistry.RunModule)}({registrarEnsureRegistered}, {mainPathLiteral})";

    // ── The module's one registration member (DESIGN-external-repository §4.5, §11.2; kb/Work PB2097). It states the
    //    versions this compiler's runtime declares, as compiled against, as the module's repository record does
    //    (RepositoryAttributeRenderer.ModuleRecord, kb/Work PB2100), so the run unit a module joins can refuse it when its
    //    runtime major or call ABI differs (RuntimeAbi.Skew). ──

    /// <summary>The body of a module's <c>EnsureRegistered()</c>: <c>ProgramRegistry.RegisterModule(registrar,
    /// runtimeVersion, callAbi, register)</c> over the module's private registrar body.</summary>
    public static string RegisterModule(string registrarClrName, string registerBody) =>
        $"{nameof(ProgramRegistry)}.{nameof(ProgramRegistry.RegisterModule)}({EmitText.CsLiteral(registrarClrName)}, "
        + $"{EmitText.CsLiteral(RuntimeAbi.Version.ToString())}, {RuntimeAbi.CallAbi}, {registerBody})";


    /// <summary>Mint a per-object instance-file connector key (§2023:9.1.4) — <c>CobolFile.MintInstanceKey</c>.</summary>
    public static string FileMintInstanceKey(string baseKeyLiteral) =>
        $"{nameof(CobolFile)}.{nameof(CobolFile.MintInstanceKey)}({baseKeyLiteral})";

    // ── Pointers / objects ──

    /// <summary>Dereference a data-address pointer to its storage cell (GR3/GR4 loud) — <c>CobolPtr.Deref</c>.</summary>
    public static string PtrDeref(string ptr, string classWidth) =>
        $"{nameof(CobolPtr)}.{nameof(CobolPtr.Deref)}({ptr}, {classWidth})";

    /// <summary>The character offset a data-address pointer currently points at in its storage cell — the run-time
    /// displacement of a BASED item's window (<c>CobolPtr.OffsetOf</c>; <c>Binding.Model.PositionPointerOffset</c>).</summary>
    public static string PtrOffsetOf(string ptr) => $"{nameof(CobolPtr)}.{nameof(CobolPtr.OffsetOf)}({ptr})";

    /// <summary>The first cell component a data-address pointer currently addresses — the run-time base of a BASED or
    /// area-formal class's component ordinals (<c>CobolPtr.DynBaseOf</c>; <c>Binding.Model.PositionPointerDynBase</c>,
    /// kb/Work PB2094).</summary>
    public static string PtrDynBaseOf(string ptr) => $"{nameof(CobolPtr)}.{nameof(CobolPtr.DynBaseOf)}({ptr})";

    /// <summary>Read a pointer-class member's MANAGED SLOT of a shared storage area — <c>CobolPtr.SlotRead</c>
    /// (kb/Work PB231 — the pointer third). A class-pointer / class-object member holds a managed reference and
    /// has no byte image, so its value rides the cell's slot at the same byte offset its RESERVED bytes occupy;
    /// <paramref name="nullStateExpr"/> is the item's own <c>PicInfo.DefaultInitializer</c>, which makes ISO
    /// §2023:14.9.3.4 GR9's "data items of class object or class pointer in the allocated storage are initialized to
    /// null" the value an unwritten slot simply has. The pointer counterpart of <see cref="NatReadWindow"/>.</summary>
    public static string PtrSlotRead(string cellExpr, string byteOffsetExpr, string carrierType, string nullStateExpr) =>
        $"{nameof(CobolPtr)}.{nameof(CobolPtr.SlotRead)}<{carrierType}>({cellExpr}, {byteOffsetExpr}, {nullStateExpr})";

    /// <summary>Store a pointer-class member's MANAGED SLOT — <c>CobolPtr.SlotWrite</c>, the receiving twin of
    /// <see cref="PtrSlotRead"/> (kb/Work PB231). The runtime stores the slot AND the member's 8 positions' pointer
    /// image (kb/Work PB1071); a class-object member has no image and its reserved positions are left alone, so a write
    /// through one description cannot disturb another's characters. <paramref name="carrierType"/> is the member's own
    /// carrier type, as for <see cref="PtrSlotRead"/>.</summary>
    public static string PtrSlotWrite(string cellExpr, string byteOffsetExpr, string carrierType, string valueExpr) =>
        $"{nameof(CobolPtr)}.{nameof(CobolPtr.SlotWrite)}<{carrierType}>({cellExpr}, {byteOffsetExpr}, {valueExpr})";

    /// <summary>The NULL pointer image — <c>PointerImage.NullImage</c>, eight zero positions (DOC-A.1-216): what a
    /// pointer member's reserved positions hold in a freshly seeded shared area (kb/Work PB1071).</summary>
    public static string PointerNullImage() => $"{nameof(PointerImage)}.{nameof(PointerImage.NullImage)}";

    /// <summary>The storage image of the VALUE expression of the slot-carried item <paramref name="slot"/> (a
    /// <see cref="SlotWindow.CarriesTokenImage"/> item): <c>MessageTagImage.Of</c> for a message tag, else <c>PointerImage.Of</c>
    /// (data-, program- or function-pointer by the expression's static type; DOC-A.1-216, DOC-A.1-212).</summary>
    public static string SlotImageOf(DataItem slot, string valueExpr) =>
        slot.Pic!.Category is PicCategory.MessageTag
            ? $"{nameof(MessageTagImage)}.{nameof(MessageTagImage.Of)}({valueExpr})"
            : $"{nameof(PointerImage)}.{nameof(PointerImage.Of)}({valueExpr})";

    /// <summary>The slot VALUE the eight positions <paramref name="imageExpr"/> stand for - the inverse of <see cref="SlotImageOf"/>
    /// (kb/Work PB4838): the decoder of the slot-carried item's own category, as the file record codec's FromImage calls it.</summary>
    public static string SlotFromImage(DataItem slot, string imageExpr) => slot.Pic!.Category switch
    {
        PicCategory.MessageTag => $"{nameof(MessageTagImage)}.{nameof(MessageTagImage.TagOf)}({imageExpr})",
        PicCategory.Pointer => $"{nameof(PointerImage)}.{nameof(PointerImage.DataPointerOf)}({imageExpr})",
        PicCategory.ProgramPointer => $"{nameof(PointerImage)}.{nameof(PointerImage.ProgramPointerOf)}({imageExpr})",
        PicCategory.FunctionPointer => $"{nameof(PointerImage)}.{nameof(PointerImage.FunctionPointerOf)}({imageExpr})",
        _ => throw new InvalidOperationException($"'{slot.CobolName}' is slot-carried with no token image (kb/Work PB4838)"),
    };

    // ── A CELL-BACKED area's VARIABLE-LENGTH half (kb/Work PB1026, PB1042) — StorageCell's component slots ──────────

    /// <summary>The current content of a dynamic-length member of a cell-backed area — <c>StorageCell.DynAt</c>.
    /// <paramref name="ordinal"/> is the component ordinal expression (<c>Place.CellComponents</c>).
    /// <para>⛔ THE SLOT HOLDS THE MEMBER'S IMAGE, NOT ITS CHARACTERS (kb/Work PB3441): the cell is a byte-addressed
    /// storage area, and the slot of a NATIONAL item is its UTF-16BE image (two image characters a position, D-N1), the
    /// form every other reader of the slot - the group's contiguous image, its carrier, a record image - takes as it
    /// is. <paramref name="national"/> decodes it to the item's national characters (<see cref="NatFromStorage"/>), and
    /// <see cref="CellDynWrite"/> and the cell seeds encode them.</para></summary>
    public static string CellDynRead(string cellExpr, string ordinal, bool national = false) =>
        national ? NatFromStorage($"{cellExpr}.{nameof(StorageCell.DynAt)}((int)({ordinal}))")
                 : $"{cellExpr}.{nameof(StorageCell.DynAt)}((int)({ordinal}))";

    /// <summary>The SENDING read of a dynamic-length item through a description that does not own its storage —
    /// <c>CobolDynString.Agree</c>, ISO §2023:14.6.13.2 GR5's agreement with THIS description's maximum size (kb/Work
    /// PB1118). <paramref name="valueExpr"/> is the plain read; the result is the same content.</summary>
    public static string DynAgree(string valueExpr, int maxSize) =>
        $"{nameof(CobolDynString)}.{nameof(CobolDynString.Agree)}({valueExpr}, {maxSize})";

    /// <summary>Store a dynamic-length member's new content — <c>StorageCell.SetDynAt</c>, the receiving twin of
    /// <see cref="CellDynRead"/>. <paramref name="valueExpr"/> already carries §2023:8.5.1.10.4's receiving rule;
    /// <paramref name="national"/> stores the item's UTF-16BE image (<see cref="NatBytes"/>), which is what the slot holds.</summary>
    public static string CellDynWrite(string cellExpr, string ordinal, string valueExpr, bool national = false) =>
        $"{cellExpr}.{nameof(StorageCell.SetDynAt)}((int)({ordinal}), {(national ? NatBytes(valueExpr) : valueExpr)})";

    /// <summary>A cell-backed area's dynamic-capacity table, asked to agree with the referencing description's FROM
    /// minimum and element width (ISO §2023:14.6.13.2 GR6) — <c>StorageCell.DynTableAt</c> (kb/Work PB1042).</summary>
    public static string CellDynTable(string cellExpr, string ordinal, int min, int elementWidth) =>
        $"{cellExpr}.{nameof(StorageCell.DynTableAt)}((int)({ordinal}), {min}, {elementWidth})";

    /// <summary>Seed a cell's dynamic-capacity table component — the chained <c>.SeedDynTable(ordinal, table)</c> of a
    /// cell initializer (kb/Work PB1042). <paramref name="tableExpr"/> is the table's construction from its own OCCURS
    /// clause, <c>ValueInitializer.DynTableNew</c> — the one construction site.</summary>
    public static string CellSeedDynTable(int ordinal, string tableExpr) =>
        $".{nameof(StorageCell.SeedDynTable)}({ordinal}, {tableExpr})";

    /// <summary>A C# collection expression of int constants — the <c>ReadOnlySpan&lt;int&gt;</c> layout arguments
    /// of the cell's variable-length group helpers (constant data, so no allocation at the call).</summary>
    private static string IntSpan(IEnumerable<int> xs) => $"[{string.Join(", ", xs)}]";

    /// <summary>A cell-backed variable-length group's CONTIGUOUS image (§2023:8.5.1.11.2) — <c>StorageCell.ContiguousAt</c>.
    /// <paramref name="dynTable"/> is each component's table element width, 0 for a dynamic-length item.</summary>
    public static string CellVarContiguous(string cellExpr, string fixedAtExpr, int width, string dynBase,
                                           IEnumerable<int> dynFixedAt, IEnumerable<int> dynTable,
                                           OdoTail odo, string count, IReadOnlyList<CellGroupShape?> dynElem) =>
        $"{cellExpr}.{nameof(StorageCell.ContiguousAt)}({fixedAtExpr}, {width}, (int)({dynBase}), {IntSpan(dynFixedAt)}, {IntSpan(dynTable)}, {OdoTailOf(odo)}, {count}{CellElemShapes(dynElem)})";

    /// <summary>The trailing <c>elems</c> argument of <c>StorageCell.ContiguousAt</c>, <c>VarGroupAt</c> and
    /// <c>StoreVarGroupAt</c>: for each component that is a
    /// dynamic-capacity table of VARIABLE-LENGTH elements, the element's window shape (<c>CellGroupShape</c>,
    /// kb/Work PB244); nothing when no component has one.</summary>
    private static string CellElemShapes(IReadOnlyList<CellGroupShape?> shapes) =>
        shapes.All(s => s is null) ? "" : $", [{string.Join(", ", shapes.Select(CellShapeText))}]";

    private static string CellShapeText(CellGroupShape? s) => s is null ? "null"
        : $"new {nameof(CellGroupShape)}({s.Width}, {IntSpan(s.DynFixedAt)}, {IntSpan(s.DynTable)}, {IntSpan(s.DynMax)}, {IntSpan(s.DynLayout)}"
          + (s.Elems is null || s.Elems.All(e => e is null) ? ")" : $", [{string.Join(", ", s.Elems.Select(CellShapeText))}])");

    /// <summary>The OCCURS DEPENDING table a variable-length group holds as its trailing storage (<c>OdoTail</c>,
    /// kb/Work PB244, PB2497), as the argument of the cell's group helpers and of a record layout; <c>default</c> for
    /// a group that holds none. <paramref name="odo"/> is the table's element width, maximum count and components per
    /// occurrence (zero when absent), and for a table counted in bits its lead bits, unit and the last occurrence's
    /// trailing filler (kb/Work PB3030, PB3167 review R1-1).</summary>
    private static string OdoTailOf(OdoTail odo) =>
        odo.Max <= 0 ? "default"
        : odo.PositionsPerCharacter <= 1 ? $"new {nameof(OdoTail)}({odo.Elem}, {odo.Max}, {odo.Comps})"
        : $"new {nameof(OdoTail)}({odo.Elem}, {odo.Max}, {odo.Comps}, {odo.Lead}, {odo.PositionsPerCharacter}"
          + (odo.Trailing == 0 ? ")" : $", {odo.Trailing})");

    /// <summary>How many trailing characters of a member's maximum image lie beyond <paramref name="countExpr"/>
    /// occurrences of its OCCURS DEPENDING table — <c>OdoTail.CutAt</c> (kb/Work PB3030).</summary>
    public static string OdoTailCutAt(OdoTail odo, string countExpr) =>
        $"{OdoTailOf(odo)}.{nameof(OdoTail.CutAt)}({countExpr})";

    /// <summary>A receiving store's run that keeps the occurrences past <paramref name="countExpr"/> —
    /// <c>OdoTail.KeepUnused</c> (§2023:13.18.38.4 GR8 a; kb/Work PB3030).</summary>
    public static string OdoTailKeepUnused(OdoTail odo, string receivedExpr, string currentExpr, string countExpr) =>
        $"{OdoTailOf(odo)}.{nameof(OdoTail.KeepUnused)}({receivedExpr}, {currentExpr}, {countExpr})";

    /// <summary>Make a contiguous image a cell-backed variable-length group's content — <c>StorageCell.StoreContiguousAt</c>,
    /// whose value says whether the image stated its own OCCURS DEPENDING count. <paramref name="count"/> is the count
    /// to decompose a table of variable-length elements at when it did not (kb/Work PB2497), null for the default.</summary>
    public static string CellVarStoreContiguous(string cellExpr, string fixedAtExpr, int width, string dynBase,
                                                IEnumerable<int> dynFixedAt, IEnumerable<int> dynMax,
                                                IEnumerable<int> dynStructure, IEnumerable<int> dynTable,
                                                OdoTail odo, string imageExpr,
                                                string? extentsExpr = null, bool fixedForm = false, string? count = null) =>
        $"{cellExpr}.{nameof(StorageCell.StoreContiguousAt)}({fixedAtExpr}, {width}, (int)({dynBase}), "
        + $"{IntSpan(dynFixedAt)}, {IntSpan(dynMax)}, {IntSpan(dynStructure)}, {IntSpan(dynTable)}, {OdoTailOf(odo)}, {imageExpr}, {extentsExpr ?? "null"}"
        + $"{(fixedForm ? ", true" : "")}{(count is null ? "" : $", count: {count}")})";

    /// <summary>A cell-backed variable-length group's EXTENT TABLE — <c>StorageCell.ContiguousExtentsAt</c>
    /// (determination D-FRA (v); kb/Work PB1053). <paramref name="dynStructure"/> is each dynamic-length member's
    /// DYNAMIC LENGTH STRUCTURE code (<c>CobolDynStructure.Code</c>; kb/Work PB1094), 0 for none.</summary>
    public static string CellVarContiguousExtents(string cellExpr, int width, string dynBase,
                                                  IEnumerable<int> dynFixedAt, IEnumerable<int> dynMax,
                                                  IEnumerable<int> dynStructure, IEnumerable<int> dynTable,
                                                  OdoTail odo, string count) =>
        $"{cellExpr}.{nameof(StorageCell.ContiguousExtentsAt)}({width}, (int)({dynBase}), {IntSpan(dynFixedAt)}, {IntSpan(dynMax)}, {IntSpan(dynStructure)}, {IntSpan(dynTable)}, {OdoTailOf(odo)}, {count})";

    /// <summary>A cell-backed variable-length group's §2023:8.5.1.12 component carrier — <c>StorageCell.VarGroupAt</c>;
    /// <paramref name="byReference"/> for a BY REFERENCE crossing's carrier, which states each table's creation (kb/Work
    /// PB2690).</summary>
    public static string CellVarCarrier(string cellExpr, string fixedAtExpr, int width, string dynBase,
                                        IEnumerable<int> dynFixedAt, IEnumerable<int> dynTable,
                                        OdoTail odo, string count, IReadOnlyList<CellGroupShape?> dynElem, bool byReference = false) =>
        $"{cellExpr}.{nameof(StorageCell.VarGroupAt)}({fixedAtExpr}, {width}, (int)({dynBase}), {IntSpan(dynFixedAt)}, {IntSpan(dynTable)}, {OdoTailOf(odo)}, {count}{CellElemShapes(dynElem)}{(byReference ? ", byReference: true" : "")})";

    /// <summary>Distribute a component carrier into a cell-backed variable-length group — <c>StorageCell.StoreVarGroupAt</c>.</summary>
    public static string CellVarStoreCarrier(string cellExpr, string fixedAtExpr, int width, string dynBase,
                                             IEnumerable<int> dynFixedAt, IEnumerable<int> dynMax,
                                             IEnumerable<int> dynLayout, IEnumerable<int> dynTable, OdoTail odo, string count,
                                             string carrierExpr, IReadOnlyList<CellGroupShape?> dynElem, bool storage) =>
        $"{cellExpr}.{nameof(StorageCell.StoreVarGroupAt)}({fixedAtExpr}, {width}, (int)({dynBase}), {IntSpan(dynFixedAt)}, {IntSpan(dynMax)}, {IntSpan(dynLayout)}, {IntSpan(dynTable)}, {OdoTailOf(odo)}, {count}, {carrierExpr}"
        // a formal's copy-in keeps each dynamic-length member's whole content, at every level (kb/Work PB1937):
        // CobolVarGroup.ReceivedDyn, the one receiving store of a component, reads the flag
        + $"{CellElemShapes(dynElem)}{(storage ? ", storage: true" : "")})";

    /// <summary>The INVOKE null-receiver guard (EC-OO-NULL, §2023:14.9.23.4 GR5) — <c>CobolObject.RequireNonNull</c>.</summary>
    public static string ObjRequireNonNull(string receiver) =>
        $"{nameof(CobolObject)}.{nameof(CobolObject.RequireNonNull)}({receiver})";

    /// <summary>The checked narrowing of an object reference delivered back across a UNIVERSAL invocation into a
    /// receiving item of CLR type <paramref name="clrType"/> (no trailing <c>?</c>) — see
    /// <see cref="CobolObject.NarrowUniversal{T}"/>.</summary>
    public static string ObjNarrowUniversal(string clrType, string box, string what) =>
        $"{nameof(CobolObject)}.{nameof(CobolObject.NarrowUniversal)}<{clrType}>({box}, "
        + $"{Microsoft.CodeAnalysis.CSharp.SymbolDisplay.FormatLiteral(what, quote: true)})";

    /// <summary>The bound method's half of an ACTIVE-CLASS returning item's conformance for a universal invocation
    /// (ISO §2023:14.8.3.3 rule 2 b) 4. through §2023:14.9.23.4 GR7c; kb/Work PB2985) — see
    /// <see cref="CobolObject.CheckActiveClassReturning"/>. <paramref name="enabledInMethod"/> is the C# text of the
    /// method's EC-OO-UNIVERSAL checking (a literal folded at bind time).</summary>
    public static string ObjCheckActiveClassReturning(string enabledInMethod, string what, string receiving, string sending) =>
        $"{nameof(CobolObject)}.{nameof(CobolObject.CheckActiveClassReturning)}({enabledInMethod}, "
        + $"{Microsoft.CodeAnalysis.CSharp.SymbolDisplay.FormatLiteral(what, quote: true)}, {receiving}, {sending})";

    /// <summary>The bound method's half of an ACTIVE-CLASS formal's conformance for a universal invocation (ISO §2023:14.8.2.3.2
    /// rule 4 through §2023:14.9.23.4 GR7c; kb/Work PB2985) — see <see cref="CobolObject.CheckActiveClassFormal"/>.</summary>
    public static string ObjCheckActiveClassFormal(string enabledInMethod, string what, string argument, string formal) =>
        $"{nameof(CobolObject)}.{nameof(CobolObject.CheckActiveClassFormal)}({enabledInMethod}, "
        + $"{Microsoft.CodeAnalysis.CSharp.SymbolDisplay.FormatLiteral(what, quote: true)}, {argument}, {formal})";

    /// <summary>An object-view's checked re-description (ISO §2023:8.4.3.5.4 GR2–GR6) of <paramref name="source"/> as CLR type
    /// <paramref name="clrType"/> (no trailing <c>?</c>), exact-class when the ONLY phrase was written — see
    /// <see cref="CobolObject.ObjectView{T}"/>.</summary>
    public static string ObjObjectView(string clrType, string source, bool exactClass, string what) =>
        $"{nameof(CobolObject)}.{nameof(CobolObject.ObjectView)}<{clrType}>({source}, "
        + $"{(exactClass ? "true" : "false")}, {Microsoft.CodeAnalysis.CSharp.SymbolDisplay.FormatLiteral(what, quote: true)})";

    /// <summary>An object-reference value AS AN EXCEPTION OBJECT — the <c>CobolObject?</c> the runtime's
    /// exception-object slots take (<c>ExceptionState.SetObject</c> for RAISE identifier-1, §2023:14.9.29.4;
    /// <c>SetPropagatingObject</c> for GOBACK/EXIT RAISING identifier-1, §2023:14.9.18.4 GR1b.2). An
    /// interface-described reference (§2023:13.18.60.4 GR22c) is emitted as its C# INTERFACE type, which has no
    /// implicit conversion to the class root, so the explicit reference conversion is written here once for every
    /// raise site (kb/Work PB814: `GOBACK RAISING` and `RAISE` of an interface-typed identifier were both a
    /// Roslyn CS1503 on conforming source). Every object a COBOL reference can hold is a <c>CobolObject</c>, so
    /// the conversion cannot fail at run time.</summary>
    public static string AsExceptionObject(string objectRefExpr) => $"({nameof(CobolObject)}?)({objectRefExpr})";

    /// <summary>A spelled OMITTED argument through a universal receiver (ISO §2023:14.9.23.2; kb/Work PB757) —
    /// <c>CobolInvokeArg.OmittedArgument()</c>.</summary>
    public static string ObjOmittedArgument => $"{nameof(CobolInvokeArg)}.{nameof(CobolInvokeArg.OmittedArgument)}()";

    /// <summary>A reference-modified argument through a universal receiver, described at its EVALUATED length
    /// (ISO §2023:8.4.3.3.4 GR5c; kb/Work PB480) and boxed LIVE over the slice (§2023:14.2.3 GR8; kb/Work PB2087) —
    /// <c>CobolInvokeArg.ReferenceModified(description, get, set, area)</c>.</summary>
    public static string ObjReferenceModifiedArgument(string descriptionExpr, string getExpr, string setStatement, string areaExpr) =>
        $"{nameof(CobolInvokeArg)}.{nameof(CobolInvokeArg.ReferenceModified)}({descriptionExpr}, () => {getExpr}, __v => {{ {setStatement} }}, {areaExpr})";

    /// <summary>An identifier argument through a universal receiver, boxed LIVE over the argument's own storage
    /// (§2023:14.2.3 GR8; kb/Work PB2087) — <c>new CobolInvokeArg(description, get, set, area)</c>.</summary>
    public static string ObjLiveArgument(string descriptionExpr, string getExpr, string setStatement, string areaExpr) =>
        $"new {nameof(CobolInvokeArg)}({descriptionExpr}, () => {getExpr}, __v => {{ {setStatement} }}, {areaExpr})";

    /// <summary>⛔ THE ONE C# RENDERING OF AN <see cref="ActivationDescription"/> (kb/Work PB480): an object initializer
    /// naming every member that differs from its default, so the generated code rebuilds exactly the description the
    /// compiler's <c>ActivationDescriptions</c> built. Every member is rendered (reflection over the init properties),
    /// so a member added to the description cannot be dropped on its way to the run-time relations.</summary>
    public static string ActivationDescriptionNew(ActivationDescription d)
    {
        if (d.Shape is ActivationShape.Omitted) return $"{nameof(ActivationDescription)}.{nameof(ActivationDescription.Omitted)}";
        var members = new List<string>();
        foreach (var prop in typeof(ActivationDescription).GetProperties(
                     System.Reflection.BindingFlags.Public | System.Reflection.BindingFlags.Instance))
        {
            object? v = prop.GetValue(d);
            string? text = v switch
            {
                null => null,
                string s => s.Length == 0 ? null : Microsoft.CodeAnalysis.CSharp.SymbolDisplay.FormatLiteral(s, quote: true),
                bool b => b ? "true" : null,
                int n => n == 0 ? null : n.ToString(),
                int[] a => $"new int[] {{ {string.Join(", ", a.Select(x => x.ToString()))} }}",
                string[] names => $"new string[] {{ {string.Join(", ", names.Select(x => Microsoft.CodeAnalysis.CSharp.SymbolDisplay.FormatLiteral(x, quote: true)))} }}",
                GroupAtom[] atoms => GroupAtomsNew(atoms),
                Enum e =>Convert.ToInt32(e) == 0 ? null : $"{e.GetType().Name}.{e}",
                _ => throw new InvalidOperationException(
                    $"ActivationDescription.{prop.Name} is of a type ({v.GetType().Name}) the renderer does not spell"),
            };
            if (text is not null) members.Add($"{prop.Name} = {text}");
        }
        return $"new {nameof(ActivationDescription)} {{ {string.Join(", ", members)} }}";
    }

    /// <summary>The C# expression constructing a group's ISO §2023:8.5.1.12 atoms (<see cref="GroupAtom"/>, element atoms
    /// included) — the ONE rendering of the layout the run-time compatibility walk and carrier reshaping read (kb/Work
    /// PB480).</summary>
    public static string GroupAtomsNew(GroupAtom[] atoms) =>
        $"new {nameof(GroupAtom)}[] {{ {string.Join(", ", atoms.Select(a =>
            $"new {nameof(GroupAtom)}({nameof(GroupAtomKind)}.{a.Kind}, {a.Bytes}, {a.Chars}, {a.ElementBytes}, "
            + $"{a.ElementChars}, {(a.Element is { } e ? GroupAtomsNew(e) : "null")})"))} }}";

    /// <summary>⛔ THE ONE WAY A NAME HELD IN A DATA ITEM REACHES THE RUN TIME'S NAME LOOKUPS (kb/Work PB2991): the item's
    /// character image <paramref name="valueExpr"/>, formed and written in the compiled program's edition spelling
    /// (<see cref="ExternalizedNames.FormInEdition"/>) exactly as the binder writes a literal that names a program or
    /// method (kb/Work PB2840), because the run time maps every name by the 2023 Annex C table and has no edition of
    /// its own. Below 2023 <c>CALL WS-NAME</c> holding <c>Z&lt;final sigma&gt;</c> therefore reaches
    /// <c>PROGRAM-ID. Z&lt;sigma&gt;</c> as <c>CALL "Z&lt;final sigma&gt;"</c> does; at 2023 (<see cref="CobolNames.HasEditionSpelling"/>
    /// false) the expression is emitted unchanged, since the 2023 mapping is already the edition's.</summary>
    public static string ExternalizedNameInEdition(string valueExpr, int dialectLevel) =>
        CobolNames.HasEditionSpelling(dialectLevel)
            ? $"{nameof(ExternalizedNames)}.{nameof(ExternalizedNames.FormInEdition)}({valueExpr}, {dialectLevel})"
            : valueExpr;

    /// <summary>Normalize a runtime method-name value for universal dispatch (D-U6) —
    /// <c>CobolObject.NormalizeMethodName</c>.</summary>
    public static string ObjNormalizeMethodName(string nameExpr) =>
        $"{nameof(CobolObject)}.{nameof(CobolObject.NormalizeMethodName)}({nameExpr})";

    // ── USAGE BIT record images (ISO §2023:13.18.60.4 GR5 / §2023:8.5.1.6.3; design D19, fix-queue PB43) ──
    // The VALUE carrier stays a '0'/'1' string for both boolean usages; only USAGE BIT's IMAGE is packed.

    /// <summary>Pack a bit run's carrier into its packed record image — <c>CobolBits.Pack</c>.</summary>
    public static string BitsPack(string bitsExpr, string countExpr) =>
        $"{nameof(CobolBits)}.{nameof(CobolBits.Pack)}({bitsExpr}, {countExpr})";

    /// <summary>Pack every boolean position the carrier holds — <c>CobolBits.Pack(bits)</c>. For an operand
    /// whose position count is the carrier's own length (a reference-modified usage-bit slice, §2023:8.4.3.3.4 GR5c;
    /// kb/Work PB173), so the slice expression is evaluated once and no count is re-derived at the call site.</summary>
    public static string BitsPackAll(string bitsExpr) =>
        $"{nameof(CobolBits)}.{nameof(CobolBits.Pack)}({bitsExpr})";

    /// <summary>Unpack a packed image slice back to the run's carrier — <c>CobolBits.Unpack</c>.</summary>
    public static string BitsUnpack(string imageExpr, string countExpr) =>
        $"{nameof(CobolBits)}.{nameof(CobolBits.Unpack)}({imageExpr}, {countExpr})";

    /// <summary>The UTF-16BE byte serialization of a national string — <c>NationalImage.Bytes</c> (D-N1; the ONE
    /// national→bytes reduction, shared with the runtime CONVERT NAT arm — PB59 family 5b's ANY storage channel).</summary>
    public static string NatBytes(string expr) =>
        $"{nameof(NationalImage)}.{nameof(NationalImage.Bytes)}({expr})";

    /// <summary>Read a Tier-B REDEFINES member's BIT window out of the class's ONE byte backing —
    /// <c>CobolBits.ReadWindow</c>. The §2023:13.18.44.4 GR1 storage association is stated in BITS, and
    /// §2023:13.18.29.4 GR1c sends a bit group's members through §2023:8.5.1.6.3, so a bit member of a redefines class
    /// is located at a BIT offset in the shared area, not a byte one (kb/Work PB203).</summary>
    public static string BitsReadWindow(string imageExpr, string startBitExpr, string countExpr) =>
        $"{nameof(CobolBits)}.{nameof(CobolBits.ReadWindow)}({imageExpr}, {startBitExpr}, {countExpr})";

    /// <summary>Splice a Tier-B REDEFINES member's BIT window back into the class's ONE byte backing, leaving
    /// every other bit of it untouched — <c>CobolBits.WriteWindow</c>, the receiving twin of
    /// <see cref="BitsReadWindow"/> (kb/Work PB203). Leaving the neighbouring bits alone is what makes two
    /// same-level bit members that SHARE a byte (§2023:8.5.1.6.3) independent receivers.</summary>
    public static string BitsWriteWindow(string imageExpr, string startBitExpr, string bitsExpr) =>
        $"{nameof(CobolBits)}.{nameof(CobolBits.WriteWindow)}({imageExpr}, {startBitExpr}, {bitsExpr})";

    /// <summary>The in-place form of <see cref="BitsWriteWindow"/> over a record image held in a mutable buffer —
    /// <c>CobolBits.WriteWindowInto</c>, which a .NET host entry's published record composes its image with
    /// (DESIGN-external-repository §4.3).</summary>
    public static string BitsWriteWindowInto(string bufferExpr, string startBitExpr, string bitsExpr) =>
        $"{nameof(CobolBits)}.{nameof(CobolBits.WriteWindowInto)}({bufferExpr}, {startBitExpr}, {bitsExpr})";

    /// <summary>The national read of a Tier-B window over the class's one byte backing —
    /// <c>NationalImage.ReadWindow</c> (kb/Work PB231). A national character position occupies TWO bytes of the
    /// byte-addressed backing (ISO §2023:13.18.60.4 GR8 leaves the size to the implementor; D-N1 pins two), so the
    /// window's bytes are transcoded back to the member's value carrier — the inverse of
    /// <see cref="NatBytes"/>, and the national counterpart of <see cref="BitsReadWindow"/>. The offset is
    /// 0-BASED (the window helpers' convention, unlike the 1-based <see cref="StrRefMod"/>).</summary>
    public static string NatReadWindow(string imageExpr, string startByteExpr, string positionsExpr) =>
        $"{nameof(NationalImage)}.{nameof(NationalImage.ReadWindow)}({imageExpr}, {startByteExpr}, {positionsExpr})";

    /// <summary>The national content of a WHOLE storage image, for a receiver whose length is its content's (a
    /// dynamic-length national item, §2023:8.5.1.10.4) — <c>NationalImage.FromStorage</c>, an odd tail completed with the
    /// alphanumeric space (design D-N8, kb/Work PB546).</summary>
    public static string NatFromStorage(string imageExpr) =>
        $"{nameof(NationalImage)}.{nameof(NationalImage.FromStorage)}({imageExpr})";

    /// <summary>Splice a value into a national window of the class backing, leaving every other byte untouched —
    /// <c>NationalImage.WriteWindow</c>, the receiving twin of <see cref="NatReadWindow"/> (kb/Work PB231). The
    /// fit to exactly the member's position count is the helper's, done in POSITIONS before serialization.</summary>
    public static string NatWriteWindow(string imageExpr, string startByteExpr, string positionsExpr, string valueExpr) =>
        $"{nameof(NationalImage)}.{nameof(NationalImage.WriteWindow)}({imageExpr}, {startByteExpr}, {positionsExpr}, {valueExpr})";

    /// <summary>One member's slice of an unpacked run carrier — <c>CobolBits.Slice</c>.</summary>
    public static string BitsSlice(string carrierExpr, string offsetExpr, string countExpr) =>
        $"{nameof(CobolBits)}.{nameof(CobolBits.Slice)}({carrierExpr}, {offsetExpr}, {countExpr})";

    /// <summary>The carrier of a table of bit occurrences laid <paramref name="strideExpr"/> bits apart —
    /// <c>CobolBits.Strided</c>; <paramref name="padsExpr"/> is the table's STORED implicit filler between the occurrences
    /// (§2023:8.5.1.6.3, kb/Work PB3564).</summary>
    public static string BitsStrided(string occurrencesExpr, string strideExpr, string padsExpr) =>
        $"{nameof(CobolBits)}.{nameof(CobolBits.Strided)}({occurrencesExpr}, {strideExpr}, {padsExpr})";

    /// <summary>The filler positions between the occurrences of a strided table, read from its unpacked carrier —
    /// <c>CobolBits.StridePads</c>, the inverse of <see cref="BitsStrided"/>'s padding (kb/Work PB3564).</summary>
    public static string BitsStridePads(string carrierExpr, string atExpr, string widthExpr, string strideExpr, string countExpr) =>
        $"{nameof(CobolBits)}.{nameof(CobolBits.StridePads)}({carrierExpr}, {atExpr}, {widthExpr}, {strideExpr}, {countExpr})";

    /// <summary>Repeat an element image for a table initializer — <c>CobolString.Repeat</c>.</summary>
    public static string StrRepeat(string s, string n) =>
        $"{nameof(CobolString)}.{nameof(CobolString.Repeat)}({s}, {n})";

    // ── Intrinsic functions (CobolIntrinsics / CobolDate / EcFunctions / CobolModule; ISO §15 — P7 Step 12) ──

    // ⛔ THE RUNTIME BODIES THE INTRINSIC RENDERER EMITS ARE NAMED HERE, THROUGH nameof (kb/Work PB2627). The catalog row names no
    // runtime member: IntrinsicRenderer's arms are keyed on the function (its catalog name) and pass one of these constants to
    // Intrinsic, DateFn, LocaleFn or EcFn, so a renamed or deleted body breaks the build in this file, and the reachability census
    // sees exactly the bodies a program can reach. These are the intrinsic entries of the one runtime-member catalogue
    // DESIGN-architecture-review §8.3 (9) names RuntimeMembers.

    /// <summary>The names of the <c>CobolIntrinsics</c> bodies <c>IntrinsicRenderer</c> emits, each anchored here (kb/Work PB2627).</summary>
    internal static class IntrinsicBody
    {
        internal const string AbsDec = nameof(CobolIntrinsics.AbsDec);
        internal const string AbsExact = nameof(CobolIntrinsics.AbsExact);
        internal const string AbsReal = nameof(CobolIntrinsics.AbsReal);
        internal const string AbsScaled = nameof(CobolIntrinsics.AbsScaled);
        internal const string AbsWide = nameof(CobolIntrinsics.AbsWide);
        internal const string Acos = nameof(CobolIntrinsics.Acos);
        internal const string AcosWide = nameof(CobolIntrinsics.AcosWide);
        internal const string Annuity = nameof(CobolIntrinsics.Annuity);
        internal const string AnnuityDec = nameof(CobolIntrinsics.AnnuityDec);
        internal const string AnnuityExact = nameof(CobolIntrinsics.AnnuityExact);
        internal const string Asin = nameof(CobolIntrinsics.Asin);
        internal const string AsinWide = nameof(CobolIntrinsics.AsinWide);
        internal const string Atan = nameof(CobolIntrinsics.Atan);
        internal const string BaseConvert = nameof(CobolIntrinsics.BaseConvert);
        internal const string BooleanOfInteger = nameof(CobolIntrinsics.BooleanOfInteger);
        internal const string ByteLength = nameof(CobolIntrinsics.ByteLength);
        internal const string ByteLengthBoolean = nameof(CobolIntrinsics.ByteLengthBoolean);
        internal const string ByteLengthNational = nameof(CobolIntrinsics.ByteLengthNational);
        internal const string Char = nameof(CobolIntrinsics.Char);
        internal const string CharNational = nameof(CobolIntrinsics.CharNational);
        internal const string CombinedDatetimeReal = nameof(CobolIntrinsics.CombinedDatetimeReal);
        internal const string Concat = nameof(CobolIntrinsics.Concat);
        internal const string Convert = nameof(CobolIntrinsics.Convert);
        internal const string Cos = nameof(CobolIntrinsics.Cos);
        internal const string CosWide = nameof(CobolIntrinsics.CosWide);
        internal const string DisplayOf = nameof(CobolIntrinsics.DisplayOf);
        internal const string E = nameof(CobolIntrinsics.E);
        internal const string Exp = nameof(CobolIntrinsics.Exp);
        internal const string Exp10 = nameof(CobolIntrinsics.Exp10);
        internal const string Factorial = nameof(CobolIntrinsics.Factorial);
        internal const string FactorialDec = nameof(CobolIntrinsics.FactorialDec);
        internal const string FindString = nameof(CobolIntrinsics.FindString);
        internal const string Floor = nameof(CobolIntrinsics.Floor);
        internal const string FloorDec = nameof(CobolIntrinsics.FloorDec);
        internal const string FloorExact = nameof(CobolIntrinsics.FloorExact);
        internal const string FloorReal = nameof(CobolIntrinsics.FloorReal);
        internal const string FloorWide = nameof(CobolIntrinsics.FloorWide);
        internal const string FractionPart = nameof(CobolIntrinsics.FractionPart);
        internal const string FractionPartDec = nameof(CobolIntrinsics.FractionPartDec);
        internal const string FractionPartExact = nameof(CobolIntrinsics.FractionPartExact);
        internal const string FractionPartReal = nameof(CobolIntrinsics.FractionPartReal);
        internal const string FractionPartU = nameof(CobolIntrinsics.FractionPartU);
        internal const string FractionPartWide = nameof(CobolIntrinsics.FractionPartWide);
        internal const string FromDouble = nameof(CobolIntrinsics.FromDouble);
        internal const string IntegerOfBoolean = nameof(CobolIntrinsics.IntegerOfBoolean);
        internal const string IntegerPartU = nameof(CobolIntrinsics.IntegerPartU);
        internal const string Length = nameof(CobolIntrinsics.Length);
        internal const string Log = nameof(CobolIntrinsics.Log);
        internal const string LogWide = nameof(CobolIntrinsics.LogWide);
        internal const string Log10 = nameof(CobolIntrinsics.Log10);
        internal const string Log10Wide = nameof(CobolIntrinsics.Log10Wide);
        internal const string LowerCase = nameof(CobolIntrinsics.LowerCase);
        internal const string MaxAt = nameof(CobolIntrinsics.MaxAt);
        internal const string MaxDec = nameof(CobolIntrinsics.MaxDec);
        internal const string MaxExact = nameof(CobolIntrinsics.MaxExact);
        internal const string MaxReal = nameof(CobolIntrinsics.MaxReal);
        internal const string MaxString = nameof(CobolIntrinsics.MaxString);
        internal const string MaxWide = nameof(CobolIntrinsics.MaxWide);
        internal const string MeanDec = nameof(CobolIntrinsics.MeanDec);
        internal const string MeanExact = nameof(CobolIntrinsics.MeanExact);
        internal const string MeanReal = nameof(CobolIntrinsics.MeanReal);
        internal const string MeanWide = nameof(CobolIntrinsics.MeanWide);
        internal const string MedianDec = nameof(CobolIntrinsics.MedianDec);
        internal const string MedianExact = nameof(CobolIntrinsics.MedianExact);
        internal const string MedianReal = nameof(CobolIntrinsics.MedianReal);
        internal const string MedianScaled = nameof(CobolIntrinsics.MedianScaled);
        internal const string MedianWhole = nameof(CobolIntrinsics.MedianWhole);
        internal const string MedianWide = nameof(CobolIntrinsics.MedianWide);
        internal const string MidrangeDec = nameof(CobolIntrinsics.MidrangeDec);
        internal const string MidrangeExact = nameof(CobolIntrinsics.MidrangeExact);
        internal const string MidrangeReal = nameof(CobolIntrinsics.MidrangeReal);
        internal const string MidrangeScaled = nameof(CobolIntrinsics.MidrangeScaled);
        internal const string MidrangeWhole = nameof(CobolIntrinsics.MidrangeWhole);
        internal const string MidrangeWide = nameof(CobolIntrinsics.MidrangeWide);
        internal const string MinAt = nameof(CobolIntrinsics.MinAt);
        internal const string MinDec = nameof(CobolIntrinsics.MinDec);
        internal const string MinExact = nameof(CobolIntrinsics.MinExact);
        internal const string MinReal = nameof(CobolIntrinsics.MinReal);
        internal const string MinString = nameof(CobolIntrinsics.MinString);
        internal const string MinWide = nameof(CobolIntrinsics.MinWide);
        internal const string ModDec = nameof(CobolIntrinsics.ModDec);
        internal const string ModExact = nameof(CobolIntrinsics.ModExact);
        internal const string ModScaled = nameof(CobolIntrinsics.ModScaled);
        internal const string ModWide = nameof(CobolIntrinsics.ModWide);
        internal const string NationalOf = nameof(CobolIntrinsics.NationalOf);
        internal const string NumvalCDec = nameof(CobolIntrinsics.NumvalCDec);
        internal const string NumvalCLocaleDec = nameof(CobolIntrinsics.NumvalCLocaleDec);
        internal const string NumvalDec = nameof(CobolIntrinsics.NumvalDec);
        internal const string NumvalFDec = nameof(CobolIntrinsics.NumvalFDec);
        internal const string Ord = nameof(CobolIntrinsics.Ord);
        internal const string OrdMaxAt = nameof(CobolIntrinsics.OrdMaxAt);
        internal const string OrdMaxDec = nameof(CobolIntrinsics.OrdMaxDec);
        internal const string OrdMaxExact = nameof(CobolIntrinsics.OrdMaxExact);
        internal const string OrdMaxReal = nameof(CobolIntrinsics.OrdMaxReal);
        internal const string OrdMaxString = nameof(CobolIntrinsics.OrdMaxString);
        internal const string OrdMaxWide = nameof(CobolIntrinsics.OrdMaxWide);
        internal const string OrdMinAt = nameof(CobolIntrinsics.OrdMinAt);
        internal const string OrdMinDec = nameof(CobolIntrinsics.OrdMinDec);
        internal const string OrdMinExact = nameof(CobolIntrinsics.OrdMinExact);
        internal const string OrdMinReal = nameof(CobolIntrinsics.OrdMinReal);
        internal const string OrdMinString = nameof(CobolIntrinsics.OrdMinString);
        internal const string OrdMinWide = nameof(CobolIntrinsics.OrdMinWide);
        internal const string Pi = nameof(CobolIntrinsics.Pi);
        internal const string PresentValue = nameof(CobolIntrinsics.PresentValue);
        internal const string PresentValueBase = nameof(CobolIntrinsics.PresentValueBase);
        internal const string PresentValueDec = nameof(CobolIntrinsics.PresentValueDec);
        internal const string PresentValueExact = nameof(CobolIntrinsics.PresentValueExact);
        internal const string Random = nameof(CobolIntrinsics.Random);
        internal const string RangeDec = nameof(CobolIntrinsics.RangeDec);
        internal const string RangeExact = nameof(CobolIntrinsics.RangeExact);
        internal const string RangeReal = nameof(CobolIntrinsics.RangeReal);
        internal const string RangeScaled = nameof(CobolIntrinsics.RangeScaled);
        internal const string RangeWhole = nameof(CobolIntrinsics.RangeWhole);
        internal const string RangeWide = nameof(CobolIntrinsics.RangeWide);
        internal const string RealResult = nameof(CobolIntrinsics.RealResult);
        internal const string RemDec = nameof(CobolIntrinsics.RemDec);
        internal const string RemExact = nameof(CobolIntrinsics.RemExact);
        internal const string RemReal = nameof(CobolIntrinsics.RemReal);
        internal const string RemScaled = nameof(CobolIntrinsics.RemScaled);
        internal const string RemWide = nameof(CobolIntrinsics.RemWide);
        internal const string Reverse = nameof(CobolIntrinsics.Reverse);
        internal const string SignDec = nameof(CobolIntrinsics.SignDec);
        internal const string SignExact = nameof(CobolIntrinsics.SignExact);
        internal const string SignOf = nameof(CobolIntrinsics.SignOf);
        internal const string SignOfReal = nameof(CobolIntrinsics.SignOfReal);
        internal const string SignOfU = nameof(CobolIntrinsics.SignOfU);
        internal const string SignWide = nameof(CobolIntrinsics.SignWide);
        internal const string Sin = nameof(CobolIntrinsics.Sin);
        internal const string SinWide = nameof(CobolIntrinsics.SinWide);
        internal const string Sqrt = nameof(CobolIntrinsics.Sqrt);
        internal const string SqrtDec = nameof(CobolIntrinsics.SqrtDec);
        internal const string StandardCompare = nameof(CobolIntrinsics.StandardCompare);
        internal const string StandardDeviation = nameof(CobolIntrinsics.StandardDeviation);
        internal const string StdDevDec = nameof(CobolIntrinsics.StdDevDec);
        internal const string StdDevExact = nameof(CobolIntrinsics.StdDevExact);
        internal const string Substitute = nameof(CobolIntrinsics.Substitute);
        internal const string SubstituteFlat = nameof(CobolIntrinsics.SubstituteFlat);
        internal const string SumDec = nameof(CobolIntrinsics.SumDec);
        internal const string SumExact = nameof(CobolIntrinsics.SumExact);
        internal const string SumReal = nameof(CobolIntrinsics.SumReal);
        internal const string SumScaled = nameof(CobolIntrinsics.SumScaled);
        internal const string SumWhole = nameof(CobolIntrinsics.SumWhole);
        internal const string SumWide = nameof(CobolIntrinsics.SumWide);
        internal const string Tan = nameof(CobolIntrinsics.Tan);
        internal const string TanWide = nameof(CobolIntrinsics.TanWide);
        internal const string TestNumval = nameof(CobolIntrinsics.TestNumval);
        internal const string TestNumvalC = nameof(CobolIntrinsics.TestNumvalC);
        internal const string TestNumvalCLocale = nameof(CobolIntrinsics.TestNumvalCLocale);
        internal const string TestNumvalF = nameof(CobolIntrinsics.TestNumvalF);
        internal const string Trim = nameof(CobolIntrinsics.Trim);
        internal const string TruncDec = nameof(CobolIntrinsics.TruncDec);
        internal const string Truncate = nameof(CobolIntrinsics.Truncate);
        internal const string TruncateExact = nameof(CobolIntrinsics.TruncateExact);
        internal const string TruncateReal = nameof(CobolIntrinsics.TruncateReal);
        internal const string TruncateWide = nameof(CobolIntrinsics.TruncateWide);
        internal const string UpperCase = nameof(CobolIntrinsics.UpperCase);
        internal const string Variance = nameof(CobolIntrinsics.Variance);
        internal const string VarianceDec = nameof(CobolIntrinsics.VarianceDec);
        internal const string VarianceExact = nameof(CobolIntrinsics.VarianceExact);
    }

    /// <summary>The names of the <c>CobolDate</c> bodies (the date and time family) <c>IntrinsicRenderer</c> emits, each anchored here (kb/Work PB2627).</summary>
    internal static class DateBody
    {
        internal const string CombinedDatetime = nameof(CobolDate.CombinedDatetime);
        internal const string CombinedDatetimeDec = nameof(CobolDate.CombinedDatetimeDec);
        internal const string CurrentDate = nameof(CobolDate.CurrentDate);
        internal const string DateOfInteger = nameof(CobolDate.DateOfInteger);
        internal const string DateToYyyymmdd = nameof(CobolDate.DateToYyyymmdd);
        internal const string DayOfInteger = nameof(CobolDate.DayOfInteger);
        internal const string DayToYyyyddd = nameof(CobolDate.DayToYyyyddd);
        internal const string FormattedCurrentDate = nameof(CobolDate.FormattedCurrentDate);
        internal const string FormattedDate = nameof(CobolDate.FormattedDate);
        internal const string FormattedDatetime = nameof(CobolDate.FormattedDatetime);
        internal const string FormattedTime = nameof(CobolDate.FormattedTime);
        internal const string IntegerOfDate = nameof(CobolDate.IntegerOfDate);
        internal const string IntegerOfDay = nameof(CobolDate.IntegerOfDay);
        internal const string IntegerOfFormattedDate = nameof(CobolDate.IntegerOfFormattedDate);
        internal const string SecondsFromFormattedTime = nameof(CobolDate.SecondsFromFormattedTime);
        internal const string SecondsPastMidnight = nameof(CobolDate.SecondsPastMidnight);
        internal const string TestDateYyyymmdd = nameof(CobolDate.TestDateYyyymmdd);
        internal const string TestDayYyyyddd = nameof(CobolDate.TestDayYyyyddd);
        internal const string TestFormattedDatetime = nameof(CobolDate.TestFormattedDatetime);
        internal const string YearToYyyy = nameof(CobolDate.YearToYyyy);
    }

    /// <summary>The names of the <c>CobolLocale</c> bodies (the LOCALE functions and the locale case maps) <c>IntrinsicRenderer</c> emits, each anchored here (kb/Work PB2627).</summary>
    internal static class LocaleBody
    {
        internal const string Compare = nameof(CobolLocale.Compare);
        internal const string Date = nameof(CobolLocale.Date);
        internal const string LowerCase = nameof(CobolLocale.LowerCase);
        internal const string Time = nameof(CobolLocale.Time);
        internal const string TimeFromSeconds = nameof(CobolLocale.TimeFromSeconds);
        internal const string UpperCase = nameof(CobolLocale.UpperCase);
    }

    /// <summary>The names of the <c>EcFunctions</c> reads (the last-exception functions) <c>IntrinsicRenderer</c> emits, each anchored here (kb/Work PB2627).</summary>
    internal static class EcBody
    {
        internal const string File = nameof(Runtime.EcFunctions.File);
        internal const string FileN = nameof(Runtime.EcFunctions.FileN);
        internal const string Location = nameof(Runtime.EcFunctions.Location);
        internal const string LocationN = nameof(Runtime.EcFunctions.LocationN);
        internal const string Statement = nameof(Runtime.EcFunctions.Statement);
        internal const string Status = nameof(Runtime.EcFunctions.Status);
    }

    /// <summary>A <c>CobolIntrinsics</c> call. <paramref name="method"/> is an <see cref="IntrinsicBody"/> constant (kb/Work PB2627), so a
    /// renamed member and the TYPE both break the build here.</summary>
    public static string Intrinsic(string method, string args) =>
        $"{nameof(CobolIntrinsics)}.{method}({args})";

    /// <summary>A <c>CobolLocale</c> call (the §2023:15.51–§2023:15.54 LOCALE functions; kb/Work PB64 T4 — same catalog-name discipline).</summary>
    public static string LocaleFn(string method, string args) =>
        $"{nameof(CobolLocale)}.{method}({args})";

    /// <summary>A <c>CobolDate</c> call (the §15 date/time family — same catalog-name discipline).</summary>
    public static string DateFn(string method, string args) =>
        $"{nameof(CobolDate)}.{method}({args})";

    /// <summary>The membership-preserving landing of a FLOAT or SDIDI seconds argument into the formatted-time
    /// family's (unscaled, scale) pair — <c>CobolDate.SecondsOfReal</c> / <c>SecondsOfDec</c> (kb/Work PB1379): both
    /// round toward negative infinity so the §2023:7.3.17.4 floor screen sees a negative value as negative.</summary>
    public static string SecondsLanding(string value, bool dec) =>
        $"{nameof(CobolDate)}.{(dec ? nameof(CobolDate.SecondsOfDec) : nameof(CobolDate.SecondsOfReal))}({value})";

    /// <summary>A last-exception interrogation read (§2023:15.28–15.33) — <c>EcFunctions.{method}(args)</c>.</summary>
    public static string EcFn(string method, string args = "") =>
        $"{nameof(Runtime.EcFunctions)}.{method}({args})";

    /// <summary>The predefined object reference EXCEPTION-OBJECT (ISO §2023:8.4.3.6.4 GR1/GR2 — "the current
    /// exception object", one instance per run unit), read from the run unit's ONE exception state.
    /// <para>⛔ FULLY QUALIFIED, AND THAT IS THE FIX RATHER THAN THE STYLE (kb/Work PB922). Every other
    /// <c>ExceptionState</c> emission is reachable only when the EC model is active or a class exists, which is
    /// exactly when <c>ProgramEmitter</c> writes <c>using WiseOwl.Cobol.Runtime.Exceptions;</c> — but a reference to
    /// this register needs NEITHER: <c>SET U TO EXCEPTION-OBJECT</c> in a declarative-free, class-free program
    /// emitted a bare <c>ExceptionState.ExceptionObject</c> and the backend failed with CS0103 on generated C#
    /// the user cannot see. Qualifying the name here makes the emission independent of the conditional using,
    /// and keeps the zero-scaffolding invariant (SSOT §18.16) intact for programs that reference nothing.</para></summary>
    public static string ExceptionObjectRead { get; } =
        $"global::WiseOwl.Cobol.Runtime.Exceptions.{nameof(Runtime.Exceptions.ExceptionState)}"
        + $".{nameof(Runtime.Exceptions.ExceptionState.ExceptionObject)}";

    /// <summary>The run unit's module stack, resolved once per activation — <c>CobolModule.Stack</c>. A METHOD
    /// activation pushes its frame through it INSIDE the method body (ISO §2023:15.65.4 RV5 — "This may be by a CALL
    /// statement, an INVOKE statement, a function reference, or an inline invocation"; fix-queue PB36), never at
    /// an INVOKE site, because a method is reached by several paths — a typed direct call, the universal
    /// <c>__CobolInvoke</c> switch, an inline invocation.</summary>
    public static string ModuleStack() => $"{nameof(CobolModule)}.{nameof(CobolModule.Stack)}";

    /// <summary>A method activation's resource check (ISO §2023:14.9.23.4 GR7b; kb/Work PB2659) — the head of every method
    /// body that executes statements: <c>ActivationStack.RequireForMethod("M", "C")</c>, EC-OO-METHOD when the stack the
    /// activation needs is not available. <paramref name="methodLiteral"/> and <paramref name="classLiteral"/> are C#
    /// string literals.</summary>
    public static string MethodActivationResources(string methodLiteral, string classLiteral) =>
        $"{nameof(ActivationStack)}.{nameof(ActivationStack.RequireForMethod)}({methodLiteral}, {classLiteral})";


    /// <summary>FUNCTION MODULE-NAME's runtime read (§2023:15.65) — <c>CobolModule.Name(ModuleNameKeyword.X)</c>, the member named
    /// (kb/Work PB2742).</summary>
    public static string ModuleNameFn(ModuleNameKeyword keyword) =>
        $"{nameof(CobolModule)}.{nameof(CobolModule.Name)}({nameof(ModuleNameKeyword)}.{keyword})";

    /// <summary>The SDIDI lane's subsidiary quotient (§2023:14.9.12.4 GR6c, kb/Work PB3017, PB3975) - the SDIDI quotient truncated
    /// at the GIVING receiver's scale.</summary>
    public static string DecSubsidiaryQuotient(string quotient, int scale) =>
        $"{nameof(CobolDec)}.{nameof(CobolDec.SubsidiaryQuotient)}({quotient}, {scale})";

    /// <summary>The subsidiary quotient (§2023:14.9.12.4 GR6c, kb/Work PB2923) of a FLOATING-POINT numeric-edited identifier-3: the
    /// SDIDI quotient as that item holds it under truncation, <c>CobolEdit.TruncateToFloatShape</c> -
    /// <paramref name="cfgArgs"/> is <c>EmitContext.EditCfg</c>, as for the item's store.</summary>
    public static string EditTruncateToFloatShape(PicInfo pic, string quotient, string cfgArgs) =>
        $"{nameof(CobolEdit)}.{nameof(CobolEdit.TruncateToFloatShape)}({quotient}, {Emit.EmitText.CsLiteral(pic.EditMask!)}{cfgArgs})";

    /// <summary>The COMPILE-TIME WHEN-COMPILED stamp format (a typed passthrough like <see cref="EditCompose"/>):
    /// the §2023:15.99.3 RV2 compilation timestamp is baked as a constant with the SAME runtime formatter the
    /// generated CURRENT-DATE call uses.</summary>
    public static string DateFormat21(DateTimeOffset t) => CobolDate.Format21(t);

    /// <summary>The COMPILE-TIME fractional-second count of a literal time format (§2023:15.79 — the result scale
    /// is format-derived at compile time), through the ONE runtime format analyzer.</summary>
    public static int DateFormatFractionDigits(string format) => CobolDate.FormatFractionDigits(format);

    /// <summary>ISO §2023:13.18.8.4 GR3's content test over an operand's image — <c>CobolEdit.IsBlanked</c>.</summary>
    public static string EditIsBlanked(string read) => $"{nameof(CobolEdit)}.{nameof(CobolEdit.IsBlanked)}({read})";

    /// <summary>The COMPILE-TIME edited-image composition (a typed passthrough): a numeric literal VALUE on a
    /// numeric-edited item bakes its edited image as a constant (ISO §2023:13.18.63.3 SR6) with the SAME runtime
    /// editor the generated code calls.</summary>
    public static string EditCompose(Int128 value, int valueScale, string picture, bool blankWhenZero, string? currencyString,
        bool commaMode, IReadOnlyList<CobolEdit.EditRule>? edits = null) =>
        CobolEdit.Format(value, valueScale, picture, blankWhenZero, '$', commaMode, edits?.ToArray(), currencyString);

    // ── The expression and condition renderers' runtime names (kb/Work PB2302, step 1 of the RuntimeApi extract): every name
    //    NumericRenderer, ConditionRenderer and OperandText wrote out for themselves, so RuntimeApiGuardTests holds them at zero.
    //    A member that answers at COMPILE time calls the runtime (so a runtime change of the rule is the compiler's too); every
    //    other one returns the emitted text.

    /// <summary>⚠ COMPILE TIME: the fraction digits of the exact decimal value <paramref name="significand"/> x 10^<paramref name="exp10"/>
    /// (<c>CobolDec.FractionDigits</c>) - a floating-point literal's precision, which the decimal lane carries (kb/Work PB4641).</summary>
    public static int DecFractionDigitsOf(Int128 significand, int exp10) => CobolDec.FractionDigits(new CobolDec(significand, exp10));

    /// <summary>The standard intermediate data item's digits (<c>CobolDec.SidiDigits</c>, §2002:8.8.1.3.1): the operand bound past
    /// which a fixed-point operand is cut to the SIDI.</summary>
    public const int DecSidiDigits = CobolDec.SidiDigits;

    /// <summary>The decimal lane's dyadic operation for the arithmetic operator <paramref name="op"/> (<c>CobolDec.Add</c>,
    /// <c>Sub</c>, <c>Mul</c>, <c>Div</c>) under the intermediate rounding <paramref name="modeExpr"/>.</summary>
    public static string DecDyadic(string op, string left, string right, string modeExpr) => op switch
    {
        "+" => $"{nameof(CobolDec)}.{nameof(CobolDec.Add)}({left}, {right}, {modeExpr})",
        "-" => $"{nameof(CobolDec)}.{nameof(CobolDec.Sub)}({left}, {right}, {modeExpr})",
        "*" => $"{nameof(CobolDec)}.{nameof(CobolDec.Mul)}({left}, {right}, {modeExpr})",
        "/" => $"{nameof(CobolDec)}.{nameof(CobolDec.Div)}({left}, {right}, {modeExpr})",
        _ => throw new ArgumentException($"no decimal operator '{op}'", nameof(op)),
    };

    /// <summary>The three-way comparison of two decimal-lane values (<c>CobolDec.Compare</c>).</summary>
    public static string DecCompare(string left, string right) => $"{nameof(CobolDec)}.{nameof(CobolDec.Compare)}({left}, {right})";

    /// <summary>A binary64 dyadic operation (ISO §2023:8.8.1.3, native arithmetic): with <paramref name="taken"/> null, the bare IEEE
    /// operator for a sum, difference or product and <c>CobolFloat.Div</c> for a quotient (a zero divisor is a size error whether
    /// or not checking is enabled, kb/Work PB1605); with the checks taken, <c>CobolFloat.AddChecked</c>, <c>SubChecked</c>,
    /// <c>MulChecked</c> or <c>DivChecked</c>.</summary>
    public static string FloatBinary(string op, string x, string y, string? taken)
    {
        string? fn = (op, taken is not null) switch
        {
            ("/", false) => nameof(CobolFloat.Div),
            ("+" or "-" or "*", false) => null,
            ("+", true) => nameof(CobolFloat.AddChecked),
            ("-", true) => nameof(CobolFloat.SubChecked),
            ("*", true) => nameof(CobolFloat.MulChecked),
            ("/", true) => nameof(CobolFloat.DivChecked),
            _ => throw new InvalidOperationException($"no binary64 operator '{op}'"),
        };
        return fn is null ? $"({x} {op} {y})" : $"{nameof(CobolFloat)}.{fn}({x}, {y}{(taken is null ? "" : ", " + taken)})";
    }

    /// <summary>⚠ COMPILE TIME: the working scale of a nested native quotient (<c>CobolNum.NestedQuotientScale</c>).</summary>
    public static int NumNestedQuotientScale(int receiverScale, int precision) => CobolNum.NestedQuotientScale(receiverScale, precision);

    /// <summary>A scaled-lane sum or difference checked for overflow at the Int128 boundary (<c>CobolNum.AddChecked</c>,
    /// <c>SubChecked</c>; ISO §2023:14.7.5 case 5).</summary>
    public static string NumAddOrSubChecked(string op, string left, string right, string taken) =>
        $"{nameof(CobolNum)}.{(op == "+" ? nameof(CobolNum.AddChecked) : nameof(CobolNum.SubChecked))}({left}, {right}, {taken})";

    /// <summary>The unsigned DISPLAY image of an unsigned 128-bit value (<c>CobolNum.FormatUnsignedDisplayU</c>), the
    /// <see cref="NumFormatUnsignedDisplay"/> of an unsigned-wide carrier.</summary>
    public static string NumFormatUnsignedDisplayU(string value, int digits) =>
        $"{nameof(CobolNum)}.{nameof(CobolNum.FormatUnsignedDisplayU)}({value}, {digits})";

    /// <summary>⚠ COMPILE TIME: the digits-only characters a numeric literal sends to a group (<c>CobolNum.GroupDigits</c>;
    /// <see cref="NumGroupDigits"/> is the run-time spelling).</summary>
    public static string NumGroupDigitsOf(string literalText) => CobolNum.GroupDigits(literalText);

    /// <summary>The LINAGE-COUNTER of a file connector (<c>CobolFile.LinageCounter</c>; ISO §2023:8.4.3.14.4 GR1).</summary>
    public static string FileLinageCounter(string fileKey) => $"{nameof(CobolFile)}.{nameof(CobolFile.LinageCounter)}({fileKey})";

    /// <summary>The de-editing of a numeric-edited sender to its value at the mask's scale (<c>CobolEdit.DeEdit</c>; ISO
    /// §2023:14.9.25.4 GR5), or of a floating-point edited one to its exact decimal value (<c>CobolEdit.DeEditFloat</c>).
    /// <paramref name="editConfig"/> is the trailing edit-configuration arguments, possibly empty.</summary>
    public static string EditDeEdit(bool floatEdited, string read, string maskLiteral, string editConfig, bool blankWhenZero) =>
        $"{nameof(CobolEdit)}.{(floatEdited ? nameof(CobolEdit.DeEditFloat) : nameof(CobolEdit.DeEdit))}({read}, {maskLiteral}{editConfig}"
        + $"{(blankWhenZero ? ", blankWhenZero: true" : "")})";

    /// <summary>A simple boolean condition's truth (<c>CobolBool.IsTrue</c>; ISO §2023:8.8.4.3.4 GR1).</summary>
    public static string BoolIsTrue(string value) => $"{nameof(CobolBool)}.{nameof(CobolBool.IsTrue)}({value})";

    /// <summary>The equality of two boolean values (<c>CobolBool.Equal</c>; ISO §2023:8.8.4.2.8).</summary>
    public static string BoolEqual(string left, string right) => $"{nameof(CobolBool)}.{nameof(CobolBool.Equal)}({left}, {right})";

    /// <summary>A user-defined class condition (<c>CobolClass.IsInClass</c>; ISO §2023:8.8.4.4).</summary>
    public static string ClassIsInClass(string operand, string membersLiteral) =>
        $"{nameof(CobolClass)}.{nameof(CobolClass.IsInClass)}({operand}, {membersLiteral})";

    /// <summary>The NUMERIC class test of a non-numeric operand (<c>CobolClass.IsNumeric</c>; ISO §2023:8.8.4.4.4 GR3).</summary>
    public static string ClassIsNumeric(string operand) => $"{nameof(CobolClass)}.{nameof(CobolClass.IsNumeric)}({operand})";

    /// <summary>The ALPHABETIC class test (<c>CobolClass.IsAlphabetic</c>; ISO §2023:8.8.4.4.4 GR3). <paramref name="classification"/>
    /// is the trailing classification argument, possibly empty.</summary>
    public static string ClassIsAlphabetic(string operand, string classification) =>
        $"{nameof(CobolClass)}.{nameof(CobolClass.IsAlphabetic)}({operand}{classification})";

    /// <summary>The ALPHABETIC-UPPER class test (<c>CobolClass.IsAlphabeticUpper</c>; ISO §2023:8.8.4.4.4 GR3).</summary>
    public static string ClassIsAlphabeticUpper(string operand, string classification) =>
        $"{nameof(CobolClass)}.{nameof(CobolClass.IsAlphabeticUpper)}({operand}{classification})";

    /// <summary>The ALPHABETIC-LOWER class test (<c>CobolClass.IsAlphabeticLower</c>; ISO §2023:8.8.4.4.4 GR3).</summary>
    public static string ClassIsAlphabeticLower(string operand, string classification) =>
        $"{nameof(CobolClass)}.{nameof(CobolClass.IsAlphabeticLower)}({operand}{classification})";
    /// <summary>⛔ THE MEMBER ANCHORS OF EMITTED TEXT (kb/Work PB6373; DESIGN-architecture-review §8.3 (9)): one constant per
    /// runtime member an emitter spells into the C# it writes, <c>Type.Member</c>, built from <c>nameof</c> so that a runtime
    /// rename breaks THIS file at compile time instead of every compiled program at Roslyn time. An emitter writes
    /// <c>{RuntimeApi.Access.ExceptionStateSet}(…)</c> where it once wrote <c>ExceptionState.Set(…)</c>, and the text it
    /// emits is the same. <c>RuntimeApiGuardTests</c> counts every runtime type name (read from the runtime assembly, not
    /// by a <c>Cobol</c> prefix) in a CodeGen file's string literals, so a new bare one fails there.</summary>
    public static class Access
    {
        public const string AcceptSourceDate = $"{nameof(AcceptSource)}.{nameof(AcceptSource.Date)}";
        public const string AcceptSourceDateYYYYMMDD = $"{nameof(AcceptSource)}.{nameof(AcceptSource.DateYYYYMMDD)}";
        public const string AcceptSourceDay = $"{nameof(AcceptSource)}.{nameof(AcceptSource.Day)}";
        public const string AcceptSourceDayOfWeek = $"{nameof(AcceptSource)}.{nameof(AcceptSource.DayOfWeek)}";
        public const string AcceptSourceDayYYYYDDD = $"{nameof(AcceptSource)}.{nameof(AcceptSource.DayYYYYDDD)}";
        public const string AcceptSourceDevice = $"{nameof(AcceptSource)}.{nameof(AcceptSource.Device)}";
        public const string AcceptSourceDeviceBoolean = $"{nameof(AcceptSource)}.{nameof(AcceptSource.DeviceBoolean)}";
        public const string AcceptSourceDeviceFloat = $"{nameof(AcceptSource)}.{nameof(AcceptSource.DeviceFloat)}";
        public const string AcceptSourceTime = $"{nameof(AcceptSource)}.{nameof(AcceptSource.Time)}";

        public const string CharacterClassificationNone = $"{nameof(CharacterClassification)}.{nameof(CharacterClassification.None)}";
        public const string CharacterClassificationResolve = $"{nameof(CharacterClassification)}.{nameof(CharacterClassification.Resolve)}";

        public const string DebugCauseStartProgram = $"{nameof(DebugCause)}.{nameof(DebugCause.StartProgram)}";
        public const string DebugCauseTransfer = $"{nameof(DebugCause)}.{nameof(DebugCause.Transfer)}";
        public const string DebugCauseUseProcedure = $"{nameof(DebugCause)}.{nameof(DebugCause.UseProcedure)}";

        public const string DispatchResultForHandledWarning = $"{nameof(DispatchResult)}.{nameof(DispatchResult.ForHandledWarning)}";
        public const string DispatchResultHandledNonfatal = $"{nameof(DispatchResult)}.{nameof(DispatchResult.HandledNonfatal)}";
        public const string DispatchResultIsTransfer = $"{nameof(DispatchResult)}.{nameof(DispatchResult.IsTransfer)}";
        public const string DispatchResultNoHandler = $"{nameof(DispatchResult)}.{nameof(DispatchResult.NoHandler)}";
        public const string DispatchResultNormal = $"{nameof(DispatchResult)}.{nameof(DispatchResult.Normal)}";
        public const string DispatchResultNotNormal = $"{nameof(DispatchResult)}.{nameof(DispatchResult.NotNormal)}";
        public const string DispatchResultRanAHandler = $"{nameof(DispatchResult)}.{nameof(DispatchResult.RanAHandler)}";
        public const string DispatchResultResumeNext = $"{nameof(DispatchResult)}.{nameof(DispatchResult.ResumeNext)}";
        public const string DispatchResultSuppressesFatal = $"{nameof(DispatchResult)}.{nameof(DispatchResult.SuppressesFatal)}";
        public const string DispatchResultTerminatesSortMerge = $"{nameof(DispatchResult)}.{nameof(DispatchResult.TerminatesSortMerge)}";

        public const string ElementReturnReturned = $"{nameof(ElementReturn)}.{nameof(ElementReturn.Returned)}";

        public const string ExceptionCatalogIoBit = $"{nameof(ExceptionCatalog)}.{nameof(ExceptionCatalog.IoBit)}";
        public const string ExceptionCatalogIsEndOfPage = $"{nameof(ExceptionCatalog)}.{nameof(ExceptionCatalog.IsEndOfPage)}";
        public const string ExceptionCatalogIsFatalIoStatus = $"{nameof(ExceptionCatalog)}.{nameof(ExceptionCatalog.IsFatalIoStatus)}";
        public const string ExceptionCatalogIsIoName = $"{nameof(ExceptionCatalog)}.{nameof(ExceptionCatalog.IsIoName)}";
        public const string ExceptionCatalogUnderLevel2 = $"{nameof(ExceptionCatalog)}.{nameof(ExceptionCatalog.UnderLevel2)}";

        public const string ExceptionStateClear = $"{nameof(ExceptionState)}.{nameof(ExceptionState.Clear)}";
        public const string ExceptionStateConvertObjectPropagationToNamed = $"{nameof(ExceptionState)}.{nameof(ExceptionState.ConvertObjectPropagationToNamed)}";
        public const string ExceptionStateDataIncompatibleDeferBegin = $"{nameof(ExceptionState)}.{nameof(ExceptionState.DataIncompatibleDeferBegin)}";
        public const string ExceptionStateDataIncompatibleDeferEnd = $"{nameof(ExceptionState)}.{nameof(ExceptionState.DataIncompatibleDeferEnd)}";
        public const string ExceptionStateDataIncompatibleError = $"{nameof(ExceptionState)}.{nameof(ExceptionState.DataIncompatibleError)}";
        public const string ExceptionStateDeclarativeNotNormal = $"{nameof(ExceptionState)}.{nameof(ExceptionState.DeclarativeNotNormal)}";
        public const string ExceptionStateEnterDeclarative = $"{nameof(ExceptionState)}.{nameof(ExceptionState.EnterDeclarative)}";
        public const string ExceptionStateEnterStatement = $"{nameof(ExceptionState)}.{nameof(ExceptionState.EnterStatement)}";
        public const string ExceptionStateExceptionObject = $"{nameof(ExceptionState)}.{nameof(ExceptionState.ExceptionObject)}";
        public const string ExceptionStateExitStatement = $"{nameof(ExceptionState)}.{nameof(ExceptionState.ExitStatement)}";
        public const string ExceptionStateFlowGlobalExitError = $"{nameof(ExceptionState)}.{nameof(ExceptionState.FlowGlobalExitError)}";
        public const string ExceptionStateFlowGlobalGobackError = $"{nameof(ExceptionState)}.{nameof(ExceptionState.FlowGlobalGobackError)}";
        public const string ExceptionStateFlowUseError = $"{nameof(ExceptionState)}.{nameof(ExceptionState.FlowUseError)}";
        public const string ExceptionStateLastStatement = $"{nameof(ExceptionState)}.{nameof(ExceptionState.LastStatement)}";
        public const string ExceptionStateLeaveDeclarative = $"{nameof(ExceptionState)}.{nameof(ExceptionState.LeaveDeclarative)}";
        public const string ExceptionStateMarkDeclarativesNotNormal = $"{nameof(ExceptionState)}.{nameof(ExceptionState.MarkDeclarativesNotNormal)}";
        public const string ExceptionStateOoUniversalChecking = $"{nameof(ExceptionState)}.{nameof(ExceptionState.OoUniversalChecking)}";
        public const string ExceptionStatePerformVaryingIndexError = $"{nameof(ExceptionState)}.{nameof(ExceptionState.PerformVaryingIndexError)}";
        public const string ExceptionStatePopPerformFrame = $"{nameof(ExceptionState)}.{nameof(ExceptionState.PopPerformFrame)}";
        public const string ExceptionStatePushAllCheckingOff = $"{nameof(ExceptionState)}.{nameof(ExceptionState.PushAllCheckingOff)}";
        public const string ExceptionStatePushPerformFrame = $"{nameof(ExceptionState)}.{nameof(ExceptionState.PushPerformFrame)}";
        public const string ExceptionStateRaiseNotEnabled = $"{nameof(ExceptionState)}.{nameof(ExceptionState.RaiseNotEnabled)}";
        public const string ExceptionStateRestoreChecking = $"{nameof(ExceptionState)}.{nameof(ExceptionState.RestoreChecking)}";
        public const string ExceptionStateRunTopFrame = $"{nameof(ExceptionState)}.{nameof(ExceptionState.RunTopFrame)}";
        public const string ExceptionStateSaveChecking = $"{nameof(ExceptionState)}.{nameof(ExceptionState.SaveChecking)}";
        public const string ExceptionStateSet = $"{nameof(ExceptionState)}.{nameof(ExceptionState.Set)}";
        public const string ExceptionStateSetIo = $"{nameof(ExceptionState)}.{nameof(ExceptionState.SetIo)}";
        public const string ExceptionStateSetObject = $"{nameof(ExceptionState)}.{nameof(ExceptionState.SetObject)}";
        public const string ExceptionStateSetPropagating = $"{nameof(ExceptionState)}.{nameof(ExceptionState.SetPropagating)}";
        public const string ExceptionStateSetPropagatingLast = $"{nameof(ExceptionState)}.{nameof(ExceptionState.SetPropagatingLast)}";
        public const string ExceptionStateSetPropagatingObject = $"{nameof(ExceptionState)}.{nameof(ExceptionState.SetPropagatingObject)}";
        public const string ExceptionStateStageAutomaticPropagation = $"{nameof(ExceptionState)}.{nameof(ExceptionState.StageAutomaticPropagation)}";
        public const string ExceptionStateTakePropagatedObject = $"{nameof(ExceptionState)}.{nameof(ExceptionState.TakePropagatedObject)}";
        public const string ExceptionStateTakeRaisedPropagation = $"{nameof(ExceptionState)}.{nameof(ExceptionState.TakeRaisedPropagation)}";

        public const string ExternalStoreCell = $"{nameof(ExternalStore)}.{nameof(ExternalStore.Cell)}";
        public const string ExternalStoreDescribe = $"{nameof(ExternalStore)}.{nameof(ExternalStore.Describe)}";
        public const string ExternalStoreDescribeAtMethodActivation = $"{nameof(ExternalStore)}.{nameof(ExternalStore.DescribeAtMethodActivation)}";

        public const string ExternalSwitchesGet = $"{nameof(ExternalSwitches)}.{nameof(ExternalSwitches.Get)}";
        public const string ExternalSwitchesSet = $"{nameof(ExternalSwitches)}.{nameof(ExternalSwitches.Set)}";

        public const string FileLockModeAutomatic = $"{nameof(FileLockMode)}.{nameof(FileLockMode.Automatic)}";
        public const string FileLockModeManual = $"{nameof(FileLockMode)}.{nameof(FileLockMode.Manual)}";
        public const string FileLockModeNone = $"{nameof(FileLockMode)}.{nameof(FileLockMode.None)}";

        public const string FileRecordLockNone = $"{nameof(FileRecordLock)}.{nameof(FileRecordLock.None)}";
        public const string FileRecordLockWithLock = $"{nameof(FileRecordLock)}.{nameof(FileRecordLock.WithLock)}";
        public const string FileRecordLockWithNoLock = $"{nameof(FileRecordLock)}.{nameof(FileRecordLock.WithNoLock)}";

        public const string FileRetryKindForever = $"{nameof(FileRetryKind)}.{nameof(FileRetryKind.Forever)}";
        public const string FileRetryKindNone = $"{nameof(FileRetryKind)}.{nameof(FileRetryKind.None)}";
        public const string FileRetryKindSeconds = $"{nameof(FileRetryKind)}.{nameof(FileRetryKind.Seconds)}";
        public const string FileRetryKindTimes = $"{nameof(FileRetryKind)}.{nameof(FileRetryKind.Times)}";

        public const string FileSharingAllOther = $"{nameof(FileSharing)}.{nameof(FileSharing.AllOther)}";
        public const string FileSharingNoOther = $"{nameof(FileSharing)}.{nameof(FileSharing.NoOther)}";
        public const string FileSharingReadOnly = $"{nameof(FileSharing)}.{nameof(FileSharing.ReadOnly)}";

        public const string FunctionPointerNull = $"{nameof(FunctionPointer)}.{nameof(FunctionPointer.Null)}";
        public const string FunctionPointerSameTarget = $"{nameof(FunctionPointer)}.{nameof(FunctionPointer.SameTarget)}";

        public const string HostLandingDec = $"{nameof(HostLanding)}.{nameof(HostLanding.Dec)}";
        public const string HostLandingDecimal = $"{nameof(HostLanding)}.{nameof(HostLanding.Decimal)}";
        public const string HostLandingInteger = $"{nameof(HostLanding)}.{nameof(HostLanding.Integer)}";
        public const string HostLandingLand = $"{nameof(HostLanding)}.{nameof(HostLanding.Land)}";
        public const string HostLandingLandText = $"{nameof(HostLanding)}.{nameof(HostLanding.LandText)}";
        public const string HostLandingLandVariable = $"{nameof(HostLanding)}.{nameof(HostLanding.LandVariable)}";
        public const string HostLandingLandedOccurrences = $"{nameof(HostLanding)}.{nameof(HostLanding.LandedOccurrences)}";
        public const string HostLandingRequireCapacity = $"{nameof(HostLanding)}.{nameof(HostLanding.RequireCapacity)}";
        public const string HostLandingRequireDistinct = $"{nameof(HostLanding)}.{nameof(HostLanding.RequireDistinct)}";
        public const string HostLandingRequireImage = $"{nameof(HostLanding)}.{nameof(HostLanding.RequireImage)}";
        public const string HostLandingRequireOccurrences = $"{nameof(HostLanding)}.{nameof(HostLanding.RequireOccurrences)}";
        public const string HostLandingTryDec = $"{nameof(HostLanding)}.{nameof(HostLanding.TryDec)}";
        public const string HostLandingTryDecode = $"{nameof(HostLanding)}.{nameof(HostLanding.TryDecode)}";
        public const string HostLandingTryOccurrences = $"{nameof(HostLanding)}.{nameof(HostLanding.TryOccurrences)}";

        public const string ICobolProgramActivate = $"{nameof(ICobolProgram)}.{nameof(ICobolProgram.Activate)}";
        public const string ICobolProgramIsCobol85 = $"{nameof(ICobolProgram)}.{nameof(ICobolProgram.IsCobol85)}";

        public const string INonfatalSelectorNonfatalDispatch = $"{nameof(INonfatalSelector)}.{nameof(INonfatalSelector.NonfatalDispatch)}";

        public const string LocaleCategorySetAll = $"{nameof(LocaleCategorySet)}.{nameof(LocaleCategorySet.All)}";

        public const string LocalePhraseKindNone = $"{nameof(LocalePhraseKind)}.{nameof(LocalePhraseKind.None)}";

        public const string ManagedPointerAt = $"{nameof(ManagedPointer)}.{nameof(ManagedPointer.At)}";
        public const string ManagedPointerNull = $"{nameof(ManagedPointer)}.{nameof(ManagedPointer.Null)}";
        public const string ManagedPointerSameTarget = $"{nameof(ManagedPointer)}.{nameof(ManagedPointer.SameTarget)}";

        public const string MessageTagNull = $"{nameof(MessageTag)}.{nameof(MessageTag.Null)}";
        public const string MessageTagSameParty = $"{nameof(MessageTag)}.{nameof(MessageTag.SameParty)}";

        public const string ModuleStackInstallSelector = nameof(WiseOwl.Cobol.Runtime.ModuleStack.InstallSelector);
        public const string NonfatalSelectorFnNone =$"{nameof(NonfatalSelectorFn)}.{nameof(NonfatalSelectorFn.None)}";

        public const string NotImplementedRun = $"{nameof(NotImplemented)}.{nameof(NotImplemented.Run)}";
        public const string NotImplementedValue = $"{nameof(NotImplemented)}.{nameof(NotImplemented.Value)}";

        public const string NumericByteFormZoned = $"{nameof(NumericByteForm)}.{nameof(NumericByteForm.Zoned)}";

        public const string NumericSignTrailingOverpunch = $"{nameof(NumericSign)}.{nameof(NumericSign.TrailingOverpunch)}";

        public const string NumericTruncationDigitCount = $"{nameof(NumericTruncation)}.{nameof(NumericTruncation.DigitCount)}";

        public const string OpenTapePhraseNone = $"{nameof(OpenTapePhrase)}.{nameof(OpenTapePhrase.None)}";

        public const string ProgramPointerNull = $"{nameof(ProgramPointer)}.{nameof(ProgramPointer.Null)}";
        public const string ProgramPointerSameTarget = $"{nameof(ProgramPointer)}.{nameof(ProgramPointer.SameTarget)}";

        public const string ProgramRegistryAddressNotLocated = $"{nameof(ProgramRegistry)}.{nameof(ProgramRegistry.AddressNotLocated)}";
        public const string ProgramRegistryCallFunctionPointer = $"{nameof(ProgramRegistry)}.{nameof(ProgramRegistry.CallFunctionPointer)}";
        public const string ProgramRegistryCallPointer = $"{nameof(ProgramRegistry)}.{nameof(ProgramRegistry.CallPointer)}";
        public const string ProgramRegistryCallProgram = $"{nameof(ProgramRegistry)}.{nameof(ProgramRegistry.CallProgram)}";
        public const string ProgramRegistryCancel = $"{nameof(ProgramRegistry)}.{nameof(ProgramRegistry.Cancel)}";
        public const string ProgramRegistryEntryOf = $"{nameof(ProgramRegistry)}.{nameof(ProgramRegistry.EntryOf)}";
        public const string ProgramRegistryFunctionAddressOf = $"{nameof(ProgramRegistry)}.{nameof(ProgramRegistry.FunctionAddressOf)}";
        public const string ProgramRegistryFunctionSignatureMatches = $"{nameof(ProgramRegistry)}.{nameof(ProgramRegistry.FunctionSignatureMatches)}";
        public const string ProgramRegistryRegister = $"{nameof(ProgramRegistry)}.{nameof(ProgramRegistry.Register)}";
        public const string ProgramRegistryReset = $"{nameof(ProgramRegistry)}.{nameof(ProgramRegistry.Reset)}";

        public const string RecordFormatKindsNone = $"{nameof(RecordFormatKinds)}.{nameof(RecordFormatKinds.None)}";

        public const string RunUnitCurrent = $"{nameof(RunUnit)}.{nameof(RunUnit.Current)}";

        public const string StorageEndActivationEnded = $"{nameof(StorageEnd)}.{nameof(StorageEnd.ActivationEnded)}";

        public const string WriteAdvanceNone = $"{nameof(WriteAdvance)}.{nameof(WriteAdvance.None)}";
    }
}
