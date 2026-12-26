// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.DataDivision;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>
/// ⛔ WHAT AN ITEM'S DESCRIPTION SAYS OF ITS CROSSING OF THE ACTIVATION BOUNDARY (ISO §2023:14.2.3, §2023:14.8.2, §2023:14.8.3): whether it crosses as characters, the lengths and widths of its image,
/// and the numeric profile its storage states. Both elements of an activation, a method's boundary, the .NET host entry and the module's registrar ask here, so the two sides of
/// one crossing cannot measure it differently. The form it crosses in is <see cref="ActivationCrossing"/>'s.
/// </summary>
internal static class BoundaryFacts
{
    /// <summary>A GROUP argument with no image to cross as (a pointer / object-class leaf, a variable-length shape outside
    /// the current-extent gate — <see cref="Place.BoundaryImageCapable"/>, asked of the OPERAND): the carrier
    /// arm stages it loud and the MOVE's sending half states nothing for it. A redefinition view is the group's storage
    /// and always has one.</summary>
    public static bool HasNoBoundaryImage(Place p) => p.Item.IsGroup && !p.BoundaryImageCapable && p is not RedefViewPlace;

    /// <summary>The node of <see cref="BoundaryProfileNode"/>: the one rule of which storage states a profile.</summary>
    public static EmitExpr? BoundaryProfileNode(DataItem? item, SignEncoding signEncoding) =>
        item is { Pic: { Category: PicCategory.Numeric } pp } && pp.Usage is not Usage.Index ? NumProfileTree.Of(pp, signEncoding) : null;

    /// <summary>⛔ THE STORAGE LENGTH an item states for §2023:14.8.2.3.2 / §2023:14.8.2.3.3 rule 1's "same length":
    /// <see cref="BoundaryLength"/> for a text-carried item, and the item's BYTE-LENGTH (<c>DataItem.ImageWidth</c>, the one
    /// width authority) for a fixed-point or floating-point native cell — so a <c>PIC 9(4)</c> argument and a <c>PIC X(4)</c>
    /// formal are both four long. A USAGE INDEX item, a pointer or object reference and a variable-length group state none
    /// (their conformance is another rule's); ONLY a RETURNING item's FIT uses <see cref="BoundaryLength"/> alone, because a
    /// native cell is not fitted.</summary>
    public static int ArgumentLength(Place p) => ArgumentLength(p.DescribedItem, ActivationCrossing.Of(p));

    /// <summary>The rule of <see cref="ArgumentLength(Place)"/> for storage of <paramref name="item"/>'s description that
    /// crosses as <paramref name="crossing"/> — also the .NET host entry's detached storage, which is no place
    /// (<c>HostEntryEmitter</c>; DESIGN-external-repository §4.3).</summary>
    public static int ArgumentLength(DataItem? item, CallCrossing crossing) =>
        BoundaryLength(item, crossing) is var text && text != CobolArg.Unstated ? text
        : crossing is CallCrossing.Native
          && item is { IsGroup: false, IsAnyLength: false, Pic: { } pic } && pic.Usage is not Usage.Index
          && item.ImageWidth is > 0 and var width
            ? width
            : CobolArg.Unstated;

    /// <summary>⛔ THE FIXED CHARACTER LENGTH a place's text-carried storage has across the activation boundary
    /// (<see cref="CobolArg.Length"/>), <see cref="CobolArg.Unstated"/> when it has none. ONE
    /// answer for both ends of a RETURNING crossing — the activating element's receiver
    /// (<see cref="CallArgumentRenderer.ReturningArg"/>) and the activated unit's registration (<c>ProgramEmitter</c>) — measured in
    /// the unit <see cref="BoundaryImages.BoundaryImage"/> measures the image in (<see cref="BoundaryImageWidth"/>), so the two
    /// sides cannot disagree about what a "length" counts. Only the TEXT crossing has one: a native cell, a
    /// managed slot and a variable-length group carry their own description. A DYNAMIC LENGTH item's length is a
    /// run-time value and an ANY LENGTH item takes the other side's (§2023:14.8.3.3 rules 4 and 5).</summary>
    public static int BoundaryLength(Place p) =>
        // DescribedItem is null for a reference-modified view, which is an alphanumeric slice with no item length of
        // its own (§2023:8.4.3.3.4 GR5/GR6); the identity question is the model's, never re-derived here.
        BoundaryLength(p.DescribedItem, ActivationCrossing.Of(p));

    /// <summary>The rule of <see cref="BoundaryLength(Place)"/> for storage of <paramref name="item"/>'s description that
    /// crosses as <paramref name="crossing"/> (see <see cref="ArgumentLength(DataItem, CallCrossing)"/>).</summary>
    public static int BoundaryLength(DataItem? item, CallCrossing crossing) =>
        crossing is CallCrossing.Text
        && item is { IsDynamicLength: false, IsAnyLength: false }
        && BoundaryImageWidth(item) is > 0 and var width
            ? width
            : CobolArg.Unstated;

    /// <summary>True when a place's storage crosses the CALL boundary as a character image (string carrier):
    /// groups, Tier-B windows, zoned-image leaves, alphanumeric / numeric-edited items. EVERY native
    /// fixed-point leaf crosses as its own CARRIER (<c>long</c> / <c>ulong</c> / <c>Int128</c> /
    /// <c>UInt128</c> — kb/Work R12): the former <c>Digits &gt; 18</c> leg routed the wide tiers onto a string
    /// crossing whose write half was NEVER implemented (the generated C# assigned a string to the native field
    /// and did not compile) and whose read half was the picture-digit image (lossy for a BinaryCapacity item's
    /// beyond-picture container values), while the CALLEE side built a <c>ManagedPointer&lt;long&gt;</c> cell
    /// its own carrier-typed reads could not use. One predicate, both sides, native and value-exact.
    /// <para>⛔ AND THE FLOAT LEAF JOINED THEM. R12's argument was about the four FIXED-POINT
    /// carriers and left <c>p.Item.Pic is { IsFloat: true }</c> on the character route, where a binary64 value
    /// decoded through the RECEIVER's zoned profile (<c>CobolArgAdapt.NumValue</c>'s string arm calls
    /// <c>ZonedImage.ParseDisplay</c>) — a numeric item read as digit characters it was never written as. The
    /// float lane's own carrier is <c>double</c>/<c>float</c>, <c>CallCellCarrier</c> already answers with it
    /// (<c>DataItem.Carrier</c>), and <c>CobolArgAdapt.ReadRealCell</c> is the callee half — so the same
    /// R12 sentence now covers all six carriers rather than four. A float reaching a CHARACTER formal has no
    /// arm on either side and takes the OMITTED (loud) carrier: §2023:14.8.2.3.2 requires the same category and
    /// usage for a BY REFERENCE pairing and §2023:14.8.2.3.3's MOVE rules give a float sender no alphanumeric
    /// receiver, so that pairing is a conformance violation to report, never a crossing to invent.</para>
    /// </summary>
    public static bool CallPlaceIsString(Place p) =>
        // A string-carried item (the ONE carrier decision): both ABI sides are C# strings, char-correct. A
        // view's storage is its backing's characters, and a reference-modified slice is characters whatever carries its item.
        p is RedefViewPlace or RefModPlace || ActivationCrossing.StringCarried(p.Item);

    /// <summary>True when an ELEMENTARY numeric place's storage is a character window holding its record image
    /// (an image-stored leaf, or a Tier-B REDEFINES view) — the numeric population of the <see cref="CallCrossing.Text"/>
    /// form, whose boundary image is its STORAGE. ONE predicate for the read and the write half.
    /// The item whose description the reference has — none for a reference-modified view, the renamed item for a level-66
    /// alias — is <see cref="Place.DescribedItem"/>'s.</summary>
    public static bool IsImageCarriedNumeric(Place p) =>
        p.DescribedItem is { IsGroup: false, Pic.Category: PicCategory.Numeric } item
        && PlaceFacts.HoldsNumericImage(p);

    /// <summary>A place that crosses the boundary as a bit / national group's ELEMENTARY value (see
    /// <see cref="BoundaryImages.BoundaryImage"/>). A redefinition view over one crosses the same way: its
    /// window's coding IS the elementary alphabet (<see cref="BitWindow"/> boolean positions, <see cref="NationalWindow"/>
    /// national positions), so the view's value is exactly what <c>PlaceTree.Read</c> /
    /// <c>PlaceTree.Write</c> read and store — excluding it sent a national group's 2m storage bytes against a
    /// formal that counts m positions.</summary>
    public static bool IsAsIfGroupCrossing(Place p) => p.Item.IsAsIfElementary;

    /// <summary>The full-allocation place of a boundary operand (§2023:14.2.3 GR8): an occurs-depending wrapper unwrapped.</summary>
    public static Place FullAllocation(Place p) => p is OdoGroupPlace o ? o.Inner : p;

    /// <summary>The character width of a formal's TEXT crossing — the unit <see cref="BoundaryImages.BoundaryImage"/> measures it
    /// in: a bit / national group's as-if position count, else its record image width. ONE
    /// answer for the CALL callee's carrier window and the INVOKE argument / copy-out windows.
    /// <para>⛔ An ELEMENTARY <c>USAGE BIT</c> item crosses as its boolean POSITIONS too, exactly as a bit
    /// group does: <see cref="DataItemLayout.extension(DataItem).ImageWidth"/> is its OCCUPANCY (<c>ceil(n/8)</c> storage characters,
    /// <c>BitLayout.Characters</c>), so a <c>PIC 1(8) USAGE BIT</c> RETURNING item stated length 1 and the delivery fitted
    /// its eight-position result to one position: the caller read all zeros.</para></summary>
    public static int BoundaryImageWidth(DataItem item) =>
        item.IsAsIfElementary ? item.AsIfPic!.Length
        : BitLayout.IsBitLeaf(item) ? item.Pic!.Length
        : item.ImageWidth;

    /// <summary>The character window of an ELEMENTARY string-carried formal — its carrier's width: the PICTURE's
    /// length for every character category, and for an image-stored NUMERIC formal its storage image
    /// (<see cref="DataItemLayout.extension(DataItem).ImageWidth"/>, the one width authority), which for a BINARY / PACKED formal is its BYTES,
    /// not its digit count (a promoted <c>USAGE BINARY-DOUBLE</c> formal is 8 positions, not 19). ONE
    /// answer for the CALL callee's resident carrier and the INVOKE argument / copy-out windows.</summary>
    public static int ElementaryFormalWindow(DataItem formal) =>
        Math.Max(1, formal.StoreAsImage ? formal.ImageWidth : formal.Pic!.Length);

    /// <summary>The character window of any formal or returning item that crosses as characters: a group's <see cref="BoundaryImageWidth"/>, an elementary item's
    /// <see cref="ElementaryFormalWindow"/>.</summary>
    public static int FormalWindow(DataItem formal) => formal.IsGroup ? BoundaryImageWidth(formal) : ElementaryFormalWindow(formal);
}
