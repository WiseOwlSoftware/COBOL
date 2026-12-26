// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary>The external side of a data item (ISO §2023:13.18.22), as extension members of <see cref="DataItem"/>: whether its record is external, the
/// name the record has outside the program, and the identity every runtime element that describes the storage shares.</summary>
public static class ExternalItem
{
    extension(DataItem item)
    {
        /// <summary>⛔ THE ONE TEST OF THE EXTERNAL ATTRIBUTE: whether the record this item belongs to is an
        /// external data item. ISO §2023:8.6.3: a working-storage record "is given the external attribute by the presence of the
        /// EXTERNAL clause in its data description entry", a record that references an external type is external too
        /// (§2023:13.18.22.4 GR3, <see cref="DataItem.ExternalFromType"/>), and the records of an <c>FD … IS EXTERNAL</c> file are external
        /// though they write no clause (§2023:13.18.22.4 GR4b: "the data contained in all record description entries" is
        /// external). Every item subordinate to an external record attains the attribute too.</summary>
        public bool HasExternalAttribute =>
            item.Root is var root && (root.IsDescribedExternal || root.RecordOfFile is { IsExternal: true });

        /// <summary>The externalized name of this EXTERNAL record, ISO §2023:13.18.22.4 GR5's two sentences: literal-1 verbatim when
        /// the entry's EXTERNAL clause writes <c>AS literal-1</c>, else the record's own data-name (case-folded, a COBOL word). The
        /// one spelling of the rule, read by the cell keying (<c>LinkageBinder</c>) and by
        /// <see cref="extension(DataItem).ExternalItemIdentity(IReadOnlyList{int})"/>, so the record two programs share is the record both ask about.</summary>
        public string ExternalizedRecordName() => ExternalClauseName.Of(item.ExternalizedAs, item.CobolName!);

        /// <summary>The name of the run-unit storage this EXTERNAL record lies in: for a record of an <c>FD … IS EXTERNAL</c> file the
        /// file's record-area cell (<see cref="FileModel.ExternalAreaName"/>), which every describer of the file shares whatever it
        /// names its records (§2023:13.18.22.4 GR4b, and GR5 externalizes the FILE name); otherwise the record's own externalized
        /// name (<see cref="extension(DataItem).ExternalizedRecordName"/>). Read by <see cref="extension(DataItem).ExternalItemIdentity(IReadOnlyList{int})"/>, so an item of
        /// an external file's record is the same corresponding external data item (§2023:14.8.4.2) in every program describing the
        /// file.</summary>
        public string ExternalStorageName() => item.RecordOfFile?.ExternalAreaName(item) ?? item.ExternalizedRecordName();

        /// <summary>The "corresponding external data item" identity of this item (ISO §2023:14.8.4.2: the file status, linage and
        /// relative key data items "shall refer to the same corresponding storage in each runtime element"; §1985:VIII.2.4.4 GR8's
        /// "that same external data item"): the external storage it lies in (<see cref="extension(DataItem).ExternalStorageName"/>), and
        /// the storage it occupies in that record, its character offset (<see cref="RecordLayout.OffsetOf(DataItem, IReadOnlyList{int})"/>,
        /// the offset the RECORD KEY identity <c>FileEntryIdentity.KeyEntry</c> carries) and its width; null when the item is NOT an
        /// external data item (<see cref="extension(DataItem).HasExternalAttribute"/>: an item of an <c>FD … IS EXTERNAL</c> file's record IS one,
        /// §2023:13.18.22.4 GR4b). Two file-referencing items are the SAME corresponding external item iff their identities are equal,
        /// so a same-named item at other character positions of the record is another item (an external record is
        /// storage the run unit's programs share, and two programs that take the relative record number from different characters
        /// must not share a file connector undetected), and a differently named item at the same positions is the same item.
        /// <para>⛔ THE NAMES OF THE GROUPS BETWEEN THE RECORD AND THE ITEM ARE NO PART OF IT. Each program describes
        /// the subordinate entries of an external record its own way, so long as the record-name and the size agree
        /// (§1985:X.4.5.4 GR2; §2023:13.18.22.4 GR1 speaks only of a runtime element "that describes the same record as external"), so a group named GA in one program and GB in
        /// another is no difference in the item: while the whole dotted name path was the identity, <c>EXT-KEYS.GA.REL-KEY</c> and
        /// <c>EXT-KEYS.GB.REL-KEY</c> at the same characters were refused COBOL1575. NO NAME BELOW THE RECORD IS PART OF IT EITHER: the rule speaks of "that same external data item"
        /// (§1985:VIII.2.4.4 GR8) and "References to an external object from different programs using separate descriptions of the
        /// object are always to the same object" (§1985:II.6.2.2.2), so the item is the storage (record, offset, width), and a program that
        /// names the same characters <c>RRN</c>, or reaches them through a REDEFINES of the record, names the same item. The usage and
        /// class are no part of it: the descriptions may differ (§1985:X.4.5.4 GR2), and the width alone says the storage is the same.</para>
        /// Read by the external file connector rules (<c>ExternalFileConnectorRules</c>), the entry identity
        /// (<c>FileEntryIdentity</c>) and the emitted external descriptor (<c>OoEmitter</c>), so the compile-time and
        /// the run-time agreement ask one identity. It is a VALUE whose parts stay apart (<see cref="ExternalDataItemIdentity"/>): an <c>AS literal-1</c> record name may hold any character, so no joined string is one.</summary>
        public ExternalDataItemIdentity? ExternalItemIdentity() => item.ExternalItemIdentity([]);

        /// <summary>⛔ THE EXTERNAL RECORD WHOSE STORAGE THIS ITEM OCCUPIES: this item's own record when that record has the
        /// external attribute (<see cref="extension(DataItem).HasExternalAttribute"/>), else, for a record described by a written REDEFINES of an external
        /// record, the external record at the end of the REDEFINES chain; null when the storage is not external. A program may describe
        /// the complete external record again by a REDEFINES (§1985:X.4.5.4 GR2), and "a data item … is external if the storage associated
        /// with that object is associated with the run unit" (§1985:X.1.3.4), so an item of the redefining record is an external data item
        /// of the storage it shares (§1985:VIII.2.4.4 GR8; §2023:14.8.4.2 "the same corresponding storage"). The redefining record gains no
        /// external attribute of its own (§2023:13.16.3 SR5 refuses the EXTERNAL clause beside REDEFINES), so only the identity asks this.</summary>
        private DataItem? ExternalStorageRecord
        {
            get
            {
                var record = item.Root;
                for (var hops = 0; hops < 64; hops++)
                {
                    if (record.HasExternalAttribute) return record;
                    if (record.RedefinesKind is not RedefinitionKind.Clause || record.RedefinesTarget is not { } target) return null;
                    record = target.Root;
                }
                return null;   // a REDEFINES cycle is refused elsewhere; never loop on one
            }
        }

        /// <summary>The identity of ONE OCCURRENCE of this item, for a COBOL-2002 clause operand written with integer-literal
        /// subscripts (<c>RELATIVE KEY IS RK(2)</c>, §2002:5.1.3): the record and that occurrence's storage (the
        /// offset the subscripts select, so two occurrences of one external table are two items; no occurrence is a part of its own). No subscripts
        /// is the item's own identity (<see cref="extension(DataItem).ExternalItemIdentity()"/>).</summary>
        public ExternalDataItemIdentity? ExternalItemIdentity(IReadOnlyList<int> occurrence)
        {
            var storage = item.ExternalStorageRecord;
            if (storage is null) return null;   // not an external data item
            return new ExternalDataItemIdentity(storage.ExternalStorageName(),
                RecordLayout.OffsetOf(item, occurrence), item.ByteWidth);
        }

        /// <summary>The identity of this item at the occurrence a clause operand names (<see cref="ClauseOccurrence"/>): the literal
        /// occurrence's, as <see cref="extension(DataItem).ExternalItemIdentity(IReadOnlyList{int})"/> gives it; for an occurrence a subscript selects at run
        /// time, the external storage and width with no offset, since the character positions are known only when an input-output statement
        /// evaluates the subscript. Null when the item is not an external data item.</summary>
        public ExternalDataItemIdentity? ExternalItemIdentity(ClauseOccurrence occurrence) =>
            occurrence.Constants is { } constants ? item.ExternalItemIdentity(constants)
            : item.ExternalStorageRecord is { } storage ? new ExternalDataItemIdentity(storage.ExternalStorageName(), null, item.ByteWidth) : null;
    }
}
