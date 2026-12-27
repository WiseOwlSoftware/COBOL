// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Globalization;
using WiseOwl.Cobol.Runtime.Messaging;
using WiseOwl.Cobol.Runtime.Values;
using WiseOwl.Cobol.Runtime.Values.Numeric;
using WiseOwl.Cobol.Runtime.Values.Text;

namespace WiseOwl.Cobol.Runtime.Control;

/// <summary>The RETURNING item of a CALL: the image it starts with, and the delivery of its content to the activating element's
/// receiver (ISO §2023:14.6.5; §2023:14.9.4.4 GR4).</summary>
internal static class ReturningDelivery
{
    /// <summary>The initial image of an any length RETURNING item, ISO §2023:13.18.2.4 GR1b: the item is
    /// "treated as though there were n repetitions of the picture symbol in the character-string in its PICTURE clause,
    /// where n is the length of the corresponding argument or returning item of the activating runtime element", and
    /// §2023:14.8.3.3 rule 5 makes the sending returning item's length "considered to match" the receiver's. n is therefore
    /// known to the activator and to nobody else, so it crosses with the receiver (<see cref="CobolArg"/>) and the
    /// activated unit seeds the item at activation entry, before its first statement can examine or store into it:
    /// <list type="number">
    /// <item>the receiver states a fixed character length (<see cref="CobolArg.Length"/>), that length;</item>
    /// <item>the receiver is itself ANY LENGTH or DYNAMIC LENGTH (an unstated length over a string carrier), its
    ///   carrier's current length, which may be zero (§2023:13.18.2.4 GR1a);</item>
    /// <item>the activation has no receiver (a CALL without a RETURNING phrase), GR1 is silent, so the declared
    ///   PICTURE's length (<paramref name="declared"/>; docs/conformance records the determination).</item>
    /// </list>
    /// <paramref name="fill"/> is the item's initial character, a space, or '0' (a clear bit) for a boolean item.</summary>
    internal static string ReturningSeed(CobolArg? ret, char fill, int declared) =>
        new(fill, ret switch
        {
            { Length: not CobolArg.Unstated } r => r.Length,
            { Carrier: ManagedPointer<string> { Value: { } text } } => text.Length,
            _ => declared,
        });

    /// <summary>The question the activating element put with its RETURNING item <paramref name="ret"/> (<see cref="CobolArg.Asked"/>), or null.</summary>
    internal static ResultLength? AskedLength(CobolArg? ret) => ret?.Asked;

    /// <summary>Deliver a RETURNING value to the caller's RETURNING item (ISO §2023:14.6.5, "the result is placed in
    /// the data item referenced by that RETURNING phrase of that activating statement"). Null-tolerant: a CALL
    /// without RETURNING discards the value (§2023:14.9.4.4 GR4 has no receiver). <paramref name="ret"/> is the
    /// receiver's carrier and description (<see cref="CobolArg"/>), built by the activating
    /// element exactly as it builds a BY REFERENCE argument.
    /// <para>These description-free numeric legs serve a returning item with no numeric profile (USAGE INDEX);
    /// every other numeric returning item but a native floating-point one delivers through <see cref="StoreReturn(CobolArg?, Int128, NumProfile)"/>
    /// or <see cref="StoreReturn(CobolArg?, string, NumProfile)"/>, which carry the sending description.</para></summary>
    internal static void StoreReturn(CobolArg? ret, long value) => StoreReturnNum(ret, value, null);

    /// <inheritdoc cref="StoreReturn(CobolArg?, long)"/>
    internal static void StoreReturn(CobolArg? ret, ulong value) => StoreReturnNum(ret, (Int128)value, null);

    /// <inheritdoc cref="StoreReturn(CobolArg?, long)"/>
    internal static void StoreReturn(CobolArg? ret, Int128 value) => StoreReturnNum(ret, value, null);

    /// <inheritdoc cref="StoreReturn(CobolArg?, long)"/>
    /// <remarks>The string leg renders the unsigned value's own text before the bits reinterpretation: the
    /// Int128 lane carries a top-half UInt128 as negative bits, which is exactly right for a typed cell and
    /// exactly wrong for a character image.</remarks>
    internal static void StoreReturn(CobolArg? ret, UInt128 value)
    {
        if (ret is { Carrier: ManagedPointer<string> sp } r) { sp.Value = FitToReceiver(value.ToString(CultureInfo.InvariantCulture), r); return; }
        StoreReturnNum(ret, unchecked((Int128)value), null);
    }

    /// <summary>A fixed-point RETURNING item held as a native cell. <paramref name="sent"/> is
    /// the returning item's own description. §2023:14.6.5 places "the content of the data item referenced by that
    /// RETURNING phrase" into the receiver, and §2023:14.8.3.3 makes a conforming receiver's PICTURE and USAGE the
    /// same as the sender's, so the delivery is a CONTENT transfer under that one description: the value into a
    /// native cell, and into an image-carried receiver the value's character representation under the
    /// description, never the value's C# text (<c>Int128.ToString</c> would drop the sign's representation and the
    /// digit count).
    /// An image-carried receiver's string carrier speaks the item's storage image (its write half stores it as
    /// it stands), which is <see cref="NumericImage.FormatImage(Int128, in NumProfile)"/>.</summary>
    internal static void StoreReturn(CobolArg? ret, Int128 value, NumProfile sent)
    {
        // a function's result temporary takes the value as it stands, and its image is made if a reader asks for it
        if (ret is { Carrier: ManagedPointer<string> { Result: { } result } } && result.TryPlace(value, sent)) return;
        StoreReturnNum(ret, value, sent);
    }

    /// <inheritdoc cref="StoreReturn(CobolArg?, Int128, NumProfile)"/>
    internal static void StoreReturn(CobolArg? ret, UInt128 value, NumProfile sent)
    {
        // A 16-byte unsigned container beyond Int128's range only arises from a COMP-5 capacity value; its
        // character representation is its own digits (the bits lane would read negative).
        if (ret is { Carrier: ManagedPointer<string> sp } r && value > (UInt128)Int128.MaxValue)
        {
            sp.Value = FitToReceiver(NumericImage.FormatImage(value, sent), r);
            return;
        }
        StoreReturnNum(ret, unchecked((Int128)value), sent);
    }

    /// <summary>A floating-point RETURNING item (the delivery set is "total
    /// over the carriers": a <c>USAGE FLOAT-LONG</c> returning item's <c>double</c> would otherwise match no
    /// overload and the generated C# would not compile, CS0315). §2023:14.8.3.3 gives a conforming receiver the same
    /// USAGE, so the value lands in the receiver as it stands: in its float cell, or, for a receiver whose storage is a character
    /// image (a redefined, based, external or addressed item, or one that another activation is passed), as the bytes of its own
    /// description. Any other receiver is a pair §2023:14.8.3.3 does not admit (§2023:14.9.4.4 GR3d), loud rather than a guessed
    /// conversion.</summary>
    internal static void StoreReturn(CobolArg? ret, double value)
    {
        if (ret is not { Carrier: var c } r) return;
        if (NumericCell.WriteReal(c, value)) return;
        if (c is ManagedPointer<string> sp && r.Num is { } described && NumericLanding.IsFloatFormal(described))
        {
            sp.Value = NumericImage.FormatImageFloat(value, described);
            return;
        }
        Undeliverable(c, $"the floating-point result {value}");
    }

    private static void StoreReturnNum(CobolArg? ret, Int128 value, NumProfile? sent)
    {
        if (ret is not { Carrier: var c } r) return;
        if (NumericCell.WriteUnscaled(c, value)) return;
        if (NumericCell.WriteReal(c, sent is { } rs ? CobolFloat.ScaledToDouble(value, rs.FractionScale) : (double)value)) return;
        if (c is ManagedPointer<string> sp)
        {
            // An image-carried receiver's carrier is its storage image, so the content arrives
            // in a record representation: §2023:14.8.3.3's conforming receiver has the same description as the sender,
            // so the two are one. A non-conforming pair under unchecked GR3 d) is stored under the receiver's own
            // description (the value a native-cell receiver would take), never the sender's, so the item's image
            // keeps its own width.
            sp.Value = (r.Num ?? sent) is { } s ? NumericImage.FormatImage(ContentOf(value, s), s) : FitToReceiver(value.ToString(CultureInfo.InvariantCulture), r);
            return;
        }
        Undeliverable(c, $"the numeric result {value}");
    }

    /// <summary>A numeric RETURNING item held as a character image (a redefined or otherwise image-carried
    /// item). <paramref name="text"/> is the item's storage image and <paramref name="sent"/> its
    /// description. This is a content transfer, not a value conversion: §2023:14.6.5 places "the content of the data
    /// item" into the receiver, and §2023:14.8.3.3 gives a conforming receiver the same PICTURE and USAGE. So an
    /// image-carried receiver takes the text as it stands, and a native cell takes it decoded under the one
    /// description both items share: the record-image codec (<see cref="NumericImage.ParseImage"/>, whose zoned arm
    /// is <see cref="ZonedImage.ParseDisplay"/> and answers for any content). This pair does not ride the
    /// description-free leg below, which would re-parse the text as a C# number and abort the run unit with
    /// EC-PROGRAM-ARG-MISMATCH whenever the content is not a digit run (spaces after a zero-length MOVE):
    /// citing §2023:14.8.3.3 against a pair §2023:14.8.3.3 admits.
    /// <para>A usage-DISPLAY receiver never reaches the native arm below: a CALL RETURNING receiver is a character
    /// channel, so the compiler stores it as its image (<c>StorageFormPass</c>). For the other
    /// usages a native cell holds a value, not characters, so content that is not a valid numeric
    /// representation arrives as the value <c>ParseImage</c> reads from it: the same residue every character
    /// view of a native numeric cell has (a BY REFERENCE character formal's store, a group MOVE into it).</para></summary>
    internal static void StoreReturn(CobolArg? ret, string text, NumProfile sent)
    {
        if (ret is not { Carrier: var c } r) return;
        if (c is ManagedPointer<string> sp) { sp.Value = ImageForReceiver(text, sent, r); return; }
        // The text is the returning item's storage image, decoded by the record-image codec
        // under its own description: the float lane on its own decode.
        if (sent.ByteForm is NumericByteForm.Ieee32 or NumericByteForm.Ieee64)
        {
            StoreReturn(ret, NumericImage.ParseImageFloat(text, sent));
            return;
        }
        Int128 v = NumericImage.ParseImage(text, sent);
        if (NumericCell.WriteUnscaled(c, v)) return;
        if (NumericCell.WriteReal(c, CobolFloat.ScaledToDouble(v, sent.FractionScale))) return;
        Undeliverable(c, $"the numeric result \"{text}\"");
    }

    /// <summary>String-shaped RETURNING delivery of a returning item with no numeric description: an
    /// alphanumeric (or other character-class) elementary item, or a group with no table.
    /// <para>Total over the carriers this compiler emits, and never a silent no-op.
    /// §2023:14.9.4.4 GR4 says "the result of the activated program is placed into identifier-3";
    /// nothing happening is the one outcome that rule excludes.</para>
    /// <para>A numeric receiver of a character-class sender is a pair §2023:14.8.3.3 declares non-conforming (it
    /// requires the same PICTURE and USAGE clauses), which §2023:14.9.4.4 GR3d makes EC-PROGRAM-ARG-MISMATCH. The
    /// delivery reads the result's digit image (the characters the receiver would have seen had the pair
    /// conformed by length) and a result with no such reading is reported rather than lost. A numeric sender never
    /// reaches this leg: it carries its description (<see cref="StoreReturn(CobolArg?, string, NumProfile)"/>).</para></summary>
    internal static void StoreReturn(CobolArg? ret, string value)
    {
        if (ret is not { Carrier: var c } r) return;               // a CALL without RETURNING discards (GR4 has no receiver)
        // A character receiver takes the text. A numeric receiver on a character carrier (an image-stored item,
        // every usage-DISPLAY CALL RETURNING receiver is one) is the non-conforming pair below,
        // and reads the same digit image a native cell does, written back in its own record representation.
        if (c is ManagedPointer<string> sp && r.Num is null) { sp.Value = FitToReceiver(value, r); return; }
        // A table-less fixed group into a variable-length receiver: its one §2023:8.5.1.12 fact is
        // its length (GroupCompatibility.FixedRun).
        if (c is ManagedPointer<CobolVarGroup> vp && r.Atoms is { } ra
            && GroupCompatibility.FixedRun(value.Length) is var runShape && GroupCompatibility.Walk(runShape, ra) is null)
        {
            vp.Value = VarGroupConversion.FromImage(value, runShape, ra);
            return;
        }
        string t = value.Trim();
        if (Int128.TryParse(t, NumberStyles.Integer, CultureInfo.InvariantCulture, out Int128 v))
        {
            if (NumericCell.WriteUnscaled(c, v)) return;
            if (c is ManagedPointer<string> ns && r.Num is { } rn) { ns.Value = NumericImage.FormatImage(ContentOf(v, rn), rn); return; }
        }
        if (double.TryParse(t, NumberStyles.Float,
                CultureInfo.InvariantCulture, out double d) && NumericCell.WriteReal(c, d)) return;
        Undeliverable(c, $"the character result \"{value}\"");
    }

    /// <summary>A fixed-length group returning item with a table. <paramref name="atoms"/> are
    /// its §2023:8.5.1.12 atoms. §2023:14.8.3.2: "If either the sending or the receiving operand is a variable length
    /// group, the sending operand and the receiving operand shall be compatible, as described in 8.5.1.12", so
    /// a VARIABLE-length receiver is legal, and the image reshapes into its carrier over the two shapes
    /// (<see cref="VarGroupConversion.FromImage"/>), the fixed table crossing at its occurrence count (§2023:8.5.1.12.3
    /// sentence 3). A character receiver takes the image as it stands.</summary>
    internal static void StoreReturnGroup(CobolArg? ret, string image, GroupAtom[] atoms)
    {
        if (ret is not { Carrier: var c } r) return;
        if (c is ManagedPointer<string> sp) { sp.Value = FitToReceiver(image, r); return; }
        if (c is ManagedPointer<CobolVarGroup> vp && r.Atoms is { } ra && GroupCompatibility.Walk(atoms, ra) is null)
        {
            vp.Value = VarGroupConversion.FromImage(image, atoms, ra);
            return;
        }
        Undeliverable(c, "the group result");
    }

    /// <summary>Variable-length-group RETURNING delivery (ISO §2023:14.8.3.2's compatibility sentence, the
    /// returning half of the same admission §2023:14.8.2.2 grants arguments). <paramref name="atoms"/>
    /// are the sending group's §2023:8.5.1.12 atoms: a FIXED-length receiver is legal too (§2023:8.5.1.12.1 "only one of
    /// the operands may be a variable-length group"), and the carrier is rebuilt into its image at the spans the
    /// receiver's layout corresponds at, a dynamic table's occurrences fitted to the fixed table as §2023:14.6.9.2
    /// fits a dynamic sender into a non-dynamic receiver. A VARIABLE-length receiver of another shape
    /// takes the value rebuilt in its own (<see cref="VarGroupConversion.Reshape"/>).</summary>
    internal static void StoreReturn(CobolArg? ret, CobolVarGroup value, GroupAtom[] atoms)
    {
        if (ret is not { Carrier: var c } r) return;
        if (c is ManagedPointer<CobolVarGroup> vp)
        {
            if (r.Atoms is { } ra && !GroupCompatibility.SameShape(atoms, ra))
            {
                if (GroupCompatibility.Walk(atoms, ra) is not null) Undeliverable(c, "the variable-length-group result of an incompatible shape");
                vp.Value = VarGroupConversion.Reshape(value, atoms, ra);
            }
            else vp.Value = value;
            return;
        }
        if (c is ManagedPointer<string> sp && GroupArgumentAdapter.FixedShapeOf(r, sp) is var imageShape
            && GroupCompatibility.Walk(atoms, imageShape) is null)
        {
            sp.Value = VarGroupConversion.ToImage(value, atoms, imageShape, sp.Value?.Length ?? 0);
            return;
        }
        Undeliverable(c, "the variable-length-group result");
    }

    /// <summary>The RETURNING delivery of a group whose values ride managed slots: ISO §2023:14.6.5 (the
    /// result "is the content of the data item referenced by that RETURNING phrase") placed into the receiver's area
    /// (<see cref="CobolArg.Area"/>, the activating element's storage: §2023:14.2.3 GR6 NOTE 1) as the characters and the
    /// references of the <paramref name="width"/> positions of the returning item's own area <paramref name="source"/>. The
    /// two are of the same type (§2023:14.8.3.2), so the positions correspond one to one. No receiver, no delivery; a
    /// receiver that states no area cannot hold the references, and §2023:14.9.4.4 GR3d answers the non-conforming pair
    /// with EC-PROGRAM-ARG-MISMATCH, never a silent character image without them. A variable-length group's
    /// <paramref name="components"/> components travel with its positions, from the returning item's
    /// <see cref="CellPointer.DynBase"/> to the receiver area's. A receiver that is an occurrence out of range is an area below the
    /// cell's first position, no storage, and the delivery is lost as any store into it is.</summary>
    internal static void StoreReturnArea(CobolArg? ret, CellPointer source, int width, int components)
    {
        if (ret is not { } r || r.Carrier.IsNull) return;
        if (r.Area is { Offset: < 0 }) return;
        if (r.Area is not { } a || a.Generation != a.Cell.Generation || a.Offset > (long)a.Cell.Length - width)
            throw new CobolCallException(
                "RETURNING delivery: the receiver of a strongly-typed group with an object-reference or pointer leaf states "
                + "no storage area to hold its references — ISO §2023:14.6.5; §2023:14.9.4.4 GR3d — EC-PROGRAM-ARG-MISMATCH",
                "EC-PROGRAM-ARG-MISMATCH");
        a.Cell.StoreArea(a.Offset, source.Cell.CopyArea(source.Offset, width, source.DynBase, components), a.DynBase, components);
    }

    /// <summary>Data-pointer RETURNING delivery (§2023:14.2.3 GR6 over a USAGE POINTER
    /// item; without it, legal source would draw CS1503 because no overload matches the carrier type).</summary>
    internal static void StoreReturn(CobolArg? ret, ManagedPointer value)
    {
        if (ret is not { Carrier: var c }) return;
        if (c is ManagedPointer<ManagedPointer> pp) { pp.Value = value; return; }
        Undeliverable(c, "the data-pointer result");
    }

    /// <summary>Program-pointer RETURNING delivery (§2023:13.18.60.4 GR24's identity
    /// struct crosses by value; same CS1503 shape as the data pointer).</summary>
    internal static void StoreReturn(CobolArg? ret, ProgramPointer value)
    {
        if (ret is not { Carrier: var c }) return;
        if (c is ManagedPointer<ProgramPointer> pp) { pp.Value = value; return; }
        Undeliverable(c, "the program-pointer result");
    }

    /// <summary>Function-pointer RETURNING delivery (§2023:13.18.60.4 GR26's identity struct crosses by value, the
    /// program-pointer twin above). Without this overload a FUNCTION-ID or program RETURNING a USAGE FUNCTION-POINTER item
    /// would generate <c>StoreReturn(__ret, L_RES)</c> that binds only to the object-reference generic and draws CS0315:
    /// legal source refused by the backend because no overload matches the carrier type, as for the other
    /// two pointer categories.</summary>
    internal static void StoreReturn(CobolArg? ret, FunctionPointer value)
    {
        if (ret is not { Carrier: var c }) return;
        if (c is ManagedPointer<FunctionPointer> fp) { fp.Value = value; return; }
        Undeliverable(c, "the function-pointer result");
    }

    /// <summary>Message-tag RETURNING delivery (§2023:14.2.2 SR5 admits a level-01 or -77 linkage item of
    /// any usage as the RETURNING item, §2023:14.2.3 GR6 delivers it). A <see cref="MessageTag"/> is a readonly identity struct that
    /// crosses by value like the program-pointer twin above; without this overload the generated <c>StoreReturn(__ret, L_RES)</c>
    /// would bind only to the object-reference generic and draw CS0315.</summary>
    internal static void StoreReturn(CobolArg? ret, MessageTag value)
    {
        if (ret is not { Carrier: var c }) return;
        if (c is ManagedPointer<MessageTag> mp) { mp.Value = value; return; }
        Undeliverable(c, "the message-tag result");
    }

    /// <summary>Object-reference RETURNING delivery. The CobolObject constraint keeps
    /// this overload away from every numeric/string carrier (a value type or string never derives it), so the
    /// specific lanes above stay untouched. An identically described returning pair (the §2023:14.8.3 conforming
    /// case a prototype-less CALL can realize today) matches the typed carrier exactly. A differently described
    /// pair that conforms (§2023:14.8.3.3 rule 1: "as if a SET statement were performed" with the activated returning
    /// item as the sender, so a subclass-typed sender into a superclass-typed or universal receiver) stores through
    /// the carrier's own type (<see cref="ManagedPointer.TryAssign"/>); the bind-time conformance
    /// (<c>ParameterConformance.ReturningConformanceReason</c>) has already refused the other direction.</summary>
    internal static void StoreReturn<T>(CobolArg? ret, T? value) where T : CobolObject
    {
        if (ret is not { Carrier: var c }) return;
        if (c is ManagedPointer<T?> tp) { tp.Value = value; return; }
        if (c.TryAssign(value)) return;
        Undeliverable(c, "the object-reference result");
    }

    /// <summary>The unchecked RETURNING store into a text-carried receiver: <paramref name="image"/>
    /// in the receiver's own width. §2023:14.9.4.4 GR3d makes a result whose length does not conform an
    /// EC-PROGRAM-ARG-MISMATCH "if checking for it is enabled in both the activated program and activating runtime
    /// element" (<see cref="ProgramTable.CallProgram"/> raises it before the activation); with checking off the rule
    /// leaves the content to the implementor, and the receiver's string carrier is its item's whole image, so an
    /// image of any other length would corrupt the item (<c>FUNCTION LENGTH</c> says 5 while the image is 3). The
    /// store is the alphanumeric receiving rule of §2023:14.6.8.5 ("aligned at the leftmost character position in the data
    /// item with space fill or truncation to the right") which is what <see cref="CobolString.Store"/> states and
    /// what every other fixed-width character store here does (a JUSTIFIED RIGHT receiver's differing alignment
    /// belongs to the conforming pair, which the checked path guarantees and this one does not have).
    /// A receiver that states no length (<see cref="CobolArg.Unstated"/>) takes the image as it stands.</summary>
    private static string FitToReceiver(string image, in CobolArg receiver) =>
        receiver.Length == CobolArg.Unstated ? image : CobolString.Store(image, receiver.Length);

    /// <summary>A numeric sender's storage image <paramref name="text"/> for a text-carried receiver
    /// (<see cref="StoreReturn(CobolArg?, string, NumProfile)"/>): as it stands when it is the receiver's width (the
    /// conforming pair, and the only one that may hold content that is not a valid numeric representation)
    /// otherwise the unchecked GR3 d) store: the VALUE under the receiver's own description when it
    /// has one (a numeric receiver reads as the number the sender held, as a native-cell receiver does), else the
    /// alphanumeric fit of <see cref="FitToReceiver"/>. A floating-point sender's bytes have no digit reading and
    /// take the fit.</summary>
    private static string ImageForReceiver(string text, in NumProfile sent, in CobolArg receiver) =>
        receiver.Length == CobolArg.Unstated || text.Length == receiver.Length ? text
        : receiver.Num is { } rn && sent.ByteForm is not (NumericByteForm.Ieee32 or NumericByteForm.Ieee64)
            ? NumericImage.FormatImage(sent.ImageExceedsInt128 ? NumericImage.ParseImage(text, sent) : ContentOf(NumericImage.ParseImage(text, sent), rn), rn)
            : CobolString.Store(text, receiver.Length);

    /// <summary>The content <paramref name="item"/> takes for a value: an unsigned one its absolute value (§2023:14.9.25.4 GR6d.2.b), whose 2^127 is the bits an
    /// unsigned 16-byte container holds.</summary>
    private static Int128 ContentOf(Int128 value, in NumProfile item) => !item.Signed && value < 0 ? unchecked(-value) : value;

    /// <summary>The RETURNING delivery has no leg for this (result shape, carrier) pair: §2023:14.9.4.4 GR4's
    /// "placed into identifier-3" cannot be honoured, and §2023:14.8.3's conformance rules are what such a pair
    /// violates (§2023:14.9.4.4 GR3d ⇒ EC-PROGRAM-ARG-MISMATCH). Raised through the same
    /// <see cref="CobolCallException"/> the activation-time GR3d count check uses, so a run unit sees one
    /// EC-PROGRAM-ARG-MISMATCH mechanism and no result is silently discarded.</summary>
    private static void Undeliverable(ManagedPointer ret, string what) =>
        throw new CobolCallException(
            $"RETURNING delivery: {what} has no conforming store into the activating element's RETURNING item, "
            + $"{ret.ItemKind} — ISO §2023:14.8.3 conformance; §2023:14.9.4.4 GR3d — EC-PROGRAM-ARG-MISMATCH",
            "EC-PROGRAM-ARG-MISMATCH");
}
