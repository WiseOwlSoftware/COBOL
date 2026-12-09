// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System;
using System.Linq;
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.Passes;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// PHASE-05 Step 3 / PHASE-06 Step 3: the declared bind pipeline (<see cref="BindPipeline"/>) + its startup DAG
/// assert (<see cref="BindPipeline.ValidateDag"/>). These pin the ordering CONTRACT — a monotone Requires/Produces
/// chain over the per-unit resolve prefix (<see cref="BindPipeline.Build"/>) AND the whole-group middle-end tail
/// (<see cref="BindPipeline.GroupTail"/>) — proving it ACCEPTS the canonical order and REJECTS a reordering that
/// reads a fact before its producing pass. The real pipeline running green across the whole conformance battery is
/// the behavior-neutrality proof; here we pin the guard itself.
/// </summary>
public sealed class BindPipelineTests
{
    /// <summary>The REAL production chain — the per-unit resolve prefix concatenated with the group tail — is a
    /// valid monotone DAG that runs all the way to <see cref="PassPhase.StorageComputed"/>. Build's two
    /// declaration-context passes capture the program, but <see cref="BindPipeline.ValidateDag"/> only reads the
    /// Name/Requires/Produces metadata (never runs a pass), so a null program is safe here.</summary>
    [Fact]
    public void RealPipeline_FullChain_IsAMonotoneDag()
    {
        IPassInfo[] chain = [.. BindPipeline.Build(program: null!), .. BindPipeline.GroupTail()];
        BindPipeline.ValidateDag(chain);   // must not throw
        // The DAG runs all the way to the terminal phase, and the terminal pass IS the edition gate (P6 Step 4 /
        // exit criterion #6 — the VersionConformancePass is a NAMED pass, the manifest's last entry).
        Assert.Equal(PassPhase.EditionConformanceChecked, chain[^1].Produces);
        Assert.Equal("VersionConformancePass", chain[^1].Name);
    }

    /// <summary>The REDEFINES link is made before the first pass that measures an item (kb/Work PB5932 review R1-2): the layout
    /// reads a redefiner's overlay off <c>DataItem.RedefinesTarget</c> (<c>BitLayout</c>'s walk), and both the size limit and the
    /// REDEFINES entry rules (SR8's size screen) measure. The link shares a phase with both, so the DAG alone does not order
    /// them; this does.</summary>
    [Fact]
    public void LinkRedefinitions_RunsBeforeEveryPassThatMeasuresAnItem()
    {
        var names = Array.ConvertAll([.. BindPipeline.Build(program: null!)], p => p.Name);
        int link = Array.IndexOf(names, "LinkRedefinitions");
        Assert.True(link >= 0, "LinkRedefinitions is a pass of the per-unit resolve pipeline");
        Assert.True(link < Array.IndexOf(names, "CheckStorageLimits"), "the link precedes the size limit");
        Assert.True(link < Array.IndexOf(names, "ResolveRedefines"), "the link precedes the REDEFINES entry rules");
    }

    /// <summary>The storage passes after <see cref="PassPhase.FilesResolved"/> are ordered by declared edges, never by list position
    /// (kb/Work PB6666): the pointer pass asks the EXTERNAL backings and GLOBAL roots the linkage pass makes, the static routing reads
    /// the bridges and cells the pointer pass claims, and the group tail starts only once the per-unit prefix's last milestone is
    /// produced.</summary>
    [Fact]
    public void StoragePasses_RequireThePhaseOfThePassWhoseFactsTheyRead()
    {
        var passes = BindPipeline.Build(program: null!).ToDictionary(p => p.Name);
        Assert.Equal(passes["CallBindExternalAndGlobal"].Produces, passes["PtrBindBasedAndAddressables"].Requires);
        Assert.Equal(passes["PtrBindBasedAndAddressables"].Produces, passes["RouteStaticUnitStorage"].Requires);
        Assert.Equal(BindPipeline.Build(program: null!)[^1].Produces, BindPipeline.GroupTail()[0].Requires);
    }

    /// <summary>The static routing listed ahead of the pointer pass it reads is a startup error (kb/Work PB6666's scenario): it would
    /// see no BASED bridge or addressable cell and register the root as a plain static field.</summary>
    [Fact]
    public void ValidateDag_StaticRoutingBeforeTheStorageClaims_Throws()
    {
        var prefix = BindPipeline.Build(program: null!).ToList();
        int ptr = prefix.FindIndex(p => p.Name == "PtrBindBasedAndAddressables");
        int route = prefix.FindIndex(p => p.Name == "RouteStaticUnitStorage");
        (prefix[ptr], prefix[route]) = (prefix[route], prefix[ptr]);
        var ex = Assert.Throws<InvalidOperationException>(() => BindPipeline.ValidateDag([.. prefix]));
        Assert.Contains("RouteStaticUnitStorage", ex.Message);
    }

    /// <summary>A hand-built canonical chain (each pass requires only what a prior pass produced) validates.</summary>
    [Fact]
    public void ValidateDag_CanonicalOrder_DoesNotThrow()
    {
        var passes = new IPassInfo[]
        {
            new TestPass("a", PassPhase.None, PassPhase.TypesExpanded),
            new TestPass("b", PassPhase.TypesExpanded, PassPhase.UsageResolved),
            new TestPass("c", PassPhase.UsageResolved, PassPhase.UsageResolved),   // intermediate, no new milestone
            new TestPass("d", PassPhase.UsageResolved, PassPhase.StorageComputed),
        };
        BindPipeline.ValidateDag(passes);   // must not throw
    }

    /// <summary>A pass that requires a phase no preceding pass has produced is rejected — the reorder-before-prereq
    /// case (e.g. StorageFormPass placed before UsageCollectionPass produces its input). Mixed per-unit + group
    /// entries, exactly like the production chain.</summary>
    [Fact]
    public void ValidateDag_RequiresBeforeProduced_Throws()
    {
        var passes = new IPassInfo[]
        {
            new GroupBindPass("storage", PassPhase.UsageCollected, PassPhase.StorageComputed, PassFacility.Always, _ => { }),
            new GroupBindPass("usage", PassPhase.ProcedureBound, PassPhase.UsageCollected, PassFacility.Always, _ => { }),
        };
        var ex = Assert.Throws<InvalidOperationException>(() => BindPipeline.ValidateDag(passes));
        Assert.Contains("storage", ex.Message);
    }

    /// <summary>A pass whose Produces regresses below the running high-water mark is rejected (monotonicity).</summary>
    [Fact]
    public void ValidateDag_ProducesRegression_Throws()
    {
        var passes = new IPassInfo[]
        {
            new TestPass("a", PassPhase.None, PassPhase.FilesResolved),
            new TestPass("b", PassPhase.None, PassPhase.UsageResolved),   // regresses below FilesResolved
        };
        Assert.Throws<InvalidOperationException>(() => BindPipeline.ValidateDag(passes));
    }

    /// <summary>A group pass moved AHEAD of the resolve prefix it depends on is rejected — the cross-section
    /// ordering the ONE-chain validation exists to guard (P6 Step 3).</summary>
    [Fact]
    public void ValidateDag_GroupTailBeforeResolvePrefix_Throws()
    {
        IPassInfo[] chain = [.. BindPipeline.GroupTail(), .. BindPipeline.Build(program: null!)];
        Assert.Throws<InvalidOperationException>(() => BindPipeline.ValidateDag(chain));
    }

    /// <summary>A pass appending to a fact set in a phase the set does not admit is rejected: the Tier-B REDEFINES leaves
    /// are image-forced at RedefinesClassified or later, never while the types are still being expanded
    /// (<see cref="FactSetContract"/>; kb/Work PB2352).</summary>
    [Fact]
    public void ValidateDag_AppendInAPhaseTheSetDoesNotAdmit_Throws()
    {
        var passes = new IPassInfo[]
        {
            new TestPass("early", PassPhase.None, PassPhase.TypesExpanded, PassViews.Appends(FactSetKind.ImageForcedItems)),
        };
        var ex = Assert.Throws<InvalidOperationException>(() => BindPipeline.ValidateDag(passes));
        Assert.Contains("early", ex.Message);
        Assert.Contains("ImageForcedItems", ex.Message);
    }

    /// <summary>A pass reading a fact set whole in or before the phase of its last appender is rejected (§2023:8.3 (1): a whole
    /// read is legal only after the last phase that appends).</summary>
    [Fact]
    public void ValidateDag_WholeReadNotAfterTheLastAppender_Throws()
    {
        var passes = new IPassInfo[]
        {
            new TestPass("collect", PassPhase.None, PassPhase.UsageCollected, PassViews.Appends(FactSetKind.CharacterChannelItems)),
            new TestPass("read", PassPhase.UsageCollected, PassPhase.UsageCollected,
                PassViews.Of([], [], [FactSetKind.CharacterChannelItems])),
        };
        var ex = Assert.Throws<InvalidOperationException>(() => BindPipeline.ValidateDag(passes));
        Assert.Contains("read", ex.Message);
    }

    /// <summary>The same reader one phase later validates, and so does an append in an admitted phase.</summary>
    [Fact]
    public void ValidateDag_DeclaredViewsInTheirPhases_DoNotThrow()
    {
        var passes = new IPassInfo[]
        {
            new TestPass("collect", PassPhase.None, PassPhase.UsageCollected, PassViews.Appends(FactSetKind.CharacterChannelItems)),
            new TestPass("read", PassPhase.UsageCollected, PassPhase.StorageComputed,
                PassViews.Of([], [FactSetKind.CharacterChannelItems], [FactSetKind.CharacterChannelItems])),
        };
        BindPipeline.ValidateDag(passes);   // must not throw
    }

    /// <summary>⛔ THE DESCRIPTION-COMPLETION SUBSET IS READ OUT OF THE PIPELINE (kb/Work PB6447): a constant's LENGTH OF operand is
    /// completed ahead by exactly the passes of <see cref="BindPipeline.Build"/> that declare <see cref="IDescriptionCompletion"/>, in
    /// the pipeline's order, composing before inheriting. Pinned by name so a change to the subset is a change a reviewer sees.</summary>
    [Fact]
    public void DescriptionCompletion_IsThePipelinesDeclaredSubset_InItsOrder()
    {
        string[] names = Array.ConvertAll([.. BindPipeline.DescriptionCompletion], p => p.Name);
        Assert.Equal(["SynthesizeImpliedPictures", "ExpandTypes", "UsageInheritancePass", "InheritSignClauses"], names);
        var pipeline = Array.ConvertAll([.. BindPipeline.Build(program: null!)], p => p.Name);
        int[] at = Array.ConvertAll(names, n => Array.IndexOf(pipeline, n));
        Assert.Equal([.. at.Order()], at);
        Assert.True(at[^1] < Array.IndexOf(pipeline, "CheckStorageLimits"), "every description is complete before the size limit measures it");
        BindPipeline.ValidateDescriptionCompletion(BindPipeline.DescriptionCompletion);   // must not throw
    }

    /// <summary>A composing pass after an inheriting one is refused: the profile as written is recorded between the two stages.</summary>
    [Fact]
    public void ValidateDescriptionCompletion_ComposingAfterInheriting_Throws()
    {
        var all = BindPipeline.DescriptionCompletion;
        IDescriptionCompletion[] reordered = [.. all.Where(p => p.Stage is DescriptionStage.Inheritance),
            .. all.Where(p => p.Stage is DescriptionStage.Composition)];
        var ex = Assert.Throws<InvalidOperationException>(() => BindPipeline.ValidateDescriptionCompletion(reordered));
        Assert.Contains("follows the inheriting pass", ex.Message);
        Assert.Throws<InvalidOperationException>(() => BindPipeline.ValidateDescriptionCompletion([]));
    }

    private sealed record TestPass(string Name, PassPhase Requires, PassPhase Produces, PassViews Views = default) : IPassInfo
    {
        public PassFacility Serves => PassFacility.Always;
    }
}
