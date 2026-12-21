// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using Xunit;
using Fault = WiseOwl.Cobol.Compiler.Binding.Model.StrongTypeModel.DataPointerStoreFault;
using Restriction = WiseOwl.Cobol.Compiler.Binding.Model.StrongTypeModel.TypeRestriction;
using WiseOwl.Cobol.Editions;

namespace WiseOwl.Cobol.Tests.Unit.Architecture;

/// <summary>
/// ⛔ §2023:14.9.39.3 SR19 OVER A DATA-POINTER PAIR IS DECIDED ONCE. SET Format 7 and a data-address-identifier
/// argument (§2023:14.8.2.3.2, "If either is a restricted pointer, both shall be restricted and of the same type") ask one
/// predicate, <c>StrongTypeModel.DataPointerStore</c>. The matrix pins it to both wordings of the rule at once.
/// </summary>
public sealed class DataPointerStoreDriftTests
{
    private static readonly Restriction None = default;
    private static readonly Restriction A = new("TYPE-A", null);
    private static readonly Restriction B = new("TYPE-B", null);

    public static TheoryData<string, string, Fault> Matrix => new()
    {
        { "-", "-", Fault.None },
        { "A", "A", Fault.None },
        { "A", "-", Fault.ReceiverRestricted },
        { "A", "B", Fault.ReceiverRestricted },
        { "-", "A", Fault.SenderRestricted },
    };

    [Theory]
    [MemberData(nameof(Matrix))]
    public void TheVerdict_IsSr19s_AndAgreesWithTheArgumentRule(string receiver, string sender, Fault expected)
    {
        Restriction r = Of(receiver), s = Of(sender);
        var fault = StrongTypeModel.DataPointerStore(r, s, EditionInfo.Latest);
        Assert.Equal(expected, fault);
        // §2023:14.8.2.3.2's wording of the same relation: either restricted, and not both restricted to the same type.
        bool argumentRule = (r.IsRestricted || s.IsRestricted) && !StrongTypeModel.SameRestriction(r, s, EditionInfo.Latest);
        Assert.Equal(argumentRule, fault is not Fault.None);
    }

    private static Restriction Of(string name) => name switch { "A" => A, "B" => B, _ => None };
}
