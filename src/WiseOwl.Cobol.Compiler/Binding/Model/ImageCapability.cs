// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary>Which character image a data item has, as extension members of <see cref="DataItem"/>: the two-way record image, the one-way transfer
/// image, the image a file record carries, and the current-extent image of a variable-length group. Each is a fact of the declared shape,
/// so the binder's screens and the lowering ask the same members.</summary>
public static class ImageCapability
{
    extension(DataItem item)
    {
        /// <summary>
        /// True if this item's storage is a pure character image (a C# <see cref="string"/> at every leaf) — so the group
        /// has a clean <c>AsImage()</c>/<c>FromImage()</c> (DESIGN §14.4 / Tier-B §2023:4.2). A leaf qualifies when it
        /// is alphanumeric / numeric-edited (string-stored), OR a numeric-DISPLAY leaf flagged <see cref="DataItem.StoreAsImage"/>
        /// (also string-stored, its zoned image). An OCCURS table of a character-image element qualifies too — its image
        /// is every occurrence's image concatenated (ISO §2023:14.9 group move includes every OCCURS position; the count is the
        /// fixed/max occurrence count, the only OCCURS form the data model tracks today). A group with a
        /// COMP/COMP-3/COMP-5/float leaf (native non-character storage) is the genuine mixed-usage byte-island (Tier-C),
        /// deferred.
        /// </summary>
        public bool IsCharacterImage =>
            // A DYNAMIC-capacity table is out-of-line (non-contiguous, variable size — §2023:8.5.1.9.1) so it has no static
            // character image; a DYNAMIC LENGTH elementary item is a variable-length string (§2023:8.5.1.10) with no fixed
            // width. Either makes a group CONTAINING it a variable-length group — it drops out via Children.All below.
            !item.IsDynamicTable && !item.IsDynamicLength && (
            item.IsElementary
                // A leaf is a character image exactly when it is string-carried (the ONE carrier decision). An elementary item's ImageWidth is its CARRIER positions (a national item's Length); the group
                // that holds it counts a national position as the storage characters it occupies (RecordLayout.ImageWidth).
                ? item.IsStringCarrier
                : item.IsGroup && item.Children.All(c => c.IsCharacterImage));

        /// <summary>
        /// True if this item participates in the generated record-image codec (<c>AsImage()</c>/<c>FromImage()</c>,
        /// DESIGN §14.4): every <see cref="extension(DataItem).IsCharacterImage"/> item, PLUS any fixed-point numeric leaf —
        /// DISPLAY (native <c>long</c>/<c>Int128</c>, its image is its zoned digit form) and BINARY/PACKED, whose
        /// image is its TRUE BYTES: radix-2 two's complement or BCD of exactly <see cref="Model.PicInfo.StorageWidth"/>
        /// (ISO/IEC 1989:2023 §2023:13.18.60.4 GR4/GR11 leave the representation, including the sign, to the implementor —
        /// see <see cref="NumericByteForm"/>; V59). COMP-5 and BINARY-CHAR..DOUBLE are IN (their Binary byte form and StorageWidth are pinned by V59),
        /// the FLOAT family is IN (the <see cref="NumericByteForm.Ieee32"/>/<c>Ieee64</c> big-endian
        /// interchange pin, §2023:13.18.60.4 GR13–GR15), and USAGE INDEX is IN (the R40 owner decision — the 8-byte
        /// big-endian occurrence-number image; §2023:13.18.60.3 SR10 still restricts what may REFERENCE the item).
        /// Still excluded: a POINTER/PROGRAM-POINTER/FUNCTION-POINTER/OBJECT-REFERENCE leaf (class
        /// pointer/object — no character image; <see cref="extension(DataItem).ElementImageCapable"/>'s category list) and the
        /// DYNAMIC axis above (a variable-length group has no fixed record window; DISPLAY alone renders its
        /// documented current-extent format, A.1 item 57). A group is
        /// image-capable when every child is. Width-wise the codec uses <see cref="DataItemLayout.extension(DataItem).ImageWidth"/>, which IS
        /// <see cref="DataItemLayout.extension(DataItem).ByteWidth"/> for every item that reaches an image — the ONE-WIDTH invariant
        /// (<c>ImageWidthIsStorageWidthTests</c>).
        /// </summary>
        public bool IsImageCapable =>
            !item.IsDynamicTable && !item.IsDynamicLength   // out-of-line dynamic table / variable-length string — not in the static record codec (D9 / §2023:8.5.1.10)
            && item.ElementImageCapable;

        /// <summary>The image capability of this item's SHAPE, ignoring the dynamic axis — i.e. of ONE occurrence /
        /// the content at any one length. Split out of <see cref="extension(DataItem).IsImageCapable"/> (the
        /// variable-length DISPLAY half) so the current-extent composer can ask whether a DYNAMIC table's element
        /// has a well-defined image without duplicating the predicate: a dynamic table of image-capable elements
        /// concatenates their images at current capacity (§2023:14.9.11.4 GR7's documented format), while a
        /// pointer/object-class leaf keeps its group imageless under EITHER axis (an INDEX leaf images since
        /// R40).</summary>
        public bool ElementImageCapable =>
            item.IsElementary
                // P5.7: the leaf arm is defined DIRECTLY on Pic (a pure declared-shape fact, phase-stable at every
                // point of the pipeline — resolve, procedure bind, emit). The character arm is the carrier decision's
                // category half (PicInfo.IsStringCarrier), the numeric arm PicInfo's ONE derived image
                // predicate (HasImageByteForm); never a hand-rolled category or usage union.
                ? item.Pic is { IsStringCarrier: true } or { HasImageByteForm: true }
                : item.IsGroup && item.Children.All(c => c.IsImageCapable);

        /// <summary>⛔ THE ONE-WAY TRANSFER IMAGE capability: true when this item's STORAGE can be
        /// rendered as characters for a consumer that sends them OUT and never reads them back into the group nor
        /// compares them — the DISPLAY transfer (ISO §2023:14.9.11.4 GR1/GR4/GR6) and a MOVE's sending group (§2023:14.9.25.4
        /// GR4). It is <see cref="extension(DataItem).IsImageCapable"/> widened by exactly ONE leaf kind: a class pointer/object leaf
        /// (<see cref="SlotWindow.CarriedBySlot"/>), which contributes its <see cref="DataItemLayout.extension(DataItem).ByteWidth"/> (8)
        /// positions (a pointer's storage image; an object's reserved placeholder) — the same positions it occupies in a byte-addressed storage area under D-SLOT
        /// (DATA_MODEL_DESIGN; the managed reference itself has no byte form, so it is not rendered).
        /// <para>⛔ WHY A SEPARATE CAPABILITY AND NOT A WIDER <see cref="extension(DataItem).IsImageCapable"/>: the placeholder image is
        /// NOT INJECTIVE (two groups differing only in a pointer render alike) and has no inverse (a pointer cannot
        /// be decoded from placeholder characters). So every consumer that COMPARES an image (§2023:8.8.4.2.12 equality
        /// of two strongly-typed groups — image-equal ⟺ element-equal holds only for the two-way codec) or reads one
        /// BACK (FromImage — CALL/INVOKE copy-back, a record READ, a group MOVE receiver) keeps asking
        /// <see cref="extension(DataItem).IsImageCapable"/>, and would give a silent wrong answer if this were folded into it.</para>
        /// <para>On conforming source such a group is always inside a STRONG type declaration (§2023:13.18.60.3 SR14),
        /// and it is a legal DISPLAY operand: §2023:14.9.11.3 SR1 excludes only an identifier that references a data
        /// item "of class message-tag, object, or pointer", and a strongly-typed group's class is its type-name
        /// (§2023:8.5.2.1).</para></summary>
        public bool TransferImageCapable =>
            item.IsImageCapable || (!item.IsDynamicTable && !item.IsDynamicLength && item.ElementTransferImageCapable);

        /// <summary>The element-shape half of <see cref="extension(DataItem).TransferImageCapable"/> — the twin of
        /// <see cref="extension(DataItem).ElementImageCapable"/>, and the gate on which the record struct emits its one-way
        /// <c>AsImage()</c> (<c>GroupImageCodec.EmitImageMethods</c>).</summary>
        public bool ElementTransferImageCapable =>
            item.ElementImageCapable
            || (item.IsElementary ? SlotWindow.CarriedBySlot(item) : item.IsGroup && item.Children.All(c => c.TransferImageCapable));

        /// <summary>⛔ THE FILE RECORD IMAGE capability: <see cref="extension(DataItem).IsImageCapable"/> widened by exactly the leaf kinds
        /// whose positions hold a TOKEN that decodes back (<see cref="SlotWindow.CarriesTokenImage"/>: a pointer of the three
        /// categories and a message tag) - the capability of a record a FILE carries. By owner decision a file
        /// holds a pointer or message-tag leaf as its 8-position token and READ, RETURN and SORT GIVING restore the reference it
        /// names within the run unit, so the record's image is two-way for these leaves and its struct emits <c>FromImage</c>.
        /// <para>⛔ WHY NOT A WIDER <see cref="extension(DataItem).IsImageCapable"/>: the consumers that ask that one COMPARE an image (§2023:8.8.4.2.12 equality of
        /// two strongly-typed groups holds image-equal iff element-equal only where the image is injective in the comparison's own
        /// terms: two message tags of one party and different serials are EQUAL, §2023:8.8.4.2.14, and their tokens differ) or copy
        /// one back through a call boundary, and none of them was designed over a token. The record codec is the one consumer
        /// of this capability, so the layering is image-capable, then record-image-capable, then <see cref="extension(DataItem).TransferImageCapable"/>
        /// (which adds the object reference's placeholder, a leaf no file record holds).</para></summary>
        public bool RecordImageCapable =>
            item.IsImageCapable || (!item.IsDynamicTable && !item.IsDynamicLength && item.ElementRecordImageCapable);

        /// <summary>The element-shape half of <see cref="extension(DataItem).RecordImageCapable"/> - the twin of <see cref="extension(DataItem).ElementTransferImageCapable"/>, and
        /// the gate on which the record struct emits its two-way <c>FromImage</c> over a token leaf (<c>GroupImageCodec.EmitImageMethods</c>).</summary>
        public bool ElementRecordImageCapable =>
            item.ElementImageCapable
            || (item.IsElementary ? SlotWindow.CarriesTokenImage(item) : item.IsGroup && item.Children.All(c => c.RecordImageCapable));

        /// <summary>True when this item is a VARIABLE-LENGTH GROUP (ISO §2023:8.5.1.12.1) whose CURRENT-EXTENT image is
        /// well defined: every member satisfies <see cref="CurrentExtentComposes"/> (a fixed image, with or without
        /// the group's OCCURS DEPENDING table as its trailing storage; a dynamic-length leaf; a dynamic-capacity table;
        /// a nested scalar variable-length group; a fixed-OCCURS table of variable-length group elements; an OCCURS
        /// DEPENDING table of them). This is the §2023:14.9.11.4 GR7 documented DISPLAY format's gate (A.1
        /// item 57), FUNCTION LENGTH's (§2023:15.50.4 RV7) AND the gate of every statement that carries the group whole as a
        /// COMPONENT CARRIER: the §2023:14.8.2.2 / §2023:14.8.3.2 activation-boundary crossing, the §2023:14.9.25.4 GR9
        /// MOVE and the §2023:8.8.4.2.17 comparison. ONE capability, because they need exactly the same thing — every
        /// component's extent known to the group's own struct (the OCCURS DEPENDING count arrives as the <c>__odo</c>
        /// parameter of its methods).
        /// <para>⛔ A DYNAMIC-CAPACITY TABLE OF VARIABLE-LENGTH ELEMENTS IS IN. It is not an image-only
        /// shape (a second capability admitting it to DISPLAY and LENGTH alone would be needed if the
        /// carrier's component for a dynamic table were its occurrences' concatenated images, which cannot be split back into
        /// elements that each hold components of their own, leaving MOVE, comparison and CALL a run-time loud on source
        /// §2023:14.6.9.2 and §2023:14.6.9.3 define). The carrier holds such a table as ONE nested component whose occurrences ride
        /// as their own carriers (<c>VarComponent.Elements</c>), so the one-way image and the carrier admit exactly the same
        /// groups and are one capability. (No LEAF KIND excludes a group — only the shapes here
        /// do.)</para>
        /// <para>⛔ A RECORD IS THE SAME CAPABILITY. A file or sort record — WRITE, REWRITE, RELEASE, READ,
        /// RETURN, a sort or indexed key — does not ask a narrower one that would refuse an OCCURS DEPENDING table of
        /// variable-length elements, although a record read back is decomposed by a component layout and its length cannot
        /// say how many occurrences it holds. The record's extent table states the count (the number of components it
        /// describes), the fixed form states the maximum, and with neither the READ / RETURN supplies data-name-1's value
        /// (<c>PlaceTree.WriteVarGroupContiguous</c>; determination D-FRA (viii)), so every group whose current extent
        /// composes is a record type too.</para>
        /// <para>⛔ IT LIVES HERE, NOT IN <c>GroupImageCodec</c> (a CODEGEN class): a
        /// BIND-time screen has to ask it (§2023:14.8.2.2's compatibility sentence admits the crossing, so the binder
        /// must know whether this compiler can carry it); a bind phase consulting a codegen class is the layering
        /// inversion, and copying the predicate would be the second copy this repo's two-arm-dispatch rule
        /// forbids. It is a pure declared-shape fact, so the data model is where it belongs.</para></summary>
        public bool CurrentExtentImageCapable => item.ComposesCurrentExtent(transfer: false);

        /// <summary>⛔ THE ONE-WAY CURRENT-EXTENT IMAGE capability: <see cref="extension(DataItem).CurrentExtentImageCapable"/> widened
        /// by exactly the leaf kind <see cref="extension(DataItem).TransferImageCapable"/> widens <see cref="extension(DataItem).IsImageCapable"/> by - a class
        /// pointer/object leaf, which contributes its <see cref="DataItemLayout.extension(DataItem).ByteWidth"/> positions (a pointer's storage image, an object's
        /// reserved placeholder; CONFORMANCE.md A.1 items 56 and 214, D-SLOT) - so a STRONG variable-length group holding one has
        /// the documented §2023:14.9.11.4 GR7 DISPLAY format (CONFORMANCE.md A.1 item 57) that every other variable-length group has.
        /// <para>⛔ WHY A SECOND CAPABILITY AND NOT A WIDER <see cref="extension(DataItem).CurrentExtentImageCapable"/>: that one is also the
        /// gate of the §2023:8.5.1.12 component CARRIER (a CALL / INVOKE crossing, a MOVE or a comparison), whose receiving side
        /// stores the carried components back, and a placeholder has no inverse. The two differ in ONE predicate, the member
        /// law's fixed-image test (<see cref="CurrentExtentComposes"/>), exactly as <see cref="extension(DataItem).TransferImageCapable"/> and
        /// <see cref="extension(DataItem).IsImageCapable"/> differ in one leaf kind; the consumers that only SEND characters out - DISPLAY and
        /// FUNCTION LENGTH - ask this, every consumer that reads the image back asks <see cref="extension(DataItem).CurrentExtentImageCapable"/>.</para>
        /// <para>⛔ ONE LAW FOR THE CELL AREA TOO: the cell area holds a reference in a managed slot
        /// beside the group's variable-length components (<c>StorageCell</c>'s component slots), so the host entry's area
        /// (<c>PublishedRecordEmitter</c>, <c>HostEntryEmitter</c>) carries a group exactly when its members compose with the
        /// references set aside - the same member law, so there is one
        /// and never a second. For a group holding no reference this and <see cref="extension(DataItem).CurrentExtentImageCapable"/> are one.</para></summary>
        public bool CurrentExtentTransferImageCapable => item.ComposesCurrentExtent(transfer: true);

        /// <summary>⛔ THE ONE QUESTION "is this group a message area that holds message tags?": the group holds at least one managed slot and every
        /// slot it holds is a message tag. A pointer or object-reference slot is no case - SEND SR3 and RECEIVE SR2 refuse them in a message area, and their groups keep the
        /// one-way image alone. Asked by <see cref="extension(DataItem).CurrentExtentMessageImageCapable"/>, the gate of a variable-length group's carrier methods (<c>RecordStructEmitter</c>:
        /// a variable-length message area decomposes through <c>FromContiguousImage</c>, whose tags decode their token positions).</summary>
        public bool HoldsOnlyMessageTagSlots =>
            SlotWindow.MembersOf(item) is var slots && slots.Any() && slots.All(ItemCategory.IsMessageTag);

        /// <summary>A variable-length group whose current extent composes with its message tags set aside: the message area a SEND sends as its one-way
        /// <c>CurrentImage()</c> and a RECEIVE stores by <c>FromContiguousImage</c>, whose <c>FromVarImage</c> decodes a tag's token positions; the tags travel as slots beside
        /// the image, and the RECEIVE resolves each token of the sending run unit against them. It stands beside <see cref="extension(DataItem).CurrentExtentImageCapable"/> (a tag has no inverse in the image, so that capability stays false) - the gate of the
        /// carrier methods <c>RecordStructEmitter</c> emits and of <c>PlaceTree.WriteVarGroupContiguous</c>.</summary>
        public bool CurrentExtentMessageImageCapable => item.HoldsOnlyMessageTagSlots && item.CurrentExtentTransferImageCapable;

        private bool ComposesCurrentExtent(bool transfer) =>
            item.IsGroup && RecordTree.HasVariableLengthSubordinate(item)
            && item.StorageChildren.Where(c => c.IsGroup || c.IsElementary)
                .All(c => CurrentExtentComposes(c, transfer));

        /// <summary>⛔ THE ONE "can this item cross an activation boundary as an image?" predicate:
        /// a fixed-length group through its <c>AsImage</c>/<c>FromImage</c> record codec, a variable-length group
        /// through its <c>AsVarImage</c>/<c>FromVarImage</c> current-extent codec. §2023:14.8.2.2 / §2023:14.8.3.2 admit BOTH
        /// (the second subject to §2023:8.5.1.12 compatibility — <see cref="VariableLengthCompatibility"/>), so a screen
        /// that asks only <see cref="extension(DataItem).IsImageCapable"/> rejects legal source; every CALL / INVOKE / RETURNING screen
        /// and emit guard asks THIS.</summary>
        public bool BoundaryImageCapable => item.IsImageCapable || item.CurrentExtentImageCapable;
    }

    /// <summary>⛔ THE ONE MEMBER LAW of <see cref="extension(DataItem).CurrentExtentImageCapable"/> and, with <paramref name="transfer"/>, of
    /// <see cref="extension(DataItem).CurrentExtentTransferImageCapable"/>: can the
    /// group's own struct compose <paramref name="c"/>'s CURRENT extent, as an image and as the components of its
    /// carrier? The arms are the member kinds <c>GroupImageCodec.VarParts</c> classifies, so the gate and the composer
    /// cannot disagree about a member.
    /// <list type="number">
    /// <item>A member with a fixed image (<see cref="extension(DataItem).IsImageCapable"/>), including one that holds the group's
    /// OCCURS DEPENDING table as its trailing storage (<see cref="RecordTree.OdoTableOnOrBeneath"/>): the composer takes the
    /// table's CURRENT count as a parameter of its methods (<c>__odo</c>), supplied from the operand's access path
    /// by <c>PlaceTree</c> — the composing method is a struct
    /// instance method, and data-name-1 may live outside the group, which is why the count is a parameter.</item>
    /// <item>A dynamic-length elementary item (its current content IS its image).</item>
    /// <item>A dynamic-capacity table of image-capable elements, or of elements that are themselves variable-length
    /// groups the law admits: the carrier holds such a table as one NESTED component, its occurrences'
    /// own carriers (§2023:14.6.9.2 moves "Correspondingly numbered elements … according to the rules of the MOVE
    /// statement"), and its image is each occurrence's own current image up to the current capacity (§2023:8.5.1.9.1).</item>
    /// <item>A nested SCALAR variable-length group. ⛔ Discriminated by <c>!IsDynamicTable</c>, NOT by
    /// <c>Occurs is null</c> alone — a Format-4 dynamic-capacity table also carries <c>Occurs == null</c> (that
    /// test alone would re-admit through this arm the dynamic-table-with-runtime-length-
    /// element shape arm 3 rejects, and the emission would be uncompilable C# on legal source).</item>
    /// <item>A FIXED-OCCURS table of variable-length group elements (§2023:8.5.1.12.1 "has at least one dynamic-length
    /// elementary item … as a subordinate item" does not exempt a table element): every occurrence is its own
    /// variable-length group and carries its own components, so the table contributes <c>Occurs</c> times the
    /// element's components — a count known at compile time.</item>
    /// </list>
    /// An OCCURS DEPENDING table of such elements is the same flattening at a count that is a PARAMETER: the SR22
    /// trailing table contributes the first <c>__odo</c> occurrences' components at a statement (§2023:13.18.38.4 GR8),
    /// all of them at an activation boundary ("the maximum length is used", §2023:14.8.2.2), and a receiver takes every
    /// occurrence it has from whatever the carrier holds - the ones past the carried components are the
    /// §2023:14.9.25.4 GR9b excess part.
    /// A member holding USAGE BIT items composes on the first arm too: its OCCURS DEPENDING table is
    /// counted in BITS (§2023:8.5.1.6.3), and its current image is the ceiling of those bits in characters
    /// (<c>OdoModel.GeometryOf</c>, the unit the composer reads). A member that CONTINUES a same-level bit run (an
    /// OCCURS DEPENDING bit table directly after a bit item) composes there too: its characters are the run's, so the
    /// composer classifies it at the run's leading field and measures the table from the run's first bit
    /// (<c>OdoModel.FixedImageTail</c>).</summary>
    private static bool CurrentExtentComposes(DataItem c, bool transfer) =>
        (transfer ? c.TransferImageCapable : c.IsImageCapable)
        || (c.IsDynamicLength && c.IsElementary)
          || (c.IsDynamicTable && !RecordTree.HasOdoOnOrBeneath(c)
              && ((transfer ? c.ElementTransferImageCapable : c.ElementImageCapable) || c.ComposesCurrentExtent(transfer)))
          || (c.IsGroup && !c.IsDynamicTable && c.Occurs is null && c.ComposesCurrentExtent(transfer))
          || (c.IsGroup && !c.IsDynamicTable && c.Occurs is not null && c.OccursSpec?.DependingOperand is null
              && !RecordTree.HasOdoOnOrBeneath(c) && c.ComposesCurrentExtent(transfer))
          || (c.IsGroup && !c.IsDynamicTable && c.OccursSpec?.DependingOperand is not null
              && !RecordTree.HasOdoBeneath(c) && c.ComposesCurrentExtent(transfer));
}
