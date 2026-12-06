// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System;
using System.Collections.Generic;
using System.Linq;
using WiseOwl.Cobol.Compiler.Binding.Passes;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>Every bind pass declares the facility it serves, or <see cref="PassFacility.Always"/> (kb/Work PB6817). The
/// interface member makes the declaration compulsory; this test pins WHICH passes are gated, so that gating one more pass, or
/// ungating one, is a deliberate edit here beside the reasoning in the pass's own source rather than a drive-by change, and
/// pins that each declaration names exactly one facility (a combined value would silently widen what enters the pass).</summary>
public sealed class PassFacilityDriftTests
{
    private static readonly Dictionary<string, PassFacility> Gated = new()
    {
        ["CheckAlignedClauses"] = PassFacility.Aligned,
        ["CheckCodeSetRecordItems"] = PassFacility.CodeSet,
        ["CheckCommunicationRecords"] = PassFacility.Communication,
        ["CheckConstantRecordSubtrees"] = PassFacility.ConstantRecord,
        ["CheckGroupValueDeclarations"] = PassFacility.GroupValue,
        ["DynamicResolve"] = PassFacility.OccursDynamic,
        ["GateFileRecordByteSurface"] = PassFacility.Files,
        ["MarkFileRecordImageLeaves"] = PassFacility.Files,
        ["OccursKeyResolve"] = PassFacility.OccursKeys,
        ["OdoResolve"] = PassFacility.Occurs,
        ["OoRouteMethodRedefinesBackings"] = PassFacility.MethodScopedRoots,
        ["ResolveRecordFormat"] = PassFacility.RecordFormat,
        ["ResolveReports"] = PassFacility.Reports,
        ["ResolveTableValues"] = PassFacility.TableValues,
    };

    [Fact]
    public void EveryPassDeclaresOneFacility_AndTheGatedSetIsPinned()
    {
        IPassInfo[] chain = [.. BindPipeline.Build(program: null!), .. BindPipeline.GroupTail()];
        foreach (var p in chain)
        {
            uint bits = (uint)p.Serves;
            Assert.True(bits != 0 && (bits & (bits - 1)) == 0, $"pass '{p.Name}' must declare exactly one PassFacility, not {p.Serves}");
        }
        var actual = chain.Where(p => p.Serves != PassFacility.Always).ToDictionary(p => p.Name, p => p.Serves);
        Assert.Equal(Gated.OrderBy(kv => kv.Key), actual.OrderBy(kv => kv.Key));
    }
}
