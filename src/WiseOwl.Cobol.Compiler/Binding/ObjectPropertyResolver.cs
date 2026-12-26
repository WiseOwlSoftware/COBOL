// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using Antlr4.Runtime.Tree;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Compiler.Oo;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding;

using Core = CobolParserCore;

/// <summary>What the object of an object property selects: the accessors' invocation form, the receiver place for
/// the instance form, and the roster the accessors are looked up on — a class (its instance or, with
/// <paramref name="Factory"/>, its factory half) or an interface. A computed object (a view, a function) arrives as an
/// instance <paramref name="Receiver"/> with no roster, and the roster is read from the receiver's description.
/// <paramref name="Described"/> is that description for a PROBE of a computed object whose temporary does not exist
/// yet (a function's result): the function's RETURNING item, read without binding the activation.
/// <paramref name="SuperFrom"/> is the class containing the method of a SUPER object, whose SUPER selections a class with
/// several superclasses checks (<see cref="OoClassSymbol.RecordSuperSelection"/>); its <paramref name="Form"/>
/// says whether the SUPER names no object-class-name-1 (<see cref="InvokeForm.Super"/>, §2023:8.4.3.8.4 GR3) or one
/// (<see cref="InvokeForm.SuperOf"/>, GR4).</summary>
internal readonly record struct PropertyReceiver(InvokeForm Form, Place? Receiver, OoClassSymbol? Class,
    OoInterfaceSymbol? Interface, bool Factory, DataItem? Described = null, OoClassSymbol? SuperFrom = null);

/// <summary>
/// ⛔ <b>§2023:8.4.3.1.2 FORMAT 7 — <c>property-name-1 OF identifier-3</c> — RESOLVED BY THE ORDINARY IDENTIFIER RESOLVER</b>.
/// §2023:8.4.3.1.3 SR1 makes identifier-3 "any of the formats for an identifier", and §2023:8.4.3.1.4
/// GR1 fixes the order the components apply in: a) a qualified data name with its subscripts and the predefined object
/// references, c) an object-view, d) "OF for object properties applies the property-name on the left to the identifier on
/// the right", g) a reference modifier last. A property reference is therefore a qualifier chain whose head word is the
/// property-name and whose remainder is identifier-3 — a qualified, subscripted data name, a chained property, or a
/// chain ending in a non-word object (<c>propertyObject</c>: SELF, SUPER, a view, a function, NULL).
/// <para><b>The split is the symbols'.</b> Textually the reference is a qualified data reference, so it is a property
/// reference exactly when ordinary qualification fails. Identifier-3 is then the written reference less its head word
/// and its reference modifiers (<see cref="PropertyObjectReference"/>), resolved by this same resolver — so every format
/// the resolver knows, and every one it learns later, is an identifier-3 with no arm of its own. There is no
/// one-word special case (<c>qualifiers.Count != 1</c> → not a property): a subscripted object and every other form resolves the same way.</para>
/// <para><b>The accessor is selected by identifier-3's description</b> (§2023:8.4.3.9.3 SR3/SR4 — "in the object referenced
/// by identifier-1 or in the factory object of the object class object-class-name-1"): a typed reference's class or
/// interface, FACTORY OF's factory half, a class-name's factory, and for SELF / [object-class-name-1 OF] SUPER the same
/// method-search root an INVOKE through them uses (§2023:8.4.3.8.4), so the accessor is invoked on <c>this</c> / <c>base</c>.</para>
/// </summary>
internal sealed class ObjectPropertyResolver(ReferenceResolver refs, DataBinder data)
{
    /// <summary>The statement site's reading of a non-word object (<c>propertyObject</c>) — SELF, SUPER (with its
    /// <c>object-class-name-1</c> qualifier when the chain spelled one), an object-view, a function-identifier, NULL —
    /// as a property's receiver (<see cref="IStatementSite.BindPropertyObject"/>), asked in this resolver's mode; null
    /// having reported, or on a probe null when it cannot be told without side effects. A data-division resolver has no
    /// site, and those objects exist only in a procedure division.</summary>
    private PropertyReceiver? BindPropertyObject(Core.PropertyObjectContext po, Core.CobolWordContext? superQualifier) =>
        refs.Site?.BindPropertyObject(po, superQualifier, refs.Probing);

    /// <summary>True when <paramref name="dref"/> is an OBJECT-PROPERTY reference (§2023:8.4.3.9.2) rather than an ordinary
    /// data reference. The ONE such test, over the SAME <see cref="ResolveObjectProperty"/> the committing path runs, so
    /// the two can never disagree about what a property reference is.
    /// <para>Its callers are §2023:14.9.4.3 SR20's carve-out: "BY CONTENT shall not be omitted when
    /// identifier-4 is an identifier that is permitted as a receiving operand, EXCEPT that BY CONTENT may be omitted when
    /// identifier-4 is an object property" — and §2023:8.4.3.2.4 GR5a's "other than an object property".</para>
    /// <para>⛔ PURE — it runs the resolution on the PROBING resolver (<see cref="ReferenceResolver.Prober"/>), so no temp is synthesized, no pending §2023:8.4.3.9.4 op
    /// is registered and no diagnostic is reported (the R30 probe contract). The ordinary-qualification test comes FIRST
    /// for the same reason the committing path orders it that way.</para></summary>
    public bool IsObjectPropertyReference(Core.DataReferenceContext dref)
    {
        if (dref.cobolWord() is null) return false;
        var written = ReferenceResolver.ReadWritten(dref);
        if (written.PropertyObject is null
            && (written.Qualifiers.Count == 0
                || refs.Names.DataItemNamed(WrittenQualifiedName.OfRead(dref, written.Qualifiers)) is not null))
            return false;
        var probing = refs.Prober.ObjectProperties;
        return probing.ViewOfQualifiedItem(dref, report: false) is null && probing.ResolveObjectProperty(dref, written).Temp is not null;
    }

    /// <summary>The <c>object-class-name-1</c> of a written <c>object-class-name-1 OF SUPER</c> (§2023:8.4.3.8.2), or null.
    /// The grammar spells it as the chain <c>name OF SUPER</c>, which is equally the property <c>name</c> of SUPER
    /// (§2023:8.4.3.1.2 Format 7); only the declared names tell them apart, and this is the ONE place that does: a name that
    /// is a class-name this source element may reference (§2023:8.4.6.4) is the qualified SUPER.</summary>
    internal Core.CobolWordContext? QualifiedSuperClass(Core.DataReferenceContext dref) =>
        dref.dataReferenceSuffix() is [var only] && only.propertyObject()?.SUPER() is not null
        && dref.cobolWord() is { } word && IsClassName(dref, word)
            ? word : null;

    /// <summary>A class-name this source element may reference (§2023:8.4.6.4), or a parameter-name declared CLASS of the
    /// parameterized definition bound as itself, which stands where an object-class-name does (§2023:11.3.4 GR6;
    /// <c>B OF SUPER</c> over a formal superclass B).</summary>
    private bool IsClassName(RuleContext site, Core.CobolWordContext word) =>
        data.OoClasses is { } table
        && table.Names.Lookup(site, word, OoNameWant.Class) is { Class: not null } or { IsFormal: true };

    /// <summary>True when <paramref name="dref"/> is the object-view of a qualified data item written as one chain,
    /// <c>A OF G AS C</c> — a view, which §2023:8.4.3.5.3 SR2 forbids as a receiving operand. Pure.</summary>
    internal bool IsObjectViewOfQualifiedItem(Core.DataReferenceContext dref) =>
        refs.Prober.ObjectProperties.ViewSubjectChain(dref) is not null;

    /// <summary>§2023:8.4.3.1.4 GR1a before c): when the chain <c>head OF … OF subject</c> in front of a trailing object-view
    /// (<c>A OF G AS C</c>) is itself a qualified data name, the view applies to THAT item, not to the last word —
    /// the grammar reads the view as the property object (GR1 c) before d), the reading a property-name needs), so the
    /// data reading is decided here, by the symbols. Null when the chain is no qualified data name.</summary>
    internal RefResolution? ViewOfQualifiedItem(Core.DataReferenceContext dref, bool report)
    {
        if (ViewSubjectChain(dref) is not { } chain) return null;
        var (subject, view) = chain;
        int subjectProperties = data.Procedure.PropertyOps.Mark();
        var resolved = refs.ResolveImpl(subject, report);
        if (resolved.Place is not { } place || !report) return resolved;
        // The subject resolved is a node built here: the written reference names its item too, and the word the view is written
        // over is the last qualifier of that name.
        if (refs.Site is not null)
        {
            data.State.ResolvedOperands.RecordItem(dref, place.Item);
            data.State.ResolvedOperands.RecordNoReference(view.objectReferenceTerm().dataReference());
        }
        if (refs.Site?.ApplyObjectView(place, view, subject, subjectProperties) is { } viewed)
            return RefResolution.Resolved(viewed, "");
        return RefResolution.Refused(WrittenSource.Of(dref));
    }

    /// <summary>The qualified data name an object-view written at the end of a chain applies to, and the view — or null.</summary>
    private (Core.DataReferenceContext Subject, Core.ObjectViewContext View)? ViewSubjectChain(Core.DataReferenceContext dref)
    {
        var suffixes = dref.dataReferenceSuffix();
        int at = Array.FindIndex(suffixes, s => s.propertyObject() is not null);
        if (at < 0 || dref.cobolWord() is not { } head
            || suffixes[at].propertyObject() is not { } po || po.objectView() is not { } view
            || view.objectReferenceTerm().dataReference() is not { } term || term.cobolWord() is null
            || ReferenceResolver.ReadWritten(term).PropertyObject is not null)
            return null;

        // head + the suffixes before the object + `OF term-word` + the term's own suffixes, as ONE reference.
        var subject = new Core.DataReferenceContext(dref.Parent as ParserRuleContext, dref.invokingState);
        subject.AddChild(head);
        for (int i = 0; i < at; i++) subject.AddChild(suffixes[i]);
        var qualifier = new Core.QualificationContext(subject, 0);
        qualifier.AddChild(po.OF());
        qualifier.AddChild(term.cobolWord());
        qualifier.Start = po.Start;
        qualifier.Stop = term.cobolWord().Stop;
        subject.AddChild(Suffix(subject, qualifier));
        foreach (var s in term.dataReferenceSuffix()) subject.AddChild(s);
        subject.Start = dref.Start;
        subject.Stop = term.Stop;

        return WrittenQualifiedName.Of(subject) is { } named && refs.Names.DataItemNamed(named) is not null ? (subject, view) : null;
    }

    /// <summary>Resolve <paramref name="dref"/> (its head word, already known NOT to be a data name, is the property-name)
    /// as §2023:8.4.3.1.2 Format 7. Returns <c>(temp, null)</c> for a property reference (the §2023:8.4.3.9.4 temporary; a probe gets
    /// the accessor's MODEL item, with nothing synthesized or registered), <c>(null, answer)</c> when identifier-3 or the
    /// property was refused (reported), and <c>(null, null)</c> when the shape is no property reference at all — the
    /// caller keeps its generic unknown-name diagnosis.</summary>
    internal (DataItem? Temp, RefResolution? Final) ResolveObjectProperty(Core.DataReferenceContext dref, WrittenReference written)
    {
        if (data.OoClasses is not { } table || dref.cobolWord()?.GetText() is not { } name) return default;
        var terminal = written.PropertyObject;
        var objRef = PropertyObjectReference(dref);
        if (objRef is null && terminal is null) return default;
        string objWritten = objRef is not null ? WrittenSource.Of(objRef) : ObjectText(terminal!);
        RefResolution Refusal() => RefResolution.Refused(WrittenSource.Of(dref));
        int preOpMark = data.Procedure.PendingPreOps.Mark();

        PropertyReceiver receiver;
        if (objRef is null)
        {
            // A subscript after a non-word object (`P OF U AS C (2)`) subscripts neither part: identifier-3 is no
            // qualified data name and the property's value is the get method's RETURNING item, no table element
            // (§2023:8.4.2.3.2 writes subscripts only after a qualified data name; §2023:8.4.2.3.3 SR2). One BEFORE the object
            // (`P (2) OF SELF`) is ExpressionFormationPass's COBOL2776; a word chain keeps its subscripts in
            // identifier-3 (PropertyObjectReference), where the ordinary screen reads them.
            if (written.SubscriptGroup is { } sub && sub.Start.TokenIndex > terminal!.Stop.TokenIndex)
            {
                if (refs.ReportOnce(dref))
                    data.Edition.Error(DiagnosticCatalog.SubscriptOnNonTableItem,
                        $"'{WrittenSource.Of(dref)}': a subscript is written on the object property '{name}' OF "
                        + $"'{objWritten}', which is no table element, so no subscript may be written on it "
                        + "(ISO §2023:8.4.2.3.3 SR2; §2023:8.4.3.9.3 SR5)");
                return (null, Refusal());
            }
            // `name OF SUPER` with a class-name is the qualified SUPER (§2023:8.4.3.8.2) written as an operand: §2023:8.4.3.8.3 SR3
            // admits it only as the object an invocation selects a method through (InvokeBinder.OoBindByReceiver).
            if (terminal!.SUPER() is not null && dref.cobolWord() is { } head && IsClassName(dref, head))
            {
                if (refs.ReportOnce(dref))
                    data.Edition.Error(DiagnosticCatalog.SuperPosition,
                        $"'{WrittenSource.Of(dref)}' is written as an operand: SUPER may be specified only as the object "
                        + "in an object-property identifier or as the object used to invoke a method (ISO §2023:8.4.3.8.3 SR3)");
                return (null, Refusal());
            }
            if (BindPropertyObject(terminal, null) is not { } bound)
                return refs.Probing || refs.Site is null ? default : (null, Refusal());
            receiver = bound;
        }
        else if (objRef.dataReferenceSuffix().Length == 0
                 && table.Names.Lookup(dref, objRef.cobolWord()!, OoNameWant.Class).Class is { } cls)
        {
            // `prop OF class-name` — the FACTORY accessors (SR3/SR4 "or in the factory object of the object class
            // object-class-name-1"). The class-name is a SOURCE reference and takes the §2023:8.4.6.4 scope.
            receiver = new PropertyReceiver(InvokeForm.Factory, null, cls, null, Factory: true);
        }
        else if (QualifiedSuperClass(objRef) is { } superClass)
        {
            if (BindPropertyObject(objRef.dataReferenceSuffix()[0].propertyObject(), superClass) is not { } bound)
                return refs.Probing || refs.Site is null ? default : (null, Refusal());
            receiver = bound;
        }
        else if (refs.Site is { } site && site.TryBindPropertyFunction(objRef, refs.Probing, out var functionObject))
        {
            if (functionObject is not { } bound) return refs.Probing ? default : (null, Refusal());
            receiver = bound;
        }
        else
        {
            // identifier-3 by the ordinary identifier resolver: whatever it is, it shall be an object reference (SR2).
            if (refs.Probe(objRef) is not { Item.Pic.Category: PicCategory.ObjectReference } sniff)
            {
                // A declared property-name in front of a data item that is no object reference breaks SR2; any other head word
                // is no property reference, and the caller's diagnosis of the name stands.
                if (refs.Probing || refs.NamedItem(objRef) is null
                    || !ConstructRegistry.IsAvailable(data.Edition.Edition, Constructs.RepositoryProperty2002) || !data.Symbols.Properties.DeclaresPropertySpecifier(name))
                    return default;
                // Whether identifier-3 is an object reference is not known when its description was refused: its own answer stands.
                if (refs.Resolve(objRef) is { DescriptionRefused: not null } undescribed) return (null, undescribed);
                if (refs.ReportOnce(dref))
                    data.Edition.Error(DiagnosticCatalog.ObjectPropertyReferenceRule,
                        $"the object-property reference '{name}' OF '{objWritten}': '{objWritten}' is not an object reference, and the object "
                        + "of a property shall be one (ISO §2023:8.4.3.9.3 SR2)");
                return (null, Refusal());
            }
            // The roster is identifier-3's description AS RESOLVED: for a view of a qualified item (`A OF G AS C`) that
            // is the view's (§2023:8.4.3.5.4 GR1), which the probe's un-viewed item is not — the committed place carries it,
            // and a probe reads it from the view's last phrase, as for a view written alone.
            bool answered = false;
            PropertyReceiver? typed;
            if (!refs.Probing)
            {
                var committed = refs.Resolve(objRef);
                if (committed.Place is not { } place) return (null, committed);
                typed = RosterOf(place.Item, new PropertyReceiver(InvokeForm.Instance, place, null, null, false), name,
                    objWritten, out answered);
            }
            else
                typed = ViewSubjectChain(objRef) is { View.Parent: Core.PropertyObjectContext viewed }
                    ? BindPropertyObject(viewed, null)
                    : RosterOf(sniff.Item, new PropertyReceiver(InvokeForm.Instance, null, null, null, false), name,
                        objWritten, out answered);
            if (typed is not { } found) return answered && !refs.Probing ? (null, Refusal()) : default;
            receiver = found;
        }
        if (receiver is { Class: null, Interface: null })
        {
            // A computed object (a view, a function) — its roster is its temporary's description.
            // Its binder reported a non-object identifier; a universal one is SR2's, reported by RosterOf. A probe has
            // no temporary, only the description the activation would give it (PropertyReceiver.Described).
            if ((receiver.Receiver?.Item ?? receiver.Described) is not { } computed
                || RosterOf(computed, receiver, name, objWritten, out _) is not { } typed)
                return !refs.Probing ? (null, Refusal()) : default;
            receiver = typed;
        }

        // §2023:12.3.8.2's property-specifier `PROPERTY property-name-1 [ AS literal-4 ]`: the source writes
        // property-name-1, and literal-4 — when written — is the property as the declared classes know it (§2023:12.3.8.3
        // SR16 a)), so the accessors are looked up under THAT name. Without a specifier the reference is still
        // reported below (SR1), under the name as written.
        string known = data.Symbols.Properties.PropertyKnownAs(name);
        var (get, getElsewhere) = Accessor(receiver, NamingConvention.GetAccessorName(known));
        var (set, setElsewhere) = Accessor(receiver, NamingConvention.SetAccessorName(known));
        if (get is null && set is null)
        {
            // Not in a definition bound as itself whose superclass is a parameter-name: the accessor may be the actual's
            // (§2023:9.3.9, §2023:9.3.8.2.4) — each expansion's question, not "not a property".
            if (receiver.Class?.FormalBaseName is not null && !refs.Probing)
            {
                data.Edition.NoteExpansionDeferred($"the object property '{name}' OF '{objWritten}'");
                return (null, Refusal());
            }
            // Nor of a class or interface whose INHERITS clause was refused: the accessor may be the refused one's.
            if (!refs.Probing && (data.Edition.NoteCauseReportedAtEntry((object?)receiver.Class ?? receiver.Interface)
                || receiver.SuperFrom is { } from && data.Edition.NoteCauseReportedAtEntry(from.Superclasses))) return (null, Refusal());
            return default;      // not a property of the roster → generic diagnosis
        }

        // An accessor whose header §2023:11.7.3 SR6/SR7 refused (COBOL2790, at its METHOD-ID) has no RETURNING item or
        // no single USING parameter to describe the property with: the reference is that one error's consequence, refused
        // without a second report (kb/Work PB7391 — it read the missing description and crashed). A probe sees no item.
        foreach (var accessor in new[] { get, set })
            if (accessor is not null && (refs.Probing ? data.Edition.IsEntryRefusalReported(accessor)
                                                      : data.Edition.NoteCauseReportedAtEntry(accessor)))
                return refs.Probing ? default : (null, Refusal());
        // The accessor the search finds describes the property before one that only another superclass has.
        var model = get is not null && (getElsewhere is null || set is null || setElsewhere is not null) ? get.Binding!.Returning! : set!.Binding!.Formals[0].Item;
        // R30 PURITY: a PROBE gets the property's MODEL item — the accessor's own description, carrying
        // the category the sniff asks about — with NO temp, NO pending op and NO diagnostics. The committing resolution
        // that follows does all three exactly once.
        if (refs.Probing) return (model, null);
        foreach (var (accessor, elsewhere) in new[] { (get, getElsewhere), (set, setElsewhere) })
            if (accessor is not null && elsewhere is null) receiver.SuperFrom?.RecordSuperSelection(accessor, unqualified: receiver.Form is InvokeForm.Super);

        // A property reference invokes the get / set accessor METHOD (§2023:8.4.3.9.4 GR1/GR2): the source element
        // "invokes any method" for ISO §2023:7.3.14.4 GR4 b, though the text is a qualified data reference.
        data.State.ActivationSites.Add(dref);

        // The general format prints OF between the property-name and its object, and no other word: IN stands for OF in a qualification
        // alone, where the text says "The words IN and OF are equivalent" (§2002:8.4.1.1.2 SR3, §2014:8.4.1.1.2 SR3, §2023:8.4.2.2.3 SR3).
        // `qualification` reads both words, and only the declared names tell a property from a qualified data name, so it is refused here.
        if (objRef is not null && dref.dataReferenceSuffix().First(static s => s.qualification() is not null).qualification().IN() is not null)
        {
            if (refs.ReportOnce(dref))
                data.Edition.Error(DiagnosticCatalog.ObjectPropertyReferenceRule,
                    $"'{WrittenSource.Of(dref)}': an object property is written '{name} OF {objWritten}'. Its general format prints OF ("
                    + $"{data.Edition.Edition.CiteFrom2002("§2002:8.4.2.9.1", "§2023:8.4.3.9.2", y2014: "§2014:8.4.2.9.1")}), and IN is another word for OF "
                    + $"only in a qualified name ({data.Edition.Edition.CiteFrom2002("§2002:8.4.1.1.2 SR3", "§2023:8.4.2.2.3 SR3", y2014: "§2014:8.4.1.1.2 SR3")})");
            return (null, Refusal());
        }

        if (!data.Symbols.Properties.DeclaresPropertySpecifier(name))
            data.Edition.Error(DiagnosticCatalog.ObjectPropertyReferenceRule,
                $"the object-property reference '{name}' OF '{objWritten}' requires a PROPERTY specifier in the "
                + $"REPOSITORY paragraph ({data.Edition.Edition.CiteRule("§2023:8.4.3.9.3 SR1", "§2023:8.4.3.9.3 SR1", y2002: "§2002:8.4.2.9.2 SR1", y2014: "§2014:8.4.2.9.2 SR1")}; {data.Edition.Edition.Cite("§2023:12.3.8", "§2023:12.3.8", y2002: "§2002:12.2.7", y2014: "§2014:12.3.7")})");

        // identifier-3's own evaluation — a view's conformance check, a function's activation, a subscript's — travels
        // with the property, ahead of its accessor (OoPendingPropertyOp.Prelude). The one pre-op hand-off outside the
        // operand-evaluation window (DESIGN-architecture-review §8.3): it stamps nothing, and these steps
        // travel with this reference's GET wherever the window or the statement's property wrap places it.
        var prelude = data.Procedure.PendingPreOps.DrainFrom(preOpMark);

        // ⛔ THE TEMP TAKES THE ACCESSOR'S WHOLE DESCRIPTION, A GROUP INCLUDED. §2023:8.4.3.9.4 GR1: "The
        // data description of temp-1 is the same as the data description of the item specified in the RETURNING phrase
        // of the get property method", GR2 gives temp-2 the USING parameter's, and §2023:8.4.3.9.3 SR5/SR6 admit the property
        // "wherever a data item with that description would be valid" as a sending / receiving item.
        var temp = data.Temps.ForProperty(model, name, $"{name} OF {objWritten}");
        data.Procedure.PropertyOps.Add(new OoPendingPropertyOp(
            temp, receiver.Form, receiver.Receiver, receiver.Interface?.ClrName ?? receiver.Class!.ClrName,
            get, set, name, objWritten, prelude, receiver.Interface)
        {
            Written = dref, Searched = receiver.Class, GetOfOtherSuperclass = getElsewhere, SetOfOtherSuperclass = setElsewhere,
        });
        return (temp, null);
    }

    /// <summary>The roster an object-reference item of <paramref name="item"/>'s description selects (§2023:8.4.3.9.3 SR3/SR4):
    /// FACTORY OF selects the factory half, an interface-typed reference its prototype closure (§2023:11.8.4 GR2). A universal reference is SR2's refusal (reported unless probing), and a reference described
    /// with a parameter-name of the definition bound as itself has the actual's roster, each expansion's question (noted
    /// unless probing) — both set <paramref name="answered"/>, so the caller refuses rather than diagnose
    /// "not a property" again; null also for a class this
    /// compilation cannot see, which is no property of any roster — the generic diagnosis.</summary>
    private PropertyReceiver? RosterOf(DataItem item, PropertyReceiver receiver, string name, string objWritten,
        out bool answered)
    {
        answered = false;
        if (item.Pic is not { Category: PicCategory.ObjectReference } pic || data.OoClasses is not { } table) return null;
        var described = pic.ObjectRef ?? ObjectRefDescriptor.Universal;
        if (described.Formal)
        {
            if (!refs.Probing) data.Edition.NoteExpansionDeferred($"the object property '{name}' OF '{objWritten}'");
            answered = true;
            return null;
        }
        // A class or interface name the USAGE clause gives and nothing defines: the refusal is there.
        if (described.NameRefused)
        {
            if (!refs.Probing) data.Edition.NoteCauseReportedAtEntry(item);
            answered = true;
            return null;
        }
        if (answered = described.IsUniversal)
        {
            // §2023:8.4.3.9.3 SR2: "Identifier-1 shall be an object reference; neither a universal object reference nor the
            // predefined object reference NULL shall be specified."
            if (!refs.Probing)
                data.Edition.Error(DiagnosticCatalog.PropertyObject,
                    $"the object-property reference '{name}' OF '{objWritten}': its object shall not be a universal "
                    + "object reference (ISO §2023:8.4.3.9.3 SR2)");
            return null;
        }
        if (described.Kind is ObjectRefKind.Interface)
            return table.Names.InterfaceOf(described) is { } iface ? receiver with { Interface = iface, Factory = false } : null;
        return table.Names.ClassOf(described) is { } cls ? receiver with { Class = cls, Factory = described.Factory } : null;
    }

    /// <summary>The accessor <paramref name="accessorName"/> of the object: <c>(accessor, null)</c> when the search finds it, <c>(accessor, class)</c> when the class
    /// named before OF SUPER has none and another superclass has. §2023:8.4.3.9.3 SR3 and SR4 ask that it exist "in the object referenced by
    /// identifier-1", which has the methods of every superclass, and §2023:8.4.3.8.4 GR4 limits only the search, as for an INVOKE
    /// (<c>MethodSearchBinder.WarnMethodOfAnotherSuperclass</c>).</summary>
    private (OoMethodSymbol? Method, OoClassSymbol? OfOtherSuperclass) Accessor(PropertyReceiver receiver, string accessorName)
    {
        var key = new ExternalizedMethodName(accessorName);
        if ((receiver.Interface is { } iface && data.OoClasses is { } table
            ? MethodRoster.Of(iface, table.Names.AllPrototypes(iface))
            : new MethodRoster(receiver.Class, null, null, receiver.Factory)).Find(key) is { } found) return (found, null);
        return receiver.SuperFrom is { } containing && MethodRoster.InSuperclassOf(containing, receiver.Factory, key) is { } other ? (other.Method, other.Class) : default;
    }

    /// <summary>Identifier-3 of a property reference written as a word chain: the written reference less its head word
    /// (the property-name) and its reference modifiers (§2023:8.4.3.1.4 GR1g applies them to the property's value, last),
    /// keeping every qualifier, the subscripts and a trailing non-word object — the chain the ordinary resolver then
    /// reads (a qualified, subscripted data name, or a chained property). Null when no qualifier follows the head, so
    /// identifier-3 is the non-word object alone. The copy ADOPTS the original children (the
    /// <see cref="WithoutTrailingSuffix"/> technique) and never mutates the parse tree.</summary>
    private static Core.DataReferenceContext? PropertyObjectReference(Core.DataReferenceContext dref)
    {
        var suffixes = dref.dataReferenceSuffix();
        int first = Array.FindIndex(suffixes, s => s.qualification() is not null);
        if (first < 0) return null;
        var q1 = suffixes[first].qualification();
        var obj = new Core.DataReferenceContext(dref.Parent as ParserRuleContext, dref.invokingState);
        obj.AddChild(q1.cobolWord());
        IToken stop = q1.cobolWord().Stop;
        foreach (var sp in q1.subscriptPart()) stop = Adopt(obj, Suffix(obj, sp));
        for (int i = first + 1; i < suffixes.Length; i++)
        {
            var s = suffixes[i];
            if (s.refModPart() is not null) continue;
            stop = Adopt(obj, s.qualification() is { } q && q.refModPart().Length > 0
                ? Suffix(obj, WithoutRefMods(q))
                : s.propertyObject() is { } po && ResultRefModsOf(po).Length > 0 ? Suffix(obj, WithoutResultRefMods(po)) : s);
        }
        obj.Start = q1.cobolWord().Start;
        obj.Stop = stop;
        return obj;

        static IToken Adopt(Core.DataReferenceContext into, ParserRuleContext child)
        {
            into.AddChild(child);
            return child.Stop;
        }
        static Core.QualificationContext WithoutRefMods(Core.QualificationContext q)
        {
            var copy = new Core.QualificationContext(q.Parent as ParserRuleContext, q.invokingState);
            copy.AddChild((ITerminalNode)q.GetChild(0));
            copy.AddChild(q.cobolWord());
            IToken last = q.cobolWord().Stop;
            foreach (var sp in q.subscriptPart()) { copy.AddChild(sp); last = sp.Stop; }
            copy.Start = q.Start;
            copy.Stop = last;
            return copy;
        }
    }

    /// <summary>The reference modifiers a function object writes after its argument list (§2023:8.4.3.1.4 GR1g) applies them
    /// to the whole identifier, last: the function returns an object reference, which §2023:8.4.3.3.3 SR1 never lets one
    /// modify). Without an argument list a '(' after the name is the function's own business (§2023:8.4.3.2.3 SR6).</summary>
    internal static Core.RefModPartContext[] ResultRefModsOf(Core.PropertyObjectContext po) =>
        po.functionCall() is { } fc && fc.FNARG_LPAREN() is not null ? fc.refModPart() : [];

    /// <summary><paramref name="po"/> without <see cref="ResultRefModsOf"/> — a copy ADOPTING the original children (the
    /// <see cref="WithoutTrailingSuffix"/> technique), or <paramref name="po"/> itself when it writes none.</summary>
    internal static Core.PropertyObjectContext WithoutResultRefMods(Core.PropertyObjectContext po)
    {
        if (ResultRefModsOf(po).Length == 0) return po;
        var fc = po.functionCall()!;
        var copy = new Core.PropertyObjectContext(po.Parent as ParserRuleContext, po.invokingState);
        copy.AddChild(po.OF());
        var call = new Core.FunctionCallContext(copy, fc.invokingState);
        foreach (var child in fc.children)
        {
            if (child is Core.RefModPartContext) continue;
            if (child is ITerminalNode t) { call.AddChild(t); call.Stop = t.Symbol; }
            else if (child is ParserRuleContext r) { call.AddChild(r); call.Stop = r.Stop; }
        }
        call.Start = fc.Start;
        copy.AddChild(call);
        copy.Start = po.Start;
        copy.Stop = call.Stop;
        return copy;
    }

    /// <summary>A synthetic <c>dataReferenceSuffix</c> wrapping <paramref name="part"/> (a subscript part or a
    /// qualification) — the node every suffix reader walks.</summary>
    private static Core.DataReferenceSuffixContext Suffix(ParserRuleContext parent, ParserRuleContext part)
    {
        var suffix = new Core.DataReferenceSuffixContext(parent, 0);
        suffix.AddChild(part);
        suffix.Start = part.Start;
        suffix.Stop = part.Stop;
        return suffix;
    }

    /// <summary>The non-word object as written, without its <c>OF</c>.</summary>
    private static string ObjectText(Core.PropertyObjectContext po) =>
        WrittenSource.Of(po).AsSpan(po.OF().Symbol.Text.Length).Trim().ToString();
}
