// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using WiseOwl.Cobol.Compiler.Oo;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Frontend.Preprocessor;

namespace WiseOwl.Cobol.Compiler.Binding.NameTables;

using Core = CobolParserCore;

/// <summary>
/// The set of object-class-names and interface-names one source element may reference (ISO §2023:8.4.6.4): its own REPOSITORY
/// declarations plus every containing source element's (§2023:12.3.4 GR1), plus the name of the containing class or interface
/// definition itself, §2023:12.3.8.3 SR5/SR8 say the self-naming specifier "is ignored", so the definition's own name is in
/// scope whether or not it is declared. Built from the parse tree by an ancestor walk, because §2023:12.3.3 SR1 to SR3 confine
/// a REPOSITORY paragraph to the outermost program, a function definition, a class definition and an interface definition:
/// the walk is the rule, with no state to thread. Keyed by <see cref="CobolName"/>; its questions answer a fact (whether a
/// word is declared, and the externalized name a specifier's AS phrase gave it), never a symbol: <see cref="ObjectClassNames"/>
/// resolves.
/// </summary>
internal sealed class RepositoryScope
{
    /// <summary>The scope of a reference outside every source element that can declare one. It admits nothing: §2023:8.4.6.4
    /// offers no third source for a visible name.</summary>
    internal static readonly RepositoryScope Empty = new([], [], [], null);

    // Declared name → the externalized name the specifier's `AS literal-n` gives, or null when it wrote none (the containing
    // definition's own name, too): null resolves by the declared word; and the specifier's REPOSITORY entry, null for the
    // containing definition's own name.
    private readonly Dictionary<CobolName, Target> _classes;
    private readonly Dictionary<CobolName, Target> _interfaces;
    // The parameter-names of a containing parameterized class or interface definition (its USING clause).
    private readonly Dictionary<CobolName, Core.OoParameterNameContext> _formals;

    /// <summary>What a declared class or interface word stands for in this scope: the externalized name its specifier's AS phrase
    /// gave it (null: the declared word) and the specifier's REPOSITORY entry (null: the containing definition's own name).</summary>
    private readonly record struct Target(string? Externalized, Core.RepositoryEntryContext? Entry);

    private RepositoryScope(Dictionary<CobolName, Target> classes, Dictionary<CobolName, Target> interfaces,
        Dictionary<CobolName, Core.OoParameterNameContext> formals, ParserRuleContext? definition)
    {
        Definition = definition;
        _classes = classes;
        _interfaces = interfaces;
        _formals = formals;
    }

    /// <summary>The class or interface definition this scope lies in, whose own name is in it; null outside one.</summary>
    internal ParserRuleContext? Definition { get; }

    internal bool DeclaresClass(string name) => _classes.ContainsKey(NameKeys.Key(name));
    internal bool DeclaresInterface(string name) => _interfaces.ContainsKey(NameKeys.Key(name));

    /// <summary>Whether <paramref name="name"/> is a parameter-name of the parameterized class or interface definition this
    /// scope lies in (§2023:11.3.2 / §2023:11.6.2 `USING parameter-name-1`). Only the written skeleton has one: an expansion's
    /// re-parsed text has its USING clause dropped and every formal replaced.</summary>
    internal bool IsFormal(string name) => _formals.ContainsKey(NameKeys.Key(name));

    /// <summary>The parameter-name of the definition this scope lies in that <paramref name="name"/> spells: its declaration, the
    /// symbol of its entry (<see cref="UserWordDeclarations.DeclareParameterNames"/>).</summary>
    internal Core.OoParameterNameContext? FormalDeclaration(string name) => _formals.GetValueOrDefault(NameKeys.Key(name));

    /// <summary>Whether <paramref name="name"/> is a class-name in this scope, and the externalized name its specifier's AS
    /// phrase gave it (null: resolve by the declared word).</summary>
    internal bool ClassTarget(string name, out string? externalized)
    {
        bool declared = _classes.TryGetValue(NameKeys.Key(name), out var target);
        externalized = target.Externalized;
        return declared;
    }

    /// <summary>The interface twin of <see cref="ClassTarget"/>.</summary>
    internal bool InterfaceTarget(string name, out string? externalized)
    {
        bool declared = _interfaces.TryGetValue(NameKeys.Key(name), out var target);
        externalized = target.Externalized;
        return declared;
    }

    /// <summary>The REPOSITORY entry of the class-specifier (<paramref name="interfaceSpecifier"/> false) or interface-specifier in
    /// force here that declares <paramref name="name"/>, or null (none, or the containing definition's own name): the declaration
    /// a reference answers through on the refusal ledger when the specifier was refused where it is written.</summary>
    internal Core.RepositoryEntryContext? SpecifierEntry(string name, bool interfaceSpecifier) =>
        (interfaceSpecifier ? _interfaces : _classes).GetValueOrDefault(NameKeys.Key(name)).Entry;

    /// <summary>Build the scope visible at <paramref name="site"/> by walking its parse-tree ancestors: every REPOSITORY
    /// paragraph on the way out contributes (the reference's own source element first, then each containing one,
    /// §2023:12.3.4 GR1), and a class / interface definition contributes its own name. <paramref name="variables"/> is the
    /// group's &gt;&gt;DEFINE timeline, for a FROM constant-name written as a specifier's AS operand. The AS literals are read
    /// in the spelling of <paramref name="dialectLevel"/>, the edition's.</summary>
    internal static RepositoryScope Build(RuleContext? site, DirectiveTimeline<CompilationVariableEvent> variables,
        int dialectLevel)
    {
        var classes = new Dictionary<CobolName, Target>();
        var interfaces = new Dictionary<CobolName, Target>();
        var formals = new Dictionary<CobolName, Core.OoParameterNameContext>();
        ParserRuleContext? definition = null;
        for (RuleContext? c = site; c is not null; c = c.Parent)
        {
            switch (c)
            {
                case Core.ClassDefinitionContext cd:
                    definition = cd;
                    // className()[0] is the class's own name; the rest are the INHERITS operands (§2023:11.3.2's
                    // `[ INHERITS FROM { object-class-name-2 } … ]`), which are references. §2023:12.3.8.3 SR5/SR8: a specifier
                    // naming the containing definition "is ignored", its own name resolves to it, whatever an inner entry wrote.
                    if (cd.classIdParagraph()?.className().FirstOrDefault() is { } cn) OwnName(cd.environmentDivision(), classes, cn);
                    foreach (var p in cd.classIdParagraph()?.ooParameterName() ?? []) formals.TryAdd(NameKeys.Key(p.GetText()), p);
                    break;
                case Core.InterfaceDefinitionContext idf:
                    definition = idf;
                    if (idf.interfaceName().FirstOrDefault() is { } inm) OwnName(idf.environmentDivision(), interfaces, inm);
                    foreach (var p in idf.ooParameterName()) formals.TryAdd(NameKeys.Key(p.GetText()), p);
                    break;
            }
            // The environment division of this context, when it directly carries one. Only a source-element context does; a
            // statement or clause context has no such child, so the test is a cheap miss.
            for (int i = 0; i < c.ChildCount; i++)
                if (c.GetChild(i) is Core.EnvironmentDivisionContext env)
                    Collect(env, classes, interfaces, variables, dialectLevel);
        }
        return classes.Count == 0 && interfaces.Count == 0 ? Empty : new RepositoryScope(classes, interfaces, formals, definition);

        // The definition's own name. An expansion's is the word its client's specifier gives it, which the parameterized definition's text
        // never wrote: only "each specification of the formal parameter" is replaced (§2023:12.3.8.4 GR5, GR8), so a specifier of that
        // text for the same word is no self-naming one and keeps its meaning.
        void OwnName(Core.EnvironmentDivisionContext? env, Dictionary<CobolName, Target> names, ParserRuleContext word)
        {
            if (word.Start is Frontend.Common.ExpansionToken && env is not null) Collect(env, classes, interfaces, variables, dialectLevel);
            var key = NameKeys.Key(word.GetText());
            if (word.Start is Frontend.Common.ExpansionToken) names.TryAdd(key, default); else names[key] = default;
        }
    }

    /// <summary>Whether <paramref name="element"/> itself puts a name in its scope: it is a class or interface definition, or it writes a REPOSITORY paragraph.</summary>
    internal static bool AddsNames(RuleContext element)
    {
        if (element is Core.ClassDefinitionContext or Core.InterfaceDefinitionContext) return true;
        for (int i = 0; i < element.ChildCount; i++)
            if (element.GetChild(i) is Core.EnvironmentDivisionContext env && RepositoryEntries(env).Any()) return true;
        return false;
    }

    private static void Collect(Core.EnvironmentDivisionContext env, Dictionary<CobolName, Target> classes,
        Dictionary<CobolName, Target> interfaces, DirectiveTimeline<CompilationVariableEvent> variables, int dialectLevel)
    {
        // The source element's own specifiers are collected before a containing element's (the ancestor walk runs outward), so
        // TryAdd keeps the innermost declaration: §2023:12.3.4 GR1 spreads a container's entries to contained units, and a
        // contained unit's own specifier for the same name is the one in force there.
        foreach (var re in SpecifierEntries(env))
        {
            string? ext = ExternalizedLiteralOf(re, variables, dialectLevel);
            // An expansion is the class of its externalized name (§2023:9.3.12), which is its word when no literal states another: never
            // the definition some CLASS-ID of the group gives the word to.
            if (ext is null && re.expandsPhrase() is not null) ext = ExpansionNames.DeclaredWord(re)?.GetText();
            if (re.className() is { } cn) classes.TryAdd(NameKeys.Key(cn.GetText()), new Target(ext, re));
            else if (re.interfaceName() is { } inm) interfaces.TryAdd(NameKeys.Key(inm.GetText()), new Target(ext, re));
        }
    }

    /// <summary>The externalized name the AS phrase of a REPOSITORY specifier gives, or null when it writes none. The literal is
    /// read by the pure <see cref="ExternalizedName.Peek"/>: <c>RepositorySpecifierBinder.BindSpecifierExternalizedName</c> reports on it, once, and a
    /// rejected literal (null) resolves by the declared word, its own fallback. A constant-name operand (§2023:13.10.3 SR2) is read off
    /// the parse tree, so the question can be asked before any DATA DIVISION is bound.</summary>
    internal static string? ExternalizedLiteralOf(Core.RepositoryEntryContext specifier, DirectiveTimeline<CompilationVariableEvent> variables,
        int dialectLevel) =>
        specifier.externalizedNamePhrase() is { } asPhrase
            ? ExternalizedName.Peek(asPhrase, k => PreBindConstants.Identify(k, variables), dialectLevel)
            : null;

    /// <summary>The class-specifiers and interface-specifiers (§2023:12.3.8.2) of the REPOSITORY paragraph directly in
    /// <paramref name="env"/>, with or without an EXPANDS phrase, whose object-class-name-1 / interface-name-2 is declared
    /// exactly as a plain specifier's is. The one walk this scope and <see cref="OoExpansion"/> (a parameterized
    /// definition's own formals, §2023:11.3.3 SR8 / §2023:11.6.3 SR4) share.</summary>
    internal static IEnumerable<Core.RepositoryEntryContext> SpecifierEntries(Core.EnvironmentDivisionContext? env)
        => RepositoryEntries(env).Where(r => r.CLASS() is not null || r.INTERFACE() is not null);

    /// <summary>Every specifier of the REPOSITORY paragraph directly in <paramref name="env"/>: the scope a parameterized
    /// definition's parameter-names are declared in (<c>UserWordDeclarations.DeclareParameterNames</c>), whose FUNCTION …
    /// INTRINSIC specifiers are not class- or interface-specifiers.</summary>
    internal static IEnumerable<Core.RepositoryEntryContext> RepositoryEntries(Core.EnvironmentDivisionContext? env)
        => env?.configurationSection()?.configurationParagraph()
               .Select(p => p.repositoryParagraph()).Where(r => r is not null)
               .SelectMany(r => r!.repositoryEntry()) ?? [];

    /// <summary>The class-specifier or interface-specifier of <paramref name="paragraph"/> that declares the written word
    /// <paramref name="word"/> (an expansion's actual, ISO §2023:12.3.8.4 GR5 / GR8), or null.</summary>
    internal static Core.RepositoryEntryContext? SpecifierDeclaring(IEnumerable<Core.RepositoryEntryContext> paragraph, string word)
    {
        var key = NameKeys.Key(word);
        return paragraph.FirstOrDefault(r => (r.className()?.GetText() ?? r.interfaceName()?.GetText()) is { } d && NameKeys.Key(d) == key);
    }
}
