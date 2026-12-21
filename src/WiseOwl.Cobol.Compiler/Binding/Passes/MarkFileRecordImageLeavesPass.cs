// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding.Passes;

/// <summary>
/// The MarkFileRecordImageLeaves pass: row 29 of the per-unit resolve pipeline (FilesResolved to FileRecordImageLeavesMarked).
/// </summary>
internal sealed class MarkFileRecordImageLeavesPass : IBindPass
{
    /// <inheritdoc/>
    public string Name => "MarkFileRecordImageLeaves";

    /// <inheritdoc/>
    public PassPhase Requires => PassPhase.FilesResolved;

    /// <inheritdoc/>
    public PassPhase Produces => PassPhase.FileRecordImageLeavesMarked;

    /// <inheritdoc/>
    public PassViews Views => PassViews.Appends(FactSetKind.WholeGroupReferenced, FactSetKind.ImageForcedItems);

    /// <inheritdoc/>
    public PassFacility Serves => PassFacility.Files;

    /// <summary>The LAST resolve pass (<see cref="BindPipeline"/>): every FILE record area is filled WITHOUT conversion
    /// by READ/RETURN (ISO §2023:9.1.2 — the record area is one character image), so its numeric-DISPLAY leaves store their
    /// images exactly like a whole-referenced group's — even when the PROCEDURE DIVISION never names the record as a
    /// whole (ST103A reads then tests only a child). <c>StorageFormPass</c> consumes <see cref="WholeGroupReferenced"/>
    /// after binding. An ELEMENTARY record is that image too, and is marked by the same rule: a READ of a variable-length
    /// record shorter than <c>01 R PIC 9(5)</c> makes the record's bytes available as they are (§2002:14.8.29.3 GR12c) and
    /// READ ... INTO moves the current record by an alphanumeric group move (§2002:14.8.29.3 GR4b), so a native carrier, which
    /// would hold the three bytes "678" as the number 00678, cannot be the record's storage (kb/Work PB7603).</summary>
    public void Run(DataBinder binder)
    {
        foreach (var f in binder.State.Files.Declared)
            foreach (var rec in f.Records)
                if (rec.IsGroup)
                {
                    binder.State.WholeGroupReferenced.Add(rec);
                    // Flag the leaves NOW (not at the group-tail whole-group pass): the bind-time
                    // NumericImagePlace wrap decision consults the early image facts (a ref-mod/RENAMES base
                    // under a record area must route through its character image at resolve time; ST102A's
                    // all-DISPLAY S-RECORD must not read as a Tier-C island at bind time).
                    MarkImageLeaves(rec);
                }
                else if (TakesItsImage(rec))
                    binder.State.ImageForcedItems.Add(rec);

        void MarkImageLeaves(DataItem item)
        {
            foreach (var child in item.Children)
            {
                if (child.IsGroup) MarkImageLeaves(child);
                // ⛔ THE CARRIAGE QUESTION IS NOT THE IMAGE-FORM QUESTION, and this arm asks the CARRIAGE one.
                // Promotion REPLACES the leaf's native carrier with a string of its
                // ImageWidth CHARACTER positions; for usage DISPLAY that string IS the leaf's storage, so every
                // width the model holds stays one number. A national-form numeric's carrier positions and its
                // STORAGE are two numbers (D-N1 — two bytes per position), and promoting one was MEASURED to
                // corrupt a plain group-to-group MOVE between two such leaves. Its group-image contribution is
                // the D-N7 COMPOSITION instead (GroupImageCodec.CarrierImageOf + the national byte transform),
                // which needs no promotion; the price is that a group move depositing characters incompatible
                // with the leaf's description leaves it holding §2023:14.6.13.2's value rather than those
                // characters, which is the same posture every other non-DISPLAY numeric usage already takes.
                else if (TakesItsImage(child))
                    binder.State.ImageForcedItems.Add(child);      // the collected image fact (same rule as the whole-group union, §2023:14.9.25.4 MOVE GR4)
            }
        }

        static bool TakesItsImage(DataItem item) => item.Pic is { Category: PicCategory.Numeric, IsFloat: false, Usage: Usage.Display };
    }
}
