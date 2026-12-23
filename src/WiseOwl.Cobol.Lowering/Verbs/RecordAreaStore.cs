// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Diagnostics.CodeAnalysis;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>
/// ⛔ THE INPUT-OUTPUT STORE PRIMITIVES AS EMIT-TREE NODES (kb/Work PB6999; DESIGN-emit-tree.md sections 4 and 9): the store of a record image into a record area
/// (<see cref="SequentialIoEmitter.ImageInto"/>) and of a file's I-O status into its FILE STATUS item (<see cref="SequentialIoEmitter.EmitStoreFileStatus"/>), built from
/// <see cref="PlaceTree"/> for every place and <c>RuntimeRefs</c> for every runtime member, with no text of its own. Each primitive returns the statement these build, and
/// writes the text it always wrote, as one recorded run, only for a place this class refuses: a REDEFINES view's window, a level-66 alias, a group with no image (the loud
/// Tier-C island), a native numeric record (its decode is <c>NumericRenderer.CarrierOfImage</c>'s), a unit with no program class, and an unresolvable FILE STATUS item. So an
/// emitter that converts receives a node from the primitive whatever the place, and the text arms shrink as <see cref="PlaceTree"/> states the forms it refuses.
/// </summary>
internal static class RecordAreaStore
{
    /// <summary>The statement that stores the record image <paramref name="image"/> into the record area <paramref name="record"/>, or false when a place has no tree.
    /// A group record takes the WHOLE image, fitted to the record's BYTE extent (§2023:14.9.30.4 GR14, GR15 measure a record in bytes), through
    /// <see cref="PlaceTree.WriteRecordAreaImage"/>. An elementary record decodes its storage bytes (§2023:14.9.30.4 GR13c; §2023:14.9.34.4 GR3) through
    /// <see cref="ReceivingStore.StorageCharacters(EmitBuilder, DataItem, EmitExpr, bool)"/>: a national record is not fitted first, because the decode fills a position the image
    /// is too short to hold with the national space (§2023:14.9.30.4 GR15); every other one is fitted to its bytes. <paramref name="storesIntoOwnItem"/> is
    /// <see cref="SequentialIoEmitter.ImageInto"/>'s: whether a boolean item's characters become boolean positions (determination D-B5).</summary>
    public static bool TryImageInto(TreeEmission tree, Place record, EmitExpr image, bool storesIntoOwnItem, [NotNullWhen(true)] out EmitStmt? statement)
    {
        statement = null;
        var item = record.Item;
        if (!item.IsGroup && !ReceivingStore.IsStorageArea(record)) return false;
        var b = tree.Builder;
        using var family = b.Family(EmitFamily.FileInputOutput);
        if (item.IsGroup)
            return PlaceTree.TryBuild(() => tree.Places.WriteRecordAreaImage(record, AlphanumericMove.Fit(b, image, item.ByteWidth, justified: false)), out statement);
        var area = item.Pic is { Usage: Usage.National } ? image : AlphanumericMove.Fit(b, image, item.ByteWidth, justified: false);
        statement = ReceivingStore.StorageArea(b, tree.Places, record, area, booleanPositions: storesIntoOwnItem);
        return statement is not null;
    }

    /// <summary>The store of <paramref name="file"/>'s I-O status, as a factory for the statement that makes it in more than one place (a node stands in
    /// one); null for a file with no FILE STATUS clause, and for an item <see cref="TryFileStatus"/> states no store into.</summary>
    public static Func<EmitStmt>? FileStatusFactory(TreeEmission tree, PlaceTable places, FileModel file)
    {
        if (file.FileStatusOperand is null || file.FileStatusItem is not { } item || places.FileStatusOf(file) is not { } place
            || !TryFileStatus(tree, file, place, item, out _)) return null;
        return () => TryFileStatus(tree, file, place, item, out var store)
            ? store : throw new InvalidOperationException($"the I-O status store of '{file.CobolName}' is stated once and not again");
    }

    /// <summary>The statement that stores <paramref name="file"/>'s two-character I-O status into its FILE STATUS item <paramref name="place"/> (ISO §2023:12.4.5.8.4 GR1;
    /// §2023:9.1.13.1), or false when the place has no tree. The status is fitted to the item's width (<c>CobolString.Store</c>); a group item (an alphanumeric group of two
    /// characters, §2023:12.4.5.8.3 SR2) takes it as its whole image (<see cref="PlaceTree.WriteFullGroupImage"/>), an elementary one as its value. A group with no image
    /// is refused: its store is the loud Tier-C island the primitive's text writes.</summary>
    public static bool TryFileStatus(TreeEmission tree, FileModel file, Place place, DataItem item, [NotNullWhen(true)] out EmitStmt? statement)
    {
        statement = null;
        bool group = item.IsGroup && place is not RedefViewPlace;
        if (group && !item.IsImageCapable) return false;
        var b = tree.Builder;
        using var family = b.Family(EmitFamily.FileInputOutput);
        var status = AlphanumericMove.Fit(b, b.Call(RuntimeRefs.CobolFile.Status, null, UseTierEmitter.FileKey(b, file, tree.Self)), item.Pic?.Length ?? item.ImageWidth,
            justified: false);
        return group
            ? PlaceTree.TryBuild(() => tree.Places.WriteFullGroupImage(place, status), out statement)
            : tree.Places.TryWrite(place, status, out statement);
    }
}
