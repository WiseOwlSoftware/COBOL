// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.ScreenSection;
using WiseOwl.Cobol.Runtime.Exceptions;
using WiseOwl.Cobol.Runtime.Screens;

namespace WiseOwl.Cobol.Compiler.Binding.Bound;

// The bound statements of screen handling (docs/rearchitecture/DESIGN-screen-facility.md section 3.3): ACCEPT format 3
// (ISO §2023:14.9.1), DISPLAY format 2 (§2023:14.9.11) and SET format 6 (§2023:14.9.39). Each names a screen record and one of its
// entries; the record's transfers are the record's (ScreenItemModel.Load and Store), bound once and never copied into a statement.

/// <summary>The items the SPECIAL-NAMES paragraph names for screen handling (ISO §2023:12.3.7), resolved once for a source element
/// and held by its configuration (<c>ConfigurationSlice.Screen</c>, <c>ConfigurationFacts.Screen</c>). Every ACCEPT screen
/// statement of the element stores through them; no statement holds a copy.</summary>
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

/// <summary><c>ACCEPT screen-name-1 [AT LINE … COLUMN …] [ON EXCEPTION …] [NOT ON EXCEPTION …] [END-ACCEPT]</c> (ISO §2023:14.9.1
/// format 3). <paramref name="Item"/> is the entry screen-name-1 names, the record's level-1 entry or one subordinate to it, and
/// the statement acts on that entry and every entry subordinate to it (<see cref="ScreenItems.Covered"/>).
/// <paramref name="Line"/> and <paramref name="Column"/> are the operands of the AT phrase, each an unsigned integer
/// (§2023:14.9.1.3 SR5) and null when not written. The exception phrases hold their bound imperative statements as CALL's do; a
/// null list is a phrase that is not written.</summary>
public sealed record BoundAcceptScreen(
    ScreenModel Record,
    ScreenItemModel Item,
    BoundOperand? Line,
    BoundOperand? Column,
    IReadOnlyList<BoundStatement>? OnException,
    IReadOnlyList<BoundStatement>? NotOnException) : BoundStatement, IProfiledStatement
{
    /// <inheritdoc/>
    public EcCheckingProfile CheckingProfile { get; init; } = EcCheckingProfile.None;

    /// <inheritdoc/>
    public BoundStatement WithCheckingProfile(EcCheckingProfile profile) => this with { CheckingProfile = profile };

    /// <summary>The statement is written with END-ACCEPT.</summary>
    public bool HasEndTerminator { get; init; }

    /// <summary>The CRT status item and the cursor locator of the source element: the one instance its configuration holds
    /// (<c>ConfigurationSlice.Screen</c>), referenced here so that every pass over the statement sees the two items it stores
    /// into (§2023:14.9.1.4 GR23) and the one it reads (GR18).</summary>
    public ScreenSpecialNames SpecialNames { get; init; } = ScreenSpecialNames.None;
}

/// <summary><c>DISPLAY screen-name-1 [AT LINE … COLUMN …] [ON EXCEPTION …] [NOT ON EXCEPTION …] [END-DISPLAY]</c> (ISO
/// §2023:14.9.11 format 2). The members are those of <see cref="BoundAcceptScreen"/>; the operands of the AT phrase follow
/// §2023:14.9.11.3 SR5. The statement stores into no data item of the program.</summary>
public sealed record BoundDisplayScreen(
    ScreenModel Record,
    ScreenItemModel Item,
    BoundOperand? Line,
    BoundOperand? Column,
    IReadOnlyList<BoundStatement>? OnException,
    IReadOnlyList<BoundStatement>? NotOnException) : BoundStatement, IProfiledStatement
{
    /// <inheritdoc/>
    public EcCheckingProfile CheckingProfile { get; init; } = EcCheckingProfile.None;

    /// <inheritdoc/>
    public BoundStatement WithCheckingProfile(EcCheckingProfile profile) => this with { CheckingProfile = profile };

    /// <summary>The statement is written with END-DISPLAY.</summary>
    public bool HasEndTerminator { get; init; }
}

/// <summary>One attribute phrase of SET format 6: the attribute and whether it is set ON or OFF.</summary>
public readonly record struct ScreenAttributeChange(ScreenAttributes Attribute, bool On);

/// <summary><c>SET screen-name-1 ATTRIBUTE {attribute {ON | OFF}} …</c> (ISO §2023:14.9.39 format 6). <paramref name="Item"/> is
/// the entry screen-name-1 names; <paramref name="Changes"/> holds the attribute phrases in the order written, each attribute at
/// most once (§2023:14.9.39.3 SR15). The setting lasts until another SET changes it or the runtime element enters its initial
/// state (§2023:14.6.2.3.2).</summary>
public sealed record BoundSetScreenAttribute(
    ScreenModel Record,
    ScreenItemModel Item,
    IReadOnlyList<ScreenAttributeChange> Changes) : BoundStatement;

/// <summary>Which entries of a screen record a statement that names one of them acts on.</summary>
public static class ScreenItems
{
    /// <summary><paramref name="item"/> and every entry subordinate to it, in declaration order: the entries of the record from
    /// <paramref name="item"/> up to the next entry that is not its descendant.</summary>
    public static IEnumerable<ScreenItemModel> Covered(ScreenItemModel item)
    {
        var items = item.Record.Items;
        yield return item;
        for (int i = item.Index + 1; i < items.Count && IsWithin(items[i], item.Index); i++)
            yield return items[i];
    }

    /// <summary>Whether <paramref name="item"/> has the entry at <paramref name="ancestor"/> above it in its record.</summary>
    private static bool IsWithin(ScreenItemModel item, int ancestor)
    {
        for (int parent = item.Spec.Parent; parent >= 0; parent = item.Record.Items[parent].Spec.Parent)
            if (parent == ancestor) return true;
        return false;
    }

    /// <summary>The data items an ACCEPT of <paramref name="item"/> stores into by its transfers (§2023:14.9.1.4 GR22): the
    /// statements of each covered input entry's store.</summary>
    public static IEnumerable<BoundStatement> StoreSteps(ScreenItemModel item) =>
        Covered(item).SelectMany(covered => covered.Store?.Steps ?? []);

    /// <summary>The statements that give each covered output entry its value (§2023:14.9.1.4 GR13, §2023:14.9.11.4 GR13).</summary>
    public static IEnumerable<BoundStatement> LoadSteps(ScreenItemModel item) =>
        Covered(item).SelectMany(covered => covered.Load?.Steps ?? []);
}
