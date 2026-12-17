// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Backend;
using WiseOwl.Cobol.Lowering;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Runtime.Repository;
using Xunit;
using static WiseOwl.Cobol.Tests.Unit.Lowering.Tree.EmitTreeSamples;

namespace WiseOwl.Cobol.Tests.Unit.Lowering.Tree;

/// <summary>
/// A repository attribute as a node (kb/Work PB6912 step 2; <see cref="RepositoryAttributeNodes"/>): for every application of every encoding fixture of
/// <see cref="RepositoryReaderTests"/> (a unit's record, its tables, its formals, its returning item, the module record), the node passes the checker (D15: its constructor from
/// the runtime catalogue, every argument of the parameter's type). What each one encodes is the round trip's to prove:
/// RepositoryReaderTests compiles the printed attributes (<see cref="RepositoryAttributeText"/>) and reads each record back equal to its fixture.
/// </summary>
public sealed class RepositoryAttributeNodesTests
{
    public static TheoryData<string> Fixtures => [.. RepositoryReaderTests.Fixtures.Keys];

    [Theory]
    [MemberData(nameof(Fixtures))]
    public void EveryApplicationOfARecord_AsANode_IsClean(string fixture)
    {
        var record = RepositoryReaderTests.Fixtures[fixture];
        List<AttributeApplication> applications =
        [
            RepositoryAttributes.UnitAttribute(record.Kind, record.Name, record.ExternalizedName, record),
            .. RepositoryAttributes.TableAttributes(record),
            .. record.Formals.SelectMany(RepositoryAttributes.FormalAttributes),
            .. record.Returning is { } returning ? RepositoryAttributes.ReturningAttributes(returning) : [],
        ];
        var b = new EmitBuilder();
        using var scope = b.Family(EmitFamily.Repository);
        var module = new EmitModule([], b.Stamp(new ModuleDecl("M",
            [TypeOf(b, "C", attributes: [.. applications.Select(a => RepositoryAttributeNodes.Node(b, a))])],
            [RepositoryAttributeNodes.Node(b, RepositoryAttributes.ModuleAttribute("R", [new RepositoryUnitRow(record.Kind, record.Name, record.ExternalizedName)], 2023, hasSignatures: true))])));
        Assert.Empty(EmitTreeChecker.Check(module));
    }
}
