// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Exceptions;
using WiseOwl.Cobol.Runtime.Values;
using WiseOwl.Cobol.Runtime.Values.Numeric;

namespace WiseOwl.Cobol.Runtime.Control;

/// <summary>
/// The data-pointer runtime operations (ADDRESS OF / BASED / SET ADDRESS OF /
/// ALLOCATE-FREE over the one <see cref="ManagedPointer"/> carrier and the one <see cref="StorageCell"/>
/// shared-storage shape). Helpers, not a
/// second carrier: every pointer value stays a <see cref="ManagedPointer"/>; every pointed storage stays a
/// character-image cell (never a byte substrate). Fatal exception conditions throw
/// <see cref="CobolFatalException"/> (the documented runtime raise-point channel; §2023:14.6.13.1.3 #7/#8
/// loud-failure doctrine); nonfatal ones report through out-parameters for the emitter's TurnState-gated
/// <c>ExceptionEngine.Set</c> block.
/// </summary>
[GeneratedCodeCallable]
public static class CobolPtr
{
    /// <summary>Dereference a BASED item's implicit pointer (ISO §2023:13.18.5): GR3, a reference while the pointer is NULL is
    /// <c>EC-DATA-PTR-NULL</c> (Fatal); GR4, an address that is not one of storage (a freed cell, a non-window carrier, or an offset
    /// with fewer than <paramref name="positions"/> positions of the cell after it) is <c>EC-BOUND-PTR</c> (Fatal).
    /// <para>GR4 speaks of the address, not of the size of the description: an item may be described wider than the storage at its address, and
    /// a reference to a part of it that lies in the storage is good. So <paramref name="positions"/> is one position for a description of fixed
    /// positions, and the cell judges the positions each reference takes (<see cref="StorageCell.Window"/> and its siblings). A description with
    /// dynamic-length items or dynamic-capacity tables asks for its whole fixed run: those components have no position that could be judged.</para>
    /// Returns the cell the generated bridge property names.</summary>
    /// <param name="p">The pointer's content; null is the predefined address NULL.</param>
    /// <param name="positions">How many character positions the reference needs from the address on.</param>
    [GeneratedCodeCallable]
    public static StorageCell Deref(ManagedPointer? p, long positions)
    {
        // These four end the reference whether or not checking is on (checking on: the condition, selectable by the statement guard;
        // checking off: the run unit's termination with no condition raised), and that is deliberate:
        // checking-off is lenient only where the standard names the outcome, and §2023:13.18.5.4 GR3/GR4
        // name none. This method must return a StorageCell, so "lenient" could only mean fabricating one and
        // letting the program run on garbage, which no other COBOL does (GnuCOBOL and gcobol list both
        // conditions fatal and otherwise SIGSEGV; Micro Focus traps to RTS 114; IBM abends S0C4; NetCOBOL
        // JMP0071I-U). The helper is still called first when checking is on, so the last-exception status is set
        // and the statement guard's `catch … when (EcName == …)` can select a USE declarative.
        // An OMITTED formal's area answers IsNull (its presence fact) yet addresses a real cell, so an unchecked
        // reference reads blank storage (CellPointer.OmittedArgument).
        if (p is null || p.IsNull && p is not CellPointer)
        {
            throw RunUnit.Current.Exceptions.Violation(CheckedCondition.DataPtrNull,
                "reference to a based item whose data-address pointer is NULL (ISO §2023:13.18.5.4 GR3)");
        }
        if (p is not CellPointer w)
        {
            throw RunUnit.Current.Exceptions.Violation(CheckedCondition.BoundPtr,
                "reference to a based item whose data-address pointer does not address data storage (ISO §2023:13.18.5.4 GR4)");
        }
        if (w.Generation != w.Cell.Generation)
        {
            // The storage this pointer named has ended: FREE, the end of the activation that owned it,
            // or a CANCEL, §2023:13.18.5.4 GR4's "not a valid address of storage", with §2023:8.6.5 naming the ways the
            // association ceases ("the actual data no longer exists, as specified 8.6.4 … and in 14.9.3").
            string ended = DanglingDetail(w.Cell.LastEnd);
            throw RunUnit.Current.Exceptions.Violation(CheckedCondition.BoundPtr, ended);
        }
        // The subtraction is on the cell side, and that is the whole point. The obvious
        // `w.Offset + positions > w.Cell.Length` wraps at 2^63, and an offset that high is a reachable
        // pointer value, because DOC-A.1-216 makes every representable address a legal data-pointer value and
        // defers the failure to exactly this test: two `SET P UP BY 9223372036854775807`s would otherwise
        // produce a window that passes this bound and reads position 0 of a 4-character cell. Written this way the
        // test is exact for every `long` offset with no wide arithmetic on a path every based read takes:
        // `Length` is an `int` and `positions` is not negative, so their difference cannot
        // overflow `long`, and a negative difference correctly fails every offset.
        if (w.Offset < 0 || w.Offset > (long)w.Cell.Length - positions) throw OutsideStorage(w.Offset, positions, w.Cell.Length);
        return w.Cell;
    }

    /// <summary>The violation of a reference that takes <paramref name="width"/> positions from the zero-based <paramref name="offset"/> on of a storage area of
    /// <paramref name="length"/> positions, one or more of which are past its ends (ISO §2023:13.18.5.4 GR4).</summary>
    internal static CobolImplementorFatalException OutsideStorage(long offset, long width, int length) => RunUnit.Current.Exceptions.Violation(CheckedCondition.BoundPtr,
        $"reference to a based item outside its addressed storage (offset {offset} + width {width} over {length} positions — ISO §2023:13.18.5.4 GR4)");

    /// <summary>The EC-BOUND-PTR detail of a dereference through a pointer whose storage ended for <paramref name="why"/>.</summary>
    private static string DanglingDetail(StorageEnd why) => why switch
    {
        StorageEnd.Freed =>
            "reference to a based item addressing storage released by FREE (ISO §2023:14.9.15.4 GR1a / §2023:13.18.5.4 GR4)",
        StorageEnd.ActivationEnded =>
            "reference to a based item addressing storage whose life ended with its activation — a LOCAL-STORAGE or "
            + "initial item persists only while the runtime element is in active state (ISO §2023:8.6.4 / §2023:8.6.5 / §2023:13.18.5.4 GR4)",
        StorageEnd.Cancelled =>
            "reference to a based item addressing static storage whose life ended at a CANCEL of the program that "
            + "contains it (ISO §2023:8.6.4 / §2023:8.6.5 / §2023:13.18.5.4 GR4)",
        _ => "reference to a based item addressing storage that no longer exists (ISO §2023:8.6.5 / §2023:13.18.5.4 GR4)",
    };

    /// <summary>The window pointer's character offset (0 for the null carrier, <see cref="Deref"/> trips
    /// first on every generated read/write path, so this never masks a null dereference).</summary>
    /// <param name="p">The pointer's content; null is the predefined address NULL.</param>
    [GeneratedCodeCallable]
    public static long OffsetOf(ManagedPointer? p) => p is CellPointer w ? w.Offset : 0;

    /// <summary>The window pointer's component-ordinal base (<see cref="CellPointer.DynBase"/>): the
    /// ordinal twin of <see cref="OffsetOf"/>, by which a description laid over the area displaces the slots of its
    /// dynamic-length items and dynamic-capacity tables. 0 for the null carrier, for the same reason.</summary>
    /// <param name="p">The pointer's content; null is the predefined address NULL.</param>
    [GeneratedCodeCallable]
    public static int DynBaseOf(ManagedPointer? p) => p is CellPointer w ? w.DynBase : 0;

    /// <summary>The lowest value a data-pointer data item may hold, as a character-position displacement from
    /// the origin of the storage it addresses (ISO §2023:14.9.39.4 GR20's "the range of values allowed by the
    /// implementor for a data-pointer data item"; §2023:A.1 216 requires it documented, and
    /// <c>docs/conformance</c> §7 DOC-A.1-216 does).</summary>
    public const long MinAddress = long.MinValue;

    /// <summary>The highest value a data-pointer data item may hold (the <see cref="MinAddress"/> twin,
    /// §2023:14.9.39.4 GR20 · §2023:A.1 216 · DOC-A.1-216).</summary>
    public const long MaxAddress = long.MaxValue;

    /// <summary>The widest displacement that could possibly carry an in-range address to another in-range
    /// address, <see cref="MaxAddress"/> − <see cref="MinAddress"/> = 2^64 − 1. Testing the amount against it
    /// first is what lets the sum below be formed in <see cref="Int128"/> without overflowing it in turn:
    /// the boundary has to be a value this code can see, never a wrap it cannot.</summary>
    private static readonly Int128 AddressSpan = (Int128)MaxAddress - MinAddress;

    /// <summary>Displace a data pointer (ISO §2023:14.9.39.4): GR18, a NULL operand is <c>EC-DATA-PTR-NULL</c>
    /// (Fatal); GR20, "the address contained in each identifier-9 … is incremented, if UP is specified, or
    /// decremented, if DOWN is specified, by the number of bytes specified by arithmetic-expression-3"
    /// (character positions in this model), and "if this new address is outside the range of values allowed by
    /// the implementor for a data-pointer data item, the EC-RANGE-PTR exception condition is set to exist and
    /// the value of the data item referenced by identifier-9 is unchanged".
    /// <para>The range GR20 names is <see cref="MinAddress"/>..<see cref="MaxAddress"/>: the addresses this
    /// implementation can represent, not the bounds of the addressed storage. An address that leaves its cell
    /// but stays representable is a legal pointer value; §2023:13.18.5.4 GR4 raises EC-BOUND-PTR when it is
    /// dereferenced. A cell-bounds test here would reject conforming programs (DOC-A.1-216).</para></summary>
    /// <param name="p">The pointer's content; null is the predefined address NULL.</param>
    /// <param name="by">The displacement, as an <see cref="Int128"/>: arithmetic-expression-3 may be a
    /// 31-digit integer item, and narrowing it at the emitter would wrap it before this guard could see it
    /// (<c>SET P UP BY 18446744073709551618</c> would move the pointer by 2).</param>
    /// <param name="down">True for DOWN BY: the amount is negated here, after the span test, so the negation
    /// itself cannot overflow.</param>
    [GeneratedCodeCallable]
    public static ManagedPointer UpBy(ManagedPointer? p, Int128 by, bool down = false)
    {
        // §2023:14.9.39.4 GR19 and GR20 each state the unsuccessful outcome for this statement ("the execution of
        // the SET statement is unsuccessful, and the content of identifier-9 is unchanged" / "the value of the
        // data item referenced by identifier-9 is unchanged") so with checking off these return the operand
        // unchanged rather than terminating. Unlike Deref there is a defined thing to return.
        if (p is null || p.IsNull)
        {
            RunUnit.Current.Exceptions.RaiseIfEnabled(CheckedCondition.DataPtrNull,
                "SET pointer UP/DOWN BY with a NULL pointer operand (ISO §2023:14.9.39.4 GR18)");
            // `ManagedPointer.Null` IS the unchanged value here: the operand already held the predefined
            // address NULL (that is the condition), and the C#-null carrier normalises to the same thing.
            return ManagedPointer.Null;
        }
        if (p is not CellPointer w)
        {
            RunUnit.Current.Exceptions.RaiseIfEnabled(CheckedCondition.BoundPtr,
                "SET pointer UP/DOWN BY over a pointer that does not address data storage (ISO §2023:14.9.39.4 GR20)");
            return p;   // unchanged: a non-null carrier that simply does not address storage
        }
        if (by >= -AddressSpan && by <= AddressSpan)
        {
            Int128 r = (Int128)w.Offset + (down ? -by : by);
            if (r >= MinAddress && r <= MaxAddress) return new CellPointer(w.Cell, (long)r, w.Generation);   // the same life of the storage
        }
        return Unrepresentable(p);
    }

    /// <summary>The address of the item at <paramref name="position"/> of the record <paramref name="cell"/> holds (ISO §2023:8.4.3.11.4 GR1), and
    /// NULL for an occurrence out of range, whose position is below zero (<c>CobolTable.Displacement</c>): it names no storage, so it has no
    /// address (docs/conformance D-FATAL-UNCHECKED). A pointer that SET moved below its area is another matter, and keeps its value.</summary>
    /// <param name="cell">The storage of the record.</param>
    /// <param name="position">The item's 0-based character position in it.</param>
    [GeneratedCodeCallable]
    public static ManagedPointer Within(StorageCell cell, long position) => position < 0 ? ManagedPointer.Null : ManagedPointer.At(cell, position);

    /// <summary>The address of an item of the based record <paramref name="record"/> addresses, <paramref name="displacement"/> positions
    /// into it (ISO §2023:8.4.3.11.4 GR1), and NULL for an occurrence out of range, a displacement below zero
    /// (<see cref="Within(StorageCell, long)"/>). A NULL record has <see cref="UpBy"/>'s outcome in either case.</summary>
    /// <param name="record">The address of the based record.</param>
    /// <param name="displacement">The item's 0-based character position in it.</param>
    [GeneratedCodeCallable]
    public static ManagedPointer Within(ManagedPointer? record, long displacement)
    {
        var address = UpBy(record, Math.Max(displacement, 0));
        return displacement < 0 ? ManagedPointer.Null : address;
    }

    /// <summary>GR20's range arm, written once for every way of reaching it: the new address is outside the
    /// implementor data-pointer range, so EC-RANGE-PTR is set to exist (Table 13 Fatal) and the operand is
    /// unchanged. This is not GR19's condition: GR19 is about whether the amount is an integer, and
    /// answering a magnitude question with EC-SIZE-ADDRESS would report a condition whose antecedent is false and
    /// abort run units on legal COBOL.</summary>
    private static ManagedPointer Unrepresentable(ManagedPointer? p)
    {
        RunUnit.Current.Exceptions.RaiseIfEnabled(CheckedCondition.RangePtr,
            "a data-pointer displaced outside the implementor range of data-pointer values "
            + "(ISO §2023:14.9.39.4 GR20; the range is DOC-A.1-216 of Wise Owl COBOL's conformance statement)");
        return p ?? ManagedPointer.Null;   // GR20 verbatim: identifier-9 is unchanged
    }

    /// <summary>SET pointer UP/DOWN BY with an exact scaled fixed-point amount, §2023:14.9.39.4's two rules as two
    /// checks with two outcomes:
    /// <list type="number">
    /// <item>GR19, on the amount: "if arithmetic-expression-3 does not evaluate to an integer, the
    /// EC-SIZE-ADDRESS exception condition is set to exist, the execution of the SET statement is unsuccessful,
    /// and the content of identifier-9 is unchanged". The amount arrives as its scaled value with its scale, so
    /// the divisibility test is the integrality test; an integer value at any scale (2.0, or 1.0E19) is not this
    /// case and must move normally.</item>
    /// <item>GR20, on the result: an address outside <see cref="MinAddress"/>..<see cref="MaxAddress"/> is
    /// EC-RANGE-PTR with the operand unchanged, a different rule, a different condition, a different
    /// message.</item>
    /// </list>
    /// The integrality decision itself is <see cref="SetAmount"/>'s, shared with the three index formats that
    /// state the identical test.</summary>
    /// <param name="p">The pointer's content; null is the predefined address NULL.</param>
    /// <param name="scaledBy">The amount times 10 to the power <paramref name="scale"/>.</param>
    /// <param name="scale">How many of its digits are fraction digits.</param>
    /// <param name="down">Whether the statement says DOWN BY.</param>
    [GeneratedCodeCallable]
    public static ManagedPointer UpByAmount(ManagedPointer? p, Int128 scaledBy, int scale, bool down) =>
        Displace(p, SetAmount.Land(scaledBy, scale, out Int128 whole), whole, down);

    /// <summary>The NATIVE-FLOAT lane of <see cref="UpByAmount"/>: GR19's integrality test runs
    /// on the double, because an emitter-side <c>(long)(double)</c> truncation would bypass the raise entirely.</summary>
    /// <param name="p">The pointer's content; null is the predefined address NULL.</param>
    /// <param name="by">The amount in bytes, which is one character position each.</param>
    /// <param name="down">Whether the statement says DOWN BY.</param>
    [GeneratedCodeCallable]
    public static ManagedPointer UpByAmountReal(ManagedPointer? p, double by, bool down) =>
        Displace(p, SetAmount.Land(by, out Int128 whole), whole, down);

    /// <summary>The STANDARD-DECIMAL lane of <see cref="UpByAmount"/>: GR19's integrality test runs on the
    /// SDIDI's own exponent, and an integral amount past the carrier is GR20's.</summary>
    /// <param name="p">The pointer's content; null is the predefined address NULL.</param>
    /// <param name="by">The amount in bytes, which is one character position each.</param>
    /// <param name="down">Whether the statement says DOWN BY.</param>
    [GeneratedCodeCallable]
    public static ManagedPointer UpByAmountDec(ManagedPointer? p, CobolDec by, bool down) =>
        Displace(p, SetAmount.Land(by, out Int128 whole), whole, down);

    /// <summary>Map <see cref="SetAmount"/>'s landing onto this format's two rules, once for every lane. An
    /// integral amount too large for the widest integer carrier (a huge double, or a trailing-P amount whose
    /// value is past <see cref="Int128"/>) is not GR19's case (it is an integer) and no
    /// representable address can result from it, which is GR20's.</summary>
    private static ManagedPointer Displace(ManagedPointer? p, SetAmountLanding landing, Int128 whole, bool down) =>
        landing switch
        {
            SetAmountLanding.NotAnInteger => NotAnInteger(p),
            SetAmountLanding.BeyondCarrier => Unrepresentable(p),
            _ => UpBy(p, whole, down),
        };

    /// <summary>GR19's arm, written once: the amount does not evaluate to an integer, so EC-SIZE-ADDRESS is set
    /// to exist (Table 13 Fatal), the SET is unsuccessful, and identifier-9 is unchanged.</summary>
    private static ManagedPointer NotAnInteger(ManagedPointer? p)
    {
        RunUnit.Current.Exceptions.RaiseIfEnabled(CheckedCondition.SizeAddress,
            "SET pointer UP/DOWN BY an amount that does not evaluate to an integer (ISO §2023:14.9.39.4 GR19)");
        return p ?? ManagedPointer.Null;   // GR19 verbatim: unsuccessful; identifier-9 unchanged
    }

    /// <summary>ALLOCATE (ISO §2023:14.9.3): a fresh <paramref name="size"/>-character cell. GR2: a request of
    /// zero or less returns the NULL pointer and no exception condition exists. GR5: storage not available,
    /// a request past the cell model's capacity, or an OutOfMemory landing, returns NULL with
    /// <paramref name="notAvail"/> set for the emitter's checking-gated EC-STORAGE-NOT-AVAIL block (the
    /// <see cref="Free"/> notAlloc twin). The size arrives as the full <see cref="Int128"/>, so a narrowing
    /// cannot wrap a 20-digit request into a small valid allocation or throw an unhandled
    /// OverflowException. GR6/GR8: <paramref name="fill"/> is the content, <c>'\0'</c> under
    /// INITIALIZED, else the OPTIONS INITIALIZE clause's specified-fill-character when that
    /// clause is written (GR8), else the space (content undefined; space-filling is the conformant
    /// choice).</summary>
    /// <param name="size">How many character positions to allocate.</param>
    /// <param name="fill">The character every position starts with.</param>
    /// <param name="notAvail">Whether the storage is not available.</param>
    /// <param name="nullImageAt">The positions of the area's class-pointer members, and of its message tags when no clause specifies the fill (a based item's
    /// <c>SlotWindow.TokenImageOffsetsOf</c>), each seeded with <see cref="PointerImage.NullImage"/> rather than
    /// <paramref name="fill"/> - GR9's null initial state as the member's byte view sees it. Empty
    /// for the CHARACTERS form, which has no members.</param>
    [GeneratedCodeCallable]
    public static ManagedPointer Allocate(Int128 size, char fill, out bool notAvail, ReadOnlySpan<int> nullImageAt = default)
    {
        notAvail = false;
        if (size <= 0) return ManagedPointer.Null;
        if (size > int.MaxValue) { notAvail = true; return ManagedPointer.Null; }
        try
        {
            var cell = new StorageCell(Seeded((int)size, fill, nullImageAt)) { Allocated = true };
            return new CellPointer(cell, 0);
        }
        catch (OutOfMemoryException) { notAvail = true; return ManagedPointer.Null; }
    }

    /// <summary>The allocated area's initial image: <paramref name="size"/> positions of <paramref name="fill"/>,
    /// except that each of the 8-position runs at <paramref name="nullImageAt"/> holds
    /// <see cref="PointerImage.NullImage"/> - a data item of class pointer in the allocated
    /// storage is initialized to null (ISO 14.9.3.4 GR9), and DOC-A.1-216 gives NULL the zero image, so the byte
    /// view of an unwritten pointer member agrees with its slot.</summary>
    private static string Seeded(int size, char fill, ReadOnlySpan<int> nullImageAt)
    {
        if (nullImageAt.IsEmpty) return new string(fill, size);
        return string.Create(size, (fill, at: nullImageAt.ToArray()), static (span, s) =>
        {
            span.Fill(s.fill);
            foreach (int offset in s.at) PointerImage.NullImage.AsSpan().CopyTo(span[offset..]);
        });
    }

    /// <summary>ALLOCATE with a NATIVE-FLOAT arithmetic-expression-1: GR1's "rounded up to
    /// the next whole number" happens here, on the double, because a <c>(long)(double)</c> cast would
    /// truncate 2.5 to 2, a silently undersized cell. A NaN request is "not available".</summary>
    /// <param name="size">How many character positions to allocate; a fraction is rounded up.</param>
    /// <param name="fill">The character every position starts with.</param>
    /// <param name="notAvail">Whether the storage is not available.</param>
    [GeneratedCodeCallable]
    public static ManagedPointer AllocateReal(double size, char fill, out bool notAvail)
    {
        if (double.IsNaN(size)) { notAvail = true; return ManagedPointer.Null; }
        double up = Math.Ceiling(size);                          // GR1
        if (up <= 0) { notAvail = false; return ManagedPointer.Null; }   // GR2
        if (up > int.MaxValue) { notAvail = true; return ManagedPointer.Null; }
        return Allocate((Int128)up, fill, out notAvail);
    }

    /// <summary>The SDIDI lane of ALLOCATE: GR1's "rounded up to the next whole number" on the value's own
    /// exponent, so a fraction of 1E-20 still rounds up; GR2's result at or below zero is NULL with no exception; an integral
    /// request past <see cref="Int128"/> (or past what a cell can hold) is GR5's storage-not-available, never a size error.</summary>
    /// <param name="size">How many character positions to allocate; a fraction is rounded up.</param>
    /// <param name="fill">The character every position starts with.</param>
    /// <param name="notAvail">Whether the storage is not available.</param>
    [GeneratedCodeCallable]
    public static ManagedPointer AllocateDec(CobolDec size, char fill, out bool notAvail)
    {
        notAvail = false;
        if (size.Sig <= 0) return ManagedPointer.Null;           // GR2: also ceil(-0.5) = 0
        Int128 up;
        if (size.Exp >= 0)
        {
            if (!CobolNum.WideningFits(size.Sig, size.Exp)) { notAvail = true; return ManagedPointer.Null; }
            up = size.Exp == 0 ? size.Sig : size.Sig * Pow10.AsWide(size.Exp);
        }
        else if (-size.Exp > 38) up = 1;                          // 0 < value < 1 (Sig < 10^39): GR1 rounds up to 1
        else
        {
            Int128 pow = Pow10.AsWide(-size.Exp);
            up = size.Sig / pow + (size.Sig % pow != 0 ? 1 : 0);  // GR1
        }
        return Allocate(up, fill, out notAvail);
    }

    /// <summary>FREE (ISO §2023:14.9.15.4 GR1): (a) a pointer addressing the start of storage obtained by ALLOCATE
    /// and not yet freed, release it (the cell's life ends, <see cref="StorageCell.End"/>, and its image is
    /// dropped; every dangling alias then fails loud at <see cref="Deref"/>, the "contents become undefined"
    /// license made loud) and the operand becomes NULL; (b) a NULL operand, no operation; (c) anything else,
    /// the operand is unchanged and <paramref name="notAlloc"/> reports the nonfatal
    /// <c>EC-STORAGE-NOT-ALLOC</c> for the emitter's TurnState-gated status block.</summary>
    /// <param name="p">The pointer's content; null is the predefined address NULL.</param>
    /// <param name="notAlloc">Whether the pointer names no storage that ALLOCATE obtained.</param>
    [GeneratedCodeCallable]
    public static ManagedPointer Free(ManagedPointer? p, out bool notAlloc)
    {
        notAlloc = false;
        if (p is null || p.IsNull) return ManagedPointer.Null;   // GR1b, no-op
        // "currently allocated" (GR1a): an allocated cell whose current life the pointer names, a pointer into an
        // ended life (an earlier FREE) is not the start of storage that is currently allocated, so it falls to GR1c.
        if (p is CellPointer { Offset: 0, Cell.Allocated: true } w && w.Generation == w.Cell.Generation)
        {
            w.Cell.End(StorageEnd.Freed);   // GR1a: released; dangling aliases trip Deref loud
            return ManagedPointer.Null;
        }
        notAlloc = true;           // GR1c: not the start of an allocation
        return p;
    }

    /// <summary>Read a managed slot of a shared storage area (the pointer third): the value
    /// of a class-pointer / class-object member of a BASED, EXTERNAL or ADDRESS-OF-taken record, which lives
    /// in <see cref="StorageCell.SlotAt"/> rather than in the cell's byte image because a managed reference is
    /// not a byte sequence. The slot answers while the member's positions hold the image it was stored with
    /// (<see cref="StorageCell.TryStandingSlot"/>). Other positions were written through another description of the area, by the fill of an
    /// ALLOCATE or by the seed of the area, and are decoded (<see cref="PointerImage.Decode{T}"/>): zero positions are NULL, and positions this
    /// run unit gave to no reference are a value that is not NULL and names nothing (DOC-A.1-212, DOC-A.1-216).
    /// <paramref name="nullState"/> is the item's COBOL NULL state: the value of an object member nothing was stored in, which has no image
    /// (ISO §2023:14.9.3.4 GR9, §2023:13.18.63.4 GR4).</summary>
    /// <param name="cell">The storage area the member is in.</param>
    /// <param name="byteOffset">The member's 0-based character position; below 0 for an occurrence out of range.</param>
    /// <param name="nullState">The value of a member with no storage, and of positions that decode to NULL.</param>
    [GeneratedCodeCallable]
    public static T SlotRead<T>(StorageCell cell, int byteOffset, T nullState) =>
        byteOffset < 0 ? nullState   // no storage (CobolString.Window)
        : cell.TryStandingSlot(byteOffset, out object? held) && held is T v ? v
        : PointerImage.Decode(cell.PositionsAt(byteOffset, PointerImage.Width), nullState);

    /// <summary>Store a managed slot (the receiving twin of <see cref="SlotRead{T}"/>) and the member's
    /// storage image. The area is one storage area in two halves, and a pointer member's 8
    /// storage positions hold the image <see cref="PointerImage"/> defines for its value (<c>docs/conformance</c>
    /// §7 DOC-A.1-216: the address in the implementation's binary order, NULL as zero), so a byte window over those
    /// positions (a BASED <c>X(8)</c>, an <c>ADDRESS OF</c> alias, a group MOVE) reads the same thing the CALL
    /// boundary's BY CONTENT record does. Both halves are written here, by the one store every pointer-member
    /// write goes through, so they cannot be set apart. A class-object member has no image
    /// (<see cref="PointerImage.OfSlot{T}"/> answers null for it) and its reserved positions are left alone.
    /// <typeparamref name="T"/> is the member's own carrier type: a null reference alone cannot say whether it is
    /// a NULL data-pointer (an image of zeros) or a NULL object reference (none).</summary>
    /// <param name="cell">The storage area the member is in.</param>
    /// <param name="byteOffset">The member's 0-based character position; below 0 for an occurrence out of range.</param>
    /// <param name="value">The reference to store.</param>
    [GeneratedCodeCallable]
    public static void SlotWrite<T>(StorageCell cell, int byteOffset, T value)
    {
        if (byteOffset < 0) return;   // a store into no storage is lost (CobolString.Window)
        _ = cell.PositionsAt(byteOffset, PointerImage.Width);   // the member's positions are in the area, before either half is written
        string? image = PointerImage.OfSlot(value);
        cell.SetSlotAt(byteOffset, value, image);
        if (image is not null) cell.StoreWindow(byteOffset + 1, image.Length, image);
    }
}
