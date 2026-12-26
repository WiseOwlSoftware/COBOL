// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound.Rules;
using WiseOwl.Cobol.Editions.Intrinsics;
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding.Bound;

// ── General operands (DISPLAY / MOVE source / comparison) — render as string or number per context ─────────────

/// <summary>A bound operand usable where either a string image or a numeric value may be required.</summary>
[BoundNode]
public closed record BoundOperand
{
    /// <summary>True when the operand is an EXPRESSION AS WRITTEN - an arithmetic expression with an operator, a unary sign or
    /// enclosing parentheses (§2023:8.8.1.1, "an arithmetic expression enclosed in parentheses"), or a boolean expression enclosed in
    /// parentheses (§2023:8.8.2) - the binder's statement for it, as <see cref="BoundComputedOperand.FunctionValue"/> is for a
    /// function-identifier and <see cref="BoundComputedOperand.CounterRegisterValue"/> for a register.
    /// §2023:8.8.1.2 GR1 makes a parenthesized value "a single operand", not the data item. The expression binder drops grouping
    /// parentheses, so <c>(FUNCTION ABS(I2))</c> and <c>(LINAGE-COUNTER)</c> carry the same tree as the function-identifier and the
    /// register written sole, and <c>(B1)</c> the same field operand as <c>B1</c>; a screen that must tell identifier-1 from an
    /// expression (a class condition's subject, §2023:8.8.4.4.2) asks THIS, never the tree's shape. Set only by
    /// <c>RelationConditionBinder.CompoundOperand</c>, <c>BooleanExpressionBinder.EnclosedBooleanOperand</c> and EVALUATE's boolean-expression
    /// subject (<c>EvaluateSubjectBinder.BindSubjectValue</c>), the wrappers of an expression operand.</summary>
    public bool ExpressionAsWritten { get; init; }

    /// <summary>Where the source writes it (<see cref="WrittenPositions"/>); unset for a node the compiler made.</summary>
    public WrittenAt WrittenAt { get; init; }
}

/// <summary>A non-numeric literal, already decoded to its character value. <paramref name="Category"/> carries
/// the literal's data category — Alphanumeric for a plain <c>"…"</c>, National for <c>N"…"</c> (§2023:8.3.3.5),
/// Boolean for <c>B"…"</c> (§2023:8.3.3.4) — the ONE literal node for all three (feedback_one_mechanism_per_job); the
/// category drives MOVE legality (§2023:14.9.25.3 Table 16), relation-class checks, and store fills.</summary>
public sealed record BoundStringLiteral(string Value) : BoundOperand
{
    /// <summary>The literal's data category (default Alphanumeric — every pre-2002 site is untouched).</summary>
    public PicCategory Category { get; init; } = PicCategory.Alphanumeric;

    /// <summary>⛔ A LITERAL ITS EDITION GATE REFUSES (kb/Work PB7431): a national or boolean literal below COBOL-2002 is no
    /// literal of the edition, refused once by its format gate (<c>LiteralScreen.GateFormat</c>). It has no category a rule
    /// may judge — the literal twin of a refused description (<c>PicInfo.IsRecovery</c>, <c>PicInfo.RefusedByGate</c>) — so
    /// the operand classifiers (<c>OperandClass.OperandCategory</c>, <c>OperandClass.CandidateClasses</c>,
    /// <c>MoveTable16.SenderPosition</c>) answer "not statically decidable" for it, and every rule they serve fails open.
    /// <see cref="Category"/> stays the written one for the storage a generated program would use. Set by
    /// <c>ConcatFolder.StringLiteral</c>, the one constructor from a written literal.</summary>
    public bool IsRefused { get; init; }

    /// <summary>The written literal's content breaks its format (<c>X"GG"</c>, <c>NX"00G1"</c>), so it denotes no value and
    /// <see cref="Value"/> is best-effort: LiteralScreen's report is the one report, and no rule of a value or its length is asked
    /// (<see cref="IsZeroLength"/>, <c>IntrinsicArgumentRules</c>' width predicates).</summary>
    public bool NoValue { get; init; }

    /// <summary>A zero-length literal (§2023:3.178), which a literal that denotes no value is not.</summary>
    public bool IsZeroLength => Value.Length == 0 && !NoValue;
}

/// <summary>A numeric literal operand, kept as raw source text.</summary>
public sealed record BoundNumericLiteral(string Text) : BoundOperand
{
    /// <summary>The binary floating-point carrier whose value the text images, else null: see <see cref="BoundNumLiteral.Carrier"/>.</summary>
    public BinaryFloatCarrier? Carrier { get; init; }

    /// <summary>True when the operand is a FUNCTION-IDENTIFIER's value folded at bind time, not a literal the source
    /// wrote — see <see cref="BoundNumLiteral.FunctionValue"/>. Value-wise it IS the literal (every renderer reads
    /// <see cref="Text"/>, or the value <see cref="Carrier"/> says it images); only the syntax rules that name a literal, or a data item, tell the two apart.</summary>
    public bool FunctionValue { get; init; }

    /// <summary>The folded function's §2023:15.2 type — see <see cref="BoundNumLiteral.FunctionType"/>.</summary>
    public IntrinsicType? FunctionType { get; init; }

    /// <summary>The folded function: see <see cref="BoundNumLiteral.FoldedFunction"/>.</summary>
    public IntrinsicFunction? FoldedFunction { get; init; }

    /// <summary>The decimal separator the SOURCE wrote this literal with: the comma under DECIMAL-POINT IS COMMA
    /// (ISO §2023:12.3.7.4 GR14a): "The character written in numeric literals to represent the decimal separator shall
    /// be the comma"; a contained program inherits it, §2023:12.3.4 GR1), else the period. <see cref="Text"/> is always
    /// the canonical dot-decimal value spelling the numeric decoders read; this is only the spelling of the
    /// literal's CHARACTER image (<see cref="Image"/>). Default '.', which is right for every literal the compiler
    /// synthesizes (a count, a zero placeholder). Set by <c>LiteralOperandBinder.NumericLiteralOperand</c>, the one
    /// producer of a literal the program wrote.</summary>
    public char DecimalSeparator { get; init; } = '.';

    /// <summary>The literal's character image as the program wrote it (DOC-A.1-56: a numeric literal displays as
    /// written, the program's decimal separator included, as GnuCOBOL does outside its vendor configurations that
    /// set <c>pretty-display: no</c>): <see cref="Text"/> with its decimal point spelled
    /// <see cref="DecimalSeparator"/>, and the sign of a ZERO value written <c>-</c> shown as <c>+</c>:
    /// §2023:14.9.11.4 GR1 leaves the literal's device conversion to the implementor, and GnuCOBOL 3.2.0 (default,
    /// cobol2014) prints <c>-0</c> as <c>+0</c>, <c>-0.00</c> as <c>+0.00</c> and <c>-.0</c> as <c>+.0</c> — the
    /// precedence tiebreaker of DOC-A.1-56 — because a zero is neither negative nor positive. Only the image changes:
    /// <see cref="Text"/> keeps the sign the program wrote.</summary>
    public string Image
    {
        get
        {
            string text = IsNegativeZero(Text) ? "+" + Text[1..] : Text;
            return DecimalSeparator == '.' ? text : text.Replace('.', DecimalSeparator);
        }
    }

    /// <summary>True for a literal spelled with a leading <c>-</c> whose every digit is zero (<c>-0</c>, <c>-00</c>,
    /// <c>-0.0</c>, <c>-.0</c>; a floating-point literal cannot be one, §2023:8.3.3.3.3 SR4).</summary>
    private static bool IsNegativeZero(string text) =>
        text.Length > 1 && text[0] == '-' && text.AsSpan(1).IndexOfAnyExcept('0', '.') < 0;
}

/// <summary>A reference to a data item (its category decides string-vs-numeric rendering).</summary>
public sealed record BoundFieldOperand(Place Place) : BoundOperand;

/// <summary>
/// THE CURRENT RECORD — the sending operand of the implicit MOVE a <c>READ … INTO</c> / <c>RETURN … INTO</c>
/// performs. ISO §2023:14.9.30.4 GR4b and §2023:14.9.34.4 GR5b say it in one sentence each: "The current record is
/// moved from the record area to the area specified by identifier-1 according to the rules for the MOVE
/// statement without the CORRESPONDING phrase. The size of the current record is determined by rules specified
/// in [for] the RECORD clause. If the file description entry contains a RECORD IS VARYING clause, the implied
/// move is an alphanumeric group move."
/// <para>⛔ THE SENDER IS THE CURRENT RECORD, NOT THE RECORD AREA. For a FORMAT 2 RECORD clause those differ:
/// §2023:13.18.43.4 GR16 fixes the sending size at "the number of bytes in the current record that participate as the
/// sending operands in the implicit MOVE statement" — GR16 a) the content of data-name-1 when the DEPENDING ON
/// phrase is present, GR16 b) otherwise "the value that would have been moved into the data item referenced by
/// data-name-1 had data-name-1 been specified" (the just-read length, GR15). Sending the whole padded area
/// instead is invisible to a left-justified receiver (both space-fill on the right) and DESTROYS the data for a
/// JUSTIFIED one, whose §2023:13.18.32.4 GR1 truncation takes the LEFTMOST characters.</para>
/// <para>This node is STRUCTURAL (the G4 invariant): the record-area <paramref name="Area"/>, the file whose
/// connector or sort store holds the length, the resolved DEPENDING place when GR16 a) applies, and the GR4 b)
/// group-move designation. The backend renders the slice and the length expression
/// (<c>Lowering.Emit.OperandCharacters</c>); nothing here is C# text. A fixed-length (FORMAT 1) file needs no such node —
/// its current record IS the record area (§2023:13.18.43.4 GR6) — so those sites keep a plain
/// <see cref="BoundFieldOperand"/>.</para>
/// </summary>
/// <param name="Area">The FD/SD record area the record was made available in (<c>FileModel.AreaRecord</c>'s
/// resolved place — the LARGEST record's view, §2023:13.18.33.4 GR3 / §2023:13.18.43.4 GR5a).</param>
/// <param name="File">The file/sort-file whose current-record length is read at execution: a connector's
/// last-read length, or — when <c>FileModel.IsSortMerge</c> — the sort store's last-returned length.</param>
/// <param name="Depending">The resolved <c>RECORD VARYING … DEPENDING ON</c> item, or <see langword="null"/>
/// when the phrase is absent. Present ⇒ §2023:13.18.43.4 GR16a; absent ⇒ GR16 b).</param>
/// <param name="AlphanumericGroupMove">§2023:14.9.30.4 GR4b / §2023:14.9.34.4 GR5b's explicit designation — true iff
/// the file description entry contains a RECORD IS VARYING clause (FORMAT 2). It makes the implied move a
/// §2023:14.9.25.4 GR4 group move WHATEVER the record area's own level structure: no conversion, no editing, the
/// receiving area "filled without consideration for the individual elementary or group items".</param>
public sealed record BoundCurrentRecord(Place Area, FileModel File, Place? Depending, bool AlphanumericGroupMove)
    : BoundOperand;

/// <summary>A computed numeric expression used as an operand (e.g. a comparison operand <c>A + B</c>).</summary>
public sealed record BoundComputedOperand(BoundExpr Expr) : BoundOperand
{
    /// <summary>True when the operand is a FUNCTION-IDENTIFIER's value (§2023:15.4: "a temporary elementary data item"), whatever
    /// tree the binder lowered the call to - a <see cref="BoundIntrinsicCall"/>, or the <see cref="BoundBinary"/> sum
    /// <c>LengthBinder.VariableLengthGroupSum</c> writes for FUNCTION LENGTH of a variable-length group. It is the ONE
    /// reader that tells a function value (a MOVE sender, §2023:14.9.25.4 GR1) from an arithmetic expression (no MOVE sender)
    /// when both are a <see cref="BoundBinary"/>. Set only through <c>IntrinsicBinder.OperandOf</c>.</summary>
    public bool FunctionValue { get; init; }

    /// <summary>True when the operand is a COUNTER REGISTER (LINAGE-/LINE-/PAGE-COUNTER) written as the sole, unparenthesized
    /// operand of its position - the binder's statement that the source named the register, "a temporary unsigned integer
    /// data item" (§2023:8.4.3.14.4 GR1 / §2023:8.4.3.15.4 GR1), as <see cref="FunctionValue"/> is its statement for a function-identifier.
    /// <c>(LINAGE-COUNTER)</c> is an arithmetic expression enclosed in parentheses (§2023:8.8.1.1), no data item,
    /// yet the expression binder drops the parentheses and gives the same <see cref="Expr"/>, so the data-item screens ask THIS, never
    /// the tree: <c>IntrinsicArgumentRules.IsDataItem</c>, the LENGTH and BYTE-LENGTH folds, the ALGEBRAIC folds and the
    /// description of an activation's argument (<c>ActivationDescriptions.OfValue</c>). Set by <c>IntrinsicArgumentBinder.BindArgOperandCore</c>
    /// for a function's argument and by <c>OperandBinder.FieldOperand</c> for every bare reference.</summary>
    public bool CounterRegisterValue { get; init; }

    /// <summary>True when the operand is the value of a NUMERIC function-identifier: <see cref="FunctionValue"/> (the binder's
    /// statement that the source wrote the function-identifier, however it lowered to a tree) whose value is numeric. The one
    /// question every channel that sends a value into a plain group asks (<c>StorageImage.GroupMoveSender</c>, the CALL
    /// and INVOKE arms, the activation description).
    /// <para>⛔ THE ANSWER IS THE BINDER'S STATEMENT, NEVER THE TREE'S SHAPE. A parenthesized function,
    /// <c>(FUNCTION MIN(N 3))</c>, is an arithmetic expression: §2023:14.9.4.4 GR8 regards as an identifier only "an argument that
    /// consists merely of a single identifier or literal", and an arithmetic expression is no MOVE sender (§2023:14.8.2.2 SR2). The
    /// expression binder drops the parentheses, so its tree is the same <see cref="BoundIntrinsicCall"/> the sole function
    /// binds to, and an answer read from the tree made <c>(FUNCTION MIN(N 3))</c> a MOVE sender while <c>(FUNCTION
    /// LENGTH(VG))</c>, whose tree is a <see cref="BoundBinary"/>, was refused. Only the category is read from the call: a
    /// function-identifier of another class is no numeric value.</para></summary>
    public bool IsNumericFunctionValue => FunctionValue && Expr is not BoundIntrinsicCall { ResultCategory: not PicCategory.Numeric };

    /// <summary>⛔ THE ITEM OR LITERAL A PARENTHESIZED SOLE ITEM OR LITERAL ENCLOSES, or null for every other expression.
    /// The intrinsic binder wraps <c>(I2)</c> / <c>(3)</c> as a computed operand because it is "an arithmetic expression" (§2023:8.8.1.1) and so
    /// no "data item or literal" (<c>FIND-STRING</c> argument-3, <c>BASECONVERT</c>'s bases); the expression binder dropped the
    /// parentheses, so <see cref="Expr"/> is the item's <see cref="BoundNumRef"/> or the literal's <see cref="BoundNumLiteral"/>, and this is
    /// the operand a bare spelling of it binds to. It is the ONE answer every reader that treats the parentheses as transparent asks:
    /// the description DISPLAY shows for a
    /// selecting function's returned value (<c>FunctionDeviceText.Field</c>: GnuCOBOL's parser makes <c>(N)</c> the identifier <c>N</c>,
    /// and DOC-A.1-92 gives the implementor-defined image to GnuCOBOL), and the <c>--permissive</c> coercion of such an argument at a
    /// character position (<c>IntrinsicRenderer</c>'s string-argument visitor).</summary>
    public BoundOperand? EnclosedOperand => Expr switch
    {
        BoundNumRef r => r.AsOperand(),
        BoundNumLiteral l => l.AsOperand(),
        _ => null,
    };
}

/// <summary>A figurative constant operand (ISO §2023:8.3.3.6). <paramref name="Kind"/> ∈ {Z=ZERO, S=SPACE, H=HIGH-VALUE,
/// L=LOW-VALUE, Q=QUOTE}; its value is materialized against the receiving / other operand's category and width (a
/// single occurrence in DISPLAY, the receiver width in MOVE, the other operand's width in a comparison). NULL is
/// NOT one — it is <see cref="BoundPredefinedNull"/>.</summary>
public sealed record BoundFigurative(char Kind) : BoundOperand
{
    /// <summary>The DIGIT this figurative's character is in the program's ALPHANUMERIC collating sequence, or null when
    /// it is no digit — a bind-time fact of the program, set by the binder's one producer of a written
    /// figurative (<c>LiteralOperandBinder.FigurativeOperand</c>). A PROGRAM COLLATING SEQUENCE can make HIGH-VALUE or
    /// LOW-VALUE a digit, and such a fill sends a NUMBER to a numeric or numeric-edited receiver of
    /// alphanumeric class (<see cref="MoveClassifier.SendsNumber"/>). SPACE and QUOTE are never one (their characters are
    /// fixed), nor ZERO, a category of its own.</summary>
    public char? AlphanumericDigit { get; init; }

    /// <summary>The same digit in the program's NATIONAL collating sequence (§2023:8.3.3.6.4 GR6/GR7: a receiver of national
    /// class reads its HIGH-VALUE and LOW-VALUE there), or null — what a USAGE NATIONAL numeric-edited receiver is sent
    /// (the 2002 case: <c>ALPHABET NAT7 FOR NATIONAL IS N"7"</c> makes LOW-VALUE 777 there).</summary>
    public char? NationalDigit { get; init; }

    /// <summary>The fill CHARACTER of this figurative in each receiving character context, a bind-time fact of the program's collating sequences
    /// (as <see cref="AlphanumericDigit"/> is), set by the binder's one producer of a written figurative
    /// (<c>LiteralOperandBinder.FigurativeOperand</c>) through the one fill rule; null on a figurative the compiler synthesizes (SPACE or ZERO, whose
    /// character no sequence changes). A consumer asks <see cref="MoveClassifier.FillFor(BoundFigurative, DataItem)"/> and never re-derives the rule.</summary>
    public FigurativeFills? Fills { get; init; }
}

/// <summary>A figurative's fill character per receiving character context (<see cref="BoundFigurative.Fills"/>).</summary>
public readonly record struct FigurativeFills(char Alphanumeric, char National, char Boolean);

/// <summary>The predefined NULL — an IDENTIFIER (ISO §2023:8.4.3.1.2 Format 8 predefined-address, and the NULL arm of
/// Format 6 predefined-object), never a figurative constant or a literal: "a predefined address of class pointer or
/// a predefined content of class message-tag" (§2023:8.4.3.10.1), and as the null object reference "class object and
/// category object reference" (§2023:8.4.3.7.3 SR2). Its class is the associated data item's (§2023:8.4.3.10.3 SR1), so the
/// node carries none; the consumers that admit it decide it against their other operand or formal.
/// <para>⛔ It is produced ONLY in a §2023:8.4.3.10.3 SR1 context — <see cref="LiteralOperandBinder.NullAdmittingOperand"/>
/// is the one producer, and every other operand slot is refused by
/// <see cref="LiteralOperandBinder.NonNumericLiteralOperand"/> before a consumer can see it: as
/// <c>BoundFigurative('N')</c> it would reach every generic figurative consumer and run as LOW-VALUE.</para></summary>
public sealed record BoundPredefinedNull : BoundOperand
{
    /// <summary>The one instance — NULL has no operand-specific state.</summary>
    public static BoundPredefinedNull Instance { get; } = new();

    private BoundPredefinedNull() { }
}

/// <summary>The figurative <c>ALL "literal"</c> (ISO §2023:8.3.3.6 Format 6): the multi-character <paramref name="Literal"/>
/// repeated to the associated width (the receiver in a MOVE, the other operand in a comparison — GR2) or used once in a
/// length-unspecified context such as DISPLAY (GR3c).</summary>
public sealed record BoundAllLiteral(string Literal) : BoundOperand
{
    /// <summary>True when the literal is one or more digit characters — the shape of ISO §2023:14.9.25.3 SR5's sole
    /// surviving figurative→numeric MOVE ("an ALL "literal" figurative constant (containing only digits) … to an
    /// integer numeric item"). The ONE definition both the binder's edition gates and the emitter's value/image
    /// split consult (feedback_one_mechanism_per_job).</summary>
    public bool IsDigitOnly => Literal.Length > 0 && Literal.All(c => c is >= '0' and <= '9');

    /// <summary>The literal's data category — literal-1's own (§2023:8.3.3.6.3 SR2 admits an alphanumeric, boolean or
    /// national literal-1; §2023:14.9.25.4 GR7 / Table 17 give the ALL figurative that category): Alphanumeric for
    /// <c>ALL "…"</c> / <c>ALL X"…"</c>, National for <c>ALL N"…"</c> / <c>ALL NX"…"</c>, Boolean for
    /// <c>ALL B"…"</c> / <c>ALL BX"…"</c>. Set by <c>ConcatFolder.AllLiteral</c>, the ONE constructor from source text, in the binder
    /// that owns the literal's fold (the bound tree names no binding type).</summary>
    public PicCategory Category { get; init; } = PicCategory.Alphanumeric;

    /// <summary>Literal-1 is one its edition gate refuses — <see cref="BoundStringLiteral.IsRefused"/>'s rule, set by
    /// <c>ConcatFolder.AllLiteral</c> (kb/Work PB7431).</summary>
    public bool IsRefused { get; init; }

    /// <summary>Literal-1 denotes no value: <see cref="BoundStringLiteral.NoValue"/>'s rule.</summary>
    public bool NoValue { get; init; }

    /// <summary>False for a BARE symbolic-character figurative (§2023:8.3.3.6.2 Format 7 without ALL):
    /// its VALUE semantics are the ALL-literal fill (§2023:8.3.3.6.4 GR2/GR10 — one node carries both), but the syntax
    /// screens that bar "a figurative constant that begins with the word ALL" (STRING/UNSTRING §2023:14.9.43.3 SR2 /
    /// §2023:14.9.48.3 SR5; INSPECT §2023:14.9.22.3 SR3) key on THIS — the word, not the semantics.</summary>
    public bool BeginsWithAll { get; init; } = true;
}

/// <summary>An operand the binder could not give a meaning to — the backend emits a loud runtime guard (§1.4).
/// ⛔ THE WRONG USE IS UNREPRESENTABLE: the constructor is private, and the node is obtainable
/// only as a <see cref="Refused"/> (the SOURCE is wrong and the site reported the rule — the one statement funnel
/// fails the compile with COBOL2362 if the statement drew no error) or as an <see cref="Unbuilt"/> shape
/// (WiseOwl COBOL's gap, announced by that funnel as COBOL1756). Either way it can never compile SILENTLY into a
/// run-time abort, which is what a STRING sending ALL literal (§2023:14.9.43.3 SR2) did before.</summary>
public sealed record BoundOperandError : BoundOperand, IBoundErrorNode<BoundOperandError>
{
    /// <summary>The failure this node carries (<see cref="BoundFailure"/>).</summary>
    public BoundFailure Failure { get; }

    /// <summary>What could not be bound — the text of the run-time guard.</summary>
    public string Feature => Failure.Feature;

    /// <summary>True for a shape WiseOwl COBOL has not built; false for a refusal of the source.</summary>
    public bool IsUnbuilt => Failure.IsUnbuilt;

    private BoundOperandError(BoundFailure failure) { Failure = failure; }

    static BoundOperandError IBoundErrorNode<BoundOperandError>.Of(BoundFailure failure) => new(failure);
}

/// <summary>A boolean expression used as a RELATION operand (ISO §2023:8.8.4.2.2) — the ONE carrier that lets a
/// boolean expression sit in a <see cref="BoundRelational"/> beside another boolean operand (item↔item compares
/// ride the SAME BoundRelational + renderer branch, never a parallel node; feedback_one_mechanism_per_job).
/// <para>It is the SENDING form of a BY CONTENT boolean-expression-1 / boolean literal-2 argument of a CALL, an INVOKE or a function too:
/// §2023:14.8.2.3.3 2) d) makes the crossing "the same as for a MOVE statement with the argument as the sending operand", so the
/// argument rides the one MOVE receiving store (<c>ElementaryMoveConverter.Convert</c>) like every other sender. Its value has the length §2023:8.8.2
/// gives the expression, a literal's positions counted, as it has in COMPUTE (<see cref="BoundComputeBoolean"/>).</para></summary>
public sealed record BoundBoolOperand(BoundBoolExpr Expr) : BoundOperand;
