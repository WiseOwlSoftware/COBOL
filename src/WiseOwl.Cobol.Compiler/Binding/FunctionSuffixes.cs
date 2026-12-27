// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding;

using Core = CobolParserCore;

/// <summary>The one reading of a data reference that may be a function-identifier written without the word FUNCTION (ISO
/// §2023:8.4.3.2.3 SR2): its parenthesized groups, the argument list and then the reference modification of the result
/// (<c>name</c>, <c>name (args)</c>, <c>name (start:length)</c>, <c>name (args) (start:length)</c>). It reads the parse alone;
/// whether the name is a function's is the binder's question, and which part of a qualified reference to read is
/// <see cref="WrittenReference.FromLastWord"/>'s. The function binder and the storage-claim scan both ask it, so what
/// the one takes for an argument the other does.</summary>
/// <param name="Arguments">The parenthesized list after the name, null when none is written.</param>
/// <param name="ResultRefMod">The reference modification of the result, null when none is written.</param>
internal readonly record struct FunctionSuffixes(Core.SubscriptPartContext? Arguments, Core.RefModPartContext? ResultRefMod)
{
    /// <summary>False when the suffixes have none of the four shapes: a qualification, a second argument list or a second modifier.</summary>
    public static bool TryRead(WrittenReference written, out FunctionSuffixes read)
    {
        read = default;
        switch (written.Parts)
        {
            case []:
                return true;
            case [{ Node: Core.SubscriptPartContext args }]:
                read = new(args, null);
                return true;
            case [{ Node: Core.RefModPartContext modifier }]:
                read = new(null, modifier);
                return true;
            case [{ Node: Core.SubscriptPartContext args }, { Node: Core.RefModPartContext modifier }]:
                read = new(args, modifier);
                return true;
            default:
                return false;
        }
    }

    /// <summary>The items of an argument list the grammar parses as a subscript list, in the order written: each is a
    /// <c>functionArgument</c>, the rule the word FUNCTION's own list uses, or the word ALL, which is no argument (§2023:8.4.3.2.3
    /// SR8).</summary>
    public static IReadOnlyList<Core.SubscriptItemContext> ItemsOf(Core.SubscriptPartContext arguments) =>
        arguments.subscriptList()?.subscriptItem() ?? [];
}
