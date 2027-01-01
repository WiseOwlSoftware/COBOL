// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO;
using WiseOwl.Cobol.Runtime.IO.Store;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Store;

/// <summary>The transaction witnesses' view of the three trees of DESIGN-runtime-library.md 2.2.1.10 (in docs/rearchitecture),
/// walked through the trees themselves and never through the engine's own enumeration, so a witness that
/// asks it checks the engine rather than repeating it.</summary>
internal static class TransactionTrees
{
    /// <summary>⛔ The drift test of 2.2.1.12: the HOLDINGS tree's keys are the UNDO tree's without the transaction's id, on the file as <paramref name="reg"/>'s store last
    /// saw it, and every transaction the UNDO tree names is in the TRANSACTIONS tree.</summary>
    public static void AssertHoldingsAreTheUndoKeys(FileRegistry reg, string name = "F")
    {
        var file = reg.PagedStoreOf(name)!;
        var undo = Keys(file.Tree(TreeId.Undo));
        Assert.Equal(new SortedSet<string>(undo.Select(static key => key[(2 * sizeof(ulong))..]), StringComparer.Ordinal), Keys(file.Tree(TreeId.Holdings)));
        Assert.Subset(Keys(file.Tree(TreeId.Transactions)), new HashSet<string>(undo.Select(static key => key[..(2 * sizeof(ulong))])));
    }

    /// <summary>Nothing of any transaction is left in the file as <paramref name="reg"/>'s store last saw it: its three
    /// trees are empty.</summary>
    public static void AssertNoTransactionLeft(FileRegistry reg, string name = "F")
    {
        var file = reg.PagedStoreOf(name)!;
        Assert.True(file.Tree(TreeId.Holdings).IsEmpty, "the HOLDINGS tree is empty once no transaction is open");
        Assert.True(file.Tree(TreeId.Undo).IsEmpty, "the UNDO tree is empty once no transaction is open");
        Assert.True(file.Tree(TreeId.Transactions).IsEmpty, "the TRANSACTIONS tree is empty once no transaction is open");
    }

    private static HashSet<string> Keys(BTree tree)
    {
        var keys = new HashSet<string>();
        Assert.Equal(StoreStatus.Ok, tree.First(out var cursor));
        for (; cursor.HasCurrent; Assert.Equal(StoreStatus.Ok, cursor.Next())) keys.Add(Convert.ToHexString(cursor.Key));
        return keys;
    }
}
