// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Bound;

namespace WiseOwl.Cobol.Lowering.Tree;

/// <summary>Which printer the decision is for, and so the status a family needs for the IL printer to take its nodes (kb/Work PB6855, the plan's section 3).</summary>
public enum AdmissionPolicy
{
    /// <summary><c>auto</c>: the IL printer takes a module whose every node is of a <see cref="EmitFamilyStatus.Lowered"/> family. The walk stops at the first decline.</summary>
    Auto,
    /// <summary>An explicit <c>--backend cecil</c> or <c>srm</c>: the floor is <see cref="EmitFamilyStatus.Converted"/>, and every decline is reported.</summary>
    Explicit,
}

/// <summary>One reason the IL printer does not take a module.</summary>
/// <param name="Family">The family that built the node (<see cref="EmitNode.Origin"/>).</param>
/// <param name="Span">The COBOL statement the node lies in, or null outside every <see cref="StatementScope"/>.</param>
/// <param name="Site">For a raw-text node (<see cref="UnconvertedStatements"/>, <see cref="UnconvertedExpr"/>), the emitter member that recorded it; null otherwise.</param>
/// <param name="Text">The reason, in a few words naming the family and what it still does.</param>
public sealed record AdmissionReason(EmitFamily Family, StatementSpan? Span, string? Site, string Text)
{
    /// <inheritdoc/>
    public override string ToString() => Span is null ? Text : $"{Text} ({Span.File}:{Span.Line})";
}

/// <summary>The verdict of <see cref="Admission.Decide"/>.</summary>
/// <param name="Admitted">True when the IL printer takes the module.</param>
/// <param name="Reasons">Why not: empty when admitted; one reason under <see cref="AdmissionPolicy.Auto"/>, every distinct one under <see cref="AdmissionPolicy.Explicit"/>.</param>
public sealed record AdmissionResult(bool Admitted, ImmutableArray<AdmissionReason> Reasons);

/// <summary>
/// ⛔ THE ONE ADMISSION PREDICATE (kb/Work PB6838 plan section 3, PB6855): whether the IL printer takes an <see cref="EmitModule"/>. It walks the tree that would be
/// printed, so the decision cannot disagree with the program: there is no pre-scan of the bound tree and the IL printer has no refusal logic of its own.
/// <list type="number">
/// <item>A node that is <see cref="UnconvertedStatements"/> or <see cref="UnconvertedExpr"/> declines the module. The reason names the emitter that recorded it and the COBOL statement it lies in.</item>
/// <item>A node whose <see cref="EmitNode.Origin"/> family has a status below the policy's floor declines it: <see cref="EmitFamilyStatus.Lowered"/> under <see cref="AdmissionPolicy.Auto"/>,
/// <see cref="EmitFamilyStatus.Converted"/> under <see cref="AdmissionPolicy.Explicit"/>. A shape lowered by another family's code carries that family's origin, so the cross-family
/// decision is recorded by the code that made it.</item>
/// </list>
/// A node of no family (<see cref="EmitFamily.None"/>) is a defect the checker reports, and declines too, so a module never reaches IL with an unattributed node.
/// </summary>
public static class Admission
{
    /// <summary>Decide whether the IL printer takes <paramref name="module"/>, reading family statuses from <paramref name="statuses"/> (<see cref="EmitFamilyStatuses.Current"/> when null).
    /// Every node of the tree, a recording's converted nodes included, is judged where <see cref="EmitAttribution.Walk"/> attributes it: the units first, so a decline names the
    /// emitter that still writes text, then the module's own declaration.</summary>
    public static AdmissionResult Decide(EmitModule module, AdmissionPolicy policy, EmitFamilyStatuses? statuses = null)
    {
        ArgumentNullException.ThrowIfNull(module);
        var current = statuses ?? EmitFamilyStatuses.Current;
        var ooTypes = module.OoTypes.IsDefault ? [] : module.OoTypes.ToHashSet(StringComparer.Ordinal);
        var floor = policy == AdmissionPolicy.Auto ? EmitFamilyStatus.Lowered : EmitFamilyStatus.Converted;
        var seen = new HashSet<(EmitFamily, string, string?)>();
        var reasons = new List<AdmissionReason>();
        // under auto the first decline is the answer; an explicit back end reports every distinct one
        bool Done() => policy == AdmissionPolicy.Auto && reasons.Count > 0;
        void Decline(EmitFamily family, StatementSpan? span, string? site, string text)
        {
            if (seen.Add((family, text, site))) reasons.Add(new AdmissionReason(family, span, site, text));
        }
        EmitAttribution.Walk(module, node =>
        {
            Judge(node);
            return !Done();
        }, (type, span) =>
        {
            // A node that names a class or interface the module does not declare (EmitModule.OoTypes: one imported from the external repository, which another assembly declares,
            // or an expansion written apart) names a type the tree states nothing more of: the IL printer references no type of another assembly until plan r2 P3 names it by
            // its assembly, so the program waits on the repository, whatever family the node naming it is of.
            if (!Done() && ooTypes.Contains(type.QualifiedName))
                Decline(EmitFamily.Repository, span, null, $"{TitleOf(EmitFamily.Repository)} names the class {type.QualifiedName}, which another assembly declares and the IL printer does not reference yet");
        });
        return new AdmissionResult(reasons.Count == 0, [.. reasons]);

        void Judge(AttributedNode node)
        {
            // A raw-text node is declined in the name of the statement it records as text when it records one (a sentence's run, opened by the member that holds it), else in
            // its own family's name, else by its site alone.
            var family = node.Raw && node.RecordedFamily is { } recorded && IsConstruct(recorded) ? recorded : node.Family;
            string? text = node.Raw
                ? IsConstruct(family) ? $"{TitleOf(family)} still recorded as raw C# text by {node.Site ?? "an emitter"}" : $"raw C# text recorded by {node.Site ?? "an emitter"}"
                : family == EmitFamily.None ? $"a {node.Kind} was built outside every family scope"
                : family == EmitFamily.Unconverted ? $"a {node.Kind} built by the migration hatch, which no family owns yet"
                : current.Of(family) < floor
                    ? $"{TitleOf(family)} is {current.Of(family).ToString().ToLowerInvariant()}, below the {floor.ToString().ToLowerInvariant()} the {(policy == AdmissionPolicy.Auto ? "auto" : "explicit")} back end needs"
                    : null;
            if (text is not null) Decline(family, node.Span, node.Raw ? node.Site : null, text);
        }
    }

    private static bool IsConstruct(EmitFamily family) => family is >= EmitFamily.ProgramShell and <= EmitFamily.NumericExpressions;

    private static string TitleOf(EmitFamily family) => IsConstruct(family) ? EmitFamilies.Of(family).Title : family.ToString();
}
