// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>The sections a <see cref="ClausePlacementKind.Residence"/> rule admits, one bit per
/// <see cref="EntrySection"/>. There is no "all" member: a residence sentence lists its sections, the row lists the same ones, and a
/// section added later is refused by every row until a sentence admits it. An "all" member would widen rows silently when a section
/// is added.</summary>
[Flags]
internal enum EntrySections
{
    None = 0,
    WorkingStorage = 1 << (int)EntrySection.WorkingStorage,
    LocalStorage = 1 << (int)EntrySection.LocalStorage,
    Linkage = 1 << (int)EntrySection.Linkage,
    File = 1 << (int)EntrySection.File,
    Communication = 1 << (int)EntrySection.Communication,
}
