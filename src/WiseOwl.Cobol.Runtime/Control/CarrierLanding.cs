// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Values.Numeric;

namespace WiseOwl.Cobol.Runtime.Control;

/// <summary>
/// The formal, as the run time needs it to fill the record an argument crosses into. ISO §2023:14.2.3
/// GR9 allocates, for "a program for which there is a program-specifier in the REPOSITORY paragraph of the activating
/// runtime element", "a data item with the same description and the same number of bytes as the formal parameter" and
/// fills it by "a COMPUTE statement without the ROUNDED phrase" if the formal is numeric and by "otherwise, a MOVE
/// statement"; GR10 does the COMPUTE for BY VALUE on every lane. When the activating element holds no signature of the
/// activated program (a CALL by data-name, a CALL through a program-pointer, a program-prototype whose details §2023:12.3.8.4
/// GR10 c) takes from the external repository, which includes a program defined later in the same compilation group) only
/// the activated unit knows the formal, so it registers one of these for each formal the crossing converts into, and the
/// activation boundary fills the record through it, the fill the activating element performs at compile time when it
/// knows the formal: <see cref="CarrierLanding{T}"/> for a numeric formal and <see cref="MoveLanding"/> for a non-numeric
/// elementary one. Each is stateless or holds only compiled code, so registering it allocates nothing per activation.
/// </summary>
[GeneratedCodeCallable]
public abstract class CarrierLanding
{
    private protected CarrierLanding() { }

    /// <summary>Fill a record of the formal's description from <paramref name="arg"/>; <paramref name="formal"/> is the
    /// formal's numeric profile (<see cref="BoundaryItem.Num"/>), null for a non-numeric formal.</summary>
    /// <param name="arg">The argument as the activating element passes it.</param>
    /// <param name="formal">The formal's numeric profile.</param>
    /// <param name="checking">Whether checking for EC-SIZE-TRUNCATION is on at the CALL.</param>
    public abstract CobolArg Land(in CobolArg arg, NumProfile? formal, bool checking);
}

/// <summary>The <see cref="CarrierLanding"/> of a numeric formal whose CLR carrier is <typeparamref name="T"/> (the
/// compiler's <c>PicInfo.Carrier</c>, the same type argument the compile-time landing is emitted with). Its stateless
/// instances per carrier type are <see cref="Instance"/> and <see cref="UnderflowChecked"/>.</summary>
[GeneratedCodeCallable]
public sealed class CarrierLanding<T> : CarrierLanding where T : struct, System.Numerics.INumberBase<T>
{
    /// <summary>The one instance per carrier type.</summary>
    [GeneratedCodeCallable]
    public static readonly CarrierLanding<T> Instance = new(underflowIsSizeError: false);

    /// <summary>The instance of a floating-point formal for which a nonzero argument it would hold as zero is the size error
    /// condition of the crossing's COMPUTE (§2014:14.7.4 no-phrase rules 5 and 6; the compiler's <c>FloatUnderflow</c>).</summary>
    [GeneratedCodeCallable]
    public static readonly CarrierLanding<T> UnderflowChecked = new(underflowIsSizeError: true);

    private readonly bool underflowIsSizeError;

    private CarrierLanding(bool underflowIsSizeError) => this.underflowIsSizeError = underflowIsSizeError;

    /// <inheritdoc/>
    /// <remarks>The formal's scale is its profile's <see cref="NumProfile.FractionScale"/>: the compiler emits the profile
    /// from the formal's <c>PicInfo</c>, whose <c>FractionDigits</c> is its <c>Scale</c> (the remark on
    /// <c>NumericLanding.Land</c>), so the rescale target and the capacity discipline cannot disagree. A formal that
    /// states no profile has no COMPUTE to perform.</remarks>
    public override CobolArg Land(in CobolArg arg, NumProfile? formal, bool checking) =>
        formal is { } f ? NumericLanding.LandForFormal<T>(arg, f, f.FractionScale, checking, underflowIsSizeError) : arg;
}
