// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Exceptions;
using WiseOwl.Cobol.Runtime.Values.Tables;

namespace WiseOwl.Cobol.Runtime.Values.Text;

/// <summary>
/// COBOL character-position value semantics over .NET <see cref="string"/>, the one fixed-width store/compare
/// substrate for the string-stored categories: alphanumeric (PIC X / A), national (PIC N, one .NET UTF-16
/// <see cref="char"/> per national position, the documented D-N1 implementor choice), and boolean (PIC 1, one
/// '0'/'1' character per boolean position, the §2023:13.18.40.4 GR14 alphanumeric-representation license, D-B1).
/// The category difference is carried entirely by the pad character: alphanumeric/national fill with
/// space (§2023:14.6.8.4/§2023:14.6.8.5, the national space is U+0020 under the Latin-1 identity), boolean with
/// boolean zero '0' (§2023:14.6.8.6).
/// </summary>
[GeneratedCodeCallable]
public static class CobolString
{
    /// <summary>
    /// Store <paramref name="value"/> into a character receiver of <paramref name="width"/> positions,
    /// applying COBOL MOVE rules (ISO/IEC 1989:2023 §2023:14.9.25 / §2023:14.6.8): left-justified by default, pad on the
    /// right with <paramref name="pad"/>, truncate on the right when too long; right-justified
    /// (<c>JUSTIFIED RIGHT</c>, §2023:13.18.32.4 GR1/GR2), pad/truncate on the left.
    /// </summary>
    /// <param name="value">The characters to store; null counts as empty.</param>
    /// <param name="width">The size of the receiving item in character positions.</param>
    /// <param name="justifiedRight">Whether the receiving item has the JUSTIFIED clause.</param>
    /// <param name="pad">The character that fills the rest of the receiving item.</param>
    [GeneratedCodeCallable]
    public static string Store(string? value, int width, bool justifiedRight = false, char pad = ' ')
    {
        value ??= "";
        if (width <= 0) return "";
        if (value.Length == width) return value;

        if (justifiedRight)
            return value.Length > width ? value[^width..] : value.PadLeft(width, pad);
        return value.Length > width ? value[..width] : value.PadRight(width, pad);
    }

    /// <summary><see cref="Store"/> of a value examined where it stands: only the characters the receiver takes are copied.</summary>
    /// <param name="value">The characters to store.</param>
    /// <param name="width">The size of the receiving item in character positions.</param>
    /// <param name="justifiedRight">Whether the receiving item has the JUSTIFIED clause.</param>
    /// <param name="pad">The character that fills the rest of the receiving item.</param>
    [GeneratedCodeCallable]
    public static string StoreText(ExaminedText value, int width, bool justifiedRight = false, char pad = ' ')
    {
        int taken = Math.Min(value.Length, Math.Max(width, 0));
        return Store(value.Text(justifiedRight ? value.Length - taken : 0, taken), width, justifiedRight, pad);
    }

    /// <summary>The number of characters of a text examined where it stands.</summary>
    /// <param name="text">The text.</param>
    [GeneratedCodeCallable]
    public static int LengthText(ExaminedText text) => text.Length;

    /// <summary>The <paramref name="length"/> characters of a text from the zero-based <paramref name="start"/> on, examined where they stand (<see cref="string.Substring(int, int)"/>).</summary>
    /// <param name="text">The text.</param>
    /// <param name="start">The zero-based position of the first character.</param>
    /// <param name="length">The number of characters.</param>
    [GeneratedCodeCallable]
    public static ExaminedText SubstringText(ExaminedText text, int start, int length) => text.Part(start, length);

    /// <summary>As many leading characters of <paramref name="slice"/> as a store into the reference-modified part <paramref name="leftmost"/>, <paramref name="length"/> of an item of
    /// <paramref name="size"/> positions can take. A part outside the item is refused by the store itself (<see cref="SliceOf"/>).</summary>
    internal static string Leading(ExaminedText slice, Occurrence leftmost, Occurrence length, int size)
    {
        long room = length.Value == OmittedRefModLength ? size - (leftmost.Value - 1L) : length.Value;
        return slice.Text(0, (int)Math.Clamp(room, 0, Math.Min(size, slice.Length)));
    }

    /// <summary>The character image <paramref name="s"/> repeated <paramref name="n"/> times: it seeds a
    /// Tier-B REDEFINES backing over a fixed-OCCURS entry, where every occurrence takes the VALUE (ISO §2023:13.18.63
    /// GR9). n ≤ 1 returns the image unchanged.</summary>
    /// <param name="s">The characters to repeat.</param>
    /// <param name="n">How many times.</param>
    [GeneratedCodeCallable]
    public static string Repeat(string s, int n)
    {
        if (n <= 1 || s.Length == 0) return s;
        return string.Create(checked(s.Length * n), s, static (image, unit) =>
        {
            unit.CopyTo(image);
            for (int done = unit.Length; done < image.Length; done *= 2)   // what is written is repeated, so each copy doubles it
                image[..Math.Min(done, image.Length - done)].CopyTo(image[done..]);
        });
    }

    /// <summary>
    /// The one §2023:8.3.3.6.4 GR2 sizing of a figurative constant against an associated operand.
    /// The rule, verbatim: "the string of characters is repeated character by character until the size of the
    /// resultant string is greater than or equal to the number of character positions in the associated data
    /// item, literal, or intermediate result. This resultant string is then truncated from the right until the
    /// number of character positions remaining is equal either to 1 or to the number of character positions in
    /// the associated data item, literal, or intermediate result, whichever is greater."
    /// <para><paramref name="seed"/> is the figurative's own string, one fill character for a plain figurative
    /// word, literal-1 for <c>ALL literal-1</c>. An empty seed yields spaces (nothing to repeat). The compiler's
    /// compile-time fold (<c>EmitText.RepeatToWidth</c>, used where the associated width is a static property of
    /// a VALUE clause or a fixed receiver) forwards here, so the constant-folded and the runtime-sized forms can
    /// never drift apart.</para>
    /// </summary>
    /// <param name="seed">The characters of the figurative constant; one character, or the literal of ALL.</param>
    /// <param name="width">The size of the operand it is associated with, in character positions.</param>
    public static string FigToWidth(string seed, int width)
    {
        int w = Math.Max(width, 1);                    // GR2's "equal either to 1 or to … whichever is greater"
        if (seed.Length == 0) return new string(' ', w);
        if (seed.Length == w) return seed;             // already the associated operand's size, no allocation
        if (seed.Length == 1) return new string(seed[0], w);
        var sb = new System.Text.StringBuilder(w + seed.Length);
        while (sb.Length < w) sb.Append(seed);
        return sb.ToString()[..w];
    }

    /// <summary>The omitted reference-modification length sentinel, the <c>identifier(leftmost:)</c> "to the end"
    /// form (ISO §2023:8.4.3.3.4: "If length is not specified … to the end"). A distinct sentinel (not −1) so that a
    /// specified length that evaluates negative at runtime is distinguishable from the omitted form and can raise
    /// EC-BOUND-REF-MOD (a −1 sentinel would collide with a specified −1, making the §2023:8.4.3.3.4 GR5c
    /// positive-nonzero violation structurally undetectable). Emitted by <c>PlaceTree.SliceLength</c> for the
    /// length-omitted ref-mod and by the INVOKE §2023:14.8.2.2 rule-1 prefix splice.</summary>
    public const int OmittedRefModLength = int.MinValue;

    /// <summary>A specified reference-modifier length, floored one above <see cref="OmittedRefModLength"/> so a
    /// hugely negative specified length can never be the omitted sentinel and be read as "to the end": it stays a
    /// negative length, which item 5c rejects. The floor keeps the exact text of the value it moves
    /// (<see cref="Occurrence.AtLeast"/>), so the violation still names the length the program holds.</summary>
    /// <param name="length">The length the program specifies.</param>
    [GeneratedCodeCallable]
    public static Occurrence SpecifiedRefModLength(Occurrence length) => length.AtLeast(OmittedRefModLength + 1L);

    /// <summary>The one §2023:8.4.3.3.4 GR5c range test, shared by the read (<see cref="RefMod"/>) and the write
    /// (<see cref="SpliceInto"/>). "leftmost … shall be 1..size; a SPECIFIED length shall
    /// be a positive nonzero integer, with leftmost+length-1 &lt;= size." The last conjunct is written as
    /// <c>length &gt; size - leftmost + 1</c>: the natural <c>leftmost + length - 1 &gt; size</c> overflows for a
    /// length near the top of its type (a saturated one included) and wraps to a negative sum that passes the test.
    /// <paramref name="leftmost"/> is already within 1..size when it is evaluated, so the rewritten
    /// form cannot overflow. The operands are the positions' <c>long</c> (<see cref="Occurrence.Value"/>, saturated, so
    /// out of range stays out of range): the test never narrows to <c>int</c>, because a narrowing would
    /// leave the violation's detail naming 2147483647 for a position the program computed as 10^20.</summary>
    private static bool RefModOutOfRange(long leftmost, long length, int size, bool omitted, bool allowZeroLength) =>
        leftmost < 1 || leftmost > size
        || (!omitted && length < 0) || (length == 0 && !allowZeroLength)
        || (length > 0 && length > size - leftmost + 1);

    /// <summary>The one EC-BOUND-REF-MOD raise of the range-checked reference modification: the read
    /// (<see cref="RefMod"/>), the write (<see cref="SpliceInto"/>) and the address (<see cref="RefModStartOffset"/>) all
    /// raise through it. The detail names the positions the program holds (<see cref="Occurrence.ToString"/>:
    /// the exact value even past <c>long</c>), <paramref name="what"/> being the kind of area they fall
    /// outside ("item" or "receiver"). It never returns, whether checking is on or off
    /// (<see cref="ExceptionEngine.RefModViolation"/>).</summary>
    private static void RefModViolation(Occurrence leftmost, Occurrence length, bool omitted, int size, string what) =>
        RunUnit.Current.Exceptions.RefModViolation(
            $"reference modification ({leftmost}:{(omitted ? "" : length.ToString())}) out of range for a "
            + $"{size}-position {what} ({RunUnit.Current.Exceptions.EditionRule("§1985:IV.4.3.8.4.4 GR4", "ISO §2023:8.4.3.3.4 GR5")})");

    /// <summary>
    /// Reference modification read (ISO §2023:8.4.3.3): the substring of <paramref name="s"/> beginning at 1-based
    /// <paramref name="leftmost"/> for <paramref name="length"/> characters (<see cref="OmittedRefModLength"/> = the
    /// omitted "to the end" form). A violation never returns a slice: an out-of-range leftmost/length or a
    /// zero-length result raises the fatal EC-BOUND-REF-MOD when checking is enabled (§2023:14.6.13.1.1;
    /// §2023:8.4.3.3.4) and terminates the run unit when it is not, this implementation's loud-abort rule for an outcome the
    /// standard names no answer for, one rule for the read and the write
    /// (<see cref="SpliceInto"/>) through <see cref="RefModOutOfRange"/>. So past the range test the slice always
    /// lies wholly inside <paramref name="s"/>: there is nothing to clamp and nothing to pad.
    /// </summary>
    /// <param name="s">The characters of the item; null counts as empty.</param>
    /// <param name="leftmost">The 1-based position of the first character.</param>
    /// <param name="length">The number of characters, or <see cref="OmittedRefModLength"/> for all to the end.</param>
    /// <param name="allowZeroLength">Whether a length of zero is admitted.</param>
    [GeneratedCodeCallable]
    public static string RefMod(string? s, Occurrence leftmost, Occurrence length, bool allowZeroLength = false)
    {
        s ??= "";
        var (start, len) = SliceOf(leftmost, length, s.Length, allowZeroLength, "item");
        return len == 0 ? "" : s.Substring(start, len);
    }

    /// <summary><see cref="RefMod"/> of a text examined where it stands.</summary>
    /// <param name="s">The characters of the item.</param>
    /// <param name="leftmost">The 1-based position of the first character.</param>
    /// <param name="length">The number of characters, or <see cref="OmittedRefModLength"/> for all to the end.</param>
    /// <param name="allowZeroLength">Whether a length of zero is admitted.</param>
    [GeneratedCodeCallable]
    public static ExaminedText RefModText(ExaminedText s, Occurrence leftmost, Occurrence length, bool allowZeroLength = false)
    {
        var (start, len) = SliceOf(leftmost, length, s.Length, allowZeroLength, "item");
        return s.Part(start, len);
    }

    /// <summary>The zero-based offset of a reference modifier's leftmost position, for an operand that needs the POSITION
    /// and not the slice: <c>ADDRESS OF identifier-1(leftmost:length)</c>, whose address is that of the unique data item's
    /// first position (ISO §2023:8.4.3.11.4 GR1 over §2023:8.4.3.3.4 GR5). The range test is the one
    /// <see cref="RefModOutOfRange"/> the read and the write spend, with the same outcome (the fatal EC-BOUND-REF-MOD
    /// when checking is enabled, the run unit's termination when it is not) so an address cannot be taken from a
    /// reference modifier that a read of the same reference would refuse. <paramref name="size"/> is identifier-1's
    /// positions, or <see cref="int.MaxValue"/> where the item's size is a run-time fact the bind cannot supply.</summary>
    /// <param name="leftmost">The 1-based position of the first character.</param>
    /// <param name="length">The number of characters, or <see cref="OmittedRefModLength"/> for all to the end.</param>
    /// <param name="size">The size of the item in character positions.</param>
    /// <param name="allowZeroLength">Whether a length of zero is admitted.</param>
    [GeneratedCodeCallable]
    public static int RefModStartOffset(Occurrence leftmost, Occurrence length, int size, bool allowZeroLength = false)
    {
        bool omitted = length.Value == OmittedRefModLength;
        if (RefModOutOfRange(leftmost, length, size, omitted, allowZeroLength))
            RefModViolation(leftmost, length, omitted, size, "item");
        return (int)(leftmost.Value - 1);
    }

    /// <summary>
    /// Reference modification write (ISO §2023:8.4.3.3 / §2023:14.9.24): return <paramref name="dst"/> with the
    /// <paramref name="length"/> characters at 1-based <paramref name="leftmost"/> replaced by
    /// <paramref name="slice"/> (left-justified, <paramref name="pad"/>-filled, truncated to the slice length).
    /// <paramref name="dst"/>'s overall length is preserved; only the targeted positions change (editing is not
    /// re-applied). A boolean receiver splices with boolean-zero fill (§2023:14.6.8.6; §2023:8.4.3.3.4 GR5a, a bit position
    /// is a char index under D-B1). An out-of-range/zero-length ref-mod raises the fatal EC-BOUND-REF-MOD
    /// (§2023:8.4.3.3.4) when checking is enabled and terminates the run unit when it is not: the same
    /// <see cref="RefModOutOfRange"/> and the same outcome as the read (<see cref="RefMod"/>).
    /// <para><paramref name="repeat"/> makes <paramref name="slice"/> a figurative SEED (one fill character, or
    /// the literal of <c>ALL literal-1</c>) repeated character by character over every position of the slice, the
    /// §2023:8.3.3.6.4 GR2 sizing against the reference-modified item (§2023:8.4.3.3.4 GR5 makes it a data item whose length
    /// is known only here, at run time). It is <see cref="FigToWidth"/>'s rule applied in place,
    /// so a figurative stored into a slice and one sized against a fixed receiver cannot answer differently.</para>
    /// </summary>
    /// <param name="dst">The characters of the receiving item; null counts as empty.</param>
    /// <param name="leftmost">The 1-based position of the first character.</param>
    /// <param name="length">The number of characters, or <see cref="OmittedRefModLength"/> for all to the end.</param>
    /// <param name="slice">The characters to store; null counts as empty.</param>
    /// <param name="pad">The character that fills the rest of the slice.</param>
    /// <param name="allowZeroLength">Whether a length of zero is admitted.</param>
    /// <param name="repeat">Whether <paramref name="slice"/> is a figurative constant, which is repeated to the length of
    /// the slice.</param>
    [GeneratedCodeCallable]
    public static string SpliceInto(string? dst, Occurrence leftmost, Occurrence length, string? slice, char pad = ' ',
        bool allowZeroLength = false, bool repeat = false)
    {
        dst ??= "";
        var (start, len) = SliceOf(leftmost, length, dst.Length, allowZeroLength, "receiver");
        if (len == 0) return dst;
        var edit = new ImageEdit(dst);   // the one copy-on-write edit
        StoreSlice(edit.Chars.Slice(start, len), slice ?? "", pad, repeat);
        return edit.ToImage();
    }

    /// <summary><see cref="SpliceInto"/> of the leading positions of a text examined where it stands.</summary>
    /// <param name="dst">The characters of the receiving item; null counts as empty.</param>
    /// <param name="leftmost">The 1-based position of the first character.</param>
    /// <param name="length">The number of characters, or <see cref="OmittedRefModLength"/> for all to the end.</param>
    /// <param name="slice">The characters to store.</param>
    /// <param name="pad">The character that fills the rest of the slice.</param>
    /// <param name="allowZeroLength">Whether a length of zero is admitted.</param>
    /// <param name="repeat">Whether <paramref name="slice"/> is a figurative constant, which is repeated to the length of
    /// the slice.</param>
    [GeneratedCodeCallable]
    public static string SpliceIntoText(string? dst, Occurrence leftmost, Occurrence length, ExaminedText slice, char pad = ' ', bool allowZeroLength = false, bool repeat = false) =>
        SpliceInto(dst, leftmost, length, Leading(slice, leftmost, length, dst?.Length ?? 0), pad, allowZeroLength, repeat);

    /// <summary><paramref name="image"/> with <paramref name="characters"/> in the positions from zero-based <paramref name="at"/> on. The content of a dynamic-length item
    /// grows to the last of them, with spaces between its end and the first (ISO §2023:8.5.1.10.4); any other image has them all.</summary>
    internal static string Spliced(string image, int at, ReadOnlySpan<char> characters) =>
        string.Concat(at > image.Length ? image.PadRight(at) : image.AsSpan(0, at), characters, image.AsSpan(Math.Min(image.Length, at + characters.Length)));

    /// <summary>The one range rule of a slice, sending and receiving: the 0-based start and the number of the positions that <paramref name="leftmost"/> and
    /// <paramref name="length"/> select in an item of <paramref name="size"/> positions. It raises EC-BOUND-REF-MOD when the slice is outside the item, which
    /// <paramref name="what"/> names in the message.</summary>
    internal static (int Start, int Length) SliceOf(Occurrence leftmost, Occurrence length, int size, bool allowZeroLength, string what)
    {
        bool omitted = length.Value == OmittedRefModLength;
        // §2023:8.4.3.3.4 GR5c: leftmost shall be 1..size, and a specified length positive nonzero with leftmost+length-1 <= size; a
        // zero length is allowed only under REF-MOD-ZERO-LENGTH (§2023:7.3.23), a negative one never. The OMITTED form (to the end)
        // range-checks only the leftmost.
        if (RefModOutOfRange(leftmost, length, size, omitted, allowZeroLength))
            RefModViolation(leftmost, length, omitted, size, what);
        int start = (int)(leftmost.Value - 1);
        return (start, omitted ? size - start : (int)length.Value);   // in range (RefModViolation never returns): 0 <= length <= size - start
    }

    /// <summary>The characters a store leaves in the positions <paramref name="positions"/> of a slice: <paramref name="slice"/> from the left, then <paramref name="pad"/>, or,
    /// when it is a figurative seed (<paramref name="repeat"/>), repeated over every position.</summary>
    internal static void StoreSlice(Span<char> positions, ReadOnlySpan<char> slice, char pad, bool repeat)
    {
        int copied = Math.Min(positions.Length, slice.Length);
        slice[..copied].CopyTo(positions);
        if (repeat && slice.Length > 0)
            for (int i = copied; i < positions.Length; i++) positions[i] = slice[i % slice.Length];
        else positions[copied..].Fill(pad);
    }

    /// <summary>A window the compiler chose, not a reference modification the program wrote. <see cref="RefMod"/> and <see cref="SpliceInto"/> are ISO §2023:8.4.3.3's reference modification: a range
    /// violation there is EC-BOUND-REF-MOD and, with checking off, the end of the run unit. The runtime also slices
    /// character images at positions the compiler computes (a REDEFINES view over its class backing, an
    /// occurs-depending group's current extent, the prefix an INVOKE/CALL boundary splices back, the current record
    /// of a READ … INTO) and there a position past the end of the image is not a program error but the image being
    /// shorter than the extent asked for (a record area holds only what was read into it). This reads
    /// <paramref name="length"/> characters from 1-based <paramref name="leftmost"/>
    /// (<see cref="OmittedRefModLength"/> = to the end): it clamps to the image and space-extends the result to the
    /// requested length, raises nothing, and is never the lowering of source text. Two names for two jobs: a
    /// reference modification that cannot silently pad, and an image window that must.
    /// <para>A position below 1 is an occurrence out of range (<see cref="CobolTable.WindowPosition"/>), and a null image is the area of
    /// an item inside one: neither is storage, and the window is the empty value.</para></summary>
    /// <param name="s">The characters of the storage, or null for none.</param>
    /// <param name="leftmost">The 1-based position of the first character; below 1 is no storage.</param>
    /// <param name="length">The number of characters.</param>
    [GeneratedCodeCallable]
    public static string Window(string? s, int leftmost, int length) => s is null ? "" : Window(s.AsSpan(), leftmost, length);

    /// <summary>The window rule of <see cref="Window(string?, int, int)"/> over the characters <paramref name="image"/>, whatever holds them: a string, or the area of a
    /// <see cref="StorageCell"/>. It copies the window's characters and reads no other.</summary>
    internal static string Window(ReadOnlySpan<char> image, int leftmost, int length)
    {
        if (leftmost < 1) return "";
        int start = leftmost - 1;
        int avail = Math.Max(0, image.Length - start);
        int len = length == OmittedRefModLength || length < 0 ? avail : length;
        if (len <= 0) return "";
        string slice = start < image.Length ? new string(image.Slice(start, Math.Min(len, avail))) : "";
        return slice.Length < len ? slice.PadRight(len) : slice;
    }

    /// <summary>The receiving twin of <see cref="Window(string?, int, int)"/>: <paramref name="dst"/> with the window's positions
    /// replaced by <paramref name="slice"/> (left-justified, <paramref name="pad"/>-filled, truncated to the window),
    /// its overall length preserved; a window beyond the image, or one of no storage (<see cref="Window(string?, int, int)"/>), changes nothing. Raises nothing: see
    /// <see cref="Window(string?, int, int)"/> for why this is not <see cref="SpliceInto"/>.</summary>
    /// <param name="dst">The characters of the receiving storage; null counts as empty.</param>
    /// <param name="leftmost">The 1-based position of the first character; below 1 is no storage.</param>
    /// <param name="length">The number of characters.</param>
    /// <param name="slice">The characters to store; null counts as empty.</param>
    /// <param name="pad">The character that fills the rest of the window.</param>
    [GeneratedCodeCallable]
    public static string WindowInto(string? dst, int leftmost, int length, string? slice, char pad = ' ')
    {
        dst ??= "";
        if (WindowExtent(dst.Length, leftmost, length) == 0) return dst;
        var edit = new ImageEdit(dst);   // the one copy-on-write edit
        StoreWindow(edit.Chars, leftmost, length, slice, pad);
        return edit.ToImage();
    }

    /// <summary>The store rule of <see cref="WindowInto"/>, made in place in the characters <paramref name="image"/>: the window's positions take <paramref name="slice"/>,
    /// and no other position is read or written.</summary>
    internal static void StoreWindow(Span<char> image, int leftmost, int length, ReadOnlySpan<char> slice, char pad)
    {
        int len = WindowExtent(image.Length, leftmost, length);
        if (len == 0) return;
        var window = image.Slice(leftmost - 1, len);
        int copied = Math.Min(len, slice.Length);
        slice[..copied].CopyTo(window);
        window[copied..].Fill(pad);
    }

    /// <summary>The positions of an image of <paramref name="size"/> characters that a store through a window reaches: none for a window beyond the image, or one of no
    /// storage (<see cref="Window(string?, int, int)"/>).</summary>
    private static int WindowExtent(int size, int leftmost, int length)
    {
        int avail = leftmost < 1 ? 0 : Math.Max(0, size - (leftmost - 1));
        return length == OmittedRefModLength || length < 0 ? avail : Math.Min(length, avail);
    }

    /// <summary>
    /// Compare two character values under COBOL rules (ISO §2023:8.8.4.2): the shorter operand is treated as if
    /// extended on the right with <paramref name="pad"/>, space for alphanumeric (§2023:8.8.4.2.7) and national
    /// (§2023:8.8.4.2.9/.10, ordinal = the D-N3 default national collating sequence), boolean zero '0' for boolean
    /// operands (§2023:8.8.4.2.8, value comparison, usage-independent under D-B1). Returns &lt;0, 0, or &gt;0 (ordinal).
    /// </summary>
    /// <param name="left">The characters of the first operand; null counts as empty.</param>
    /// <param name="right">The characters of the second operand; null counts as empty.</param>
    /// <param name="pad">The character that fills the shorter operand: a space, or '0' for boolean operands.</param>
    [GeneratedCodeCallable]
    public static int Compare(string? left, string? right, char pad = ' ') =>
        Compare(new SizedOperand(left), new SizedOperand(right), pad);

    /// <summary><see cref="Compare(string?, string?, char)"/> of operands examined where they stand: the first unequal characters end it.</summary>
    /// <param name="left">The characters of the first operand.</param>
    /// <param name="right">The characters of the second operand.</param>
    /// <param name="pad">The character that fills the shorter operand: a space, or '0' for boolean operands.</param>
    [GeneratedCodeCallable]
    public static int CompareText(ExaminedText left, ExaminedText right, char pad) => Compare(new SizedOperand(left), new SizedOperand(right), pad);

    /// <summary>
    /// Compare two character values under a NON-native collating sequence, the one <see cref="CobolCollation"/>
    /// carrier: an <c>ALPHABET</c> literal-phrase table (alphanumeric or national) or a LOCALE-based
    /// sequence, each applying its own operand rule (the table arms space-extend, the locale arm truncates trailing
    /// spaces, §2023:8.8.4.2.7/.9/.11). The compiler emits <c>__COLLATE</c> / <c>__COLLATE_NAT</c> here; the native
    /// sequence is the two-argument overload above. Returns &lt;0, 0, or &gt;0.
    /// </summary>
    /// <param name="left">The characters of the first operand; null counts as empty.</param>
    /// <param name="right">The characters of the second operand; null counts as empty.</param>
    /// <param name="collation">The collating sequence that orders the characters.</param>
    [GeneratedCodeCallable]
    public static int Compare(string? left, string? right, CobolCollation collation) => collation.Compare(left, right);

    /// <summary><see cref="Compare(string?, string?, CobolCollation)"/> of operands examined where they stand.</summary>
    /// <param name="left">The characters of the first operand.</param>
    /// <param name="right">The characters of the second operand.</param>
    /// <param name="collation">The collating sequence that orders the characters.</param>
    [GeneratedCodeCallable]
    public static int CompareText(ExaminedText left, ExaminedText right, CobolCollation collation) => collation.UsesStandardComparison
        ? Compare(new SizedOperand(left), new SizedOperand(right), ' ', collation) : collation.Compare(left.ToString(), right.ToString());

    /// <summary>
    /// A relation condition in which exactly one operand is a figurative constant or <c>ALL literal-1</c>.
    /// ISO §2023:8.3.3.6.4 GR2 with its NOTE 1 ("A figurative constant is associated with a data
    /// item or literal when, for example, the figurative constant is moved to it, COMPARED WITH IT, or paired
    /// with it in a binary operation") sizes the figurative to "the number of character positions in the
    /// ASSOCIATED data item", and §2023:8.8.4.2.7 then compares the two.
    /// <para>The associated operand's character-position count is its own run-time length, which is why this
    /// sizing is a runtime one. §2023:8.4.3.3.4 GR5 makes a reference-modified operand "a unique data item" whose
    /// positions are the ref-mod's, not the base item's, and with a computed leftmost-position/length that
    /// count does not exist at compile time at all. A width tabulated per operand
    /// kind would silently answer every <c>X(1:1) = LOW-VALUE</c> over a wider X with false (the pad in
    /// §2023:8.8.4.2.7 GR2 is a space, so only space-valued tests would come out right).</para>
    /// <para><paramref name="figIsLeft"/> says which side carries the figurative seed (one fill character, or
    /// literal-1); the other side is the associated operand, rendered once by the caller. Both figurative and
    /// both non-figurative relations use plain <see cref="Compare(string?,string?,char)"/> instead, with two
    /// figuratives there is no associated data item and §2023:8.3.3.6.4 GR3 b/c gives each its own length.</para>
    /// <para>The native arm materializes nothing: it walks the sized figurative through
    /// <see cref="SizedOperand"/>, whose character at i is <see cref="FigToWidth"/>'s, so <c>IF X = SPACES</c> allocates
    /// no string per evaluation and cannot answer differently from the materialized form
    /// (<c>FigurativeReaderDriftTests</c> compares the two).</para>
    /// </summary>
    /// <param name="left">The characters of the first operand; null counts as empty.</param>
    /// <param name="right">The characters of the second operand; null counts as empty.</param>
    /// <param name="figIsLeft">Whether the first operand is the figurative constant, and not the second.</param>
    /// <param name="pad">The character that fills the shorter operand: a space, or '0' for boolean operands.</param>
    [GeneratedCodeCallable]
    public static int CompareFig(string? left, string? right, bool figIsLeft, char pad = ' ') =>
        CompareFigText(left, right, figIsLeft, pad);

    /// <summary><see cref="CompareFig(string?, string?, bool, char)"/> of operands examined where they stand.</summary>
    /// <param name="left">The characters of the first operand.</param>
    /// <param name="right">The characters of the second operand.</param>
    /// <param name="figIsLeft">Whether the first operand is the figurative constant, and not the second.</param>
    /// <param name="pad">The character that fills the shorter operand: a space, or '0' for boolean operands.</param>
    [GeneratedCodeCallable]
    public static int CompareFigText(ExaminedText left, ExaminedText right, bool figIsLeft, char pad) =>
        Compare(new SizedOperand(left, figIsLeft, right.Length), new SizedOperand(right, !figIsLeft, left.Length), pad);

    /// <inheritdoc cref="CompareFig(string?,string?,bool,char)"/>
    /// <remarks>The non-native collating-sequence overload (an <c>ALPHABET</c> literal phrase or a LOCALE-based
    /// sequence, the one <see cref="CobolCollation"/> carrier): GR2 materializes the figurative first, exactly
    /// as the native overload does, and the sequence's own operand rule then applies to the sized pair.</remarks>
    [GeneratedCodeCallable]
    public static int CompareFig(string? left, string? right, bool figIsLeft, CobolCollation collation) =>
        CompareFigText(left, right, figIsLeft, collation);

    /// <summary><see cref="CompareFig(string?, string?, bool, CobolCollation)"/> of operands examined where they stand.</summary>
    /// <param name="left">The characters of the first operand.</param>
    /// <param name="right">The characters of the second operand.</param>
    /// <param name="figIsLeft">Whether the first operand is the figurative constant, and not the second.</param>
    /// <param name="collation">The collating sequence that orders the characters.</param>
    [GeneratedCodeCallable]
    public static int CompareFigText(ExaminedText left, ExaminedText right, bool figIsLeft, CobolCollation collation) => collation.UsesStandardComparison
        ? Compare(new SizedOperand(left, figIsLeft, right.Length), new SizedOperand(right, !figIsLeft, left.Length), ' ', collation)
        : collation.Compare(SizedFig(left, figIsLeft, right.Length), SizedFig(right, !figIsLeft, left.Length));

    /// <summary>The one detail text for the §2023:14.7.8 GR2 raise, both THROUGH carriers (native here,
    /// non-native on <see cref="CobolCollation"/>) describe the same condition, so they do not describe it
    /// twice.</summary>
    internal const string InvertedRange =
        "the THROUGH range's starting value collates after its ending value — the range is empty (ISO §2023:14.7.8 GR2)";

    /// <summary>Membership of <paramref name="read"/> in the alphanumeric/national THROUGH range
    /// [<paramref name="lo"/>, <paramref name="hi"/>] under the effective collating sequence (ISO §2023:14.7.8; a level-88
    /// VALUE THRU or an EVALUATE WHEN range). When <paramref name="lo"/> collates after <paramref name="hi"/> (rule 2)
    /// the nonfatal EC-RANGE-INVALID is set and the range is treated as empty (returns false); otherwise the inclusive
    /// bound test. The "empty range" behaviour was already emergent from the inclusive test: this adds only the EC.</summary>
    /// <param name="read">The characters to test.</param>
    /// <param name="lo">The first value of the range.</param>
    /// <param name="hi">The last value of the range.</param>
    /// <param name="pad">The character that fills the shorter operand: a space, or '0' for boolean operands.</param>
    [GeneratedCodeCallable]
    public static bool ThruMember(string? read, string? lo, string? hi, char pad = ' ') =>
        ThruMember(new SizedOperand(read), new SizedOperand(lo), new SizedOperand(hi), pad);

    /// <summary><see cref="ThruMember(string?, string?, string?, char)"/> of operands examined where they stand.</summary>
    /// <param name="read">The characters to test.</param>
    /// <param name="lo">The first value of the range.</param>
    /// <param name="hi">The last value of the range.</param>
    /// <param name="pad">The character that fills the shorter operand: a space, or '0' for boolean operands.</param>
    [GeneratedCodeCallable]
    public static bool ThruMemberText(ExaminedText read, ExaminedText lo, ExaminedText hi, char pad) =>
        ThruMember(new SizedOperand(read), new SizedOperand(lo), new SizedOperand(hi), pad);

    /// <inheritdoc cref="ThruMember(string?,string?,string?,char)"/>
    [GeneratedCodeCallable]
    public static bool ThruMember(string? read, string? lo, string? hi, CobolCollation collation) =>
        collation.ThruMember(read, lo, hi);

    /// <summary><see cref="ThruMember(string?, string?, string?, CobolCollation)"/> of operands examined where they stand.</summary>
    /// <param name="read">The characters to test.</param>
    /// <param name="lo">The first value of the range.</param>
    /// <param name="hi">The last value of the range.</param>
    /// <param name="collation">The collating sequence that orders the characters.</param>
    [GeneratedCodeCallable]
    public static bool ThruMemberText(ExaminedText read, ExaminedText lo, ExaminedText hi, CobolCollation collation) =>
        ThruMemberFigText(read, lo, hi, loFig: false, hiFig: false, collation);

    /// <summary>The THROUGH membership of a range one or both of whose ends is a figurative seed: the GR2-aware
    /// twin of <see cref="ThruMember(string?,string?,string?,char)"/>, standing to it exactly as
    /// <see cref="CompareFig(string?,string?,bool,char)"/> stands to <see cref="Compare(string?,string?,char)"/>.
    /// <para>ISO §2023:8.3.3.6.4 GR2 sizes a figurative to "the associated data item", and in a range test that item is
    /// the one being tested for membership (<paramref name="read"/>) for both ends, because both ends are
    /// compared against it (§2023:14.9.13.4 GR4a.5): "selection-subject &gt;= left-part AND selection-subject &lt;=
    /// right-part"). The sizing runs BEFORE the §2023:14.7.8 GR2 inversion test, so <c>LOW-VALUE THRU HIGH-VALUE</c>
    /// is weighed at the tested item's own width rather than one character against one character.</para>
    /// <para>it lives here, not in the emitter. The generated form would otherwise have to
    /// spell <c>FigToWidth(seed, (read).Length)</c> and evaluate <paramref name="read"/> a second time, and GR2's
    /// sizing rule would have a second author. A range carrier that took a figurative end unsized (as EC checking or
    /// an <c>IN alphabet-name</c> phrase routes it) would answer
    /// the opposite of the identical test written as a relation pair: for PIC X(2) LOW-VALUES against
    /// <c>LOW-VALUE THRU "AA"</c>, the relation says inside and the unsized carrier says outside.</para>
    /// <para>A separate name, not an overload of <see cref="ThruMember(string?,string?,string?,char)"/>, for the
    /// reason <see cref="CompareFig(string?,string?,bool,char)"/> is a separate name beside
    /// <see cref="Compare(string?,string?,char)"/>: the collating surface's overload set is collapsed to exactly
    /// two entries per comparison name, a <c>char</c> pad (native) or the one <see cref="CobolCollation"/>, and
    /// <c>CobolCollationTests.Drift_TheCarrierIsTheOnlyCollatingParameterType</c> measures that. A figurative-aware
    /// twin is a different question, so it takes a different name and keeps its own two channels.</para></summary>
    /// <param name="read">The characters to test.</param>
    /// <param name="lo">The first value of the range.</param>
    /// <param name="hi">The last value of the range.</param>
    /// <param name="loFig">Whether <paramref name="lo"/> is a figurative seed (one fill character, or literal-1 of
    /// an <c>ALL literal-1</c>) rather than a value of its own.</param>
    /// <param name="hiFig">The same question for <paramref name="hi"/>.</param>
    /// <param name="pad">The character that fills the shorter operand: a space, or '0' for boolean operands.</param>
    [GeneratedCodeCallable]
    public static bool ThruMemberFig(string? read, string? lo, string? hi, bool loFig, bool hiFig, char pad = ' ') =>
        ThruMemberFigText(read, lo, hi, loFig, hiFig, pad);

    /// <summary><see cref="ThruMemberFig(string?, string?, string?, bool, bool, char)"/> of operands examined where they stand.</summary>
    /// <param name="read">The characters to test.</param>
    /// <param name="lo">The first value of the range.</param>
    /// <param name="hi">The last value of the range.</param>
    /// <param name="loFig">Whether <paramref name="lo"/> is a figurative seed.</param>
    /// <param name="hiFig">Whether <paramref name="hi"/> is a figurative seed.</param>
    /// <param name="pad">The character that fills the shorter operand: a space, or '0' for boolean operands.</param>
    [GeneratedCodeCallable]
    public static bool ThruMemberFigText(ExaminedText read, ExaminedText lo, ExaminedText hi, bool loFig, bool hiFig, char pad) =>
        ThruMember(new SizedOperand(read), new SizedOperand(lo, loFig, read.Length), new SizedOperand(hi, hiFig, read.Length), pad);

    /// <inheritdoc cref="ThruMemberFig(string?,string?,string?,bool,bool,char)"/>
    /// <remarks>The non-native collating-sequence overload (an <c>ALPHABET</c> literal phrase or a LOCALE-based
    /// sequence): GR2 materializes the figurative first, exactly as <see cref="CompareFig(string?,string?,bool,CobolCollation)"/>
    /// does, and §2023:14.7.8 GR2's sequence then orders the sized operands.</remarks>
    [GeneratedCodeCallable]
    public static bool ThruMemberFig(string? read, string? lo, string? hi, bool loFig, bool hiFig,
        CobolCollation collation) =>
        ThruMemberFigText(read, lo, hi, loFig, hiFig, collation);

    /// <summary><see cref="ThruMemberFig(string?, string?, string?, bool, bool, CobolCollation)"/> of operands examined where they stand.</summary>
    /// <param name="read">The characters to test.</param>
    /// <param name="lo">The first value of the range.</param>
    /// <param name="hi">The last value of the range.</param>
    /// <param name="loFig">Whether <paramref name="lo"/> is a figurative seed.</param>
    /// <param name="hiFig">Whether <paramref name="hi"/> is a figurative seed.</param>
    /// <param name="collation">The collating sequence that orders the characters.</param>
    [GeneratedCodeCallable]
    public static bool ThruMemberFigText(ExaminedText read, ExaminedText lo, ExaminedText hi, bool loFig, bool hiFig, CobolCollation collation) => collation.UsesStandardComparison
        ? ThruMember(new SizedOperand(read), new SizedOperand(lo, loFig, read.Length), new SizedOperand(hi, hiFig, read.Length), ' ', collation)
        : collation.ThruMember(read.ToString(), SizedFig(lo, loFig, read.Length), SizedFig(hi, hiFig, read.Length));

    /// <summary>ISO §2023:8.3.3.6.4 GR2's materialization, applied only where the operand is a figurative seed: a comparison that is not made position by position weighs the sized
    /// string.</summary>
    private static string SizedFig(ExaminedText operand, bool isFig, int width) => isFig ? FigToWidth(operand.ToString(), width) : operand.ToString();

    /// <summary>The one THROUGH test (§2023:14.7.8 GR2, then the inclusive bound test) over three <see cref="SizedOperand"/> views: the plain and the figurative-aware carriers both
    /// walk it.</summary>
    private static bool ThruMember(SizedOperand read, SizedOperand lo, SizedOperand hi, char pad, CobolCollation? collation = null)
    {
        if (Compare(lo, hi, pad, collation) > 0) { RunUnit.Current.Exceptions.RaiseIfEnabled(CheckedCondition.RangeInvalid, InvertedRange); return false; }
        return Compare(read, lo, pad, collation) >= 0 && Compare(read, hi, pad, collation) <= 0;
    }

    /// <summary>The one position-by-position comparison (§2023:8.8.4.2.7 GR1) over two <see cref="SizedOperand"/> views: the shorter extended on the right with <paramref name="pad"/>,
    /// the characters ordered as they are, or by their position in <paramref name="collation"/>, whose comparison is a standard one.</summary>
    private static int Compare(SizedOperand left, SizedOperand right, char pad, CobolCollation? collation = null)
    {
        int n = Math.Max(left.Length, right.Length);
        for (int i = 0; i < n; i++)
        {
            Run a = left.At(i, pad, n), b = right.At(i, pad, n);
            int run = Math.Min(a.Length, b.Length), same = a.SameAs(b, run);
            i += same;
            if (same == run) { i--; continue; }
            char x = a[same], y = b[same];
            if (collation is null) return x < y ? -1 : 1;
            int first = collation.Weight(x), second = collation.Weight(y);
            if (first != second) return first < second ? -1 : 1;
        }
        return 0;
    }

    /// <summary>The non-materializing reader of §2023:8.3.3.6.4 GR2: an operand of a native comparison,
    /// either a value as it is or a figurative seed sized against its associated operand without building the sized
    /// string. The sized figurative has <c>max(width, 1)</c> positions and its character at i is <c>seed[i % seed.Length]</c>
    /// (a space for an empty seed): exactly the characters <see cref="FigToWidth"/> returns, which stays the one
    /// materializing form (the compile-time fold and the collating-sequence arms read it).</summary>
    private ref struct SizedOperand
    {
        private readonly bool _fig;
        private TextCursor _text;

        /// <summary>The characters of <paramref name="text"/> as they are (a null reads as empty).</summary>
        public SizedOperand(string? text)
        {
            _text = new TextCursor(text.AsSpan());
            Length = _text.Length;
        }

        /// <summary><paramref name="text"/> as it is, or (when <paramref name="isFig"/>) the figurative seed it holds sized to the <paramref name="width"/> character positions of its
        /// associated operand: GR2's "equal either to 1 or to … whichever is greater".</summary>
        public SizedOperand(in ExaminedText text, bool isFig = false, int width = 0)
        {
            _text = new TextCursor(text);
            _fig = isFig;
            Length = isFig ? Math.Max(width, 1) : text.Length;
        }

        /// <summary>The operand's character positions.</summary>
        public int Length { get; }

        /// <summary>The characters from <paramref name="i"/> on that stand together, in a comparison of <paramref name="n"/> positions: characters of the operand, or one character
        /// that fills the rest, the only one of the figurative seed or, behind the operand's end, <paramref name="pad"/>.</summary>
        public Run At(int i, char pad, int n) =>
            i >= Length ? new Run(pad, n - i)
            : !_fig ? new Run(_text.Rest(i))
            : _text.Length <= 1 ? new Run(_text.Length == 0 ? ' ' : _text[0], Length - i)
            : new Run(Sized(_text.Rest(i % _text.Length), Length - i));

        private static ReadOnlySpan<char> Sized(ReadOnlySpan<char> seed, int positions) => seed.Length > positions ? seed[..positions] : seed;
    }

    /// <summary>Characters compared together: some that stand side by side, or one character repeated.</summary>
    private readonly ref struct Run
    {
        private readonly ReadOnlySpan<char> _characters;
        private readonly char _repeated;

        public Run(ReadOnlySpan<char> characters)
        {
            _characters = characters;
            Length = characters.Length;
        }

        public Run(char repeated, int length)
        {
            _repeated = repeated;
            Length = length;
        }

        public int Length { get; }

        public char this[int i] => _characters.IsEmpty ? _repeated : _characters[i];

        /// <summary>How many of the first <paramref name="count"/> characters, which both have, are those of <paramref name="other"/>, up to the first that is not.</summary>
        public int SameAs(Run other, int count)
        {
            if (_characters.IsEmpty) return other._characters.IsEmpty ? _repeated == other._repeated ? count : 0 : other.SameAs(this, count);
            var characters = _characters[..count];
            if (!other._characters.IsEmpty) return characters.CommonPrefixLength(other._characters);
            int differs = characters.IndexOfAnyExcept(other._repeated);
            return differs < 0 ? count : differs;
        }
    }
}
