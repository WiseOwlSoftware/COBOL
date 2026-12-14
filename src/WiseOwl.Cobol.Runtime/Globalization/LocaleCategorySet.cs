// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Runtime;

/// <summary>A SET of locale categories — the operand shape of SET LOCALE format 11 (ISO §2023:14.9.39.2: the LC_ brace
/// carries choice indicators, so "one or more of the alternatives … each at most once … in any order" per §2023:5.2.6.4;
/// DESIGN-locale-facility §4.3 — a scalar category would reject legal source). LC_ALL is every category
/// (§2023:8.2.1's table: WiseOwl COBOL's locale exposes exactly these six).</summary>
[GeneratedCodeCallable]
[Flags]
public enum LocaleCategorySet
{
    None = 0,
    Collate = 1 << 0,
    Ctype = 1 << 1,
    Messages = 1 << 2,
    Monetary = 1 << 3,
    Numeric = 1 << 4,
    Time = 1 << 5,
    All = Collate | Ctype | Messages | Monetary | Numeric | Time,
}
