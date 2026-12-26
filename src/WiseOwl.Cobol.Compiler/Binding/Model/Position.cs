// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary>
/// ⛔ THE TYPED POSITION CARRIER (D10's second half; docs/rearchitecture/DESIGN-binder-bound-tree.md
/// §2023:3.9): an integer-valued run-time address term — a subscript (ISO §2023:8.4.2.3.2 <c>arithmetic-expression-1</c>), a
/// reference-modifier leftmost position or length (§2023:8.4.3.3.3 SR4), and the offsets and ordinals the place model
/// computes from them. The binder builds STRUCTURE and the code generator renders it
/// (<c>Lowering.Roslyn.PlaceTree.PositionOf</c>); no position travels between the two as C# text.
/// <para>The node set is the set of shapes that render DIRECTLY as an ordinal, and the expression of literals alone whose value is
/// known (<see cref="PositionLiteralExpression"/>). Every other arithmetic expression (a
/// function-identifier, <c>/</c>, <c>**</c>, a decimal literal, a scaled operand inside a compound) is bound by the
/// ONE expression binder into the §2023:15.4 position temporary and is then a
/// <see cref="PositionItemRead"/> of that temporary, so §2023:8.4.2.3.4 GR1b's integrality rule is asked once, of the
/// result.</para>
/// </summary>
[OperandModel]
public closed record Position
{
    /// <summary>The value when this position is a single integer constant within the host's <c>int</c> — the
    /// structural "is it a literal" question a static reader asks (a slice's extent, a conformance proof); null for
    /// an expression, even one built only from constants.</summary>
    public int? Int32Literal => this is PositionConstant { Value: >= int.MinValue and <= int.MaxValue } c ? (int)c.Value : null;

    /// <summary>The compile-time value of a position built only from constants (<c>+ - *</c>, a unary minus,
    /// parentheses); null when any term is read at run time.</summary>
    public long? ConstantValue => this switch
    {
        PositionConstant c => c.Value,
        PositionGroup g => g.Inner.ConstantValue,
        PositionNegate n => -n.Operand.ConstantValue,
        PositionBinary { Left.ConstantValue: { } l, Right.ConstantValue: { } r } b => b.Op switch
        {
            PositionOperator.Add => l + r,
            PositionOperator.Subtract => l - r,
            _ => l * r,
        },
        PositionOffset o => o.Terms.Aggregate(o.Origin.ConstantValue,
            (sum, t) => sum is { } s && t.Index.ConstantValue is { } i ? s + (i - 1) * t.Stride : null),
        PositionLiteralExpression e => e.Integer,
        _ => null,
    };

    /// <summary>Whether the compiler knows this subscript to select an occurrence of a table of <paramref name="highest"/> occurrences: a constant, or an
    /// expression of constants, of 1 through <paramref name="highest"/> (ISO §2023:8.4.2.3.4 GR2). A run-time value is not known to, and a constant
    /// outside the range does not.</summary>
    public bool IsOccurrenceOf(int highest) => ConstantValue is { } value && value >= 1 && value <= highest;

    /// <summary>What this position is written with when that is numeric literals alone and no exponentiation operator, whether or not its
    /// value is known (<see cref="ConstantValue"/>); null when a term is read from storage. The question of the rules that
    /// place a bit data item (<c>BitAlignmentRule.Admits</c>).</summary>
    public LiteralOperands? LiteralOperands => this switch
    {
        PositionConstant or PositionWideConstant => Model.LiteralOperands.FixedPoint,
        PositionGroup g => g.Inner.LiteralOperands,
        PositionNegate n => n.Operand.LiteralOperands,
        PositionBinary { Left.LiteralOperands: { } l, Right.LiteralOperands: { } r } => l == r ? l : Model.LiteralOperands.AnyNumeric,
        PositionLiteralExpression e => e.Operands,
        _ => null,
    };

    /// <summary>Whether a position of literals alone has a positive integer for its value; null when the compiler does not know.</summary>
    public bool? IsPositiveInteger => this switch
    {
        PositionLiteralExpression e => e.IsPositive,
        PositionWideConstant w => w.Value > 0,
        _ => ConstantValue is { } value ? value > 0 : null,
    };

    /// <summary>True when this position evaluates to itself at any time — a non-negative integer constant, or an offset
    /// with no subscript term over one. The structural test the §2023:14.6.4 GR7 evaluate-once identification asks before it
    /// hoists a position into a statement local (<c>ItemIdentification</c>); a term over a constant index
    /// is still a term, so the identification keeps the address it would have computed.</summary>
    public bool IsSelfEvaluating => this switch
    {
        PositionConstant { Value: >= 0 } => true,
        PositionOffset { Terms.Count: 0 } o => o.Origin.IsSelfEvaluating,
        PositionLiteralExpression e => e.Value.IsSelfEvaluating,
        _ => false,
    };

    /// <summary>⛔ TRUE WHEN THIS DIRECTLY RENDERED POSITION CANNOT BE EVALUATED IN THE HOST'S <c>long</c>. <c>Lowering.Roslyn.PlaceTree.PositionOf</c> renders <c>+ - *</c> as C# <c>long</c> arithmetic, but §2023:8.4.2.3.4
    /// 1) b) makes the subscript "the result of the evaluation of arithmetic-expression-1" — the expression's value,
    /// not a 64-bit machine product that wraps — so an expression whose worst case does not fit the host's
    /// <c>long</c> is not a shape this carrier may render. The worst case is a COMPILE-TIME digit bound: a
    /// literal is its own magnitude, an item read is the largest value its PICTURE can hold
    /// (<c>10^digits − 1</c>, widened by trailing P positions), and an operator composes its operands' bounds
    /// (<c>+ -</c> add them, <c>*</c> multiplies them). Narrow operands (the ordinary <c>T(I + 1)</c>) keep the
    /// <c>long</c> fast path; a position that answers true is bound through the ONE expression binder instead
    /// (<c>PositionBinder.MaterializePosition</c>), whose intermediate rule is the arithmetic statements'
    /// (§2023:8.8.1.3 native arithmetic) and whose result then meets the §2023:8.4.2.3.4 bound check.
    /// <para>A bare leaf never answers true: an item read is a single <c>CobolPosition&lt;PositionUse.Subscript&gt;.Read</c> and does no arithmetic. Every
    /// operator node answers for itself, and a leaf that is itself past <c>long</c> (a 19–38 digit item) makes its
    /// parent operator exceed, since a saturated read is not the value.</para></summary>
    public bool ExceedsLongArithmetic => Bound(this, out _);

    /// <summary>The worst-case magnitude of <paramref name="p"/> in an <see cref="Int128"/> that saturates, and
    /// whether an operator node beneath it (or it) exceeds the host's <c>long</c>.</summary>
    private static bool Bound(Position p, out Int128 bound)
    {
        switch (p)
        {
            case PositionConstant c:
                bound = Int128.Abs(c.Value);
                return false;
            case PositionWideConstant w:
                bound = Int128.Abs(w.Value);   // never Int128.MinValue: a literal saturates at ±Int128.MaxValue
                return false;
            case PositionItemRead { Item.Pic: { } pic } read:
                // The carrier-bound fact PicInfo.UnscaledDigitBound states: a BinaryCapacity item owns its whole container
                // range, values past its PICTURE digits legal, so the PICTURE alone undercounts it.
                // Trailing P positions scale the VALUE the subscript reads by 10^P on top of the unscaled magnitude.
                bound = DigitsBound(read.Form == PositionReadForm.Digits
                    ? pic.Length
                    : Math.Max(pic.UnscaledDigitBound, pic.Digits) + pic.TrailingPScaling);
                return false;
            case PositionGroup g:
                return Bound(g.Inner, out bound);
            case PositionEvaluated e:
                return Bound(e.Value, out bound);   // the value is the temporary's read; the steps do the arithmetic
            case PositionLiteralExpression e:
                return Bound(e.Value, out bound);
            case PositionNegate n:
                // A negation of a value past the host's long is arithmetic the long cannot do: -long.MinValue wraps to
                // itself, and a negated saturation names a value the program never held.
                return Bound(n.Operand, out bound) || bound > long.MaxValue;
            case PositionBinary b:
                bool exceeds = Bound(b.Left, out Int128 l) | Bound(b.Right, out Int128 r);
                bound = b.Op == PositionOperator.Multiply
                    ? (l == 0 || r == 0 ? 0 : r > Int128.MaxValue / l ? Int128.MaxValue : l * r)
                    : l > Int128.MaxValue - r ? Int128.MaxValue : l + r;
                return exceeds || bound > long.MaxValue;
            case PositionIndexCell or PositionLocal or PositionLocalElement:
                // An index cell, a statement local and a table(ALL) vector element are occurrence numbers and loop
                // counters: bounded by the host's int (a table's extent), never by a PICTURE.
                bound = int.MaxValue;
                return false;
            default:
                // An address term (an offset, a pointer displacement) has no digit bound the walk can state: it is as
                // wide as the host's long, so any operator over it exceeds — never a silent assumption.
                bound = long.MaxValue;
                return false;
        }
    }

    /// <summary><c>10^digits − 1</c>, saturating at <see cref="Int128.MaxValue"/> (a PICTURE is at most 38 digits).</summary>
    private static Int128 DigitsBound(int digits)
    {
        Int128 v = 1;
        for (int i = 0; i < digits && v < Int128.MaxValue / 10; i++) v *= 10;
        return v - 1;
    }
}

/// <summary>A compile-time integer: an integer literal, an integer constant-name's value, a folded term.</summary>
public sealed record PositionConstant(long Value) : Position;

/// <summary>⛔ A compile-time integer PAST THE HOST'S <c>long</c>: an integer literal or constant-name of
/// 20 or more digits used as a subscript or a reference-modifier position. It is out of every table's and item's range
/// whatever the table or item (ISO §2023:8.4.2.3.4 GR2, §2023:8.4.3.3.4 GR5), but the value the program wrote is what the
/// diagnostic must name, so the node keeps it exactly, signed, instead of the <c>long</c> clamp a
/// <see cref="PositionConstant"/> would hold (saturated at ±<see cref="Int128.MaxValue"/> past 38 digits, the position
/// temporary's own capacity). It renders as the runtime's saturating carrier of that value
/// (<c>PlaceTree.PositionOf</c>), and is no literal a static reader may use as a host integer
/// (<see cref="Position.Int32Literal"/> is null).</summary>
public sealed record PositionWideConstant(Int128 Value) : Position;

/// <summary>An index-name used as a position: its occurrence cell (<see cref="IndexDeclaration.Cell"/>, a C# member
/// name — the index-name's storage, never an expression).</summary>
public sealed record PositionIndexCell(string Cell) : Position;

/// <summary>How a data item is read as an ordinal position — the overload of the runtime position read.</summary>
public enum PositionReadForm
{
    /// <summary>A numeric item as a subscript, through its own profile (scale, sign and byte form):
    /// <c>CobolPosition&lt;PositionUse.Subscript&gt;.Read(x, profile)</c>.</summary>
    Subscript,

    /// <summary>A numeric item as a reference-modifier position, through its own profile:
    /// <c>CobolPosition&lt;PositionUse.RefMod&gt;.Read(x, profile)</c>.</summary>
    RefMod,

    /// <summary>A NON-numeric item the <c>--permissive</c> lane admits (COBOL0844): its digit characters decoded
    /// as an unsigned integer, <c>CobolPosition.Digits(x)</c>.</summary>
    Digits,
}

/// <summary>A data item read as an ordinal position (the item's VALUE, never its unscaled storage).
/// <paramref name="Path"/> is the item's structural access path; the profile is <paramref name="Item"/>'s.</summary>
public sealed record PositionItemRead(AccessPath Path, DataItem Item, PositionReadForm Form) : Position
{
    /// <summary>THE ONE choice of how <paramref name="item"/> is read as an integer position: a numeric item in the form its use has
    /// (<paramref name="numericForm"/>: a subscript or a reference modifier), any other item, which only <c>--permissive</c> admits
    /// (COBOL0844), by its digits. The binder asks it for a written position. The count an OCCURS or RECORD clause's DEPENDING
    /// phrase names is a <see cref="Place"/> (data-name-1 may be a view of an external, based or redefined area, which has no
    /// access path of its own), so its reader, <c>PlaceTree.CountRead</c>, asks it of the place's item.</summary>
    public static PositionReadForm FormOf(DataItem item, PositionReadForm numericForm) =>
        item.Pic is { Category: PicCategory.Numeric } ? numericForm : PositionReadForm.Digits;
}

/// <summary>A statement-local integer <paramref name="Local"/> — a report VARYING counter (rendered as a <c>long</c> when
/// <paramref name="AsLong"/>), a hoisted item identification (ISO §2023:14.6.4), a loop variable — by its identity, never
/// its name (<see cref="MethodLocal"/>).</summary>
public sealed record PositionLocal(MethodLocal Local, bool AsLong = false) : Position;

/// <summary>A statement-local integer array <paramref name="Local"/> — a table(ALL) enumeration's index vector (ISO §2023:15.3),
/// one current occurrence per ALL level. Not itself a position: each element is one (<see cref="PositionLocalElement"/>),
/// and the enumeration that declares it (<see cref="TableAllPlace"/>) and the subscripts that read it name the SAME
/// vector, by its identity (<see cref="MethodLocal"/>).</summary>
public sealed record LocalVector(MethodLocal Local);

/// <summary>One element of a statement-local integer array — a table(ALL) enumeration's current occurrence of one
/// level (ISO §2023:15.3): <c>Vector[Index]</c>.</summary>
public sealed record PositionLocalElement(LocalVector Vector, int Index) : Position;

/// <summary>The arithmetic operators a directly rendered position composes with.</summary>
public enum PositionOperator { Add, Subtract, Multiply }

/// <summary><paramref name="Left"/> <paramref name="Op"/> <paramref name="Right"/>, in written order.</summary>
public sealed record PositionBinary(Position Left, PositionOperator Op, Position Right) : Position;

/// <summary>A unary minus.</summary>
public sealed record PositionNegate(Position Operand) : Position;

/// <summary>⛔ A POSITION THAT RUNS STEPS EACH TIME IT IS READ — the position twin of
/// <see cref="Bound.BoundUdfEvaluatedExpr"/>. A clause operand's subscript is evaluated where its clause identifies the operand
/// (§2002:14.5.4 for FILE STATUS and RELATIVE KEY, a LINAGE operand at each page, a CONTROL at each control break, an
/// OCCURS DEPENDING ON object at each reference to its table), and that is no statement the subscript was written in. A
/// subscript the direct walk cannot read (a function, a division, a power: the §2023:15.4 temporary) therefore carries the
/// steps that compute it — the temporary's store and any activation it needs — beside <paramref name="Value"/>, the read of
/// the temporary. Built by the procedure phase of the clause operands (<c>ClauseOccurrenceBinder.BindClauseOccurrences</c>); every
/// step is an operand evaluation of the statement that reads the position, which carries a <c>BoundActivationSite</c>.
/// Rendered as a call of a generated member whose body runs the steps and returns the value
/// (<c>Lowering.Roslyn.PlaceTree.PositionOf</c>).</summary>
/// <param name="Steps">The steps, in execution order.</param>
/// <param name="Value">The read of the temporary they store.</param>
/// <param name="Temporaries">The temporaries of the clause operand's steps, each a local of the member that runs them: an activation in a step may
/// lead to another evaluation of the same position (a method that references the same table), which holds its own values.</param>
public sealed record PositionEvaluated(IReadOnlyList<Bound.BoundStatement> Steps, Position Value, IReadOnlyList<DataItem> Temporaries) : Position;

/// <summary>The operands of an expression written with numeric literals alone.</summary>
public enum LiteralOperands
{
    /// <summary>Every one is a fixed-point numeric literal.</summary>
    FixedPoint,

    /// <summary>At least one is a floating-point numeric literal.</summary>
    AnyNumeric,
}

/// <summary>⛔ AN EXPRESSION OF NUMERIC LITERALS THE DIRECT WALK DOES NOT READ (a division, a decimal or floating-point literal): what it is
/// written with, kept beside <paramref name="Value"/>, where its value is read. The value is a constant when every arithmetic mode computes
/// the same integer, and the read of the §2023:15.4 temporary otherwise, which applies §2023:8.4.2.3.4 GR1b's integrality rule.</summary>
/// <param name="Value">The position that is read: a <see cref="PositionConstant"/> or the temporary's read.</param>
/// <param name="Operands">What the expression is written with.</param>
/// <param name="Integer">Its exact value when that is an integer of the host's <c>long</c>.</param>
/// <param name="IsPositive">Whether its exact value is a positive integer; null when the compiler does not know.</param>
public sealed record PositionLiteralExpression(Position Value, LiteralOperands Operands, long? Integer, bool? IsPositive) : Position;

/// <summary>A WRITTEN parenthesis, kept so the rendered order of evaluation is the source's.</summary>
public sealed record PositionGroup(Position Inner) : Position;

/// <summary>A BASED item's data-address pointer displacement (ISO §2023:13.18.5): the character offset at which the pointer
/// named by <paramref name="PointerField"/> (a C# member) currently points into its storage cell, read at run time.</summary>
public sealed record PositionPointerOffset(string PointerField) : Position;

/// <summary>The component-ordinal twin of <see cref="PositionPointerOffset"/>: the ordinal of the first
/// cell component the pointer named by <paramref name="PointerField"/> (a C# member) currently addresses, read at run
/// time (<c>CellPointer.DynBase</c>). A class laid over storage through its data-address pointer — a BASED item, an
/// AREA formal (§2023:14.2.3 GR8) — numbers its components from it, as its character window is displaced by the offset.</summary>
public sealed record PositionPointerDynBase(string PointerField) : Position;

/// <summary>⛔ THE ONE STRUCTURED FORM OF EVERY ADDRESS THE PLACE MODEL COMPUTES FROM SUBSCRIPTS (DESIGN-binder-bound-tree.md §3.9.1): <paramref name="Origin"/> + Σ (index − 1) × stride over
/// <paramref name="Terms"/>, outermost level first. A Tier-B view's byte offset (the item's in-class offset plus each
/// in-class OCCURS level's per-occurrence storage width, ISO §2023:13.18.44), its bit twin (§2023:8.5.1.6.3's bit positions,
/// strided by <c>BitLayout.StrideBits</c>), a cell component ordinal (<c>DataItem.ClassDynOrdinal</c> plus each level's
/// components per occurrence) and the ADDRESS OF displacement are all this one node, so the law
/// "(index − 1) × stride" is written once, here, and every producer builds the node instead of concatenating text.
/// <para>The origin is any position: the static in-class offset or ordinal (a <see cref="PositionConstant"/>), that
/// constant displaced by a BASED pointer (<see cref="PositionPointerOffset"/>) or by an enclosing cursor's own offset —
/// an offset is a valid origin, so a member window built from a group window is the group's offset displaced
/// again.</para></summary>
public sealed record PositionOffset(Position Origin, IReadOnlyList<OffsetTerm> Terms) : Position
{
    /// <summary>The offset at the compile-time position <paramref name="origin"/>, displaced by no subscript yet.</summary>
    public static PositionOffset At(long origin) => new(new PositionConstant(origin), []);

    /// <summary>This offset displaced by one more subscript term (an inner OCCURS level).</summary>
    public PositionOffset Plus(Position oneBasedIndex, long stride) => this with { Terms = [.. Terms, new(oneBasedIndex, stride)] };
}

/// <summary>One subscript term of a <see cref="PositionOffset"/>: <c>(Index − 1) × Stride</c>, the displacement of the
/// <paramref name="Index"/>-th occurrence of a level whose occurrences are <paramref name="Stride"/> units apart.</summary>
/// <param name="Bound">The range the subscript is tested against where the term locates a table element by arithmetic
/// (a Tier-B view window); null for a term whose index is in range by construction.</param>
[OperandModel]
public readonly record struct OffsetTerm(Position Index, long Stride, OccurrenceBound? Bound = null);

/// <summary>The checks a subscript term carries: ISO §2023:8.4.2.3.4 GR2 — the subscript lies within 1 through
/// <paramref name="Highest"/>, "the highest permissible occurrence number" (EC-BOUND-SUBSCRIPT) — and, for an
/// occurs-depending level when the compilation group can enable it, §2023:13.18.38.4 GR7's data-name-1 bound test
/// (<paramref name="Odo"/>, EC-BOUND-ODO).</summary>
public sealed record OccurrenceBound(int Highest, OdoReferenceCheck? Odo);
