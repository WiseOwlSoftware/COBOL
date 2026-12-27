// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary>
/// The one reason source for an operation that needs the whole-group character image of a group that has none: a variable-length group (the dynamic axis of
/// <see cref="ImageCapability.extension(DataItem).IsImageCapable"/>), or a group with a pointer, program-pointer, function-pointer or object reference leaf (class pointer or object). Every numeric leaf has an
/// image. The binder refuses or reports every statement that needs such an image, so a statement's lowering that meets one states a broken invariant (<see cref="Unbound"/>); an
/// activation's carrier renders the reason as a run-time stop, because the activated element, known only at run time, decides which view of the operand it reads. Each site asks the capability its
/// operation needs (<see cref="Place.ImageCapable"/>, <see cref="Place.TransferImageCapable"/>, <see cref="Place.RecordImageCapable"/>) and names the operation; the rest of the text is here.
/// </summary>
internal static class ImagelessGroup
{
    /// <summary>Append the one explanation to an operation-specific
    /// <paramref name="lead"/> (e.g. <c>"STRING INTO group 'REC' with a COMP/binary leaf"</c>).</summary>
    public static string Reason(string lead) =>
        $"{lead} — the Tier-C byte island (no whole-group character image), deferred";

    /// <summary>The uniform lead for the common shape (<paramref name="context"/> verb + the group name +
    /// its offending-leaf <paramref name="leafKind"/>), then the canonical tail. <paramref name="leafKind"/>
    /// reflects the caller's predicate: <c>"COMP/binary"</c> for the stricter
    /// <see cref="ImageCapability.extension(DataItem).IsCharacterImage"/> guard; for an <see cref="ImageCapability.extension(DataItem).IsImageCapable"/> guard the
    /// default is derived from the item, because a fixed string would blame a leaf kind even when the
    /// group is imageless for a different reason: an imageless leaf is named first (the pointer and object-class
    /// usages; every numeric leaf has an image), else the variable-length mechanism (§2023:8.5.1.12).</summary>
    public static string Reason(DataItem item, string context, string? leafKind = null)
    {
        // Derivation order: an imageless leaf is tested first, because blaming the dynamic member when a leaf is the
        // blocker would hand the user a false remedy (the pointer and object-class usages; the numeric leaf kinds all
        // have an image). An item that is itself a dynamic table or dynamic-length item names the dynamic mechanism.
        // The message promises nothing about DISPLAY, since some variable-length shapes (an in-element runtime length,
        // an OCCURS DEPENDING member) are loud under DISPLAY as well; docs/conformance DOC-A.1-57 states which shapes
        // render.
        string offender = leafKind is not null ? $"a {leafKind} leaf"
            : HasImagelessLeaf(item) ? "a pointer/object-class leaf (no character image)"
            : "a dynamic-length / dynamic-capacity member (a variable-length group has no fixed record window)";
        return Reason($"{context} '{item.DisplayName}' with {offender}");
    }

    /// <summary>The broken invariant of a statement whose lowering needs the image of <paramref name="item"/>, a group the binder admits to no such statement.</summary>
    public static InvalidOperationException Unbound(DataItem item, string context) =>
        new($"the binder admitted a statement that needs an image its operand has not: {Reason(item, context)}");

    /// <summary>Any elementary descendant whose shape is imageless: the leaf half of
    /// <see cref="ImageCapability.extension(DataItem).ElementImageCapable"/> answered false: the pointer and object-class usages
    /// (POINTER/PROGRAM-POINTER/FUNCTION-POINTER/OBJECT REFERENCE). Tested on the item itself when elementary.</summary>
    private static bool HasImagelessLeaf(DataItem item) =>
        item.IsElementary ? !item.ElementImageCapable
        : item.StorageChildren.Any(HasImagelessLeaf);
}
