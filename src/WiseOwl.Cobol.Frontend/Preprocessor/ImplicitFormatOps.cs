// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Frontend.Common;

namespace WiseOwl.Cobol.Frontend.Preprocessor;

/// <summary>
/// ⛔ THE REFERENCE FORMAT'S SHARE OF ISO §2023:14.9.28.4 GR14's IMPLICIT PUSH ALL / POP ALL: "An implicit
/// PUSH ALL followed by TURN OFF ALL is assumed at the end of imperative-statement-1. Immediately preceding the END
/// PERFORM phrase, there is an implicit POP ALL". ALL is every pushable directive (§2023:7.3.22.4 GR2), and the SOURCE FORMAT
/// directive is one — so a <c>&gt;&gt;SOURCE FORMAT</c> written in a WHEN phrase's handler is undone before END-PERFORM,
/// exactly as a <c>&gt;&gt;DEFINE</c> there is.
/// <para>THE DIRECTIVE STATE LIVES WHERE THE DIRECTIVE IS PROCESSED, and the reference format is the one state that is
/// settled BEFORE any parse: the §2023:6.5 logical conversion reads the physical lines in order with the format in effect as
/// state (<see cref="LogicalLineConverter"/>), so the ops that restore it cannot be keyed to the conditional-
/// compilation driver's state encounters (<see cref="ConditionalCompilationResult.KeyImplicitOps"/> — the driver
/// runs on the already-normalized text) nor to the post-COPY resultant lines the line-scoped timelines use. They are
/// keyed to PHYSICAL lines of the text they were written in: the parse places them in the resultant-line frame, and
/// <see cref="Place"/> maps each through the source-line map to its physical line and through the driver's record of the library
/// texts to the inclusion it stands in, because the format is read per physical line and each text — the source text and every
/// inclusion of a library text — is converted by its own walker with its own format state (§2023:7.3.24.3 GR5: a library text's
/// format reverts when it ends).</para>
/// <para><b>Where each op falls, in the line frame</b> (a reference format is a per-line property, so each op is a
/// BOUNDARY between physical lines; <see cref="LogicalLineConverter"/> applies them): the PUSH takes effect after the
/// physical line that ends imperative-statement-1 ("at the end of"); the POP takes effect BEFORE the physical line that
/// holds END-PERFORM ("immediately preceding the END PERFORM phrase") — so the END-PERFORM line itself is read in the
/// RESTORED format, because the phrase is text that follows the POP (§2023:7.3.24.3 1: a format governs "the source text …
/// following the directive").</para>
/// <para>Only a bracket that encloses a written format directive of its own text can change anything — it restores
/// exactly the format it saved otherwise — so only those are kept, which is what lets an ordinary source converge on the
/// first pass with no re-normalization (<c>Frontend.Parse</c>'s fixed point). A PUSH and a POP in DIFFERENT texts (an
/// END-PERFORM written in a copybook) are each kept by the text it stands in when any text writes a format directive: what the
/// one saves reaches the other through the stack the texts share (<see cref="SavedFormatFlow"/>).</para>
/// </summary>
public sealed class ImplicitFormatOps : IEquatable<ImplicitFormatOps>
{
    private readonly IReadOnlyDictionary<int, IReadOnlyList<DirectiveStackOp>> _byInclusion;

    private ImplicitFormatOps(IReadOnlyDictionary<int, IReadOnlyList<DirectiveStackOp>> byInclusion) => _byInclusion = byInclusion;

    /// <summary>No implicit op — the program every ordinary source converges on.</summary>
    public static readonly ImplicitFormatOps None = new(new Dictionary<int, IReadOnlyList<DirectiveStackOp>>());

    /// <summary>The ops that stand in inclusion <paramref name="inclusion"/> of the run (<see cref="CommentEntryPin.Inclusion"/>), in
    /// token order, each at its PHYSICAL line of the text.</summary>
    public IReadOnlyList<DirectiveStackOp> In(int inclusion) => _byInclusion.TryGetValue(inclusion, out var ops) ? ops : [];

    /// <summary>
    /// Place <paramref name="ops"/> — the parse's PUSH/POP ops in token order and the RESULTANT-line frame
    /// (<see cref="ExceptionPerformDirectiveScope.ImplicitOps"/>) — on the texts they stand in, keeping the brackets of one
    /// text that enclose a format directive of it (<see cref="ReferenceFormatMap.DirectiveLines"/>) and, when any text writes a
    /// format directive, those that cross from one text into another.
    /// </summary>
    /// <param name="origins">The source origin of each resultant line (<see cref="MappedText.Lines"/>).</param>
    /// <param name="formats">Each text's reference-format map, by file — the compilation group's and every library
    /// text's (<see cref="CopyProcessor.ReferenceFormats"/>).</param>
    /// <param name="inclusionAt">The inclusion a 1-based resultant line stands in
    /// (<see cref="ConditionalCompilationResult.InclusionAt"/>).</param>
    public static ImplicitFormatOps Place(IReadOnlyList<DirectiveStackOp> ops, IReadOnlyList<LineOrigin> origins,
        IReadOnlyDictionary<string, ReferenceFormatMap> formats, Func<int, int> inclusionAt)
    {
        if (ops.Count == 0 || origins.Count == 0 || !formats.Values.Any(f => f.DirectiveLines.Count > 0)) return None;
        var at = new (int Inclusion, SourceOrigin Origin)[ops.Count];
        for (int i = 0; i < ops.Count; i++)
            at[i] = (inclusionAt(ops[i].Line), origins[Math.Clamp(ops[i].Line, 1, origins.Count) - 1].Origin);

        // Keep a pair (ExceptionPerformDirectiveScope.Pairs) of one text only when a written format directive of it lies
        // between them.
        var keep = new bool[ops.Count];
        foreach (var (push, pop) in ExceptionPerformDirectiveScope.Pairs(ops))
        {
            if (at[push].Inclusion != at[pop].Inclusion
                || formats.TryGetValue(at[pop].Origin.File, out var map)
                    && map.DirectiveLines.Any(d => d > at[push].Origin.Line && d < at[pop].Origin.Line))
                keep[push] = keep[pop] = true;
        }

        var byInclusion = new Dictionary<int, List<DirectiveStackOp>>();
        for (int i = 0; i < ops.Count; i++)
        {
            if (!keep[i]) continue;
            if (!byInclusion.TryGetValue(at[i].Inclusion, out var list)) byInclusion[at[i].Inclusion] = list = [];
            list.Add(new DirectiveStackOp(at[i].Origin.Line, ops[i].Kind, ops[i].Row));
        }
        return byInclusion.Count == 0
            ? None
            : new(byInclusion.ToDictionary(kv => kv.Key, kv => (IReadOnlyList<DirectiveStackOp>)kv.Value));
    }

    /// <summary>Equal programs mean equal normalizer behavior — <c>Frontend.Parse</c>'s fixed-point test.</summary>
    public bool Equals(ImplicitFormatOps? other) =>
        other is not null && _byInclusion.Count == other._byInclusion.Count
        && _byInclusion.All(kv => other._byInclusion.TryGetValue(kv.Key, out var theirs) && kv.Value.SequenceEqual(theirs));

    /// <inheritdoc/>
    public override bool Equals(object? obj) => Equals(obj as ImplicitFormatOps);

    /// <inheritdoc/>
    public override int GetHashCode() => _byInclusion.Count;
}
