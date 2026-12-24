// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Reflection;
using System.Security.Cryptography;
using System.Text;
using WiseOwl.Cobol.Runtime.Exceptions;

namespace WiseOwl.Cobol.Runtime.Repository;

/// <summary>
/// ⛔ A COPY OF AN IMPORTED CLASS RUNS ONLY THE DEFINITION IT WAS MADE FROM (docs/OO_DESIGN.md, "A copy of an imported class", review
/// amendment R2). A class of several superclasses carries a copy of an imported class made at compile time from the definition the
/// imported class's module carries (<see cref="CobolDefinitionAttribute"/>), so the copy's bodies are fixed in the subclass's module, while
/// an object of the imported class itself runs whatever module is deployed. When that module is replaced by one whose class's definition
/// differs, the copy would run the old definition beside the new: the copied class's methods are not available as the run unit holds them.
/// The copy's factory type therefore verifies, as its type is initialized, that the deployed class still carries the definition the copy
/// was made from (<see cref="Verify"/>); a class whose type initialization fails is one whose methods cannot be executed, EC-OO-METHOD
/// (ISO §2023:14.9.23.4 GR7b; <c>RunUnit.FactoryObject</c>).
/// </summary>
[GeneratedCodeCallable]
public static class CopiedDefinition
{
    /// <summary>The digest of a carried definition: its source and every part of its compile state and resolutions except
    /// <c>FlagExtensions</c>, which only adds warnings (the compiler's <c>CompileState.BindsAs</c>). The compiler computes it from the
    /// record it read; <see cref="Verify"/> from the attribute the deployed class carries.</summary>
    public static string Digest(string source, int edition, bool permissive, SignEncoding signEncoding, RepositoryNumericDisplay numericDisplay,
        string? cobolWordsMap, string? directiveFolds, string? compilationVariables, IReadOnlyList<string> resolutionWords,
        IReadOnlyList<bool> resolutionIsInterface, IReadOnlyList<string> resolutionIdentities)
    {
        var text = new StringBuilder();
        void Part(string? value) => text.Append(value is null ? -1 : value.Length).Append(':').Append(value).Append(';');
        Part(source);
        Part(edition.ToString(System.Globalization.CultureInfo.InvariantCulture));
        Part(permissive ? "1" : "0");
        Part(((int)signEncoding).ToString(System.Globalization.CultureInfo.InvariantCulture));
        Part(((int)numericDisplay).ToString(System.Globalization.CultureInfo.InvariantCulture));
        Part(cobolWordsMap);
        Part(directiveFolds);
        Part(compilationVariables);
        for (int i = 0; i < resolutionWords.Count; i++)
        {
            Part(resolutionWords[i]);
            Part(resolutionIsInterface[i] ? "1" : "0");
            Part(resolutionIdentities[i]);
        }
        return Convert.ToHexString(SHA256.HashData(Encoding.UTF8.GetBytes(text.ToString())));
    }

    /// <summary>Verify that <paramref name="copied"/>, the imported class's type as deployed, carries the definition whose
    /// <see cref="Digest"/> is <paramref name="digest"/>; else stop with no exception condition of its own, inside the type initializer
    /// that <c>RunUnit.FactoryObject</c> reports as the class's methods being unavailable.</summary>
    [GeneratedCodeCallable]
    public static void Verify(Type copied, string digest)
    {
        var carried = copied.GetCustomAttribute<CobolDefinitionAttribute>(inherit: false);
        if (carried is not null && Digest(carried.Source, carried.Edition, carried.Permissive, carried.SignEncoding, carried.NumericDisplay,
                carried.CobolWordsMap, carried.DirectiveFolds, carried.CompilationVariables, carried.ResolutionWord ?? [],
                carried.ResolutionIsInterface ?? [], carried.ResolutionIdentity ?? []) == digest)
            return;
        if (ModuleStandIns.IsStandIn(copied.Assembly))
            throw new CobolImplementorFatalException($"the module '{copied.Assembly.GetName().Name}', whose class a subclass carries a copy of, is not deployed");
        throw new CobolImplementorFatalException(
            $"the class '{copied.FullName}' in '{copied.Assembly.GetName().Name}' no longer carries the definition a subclass's copy of it was "
            + "made from: recompile the subclass's module against the module now deployed");
    }
}
