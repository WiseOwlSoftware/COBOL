// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Compiler.Oo;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Expressions;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

using Core = CobolParserCore;
using CobolNames = WiseOwl.Cobol.Runtime.CobolNames;

/// <summary>The INVOKE statement (ISO §2023:14.9.23): what its receiver is — a class-name, an object reference, SELF, SUPER, NULL, a universal
/// reference — and so where its method is searched. An inline invocation (§2023:8.4.3.4.4 GR1) takes the same dispatch
/// (<see cref="OoBindByReceiver"/>).</summary>
internal sealed class InvokeBinder(BinderContext ctx, StatementBindContext host)
{
    // ── INVOKE (ISO §2023:14.9.23; deep-dive D5) ─────────────────────────────────────────────────────────────────

    /// <summary>Bind one INVOKE: resolve the receiver (identifier-1 first, class-name-1 second — a data-name
    /// shadows a class-name at reference resolution), the LITERAL method name, and the call form against the
    /// pass-1 symbol table. Part-2 spine scope: <c>Class "NEW" RETURNING obj</c> and the no-arg instance call
    /// are LIVE; SELF/SUPER (slice 3b), factory calls (§2023:11.4 slice), USING/RETURNING marshaling (slice 2),
    /// universal/dynamic dispatch (D10 wave) stage loud.</summary>
    public BoundStatement OoBindInvoke(Core.InvokeStatementContext inv)
    {
        // The INVOKE statement's own reading of the ONE invocation site (InvocationSite):
        // its USING arguments and its written RETURNING identifier. §2023:8.4.3.4.4 GR1 defines the inline form
        // as the equivalent INVOKE, so both syntaxes reach this same resolution and the same §2023:14.8 checks.
        ctx.Refs.Subscripts.ReadList(inv.invokeUsing);   // a '(' no table owns begins the next argument
        var site = InvocationSite.OfInvokeStatement(inv);
        // §2023:14.9.23.3 SR9 — "Identifier-3 shall be an address-identifier or shall reference a data item defined in the
        // file, working-storage, local-storage, or linkage section": BY REFERENCE NULL is neither, refused by THAT rule
        // (it drew the §2023:8.9 reserved-word diagnostic through `dataReference`) — CallBinder's SR3 arm is the twin.
        // BY CONTENT / BY VALUE NULL are the §2023:8.4.3.10.3 SR1a method-invocation argument.
        // Every other identifier-3 BY REFERENCE is a RECEIVING operand (§2023:14.9.23.3 SR20: "If identifier-3 does not
        // reference an address-identifier, identifier-3 is a receiving operand"), so SELF, SUPER or an object-view written
        // there is refused by its own §2023:8.4.3 rule at the receiving chokepoint.
        foreach (var a in inv.invokeUsing()?.invokeArgument() ?? [])
        {
            if (a.predefinedNull() is not null)
                return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.InvokeOperandSection,
                    $"INVOKE USING BY REFERENCE NULL: {EditionInfo.Designated(StorageSectionRule.InvokeUsing(ctx.Edition.Edition).Clause)} — identifier-3 \"shall be an address-identifier "
                    + $"or shall reference {StorageSectionRule.InvokeUsing(ctx.Edition.Edition).Sections}\", and the predefined NULL ({ctx.Edition.Edition.CiteFrom2002("§2002:8.4.2.7", "§2023:8.4.3.7", y2014: "§2014:8.4.2.7")} / {ctx.Edition.Edition.CiteFrom2002("§2002:8.4.2.10", "§2023:8.4.3.10", y2014: "§2014:8.4.2.10")}) is neither; pass it BY CONTENT or BY VALUE");
            if (a.receivingIdentifier() is { } byRef && byRef.dataReference() is null)
            {
                _ = host.Receiving.ResolveReceiving(byRef);
                return BoundRejected.Reported(ctx.Edition);
            }
        }
        // identifier-4 receives the result: an identifier format that is never a receiving operand (an object-view,
        // SELF, SUPER, NULL) is refused by its own rule at the receiving chokepoint, and the
        // statement with it, before any receiver or method is resolved.
        if (inv.invokeReturning()?.receivingIdentifier() is { } returning && returning.dataReference() is null)
        {
            _ = host.Receiving.ResolveReceiving(returning);
            return BoundRejected.Reported(ctx.Edition);
        }
        // INVOKE (§2023:14.9.23, OO) is a COBOL-2002 introduction; the edition gate fires on RECOGNITION in the
        // VersionConformancePass parse arm (VisitInvokeStatement), never on the BoundInvoke node this method
        // builds. Keying on the node would be wrong BOTH ways: an INVOKE whose target
        // resolves to neither a data item nor a class returns COBOL0823 before any node exists (so a
        // below-2002 INVOKE named no edition at all), and BoundInvoke is equally the bound form of a synthesized
        // property get/set and of NEW / SELF-NEW, none of which is "the INVOKE statement".
        var target = inv.invokeTarget().objectReference();
        using var atReceiver = ctx.Edition.At(target);
        // identifier-1 written as a function-identifier or an inline invocation: bound ONCE, here, to
        // the temporary item it references, which then IS the receiver — a typed one through the instance path, a
        // universal one through the dynamic path, exactly as a data-name receiver of the same description.
        Place? computedReceiver = null;
        if (host.OoIdentifier.OoBindComputedObjectReference(target) is { } computed
            && (computedReceiver = host.OoIdentifier.OoObjectReferenceTemporary(computed, target, WrittenSource.Of(target), DiagnosticCatalog.InvokeReceiverNotObjectReference.Code,
                "identifier-1 shall be an object reference (ISO §2023:14.9.23.3 SR1)")) is null)
            return BoundRejected.Reported(ctx.Edition);
        // The plain term — null for an inline invocation or an object-view, both of which are computed above.
        var atom = target.objectReferenceAtom()?.objectReferenceTerm();

        // The method selector: an alphanumeric/national literal binds statically (§2023:14.9.23.3 SR2);
        // identifier-2 (a method name held in a data item) is legal ONLY through a UNIVERSAL receiver
        // (§2023:14.9.23.3 SR7) — the D10 dynamic path. A constant-name is literal-1, never
        // identifier-2: it "may be used anywhere that a format specifies a literal" (§2023:13.10.3 SR2), so it is asked of
        // the ONE literal-alias resolution BEFORE the identifier-2 arm (`INVOKE C K` must not draw SR3's
        // COBOL0866 as though K were a data item).
        var identifier2 = inv.invokeMethodName().sendingIdentifier();
        var methodRef = identifier2?.dataReference();
        var methodAlias = methodRef is null ? null : host.Literal.LiteralAliasOf(methodRef);
        if (methodAlias is null && identifier2 is not null)
        {
            // §2023:14.9.23.3 SR3: "If object-class-name-1 is specified, literal-1 shall be specified" — asked BEFORE the
            // receiver resolves as identifier-1, because a class-name is not a data item and resolving it as one
            // drew the resolver's false "is not defined". A data-name shadows a class-name, so the
            // class-name reading is taken only for a name that is not a data item (the OoBindByReceiver partition).
            // A parameter-name declared CLASS is an object-class-name in every expansion (§2023:11.3.4 GR6), so SR3 holds for
            // it in the definition bound as itself too.
            if (computedReceiver is null && atom?.dataReference() is { } cref && ctx.Refs.NamedItem(cref) is null
                && host.OoClasses?.Names.Lookup(cref, cref, OoNameWant.Class) is { Class: not null } or { IsFormal: true })
                return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.InvokeUniversalReferenceRule,
                    $"INVOKE {WrittenSource.Of(cref)} {WrittenSource.Of(identifier2)}: when {host.InvokeOperand.ClassOperand} is specified, literal-1 "
                    + $"shall be specified (ISO {host.InvokeOperand.InvokeSyntaxRule("SR3")}) — identifier-2 may be specified only when identifier-1 "
                    + "is a universal object reference (SR7)");
            // a reference that did not resolve is the resolver's diagnostic, never SR7's.
            Place? urecv = computedReceiver;
            if (urecv is null && atom?.dataReference() is { } uref
                && (urecv = host.Operand.ResolveSending(uref).PlaceOrReported(ctx.Edition)) is null)
                return BoundRejected.Reported(ctx.Edition);
            if (urecv?.Item.Pic is not { Category: PicCategory.ObjectReference, ObjectRef.IsUniversal: true })
            {
                return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.InvokeUniversalReferenceRule,
                    "INVOKE: identifier-2 (a method name held in a data item) is permitted only when "
                    + "identifier-1 is a UNIVERSAL object reference (ISO §2023:14.9.23.3 SR7)");
            }
            // The resolver reported (or, for a deferred shape, PlaceOrReported reported) why it did not resolve —
            // a second "not resolvable to storage" error on top named no rule.
            // identifier-2 may reference a temporary item: a function's or a method's result that holds the name.
            var temporary = host.SendingId.Temporary(identifier2, "INVOKE");
            if (temporary is BoundOperandError || temporary is null && methodRef is null) return BoundRejected.Reported(ctx.Edition);
            string? computedName = null;
            Place? msrc = null;
            if (temporary is not null) (computedName, msrc) = host.SendingId.NameOf(temporary, "invokename");
            else if ((msrc = host.Operand.ResolveSending(methodRef!).PlaceOrReported(ctx.Edition)) is null)
                return BoundRejected.Reported(ctx.Edition);
            // §2023:14.9.23.3 SR8: "Identifier-2 shall reference an alphanumeric or national data item" — a CATEGORY
            // rule (§2023:8.5.2.1), asked of the ONE category screen: an alphanumeric group is "class and
            // category alphanumeric" and a national group national, while alphabetic, the two edited categories,
            // a bit group, a strongly-typed group and a variable-length group (§2023:8.5.1.12.1 "not equivalent to an
            // alphanumeric data item") are none of them; a reference-modified view takes §2023:8.4.3.3.4 GR6's category.
            // The run-time selector (CobolObject.NormalizeMethodName) takes the item's character value whichever of
            // the two classes it is.
            if (computedName is null && (msrc is null || !ItemCategory.IsAlphanumericOrNational(msrc, ctx.Edition.Edition)))
            {
                using var atName = ctx.Edition.At(identifier2);
                return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.InvokeUniversalReferenceRule,
                    $"INVOKE: identifier-2 ('{WrittenSource.Of(identifier2)}') shall reference an alphanumeric or national data "
                    + "item (ISO §2023:14.9.23.3 SR8)");
            }
            return host.UniversalInvoke.OoBindUniversalInvoke(site, urecv!, methodLiteral: computedName, methodSource: msrc);
        }
        string? methodName = methodAlias is { } alias ? host.InvokeOperand.OoMethodNameOf(alias) : host.InvokeOperand.OoMethodNameOf(inv.invokeMethodName().literal());
        if (methodName is null)
        {
            return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.InvokeMethodNameInvalid,
                "INVOKE: literal-1 (the method name) shall be of class alphanumeric or national "
                + $"(ISO {host.InvokeOperand.InvokeSyntaxRule("SR2")})");
        }
        if (methodName.Length == 0)
        {
            return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.InvokeMethodNameInvalid,
                $"INVOKE: literal-1 shall not be a zero-length literal ("
                // COBOL-2002's SR2 does not say it: the literal's own rule forbids a zero-length literal there.
                + ctx.Edition.Edition.CiteRuleFrom2002("§2002:8.3.1.2.1.2 SR1", "§2023:14.9.23.3 SR2", y2014: "§2014:14.9.22.2 SR2") + ")");
        }

        // ⛔ THE RECEIVER DISPATCH IS SHARED WITH THE INLINE FORM: §2023:8.4.3.4.4 GR1 says an
        // inline method invocation IS one of the four INVOKE statements it lists, so `O :: "M"` and
        // `INVOKE O "M"` shall not be able to resolve a receiver, a roster or a method differently.
        return computedReceiver is { } temp
            ? OoBindInstanceInvoke(site, temp, methodName, WrittenSource.Of(target))
            : OoBindByReceiver(site, atom!, methodName);
    }

    /// <summary>Resolve an invocation's RECEIVER and dispatch to the roster it selects — the shared tail of
    /// the INVOKE statement (§2023:14.9.23.2 <c>{identifier-1 | class-name-1}</c>) and of the §2023:8.4.3.4.2 inline
    /// form's <c>{object-class-name-1 | identifier-1}</c>, which are the SAME operand: §2023:8.4.3.4.4 GR1 defines
    /// the inline form as one of the INVOKE statements it writes out, and §2023:8.4.3.4.3 SR3 requires that INVOKE
    /// to be valid by §2023:14.9.23's own syntax rules. One activation mechanism, never a second.</summary>
    internal BoundStatement OoBindByReceiver(InvocationSite site, Core.ObjectReferenceTermContext target,
                                            string methodName)
    {
        // The written method name is FORMED once, here, where both invocation spellings meet: leading and trailing
        // spaces are not part of an externalized name (DOC-A.1-68; the one rule, WiseOwl.Cobol.Runtime.ExternalizedNames),
        // so `INVOKE O " GET "` names the method `METHOD-ID. GET` names, by the typed and the universal path alike.
        methodName = WiseOwl.Cobol.Runtime.ExternalizedNames.Form(methodName);
        // `object-class-name-1 OF SUPER` is a word chain (`name OF SUPER`) that the resolver reads as the qualified SUPER
        // exactly when the name is a class-name (otherwise it is the property of SUPER, an ordinary
        // receiver resolved below); a bare SELF or SUPER is the `selfAndSuper` term.
        Core.CobolWordContext? superQualifier = target.dataReference() is { } qref ? ctx.Refs.ObjectProperties.QualifiedSuperClass(qref) : null;
        if (target.selfAndSuper() is not null || superQualifier is not null)
        {
            // Slice 3b — §2023:8.4.3.8: SELF/SUPER are the predefined object references of the CURRENT method's
            // object; legal only within a method body.
            bool isSuper = superQualifier is not null || target.selfAndSuper()!.SUPER() is not null;
            // The word's own token: the bare SELF / SUPER term, or the SUPER that ends `object-class-name-1 OF SUPER`.
            var word = target.selfAndSuper()?.Start ?? target.dataReference()!.dataReferenceSuffix()[0].propertyObject().SUPER().Symbol;
            if (host.PredefinedObject.OoPredefinedSearchRoot(isSuper, word, superQualifier, "INVOKE") is not { } root)
                return BoundRejected.Reported(ctx.Edition);
            var (cur, searchRoot) = root;
            string predefined = superQualifier is not null ? $"{WrittenSource.Of(superQualifier)} OF SUPER" : isSuper ? "SUPER" : "SELF";
            // SUPER over a formal superclass: the search starts in the actual (§2023:8.4.3.8.4 GR3).
            if (searchRoot is null) return OoBindDeferredInvoke(site, $"INVOKE {predefined} \"{methodName}\"");
            // Roster selection by CONTEXT (§2023:14.9.23.3 SR4f/g/h/i): a factory method's SELF/SUPER resolve
            // over the FACTORY interface; an instance method's over the instance interface.
            var search = new MethodSearchBinder.MethodSearch(searchRoot, null, host.OoInFactory, cur);
            var sm = MethodRoster.Of(searchRoot, host.OoInFactory).Find(new ExternalizedMethodName(methodName));
            // Not in the definition bound as itself, nor in a written superclass: the method may be the formal
            // superclass's, which each expansion's actual decides (§2023:9.3.9, §2023:9.3.8.2.4).
            if (sm is null && cur.FormalBaseName is not null)
                return OoBindDeferredInvoke(site, $"INVOKE {predefined} \"{methodName}\"");
            if (sm is null && ctx.Edition.NoteCauseReportedAtEntry(searchRoot)) return BoundRejected.Reported(ctx.Edition);
            // SR4 h) and i) name every inherited class, and object-class-name-1 only limits the search (§2023:8.4.3.8.4 GR4).
            if (sm is null && isSuper && MethodRoster.InSuperclassOf(cur, host.OoInFactory, new ExternalizedMethodName(methodName)) is { } other)
            {
                sm = other.Method;
                search = search with { Class = other.Class, NotLocated = host.MethodSearch.WarnMethodOfAnotherSuperclass($"INVOKE {predefined} \"{methodName}\"", searchRoot, other.Class) };
            }
            if (sm is null && isSuper && ctx.Edition.NoteCauseReportedAtEntry(cur.Superclasses)) return BoundRejected.Reported(ctx.Edition);
            if (sm is null)
            {
                // §2023:14.9.23.3 SR4 f)–i): SELF or SUPER × a factory or an instance method — the same two facts the
                // roster selection above used, so the printed rule is derived, never chosen per arm.
                (string letter, string whose) = (isSuper, host.OoInFactory) switch
                {
                    (false, true) => ("SR4f", "factory interface of the class containing the INVOKE statement"),
                    (false, false) => ("SR4g", "instance interface of the class containing the INVOKE statement"),
                    (true, true) => ("SR4h", "factory interface of a class inherited by the class containing the INVOKE statement"),
                    (true, false) => ("SR4i", "instance interface of a class inherited by the class containing the INVOKE statement"),
                };
                string selfRule = $"{host.InvokeOperand.InvokeSyntaxRule(letter)} — literal-1 shall be the name of a method contained in the {whose}";
                if (host.OoInFactory && IsStandardNew(methodName))
                    return NewWithoutBase($"INVOKE {predefined} \"{methodName}\"", searchRoot,
                        selfRule);
                return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.InvokeMethodNotDefined,
                    $"INVOKE {predefined} \"{methodName}\": class '{searchRoot.DisplayName}' (and "
                    + $"its inheritance chain) does not define a{(host.OoInFactory ? " factory" : "n instance")} "
                    + "method named '" + methodName + $"' ({EditionInfo.Designated(selfRule)})");
            }
            // An unqualified SUPER is GR3's search on the runtime class, a qualified one GR4's on object-class-name-1 (§2023:8.4.3.8.4).
            var selfForm = !isSuper ? InvokeForm.Self : superQualifier is null ? InvokeForm.Super : InvokeForm.SuperOf;
            // §2023:14.8.3.3 rule 2 b) 2.: a method invoked with SELF or SUPER is invoked through ACTIVE-CLASS — the
            // description every invocation-dependent conformance rule reads (OoConformance.InvokedThroughActiveClass).
            var selfView = cur.ActiveClass(factory: false);
            // A method of the standard class BASE through SELF/SUPER runs on the current object, whose class is the containing class
            // or a subclass of it: exactly the §2023:13.18.60.2 ACTIVE-CLASS description, and exactly what §2023:16.2's `active-class`
            // returning items mean. So New in a factory method creates the ACTIVE class (§2023:16.2.1.2 GR1 through the polymorphic factory,
            // SR4 f); SUPER restricts the SEARCH (§2023:8.4.3.8.4 GR3), and the method found is still BASE's, running on the same object.
            return host.MethodSearch.OoBindSearchedInvoke(site, sm, search, selfForm, null, selfView);
        }
        // The predefined NULL, the one term left (a function-identifier was bound as a computed receiver): the INVOKE
        // statement's alone, because the inline form refuses it before it gets here (§2023:8.4.3.4.3 SR2).
        if (target.dataReference() is not { } dref)
        {
            System.Diagnostics.Debug.Assert(target.predefinedNull() is not null && !site.ReturningImplicit,
                "a receiver term other than NULL, or an inline NULL receiver, reached the NULL arm");
            return OoBindNullInvoke(site);
        }

        // identifier-1 vs class-name-1 (§2023:14.9.23.2): resolve as a data item first (a data-name shadows);
        // an unresolved SIMPLE name is then a class-name candidate in the pass-1 table — a LEGAL alternative,
        // so this is a Probe; the else-tail below reports when NEITHER reading holds (R30).
        // ⛔ Probe to DISCRIMINATE, RESOLVE to commit: a probe is unscreened, so its Place must
        // never enter the bound tree — the receiver's subscripts would bypass every position screen.
        if (ctx.Refs.NamedItem(dref) is not null)
            // Discriminated as identifier-1: the committed answer decides, never the class-name reading.
            return host.Operand.ResolveSending(dref) is var ra && ra.Place is { } receiver
                ? OoBindInstanceInvoke(site, receiver, methodName) : ra.Refusal(ctx.Edition);
        // The class-name-1 alternative is scoped by §2023:8.4.6.4 to the names this SOURCE ELEMENT may reference,
        // so the partition asks the ONE funnel (not `OoClasses.Find`, which asks the whole group).
        var named = host.OoClasses?.Names.Lookup(dref, dref, OoNameWant.Class) ?? default;
        if (named.Class is { } cls)
            return OoBindClassInvoke(site, cls, methodName);
        // A parameter-name declared CLASS, as class-name-1 (§2023:11.3.4 GR6): the factory interface SR3 searches is the
        // actual's, so the method is selected in each expansion (§2023:9.3.8.2.4).
        if (named.IsFormal)
            return OoBindDeferredInvoke(site, $"INVOKE {WrittenSource.Of(dref)} \"{methodName}\"");
        // A parameterized class the REPOSITORY lists without EXPANDS is a class name this element may not reference outside
        // the REPOSITORY paragraph: say THAT ground, as the USAGE (COBOL0813) and USE (COBOL0859) arms do.
        if (dref.cobolWord() is { } classWord && host.OoClasses?.Names.ParameterizedGround(ctx.Edition.Edition, dref, classWord.GetText(),
                WrittenSource.Of(dref), ruleCitation: null) is { } ground)
            return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.InvokeMethodNameInvalid, $"INVOKE: {ground}");
        return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.InvokeMethodNameInvalid,
            $"INVOKE: '{WrittenSource.Of(dref)}' is neither a resolvable data item nor a class this source element "
            + "may reference (" + EditionInfo.Designated(ctx.Edition.Edition.CiteFrom2002("§2002:14.8.22.1", "§2023:14.9.23.2", y2014: "§2014:14.9.22.1")) + " — identifier-1 or class-name-1; "
            + ctx.Edition.Edition.CiteFrom2002("§2002:8.4.5.3", "§2023:8.4.6.4", y2014: "§2014:8.4.5.3") + ")");
    }

    /// <summary>⛔ INVOKE NULL — LEGAL source with one run-time meaning. §2023:14.9.23.3 SR1 asks only that
    /// identifier-1 be an object reference, and §2023:8.4.3.7.3 SR2 describes NULL as "class object and category object
    /// reference, and is not a universal object reference". So:
    /// <list type="bullet">
    /// <item>literal-1 is the method selector (identifier-2 was refused by SR7 before this, OoBindInvoke), and SR4's
    /// conditions a)–i) each name a description NULL does not have — an object-class-name, ACTIVE-CLASS, an
    /// interface-name, SELF, SUPER — so they constrain no method name;</item>
    /// <item>SR6 is the universal receiver's, so BY CONTENT and BY VALUE stay legal; SR5 and SR18 compare an argument
    /// with "the corresponding formal parameter", and no method — so no formal — exists;</item>
    /// <item>every syntax rule that reads only the operand still holds and is asked here: SR9 and SR10 of an explicit
    /// BY REFERENCE identifier-3 (a keyword-less identifier is BY REFERENCE only when it meets them, §2023:14.9.23.4 GR6a),
    /// SR11 of identifier-4, SR12 of either, SR13 of identifier-3, -4 and -5, SR15 and SR16 of a BY VALUE operand,
    /// SR17 of literal-2 (<see cref="OoScreenNullReceiverArgument"/>, <see cref="InvokeOperandRules.OoScreenReturning"/>).</item>
    /// </list>
    /// §2023:14.9.23.4 GR5 is the statement's meaning: "If identifier-1 is null, the EC-OO-NULL exception condition is set to
    /// exist and execution of the INVOKE statement is terminated". GR7 a) evaluates arithmetic-expression-1,
    /// boolean-expression-1 and identifier-1, -2, -3 and -5 together "at the beginning of the execution of the INVOKE
    /// statement", and only then "If an exception condition exists, no method is invoked". So the activations an
    /// argument carries (an inline invocation, a user-defined function, an object view) are hoisted by the argument
    /// binding ahead of the statement exactly as on the typed path, and they RUN before the raise; what the exception withholds
    /// (GR7 a)) is only the values that would be made available to a method. The node is therefore the raise alone
    /// (<see cref="BoundInvokeNull"/>): it passes nothing and delivers nothing, and the argument evaluations precede it
    /// (pinned by conformance case pb1136_invoke_null_receiver, line EVALUATED).</summary>
    private BoundStatement OoBindNullInvoke(InvocationSite site)
    {
        foreach (var a in site.Args)
            if (!OoScreenNullReceiverArgument(a))
                return BoundRejected.Reported(ctx.Edition);
        if (site.ReturningRef is { } retRef && host.InvokeOperand.OoResolveReturning(retRef, methodName: null) is null)
            return BoundRejected.Reported(ctx.Edition);
        return new BoundInvokeNull();
    }

    /// <summary>The §2023:14.9.23.3 syntax rules over ONE argument of an INVOKE that has no method to read (identifier-1 is
    /// NULL, <see cref="OoBindNullInvoke"/>): every rule the operand alone decides, in the order and by the reductions
    /// the typed lane uses (<see cref="InvocationArgumentBinder.Bind"/>, which asks the same predicates), with the passing mode
    /// a keyword-less operand takes from §2023:14.9.23.4 GR6a and SR14 — BY REFERENCE when it meets SR9 and SR10, else BY
    /// CONTENT. False having reported.</summary>
    private bool OoScreenNullReceiverArgument(InvocationArg arg)
    {
        const string subject = "INVOKE NULL USING argument";
        if (arg.Omitted) return true;   // SR18 asks a formal parameter's OPTIONAL phrase; there is no formal
        if (arg.Address is { } addrCtx)   // SR9's address-identifier, a sending operand by SR19
            return host.AddressId.BindAddressIdentifier(addrCtx, "INVOKE USING") is not null;
        if (arg.Self)
        {
            if (host.PredefinedObject.RefuseUnreservedPredefinedObject(arg.Arith?.Start, isSuper: false)) return false;
            if (host.OoCurrentClass is not null) return true;
            using var atWord = ctx.Edition.At(arg.Arith?.Start);   // SR1 is about the SELF word
            _ = host.PredefinedObject.RefusePredefinedObjectOutsideMethod($"{subject} SELF");
            return false;
        }
        // SR16: "If literal-2 or its corresponding formal parameter is specified with the BY VALUE phrase, literal-2
        // shall be a numeric literal" — the ONE predicate CALL's SR23 asks.
        if (arg.ByValueWritten && arg.Literal is { } byValueLit && !CallOperandScreens.ByValueLiteralAdmitted(byValueLit))
        {
            host.InvokeOperand.ReportByValueLiteral(subject, ConcatFolder.Spelling(byValueLit));
            return false;
        }
        var (_, nonNumCtx, _, dref, boolCtx, arithCtx) = arg.Reduced;
        bool explicitReference = arg.ByReferenceWritten;
        // A function-identifier without the word FUNCTION (§2023:8.4.3.2.3 SR2) is the function its arithmetic node binds to.
        if (dref is not null && !explicitReference && host.Intrinsic.IsKeywordOmittedFunction(dref)) dref = null;
        // A constant-name or symbolic-character is literal-2 unless BY REFERENCE makes it identifier-3 (§2023:13.10.3 SR2;
        // the typed lane's reading).
        if (dref is not null && !explicitReference && host.Literal.LiteralAliasOf(dref) is { } alias)
        {
            if (arg.ByValueWritten && !alias.IsNumeric)
            {
                host.InvokeOperand.ReportByValueLiteral(subject, $"{alias.Word} (the {alias.Described})");
                return false;
            }
            return host.InvokeOperand.ZeroLengthLiteralAdmitted(host.Literal.AliasOperand(alias), alias.Word, subject);
        }
        if (dref is not null)
        {
            if (!explicitReference && host.Operand.SendingRegisterOperand(dref) is { } register)   // GR6 a)2: the counter's value
                return register is not BoundOperandError;
            bool byReference = explicitReference
                || (!arg.ByContentWritten && !arg.ByValueWritten && host.Params.MeetsByReferenceRules(dref));
            Place? place = byReference ? host.Receiving.ResolveReceiving(dref) : host.Operand.ResolveSending(dref).PlaceOrReported(ctx.Edition);
            if (place is null) return false;   // reported by the resolver or the receiving chokepoint
            if (explicitReference && ctx.Data.Oo.IsObjectData(place.Item))
            {
                host.InvokeOperand.ReportObjectDataByReference(subject, WrittenSource.Of(dref), "pass it BY CONTENT");
                return false;
            }
            if (byReference)
            {
                if (!host.Params.ScreenSection(place, dref, DiagnosticCatalog.InvokeOperandSection, subject,
                        StorageSectionRule.InvokeUsing(ctx.Edition.Edition), addressAdmitted: true))
                    return false;
                if (BitLayout.IsBitItem(place.Item))
                    host.Params.ScreenBitAlignment(place, DiagnosticCatalog.InvokeBitAlignment, subject, BitAlignmentStatement.Invoke);
            }
            return host.InvokeOperand.ActiveClassSubordinateAdmitted(place, subject)
                && (!arg.ByValueWritten || host.InvokeOperand.ByValueClassAdmitted(new BoundFieldOperand(place), WrittenSource.Of(dref), subject));
        }
        // An inline invocation or an object-view is an identifier referencing a temporary (§2023:8.4.3.4.4 GR1c),
        // §2023:8.4.3.5.4 GR1) — identifier-5, never SR9's section item; bound by the OO identifier door, which reports.
        if (SoleOperand.OoIdentifier(arithCtx) is { } oo)
            return host.OoIdentifier.OoBindOoIdentifier(oo) is not BoundExprError;
        if (boolCtx is { } bx) return host.Cond.Boolean.BindBoolExpr(bx) is not BoundBoolError;
        if (nonNumCtx is not null)
            return host.InvokeOperand.ZeroLengthLiteralAdmitted(host.Literal.NullAdmittingOperand(nonNumCtx), nonNumCtx.GetText(), subject);
        if (arithCtx is { } ax)
        {
            // A sole function-identifier BY VALUE is identifier-5 of the function's class (SR15).
            var expr = host.Expr.BindExpr(ax);
            return expr is not BoundExprError
                && (!arg.ByValueWritten || host.InvokeOperand.ByValueClassAdmitted(IntrinsicBinder.OperandOf(expr, functionValue: false), ax.GetText(), subject));
        }
        return true;   // a numeric literal-2 (SR16 asked above)
    }

    /// <summary>BASE's factory interface (the standard classes' clause) at the edition in force.</summary>
    private string StandardClassesRule => ctx.Edition.Edition.CiteRuleFrom2002("§2002:16.1", "§2023:16.2", y2014: "§2014:16.2");

    /// <summary><c>INVOKE class-name-1 "m" …</c>: §2023:14.9.23.3 SR3 — "The value of literal-1 shall be the name of a
    /// method defined in the factory interface of object-class-name-1". Resolution walks the INHERITS chain over
    /// the factory rosters (§2023:9.3.6), which is also how the standard class BASE's New is found: it is in the factory
    /// interface of exactly the classes that inherit BASE (§2023:16.2; §2023:9.3.9), and in no other.</summary>
    private BoundStatement OoBindClassInvoke(InvocationSite site, OoClassSymbol cls, string method)
    {
        if (MethodRoster.Of(cls, factory: true).Find(new ExternalizedMethodName(method)) is { } fm)
        {
            // §2023:14.8.3.3 rule 2 b) 1.: a method invoked with an object-class-name is invoked through "that same
            // object-class-name and an ONLY phrase" — and §2023:16.2.1.2 GR1 agrees for New: invoked on the factory object
            // NAMED here it creates an instance object of EXACTLY cls, so the result is described ONLY.
            var classView = cls.Described(factory: false, only: true);
            var bound = host.MethodSearch.OoBindSearchedInvoke(site, fm, new MethodSearchBinder.MethodSearch(cls, null, Factory: true, null), InvokeForm.Factory, null, classView);
            return bound is BoundInvoke { Form: InvokeForm.Factory } bi ? bi with { ClassClrName = cls.ClrName, ReceiverClass = cls } : bound;
        }
        if (ctx.Edition.NoteCauseReportedAtEntry(cls)) return BoundRejected.Reported(ctx.Edition);
        if (IsStandardNew(method))
            return NewWithoutBase($"INVOKE {cls.DisplayName} \"{method}\"", cls,
                $"{host.InvokeOperand.InvokeSyntaxRule("SR3")} — literal-1 shall be the name of a method defined in the factory interface of {host.InvokeOperand.ClassOperand}");
        return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.InvokeMethodNotDefined,
            $"INVOKE {cls.DisplayName} \"{method}\": class '{cls.DisplayName}' (and its inheritance chain) does not "
            + "define a FACTORY method named '" + method + $"' (ISO {host.InvokeOperand.InvokeSyntaxRule("SR3")} — literal-1 shall name "
            + $"a method of the factory interface; the runtime analog is EC-OO-METHOD, {host.InvokeOperand.InvokeResolutionRule})");
    }

    /// <summary>True when <paramref name="method"/> names BaseFactoryInterface's New (§2023:16.2; method-names compare
    /// case-insensitively, §2023:8.3.2.2) — the one name whose absence from a factory interface has its own diagnostic,
    /// because New is predefined only for the classes that declare or inherit it.</summary>
    private static bool IsStandardNew(string method) =>
        CobolNames.Same(method, OoStandardClasses.NewMethodName);

    /// <summary>COBOL2448: New named through a factory object whose class does not inherit the standard class
    /// BASE. <paramref name="rule"/> is the rule of INVOKE the receiver form is governed by (SR3, SR4 a/c/f/h), already cited
    /// at the edition in force.</summary>
    private BoundStatement NewWithoutBase(string where, OoClassSymbol cls, string rule) =>
        BoundRejected.Report(ctx.Edition, DiagnosticCatalog.NewWithoutBase,
            $"{where}: class '{cls.DisplayName}' does not inherit from the standard class BASE, so its factory interface "
            + $"has no method New — New belongs to BASE's factory interface, BaseFactoryInterface ({StandardClassesRule}), and a "
            + $"class has it only through INHERITS ({ctx.Edition.Edition.CiteFrom2002("§2002:9.3.9", "§2023:9.3.9", y2014: "§2014:9.3.9")}); write `INHERITS FROM BASE` in its CLASS-ID paragraph "
            + $"(or in a superclass's) with `CLASS BASE` in that class's REPOSITORY paragraph ({rule})");

    /// <summary><c>INVOKE identifier-1 "method" …</c>: virtual dispatch through a TYPED object reference; the
    /// method resolves over the declared class's hierarchy at COMPILE time (§2023:14.9.23.3 SR4 a)/b) — for the typed
    /// path a lookup failure is a compile-time diagnostic, the static analog of EC-OO-METHOD, GR7b).
    /// <paramref name="written"/> is the receiver as the program wrote it, for a receiver that is a TEMPORARY (a
    /// function-identifier's or an inline invocation's item): a diagnostic names what the program
    /// wrote, never the compiler's temporary (never <c>INVOKE '__INV-TEMP-200003'</c>).</summary>
    internal BoundStatement OoBindInstanceInvoke(InvocationSite site, Place receiver, string method,
                                                string? written = null)
    {
        string? recvName = written ?? receiver.Item.DisplayName;
        // The written name FORMED (DOC-A.1-68, as OoBindByReceiver does): this path is also entered directly — by a
        // receiver that is a function-identifier or an inline invocation, and by each chained `::` segment, whose
        // receiver is the previous segment's temporary — so `A :: "ME" :: " GET "` names the method GET too.
        method = WiseOwl.Cobol.Runtime.ExternalizedNames.Form(method);
        if (receiver.Item.Pic is not { Category: PicCategory.ObjectReference } pic)
        {
            return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.InvokeReceiverNotObjectReference,
                $"INVOKE '{recvName}': identifier-1 shall be an object reference — a USAGE OBJECT "
                + "REFERENCE data item (ISO §2023:14.9.23.3 SR1)");
        }
        // The receiver's §2023:13.18.60.2 DESCRIPTION picks the roster: universal → the dynamic
        // path; interface-name → the interface's prototype closure; object-class-name or ACTIVE-CLASS → the
        // named/containing class, and its FACTORY half when FACTORY OF was written.
        var rdesc = pic.ObjectRef ?? ObjectRefDescriptor.Universal;
        // A receiver described with a parameter-name: typed in every expansion, by the actual's roster —
        // SR4 a)/b)/e) select the method there (§2023:9.3.8.2.4).
        if (rdesc.Formal) return OoBindDeferredInvoke(site, $"INVOKE '{recvName}' \"{method}\"");
        if (rdesc.IsUniversal)
            // A UNIVERSAL receiver with a literal selector (SR4 permits literal-1; it still cannot bind
            // statically — no roster exists at compile time): the D10 dynamic path.
            return host.UniversalInvoke.OoBindUniversalInvoke(site, receiver, methodLiteral: method, methodSource: null);
        if (rdesc.NameRefused && ctx.Edition.NoteCauseReportedAtEntry(receiver.Item)) return BoundRejected.Reported(ctx.Edition);
        string className = rdesc.Name!;
        // An INTERFACE-typed receiver: resolution over the interface's prototype closure (§2023:14.9.23.3 SR4e);
        // the emitted call is static C# interface dispatch behind the same GR5 null guard.
        if (rdesc.Kind is ObjectRefKind.Interface && host.OoClasses?.Names.InterfaceOf(rdesc) is { } recvIface)
        {
            var proto = MethodRoster.Of(recvIface, host.OoClasses.Names.AllPrototypes(recvIface)).Find(new ExternalizedMethodName(method));
            if (proto is null)
            {
                if (ctx.Edition.NoteCauseReportedAtEntry(recvIface)) return BoundRejected.Reported(ctx.Edition);
                return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.InvokeMethodNotDefined,
                    $"INVOKE '{recvName}' \"{method}\": interface '{recvIface.DisplayName}' (and "
                    + "its INHERITS closure) does not declare a method named '" + method + "' "
                    + $"(ISO {host.InvokeOperand.InvokeSyntaxRule("SR4e")})");
            }
            var ibound = host.MethodSearch.OoBindSearchedInvoke(site, proto, new MethodSearchBinder.MethodSearch(null, recvIface, Factory: false, null), InvokeForm.Instance, receiver, rdesc);
            return ibound is BoundInvoke ibi ? ibi with { OwnerClrName = recvIface.ClrName, ReceiverInterface = recvIface } : ibound;
        }
        if (host.OoClasses?.Names.ClassOf(rdesc) is not { } cls)
        {
            // Unreachable when DataBinder validated the declared class (COBOL0813) — defensive, loud.
            return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.ObjectClassNameNotResolvable,
                $"INVOKE '{recvName}': its declared class '{className}' is not a class of the "
                + "compilation group (ISO §2023:13.18.60.4)");
        }
        // §2023:9.3.6: a class has TWO separate method interfaces, and which one a receiver selects is the FACTORY
        // axis of its own description — a FACTORY-OF reference holds the factory object (§2023:13.18.60.4 GR22d.1.a)
        // and therefore resolves the FACTORY roster (§2023:14.9.23.3 SR4b/SR4c). Both arms of ONE dispatch.
        var m = MethodRoster.Of(cls, rdesc.Factory).Find(new ExternalizedMethodName(method));
        // §2023:14.9.23.3 SR4 a)–d): the rule a typed receiver's method name answers to is chosen by its description's
        // two axes — object-class-name or ACTIVE-CLASS, with or without FACTORY — so the citation is derived from
        // the same two facts the roster lookup above used, never written per arm.
        string classWord = ctx.Edition.Edition.ObjectClassName;
        (string typedLetter, string typedWhose) = (rdesc.Kind is ObjectRefKind.ActiveClass, rdesc.Factory) switch
        {
            (false, true) => ("SR4a", $"factory interface of that {classWord}"),
            (false, false) => ("SR4b", $"instance interface of that {classWord}"),
            (true, true) => ("SR4c", "factory interface of the class containing the INVOKE statement"),
            (true, false) => ("SR4d", "instance interface of the class containing the INVOKE statement"),
        };
        string typedRule = $"{host.InvokeOperand.InvokeSyntaxRule(typedLetter)} — literal-1 shall be the name of a method contained in the {typedWhose}";
        if (m is null && ctx.Edition.NoteCauseReportedAtEntry(cls)) return BoundRejected.Reported(ctx.Edition);
        if (m is null && rdesc.Factory && IsStandardNew(method))
            return NewWithoutBase($"INVOKE '{recvName}' \"{method}\"", cls, typedRule);
        if (m is null)
        {
            string other = rdesc.Factory ? "an INSTANCE" : "a FACTORY";
            string hint = MethodRoster.Of(cls, !rdesc.Factory).Find(new ExternalizedMethodName(method)) is not null
                ? $" ('{method}' IS {other} method of class '{cls.DisplayName}' — the two interfaces are separate, "
                  + "§2023:9.3.6, and this receiver's description selects the "
                  + (rdesc.Factory ? "factory" : "instance") + " one)"
                : "";
            return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.InvokeMethodNotDefined,
                $"INVOKE '{recvName}' \"{method}\": class '{cls.DisplayName}' (and its inheritance "
                + $"chain) does not define {(rdesc.Factory ? "a factory" : "an instance")} method named '"
                + method + $"' ({EditionInfo.Designated(typedRule)}; compile-time for a typed receiver — the runtime analog is "
                + $"EC-OO-METHOD, {host.InvokeOperand.InvokeResolutionRule}){hint}");
        }
        // A method of the standard class BASE through a typed reference: the object it runs on is described by the
        // receiver itself (its class, ONLY or not, or ACTIVE-CLASS), which is what §2023:16.2's `active-class` means for
        // it — New through a FACTORY OF reference creates an object of the class that factory belongs to.
        // A factory-object receiver's argument PROFILES live in the FACTORY singleton type, not the instance class:
        // OoMethodSymbol.ProfileOwnerClrName (the method's IsFactory) names it for every call form.
        var resolved = host.MethodSearch.OoBindSearchedInvoke(site, m, new MethodSearchBinder.MethodSearch(cls, null, rdesc.Factory, null), InvokeForm.Instance, receiver, rdesc);
        return resolved is BoundInvoke { Method.Standard: StandardMethod.None } typed ? typed with { ReceiverClass = cls } : resolved;
    }

    /// <summary>⛔ AN INVOCATION WHOSE METHOD IS SELECTED IN EACH EXPANSION (OO deep-dive D12 determination
    /// 6): the receiver reaches a method through a parameter-name of the parameterized definition being bound as itself —
    /// a formal-typed reference, a formal class-name, SELF or SUPER over a formal superclass — so which method, and so
    /// every rule that reads its formals and returning item (§2023:14.9.23.3 SR4, §2023:14.8.2, §2023:14.8.3), is the actual's
    /// (§2023:9.3.8.2.4). The rules that do not read the method are asked here: each identifier argument and the RETURNING
    /// identifier resolve (an undefined name is §2023:8.4.2.1's refusal in every expansion), and an address-identifier takes
    /// its one screen. The statement is then the expansion's (<see cref="EditionContext.NoteExpansionDeferred"/>), and
    /// an inline invocation through it has no returning place to read.</summary>
    private BoundStatement OoBindDeferredInvoke(InvocationSite site, string construct)
    {
        foreach (var a in site.Args)
        {
            if (a.Address is { } addrCtx) _ = host.AddressId.BindAddressIdentifier(addrCtx, $"{site.Verb} USING");
            else if (a.Ref is { } dref && host.Literal.LiteralAliasOf(dref) is null && !host.SendingId.NamesTemporary(dref))
                _ = host.Operand.ResolveSending(dref).PlaceOrReported(ctx.Edition);
        }
        if (site.ReturningRef is { } retRef) _ = host.Receiving.ResolveReceiving(retRef);
        ctx.Edition.NoteExpansionDeferred(construct);
        return new BoundDeferredToExpansion(construct);
    }
}
