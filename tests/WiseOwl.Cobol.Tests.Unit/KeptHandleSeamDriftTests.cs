// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Reflection;
using WiseOwl.Cobol.Runtime.IO;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ WHAT A CLOSE UNDER COMMIT CONTROL KEPT IS ASKED THROUGH ONE SEAM, AND A KEYED CONNECTOR'S HOST HANDLE IS ONE OBJECT (kb/Work PB6433,
/// PB6525; DESIGN-architecture-review.md §8.3). Each organization states one fact about its kept handle (<c>KeptHandleShare</c>) and
/// builds one give-back (<c>KeptGiveBack</c>, a <see cref="KeptHandleGiveBack"/>); <see cref="FileConnector"/> answers from them,
/// once, whether the handle is held, whether it excludes every other open, the OPEN OUTPUT's probe for another handle and a DELETE
/// FILE's give-back. Two copies of the probe-and-retake rule are what let the sequential and keyed organizations drift. The keyed
/// connector's stream, region endpoint and coherence travel as one <c>StoreHandle</c>, the object its CLOSE keeps whole; four
/// parallel fields are what let a give-back clear three of them.
/// </summary>
public sealed class KeptHandleSeamDriftTests
{
    private const BindingFlags Declared = BindingFlags.Instance | BindingFlags.Static | BindingFlags.Public | BindingFlags.NonPublic | BindingFlags.DeclaredOnly;

    /// <summary>The questions are FileConnector's and no organization can answer them again: neither is virtual, and the two
    /// hooks the organizations do answer are exactly the seam.</summary>
    [Fact]
    public void TheKeptHandleQuestions_AreAnsweredOnceByTheBase()
    {
        var baseType = typeof(FileConnector);
        foreach (string question in new[] { "HeldByAnotherHandle", "GiveBackForRemoval" })
        {
            var method = baseType.GetMethod(question, Declared);
            Assert.NotNull(method);
            Assert.False(method!.IsVirtual, $"FileConnector.{question} is virtual: an organization could write the give-back-and-retake rule again");
        }
        foreach (string derived in new[] { "HoldsKeptHandle", "KeptHandleExcludesEveryOpen" })
        {
            var property = baseType.GetProperty(derived, Declared);
            Assert.NotNull(property);
            Assert.False(property!.GetMethod!.IsVirtual, $"FileConnector.{derived} is virtual: it is derived from KeptHandleShare, once");
        }
        foreach (var organization in new[] { typeof(SequentialConnector), typeof(KeyedConnector) })
        {
            Assert.NotNull(organization.GetProperty("KeptHandleShare", Declared));
            Assert.NotNull(organization.GetMethod("KeptGiveBack", Declared));
        }
    }

    /// <summary>The state a ROLLBACK leaves on a removed file is the base's one property, and no organization keeps a field of its own
    /// for it.</summary>
    [Fact]
    public void TheFileRemovedState_IsTheBasesAlone()
    {
        Assert.NotNull(typeof(FileConnector).GetProperty("FileRemovedByRollback", Declared));
        foreach (var organization in new[] { typeof(SequentialConnector), typeof(KeyedConnector) })
            Assert.Null(organization.GetField("_fileRemoved", Declared));
    }

    /// <summary>The keyed connector holds its host handle as ONE <c>StoreHandle</c> field: no stream, safe handle or region endpoint of
    /// its own beside it.</summary>
    [Fact]
    public void TheKeyedConnector_HoldsItsHandleAsOneObject()
    {
        var fields = typeof(KeyedConnector).GetFields(Declared).Where(f => !f.IsStatic).ToList();
        Assert.Contains(fields, f => f.Name == "_storeHandle" && f.FieldType.Name == "StoreHandle");
        foreach (var part in new[] { typeof(FileStream), typeof(Microsoft.Win32.SafeHandles.SafeFileHandle) })
            Assert.DoesNotContain(fields, f => f.FieldType == part);
        Assert.DoesNotContain(fields, f => f.FieldType.Name == "RegionLocks");
    }
}
