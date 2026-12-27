// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using System.Globalization;

namespace WiseOwl.Cobol.Compiler.Backend;

/// <summary>An attribute the compilation states of its assembly: the attribute's type, by full name, and its constructor's arguments, each a string.</summary>
/// <param name="AttributeType">The full name of the attribute's type.</param>
/// <param name="Arguments">The constructor's arguments.</param>
public sealed record AssemblyAttributeValue(string AttributeType, ImmutableArray<string> Arguments);

/// <summary>A file the assembly carries as a managed resource (<c>Assembly.GetManifestResourceStream</c>).</summary>
/// <param name="Name">The resource's name.</param>
/// <param name="Content">The file's bytes.</param>
public sealed record AssemblyResource(string Name, ImmutableArray<byte> Content);

/// <summary>
/// The spelling of <c>--assembly-attribute NAME=VALUE</c>: what an assembly can say of itself, its version first. A name is the one the .NET SDK's
/// project property has (<c>Company</c>, <c>FileVersion</c>), and stands for one attribute of the base library whose constructor takes the value.
/// <c>Metadata:KEY=VALUE</c> is an <c>AssemblyMetadataAttribute</c>, the one an assembly can have several of.
/// </summary>
public static class AssemblyAttributeOption
{
    /// <summary>The attribute that gives the assembly its version. The metadata has a place of its own for it, so no assembly carries the attribute.</summary>
    private const string VersionAttribute = "System.Reflection.AssemblyVersionAttribute";

    private const string MetadataAttribute = "System.Reflection.AssemblyMetadataAttribute";
    private const string MetadataPrefix = "Metadata:";

    private static readonly ImmutableArray<(string Name, string Type)> Table =
    [
        ("Version", VersionAttribute),
        ("FileVersion", "System.Reflection.AssemblyFileVersionAttribute"),
        ("InformationalVersion", "System.Reflection.AssemblyInformationalVersionAttribute"),
        ("Company", "System.Reflection.AssemblyCompanyAttribute"),
        ("Product", "System.Reflection.AssemblyProductAttribute"),
        ("Title", "System.Reflection.AssemblyTitleAttribute"),
        ("Description", "System.Reflection.AssemblyDescriptionAttribute"),
        ("Copyright", "System.Reflection.AssemblyCopyrightAttribute"),
        ("Trademark", "System.Reflection.AssemblyTrademarkAttribute"),
        ("Configuration", "System.Reflection.AssemblyConfigurationAttribute"),
        ("NeutralLanguage", "System.Resources.NeutralResourcesLanguageAttribute"),
        ("TargetFramework", "System.Runtime.Versioning.TargetFrameworkAttribute"),
        ("TargetPlatform", "System.Runtime.Versioning.TargetPlatformAttribute"),
        ("SupportedOSPlatform", "System.Runtime.Versioning.SupportedOSPlatformAttribute"),
    ];

    /// <summary>Every name, as the help and a refusal list them.</summary>
    public static string Spellings => string.Join(", ", Table.Select(t => t.Name)) + " and " + MetadataPrefix + "KEY";

    /// <summary>Why <paramref name="options"/>, each the text of one option, cannot be stated of one assembly; null when they can.</summary>
    public static string? Problem(IReadOnlyList<string> options)
    {
        var given = new HashSet<string>(StringComparer.Ordinal);
        foreach (string option in options)
        {
            if (Split(option) is not { } parts) return $"'{option}' is not NAME=VALUE";
            if (parts.Type is null) return $"no assembly attribute is named '{parts.Name}' (the names are {Spellings})";
            if (parts.Type == VersionAttribute && VersionOf(parts.Value) is null)
                return $"an assembly's version is one to four numbers from 0 to 65534 with points between them, not '{parts.Value}'";
            if (!given.Add(parts.Name)) return $"{parts.Name} is given twice";
        }
        return VersionResource.HoldsAll(Read(options)) ? null
            : "the values are too long together: Windows shows them in the file's version resource, which holds 65,535 bytes, two for each character";
    }

    /// <summary>The attributes <paramref name="options"/> state, in that order; <see cref="Problem"/> has found none.</summary>
    public static ImmutableArray<AssemblyAttributeValue> Read(IReadOnlyList<string> options) =>
        [.. options.Select(static option => Split(option) is { Type: { } type } parts
            ? new AssemblyAttributeValue(type, type == MetadataAttribute ? [parts.Name[MetadataPrefix.Length..], parts.Value]
                : type == VersionAttribute ? [VersionOf(parts.Value)!.ToString()] : [parts.Value])
            : throw new ArgumentException($"'{option}' states no assembly attribute", nameof(options)))];

    /// <summary>The version among <paramref name="attributes"/>, or 0.0.0.0, the version of an assembly that states none.</summary>
    public static Version VersionIn(IEnumerable<AssemblyAttributeValue> attributes) =>
        attributes.FirstOrDefault(a => a.AttributeType == VersionAttribute) is { } stated ? Version.Parse(stated.Arguments[0]) : new Version(0, 0, 0, 0);

    /// <summary>The name, its attribute's type (null when no attribute has the name) and the value; null for a text without <c>=</c>.</summary>
    private static (string Name, string? Type, string Value)? Split(string option)
    {
        int equals = option.IndexOf('=');
        if (equals <= 0) return null;
        string name = option[..equals], value = option[(equals + 1)..];
        if (name.StartsWith(MetadataPrefix, StringComparison.OrdinalIgnoreCase))   // not a COBOL word: an option's value
            return (MetadataPrefix + name[MetadataPrefix.Length..], name.Length > MetadataPrefix.Length ? MetadataAttribute : null, value);
        var (known, type) = Table.FirstOrDefault(t => string.Equals(t.Name, name, StringComparison.OrdinalIgnoreCase));   // not a COBOL word: an option's value
        return (known ?? name, type, value);
    }

    /// <summary>The version <paramref name="text"/> writes, a part that is not written being 0; null when it writes none. The metadata holds four
    /// 16-bit numbers (ECMA-335 II.22.2), of which C# lets a program use all but 65535.</summary>
    private static Version? VersionOf(string text)
    {
        string[] parts = text.Split('.');
        if (parts.Length > 4) return null;
        Span<int> numbers = stackalloc int[4];
        numbers.Clear();
        for (int i = 0; i < parts.Length; i++)
            if (!ushort.TryParse(parts[i], NumberStyles.None, CultureInfo.InvariantCulture, out ushort number) || number == ushort.MaxValue) return null;
            else numbers[i] = number;
        return new Version(numbers[0], numbers[1], numbers[2], numbers[3]);
    }
}

/// <summary>The spelling of <c>--resource [NAME=]FILE</c>.</summary>
public static class ResourceOption
{
    /// <summary>The resource's name, the file's own when none is written, and the file.</summary>
    public static (string Name, string File) Read(string option)
    {
        int equals = option.IndexOf('=');
        return equals < 0 ? (Path.GetFileName(option), option) : (option[..equals], option[(equals + 1)..]);
    }

    /// <summary>Why <paramref name="options"/> cannot be the resources of one assembly; null when they can.</summary>
    public static string? Problem(IReadOnlyList<string> options)
    {
        var names = new HashSet<string>(StringComparer.Ordinal);
        foreach (var (name, file) in options.Select(Read))
        {
            if (name.Length == 0 || file.Length == 0) return "a resource is [NAME=]FILE, with neither part empty";
            if (!names.Add(name)) return $"two resources are named '{name}'";
        }
        return null;
    }
}
