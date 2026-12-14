// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;
using Regime = WiseOwl.Cobol.Compiler.Binding.PrototypeSignatures.ProgramPointerRegime;

namespace WiseOwl.Cobol.Tests.Unit.Architecture;

/// <summary>
/// ⛔ §2023:14.9.39.3 SR22 OVER A PROGRAM-POINTER PAIR IS DECIDED ONCE, IN THE REGIME THE STORE IS IN. A SET of a
/// program-pointer (<c>PointerStoreScreen.PointerAssignmentReason</c>), a SET TO ADDRESS OF PROGRAM
/// (<c>SetAddressBinder.BindSetProgramAddress</c>) and a program-address-identifier argument
/// (<c>PtrBinder.AddressConformanceReason</c>) ask one predicate, <c>PrototypeSignatures.ProgramPointerStore</c>. An argument passed BY
/// CONTENT or BY VALUE is held to the SET regime (§2023:14.8.2.3.3 GR2: "the same as if a SET statement were performed"), whose
/// SR22 constrains only a RESTRICTED receiver; BY REFERENCE is §2023:14.8.2.3.2 GR4b's "If either is a restricted pointer, both
/// shall be restricted", which is symmetric. The matrix pins both regimes, so a refinement cannot reach one route and not another.
/// </summary>
public sealed class ProgramPointerStoreDriftTests
{
    private static readonly CalleeSignature SigA = new([], null);
    private static readonly CalleeSignature SigAlso = new([], null);
    // One formal where SigA has none: the arity differs, which PrototypeSignatures.FirstDifference decides before it reads the formal.
    private static readonly CalleeSignature SigB = new(new LinkageFormal[1], null);

    /// <summary>(receiver, sender, SET regime verdict, BY REFERENCE regime verdict); "-" is unrestricted, A and A2 share a signature, B differs.</summary>
    public static TheoryData<string, string, string, string> Matrix => new()
    {
        { "-", "-", "None", "None" },
        { "A", "A", "None", "None" },
        { "A", "A2", "None", "None" },
        // SR22: a restricted receiver needs a sender associated with a program-prototype of the same signature.
        { "A", "-", "ReceiverRestricted", "ReceiverRestricted" },
        { "A", "B", "SignaturesDiffer", "SignaturesDiffer" },
        // SR22's condition is the RECEIVER being restricted: an unrestricted receiver takes any program-pointer by SET,
        // and only §2023:14.8.2.3.2 GR4b refuses it by reference.
        { "-", "A", "None", "SenderRestricted" },
    };

    [Theory]
    [MemberData(nameof(Matrix))]
    public void TheVerdict_IsSr22sInTheSetRegime_AndGr4bsByReference(string receiver, string sender, string set, string byReference)
    {
        Assert.Equal(set, Ask(Regime.Set, receiver, sender));
        Assert.Equal(byReference, Ask(Regime.ByReference, receiver, sender));
    }

    [Fact]
    public void ASignatureItsTablesDoNotHold_RaisesNoSecondFault()
    {
        // PrototypeSignatures.Differ: a restricted side whose prototype name was refused where it was declared has no signature.
        Assert.Equal("None", PrototypeSignatures.ProgramPointerStore(Regime.Set, "P", null, "Q", SigA).ToString());
        Assert.Equal("None", PrototypeSignatures.ProgramPointerStore(Regime.ByReference, "P", SigA, "Q", null).ToString());
    }

    [Fact]
    public void EveryProgramPointerStoreRoute_AsksTheOnePredicate()
    {
        (string File, string Member)[] routes =
        [
            ("Verbs/PtrBinder.cs", "internal string? AddressConformanceReason("),
            ("Verbs/PointerStoreScreen.cs", "internal string? PointerAssignmentReason("),
            ("Verbs/SetAddressBinder.cs", "internal BoundStatement BindSetProgramAddress("),
            ("Verbs/SetAddressBinder.cs", "private bool RestrictedReceiverNeedsPrototype("),
        ];
        foreach (var (file, member) in routes)
        {
            string text = File.ReadAllText(TestRepo.Src(["WiseOwl.Cobol.Compiler", "Binding", "Procedure", .. file.Split('/')]));
            int start = text.IndexOf(member, StringComparison.Ordinal);
            Assert.True(start >= 0, $"{file} {member} moved: update this guard");
            int next = text.IndexOf("\n    /// <summary>", start + member.Length, StringComparison.Ordinal);
            string body = next < 0 ? text[start..] : text[start..next];
            Assert.Contains("PrototypeSignatures.ProgramPointerStore(", body, StringComparison.Ordinal);
        }
    }

    private static string Ask(Regime regime, string receiver, string sender) =>
        PrototypeSignatures.ProgramPointerStore(regime, Prototype(receiver), Signature(receiver), Prototype(sender), Signature(sender)).ToString();

    private static string? Prototype(string name) => name == "-" ? null : "PROTO-" + name;

    private static CalleeSignature? Signature(string name) => name switch { "A" => SigA, "A2" => SigAlso, "B" => SigB, _ => null };
}
