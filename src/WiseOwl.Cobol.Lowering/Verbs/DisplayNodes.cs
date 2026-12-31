// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>
/// The DISPLAY statement as emit-tree nodes. The statement is one call of the display device's write: <c>Console.Write</c> or
/// <c>Console.WriteLine</c> (the standard display device, §2023:14.9.11.4 GR8; <c>Console.Error</c>'s for a mnemonic bound to SYSERR, §2023:14.9.11.3 SR2) of the operands' characters
/// concatenated in order (§2023:14.9.11.4 GR1 and GR6), WITH NO ADVANCING choosing <c>Write</c> (GR9 and GR10). Each operand's characters are
/// <see cref="OperandCharacters.DeviceImage"/>'s, in the <c>--numeric-display</c> form (DOC-A.1-56) that <see cref="AcceptDisplayEmitter"/> reads; a figurative constant is one
/// occurrence of its character (GR3). An environment or command-line device takes the same characters as one value (<c>HostEnvironment</c>).
/// </summary>
internal static class DisplayNodes
{
    private static readonly PrimitiveType Text = new(Primitive.String);

    /// <summary>The DISPLAY statement <paramref name="d"/> as one node.</summary>
    /// <param name="num">The renderer of the numeric operands.</param>
    /// <param name="d">The bound statement, with its operands in the order written.</param>
    /// <param name="form">The <c>--numeric-display</c> form, read by <see cref="AcceptDisplayEmitter"/> alone.</param>
    public static EmitStmt Build(NumericRenderer num, BoundDisplay d, NumericDisplayForm form)
    {
        var b = num.Context.RequiredTree("a DISPLAY statement").Builder;
        using var family = b.Family(EmitFamily.Display);
        var characters = new OperandCharacters(num);
        var parts = d.Operands.Select(operand => characters.DeviceImage(operand, form, "DISPLAY of")).ToImmutableArray();
        EmitExpr image = parts.Length switch
        {
            0 => b.Constant(Text, ""),
            1 => parts[0],
            _ => b.Concat(parts),
        };
        if (d.Variable is { } variable)
            return b.Do(b.Call(RuntimeRefs.HostEnvironment.SetVariableNamed, RunUnitNodes.HostEnvironment(b), characters.DeviceImage(variable, NumericDisplayForm.Digits, "SET ENVIRONMENT"), image));
        if (d.Host is not HostValue.None)
            return b.Do(b.Call(d.Host switch
            {
                HostValue.ArgumentNumber => RuntimeRefs.HostEnvironment.SelectArgument,
                HostValue.EnvironmentName => RuntimeRefs.HostEnvironment.NameVariable,
                HostValue.EnvironmentValue => RuntimeRefs.HostEnvironment.SetVariable,
                _ => throw new InvalidOperationException($"DISPLAY UPON {d.Host}: the device takes no value"),
            }, RunUnitNodes.HostEnvironment(b), image));
        var call = d.ToStdErr
            ? b.Call(d.NoAdvancing ? RuntimeRefs.TextWriter.Write : RuntimeRefs.TextWriter.WriteLine, b.Call(RuntimeRefs.Console.get_Error, null), image)
            : b.Call(d.NoAdvancing ? RuntimeRefs.Console.Write : RuntimeRefs.Console.WriteLine, null, image);
        return b.Do(call);
    }
}
