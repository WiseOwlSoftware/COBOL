// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Runtime.IO;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>
/// ⛔ THE ONE DEFINITION OF WHAT A SOURCE ELEMENT SAYS OF AN EXTERNAL RECORD, as the run unit compares it: the
/// run time's own <see cref="ExternalRecordDescriptor"/>, composed here and nowhere else, whose one agreement rule
/// (<see cref="ExternalRecordDescriptor.Disagreement"/>) both checks ask. Two checks read it:
/// the compile-time agreement of the descriptions in one compilation group (<see cref="ExternalRecordDescriptionRules"/>,
/// COBOL7735) and the run-time registration each describer makes at its activation entry
/// (<see cref="DescribedBy"/>, rendered by <c>OoEmitter.ExternalDescribes</c> and compared by
/// <c>ExternalTable.Describe</c>, EC-EXTERNAL-FORMAT-CONFLICT), so "the same description" means one thing at compile time and at
/// run time.
/// <para>The facts are the rule's: the records "must define the same number of standard data format characters"
/// (§1985:X.4.5.4 GR2), "the VALUE clause specification, if any, for each record name of the associated record description
/// entries shall be identical; and the records shall define the same number of bytes" (§2002:13.16.20.3 GR4,
/// §2014:13.18.22.3 GR4, §2023:13.18.22.4 GR6), and for a strongly typed record "the same corresponding external strong type
/// declarations and the same presence or absence of the CONSTANT RECORD clause" (§2023:14.8.4.3). The record-name half of
/// each rule is the key the descriptions are grouped by, the externalized name (§2023:13.18.22.4 GR5).</para>
/// <para>⛔ AN EXTERNAL FILE'S RECORDS ARE EXTERNAL RECORDS EACH OF ITS OWN NAME. "The data contained in all record description
/// entries subordinate to that file description entry is external" (GR4b), and the name externalized for a record is "the
/// data-name format of the entry-name clause" (GR5), so an entry R1 of 10 bytes and an entry R2 of 100 are two external data
/// records in one storage area, each compared with the other elements' record of its name and never with the area: an element
/// that describes R1 alone agrees with one that describes both. A record with no data-name has no externalized name and is
/// compared with nothing. The size of the area is the FILE description entry's rule, "All file description entries shall have
/// the same smallest and largest record size" (§2023:13.4.5.4 GR2d, <see cref="ExternalFileConnectorRules"/>).</para>
/// <para>A complete
/// REDEFINES of the record contributes nothing: each text exempts it ("this complete redefinition need not occur
/// identically"), so the description is built from the base record only.</para>
/// </summary>
internal static class ExternalRecordDescription
{
    /// <summary>One external data record as a source element describes it: the <paramref name="Name"/> it is compared under, how a diagnostic
    /// names it, its entry, and what the element says of it.</summary>
    internal readonly record struct Description(string Name, string Spelling, DataItem Record, ExternalRecordDescriptor Descriptor);

    /// <summary>Every external data record <paramref name="data"/>'s source element describes: each record whose own description is external, and
    /// each named record of each external file (§2023:13.18.22.4 GR4b, GR5).</summary>
    public static IEnumerable<Description> DescribedBy(DataBindResult data)
    {
        var edition = EditionInfo.Of(data.DialectLevel);
        foreach (var backing in data.Linkage.ExternalBackings)
            if (!backing.ExternalName.StartsWith(FileRegistryKey.ExternalRecordAreaPrefix, StringComparison.Ordinal))
                yield return new(backing.ExternalName, $"external record '{backing.Record.DisplayName}'", backing.Record, Of(backing.Record, backing.Width, edition));
        foreach (var file in data.Files.Declared)
            if (file is { IsExternal: true, ExternalName: { } name })
                foreach (var record in file.WrittenRecords)
                    if (record.CobolName is { } recordName)
                        yield return new(FileRecordName(name, recordName), $"record '{record.DisplayName}' of external file '{name}'",
                            record, Of(record, RecordLayout.MaxRecordSize(record), edition));
    }

    /// <summary>The name an EXTERNAL file's record <paramref name="record"/> is compared under: its externalized name is its own data-name
    /// (§2023:13.18.22.4 GR5, "the data-name format of the entry-name clause"), which names it among the records of the one external file
    /// <paramref name="file"/>.</summary>
    private static string FileRecordName(string file, string record) => $"{FileRegistryKey.ExternalRecordAreaPrefix}{file}::{record}";

    /// <summary>The description a source element gives of its external record <paramref name="record"/>: its size of <paramref name="byteCount"/>
    /// bytes (null for a variable-length record, <see cref="DefinesItsSize"/>), the record name's OWN VALUE clause specification as a canonical key
    /// (<see cref="ValueSpecificationKey"/>), the identity of the strong type declaration its TYPE clause references, and the CONSTANT RECORD
    /// presence. Two elements have "the same corresponding external strong type declarations" (§2023:14.8.4.3) when the
    /// declarations are equivalent, "for strongly typed external items, the rules in 8.5.3, Types also apply" (§2023:13.18.22.4 GR6):
    /// the type-name, the STRONG and EXTERNAL presence and each elementary item's position, length and clauses
    /// (<see cref="StrongTypeModel.TypeIdentityKey(DataItem, EditionInfo)"/>).</summary>
    private static ExternalRecordDescriptor Of(DataItem record, int byteCount, EditionInfo edition) => new(
        ByteCount: DefinesItsSize(record) ? byteCount : null,
        ValueImage: record.RawValue is { } rv ? ValueSpecificationKey(rv) : null,
        StrongTypeKey: record.StrongType ? StrongTypeModel.TypeIdentityKey(record, edition) : null,
        ConstantRecord: record.IsConstantRecord);

    /// <summary>Whether the record's description defines its size. A variable-length record, one holding a dynamic-length item or
    /// a dynamic-capacity table (<see cref="RecordLayout.IsVariableLengthRecord"/>, §2014:8.5.1.9), has its number of bytes set at
    /// run time, so its <see cref="ExternalRecordDescriptor.ByteCount"/> is not a size its description defines, and a description of
    /// its table that does not agree with the table's internal format is the run time's EC-DATA-INCOMPATIBLE (§2014:14.6.12.2,
    /// its rule 6).</summary>
    public static bool DefinesItsSize(DataItem record) => !RecordLayout.IsVariableLengthRecord(record);

    /// <summary>⛔ THE VALUE-IDENTITY KEY OF A RECORD NAME'S VALUE CLAUSE. §2023:13.18.22.4 GR6 compares the
    /// specification, and a literal's CHARACTERS are its content: "ABCD" and "abcd" are two different VALUE clauses. Only the
    /// WORDS of the clause are case-insensitive — a figurative constant's keyword (SPACE / space, ALL, the N / B / X literal
    /// prefix) and a hexadecimal literal's digits (X"4a" is X"4A") — so those are folded and a quoted literal's text is kept
    /// exactly.</summary>
    internal static string ValueSpecificationKey(string raw)
    {
        int q = raw.IndexOfAny(['"', (char)39]);
        if (q < 0) return CobolNames.UpperFold(raw);                 // no literal text at all: keywords and numbers
        string head = CobolNames.UpperFold(raw[..q]);
        string body = raw[q..];
        return head.TrimEnd().EndsWith('X') ? head + body.ToUpperInvariant() : head + body;   // X"…" hex digits: any case
    }
}
