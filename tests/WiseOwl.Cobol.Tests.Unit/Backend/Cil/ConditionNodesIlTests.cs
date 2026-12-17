// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Backend.Cil.Printing;
using WiseOwl.Cobol.Compiler.Backend;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Lowering;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Tree;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Backend.Cil;

/// <summary>
/// ⛔ THE CONDITION NODES RUN ON IL (DESIGN-emit-tree.md section 4, the Conditions and ConditionNames families): a module whose methods return the nodes <see cref="ConditionNodes"/> and
/// <see cref="MembershipRenderer"/> build, printed by <see cref="IlPrinter"/>, written by each IL writer, verified by ILVerify and run. Every expected value is the rule's, not a run's:
/// the character comparison of §2023:8.8.4.2.7 (an unequal-length operand is extended on the right with spaces), the through range of §2023:14.7.8 GR2 (it "includes all values collating at the
/// starting value and all successive ascending values ... up to and including all values collating at the ending value") and the NUMERIC class of §2023:8.8.4.4.4 GR3 n 2 (all digits).
/// The short circuits are the two arms of <see cref="LogicalOp"/>: the right operand of AND is not evaluated when the left is false, nor the right of OR when the left is true.
/// </summary>
public sealed class ConditionNodesIlTests
{
    private static readonly PrimitiveType Str = new(Primitive.String);
    private static readonly PrimitiveType Bool = new(Primitive.Boolean);
    private static readonly PrimitiveType Int = new(Primitive.Int32);
    private static readonly PrimitiveType Wide = new(Primitive.Int128);

    private static ParameterDecl P(string name, EmitType type) => new(name, type, Nullability.Oblivious, null);

    private static EmitExpr Arg(int index, string name, EmitType type) => new Load(new ParamPlace(index, name, type));

    private static MethodDecl Method(string name, ImmutableArray<ParameterDecl> parameters, Func<EmitBuilder, EmitExpr> body)
    {
        var b = ConditionNodes.Shared.B;
        using var scope = b.Family(EmitFamily.Conditions);
        return new MethodDecl(name, parameters, Bool, Nullability.Oblivious, false, Visibility.Public, new Block([new Return(body(b))]), []);
    }

    private static EmitModule Probe()
    {
        var k = ConditionNodes.Shared;
        var b = k.B;
        var self = new ModuleType("Conditions");
        EmitExpr Flag() => b.Load(b.FieldAt(b.Load(b.ThisAt(self)), new FieldRef(self, "flag", Bool, false)));
        var methods = new List<EmitMember>
        {
            new FieldDecl("flag", Bool, Nullability.Oblivious, false, false, Visibility.Public, []),
            // an unchecked through range over three strings: read >= lo AND read <= hi (§2023:14.7.8 GR2)
            Method("InRange", [P("read", Str), P("lo", Str), P("hi", Str)], _ => MembershipRenderer.StringRange(Arg(0, "read", Str),
                new(Arg(1, "lo", Str), false), new(Arg(2, "hi", Str), false), false, Weights.Native)),
            // read = value, the shorter operand extended with spaces (§2023:8.8.4.2.7)
            Method("Equal", [P("a", Str), P("b", Str)], _ => k.Against0(RelationalOperator.Equal, k.Compare(Arg(0, "a", Str), Arg(1, "b", Str), Weights.Native))),
            // a boolean comparison extends with boolean zero (§2023:8.8.4.2.8)
            Method("BooleanEqual", [P("a", Str), P("b", Str)], _ => k.Against0(RelationalOperator.Equal, k.Compare(Arg(0, "a", Str), Arg(1, "b", Str), Weights.Boolean))),
            // flag AND 1 / divisor = 1: the right operand is not evaluated when the left is false
            Method("And", [P("left", Bool), P("divisor", Int)], _ => k.Combine(LogicalOperator.And, Arg(0, "left", Bool),
                b.Binary(BinaryOp.Equal, b.Binary(BinaryOp.Divide, k.I(1), Arg(1, "divisor", Int)), k.I(1)))),
            Method("Or", [P("left", Bool), P("divisor", Int)], _ => k.Combine(LogicalOperator.Or, Arg(0, "left", Bool),
                b.Binary(BinaryOp.Equal, b.Binary(BinaryOp.Divide, k.I(1), Arg(1, "divisor", Int)), k.I(1)))),
            Method("Xor", [P("left", Bool), P("right", Bool)], _ => k.Combine(LogicalOperator.Xor, Arg(0, "left", Bool), Arg(1, "right", Bool))),
            Method("Not", [P("operand", Bool)], _ => k.Not(Arg(0, "operand", Bool))),
            // value < 0 over a 16-byte scaled value: Int128's operator method (§2023:8.8.4.2.4, the algebraic value)
            Method("IsBelowZero", [P("value", Wide)], _ => k.CompareValues(RelationalOperator.Less, Arg(0, "value", Wide), k.I(0))),
            Method("IsNumeric", [P("image", Str)], _ => k.ClassIsNumeric(Arg(0, "image", Str))),
            Method("IsBlanked", [P("image", Str)], _ => k.IsBlanked(Arg(0, "image", Str))),
            // the size-error guard: a lambda over this, called by the runtime (§1985:B.2.2 item 45)
            Method("Guarded", [], _ => k.FalseWhenRaised(Flag())),
            // a per-evaluation window: statements, then the condition, in a lambda called at once (§2023:8.8.4.13 GR2)
            Method("Window", [], _ =>
            {
                var local = b.NewLocal("held", Bool);
                return k.Evaluated(b.Block(new LocalDecl(local, Flag()), b.Return(k.Not(b.Load(b.LocalAt(local))))));
            }),
        };
        var type = new TypeDecl("Conditions", TypeDeclKind.SealedClass, Visibility.Public, [], [.. methods], []);
        return new EmitModule([], new ModuleDecl("ConditionNodesProbe", [type], []));
    }

    private static Emitted Print(string writer) =>
        Emitted.Write(Writers.Of(writer), IlPrinter.Print(Probe(), new BackendOptions("ConditionNodesProbe.dll", "ConditionNodesProbe", EditionInfo.Latest, EmitPdb: false)));

    [Theory]
    [MemberData(nameof(Writers.Names), MemberType = typeof(Writers))]
    public void ConditionNodes_Verify_AndComputeWhatTheRulesSay(string writer)
    {
        Emitted emitted = Print(writer);
        Assert.Empty(IlVerifier.Unexpected(IlVerifier.Verify(emitted.Pe)));
        emitted.Run(a =>
        {
            Type type = a.GetTypes().Single(t => t.Name == "Conditions");
            object instance = Activator.CreateInstance(type)!;
            bool Call(string name, params object[] args) => (bool)type.GetMethod(name)!.Invoke(instance, args)!;

            // §2023:14.7.8 GR2: inclusive at both ends, and a shorter bound is extended with spaces (§2023:8.8.4.2.7)
            Assert.True(Call("InRange", "B", "A", "C"));
            Assert.True(Call("InRange", "A", "A", "C"));
            Assert.True(Call("InRange", "C", "A", "C"));
            Assert.False(Call("InRange", "D", "A", "C"));
            Assert.False(Call("InRange", "@", "A", "C"));
            Assert.True(Call("InRange", "C ", "A", "C"));   // "C " equals "C" extended with a space
            // §2023:8.8.4.2.7: unequal length compares as though the shorter were extended with spaces
            Assert.True(Call("Equal", "AB", "AB   "));
            Assert.False(Call("Equal", "AB", "AB  X"));
            // §2023:8.8.4.2.8: boolean operands of unequal length extend with boolean zero, not a space
            Assert.True(Call("BooleanEqual", "101", "10100"));
            Assert.False(Call("BooleanEqual", "101", "10101"));
            // AND is false whenever its left operand is, and OR true, without evaluating the right (a divide by zero would raise)
            Assert.False(Call("And", false, 0));
            Assert.True(Call("And", true, 1));
            Assert.True(Call("Or", true, 0));
            Assert.False(Call("Or", false, 2));
            Assert.True(Call("Xor", true, false));
            Assert.False(Call("Xor", true, true));
            Assert.True(Call("Not", false));
            Assert.True(Call("IsBelowZero", Int128.MinValue));
            Assert.False(Call("IsBelowZero", (Int128)0));
            Assert.False(Call("IsBelowZero", Int128.MaxValue));
            // §2023:8.8.4.4.4 GR3 n 2: a non-numeric operand is numeric when its content is all digits
            Assert.True(Call("IsNumeric", "0123456789"));
            Assert.False(Call("IsNumeric", "12A"));
            Assert.False(Call("IsNumeric", "-12"));
            // §2023:13.18.8.4 GR3: an all-spaces image
            Assert.True(Call("IsBlanked", "    "));
            Assert.False(Call("IsBlanked", " 1  "));
            // the guard and the window read this, through the lambda
            var flag = type.GetField("flag")!;
            flag.SetValue(instance, true);
            Assert.True(Call("Guarded"));
            Assert.False(Call("Window"));
            flag.SetValue(instance, false);
            Assert.False(Call("Guarded"));
            Assert.True(Call("Window"));
        });
    }
}
