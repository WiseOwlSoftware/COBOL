// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Runtime.Exceptions;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// The list of exception conditions Wise Owl COBOL never sets to exist by itself (<c>tests/doc-facts/declined-raise-sites.json</c>) is exactly
/// the exception-names the compiler can enable at no statement. ISO §2023:14.6.13.1.1: "it is raised only if checking for that exception
/// condition is enabled", and a statement's checking covers the names <see cref="StatementRaiseDeclarations"/> declares for it, so a program that
/// writes <c>&gt;&gt;TURN … CHECKING ON</c> for a name nothing declares is never told of the condition. Such a name is one the conformance
/// statement says is not detected (Annex A.3 item 40, Annex A.1 item 100), and <c>scripts/docchecks/facts.py</c> holds each listed name to
/// the row that says so. A name that loses its last declaration, and a listed name a statement comes to declare, both fail here.
/// </summary>
public sealed class UndetectedExceptionConditionTests
{
    /// <summary>The conditions raised in the ACTIVATING element, for a name chosen at run time (§2023:14.9.18.4 GR1b, §2023:14.6.13.1.5): the
    /// activating statement carries its own <see cref="EcCheckingProfile"/>, which answers for any catalogued name, so no statement
    /// declares them. The suite sets each to exist (<c>GOBACK … RAISING LAST</c> with no exception, an exception object that crosses an activation).</summary>
    internal static readonly string[] RaisedAtTheActivationBoundary = ["EC-OO-EXCEPTION", "EC-RAISING-NOT-SPECIFIED"];

    private static List<string> Listed() =>
        [.. DocFacts.Load("declined-raise-sites.json").GetProperty("sites").EnumerateArray()
            .SelectMany(site => site.GetProperty("names").EnumerateArray()).Select(name => name.GetString()!).Order(StringComparer.Ordinal)];

    [Fact]
    public void TheListedNames_AreExactlyThoseNoStatementCanEnable()
    {
        var undetected = ExceptionCatalog.Level3Rows.Select(row => row.Name)
            .Except(StatementRaiseDeclarations.AllDeclaredNames, StringComparer.Ordinal)
            .Except(RaisedAtTheActivationBoundary, StringComparer.Ordinal)
            .Order(StringComparer.Ordinal);
        Assert.Equal(undetected, Listed());
    }

    [Fact]
    public void TheNamesRaisedAtTheActivationBoundary_AreCataloguedAndDeclaredByNoStatement()
    {
        Assert.All(RaisedAtTheActivationBoundary, name =>
        {
            Assert.Contains(ExceptionCatalog.Level3Rows, row => row.Name == name);
            Assert.DoesNotContain(name, StatementRaiseDeclarations.AllDeclaredNames);
        });
    }
}
