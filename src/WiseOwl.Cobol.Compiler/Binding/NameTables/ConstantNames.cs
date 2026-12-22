// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Symbols;

namespace WiseOwl.Cobol.Compiler.Binding.NameTables;

/// <summary>The constant-names of ONE source element (docs/rearchitecture/DESIGN-architecture-review.md section 8.3 (10) step
/// 10): its own (<see cref="ConstantTier"/>), each method's (held by its <see cref="MethodTier"/>, read through
/// <see cref="TieredNames{T}"/>'s one precedence) and the containers' GLOBAL ones it inherits. The element's table composes it
/// (<see cref="SymbolTable.Constants"/>) and enters each declaration through the element's <see cref="ElementEntries"/>;
/// <paramref name="currentMethod"/> is the method whose data division or statements are being bound, and
/// <paramref name="bindDeclared"/> binds a declared entry on demand (<see cref="ConstantEntryBinder.BindDeclaredConstant"/>),
/// so the table holds no binder.</summary>
internal sealed class ConstantNames(ElementEntries entries, MethodTiers tiers, Func<OoMethodDataScope?> currentMethod,
    Action<DeclaredConstant> bindDeclared)
{
    /// <summary>One inherited GLOBAL constant: its folded definition and the containment distance of the container that declared
    /// it (1 = the direct container), the tier <see cref="DropShadowedConstants"/> weighs against a same-spelled
    /// name's.</summary>
    private readonly record struct InheritedConstant(ConstantDef Definition, int Depth);

    /// <summary>This binder's own source element's constants (<see cref="ConstantTier"/>).</summary>
    private readonly ConstantTier _ownConstants = new();

    /// <summary>The GLOBAL constant-names of every containing program, nearest container first (§2023:13.18.27.4 GR1: "A
    /// constant-name, data-name, file-name, report-name, or screen-name described using a GLOBAL clause is a global name"; GR2: a
    /// contained program "may reference that name without describing it again"). A constant occupies no
    /// storage, so it needs no bridge: the container's folded definition is read here, after the unit's own constants (a
    /// local constant entry of the spelling hides the inherited one, §2023:8.4.6), and it leaves this table when a name
    /// declared NEARER hides it (<see cref="DropShadowedConstants"/>; §2023:8.4.6.2.1 GR3a). Written before the unit's first
    /// data phase (<see cref="InheritConstants"/>).</summary>
    private readonly Dictionary<CobolName, InheritedConstant> _inheritedConstants = [];

    /// <summary>The table a constant entry of <paramref name="method"/> (null: the binder's own element) is declared in.</summary>
    private ConstantTier ConstantNamesOf(OoMethodDataScope? method) => method is null ? _ownConstants : tiers.Of(method).Constants;

    /// <summary>The METHOD whose constants a reference made now reads first: the method whose data division is being bound,
    /// else the method whose statements are; null at program, object, factory and interface level.</summary>
    private ConstantTier? ReferencingMethodConstants =>
        currentMethod() is { } method ? tiers.Of(method).Constants : null;

    /// <summary>⛔ THE ONE ANSWER TO "WHICH ELEMENT'S CONSTANT DOES <paramref name="name"/> NAME HERE?" (
    /// §2023:11.7.4 GR5: "If a given user-defined word is defined in the data division of this method definition and in the
    /// data division of the containing object definition, the use of that word in this method refers to the declaration in
    /// this method"). Inside a method: the method's own table when it declares a constant entry of that name; null when its
    /// data division defines the word as something else (that item is the one the word names), or when its statements reach
    /// another name of the spelling (<c>OoDataBinder.ActiveMethodDeclares</c>: among them a method table's named CAPACITY
    /// register, which no data description entry names, §2023:13.18.38.3 SR30); else the
    /// containing definition's. Elsewhere, the binder's own table.</summary>
    private ConstantTier? ConstantNamesFor(CobolName name)
    {
        return new TieredNames<ConstantTier>(tiers, static (own, k) => own.Constants.Declared.ContainsKey(k) ? own.Constants : null)
                .Find(currentMethod(), name) switch
        {
            (NameTier.Method, var method) => method,
            (NameTier.Hidden, _) => null,
            _ => _ownConstants,
        };
    }

    /// <summary>The GLOBAL constant of a container that <paramref name="name"/> names in <paramref name="names"/>, or null: only
    /// the unit's own element reads the inherited table (a method's constants hide, never inherit, §2023:11.7.4 GR5), and an
    /// entry of this unit's own that is DECLARED under the name (bound, still to bind or refused) hides it (§2023:8.4.6).</summary>
    private ConstantDef? InheritedConstantOf(ConstantTier names, CobolName name) =>
        ReferenceEquals(names, _ownConstants) && !names.Declared.ContainsKey(name)
        && _inheritedConstants.TryGetValue(name, out var inherited) ? inherited.Definition : null;

    /// <summary>The constant bound under <paramref name="name"/> in <paramref name="names"/>: the element's own, else the GLOBAL
    /// one a container offered.</summary>
    private ConstantDef? BoundConstantOf(ConstantTier names, CobolName name) =>
        names.Bound.TryGetValue(name, out var def) ? def : InheritedConstantOf(names, name);

    /// <summary>⛔ THE ONE CONSTANT RESOLUTION (§2023:13.10.4 GR1/GR3 substitution), <see cref="SymbolTable.Identify{T}(Antlr4.Runtime.ParserRuleContext, NameClassOf{T}, bool, NameReach, ReportSite)"/>'s
    /// constant arm: the defined constant named <paramref name="name"/>, or null. A constant entry of this unit that is DECLARED
    /// but not yet bound (it stands later in the source than the reference, or in a section the binder walks later) is bound
    /// HERE, on demand, through <see cref="ConstantEntryBinder.BindDeclaredConstant"/>; so a reference may precede the entry it
    /// names (§2023:13.10.3 SR4 and SR5 forbid only a CIRCULAR dependence, which that bind reports).</summary>
    internal ConstantDef? ConstantNamed(CobolName name)
    {
        if (ConstantNamesFor(name) is not { } names) return null;
        if (names.Declared.TryGetValue(name, out var declared))
            foreach (var d in declared)
            {
                if (names.Bound.ContainsKey(name)) break;
                bindDeclared(d);
            }
        return BoundConstantOf(names, name);
    }

    /// <summary>Does <paramref name="name"/> name a constant entry of the element it is read in: bound, still to bind, or
    /// refused?</summary>
    internal bool IsDeclaredConstant(string name) => IsDeclaredConstant(NameKeys.Key(name));

    private bool IsDeclaredConstant(CobolName key) => ConstantNamesFor(key)?.Declared.ContainsKey(key) == true;

    /// <summary>Whether the source element of <paramref name="method"/> (this element when null) itself declares a constant entry named
    /// <paramref name="name"/>: the constant half of §2023:13.18.38.3 SR30's duplicate (<see cref="SymbolTable.DuplicatesCapacityRegister"/>).
    /// A container's GLOBAL constant is defined in another source element, and the register hides it.</summary>
    internal bool DeclaresInElement(string name, OoMethodDataScope? method) =>
        (method is null ? _ownConstants : tiers.Find(method)?.Constants)?.Declared.ContainsKey(NameKeys.Key(name)) == true;

    /// <summary>Is <paramref name="name"/> a constant-name here at all: a constant entry of the element it is read in
    /// (<see cref="IsDeclaredConstant"/>) or a GLOBAL one inherited from a container (§2023:13.18.27.4 GR1; bound at the
    /// inheritance)? A PURE question: unlike the constant arm of <c>SymbolTable.Identify</c> it binds nothing. The reporter of an
    /// unidentified reference asks it so a constant-name is never told it "is not defined".</summary>
    internal bool IsConstantName(string name) =>
        NameKeys.Key(name) is var key && ConstantNamesFor(key) is { } names
        && (names.Declared.ContainsKey(key) || BoundConstantOf(names, key) is not null);

    /// <summary>Is <paramref name="name"/> a constant-name whose every entry FINISHED with no value (refused, and reported at the
    /// entry: a cycle, a bad operand)? A PURE question, like <see cref="IsConstantName"/>: a reference to it is the consequence of
    /// that one fault, so its reader reports nothing more.</summary>
    internal bool IsRefusedConstantName(string name) =>
        NameKeys.Key(name) is var key && ConstantNamesFor(key) is { } names && !names.Bound.ContainsKey(key)
        && names.Declared.TryGetValue(key, out var declared)
        && declared.TrueForAll(static d => d.State == ConstantBindState.Finished);

    /// <summary>The constant entries of this element declared under <paramref name="name"/> (bound, still to bind or refused), in
    /// declaration order; empty when there are none. The entries a reference to a refused constant-name answers through
    /// (<see cref="EditionContext.NoteCauseReportedAtEntry(IEnumerable{object})"/>).</summary>
    internal IReadOnlyList<DeclaredConstant> DeclaredEntriesOf(string name) =>
        NameKeys.Key(name) is var key && ConstantNamesFor(key) is { } names && names.Declared.TryGetValue(key, out var declared)
            ? declared : [];

    /// <summary>Does the word <paramref name="written"/> name a constant entry, here, that yielded no value? Its own entry was reported
    /// (a cycle, a bad operand), so a reader recovers without a second "not a constant-name" error. It binds the entry on demand, as
    /// a reference would, so it takes the written word like <see cref="SymbolTable.Identify{T}(Antlr4.Runtime.ParserRuleContext, NameClassOf{T}, bool, NameReach, ReportSite)"/>
    /// (only a single word is a name).</summary>
    internal bool IsFailedConstant(Antlr4.Runtime.ParserRuleContext written) => NameKeys.WordOf(written) is { } key && IsFailedConstant(key);

    /// <summary><see cref="IsFailedConstant(Antlr4.Runtime.ParserRuleContext)"/> for a word inside a token (a PICTURE repetition's
    /// constant-name, §2023:13.10.3 SR2).</summary>
    internal bool IsFailedConstant(WrittenWord written) => IsFailedConstant(NameKeys.Key(written.Text));

    private bool IsFailedConstant(CobolName key) => IsDeclaredConstant(key) && ConstantNamed(key) is null;

    /// <summary>Does the word <paramref name="written"/> name a constant here: one of this unit's constant entries (bound, bindable or
    /// refused) or an inherited GLOBAL one? The question a position whose word alternative has a meaning of its own (an ALPHABET
    /// code-name, an external-locale-name, a literal phrase's word) asks before taking that meaning. It binds the entry on demand,
    /// so it takes the written word as a reference does.</summary>
    internal bool NamesConstant(Antlr4.Runtime.ParserRuleContext written) =>
        NameKeys.WordOf(written) is { } key && (IsDeclaredConstant(key) || ConstantNamed(key) is not null);

    /// <summary>The containment distance of the container whose GLOBAL constant <paramref name="name"/> names here (1 = the
    /// direct container), 0 when the name is not an inherited constant: this element's own declaration hides it (ISO
    /// §2023:8.4.6.2.1 GR3: the depth <see cref="NameSet.NearestInNameSet"/> ranks it at).</summary>
    internal int InheritedConstantDepthOf(string name) =>
        NameKeys.Key(name) is var key && !_ownConstants.Declared.ContainsKey(key) && _inheritedConstants.TryGetValue(key, out var inherited)
            ? inherited.Depth : 0;

    /// <summary>Whether a constant, bound or still to bind, is visible here (this unit's own, an inherited one, or the method's
    /// being bound): the guard the PICTURE expansion takes so a constant-free program's PICTURE pipeline is untouched.</summary>
    internal bool UnitHasConstants =>
        _ownConstants.Any || _inheritedConstants.Count > 0 || ReferencingMethodConstants?.Any == true;

    /// <summary>The constant entry of the spelling of <paramref name="written"/> that is being evaluated now, so that a reference to it
    /// closes a circular dependence; null when none is. The entry's binder reports the cycle once (<c>ConstantEntryBinder.ClosesConstantCycle</c>),
    /// and the caller recovers silently: the table reports nothing (DESIGN-architecture-review section 8.3 (10) step 7). Only one word
    /// is a name (<see cref="NameKeys.WordOf"/>).</summary>
    internal DeclaredConstant? ReenteredConstant(Antlr4.Runtime.ParserRuleContext written) =>
        NameKeys.WordOf(written) is { } key && ConstantNamesFor(key)?.Declared.TryGetValue(key, out var declared) == true
            ? declared!.FirstOrDefault(static d => d.State == ConstantBindState.Evaluating)
            : null;

    /// <summary>Declares a constant entry that writes a name: its entry is made at its level-number (where the data map places it), and
    /// a <paramref name="named"/> one (not FILLER) joins the table of its own source element (<see cref="DeclaredConstant.Method"/>)
    /// under its constant-name. A local declaration SHADOWS a container's GLOBAL constant of the same name from here on
    /// (§2023:8.4.6), whether or not its own bind succeeds.</summary>
    internal void Declare(DeclaredConstant constant, bool named)
    {
        entries.Enter(NameClass.Constant, constant.Name, NameKeys.PositionOf(constant.Level.Start), constant,
            CobolWordRule.WrittenSpelling(constant.NameCtx, constant.Name));
        if (!named) return;
        var names = ConstantNamesOf(constant.Method);
        var key = NameKeys.Key(constant.Name);
        if (!names.Declared.TryGetValue(key, out var list)) names.Declared[key] = list = [];
        list.Add(constant);
    }

    /// <summary>Declares a word the data division of <paramref name="method"/> defines as something other than a constant-name
    /// (§2023:11.7.4 GR5): it hides the containing definition's word of the spelling inside the method.</summary>
    internal void DeclareMethodWord(OoMethodDataScope method, string word) => tiers.Of(method).Constants.OtherWords.Add(NameKeys.Key(word));

    /// <summary>A bound constant entry's value joins its element's table under its constant-name, unless the element has
    /// already bound an entry of that name: §2023:13.10.3 SR9's duplicate, which this answers (the earlier definition) so the
    /// caller can compare the two specifications. Read within the entry's own element. The value answers
    /// the entry's declaration made (an identification of the name hands back the value, and with it that entry).</summary>
    internal ConstantDef? BindConstant(DeclaredConstant constant, ConstantDef def)
    {
        entries.Answer(def, entries.EntryOf(constant));
        var names = ConstantNamesOf(constant.Method);
        var key = NameKeys.Key(constant.Name);
        if (names.Bound.TryGetValue(key, out var prior)) return prior;
        names.Bound[key] = def;
        return null;
    }

    /// <summary>ISO §2023:13.18.27.4 GR1–GR2 for constant-names: the constants a program contained in
    /// <paramref name="container"/> inherits from it, <paramref name="depth"/> containment levels out, the nearer container's
    /// kept. They are the container's own bound GLOBAL constants and the GLOBAL constants it inherited itself that no
    /// declaration of its own hides; <see cref="InheritStep"/> offers each container, nearest first, so the first definition
    /// of a name wins ("directly or indirectly", with the nearest global declaration taking precedence). A local declaration of
    /// the same name shadows (§2023:8.4.6): a local constant entry hides the inherited one structurally
    /// (<see cref="InheritedConstantOf"/>), and a name declared NEARER removes it (<see cref="DropShadowedConstants"/>).</summary>
    internal void InheritConstants(ConstantNames container, int depth)
    {
        foreach (var (name, def) in container._ownConstants.Bound)
            if (def.IsGlobal)
                _inheritedConstants.TryAdd(name, new(def, depth));
        foreach (var (name, inherited) in container._inheritedConstants)
            if (inherited.Definition.IsGlobal && !container._ownConstants.Declared.ContainsKey(name))
                _inheritedConstants.TryAdd(name, new(inherited.Definition, depth));
    }

    /// <summary>Drops each inherited constant that a declaration in a source element NEARER than its container hides
    /// (<paramref name="declaredNearerThan"/>: the name and the container's distance; §2023:8.4.6.2.1 GR3a)), so it
    /// leaves the table before any procedure reference can substitute it. <see cref="InheritStep"/> only.</summary>
    internal void DropShadowedConstants(Func<string, int, bool> declaredNearerThan)
    {
        foreach (var (name, constant) in _inheritedConstants.ToList())
            if (declaredNearerThan(name.Word, constant.Depth))
                _inheritedConstants.Remove(name);
    }
}
