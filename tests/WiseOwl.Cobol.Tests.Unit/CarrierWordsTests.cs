// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Messaging;
using WiseOwl.Cobol.Runtime.Repository;
using WiseOwl.Cobol.Runtime.Values;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// An argument that does not conform to its formal parameter (ISO §2023:14.8.2; EC-PROGRAM-ARG-MISMATCH by §2023:14.9.4.4 GR3d) is named in the
/// message as the kind of item it is, never as the type the runtime carries it by.
/// </summary>
public sealed class CarrierWordsTests
{
    [CobolUnit(RepositoryUnitKind.Class, "Pt-B", "Pt-B")]
    private sealed class Pt_B : CobolObject;

    private static ManagedPointer Of<T>() => ManagedPointer<T>.OverField(() => default!, _ => { });

    [Theory]
    [InlineData("text", "a character or display numeric item")]
    [InlineData("long", "a binary or floating-point item")]
    [InlineData("Int128", "a binary or floating-point item")]
    [InlineData("double", "a binary or floating-point item")]
    [InlineData("group", "a variable-length group")]
    [InlineData("pointer", "a data-pointer")]
    [InlineData("program", "a program-pointer")]
    [InlineData("function", "a function-pointer")]
    [InlineData("message", "a message-tag")]
    [InlineData("universal", "a universal object reference")]
    [InlineData("class", "an object reference to 'Pt-B'")]
    [InlineData("address", "an address")]
    public void AnArgumentNoFormalReads_IsNamedByItsKind(string carrier, string words)
    {
        ManagedPointer pointer = carrier switch
        {
            "text" => Of<string>(), "long" => Of<long>(), "Int128" => Of<Int128>(), "double" => Of<double>(), "group" => Of<CobolVarGroup>(),
            "pointer" => Of<ManagedPointer>(), "program" => Of<ProgramPointer>(), "function" => Of<FunctionPointer>(), "message" => Of<MessageTag>(),
            "universal" => Of<CobolObject>(), "class" => Of<Pt_B>(),
            _ => ManagedPointer.Null,
        };
        var refused = Assert.Throws<CobolCallException>(() =>
            ArgumentAdoption.Unreadable<long>([new CobolArg(CobolPassMode.Reference, pointer, null)], 0, "a numeric formal"));
        Assert.StartsWith($"CALL argument #1: {words} cannot be read through a numeric formal", refused.Message, StringComparison.Ordinal);
    }
}
