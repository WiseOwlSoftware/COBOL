// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Globalization;
using System.Security.Cryptography;
using System.Text;
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Compiler.Oo;

/// <summary>⛔ WHAT THE PARAMETERS AND THE RETURNING ITEM OF A METHOD ARE, AS A KEY (ISO §2023:9.3.6; DESIGN-external-repository §15.4): the digest of it is part of the method's C# name
/// (<see cref="NamingConvention.DescribedMethodName"/>), by which a module that was compiled against another description does not find the method.
/// <para>TWO METHODS THAT CONFORM TO EACH OTHER (§2023:9.3.8.2.3) HAVE ONE KEY, because an override and the method it overrides, and a method and the prototype it implements, are one C# member. So the key holds
/// what those rules compare: the number of the parameters and each one's passing mode and OPTIONAL phrase (rules 1 and 8), and the descriptions as <see cref="ActivationDescriptions.OfInterfaceConformance"/>
/// makes them for that comparison, with the clauses normalized (<c>PIC XX</c> is <c>PIC X(2)</c>), the currency string and the decimal point resolved, an alphanumeric group equal to the item <c>PIC X(n)</c> of its length
/// and names left out. A returning object reference of a class or an interface is keyed as one only: rule 5 c) lets it be of a subclass, and the return type of the C# member tells its class and its FACTORY and ONLY phrases. One described with ACTIVE-CLASS is keyed so with its FACTORY phrase, which rule 5 d) requires of both, because its C# type is that of a class-name. The clauses are the newest edition's at every
/// edition, which has all of them, so the edition a module is compiled for changes no name.</para></summary>
internal static class MethodSignatureKey
{
    /// <summary>The digest of the key, sixteen hexadecimal digits (64 bits) in lower case, or nothing for a method with neither a parameter nor a returning item, of which the C# signature says everything.
    /// <paramref name="externalized"/> is the name literal-1 of the METHOD-ID paragraph gives the method (§2023:11.7.4 GR1b), which its method-name does not tell and the digest then holds, or null.</summary>
    public static string Digest(OoMethodBinding method, ExternalizedMethodName? externalized = null) =>
        method is { Formals.Count: 0, Returning: null } && externalized is null ? ""
            : Convert.ToHexStringLower(SHA256.HashData(Encoding.UTF8.GetBytes(Of(method) + (externalized is { } name ? "|AS " + CobolNames.Fold(name.ToString()) : ""))).AsSpan(0, 8));

    /// <summary>The key.</summary>
    public static string Of(OoMethodBinding method)
    {
        var key = new StringBuilder();
        foreach (var formal in method.Formals)
            key.Append(formal.ByValue ? "|VALUE " : "|REFERENCE ").Append(formal.Optional ? "OPTIONAL " : "").Append(ItemKey(formal.Item, returning: false));
        if (method.Returning is { } returning) key.Append("|RETURNING ").Append(ItemKey(returning, returning: true));
        return key.ToString();
    }

    private static string ItemKey(DataItem item, bool returning)
    {
        if (ActivationDescriptions.OfInterfaceConformance(item) is not { } d) return "UNDESCRIBED";
        return d.Shape switch
        {
            ActivationShape.ObjectReference => returning && d.ObjectKind is not ObjectReferenceKind.ActiveClass ? "OBJECT" : PrototypeSignatures.ObjectKey(d),
            ActivationShape.StrongGroup => "TYPE " + d.StrongType,
            ActivationShape.VariableLengthGroup => "VARIABLE GROUP" + VariableItems(d.Atoms ?? []),
            _ => (d.AnyLength ? "ANY LENGTH " : "") + d.Category + " " + d.Clauses + (d.Aligned ? " ALIGNED" : "")
                 // an external-locale-name is a COBOL word, compared without regard to case (LocaleIdentification.SameExternalIdentification)
                 + (d.LocaleExternal is { } locale ? " LOCALE " + CobolNames.Fold(locale) : ""),
        };
    }

    /// <summary>The variable-length data items of a group, each by its kind and its relative byte position: "Variable-length groups conform if they are compatible groups, and all variable-length data items
    /// correspond to variable-length data items" (§2023:9.3.8.2.3), and compatible is a question of those positions and of the elements of the tables (§2023:8.5.1.12), not of what lies between or after.</summary>
    private static string VariableItems(IEnumerable<GroupAtom> atoms)
    {
        var key = new StringBuilder();
        long position = 0;
        Append(atoms);
        return key.ToString();

        void Append(IEnumerable<GroupAtom> run)
        {
            foreach (var atom in run)
            {
                if (atom.HoldsVariableElements)
                {
                    for (int i = 0; i < atom.Occurs; i++) Append(atom.Element!);
                    continue;
                }
                if (atom.IsComponent)
                    key.Append(CultureInfo.InvariantCulture, $" {atom.Kind}@{position}")
                        .Append(atom.IsTable ? string.Create(CultureInfo.InvariantCulture, $"[{atom.ElementBytes}{(atom.Element is { } element ? VariableItems(element) : "")}]") : "");
                position += atom.Bytes;
            }
        }
    }
}
