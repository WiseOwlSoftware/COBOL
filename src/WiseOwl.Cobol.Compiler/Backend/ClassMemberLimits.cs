// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using System.Reflection;
using System.Reflection.Metadata;
using System.Reflection.PortableExecutable;

namespace WiseOwl.Cobol.Compiler.Backend;

/// <summary>The kinds of member of which the .NET runtime limits the number in one class.</summary>
internal enum ClassMemberKind { Method, InstanceField, StaticField }

/// <summary>A class that has more members of one kind than the .NET runtime loads.</summary>
/// <param name="ClassNames">The simple name of the class, then those of the classes it is nested in, the innermost first.</param>
/// <param name="Kind">The kind of member.</param>
/// <param name="Count">How many the class has.</param>
/// <param name="Limit">How many the runtime loads.</param>
internal sealed record ClassMemberExcess(ImmutableArray<string> ClassNames, ClassMemberKind Kind, int Count, int Limit);

/// <summary>
/// ⛔ HOW MANY MEMBERS ONE CLASS OF A GENERATED PROGRAM MAY HAVE (kb/Work PB8470). The .NET runtime refuses to load a class past these numbers, which metadata itself can hold,
/// so no writer of an assembly reports them. A back end asks <see cref="FirstExcess"/> of the finished image, before it takes the place of the output file: only the image has
/// the members the printer of the tree adds (a lambda is a method of the class it is made in or of a closure class, which each back end arranges in its own way), so the answer is exact, and it is
/// the same question for every back end.
/// <para>The numbers are those at which a class generated for the test still loads and the next does not (.NET 11 CoreCLR): the runtime gives each method a 16-bit slot and keeps 14
/// of the values, and it counts the instance and the static fields of a class apart.</para>
/// </summary>
/// <param name="Methods">The most methods, constructors included.</param>
/// <param name="InstanceFields">The most instance fields.</param>
/// <param name="StaticFields">The most static fields.</param>
internal sealed record ClassMemberLimits(int Methods, int InstanceFields, int StaticFields)
{
    /// <summary>The runtime's own limits.</summary>
    public static readonly ClassMemberLimits Runtime = new(65_521, 65_535, 65_535);

    /// <summary>The first class of the assembly <paramref name="image"/> holds that is past a limit, or null when the runtime loads them all. The stream is read from its beginning and left open.</summary>
    public ClassMemberExcess? FirstExcess(Stream image)
    {
        image.Position = 0;
        using var pe = new PEReader(image, PEStreamOptions.LeaveOpen);
        var metadata = pe.GetMetadataReader();
        foreach (var handle in metadata.TypeDefinitions)
        {
            var type = metadata.GetTypeDefinition(handle);
            int methods = type.GetMethods().Count;
            if (methods > Methods) return new(NamesOf(metadata, type), ClassMemberKind.Method, methods, Methods);
            var fields = type.GetFields();
            if (fields.Count <= Math.Min(InstanceFields, StaticFields)) continue;
            int statics = fields.Count(field => (metadata.GetFieldDefinition(field).Attributes & FieldAttributes.Static) != 0);
            if (fields.Count - statics > InstanceFields) return new(NamesOf(metadata, type), ClassMemberKind.InstanceField, fields.Count - statics, InstanceFields);
            if (statics > StaticFields) return new(NamesOf(metadata, type), ClassMemberKind.StaticField, statics, StaticFields);
        }
        return null;
    }

    private static ImmutableArray<string> NamesOf(MetadataReader metadata, TypeDefinition type)
    {
        var names = ImmutableArray.CreateBuilder<string>();
        names.Add(metadata.GetString(type.Name));
        while (type.GetDeclaringType() is { IsNil: false } declaring)
        {
            type = metadata.GetTypeDefinition(declaring);
            names.Add(metadata.GetString(type.Name));
        }
        return names.ToImmutable();
    }
}
