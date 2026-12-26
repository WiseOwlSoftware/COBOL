// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Oo;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;
using WiseOwl.Cobol.Frontend.Pipeline;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ A RUN-TIME DESCRIPTION NAMES A CLASS OR AN INTERFACE BY ITS IDENTITY, NEVER BY ITS WORD (DESIGN-external-repository
/// §2023:6.4). A word is per source element; two separately compiled groups name one class by its EXTERNALIZED
/// name (ISO §2023:11.3.4 GR1: "literal-1, if specified, is the name of the class that is externalized to the operating
/// environment"; §2023:11.6.4 GR1 for an interface), and the run-time relations compare the descriptions of the two (§2023:14.9.4.4
/// GR3 d), §2023:14.8.2.3.2 rule 3: "the same object-class-name"). So <c>ItemDescriptions.Of</c> spells the class or
/// interface a description names, and every class and interface of its facts, by the externalized name, while the
/// compile-time SET table (<c>ObjectReferenceFacts.SetOperand</c>), which relates two descriptions of one scope, keeps the words.
/// The fixture's class and interface are each declared with one word and externalized under another.
/// </summary>
public sealed class ObjectReferenceIdentityDescriptionTests
{
    private const string Source = """
               IDENTIFICATION DIVISION.
               INTERFACE-ID. I1 AS "PB2104-SPEAKER".
               END INTERFACE I1.

               IDENTIFICATION DIVISION.
               CLASS-ID. K1 AS "PB2104-ACCOUNT" INHERITS FROM BASE.
               ENVIRONMENT DIVISION.
               CONFIGURATION SECTION.
               REPOSITORY.
                   CLASS BASE
                   INTERFACE I1 AS "PB2104-SPEAKER".
               IDENTIFICATION DIVISION.
               OBJECT. IMPLEMENTS I1.
               END OBJECT.
               END CLASS K1.

               IDENTIFICATION DIVISION.
               PROGRAM-ID. P2104D.
               ENVIRONMENT DIVISION.
               CONFIGURATION SECTION.
               REPOSITORY.
                   CLASS K1 AS "PB2104-ACCOUNT"
                   INTERFACE I1 AS "PB2104-SPEAKER".
               DATA DIVISION.
               LINKAGE SECTION.
               01 L-K USAGE OBJECT REFERENCE K1.
               01 L-I USAGE OBJECT REFERENCE I1.
               PROCEDURE DIVISION USING L-K L-I.
                   GOBACK.
               END PROGRAM P2104D.
        """;

    /// <summary>The two formals of P2104D and the class table of the bind that bound them (the unit's data binder holds it),
    /// with the unit, whose host entry carries the descriptions the binder built for the backend.</summary>
    private static (DataItem Class, DataItem Interface, OoClassTable Classes, BoundUnit Unit) Bind()
    {
        string path = Path.Combine(Path.GetTempPath(), $"objrefidentity_{Guid.NewGuid():N}.cob");
        File.WriteAllText(path, Source);
        try
        {
            var diags = new DiagnosticBag();
            var frontend = new FrontendDriver(new FrontendOptions { InitialFormat = TestSourceFormat.Inline, Edition = EditionInfo.Of(2023) });
            var parsed = frontend.Parse(path, diags);
            var tree = parsed.Tree;
            Assert.False(diags.HasErrors, string.Join("\n", diags.Diagnostics));
            var edition = new EditionContext(EditionInfo.Of(2023));
            var driver = new CompilationGroupBinder();
            var comp = driver.Bind(tree!, edition, parsed.Directives);
            Assert.True(edition.Diagnostics.Count == 0, string.Join("\n", edition.Diagnostics));
            var unit = comp.Units.Single(u => u.Name == "P2104D");
            var formals = unit.Data.Linkage.Formals;
            return (formals[0].Item, formals[1].Item, driver.Session.OoClasses, unit);
        }
        finally { FileHarness.TryDelete(path); }
    }

    [Fact]
    public void AClassDescription_NamesTheClassAndItsLineageByIdentity()
    {
        var (item, _, classes, _) = Bind();
        var d = ActivationDescriptions.Of(item, classes)!;
        Assert.Equal(CobolNames.Fold("PB2104-ACCOUNT"), d.ObjectName);
        Assert.Equal([CobolNames.Fold("PB2104-ACCOUNT"), CobolNames.Fold("WiseOwl.Cobol.Runtime.BASE")], d.ObjectClasses!);
        // K1's own IMPLEMENTS, then BASE's (§2023:16.2; §2023:11.8.4 GR2c).
        Assert.Equal([CobolNames.Fold("PB2104-SPEAKER"), CobolNames.Fold("WiseOwl.Cobol.Runtime.BaseInterface")], d.ObjectInterfaces!);
    }

    [Fact]
    public void AnInterfaceDescription_NamesTheInterfaceByIdentity()
    {
        var (_, item, classes, _) = Bind();
        var d = ActivationDescriptions.Of(item, classes)!;
        Assert.Equal(CobolNames.Fold("PB2104-SPEAKER"), d.ObjectName);
        Assert.Equal([CobolNames.Fold("PB2104-SPEAKER")], d.ObjectInterfaces!);
    }

    [Fact]   // The readers that hold no class table (a prototype's signature identity) spell the same name: the description carries it.
    public void ADescriptionWithNoClassTable_SpellsTheIdentityTheDescriptorCarries()
    {
        var (klass, iface, _, _) = Bind();
        Assert.Equal("PB2104-ACCOUNT", klass.Pic!.ObjectRef!.Value.Identity);
        Assert.Equal("PB2104-SPEAKER", iface.Pic!.ObjectRef!.Value.Identity);
        Assert.Equal(CobolNames.Fold("PB2104-ACCOUNT"), ItemDescriptions.Of(klass)!.ObjectName);
        Assert.Equal(CobolNames.Fold("PB2104-SPEAKER"), ItemDescriptions.Of(iface)!.ObjectName);
    }

    [Fact]
    public void TheCompileTimeSetOperand_KeepsTheWords()
    {
        var (item, _, classes, _) = Bind();
        var operand = ObjectReferenceFacts.SetOperand(classes, item.Pic!.ObjectRef!.Value);
        Assert.Equal("K1", operand.Name);
        Assert.Equal(["K1", OoClassSymbol.ImportedKey("WiseOwl.Cobol.Runtime.BASE")], operand.Classes);
        Assert.Equal(["I1", OoInterfaceSymbol.ImportedKey("WiseOwl.Cobol.Runtime.BaseInterface")], operand.Interfaces);   // BASE's (§2023:16.2)
    }

    /// <summary>The descriptions the backend renders are the builder's, written at bind time: P2104D publishes a
    /// host entry, so its formals carry the class-table answer, identities and all, and no emitter asks the table.</summary>
    [Fact]
    public void TheBoundFormalDescriptions_AreTheBuildersAnswer()
    {
        var (klass, iface, classes, unit) = Bind();
        Assert.Equal(2, unit.FormalDescriptions.Count);
        foreach (var (item, bound) in new[] { (klass, unit.FormalDescriptions[0]!), (iface, unit.FormalDescriptions[1]!) })
        {
            var built = ActivationDescriptions.Of(item, classes)!;
            Assert.Equal(built.ObjectName, bound.ObjectName);
            Assert.Equal(built.ObjectClasses, bound.ObjectClasses);
            Assert.Equal(built.ObjectInterfaces, bound.ObjectInterfaces);
        }
    }
}
