// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using System.Reflection.Metadata;
using WiseOwl.Cobol.Compiler.Backend;
using WiseOwl.Cobol.Compiler.Binding.Repository;
using WiseOwl.Cobol.Runtime.Repository;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Backend.Cil.Families;

/// <summary>
/// ⛔ A HOST, OR A LATER COMPILATION, SEES THE SAME MODULE WHICHEVER BACK END WROTE IT (kb/Work PB6834 P6, D5;
/// DESIGN-external-repository sections 4.3, 6.2 and 11.2). For each accepted witness, the module srm writes and the one
/// cecil writes have the C# back end's PUBLIC METADATA SURFACE: the same public types, each with the same public
/// members by name, signature and nullable annotations; the same repository attributes (<c>[CobolRepository]</c> on the assembly,
/// <c>[CobolUnit]</c> and the other schema attributes on each type), decoded and compared value by value; and
/// <see cref="RepositoryReader"/> reads the three modules to equal records.
/// </summary>
public sealed class CilMetadataSurfaceTests
{
    /// <summary>The accepted witnesses, by name.</summary>
    public static TheoryData<string> Witnesses => [.. CilWitnesses.All.Select(w => w.Name)];

    [Theory]
    [MemberData(nameof(Witnesses))]
    public void EveryBackEnd_WritesTheSamePublicSurface(string name)
    {
        CilWitnessProgram witness = CilWitnesses.All.Single(w => w.Name == name);
        CilWitness.WithEach(witness, CilWitness.All, compilations =>
        {
            foreach (CilCompilation c in compilations) Assert.True(c.Result.Success, CilWitness.Describe(c));
            CilCompilation reference = compilations[0];
            IReadOnlyList<string> expected = CilSurface.Of(reference.Dll);
            Assert.Contains(expected, line => line.StartsWith("type ", StringComparison.Ordinal));
            foreach (CilCompilation c in compilations.Skip(1))
            {
                IReadOnlyList<string> actual = CilSurface.Of(c.Dll);
                Assert.True(expected.SequenceEqual(actual), $"{CilWitness.Describe(c)}: the public surface differs from csharp's\n"
                    + $"only csharp:\n  {string.Join("\n  ", expected.Except(actual))}\nonly {BackendNames.Of(c.Backend)}:\n  {string.Join("\n  ", actual.Except(expected))}");
            }
        });
    }

    /// <summary>Every nullable attribute of every type and member a source could name, private ones included, is the C# compiler's (<see cref="CilSurface.NullableRows"/>): a C#
    /// program that references the module, or reflection's <c>NullabilityInfoContext</c>, reads one annotation from every image.</summary>
    [Theory]
    [MemberData(nameof(Witnesses))]
    public void EveryBackEnd_WritesTheSameNullableMetadata(string name)
    {
        CilWitnessProgram witness = CilWitnesses.All.Single(w => w.Name == name);
        CilWitness.WithEach(witness, CilWitness.All, compilations =>
        {
            foreach (CilCompilation c in compilations) Assert.True(c.Result.Success, CilWitness.Describe(c));
            IReadOnlyList<string> expected = CilSurface.NullableRows(compilations[0].Dll);
            Assert.NotEmpty(expected);
            foreach (CilCompilation c in compilations.Skip(1))
            {
                IReadOnlyList<string> actual = CilSurface.NullableRows(c.Dll);
                Assert.True(expected.SequenceEqual(actual), $"{CilWitness.Describe(c)}: the nullable attributes differ from csharp's\n"
                    + $"only csharp:\n  {string.Join("\n  ", expected.Except(actual))}\nonly {BackendNames.Of(c.Backend)}:\n  {string.Join("\n  ", actual.Except(expected))}");
            }
        });
    }

    /// <summary>The value a host entry returns for an alphanumeric RETURNING item is a <c>string</c>, never null, in every image.</summary>
    [Fact]
    public void AHostEntryReturningCharacters_ReturnsANonNullString_InEveryImage() =>
        CilWitness.WithEach(CilWitnesses.All.Single(w => w.Name == "linkreturning"), CilWitness.All, compilations =>
        {
            foreach (CilCompilation c in compilations)
                Assert.Contains(CilSurface.Of(c.Dll), line => line.Contains(" String (", StringComparison.Ordinal) && line.Contains(" nullable return [1]", StringComparison.Ordinal));
        });

    [Theory]
    [MemberData(nameof(Witnesses))]
    public void EveryBackEnd_WritesTheSameRepositoryAttributes_AndTheReaderReadsThemEqual(string name)
    {
        CilWitnessProgram witness = CilWitnesses.All.Single(w => w.Name == name);
        CilWitness.WithEach(witness, CilWitness.All, compilations =>
        {
            foreach (CilCompilation c in compilations) Assert.True(c.Result.Success, CilWitness.Describe(c));
            IReadOnlyList<string> expected = SchemaAttributes(compilations[0].Dll);
            Assert.Contains(expected, line => line.Contains(nameof(CobolRepositoryAttribute), StringComparison.Ordinal));
            Assert.Contains(expected, line => line.Contains(nameof(CobolUnitAttribute), StringComparison.Ordinal));
            var records = compilations.Select(c => (c.Backend, Records: Records(c))).ToList();
            Assert.NotEmpty(records[0].Records);
            foreach (CilCompilation c in compilations.Skip(1))
            {
                IReadOnlyList<string> actual = SchemaAttributes(c.Dll);
                Assert.True(expected.SequenceEqual(actual), $"{CilWitness.Describe(c)}: the repository attributes differ from csharp's\n"
                    + $"csharp:\n  {string.Join("\n  ", expected)}\n{BackendNames.Of(c.Backend)}:\n  {string.Join("\n  ", actual)}");
            }
            foreach (var (backend, read) in records.Skip(1))
                Assert.True(records[0].Records.SequenceEqual(read), $"{BackendNames.Of(backend)} on {witness}: RepositoryReader reads records unequal to csharp's");
        });
    }

    /// <summary>The explicit implementation of <c>ICobolProgram.get_Edition</c> (a program compiled under
    /// an edition before COBOL-2023 names it at the activation boundary) is a MethodImpl row the C# back end writes below COBOL-2023
    /// and not at it; srm and cecil write the same rows as the C# back end's image shows them.</summary>
    [Theory]
    [InlineData("cil5x85", 1)]
    [InlineData("cil5x02", 1)]
    public void TheEditionMethodImpl_IsTheCSharpBackEnds_AtEachEdition(string name, int rows)
    {
        CilWitnessProgram witness = CilWitnesses.All.Single(w => w.Name == name);
        CilWitness.WithEach(witness, CilWitness.All, compilations =>
        {
            foreach (CilCompilation c in compilations) Assert.True(c.Result.Success, CilWitness.Describe(c));
            List<string> expected = EditionImpls(compilations[0].Dll);
            Assert.Equal(rows, expected.Count);
            foreach (CilCompilation c in compilations.Skip(1))
                Assert.Equal(expected, EditionImpls(c.Dll));
        });
    }

    /// <summary>The MethodImpl rows whose declaration is <c>ICobolProgram.get_Edition</c>, as
    /// <c>class: body (signature) implements declaration</c>.</summary>
    private static List<string> EditionImpls(string path)
    {
        using var metadata = new CilMetadata(path);
        MetadataReader md = metadata.Reader;
        var rows = new List<string>();
        foreach (TypeDefinitionHandle t in md.TypeDefinitions)
            foreach (MethodImplementationHandle h in md.GetTypeDefinition(t).GetMethodImplementations())
            {
                MethodImplementation impl = md.GetMethodImplementation(h);
                if (impl.MethodDeclaration.Kind is not HandleKind.MemberReference) continue;
                MemberReference declaration = md.GetMemberReference((MemberReferenceHandle)impl.MethodDeclaration);
                string interfaceName = declaration.Parent.Kind is HandleKind.TypeReference ? CilMetadata.FullName(md, (TypeReferenceHandle)declaration.Parent) : "?";
                if (interfaceName != typeof(WiseOwl.Cobol.Runtime.Control.ICobolProgram).FullName || md.GetString(declaration.Name) != "get_Edition") continue;
                MethodDefinition body = md.GetMethodDefinition((MethodDefinitionHandle)impl.MethodBody);
                rows.Add($"{CilMetadata.FullName(md, t)}: {md.GetString(body.Name)} ({CilMetadata.MethodSignature(md, body.Signature)}, {body.Attributes}) "
                    + $"implements {interfaceName}::get_Edition ({CilMetadata.MemberSignature(md, declaration.Signature)})");
            }
        return rows;
    }

    private static IReadOnlyList<object> Records(CilCompilation c)
    {
        RepositoryIndexOutcome opened = RepositoryIndex.Open(c.Dll);
        Assert.True(opened.Index is not null, $"{CilWitness.Describe(c)}: the repository index does not open: {opened.Failure} {opened.Detail}");
        using RepositoryIndex index = opened.Index!;
        RepositoryReadOutcome read = RepositoryReader.Read(index);
        Assert.True(read.Failure == RepositoryReadFailure.None, $"{CilWitness.Describe(c)}: {read.Failure}: {read.Detail}");
        return [.. read.Records];
    }

    /// <summary>Every repository-schema attribute of the assembly at <paramref name="path"/>, decoded, one line each: its owner
    /// (the assembly, or a type and member), its name, and every fixed and named argument's type and value.</summary>
    internal static IReadOnlyList<string> SchemaAttributes(string path)
    {
        using var assembly = new CilMetadata(path);
        MetadataReader md = assembly.Reader;
        var lines = new List<string>();
        foreach (CustomAttributeHandle h in md.CustomAttributes)
        {
            CustomAttribute attribute = md.GetCustomAttribute(h);
            if (RepositoryIndex.SchemaAttributeName(md, attribute) is not { } name) continue;
            CustomAttributeValue<string> value = RepositoryIndex.DecodeSchemaAttribute(attribute);
            string fixedArguments = string.Join(", ", value.FixedArguments.Select(Argument));
            string namedArguments = string.Join(", ", value.NamedArguments.OrderBy(a => a.Name, StringComparer.Ordinal)
                .Select(a => $"{a.Name}={Argument(new CustomAttributeTypedArgument<string>(a.Type, a.Value))}"));
            lines.Add($"{Owner(md, attribute.Parent)} [{name}({fixedArguments}) {{{namedArguments}}}]");
        }
        lines.Sort(StringComparer.Ordinal);
        return lines;
    }

    private static string Argument(CustomAttributeTypedArgument<string> argument) => argument.Value switch
    {
        ImmutableArray<CustomAttributeTypedArgument<string>> elements => $"{argument.Type}[{string.Join(", ", elements.Select(Argument))}]",
        null => $"{argument.Type} null",
        string s => $"{argument.Type} \"{s}\"",
        var v => $"{argument.Type} {v}",
    };

    private static string Owner(MetadataReader md, EntityHandle parent) => parent.Kind switch
    {
        HandleKind.AssemblyDefinition => "assembly",
        HandleKind.TypeDefinition => "type " + CilMetadata.FullName(md, (TypeDefinitionHandle)parent),
        HandleKind.MethodDefinition => "method " + CilMetadata.FullName(md, md.GetMethodDefinition((MethodDefinitionHandle)parent).GetDeclaringType())
            + "::" + md.GetString(md.GetMethodDefinition((MethodDefinitionHandle)parent).Name),
        HandleKind.Parameter => "parameter " + md.GetString(md.GetParameter((ParameterHandle)parent).Name) + " #" + md.GetParameter((ParameterHandle)parent).SequenceNumber,
        var kind => kind.ToString(),
    };
}
