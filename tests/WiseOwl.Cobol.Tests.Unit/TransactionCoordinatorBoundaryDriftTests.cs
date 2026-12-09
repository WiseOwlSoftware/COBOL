// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Microsoft.CodeAnalysis.CSharp;
using Microsoft.CodeAnalysis.CSharp.Syntax;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ THE RUN UNIT'S COMMIT AND ROLLBACK COORDINATION IS ONE TYPE, <c>TransactionCoordinator</c>, BESIDE THE OPEN-FILE TABLE
/// (kb/Work PB6518; DESIGN-architecture-review §8.3's FileRegistry row). It used to be about 450 lines of <c>FileRegistry</c>,
/// so a CLOSE-under-commit rule was edited in the type that holds the OPEN arbitration and the record locks. The registry keeps
/// the table and reaches the transactions only through its <c>Transactions</c> member; none of the coordination's state or
/// steps is declared in it again.
/// </summary>
public sealed class TransactionCoordinatorBoundaryDriftTests
{
    private static readonly string[] CoordinationMembers =
    [
        "_retired", "_retiredSequential", "_rollbackOwed", "_sequential", "Commit", "Rollback", "EndTransactions",
        "TransactionHolders", "KeyedTransactionHolders", "CommitHolder", "CommitKeyed", "RollbackKeyed", "CommitSequential",
        "RollbackSequential", "ReleaseCommitLocks", "ReleaseAllKept", "ReleaseKeptOf", "Retire", "ReclaimRetired",
    ];

    [Fact]
    public void FileRegistry_DeclaresNoneOfTheCommitAndRollbackCoordination()
    {
        var root = CSharpSyntaxTree.ParseText(File.ReadAllText(TestRepo.Src("WiseOwl.Cobol.Runtime", "IO", "FileRegistry.cs")))
            .GetCompilationUnitRoot();
        var registry = root.DescendantNodes().OfType<ClassDeclarationSyntax>().Single(c => c.Identifier.ValueText == "FileRegistry");
        var declared = registry.Members.Select(m => m switch
        {
            MethodDeclarationSyntax method => method.Identifier.ValueText,
            PropertyDeclarationSyntax property => property.Identifier.ValueText,
            FieldDeclarationSyntax field => field.Declaration.Variables[0].Identifier.ValueText,
            BaseTypeDeclarationSyntax type => type.Identifier.ValueText,
            _ => "",
        }).ToHashSet(StringComparer.Ordinal);
        var back = CoordinationMembers.Where(declared.Contains).ToList();
        Assert.True(back.Count == 0,
            "FileRegistry declares the COMMIT/ROLLBACK coordination again: " + string.Join(", ", back)
            + ". It is TransactionCoordinator's (kb/Work PB6518), reached through FileRegistry.Transactions.");

        var coordinator = File.ReadAllText(TestRepo.Src("WiseOwl.Cobol.Runtime", "IO", "TransactionCoordinator.cs"));
        foreach (string member in new[] { "public string? Commit()", "public string? Rollback()", "internal void EndTransactions(bool abnormal)" })
            Assert.Contains(member, coordinator, StringComparison.Ordinal);
    }
}
