// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Runtime.Exceptions;
using WiseOwl.Cobol.Runtime.IO;
using WiseOwl.Cobol.Frontend.Preprocessor;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// The compile-time <c>&gt;&gt;TURN</c> fold (ISO/IEC 1989:2023 §2023:7.3.25.4 GR1–GR8; TurnState) and the
/// exception-name catalog (§2023:14.6.13.1.1/.6 Table 13; ExceptionCatalog) — the pure-logic GRs the conformance
/// surface cannot reach directly (EC-I-O-WARNING's explicit-only toggle has no warning-raising operation in the
/// corpus; file-scoped TURN events; the strict succeeding-statements line rule).
/// </summary>
public sealed class TurnStateTests
{
    private static TurnState Build(params TurnEvent[] events) =>
        TurnState.Build(events, new EditionContext(EditionInfo.Of(2023)));

    [Fact]   // GR2: EC-ALL covers every exception-name…
    public void EcAll_EnablesAnyLevel3Name()
    {
        var ts = Build(new TurnEvent(5, [("EC-ALL", null)], On: true, WithLocation: false));
        Assert.True(ts.Enabled("EC-SIZE-ZERO-DIVIDE", null, 10));
        Assert.True(ts.Enabled("EC-USER-ANYTHING", null, 10));
    }

    [Fact]   // …except EC-I-O-WARNING, which toggles only explicitly (GR2/GR4).
    public void EcAll_DoesNotEnableIoWarning()
    {
        var ts = Build(new TurnEvent(5, [("EC-ALL", null)], On: true, WithLocation: false));
        Assert.False(ts.Enabled("EC-I-O-WARNING", null, 10));
        var explicitOn = Build(new TurnEvent(5, [("EC-I-O-WARNING", null)], On: true, WithLocation: false));
        Assert.True(explicitOn.Enabled("EC-I-O-WARNING", null, 10));
    }

    [Fact]   // GR3: a level-2 name covers its level-3 children — and no other family.
    public void Level2_EnablesItsChildrenOnly()
    {
        var ts = Build(new TurnEvent(5, [("EC-SIZE", null)], On: true, WithLocation: false));
        Assert.True(ts.Enabled("EC-SIZE-TRUNCATION", null, 10));
        Assert.False(ts.Enabled("EC-OVERFLOW-STRING", null, 10));
        Assert.False(ts.Enabled("EC-I-O-WARNING", null, 10));   // GR3 also excludes WARNING
    }

    /// <summary>§2023:14.9.28.4 GR14: the implicit TURN enables what is "not enabled for imperative-statement-1 by a TURN directive", so of a level-2 name of which one exception is turned
    /// off, that one is enabled and the others keep the TURN directive's LOCATION.</summary>
    [Fact]
    public void AnImplicitTurn_EnablesTheMissingNamesOfAPartlyEnabledFamily()
    {
        var directives = Build(new TurnEvent(5, [("EC-BOUND", null)], On: true, WithLocation: true),
            new TurnEvent(6, [("EC-BOUND-SUBSCRIPT", null)], On: false, WithLocation: false));
        var imp1 = directives.WithImplicitEnable([("EC-BOUND", null)], modes: 0, withLocation: false, 10);
        Assert.False(directives.Enabled("EC-BOUND-SUBSCRIPT", null, 10));
        Assert.True(imp1.Enabled("EC-BOUND-SUBSCRIPT", null, 10));
        Assert.True(imp1.Enabled("EC-BOUND-ODO", null, 10));
        Assert.True(imp1.WithLocation("EC-BOUND-ODO", null, 10));
        Assert.False(imp1.WithLocation("EC-BOUND-SUBSCRIPT", null, 10));
    }

    /// <summary>Two exception-checking PERFORMs that begin on one line: the inner statement has both implicit TURNs, and the handler of the inner has neither (GR14's TURN OFF ALL).</summary>
    [Fact]
    public void NestedImplicitTurnsOfOneLine_HoldTogether()
    {
        var outer = Build().WithImplicitEnable([("EC-BOUND", null)], modes: 0, withLocation: false, 10);
        var inner = outer.WithImplicitEnable([("EC-SIZE", null)], modes: 0, withLocation: false, 10);
        Assert.True(inner.Enabled("EC-BOUND-ODO", null, 10));
        Assert.True(inner.Enabled("EC-SIZE-OVERFLOW", null, 10));
        Assert.False(outer.Enabled("EC-SIZE-OVERFLOW", null, 10));
        var handler = inner.WithAllDisabledFrom(10);
        Assert.False(handler.Enabled("EC-BOUND-ODO", null, 10));
        Assert.False(handler.Enabled("EC-SIZE-OVERFLOW", null, 10));
    }

    /// <summary>What a compilation group can enable counts the names of the WHEN phrases as it counts those of the TURN directives; an unnamed exception stays out.</summary>
    [Theory]
    [InlineData("EC-ALL", true, true, true)]
    [InlineData("EC-BOUND", true, false, false)]
    [InlineData("EC-BOUND-ODO", true, false, false)]
    [InlineData("EC-BOUND-SUBSCRIPT", false, false, false)]
    [InlineData("EC-DATA-CONVERSION", false, false, true)]
    [InlineData("EC-SIZE", false, true, false)]
    public void AGroup_CanEnableWhatAWhenPhraseNames(string when, bool odo, bool zeroDivide, bool conversion)
    {
        foreach (var group in (GroupChecking[])[new(Build(), [when], 2023), new(Build(new TurnEvent(5, [(when, null)], On: true, WithLocation: false)), [], 2023)])
        {
            Assert.True(group.CanEnableAny);
            Assert.Equal((odo, zeroDivide, conversion), (group.CanEnable("EC-BOUND-ODO"), group.CanEnable("EC-SIZE-ZERO-DIVIDE"), group.CanEnable("EC-DATA-CONVERSION")));
            Assert.Equal((odo, conversion), (group.Reach.OdoReference, group.Reach.DataConversion));
        }
        Assert.False(new GroupChecking(Build(), [], 2023).CanEnableAny);
    }

    /// <summary>A hierarchy name expands to the exception-names of the edition the group is compiled for (§2002:7.2.19.3 GR2/GR3
    /// over §2002:14.5.12.1's list; §2014:7.3.20.3 GR3 over §2014:14.6.12.1's): the EC-DATA level-3 names of 2002 are
    /// CONVERSION, IMP, INCOMPATIBLE and PTR-NULL, and §2014 adds NOT-FINITE and OVERFLOW; EC-BOUND-OVERFLOW and
    /// EC-I-O-RECORD-CONTENT are later names too. The compile-time fold and the run-time profile answer alike.</summary>
    [Theory]
    [InlineData(2002, "EC-DATA", "EC-DATA-INCOMPATIBLE", true)]
    [InlineData(2002, "EC-DATA", "EC-DATA-CONVERSION", true)]
    [InlineData(2002, "EC-DATA", "EC-DATA-OVERFLOW", false)]
    [InlineData(2002, "EC-DATA", "EC-DATA-NOT-FINITE", false)]
    [InlineData(2002, "EC-ALL", "EC-DATA-OVERFLOW", false)]
    [InlineData(2002, "EC-ALL", "EC-BOUND-OVERFLOW", false)]
    [InlineData(2002, "EC-ALL", "EC-BOUND-SUBSCRIPT", true)]
    [InlineData(2002, "EC-ALL", "EC-USER-ANYTHING", true)]
    [InlineData(2014, "EC-DATA", "EC-DATA-OVERFLOW", true)]
    [InlineData(2014, "EC-ALL", "EC-BOUND-OVERFLOW", true)]
    [InlineData(2014, "EC-I-O", "EC-I-O-RECORD-CONTENT", false)]
    [InlineData(2014, "EC-ALL", "EC-FLOW-COMMIT", false)]
    [InlineData(2023, "EC-I-O", "EC-I-O-RECORD-CONTENT", true)]
    [InlineData(2023, "EC-DATA", "EC-DATA-OVERFLOW", true)]
    public void HierarchyName_ExpandsToTheEditionsOwnNames(int dialectLevel, string directive, string level3, bool covered)
    {
        var ts = TurnState.Build([new TurnEvent(5, [(directive, null)], On: true, WithLocation: false)], new EditionContext(EditionInfo.Of(dialectLevel)));
        Assert.Equal(covered, ts.Enabled(level3, null, 10));
        Assert.Equal(covered, ts.ProfileAt(10).Enabled(level3));
        Assert.Equal(covered, EcCheckingProfile.Of(ts.ProfileAt(10).Encoded).Enabled(level3));   // the wire form keeps the edition
    }

    [Fact]   // GR5: a directive applies to SUCCEEDING statements only — strict line comparison.
    public void Directive_AppliesToSucceedingStatementsOnly()
    {
        var ts = Build(new TurnEvent(5, [("EC-SIZE", null)], On: true, WithLocation: false));
        Assert.False(ts.Enabled("EC-SIZE-TRUNCATION", null, 5));   // same line — not yet in effect
        Assert.False(ts.Enabled("EC-SIZE-TRUNCATION", null, 3));   // before the directive
        Assert.True(ts.Enabled("EC-SIZE-TRUNCATION", null, 6));
    }

    [Fact]   // GR6/GR8: the LAST matching event wins — ON…OFF…ON toggles in source order.
    public void LastMatchingEventWins()
    {
        var ts = Build(
            new TurnEvent(5, [("EC-SIZE", null)], On: true, WithLocation: false),
            new TurnEvent(10, [("EC-ALL", null)], On: false, WithLocation: false),
            new TurnEvent(15, [("EC-SIZE-TRUNCATION", null)], On: true, WithLocation: false));
        Assert.True(ts.Enabled("EC-SIZE-TRUNCATION", null, 7));    // level-2 ON
        Assert.False(ts.Enabled("EC-SIZE-TRUNCATION", null, 12));  // EC-ALL OFF covers it
        Assert.True(ts.Enabled("EC-SIZE-TRUNCATION", null, 20));   // level-3 ON re-enables
        Assert.False(ts.Enabled("EC-SIZE-ZERO-DIVIDE", null, 20)); // the sibling stays off
    }

    [Fact]   // GR6/GR8: a file-scoped event applies only to that file connector.
    public void FileScopedEvent_AppliesOnlyToThatFile()
    {
        var ts = Build(new TurnEvent(5, [("EC-I-O-AT-END", "TF")], On: true, WithLocation: false));
        Assert.True(ts.Enabled("EC-I-O-AT-END", File("TF"), 10));
        Assert.True(ts.Enabled("EC-I-O-AT-END", File("tf"), 10));        // file-names compare by the Annex C fold (§2023:8.1.3.2 GR3)
        Assert.False(ts.Enabled("EC-I-O-AT-END", File("OTHER"), 10));
        Assert.False(ts.Enabled("EC-I-O-AT-END", null, 10));             // an unscoped query does not match
    }

    [Fact]   // §2023:14.9.28.4 GR14: the implicit enable of a WHEN phrase's file-name applies to the file that file-name identified.
    public void ImplicitEnable_OfAnIdentifiedFile_AppliesToThatFileAlone()
    {
        FileModel identified = File("TF"), other = File("TF");
        var ts = Build().WithImplicitEnable([("EC-I-O-AT-END", identified)], modes: 0, withLocation: false, imp1Line: 10);
        Assert.True(ts.Enabled("EC-I-O-AT-END", identified, 10));
        Assert.False(ts.Enabled("EC-I-O-AT-END", other, 10));            // another file, though spelled the same
        Assert.False(ts.Enabled("EC-I-O-AT-END", null, 10));
        Assert.Same(EcCheckingProfile.None, ts.ProfileAt(11));           // a file-scoped event is no activating statement's
    }

    /// <summary>§2023:14.9.28.4 GR14: a WHEN phrase that names an open mode names no exception-name, so it enables EC-I-O for the files in that mode alone, and what the mode is the
    /// run time knows. A directive that enables the name, or turns it off nearer to the statement, decides for every mode.</summary>
    [Fact]
    public void ImplicitEnable_OfAnOpenMode_EnablesNoFileWhateverItsMode()
    {
        const int input = 1 << (int)FileOpenMode.Input, output = 1 << (int)FileOpenMode.Output;
        FileModel f = File("F");
        var directives = Build(new TurnEvent(5, [("EC-I-O-AT-END", null)], On: true, WithLocation: false));
        var outer = directives.WithImplicitEnable([], modes: input, withLocation: true, imp1Line: 10);
        Assert.False(outer.Enabled("EC-I-O-LOGIC-ERROR", f, 10));
        Assert.Equal(new EnabledModes(input, input), outer.EnabledInModes("EC-I-O-LOGIC-ERROR", f, 10));
        Assert.Equal(default, outer.EnabledInModes("EC-I-O-WARNING", f, 10));       // §2023:7.3.25.4 GR3: a level-2 name does not cover it
        Assert.Equal(default, outer.EnabledInModes("EC-SIZE-OVERFLOW", null, 10));
        Assert.True(outer.Enabled("EC-I-O-AT-END", f, 10));                         // the directive's, whatever the mode
        Assert.Equal(default, outer.EnabledInModes("EC-I-O-AT-END", f, 10));
        Assert.True(outer.ReachAt(10).Function);                                    // something can be enabled there
        Assert.False(outer.ProfileAt(11).Enabled("EC-I-O-LOGIC-ERROR"));            // an activating statement references no file

        // a nested PERFORM adds its modes; the outer one's LOCATION stays for the mode both name
        var inner = outer.WithImplicitEnable([], modes: input | output, withLocation: false, imp1Line: 20);
        Assert.Equal(new EnabledModes(input | output, input), inner.EnabledInModes("EC-I-O-LOGIC-ERROR", f, 20));
        Assert.Equal(default, inner.WithAllDisabledFrom(30).EnabledInModes("EC-I-O-LOGIC-ERROR", f, 30));   // the handlers' TURN OFF ALL
    }

    /// <summary>A file a statement references, named <paramref name="name"/>.</summary>
    private static FileModel File(string name) => new() { CobolName = name, AssignTarget = name };

    [Fact]   // GR7: WITH LOCATION is a property of the ENABLING event.
    public void WithLocation_TracksTheEnablingEvent()
    {
        var ts = Build(
            new TurnEvent(5, [("EC-SIZE", null)], On: true, WithLocation: true),
            new TurnEvent(10, [("EC-SIZE", null)], On: true, WithLocation: false));
        Assert.True(ts.WithLocation("EC-SIZE-TRUNCATION", null, 7));
        Assert.False(ts.WithLocation("EC-SIZE-TRUNCATION", null, 12));   // re-enabled WITHOUT location
    }

    /// <summary>Whether a WHEN phrase's implicit TURN is assumed is asked of each condition by the hierarchy above it (§2023:14.9.28.4 GR14, §2023:7.3.25.4 GR2, GR3), so a
    /// condition no list holds (EC-USER-suffix, §2023:14.6.13.1.1) is answered as every other one is: enabled whatever a directive before the PERFORM said of its
    /// neighbours, its level-2 name or itself.</summary>
    [Theory]
    [InlineData("EC-ALL", "EC-USER-C", "EC-SIZE", "")]                       // a neighbour is enabled
    [InlineData("EC-USER", "EC-USER-C", "EC-USER", "EC-USER-C")]             // the name itself is disabled under its enabled family
    [InlineData("EC-ALL", "EC-USER-C", "EC-ALL", "EC-USER")]                 // the family is disabled
    [InlineData("EC-ALL", "EC-USER-C", "EC-ALL", "EC-USER-C")]
    [InlineData("EC-ALL", "EC-USER-C", "EC-USER-D", "")]
    [InlineData("EC-SIZE", "EC-SIZE-ZERO-DIVIDE", "EC-SIZE", "EC-SIZE-ZERO-DIVIDE")]
    [InlineData("EC-ALL", "EC-SIZE-ZERO-DIVIDE", "EC-ALL", "EC-SIZE")]
    public void WhenPhrase_EnablesEachConditionUnderItsNameThatIsNotEnabled(string when, string raised, string on, string off)
    {
        List<TurnEvent> directives = [new TurnEvent(1, [(on, null)], On: true, WithLocation: false)];
        if (off.Length > 0) directives.Add(new TurnEvent(2, [(off, null)], On: false, WithLocation: false));
        var before = Build([.. directives]);
        Assert.False(before.Enabled(raised, null, 10));
        var ts = before.WithImplicitEnable([(when, null)], modes: 0, withLocation: true, imp1Line: 10);
        Assert.True(ts.Enabled(raised, null, 10));
        Assert.True(ts.WithLocation(raised, null, 10));                          // the implicit directive contains LOCATION
        Assert.True(ts.ProfileAt(10).Enabled(raised));
        Assert.True(ts.ReachAt(10).Function);
        Assert.False(ts.WithAllDisabledFrom(20).Enabled(raised, null, 20));      // the handlers' TURN OFF ALL
        Assert.False(ts.WithAllDisabledFrom(20).ReachAt(20).Function);
        Assert.False(before.Enabled(raised, null, 30));                          // §2023:14.9.28.4 GR22: after the PERFORM as before it
    }

    /// <summary>No implicit directive is assumed for a condition that is enabled already: it keeps the LOCATION of the directive that enabled it (§2023:14.9.28.4 GR14,
    /// §2023:7.3.25.4 GR7), and a directive in imperative-statement-1 that disables it disables it.</summary>
    [Fact]
    public void WhenPhrase_LeavesAnEnabledConditionToItsDirective()
    {
        var ts = Build(
            new TurnEvent(1, [("EC-USER-C", null)], On: true, WithLocation: false),
            new TurnEvent(12, [("EC-USER-D", null)], On: false, WithLocation: false))
            .WithImplicitEnable([("EC-USER", null)], modes: 0, withLocation: true, imp1Line: 10);
        Assert.True(ts.Enabled("EC-USER-C", null, 10));
        Assert.False(ts.WithLocation("EC-USER-C", null, 10));
        Assert.True(ts.WithLocation("EC-USER-D", null, 10));
        Assert.False(ts.Enabled("EC-USER-D", null, 13));
        var inner = ts.WithImplicitEnable([("EC-ALL", null)], modes: 0, withLocation: false, imp1Line: 14);
        Assert.False(inner.WithLocation("EC-USER-D", null, 14));                 // the inner phrase enables what is disabled there
        Assert.True(inner.Enabled("EC-USER-D", null, 14));
        Assert.True(inner.WithLocation("EC-USER-E", null, 14));                  // and leaves the outer phrase's
    }

    /// <summary>A PERFORM inside another whose phrases enable nothing new adds nothing to the state, so the state of a statement does not grow with the depth it stands at. One that
    /// stands after a directive that disables something, or names another file or mode, does.</summary>
    [Fact]
    public void NestedWhenPhrases_AddWhatIsNotEnabled()
    {
        FileModel f = File("F"), g = File("G");
        int input = 1 << (int)FileOpenMode.Input, output = 1 << (int)FileOpenMode.Output;
        static int Events(TurnState state) => state.DirectivesAssumed;
        var outer = Build().WithImplicitEnable([("EC-USER", null), ("EC-I-O", f)], input | output, withLocation: true, imp1Line: 10);
        Assert.Equal(3, Events(outer));
        Assert.Equal(3, Events(outer.WithImplicitEnable([("EC-USER-C", null), ("EC-USER", null), ("EC-I-O-AT-END", f)], input, withLocation: false, imp1Line: 11)));
        Assert.Equal(5, Events(outer.WithImplicitEnable([("EC-ALL", null), ("EC-I-O-WARNING", null), ("EC-I-O", g)], 0, withLocation: false, imp1Line: 11)));
        Assert.Equal(5, Events(outer.WithAllDisabledFrom(12).WithImplicitEnable([("EC-USER", null)], 0, withLocation: false, imp1Line: 13)));
    }

    /// <summary>The directives of a group are read once for each question asked of them, whatever the number of PERFORMs that ask it.</summary>
    [Fact]
    public void ManyPerforms_ReadTheDirectivesNoMoreThanOneDoes()
    {
        static int Read(int performs)
        {
            var directives = Build([.. Enumerable.Range(0, 200).Select(i => new TurnEvent(10 * i + 1, [("EC-SIZE", null)], On: i % 3 != 0, WithLocation: false))]);
            for (int i = 0; i < performs; i++)
            {
                int line = 10 * i + 3;
                var enabled = directives.WithImplicitEnable([("EC-SIZE", null)], modes: 0, withLocation: false, line);
                Assert.True(enabled.Enabled("EC-SIZE-OVERFLOW", null, line));
                Assert.True(enabled.ProfileAt(line).Enabled("EC-SIZE-OVERFLOW"));
                enabled.ReachAt(line);
                var handler = directives.WithAllDisabledFrom(line + 1);
                Assert.False(handler.Enabled("EC-SIZE-OVERFLOW", null, line + 2));
                Assert.False(handler.ProfileAt(line + 2).Enabled("EC-SIZE-OVERFLOW"));
                handler.ReachAt(line + 2);
            }
            return directives.DirectivesRead;
        }
        Assert.Equal(Read(2), Read(200));
    }

    /// <summary>A directive for one file decides for that file (§2023:7.3.25.4 GR6, GR8), so a phrase that names EC-I-O, or an open mode, enables a file's conditions where a
    /// directive disabled them, though EC-I-O is enabled for the others.</summary>
    [Fact]
    public void WhenPhrase_EnablesAFileADirectiveDisabled()
    {
        FileModel f = File("F"), g = File("G");
        var directives = Build(
            new TurnEvent(1, [("EC-I-O", null)], On: true, WithLocation: false),
            new TurnEvent(2, [("EC-I-O", "F")], On: false, WithLocation: false));
        Assert.False(directives.Enabled("EC-I-O-AT-END", f, 10));
        var named = directives.WithImplicitEnable([("EC-I-O", null)], modes: 0, withLocation: true, imp1Line: 10);
        Assert.True(named.WithLocation("EC-I-O-AT-END", f, 10));
        Assert.True(named.Enabled("EC-I-O-AT-END", g, 10));
        Assert.False(named.WithLocation("EC-I-O-AT-END", g, 10));
        int input = 1 << (int)FileOpenMode.Input;
        var mode = directives.WithImplicitEnable([], modes: input, withLocation: true, imp1Line: 10);
        Assert.Equal(new EnabledModes(input, input), mode.EnabledInModes("EC-I-O-AT-END", f, 10));
        Assert.Equal(default, mode.EnabledInModes("EC-I-O-AT-END", g, 10));      // enabled whatever the mode
        Assert.True(mode.Enabled("EC-I-O-AT-END", g, 10));
    }

    [Fact]   // §2023:7.3.25.3 SR2 is the DIRECTIVE STAGE's (TurnDirectiveExceptionNameTests): a name that reaches
             // the fold unresolved is a broken hand-off, never a user error, so it throws and reports no COBOL0711.
    public void UnresolvedName_IsABrokenHandOff()
    {
        var edition = new EditionContext(EditionInfo.Of(2023));
        Assert.Throws<InvalidOperationException>(() => TurnState.Build(
            [new TurnEvent(5, [("EC-NOT-A-NAME", null)], On: true, WithLocation: false)], edition));
        Assert.Empty(edition.Diagnostics);
    }
}

/// <summary>ISO §2023:14.6.13.1.1/.6 Table 13 — the exception-name catalog's hierarchy, fatality, open families,
/// and the §2023:9.1.13.1 I-O status correspondence.</summary>
public sealed class ExceptionCatalogTests
{
    [Fact]   // §2023:14.6.13.1.1: EC-USER-<suffix> is an open family — level 3 under EC-USER, ALWAYS nonfatal (¶24505).
    public void EcUserFamily_IsOpenAndNonfatal()
    {
        Assert.True(ExceptionCatalog.TryGet("EC-USER-ANY-SUFFIX", out var info));
        Assert.Equal(3, info.Level);
        Assert.Equal("EC-USER", info.Level2Parent);
        Assert.Equal(EcFatality.Nonfatal, info.Fatality);
    }

    [Fact]   // Names are case-insensitive; level-2 and level-1 rows exist with the Hierarchy category.
    public void Hierarchy_LevelsAndCaseInsensitivity()
    {
        Assert.True(ExceptionCatalog.TryGet("ec-size", out var l2));
        Assert.Equal(2, l2.Level);
        Assert.Equal(EcFatality.Hierarchy, l2.Fatality);
        Assert.True(ExceptionCatalog.TryGet("EC-ALL", out var l1));
        Assert.Equal(1, l1.Level);
        Assert.True(ExceptionCatalog.UnderLevel2("EC-SIZE-TRUNCATION", "EC-SIZE"));
        Assert.False(ExceptionCatalog.UnderLevel2("EC-SIZE-TRUNCATION", "EC-OVERFLOW"));
    }

    [Fact]   // Table 13 fatality spot checks: every EC-SIZE-* and EC-PROGRAM-* row is fatal; the OVERFLOW pair
             // is nonfatal; EC-I-O-AT-END/-INVALID-KEY are nonfatal.
    public void Table13_FatalityCategories()
    {
        Assert.True(ExceptionCatalog.TryGet("EC-SIZE-ZERO-DIVIDE", out var zd) && zd.Fatality == EcFatality.Fatal);
        Assert.True(ExceptionCatalog.TryGet("EC-PROGRAM-NOT-FOUND", out var nf) && nf.Fatality == EcFatality.Fatal);
        Assert.True(ExceptionCatalog.TryGet("EC-OVERFLOW-STRING", out var os) && os.Fatality == EcFatality.Nonfatal);
        Assert.True(ExceptionCatalog.TryGet("EC-I-O-AT-END", out var ae) && ae.Fatality == EcFatality.Nonfatal);
    }

    [Fact]   // §2023:9.1.13.1: the I-O status → EC-I-O correspondence and the fatal status classes (3x/4x/7x/9x).
    public void IoStatusCorrespondence()
    {
        Assert.Equal("EC-I-O-AT-END", ExceptionCatalog.IoEcOfStatus("10"));
        Assert.Equal("EC-I-O-INVALID-KEY", ExceptionCatalog.IoEcOfStatus("23"));
        Assert.Equal("EC-I-O-PERMANENT-ERROR", ExceptionCatalog.IoEcOfStatus("35"));
        Assert.Equal("EC-I-O-WARNING", ExceptionCatalog.IoEcOfStatus("04"));
        Assert.Null(ExceptionCatalog.IoEcOfStatus("00"));
        Assert.False(ExceptionCatalog.IsFatalIoStatus("10"));
        Assert.False(ExceptionCatalog.IsFatalIoStatus("23"));
        Assert.True(ExceptionCatalog.IsFatalIoStatus("35"));
        Assert.True(ExceptionCatalog.IsFatalIoStatus("48"));
        Assert.True(ExceptionCatalog.IsFatalIoStatus("90"));
        // ⛔ AND THE BOUNDARY OF THE CORRESPONDENCE. '90' is this implementation's
        // §2023:9.1.13.11 implementor-defined status, which it uses for the §2023:13.18.34.4 GR6b LINAGE
        // value-rule violation — and the correspondence answers EC-I-O-IMP for it, because a '9' is
        // all a status can say. The condition §2023:13.18.34.4 GR6b 2 NAMES is EC-I-O-LINAGE, which is
        // not in §2023:9.1.13.1's list at all, so the connector carries the name beside the status and
        // FileRegistry.IoConditionName is the ONE place the two are combined. This assertion is the
        // reason that override exists: delete it and every LINAGE violation raises EC-I-O-IMP.
        Assert.Equal("EC-I-O-IMP", ExceptionCatalog.IoEcOfStatus(FileStatusCode.LinageValueViolation));
        Assert.NotEqual(0, ExceptionCatalog.IoBit(ExceptionCatalog.IoLinage));
    }

    [Fact]   // The mask-bit roundtrip: every status-raised name has a distinct bit (the per-statement enable mask).
    public void IoMaskBits_AreDistinctAndRoundTrip()
    {
        var seen = new HashSet<int>();
        foreach (string name in ExceptionCatalog.IoMaskNames.Concat(ExceptionCatalog.KeySequenceMaskNames))
        {
            int bit = ExceptionCatalog.IoBit(name);
            Assert.True(bit != 0, name);
            Assert.True(seen.Add(bit), $"duplicate bit for {name}");
        }
    }

    /// <summary>⛔ THE DIRECTION THAT WAS MISSING: every level-3 EC-I-O name Table 13 catalogues
    /// is a condition a file connector can set to exist, so every one needs a mask bit — without one,
    /// <c>&gt;&gt;TURN … CHECKING ON</c> enables nothing and a declarative for it silently never runs.
    /// EC-I-O-EOP and EC-I-O-EOP-OVERFLOW were catalogued with none; a name added to the catalog later fails
    /// here until it is given its bit (and, by the same token, a raise site).</summary>
    [Fact]
    public void EveryCataloguedEcIoName_HasAMaskBit()
    {
        var missing = ExceptionCatalog.Level3Rows
            .Where(r => ExceptionCatalog.IsIoName(r.Name) && ExceptionCatalog.IoBit(r.Name) == 0)
            .Select(r => r.Name).ToList();
        Assert.True(missing.Count == 0, "catalogued EC-I-O names with no mask bit: " + string.Join(", ", missing));
    }
}
