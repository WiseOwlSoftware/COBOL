// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Messaging;
using WiseOwl.Cobol.Runtime.Values;
using WiseOwl.Cobol.Runtime.Values.Numeric;

namespace WiseOwl.Cobol.Runtime.Control;

/// <summary>
/// The entries compiled code calls to adopt a formal parameter and to deliver a RETURNING item. Each maps
/// <c>args[i]</c> onto a formal parameter's carrier shape. Same-shape carriers pass through untouched (fully typed
/// aliasing); a category mismatch (e.g. a caller <c>PIC X(4)</c> viewed by the callee as <c>PIC 9(4)</c>) builds a
/// CONVERTING view over the caller's storage: the one sanctioned transient-character boundary (legal COBOL
/// exercised by NIST), never a persisted byte image.
/// <para>The compiler selects the adapter. How a formal crosses is a fact of its description (the compiler's
/// <c>ActivationCrossing.Of</c>), so the emitted call names the entry of its class and nothing is selected at run time. The
/// rules live in one type per class: <see cref="NumericArgumentAdapter"/>, <see cref="CharacterArgumentAdapter"/>,
/// <see cref="GroupArgumentAdapter"/>, <see cref="ReferenceArgumentAdapter"/> and <see cref="AreaArgumentAdapter"/> for the
/// formals, <see cref="NumericLanding"/> and <see cref="ArgumentSending"/> for what the activating element prepares, and
/// <see cref="ReturningDelivery"/> for the RETURNING item. The names and signatures here are part of the call ABI: the
/// boundary hash of <c>RuntimeAbi.pin</c> reads them in the emitted code.</para>
/// <para>Whatever its class, a missing or OMITTED argument yields the omitted carrier and a supplied one the formal cannot
/// read fails the activation (<see cref="ArgumentAdoption"/>).</para>
/// </summary>
[GeneratedCodeCallable]
public static class CobolArgAdapt
{
    /// <summary>True when argument <paramref name="i"/> was supplied and is not OMITTED (ISO §2023:14.9.4.4 GR11,
    /// the omitted-argument condition is the negation of this).</summary>
    /// <param name="args">The arguments of the CALL, in the order written.</param>
    /// <param name="i">The 0-based index of the argument in <paramref name="args"/>.</param>
    [GeneratedCodeCallable]
    public static bool Present(CobolArg[] args, int i) => ArgumentAdoption.Present(args, i);

    // ---- what the activating element prepares ----

    /// <summary>The argument landed into a record of the numeric formal's description by the COMPUTE of ISO §2023:14.2.3 GR9
    /// and GR10 (<see cref="NumericLanding.LandForFormal{T}"/>).</summary>
    /// <param name="arg">The argument as the activating element states it.</param>
    /// <param name="formal">The numeric description of the formal parameter.</param>
    /// <param name="formalScale">The number of fraction digits of the formal parameter; below zero for the positions of a
    /// trailing P.</param>
    /// <param name="checking">Whether checking for EC-SIZE-TRUNCATION is on at the activation.</param>
    /// <param name="underflowIsSizeError">Whether a value other than zero that the formal could only hold as zero is a size
    /// error too.</param>
    [GeneratedCodeCallable]
    public static CobolArg LandForFormal<T>(CobolArg arg, NumProfile formal, int formalScale, bool checking, bool underflowIsSizeError)
        where T : struct, System.Numerics.INumberBase<T> =>
        NumericLanding.LandForFormal<T>(arg, formal, formalScale, checking, underflowIsSizeError);

    /// <summary>An evaluated argument with the sending operand of GR9's MOVE read back from its cell
    /// (<see cref="ArgumentSending.WithValueSending"/>).</summary>
    /// <param name="arg">The argument whose cell holds the evaluated value.</param>
    /// <param name="storageImage">Turns the characters of a national or boolean value into the characters of its storage;
    /// null for any other value.</param>
    [GeneratedCodeCallable]
    public static CobolArg WithValueSending(CobolArg arg, Func<string, string>? storageImage = null) =>
        ArgumentSending.WithValueSending(arg, storageImage);

    /// <summary>The computed value of an argument, crossing with every digit (<see cref="ArgumentSending.ComputedValue"/>).</summary>
    /// <param name="mode">How the argument is passed: by content or by value.</param>
    /// <param name="value">The value of the argument.</param>
    /// <param name="signEncoding">How the sign of a DISPLAY item is represented in this program.</param>
    /// <param name="intermediateRounding">How a value that is a standard intermediate data item is rounded where the COMPUTE of the crossing moves it to a
    /// numeric formal (§2002:8.8.1.3.1.3 situation 3); null for any other value.</param>
    [GeneratedCodeCallable]
    public static CobolArg ComputedValue(CobolPassMode mode, CobolExact value, SignEncoding signEncoding, CobolRounding? intermediateRounding = null) =>
        ArgumentSending.ComputedValue(mode, value, signEncoding, intermediateRounding);

    /// <summary>A data item's argument under ARITHMETIC IS STANDARD with the value the COMPUTE of the crossing sends to a numeric formal (<see cref="CobolArg.ComputeSent"/>); a formal of
    /// a native usage takes the item as it is (<see cref="CobolArg.NativeSent"/>).</summary>
    /// <param name="item">The argument.</param>
    /// <param name="sent">The value as standard arithmetic converts it; null for an omitted argument.</param>
    [GeneratedCodeCallable]
    public static CobolArg WithStandardSending(CobolArg item, ManagedPointer<CobolExact>? sent) =>
        item with { ComputeSent = sent, NativeSent = ManagedPointer<CobolArg>.Cell(item) };

    /// <summary>The BY CONTENT record of a group whose values ride managed slots
    /// (<see cref="AreaArgumentAdapter.ContentRecord"/>).</summary>
    /// <param name="area">The group's storage, or null when it has none.</param>
    /// <param name="width">The size of the group in character positions.</param>
    /// <param name="components">The number of dynamic-length items and dynamic-capacity tables of the group; 0 when it has
    /// none.</param>
    [GeneratedCodeCallable]
    public static CellPointer? ContentRecord(CellPointer? area, int width, int components) =>
        AreaArgumentAdapter.ContentRecord(area, width, components);

    /// <summary>The carrier of a BY REFERENCE argument whose subscripts can select no occurrence
    /// (<see cref="AreaArgumentAdapter.Selected{T}"/>).</summary>
    /// <param name="position">The 0-based position the argument stands at, or a negative number when a subscript selects no
    /// occurrence.</param>
    /// <param name="view">The carrier of the argument's own storage.</param>
    [GeneratedCodeCallable]
    public static ManagedPointer<T> Selected<T>(long position, ManagedPointer<T> view) => AreaArgumentAdapter.Selected(position, view);

    /// <summary><see cref="Selected{T}"/> for an argument that crosses as <paramref name="width"/> characters: the empty value is spaces.</summary>
    /// <param name="position">The 0-based position the argument stands at, or a negative number when a subscript selects no
    /// occurrence.</param>
    /// <param name="view">The carrier of the argument's own storage.</param>
    /// <param name="width">The size of the argument in character positions.</param>
    [GeneratedCodeCallable]
    public static ManagedPointer<string> Selected(long position, ManagedPointer<string> view, int width) =>
        AreaArgumentAdapter.Selected(position, view, width);

    // ---- a formal laid over an area of storage ----

    /// <summary>The area of a program's formal: argument <paramref name="i"/>'s own, or a fresh one
    /// (<see cref="AreaArgumentAdapter.Area(CobolArg[], int, int, bool, GroupAtom[], Func{StorageCell})"/>).</summary>
    /// <param name="args">The arguments of the CALL, in the order written.</param>
    /// <param name="i">The 0-based index of the argument in <paramref name="args"/>.</param>
    /// <param name="areaWidth">The size of the formal parameter's area in character positions.</param>
    /// <param name="byValueFormal">Whether the formal parameter is a BY VALUE one, which never shares the argument's
    /// storage.</param>
    /// <param name="formalShape">The description of the formal's elements when it is a group with a table or a
    /// variable-length member, else null.</param>
    /// <param name="fresh">Creates the storage of a formal that has no argument to lie over; null for one that starts as
    /// spaces.</param>
    [GeneratedCodeCallable]
    public static CellPointer Area(CobolArg[] args, int i, int areaWidth, bool byValueFormal, GroupAtom[]? formalShape,
                                   Func<StorageCell>? fresh) =>
        AreaArgumentAdapter.Area(args, i, areaWidth, byValueFormal, formalShape, fresh);

    /// <summary>The area of a method's formal: <paramref name="sharedArea"/>, or a fresh one
    /// (<see cref="AreaArgumentAdapter.Area(CellPointer, bool, int, GroupAtom[], Func{StorageCell})"/>).</summary>
    /// <param name="sharedArea">The argument's own area when it is passed by reference to a BY REFERENCE formal, else
    /// null.</param>
    /// <param name="present">Whether the argument was supplied and is not OMITTED.</param>
    /// <param name="areaWidth">The size of the formal parameter's area in character positions.</param>
    /// <param name="formalShape">The description of the formal's elements when it is a group with a table or a
    /// variable-length member, else null.</param>
    /// <param name="fresh">Creates the storage of a formal that has no argument to lie over; null for one that starts as
    /// spaces.</param>
    [GeneratedCodeCallable]
    public static CellPointer Area(CellPointer? sharedArea, bool present, int areaWidth, GroupAtom[]? formalShape,
                                   Func<StorageCell>? fresh) =>
        AreaArgumentAdapter.Area(sharedArea, present, areaWidth, formalShape, fresh);

    /// <summary>The area of a formal the main-program entry finds unbound (<see cref="AreaArgumentAdapter.Unbound"/>).</summary>
    /// <param name="carrier">What the formal parameter is bound to at the entry of the main program.</param>
    /// <param name="areaWidth">The size of the formal parameter's area in character positions.</param>
    /// <param name="formalShape">The description of the formal's elements when it is a group with a table or a
    /// variable-length member, else null.</param>
    /// <param name="fresh">Creates the storage of the formal parameter.</param>
    [GeneratedCodeCallable]
    public static ManagedPointer Unbound(ManagedPointer carrier, int areaWidth, GroupAtom[]? formalShape,
                                         Func<StorageCell> fresh) =>
        AreaArgumentAdapter.Unbound(carrier, areaWidth, formalShape, fresh);

    /// <summary>The area argument <paramref name="i"/> occupies when it is supplied BY REFERENCE from a cell, else null
    /// (<see cref="AreaArgumentAdapter.ArgumentArea"/>).</summary>
    /// <param name="args">The arguments of the CALL, in the order written.</param>
    /// <param name="i">The 0-based index of the argument in <paramref name="args"/>.</param>
    [GeneratedCodeCallable]
    public static CellPointer? ArgumentArea(CobolArg[] args, int i) => AreaArgumentAdapter.ArgumentArea(args, i);

    /// <summary>True when <paramref name="area"/> is argument <paramref name="i"/>'s own storage
    /// (<see cref="AreaArgumentAdapter.Aliased(CobolArg[], int, ManagedPointer)"/>).</summary>
    /// <param name="args">The arguments of the CALL, in the order written.</param>
    /// <param name="i">The 0-based index of the argument in <paramref name="args"/>.</param>
    /// <param name="area">The storage the formal parameter was bound to.</param>
    [GeneratedCodeCallable]
    public static bool Aliased(CobolArg[] args, int i, ManagedPointer area) => AreaArgumentAdapter.Aliased(args, i, area);

    /// <summary>True when <paramref name="area"/>, the storage a method's formal was bound to, is that of its argument
    /// (<see cref="AreaArgumentAdapter.Aliased(CellPointer, ManagedPointer)"/>).</summary>
    /// <param name="sharedArea">The argument's own area, or null when it has none.</param>
    /// <param name="area">The storage the formal parameter was bound to.</param>
    [GeneratedCodeCallable]
    public static bool Aliased(CellPointer? sharedArea, ManagedPointer area) => AreaArgumentAdapter.Aliased(sharedArea, area);

    // ---- a formal held in a carrier ----

    /// <summary>Argument <paramref name="i"/> as a NUMERIC formal (<see cref="NumericArgumentAdapter.Num{T}"/>).</summary>
    /// <param name="args">The arguments of the CALL, in the order written.</param>
    /// <param name="i">The 0-based index of the argument in <paramref name="args"/>.</param>
    /// <param name="formal">The numeric description of the formal parameter.</param>
    /// <param name="formalScale">The number of fraction digits of the formal parameter; below zero for the positions of a
    /// trailing P.</param>
    [GeneratedCodeCallable]
    public static ManagedPointer<T> Num<T>(CobolArg[] args, int i, NumProfile formal, int formalScale)
        where T : struct, System.Numerics.INumberBase<T> =>
        NumericArgumentAdapter.Num<T>(args, i, formal, formalScale);

    /// <summary>Argument <paramref name="i"/> as a BY VALUE NUMERIC formal
    /// (<see cref="NumericArgumentAdapter.NumValue{T}"/>).</summary>
    /// <param name="args">The arguments of the CALL, in the order written.</param>
    /// <param name="i">The 0-based index of the argument in <paramref name="args"/>.</param>
    /// <param name="formal">The numeric description of the formal parameter.</param>
    /// <param name="formalScale">The number of fraction digits of the formal parameter; below zero for the positions of a
    /// trailing P.</param>
    [GeneratedCodeCallable]
    public static ManagedPointer<T> NumValue<T>(CobolArg[] args, int i, NumProfile formal, int formalScale)
        where T : struct, System.Numerics.INumberBase<T> =>
        NumericArgumentAdapter.NumValue<T>(args, i, formal, formalScale);

    /// <summary>Argument <paramref name="i"/> as a CHARACTER formal of <paramref name="width"/> characters, or as an ANY
    /// LENGTH one when <paramref name="width"/> is -1 (<see cref="CharacterArgumentAdapter.Text"/>).</summary>
    /// <param name="args">The arguments of the CALL, in the order written.</param>
    /// <param name="i">The 0-based index of the argument in <paramref name="args"/>.</param>
    /// <param name="width">The size of the formal in character positions, or -1 for an ANY LENGTH one.</param>
    /// <param name="groupAtoms">The description of the formal's elements when it is a group, else null.</param>
    /// <param name="unbound">Creates the value an unchecked reference to the omitted formal reads.</param>
    [GeneratedCodeCallable]
    public static ManagedPointer<string> Text(CobolArg[] args, int i, int width, GroupAtom[]? groupAtoms,
                                              Func<string> unbound) =>
        CharacterArgumentAdapter.Text(args, i, width, groupAtoms, unbound);

    /// <summary>Argument <paramref name="i"/> as a BY VALUE formal held as a character image
    /// (<see cref="CharacterArgumentAdapter.TextValue"/>).</summary>
    /// <param name="args">The arguments of the CALL, in the order written.</param>
    /// <param name="i">The 0-based index of the argument in <paramref name="args"/>.</param>
    /// <param name="width">The size of the formal parameter in character positions.</param>
    /// <param name="formal">The numeric description of the formal parameter, or null when it has none.</param>
    /// <param name="formalScale">The number of fraction digits of the formal parameter; below zero for the positions of a
    /// trailing P.</param>
    /// <param name="groupAtoms">The description of the formal's elements when it is a group, else null.</param>
    /// <param name="unbound">Creates the value an unchecked reference to the omitted formal reads.</param>
    [GeneratedCodeCallable]
    public static ManagedPointer<string> TextValue(CobolArg[] args, int i, int width, NumProfile? formal, int formalScale,
        GroupAtom[]? groupAtoms, Func<string> unbound) =>
        CharacterArgumentAdapter.TextValue(args, i, width, formal, formalScale, groupAtoms, unbound);

    /// <summary>Argument <paramref name="i"/> as a DYNAMIC LENGTH formal (<see cref="CharacterArgumentAdapter.DynText"/>).</summary>
    /// <param name="args">The arguments of the CALL, in the order written.</param>
    /// <param name="i">The 0-based index of the argument in <paramref name="args"/>.</param>
    /// <param name="limit">The maximum size of the formal parameter in characters.</param>
    [GeneratedCodeCallable]
    public static ManagedPointer<string> DynText(CobolArg[] args, int i, int limit) => CharacterArgumentAdapter.DynText(args, i, limit);

    /// <summary>Argument <paramref name="i"/> as a VARIABLE-LENGTH GROUP formal
    /// (<see cref="GroupArgumentAdapter.VarGroup"/>).</summary>
    /// <param name="args">The arguments of the CALL, in the order written.</param>
    /// <param name="i">The 0-based index of the argument in <paramref name="args"/>.</param>
    /// <param name="formalAtoms">The description of the elements of the formal group.</param>
    [GeneratedCodeCallable]
    public static ManagedPointer<CobolVarGroup> VarGroup(CobolArg[] args, int i, GroupAtom[] formalAtoms) =>
        GroupArgumentAdapter.VarGroup(args, i, formalAtoms);

    /// <summary>The detached twin of <see cref="VarGroup"/> (<see cref="GroupArgumentAdapter.VarGroupValue"/>).</summary>
    /// <param name="args">The arguments of the CALL, in the order written.</param>
    /// <param name="i">The 0-based index of the argument in <paramref name="args"/>.</param>
    /// <param name="formalAtoms">The description of the elements of the formal group.</param>
    [GeneratedCodeCallable]
    public static ManagedPointer<CobolVarGroup> VarGroupValue(CobolArg[] args, int i, GroupAtom[] formalAtoms) =>
        GroupArgumentAdapter.VarGroupValue(args, i, formalAtoms);

    /// <summary>Argument <paramref name="i"/> as a formal of class pointer or object
    /// (<see cref="ReferenceArgumentAdapter.Slot{T}"/>).</summary>
    /// <param name="args">The arguments of the CALL, in the order written.</param>
    /// <param name="i">The 0-based index of the argument in <paramref name="args"/>.</param>
    [GeneratedCodeCallable]
    public static ManagedPointer<T> Slot<T>(CobolArg[] args, int i) => ReferenceArgumentAdapter.Slot<T>(args, i);

    /// <summary>The detached twin of <see cref="Slot{T}"/> (<see cref="ReferenceArgumentAdapter.SlotValue{T}"/>).</summary>
    /// <param name="args">The arguments of the CALL, in the order written.</param>
    /// <param name="i">The 0-based index of the argument in <paramref name="args"/>.</param>
    [GeneratedCodeCallable]
    public static ManagedPointer<T> SlotValue<T>(CobolArg[] args, int i) => ReferenceArgumentAdapter.SlotValue<T>(args, i);

    // ---- the RETURNING item ----

    /// <summary>The initial image of an ANY LENGTH returning item (<see cref="ReturningDelivery.ReturningSeed"/>).</summary>
    /// <param name="ret">The activating element's RETURNING item, or null when the activation has none.</param>
    /// <param name="fill">The initial character: a space, or '0' for a boolean item.</param>
    /// <param name="declared">The number of positions the PICTURE clause of the returning item states, used when there is no
    /// receiver.</param>
    [GeneratedCodeCallable]
    public static string ReturningSeed(CobolArg? ret, char fill, int declared) => ReturningDelivery.ReturningSeed(ret, fill, declared);

    /// <summary>The question the activating element put with its RETURNING item <paramref name="ret"/> (<see cref="CobolArg.Asked"/>), or null.</summary>
    /// <param name="ret">The activating element's RETURNING item, or null when the activation has none.</param>
    [GeneratedCodeCallable]
    public static ResultLength? AskedLength(CobolArg? ret) => ReturningDelivery.AskedLength(ret);

    /// <summary>Deliver a RETURNING value to the caller's RETURNING item (ISO §2023:14.6.5), or discard it when the CALL has
    /// none (<see cref="ReturningDelivery.StoreReturn(CobolArg?, long)"/>). The overloads without a profile serve an item
    /// that has no numeric description.</summary>
    /// <param name="ret">The activating element's RETURNING item, or null when the activation has none.</param>
    /// <param name="value">The content of the returning item.</param>
    [GeneratedCodeCallable]
    public static void StoreReturn(CobolArg? ret, long value) => ReturningDelivery.StoreReturn(ret, value);

    /// <inheritdoc cref="StoreReturn(CobolArg?, long)"/>
    [GeneratedCodeCallable]
    public static void StoreReturn(CobolArg? ret, ulong value) => ReturningDelivery.StoreReturn(ret, value);

    /// <inheritdoc cref="StoreReturn(CobolArg?, long)"/>
    [GeneratedCodeCallable]
    public static void StoreReturn(CobolArg? ret, Int128 value) => ReturningDelivery.StoreReturn(ret, value);

    /// <inheritdoc cref="StoreReturn(CobolArg?, long)"/>
    [GeneratedCodeCallable]
    public static void StoreReturn(CobolArg? ret, UInt128 value) => ReturningDelivery.StoreReturn(ret, value);

    /// <summary>Deliver a fixed-point returning item held as a native cell and described by <paramref name="sent"/>
    /// (<see cref="ReturningDelivery.StoreReturn(CobolArg?, Int128, NumProfile)"/>).</summary>
    /// <param name="ret">The activating element's RETURNING item, or null when the activation has none.</param>
    /// <param name="value">The content of the returning item, unscaled: the digits without the decimal point.</param>
    /// <param name="sent">The numeric description of the returning item.</param>
    [GeneratedCodeCallable]
    public static void StoreReturn(CobolArg? ret, Int128 value, NumProfile sent) => ReturningDelivery.StoreReturn(ret, value, sent);

    /// <inheritdoc cref="StoreReturn(CobolArg?, Int128, NumProfile)"/>
    [GeneratedCodeCallable]
    public static void StoreReturn(CobolArg? ret, UInt128 value, NumProfile sent) => ReturningDelivery.StoreReturn(ret, value, sent);

    /// <summary>Deliver a floating-point returning item (<see cref="ReturningDelivery.StoreReturn(CobolArg?, double)"/>).</summary>
    /// <param name="ret">The activating element's RETURNING item, or null when the activation has none.</param>
    /// <param name="value">The content of the returning item.</param>
    [GeneratedCodeCallable]
    public static void StoreReturn(CobolArg? ret, double value) => ReturningDelivery.StoreReturn(ret, value);

    /// <summary>Deliver a numeric returning item held as a character image
    /// (<see cref="ReturningDelivery.StoreReturn(CobolArg?, string, NumProfile)"/>).</summary>
    /// <param name="ret">The activating element's RETURNING item, or null when the activation has none.</param>
    /// <param name="text">The characters of the returning item.</param>
    /// <param name="sent">The numeric description of the returning item.</param>
    [GeneratedCodeCallable]
    public static void StoreReturn(CobolArg? ret, string text, NumProfile sent) => ReturningDelivery.StoreReturn(ret, text, sent);

    /// <summary>Deliver a returning item of characters, with no numeric description
    /// (<see cref="ReturningDelivery.StoreReturn(CobolArg?, string)"/>).</summary>
    /// <param name="ret">The activating element's RETURNING item, or null when the activation has none.</param>
    /// <param name="value">The characters of the returning item.</param>
    [GeneratedCodeCallable]
    public static void StoreReturn(CobolArg? ret, string value) => ReturningDelivery.StoreReturn(ret, value);

    /// <summary>Deliver a fixed-length group with a table (<see cref="ReturningDelivery.StoreReturnGroup"/>).</summary>
    /// <param name="ret">The activating element's RETURNING item, or null when the activation has none.</param>
    /// <param name="image">The characters of the group.</param>
    /// <param name="atoms">The description of the group's elements.</param>
    [GeneratedCodeCallable]
    public static void StoreReturnGroup(CobolArg? ret, string image, GroupAtom[] atoms) => ReturningDelivery.StoreReturnGroup(ret, image, atoms);

    /// <summary>Deliver a variable-length group (<see cref="ReturningDelivery.StoreReturn(CobolArg?, CobolVarGroup, GroupAtom[])"/>).</summary>
    /// <param name="ret">The activating element's RETURNING item, or null when the activation has none.</param>
    /// <param name="value">The content of the group.</param>
    /// <param name="atoms">The description of the group's elements.</param>
    [GeneratedCodeCallable]
    public static void StoreReturn(CobolArg? ret, CobolVarGroup value, GroupAtom[] atoms) => ReturningDelivery.StoreReturn(ret, value, atoms);

    /// <summary>Deliver a group whose values ride managed slots into the receiver's area
    /// (<see cref="ReturningDelivery.StoreReturnArea"/>).</summary>
    /// <param name="ret">The activating element's RETURNING item, or null when the activation has none.</param>
    /// <param name="source">The returning item's storage.</param>
    /// <param name="width">The size of the returning item in character positions.</param>
    /// <param name="components">The number of dynamic-length items and dynamic-capacity tables of the group; 0 when it has
    /// none.</param>
    [GeneratedCodeCallable]
    public static void StoreReturnArea(CobolArg? ret, CellPointer source, int width, int components) =>
        ReturningDelivery.StoreReturnArea(ret, source, width, components);

    /// <summary>Deliver a data pointer (<see cref="ReturningDelivery.StoreReturn(CobolArg?, ManagedPointer)"/>).</summary>
    /// <param name="ret">The activating element's RETURNING item, or null when the activation has none.</param>
    /// <param name="value">The content of the returning item.</param>
    [GeneratedCodeCallable]
    public static void StoreReturn(CobolArg? ret, ManagedPointer value) => ReturningDelivery.StoreReturn(ret, value);

    /// <summary>Deliver a program pointer (<see cref="ReturningDelivery.StoreReturn(CobolArg?, ProgramPointer)"/>).</summary>
    /// <param name="ret">The activating element's RETURNING item, or null when the activation has none.</param>
    /// <param name="value">The content of the returning item.</param>
    [GeneratedCodeCallable]
    public static void StoreReturn(CobolArg? ret, ProgramPointer value) => ReturningDelivery.StoreReturn(ret, value);

    /// <summary>Deliver a function pointer (<see cref="ReturningDelivery.StoreReturn(CobolArg?, FunctionPointer)"/>).</summary>
    /// <param name="ret">The activating element's RETURNING item, or null when the activation has none.</param>
    /// <param name="value">The content of the returning item.</param>
    [GeneratedCodeCallable]
    public static void StoreReturn(CobolArg? ret, FunctionPointer value) => ReturningDelivery.StoreReturn(ret, value);

    /// <summary>Deliver a message tag (<see cref="ReturningDelivery.StoreReturn(CobolArg?, MessageTag)"/>).</summary>
    /// <param name="ret">The activating element's RETURNING item, or null when the activation has none.</param>
    /// <param name="value">The content of the returning item.</param>
    [GeneratedCodeCallable]
    public static void StoreReturn(CobolArg? ret, MessageTag value) => ReturningDelivery.StoreReturn(ret, value);

    /// <summary>Deliver an object reference (<see cref="ReturningDelivery.StoreReturn{T}(CobolArg?, T)"/>).</summary>
    /// <param name="ret">The activating element's RETURNING item, or null when the activation has none.</param>
    /// <param name="value">The content of the returning item.</param>
    [GeneratedCodeCallable]
    public static void StoreReturn<T>(CobolArg? ret, T? value) where T : CobolObject => ReturningDelivery.StoreReturn<T>(ret, value);
}
