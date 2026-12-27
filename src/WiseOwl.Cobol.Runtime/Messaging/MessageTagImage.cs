// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Values.Text;

namespace WiseOwl.Cobol.Runtime.Messaging;

/// <summary>
/// The one storage-image codec for a message-tag item (docs/conformance/7 DOC-A.1-212). A message tag's
/// value is a <see cref="MessageTag"/> and its storage is the 8 character positions every managed slot reserves; the standard
/// leaves a message-tag item's representation to the implementor (§2023:13.18.60.4 GR9), and here
/// a file carries those 8 positions as a token the run unit reads back as the same tag. The token is the tag's identifier in
/// the run unit's <see cref="SlotImageTable"/> (the process epoch in the high four positions; in the low four a process-wide block number
/// above the low <see cref="SlotImageTable.SerialBits"/> bits of the message serial number), big-endian like every binary item (DOC-A.1-205/207), and NULL is
/// eight X"00" positions, the same NULL image every pointer category has (<see cref="PointerImage.NullImage"/>).
/// <para>A token the run unit never assigned (one a file brought in from another run unit, or short-record padding) is NOT
/// NULL: it decodes to a tag of party <see cref="MessageParty.Unresolved"/> that keeps its positions and images back unchanged, and
/// naming it in SEND or RECEIVE raises <c>EC-MCS-INVALID-TAG</c> (the tag belongs to no message control system of this run unit).</para>
/// </summary>
[GeneratedCodeCallable]
public static class MessageTagImage
{
    /// <summary>The storage image of a message-tag value (<see cref="MessageTag.Null"/> → <see cref="PointerImage.NullImage"/>).</summary>
    /// <param name="tag">The value of the message-tag item.</param>
    [GeneratedCodeCallable]
    public static string Of(MessageTag tag)
    {
        if (tag.IsNull) return PointerImage.NullImage;
        if (tag.Party == MessageParty.Unresolved) return tag.Name!;
        long id = RunUnit.Current.SlotImages.TagId(tag);
        return string.Create(PointerImage.Width, id, static (span, v) =>
        {
            for (int i = 0; i < PointerImage.Width; i++) span[i] = StorageByte.ToChar((byte)(v >> (8 * (PointerImage.Width - 1 - i))));
        });
    }

    /// <summary>The message-tag value an image stands for: the inverse of <see cref="Of"/>.</summary>
    /// <param name="image">The item's 8 character positions; any other content is a tag that names no party.</param>
    [GeneratedCodeCallable]
    public static MessageTag TagOf(string image)
    {
        if (image == PointerImage.NullImage) return MessageTag.Null;
        if (image.Length == PointerImage.Width && image.All(StorageByte.HasByte))
        {
            long id = 0;
            foreach (char c in image) id = (id << 8) | StorageByte.ToByte(c);
            if (RunUnit.Current.SlotImages.TagOf(id) is { } tag) return tag;
        }
        return new MessageTag(null!, MessageParty.Unresolved, image, 0);
    }
}
