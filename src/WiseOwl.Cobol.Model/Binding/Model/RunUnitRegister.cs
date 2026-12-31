// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Editions;

namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary>A special register the run unit holds and no entry of a program describes (<see cref="RunUnitRegisterPlace"/>).</summary>
public enum RunUnitRegister
{
    /// <summary>RETURN-CODE, the exit status.</summary>
    ReturnCode,

    /// <summary>SORT-RETURN, the result of the last SORT or MERGE statement.</summary>
    SortReturn,
}

/// <summary>The name of each <see cref="RunUnitRegister"/>, the register row that makes the word one, and the name its description is emitted under.</summary>
public static class RunUnitRegisters
{
    /// <summary>One register: its COBOL name, its extension row and the name of its emitted description.</summary>
    public sealed record Entry(RunUnitRegister Register, string CobolName, string Extension, string ClrName);

    /// <summary>Every register, in the order of the enumeration.</summary>
    public static readonly ImmutableArray<Entry> All =
    [
        new(RunUnitRegister.ReturnCode, NonstandardExtensionRegister.ReturnCodeRegister, ExtensionIds.ReturnCode, "__returnCode"),
        new(RunUnitRegister.SortReturn, NonstandardExtensionRegister.SortReturnRegister, ExtensionIds.SortReturn, "__sortReturn"),
    ];

    /// <summary>The row of <paramref name="register"/>.</summary>
    public static Entry Of(RunUnitRegister register) => All[(int)register];
}
