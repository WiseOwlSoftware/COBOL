// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Backend.CSharp.Printing;
using WiseOwl.Cobol.Compiler.Backend;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Runtime.Repository;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// The C# a repository record's attributes are written as, for a test that compiles a library of records to read back (<see cref="RepositoryReaderTests"/>): each
/// <see cref="AttributeApplication"/> the compiler's <see cref="RepositoryAttributes"/> decides, built as the node the lowering builds (<see cref="RepositoryAttributeNodes"/>) and printed
/// by the C# printer, so the round trip a test proves is the emitted one (DESIGN-external-repository §6.2, §17.4).
/// </summary>
internal static class RepositoryAttributeText
{
    /// <summary>The attribute list of <paramref name="application"/>, with its <paramref name="target"/> (<c>assembly: </c>, <c>return: </c>) when it is no declaration's own.</summary>
    public static string Of(AttributeApplication application, string target = "")
    {
        var b = new EmitBuilder();
        using var scope = b.Family(EmitFamily.Repository);
        return CSharpDeclPrinter.Attribute(RepositoryAttributeNodes.Node(b, application), CSharpExprPrinter.OutsideAnyType, target);
    }

    /// <summary>The module's assembly-level record (<see cref="RepositoryAttributes.ModuleAttribute"/>).</summary>
    public static string ModuleRecord(string registrarClrName, IReadOnlyList<RepositoryUnitRow> units, int edition, bool hasSignatures) =>
        Of(RepositoryAttributes.ModuleAttribute(registrarClrName, units, edition, hasSignatures), "assembly: ");

    /// <summary>A unit's <c>[CobolUnit]</c> (<see cref="RepositoryAttributes.UnitAttribute"/>).</summary>
    public static string UnitRecord(RepositoryUnitKind kind, string name, string externalizedName, RepositoryRecord? signature) =>
        Of(RepositoryAttributes.UnitAttribute(kind, name, externalizedName, signature));

    /// <summary>A method's <c>[CobolMethod]</c> (<see cref="RepositoryAttributes.MethodAttribute"/>).</summary>
    public static string MethodRecord(MethodRecord m) => Of(RepositoryAttributes.MethodAttribute(m));

    /// <summary>The <c>[CobolProperty]</c> of each property of one half (<see cref="RepositoryAttributes.PropertyAttributes"/>).</summary>
    public static IEnumerable<string> PropertyRecords(ClassRecord c, bool factory) => RepositoryAttributes.PropertyAttributes(c, factory).Select(a => Of(a));

    /// <summary>The record's own tables, one attribute per line (<see cref="RepositoryAttributes.TableAttributes"/>).</summary>
    public static IEnumerable<string> TableRecords(RepositoryRecord record) => RepositoryAttributes.TableAttributes(record).Select(a => Of(a));

    /// <summary>The attribute lists of one formal (<see cref="RepositoryAttributes.FormalAttributes"/>).</summary>
    public static string FormalRecord(FormalRecord formal) => string.Concat(RepositoryAttributes.FormalAttributes(formal).Select(a => Of(a)));

    /// <summary>The return value's attribute lists (<see cref="RepositoryAttributes.ReturningAttributes"/>).</summary>
    public static string ReturningRecord(DescriptionRecord returning) => string.Concat(RepositoryAttributes.ReturningAttributes(returning).Select(a => Of(a, "return: ")));
}
