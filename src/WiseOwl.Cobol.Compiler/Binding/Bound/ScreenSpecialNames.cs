// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding.Bound;

// The bound statements of screen handling (docs/rearchitecture/DESIGN-screen-facility.md section 3.3): ACCEPT format 3
// (ISO §2023:14.9.1), DISPLAY format 2 (§2023:14.9.11) and SET format 6 (§2023:14.9.39). Each names a screen record and one of its
// entries; the record's transfers are the record's (ScreenItemModel.Load and Store), bound once and never copied into a statement.

/// <summary>The items the SPECIAL-NAMES paragraph names for screen handling (ISO §2023:12.3.7), resolved once for a source element
/// and held by its configuration (<c>ConfigurationSlice.Screen</c>). Every ACCEPT screen statement of the element stores through
/// them and refers to this one instance.</summary>
/// <param name="CrtStatus">Data-name-2 of the CRT STATUS clause, a four-character alphanumeric item (§2023:12.3.7.3 SR30) that
/// receives the CRT status (§2023:9.2.3) "prior to the execution of any imperative statement associated with any ON EXCEPTION or NOT
/// ON EXCEPTION clauses"; null when the clause is not written.</param>
/// <param name="Cursor">Data-name-1 of the CURSOR clause, the cursor locator (§2023:9.2.5): six digits, line then column, as one
/// unsigned integer item of usage display or a group of two (§2023:12.3.7.3 SR29). An ACCEPT screen statement reads it to place
/// the cursor (§2023:14.9.1.4 GR18) and stores the cursor's position in it when the statement terminates (GR23); null when the
/// clause is not written.</param>
public sealed record ScreenSpecialNames(Place? CrtStatus, Place? Cursor)
{
    /// <summary>Neither clause is written.</summary>
    public static ScreenSpecialNames None { get; } = new(null, null);
}
