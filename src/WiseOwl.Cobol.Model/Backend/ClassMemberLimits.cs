// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;

namespace WiseOwl.Cobol.Compiler.Backend;

/// <summary>The kinds of member of which the .NET runtime limits the number in one class.</summary>
internal enum ClassMemberKind { Method, InstanceField, StaticField }

/// <summary>A class that has more members of one kind than the .NET runtime loads.</summary>
/// <param name="ClassNames">The simple name of the class, then those of the classes it is nested in, the innermost first.</param>
/// <param name="Kind">The kind of member.</param>
/// <param name="Count">How many the runtime counts for the class, <paramref name="Inherited"/> included.</param>
/// <param name="Inherited">How many of them its base classes declare.</param>
/// <param name="Limit">How many the runtime loads.</param>
internal sealed record ClassMemberExcess(ImmutableArray<string> ClassNames, ClassMemberKind Kind, int Count, int Inherited, int Limit);

/// <summary>
/// ⛔ HOW MANY MEMBERS ONE CLASS OF A GENERATED PROGRAM MAY HAVE (kb/Work PB8470). The .NET runtime refuses to load a class past these numbers, which metadata itself can hold,
/// so no writer of an assembly reports them. A back end asks <see cref="FirstExcess"/> of the finished image, before it takes the place of the output file: only the image has
/// the members the printer of the tree adds (a lambda is a method of the class it is made in or of a closure class, which each back end arranges in its own way), and it is
/// the same question for every back end.
/// <para>The numbers are those at which a class generated for the test still loads and the next does not (.NET 11 CoreCLR). What the runtime counts for a class, measured the same way:</para>
/// <list type="bullet">
/// <item>its instance fields and those of every base class;</item>
/// <item>its own static fields, apart from the instance fields, and none of a base class;</item>
/// <item>its method slots: each method it declares except an override, which takes the slot of the method it overrides, and each virtual method a base class declares. A value type's virtual
/// method takes one slot more, for the entry that is called with the boxed value. The slots are numbered in 16 bits, of which the runtime keeps some values and the virtual methods of
/// <see cref="object"/> take 4: <see cref="Methods"/> leaves both out. (An interface has 3 slots more than a class; it is held to the number of a class.)</item>
/// </list>
/// </summary>
/// <param name="Methods">The most methods, constructors and the inherited virtual methods included.</param>
/// <param name="InstanceFields">The most instance fields, the inherited included.</param>
/// <param name="StaticFields">The most static fields.</param>
internal sealed record ClassMemberLimits(int Methods, int InstanceFields, int StaticFields)
{
    /// <summary>The runtime's own limits.</summary>
    public static readonly ClassMemberLimits Runtime = new(65_521, 65_535, 65_535);

    /// <summary>The first class of the assembly <paramref name="image"/> holds that is past a limit, or null when the runtime loads them all. The stream is read from its beginning and left open.</summary>
    /// <param name="image">The finished assembly.</param>
    /// <param name="repositoryReferences">The assemblies of the external repository it references (<see cref="BackendOptions.RepositoryReferences"/>), any of which may declare a base class.</param>
    public ClassMemberExcess? FirstExcess(Stream image, IReadOnlyList<string> repositoryReferences)
    {
        using var classes = new ClassMemberCounts(image, repositoryReferences);
        foreach (var type in classes.Defined)
        {
            var (own, inherited) = (classes.Declared(type), classes.Inherited(type));
            if (own.MethodSlots + inherited.VirtualMethods > Methods) return Excess(ClassMemberKind.Method, own.MethodSlots, inherited.VirtualMethods, Methods);
            if (own.InstanceFields + inherited.InstanceFields > InstanceFields) return Excess(ClassMemberKind.InstanceField, own.InstanceFields, inherited.InstanceFields, InstanceFields);
            if (own.StaticFields > StaticFields) return Excess(ClassMemberKind.StaticField, own.StaticFields, 0, StaticFields);

            ClassMemberExcess Excess(ClassMemberKind kind, int declared, int fromBases, int limit) => new(classes.NamesOf(type), kind, declared + fromBases, fromBases, limit);
        }
        return null;
    }
}
