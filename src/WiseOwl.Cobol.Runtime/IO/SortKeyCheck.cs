// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Exceptions;

namespace WiseOwl.Cobol.Runtime.IO;

/// <summary>
/// The incompatible-data check of the keys one file SORT or MERGE compares (ISO §2023:14.6.13.2 GR2, GR3). The contents of the
/// key data items "are compared according to the rules for comparison of operands in a relation condition" (§2023:14.9.40.4 GR8;
/// §2023:14.9.24.4 GR3), and an operand whose contents may be used by the statement is a sending operand (§2023:14.6.7), so a key
/// that would be false in a numeric class condition sets EC-DATA-INCOMPATIBLE to exist, and a standard floating-point key
/// holding a NaN or an infinity EC-DATA-NOT-FINITE, exactly as the same two items do in an IF (docs/conformance/3
/// D-SORT-KEY-CONTENT).
/// <para>The conditions are the SORT's or MERGE's own, whichever statement happens to be executing when two records meet:
/// a RELEASE that fills the memory limit sorts a run, and it executes with its own checking. So the checking in effect is
/// taken when the statement begins (<see cref="ForStatement"/>), a comparison only notes what it met
/// (<see cref="Referenced"/>), and the condition is set to exist when the sequence phase ends
/// (<see cref="RaiseIfReferenced"/>), before any record is returned.</para>
/// <para>Only a compared key counts: "If the content of a sending operand is not referenced by a given execution of a
/// statement, any incompatible data in that operand is not detected" (§2023:14.6.13.2). A less significant key is reached only
/// where every more significant one is equal (§2023:14.9.40.4 GR8c), and a sort of one record compares nothing.</para>
/// </summary>
internal sealed class SortKeyCheck
{
    private readonly bool _incompatible;
    private readonly bool _notFinite;

    /// <summary>The first invalid key a comparison reached.</summary>
    private CobolSort.Key? _referenced;

    private SortKeyCheck(bool incompatible, bool notFinite)
    {
        _incompatible = incompatible;
        _notFinite = notFinite;
    }

    /// <summary>The check of a statement that begins now with <paramref name="keys"/>; null when no key of it can set a
    /// condition the statement checks for, so the records are compared with no check at all.</summary>
    public static SortKeyCheck? ForStatement(CobolSort.Key[] keys)
    {
        var check = new SortKeyCheck(RunUnit.Current.Exceptions.IsChecked(CheckedCondition.DataIncompatible), RunUnit.Current.Exceptions.IsChecked(CheckedCondition.DataNotFinite));
        return Array.Exists(keys, k => check.Covers(k)) ? check : null;
    }

    /// <summary>Is the content of <paramref name="key"/> tested? A numeric key is EC-DATA-INCOMPATIBLE's subject unless its
    /// usage is floating-point, and EC-DATA-NOT-FINITE is for the standard floating-point usages alone
    /// (docs/conformance/3 D-FLOAT-EC-DATA).</summary>
    public bool Covers(in CobolSort.Key key) =>
        key.Class is CobolSort.KeyClass.Numeric
        && (key.IsFloat ? _notFinite && key.StandardFloat : _incompatible);

    /// <summary>A comparison used the content of <paramref name="key"/>, which is not valid.</summary>
    public void Referenced(in CobolSort.Key key) => _referenced ??= key;

    /// <summary>The end of the sequence phase of the statement on <paramref name="name"/>: set the condition of the first
    /// invalid key it compared to exist.</summary>
    public void RaiseIfReferenced(string name)
    {
        if (_referenced is not { } key) return;
        string where = $"SORT/MERGE on {CobolFile.SelectNameOf(name)}: the key at byte position {key.Offset + 1} of a record it compared ";
        if (key.IsFloat)
            RunUnit.Current.Exceptions.RaiseIfEnabled(CheckedCondition.DataNotFinite, where
                + "is a NaN or infinite standard-float item (ISO §2023:14.9.40.4 GR8 / §2023:14.9.24.4 GR3; §2023:14.6.13.2 GR3)");
        else
            RunUnit.Current.Exceptions.RaiseIfEnabled(CheckedCondition.DataIncompatible, where
                + "is not valid for its data description (ISO §2023:14.9.40.4 GR8 / §2023:14.9.24.4 GR3; §2023:14.6.13.2 GR2 — "
                + "it would evaluate to false in a numeric class condition)");
    }
}
