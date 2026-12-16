// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.Repository;
using WiseOwl.Cobol.Tests.Shared;
using Microsoft.CodeAnalysis;
using Microsoft.CodeAnalysis.CSharp;
using Microsoft.CodeAnalysis.CSharp.Syntax;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ NO RELATION COMPARES A RESTRICTED PROGRAM- OR FUNCTION-POINTER'S PROTOTYPE NAME AS WRITTEN:
/// each asks one of the pointer's two resolved restrictions.
/// <para>What such a pointer may CONTAIN is fixed by the SIGNATURE of the prototype it names (ISO §2023:13.18.60.4 GR25 / GR26:
/// "shall contain only … the address of a program with the same signature as that identified by the specified
/// program-prototype-name"), so §2023:14.9.39.3 SR20 / SR22 admit a SET between pointers restricted to two differently named
/// prototypes of one signature, and so do the rules that send to SET (§2023:14.8.2.3.3; §2023:9.3.6 4 c), 5 c), 6). Those ask
/// <c>PrototypeSignatures.SignatureRestriction</c> (the identity of the prototype's signature
/// <c>PrototypeSignatures.StampContentRestrictions</c> attached) or, with the unit's prototype tables in hand,
/// <c>PrototypeSignatures.Same</c>. The identity rules — §2023:9.3.6 3 e), §2023:14.8.2.3.2's "of the same type", §2023:14.8.3.3, the
/// pair-mode checks of §2023:9.3.8.2.3 and the signature graph itself (§2023:13.7.3 SR2) — compare the USAGE clause's
/// TO phrase by the prototype it NAMES, which is
/// <c>PrototypeSignatures.NamedRestriction</c>: the folded EXTERNALIZED name, so neither a spelling's case nor a
/// prototype's local word decides. A comparison of <c>PicInfo.RestrictedPrototypeName</c> itself is
/// neither relation: it would refuse two prototypes of one signature in a SET-governed relation. Behaviour is pinned by
/// <c>conformance:cases/_unassigned/pb2464_prototype_pointer_signature_type</c>,
/// <c>conformance:cases/_unassigned/pb2464_function_pointer_signature_type</c>,
/// <c>conformance:cases/14.8.2.3.2-Elementary-items-passed-by-reference/pb4107_restricted_pointer_identity_and_signature</c>
/// and the negatives <c>pb2464-typed-pointer-signature-mismatch</c> and <c>pb4107-*</c>.</para>
/// <para>A pointer decoded from another group's repository record is held to the same rule end to end
/// (<see cref="ADecodedPointer_MayContainWhatItsPrototypesSignatureAllows_NeverWhatItsNameDoes"/>; DESIGN-external-repository §6.4).</para>
/// </summary>
[Trait("Sweep", "tree")]
public sealed class PrototypePointerTypeDriftTests
{
    // ── decoded identities (DESIGN-external-repository §6.4 part 3) ─────────────────────────────────────

    /// <summary>The importing group: a prototype PA of one signature and a program holding a pointer restricted to it.</summary>
    private const string Importer = """
               IDENTIFICATION DIVISION.
               PROGRAM-ID. PA IS PROTOTYPE.
               DATA DIVISION.
               LINKAGE SECTION.
               01 X PIC 9(4).
               PROCEDURE DIVISION USING X.
               END PROGRAM PA.
               IDENTIFICATION DIVISION.
               PROGRAM-ID. GHOLD.
               ENVIRONMENT DIVISION.
               CONFIGURATION SECTION.
               REPOSITORY.
                   PROGRAM PA.
               DATA DIVISION.
               WORKING-STORAGE SECTION.
               01 PT IS TYPEDEF USAGE PROGRAM-POINTER TO PA.
               01 P TYPE PT.
               PROCEDURE DIVISION.
                   GOBACK.
               END PROGRAM GHOLD.
               """;

    /// <summary>A publishing group: <paramref name="prototype"/> with a formal of <paramref name="picture"/>, and a program
    /// PUB whose formal is a program-pointer restricted to it.</summary>
    private static string Publisher(string prototype, string picture) => $"""
               IDENTIFICATION DIVISION.
               PROGRAM-ID. {prototype} IS PROTOTYPE.
               DATA DIVISION.
               LINKAGE SECTION.
               01 X PIC {picture}.
               PROCEDURE DIVISION USING X.
               END PROGRAM {prototype}.
               IDENTIFICATION DIVISION.
               PROGRAM-ID. PUB.
               ENVIRONMENT DIVISION.
               CONFIGURATION SECTION.
               REPOSITORY.
                   PROGRAM {prototype}.
               DATA DIVISION.
               WORKING-STORAGE SECTION.
               01 PT IS TYPEDEF USAGE PROGRAM-POINTER TO {prototype}.
               LINKAGE SECTION.
               01 L TYPE PT.
               PROCEDURE DIVISION USING L.
                   GOBACK.
               END PROGRAM PUB.
               """;

    /// <summary>A pointer read from ANOTHER group's published record (rendered into a module and read back,
    /// <c>RepositoryReader</c>) and decoded into the importing group (<c>RepositoryCodec.Decode</c>, which stamps it with
    /// the identity of its prototype's decoded signature) may contain what its prototype's SIGNATURE allows, never what its
    /// name does (ISO §2023:13.18.60.4 GR25: "the address of a program with the same signature as that identified by the
    /// specified program-prototype-name"): a prototype named otherwise with the group's signature shares the group
    /// pointer's content restriction, one named like the group's prototype with another signature gets another, and two
    /// such records decoded in turn keep one each.</summary>
    [Fact]
    public void ADecodedPointer_MayContainWhatItsPrototypesSignatureAllows_NeverWhatItsNameDoes()
    {
        var importer = RepositoryCodecTests.Bind(Importer, 2023);
        var held = importer.Units.Single(u => u.Name == "GHOLD").Data.Forest.WorkingStorageRoots.Single(r => r.CobolName == "P");
        DataItem DecodedPointer(string prototype, string picture)
        {
            var publisher = RepositoryCodecTests.Bind(Publisher(prototype, picture), 2023);
            var record = RepositoryReaderTests.ReadLibrary([RepositoryCodecTests.RecordOf(publisher, publisher.Units.Single(u => u.Name == "PUB"))]).Single();
            return RepositoryCodec.Decode(record).Formals.Single().Item;
        }

        string groupContent = PrototypeSignatures.SignatureRestriction(held)!;
        Assert.StartsWith(PrototypeSignatures.CanonicalPrefix, groupContent, StringComparison.Ordinal);

        var sameSignature = DecodedPointer("PB", "9(4)");
        Assert.Equal(groupContent, PrototypeSignatures.SignatureRestriction(sameSignature));

        var sameName = DecodedPointer("PA", "X(2)");
        Assert.NotEqual(groupContent, PrototypeSignatures.SignatureRestriction(sameName));
        Assert.StartsWith(PrototypeSignatures.CanonicalPrefix, PrototypeSignatures.SignatureRestriction(sameName), StringComparison.Ordinal);

        var again = DecodedPointer("PA", "S9(3)");
        Assert.NotEqual(PrototypeSignatures.SignatureRestriction(sameName), PrototypeSignatures.SignatureRestriction(again));
        Assert.NotEqual(groupContent, PrototypeSignatures.SignatureRestriction(again));
        Assert.Equal(groupContent, PrototypeSignatures.SignatureRestriction(held));   // decoding moved no group pointer
    }
}
