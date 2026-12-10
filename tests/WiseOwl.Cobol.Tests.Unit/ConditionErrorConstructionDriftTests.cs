using System.Reflection;
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>kb/Work PB982, PB6310 — a condition error node reaches a successful compile only if its refusal forgot the
/// diagnostic, and the emitter lowers it to a run-time <c>NotImplemented</c> throw: <c>IF WS-X</c> over a PIC X item
/// compiled clean and aborted the run unit. Every bound error node now carries the ONE failure payload
/// (<see cref="BoundFailure"/>), whose private constructor is reached only through its factories (a refusal on the
/// ledger, an unbuilt shape, or a failure already on the ledger carried from another channel), and
/// <see cref="BoundConditionError"/>'s own constructor is private, so its factories are the only way to make one. This
/// test holds both: no error node and no failure payload has a non-private constructor, and no <c>new BoundConditionError(</c>
/// is written in the compiler, so a new refusal path cannot reopen the silent-compile / loud-run channel by writing its own.</summary>
[Trait("Sweep", "tree")]
public sealed class ConditionErrorConstructionDriftTests
{
    private static readonly Regex Construction = new(@"new\s+BoundConditionError\s*\(", RegexOptions.Compiled);

    private static IEnumerable<string> Constructions(string text) =>
        text.Split('\n').Select((l, i) => (l, i)).Where(x => Construction.IsMatch(x.l))
            .Select(x => $"line {x.i + 1}: {x.l.Trim()}");

    [Fact]
    public void BoundConditionError_IsConstructedOnlyThroughItsFactories()
    {
        var root = TestRepo.Src("WiseOwl.Cobol.Compiler");
        var files = new[] { root, TestRepo.Src("WiseOwl.Cobol.Lowering") }.SelectMany(d => Directory.EnumerateFiles(d, "*.cs", SearchOption.AllDirectories))
            .Where(f => !f.Contains(Path.DirectorySeparatorChar + "obj" + Path.DirectorySeparatorChar)
                     && !f.Contains(Path.DirectorySeparatorChar + "bin" + Path.DirectorySeparatorChar))
            .ToList();
        Assert.True(files.Count > 50, $"the scan found only {files.Count} source files under {root} — it measured nothing");
        var findings = files.SelectMany(f => Constructions(File.ReadAllText(f)).Select(h => $"{Path.GetFileName(f)} {h}")).ToList();
        Assert.True(findings.Count == 0,
            "BoundConditionError constructed outside its factories:\n  " + string.Join("\n  ", findings)
            + "\nRoute the refusal through BoundFailure.Refused<BoundConditionError> (report the rule's own diagnostic first): a diagnostic-less "
            + "condition error node compiles clean and aborts the run unit when reached (kb/Work PB982).");
    }

    /// <summary>⛔ ONE FAILURE PAYLOAD, AND NO CHANNEL CAN MAKE AN ERROR NODE AROUND IT (kb/Work PB6310): every error node and the
    /// payload itself expose no non-private constructor, and every error node carries the payload and is made only by its four generic
    /// factories (an error node with a public factory of its own is a fifth mechanism).</summary>
    [Fact]
    public void EveryErrorNode_WrapsTheOneFailure_BehindAPrivateConstructor()
    {
        Type[] nodes = [typeof(BoundExprError), typeof(BoundOperandError), typeof(BoundBoolError), typeof(BoundConditionError)];
        foreach (var t in nodes.Append(typeof(BoundFailure)))
            Assert.All(t.GetConstructors(BindingFlags.Instance | BindingFlags.Public | BindingFlags.NonPublic),
                c => Assert.True(c.IsPrivate, $"{t.Name} has a non-private constructor ({c}); its factories are the only way to make one"));
        foreach (var t in nodes)
        {
            Assert.Equal(typeof(BoundFailure), t.GetProperty(nameof(BoundExprError.Failure))?.PropertyType);
            Assert.Contains(t.GetInterfaces(), i => i.IsGenericType && i.GetGenericTypeDefinition() == typeof(IBoundErrorNode<>));
            Assert.DoesNotContain(t.GetMethods(BindingFlags.Public | BindingFlags.Static), m => m.ReturnType == t);
        }
    }

    /// <summary>The scan's failure branch, fired once (feedback_green_gates_arent_evidence): the exact pre-PB982
    /// return in <c>BindSoleOperandCondition</c> must be reported.</summary>
    [Fact]
    public void TheScan_ActuallyFails_OnThePb982Return()
    {
        const string pre = """
            if (carry is { Subject: { } subject, Op: { } op })
                return CheckedRelational(subject, op, bindOperand());
            return new BoundConditionError($"condition '{vo?.GetText() ?? "operand"}'");
            """;
        Assert.Single(Constructions(pre));
    }
}
