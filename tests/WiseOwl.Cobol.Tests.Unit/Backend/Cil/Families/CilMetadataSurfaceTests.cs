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
/// members by name and signature; the same repository attributes (<c>[CobolRepository]</c> on the assembly,
/// <c>[CobolUnit]</c> and the other schema attributes on each type), decoded and compared value by value; and
/// <see cref="RepositoryReader"/> reads the three modules to equal records.
/// </summary>
public sealed class CilMetadataSurfaceTests
{
    /// <summary>The accepted witnesses, by name.</summary>
    public static TheoryData<string> Witnesses => [.. CilWitnesses.Admitted.Select(w => w.Name)];

    /// <summary>⛔ The accepted witnesses whose public surface waits for the CIL back ends' nullable metadata (kb/Work PB7252): a class's public methods take and return
    /// reference types (an OO method's <c>ManagedPointer&lt;string&gt;</c> parameter, <c>__CobolInvoke</c>'s method name, a class's factory properties, a user function's <c>Call</c>), whose annotations the C# image states and the CIL images
    /// do not yet; a published record struct's members likewise (the record's string members, its synthesized <c>Equals</c> and operators). Each is held by
    /// <see cref="AWitnessWaitingOnNullableMetadata_HasTheSamePublicSurface_ButItsAnnotations"/> until PB7252 lands; then it leaves this list.</summary>
    private static readonly ImmutableHashSet<string> WaitingOnNullableMetadata = ["ooforms", "ooimport", "oomulti", "oolater", "pubgroup", "f3method", "methoduse", "refmodarg", "dyngroup", "oouniversalbase", "oofinalproperty", "ispat", "postinc"];

    /// <summary>The accepted witnesses whose whole public surface, annotations included, is compared.</summary>
    public static TheoryData<string> SurfaceWitnesses => [.. CilWitnesses.Admitted.Select(w => w.Name).Where(n => !WaitingOnNullableMetadata.Contains(n))];

    /// <summary>The accepted witnesses whose surface is compared but for its nullable annotations (<see cref="WaitingOnNullableMetadata"/>).</summary>
    public static TheoryData<string> NullableWaitingWitnesses => [.. WaitingOnNullableMetadata];

    [Theory]
    [MemberData(nameof(SurfaceWitnesses))]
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

    [Theory]
    [MemberData(nameof(NullableWaitingWitnesses))]
    public void AWitnessWaitingOnNullableMetadata_HasTheSamePublicSurface_ButItsAnnotations(string name)
    {
        CilWitnessProgram witness = CilWitnesses.Admitted.Single(w => w.Name == name);
        CilWitness.WithEach(witness, CilWitness.All, compilations =>
        {
            foreach (CilCompilation c in compilations) Assert.True(c.Result.Success, CilWitness.Describe(c));
            IReadOnlyList<string> expected = CilSurface.Of(compilations[0].Dll);
            IReadOnlyList<string> expectedShape = Unannotated(expected);
            Assert.Contains(expectedShape, line => line.StartsWith("type ", StringComparison.Ordinal));
            bool anyAnnotationDiffers = false;
            foreach (CilCompilation c in compilations.Skip(1))
            {
                IReadOnlyList<string> actual = CilSurface.Of(c.Dll);
                IReadOnlyList<string> actualShape = Unannotated(actual);
                Assert.True(expectedShape.SequenceEqual(actualShape), $"{CilWitness.Describe(c)}: the public surface differs from csharp's beyond its nullable annotations\n"
                    + $"only csharp:\n  {string.Join("\n  ", expectedShape.Except(actualShape))}\nonly {BackendNames.Of(c.Backend)}:\n  {string.Join("\n  ", actualShape.Except(expectedShape))}");
                anyAnnotationDiffers |= !expected.SequenceEqual(actual);
            }
            Assert.True(anyAnnotationDiffers, $"{name}'s public surface is the same, annotations included: it no longer waits on kb/Work PB7252, so take it out of WaitingOnNullableMetadata");
        });
    }

    /// <summary>A surface without its nullable annotations: each line up to its <c> nullable </c> suffix (<see cref="CilSurface.Of"/>).</summary>
    private static IReadOnlyList<string> Unannotated(IReadOnlyList<string> surface) =>
        [.. surface.Select(static line => line.IndexOf(" nullable ", StringComparison.Ordinal) is var at and >= 0 ? line[..at] : line)];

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

    /// <summary>The explicit implementation of <c>ICobolProgram.get_IsCobol85</c> (a program compiled under
    /// an edition before 2002 says so at the activation boundary) is a MethodImpl row the C# back end writes below COBOL 2002
    /// and not from it; srm and cecil write the same rows, at 85 and at 2002, as the C# back end's image shows them.</summary>
    [Theory]
    [InlineData("cil5x85", 1)]
    [InlineData("cil5x02", 0)]
    public void TheIsCobol85MethodImpl_IsTheCSharpBackEnds_At85And2002(string name, int rows)
    {
        CilWitnessProgram witness = CilWitnesses.All.Single(w => w.Name == name);
        CilWitness.WithEach(witness, CilWitness.All, compilations =>
        {
            foreach (CilCompilation c in compilations) Assert.True(c.Result.Success, CilWitness.Describe(c));
            List<string> expected = IsCobol85Impls(compilations[0].Dll);
            Assert.Equal(rows, expected.Count);
            foreach (CilCompilation c in compilations.Skip(1))
                Assert.Equal(expected, IsCobol85Impls(c.Dll));
        });
    }

    /// <summary>The MethodImpl rows whose declaration is <c>ICobolProgram.get_IsCobol85</c>, as
    /// <c>class: body (signature) implements declaration</c>.</summary>
    private static List<string> IsCobol85Impls(string path)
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
                if (interfaceName != typeof(WiseOwl.Cobol.Runtime.ICobolProgram).FullName || md.GetString(declaration.Name) != "get_IsCobol85") continue;
                MethodDefinition body = md.GetMethodDefinition((MethodDefinitionHandle)impl.MethodBody);
                rows.Add($"{CilMetadata.FullName(md, t)}: {md.GetString(body.Name)} ({CilMetadata.MethodSignature(md, body.Signature)}, {body.Attributes}) "
                    + $"implements {interfaceName}::get_IsCobol85 ({CilMetadata.MemberSignature(md, declaration.Signature)})");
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
