// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Values.Numeric;

namespace WiseOwl.Cobol.Runtime.Control;

/// <summary>The COMPUTE of ISO §2023:14.2.3 GR9 and GR10: the value of a numeric argument landed into a record of the formal's
/// description. The activating element, the activation boundary (<see cref="CarrierLanding{T}"/>) and the activated element's
/// adapters all land through it, so no lane can answer differently.</summary>
internal static class NumericLanding
{
    /// <summary>The one NUMERIC landing of this ABI (ISO §2023:14.2.3 GR9/GR10): the crossing IS "a COMPUTE statement without the ROUNDED phrase" whose
    /// receiving operand is a data item of the formal's description, so it is that statement's store (<see cref="FixedPointStore"/>) with TRUNCATION. GR11 resolves
    /// every reference to the formal through the same linkage description, so the GR8 aliasing view owes the identical landing, one value at a time, rather than a raw
    /// reinterpretation of the caller's bits.
    /// <para><paramref name="checking"/> selects §2023:14.7.5's no-phrase rule 4 (EC-SIZE-TRUNCATION raises) in place of the unchecked landing (docs/conformance DOC-A.1-70).
    /// It is the activating element's state and only <see cref="LandForFormal"/> sets it: GR9 and GR10 say the allocated record is "allocated by the
    /// activating runtime element during the process of initiating the activation", so that element performs the COMPUTE and its declaratives see the raise.</para></summary>
    private static Int128 Land(Int128 unscaled, int fromScale, in NumProfile receiver, bool checking) =>
        checking ? FixedPointStore.StoreOrRaise(unscaled, fromScale, receiver) : FixedPointStore.Store(unscaled, fromScale, receiver);

    /// <summary>The unsigned 16-byte container's lane of <see cref="Land(Int128, int, in NumProfile, bool)"/>, whose values reach 2^128 − 1.</summary>
    private static Int128 Land(UInt128 magnitude, int fromScale, in NumProfile receiver, bool checking) =>
        checking ? FixedPointStore.StoreUOrRaise(magnitude, fromScale, receiver) : FixedPointStore.StoreU(magnitude, fromScale, receiver);

    /// <summary>The binary64 lane of <see cref="Land(Int128, int, in NumProfile, bool)"/>.</summary>
    private static Int128 Land(double value, FloatKind kind, in NumProfile receiver, bool checking) =>
        checking ? FixedPointStore.StoreRealOrRaise(value, kind, receiver, CobolRounding.Truncation) : FixedPointStore.StoreReal(value, kind, receiver, CobolRounding.Truncation);

    /// <summary>The value of one argument landed into a record of the formal's description (ISO §2023:14.2.3
    /// GR9/GR10's "COMPUTE statement without the ROUNDED phrase"), or null when the carrier is outside this
    /// ABI's numeric vocabulary: the drift boundary <c>CallAbiNumericCarrierDriftTests</c> pins, which the
    /// callers turn into a failed activation (<see cref="ArgumentAdoption.Unreadable{T}"/>) rather than a reinterpretation of storage.
    /// <para>The sending operand is the value the activating element states for that COMPUTE (<see cref="CobolArg.ComputeSent"/>), and the carrier's where it states none.</para>
    /// <para>One scalar landing for both sides of the boundary. The activating side
    /// (<see cref="LandForFormal"/>, which is where GR9/GR10 put the COMPUTE whenever the formal's description
    /// is knowable there) and the activated side (<see cref="NumericArgumentAdapter.NumValue"/>, the residual landing for a crossing
    /// whose formal the caller could not know) are the same carrier arms and the same
    /// <see cref="Land(Int128, int, in NumProfile, bool)"/>; only <paramref name="checking"/> differs.</para></summary>
    internal static Int128? LandScalar(in CobolArg argument, in NumProfile formal, bool checking)
    {
        CobolArg a = SentTo(argument, formal);
        return a.ComputeSent is { } sent ? checking ? FixedPointStore.StoreOrRaise(sent.Value, formal) : FixedPointStore.Store(sent.Value, formal)
        : a.Carrier switch
        {
            // §2023:14.2.3 GR10's COMPUTE from the float lane: the value lands at the formal's scale and
            // truncates, exactly what an un-ROUNDED COMPUTE does.
            { } rp when NumericCell.ReadReal(rp) is { } rv => Land(rv, a.RealKind, formal, checking),
            ManagedPointer<UInt128> up => Land(up.Value, a.Scale, formal, checking),
            { } np when NumericCell.ReadUnscaled(np) is { } nv => Land(nv, a.Scale, formal, checking),
            // An image-carried numeric argument (a redefined item, a window on shared storage) is the COMPUTE's sending
            // operand, so its value is its carrier read through its own description: decoding it
            // through the formal's profile would read the argument's sign and scale as if they were the formal's. The
            // carrier is the item's storage image (`BoundaryImages.BoundaryImage`), so the decode is
            // the record-image codec's, of every byte form: a float one on its own lane.
            // A CHARACTER argument has no numeric description of its own: its storage decodes through the
            // formal's (for a zoned formal the DISPLAY decode, the same reading Num's GR8 view takes), and only the
            // capacity conformance remains.
            ManagedPointer<string> sp => LandImage(sp.Value, a.Num is { ByteForm: not NumericByteForm.None } own ? own : formal, formal, checking),
            _ => null,
        };
    }

    /// <summary>The argument the COMPUTE of the crossing sends to <paramref name="formal"/>: the one its usage's arithmetic gives (<see cref="CobolArg.NativeSent"/>), formed for its
    /// kind (<see cref="CobolArg.FloatSent"/>).</summary>
    private static CobolArg SentTo(in CobolArg argument, in NumProfile formal)
    {
        CobolArg sent = argument.NativeSent is { } native && formal.IsNativeUsage ? native.Value : argument;
        return sent.FloatSent is { } real && IsFloatFormal(formal) ? real.Value : sent;
    }

    /// <summary>The value of a storage image, decoded through the description <paramref name="described"/>, landed into a record of the formal's.</summary>
    internal static Int128 LandImage(string image, in NumProfile described, in NumProfile formal, bool checking) =>
        IsFloatFormal(described) ? Land(NumericImage.ParseImageFloat(image, described), described.FloatKind, formal, checking)
        : described.ImageExceedsInt128 ? Land(NumericImage.ParseImageU128(image, described), described.FractionScale, formal, checking)
        : Land(NumericImage.ParseImage(image, described), described.FractionScale, formal, checking);

    /// <summary>The write half of the GR8 view: the value the activated element stored in the formal, landed into the caller's item of the description
    /// <paramref name="item"/> as any store of it does.</summary>
    internal static Int128 LandBack(ManagedPointer formalCell, FloatKind kind, int formalScale, in NumProfile item) => formalCell switch
    {
        { } rp when NumericCell.ReadReal(rp) is { } rv => Land(rv, kind, item, checking: false),
        ManagedPointer<UInt128> up => Land(up.Value, formalScale, item, checking: false),
        _ => Land(NumericCell.ReadUnscaled(formalCell)!.Value, formalScale, item, checking: false),
    };

    /// <summary>True when <paramref name="formal"/> describes a floating-point item: the test that sends a crossing
    /// to the float lane (<see cref="LandFloat"/>) instead of the fixed-point one (<see cref="LandScalar"/>).
    /// One spelling for every arm of this ABI that has a fixed-point and a float landing.</summary>
    internal static bool IsFloatFormal(in NumProfile formal) =>
        formal.ByteForm is NumericByteForm.Ieee32 or NumericByteForm.Ieee64;

    /// <summary>The one float landing of this ABI: §2023:14.2.3 GR9/GR10's "COMPUTE statement without the ROUNDED
    /// phrase" when the receiving record is floating-point, the float twin of
    /// <see cref="LandScalar"/>. The sending operand is landed by <see cref="FloatResultant"/>, the one transfer of
    /// an arithmetic value into a float resultant identifier: implied TRUNCATION (§2023:14.7.4.3 GR10, the value
    /// nearer to zero), a fixed-point sender converted exactly in one rounding (never through a binary64 first, so a
    /// binary32 formal takes no double rounding), and a value past the format's range the §2023:14.7.5
    /// case-3 size error. <paramref name="checking"/> selects the disposition as <see cref="LandScalar"/>'s does:
    /// EC-SIZE-TRUNCATION raises (<see cref="CobolSizeError.FloatTruncation"/>) on the activating side when
    /// enabled (with <paramref name="underflowIsSizeError"/>, for a nonzero value the formal would hold as zero too), and the no-phrase unchecked landing stands otherwise (docs/conformance DOC-A.1-70). Null when the
    /// carrier is outside the numeric vocabulary. The landed binary64 is exact in a binary32 formal's carrier.</summary>
    internal static double? LandFloat(in CobolArg argument, in NumProfile formal, bool checking, bool underflowIsSizeError = false)
    {
        CobolArg a = SentTo(argument, formal);
        bool single = formal.ByteForm is NumericByteForm.Ieee32;
        const CobolRounding Mode = CobolRounding.Truncation;   // "without the ROUNDED phrase"
        double Real(double v) => checking ? FloatResultant.FromRealOrRaise(v, Mode, single, underflowIsSizeError) : FloatResultant.FromReal(v, Mode, single);
        double Scaled(Int128 u, int scale) =>
            checking ? FloatResultant.FromScaledOrRaise(u, scale, Mode, single, underflowIsSizeError) : FloatResultant.FromScaled(u, scale, Mode, single);
        double Unsigned(UInt128 u, int scale) =>
            checking ? FloatResultant.FromUnsignedScaledOrRaise(u, scale, Mode, single, underflowIsSizeError) : FloatResultant.FromUnsignedScaled(u, scale, Mode, single);
        if (a.ComputeSent is { } sent)
            return checking ? FloatResultant.FromExactOrRaise(sent.Value, Mode, single, underflowIsSizeError) : FloatResultant.FromExact(sent.Value, Mode, single);
        return a.Carrier switch
        {
            { } rp when NumericCell.ReadReal(rp) is { } rv => Real(rv),
            // The 16-byte unsigned container reaches 2^128 − 1, past every signed carrier: its own lane.
            ManagedPointer<UInt128> up => Unsigned(up.Value, a.Scale),
            { } np when NumericCell.ReadUnscaled(np) is { } nv => Scaled(nv, a.Scale),
            // An image-carried argument's carrier is its storage image: the float lane's IEEE bytes
            // or a fixed-point record image, each through the record-image codec under its own description.
            ManagedPointer<string> sp when a.Num is { ByteForm: NumericByteForm.Ieee32 or NumericByteForm.Ieee64 } fd =>
                Real(NumericImage.ParseImageFloat(sp.Value, fd)),
            ManagedPointer<string> sp when a.Num is { ImageExceedsInt128: true } ud => Unsigned(NumericImage.ParseImageU128(sp.Value, ud), ud.FractionScale),
            ManagedPointer<string> sp when a.Num is { ByteForm: not NumericByteForm.None } d =>
                Scaled(NumericImage.ParseImage(sp.Value, d), d.FractionScale),
            // A CHARACTER argument has no numeric description of its own: its storage reads as the formal's.
            ManagedPointer<string> sp => Real(NumericImage.ParseImageFloat(sp.Value, formal)),
            _ => null,
        };
    }

    /// <summary>The activating element's §2023:14.2.3 GR9/GR10 crossing: the caller-side half of
    /// this ABI's numeric landing, emitted by <c>CallArgumentRenderer.LandedForFormal</c> around the argument carrier it
    /// builds, for every BY CONTENT / BY VALUE argument whose corresponding formal parameter is a
    /// numeric item known at the CALL site.
    /// <para>Why the caller and not the callee. GR9 and GR10 both say the allocated record is "allocated by the
    /// activating runtime element during the process of initiating the activation", and it is the activating
    /// element that supplies the COMPUTE's sending operand, so every consequence of that COMPUTE is the
    /// activating element's: its <c>&gt;&gt;TURN EC-SIZE CHECKING</c> state decides whether a §2023:14.7.5 case-3
    /// overflow raises (enablement is a property of a compilation group, §2023:14.6.13.1.1), its USE declaratives
    /// are the ones §2023:14.6.13.1.3 selects over, and §2023:14.9.4.4 GR3g transfers control to the called program only
    /// "if a fatal exception condition has not been raised", which a landing performed after the transfer cannot
    /// honour. A landing run callee-side would let an argument that overflowed the
    /// formal's description under checking arrive as DOC-A.1-70's low-order digits with no raise at all.</para>
    /// <para>When the caller cannot. GR9's first branch (a program with no program-specifier in
    /// the activating element's REPOSITORY paragraph and no NESTED phrase) allocates a record "of the same length
    /// as the argument" and moves it "without conversion", so there is no COMPUTE. A COMPUTE crossing whose formal
    /// the call site cannot know (a program-prototype whose details §2023:12.3.8.4 GR10c takes from the external
    /// repository, a CALL by data-name or through a program-pointer that reaches a program the element has a
    /// program-specifier for) is landed by this same method at the activation boundary, through the formal's
    /// registered carrier (<see cref="BoundaryItem.Land"/>, <see cref="CarrierLanding{T}"/>). <see cref="NumericArgumentAdapter.NumValue"/>
    /// and <see cref="NumericArgumentAdapter.Num"/> keep their own landing for a non-COBOL activator, and for an already-landed argument
    /// it is the identity: the carrier is the formal's, at the formal's scale, within the formal's capacity.</para>
    /// <para><paramref name="checking"/> is the CALL statement's own TURN state (decided at compile time on the
    /// compile-time lane, the same kernel selection the arithmetic store makes, and stated by the site on the
    /// activation-boundary lane), so a unit with checking off keeps the low-order digits without raising.</para></summary>
    /// <typeparam name="T">The formal's carrier (<c>PicInfo.Carrier</c>), so the callee's own adapter sees a
    /// same-carrier same-scale argument and aliases it (§2023:14.2.3 GR9's "treated … as if it were passed by
    /// reference") rather than converting it a second time.</typeparam>
    internal static CobolArg LandForFormal<T>(CobolArg arg, NumProfile formal, int formalScale, bool checking, bool underflowIsSizeError)
        where T : struct, System.Numerics.INumberBase<T>
    {
        // OMITTED (§2023:14.9.4.4 GR11): there is no argument to be the COMPUTE's sending operand.
        if (arg.Carrier.IsNull) return arg;
        // A floating-point formal is the same COMPUTE on the float lane: the landed value is a
        // binary64 that is exact in the formal's own carrier, never an Int128 through a zero-digit profile.
        if (IsFloatFormal(formal))
        {
            if (LandFloat(arg, formal, checking, underflowIsSizeError) is not { } fv) return arg;
            T floatLanded = T.CreateTruncating(fv);
            return arg.Carrier is ManagedPointer<T> sameFloat && sameFloat.Value == floatLanded
                ? arg with { Num = formal, ComputeSent = null, NativeSent = null, FloatSent = null }
                : arg with { Carrier = ManagedPointer<T>.Cell(floatLanded), Num = formal, ComputeSent = null, NativeSent = null, FloatSent = null };
        }
        // A carrier outside the numeric vocabulary (a variable-length group, an object/pointer handle) is not a
        // numeric crossing to land: it reaches the callee unchanged and takes that side's own arm.
        if (LandScalar(arg, formal, checking) is not { } v) return arg;
        T landed = T.CreateTruncating(v);
        // The allocated record is the argument from here on (GR9's last sentence), so the meta the ABI carries
        // becomes the record's own description, which is what makes the callee-side landing the identity.
        // The conforming case, same carrier, same scale, inside the formal's capacity, keeps the cell the
        // activating element has already allocated (the BY CONTENT / BY VALUE snapshot this CALL site built),
        // because the COMPUTE is the identity over it and a second cell would be pure garbage on the call path.
        // CobolArg is a readonly record struct, so the meta update itself allocates nothing either way.
        // The meta is the formal's whole description, sign and byte form included: an image-carried formal
        // reads the landed record through it.
        if (arg.Carrier is ManagedPointer<T> same && arg.Scale == formalScale && same.Value == landed)
            return arg with { Num = formal, ComputeSent = null, NativeSent = null, FloatSent = null };
        return arg with { Carrier = ManagedPointer<T>.Cell(landed), Num = formal, ComputeSent = null, NativeSent = null, FloatSent = null };
    }
}
