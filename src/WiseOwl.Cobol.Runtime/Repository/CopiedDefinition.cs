// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Reflection;
using System.Security.Cryptography;
using System.Text;
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Exceptions;
using WiseOwl.Cobol.Runtime.Values.Numeric;

namespace WiseOwl.Cobol.Runtime.Repository;

/// <summary>
/// A copy of an imported class runs only the definition it was made from.
/// A class of several superclasses carries a copy of an imported class made at compile time from the definition the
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
    /// <param name="source">The text of the class definition.</param>
    /// <param name="edition">The edition it is compiled at, as its year.</param>
    /// <param name="acceptance">What was accepted beyond the standard, as the repository records it.</param>
    /// <param name="compatibility">The compatibility mode (<c>--compat</c>) as the command line spells it, or null for none.</param>
    /// <param name="signEncoding">How a zoned item carries its sign.</param>
    /// <param name="numericDisplay">How DISPLAY writes a numeric item.</param>
    /// <param name="cobolWordsMap">The <c>&gt;&gt;COBOL-WORDS</c> operations, as the lines that state them, or null for
    /// none.</param>
    /// <param name="directiveFolds">The directives in effect at the definition, as the lines that state them, or null for
    /// none.</param>
    /// <param name="compilationVariables">The compilation variables defined, as the <c>&gt;&gt;DEFINE</c> lines that state
    /// them, or null for none.</param>
    /// <param name="resolutionWords">The names the definition refers to, in order.</param>
    /// <param name="resolutionIsInterface">Whether each of them is an interface; as many as
    /// <paramref name="resolutionWords"/>.</param>
    /// <param name="resolutionIdentities">What each of them resolved to; as many as
    /// <paramref name="resolutionWords"/>.</param>
    public static string Digest(string source, int edition, string? acceptance, string? compatibility, SignEncoding signEncoding, RepositoryNumericDisplay numericDisplay,
        string? cobolWordsMap, string? directiveFolds, string? compilationVariables, IReadOnlyList<string> resolutionWords,
        IReadOnlyList<bool> resolutionIsInterface, IReadOnlyList<string> resolutionIdentities)
    {
        var text = new StringBuilder();
        void Part(string? value) => text.Append(value is null ? -1 : value.Length).Append(':').Append(value).Append(';');
        Part(source);
        Part(edition.ToString(System.Globalization.CultureInfo.InvariantCulture));
        Part(acceptance);
        Part(compatibility);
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
    /// <param name="copied">The type of the imported class in the module that is deployed.</param>
    /// <param name="digest">The digest the subclass's module was compiled with.</param>
    [GeneratedCodeCallable]
    public static void Verify(Type copied, string digest)
    {
        var carried = copied.GetCustomAttribute<CobolDefinitionAttribute>(inherit: false);
        if (carried is not null && Digest(carried.Source, carried.Edition, carried.Acceptance, carried.Compatibility, carried.SignEncoding, carried.NumericDisplay,
                carried.CobolWordsMap, carried.DirectiveFolds, carried.CompilationVariables, carried.ResolutionWord ?? [],
                carried.ResolutionIsInterface ?? [], carried.ResolutionIdentity ?? []) == digest)
            return;
        if (ModuleStandIns.ProblemOf(copied.Assembly) is { } problem)
            throw new CobolImplementorFatalException($"a subclass carries a copy of the class '{copied.FullName}', and {problem}");
        throw new CobolImplementorFatalException(
            $"the class '{copied.FullName}' in '{copied.Assembly.GetName().Name}' no longer carries the definition a subclass's copy of it was "
            + "made from: recompile the subclass's module against the module now deployed");
    }
}
