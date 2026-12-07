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
/// emitter wrote).
/// </summary>
internal static class RuntimeEnumNames
{
    /// <summary>The member of the runtime enum <paramref name="type"/> whose value is <paramref name="value"/>.</summary>
    public static string Member(TypeRef type, object value)
    {
        var assembly = AppDomain.CurrentDomain.GetAssemblies().FirstOrDefault(a => a.GetName().Name == type.Assembly)
            ?? Assembly.Load(type.Assembly);   // not a compilation input: a runtime enum is a type of the runtime or base library the compiler references, which the compiled-program cache keys as the compiler's own closure
        var enumType = assembly.GetType((type.Namespace.Length == 0 ? "" : type.Namespace + ".") + type.Name, throwOnError: false)
            ?? throw new InvalidOperationException($"the runtime enum {type.Namespace}.{type.Name} is not in {type.Assembly}");
        if (!enumType.IsEnum) throw new InvalidOperationException($"{type.Namespace}.{type.Name} is not an enum");
        object boxed = Enum.ToObject(enumType, Convert.ToInt64(value, CultureInfo.InvariantCulture));
        return Enum.GetName(enumType, boxed) ?? throw new InvalidOperationException($"{type.Name} defines no member of value {value}");
    }
}
