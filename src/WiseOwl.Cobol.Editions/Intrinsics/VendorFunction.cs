// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Collections.Frozen;

namespace WiseOwl.Cobol.Editions.Intrinsics;

/// <summary>The functions of GnuCOBOL that no edition of the standard lists (ISO §2023:4.2.10). Each gives the value a standard function gives,
/// so it has no body of its own: <see cref="VendorFunctions"/> names the standard function, and the binder makes the call of it.</summary>
public enum VendorFunction
{
    Concatenate, HexOf, HexToChar, ModuleCallerId, ModuleDate, ModuleFormattedDate, ModuleId, ModuleSource, ModuleTime, StoredCharLength,
    SubstituteCase,
}

/// <summary>One nonstandard function: its name, the standard function that gives its value, and the row of the extension register it belongs to.</summary>
public sealed record VendorFunctionRow(VendorFunction Function, string Name, IntrinsicFunction Standard, string ExtensionId);

/// <summary>
/// The names of the nonstandard functions, at every edition. A name here is no intrinsic-function-name of the standard (§2023:8.11), so it is reserved
/// by nothing: a word the program declares, and a function the compilation group defines, keep it, under <c>FUNCTION ALL INTRINSIC</c> too.
/// </summary>
public static class VendorFunctions
{
    /// <summary>Every nonstandard function.</summary>
    public static readonly IReadOnlyList<VendorFunctionRow> Rows =
    [
        new(VendorFunction.Concatenate, "CONCATENATE", IntrinsicFunction.Concat, ExtensionIds.FunctionConcatenate),
        new(VendorFunction.HexOf, "HEX-OF", IntrinsicFunction.Convert, ExtensionIds.FunctionHex),
        new(VendorFunction.HexToChar, "HEX-TO-CHAR", IntrinsicFunction.Convert, ExtensionIds.FunctionHex),
        new(VendorFunction.ModuleCallerId, "MODULE-CALLER-ID", IntrinsicFunction.ModuleName, ExtensionIds.FunctionModule),
        new(VendorFunction.ModuleDate, "MODULE-DATE", IntrinsicFunction.WhenCompiled, ExtensionIds.FunctionModule),
        new(VendorFunction.ModuleFormattedDate, "MODULE-FORMATTED-DATE", IntrinsicFunction.WhenCompiled, ExtensionIds.FunctionModule),
        new(VendorFunction.ModuleId, "MODULE-ID", IntrinsicFunction.ModuleName, ExtensionIds.FunctionModule),
        new(VendorFunction.ModuleSource, "MODULE-SOURCE", IntrinsicFunction.WhenCompiled, ExtensionIds.FunctionModule),
        new(VendorFunction.ModuleTime, "MODULE-TIME", IntrinsicFunction.WhenCompiled, ExtensionIds.FunctionModule),
        new(VendorFunction.StoredCharLength, "STORED-CHAR-LENGTH", IntrinsicFunction.Length, ExtensionIds.FunctionStoredCharLength),
        new(VendorFunction.SubstituteCase, "SUBSTITUTE-CASE", IntrinsicFunction.Substitute, ExtensionIds.FunctionSubstituteCase),
    ];

    private static readonly FrozenDictionary<string, VendorFunctionRow> ByName = Rows.ToFrozenDictionary(r => r.Name, CobolKeywords.Comparer);

    /// <summary>The nonstandard function <paramref name="word"/> names, or null.</summary>
    public static VendorFunctionRow? Named(string word) => ByName.GetValueOrDefault(word);
}
