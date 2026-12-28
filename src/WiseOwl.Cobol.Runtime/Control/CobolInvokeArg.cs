// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

using WiseOwl.Cobol.Runtime.Values;
using WiseOwl.Cobol.Runtime.Values.Numeric;
using WiseOwl.Cobol.Runtime.Values.Text;

namespace WiseOwl.Cobol.Runtime.Control;

/// <summary>
/// One argument (or the RETURNING slot) crossing a UNIVERSAL object-reference dispatch
/// (<see cref="CobolObject.__CobolInvoke"/>). The <see cref="Description"/> is the caller's
/// description of the operand (<see cref="ActivationDescription"/>, built by the compiler's one builder): the
/// generated callee switch asks <see cref="ActivationMatch"/> whether it matches the method's formal (ISO §2023:9.3.6;
/// when it does not, resolution continues and ends in EC-OO-METHOD) and then whether the bound method conforms
/// (§2023:14.9.23.4 GR7c; EC-OO-UNIVERSAL when it does not, since conformance through a universal receiver is checked at
/// run time, §2023:9.3.8.2.1 NOTE). <see cref="Value"/> is the argument in its canonical box form, everything crossing a
/// universal dispatch is implicitly BY REFERENCE (§2023:14.9.23.3 SR6), and ISO §2023:14.2.3 GR8 makes the formal occupy "the same
/// storage area as the argument", so an identifier argument's box is live: its accessors read and write
/// the argument's own storage on every access, the callee's formal is a converting view over it, and its
/// <see cref="Area"/> is the cell an area formal is laid over. A box built from a value (a RETURNING slot) holds it.
/// </summary>
/// <param name="description">The invocation's description of the operand.</param>
/// <param name="value">The content of an argument that is a value and not an item.</param>
/// <param name="omitted">Whether the argument is the word OMITTED.</param>
[method: GeneratedCodeCallable]
[GeneratedCodeCallable]
public sealed class CobolInvokeArg(ActivationDescription description, object? value = null, bool omitted = false)
{
    private object? _value = value;
    private readonly Func<object?>? _get;
    private readonly Action<object?>? _set;

    /// <summary>A live identifier argument: <paramref name="get"/> / <paramref name="set"/> read and write
    /// the argument's own storage in its canonical box form, and <paramref name="area"/> is the cell it lives in.</summary>
    /// <param name="description">The invocation's description of the operand.</param>
    /// <param name="get">Reads the item's content.</param>
    /// <param name="set">Stores into the item.</param>
    /// <param name="area">The storage the item is in, or null for an item that has no addressable storage.</param>
    [GeneratedCodeCallable]
    public CobolInvokeArg(ActivationDescription description, Func<object?> get, Action<object?> set, CellPointer? area)
        : this(description)
    {
        _get = get;
        _set = set;
        Area = area;
    }

    /// <summary>The storage area the argument occupies when it lives in a cell (ISO §2023:14.2.3 GR8, an area formal is laid
    /// over it), else null.</summary>
    [GeneratedCodeCallable]
    public CellPointer? Area { get; }

    /// <summary>A spelled OMITTED argument: it has no description (§2023:14.9.23.2), and §2023:9.3.6 match rule
    /// 3 b) admits it only against an OPTIONAL formal, "and this parameter is considered to match exactly".</summary>
    [GeneratedCodeCallable]
    public static CobolInvokeArg OmittedArgument() => new(ActivationDescription.Omitted, null, omitted: true);

    /// <summary>The argument's characters where they stand, the carrier a CALL gives it, when its storage is characters of a cell or of a formal: the formal occupies
    /// "the same storage area as the argument" (ISO §2023:14.2.3 GR8), so a part of it costs the part. Null for any other argument, which <see cref="Value"/> reads and stores whole.</summary>
    [GeneratedCodeCallable]
    public ManagedPointer<string>? Characters { get; init; }

    /// <summary>The carrier of a formal that crosses as characters and sees the whole argument: <see cref="Characters"/>, or a view over <see cref="Value"/>.</summary>
    [GeneratedCodeCallable]
    public ManagedPointer<string> CharacterView() => Characters ?? ManagedPointer<string>.OverField(() => (string)Value!, v => Value = v);

    /// <summary>An argument that a typed invocation passes by content or by value to a method the class of the object binds (<see cref="CobolObject.ResolvesApart"/>): the
    /// record §2023:14.2.3 GR9 and GR10 allocate is the bound method's parameter's, which the activating element does not see, so <paramref name="sent"/> is the
    /// sending operand as a CALL of an unknown program states it, and the method's dispatch lands it (<see cref="Landed"/>).</summary>
    /// <param name="description">The operand, for the match (§2023:9.3.6 match rules 4 and 5).</param>
    /// <param name="equivalent">The data item the operand is or, for a literal, is considered to be equivalent to, for the exact match; null for a value no item describes.</param>
    /// <param name="literal">The positions a literal is written with, which its parameter may truncate (match rules 4 d) and 5 d)); null for any other operand.</param>
    /// <param name="value">The operand's leaves when it is a strongly-typed group no characters represent, else null.</param>
    /// <param name="sent">The passing mode and the sending operand; a null carrier is the omitted argument.</param>
    /// <param name="sizeTruncationChecking">Whether the INVOKE checks EC-SIZE-TRUNCATION, which the landing raises.</param>
    [GeneratedCodeCallable]
    public static CobolInvokeArg Passed(ActivationDescription description, ActivationDescription? equivalent, LiteralShape? literal, object? value,
        CobolArg sent, bool sizeTruncationChecking) =>
        new(description, value, sent.Carrier.IsNull)
        {
            IsTyped = true, Sent = sent, Equivalent = equivalent, Literal = literal, SizeTruncationChecking = sizeTruncationChecking,
        };

    /// <summary>This argument, passed by reference, as one of a typed invocation: the rules that §2023:14.9.23.4 GR7c states for a universal one alone do not govern it.</summary>
    [GeneratedCodeCallable]
    public CobolInvokeArg Typed()
    {
        IsTyped = true;
        return this;
    }

    /// <summary>The RETURNING item of a typed invocation, described by <paramref name="description"/>. The method the class of the object binds may describe its own
    /// otherwise and match all the same, because it "may be a sending item in a MOVE statement" (§2023:9.3.6 match rule 7): <paramref name="moved"/> then converts it to the
    /// item's own form.</summary>
    /// <param name="description">The invocation's returning item.</param>
    /// <param name="length">The length an ANY LENGTH returning item of the method takes (§2023:13.18.2.4 GR1b).</param>
    /// <param name="asked">The question how much of the result is in use, or null.</param>
    /// <param name="moved">The receiving half of the MOVE; null for a reference-modified item, which takes the characters.</param>
    [GeneratedCodeCallable]
    public static CobolInvokeArg Receiving(ActivationDescription description, int length, ResultLength? asked, Func<CobolArg, object?>? moved) =>
        new(description) { IsTyped = true, Length = length, Asked = asked, Moved = moved };

    /// <summary>Whether this is of a typed invocation, whose receiver has a description, and not of a universal one.</summary>
    internal bool IsTyped { get; private set; }

    /// <summary>The sending operand of an argument passed by content or by value; null for one passed by reference.</summary>
    internal CobolArg? Sent { get; private init; }

    internal ActivationDescription? Equivalent { get; private init; }

    internal LiteralShape? Literal { get; private init; }

    private bool SizeTruncationChecking { get; init; }

    private Func<CobolArg, object?>? Moved { get; init; }

    /// <summary>The length of the item the result is delivered to (<see cref="Receiving"/>).</summary>
    [GeneratedCodeCallable]
    public int Length { get; private init; }

    /// <summary>The question how much of the result is in use (<see cref="Receiving"/>).</summary>
    [GeneratedCodeCallable]
    public ResultLength? Asked { get; private init; }

    /// <summary>The step of the search in which this argument is asked whether it meets a parameter (<see cref="TakeNextStep"/>).</summary>
    internal MethodMatchStep Step { get; private set; }

    /// <summary>Take the search for the method that <paramref name="args"/> invoke to its next step (§2023:9.3.6: steps 1 and 2 ask for an exact match, 3 and 4 for a match,
    /// and 5 for one that truncates a literal); false when the last has been taken. Only an argument passed by content or by value can match without matching exactly.</summary>
    private static bool TakeNextStep(CobolInvokeArg[] args)
    {
        bool taken = false;
        foreach (var a in args)
        {
            if (a.Sent is null || a.Step == MethodMatchStep.Truncating) continue;
            a.Step++;
            taken = true;
        }
        return taken;
    }

    /// <summary>The end of a search among several members of one name (<see cref="CobolObject.ResolvesApart"/>): the class of <paramref name="receiver"/> has asked every method an
    /// invocation of it can bind, its inherited ones too, and none met it. A typed invocation takes the next step of §2023:9.3.6's search in the same class, or raises EC-OO-METHOD
    /// after the last; false for a universal one, which goes on to the inherited class as every other does.</summary>
    /// <param name="receiver">The object the method is invoked on.</param>
    /// <param name="name">The method-name folded to its one spelling.</param>
    /// <param name="written">The method-name as the statement gives it, for the message.</param>
    /// <param name="args">The arguments in the order of the USING phrase.</param>
    /// <param name="returning">The RETURNING item, or null when the phrase is absent.</param>
    [GeneratedCodeCallable]
    public static bool Searched(CobolObject receiver, string name, string written, CobolInvokeArg[] args, CobolInvokeArg? returning)
    {
        ArgumentNullException.ThrowIfNull(receiver);
        ArgumentNullException.ThrowIfNull(args);
        if (!AreTyped(args, returning)) return false;
        if (!TakeNextStep(args)) throw receiver.NoMethod(written);
        receiver.__CobolInvoke(name, written, args, returning);
        return true;
    }

    /// <summary>Whether <paramref name="args"/> and <paramref name="returning"/> are of a typed invocation; one with neither has the same answer either way.</summary>
    internal static bool AreTyped(CobolInvokeArg[] args, CobolInvokeArg? returning) => returning?.IsTyped ?? args is [{ IsTyped: true }, ..];

    /// <summary>Whether the argument is passed by content or by value, so that its parameter is a record of its own (<see cref="Landed"/>).</summary>
    [GeneratedCodeCallable]
    public bool IsSent => Sent is not null;

    /// <summary>The argument in a record of the bound method's parameter <paramref name="formal"/>, filled as §2023:14.2.3 GR9 and GR10 say
    /// (<see cref="BoundaryItem.Land"/>), as the one argument the parameter's adapter reads.</summary>
    /// <param name="formal">The bound method's formal parameter.</param>
    [GeneratedCodeCallable]
    public CobolArg[] Landed(BoundaryItem formal) =>
        [formal.Land(Sent ?? throw new InvalidOperationException("an argument passed by reference is landed in no record"), SizeTruncationChecking)];

    /// <summary>A result <paramref name="sent"/> moved into a record of the description of the invocation's returning item <paramref name="item"/> (§2023:9.3.6 match rule 7), as the one
    /// argument the item's adapter reads. A MOVE has no size error to check.</summary>
    /// <param name="item">The RETURNING item of the invocation.</param>
    /// <param name="sent">The method's result as a sending operand.</param>
    [GeneratedCodeCallable]
    public static CobolArg[] LandedResult(BoundaryItem item, CobolArg sent) => [item.Land(sent, checking: false)];

    /// <summary>Deliver <paramref name="result"/>, the bound method's returning item in its canonical box form, to this one (§2023:14.9.23.4 GR8): in this item's form when the two
    /// conform, else by the MOVE of §2023:9.3.6 match rule 7, whose sender <paramref name="sending"/>, <paramref name="profile"/> and <paramref name="deEdit"/> describe.</summary>
    /// <param name="result">The content of the method's returning item.</param>
    /// <param name="sending">The description of the method's returning item.</param>
    /// <param name="profile">Its numeric profile, or null when it is not numeric.</param>
    /// <param name="deEdit">How its characters are read as a number, for a numeric-edited item; null for any other.</param>
    [GeneratedCodeCallable]
    public void Deliver(object? result, ActivationDescription sending, NumProfile? profile, Func<string, CobolDec>? deEdit)
    {
        if (!IsTyped || ReturningConformance.ReturningViolation(Description, sending, ConformanceClauses.InForce) is null)
        {
            Value = UniversalGroupCarrier.Deliver(result, Description, sending);
            return;
        }
        var sent = ArgumentSending.ResultSending(result, sending, profile, deEdit);
        Value = Moved is { } move ? move(sent) : sent.Sending!.Value.Characters;
    }

    /// <summary>The caller's description of the operand.</summary>
    [GeneratedCodeCallable]
    public ActivationDescription Description { get; } = description;

    /// <summary>The argument in its canonical box form: read from and written to the argument's own storage when the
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
    /// invoked method (ISO §2023:14.9.23.4 GR9; §2023:8.8.4.8.4 GR1): a spelled OMITTED argument, or an identifier that
    /// is itself a formal parameter for which that condition is true (GR1 c), whose description still conforms.</summary>
    [GeneratedCodeCallable]
    public bool Omitted { get; } = omitted;
}

/// <summary>
/// The callee side of a GROUP crossing a universal dispatch whose two descriptions are not the same shape, the
/// carriers ISO §2023:14.8.2.2 admits once <see cref="ArgumentConformance"/> has decided the pair conforms:
/// <list type="bullet">
/// <item>rule 1's prefix: an alphanumeric group formal no larger than the argument sees the argument's leading
/// character positions, and its stores reach only those (§2023:14.2.3 GR8, "as if the formal parameter occupies the same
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
/// The caller's box is always in the argument's own form, so a caller needs nothing of the method it reaches.
/// </summary>
[GeneratedCodeCallable]
public static class UniversalGroupCarrier
{
    /// <summary>The carrier of a formal of <paramref name="formal"/> that sees the leading positions of <paramref name="argument"/>, a FIXED-length group or an elementary
    /// alphanumeric item opposite a group. Over characters that stand in place it is a window of them (<see cref="CobolInvokeArg.Characters"/>); any other argument is
    /// read as the formal's record image and stored back under it. The latter is a view over storage (<see cref="ManagedPointer{T}.OverStorage"/>): the method's fresh area hands
    /// it the receiving references made through the formal, so a store past the capacity of the argument's dynamic-capacity table creates the occurrence whatever image it
    /// stored (§2023:8.5.1.9.3).</summary>
    /// <param name="argument">The argument.</param>
    /// <param name="formal">The description of the method's formal parameter.</param>
    [GeneratedCodeCallable]
    public static ManagedPointer<string> FixedView(CobolInvokeArg argument, ActivationDescription formal)
    {
        ArgumentNullException.ThrowIfNull(argument);
        ArgumentNullException.ThrowIfNull(formal);
        return argument.Characters is { } characters ? TextViews.Window(characters, formal.Positions)
            : ManagedPointer<string>.OverStorage(() => FixedImage(argument.Value, argument.Description, formal),
                (image, received) => argument.Value = WriteBackFixed(argument.Value, argument.Description, formal, image, received));
    }

    /// <summary>The fixed record image a FIXED-length group formal of <paramref name="formal"/> sees of the argument
    /// box <paramref name="box"/> (described by <paramref name="argument"/>).</summary>
    /// <param name="box">The argument's content: a <see cref="CobolVarGroup"/> for a variable-length group, else its
    /// characters.</param>
    /// <param name="argument">The description of the argument.</param>
    /// <param name="formal">The description of the method's formal parameter.</param>
    private static string FixedImage(object? box, ActivationDescription argument, ActivationDescription formal) =>
        box is CobolVarGroup v
            ? VarGroupConversion.ToImage(v, ActivationClauses.AtomsOf(argument), ActivationClauses.AtomsOf(formal),
                formal.Positions)
            : CobolString.Store((string)box!, formal.Positions);

    /// <summary>The argument box after the FIXED-length group formal's image <paramref name="image"/> is stored back
    /// over it: the formal's positions replace the argument's leading ones and the rest survives. <paramref name="received"/>
    /// is the receiving references the method made through the formal (<see cref="VarGroupConversion.Overlay"/>).</summary>
    /// <param name="box">The argument's content: a <see cref="CobolVarGroup"/> for a variable-length group, else its
    /// characters.</param>
    /// <param name="argument">The description of the argument.</param>
    /// <param name="formal">The description of the method's formal parameter.</param>
    /// <param name="image">The formal's record image after the method.</param>
    /// <param name="received">Which components the method stored into.</param>
    private static object WriteBackFixed(object? box, ActivationDescription argument, ActivationDescription formal,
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
    /// <param name="box">The argument's content: a <see cref="CobolVarGroup"/> for a variable-length group, else its
    /// characters.</param>
    /// <param name="argument">The description of the argument.</param>
    /// <param name="formal">The description of the method's formal parameter.</param>
    [GeneratedCodeCallable]
    public static CobolVarGroup VariableCarrier(object? box, ActivationDescription argument,
        ActivationDescription formal) =>
        box is CobolVarGroup v
            ? VarGroupConversion.ArgumentView(v, ActivationClauses.AtomsOf(argument), ActivationClauses.AtomsOf(formal))
            : VarGroupConversion.ArgumentImageView((string)box!, ActivationClauses.AtomsOf(argument), ActivationClauses.AtomsOf(formal));

    /// <summary>The argument box after the VARIABLE-length group formal's carrier <paramref name="carrier"/> is stored
    /// back: a variable-length argument takes the carrier, a fixed one the record image it rebuilds.
    /// <paramref name="received"/> is <see cref="WriteBackFixed"/>'s.</summary>
    /// <param name="box">The argument's content: a <see cref="CobolVarGroup"/> for a variable-length group, else its
    /// characters.</param>
    /// <param name="argument">The description of the argument.</param>
    /// <param name="formal">The description of the method's formal parameter.</param>
    /// <param name="carrier">The formal's content after the method.</param>
    /// <param name="received">Which components the method stored into.</param>
    [GeneratedCodeCallable]
    public static object WriteBackVariable(object? box, ActivationDescription argument, ActivationDescription formal,
        CobolVarGroup carrier, ReceivingReferences? received) =>
        box is CobolVarGroup v
            ? VarGroupConversion.Overlay(v, carrier, ActivationClauses.AtomsOf(argument), ActivationClauses.AtomsOf(formal),
                received)
            : VarGroupConversion.OverlaidImage((string)box!, ActivationClauses.AtomsOf(argument), carrier,
                ActivationClauses.AtomsOf(formal));

    /// <summary>A group RETURNING value <paramref name="value"/> (the method's item, described by
    /// <paramref name="sending"/>) in the form of the invocation's receiving item (<paramref name="receiving"/>): the
    /// fixed / variable-length pair §2023:14.8.3.2 admits subject to §2023:8.5.1.12 compatibility; every other pair already has the
    /// receiving item's form.</summary>
    /// <param name="value">The content of the method's returning item.</param>
    /// <param name="receiving">The description of the invocation's RETURNING item.</param>
    /// <param name="sending">The description of the method's returning item.</param>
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
