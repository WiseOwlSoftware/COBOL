// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.DataDescription;
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;

using WiseOwl.Cobol.Compiler.Binding.Model;

using WiseOwl.Cobol.Compiler.Oo;

namespace WiseOwl.Cobol.Compiler.Binding;

using Core = CobolParserCore;

/// <summary>What an OO source element's data binder is bound as (<c>Oo/OoDriver.ElementBinder</c>): a CLASS unit's half — the
/// OBJECT paragraph, the FACTORY paragraph — or an INTERFACE definition. <see cref="OwnerClass"/> is what
/// <c>USAGE OBJECT REFERENCE [FACTORY OF] ACTIVE-CLASS</c> binds to — §2023:13.18.60.4 GR22e, the class of the object that
/// invoked the containing method — and is null for an interface, which has no containing class.</summary>
internal sealed record OoUnitRole(OoClassSymbol? OwnerClass);

/// <summary>
/// The OO half of the data binder (docs/rearchitecture/DESIGN-architecture-review.md §8.3 (1), step 10 of the
/// <see cref="DataBinder"/> extract; OO deep-dive D6): a class unit's METHOD data — each method's LINKAGE SECTION (→ typed C#
/// parameters via capturable locals) and LOCAL-STORAGE SECTION (→ C# locals, re-initialized each activation, §2023:8.6.4) — its PD-header
/// formals, the PROPERTY clauses' accessors, the <c>USAGE OBJECT REFERENCE</c> adjudication, and the per-method name scopes
/// (<see cref="OoMethodDataScope"/>). A method has NO WORKING-STORAGE at any edition: §2023:13.5.3 SR1 allows it "only in a factory
/// definition or an instance definition, but not in a method definition", so one is refused (COBOL1519; decision
/// R62) and its entries bind as LOCAL-STORAGE for recovery only. Items bind into the CLASS's one forest (so USAGE/SIGN inheritance,
/// object-reference resolution, profiles, and struct types all apply unchanged) but their NAMES join the method's own scope as they
/// are declared (<see cref="DataBinder.NameScopeOf"/>).
/// <para>One per <see cref="DataBinder"/> (<see cref="DataBinder.Oo"/>), holding the OO state of that binder's forest
/// and asking the binder for the entry binding it shares with every other element kind.</para>
/// </summary>
internal sealed class OoDataBinder(DataBinder data, OoUnitRole? role)
{
    private EditionContext Edition => data.Edition;
    private OptionsModel Options => data.State.Configuration.Options;
    private OoClassTable? OoClasses => data.OoClasses;
    private IReadOnlyList<DataItem> Roots => data.State.Forest.Roots;

    /// <summary>The unit's OO role, set ONCE by <c>Oo/OoDriver</c> when it makes the binder (null for a program or a
    /// function unit); the binder's <see cref="DataBinder.OoRole"/> is where it is read.</summary>
    private readonly OoUnitRole? _role = role;

    /// <summary>True when this binder binds a CLASS unit (per-binder-instance configuration, set ONCE at
    /// construction by <c>Oo/OoDriver</c> through <see cref="DataBinder.OoRole"/> — init-only, so a mid-bind mutation
    /// cannot compile): a root that is NOT method-scoped is then OBJECT data — §2023:14.9.23.3 SR 10 bans it from crossing an
    /// INVOKE BY REFERENCE (a bare object-data argument is assumed BY CONTENT instead, §2023:14.9.23.4 GR6a.2).</summary>
    public bool IsClassUnit => _role is not null;

    /// <summary>The class this binder's entries are written in — set once by <c>Oo/OoDriver</c>
    /// for the instance and factory halves alike, null for a program/function unit and for an interface. It is what
    /// <c>USAGE OBJECT REFERENCE ACTIVE-CLASS</c> resolves to: §2023:13.18.60.4 GR22e makes the referenced object
    /// "of the same class as the object that was used to invoke the method in which this data description entry
    /// is specified", and §2023:13.18.60.3 SR16 guarantees such a containing class exists wherever the phrase is
    /// legal.</summary>
    private OoClassSymbol? OwnerClass => _role?.OwnerClass;

    /// <summary>Every METHOD whose data this binder bound, in bind order — the roster whose procedure divisions
    /// the data-pointer pre-scan walks (a class unit's synthetic program carries no procedure division of its
    /// own).</summary>
    internal IReadOnlyList<OoMethodSymbol> BoundMethods => _boundMethods;
    private readonly List<OoMethodSymbol> _boundMethods = [];

    /// <summary>The PROCEDURE DIVISION of the method <paramref name="m"/> this binder bound (<see cref="BindMethodData"/>), or null for a
    /// method written with none: what the data-pointer pre-scan walks for a class unit and what the class body binds
    /// (<c>ProcedureDivisionBinder.BindMethodRoster</c>). Kept here, from the definition the binder was handed, because the method symbol carries
    /// no parse context; asking about a method this binder never bound is a compiler fault, never a body-less method.</summary>
    internal Core.ProcedureDivisionContext? BodyOf(OoMethodSymbol m) => _bodies.TryGetValue(m, out var body)
        ? body
        : throw new InvalidOperationException($"method '{m.DisplayName}': its data was not bound by this binder, so its body is not known here");
    private readonly Dictionary<OoMethodSymbol, Core.ProcedureDivisionContext?> _bodies = new(ReferenceEqualityComparer.Instance);

    /// <summary>Every method-scoped root of the class (union over all methods) — the SR 10 discriminator:
    /// an item whose 01/77 root is NOT in this set, in a class unit, is object data.</summary>
    public HashSet<DataItem> MethodScopedRoots { get; } = [];

    /// <summary>Method root (01/77) or method TYPE DECLARATION → its owning method symbol (M2-OO-1h), recorded when the
    /// method's entry opens it (<see cref="BindingMethod"/>). The name registrations read it
    /// (<see cref="DataBinder.NameScopeOf"/>), and the post-build passes (OdoResolve, ResolveRedefines, ExpandTypes), which run with
    /// <see cref="ProcedureBindState.ActiveMethodScope"/> null, resolve a method item's data-name-1 / REDEFINES target / type-name through
    /// its OWNING method's scope (§2023:11.7.4 GR5), keyed off the item's root, never the class globals.</summary>
    internal Dictionary<DataItem, OoMethodSymbol> RootOwner { get; } = new(ReferenceEqualityComparer.Instance);

    /// <summary>Set while a METHOD's declarations are bound or collected (<see cref="EnterMethodDeclarations"/>):
    /// INDEXED BY index-names register into the method's own scope, never the unit's (M2-OO-1h step 4). Null at
    /// program/object scope.</summary>
    internal OoMethodDataScope? BindingMethodScope { get; private set; }

    /// <summary>The §2023:8.3.2.2 census of the METHOD whose declarations are bound or collected (<see cref="EnterMethodDeclarations"/>),
    /// null at program/object scope: every user-defined word it declares lands in the method's own census,
    /// the one the group's source-element tier keeps for the method's symbol (<see cref="SourceElementScopes.CensusOf(OoMethodSymbol)"/>), which a
    /// reference made anywhere in the compilation records into too.</summary>
    internal UserWordCensus? BindingMethodWords { get; private set; }

    /// <summary>The METHOD whose data entries are being bound (<see cref="BindMethodData"/>; cleared with the declaration
    /// scope, <see cref="MethodDeclarationScope"/>), null otherwise: every record and type declaration its entries open is
    /// the method's (<see cref="RootOwner"/>) from the moment it is opened, so its names land in the
    /// method's scope as they are declared.</summary>
    internal OoMethodSymbol? BindingMethod { get; private set; }

    /// <summary>⛔ THE OPTIONS MODEL THE DATA ENTRIES NOW BINDING ARE GOVERNED BY (ISO §2023:11.9.4 GR1: the clauses of an OPTIONS
    /// paragraph "apply to the source element in which they are specified", and a method is a source element of its own, so
    /// its own paragraph overrides its class's for the method's whole source element, its LOCAL-STORAGE and LINKAGE entries
    /// included): the model of the method whose data division is being bound
    /// (<see cref="BindingMethod"/>, folded over the class's by <see cref="BindMethodData"/>), else the unit's own. THE one
    /// answer every OPTIONS fact an entry's description reads comes from (<see cref="DataEntryBinder.BindEntry"/>: the
    /// FLOAT-BINARY endianness a standard binary floating-point item without an endianness-phrase takes, §2023:11.9.8.3 SR2/SR3);
    /// the statement half of the same override is <see cref="ProcedureBindState.Options"/>, the emission half
    /// <c>EmitContext.Options</c>.</summary>
    internal OptionsModel EntryOptions => BindingMethod?.MethodOptions ?? Options;

    /// <summary>Declare into <paramref name="method"/> until the returned token is disposed: its data entries and METHOD-ID
    /// (<see cref="BindMethodData"/>) and its procedure-names (the class-body collection, <c>ProcedureDivisionBinder.BindMethodRoster</c>)
    /// join its name scope and its census. One method source element at a time, so no scope nests. A method's symbol is
    /// made by the class table, so a binder that declares one always has that table.</summary>
    internal MethodDeclarationScope EnterMethodDeclarations(OoMethodSymbol method)
    {
        var elements = data.Elements ?? throw new InvalidOperationException(
            $"method '{method.DisplayName}' declares its words outside every compilation group: a method's census is the group's");
        (BindingMethodScope, BindingMethodWords) = (method.DataScope, elements.CensusOf(method));
        return new MethodDeclarationScope(this);
    }

    /// <summary>The restore token of <see cref="EnterMethodDeclarations"/>.</summary>
    internal readonly struct MethodDeclarationScope(OoDataBinder binder) : IDisposable
    {
        public void Dispose() =>
            (binder.BindingMethodScope, binder.BindingMethodWords, binder.BindingMethod) = (null, null, null);
    }

    /// <summary>The METHOD a reference made now is made in: the method whose statements are being bound
    /// (<see cref="ProcedureBindState.ActiveMethodScope"/>), else the method whose data division is being bound (<see cref="BindingMethodScope"/>);
    /// null at program, object, factory and interface level. ⛔ THE ONE ANSWER every "which element am I in" lookup reads:
    /// a method's data division is part of the method's source element, so a reference its entries make
    /// (a constant's <c>LENGTH OF</c> operand, a TYPE clause's type-name) is answered from the method first (§2023:11.7.4 GR5)
    /// exactly as one its statements make — <see cref="DataBinder.ActiveScope"/> reads the method half too, so the
    /// method's own data-names are visible to its own data division.</summary>
    internal OoMethodDataScope? CurrentMethodScope => data.Procedure.ActiveMethodScope.Current ?? BindingMethodScope;

    /// <summary>Whether the method a reference is made in (<see cref="CurrentMethodScope"/>) declares <paramref name="word"/>
    /// as a data-name, a condition-name, an index-name, a CAPACITY register, a type-name or a constant-name of its own
    /// (<see cref="MethodTiers.Declares(OoMethodDataScope, string)"/>) — the NEAREST tier a reference made in that method can reach, so such a declaration hides every constant-name and
    /// symbolic-character of the spelling the class's binder holds (ISO §2023:8.4.6.2.1 GR3a) "If the name is declared in
    /// source element B, the item in source element B is the referenced item"; §2023:8.4.6.1 "even when it is a different
    /// type of user-defined word"). Asked by the two literal-alias lookups,
    /// <c>SymbolTable.Identify</c>'s constant arm and <c>SpecialNamesBinder.SymbolicOf</c>; always false outside a method.</summary>
    internal bool ActiveMethodDeclares(string word) => CurrentMethodScope is { } method && data.Symbols.MethodTiers.Declares(method, word);

    /// <summary>Reserve the names the C# class this binder's data is emitted into already holds, BEFORE the data
    /// division binds: its own type name <paramref name="classClrName"/> (the instance class beside the object data,
    /// the factory singleton class beside the factory data) and the C# member names of the methods emitted into it.
    /// A data root spelled like one of them takes a distinct field name (<c>PQ_2</c>) instead of a member named like
    /// its enclosing type (CS0542) or a second member <c>PQ</c> (CS0102). The COBOL is legal: the METHOD-ID's
    /// method-name belongs to the method's own source element (§2023:8.4.6.5, §2023:10.5) and the CLASS-ID's
    /// object-class-name to the class definition's, and §2023:8.3.2.2 bars one word as two types only
    /// within one source element. The data root is private, so its C# name is free to move; the type's and the
    /// methods' are their contract.</summary>
    internal void ReserveClassMemberNames(string classClrName, IEnumerable<OoMethodSymbol> methods) =>
        data.RootNames.Reserve([classClrName, .. methods.Select(static m => m.ClrName)]);

    /// <summary>True when <paramref name="item"/> is OBJECT data of a class unit (§2023:14.9.23.3 SR 10): its 01/77
    /// root is not method-scoped. Always false outside a class unit.</summary>
    public bool IsObjectData(DataItem item)
    {
        if (!IsClassUnit) return false;
        return !MethodScopedRoots.Contains(item.Root);
    }

    /// <summary>
    /// ⛔ THE ONE ADJUDICATION OF A <c>USAGE OBJECT REFERENCE</c> PHRASE (ISO §2023:13.18.60.2 general format) — the
    /// written syntax in, an <see cref="ObjectRefDescriptor"/> out. The format prints THREE stacked alternatives
    /// inside one bracket pair, over four independent axes:
    /// <code>
    /// OBJECT REFERENCE ⎡ interface-name-1                            ⎤
    ///                  ⎢ [ FACTORY OF ] ACTIVE-CLASS                 ⎥
    ///                  ⎣ [ FACTORY OF ] object-class-name-1 [ ONLY ] ⎦
    /// </code>
    /// <para>The grammar cannot tell interface-name-1 from object-class-name-1 (both are one <c>cobolWord</c>),
    /// so it parses the superset <c>[FACTORY OF] className [ONLY]</c> and THIS method makes the general-format
    /// rejection once the name resolves: the interface alternative carries neither FACTORY nor ONLY.</para>
    /// <para>Three verdicts live here and nowhere else — COBOL0813 (the name is neither a class nor an
    /// interface of the compilation group), COBOL1925 (FACTORY/ONLY on the interface-name alternative) and
    /// COBOL1924 (§2023:13.18.60.3 SR16, ACTIVE-CLASS outside a factory definition, an instance definition, or the
    /// linkage or local-storage section of a method definition).</para>
    /// </summary>
    internal ObjectRefDescriptor BindObjectRefDescriptor(
        Core.ObjectReferenceUsageContext? oru, string entryWhere, EntrySection section)
    {
        // No phrase at all — §2023:13.18.60.4 GR22b), the universal object reference. (Also the defensive answer for
        // an object-reference usage acquired without its own written clause: the description it inherits already
        // carries its own descriptor, so nothing reads this arm.)
        if (oru is null) return ObjectRefDescriptor.Universal;
        bool factory = oru.FACTORY() is not null;

        if (oru.ACTIVE_CLASS() is not null)
        {
            // §2023:13.18.60.3 SR16: "The ACTIVE-CLASS phrase may be specified only in a factory definition, an
            // instance definition, or the linkage or local-storage section of a method definition." Two arms:
            // outside a class body entirely (a program, a function or a program/function prototype is not a method
            // definition), and inside a METHOD's data but in a section SR16 excludes (a method's WORKING-STORAGE is
            // the reachable case — a method has no other sections, §2023:13.4.3 SR1 and friends being enforced by
            // OoDefinitionRules). A method PROTOTYPE of an interface definition IS a method definition (§2023:10.6.1
            // NOTE), so its linkage section is admitted — with NO containing class: the interface
            // binder has no OwnerClass, and the description is owner-less (ObjectRefDescriptor.ActiveClass).
            if (!IsClassUnit)
            {
                Edition.Error(DiagnosticCatalog.ObjectReferenceActiveClassPlacement, $"{entryWhere}: USAGE OBJECT "
                    + "REFERENCE ACTIVE-CLASS is written outside a class definition — the ACTIVE-CLASS phrase may "
                    + "be specified only in a factory definition, an instance definition, or the linkage or "
                    + "local-storage section of a method definition (ISO §2023:13.18.60.3 SR16)");
                // No class body → nothing to bind to. Fall back to the UNIVERSAL description so the erroring
                // compile still emits a well-typed field (CobolObject?) instead of a dangling type name.
                return ObjectRefDescriptor.Universal;
            }
            if (BindingMethodScope is not null
                ? section is not (EntrySection.LocalStorage or EntrySection.Linkage)
                : OwnerClass is null)   // object/factory data has a class; an interface has no data outside its prototypes
            {
                Edition.Error(DiagnosticCatalog.ObjectReferenceActiveClassPlacement, $"{entryWhere}: USAGE OBJECT "
                    + "REFERENCE ACTIVE-CLASS is written "
                    + (BindingMethodScope is not null ? "in a method definition's WORKING-STORAGE SECTION" : "outside a class definition")
                    + " — the phrase may be specified only in a factory definition, an instance definition, or the "
                    + "linkage or local-storage section of a method definition (ISO §2023:13.18.60.3 SR16)");
                return ObjectRefDescriptor.Universal;
            }
            return OwnerClass?.ActiveClass(factory) ?? ObjectRefDescriptor.ActiveClass(containing: null, factory);
        }

        if (oru.className() is not { } written) return ObjectRefDescriptor.Universal;
        return DescribeNamedReference(oru, written, factory, only: oru.ONLY() is not null,
            $"{entryWhere}: USAGE OBJECT REFERENCE",
            Edition.Edition.CiteRuleFrom2002("§2002:13.16.58.1; §2002:13.16.58.3 GR14", "§2023:13.18.60.2; §2023:13.18.60.4 GR22",
                y2014: "§2014:13.18.60.1; §2014:13.18.60.3 GR21"),
            DiagnosticCatalog.ObjectReferenceInterfacePhrase,
            Edition.Edition.CiteRuleFrom2002("§2002:13.16.58.1; §2002:13.16.58.3 GR14c", "§2023:13.18.60.2; §2023:13.18.60.4 GR22c",
                y2014: "§2014:13.18.60.1; §2014:13.18.60.3 GR21c"));
    }

    /// <summary>⛔ THE ONE READING OF A WRITTEN <c>[FACTORY OF] class-or-interface-name [ONLY]</c> DESCRIPTION — the
    /// <c>USAGE OBJECT REFERENCE</c> clause (§2023:13.18.60.2) and the object-view's AS phrase (§2023:8.4.3.5.2)
    /// print the same three axes over one word that may name a class or an interface, so both ask this: the name
    /// resolves through the one funnel in the REFERRING source element's scope (§2023:8.4.6.4), and FACTORY OF / ONLY on an
    /// interface is refused by the asking format's own rule (<paramref name="interfacePhrase"/>). An unresolved name
    /// keeps the word written (the funnel has reported why), so every later diagnostic still says what the program
    /// wrote.</summary>
    internal ObjectRefDescriptor DescribeNamedReference(Antlr4.Runtime.ParserRuleContext site, Antlr4.Runtime.ParserRuleContext written,
        bool factory, bool only, string where, string resolveRule,
        DiagnosticDescriptor interfacePhrase, string interfaceRule)
    {
        string name = written.GetText();
        string nameWritten = WrittenSource.Of(written);
        // A TYPED reference (spine part 2 — LIVE): the declared name must resolve — its emitted C# field type
        // IS the named class's or interface's emitted type (PicInfo.Carrier), so an unresolved name would
        // surface as a Roslyn CS0246 on user source (a loud-failure violation). §2023:13.18.60.2: the operand is
        // an interface-name or an object-class-name, so the funnel is asked for `Either`.
        // ⛔ The set is the REFERRING SOURCE ELEMENT's (§2023:8.4.6.4), NOT the compilation group's: this site
        // called `OoClasses.Find`/`FindInterface` directly and so accepted a class the source element may not
        // reference (the same widened set as the USE Format-4 arm; §2023:13.18.60 states no
        // REPOSITORY rule of its own, so §2023:8.4.6.4 IS the rule). Resolving the name HERE, through the one
        // funnel, is what makes that scope travel with the descriptor: `oru` is the reference site the
        // ancestor walk starts from.
        var resolved = OoClasses is { } classes
            ? OoNameResolution.Resolve(classes.Names, Edition, site, written,
                OoNameWant.Either, where, DiagnosticCatalog.ObjectClassNameNotResolvable.Code, resolveRule)
            : default;
        // A PARAMETER-NAME of the parameterized definition being bound as itself: it stands where
        // an object-class-name or an interface-name is permitted (§2023:11.3.4 GR6), so the description takes the alternative
        // its own REPOSITORY specifier declares — an interface formal is the bare-name alternative — marked FORMAL: what it
        // names is each expansion's actual (§2023:9.3.8.2.4, §2023:12.3.8.4 GR5), so a question that turns on which class it is
        // waits for the expansion, and every other one is asked here (ObjectRefDescriptor.Formal). Nothing emits from it.
        bool isInterface = resolved.Interface is not null
            || resolved.IsFormal && !(OoClasses?.Names.Lookup(site, written, OoNameWant.Class) ?? default).IsFormal;
        if (isInterface && (factory || only))
            // The general format's interface-name-1 alternative is the BARE name: FACTORY OF and ONLY belong to
            // the object-class-name-1 alternative alone, and GR22 c) states the interface reading with no
            // subordinate rules at all ("the object referenced by this data item shall implement interface-1").
            Edition.Error(interfacePhrase, $"{where} names the interface '{nameWritten}' with "
                + (factory && only ? "the FACTORY OF and ONLY phrases" : factory ? "the FACTORY OF phrase" : "the ONLY phrase")
                + $" — those phrases belong to the {Edition.Edition.ObjectClassName}-1 alternative of the general format; the "
                + $"interface-name-1 alternative carries neither ({interfaceRule})");
        if (resolved.IsFormal) return ObjectRefDescriptor.FormalParameter(name, isInterface, factory, only) with { DisplayName = nameWritten };
        if (!resolved.Ok)
            // The funnel has already reported WHICH of the two failures this is (defined in the group but out
            // of scope vs. defined nowhere). Keep the name so every later diagnostic about this item still
            // says what the programmer wrote.
            return ObjectRefDescriptor.ObjectClass(name, factory, only) with { DisplayName = nameWritten, NameRefused = true };
        if (isInterface)
            return ObjectRefDescriptor.Interface(resolved.Interface!.Name).Resolved(resolved.Interface.ExternalizedName,
                resolved.Interface.DescribedClrName)
                with { DisplayName = resolved.Interface.DisplayName };
        // ⛔ The descriptor carries the RESOLVED definition's name, not the word written: a REPOSITORY specifier's
        // `AS literal-1` makes the local word (BOXY) name the class whose externalized name is the literal
        // (§2023:12.3.8.4 GR2), and every downstream reader of the descriptor looks the class up by
        // this name in the group's table. It also carries the class's IDENTITY — its externalized name — and, for a
        // class imported from another assembly, its full CLR name (DESIGN-external-repository §6.4, §10.1).
        return resolved.Class!.Described(factory, only);
    }

    /// <summary>
    /// Bind one METHOD's data sections into the class forest and its own name scope, and resolve the method's
    /// PROCEDURE DIVISION USING/RETURNING formals (positional, §2023:14.9.23.4 GR3). Runs between
    /// <see cref="DataBinder.BindDeclarations"/> and <see cref="DataBinder.BindResolve"/> so the post-build passes cover method items.
    /// REDEFINES, OCCURS INDEXED BY, OCCURS DEPENDING and level-66 entries in method data are carried (M2-OO-1h).
    /// The sections a method may not carry and every GLOBAL clause written in it are refused by
    /// <see cref="OoDefinitionRules.Screen"/>; an EXTERNAL clause by the clause-placement screen (§2023:13.18.22.3 SR1
    /// admits it only in file description entries, level 1 working-storage entries and level 1 type declarations).
    /// </summary>
    internal void BindMethodData(OoMethodSymbol m, Core.MethodDefinitionContext definition)
    {
        string where = $"method '{m.DisplayName}'";
        m.Binding ??= new OoMethodBinding();   // the after-data-bind half attaches HERE (P9 R7 — phase-explicit)
        _boundMethods.Add(m);
        _bodies[m] = definition.procedureDivision();
        // A method's environment division may not carry the configuration section (§2023:12.3.3 SR2) or the
        // input-output section (§2023:12.4.3 SR1) — a bare header is legal (§2023:10.6.1, §2023:12.2.1). One placement table
        // for every OO definition kind. A method references the class's files via §2023:11.7.4 GR5.
        OoEnvironmentRules.Screen(OoDefinition.Method, where, definition.environmentDivision(), Edition);

        var dd = definition.dataDivision();
        BindingMethod = m;
        using (EnterMethodDeclarations(m))
        {
            // The METHOD-ID's word belongs to the METHOD's source element (§2023:8.4.6.5: "The method-name of a method is
            // declared in the METHOD-ID paragraph"), not its class's, so a METHOD-ID spelled like its CLASS-ID is legal
            // (§2023:8.4.6.1): a method-name, or for a GET/SET PROPERTY method the property-name it names.
            // The accessors a PROPERTY clause synthesizes carry no METHOD-ID and never come here.
            using (Edition.At(definition))
                data.Words.DeclareUserWord(m.PropertyName ?? m.Name,
                    m.PropertyName is null ? UserWordKind.MethodName : UserWordKind.PropertyName);
            var tier = data.Symbols.MethodTiers.Of(m.DataScope);
            if (m.PropertyName is null) tier.ElementName = (NameKeys.Key(m.Name), definition.Start.Line);
            tier.ProcedureHeaders.Read(definition.procedureDivision());
            // The method's constant entries are declared before its OPTIONS paragraph and its sections bind, so one may be
            // referenced before the entry that defines it; BindRemainingConstants below binds what
            // nothing needed.
            if (dd is not null) data.Constants.DeclareDataEntries(dd);
            // §2023:10.6.1's method skeleton prints [options-paragraph]: fold it over the class
            // channel's model per §2023:11.9.4 GR1; the roster swaps it in around this method's body bind. Bound inside the
            // method's scope, after its constant entries are declared: the INITIALIZE clause's literal-1 may be one of
            // its constant-names, or one of its object's (§2023:13.10.3 SR2, §2023:8.4.6.2.2).
            if (definition.optionsParagraph() is { } mo)
                m.MethodOptions = OptionsBinder.BindParagraph(mo, Edition, Options, data.Symbols);
            if (dd is not null)
            {
                // The sections a method definition may not carry — FILE, WORKING-STORAGE, REPORT, SCREEN (§2023:13.4.3,
                // §2023:13.5.3, §2023:13.8.3, §2023:13.9.3 SR1) — are judged once, at EVERY edition, by the one DATA-division placement
                // table (decision R62). A method's own data division is LOCAL-STORAGE (§2023:13.6.3) and
                // LINKAGE (§2023:13.7.3), both bound below. The same screen refuses every GLOBAL clause written in the method
                // (§2023:13.18.27.3 SR4, COBOL1520 — a method prototype of an interface included).
                OoDefinitionRules.Screen(OoDefinition.Method, where, dd, Edition);
                // The SCREEN SECTION of a method is refused above (§2023:13.9.3 SR1). A statement that names one of its entries is
                // that report's consequence.
                if (dd.screenSection() is { } screens) data.DeclareRefusedScreenSection(screens);
                if (dd.workingStorageSection() is { } ws)
                {
                    // §2023:13.5.3 SR1 refused this section above (OoDefinitionRules, at EVERY edition — 2002, 2014 and 2023
                    // alike, decision R62; never an edition gate, never relaxed by --permissive). The
                    // entries are still bound — in their own (working-storage) section, so every section rule keeps
                    // answering — into the method's local roots: recovery only (the compile has failed), so the method
                    // body's references to these names do not draw a cascade of "not defined" errors that would bury the
                    // real one. There is no static-field mapping of method data any more.
                    m.Binding!.LocalRoots.AddRange(data.DataEntries.BindEntries(ws.dataDescriptionEntry(), data.RootNames));
                }
                if (dd.localStorageSection() is { } ls)
                    m.Binding!.LocalRoots.AddRange(data.DataEntries.BindEntries(ls.dataDescriptionEntry(), data.RootNames, EntrySection.LocalStorage));
                if (dd.linkageSection() is { } lk)
                    m.Binding!.LinkageRoots.AddRange(data.DataEntries.BindEntries(lk.dataDescriptionEntry(), data.RootNames, EntrySection.Linkage));
                data.Constants.BindRemainingConstants();
            }
        }

        // Each root is the method's since it was opened (RootOwner, AttachToHierarchy), and its names
        // joined the method's scope as they were declared.
        foreach (var root in m.Binding!.LocalRoots.Concat(m.Binding!.LinkageRoots))
            MethodScopedRoots.Add(root);
        // M2-OO-1h step 4: a method table's index cell is a per-activation method local (emitted in OoEmitMethod).
        // LINKAGE + LOCAL-STORAGE roots are LOCALS of the emitted method (their struct types and numeric profiles still
        // emit at class level) — never instance fields — so each root's storage is named by its local's identity, never by
        // a CLR name (ISO §2023:8.6.4): every access path to it starts at that local (PlaceBuilder.AddRoot).
        foreach (var root in m.Binding!.LocalRoots.Concat(m.Binding!.LinkageRoots))
        {
            root.ActivationLocal = new MethodDataLocal(root);
            data.Linkage.SuppressRootField(root.ClrName);
        }

        // The PD header (§2023:14.2.2, §2023:14.2.3 GR4): the ONE header binding every arm calls (ProcedureHeaderBinder). A BY VALUE formal is recorded (OoFormal.ByValue): the activator hands it a detached value and the method
        // never copies it back. The OPTIONAL phrase CARRIES: the method ABI pairs every formal
        // with its omitted-presence parameter (OoFormal.OmittedFlag). The formals whose ADDRESS OF the body takes are AREA
        // formals.
        var pd = definition.procedureDivision();
        var header = pd is null ? ProcedureHeader.None
            : ProcedureHeaderBinder.Bind(data, pd, m.Binding!.LinkageRoots,
                () => LinkageNames.AddressedBy(data.ClaimScans.AddressTargets(pd)), new ProcedureHeaderScreen(Edition, where), method: true);
        foreach (var f in header.Formals)
        {
            // ⛔ A RESIDENT formal's every reference reads and writes its argument's storage through the method-local
            // carrier (ISO §2023:14.2.3 GR8): every place built over it starts at the carrier's local root
            // (PlaceBuilder.AddRoot), and no local of its own is declared — the method's linkage
            // roots were all suppressed above.
            var formal = new OoFormal(f.Item, f.Position, m.Binding!.FormalName(f.Item, f.Position), f.Optional, f.ByValue,
                f.CarrierResident);
            if (f.CarrierResident) f.Item.ResidentCarrier = new FormalCarrier.Local(formal.Carrier);
            m.Binding!.Formals.Add(formal);
        }
        m.Binding!.Returning = header.Returning;
        int usingCount = pd?.usingClause()?.usingParameter().Length ?? 0;
        m.Binding!.HeaderItemRefused = header.Formals.Count != usingCount || m.HasReturning && header.Returning is null;
        ScreenPropertyMethodHeader(m, definition, usingCount,
            m.Owner is { } owner ? $"class '{owner.DisplayName}'{(m.IsFactory ? " (FACTORY)" : "")}: " : "");
        // §2023:13.7.3 SR4: which of the method's linkage records its procedure division may reference — the ONE decision
        // the program/function arm takes at the same point (SR5 bars a FUNCTION's formals, so a method has none).
        data.Linkage.SealLinkageRules(m.Binding!.LinkageRoots, m.Binding!.Formals.Select(f => f.Item).ToList(),
            m.Binding!.Returning, function: false, header.OperandRefused);
        // The method's PD-header RAISING phrase (§2023:14.2.1): the ONE partition every header arm calls
        // (RaisingPhrase; D-EO8), so the method arm and the program arm cannot disagree.
        m.Raising.AddRange(RaisingPhrase.Partition(pd?.raisingClause(), OoClasses, Edition,
            $"{where}: METHOD-ID RAISING"));
        // A GROUP formal/RETURNING item crosses the boundary as its character image (§2023:14.2.3 GR8) and so must be
        // whole-group-referenced (its numeric-DISPLAY leaves image-stored, untouched caller bytes round-tripping) —
        // registered post-bind by UsageCollectionPass (PHASE-05 Step 5), which receives these formals from the emitter.

        // The ANY LENGTH placement sweep, METHOD path (ISO §2023:13.18.2.3 SR2/SR3): the ONE sweep, over the method's own
        // local and linkage roots. An explicit METHOD-ID GET|SET PROPERTY (Accessor != '\0') is a property method; a
        // PROPERTY-clause-synthesized accessor clones object data, where the clause is already rejected.
        SweepAnyLength(m, m.Binding!.LocalRoots.Concat(m.Binding!.LinkageRoots));
    }

    /// <summary>The ANY LENGTH placement sweep (<see cref="ProcedureHeaderBinder.SweepAnyLength"/>) of entries of the method
    /// <paramref name="m"/>.</summary>
    internal void SweepAnyLength(OoMethodSymbol m, IEnumerable<DataItem> candidates) =>
        ProcedureHeaderBinder.SweepAnyLength(Edition, candidates, m.Binding!.LinkageRoots,
            m.Accessor != '\0' ? ProcedureHeaderOwner.PropertyMethod : ProcedureHeaderOwner.Method,
            m.Binding!.Formals.Where(static f => !f.ByValue).Select(static f => f.Item), m.Binding!.Returning,
            prefix: $"method '{m.DisplayName}': ");

    /// <summary>The GET accessor's header rule at the edition in force.</summary>
    private string GetAccessorRule => Edition.Edition.CiteRuleFrom2002("§2002:11.6.2 SR6", "§2023:11.7.3 SR6", y2014: "§2014:11.7.2 SR6");

    /// <summary>The SET accessor's header rule at the edition in force.</summary>
    private string SetAccessorRule => Edition.Edition.CiteRuleFrom2002("§2002:11.6.2 SR7", "§2023:11.7.3 SR7", y2014: "§2014:11.7.2 SR7");

    /// <summary>ISO §2023:11.7.3 SR6 / SR7 — the header a GET or SET PROPERTY method shall have, asked of the BOUND header:
    /// every METHOD-ID with the GET or SET phrase passes here — a class's instance and factory
    /// methods and an interface's prototypes alike — and nowhere else. SR6: "If the GET phrase is specified, then the
    /// method shall have no USING phrase parameters specified in the procedure division header and shall have a single
    /// RETURNING phrase. The returning item shall not be an object reference described with the ACTIVE-CLASS phrase."
    /// SR7: "If the SET phrase is specified, then the method shall have a single USING parameter specified in the
    /// procedure division header and no RETURNING phrase. The USING parameter shall not be an object reference
    /// described with the ACTIVE-CLASS phrase." <paramref name="usingCount"/> counts the parameters WRITTEN (a formal
    /// the header screen refused still counts), so the emitter's "the setter's one formal" is an invariant.</summary>
    private void ScreenPropertyMethodHeader(OoMethodSymbol m, Core.MethodDefinitionContext definition, int usingCount, string owner)
    {
        if (m.Accessor == '\0') return;
        var b = m.Binding!;
        bool get = m.Accessor == 'G';
        // The ACTIVE-CLASS bans of SR6/SR7 are 2014 additions (2014 Annex E.2): §2002:11.6.2 SR6 asks only the USING/RETURNING
        // shape and §2002:13.16.58.2 SR15 admits ACTIVE-CLASS in an instance definition and a method's linkage.
        bool activeClassBanned = !Edition.Edition.PropertyMayBeActiveClass;
        string? fault = get
            ? usingCount > 0 || !m.HasReturning
                ? "a get property method shall have no USING phrase parameters specified in the procedure division "
                  + $"header and shall have a single RETURNING phrase ({GetAccessorRule})"
              : activeClassBanned && IsActiveClassReference(b.Returning)
                ? "the returning item of a get property method shall not be an object reference described with the "
                  + $"ACTIVE-CLASS phrase ({GetAccessorRule})"
              : null
            : usingCount != 1 || m.HasReturning
                ? "a set property method shall have a single USING parameter specified in the procedure division header "
                  + $"and no RETURNING phrase — this one has {usingCount} USING parameter(s)"
                  + (m.HasReturning ? " and a RETURNING phrase" : "") + $" ({SetAccessorRule})"
              : activeClassBanned && b.Formals.Count == 1 && IsActiveClassReference(b.Formals[0].Item)
                ? "the USING parameter of a set property method shall not be an object reference described with the "
                  + $"ACTIVE-CLASS phrase ({SetAccessorRule})"
              : null;
        if (fault is not null)
        {
            using var _ = Edition.At(definition);
            Edition.Error(DiagnosticCatalog.PropertyMethodRule,
                $"{owner}METHOD-ID {(get ? "GET" : "SET")} PROPERTY {m.PropertyName}: {fault}");
            // A client's reference to the property invokes this accessor (§2023:8.4.3.9.4 GR1/GR2) and reads its
            // RETURNING item or its one USING parameter as the property's description; with the header refused there
            // is none to read, so the reference is refused as a consequence of THIS report (ObjectPropertyResolver).
            Edition.NoteEntryRefusalReported(m);
        }
        // The same of a header whose clauses are the ones the rule asks for and whose RETURNING item or one parameter the header
        // binding refused (a name no linkage entry declares, a type declaration): that report, at the header, is the one.
        else if (b.HeaderItemRefused) Edition.NoteEntryRefusalReported(m);

        static bool IsActiveClassReference(DataItem? item) => item?.Pic?.ObjectRef is { Kind: ObjectRefKind.ActiveClass };
    }

    /// <summary>§2023:13.18.42.3 SR1, "The PROPERTY clause may be specified only in the working-storage section of a factory
    /// definition or an instance definition", refused at an entry that writes the clause (<c>DataEntryBinder.BindEntry</c>) or whose TYPE or
    /// SAME AS clause, <paramref name="copiedBy"/>'s, brings it in (<see cref="BindPropertyClauses"/>).</summary>
    internal void RefusePropertyPlacement(string entryWhere, string place, DataItem? copiedBy = null) =>
        Edition.Error(DiagnosticCatalog.PropertyClauseRule, $"{entryWhere}: the PROPERTY clause "
            + (copiedBy is null ? "is written in " : $"that the TYPE or SAME AS clause of '{copiedBy.DisplayName}' brings in stands in ") + place
            + "; the PROPERTY clause may be specified only in the working-storage section of a factory "
            + "definition or an instance definition ("
            + Edition.Edition.CiteRuleFrom2002("§2002:13.16.40.2 SR1", "§2023:13.18.42.3 SR1", y2014: "§2014:13.18.42.2 SR1") + ")");

    /// <summary>SYNTHESIZE the accessor method symbols (D-P1 — the PINNED §2023:11.7.4 GR1a implementor naming
    /// <c>__GET_&lt;P&gt;</c>/<c>__SET_&lt;P&gt;</c>) for every OBJECT/FACTORY working-storage item that carries a
    /// PROPERTY clause (§2023:13.18.42): GET returns the SUBJECT item's description; SET takes one formal of it. The
    /// emitter renders DIRECT field bodies — observably identical to the spec's implicit MOVE methods (§2023:13.18.42.4
    /// GR1/GR2) because the descriptions are identical by construction. WITH NO GET/SET suppresses the accessor; an
    /// explicit GET/SET PROPERTY method of the subject's name (already on the roster) is §2023:11.7.3 SR5, asked here as its
    /// own rule (COBOL2790), and the clause then defines nothing.
    /// <para>⛔ THE SUBJECT IS THE ITEM THAT CARRIES THE CLAUSE (<see cref="DataItem.Property"/>).
    /// Walking the PARSE entries and finding each subject by FIRST NAME MATCH over the whole forest would be wrong: with
    /// two same-named items the accessor would bind whichever came first in tree order — a wrong answer, and the one
    /// SR3 exists to prevent. The §2023:13.18.42.3 screens asked here are the ones that need the finished object name
    /// space and ancestry: SR2 (subject to an OCCURS clause, by ancestry too), SR3's qualification half, SR5
    /// (CONSTANT RECORD requires WITH NO SET) and SR6 (no ACTIVE-CLASS object reference). SR1 is <c>BindEntry</c>'s of a written
    /// clause, and is asked here of one a TYPE or SAME AS clause brings into a method's data;
    /// SR3's elementary half and §2023:13.16.3 SR21 are the clause-placement table's; SR4 (a superclass's property-name)
    /// is <c>OverrideResolver.ResolveOverrides</c>', asked once every class's accessors exist.</para>
    /// <para>⛔ IT RUNS AFTER <c>BindResolve</c>, OVER THE COMPOSED DATA. The effect of a TYPE or SAME AS clause is "as though the data
    /// description identified by type-name-1 [data-name-1] had been coded in place" of it (§2023:13.18.57.4 GR1, §2023:13.18.49.4 GR1),
    /// neither rule excludes the PROPERTY clause, and a group type makes its subject a group (§2023:13.18.57.4 GR2 a). So which entries
    /// carry the clause, which of them are elementary, their usage and the names of the object data are facts of the composed forest:
    /// a clause a copy brings in defines its property and answers to every rule here as a written one does. A group's clause was
    /// refused by the placement table's ElementaryOnly row (<c>CheckPictureRequiredPass</c>), which clears it.</para>
    /// <para>The accessors this pass adds are what <c>OverrideResolver.ResolveOverrides</c> resolves OVERRIDE / FINAL over
    /// (§2023:13.18.42.4 GR3 — a FINAL clause's accessors are FINAL), so it runs before that pass for every class.</para></summary>
    internal void BindPropertyClauses(OoClassSymbol cls, bool factory)
    {
        string where = $"class '{cls.DisplayName}'{(factory ? " (FACTORY)" : "")}";
        // The object (or factory) data — this binder's roots that are not a METHOD's (IsObjectData), in
        // working storage (SR1 has refused every other placement at BindEntry, where the clause stays recorded).
        var objectItems = Roots.Where(r => !MethodScopedRoots.Contains(r)).SelectMany(RecordTree.SelfAndDescendantsOf).ToList();
        // SR1 of a clause a TYPE or SAME AS clause brings into a method's data: the clause stands in object or factory working
        // storage where it is written, and in the method where the copy puts it.
        foreach (var item in Roots.Where(MethodScopedRoots.Contains).SelectMany(RecordTree.SelfAndDescendantsOf))
            if (item.Property is { PlacementRefused: false })
                using (Edition.At(item.ReferenceSite))
                    RefusePropertyPlacement($"data item '{item.DisplayName}'", "a method definition", copiedBy: item.ReferenceSite);
        foreach (var subject in objectItems)
        {
            if (subject.Property is not { } pc || subject.Section is not EntrySection.WorkingStorage) continue;
            using var _ = Edition.At(subject);
            // A copy stands on the line of the entry that wrote the clause; the entry whose TYPE or SAME AS clause made it is named.
            string copied = subject.ReferenceSite is var site && ReferenceEquals(site, subject)
                ? "" : $" (which the TYPE or SAME AS clause of '{site.DisplayName}' describes)";
            if (subject.CobolName is not { } subjName)
            {
                Edition.Error(DiagnosticCatalog.PropertyClauseUnnamedSubject, $"{where}: a PROPERTY clause requires a named data item "
                    + $"({Edition.Edition.CiteRuleFrom2002("§2002:13.16.40.2 SR3", "§2023:13.18.42.3 SR3", y2014: "§2014:13.18.42.2 SR3")} — "
                    + "FILLER cannot be a property subject)");
                continue;
            }
            string? fault =
                RecordLayout.OccursSubjectOf(subject) is { } table
                    ? (ReferenceEquals(table, subject) ? "it is" : $"it is subordinate to '{table.DisplayName}', which is")
                      + " described with an OCCURS clause; the PROPERTY clause shall not be specified for data items "
                      + $"subject to an OCCURS clause ({Edition.Edition.CiteRuleFrom2002("§2002:13.16.40.2 SR2", "§2023:13.18.42.3 SR2", y2014: "§2014:13.18.42.2 SR2")})"
                // Only a type declaration's own names are left out of the uniqueness of a name (§2023:8.4.2.2.1 SR4): a copy's count.
                : LinkageNames.NeedsQualificationAmong(subject, objectItems)
                    ? $"the name '{subject.DisplayName}' is not unique in the {(factory ? "factory" : "object")} data, so a "
                      + "reference to it requires qualification; the PROPERTY clause may be specified only for an "
                      + "elementary item whose name does not require qualification for uniqueness of reference "
                      + $"({Edition.Edition.CiteRuleFrom2002("§2002:13.16.40.2 SR3", "§2023:13.18.42.3 SR3", y2014: "§2014:13.18.42.2 SR3")})"
                : subject.IsWithinConstantRecord && !pc.NoSet
                    ? "it is in a CONSTANT RECORD, which cannot be stored into, and the clause does not say WITH NO "
                      + "SET; if the PROPERTY clause is specified in a data item described with the CONSTANT RECORD "
                      + "clause, or in any data item subordinate to one, the SET phrase shall be specified "
                      + $"({Edition.Edition.CiteRuleFrom2014("§2014:13.18.42.2 SR5", "§2023:13.18.42.3 SR5")})"
                : !Edition.Edition.PropertyMayBeActiveClass && subject.Pic?.ObjectRef is { Kind: ObjectRefKind.ActiveClass }   // 2014 addition: §2002:13.16.40.2 has no SR6
                    ? "it is an object reference described with the ACTIVE-CLASS phrase; the PROPERTY clause shall not "
                      + "be specified for data items of usage object reference described with an ACTIVE-CLASS phrase "
                      + $"({Edition.Edition.CiteRuleFrom2014("§2014:13.18.42.2 SR6", "§2023:13.18.42.3 SR6")})"
                : null;
            if (fault is not null)
            {
                Edition.Error(DiagnosticCatalog.PropertyClauseRule, $"{where}: property subject '{subject.DisplayName}'{copied}: {fault}");
                continue;
            }
            data.Words.DeclareUserWord(subjName, UserWordKind.PropertyName);   // §2023:8.3.2.2 — the one declaration funnel
            // §2023:13.18.42.3 SR4 (a superclass's property-name) is asked by OverrideResolver.ResolveOverrides once EVERY roster of
            // the group is complete — asked here, it saw a base's clause accessors only when the base was bound first.

            // §2023:11.7.3 SR5 — "If property-name-1 is specified as a data-name in the working-storage section of the
            // containing object definition, the PROPERTY clause shall not be specified in the data description entry of
            // that data-name": ANY explicit GET or SET PROPERTY method of this name, whatever the clause's WITH NO GET /
            // WITH NO SET says (the rule is not a by-product of an accessor-name COLLISION: the
            // NO GET + explicit GET pair, which synthesizes no colliding accessor, is refused too). The clause then defines no
            // accessor: the explicit method keeps the property.
            if (ObjectClassNames.AccessorAmong((factory ? cls.FactoryMethods : cls.Methods).Where(m => m.Origin is OoSymbolOrigin.Source),
                    subjName) is var explicitAccessor and not '\0')
            {
                Edition.Error(DiagnosticCatalog.PropertyMethodRule, $"{where}: METHOD-ID "
                    + $"{(explicitAccessor == 'G' ? "GET" : "SET")} PROPERTY {subjName} names a data-name of the "
                    + $"{(factory ? "factory" : "object")} working-storage section that carries the PROPERTY clause; if "
                    + "property-name-1 is specified as a data-name in the working-storage section of the containing "
                    + "object definition, the PROPERTY clause shall not be specified in the data description entry of "
                    + $"that data-name ({Edition.Edition.CiteRuleFrom2002("§2002:11.6.2 SR5", "§2023:11.7.3 SR5", y2014: "§2014:11.7.2 SR5")})");
                continue;
            }

            if (!pc.NoGet)
                AddAccessor('G', NamingConvention.GetAccessorName(subjName));
            if (!pc.NoSet)
                AddAccessor('S', NamingConvention.SetAccessorName(subjName));

            void AddAccessor(char kind, string csName)
            {
                var m = new OoMethodSymbol(csName,
                    hasUsing: kind == 'S', hasReturning: kind == 'G',
                    OoSymbolOrigin.Generated)
                {
                    ClrName = csName, Owner = cls, IsFactory = factory,
                    Accessor = kind, PropertyName = subjName, PropertySubject = subject,
                    WrittenName = subject.DisplayName,
                    IsFinal = pc.IsFinal,
                };
                m.Binding = new OoMethodBinding();   // synthesized accessors carry their signature immediately
                if (kind == 'G') m.Binding.Returning = subject; else m.Binding.Formals.Add(new OoFormal(subject, 0, "__V"));
                // The roster key cannot be taken: an explicit accessor of this name was refused above (SR5), a second
                // subject of this name was refused as needing qualification (§2023:13.18.42.3 SR3), and no METHOD-ID name
                // maps into the `__` accessor family (§2023:11.7.4 GR1a's pinned names).
                if (!(factory ? cls.TryAddFactoryMethod(m) : cls.TryAddMethod(m)))
                    throw new InvalidOperationException(
                        $"{where}: PROPERTY accessor '{csName}' is already on the roster — §2023:11.7.3 SR5 and §2023:13.18.42.3 SR3 "
                        + "were to make that impossible");
            }
        }
    }

    /// <summary>Route a method-scoped Tier-B REDEFINES class's ONE character area to its method LOCAL (M2-OO-1h
    /// step 3): a method LOCAL-STORAGE / LINKAGE canonical → a method LOCAL (suppressed from the class-level field
    /// loop via <see cref="LinkageBinder.SuppressedRootFields"/>, emitted in <c>OoEmitMethod</c>). A method owns no
    /// WORKING-STORAGE (§2023:13.5.3 SR1 — COBOL1519), so there is no static arm. Runs after
    /// <c>ClassifyRedefinesClasses</c>. A subordinate (02) canonical rides its root's composed initializer and
    /// needs no routing (its backing is a member of the method-local root struct already).</summary>
    internal void RouteMethodRedefinesBackings()
    {
        foreach (var root in MethodScopedRoots)
            if (root.Class is { Tier: RedefinesTier.StringCanonical } cls && ReferenceEquals(cls.Canonical, root))
                data.Linkage.SuppressRootField(cls.BackingClrName);   // emitted as a method local
    }
}
