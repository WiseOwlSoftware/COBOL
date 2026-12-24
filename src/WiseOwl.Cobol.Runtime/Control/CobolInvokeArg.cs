// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Runtime;

/// <summary>
/// One argument (or the RETURNING slot) crossing a UNIVERSAL object-reference dispatch
/// (<see cref="CobolObject.__CobolInvoke"/>; OO deep-dive D10/D-U2). The <see cref="Description"/> is the caller's
/// description of the operand (<see cref="ActivationDescription"/>, built by the compiler's ONE builder): the
/// generated callee switch asks <see cref="ActivationMatch"/> whether it MATCHES the method's formal (ISO §2023:9.3.6 —
/// resolution continues and ends in EC-OO-METHOD when it does not) and then whether the bound method CONFORMS
/// (§2023:14.9.23.4 GR7c) — EC-OO-UNIVERSAL when it does not; conformance through a universal receiver is checked AT
/// RUNTIME, §2023:9.3.8.2.1 NOTE). <see cref="Value"/> is the argument in its canonical box form — everything crossing a
/// universal dispatch is implicitly BY REFERENCE (§2023:14.9.23.3 SR6), and ISO §2023:14.2.3 GR8 makes the formal occupy "the same
/// storage area as the argument", so an identifier argument's box is LIVE: its accessors read and write
/// the argument's own storage on every access, the callee's formal is a converting view over it, and its
/// <see cref="Area"/> is the cell an area formal is laid over. A box built from a value (a RETURNING slot) holds it.
/// </summary>
[method: GeneratedCodeCallable]
[GeneratedCodeCallable]
public sealed class CobolInvokeArg(ActivationDescription description, object? value = null, bool omitted = false)
{
    private object? _value = value;
    private readonly Func<object?>? _get;
    private readonly Action<object?>? _set;

    /// <summary>A LIVE identifier argument: <paramref name="get"/> / <paramref name="set"/> read and write
    /// the argument's own storage in its canonical box form, and <paramref name="area"/> is the cell it lives in.</summary>
    [GeneratedCodeCallable]
    public CobolInvokeArg(ActivationDescription description, Func<object?> get, Action<object?> set, CellPointer? area)
        : this(description)
    {
        _get = get;
        _set = set;
        Area = area;
    }

    /// <summary>The storage area the argument occupies when it lives in a cell (ISO §2023:14.2.3 GR8 — an area formal is laid
    /// over it), else null.</summary>
    [GeneratedCodeCallable]
    public CellPointer? Area { get; }

    /// <summary>A spelled OMITTED argument: it has no description (§2023:14.9.23.2), and §2023:9.3.6 match rule
    /// 3 b) admits it only against an OPTIONAL formal, "and this parameter is considered to match exactly".</summary>
    [GeneratedCodeCallable]
    public static CobolInvokeArg OmittedArgument() => new(ActivationDescription.Omitted, null, omitted: true);

    /// <summary>A REFERENCE-MODIFIED argument: the unique data item ISO §2023:8.4.3.3.4 GR5 creates, whose length is the
    /// EVALUATED length (GR5 c) "The evaluation of length specifies the number of bit positions or character positions
    /// of the data item"), so its description carries the evaluated slice's own positions — a non-literal reference
    /// modifier's length is known only here, and §2023:9.3.6 match rule 3 e) and §2023:14.8.2.2 SR1 compare it with the formal's.</summary>
    [GeneratedCodeCallable]
    public static CobolInvokeArg ReferenceModified(ActivationDescription description, Func<object?> get, Action<object?> set,
        CellPointer? area) =>
        new(description with { Positions = ((string?)get())?.Length ?? 0, Slice = SliceMeasure.Evaluated }, get, set, area);

    /// <summary>The caller's description of the operand.</summary>
    [GeneratedCodeCallable]
    public ActivationDescription Description { get; } = description;

    /// <summary>The argument in its canonical box form — read from and written to the argument's own storage when the
    /// box is live.</summary>
    [GeneratedCodeCallable]
    public object? Value
    {
        get => _get is null ? _value : _get();
        set
        {
            if (_set is null) _value = value;
            else _set(value);
        }
    }

    /// <summary>True when the omitted-argument condition for the corresponding formal shall be true in the
    /// invoked method (ISO §2023:14.9.23.4 GR9; §2023:8.8.4.8.4 GR1) — a spelled OMITTED argument, or an identifier that
    /// is itself a formal parameter for which that condition is true (GR1 c), whose description still conforms.</summary>
    [GeneratedCodeCallable]
    public bool Omitted { get; } = omitted;
}

/// <summary>
/// The callee side of a GROUP crossing a universal dispatch whose two descriptions are not the same shape — the
/// carriers ISO §2023:14.8.2.2 admits once <see cref="ArgumentConformance"/> has decided the pair conforms:
/// <list type="bullet">
/// <item>rule 1's PREFIX: an alphanumeric group formal no larger than the argument sees the argument's leading
/// character positions, and its stores reach only those (§2023:14.2.3 GR8 — "as if the formal parameter occupies the same
/// storage area as the argument"), so the write-back splices the formal's image over the argument's leading
/// positions and keeps the tail;</item>
/// <item>§2023:8.5.1.12's fixed / variable-length pair: one side crosses as the variable-length carrier
/// (<see cref="CobolVarGroup"/>), the other as a fixed record image, converted over the pair's two shapes
/// (<see cref="VarGroupConversion.ArgumentImageView"/>, <see cref="VarGroupConversion.ToImage"/>, <see cref="VarGroupConversion.OverlayImage"/>,
/// <see cref="VarGroupConversion.OverlaidImage"/>) exactly as the CALL boundary converts them;</item>
/// <item>two variable-length groups of different shapes (§2023:8.5.1.12.1 constrains only where their variable-length items
/// lie): the argument's carrier is rebuilt in the formal's shape (<see cref="VarGroupConversion.ArgumentView"/>) and the formal's
/// stores are overlaid back onto it (<see cref="VarGroupConversion.Overlay"/>).</item>
/// </list>
/// The caller's box is always in the ARGUMENT's own form, so a caller needs nothing of the method it reaches.
/// </summary>
[GeneratedCodeCallable]
public static class UniversalGroupCarrier
{
    /// <summary>The fixed record image a FIXED-length group formal of <paramref name="formal"/> sees of the argument
    /// box <paramref name="box"/> (described by <paramref name="argument"/>).</summary>
    [GeneratedCodeCallable]
    public static string FixedImage(object? box, ActivationDescription argument, ActivationDescription formal) =>
        box is CobolVarGroup v
            ? VarGroupConversion.ToImage(v, ActivationClauses.AtomsOf(argument), ActivationClauses.AtomsOf(formal),
                formal.Positions)
            : CobolString.Store((string)box!, formal.Positions);

    /// <summary>The argument box after the FIXED-length group formal's image <paramref name="image"/> is stored back
    /// over it: the formal's positions replace the argument's leading ones and the rest survives. <paramref name="received"/>
    /// is the receiving references the method made through the formal (<see cref="VarGroupConversion.Overlay"/>).</summary>
    [GeneratedCodeCallable]
    public static object WriteBackFixed(object? box, ActivationDescription argument, ActivationDescription formal,
        string image, ReceivingReferences? received)
    {
        if (box is CobolVarGroup v)
            return VarGroupConversion.OverlayImage(v, ActivationClauses.AtomsOf(argument), image,
                ActivationClauses.AtomsOf(formal), received);
        string current = (string)box!;
        return image.Length >= current.Length ? image[..current.Length] : image + current[image.Length..];
    }

    /// <summary>The variable-length carrier a VARIABLE-length group formal sees of the argument box, with the whole of the
    /// argument's last run: <paramref name="formal"/> is the method's whose dispatch case bound the invocation, and an override of
    /// it may describe a longer group (<see cref="VarGroupConversion.ArgumentView"/>).</summary>
    [GeneratedCodeCallable]
    public static CobolVarGroup VariableCarrier(object? box, ActivationDescription argument,
        ActivationDescription formal) =>
        box is CobolVarGroup v
            ? VarGroupConversion.ArgumentView(v, ActivationClauses.AtomsOf(argument), ActivationClauses.AtomsOf(formal))
            : VarGroupConversion.ArgumentImageView((string)box!, ActivationClauses.AtomsOf(argument), ActivationClauses.AtomsOf(formal));

    /// <summary>The argument box after the VARIABLE-length group formal's carrier <paramref name="carrier"/> is stored
    /// back: a variable-length argument takes the carrier, a fixed one the record image it rebuilds.
    /// <paramref name="received"/> is <see cref="WriteBackFixed"/>'s.</summary>
    [GeneratedCodeCallable]
    public static object WriteBackVariable(object? box, ActivationDescription argument, ActivationDescription formal,
        CobolVarGroup carrier, ReceivingReferences? received) =>
        box is CobolVarGroup v
            ? VarGroupConversion.Overlay(v, carrier, ActivationClauses.AtomsOf(argument), ActivationClauses.AtomsOf(formal),
                received)
            : VarGroupConversion.OverlaidImage((string)box!, ActivationClauses.AtomsOf(argument), carrier,
                ActivationClauses.AtomsOf(formal));

    /// <summary>A group RETURNING value <paramref name="value"/> (the method's item, described by
    /// <paramref name="sending"/>) in the form of the invocation's receiving item (<paramref name="receiving"/>) — the
    /// fixed / variable-length pair §2023:14.8.3.2 admits subject to §2023:8.5.1.12 compatibility; every other pair already has the
    /// receiving item's form.</summary>
    [GeneratedCodeCallable]
    public static object? Deliver(object? value, ActivationDescription receiving, ActivationDescription sending) =>
        value switch
        {
            CobolVarGroup v when receiving.Shape is ActivationShape.AlphanumericGroup =>
                VarGroupConversion.ToImage(v, ActivationClauses.AtomsOf(sending), ActivationClauses.AtomsOf(receiving),
                    receiving.Positions),
            string s when receiving.Shape is ActivationShape.VariableLengthGroup =>
                VarGroupConversion.FromImage(s, ActivationClauses.AtomsOf(sending), ActivationClauses.AtomsOf(receiving)),
            CobolVarGroup v when receiving.Shape is ActivationShape.VariableLengthGroup =>
                VarGroupConversion.Reshape(v, ActivationClauses.AtomsOf(sending), ActivationClauses.AtomsOf(receiving)),
            _ => value,
        };
}
