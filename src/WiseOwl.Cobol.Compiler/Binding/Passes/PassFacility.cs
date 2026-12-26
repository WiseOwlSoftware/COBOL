// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding.Passes;

/// <summary>The facility a bind pass serves. A pass whose body is a loop over the items, files, reports or
/// communication descriptions that carry one source facility declares that facility, and <see cref="BindPipeline"/> does not
/// enter it for a unit the facility is absent from: the body would have visited nothing, and entering it costs the JIT of
/// its whole IL. <see cref="Always"/> is a pass that serves no one facility (its rule holds of every program). A pass is
/// listed in the manifest with one of these, never without (<c>PassFacilityDriftTests</c>).</summary>
[Flags]
public enum PassFacility
{
    /// <summary>No facility gates the pass: it runs for every unit.</summary>
    Always = 1 << 0,
    /// <summary>At least one file is declared (SELECT / FD / SD).</summary>
    Files = 1 << 1,
    /// <summary>A file carries a CODE-SET clause (§2023:13.18.13).</summary>
    CodeSet = 1 << 2,
    /// <summary>A file has an FD record area to screen, or an entry carries SELECT WHEN (§2023:13.18.51).</summary>
    RecordFormat = 1 << 3,
    /// <summary>An item carries an OCCURS clause (any format).</summary>
    Occurs = 1 << 4,
    /// <summary>An item carries OCCURS DYNAMIC.</summary>
    OccursDynamic = 1 << 5,
    /// <summary>An item carries OCCURS ... KEY IS.</summary>
    OccursKeys = 1 << 6,
    /// <summary>An item carries format-2 VALUE table values (§2023:13.18.63).</summary>
    TableValues = 1 << 7,
    /// <summary>A group item carries a VALUE clause (§2023:13.18.63 group value) or a content-validation entry (its format 5).</summary>
    GroupValue = 1 << 8,
    /// <summary>An item lies within a CONSTANT RECORD (§2023:13.16.3).</summary>
    ConstantRecord = 1 << 9,
    /// <summary>An item carries ALIGNED (§2023:13.18.1).</summary>
    Aligned = 1 << 10,
    /// <summary>A report description exists or a file names a report (REPORT SECTION, §2023:13.14).</summary>
    Reports = 1 << 11,
    /// <summary>A communication description entry exists (COMMUNICATION SECTION).</summary>
    Communication = 1 << 12,
    /// <summary>A method-scoped record root exists (an OO method's own data).</summary>
    MethodScopedRoots = 1 << 13,
}

/// <summary>Which <see cref="PassFacility"/> values a unit holds. The item facts are scanned once, over the
/// forests the clause passes walk, when the first gated pass asks, which is after ExpandTypes has made every TYPE and SAME AS
/// copy (a copy's group-ness, and so a group VALUE, exists only once expanded; no later pass adds an item or a clause); the file, report, communication and method-root
/// facts are O(1) reads of the state as it stands when a pass is about to run.</summary>
internal sealed class FacilityPresence
{
    private PassFacility _items;
    private bool _scanned;

    /// <summary>Scan the unit's items once, at the first pass that asks about an item facility.</summary>
    private void ScanItems(DataBinder binder)
    {
        _scanned = true;
        foreach (var item in binder.Forests.ClauseResolutionForest()) _items |= Of(item);
        foreach (var item in binder.Forests.CompositionForest()) _items |= Of(item);
    }

    private static PassFacility Of(DataItem item)
    {
        var f = (PassFacility)0;
        // A keyless fixed table carries its count in Occurs alone, with no OccursSpec (DataItem.OccursSpec).
        if (item.IsTable || item.OccursSpec is not null) f |= PassFacility.Occurs;
        if (item.OccursSpec is { } spec)
        {
            if (spec.IsDynamic) f |= PassFacility.OccursDynamic;
            if (spec.Keys.Count > 0) f |= PassFacility.OccursKeys;
        }
        if (item.TableValues is { Count: > 0 }) f |= PassFacility.TableValues;
        if (item.HasGroupValue || (item.IsGroup && item.ContentEntryValues.Any())) f |= PassFacility.GroupValue;
        if (item.IsWithinConstantRecord) f |= PassFacility.ConstantRecord;
        if (item.IsAligned) f |= PassFacility.Aligned;
        if (item.SelectWhen is not null) f |= PassFacility.RecordFormat;
        return f;
    }

    /// <summary>True when a pass declaring <paramref name="serves"/> has anything to do in <paramref name="binder"/>'s unit.</summary>
    public bool Serves(DataBinder binder, PassFacility serves)
    {
        if ((serves & PassFacility.Always) != 0) return true;
        if (!_scanned) ScanItems(binder);
        if ((serves & _items) != 0) return true;
        var files = binder.State.Files.Declared;
        if ((serves & PassFacility.Files) != 0 && files.Count > 0) return true;
        if ((serves & PassFacility.CodeSet) != 0 && files.Any(f => f.CodeSetRecordClass is not null)) return true;
        if ((serves & PassFacility.RecordFormat) != 0 && files.Any(f => f.HasFd && !f.IsSortMerge)) return true;
        if ((serves & PassFacility.Reports) != 0
            && (binder.State.Reports.Declared.Count > 0 || files.Any(f => f.ReportNames.Count > 0))) return true;
        if ((serves & PassFacility.Communication) != 0 && binder.State.Communication.Declared.Count > 0) return true;
        if ((serves & PassFacility.MethodScopedRoots) != 0 && binder.Oo.MethodScopedRoots.Count > 0) return true;
        return false;
    }
}

/// <summary>The drift witness of the facility gate (<c>PassFacilityDriftTests</c>). While one is
/// <see cref="Current"/> on the calling flow, <see cref="DataBinder.BindResolve"/> enters every pass the gate skips and records
/// what the pass did there: the diagnostics it reported and the fact-set appends it made. A gate is sound exactly when every
/// such record is empty and the compile's diagnostics and emitted C# are those of the gated compile; a rule added to a
/// gated pass whose subject is not the pass's facility fails the witness instead of vanishing from the programs that lack it.
/// Nothing in the compiler sets it.</summary>
internal sealed class FacilityWitness
{
    private static readonly AsyncLocal<FacilityWitness?> s_current = new();

    /// <summary>The witness of the calling flow, or null (every compile but the drift test's).</summary>
    internal static FacilityWitness? Current => s_current.Value;

    /// <summary>What one skipped pass did when entered: its name, the diagnostics it reported, its fact-set appends.</summary>
    internal sealed record Entry(string Pass, IReadOnlyList<string> Diagnostics, int Appends);

    private readonly List<Entry> _entries = [];

    /// <summary>Every skipped pass entered so far, in the order entered.</summary>
    internal IReadOnlyList<Entry> Entries { get { lock (_entries) return [.. _entries]; } }

    /// <summary>Install a witness on the calling flow; disposing the result removes it.</summary>
    internal static Scope Install(FacilityWitness witness)
    {
        var previous = s_current.Value;
        s_current.Value = witness;
        return new Scope(previous);
    }

    /// <summary>Record what a skipped pass did when <see cref="DataBinder.BindResolve"/> entered it.</summary>
    internal void Add(string pass, IReadOnlyList<string> diagnostics, int appends)
    {
        lock (_entries) _entries.Add(new Entry(pass, diagnostics, appends));
    }

    /// <summary>The installed witness; disposing it restores the one before.</summary>
    internal readonly struct Scope(FacilityWitness? previous) : IDisposable
    {
        public void Dispose() => s_current.Value = previous;
    }
}
