// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Exceptions;

namespace WiseOwl.Cobol.Runtime;

/// <summary>
/// The run-unit EXTERNAL data store (ISO §2023:8.6.7 / §2023:13.18.22): ONE storage copy per external name for the whole
/// run unit, represented as the record's character image (the same Tier-B string-canonical shape the data model
/// uses for shared storage — never a persisted byte substrate). Every program describing the same external name
/// windows the same cell; CANCEL does NOT reset it (§2023:14.9.5.4 GR8). The §2023:13.18.22.4 GR6 / §2023:14.8.4 conformance checks
/// run through <see cref="Describe"/> — each describing runtime element registers its compile-time
/// <see cref="ExternalDescriptor"/> at activation entry and is compared against every OTHER describer already
/// registered (the run-unit-global SHALLs of §2023:14.8.4.2–.4), raising the paired EC-EXTERNAL condition when the
/// CALL-site/activated-element enablement gate passes (§2023:14.8.4.1 / §2023:14.9.4.4 GR3e).
/// One INSTANCE per run unit on <see cref="RunUnit"/> ("once per run unit" is the spec's own scoping,
/// §2023:14.6.2.3.2); the static <see cref="ExternalStore"/> shim keeps the emitted surface unchanged pre-G8.
/// </summary>
public sealed class ExternalTable
{
    private readonly Dictionary<string, StorageCell> _cells = new(ExternalizedNames.Comparer);
    // Per external name: each describing element's descriptor, keyed by the describer's unit path. A
    // re-activation re-describes identically (compile-time constants), so same-key replacement is a no-op;
    // CANCEL does not remove entries (the external storage — and hence its description — persists, §2023:14.9.5.4 GR8).
    private readonly Dictionary<string, Dictionary<string, ExternalDescriptor>> _describers = new(ExternalizedNames.Comparer);

    // The class halves whose descriptions are all registered. The key is the half's literal in the generated code, one string
    // object for the process, so the reference identifies it; another copy of the text registers again, which changes nothing.
    private readonly HashSet<string> _describedHalves = new(ReferenceEqualityComparer.Instance);

    /// <summary>Whether every external description of the class half <paramref name="describer"/> is registered in this run unit.</summary>
    internal bool IsDescribed(string describer) => _describedHalves.Contains(describer);

    /// <summary>Every external description of the class half <paramref name="describer"/> is registered.</summary>
    internal void NoteDescribed(string describer) => _describedHalves.Add(describer);

    /// <summary>The run-unit cell for <paramref name="name"/>, created with <paramref name="initialImage"/> on
    /// first reference (ISO §2023:14.6.2.3.2 — external data takes its initial state once per run unit). The cell
    /// is the ONE shared-storage shape (<see cref="StorageCell"/>), so ADDRESS OF an EXTERNAL item needs no
    /// special case.</summary>
    public StorageCell Cell(string name, string initialImage)
    {
        if (!_cells.TryGetValue(name, out var h)) _cells[name] = h = new StorageCell { Ref = initialImage };
        return h;
    }

    /// <summary>The same cell, created by <paramref name="create"/> when the run unit first names it — the form a
    /// cell with a SEEDED dynamic-length half needs, since its seed must run once, at creation,
    /// and never again on a later describer's access.</summary>
    public StorageCell Cell(string name, Func<StorageCell> create)
    {
        if (!_cells.TryGetValue(name, out var h)) _cells[name] = h = create();
        return h;
    }

    /// <summary>Register <paramref name="describer"/>'s description of external <paramref name="name"/> and check
    /// its conformance against every OTHER describer already registered in the run unit (ISO §2023:14.8.4; raise points
    /// §2023:14.9.4.4 GR3e / §2023:14.9.23.4 GR7d). <paramref name="gate"/> is the pre-ANDed enablement mask — CALL-site
    /// mask &amp; activated element's before-Environment-division mask (§2023:14.8.4.1's both-elements rule) — so a
    /// zero gate stores without checking (checking not enabled ⇒ the condition is not raised, §2023:14.6.13.1.1).
    /// A detected violation whose bit is in the gate throws <see cref="CobolCallException"/> carrying the Table 13
    /// level-3 name: the activation unwinds to the CALL site ("the program call is not successful", §2023:14.9.4.4 GR3e), where
    /// the ON EXCEPTION phrase or the §2023:14.6.13.1.3 sequence takes it (§2023:14.9.4.4 GR3h).</summary>
    public void Describe(string describer, string name, ExternalDescriptor desc, ExternalChecks gate)
    {
        // An external FILE CONNECTOR and an external RECORD are different external object classes that may share
        // one name (an FD IS EXTERNAL externalizes both under the FD name, §2023:13.18.22.4 GR4a/GR4b) — bucket by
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

    /// <summary>§2023:14.8.4.2 and §2023:14.8.4.4 for two describers of one external file connector, each its descriptor's own
    /// relation (<see cref="ExternalFileDescriptor.ControlItemsDisagree"/>, <see cref="ExternalFileDescriptor.EntriesDisagree"/>).</summary>
    private static void CheckFile(string name, string other, string describer, ExternalFileDescriptor prior,
        ExternalFileDescriptor desc, ExternalChecks gate)
    {
        if ((gate & ExternalChecks.DataMismatch) != 0 && prior.ControlItemsDisagree(desc))
            throw new CobolCallException(
                $"external file '{name}': the FILE STATUS / LINAGE / RELATIVE KEY data items of '{other}' and "
                + $"'{describer}' are not external data items and/or do not refer to the same corresponding "
                + "storage in each runtime element (ISO §2023:14.8.4.2 — EC-EXTERNAL-DATA-MISMATCH)",
                "EC-EXTERNAL-DATA-MISMATCH");
        if ((gate & ExternalChecks.FileMismatch) != 0 && prior.EntriesDisagree(desc))
            throw new CobolCallException(
                $"external file '{name}': the file control entries of '{other}' and '{describer}' are not "
                + $"consistent ('{prior.SelectFingerprint}|DELIM={prior.RecordDelimiter}' vs "
                + $"'{desc.SelectFingerprint}|DELIM={desc.RecordDelimiter}') "
                + "(ISO §2023:14.8.4.4 / §2023:12.4.5.3 GR1 — EC-EXTERNAL-FILE-MISMATCH)",
                "EC-EXTERNAL-FILE-MISMATCH");
    }
}
