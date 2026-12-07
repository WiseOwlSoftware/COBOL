// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Backend.Cil.Model;

namespace WiseOwl.Cobol.Backend.Cil.Catalog;

/// <summary>
/// THE CATALOGUE LOOKED UP BY A NAME THE COMPILER'S OWN DATA STATES (kb/Work PB6850). A lowering that names a member in code
/// uses the generated entry (<c>RuntimeMembers.CobolNum.Store_...</c>) and a rename breaks its build. The few places where the
/// compiler's data names a runtime member (the repository attributes the binder builds, the members of a <c>NumProfile</c> its
/// picture states) come here: the answer is an entry of the catalogue or a loud <see cref="IlModelException"/>, never a
/// reflection lookup of the runtime.
/// </summary>
internal static class CatalogIndex
{
    private static readonly Lazy<Dictionary<string, TypeEntry>> s_types = new(() =>
        RuntimeMembers.AllTypes.ToDictionary(t => t.Assembly + "|" + t.FullName, StringComparer.Ordinal));

    private static readonly Lazy<ILookup<string, MemberEntry>> s_members = new(() =>
        RuntimeMembers.AllMembers.ToLookup(m => m.Declaring.Signature, StringComparer.Ordinal));

    /// <summary>The catalogue's entry for the runtime type <paramref name="type"/>.</summary>
    public static TypeEntry Type(Type type) =>
        s_types.Value.TryGetValue(type.Assembly.GetName().Name + "|" + type.FullName, out TypeEntry found) ? found
            : throw new IlModelException($"{type.FullName} is not in the catalogue: the runtime does not mark it [GeneratedCodeCallable]");

    /// <summary>The one public constructor of the runtime type <paramref name="type"/> that takes <paramref name="arguments"/> arguments.</summary>
    public static MemberEntry Constructor(Type type, int arguments) =>
        Single(Type(type), ".ctor", m => m.Parameters.Length == arguments, $"a constructor of {arguments} arguments");

    /// <summary>The member named <paramref name="name"/> of <paramref name="declaring"/>: the one entry of that name.</summary>
    public static MemberEntry Member(TypeEntry declaring, string name) => Single(declaring, name, _ => true, "a member of that name");

    private static MemberEntry Single(TypeEntry declaring, string name, Func<MemberEntry, bool> accept, string what)
    {
        MemberEntry[] found = [.. s_members.Value[declaring.Signature].Where(m => m.Name == name && accept(m))];
        return found.Length == 1 ? found[0]
            : throw new IlModelException($"{declaring.FullName} has {found.Length} catalogue entries for {what} ({name}); the lowering names exactly one");
    }
}
