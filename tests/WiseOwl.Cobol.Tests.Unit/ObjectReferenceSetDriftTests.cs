// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ ISO §2023:14.9.39.3's SET FORMAT 5 TABLE (SR8 / SR10 / SR12 / SR14) IS WRITTEN ONCE, IN THE RUNTIME, AND BOTH PHASES ASK IT.
/// The compiler asks it for every pair it sees (<c>OoConformance.ObjectRefAssignmentMismatch</c>), the run
/// time for the pairs no compilation sees — §2023:9.3.6 match rule 6 across a universal INVOKE, and §2023:14.8.2.3.3 / §2023:14.8.3.3 at a
/// CALL located at run time (<c>ActivationClauses.MaySet</c>, <see cref="ReturningConformance"/>). A run-time arm of <c>_ =&gt; true</c> is wrong,
/// because the table would live only in the compiler, over a class table the run time does not have: a method returning an
/// UNRELATED class would match, and the delivery would raise EC-OO-UNIVERSAL where rule 6 makes the invocation EC-OO-METHOD. So
/// the compiler's entry delegates to the table, the run-time relations ask it, and the table answers each arm from the class
/// facts an operand carries.
/// </summary>
[Trait("Sweep", "tree")]
public sealed class ObjectReferenceSetDriftTests
{
    private static ObjectReferenceOperand Class(string name, bool factory = false, bool only = false,
        string[]? classes = null, string[]? interfaces = null) =>
        new(ObjectReferenceKind.ObjectClass, name, factory, only, classes ?? [name], interfaces ?? []);

    /// <summary>Each arm, from the facts alone — the same answers the compiler's SET screens give (the conformance goldens
    /// <c>2002/pb2463_universal_returning_set_match</c> run them through a universal INVOKE).</summary>
    [Fact]
    public void TheTable_AnswersEachArmFromTheClassFacts()
    {
        var sub = Class("S", classes: ["S", "P"], interfaces: ["IB", "IA"]);
        var parent = Class("P", classes: ["P"]);
        var other = Class("O");
        var ifaceA = new ObjectReferenceOperand(ObjectReferenceKind.Interface, "IA", false, false, null, ["IA"]);
        var ifaceB = new ObjectReferenceOperand(ObjectReferenceKind.Interface, "IB", false, false, null, ["IB", "IA"]);
        var universal = new ObjectReferenceOperand(ObjectReferenceKind.Universal, null, false, false, null, null);
        var activeInM = new ObjectReferenceOperand(ObjectReferenceKind.ActiveClass, "M", false, false, ["M"], []);
        var activeReceiver = new ObjectReferenceOperand(ObjectReferenceKind.ActiveClass, "Q", false, false, ["Q"], []);

        Assert.Null(ObjectReferenceSet.Refusal(sub, parent, ObjectReferenceSet.Rules2023));                                    // SR12 a)2. subclass
        Assert.Contains("SR12a.2", ObjectReferenceSet.Refusal(sub, other, ObjectReferenceSet.Rules2023));                     // unrelated
        Assert.Contains("SR12a.1", ObjectReferenceSet.Refusal(sub, Class("S", only: true), ObjectReferenceSet.Rules2023));    // ONLY receiver
        Assert.Contains("SR12a.3", ObjectReferenceSet.Refusal(sub, Class("S", factory: true), ObjectReferenceSet.Rules2023)); // FACTORY differs
        Assert.Null(ObjectReferenceSet.Refusal(sub, ifaceA, ObjectReferenceSet.Rules2023));                                     // SR10 b)2.
        Assert.Contains("SR10 b)2.", ObjectReferenceSet.Refusal(other, ifaceA, ObjectReferenceSet.Rules2023));
        Assert.Null(ObjectReferenceSet.Refusal(ifaceB, ifaceA, ObjectReferenceSet.Rules2023));                                  // SR10 a)
        Assert.Contains("SR10 a)", ObjectReferenceSet.Refusal(ifaceA, ifaceB, ObjectReferenceSet.Rules2023));
        Assert.Contains("SR12 —", ObjectReferenceSet.Refusal(universal, parent, ObjectReferenceSet.Rules2023));                 // closed list
        Assert.Null(ObjectReferenceSet.Refusal(universal, universal, ObjectReferenceSet.Rules2023));                            // SR8
        Assert.Null(ObjectReferenceSet.Refusal(activeInM, Class("M"), ObjectReferenceSet.Rules2023));                           // SR12 b)2.
        Assert.Contains("SR12b.2", ObjectReferenceSet.Refusal(activeInM, parent, ObjectReferenceSet.Rules2023));
        Assert.Null(ObjectReferenceSet.Refusal(activeInM, activeReceiver, ObjectReferenceSet.Rules2023));                       // SR14 a)
        Assert.Contains("SR14", ObjectReferenceSet.Refusal(sub, activeReceiver, ObjectReferenceSet.Rules2023));
        Assert.Contains("unresolvable", ObjectReferenceSet.Refusal(Class("X", classes: null) with { Classes = null }, parent, ObjectReferenceSet.Rules2023));
    }

    /// <summary>A refusal prints the operand's <see cref="ObjectReferenceOperand.DisplayName"/>, the word as written, while the
    /// comparison reads <see cref="ObjectReferenceOperand.Name"/>, the key: a message never prints the key when a
    /// display name is set, and the display name takes no part in the comparison.</summary>
    [Fact]
    public void TheTable_PrintsTheDisplayNameAndComparesTheKey()
    {
        const string KeyI = "IB", KeyC = "CB", WrittenI = "IႠB", WrittenC = "CႠB";
        var recv = new ObjectReferenceOperand(ObjectReferenceKind.Interface, KeyI, false, false, null, [KeyI], WrittenI);
        var send = new ObjectReferenceOperand(ObjectReferenceKind.ObjectClass, KeyC, false, false, [KeyC], [], WrittenC);

        string refusal = ObjectReferenceSet.Refusal(send, recv, ObjectReferenceSet.Rules2002)!;
        Assert.Contains(WrittenC, refusal);
        Assert.Contains(WrittenI, refusal);
        Assert.DoesNotContain("", refusal);
        Assert.Contains(WrittenC, send.Spelled);
        Assert.Null(ObjectReferenceSet.Refusal(send with { Interfaces = [KeyI], DisplayName = "other" }, recv, ObjectReferenceSet.Rules2002));
    }
}
