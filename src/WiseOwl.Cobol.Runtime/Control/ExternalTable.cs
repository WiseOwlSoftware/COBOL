// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Exceptions;

namespace WiseOwl.Cobol.Runtime.Control;

/// <summary>
/// The run-unit EXTERNAL data store (ISO §2023:8.6.7 / §2023:13.18.22): one storage copy per external name for the whole
/// run unit, represented as the record's character image (the same character-string form the data model
/// uses for shared storage, never a persisted byte substrate). Every program describing the same external name
/// windows the same cell; CANCEL does not reset it (§2023:14.9.5.4 GR8). The §2023:13.18.22.4 GR6 / §2023:14.8.4 conformance checks
/// run through <see cref="Describe(string, string, ExternalDescriptor, ExternalChecks)"/>, each describing runtime element registers its compile-time
/// <see cref="ExternalDescriptor"/> at activation entry and is compared against every other describer already
/// registered (the run-unit-wide rules of §2023:14.8.4.2 and §2023:14.8.4.4), raising the paired EC-EXTERNAL condition when the
/// CALL-site/activated-element enablement gate passes (§2023:14.8.4.1 / §2023:14.9.4.4 GR3e).
/// One instance per run unit on <see cref="RunUnit"/> ("once per run unit" is the spec's own scoping,
/// §2023:14.6.2.3.2).
/// </summary>
/// <param name="activations">The run unit's activation record: a description registered at an activation entry is checked under the activator's mask.</param>
/// <param name="exceptions">The run unit's checking state, the activating half of a method activation.</param>
[GeneratedCodeCallable]
public sealed class ExternalTable(IActivationIdentity activations, ExceptionEngine exceptions)
{
    private readonly Dictionary<string, StorageCell> _cells = new(ExternalizedNames.Comparer);
    // Per external name: each describing element's descriptor, keyed by the describer's unit path. A
    // re-activation re-describes identically (compile-time constants), so same-key replacement is a no-op;
    // CANCEL does not remove entries (the external storage, and hence its description, persists, §2023:14.9.5.4 GR8).
    private readonly Dictionary<string, Dictionary<string, ExternalDescriptor>> _describers = new(ExternalizedNames.Comparer);

    // The class halves whose descriptions are all registered. The key is the half's literal in the generated code, one string
    // object for the process, so the reference identifies it; another copy of the text registers again, which changes nothing.
    private readonly HashSet<string> _describedHalves = new(ReferenceEqualityComparer.Instance);

    /// <summary>Whether every external description of the class half <paramref name="describer"/> is registered in this run unit.</summary>
    internal bool IsDescribed(string describer) => _describedHalves.Contains(describer);

    /// <summary>Every external description of the class half <paramref name="describer"/> is registered.</summary>
    internal void NoteDescribed(string describer) => _describedHalves.Add(describer);

    /// <summary>The run-unit cell for <paramref name="name"/>, created by <paramref name="create"/> on
    /// first reference and never again (ISO §2023:14.6.2.3.2, external data takes its initial state once per run unit). The cell
    /// is the one shared-storage shape (<see cref="StorageCell"/>), so ADDRESS OF an EXTERNAL item needs no
    /// special case.
    /// <para>The area is as wide as the widest description that refers to it. Runtime elements may describe one external record with different sizes
    /// when checking for EC-EXTERNAL-FORMAT-CONFLICT is not enabled (§2023:14.8.4.3); each then sees the one area through its own description of
    /// <paramref name="width"/> positions. The first reference through a wider description adds the positions the area lacks, with the content
    /// <paramref name="create"/> gives them; the positions it has keep theirs.</para></summary>
    /// <param name="name">The external name, as externalized.</param>
    /// <param name="width">The size of the record in this element's description, in character positions.</param>
    /// <param name="create">Makes the area in its initial state; called again when the area has to grow.</param>
    [GeneratedCodeCallable]
    public StorageCell Cell(string name, int width, Func<StorageCell> create)
    {
        if (!_cells.TryGetValue(name, out var h)) _cells[name] = h = create();
        else if (h.Length < width) h.Widen(width, create().Ref);
        return h;
    }

    /// <summary>Register <paramref name="describer"/>'s description of external <paramref name="name"/> and check
    /// its conformance against every other describer already registered in the run unit (ISO §2023:14.8.4; raise points
    /// §2023:14.9.4.4 GR3e / §2023:14.9.23.4 GR7d). <paramref name="gate"/> is the pre-ANDed enablement mask, CALL-site
    /// mask &amp; activated element's before-Environment-division mask (§2023:14.8.4.1's both-elements rule), so a
    /// zero gate stores without checking (checking not enabled ⇒ the condition is not raised, §2023:14.6.13.1.1).
    /// A detected violation whose bit is in the gate throws <see cref="CobolCallException"/> carrying the Table 13
    /// level-3 name: the activation unwinds to the CALL site ("the program call is not successful", §2023:14.9.4.4 GR3e), where
    /// the ON EXCEPTION phrase or the §2023:14.6.13.1.3 sequence takes it (§2023:14.9.4.4 GR3h).</summary>
    /// <param name="describer">The run-unit identity of the element that describes the item.</param>
    /// <param name="name">The external name, as externalized.</param>
    /// <param name="desc">What the element's description says.</param>
    /// <param name="gate">The conditions to check for.</param>
    public void Describe(string describer, string name, ExternalDescriptor desc, ExternalChecks gate)
    {
        // An external file connector and an external RECORD are different external object classes that may share
        // one name (an FD IS EXTERNAL externalizes both under the FD name, §2023:13.18.22.4 GR4a/GR4b): bucket by
        // kind so the two registrations never overwrite or cross-compare.
        string key = desc switch
        {
            ExternalRecordDescriptor => "record:",
            ExternalFileDescriptor => "file:",
        } + name;
        if (!_describers.TryGetValue(key, out var entries))
            _describers[key] = entries = new Dictionary<string, ExternalDescriptor>(ExternalizedNames.Comparer);
        if (gate != ExternalChecks.None)
            foreach (var (other, prior) in entries)
            {
                if (ExternalizedNames.Same(other, describer)) continue;
                switch (desc, prior)
                {
                    case (ExternalRecordDescriptor record, ExternalRecordDescriptor priorRecord):
                        CheckRecord(name, other, describer, priorRecord, record, gate);
                        break;
                    case (ExternalFileDescriptor file, ExternalFileDescriptor priorFile):
                        CheckFile(name, other, describer, priorFile, file, gate);
                        break;
                }
            }
        entries[describer] = desc;
    }

    /// <summary>Register one external description at an activation entry and run the §2023:14.8.4 conformance check.
    /// The gate realizes §2023:14.8.4.1's both-elements rule: the ACTIVATING element's mask (latched by the activation
    /// boundary into the running activation's <see cref="ActivationContext.ActivatorExternalMask"/>)
    /// ANDed with <paramref name="selfMask"/>, the activated element's own before-Environment-division TURN mask, each
    /// EC-EXTERNAL condition pairs independently, bitwise.</summary>
    /// <param name="describer">The run-unit identity of the element that describes the item.</param>
    /// <param name="name">The external name, as externalized.</param>
    /// <param name="desc">What the element's description says.</param>
    /// <param name="selfMask">The conditions the activated element has checking on for, as <see cref="ExternalChecks"/>
    /// bits.</param>
    [GeneratedCodeCallable]
    public void Describe(string describer, string name, ExternalDescriptor desc, int selfMask)
        => Describe(describer, name, desc, (ExternalChecks)(activations.Running.ActivatorExternalMask & selfMask));

    /// <summary>The method activation boundary's external-item check (ISO §2023:14.9.23.4 GR7d): the INVOKE
    /// twin of <c>ProgramTable.CallProgram</c>'s GR3e step, run by a generated method's prologue BEFORE control is
    /// transferred to it (GR7 e). A method has no external items of its own (§2023:13.4.3 SR1 keeps a FILE SECTION out of a
    /// method, and a method WORKING-STORAGE EXTERNAL item is refused), so <paramref name="describe"/> registers the
    /// external items of the factory or instance definition that contains it, the ones its statements reference.
    /// §2023:14.8.4.1's pair: the ACTIVATING half is the INVOKE statement guard's checking flags
    /// (<c>ExceptionEngine.ExternalActivatingMask</c>), latched as the activator mask for the registrations, and the
    /// activated method's half is <paramref name="selfMask"/>, folded at bind time before the method's Environment
    /// division. A detected violation is "the method invocation is not successful" and GR7 g)'s exception processing:
    /// the condition leaves as a <see cref="CobolFatalException"/> carrying its Table 13 name, which the
    /// INVOKE statement's guard selects on exactly as it does EC-OO-METHOD and EC-OO-UNIVERSAL (an INVOKE has no
    /// ON EXCEPTION phrase, so the CALL boundary's <see cref="CobolCallException"/> partition does not apply).
    /// <para>Where the pair enables nothing, the activation only registers, which the run unit needs once for each
    /// <paramref name="describer"/> (<see cref="IsDescribed"/>): the descriptions are constants of the
    /// definition.</para>
    /// <para>The one activation fact set without a frame of its own: GR7d precedes GR7e, so the check runs
    /// before the method's frame is pushed (no module-stack frame exists for an activation that is not successful), and the
    /// activating half rides on the running context for the registrations alone and is handed back after them.</para></summary>
    /// <param name="describer">The run-unit identity of the factory or instance definition the method is in.</param>
    /// <param name="describe">Registers the definition's external items; it receives the mask to pass on.</param>
    /// <param name="selfMask">The conditions the definition has checking on for, as <see cref="ExternalChecks"/>
    /// bits.</param>
    [GeneratedCodeCallable]
    public void DescribeAtMethodActivation(string describer, Action<int> describe, int selfMask)
    {
        int activatingMask = exceptions.ExternalActivatingMask;
        if ((activatingMask & selfMask) == 0 && IsDescribed(describer)) return;
        var invoker = activations.Running;
        activations.Running = invoker with { ActivatorExternalMask = activatingMask };
        try
        {
            describe(selfMask);
            NoteDescribed(describer);
        }
        catch (CobolCallException x) { throw new CobolFatalException(x.EcName, x.Message); }
        finally { activations.Running = invoker; }
    }

    /// <summary>§2023:14.8.4.3 for two describers of one external record: the one agreement rule
    /// (<see cref="ExternalRecordDescriptor.Disagreement"/>) over every fact COBOL-2023 compares.</summary>
    private static void CheckRecord(string name, string other, string describer, ExternalRecordDescriptor prior,
        ExternalRecordDescriptor desc, ExternalChecks gate)
    {
        if ((gate & ExternalChecks.FormatConflict) != 0 && prior.Disagreement(desc, ExternalRecordFacts.All, ConformanceClauses.InForce) != ExternalRecordFacts.None)
            throw new CobolCallException(
                $"external record '{name}': the descriptions in '{other}' and '{describer}' do not conform "
                + $"— byte count {prior.ByteCount?.ToString() ?? "variable"} vs {desc.ByteCount?.ToString() ?? "variable"}, VALUE/strong-type/CONSTANT-RECORD identity "
                + "(ISO §2023:14.8.4.3 / §2023:13.18.22.4 GR6 — EC-EXTERNAL-FORMAT-CONFLICT)",
                "EC-EXTERNAL-FORMAT-CONFLICT");
    }

    /// <summary>§2023:14.8.4.2 and §2023:14.8.4.4 for two describers of one external file connector: the conditions their descriptions' difference is
    /// (<see cref="ExternalFileDescriptor.Violated"/>) of which checking is enabled. A difference can be both; the one raised is then
    /// EC-EXTERNAL-DATA-MISMATCH, the first of the two in the table of §2023:14.9.4.4 GR3e.</summary>
    private static void CheckFile(string name, string other, string describer, ExternalFileDescriptor prior,
        ExternalFileDescriptor desc, ExternalChecks gate)
    {
        var raised = prior.Violated(desc) & gate;
        if ((raised & ExternalChecks.DataMismatch) != 0)
            throw new CobolCallException(
                $"external file '{name}': the FILE STATUS / LINAGE / RELATIVE KEY data items of '{other}' and "
                + $"'{describer}' are not external data items and/or do not refer to the same corresponding "
                + "storage in each runtime element (ISO §2023:14.8.4.2 — EC-EXTERNAL-DATA-MISMATCH)",
                "EC-EXTERNAL-DATA-MISMATCH");
        if ((raised & ExternalChecks.FileMismatch) != 0)
            throw new CobolCallException(
                $"external file '{name}': the file control entries of '{other}' and '{describer}' are not "
                + $"consistent ('{Entry(prior)}' vs '{Entry(desc)}') "
                + "(ISO §2023:14.8.4.4 / §2023:12.4.5.3 GR1 — EC-EXTERNAL-FILE-MISMATCH)",
                "EC-EXTERNAL-FILE-MISMATCH");

        static string Entry(ExternalFileDescriptor d) =>
            $"{d.SelectFingerprint}|DELIM={d.RecordDelimiter}|RELKEY={d.RelativeKeyRef}|STATUS={d.FileStatusRef}";
    }
}
