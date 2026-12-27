// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary>The exact "is this operand the file's record area?" question, which a syntax rule that refuses a statement asks.
/// Whether two operands may share storage is the conservative question of <see cref="StorageOverlap"/>.</summary>
internal static class StorageSharing
{
    /// <summary>Does <paramref name="operand"/> name the
    /// record area of <paramref name="file"/>, "the same storage area" that §1985:IX.4.5.3 SR1 and §2002:14.8.29.2 SR2
    /// forbid a READ INTO identifier-1 (and RETURN INTO, WRITE FROM, REWRITE FROM, RELEASE FROM: <c>RecordAreaRule</c>)?
    /// It is exact where <see cref="StorageOverlap.MayShareStorage(Place, Place)"/> is conservative, because the rule refuses the statement: a false positive
    /// rejects legal source, so a storage the compiler cannot place as the whole area is not "the same".
    /// <para>The area is the storage of every record of the file and of each file that shares it
    /// (<see cref="FileModel.StorageSharingFiles"/>: a record-area SAME clause, §2023:12.4.6.4.4 GR2, and a SAME AREA clause,
    /// §1985:VII.2.13.4 GR1 "The area being shared includes all storage areas assigned to the files"). The rule forbids the
    /// storage, whatever reference names it, so the operand names the area when the storage it denotes is the whole of one of
    /// those records: (1) the record description entry itself, or a subordinate of it that begins the area (offset 0) and is
    /// as long as the record (asked of the declaration, so it holds for every usage); (2) any other reference whose storage is
    /// statically that whole record (<see cref="StorageExtent.OfReference"/>), a literal reference modification
    /// (<c>R1 (1:10)</c>; <c>R1 (1:)</c>, which is R1 itself whatever its length), an element of a table of one occurrence (<c>R1-E (1)</c>), a level-66 THROUGH alias
    /// of the whole record. A reference whose extent is a run-time quantity (a variable reference modifier) is outside the
    /// syntax rule, and an item shorter than the record is not the area.</para></summary>
    public static bool IsRecordAreaOf(FileModel file, Place operand)
    {
        // R (1:) is the whole of R at whatever length R has: "If length is not specified, the unique data item extends from and
        // includes the position identified by leftmost-position up to and including the rightmost position of the data item
        // referenced by identifier-1" (§2023:8.4.3.3.4 GR5c), so it names R's storage even where R's length varies.
        while (operand is RefModPlace { Length: null, Start.Int32Literal: 1 } whole) operand = whole.Inner;
        var records = file.StorageSharingFiles.SelectMany(f => f.Records).ToList();
        if (operand.DenotedItem is { IsCompilerTemp: false, Renames: null } item)
        {
            var root = item.Root;
            if (records.Contains(root)
                && (ReferenceEquals(item, root)
                    || RecordLayout.OffsetOf(item) == 0 && RecordLayout.PhysicalWidth(item) == RecordLayout.PhysicalWidth(root)))
                return true;
        }
        return StorageExtent.OfReference(operand) is { } named
            && records.Any(record => StorageExtent.OfItem(record) is { } whole
                && ReferenceEquals(whole.Area, named.Area) && whole.Start == named.Start && whole.Length == named.Length);
    }
}
