// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Collections.Immutable;

namespace WiseOwl.Cobol.Lowering.Tree;

/// <summary>
/// The one rule of how a statement reads characters: where they stand. A reference-modified item, a view of a storage area, a formal parameter and the current extent of an
/// occurs-depending group are rendered as the read of a string, and a call that examines such a read takes it in place (the runtime's <c>ExaminedText</c>), so the call costs the
/// characters it examines and never a copy of the operand. <see cref="EmitBuilder.Call"/> applies it to every call, so no statement chooses: a runtime member that can examine a text
/// in place has a twin named with <c>Text</c> behind, and it is entered in <see cref="Kernels"/>; a read that can be made in place has one in <see cref="Reads"/>.
/// <para>The read keeps its place among the arguments, and with it the order in which positions are evaluated and their ranges tested. It is a view of the storage, so it is
/// taken only where nothing evaluated between the read and the call can store into that storage: no argument runs program code (functions and properties are evaluated ahead of
/// the statement), and a kernel that stores takes the characters it needs first.</para>
/// </summary>
internal static class InPlaceText
{
    /// <summary>The type of a text examined in place.</summary>
    public static readonly EmitType Examined = RuntimeRefs.Types.ExaminedText;

    private static Dictionary<MethodRef, MethodRef> Table(params ReadOnlySpan<(MethodRef Of, MethodRef Twin)> entries)
    {
        var table = new Dictionary<MethodRef, MethodRef>(ReferenceEqualityComparer.Instance);
        foreach (var (of, twin) in entries) table.Add(of, twin);
        return table;
    }

    /// <summary>The reads that give a string, with the one that leaves the characters where they stand.</summary>
    internal static readonly IReadOnlyDictionary<MethodRef, MethodRef> Reads = Table(
        (RuntimeRefs.CobolString.RefMod, RuntimeRefs.CobolString.RefModText),
        (RuntimeRefs.StorageCell.Slice, RuntimeRefs.StorageCell.SliceText),
        (RuntimeRefs.StorageCell.NationalSlice, RuntimeRefs.StorageCell.NationalSliceText),
        (RuntimeRefs.StorageCell.BitSlice, RuntimeRefs.StorageCell.BitSliceText),
        (RuntimeRefs.StorageCell.Window, RuntimeRefs.StorageCell.WindowText),
        (RuntimeRefs.StorageCell.NationalWindow, RuntimeRefs.StorageCell.NationalWindowText),
        (RuntimeRefs.StorageCell.BitWindow, RuntimeRefs.StorageCell.BitWindowText),
        (RuntimeRefs.CharacterArea.Slice, RuntimeRefs.CharacterArea.SliceText),
        (RuntimeRefs.CharacterArea.NationalSlice, RuntimeRefs.CharacterArea.NationalSliceText),
        (RuntimeRefs.CharacterArea.BitSlice, RuntimeRefs.CharacterArea.BitSliceText),
        (RuntimeRefs.CharacterArea.Window, RuntimeRefs.CharacterArea.WindowText),
        (RuntimeRefs.CharacterArea.NationalWindow, RuntimeRefs.CharacterArea.NationalWindowText),
        (RuntimeRefs.CharacterArea.BitWindow, RuntimeRefs.CharacterArea.BitWindowText),
        (RuntimeRefs.TextViews.Slice, RuntimeRefs.TextViews.SliceText));

    /// <summary>The checks of a sending operand that give the operand back: in place when the operand is.</summary>
    internal static readonly IReadOnlyDictionary<MethodRef, MethodRef> Checks = Table(
        (RuntimeRefs.CobolBool.Sending, RuntimeRefs.CobolBool.SendingText),
        (RuntimeRefs.CobolBool.MoveSending, RuntimeRefs.CobolBool.MoveSendingText),
        (RuntimeRefs.CobolDynString.Agree, RuntimeRefs.CobolDynString.AgreeText));

    /// <summary>The members that examine a text, or store as much of it as the receiver takes, with the one that does so in place.</summary>
    internal static readonly IReadOnlyDictionary<MethodRef, MethodRef> Kernels = Table(
        (RuntimeRefs.CobolString.Store, RuntimeRefs.CobolString.StoreText),
        (RuntimeRefs.CobolEdit.FormatSimpleInsertion, RuntimeRefs.CobolEdit.FormatSimpleInsertionText),
        (RuntimeRefs.NumericText.FromAlphanumeric, RuntimeRefs.NumericText.FromAlphanumericText),
        (RuntimeRefs.NumericText.FromAlphanumericSending, RuntimeRefs.NumericText.FromAlphanumericSendingText),
        (RuntimeRefs.NumericText.FromAlphanumericSendingWide, RuntimeRefs.NumericText.FromAlphanumericSendingWideText),
        (RuntimeRefs.CobolString.SpliceInto, RuntimeRefs.CobolString.SpliceIntoText),
        (RuntimeRefs.CobolDynString.Store, RuntimeRefs.CobolDynString.StoreText),
        (RuntimeRefs.CobolBool.Store, RuntimeRefs.CobolBool.StoreText),
        (RuntimeRefs.StorageCell.StoreSlice, RuntimeRefs.StorageCell.StoreSliceText),
        (RuntimeRefs.StorageCell.StoreNationalSlice, RuntimeRefs.StorageCell.StoreNationalSliceText),
        (RuntimeRefs.CharacterArea.StoreSlice, RuntimeRefs.CharacterArea.StoreSliceText),
        (RuntimeRefs.CharacterArea.StoreNationalSlice, RuntimeRefs.CharacterArea.StoreNationalSliceText),
        (RuntimeRefs.TextViews.StoreSlice, RuntimeRefs.TextViews.StoreSliceText),
        (RuntimeRefs.CobolString.Compare_String_String_Char, RuntimeRefs.CobolString.CompareText_ExaminedText_ExaminedText_Char),
        (RuntimeRefs.CobolString.Compare_String_String_CobolCollation, RuntimeRefs.CobolString.CompareText_ExaminedText_ExaminedText_CobolCollation),
        (RuntimeRefs.CobolString.CompareFig_String_String_Boolean_Char, RuntimeRefs.CobolString.CompareFigText_ExaminedText_ExaminedText_Boolean_Char),
        (RuntimeRefs.CobolString.CompareFig_String_String_Boolean_CobolCollation, RuntimeRefs.CobolString.CompareFigText_ExaminedText_ExaminedText_Boolean_CobolCollation),
        (RuntimeRefs.CobolString.ThruMember_String_String_String_Char, RuntimeRefs.CobolString.ThruMemberText_ExaminedText_ExaminedText_ExaminedText_Char),
        (RuntimeRefs.CobolString.ThruMember_String_String_String_CobolCollation, RuntimeRefs.CobolString.ThruMemberText_ExaminedText_ExaminedText_ExaminedText_CobolCollation),
        (RuntimeRefs.CobolString.ThruMemberFig_String_String_String_Boolean_Boolean_Char, RuntimeRefs.CobolString.ThruMemberFigText_ExaminedText_ExaminedText_ExaminedText_Boolean_Boolean_Char),
        (RuntimeRefs.CobolString.ThruMemberFig_String_String_String_Boolean_Boolean_CobolCollation, RuntimeRefs.CobolString.ThruMemberFigText_ExaminedText_ExaminedText_ExaminedText_Boolean_Boolean_CobolCollation),
        (RuntimeRefs.CobolClass.IsNumeric, RuntimeRefs.CobolClass.IsNumericText),
        (RuntimeRefs.CobolClass.IsBoolean, RuntimeRefs.CobolClass.IsBooleanText),
        (RuntimeRefs.CobolClass.IsAlphabetic_String, RuntimeRefs.CobolClass.IsAlphabeticText_ExaminedText),
        (RuntimeRefs.CobolClass.IsAlphabetic_String_LocaleFacts, RuntimeRefs.CobolClass.IsAlphabeticText_ExaminedText_LocaleFacts),
        (RuntimeRefs.CobolClass.IsAlphabeticUpper_String, RuntimeRefs.CobolClass.IsAlphabeticUpperText_ExaminedText),
        (RuntimeRefs.CobolClass.IsAlphabeticUpper_String_LocaleFacts, RuntimeRefs.CobolClass.IsAlphabeticUpperText_ExaminedText_LocaleFacts),
        (RuntimeRefs.CobolClass.IsAlphabeticLower_String, RuntimeRefs.CobolClass.IsAlphabeticLowerText_ExaminedText),
        (RuntimeRefs.CobolClass.IsAlphabeticLower_String_LocaleFacts, RuntimeRefs.CobolClass.IsAlphabeticLowerText_ExaminedText_LocaleFacts),
        (RuntimeRefs.CobolClass.IsInClass, RuntimeRefs.CobolClass.IsInClassText),
        (RuntimeRefs.CobolClass.IsInCodedSet, RuntimeRefs.CobolClass.IsInCodedSetText),
        (RuntimeRefs.TextFunctions.Length, RuntimeRefs.TextFunctions.LengthText),
        (RuntimeRefs.TextFunctions.ByteLength, RuntimeRefs.TextFunctions.ByteLengthText),
        (RuntimeRefs.TextFunctions.FindString, RuntimeRefs.TextFunctions.FindStringText),
        (RuntimeRefs.NumvalFunctions.TestNumval, RuntimeRefs.NumvalFunctions.TestNumvalText),
        (RuntimeRefs.NumvalFunctions.TestNumvalC, RuntimeRefs.NumvalFunctions.TestNumvalCText),
        (RuntimeRefs.NumvalFunctions.TestNumvalF, RuntimeRefs.NumvalFunctions.TestNumvalFText));

    /// <summary>The members that take a text in place only: a string is given to them by its implicit conversion.</summary>
    private static readonly HashSet<MethodRef> Examiners = new(
    [
        RuntimeRefs.CobolStringOps.StringTransfer, RuntimeRefs.CobolStringOps.DynStringTransfer, RuntimeRefs.CobolStringOps.UnstringExtract, RuntimeRefs.CobolStringOps.UnstringSkipRun,
        RuntimeRefs.StorageCell.StringTransfer, RuntimeRefs.StorageCell.NationalStringTransfer, RuntimeRefs.StorageCell.DynStringTransfer,
        RuntimeRefs.CharacterArea.StringTransfer, RuntimeRefs.CharacterArea.NationalStringTransfer, RuntimeRefs.TextViews.StringTransfer, RuntimeRefs.CobolInspect.Tally,
        RuntimeRefs.CobolInspect.ReplacedPart, RuntimeRefs.CobolInspect.ConvertedPart,
    ], ReferenceEqualityComparer.Instance);

    /// <summary>The call of <paramref name="target"/>, with every operand it only examines examined in place.</summary>
    public static (MethodTarget Target, EmitExpr? Receiver, ImmutableArray<EmitExpr> Args) Examine(EmitBuilder b, MethodTarget target, EmitExpr? receiver, ImmutableArray<EmitExpr> args)
    {
        if (target is not MethodRef method) return (target, receiver, args);
        if (ReferenceEquals(method, RuntimeRefs.String.get_Length))
            return Read(b, receiver!) is { } measured ? (RuntimeRefs.CobolString.LengthText, null, [measured]) : (target, receiver, args);
        if (Examiners.Contains(method)) return (target, receiver, Arguments(b, method, args));
        // a check whose operand is not in place yet is made in place with the call that examines it (Read)
        if (Kernels.TryGetValue(method, out var twin) ? args.Any(CanRead) : Checks.TryGetValue(method, out twin) && args.Any(IsExamined))
            return (twin, receiver, Arguments(b, twin, [.. args.Select((a, i) => a is OmittedArgument ? b.Constant(twin.ParameterTypes[i], method.Defaults.First(d => d.Position == i).Value) : a)]));
        // a member that needs the characters as a string takes them so
        return args.Any(IsExamined) && !method.ParameterTypes.Contains(Examined)
            ? (target, receiver, [.. args.Select(a => IsExamined(a) ? AsString(b, a) : a)])
            : (target, receiver, args);
    }

    private static ImmutableArray<EmitExpr> Arguments(EmitBuilder b, MethodRef method, ImmutableArray<EmitExpr> args) =>
        [.. args.Select((a, i) => EmitTypeText.Same(method.ParameterTypes[i], Examined) ? Text(b, a) : IsExamined(a) ? AsString(b, a) : a)];

    /// <summary>The characters of <paramref name="value"/> as a text examined in place: its read in place, or the string it is.</summary>
    public static EmitExpr Text(EmitBuilder b, EmitExpr value) =>
        Read(b, value) ?? b.Convert(value, Examined, ConversionKind.UserDefined, isImplicit: false, userMethod: RuntimeRefs.ExaminedText.op_Implicit);

    /// <summary>The characters of the examined text <paramref name="value"/> as a string: the one it was made of, or theirs.</summary>
    public static EmitExpr AsString(EmitBuilder b, EmitExpr value) => value is Conversion { UserMethod: { } method, Operand: var text } && ReferenceEquals(method, RuntimeRefs.ExaminedText.op_Implicit) ? text
        : b.Call(RuntimeRefs.ExaminedText.AsString, value is Load { Place: var place } ? b.AddressOf(place) : b.AddressOf(b.ValueAt(value), EmitRefKind.In));

    /// <summary>The read of the string <paramref name="value"/> made in place, or null when it is no read of part of a storage.</summary>
    public static EmitExpr? Read(EmitBuilder b, EmitExpr value)
    {
        if (IsExamined(value)) return value;
        if (Held(value) is { } held) return b.Load(held);
        if (value is not Call { Target.Definition: var method } call || !CanRead(value)) return null;
        if (Reads.TryGetValue(method, out var read)) return b.Call(read, call.Receiver, Arguments(b, read, call.Args));
        if (Checks.TryGetValue(method, out var check)) return b.Call(check, call.Receiver, [Read(b, call.Args[0])!, .. call.Args[1..]]);
        return ReferenceEquals(method, RuntimeRefs.String.Substring_Int32_Int32) ? b.Call(RuntimeRefs.CobolString.SubstringText, null, [Text(b, call.Receiver!), .. call.Args])
            : b.Call(RuntimeRefs.TextViews.ValueText, null, call.Receiver!);
    }

    private static bool CanRead(EmitExpr value) => IsExamined(value) || Held(value) is not null || value is Call { Target.Definition: var method } call
        && (Reads.ContainsKey(method) || Checks.ContainsKey(method) && CanRead(call.Args[0]) || ReferenceEquals(method, RuntimeRefs.String.Substring_Int32_Int32) || IsFormalValue(method));

    /// <summary>The read of a formal parameter of characters through its carrier.</summary>
    private static bool IsFormalValue(MethodRef method) => method.Name == RuntimeRefs.ManagedPointer_1.get_Value.Name && EmitTypeText.Same(method.DeclaringType, FormalCarrier);

    private static readonly EmitType FormalCarrier = RuntimeRefs.TextViews.ValueText.ParameterTypes[0];

    /// <summary>The place of the examined text whose characters <paramref name="value"/> takes as a string (<see cref="AsString"/>), or null.</summary>
    private static EmitPlace? Held(EmitExpr value) =>
        value is Call { Target: MethodRef method, Receiver: AddressOf address } && ReferenceEquals(method, RuntimeRefs.ExaminedText.AsString) ? address.Place : null;

    /// <summary>Whether <paramref name="value"/> is a text examined in place already: the result of a call, a conversion of a string, or a local that holds one.</summary>
    private static bool IsExamined(EmitExpr value) => value is Call or Conversion or Load && value.Type is RuntimeType type && EmitTypeText.Same(type, Examined);
}
