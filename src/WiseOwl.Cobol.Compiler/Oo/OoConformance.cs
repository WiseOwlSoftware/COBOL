// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Compiler.Oo;

/// <summary>
/// The OO conformance SERVICE (P9 — R3: validation moved OFF the pass-1 symbol table, which stays a pure
/// lookup structure): the §2023:9.3.8.2 override-signature check, the §2023:9.3.11 IMPLEMENTS pass (returning the
/// covariant <see cref="AdapterPair"/>s instead of mutating table state), the ONE strict identical-description
/// check (§2023:14.8.2.3.2) and the §2023:14.8.3.3-rule-1 object-reference
/// widening direction. Stateless — every entry takes the <see cref="OoClassTable"/> it validates over.
/// </summary>
public static class OoConformance
{
    /// <summary>Validate every override against the method it overrides — ISO §2023:11.7.3 SR9: "If method-name-1 or
    /// literal-1 is the same as a method-name inherited or implemented by the containing definition, the parameter
    /// declarations, returning item, and exceptions that may be raised on the procedure division header shall obey
    /// the rules of conformance according to 9.3.8.2.3, Conformance between interfaces, such that the interface
    /// described by the factory or instance definition containing this method definition conforms to the
    /// interface described by the factory or instance definition containing the inherited or implemented method
    /// definition." So the OVERRIDE is interface-1's method and the overridden one interface-2's, and the rules
    /// are <see cref="MethodConformanceMismatches"/> — the ONE place they are written (this pass
    /// does not re-spell them). Runs AFTER
    /// every class's data has bound (formals resolve at data-bind time, not pass-1). A violation is COBOL0829 —
    /// a COBOL-worded bind diagnostic, never a Roslyn CS0508/CS0115 on user source (the G4 rule), positioned at
    /// the overriding method.</summary>
    internal static void ValidateOverrideSignatures(OoClassTable table, SourceMap sources, EditionContext edition)
    {
        foreach (var cls in table.ClassDefinitions)
            foreach (var m in cls.Methods.Concat(cls.FactoryMethods))
            {
                if (m.OverrideOf is not { } baseM || !edition.ConformanceChecking) continue;   // §2023:4.2.2's suboption
                using var atMethod = edition.At(sources.Of(m));
                string where = $"class '{cls.DisplayName}', method '{m.DisplayName}' overriding '{baseM.Owner.DisplayName}'.'{baseM.DisplayName}'";
                foreach (var err in MethodConformanceMismatches(table, edition.Edition, m, baseM,
                             $"the overridden method of class '{baseM.Owner.DisplayName}'", cls.Name, baseM.Owner.Name))
                    edition.Error(DiagnosticCatalog.OverrideSignatureMismatch, $"{where}: {err}; {edition.Edition.CiteRule("§2023:11.7.3 SR9", "§2023:11.7.3 SR9", y2002: "§2002:11.6.2 SR9", y2014: "§2014:11.7.2 SR9")}");
            }
    }

    /// <summary>⛔ THE RULES OF A CLASS THAT INHERITS SEVERAL METHODS OF ONE NAME, asked of each half (§2023:11.4) of every class
    /// with an INHERITS clause, once every formal has resolved. For each method-name, the methods it
    /// is inherited as are the DISTINCT methods each superclass resolves it to (§2023:9.3.6 over that superclass's lineage):
    /// one method reached through two intermediate superclasses (a diamond) is one method.
    /// <list type="bullet">
    /// <item>§2023:11.3.3 SR6: "If two or more different methods with the same name are inherited, none of them may be specified
    /// with the FINAL clause." One superclass brings two where it declared a method of another method resolution signature than one it inherits.</item>
    /// <item>§2002:11.2.2 SR7, at COBOL-2002 alone: when no one of them conforms to all the others (the §2002:9.3.7.1.2 rule set,
    /// <see cref="MethodConformanceMismatches"/>), "a method with the same method-name shall be declared in this class", because an invocation is resolved by the
    /// name. From COBOL-2014 on there is no such rule (§2014:11.3.2, §2023:11.3.3): resolution tells the methods apart by their signatures (§2023:9.3.6), the class has them
    /// all, and its interface conforms to that of each superclass, whose every method is one of them (§2023:9.3.9, §2023:9.3.8.2.3).</item>
    /// <item>§2002:11.6.2 SR9 (§2023:11.7.3 SR9): a method the class declares under that name conforms to EACH inherited method: the one each superclass
    /// resolves the name to, and the first of every other CLR member of the name (<see cref="OoMethodSymbol.Slot"/>). <see cref="ValidateOverrideSignatures"/> asks it of the
    /// one <c>OverrideOf</c> names, the first in lineage order.</item>
    /// </list></summary>
    internal static void ValidateMultipleInheritance(OoClassTable table, SourceMap sources, EditionContext edition)
    {
        foreach (var cls in table.ClassDefinitions)
        {
            if (cls.Superclasses.Count == 0) continue;
            foreach (bool factory in new[] { false, true })
            {
                var keys = cls.Lineage().Skip(1).SelectMany(c => factory ? c.FactoryMethods : c.Methods).Select(m => m.RosterKey).Distinct();
                foreach (var key in keys)
                {
                    var inherited = cls.Superclasses.Select(s => MethodRoster.Of(s, factory).Find(key)).OfType<OoMethodSymbol>()
                        .Distinct(ReferenceEqualityComparer.Instance).Cast<OoMethodSymbol>().ToList();
                    // SR6 asks every method the class inherits: a superclass has a second one of the name where it declared one of another method resolution signature.
                    var different = cls.Superclasses.SelectMany(s => MethodRoster.Of(s, factory).Candidates(key)).Distinct(ReferenceEqualityComparer.Instance).Cast<OoMethodSymbol>().ToList();
                    if (different.Count < 2) continue;
                    var own = MethodRoster.Of(cls, factory).FindOwn(key);
                    using var at = edition.At(own is not null ? sources.Of(own) : sources.Of(cls).classIdParagraph().className(1));
                    string kind = factory ? "factory method" : "method";
                    static string Named(IEnumerable<OoMethodSymbol> methods) => string.Join(" and ", methods.Select(m => $"'{m.Owner.DisplayName}'.'{m.DisplayName}'"));
                    string owners = Named(inherited);
                    if (different.Any(m => m.IsFinal))
                        edition.Error(DiagnosticCatalog.InheritsClauseRule,
                            $"class '{cls.DisplayName}' inherits the different {kind}s {Named(different)}, one of them FINAL; if two or more different "
                            + "methods with the same name are inherited, none of them may be specified with the FINAL clause ("
                            + EditionInfo.Designated(edition.Edition.CiteFrom2002("§2002:11.2.2 SR6", "§2023:11.3.3 SR6", y2014: "§2014:11.3.2 SR6"))
                            + ")");
                    if (!edition.ConformanceChecking) continue;   // §2023:4.2.2's suboption
                    if (own is null)
                    {
                        if (inherited.Count > 1 && !OverrideResolver.ResolvesBySignature(edition) && !inherited.Any(one => inherited.All(other => ReferenceEquals(one, other)
                                || !MethodConformanceMismatches(table, edition.Edition, one, other, $"'{other.Owner.DisplayName}'.'{other.DisplayName}'", cls.Name, other.Owner.Name).Any())))
                            edition.Error(DiagnosticCatalog.InheritsClauseRule,
                                $"class '{cls.DisplayName}' inherits the {kind}s {owners}, whose prototypes no one method conforms to; a "
                                + "method with the same method-name shall be declared in this class ("
                                + EditionInfo.Designated("§2002:11.2.2 SR7") + ")");
                        foreach (var member in different.GroupBy(m => m.Slot))
                            if (member.Skip(1).FirstOrDefault(other => !MemberHoldsResult(table, edition.Edition, member.First(), other)) is { } unheld)
                                edition.Error(DiagnosticCatalog.InheritedReturningClasses,
                                    $"class '{cls.DisplayName}' inherits the {kind}s {Named([member.First(), unheld])}, which have the same parameters and return object references of two classes "
                                    + "that do not conform to each other. This is recognized but not yet implemented: declare a method of that name in the class");
                        continue;
                    }
                    foreach (var baseM in inherited.Concat(different.Where(m => inherited.TrueForAll(i => i.Slot != m.Slot)).DistinctBy(m => m.Slot)).Where(m => !ReferenceEquals(m, own.OverrideOf)))
                        foreach (var err in MethodConformanceMismatches(table, edition.Edition, own, baseM,
                                     $"the overridden method of class '{baseM.Owner.DisplayName}'", cls.Name, baseM.Owner.Name))
                            edition.Error(DiagnosticCatalog.OverrideSignatureMismatch,
                                $"class '{cls.DisplayName}', method '{own.DisplayName}' overriding '{baseM.Owner.DisplayName}'.'{baseM.DisplayName}': {err}; {edition.Edition.CiteRule("§2023:11.7.3 SR9", "§2023:11.7.3 SR9", y2002: "§2002:11.6.2 SR9", y2014: "§2014:11.7.2 SR9")}");
                }
            }
        }
    }

    /// <summary>Whether the CLR member of <paramref name="first"/>, which returns the type of its returning item, can present <paramref name="other"/> too, a method of the same description
    /// but for the class of the object it returns (<see cref="MethodSignatureKey"/>): the class conforms to that of <paramref name="first"/>, or no invocation binds
    /// <paramref name="other"/>, since each it matches <paramref name="first"/> matches as well (§2023:9.3.6 match rule 6 and step 2).</summary>
    private static bool MemberHoldsResult(OoClassTable table, EditionInfo edition, OoMethodSymbol first, OoMethodSymbol other)
    {
        if (first.Binding?.Returning?.Pic is not { Category: PicCategory.ObjectReference } held || other.Binding?.Returning?.Pic is not { Category: PicCategory.ObjectReference } returned) return true;
        return ObjectRefAssignmentMismatch(table, returned, held, SetRules(edition), activeClassSenderAdmitted: false) is null
            || first.ParameterKinds == other.ParameterKinds && ObjectRefAssignmentMismatch(table, held, returned, SetRules(edition), activeClassSenderAdmitted: false) is null;
    }

    /// <summary>⛔ ISO §2023:8.4.3.9.3 SR7 — THE TWO ACCESSORS OF ONE PROPERTY DESCRIBE IT THE SAME: "The
    /// data description of the item specified in the RETURNING phrase of the get property method shall be the same as
    /// the data description of the item specified as the USING parameter of the set property method." The §2023:8.4.3.9.4
    /// temp is modelled on the GET's item and crosses the SET's formal. The comparison is of the WHOLE descriptions
    /// (<see cref="DescriptionDifference"/>), since the rule lists no clauses, asked of each (GET, SET) pair AS THE CLASS SEES IT:
    /// the roster lookup walks INHERITS (§2023:9.3.6), so a GET inherited from a superclass and a SET written in the
    /// subclass form a pair at the subclass, and a pair already complete in a superclass is the superclass's own.
    /// Runs AFTER every class's data has bound (the formals resolve at data-bind time). The instance and the
    /// FACTORY roster are separate interfaces (§2023:11.4), so each is its own pairing.</summary>
    internal static void ValidatePropertyAccessorPairs(OoClassTable table, SourceMap sources, EditionContext edition)
    {
        foreach (var cls in table.ClassDefinitions)
        {
            Check(cls, cls.Methods, MethodRoster.Of(cls, factory: false));
            Check(cls, cls.FactoryMethods, MethodRoster.Of(cls, factory: true));
        }

        void Check(OoClassSymbol cls, IReadOnlyList<OoMethodSymbol> declared, MethodRoster roster)
        {
            // Each property's pair once, keyed by its get accessor's roster key (the pinned accessor name, §2023:11.7.4 GR1a).
            var seen = new HashSet<ExternalizedMethodName>();
            foreach (var accessor in declared)
            {
                if (accessor.PropertyName is not { } prop) continue;
                var getKey = new ExternalizedMethodName(NamingConvention.GetAccessorName(prop));
                if (!seen.Add(getKey)) continue;
                if (roster.Find(getKey) is not { Binding.Returning: { } returning } get
                    || roster.Find(new ExternalizedMethodName(NamingConvention.SetAccessorName(prop))) is not { Binding.Formals: [{ } setFormal] } set)
                    continue;   // a missing accessor is §2023:8.4.3.9.3 SR3/SR4's, decided where the polarity is known
                if (DescriptionDifference(returning, setFormal.Item, "RETURNING item of the get property method",
                        "USING parameter of the set property method", edition.Edition) is not { } why) continue;
                // The diagnostic stands at the METHOD-ID THIS class wrote, the later of the pair when it wrote both; a PROPERTY clause's
                // generated accessor has no METHOD-ID, so a class that wrote neither as source is positioned at its own name.
                using var at = edition.At(set.Owner == cls && set.Origin is OoSymbolOrigin.Source ? sources.Of(set)
                    : get.Owner == cls && get.Origin is OoSymbolOrigin.Source ? sources.Of(get)
                    : sources.Of(cls).classIdParagraph().className(0));
                edition.Error(DiagnosticCatalog.PropertyAccessorDescriptionMismatch,
                    $"class '{cls.DisplayName}', property '{prop}' (get property method of '{get.Owner.DisplayName}', set property "
                    + $"method of '{set.Owner.DisplayName}'): {why} (ISO §2023:8.4.3.9.3 SR7)");
            }
        }
    }

    /// <summary>The §2023:9.3.11 IMPLEMENTS conformance pass (via §2023:9.3.8.2.3 — D-I1: the BINDER is the authority;
    /// Roslyn satisfaction is provably insufficient BOTH directions: the C# projection is lossy for
    /// non-object descriptions [PIC 9(4) and 9(8) both emit `ref long` — Roslyn under-rejects], and C#
    /// interface implementations forbid covariant returns that rules 5a/5c2 PERMIT [Roslyn over-rejects
    /// conforming COBOL — cured by the explicit-implementation adapters]). Runs AFTER all class AND
    /// interface formals resolve. The check runs over the §2023:11.8.4 GR2 transitive CLOSURE (direct IMPLEMENTS
    /// + interface-INHERITed + class-INHERITed) per class; each violation is COBOL0841 citing the
    /// numbered rule. RETURNS the covariant-return <see cref="AdapterPair"/>s (P9 R3 — a validation pass
    /// reports its findings; it does not mutate the symbol table). Asked of every class definition bound as itself
    /// (<see cref="OoClassTable.ClassDefinitions"/>): an unexpanded parameterized class is asked the rule
    /// too and returns no adapter, since nothing emits it.</summary>
    internal static IReadOnlyList<AdapterPair> ValidateImplements(OoClassTable table, SourceMap sources, EditionContext edition)
    {
        var adapters = new List<AdapterPair>();
        foreach (var cls in table.ClassDefinitions)
        {
            Check(cls, ObjectReferenceFacts.ImplementsClosure(cls, factory: false), factory: false);
            Check(cls, ObjectReferenceFacts.ImplementsClosure(cls, factory: true), factory: true);
        }
        return adapters;

        void Check(OoClassSymbol cls, IReadOnlyList<OoInterfaceSymbol> closure, bool factory)
        {
            string side = factory ? "factory " : "";
            // The interfaces this class's own IMPLEMENTS clause brings in: its superclasses' are implemented in their types, whose
            // members call the object's override.
            var listed = (factory ? cls.FactoryImplements : cls.Implements).SelectMany(i => i.InheritedClosure(includeSelf: true)).ToHashSet();
            // Where a diagnostic about the class, and not about one method of it, stands: at the IMPLEMENTS clause that brings the interface
            // in (§2023:11.4.3 SR2, §2023:11.8.3 SR2), or at the class-name where a superclass implements it.
            var written = factory ? sources.Of(cls).factoryParagraph()?.implementsClause() : sources.Of(cls).objectParagraph()?.implementsClause();
            ParserRuleContext SiteOf(OoInterfaceSymbol iface) =>
                written is not null && listed.Contains(iface) ? written : sources.Of(cls).classIdParagraph().className(0);
            foreach (var iface in closure)
                foreach (var proto in table.Names.AllPrototypes(iface))
                {
                    var first = MethodRoster.Of(cls, factory).Find(proto.RosterKey);   // the roster key
                    // Every method of the class's interface is in it (§2023:9.3.8.2.1), so the prototype has its method when one of them conforms to it: the first
                    // in the order method resolution inspects them, and the one a diagnostic is about where none does.
                    var candidates = MethodRoster.Of(cls, factory).Candidates(proto.RosterKey);
                    var impl = candidates.Count > 1 ? candidates.FirstOrDefault(m => !Mismatches(cls, iface, m, proto).Any()) ?? first : first;
                    // The CLR member is the one of its first method, whichever of the member's methods an invocation then binds (MethodInvocation).
                    var presented = impl is null ? null : candidates.FirstOrDefault(m => m.Slot == impl.Slot) ?? impl;
                    if (impl is null || presented is null)
                    {
                        // A skeleton whose superclass is a parameter-name inherits the ACTUAL's methods, known only in an
                        // expansion (§2023:9.3.8.2.4): a prototype it does not define may be the actual's, so the missing-method
                        // question is each expansion's, as ResolveOverrides leaves the override question.
                        if (cls.FormalBaseName is not null || cls.LineageUndecided) continue;
                        using var atClass = edition.At(SiteOf(iface));
                        edition.Error(DiagnosticCatalog.InterfaceNotImplemented,
                            $"class '{cls.DisplayName}': the {side}interface '{iface.DisplayName}' requires a method "
                            + $"'{proto.SourceName}' and none is defined or inherited ({edition.Edition.CiteRule("§2023:9.3.11", "§2023:9.3.11", y2002: "§2002:9.3.11", y2014: "§2014:9.3.11")} — a class "
                            + "shall implement ALL the method prototypes of its interfaces, including "
                            + "inherited ones)");
                        continue;
                    }
                    bool conforms = true;   // asked whatever --conformance-checking says: the emitted class realizes the prototype's signature, so a pair that differs cannot be built
                    // The implementation is found through INHERITS, so it may be no METHOD-ID of the group — the standard class BASE's,
                    // one imported from the external repository, or a PROPERTY clause's accessor: the diagnostic about it stands
                    // at the class that must implement the prototype, as the not-implemented one above does.
                    ParserRuleContext at = impl.Origin is OoSymbolOrigin.Source ? sources.Of(impl) : SiteOf(iface);
                    using (edition.At(at))
                        foreach (var err in Mismatches(cls, iface, impl, proto))
                        {
                            conforms = false;
                            edition.Error(DiagnosticCatalog.InterfaceNotImplemented, $"class '{cls.DisplayName}', method '{impl.SourceName}': {err}");
                        }
                    // An inherited prototype is adapted where the closure reaches the interface that declares its member.
                    if (!conforms || table.IsSkeleton(cls)   // nothing emits a skeleton, so it has no adapter to emit
                        || !listed.Contains(iface) || !ReferenceEquals(iface.Presenting(proto), iface)) continue;
                    // Conformant-but-covariant RETURNING: C# needs the explicit-implementation adapter — a question about
                    // the two C# TYPES the returns project to, not about their COBOL descriptions: two ACTIVE-CLASS
                    // returns have the same description whatever classes they were written in (the pair rule is
                    // MethodConformanceMismatches's) yet project to different types (the class's own, the prototype's
                    // owner-less CobolObject). The method's member has the type of the root of its override chain.
                    bool covariant = presented.OverriddenRoot.Binding!.Returning?.Pic is { Category: PicCategory.ObjectReference } rp
                        && proto.Binding!.Returning?.Pic is { Category: PicCategory.ObjectReference } prp
                        && rp.Carrier != prp.Carrier;
                    // Two names fixed by built assemblies (OoMethodSymbol.HasFixedClrName) may differ; every other pair shares its slot's.
                    if (covariant || presented.ClrName != proto.ClrName || presented.TakesInvocation != proto.TakesInvocation)
                        adapters.Add(new AdapterPair(cls, iface, proto, presented, factory));
                }
        }

        IEnumerable<string> Mismatches(OoClassSymbol cls, OoInterfaceSymbol iface, OoMethodSymbol m, OoMethodSymbol proto) =>
            MethodConformanceMismatches(table, edition.Edition, m, proto, $"the '{iface.DisplayName}' prototype", cls.Name, iface.Name);
    }

    /// <summary>§2023:9.3.8.2.3 GR8: "The presence or absence of the OPTIONAL phrase is the same for corresponding
    /// parameters." (the phrase is carried on <see cref="OoFormal.Optional"/>.) Null when the pair agrees.</summary>
    internal static string? OptionalMismatch(OoFormal f1, OoFormal f2) =>
        f1.Optional == f2.Optional ? null
        : $"the OPTIONAL phrase is {(f1.Optional ? "specified" : "absent")} here but "
            + $"{(f2.Optional ? "specified" : "absent")} on the corresponding parameter";

    /// <summary>
    /// ⛔ ISO §2023:9.3.8.2.3 FOR ONE METHOD PAIR — the ONE place the per-method conformance rules are written: does
    /// method <paramref name="m1"/> (of interface-1, the CONFORMING side — a class's implementation, or another
    /// interface's prototype) satisfy the conditions for method <paramref name="m2"/> of interface-2 (named
    /// <paramref name="counterpart"/> in the messages — "the 'I' prototype", "the overridden method of class 'B'")?
    /// Yields one rule-cited message per violation; empty ⇔ the pair conforms. Rules carried: 1) the parameter
    /// count AND the passing mode of each pair of formals ("consistent BY REFERENCE and BY VALUE specifications" —
    /// <see cref="OoFormal.ByValue"/>); 2)/3) identical formal descriptions
    /// (<see cref="InterfaceConformanceDifference"/>, the run-time relation's pair-mode identity with the clause's
    /// alphanumeric-group equivalence); 4) RETURNING presence; 5) the
    /// object-reference RETURNING
    /// (covariant — <see cref="ObjectRefAssignmentMismatch(OoClassTable, ObjectRefDescriptor, ObjectRefDescriptor, bool)"/>
    /// with rule 5's closed ACTIVE-CLASS list); 6) identical non-object RETURNING descriptions; 7) strongly-typed
    /// groups of the same type (inside <see cref="InterfaceConformanceDifference"/>, for every formal and a non-object RETURNING);
    /// 8) the OPTIONAL phrase (<see cref="OptionalMismatch"/>); 9) the RAISING
    /// phrase (<see cref="RaisingMismatches"/>); and the clause's closing sentence, the mutual-reference ban between
    /// the two RETURNING descriptions (<see cref="ReturningCircularity"/> — which is why the askers name
    /// <paramref name="interface1"/> and <paramref name="interface2"/>).
    /// <para>Its three askers: §2023:9.3.11 IMPLEMENTS (<see cref="ValidateImplements"/> — the class is interface-1),
    /// §2023:11.7.3 SR9 overrides (<see cref="ValidateOverrideSignatures"/> — the override is interface-1), and the
    /// interface-to-interface relation (<see cref="InterfaceConformsTo"/>).</para>
    /// <para>Extracted from <see cref="ValidateImplements"/> so that §2023:9.3.11 IMPLEMENTS
    /// conformance and the interface-to-interface conformance GOBACK §2023:14.9.18.3 SR4b asks
    /// (<see cref="InterfaceConformsTo"/>) run the SAME comparisons — two copies of one rule set is the shape
    /// under which one arm silently drifts.</para>
    /// </summary>
    /// <param name="interface1">The name of the class or interface whose interface is interface-1 (the conforming side).</param>
    /// <param name="interface2">The name of the class or interface whose interface is interface-2.</param>
    /// <summary>A rule of the conformance between interfaces as the edition in force numbers it: §2023:9.3.8.2.3 GRn, §2002:9.3.7.1.2
    /// GRn, §2014:9.3.8.1.2 GRn, <paramref name="rule"/> being
    /// the number and any sub-item letter (<c>9a</c>). Every edition from COBOL-2002 numbers the same nine conditions alike;
    /// COBOL-85 has no object orientation, so its arm is the 2023 rule.</summary>
    private static string ConformanceRule(EditionInfo edition, string rule) => edition.CiteRule(
        $"§2023:9.3.8.2.3 GR{rule}", $"§2023:9.3.8.2.3 GR{rule}", y2002: $"§2002:9.3.7.1.2 GR{rule}", y2014: $"§2014:9.3.8.1.2 GR{rule}");

    internal static IEnumerable<string> MethodConformanceMismatches(OoClassTable table, EditionInfo edition, OoMethodSymbol m1,
        OoMethodSymbol m2, string counterpart, string interface1, string interface2)
    {
        if (ReturningCircularity(table, m1, interface1, m2, interface2) is { } cerr)
            yield return $"RETURNING: {cerr} vs {counterpart}";
        foreach (var rerr in RaisingMismatches(edition, m1, m2, counterpart))
            yield return rerr;
        // A header item refused where it is written leaves no signature to compare (its report is the one).
        if (m1.Binding!.HeaderItemRefused || m2.Binding!.HeaderItemRefused) yield break;
        if (m1.Binding!.Formals.Count != m2.Binding!.Formals.Count)
        {
            yield return $"{m1.Binding!.Formals.Count} formal(s) vs {counterpart}'s "
                + $"{m2.Binding!.Formals.Count} ({ConformanceRule(edition, "1")})";
            yield break;
        }
        for (int i = 0; i < m1.Binding!.Formals.Count; i++)
        {
            if (m1.Binding!.Formals[i].ByValue != m2.Binding!.Formals[i].ByValue)
                yield return $"formal #{i + 1}: {(m1.Binding!.Formals[i].ByValue ? "BY VALUE" : "BY REFERENCE")} here but "
                    + $"{(m2.Binding!.Formals[i].ByValue ? "BY VALUE" : "BY REFERENCE")} on the corresponding parameter of "
                    + $"{counterpart} ({ConformanceRule(edition, "1")} — consistent BY REFERENCE and BY VALUE specifications)";
            // Rules 2 / 3 / 7, which the C# projection cannot check: PIC 9(4) and PIC 9(8) both cross as characters.
            if (InterfaceConformanceDifference(m1.Binding!.Formals[i].Item, m2.Binding!.Formals[i].Item, "formal parameter",
                    $"corresponding parameter of {counterpart}", edition) is { } err)
                yield return $"formal #{i + 1}: {err}";
            if (OptionalMismatch(m1.Binding!.Formals[i], m2.Binding!.Formals[i]) is { } oerr)
                yield return $"formal #{i + 1}: {oerr} vs {counterpart} ({ConformanceRule(edition, "8")})";
        }
        if ((m1.Binding!.Returning is null) != (m2.Binding!.Returning is null))
            yield return $"RETURNING presence differs from {counterpart} ({ConformanceRule(edition, "4")})";
        else if (m1.Binding!.Returning is { } r && m2.Binding!.Returning is { } pr)
        {
            if (r.Pic is { Category: PicCategory.ObjectReference } rp
                && pr.Pic is { Category: PicCategory.ObjectReference } prp)
            {
                if (ObjectRefAssignmentMismatch(table, rp, prp, SetRules(edition), activeClassSenderAdmitted: false) is { } werr)
                    // Rule 5 d) governs interface-2's ACTIVE-CLASS returning item; 5 a)–c) every other description.
                    yield return $"RETURNING: {werr} (ISO {ConformanceChapter.Of(edition).InterfaceConformance} "
                        + $"{(prp.ObjectRef is { Kind: ObjectRefKind.ActiveClass } ? "rule 5 d)" : "rules 5a/5c2")})";
            }
            else if (InterfaceConformanceDifference(r, pr, "returning item", $"returning item of {counterpart}", edition) is { } rerr)
                yield return $"RETURNING: {rerr}";
        }
    }

    /// <summary>
    /// ISO §2023:9.3.8.2.3 GR9: "If the RAISING phrase is specified in the procedure division header of the method in
    /// interface-1, the corresponding method in interface-2 specifies the RAISING phrase following these rules" —
    /// EVERY element of <paramref name="m1"/>'s phrase needs a covering element in <paramref name="m2"/>'s:
    /// <list type="bullet">
    ///   <item>a) an exception-name — "the same exception-name";</item>
    ///   <item>b) an object-class-name — "the same object-class-name or the name of a superclass of the class
    ///     identified by that object-class-name, including the FACTORY phrase if and only if the RAISING phrase in
    ///     interface-1 specifies the FACTORY phrase", or "the name of an interface implemented by the factory
    ///     object of that class" (FACTORY) / "by the instance object of that class" (no FACTORY) — implemented in
    ///     the §2023:11.8.4 GR2 sense, <see cref="ObjectReferenceFacts.ImplementsClosure"/>;</item>
    ///   <item>c) an interface-name — "the same interface-name or the name of an interface inherited by that
    ///     interface" (the INHERITS closure, §2023:9.3.10).</item>
    /// </list>
    /// The direction matters: an interface-2 RAISING phrase with nothing in interface-1 conforms (interface-1 may
    /// raise LESS). Every element holds the class or interface it was resolved to where it was written
    /// (<see cref="RaisingTarget"/>), so the phrases of two source elements, or of one and an imported method, compare by it.
    /// </summary>
    internal static IEnumerable<string> RaisingMismatches(EditionInfo edition, OoMethodSymbol m1, OoMethodSymbol m2,
        string counterpart)
    {
        foreach (var t in m1.Raising)
        {
            string? arm = t.Kind switch
            {
                RaisingTargetKind.ExceptionName => m2.Raising.Any(u => u.Kind is RaisingTargetKind.ExceptionName
                    && CobolNames.Same(u.Name, t.Name)) ? null : "a",
                RaisingTargetKind.ObjectClass => ClassRaisingCovered(t, m2.Raising) ? null : "b",
                _ => InterfaceRaisingCovered(t, m2.Raising) ? null : "c",
            };
            if (arm is null) continue;
            string need = arm switch
            {
                "a" => $"the exception-name {t.Name}",
                "b" => $"'{t.Spelled}' or a superclass of {t.Name} with the FACTORY phrase "
                    + $"{(t.Factory ? "" : "not ")}specified, or an interface implemented by the "
                    + $"{(t.Factory ? "factory" : "instance")} object of {t.Name}",
                _ => $"the interface {t.Name} or an interface it inherits",
            };
            yield return m2.Raising.Count == 0
                ? $"RAISING {t.Spelled}: {counterpart} specifies no RAISING phrase, and it shall specify {need} "
                    + $"({ConformanceRule(edition, "9" + arm)})"
                : $"RAISING {t.Spelled}: the RAISING phrase of {counterpart} "
                    + $"({string.Join(", ", m2.Raising.Select(u => u.Spelled))}) does not specify {need} "
                    + $"({ConformanceRule(edition, "9" + arm)})";
        }
    }

    /// <summary>Rule 9 b) for one object-class-name element <paramref name="t"/> of interface-1's phrase.</summary>
    private static bool ClassRaisingCovered(RaisingTarget t, IReadOnlyList<RaisingTarget> other)
    {
        var cls = t.Class!;
        foreach (var c in cls.Lineage())
            if (other.Any(u => ReferenceEquals(u.Class, c) && u.Factory == t.Factory))
                return true;
        if (cls.LineageUndecided) return true;   // it may inherit from the class, or implement the interface, the phrase lists
        var implemented = ObjectReferenceFacts.ImplementsClosure(cls, factory: t.Factory);
        return other.Any(u => u.Interface is { } listed && implemented.Any(i => ReferenceEquals(i, listed)));
    }

    /// <summary>Rule 9 c) for one interface-name element <paramref name="t"/> of interface-1's phrase.</summary>
    private static bool InterfaceRaisingCovered(RaisingTarget t, IReadOnlyList<RaisingTarget> other) =>
        t.Interface!.InheritedClosure(includeSelf: true).Any(b => other.Any(u => ReferenceEquals(u.Interface, b)));

    /// <summary>
    /// ⛔ ISO §2023:9.3.8.2.3's CLOSING SENTENCE: "If the description of the returning item of a method in
    /// interface-1 directly or indirectly references interface-2, the description of the returning item of the
    /// corresponding method in interface-2 shall not directly or indirectly reference interface-1." Null when the pair
    /// satisfies it. Nothing examined it before: a pair whose RETURNING descriptions referenced each other's interface
    /// conformed.
    /// <para>"Indirectly" is the TRANSITIVE CLOSURE (owner decision kb/Work R63 — the ordinary meaning of the text, which
    /// defines it no further) over a reference graph whose nodes are classes and interfaces (<see cref="Reaches"/>): a
    /// RETURNING item described as an object reference to Y is an edge to Y, and a class reaches the interfaces it
    /// IMPLEMENTS and the class it INHERITS. Only DISTINCT interfaces are compared ("If two interfaces are of the same
    /// interface, they conform to each other"), so a self-referencing returning type — <c>NEXT</c> returning its own
    /// class — stays legal; the walk keeps a visited set, so a cycle in the graph terminates.</para>
    /// <para>A class or an interface is a node by its NAME, the key the class table resolves both by; its instance and
    /// factory sides are walked together, the same object being reachable from either.</para>
    /// </summary>
    internal static string? ReturningCircularity(OoClassTable table, OoMethodSymbol m1, string interface1,
        OoMethodSymbol m2, string interface2)
    {
        if (CobolNames.Same(interface1, interface2)) return null;
        if (ObjectClassNames.ReturningReference(m1) is not { } r1 || ObjectClassNames.ReturningReference(m2) is not { } r2) return null;
        var names = table.Names;
        return names.ReturningReaches(r1, interface2) && names.ReturningReaches(r2, interface1)
            ? $"the returning item of this method references '{names.DisplayNameOf(interface2)}' (through '{names.DisplayNameOf(r1)}') "
              + $"and the returning item of the corresponding method references '{names.DisplayNameOf(interface1)}' (through "
              + $"'{names.DisplayNameOf(r2)}'), directly or indirectly (ISO "
              + "§2023:9.3.8.2.3: the description of the returning item of the corresponding method in interface-2 \"shall "
              + "not directly or indirectly reference interface-1\")"
            : null;
    }

    /// <summary>
    /// ISO §2023:9.3.8.2.3, the interface relation itself: "If two interfaces are of the same interface, they conform
    /// to each other. If interface-1 and interface-2 are different interfaces, interface-1 conforms to interface-2
    /// if and only if the entry conventions for interface-1 and interface-2 are the same and for every method in
    /// interface-2 there is a method in interface-1 with the same name that satisfies the following
    /// conditions" — the conditions being <see cref="MethodConformanceMismatches"/>. "Every method in" an
    /// interface includes the inherited ones (§2023:9.3.10: "The inheriting interface has all the method
    /// specifications defined for the inherited interface definition or definitions"), hence
    /// <see cref="ObjectClassNames.AllPrototypes"/> on both sides. One implementation, one entry convention
    /// (every method of the group is emitted to the same .NET calling convention), so that clause holds. Asked by
    /// GOBACK §2023:14.9.18.3 SR4b / EXIT §2023:14.9.14.3 SR5b; runs after every interface's prototype
    /// formals have bound (<c>BinderDriver</c> binds interface data before any procedure body).
    /// </summary>
    public static bool InterfaceConformsTo(OoClassTable table, EditionInfo edition, OoInterfaceSymbol interface1, OoInterfaceSymbol interface2)
    {
        if (ReferenceEquals(interface1, interface2)) return true;
        var mine = MethodRoster.Of(table.Names.AllPrototypes(interface1));   // the first declaration of a name wins
        foreach (var m2 in table.Names.AllPrototypes(interface2))
            if (mine.Find(m2.RosterKey) is not { } m1
                || MethodConformanceMismatches(table, edition, m1, m2, $"the '{interface2.DisplayName}' prototype",
                       interface1.Name, interface2.Name).Any())
                return false;
        return true;
    }

    /// <summary>⛔ ISO §2023:11.6.3 SR5 — AN INTERFACE THAT INHERITS ONE METHOD-NAME FROM SEVERAL INTERFACES CONFORMS TO ALL OF
    /// THEM: "If a given method-name is inherited from more than one interface, the method prototype in
    /// each inherited interface shall be such that this interface conforms to all inherited interfaces", with §2023:9.3.10's
    /// "The inheriting interface shall always conform to each of the inherited interfaces". The inheriting interface
    /// presents ONE method of that name (it may declare none of its own, §2023:11.7.3 SR4b), so the rule is satisfied exactly
    /// when ONE inherited prototype conforms to every other (<see cref="InheritedPrototypeMismatches"/>). The choice is a
    /// resolution fact of the class table (<see cref="OoClassTable.ResolveInheritedPrototypes"/>); this
    /// pass only REPORTS the interfaces it left with no conforming prototype, COBOL2762 on the INHERITING interface
    /// (a violation does not wait for a class to implement the interface).</summary>
    internal static void ValidateInterfaceInheritance(OoClassTable table, SourceMap sources, EditionContext edition)
    {
        foreach (var (isym, protos) in table.InheritedPrototypeConflicts)
        {
            var first = protos[0];
            var second = protos.Skip(1).First(o => InheritedPrototypeMismatches(table, edition.Edition, isym, first, o).Any());
            using var atInterface = edition.At(sources.Of(isym).interfaceName(0));
            edition.Error(DiagnosticCatalog.InterfaceInheritedPrototypesConflict,
                $"interface '{isym.DisplayName}': method '{first.Proto.DisplayName}' is inherited from interfaces "
                + $"{string.Join(", ", protos.Select(p => $"'{p.Iface.DisplayName}'"))} whose prototypes do not all conform "
                + $"to one another, so '{isym.DisplayName}' cannot conform to all inherited interfaces — "
                + $"{string.Join("; ", InheritedPrototypeMismatches(table, edition.Edition, isym, first, second))} (ISO §2023:11.6.3 SR5; §2023:9.3.10)");
        }
    }

    /// <summary>The §2023:11.6.3 SR5 comparison of two prototypes <paramref name="inheriting"/> inherits under one method-name: how
    /// <paramref name="one"/> fails to conform to <paramref name="other"/> by the §2023:9.3.8.2.3 rule set every asker shares
    /// (<see cref="MethodConformanceMismatches"/>); empty when it conforms. The resolver's choice and the report's message ask it.</summary>
    internal static IEnumerable<string> InheritedPrototypeMismatches(OoClassTable table, EditionInfo edition, OoInterfaceSymbol inheriting,
        (OoInterfaceSymbol Iface, OoMethodSymbol Proto) one, (OoInterfaceSymbol Iface, OoMethodSymbol Proto) other) =>
        MethodConformanceMismatches(table, edition, one.Proto, other.Proto, $"the '{other.Iface.DisplayName}' prototype", inheriting.Name, other.Iface.Name);

    /// <summary>⛔ THE PAIR-MODE ENTRY (OO_DESIGN D6 item 7): are <paramref name="first"/> and
    /// <paramref name="second"/> described the same, as ISO §2023:9.3.8.2.3 rules 2, 3, 6 and 7 ask of two interfaces'
    /// corresponding items? It describes both through the ONE builder (<see cref="ActivationDescriptions.Of"/>) and asks
    /// the ONE relation over the descriptions (<see cref="ActivationSignature.SignatureDifference"/>), the description
    /// identity the §2023:9.3.6 match and the activation conformance read too, so a pair-mode rule cannot mean one thing here
    /// and another there. An item with no description (a group with no crossing form, a PICTURE-less item) is the same
    /// description as nothing (<see cref="ActivationDescriptions.NoDescriptionReason"/>). Asked by every "same description"
    /// asker — <see cref="MethodConformanceMismatches"/> (override, IMPLEMENTS, interface to interface) asks it through
    /// <see cref="InterfaceConformanceDifference"/>, which adds §2023:9.3.8.2.3's alphanumeric-group equivalence and its
    /// variable-length groups' rule —
    /// <see cref="DescriptionDifference"/>, which adds the clause and the entries this does not compare, for
    /// <see cref="ValidatePropertyAccessorPairs"/> (§2023:8.4.3.9.3 SR7) and the prototype signature comparison
    /// (<see cref="PrototypeSignatures.Same"/>: §2023:13.7.3 SR2, §2023:10.6.2 SR2 / SR3, the SET pointer pairs and the signature
    /// classes of restricted prototype pointers) and the identity conversion of a variable-length MOVE's corresponding
    /// elementary tables (<c>MoveBinder.ElementMovesOf</c>). There is no <c>DataItem</c> comparator beside it.
    /// A restricted program- or function-pointer is compared by the prototype its TO phrase names, by every asker.
    /// These askers' rules list no clauses, so ALIGNED is compared at every edition
    /// (<see cref="ActivationDescriptions.Of"/>'s <c>everyClause</c>); <see cref="InterfaceConformanceDifference"/>'s rules list them.
    /// Null when the two are the same description, else the difference with the two sides named
    /// by <paramref name="firstRole"/> and <paramref name="secondRole"/>.</summary>
    public static string? SignatureDifference(DataItem first, DataItem second, string firstRole, string secondRole, EditionInfo edition)
    {
        if (ActivationDescriptions.EitherRefused(first, second)) return null;
        if (ActivationDescriptions.Of(first, classes: null) is not { } a)
            return ActivationDescriptions.NoDescriptionReason(first, firstRole);
        if (ActivationDescriptions.Of(second, classes: null) is not { } b)
            return ActivationDescriptions.NoDescriptionReason(second, secondRole);
        return ActivationSignature.SignatureDifference(a, b, ConformanceChapter.Of(edition), firstRole, secondRole, everyClause: true);
    }

    /// <summary>⛔ ARE TWO ITEMS' WHOLE DATA DESCRIPTIONS THE SAME: the question of a rule that says "the same data
    /// description" and lists no clauses (ISO §2023:8.4.3.9.3 SR7, a property's two accessors; §2023:13.7.3 SR2 and
    /// §2023:10.6.2 SR2 / SR3, a prototype's items). <see cref="SignatureDifference"/> compares the clauses §2023:9.3.8.2.3 rule 3
    /// lists, and ALIGNED. A data description also has
    /// <list type="bullet">
    /// <item>the SYNCHRONIZED clause: "If the data description of an item contains an operational sign and any form of the
    /// SYNCHRONIZED clause" (§2023:13.18.55.4), and its LEFT and RIGHT phrases are two more forms of it;</item>
    /// <item>for a group that is not a bit or national group, the subordinate entries: the SAME AS clause copies "the data
    /// description identified by data-name-1" and with it the "subordinate elements" (§2023:13.18.49.4 GR1 / GR2 a)). They are the
    /// same when their elementary items are, by position, length and clauses
    /// (<see cref="StrongTypeModel.SameElementaryLayout"/>, under the reading that compares every clause at every edition).
    /// Names are not compared, nor intermediate groups.</item>
    /// </list>
    /// A group whose items cannot be placed is compared by <see cref="SignatureDifference"/> alone here (the layout relation is
    /// false of such a group even against itself). Null when the two are the same.</summary>
    public static string? DescriptionDifference(DataItem first, DataItem second, string firstRole, string secondRole, EditionInfo edition)
    {
        if (ActivationDescriptions.EitherRefused(first, second)) return null;
        if (SignatureDifference(first, second, firstRole, secondRole, edition) is { } difference) return difference;
        if (first.IsPlainGroup && second.IsPlainGroup)
            return StrongTypeModel.SameElementaryLayout(first, second, EditionInfo.Latest)
                   || !StrongTypeModel.SameElementaryLayout(first, first, EditionInfo.Latest)
                   || !StrongTypeModel.SameElementaryLayout(second, second, EditionInfo.Latest)
                ? null
                : $"the {firstRole} ('{first.DisplayName}') and the {secondRole} ('{second.DisplayName}') are groups whose elementary items "
                  + "do not have the same positions, lengths and clauses";
        return first.Synchronized == second.Synchronized ? null
            : $"the {firstRole} ('{first.DisplayName}') is described {Spelled(first.Synchronized)} and the {secondRole} "
              + $"('{second.DisplayName}') {Spelled(second.Synchronized)}";

        static string Spelled(SynchronizedPhrase? phrase) => phrase switch
        {
            null => "without a SYNCHRONIZED clause",
            SynchronizedPhrase.Unqualified => "with SYNCHRONIZED",
            SynchronizedPhrase.Left => "with SYNCHRONIZED LEFT",
            SynchronizedPhrase.Right => "with SYNCHRONIZED RIGHT",
            _ => throw new ArgumentOutOfRangeException(nameof(phrase), phrase, "a SYNCHRONIZED form with no spelling"),
        };
    }

    /// <summary>The pair-mode relation as the conformance between two interfaces asks it (ISO §2023:9.3.8.2.3 rules 2, 3,
    /// 6 and 7 and its closing paragraphs, §2002:9.3.7.1.2): <see cref="ActivationSignature.InterfaceDifference"/> over the descriptions
    /// <see cref="ActivationDescriptions.OfInterfaceConformance"/> builds, which carry the clause's closing equivalence — "An
    /// alphanumeric group item that is not strongly typed is, for the purpose of conformance checking, considered to be
    /// equivalent to an elementary alphanumeric data item of the same length". Asked by
    /// <see cref="MethodConformanceMismatches"/> alone; every other pair-mode asker states "the same description" and reads
    /// <see cref="SignatureDifference"/>.</summary>
    internal static string? InterfaceConformanceDifference(DataItem first, DataItem second, string firstRole, string secondRole,
        EditionInfo edition)
    {
        if (ActivationDescriptions.EitherRefused(first, second)) return null;
        if (ActivationDescriptions.OfInterfaceConformance(first) is not { } a)
            return ActivationDescriptions.NoDescriptionReason(first, firstRole);
        if (ActivationDescriptions.OfInterfaceConformance(second) is not { } b)
            return ActivationDescriptions.NoDescriptionReason(second, secondRole);
        return ActivationSignature.InterfaceDifference(a, b, ConformanceChapter.Of(edition), firstRole, secondRole);
    }

    // ══ ACTIVE-CLASS — CONFORMANCE THAT DEPENDS ON HOW THE METHOD IS INVOKED ═══════════════════════
    // An ACTIVE-CLASS formal or returning item means "the class of the object the method runs on", so the standard
    // states its conformance in terms of the INVOCATION: §2023:14.8.2.3.2 rule 4 and §2023:14.8.2.3.3's ACTIVE-CLASS paragraph
    // for a formal, §2023:14.8.3.3 rule 2 for a returning item. The INVOKE binder describes that invocation ONCE as an
    // ObjectRefDescriptor — "invoked with" — the four cases §2023:14.8.3.3 rule 2 b) enumerates: a class-name is that
    // object-class-name with ONLY (1.), SELF and SUPER are ACTIVE-CLASS (2.), an object reference is its own description
    // (3./4.). The formal is not screened as a plain description (BY REFERENCE: identity; BY CONTENT:
    // SET SR14 into the formal) with the invocation unconsulted: that would refuse rule 4 b)'s ONLY argument and never
    // check rule 4 a)'s invocation condition, and send the returning item as ACTIVE-CLASS whatever the invocation.

    /// <summary>§2023:14.8.2.3.2 rule 4 a) / §2023:14.8.2.3.3 1): the method "shall be invoked with the predefined object
    /// references SELF or SUPER, or with an object reference described with the ACTIVE-CLASS phrase".</summary>
    public static bool InvokedThroughActiveClass(ObjectRefDescriptor invokedWith) =>
        invokedWith.Kind is ObjectRefKind.ActiveClass;

    /// <summary>§2023:14.8.2.3.2 rule 4 b) / §2023:14.8.2.3.3 2): the method "shall be invoked with an object-class-name or with
    /// an object reference described with an object-class-name and the ONLY phrase" — which class is
    /// <paramref name="invokedWith"/>'s name.</summary>
    public static bool InvokedThroughOnlyClass(ObjectRefDescriptor invokedWith) =>
        invokedWith is { Kind: ObjectRefKind.ObjectClass, Only: true };

    /// <summary>ISO §2023:14.8.2.3.2 rule 4 (BY REFERENCE) and §2023:14.8.2.3.3's ACTIVE-CLASS paragraph (BY CONTENT / BY
    /// VALUE) for an argument DESCRIPTION <paramref name="arg"/> meeting an ACTIVE-CLASS <paramref name="formal"/> of a
    /// method invoked with <paramref name="invokedWith"/>. Null when one of the two alternatives holds.
    /// <list type="bullet">
    ///   <item>BY REFERENCE a) — "an object reference described with the ACTIVE-CLASS phrase, where the presence or
    ///     absence of the FACTORY phrase is the same as in the formal parameter", invoked with SELF, SUPER or an
    ///     ACTIVE-CLASS reference; b) — "an object reference described with an object-class-name and the ONLY phrase"
    ///     with the formal's FACTORY presence, "and the method to be activated shall be invoked with that
    ///     object-class-name or with an object reference described with that object-class-name and the ONLY
    ///     phrase".</item>
    ///   <item>BY CONTENT 1) — invoked through ACTIVE-CLASS, and a SET of the argument into an ACTIVE-CLASS receiver
    ///     with the formal's FACTORY presence is valid (§2023:14.9.39.3 SR14); 2) — invoked through an object-class-name
    ///     (ONLY), and a SET of the argument into "an object reference described with that object-class-name and the
    ///     ONLY phrase" with the formal's FACTORY presence is valid (SR12 a)1.).</item>
    /// </list>
    /// <paramref name="table"/> null means no class table in the group, where no SET rule is checked (the
    /// <see cref="ObjectRefAssignmentMismatch(OoClassTable?, PicInfo, PicInfo, bool)"/> convention).</summary>
    public static string? ActiveClassFormalMismatch(OoClassTable? table, ObjectRefDescriptor formal,
        ObjectRefDescriptor arg, ObjectRefDescriptor invokedWith, bool byReference, string setRules,
        WiseOwl.Cobol.Runtime.ConformanceClauses clauses)
    {
        string factory = formal.Factory ? "with" : "without";
        string classWord = ObjectReferenceSet.ClassNameWord(setRules), aClassWord = (classWord[0] is 'o' ? "an " : "a ") + classWord;
        if (byReference)
        {
            if (arg.Kind is ObjectRefKind.ActiveClass && arg.Factory == formal.Factory
                && InvokedThroughActiveClass(invokedWith))
                return null;
            if (arg is { Kind: ObjectRefKind.ObjectClass, Only: true } && arg.Factory == formal.Factory
                && InvokedThroughOnlyClass(invokedWith)
                // A parameter-name may be substituted by that very class (§2023:9.3.8.2.4).
                && (arg.Formal || CobolNames.Same(arg.Name, invokedWith.Name)))
                return null;
            return $"the formal parameter is described ACTIVE-CLASS ({factory} FACTORY) and the argument is "
                + $"{arg.Spelled}, invoked with {invokedWith.Spelled} — BY REFERENCE the argument shall be a) an "
                + $"ACTIVE-CLASS reference {factory} FACTORY, with the method invoked with SELF, SUPER or an "
                + $"ACTIVE-CLASS reference, or b) described with {aClassWord} and ONLY, {factory} FACTORY, with "
                + $"the method invoked with that {classWord} or a reference described with it and ONLY "
                + $"(ISO {clauses.ByReference} rule 4)";
        }
        string? why1 = !InvokedThroughActiveClass(invokedWith)
            ? "the method is not invoked with SELF, SUPER or an ACTIVE-CLASS reference"
            : table is null ? null
            : ObjectRefAssignmentMismatch(table, arg, ObjectRefDescriptor.ActiveClass(formal.Name, formal.Factory), setRules);
        if (why1 is null) return null;
        string? why2 = !InvokedThroughOnlyClass(invokedWith)
            ? $"the method is not invoked with {aClassWord} or a reference described with one and ONLY"
            : table is null ? null
            : ObjectRefAssignmentMismatch(table, arg,
                ObjectRefDescriptor.ObjectClass(invokedWith.Name!, formal.Factory, only: true), setRules);
        if (why2 is null) return null;
        return $"the formal parameter is described ACTIVE-CLASS ({factory} FACTORY) and the argument is "
            + $"{arg.Spelled}, invoked with {invokedWith.Spelled} — neither alternative holds: 1) {why1}; "
            + $"2) {why2} (ISO {clauses.ByContent})";
    }

    /// <summary>ISO §2023:14.8.3.3 rule 2 — the SENDING operand of a returning item's delivery. A returning item not
    /// described ACTIVE-CLASS sends itself (rule 1). One described ACTIVE-CLASS sends "an object reference described
    /// as follows" (rule 2 b)): 1. invoked with an object-class-name — "that same object-class-name and an ONLY
    /// phrase"; 2. with SELF or SUPER — "an ACTIVE-CLASS phrase"; 3. with a reference described with an
    /// interface-name — "a universal object reference"; 4. with any other object reference — "the same description as
    /// that object reference"; and "the presence or absence of the FACTORY phrase is the same as in the returning item
    /// of the activated element". <paramref name="invokedWith"/> already maps 1. and 2. (<see cref="InvokedThroughActiveClass"/>).</summary>
    public static ObjectRefDescriptor ReturningSender(ObjectRefDescriptor returning, ObjectRefDescriptor invokedWith) =>
        returning.Kind is not ObjectRefKind.ActiveClass ? returning
        : invokedWith.Kind is ObjectRefKind.ObjectClass or ObjectRefKind.ActiveClass
            ? invokedWith with { Factory = returning.Factory }
            : ObjectRefDescriptor.Universal;

    /// <summary>ISO §2023:14.8.2.3.3 for an OBJECT-REFERENCE argument BY CONTENT / BY VALUE into an object-reference formal —
    /// the one pair the activation entry (<c>ParameterConformance.ContentConformanceReason</c>) does not ask the run-time
    /// relation of, because its answer reads the class table AS A PAIR (<see cref="ObjectReferenceFacts.SetOperands"/>) and, for an
    /// ACTIVE-CLASS formal, how the method is invoked. "If the formal parameter is of class pointer or an object reference
    /// described without the ACTIVE-CLASS phrase, the conformance rules shall be the same as if a SET statement were
    /// performed in the activating runtime element with the argument as the sending operand and the corresponding formal
    /// parameter as the receiving operand" (<see cref="ObjectRefAssignmentMismatch(OoClassTable?, PicInfo, PicInfo, bool)"/>);
    /// an ACTIVE-CLASS formal takes one of the two alternatives, each a condition on the invocation AND a SET
    /// (<see cref="ActiveClassFormalMismatch"/>; <paramref name="invokedWith"/> is null for a CALL, whose formals are never
    /// ACTIVE-CLASS). Null when conformant.</summary>
    public static string? ObjectReferenceContentMismatch(OoClassTable? classes, PicInfo formal, PicInfo argument,
        ObjectRefDescriptor? invokedWith, string setRules, WiseOwl.Cobol.Runtime.ConformanceClauses clauses) =>
        formal.ObjectRef is { Kind: ObjectRefKind.ActiveClass } activeClass && invokedWith is { } invocation
            ? ActiveClassFormalMismatch(classes, activeClass, argument.ObjectRef ?? ObjectRefDescriptor.Universal, invocation,
                byReference: false, setRules, clauses)
            : ObjectRefAssignmentMismatch(classes, argument, formal, setRules);


    /// <summary>
    /// ⛔ ISO §2023:14.9.39.3 SR8 / SR10 / SR12 / SR14 (SET Format 5) for a pair of object-reference descriptions this
    /// compilation can see — a SET, §2023:14.8.3.3 rule 1 (RETURNING delivery follows the SET rules), §2023:14.8.2.3.3 (BY CONTENT
    /// object-reference arguments) and §2023:9.3.8.2.3 GR5 (covariant override / implements RETURNING). The table itself
    /// is the runtime's <see cref="ObjectReferenceSet.Refusal"/>, the ONE copy the run time asks too for the pairs no
    /// single compilation sees (§2023:9.3.6 match rule 6 across a universal invocation, a CALL located at run time);
    /// this resolves each description's class facts through the group's class table
    /// (<see cref="ObjectReferenceFacts.SetOperand"/>) and asks it.
    /// <para><paramref name="activeClassSenderAdmitted"/> false is §2023:9.3.8.2.3 GR5's reading, which enumerates no
    /// ACTIVE-CLASS sender into an interface-typed or class-typed receiver (see <see cref="ObjectReferenceSet"/>).</para>
    /// <para>Null-tolerant on <paramref name="table"/> (no class table in the group ⇒ no OO checking — preserving the
    /// former <c>OoClasses?.</c> call shape). Returns null when the pair conforms, else the clause it violated.</para>
    /// </summary>
    public static string? ObjectRefAssignmentMismatch(OoClassTable? table, PicInfo sender, PicInfo receiver, string setRules,
        bool activeClassSenderAdmitted = true)
        => table is null ? null
            : ObjectRefAssignmentMismatch(table, sender.ObjectRef ?? ObjectRefDescriptor.Universal,
                receiver.ObjectRef ?? ObjectRefDescriptor.Universal, setRules, activeClassSenderAdmitted);

    /// <summary>The descriptor-level form of <see cref="ObjectRefAssignmentMismatch(OoClassTable?, PicInfo,
    /// PicInfo, bool)"/>.</summary>
    public static string? ObjectRefAssignmentMismatch(OoClassTable table, ObjectRefDescriptor send,
        ObjectRefDescriptor recv, string setRules, bool activeClassSenderAdmitted = true)
    {
        // A formal side stands for the actual most favourable to the pair (ObjectReferenceFacts.SetOperands).
        var (s, r) = ObjectReferenceFacts.SetOperands(table, send, recv);
        return ObjectReferenceSet.Refusal(s, r, setRules, activeClassSenderAdmitted) is { } refusal && !Undecided(table, send, recv) ? refusal : null;
    }

    /// <summary>Can the relation of two object references not be told because a name one of them rests on was refused? The class or interface a
    /// USAGE clause names is not defined (COBOL0813), or the sender's class or interface inherits from one that is not
    /// (<see cref="OoClassSymbol.LineageUndecided"/>), which may be the receiver's or implement it.</summary>
    private static bool Undecided(OoClassTable table, ObjectRefDescriptor send, ObjectRefDescriptor recv)
    {
        if (send.NameRefused || recv.NameRefused) return true;
        return send.Kind is ObjectRefKind.Interface ? table.Names.InterfaceOf(send) is { ClosureUndecided: true }
            : table.Names.ClassOf(send) is { LineageUndecided: true };
    }

    /// <summary>
    /// Which §2023:14.9.39.3 syntax rule governs a SET format-5 statement whose sender is <b>object-class-name-1</b>
    /// (a class NAME, not identifier-4), given the RECEIVER's §2023:13.18.60.2 kind. Every one of those rules names
    /// the receiver's description in its own precondition, so the answer is read off the receiver and never
    /// hard-coded:
    /// <list type="bullet">
    ///   <item><b>interface-name receiver</b> — SR11: "If object-class-name-1 is specified and the data item
    ///     referenced by identifier-3 is described with an interface-name that identifies the interface int-1,
    ///     the factory object of object-class-name-1 shall be described with an IMPLEMENTS clause that
    ///     references int-1."</item>
    ///   <item><b>object-class-name receiver</b> — SR13: "If object-class-name-1 is specified and the data item
    ///     referenced by identifier-3 is described with an object-class-name, the data item shall be described
    ///     with the FACTORY phrase…".</item>
    ///   <item><b>ACTIVE-CLASS receiver</b> — SR14, whose closed list of senders ("the data item referenced by
    ///     identifier-4 shall be one of the following") is an ACTIVE-CLASS reference, SELF and NULL: a class
    ///     name is in none of them.</item>
    ///   <item><b>universal receiver</b> — SR8 only, which constrains nothing; the table returns null and this
    ///     label is never rendered.</item>
    /// </list>
    /// <para>⚠ The SET site does not print "(ISO §2023:14.9.39.3 SR13)" for ALL FOUR: a program
    /// refused under SR11 or SR14 would be told it had broken a rule whose own precondition is false for it, and
    /// the sender's identity, which is §2023:14.9.39.4 GR10, would be attributed to SR13 as well.</para>
    /// </summary>
    public static string ClassNameSenderRule(ObjectRefKind receiverKind, EditionInfo edition) => receiverKind switch
    {
        ObjectRefKind.Interface => EditionInfo.Designated($"{SetRules(edition)} SR11"),
        ObjectRefKind.ObjectClass => EditionInfo.Designated($"{SetRules(edition)} SR13"),
        ObjectRefKind.ActiveClass => EditionInfo.Designated($"{SetRules(edition)} SR14"),
        _ => EditionInfo.Designated($"{SetRules(edition)} SR8"),
    };

    /// <summary>Why <c>SET … TO object-class-name-1</c> is refused for a receiver described <paramref name="receiver"/>, in the
    /// words of the rule that governs it (<see cref="ClassNameSenderRule"/>); null when the pair conforms. The relation is the
    /// one table's (<see cref="ObjectRefAssignmentMismatch(OoClassTable, ObjectRefDescriptor, ObjectRefDescriptor, string, bool)"/>)
    /// asked of the factory object's description, but the table's reasons cite SR10 and SR12, whose precondition is an
    /// identifier-4 this statement does not have. §2002:14.8.35.2 SR13 has no item for an ONLY receiver: there the objects
    /// the receiver may hold (the USAGE clause) decide.</summary>
    public static string? ClassNameSenderMismatch(OoClassTable table, ObjectRefDescriptor sender, string senderName,
        ObjectRefDescriptor receiver, EditionInfo edition)
    {
        if (ObjectRefAssignmentMismatch(table, sender, receiver, SetRules(edition)) is null) return null;
        string rule = ClassNameSenderRule(receiver.Kind, edition);
        return receiver switch
        {
            { Kind: ObjectRefKind.Interface } =>
                $"the factory object of class '{senderName}' shall be described with an IMPLEMENTS clause that references "
                + $"interface '{receiver.Written}' ({rule})",
            { Kind: ObjectRefKind.ObjectClass, Factory: false } =>
                $"the receiver shall be described with the FACTORY phrase ({rule})",
            { Kind: ObjectRefKind.ObjectClass, Only: true } =>
                $"the receiver is described with the ONLY phrase, so the class named shall be '{receiver.Written}' "
                + $"({edition.CiteRuleFrom2002("§2002:13.16.58.3 GR14d2", "§2023:14.9.39.3 SR13a", y2014: "§2014:14.9.35.2 SR13a")})",
            { Kind: ObjectRefKind.ObjectClass } =>
                $"class '{senderName}' is not '{receiver.Written}' or one of its subclasses "
                + $"({edition.CiteRuleFrom2002("§2002:14.8.35.2 SR13", "§2023:14.9.39.3 SR13b", y2014: "§2014:14.9.35.2 SR13b")})",
            _ => "the receiver is described with the ACTIVE-CLASS phrase, which takes an ACTIVE-CLASS reference, SELF or NULL, "
                + $"not a class name ({rule})",
        };
    }

    /// <summary>The SET statement's syntax-rules clause as the edition in force numbers it: §2023:14.9.39.3,
    /// §2014:14.9.35.2, §2002:14.8.35.2, whose rules SR8 to SR14 and their items are numbered alike. COBOL-85 has no object
    /// reference; its 2002 number stands there.</summary>
    public static string SetRules(EditionInfo edition) =>
        edition.CiteFrom2002(ObjectReferenceSet.Rules2002, ObjectReferenceSet.Rules2023, ObjectReferenceSet.Rules2014);
}
