// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// The symbol table's configuration-section names tell the source element that declared a name from the ones it came down
/// through (ISO §2023:8.4.6.1; §2023:8.4.6.2.1 3); docs/rearchitecture/DESIGN-listing.md section 6.7.1, "Step 6b,
/// slice 4"): a switch condition-name declared in the SAME element as a level-88 of the spelling competes with it under
/// §2023:8.4.2.2.1, one declared in a nearer element hides it, one a tier farther out yields to it. The expected depths are
/// the containment distances §2023:8.4.6.2.1 GR3 counts: 0 for the element's own declaration, n for the n-th container's.
/// </summary>
public sealed class ConfigurationNamesTests
{
    private static SymbolTable NewTable() => new DataBinder().Symbols;

    /// <summary>A declaring word as the parser reads it: a declaration takes its token, where the name's entry stands.</summary>
    private static Antlr4.Runtime.IToken Word(string text) => new Antlr4.Runtime.CommonToken(0, text) { Line = 1, Column = 7 };

    [Fact]
    public void ADeclaredNameIsOwn_AnInheritedNameIsNot()
    {
        var container = NewTable();
        container.Configuration.DeclareSwitchCondition(Word("S-ON"), "SWITCH-1", isOn: true);
        var containee = NewTable();
        containee.Configuration.DeclareSwitchCondition(Word("OWN"), "SWITCH-2", isOn: true);
        containee.InheritConfigurationNames(container);

        Assert.True(containee.DeclaresConfigurationName(NameClasses.SwitchCondition, "S-ON"));
        Assert.Equal(1, containee.Configuration.SwitchConditionDepth("S-ON"));   // only the container declared it
        Assert.Equal(0, containee.Configuration.SwitchConditionDepth("OWN"));
        Assert.Equal(0, container.Configuration.SwitchConditionDepth("S-ON"));
        Assert.Equal(-1, containee.Configuration.SwitchConditionDepth("NOPE"));
    }

    [Fact]
    public void AContaineesOwnDeclarationWinsAndStaysOwn()
    {
        var container = NewTable();
        container.Configuration.DeclareSwitchCondition(Word("S-ON"), "SWITCH-1", isOn: true);
        var containee = NewTable();
        containee.Configuration.DeclareSwitchCondition(Word("S-ON"), "SWITCH-2", isOn: false);
        containee.InheritConfigurationNames(container);   // the containee's own declaration wins (§2023:12.3.4 GR1)

        Assert.Equal(0, containee.Configuration.SwitchConditionDepth("S-ON"));
    }

    [Fact]
    public void ADepthCountsEveryLevelADeclarationCameDown()
    {
        var outer = NewTable();
        outer.Configuration.DeclareSwitchCondition(Word("S-ON"), "SWITCH-1", isOn: true);
        var middle = NewTable();
        middle.InheritConfigurationNames(outer);
        var inner = NewTable();
        inner.InheritConfigurationNames(middle);

        Assert.Equal(0, outer.Configuration.SwitchConditionDepth("S-ON"));
        Assert.Equal(1, middle.Configuration.SwitchConditionDepth("S-ON"));
        Assert.Equal(2, inner.Configuration.SwitchConditionDepth("S-ON"));
    }

    [Fact]
    public void ANameIsCaseInsensitive_ForTheDepthQuestionToo()
    {
        var table = NewTable();
        table.Configuration.DeclareSwitchCondition(Word("S-On"), "SWITCH-1", isOn: true);
        Assert.Equal(0, table.Configuration.SwitchConditionDepth("s-ON"));
    }

    [Fact]
    public void ANearerDeclarationHidesAnInheritedSymbolicCharacter_AndHidesNothingElse()
    {
        var container = NewTable();
        container.Configuration.DeclareSymbolicCharacter(Word("SC-A"), "A", national: false);
        container.Configuration.DeclareSymbolicCharacter(Word("SC-B"), "B", national: false);
        var containee = NewTable();
        containee.InheritConfigurationNames(container);

        Assert.False(containee.Configuration.HidesSymbolic("SC-A"));

        // A name declared at depth 0 hides one inherited from depth 1 (§2023:8.4.6.2.1 GR3a); SC-B has no nearer declaration.
        containee.DataNames.DeclareDataName(new WiseOwl.Cobol.Compiler.Binding.Model.DataItem { Level = 1, CobolName = "SC-A", ClrName = "SC_A" }, "SC-A", method: null);

        Assert.True(containee.Configuration.HidesSymbolic("sc-a"));
        Assert.False(containee.Configuration.HidesSymbolic("SC-B"));
        Assert.True(containee.DeclaresConfigurationName(NameClasses.SymbolicCharacter, "SC-A"));   // hidden, never removed
    }
}
