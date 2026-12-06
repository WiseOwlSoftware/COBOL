// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.Passes;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;
using WiseOwl.Cobol.Backend.CSharp;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>Every bind pass declares the facility it serves, or <see cref="PassFacility.Always"/> (kb/Work PB6817). The
/// interface member makes the declaration compulsory; this test pins WHICH passes are gated, so that gating one more pass, or
/// ungating one, is a deliberate edit here beside the reasoning in the pass's own source rather than a drive-by change, and
/// pins that each declaration names exactly one facility (a combined value would silently widen what enters the pass). The
/// gate is SOUND only if a skipped pass would have done nothing: <see cref="ASkippedPass_DoesNothing"/> enters every pass the
/// gate skips, on programs that lack its facility, and requires that it report nothing, append to no fact set and change no
/// byte of the emitted C#, so a rule added to a gated pass whose subject is not the facility fails here instead of vanishing
/// from the programs that lack it.</summary>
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

    /// <summary>Programs that each lack the facility of one or more gated passes; together they leave every gated pass
    /// skipped at least once (<see cref="TheCorpus_WitnessesEveryGatedPass"/>). PLAIN lacks every facility; FILE-TABLE has
    /// files, record areas and a fixed table and lacks the rest; OO-CLASS is a class whose method has no data of its own.</summary>
    public static TheoryData<string> Corpus()
    {
        var data = new TheoryData<string>();
        foreach (string k in Programs.Keys.Order(StringComparer.Ordinal)) data.Add(k);
        return data;
    }

    private static readonly Dictionary<string, string> Programs = new()
    {
        ["PLAIN"] = """
            IDENTIFICATION DIVISION.
            PROGRAM-ID. PLAIN.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 A PIC 9(4) VALUE 12.
            01 B PIC X(10) VALUE "HELLO".
            01 G.
               05 G1 PIC X(3).
               05 G2 PIC S9(3)V99 COMP-3.
            PROCEDURE DIVISION.
                COMPUTE A = A * 3 + 1.
                MOVE B TO G1.
                DISPLAY A " " B " " G.
                STOP RUN.
            """,
        ["FILE-TABLE"] = """
            IDENTIFICATION DIVISION.
            PROGRAM-ID. FILETABLE.
            ENVIRONMENT DIVISION.
            INPUT-OUTPUT SECTION.
            FILE-CONTROL.
                SELECT F ASSIGN TO "pb6817.dat" ORGANIZATION IS SEQUENTIAL.
            DATA DIVISION.
            FILE SECTION.
            FD F.
            01 F-REC PIC X(20).
            WORKING-STORAGE SECTION.
            01 T.
               05 T-E PIC 9(2) OCCURS 5 TIMES.
            01 I PIC 9(2).
            PROCEDURE DIVISION.
                PERFORM VARYING I FROM 1 BY 1 UNTIL I > 5
                    MOVE I TO T-E (I)
                END-PERFORM.
                OPEN OUTPUT F.
                MOVE T TO F-REC.
                WRITE F-REC.
                CLOSE F.
                STOP RUN.
            """,
        ["OO-CLASS"] = """
            IDENTIFICATION DIVISION.
            CLASS-ID. COUNTER.
            IDENTIFICATION DIVISION.
            OBJECT.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 N PIC 9(4) VALUE 0.
            PROCEDURE DIVISION.
            IDENTIFICATION DIVISION.
            METHOD-ID. BUMP.
            PROCEDURE DIVISION.
                ADD 1 TO N.
            END METHOD BUMP.
            END OBJECT.
            END CLASS COUNTER.
            """,
    };

    private sealed record Compiled(IReadOnlyList<string> Errors, IReadOnlyList<string> Warnings, string CSharp);

    private static Compiled Compile(string dir, string source)
    {
        string src = Path.Combine(dir, "p.cob");
        File.WriteAllText(src, source);
        var r = CompilerDriver.Compile(new CompilerDriver.Options(
            src, EditionInfo.Of(2023), Path.Combine(dir, "p.dll"), CheckOnly: false, SourceFormat: TestSourceFormat.Inline), new RoslynBackend());
        Assert.True(r.Success, "the drift program must compile: " + string.Join("; ", r.Errors));
        Assert.NotNull(r.GeneratedCsPath);
        return new Compiled(r.Errors, r.Warnings, File.ReadAllText(r.GeneratedCsPath!));
    }

    private static IReadOnlyList<FacilityWitness.Entry> Witnessed(string name, out Compiled gated, out Compiled entered)
    {
        string dir = ScratchDirectory.Create("pb6817facility");
        try
        {
            gated = Compile(dir, Programs[name]);
            var witness = new FacilityWitness();
            using (FacilityWitness.Install(witness)) entered = Compile(dir, Programs[name]);
            return witness.Entries;
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    /// <summary>Every pass the gate skips for a program, entered anyway, reports no diagnostic and appends to no fact set, and
    /// the compile it is part of emits exactly the C# and the diagnostics of the gated compile.</summary>
    [Theory]
    [MemberData(nameof(Corpus))]
    public void ASkippedPass_DoesNothing(string name)
    {
        var entries = Witnessed(name, out var gated, out var entered);
        Assert.NotEmpty(entries);
        foreach (var e in entries)
        {
            Assert.True(Gated.ContainsKey(e.Pass), $"{name}: the gate skipped '{e.Pass}', which is not a gated pass");
            Assert.True(e.Diagnostics.Count == 0,
                $"{name}: the skipped pass '{e.Pass}' reports when entered: {string.Join("; ", e.Diagnostics)}");
            Assert.True(e.Appends == 0, $"{name}: the skipped pass '{e.Pass}' appends {e.Appends} fact(s) when entered");
        }
        Assert.Equal(gated.Errors, entered.Errors);
        Assert.Equal(gated.Warnings, entered.Warnings);
        Assert.True(gated.CSharp == entered.CSharp, $"{name}: entering the skipped passes changes the emitted C#");
    }

    /// <summary>The corpus reaches every gated pass: each is skipped, and so witnessed, for at least one program.</summary>
    [Fact]
    public void TheCorpus_WitnessesEveryGatedPass()
    {
        var seen = new HashSet<string>(StringComparer.Ordinal);
        foreach (string name in Programs.Keys)
            foreach (var e in Witnessed(name, out _, out _)) seen.Add(e.Pass);
        Assert.Equal(Gated.Keys.Order(StringComparer.Ordinal), seen.Order(StringComparer.Ordinal));
    }

    /// <summary>An interface-only compilation group names its method slots as one with a class does (kb/Work PB6817 review
    /// R1-1): <c>OverrideResolver.ResolveOverrides</c> ends by naming every slot, an interface prototype's included, and a
    /// prototype named as its interface takes the class-named-method spelling (C# CS0542). Gating the step on class
    /// definitions alone emitted <c>void SHAPE();</c> in <c>interface SHAPE</c>, a member name that differs from the one the
    /// same interface publishes when a class shares its group.</summary>
    [Fact]
    public void AnInterfaceOnlyGroup_NamesAPrototypeNamedAsItsInterface()
    {
        const string source = """
            IDENTIFICATION DIVISION.
            INTERFACE-ID. SHAPE.
            PROCEDURE DIVISION.
            IDENTIFICATION DIVISION.
            METHOD-ID. SHAPE.
            PROCEDURE DIVISION.
            END METHOD SHAPE.
            END INTERFACE SHAPE.
            """;
        string dir = ScratchDirectory.Create("pb6817iface");
        try
        {
            string cs = Compile(dir, source).CSharp;
            string slot = NamingConvention.ClassNamedMethodName(DataItem.WordIdentifier("SHAPE"));
            Assert.Contains($"void {slot}(", cs, StringComparison.Ordinal);
        }
        finally { ScratchDirectory.Remove(dir); }
    }
}
