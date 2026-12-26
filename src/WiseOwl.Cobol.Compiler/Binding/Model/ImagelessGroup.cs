// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary>
/// ⛔ THE ONE REASON SOURCE FOR AN OPERATION THAT NEEDS THE WHOLE-GROUP CHARACTER IMAGE OF A GROUP THAT HAS NONE: a VARIABLE-LENGTH group (the dynamic axis of
/// <see cref="ImageCapability.extension(DataItem).IsImageCapable"/>), or a group with a POINTER, PROGRAM-POINTER, FUNCTION-POINTER or OBJECT REFERENCE leaf (class pointer or object). Every numeric leaf has an
/// image. The operation fails loud by name (DESIGN §1.4): a bind-time site reports the reason, an emit-time site renders it as the run-time refusal. Each site asks the capability its
/// operation needs (<see cref="Place.ImageCapable"/>, <see cref="Place.TransferImageCapable"/>, <see cref="Place.RecordImageCapable"/>) and names the operation; the rest of the text is here.
/// </summary>
internal static class ImagelessGroup
{
    /// <summary>Append the ONE explanation to an operation-specific
    /// <paramref name="lead"/> (e.g. <c>"STRING INTO group 'REC' with a COMP/binary leaf"</c>).</summary>
    public static string Reason(string lead) =>
        $"{lead} — the Tier-C byte island (no whole-group character image), deferred; DESIGN §4.2";

    /// <summary>The uniform lead for the common shape (<paramref name="context"/> verb + the group name +
    /// its offending-leaf <paramref name="leafKind"/>), then the canonical tail. <paramref name="leafKind"/>
    /// reflects the caller's predicate: <c>"COMP/binary"</c> for the stricter
    /// <see cref="ImageCapability.extension(DataItem).IsCharacterImage"/> guard; for an <see cref="ImageCapability.extension(DataItem).IsImageCapable"/> guard the
    /// default is DERIVED FROM THE ITEM (a fixed string blamed a leaf kind even when the
    /// group was imageless for a different reason): an imageless LEAF is named first (LIVE for the
    /// pointer/object-class usages — the R40 fleet's correction; R40 closed only the NUMERIC leaf kinds),
    /// else the VARIABLE-LENGTH mechanism (§2023:8.5.1.12).</summary>
    public static string Reason(DataItem item, string context, string? leafKind = null)
    {
        // Derivation order: an IMAGELESS LEAF is tested FIRST (blaming the
                // dynamic member when a leaf is the blocker hands the user a false remedy) — LIVE for the
                // pointer/object-class usages (the NUMERIC leaf kinds all have an image); an item that IS a dynamic table / dynamic-length item
        // names the dynamic
        // mechanism itself (HasVariableLengthSubordinate walks children only and answered false for it);
        // and the message PROMISES NOTHING about DISPLAY — some variable-length shapes (an in-element
        // runtime length, an OCCURS DEPENDING member) are loud under DISPLAY as well; CONFORMANCE.md
        // row 57 states which shapes render.
        string offender = leafKind is not null ? $"a {leafKind} leaf"
            : HasImagelessLeaf(item) ? "a pointer/object-class leaf (no character image)"
            : "a dynamic-length / dynamic-capacity member (a variable-length group has no fixed record window)";
        return Reason($"{context} '{item.DisplayName}' with {offender}");
    }

    /// <summary>Any elementary descendant whose SHAPE is imageless — the leaf half of
    /// <see cref="ImageCapability.extension(DataItem).ElementImageCapable"/> answered false. LIVE for the pointer/object-class usages
    /// (POINTER/PROGRAM-POINTER/FUNCTION-POINTER/OBJECT REFERENCE — the R40 pin closed the NUMERIC kinds
    /// only). Tested on the item itself when elementary.</summary>
    private static bool HasImagelessLeaf(DataItem item) =>
        item.IsElementary ? !item.ElementImageCapable
        : item.StorageChildren.Any(HasImagelessLeaf);
}
