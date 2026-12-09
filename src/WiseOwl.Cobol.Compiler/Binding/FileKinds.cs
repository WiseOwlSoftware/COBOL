// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>The KIND of file a rule is screened on — the set that <see cref="FileControlKeyRule.ScreenedOn"/>
/// names. One member per <see cref="FileOrganization"/>, plus <see cref="SortMerge"/> for a file described by a
/// sort-merge file description entry, which §2023:12.4.5.1's Format 4 gives no organization to speak of.
/// <para>⛔ IT IS A SET, NOT A SCALAR, and that is the whole shape of kb/Work PB742. The column used to be one
/// <see cref="FileOrganization"/> meaning "the organization whose §2023:12.4.5.1 format carries this clause", which
/// conflated two different facts: WHICH FORMAT the clause belongs to (a function of the key role, and fixed) and
/// WHICH FILES the rule is in force over. They are the same set for every rule stated INSIDE a format, and they
/// are DISJOINT for §2023:12.4.5.2 SR8/SR9, which are stated about a clause appearing where its format does not
/// apply. A scalar column cannot express the second, so those two rules had no row and no site at all
/// (feedback_model_the_rule_shape_not_one_case).</para></summary>
[Flags]
internal enum FileKinds
{
    None = 0,
    Sequential = 1 << FileOrganization.Sequential,
    LineSequential = 1 << FileOrganization.LineSequential,
    Relative = 1 << FileOrganization.Relative,
    Indexed = 1 << FileOrganization.Indexed,

    /// <summary>A file described by a sort-merge file description entry (an SD). Not an organization: §2023:12.4.5.1
    /// Format 4 admits only the SEQUENTIAL phrase, and §2023:12.4.5.2 SR13 requires the SD.</summary>
    SortMerge = 1 << 8,

    /// <summary>Every organization — the four §2023:12.4.5.10.3 phrases, no sort-merge file.</summary>
    AnyOrganization = Sequential | LineSequential | Relative | Indexed,
}
