// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Exceptions;

namespace WiseOwl.Cobol.Runtime.Values.Tables;

/// <summary>
/// Table-element access (ISO §2023:8.4.2.3 subscripting). Every emitted subscripted reference routes through
/// <see cref="At{T}(T[], Occurrence)"/>: the one occurrence-number→element mapping.
/// </summary>
[GeneratedCodeCallable]
public static class CobolTable
{
    /// <summary>The concatenated images of the first <paramref name="count"/> occurrences of an OCCURS DEPENDING
    /// <paramref name="table"/> whose elements are variable-length groups (ISO §2023:14.9.11.4 GR7's
    /// documented format): each occurrence contributes its own current extent
    /// (<paramref name="image"/> = its <c>CurrentImage()</c>), in occurrence order, and the count is the table's
    /// current one (§2023:13.18.38.4 GR8, only the part the DEPENDING item names is used). A count outside the table is
    /// clamped; the caller has already applied the EC-BOUND-ODO clamp (<see cref="OdoExtent"/>).</summary>
    /// <param name="table">The occurrences, the first one first.</param>
    /// <param name="count">The number of occurrences in use.</param>
    /// <param name="image">Gives the characters of an occurrence.</param>
    [GeneratedCodeCallable]
    public static string ConcatImages<T>(T[] table, int count, Func<T, string> image)
    {
        var sb = new System.Text.StringBuilder();
        for (int i = 0; i < Math.Clamp(count, 0, table.Length); i++) sb.Append(image(table[i]));
        return sb.ToString();
    }

    /// <summary>
    /// The table element at a 1-based <paramref name="occurrence"/> number, as a writable reference. The parameter is
    /// an <see cref="Occurrence"/> so a subscript that left <c>long</c>'s range reaches the
    /// diagnostic with its exact value; a native <c>long</c> or <c>int</c> converts implicitly, and a conversion to
    /// <c>long</c> exists too, so the table accessors have exactly one overload per job (a <c>long</c> overload beside
    /// this one would make every <c>int</c> argument ambiguous).
    /// <para><b>Out-of-range</b> (ISO §2023:8.4.2.3.4 GR2): with EC-BOUND-SUBSCRIPT checking on the condition is raised
    /// (<see cref="SubscriptOutOfRange"/>); with it off (the COBOL-85 semantics, since COBOL-85 has no exception
    /// conditions) the reference continues benignly per the implementor-defined rule the NIST-85 golden requires:
    /// reads see a fresh empty element, writes are absorbed. The element
    /// is a per-thread, per-type scratch slot, re-emptied on every out-of-range access (<see cref="Empty{T}()"/>), so a
    /// group element is read and stored whole like any other. An occurrence that saturated sits at <c>long</c>'s
    /// extreme, which no table contains, so it falls into the out-of-range outcome with no test of its own.</para>
    /// </summary>
    /// <param name="table">The occurrences, the first one first.</param>
    /// <param name="occurrence">The occurrence number, from 1.</param>
    [GeneratedCodeCallable]
    public static ref T At<T>(T[] table, Occurrence occurrence)
    {
        long position = occurrence.Value;
        // A null table counts as a table of no occurrences, so every subscript of it is out of range and resolves
        // benignly too, at every further level of a multi-dimension reference.
        int highest = table?.Length ?? 0;
        if (Permissible(position, highest)) return ref table![(int)(position - 1)];
        SubscriptOutOfRange(occurrence, highest);
        return ref OutOfRange<T>();
    }

    /// <summary>The one §2023:8.4.2.3.4 GR2 range test of a subscript, for every kind of table the runtime holds: a
    /// fixed or occurs-depending table here, a dynamic-capacity table's <see cref="CobolDynTable{T}"/> accessors and a
    /// report writer's repeating sum counter, so no kind writes the test itself. GR2: "If the
    /// value of the subscript is not a positive integer or is less than one or is greater than the highest permissible
    /// occurrence number, the EC-BOUND-SUBSCRIPT exception condition is set to exist." <paramref name="highest"/> is
    /// the highest permissible occurrence number of the table kind asking.</summary>
    internal static bool Permissible(long position, long highest) => position >= 1 && position <= highest;

    /// <summary>The one §2023:8.4.2.3.4 GR2 raise: sets EC-BOUND-SUBSCRIPT with the one detail text,
    /// which names the subscript's value as the program holds it (<see cref="Occurrence.ToString"/>, even past
    /// <c>long</c>) and the range it left. Raised before any continuation, so a reference with checking on reports the
    /// condition; with checking off it returns and the caller continues with its own table kind's continuation (the
    /// fixed table's <see cref="OutOfRange{T}"/>, the dynamic table's seeded scratch, the sum counter's zero).</summary>
    /// <param name="occurrence">The subscript's value.</param>
    /// <param name="highest">The highest permissible occurrence number, or <see langword="null"/> when the reference
    /// has no upper bound (a dynamic table's receiving reference grows to any positive occurrence, §2023:8.5.1.9.3);
    /// the detail then says the value "is not a positive integer".</param>
    /// <param name="subject">What the subscript selects, when it is not a data item's table (a report's sum counter).</param>
    /// <param name="range">What the range is, when it is not the table's size (a dynamic table's current capacity).</param>
    /// <param name="clause">The clause that defines the range, cited before GR2 (a dynamic table's 8.5.1.9.2).</param>
    internal static void SubscriptOutOfRange(Occurrence occurrence, long? highest, string? subject = null,
                                             string? range = null, string? clause = null)
    {
        string outside = highest is { } h ? $"is outside 1..{h}{(range is null ? "" : ", " + range)}" : "is not a positive integer";
        RunUnit.Current.Exceptions.RaiseIfEnabled(CheckedCondition.BoundSubscript,
            $"{(subject is null ? "" : subject + " ")}subscript {occurrence} {outside} (ISO {(clause is null ? "" : clause + ", ")}§2023:8.4.2.3.4 GR2)");
    }

    /// <summary>The empty value an occurrence out of range has: no character for a string, zero for a number, and a record of
    /// such values whose own tables have their shape (<see cref="IOccurrenceRecord"/>), so a group is read and stored whole
    /// like any other. A table left null would fail both.</summary>
    [GeneratedCodeCallable]
    public static T Empty<T>()
    {
        if (typeof(T) == typeof(string)) return (T)(object)string.Empty;
        if (default(T) is not IOccurrenceRecord record) return default!;
        record.FormEmpty();
        return (T)record;
    }

    /// <summary>A fixed table of <paramref name="count"/> empty occurrences (<see cref="Empty{T}()"/>).</summary>
    /// <param name="count">The number of occurrences.</param>
    [GeneratedCodeCallable]
    public static T[] EmptyOccurrences<T>(int count)
    {
        var all = new T[count];
        for (int i = 0; i < all.Length; i++) all[i] = Empty<T>();
        return all;
    }

    /// <summary>The checking-off continuation of a fixed or occurs-depending table's out-of-range reference, reached
    /// only after <see cref="SubscriptOutOfRange"/> returned (the policy <see cref="At{T}(T[], Occurrence)"/> states):
    /// the per-thread scratch cell, re-defaulted on every out-of-range access to the empty value
    /// (<c>string.Empty</c> for a string element, the zeroed value otherwise).</summary>
    private static ref T OutOfRange<T>()
    {
        Scratch<T>.Slot = Empty<T>();
        return ref Scratch<T>.Slot;
    }

    /// <summary>The one §2023:13.18.38.4 GR7 bound test of an OCCURS DEPENDING value (the element
    /// reference and the extent channel share it): "the value of the data item referenced by data-name-1 shall
    /// fall within the bounds from integer-1 through integer-2. If the value of the data item does not fall within
    /// the specified bounds, the EC-BOUND-ODO exception condition is set to exist." <paramref name="where"/> names the
    /// use the value was tested at, when that is a reference to the table.</summary>
    private static void TestOdoBounds(Occurrence depending, int min, int max, string? where = null)
    {
        if (depending.Value < min || depending.Value > max)
            RunUnit.Current.Exceptions.RaiseIfEnabled(CheckedCondition.BoundOdo,
                $"OCCURS DEPENDING value {depending} is outside {min}..{max}{(where is null ? "" : " " + where)} (ISO §2023:13.18.38.4 GR7)");
    }

    /// <summary>An element of an OCCURS DEPENDING table, referenced where EC-BOUND-ODO checking can be enabled:
    /// ISO §2023:13.18.38.4 GR7, "At the time the subject of entry is referenced or any data item subordinate or
    /// superordinate to the subject of entry is referenced, the value of the data item referenced by data-name-1 shall
    /// fall within the bounds from integer-1 through integer-2. If the value of the data item does not fall within the
    /// specified bounds, the EC-BOUND-ODO exception condition is set to exist." A reference to the subject or to an
    /// item subordinate to it passes through this level's subscript, so the test is made here, before the element is
    /// located (not only in the superordinate group's extent, <see cref="OdoExtent"/>).
    /// With checking off the condition is not raised and the element reference proceeds exactly as
    /// <see cref="At{T}(T[], Occurrence)"/>; the subscript's own range is still 1..integer-2 (§2023:8.4.2.3.4 GR2): "the highest
    /// permissible occurrence number … of an occurs-depending table is the maximum number of occurrences").</summary>
    /// <param name="table">The occurrences, the first one first.</param>
    /// <param name="occurrence">The occurrence number, from 1.</param>
    /// <param name="depending">The value of the DEPENDING ON item.</param>
    /// <param name="min">Integer-1 of the OCCURS DEPENDING clause.</param>
    /// <param name="max">Integer-2 of the OCCURS DEPENDING clause, the maximum number of occurrences.</param>
    [GeneratedCodeCallable]
    public static ref T At<T>(T[] table, Occurrence occurrence, Occurrence depending, int min, int max)
    {
        TestOdoBounds(depending, min, max, "at a reference to the table");
        return ref At(table, occurrence);
    }

    /// <summary>The subscript of a table reference that locates its element by arithmetic, not through <see cref="At{T}(T[], Occurrence)"/>,
    /// a Tier-B view's window over its class's one backing: the §2023:8.4.2.3.4 GR2 range test
    /// (<see cref="Permissible"/> / <see cref="SubscriptOutOfRange"/>, the same one test and raise) against
    /// <paramref name="highest"/>, the table's highest permissible occurrence number. Returns the displacement of the
    /// occurrence from the first, in the units of <paramref name="stride"/>, the size of one; with checking off an occurrence out of
    /// range is no storage (<see cref="NoStorage"/>), as it is for <see cref="At{T}(T[], Occurrence)"/>.</summary>
    /// <param name="occurrence">The occurrence number, from 1.</param>
    /// <param name="highest">The highest permissible occurrence number.</param>
    /// <param name="stride">The size of one occurrence, in the units the result is wanted in.</param>
    [GeneratedCodeCallable]
    public static long Displacement(Occurrence occurrence, long highest, long stride)
    {
        if (Permissible(occurrence.Value, highest)) return (occurrence.Value - 1) * stride;
        SubscriptOutOfRange(occurrence, highest);
        return NoStorage;
    }

    /// <summary><paramref name="value"/>, once <paramref name="test"/>, the test of an operand's bounds, has been made: the length of an item whose description fixes it, which reads
    /// no content of the item but identifies it (§2023:14.6.4).</summary>
    /// <param name="value">The length of the item.</param>
    /// <param name="test">The result of the bound test, not used.</param>
    [GeneratedCodeCallable]
    public static long AfterTest(long value, long test) => value;

    /// <summary>The range test of a subscript of a table with no upper bound: a dynamic-capacity table, whose receiving reference grows it to
    /// any positive occurrence (§2023:8.5.1.9.3) and whose sending reference is compared with the current capacity where the element is read.</summary>
    /// <param name="occurrence">The occurrence number, from 1.</param>
    [GeneratedCodeCallable]
    public static void RequirePositiveSubscript(Occurrence occurrence)
    {
        if (occurrence.Value < 1) SubscriptOutOfRange(occurrence, null);
    }

    /// <summary>The displacement of an occurrence out of range, which names no storage (docs/conformance D-FATAL-UNCHECKED): a value
    /// that no other subscript of the reference, and no unit it is counted in, brings back to a position of the record. A record has
    /// fewer than 2^52 positions and a table seven dimensions at most, so a position that has one such term or more is negative, and
    /// its remainder modulo 2^52 is where the reference stands with occurrence 1 in place of each occurrence out of range.</summary>
    private const long NoStorage = -(1L << 52);

    /// <summary>A computed position as the <c>int</c> a window helper takes: the position itself, or below zero when a subscript is out
    /// of range (<see cref="NoStorage"/>), the one mark by which every window helper knows that there is nothing to read or store. The
    /// complement of the marked value is the remainder <see cref="NoStorage"/> describes, which finds the description of a
    /// dynamic-capacity table inside the occurrence (<see cref="StorageCell.DynTableAt"/>).</summary>
    /// <param name="position">The 0-based position, or a negative number for no storage.</param>
    [GeneratedCodeCallable]
    public static int WindowPosition(long position) =>
        (int)position == position ? (int)position : ~(int)(position & (-NoStorage - 1));

    /// <summary>The image of a group occurrence whose items are not all held as characters: <paramref name="image"/>, or no character when
    /// the reference selects no occurrence. The image is composed first, so the subscripts' own tests have run.</summary>
    /// <param name="image">The characters of the occurrence.</param>
    /// <param name="selected">Whether the reference selects an occurrence.</param>
    [GeneratedCodeCallable]
    public static string ImageOf(string image, bool selected) => selected ? image : "";

    /// <summary><see cref="ImageOf(string, bool)"/> of a variable-length group's carrier: with no occurrence selected its fixed run has no
    /// character, and its components are the empty record's, empty already.</summary>
    /// <param name="carrier">The content of the occurrence.</param>
    /// <param name="selected">Whether the reference selects an occurrence.</param>
    [GeneratedCodeCallable]
    public static CobolVarGroup ImageOf(CobolVarGroup carrier, bool selected) => selected ? carrier : carrier with { Fixed = "" };

    /// <summary>Whether <paramref name="occurrence"/> selects an occurrence of a table of <paramref name="highest"/>, with no condition set: the
    /// question <see cref="ImageOf(string, bool)"/> is asked with, after the reference made the test that sets one.</summary>
    /// <param name="occurrence">The occurrence number, from 1.</param>
    /// <param name="highest">The highest permissible occurrence number.</param>
    [GeneratedCodeCallable]
    public static bool Selects(Occurrence occurrence, long highest) => Permissible(occurrence.Value, highest);

    /// <summary>The <see cref="Displacement(Occurrence, long, long)"/> of an element of an occurs-depending table: the same bound test of
    /// data-name-1 (§2023:13.18.38.4 GR7) the <see cref="At{T}(T[], Occurrence, Occurrence, int, int)"/> of an
    /// element path makes, before the subscript's own range (§2023:8.4.2.3.4 GR2 against integer-2).</summary>
    /// <param name="occurrence">The occurrence number, from 1.</param>
    /// <param name="highest">The highest permissible occurrence number.</param>
    /// <param name="stride">The size of one occurrence, in the units the result is wanted in.</param>
    /// <param name="depending">The value of the DEPENDING ON item.</param>
    /// <param name="min">Integer-1 of the OCCURS DEPENDING clause.</param>
    /// <param name="max">Integer-2 of the OCCURS DEPENDING clause, the maximum number of occurrences.</param>
    [GeneratedCodeCallable]
    public static long Displacement(Occurrence occurrence, long highest, long stride, Occurrence depending, int min, int max)
    {
        TestOdoBounds(depending, min, max, "at a reference to the table");
        return Displacement(occurrence, highest, stride);
    }

    /// <summary>The out-of-range reference's scratch cell (checking off: the reference reads the empty value and a
    /// store into it is discarded). <b>One per thread</b>: it is returned by <c>ref</c>, so a
    /// process-wide cell would let two run units on two threads that both took an out-of-range subscript write one
    /// location between the reset above and the caller's use. A run unit executes on one thread at a time and the
    /// cell is overwritten before every use, so a per-thread cell carries nothing between run units.</summary>
    private static class Scratch<T>
    {
        [ThreadStatic] private static Cell? s_cell;

        /// <summary>This thread's cell (created on the thread's first out-of-range reference of type T).</summary>
        public static ref T Slot => ref (s_cell ??= new Cell()).Value;

        private sealed class Cell { public T Value = default!; }
    }

    /// <summary>The current character extent of an occurs-depending group operand (ISO/IEC 1989:2023 §2023:13.18.38
    /// GR8): the fixed prefix plus data-name-1's value clamped to [0, max] occurrences, times the per-occurrence
    /// width. A count outside integer-1..integer-2 makes the excess content undefined (GR7) and sets EC-BOUND-ODO
    /// where checking is enabled; with checking off the benign clamp stands.</summary>
    /// <param name="count">The value of the DEPENDING ON item.</param>
    /// <param name="min">integer-1 of the OCCURS DEPENDING clause: the lower bound §2023:13.18.38.4 GR7 requires the
    /// control value to fall within.</param>
    /// <param name="max">Integer-2 of the OCCURS DEPENDING clause, the maximum number of occurrences.</param>
    /// <param name="fixedUnits">The size of the group's part before the table, in positions.</param>
    /// <param name="elemUnits">The size of one occurrence, in positions.</param>
    [GeneratedCodeCallable]
    public static int OdoExtent(Occurrence count, int min, int max, int fixedUnits, int elemUnits) =>
        fixedUnits + (int)CurrentCount(count, min, max) * elemUnits;

    /// <summary>The current extent, in positions, of an occurs-depending group operand whose occurrences are
    /// <paramref name="strideUnits"/> apart but whose last occurrence ends where its own width does, a bit table's
    /// with an ALIGNED subject or member (§2023:13.18.1.4 GR2: "applies to each occurrence of that item", so the
    /// occurrences are a whole number of bytes apart; §2023:8.5.1.6.3 generates filler only "as needed to advance alignment to a required natural boundary for the
    /// next item", and the last occurrence has no next one). <paramref name="trailingUnits"/> is the filler that pads
    /// that last occurrence to the stride (<c>stride − width</c>); it is given back once at least one occurrence
    /// exists: the extent at <c>c</c> occurrences is <c>fixed + c × stride − trailing</c> for <c>c &gt; 0</c> and
    /// <c>fixed</c> for none, which is the extent the same table fixed at <c>c</c> occurrences has
    /// (<c>BitLayout.TableBits</c>), and what FUNCTION LENGTH of a bit group counts in boolean positions (§2023:15.50.4
    /// rule 1). With no trailing filler it is <see cref="OdoExtent"/>.</summary>
    /// <param name="count">The value of the DEPENDING ON item.</param>
    /// <param name="min">Integer-1 of the OCCURS DEPENDING clause.</param>
    /// <param name="max">Integer-2 of the OCCURS DEPENDING clause, the maximum number of occurrences.</param>
    /// <param name="fixedUnits">The size of the group's part before the table, in positions.</param>
    /// <param name="strideUnits">The number of positions from the start of one occurrence to the start of the next.</param>
    /// <param name="trailingUnits">The number of filler positions after the content of an occurrence.</param>
    [GeneratedCodeCallable]
    public static int OdoExtentTrimmed(Occurrence count, int min, int max, int fixedUnits, int strideUnits, int trailingUnits) =>
        TrimmedExtent(CurrentCount(count, min, max), fixedUnits, strideUnits, trailingUnits);

    /// <summary>The one rule for the extent of <paramref name="count"/> occurrences <paramref name="strideUnits"/>
    /// apart after <paramref name="fixedUnits"/>, the last of them giving back its <paramref name="trailingUnits"/> of
    /// filler (<see cref="OdoExtentTrimmed"/>'s rule, over a count already tested and clamped). Read by the extent
    /// channels here and by <see cref="OdoTail"/>, the variable-length group codec's and a cell window's geometry of the
    /// same table; every channel applies the trailing term.</summary>
    internal static int TrimmedExtent(long count, int fixedUnits, int strideUnits, int trailingUnits) =>
        fixedUnits + (int)count * strideUnits - (count > 0 ? trailingUnits : 0);

    /// <summary>The occurrence count an extent is measured at: data-name-1's value, tested against
    /// integer-1..integer-2 and clamped to 0..integer-2.</summary>
    private static long CurrentCount(Occurrence count, int min, int max)
    {
        // §2023:13.18.38.4 GR7: both ends matter (TestOdoBounds); checking off keeps the clamp, whose result GR7's
        // closing sentence makes undefined content and therefore a conforming implementor choice.
        TestOdoBounds(count, min, max);
        long n = count.Value;
        return n < 0 ? 0 : n > max ? max : n;
    }

    /// <summary>The current character extent of an occurs-depending group operand whose positions are counted in
    /// <paramref name="positionsPerChar"/> units (1 for a character subtree, 8 for one holding USAGE BIT leaves,
    /// ISO/IEC 1989:2023 §2023:8.5.1.6.3): <see cref="OdoExtentTrimmed"/> rounded up to whole characters.
    /// The ceiling is where §2023:8.5.1.6.3's trailing-filler rule puts the group's own partial byte, and it is the same
    /// rounding §2023:15.50.4 RV9 requires of every other bit width. With <paramref name="positionsPerChar"/> = 1 it is
    /// the identity, so the character channel has one arm, never a units branch.
    /// <para>The last occurrence's <paramref name="trailingUnits"/> are given back before the ceiling, exactly as the
    /// position channel gives them back: a bit table whose occurrences stride whole bytes can begin in
    /// the middle of a byte, and then its stride-counted end lies in a later byte than its real end does,
    /// <c>05 BA PIC 1(2). 05 SUB GROUP-USAGE BIT OCCURS 1 TO 3 DEPENDING ON N. 10 SA PIC 1. 10 TA PIC 1(5) ALIGNED.</c>
    /// at N = 2 ends at bit 29 (4 characters), its stride count at bit 34 (5).</para></summary>
    /// <param name="count">The value of the DEPENDING ON item.</param>
    /// <param name="min">Integer-1 of the OCCURS DEPENDING clause.</param>
    /// <param name="max">Integer-2 of the OCCURS DEPENDING clause, the maximum number of occurrences.</param>
    /// <param name="fixedUnits">The size of the group's part before the table, in positions.</param>
    /// <param name="strideUnits">The number of positions from the start of one occurrence to the start of the next.</param>
    /// <param name="trailingUnits">The number of filler positions after the content of an occurrence.</param>
    /// <param name="positionsPerChar">The number of positions in one character: 1, or 8 when the group is counted in
    /// bits.</param>
    [GeneratedCodeCallable]
    public static int OdoExtentChars(Occurrence count, int min, int max, int fixedUnits, int strideUnits, int trailingUnits,
                                     int positionsPerChar)
    {
        int units = OdoExtentTrimmed(count, min, max, fixedUnits, strideUnits, trailingUnits);
        return positionsPerChar <= 1 ? units : (units + positionsPerChar - 1) / positionsPerChar;
    }

    // ── The whole-table walk ─────────────────────────────────────────────────────────────────────

    /// <summary>
    /// The storage image of a whole table a statement references without the subscripts of its own level (X3.23-1985 USE FOR
    /// DEBUGGING general rule 24 c: DEBUG-CONTENTS "contains the content of the data item referenced by identifier-1"): the images of its current occurrences in storage order, the same row-major walk as <c>IntrinsicArguments.AllArgs</c>,
    /// each level's range read as that level is entered. A table whose current count is zero (an OCCURS DEPENDING table at
    /// integer-1 = 0, a dynamic-capacity table at capacity zero) has the empty image; it is not an error, because this is the
    /// content of a data item and not an argument list.
    /// </summary>
    /// <param name="counts">One function for each level of the table, the outermost first. It gets the occurrence numbers
    /// chosen so far and gives the number of occurrences of its level.</param>
    /// <param name="element">Gives the characters of the element with the given occurrence numbers, from 1.</param>
    [GeneratedCodeCallable]
    public static string AllImage(Func<long[], long>[] counts, Func<long[], string> element)
    {
        var image = new System.Text.StringBuilder();
        EnumerateOccurrences(counts, idx => image.Append(element(idx)));
        return image.ToString();
    }

    /// <summary>The one row-major walk over a table's ranges, outermost first, the rightmost level varying fastest; each level's
    /// range is a function of the outer indices, read when the level is entered.</summary>
    internal static void EnumerateOccurrences(Func<long[], long>[] counts, Action<long[]> visit)
    {
        var idx = new long[counts.Length];
        void Walk(int level)
        {
            if (level == counts.Length) { visit(idx); return; }
            long n = counts[level](idx);
            for (long i = 1; i <= n; i++) { idx[level] = i; Walk(level + 1); }
        }
        Walk(0);
    }

    /// <summary>A fixed table's initial elements, built at run time: <paramref name="element"/> composes occurrence
    /// <c>o</c> (1..<paramref name="count"/>) afresh for every element, so an element that holds a nested table gets
    /// its own array and no two occurrences share storage. It is what lets the compiler emit a table's initial
    /// state in text proportional to its description rather than to its element count (an array
    /// literal of one hundred million element initializers would be the text of a `10000 x 10000` table).</summary>
    /// <param name="count">The number of occurrences.</param>
    /// <param name="element">Gives the initial content of the occurrence with the given number, from 1.</param>
    [GeneratedCodeCallable]
    public static T[] Fill<T>(int count, Func<int, T> element)
    {
        var all = new T[count];
        for (int i = 0; i < all.Length; i++) all[i] = element(i + 1);
        return all;
    }

    /// <summary>Whether an occurrence's rank lies in the run <paramref name="lo"/>..<paramref name="hi"/> of a
    /// Format-2 (table) VALUE phrase AND is the run position that takes literal number <paramref name="residue"/>
    /// of <paramref name="modulus"/> (ISO §2023:13.18.63.4 GR13: the literals "are reused, in the order specified"), the
    /// run-time occurrence test of INITIALIZE … TO VALUE (§2023:14.9.20.4 GR6a.3).</summary>
    /// <param name="rank">The number of the occurrence among all occurrences of the table, from 1.</param>
    /// <param name="lo">The first occurrence the VALUE phrase covers.</param>
    /// <param name="hi">The last occurrence the VALUE phrase covers.</param>
    /// <param name="modulus">The number of literals in the phrase.</param>
    /// <param name="residue">The 0-based number of the literal.</param>
    [GeneratedCodeCallable]
    public static bool InSpan(long rank, long lo, long hi, int modulus, int residue) =>
        rank >= lo && rank <= hi && (modulus == 1 || (rank - lo) % modulus == residue);

    /// <summary>
    /// The table SORT (ISO §2023:14.9.40 Format 2), run so that a COBOL exception condition raised by the key
    /// comparison still reaches the statement guard.
    /// </summary>
    /// <remarks>
    /// <para>The sort is an index sort with a <see cref="Comparison{T}"/>, a tie broken by the order before: stable, which is what
    /// §2023:14.9.40.4 GR19c/GR3c require of equal keys. But the framework's array sort catches anything a comparer throws and
    /// re-throws it as <see cref="InvalidOperationException"/> "Failed to compare two elements in the array",
    /// on the assumption that a throwing comparer is an inconsistent one. A COBOL comparer is not: §2023:14.9.40.4
    /// GR8 makes a key comparison follow the relation-condition rules, and §2023:14.6.13.2 GR2 makes referencing a
    /// numeric key whose content is not valid set the fatal EC-DATA-INCOMPATIBLE. Wrapped, that fatal would not
    /// match the emitted statement guard's <c>catch (CobolFatalException)</c>, so a program with a USE
    /// declarative for the condition would die with an unhandled .NET exception instead of running its declarative.</para>
    /// <para>So the wrapper is undone here, at the one place a COBOL comparer is handed to the framework, and the
    /// original is re-thrown with its stack intact (<see cref="System.Runtime.ExceptionServices.ExceptionDispatchInfo"/>, never a bare
    /// <c>throw f</c>, which would reset it). Any future comparer raise, a float key's EC-DATA-NOT-FINITE, a
    /// locale collation condition, is covered by construction rather than by remembering to add an arm.</para>
    /// </remarks>
    /// <param name="occurrences">The table's current occurrences, and only those (§2023:14.9.40.4 GR20, "The number of
    /// occurrences of table elements referenced by data-name-2 is determined by the rules in the OCCURS clause"):
    /// the first data-name-1 elements of an OCCURS DEPENDING table (§2023:13.18.38.4 GR7), a
    /// dynamic-capacity table's current capacity (<see cref="CobolDynTable{T}.CurrentOccurrences"/>), the whole
    /// array of a fixed one. Sorting the physical array would pull the stale content past the current count into the
    /// table and push real elements out of it. The sorted occurrences are placed back into the same span (GR24).</param>
    /// <param name="compare">The statement's key comparer (GR2 significance, GR19 direction).</param>
    [GeneratedCodeCallable]
    public static void SortInPlace<T>(Span<T> occurrences, Comparison<T> compare)
    {
        T[] before = occurrences.ToArray();
        int[] order = [.. Enumerable.Range(0, before.Length)];
        try
        {
            // An index sort: a tie keeps the order before (GR3 c), and an element the array sort compares with itself (its pivot)
            // uses no key's content, so it cannot set the incompatible-data condition of a key no two elements are compared on
            // (§2023:14.6.13.2).
            Array.Sort(order, (x, y) => x == y ? 0 : compare(before[x], before[y]) is var c and not 0 ? c : x - y);
        }
        catch (InvalidOperationException ex) when (ex.InnerException is CobolFatalException fatal)
        {
            System.Runtime.ExceptionServices.ExceptionDispatchInfo.Capture(fatal).Throw();
            throw;   // unreachable: Throw() does not return; present because the compiler cannot know that
        }
        for (int i = 0; i < order.Length; i++) occurrences[i] = before[order[i]];
    }
}
