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
    /// <summary>What <paramref name="context"/> (an operation, or a role in one) needs of the group <paramref name="item"/> and why the group has it not. The reason is
    /// derived from the item. An imageless leaf is named first, because blaming the dynamic member when a leaf is the blocker would hand the user a false remedy
    /// (the pointer and object classes; every numeric leaf has an image), else the variable-length mechanism (§2023:8.5.1.12), which an item that is itself a dynamic
    /// table or dynamic-length item names too.</summary>
    public static string Reason(DataItem item, string context) =>
        $"{context} '{item.DisplayName}' has no character image as one item: " + (HasImagelessLeaf(item)
            ? "it holds an item of class pointer or object"
            : "it is a variable-length group, whose items have no fixed place in it");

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
