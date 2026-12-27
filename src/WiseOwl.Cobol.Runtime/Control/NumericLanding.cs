// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime;

/// <summary>The COMPUTE of ISO §2023:14.2.3 GR9 and GR10: the value of a numeric argument landed into a record of the formal's
/// description. The activating element, the activation boundary (<see cref="CarrierLanding{T}"/>) and the activated element's
/// adapters all land through it, so no lane can answer differently.</summary>
internal static class NumericLanding
{
    /// <summary>The one NUMERIC landing of this ABI (ISO §2023:14.2.3 GR9/GR10). Every numeric arm
    /// below reaches its receiving side through this: the crossing IS "a COMPUTE statement without the ROUNDED
    /// phrase" whose receiving operand is a data item of the formal's description (GR9's prototyped/NESTED
    /// branch, GR10's allocated record), and GR11 resolves every reference to the formal through that same
    /// linkage description, so the GR8 aliasing view owes the identical landing, one value at a time, rather
    /// than a raw reinterpretation of the caller's bits.
    /// <para>The landing has two halves and both are necessary. (1) The scale alignment widens with store
    /// semantics (<see cref="CobolNum.RescaleStoreCap"/>): §2023:14.7.5 case 3's overflow "after radix point
    /// alignment" is a receiver overflow, and with no SIZE ERROR phrase and checking off its documented
    /// disposition is the result's low-order digits (docs/conformance DOC-A.1-70), never the binary two's
    /// complement of an intermediate, which is not any rule. <c>BY CONTENT 1000000000000000000000000000000</c>
    /// into a <c>PIC S9(9)V9(9)</c> formal would arrive as 873995514.006732800 were the unchecked
    /// <c>Rescale</c> to form 10^39 and wrap. (2) The digit-capacity conformance
    /// (<see cref="FixedPointStore.Store"/>) then reduces to the formal's picture, without it the
    /// <c>T.CreateTruncating</c> below is itself a BINARY truncation to the carrier, so an 18-digit argument
    /// viewed through a <c>PIC S9(4)V99</c> formal would arrive as −9838.16 where the low-order digits are 5678.00.</para></summary>
    /// <remarks><paramref name="toScale"/> is the emitted formal's <c>PicInfo.Scale</c> and
    /// <paramref name="receiver"/> is the profile emitted from the same <c>PicInfo</c>, whose
    /// <c>FractionDigits</c> is that same <c>Scale</c> (<c>PicInfo.ProfileValues</c>), so
    /// <see cref="FixedPointStore.Store"/>'s own internal rescale is the identity here and cannot re-introduce an
    /// unchecked widening behind this one. Keep them emitted from one <c>PicInfo</c>.</remarks>
    internal static Int128 Land(Int128 unscaled, int fromScale, int toScale, in NumProfile receiver) =>
        FixedPointStore.Store(CobolNum.RescaleStoreCap(unscaled, fromScale, toScale, CobolRounding.Truncation),
                       toScale, receiver, CobolRounding.Truncation);

    /// <summary>The binary64 lane of <see cref="Land(Int128, int, int, in NumProfile)"/>: the quantization to
    /// the receiving description's scale happens here, and past the <c>Int128</c> carrier
    /// <see cref="CobolFloat.ToScaledUnchecked"/> keeps supplying the value's low-order digits
    /// for the same <see cref="FixedPointStore.Store"/> to reduce to the picture.</summary>
    internal static Int128 Land(double value, int toScale, in NumProfile receiver) =>
        FixedPointStore.Store(CobolFloat.ToScaledUnchecked(value, toScale, CobolRounding.Truncation),
                       toScale, receiver, CobolRounding.Truncation);

    /// <summary>The EC-SIZE-checked twin of <see cref="Land(Int128, int, int, in NumProfile)"/>: the same
    /// §2023:14.2.3 GR9/GR10 COMPUTE, with §2023:14.7.5's no-phrase rule 4 in force instead of DOC-A.1-70's low-order
    /// digits. It exists only on the activating side (<see cref="LandForFormal"/>): the
    /// crossing's COMPUTE is performed by the activating runtime element (GR9/GR10 say the allocated record is
    /// "allocated by the activating runtime element during the process of initiating the activation") so the
    /// checking state that decides between the two dispositions is the activating element's, and so are the
    /// declaratives that see the raise. <c>toScale</c> is not a parameter here because it can only ever be
    /// <c>receiver.FractionScale</c> (the remark on the unchecked overload), and
    /// <see cref="FixedPointStore.StoreOrRaise(Int128, int, in NumProfile, CobolRounding)"/> reads it from the
    /// profile, so the checked landing cannot be handed a scale the capacity check disagrees with.</summary>
    private static Int128 LandChecked(Int128 unscaled, int fromScale, in NumProfile receiver) =>
        FixedPointStore.StoreOrRaise(unscaled, fromScale, receiver, CobolRounding.Truncation);

    /// <summary>The binary64 lane of <see cref="LandChecked(Int128, int, in NumProfile)"/>. The quantizer is
    /// <see cref="CobolFloat.ToScaled"/>, not the unchecked twin: past the <c>Int128</c> carrier
    /// <c>ToScaledUnchecked</c> hands back the value's low-order digits, which is the
    /// checking-off disposition and would pass the capacity test as a small value, the §2023:14.7.5 case-3 fact is
    /// about the algebraic result, so the checked lane takes the landing that raises past the carrier
    /// (never a saturated sentinel, which a 16-byte COMP-5 formal would accept).</summary>
    private static Int128 LandChecked(double value, int toScale, in NumProfile receiver) =>
        FixedPointStore.StoreOrRaise(CobolFloat.ToScaled(value, toScale, CobolRounding.Truncation),
                              toScale, receiver, CobolRounding.Truncation);

    /// <summary>The value of one argument landed into a record of the formal's description (ISO §2023:14.2.3
    /// GR9/GR10's "COMPUTE statement without the ROUNDED phrase"), or null when the carrier is outside this
    /// ABI's numeric vocabulary: the drift boundary <c>CallAbiNumericCarrierDriftTests</c> pins, which the
    /// callers turn into a failed activation (<see cref="ArgumentAdoption.Unreadable{T}"/>) rather than a reinterpretation of storage.
    /// <para>One scalar landing for both sides of the boundary. The activating side
    /// (<see cref="LandForFormal"/>, which is where GR9/GR10 put the COMPUTE whenever the formal's description
    /// is knowable there) and the activated side (<see cref="NumericArgumentAdapter.NumValue"/>, the residual landing for a crossing
    /// whose formal the caller could not know) are the same three carrier arms and the same
    /// <see cref="Land(Int128, int, int, in NumProfile)"/>; only <paramref name="checking"/> differs.</para></summary>
    internal static Int128? LandScalar(in CobolArg a, in NumProfile formal, int formalScale, bool checking) =>
        a.Carrier switch
        {
            // §2023:14.2.3 GR10's COMPUTE from the float lane: the quantization to the formal's
            // scale happens at the receiver and truncates, exactly what an un-ROUNDED COMPUTE does.
            { } rp when NumericCell.ReadDecimalSource(rp) is { } rv =>
                checking ? LandChecked(rv, formalScale, formal) : Land(rv, formalScale, formal),
            { } np when NumericCell.ReadUnscaled(np) is { } nv =>
                checking ? LandChecked(nv, a.Scale, formal) : Land(nv, a.Scale, formalScale, formal),
            // An image-carried numeric argument (a redefined item, a window on shared storage) is the COMPUTE's sending
            // operand, so its value is its carrier read through its own description: decoding it
            // through the formal's profile would read the argument's sign and scale as if they were the formal's. The
            // carrier is the item's storage image (`BoundaryImages.BoundaryImage`), so the decode is
            // the record-image codec's, of every byte form: a float one on its own lane.
            ManagedPointer<string> sp when a.Num is { ByteForm: NumericByteForm.Ieee32 or NumericByteForm.Ieee64 } fd =>
                checking ? LandChecked(DecimalSourceOf(sp.Value, fd), formalScale, formal)
                         : Land(DecimalSourceOf(sp.Value, fd), formalScale, formal),
            ManagedPointer<string> sp when a.Num is { ByteForm: not NumericByteForm.None } d =>
                checking ? LandChecked(NumericImage.ParseImage(sp.Value, d), d.FractionScale, formal)
                         : Land(NumericImage.ParseImage(sp.Value, d), d.FractionScale, formalScale, formal),
            // A CHARACTER argument has no numeric description of its own: its storage decodes through the
            // formal's (the record-image codec, for a zoned formal the DISPLAY decode, the same
            // reading Num's GR8 view takes); the rescale is then the identity and only the capacity conformance
            // remains.
            ManagedPointer<string> sp =>
                checking ? LandChecked(NumericImage.ParseImage(sp.Value, formal), formalScale, formal)
                         : Land(NumericImage.ParseImage(sp.Value, formal), formalScale, formalScale, formal),
            _ => null,
        };

    /// <summary>The value of a floating-point item's storage image, for a conversion to decimal (<see cref="CobolFloat.DecimalOfSingle"/>).</summary>
    private static double DecimalSourceOf(string image, in NumProfile description)
    {
        double value = NumericImage.ParseImageFloat(image, description);
        return description.ByteForm is NumericByteForm.Ieee32 ? CobolFloat.DecimalOfSingle(value) : value;
    }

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
    internal static double? LandFloat(in CobolArg a, in NumProfile formal, bool checking, bool underflowIsSizeError = false)
    {
        bool single = formal.ByteForm is NumericByteForm.Ieee32;
        const CobolRounding Mode = CobolRounding.Truncation;   // "without the ROUNDED phrase"
        double Real(double v) => checking ? FloatResultant.FromRealOrRaise(v, Mode, single, underflowIsSizeError) : FloatResultant.FromReal(v, Mode, single);
        double Scaled(Int128 u, int scale) =>
            checking ? FloatResultant.FromScaledOrRaise(u, scale, Mode, single, underflowIsSizeError) : FloatResultant.FromScaled(u, scale, Mode, single);
        return a.Carrier switch
        {
            { } rp when NumericCell.ReadReal(rp) is { } rv => Real(rv),
            // The 16-byte unsigned container reaches 2^128 − 1, past every signed carrier: its own lane.
            ManagedPointer<UInt128> up => checking
                ? FloatResultant.FromUnsignedScaledOrRaise(up.Value, a.Scale, Mode, single, underflowIsSizeError)
                : FloatResultant.FromUnsignedScaled(up.Value, a.Scale, Mode, single),
            { } np when NumericCell.ReadUnscaled(np) is { } nv => Scaled(nv, a.Scale),
            // An image-carried argument's carrier is its storage image: the float lane's IEEE bytes
            // or a fixed-point record image, each through the record-image codec under its own description.
            ManagedPointer<string> sp when a.Num is { ByteForm: NumericByteForm.Ieee32 or NumericByteForm.Ieee64 } fd =>
                Real(NumericImage.ParseImageFloat(sp.Value, fd)),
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
                ? arg with { Num = formal }
                : arg with { Carrier = ManagedPointer<T>.Cell(floatLanded), Num = formal };
        }
        // A carrier outside the numeric vocabulary (a variable-length group, an object/pointer handle) is not a
        // numeric crossing to land: it reaches the callee unchanged and takes that side's own arm.
        if (LandScalar(arg, formal, formalScale, checking) is not { } v) return arg;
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
            return arg with { Num = formal };
        return arg with { Carrier = ManagedPointer<T>.Cell(landed), Num = formal };
    }
}
