// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Globalization;
using System.Reflection;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Backend.CSharp.Printing;

/// <summary>
/// ⛔ THE NAME OF A RUNTIME ENUM'S MEMBER FOR THE C# TEXT (kb/Work PB6863). The tree holds a runtime enum constant as the integer its type's metadata gives (the IL printer needs
/// nothing else, ECMA-335 II.22.9), and the C# spells it <c>CobolRounding.Truncation</c>. The name comes from the enum type itself, which is a type of the assembly the compiler is
/// built against: this is a lookup of a type the compile already loaded, not of a member by name, and a value the type does not define is refused (the C# would be a cast, which no
/// emitter wrote). A value of a <c>[Flags]</c> enum that is a union of its members (<c>LocaleCategorySet.Collate | LocaleCategorySet.Ctype</c>, kb/Work PB6874) is spelled as the
/// members the union is of, in value order; the IL printer needs only the integer.
/// </summary>
internal static class RuntimeEnumNames
{
    /// <summary>The member of the runtime enum <paramref name="type"/> whose value is <paramref name="value"/>, or for a <c>[Flags]</c> enum the members whose union it is.</summary>
    public static IReadOnlyList<string> Members(TypeRef type, object value)
    {
        var assembly = AppDomain.CurrentDomain.GetAssemblies().FirstOrDefault(a => a.GetName().Name == type.Assembly)
            ?? Assembly.Load(type.Assembly);   // not a compilation input: a runtime enum is a type of the runtime or base library the compiler references, which the compiled-program cache keys as the compiler's own closure
        var enumType = assembly.GetType((type.Namespace.Length == 0 ? "" : type.Namespace + ".") + type.Name, throwOnError: false)
            ?? throw new InvalidOperationException($"the runtime enum {type.Namespace}.{type.Name} is not in {type.Assembly}");
        if (!enumType.IsEnum) throw new InvalidOperationException($"{type.Namespace}.{type.Name} is not an enum");
        object boxed = Enum.ToObject(enumType, Convert.ToInt64(value, CultureInfo.InvariantCulture));
        if (Enum.GetName(enumType, boxed) is { } name) return [name];
        if (enumType.IsDefined(typeof(FlagsAttribute), false) && Enum.IsDefined(enumType, boxed) is false && boxed.ToString() is { } union && !char.IsDigit(union[0]) && union[0] != '-')
            return union.Split(", ");
        throw new InvalidOperationException($"{type.Name} defines no member of value {value}");
    }
}
