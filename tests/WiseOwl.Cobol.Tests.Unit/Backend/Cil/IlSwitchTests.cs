// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using System.Reflection.Emit;
using WiseOwl.Cobol.Backend.Cil.Emission;
using WiseOwl.Cobol.Compiler.Backend;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Lowering;
using WiseOwl.Cobol.Lowering.Tree;
using Xunit;
using Switch = WiseOwl.Cobol.Lowering.Tree.Switch;

namespace WiseOwl.Cobol.Tests.Unit.Backend.Cil;

/// <summary>The jump of a <see cref="Switch"/> on sparse values and of a <see cref="StringSwitch"/>: the section it reaches, and that finding it costs the logarithm of the number of cases.</summary>
public sealed class IlSwitchTests
{
    private static readonly PrimitiveType Int = new(Primitive.Int32);
    private static readonly PrimitiveType Bool = new(Primitive.Boolean);
    private static readonly PrimitiveType Str = new(Primitive.String);

    /// <summary>The case strings: in no order, of several lengths, some the beginning of another, some outside ASCII, and the empty string.</summary>
    private static string Key(int i) => i == 3 ? "" : (i % 3 == 0 ? "K" : i % 3 == 1 ? "\u00e9" : "k") + i * 7919L % 1009 + (i % 5 == 0 ? "X" : "");
    private static int Number(int i) => i == 1 ? int.MinValue / 2 : (int)(i * 7919L % 1009 * 100 - 50000);

    /// <summary><c>static int Text(string v, bool g)</c>: <paramref name="cases"/> constants, the guard <c>g</c> after the first half of them, 1000 + the case's number returned, 1 for the guard, 2 for
    /// none; <c>static int Sparse(int n)</c>: the same without a guard.</summary>
    private static EmitModule Module(int cases)
    {
        ParameterDecl P(string name, EmitType type) => new(name, type, Nullability.Oblivious, null);
        Block Returns(int value) => new([new Return(new Constant(Int, value))]);
        var sections = ImmutableArray.CreateBuilder<StringSwitchSection>();
        for (int i = 0; i < cases; i++)
        {
            if (i == cases / 2) sections.Add(new StringSwitchSection([new GuardCase(new Load(new ParamPlace(1, "g", Bool)))], Returns(1)));
            sections.Add(new StringSwitchSection([new ConstantCase(new Constant(Str, Key(i)))], Returns(1000 + i)));
        }
        var text = new MethodDecl("Text", [P("v", Str), P("g", Bool)], Int, Nullability.Oblivious, true, Visibility.Public,
            new Block([new StringSwitch(new Load(new ParamPlace(0, "v", Str)), sections.ToImmutable(), Returns(2))]), []);
        var sparse = new MethodDecl("Sparse", [P("n", Int)], Int, Nullability.Oblivious, true, Visibility.Public,
            new Block([new Switch(new Load(new ParamPlace(0, "n", Int)), [.. Enumerable.Range(0, cases).Select(i => new SwitchSection([Number(i)], Returns(1000 + i)))], Returns(2))]), []);
        return new EmitModule([], new ModuleDecl("IlSwitchProbe", [new TypeDecl("Probe", TypeDeclKind.StaticClass, Visibility.Public, [], [text, sparse], [])], []));
    }

    public static TheoryData<string, int> WritersAndSizes()
    {
        var data = new TheoryData<string, int>();
        foreach (string writer in Writers.Names) foreach (int cases in new[] { 1, 2, 4, 5, 9, 10, 11, 60, 1000 }) data.Add(writer, cases);
        return data;
    }

    private static Emitted Emit(string writer, int cases) =>
        Emitted.Write(Writers.Of(writer), IlEmitter.Emit(Module(cases), new BackendOptions("IlSwitchProbe.dll", "IlSwitchProbe", EditionInfo.Latest, EmitPdb: false)));

    [Theory]
    [MemberData(nameof(WritersAndSizes))]
    public void ASwitch_ReachesTheSectionOfItsValue_AndAGuardSeesOnlyWhatNoEarlierCaseTook(string writer, int cases)
    {
        Emitted emitted = Emit(writer, cases);
        Assert.Empty(IlVerifier.Unexpected(IlVerifier.Verify(emitted.Pe)));
        emitted.Run(a =>
        {
            Type probe = a.GetTypes().Single(t => t.Name == "Probe");
            var text = probe.GetMethod("Text")!.CreateDelegate<Func<string?, bool, int>>();
            var sparse = probe.GetMethod("Sparse")!.CreateDelegate<Func<int, int>>();
            for (int i = 0; i < cases; i++)
            {
                Assert.Equal(1000 + i, text(Key(i), false));
                Assert.Equal(i < cases / 2 ? 1000 + i : 1, text(Key(i), true));
                Assert.Equal(1000 + i, sparse(Number(i)));
                Assert.Equal(2, sparse(Number(i) + 1));
                Assert.Equal(2, text(Key(i) + "\0", false));
            }
            foreach (string? none in new[] { null, "~", "K", "\uffff" })
            {
                Assert.Equal(2, text(none, false));
                Assert.Equal(1, text(none, true));
            }
            Assert.Equal(2, sparse(int.MaxValue));
            Assert.Equal(2, sparse(int.MinValue));
        });
    }

    /// <summary>No way through a switch of 1,000 cases asks more than 40 questions: for the constants before and those after the guard, the halvings of 500 (7) and the few compared at the end (4), and
    /// the guard's own; the same once for the integers. One question for each case would be 1,000.</summary>
    [Fact]
    public void FindingACase_CostsTheLogarithmOfTheNumberOfCases()
    {
        Emit("cecil", 1000).Run(a =>
        {
            Type probe = a.GetTypes().Single(t => t.Name == "Probe");
            foreach (string name in new[] { "Text", "Sparse" })
                Assert.InRange(LongestWay(IlIdioms.Decode(probe.GetMethod(name)!.GetMethodBody()!.GetILAsByteArray()!)), 5, 40);
        });

        // the conditional branches on the longest way from the entry to a return, over code whose every branch goes forward
        static int LongestWay(List<IlIdioms.Instruction> code)
        {
            var at = code.Select((ins, i) => (ins.Offset, i)).ToDictionary(x => x.Offset, x => x.i);
            var questions = new int[code.Count + 1];
            for (int i = code.Count - 1; i >= 0; i--)
            {
                IlIdioms.Instruction ins = code[i];
                Assert.All(ins.Targets, t => Assert.True(at[t] > i));
                int taken = ins.Targets.Select(t => questions[at[t]]).DefaultIfEmpty(0).Max();
                questions[i] = ins.Op.FlowControl switch
                {
                    FlowControl.Return or FlowControl.Throw => 0,
                    FlowControl.Branch => taken,
                    FlowControl.Cond_Branch => 1 + Math.Max(taken, questions[i + 1]),
                    _ => questions[i + 1],
                };
            }
            return questions[0];
        }
    }
}
