// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary>The DATA DIVISION section a data-description entry is written in — the argument of
/// <c>DataEntryBinder.BindEntries</c> (the section-scoped placement rules, e.g. CONSTANT RECORD is WS/LS-only, ISO
/// §2023:13.18.15.3 SR1) and, per root, <see cref="DataItem.Section"/> (the section-worded operand rules).</summary>
public enum EntrySection
{
    WorkingStorage,
    LocalStorage,
    Linkage,
    File,
    Communication,
}
