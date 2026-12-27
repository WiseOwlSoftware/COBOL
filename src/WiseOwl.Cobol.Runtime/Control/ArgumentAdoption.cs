// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Values;

namespace WiseOwl.Cobol.Runtime.Control;

/// <summary>What every argument adapter answers the same way while the activated element adopts its formal parameters: whether the
/// argument was supplied, the carrier of one that was not, and the failure of an activation whose argument the formal cannot read.
/// <para>Two different failures, two different answers. A missing / OMITTED argument yields the
/// omitted carrier (<see cref="Omitted{T}"/>): §2023:14.9.4.4 GR11 makes the omitted-argument condition true, and a
/// reference reads the type's benign empty value, the GR12 raise is the reference's, through
/// <see cref="OmittedFormal"/>, never the carrier's. A supplied argument whose carrier the formal's adapter cannot read is not omitted, it is a
/// violation of the §2023:14.8.2 conformance rules, and §2023:14.9.4.4 GR3d answers it with "the program call is not successful"
/// (EC-PROGRAM-ARG-MISMATCH): <see cref="Unreadable{T}"/> fails the activation loud, never a silent zero
/// indistinguishable from an omitted argument.</para></summary>
internal static class ArgumentAdoption
{
    /// <summary>True when argument <paramref name="i"/> was supplied and is not OMITTED (ISO §2023:14.9.4.4 GR11,
    /// the omitted-argument condition is the negation of this).</summary>
    internal static bool Present(CobolArg[] args, int i) => i < args.Length && !args[i].Carrier.IsNull;

    /// <summary>A copy of <paramref name="args"/> whose argument <paramref name="i"/> crosses as the character cell
    /// <paramref name="carrier"/>, with no numeric description: the caller's own array is never written (an argument array
    /// can outlive the activation, and the activating element may read it again).</summary>
    internal static CobolArg[] WithCarrier(CobolArg[] args, int i, ManagedPointer<string> carrier)
    {
        var copy = (CobolArg[])args.Clone();
        copy[i] = args[i] with { Carrier = carrier, Num = null };
        return copy;
    }

    /// <summary>A supplied argument the formal cannot read, never the omitted carrier. Every
    /// adapter's type switch ends here once its readable arms are exhausted: the argument's carrier is outside the
    /// shapes the formal's crossing form can take, which only a pairing that violates §2023:14.8.2's conformance rules
    /// (or a compiler defect) produces. §2023:14.9.4.4 GR3d: "If a violation of these rules is detected, the
    /// EC-PROGRAM-ARG-MISMATCH exception condition is set to exist if checking for it is enabled in both the
    /// activated program and activating runtime element, the program call is not successful", so this is an
    /// activation failure, raised while the activated element adopts its formals and before any of its
    /// statements runs. It rides the same <see cref="CobolCallException"/> the GR3d argument-count check and
    /// the RETURNING delivery (<see cref="ReturningDelivery.Undeliverable"/>) use (one EC-PROGRAM-ARG-MISMATCH mechanism) marked
    /// <see cref="CobolCallException.RaisedAtAdoption"/> so the activation boundary keeps it attributable to this
    /// CALL's GR3h rather than marking it as a condition propagated from the called program (GR3i).
    /// <para>No switch falls to <see cref="Omitted{T}"/>, whose read answers <c>default</c>: a
    /// supplied argument would read as zero, silently, indistinguishable from an omitted one.</para></summary>
    internal static ManagedPointer<T> Unreadable<T>(CobolArg[] args, int position, string formal) =>
        throw new CobolCallException(
            $"CALL argument #{position + 1}: its carrier ({args[position].Carrier.GetType().Name}) cannot be read "
            + $"through {formal} — the argument and the formal parameter do not conform (ISO §2023:14.8.2 via "
            + "§2023:14.9.4.4 GR3d — EC-PROGRAM-ARG-MISMATCH)",
            "EC-PROGRAM-ARG-MISMATCH") { RaisedAtAdoption = true };

    /// <summary>The omitted carrier of a fixed-length character-image formal: <see cref="Omitted{T}"/>'s
    /// contract (IsNull true, stores ignored, nothing raised) with reads answering the formal's own unbound value
    /// (<paramref name="unbound"/>, composed once) rather than the empty string, so an omitted formal reads what the
    /// same formal reads unbound at the main-program entry and what an omitted AREA formal's fresh cell holds.</summary>
    internal static ManagedPointer<string> OmittedText(Func<string> unbound)
    {
        string value = unbound();
        return ManagedPointer<string>.OmittedArgument(() => value, _ => { });
    }

    /// <summary>The omitted/absent CALL argument's carrier (ISO §2023:14.9.4.4 GR11): IsNull
    /// answers true, what makes the §2023:8.8.4.8 omitted-argument condition and GR1c's transitive omission work
    /// through the ordinary Present test. Reads answer the type's benign empty value and stores are ignored.
    /// <para>The carrier raises nothing. The *-ARG-OMITTED condition is a fact about the
    /// reference and about the kind of element that owns the formal (§2023:14.9.4.4 GR12 program, §2023:8.4.3.2.4 GR8
    /// function, §2023:14.9.23.4 GR10 method), so it is raised at the rendered reference by
    /// <see cref="OmittedFormal"/>. A raise of EC-PROGRAM-ARG-OMITTED on read would cite the program name
    /// in a function, and never fire for a group formal (whose reference reads the callee's boundary copy, not this
    /// carrier). Checking off, GR12 leaves the content undefined: the benign value is the documented
    /// implementor choice.</para></summary>
    internal static ManagedPointer<T> Omitted<T>() => ManagedPointer<T>.OmittedArgument(
        () =>
        {
            // The benign empty value per carrier shape: a reference-type carrier must not hand back null and
            // turn a documented GR12 leniency into an NRE.
            if (typeof(T) == typeof(string)) return (T)(object)"";
            if (typeof(T) == typeof(CobolVarGroup)) return (T)(object)CobolVarGroup.Empty;
            // Every other carrier's benign empty value is its NULL (a managed slot: `default` for a
            // data pointer would hand back a CLR null and make the documented GR12 leniency an NRE the first time
            // the callee referenced the formal, the trap the string and var-group arms exist for) or its
            // `default` (a native numeric cell), which PredefinedNull answers for both.
            return ReferenceArgumentAdapter.PredefinedNull<T>();
        },
        // GR12 leaves a store into the omitted formal undefined: it is ignored (there is no caller storage).
        _ => { });
}
