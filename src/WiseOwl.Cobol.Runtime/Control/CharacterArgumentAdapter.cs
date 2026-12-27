// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Values;
using WiseOwl.Cobol.Runtime.Values.Numeric;
using WiseOwl.Cobol.Runtime.Values.Text;

namespace WiseOwl.Cobol.Runtime.Control;

/// <summary>The argument adapter of a formal held as CHARACTERS: an elementary item of a character class, a numeric item held as its
/// image, an ANY LENGTH or DYNAMIC LENGTH item, and a fixed-length group.</summary>
internal static class CharacterArgumentAdapter
{
    /// <summary>The storage of a USAGE INDEX item.</summary>
    private static readonly NumProfile IndexImage = new()
    {
        Digits = 0, FractionDigits = 0, Signed = true, Truncation = NumericTruncation.BinaryCapacity, ByteForm = NumericByteForm.Binary, StorageLength = sizeof(long),
    };

    /// <summary>Adapt argument <paramref name="i"/> to a CHARACTER formal of <paramref name="width"/> characters.
    /// A character carrier gets a width-window view: reads are the first <paramref name="width"/> positions
    /// (space-padded when the caller's storage is shorter); writes splice into the caller's storage, preserving
    /// the caller's own width invariant (§2023:14.2.3 GR8, the callee touches only its formal's character positions).
    /// A native numeric cell gets a view of its storage image under the description it carries.
    /// <para><paramref name="width"/> = <c>-1</c> is the ANY LENGTH mode (ISO §2023:13.18.2.4 GR1): the formal's length
    /// is the caller's argument length, so the callee sees the caller's FULL string (a zero-length argument
    /// yields the zero-length item, GR1a) and every write re-fits to the argument's CURRENT length (GR1b, the
    /// item behaves as n repetitions of its picture symbol, n fixed by the activation).</para>
    /// <para><paramref name="groupAtoms"/> is stated for a group formal only, its §2023:8.5.1.12 atoms, or the
    /// empty array for a group with no table (whose one §2023:8.5.1.12 fact is its length, <see cref="GroupCompatibility.FixedRun"/>).
    /// It admits a variable-length group argument: §2023:14.8.2.2 "If either the formal parameter or
    /// the argument is a variable length group, the formal parameter and the argument shall be compatible, as
    /// described in 8.5.1.12", and §2023:8.5.1.12.1 admits the pair "only one of the operands may be a variable-length
    /// group". The argument arrives on the §2023:8.5.1.12 carrier with its atoms (<see cref="CobolArg.Atoms"/>); the
    /// one correspondence walk (<see cref="GroupCompatibility.Walk(GroupAtom[], GroupAtom[], GroupCharTally)"/>, the walk that decided the pair compatible, over the
    /// two shapes) pairs the formal's tables with the argument's dynamic-capacity tables, the view reads the argument's
    /// carrier in the formal's shape (<see cref="VarGroupConversion.ToImage"/>, each table fitted to the formal's occurrence
    /// count, §2023:8.5.1.12.3 sentence 3), and a store overlays the argument's storage (<see cref="VarGroupConversion.OverlayImage"/>,
    /// §2023:14.2.3 GR8), element by element where a table holds variable-length elements. A BY REFERENCE
    /// argument's carrier is its storage (<see cref="VarComponent.Created"/>), so the formal sees and creates the
    /// occurrences past a dynamic-capacity table's capacity as that table creates them (§2023:8.5.1.9.5); a BY CONTENT copy is a
    /// value and shows the MOVE's space fill.</para></summary>
    /// <remarks><paramref name="unbound"/> is the factory of the formal's unbound value
    /// (docs/conformance DOC-A.1-116 and DOC-A.1-141), the category default its declared carrier starts with, which
    /// an unchecked reference to an OMITTED formal reads (the documented §2023:14.9.4.4 GR12 leniency): spaces for a
    /// character item, zeros for a boolean, the zero image for a numeric item. Read only by the omitted arm.</remarks>
    internal static ManagedPointer<string> Text(CobolArg[] args, int i, int width, GroupAtom[]? groupAtoms,
                                              Func<string> unbound)
    {
        if (!ArgumentAdoption.Present(args, i)) return ArgumentAdoption.OmittedText(unbound);
        if (groupAtoms is null && ReferenceArgumentAdapter.IsPointerContent(args[i])) args = ReferenceArgumentAdapter.WithPointerContent(args, i, width);
        // A plain-group formal reads the sender's representation: its record is filled by §2023:14.9.25.4 GR4's
        // move "as if it were an alphanumeric to alphanumeric elementary move, except that there is no conversion of data from
        // one form of internal representation to another", so a BY CONTENT USAGE BIT or USAGE NATIONAL argument crosses as the
        // packed bits or UTF-16BE pairs its Sending states, never as the '0'/'1' or one-character-a-position text an
        // elementary formal reads off the carrier.
        if (groupAtoms is not null && args[i] is { Mode: CobolPassMode.Content, Sending.StorageImage: { } groupImage })
            args = ArgumentAdoption.WithCarrier(args, i, ManagedPointer<string>.Cell(groupImage));
        switch (args[i].Carrier)
        {
            case ManagedPointer<CobolVarGroup> vp when GroupArgumentAdapter.VariableToFixedPair(args[i], groupAtoms, width) is { } pair:
                return ManagedPointer<string>.OverStorage(
                    () => VarGroupConversion.ToImage(vp.Value ?? CobolVarGroup.Empty, pair.Argument, pair.Formal, width),
                    (v, received) => vp.Value = VarGroupConversion.OverlayImage(vp.Value ?? CobolVarGroup.Empty, pair.Argument,
                        CobolString.Store(v, width), pair.Formal, received));
            case ManagedPointer<string> sp when width < 0:   // ANY LENGTH (§2023:13.18.2.4 GR1): the full-string view
                return TextViews.AnyLength(sp);
            // The record of an OCCURS DEPENDING group passed by content has the group's maximum length (§2023:14.2.3 GR9), and its carrier holds the occurrences
            // in use (§2023:14.8.2.2): the positions past them are the record's too, so the formal is that record and not a window that ends with them.
            case ManagedPointer<string> sp when args[i].Mode is not CobolPassMode.Reference && sp.Value is { } content && content.Length < width:
                return ManagedPointer<string>.Cell(CobolString.Store(content, width));
            case ManagedPointer<string> sp:
                return TextViews.Window(sp, width);
            case { } np when args[i].Num is { } d && NumericCell.Image(np, d) is { } image:
            {
                // The storage's own image (§2023:14.2.3 GR8, "operates as if the formal parameter
                // occupies the same storage area as the argument"; GR9's first branch moves it "without
                // conversion"). The image is the carried description's record image (sign, sign position and
                // byte form included) so a signed argument keeps its operational sign, a SIGN SEPARATE one its
                // extra position, and a binary/packed one its bytes. After GR9/GR10's COMPUTE the carried
                // description is the formal's (LandForFormal), so the same arm serves both branches.
                // ANY LENGTH (width -1): the view width is the argument's own image width, n follows the
                // argument's description (§2023:13.18.2.4 GR1), never the formal's one-symbol picture.
                int viewWidth = width < 0 ? image.Length : width;
                // A record of the activating element's (GR9, GR10) is no storage a store shall reach: the formal is the image itself.
                if (args[i].Mode is not CobolPassMode.Reference) return ManagedPointer<string>.Cell(CobolString.Store(image, viewWidth));
                // The cell's image is the underlying character storage; the formal is the same width window over it as the
                // character arm above builds, so a formal passed on composes over this base. A store touches only
                // the formal's character positions (GR8): spliced into the CURRENT image.
                return TextViews.Window(
                    ManagedPointer<string>.OverField(() => NumericCell.Image(np, d)!, v => NumericCell.WriteImage(np, v, d)), viewWidth);
            }
            case { } np when args[i].Num is null && NumericCell.ReadUnscaled(np) is not null:
            {
                // A native cell that carries no numeric description, a USAGE INDEX item: its image is the bytes a cell holds of it, which a formal held as an area reads
                // it from (ISO §2023:14.2.3 GR9: the content is moved "without conversion").
                var image = ManagedPointer<string>.OverField(
                    () => NumericImage.FormatImage(NumericCell.ReadUnscaled(np)!.Value, IndexImage),
                    v => NumericCell.WriteUnscaled(np, NumericImage.ParseImage(v, IndexImage)));
                return width < 0 ? image : TextViews.Window(image, width);
            }
            default:
                return ArgumentAdoption.Unreadable<string>(args, i, $"a character formal of {width} position(s)");
        }
    }

    /// <summary>Adapt argument <paramref name="i"/> to a BY VALUE formal whose callee-side storage is a character
    /// image of <paramref name="width"/> positions (a redefined numeric formal, still class numeric, §2023:14.2.2
    /// SR2-legal, but image-carried): the same §2023:14.2.3 GR10 detached copy as <see cref="NumericArgumentAdapter.NumValue"/>, in image
    /// form. Writes reach only the cell (contrast <see cref="Text"/>, the GR8 splice-through view).
    /// <para>The record is of the formal's description. GR10's record is "allocated by the
    /// activating runtime element" and filled by "a COMPUTE statement without the ROUNDED phrase" whose receiving
    /// operand is that record, so its image is the landed value in the formal's own representation
    /// (<paramref name="formal"/>), never the argument's digit run under an unsigned profile, which
    /// would lose the sign of <c>-12.34</c>. <paramref name="formal"/> is null only for a formal with no
    /// numeric description, which takes the argument's own image.</para></summary>
    internal static ManagedPointer<string> TextValue(CobolArg[] args, int i, int width, NumProfile? formal, int formalScale,
        GroupAtom[]? groupAtoms, Func<string> unbound)
    {
        if (!ArgumentAdoption.Present(args, i)) return ArgumentAdoption.OmittedText(unbound);
        // A variable-length group argument into a fixed-length GROUP formal BY CONTENT: §2023:14.8.2.2
        // rule 2's MOVE, which §2023:14.9.25.4 GR9 performs through the same correspondence (§2023:8.5.1.12.3 sentence 3).
        if (args[i].Carrier is ManagedPointer<CobolVarGroup> vp && GroupArgumentAdapter.VariableToFixedPair(args[i], groupAtoms, width) is { } pair)
            return ManagedPointer<string>.Cell(VarGroupConversion.ToImage(vp.Value ?? CobolVarGroup.Empty, pair.Argument, pair.Formal, width));
        if (formal is { } f)
        {
            string? image = NumericLanding.IsFloatFormal(f)
                ? NumericLanding.LandFloat(args[i], f, checking: false) is { } dv ? NumericImage.FormatImageFloat(dv, f) : null
                : NumericLanding.LandScalar(args[i], f, formalScale, checking: false) is { } v ? NumericImage.FormatImage(v, f) : null;
            return image is null
                ? ArgumentAdoption.Unreadable<string>(args, i, "a BY VALUE numeric formal")
                : ManagedPointer<string>.Cell(CobolString.Store(image, width));
        }
        return args[i].Carrier switch
        {
            ManagedPointer<string> sp => ManagedPointer<string>.Cell(CobolString.Store(sp.Value, width)),
            { } np when args[i].Num is { } d && NumericCell.Image(np, d) is { } img =>
                ManagedPointer<string>.Cell(CobolString.Store(img, width)),
            _ => ArgumentAdoption.Unreadable<string>(args, i, $"a BY VALUE character formal of {width} position(s)"),
        };
    }

    /// <summary>Adapt argument <paramref name="i"/> to a DYNAMIC LENGTH formal (ISO §2023:13.18.19).
    /// It is the third length regime beside the fixed window and ANY LENGTH's activation-fixed one. It cannot take
    /// <see cref="Text"/> at its PICTURE length, which §2023:13.18.19.3 SR1 pins at exactly one symbol.
    /// <para>The view is the caller's FULL string, and a store carries §2023:8.5.1.10.4's dynamic-length semantics
    /// through the one store helper: the new content replaces the old, the new length is the sending length,
    /// never padded, minimum zero (§2023:13.18.19.4 GR1), truncated on the right at <paramref name="limit"/>
    /// (the item's §2023:8.5.1.10.1 maximum size, GR2's LIMIT phrase bounded by the implementor maximum).</para>
    /// <para>BY REFERENCE this is §2023:14.2.3 GR8's shared storage area, so the varying length is the caller's item
    /// varying. BY CONTENT / BY VALUE the caller already snapshotted the argument into a detached cell, and
    /// §2023:14.2.3 GR9's second regime describes exactly this record ("a dynamic-length elementary item of the
    /// same category and described with the same dynamic-length-structure-name as the formal parameter") with
    /// the argument moved into it, which is what the full-string view plus the dynamic store performs.</para>
    /// </summary>
    internal static ManagedPointer<string> DynText(CobolArg[] args, int i, int limit)
    {
        if (!ArgumentAdoption.Present(args, i)) return ArgumentAdoption.Omitted<string>();
        return args[i].Carrier switch
        {
            ManagedPointer<string> sp => TextViews.Dynamic(sp, limit),
            // A numeric carrier reaching a dynamic-length formal is not a crossing to invent: §2023:14.8.2.3.2
            // rule 2 requires the same DYNAMIC LENGTH and PICTURE clauses BY REFERENCE, and §2023:14.8.2.3.3's MOVE
            // rules give a numeric sender an alphanumeric receiver only through its digit image, which is a
            // fixed width and so contradicts the receiver's varying one. It fails the activation (ArgumentAdoption.Unreadable).
            _ => ArgumentAdoption.Unreadable<string>(args, i, "a dynamic-length formal"),
        };
    }
}
