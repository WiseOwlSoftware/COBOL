// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary>The words a diagnostic names an <see cref="EntrySection"/> by — the section-worded operand and placement
/// rules (the clause-placement residence test, the file-control and RECORD clause operand rules) all phrase it one way.</summary>
public static class EntrySectionWords
{
    /// <summary>The section's name as the standard writes it in running text ("working-storage section").</summary>
    public static string Words(this EntrySection section) => section switch
    {
        EntrySection.WorkingStorage => "working-storage section",
        EntrySection.LocalStorage => "local-storage section",
        EntrySection.Linkage => "linkage section",
        EntrySection.File => "file section",
        EntrySection.Communication => "communication section",
        _ => section.ToString(),
    };
}
