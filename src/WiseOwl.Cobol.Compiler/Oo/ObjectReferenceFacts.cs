// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Runtime.Control;

namespace WiseOwl.Cobol.Compiler.Oo;

/// <summary>
/// The class facts of object-reference descriptions over a compilation group's built class table:
/// the §2023:11.8.4 GR2 implements closure, and the one derivation of an
/// <see cref="ObjectReferenceOperand"/> that the compile-time SET table (<see cref="OoConformance"/>) and the run-time
/// descriptions (<see cref="ActivationDescriptions"/>) read. It holds no state; <see cref="OoClassTable"/> keeps the lists
/// and the name index it reads.
/// </summary>
internal static class ObjectReferenceFacts
{
    /// <summary>The §2023:11.8.4 GR2 closure: direct IMPLEMENTS + everything an implemented interface INHERITS +
    /// everything an inherited CLASS implements, each once: the class's <see cref="OoClassSymbol.Lineage"/> nearest first, and
    /// for each class the interfaces its IMPLEMENTS clause names, each with its <see cref="OoInterfaceSymbol.InheritedClosure"/>.</summary>
    public static IReadOnlyList<OoInterfaceSymbol> ImplementsClosure(OoClassSymbol cls, bool factory)
    {
        var result = new List<OoInterfaceSymbol>();
        var seen = new HashSet<OoInterfaceSymbol>();
        foreach (var c in cls.Lineage())
            foreach (var direct in (factory ? c.FactoryImplements : c.Implements).Where(d => !seen.Contains(d)))   // with an interface met, all it inherits is met
                foreach (var i in direct.InheritedClosure(includeSelf: true))
                    if (seen.Add(i)) result.Add(i);
        return result;
    }

    /// <summary>The class facts of one object-reference description, as ISO §2023:14.9.39.3 SR10 / SR12 relate them
    /// (<see cref="ObjectReferenceOperand"/>): the one derivation both the compile-time SET table
    /// (<see cref="OoConformance.ObjectRefAssignmentMismatch(OoClassTable, ObjectRefDescriptor, ObjectRefDescriptor, string, bool)"/>)
    /// and the run-time descriptions (<see cref="ActivationDescriptions"/>, <c>ActivationDescription.ObjectClasses</c> /
    /// <c>ObjectInterfaces</c>) read. An object-class-name description, and an ACTIVE-CLASS one, whose class is "the
    /// class containing the data item" (SR10 c), SR12 b) 2.), has its class and every class it inherits from, and the
    /// §2023:11.8.4 GR2 closure of what its objects (its factory object, FACTORY written) implement (SR10 b) / c)); an
    /// interface-name description has the interface and every interface it inherits from (SR10 a): "an interface that
    /// identifies int-1 or an interface inheriting from int-1"). A name the table does not resolve has neither.
    /// <para>A formal description (<see cref="ObjectRefDescriptor.Formal"/>) names no class of the table
    /// (a parameter-name and a group class spelled alike are different words) so alone it is opaque: its lineage is
    /// the parameter-name and nothing else, which relates it to exactly the descriptions naming the same parameter.
    /// A pair that relates a formal to something else is <see cref="SetOperands"/>'.</para>
    /// <para>The operand spells each class and interface by its word: the compile-time table relates two descriptions of
    /// one source element's scope. A run-time description crosses separately compiled groups, so it spells them by
    /// identity instead (<see cref="DescribedOperand"/>).</para></summary>
    public static ObjectReferenceOperand SetOperand(OoClassTable table, ObjectRefDescriptor d) => Facts(table, d, identities: false);

    /// <summary>The class facts of one object-reference description as a run-time description carries them
    /// (<see cref="ActivationDescriptions"/>): <see cref="SetOperand"/>'s derivation, with
    /// the class or interface the description names and every class and interface of its facts spelled by its
    /// externalized name (ISO §2023:11.3.4 GR1, §2023:11.6.4 GR1: "the name … that is externalized to the operating environment"),
    /// because a word is per source element and two separately compiled groups name one class by its identity (§2023:8.13). A
    /// formal description keeps its parameter-name: nothing emits a skeleton.</summary>
    public static ObjectReferenceOperand DescribedOperand(OoClassTable table, ObjectRefDescriptor d) => Facts(table, d, identities: true);

    private static ObjectReferenceOperand Facts(OoClassTable table, ObjectRefDescriptor d, bool identities)
    {
        IReadOnlyList<string>? classes = null, interfaces = null;
        string? name = d.Name;
        // The word as written, for a message; a run-time description (identities) names its class by identity alone.
        string? display = identities ? null : d.DisplayName ?? (d.Name is null ? null : table.Names.DisplayNameOf(d.Name));
        if (d.Formal)
        {
            string[] self = [d.Name!];
            return new ObjectReferenceOperand(d.RuntimeKind, d.Name, d.Factory, d.Only,
                d.Kind is ObjectRefKind.Interface ? null : self, d.Kind is ObjectRefKind.Interface ? self : [], display);
        }
        if (d.Kind is ObjectRefKind.Interface && table.Names.InterfaceOf(d) is { } i)
        {
            interfaces = i.InheritedClosure(includeSelf: true).Select(x => Spell(x)).ToArray();
            if (identities) name = i.ExternalizedName;
        }
        else if (d.Kind is ObjectRefKind.ObjectClass or ObjectRefKind.ActiveClass && d.Name is not null
                 && table.Names.ClassOf(d) is { } c)
        {
            classes = c.Lineage().Select(x => identities ? x.ExternalizedName : x.Name).ToArray();
            interfaces = ImplementsClosure(c, d.Factory).Select(x => Spell(x)).ToArray();
            if (identities) name = c.ExternalizedName;
        }
        return new ObjectReferenceOperand(d.RuntimeKind, name, d.Factory, d.Only, classes, interfaces, display);

        string Spell(OoInterfaceSymbol x) => identities ? x.ExternalizedName : x.Name;
    }

    /// <summary>The sender and receiver of one §2023:14.9.39.3 pair, as the SET table relates them: <see cref="SetOperand"/>
    /// for each side, except that a formal side stands for the actual most favourable to the pair. ISO
    /// §2023:9.3.8.2.4 treats the definition "as if the actual parameter classes or interfaces were substituted for the
    /// parameters", so a definition bound as itself refuses a pair only when every expansion would: a formal sender is
    /// taken to be the receiver's own class or interface (its class or a subclass of it, one implementing it), a formal
    /// receiver the sender's own class (or an interface the sender implements). What survives the substitution is what no
    /// actual can change: the alternative the formal's REPOSITORY specifier declares (an interface-typed sender into a
    /// class-typed receiver; any typed sender into ACTIVE-CLASS, SR14), the FACTORY and only axes (SR12 a)1./a)3.), a
    /// universal sender into a typed receiver (SR10, SR12). Two references to the same parameter-name keep their opaque
    /// operands: they name one class, whatever it is.</summary>
    public static (ObjectReferenceOperand Send, ObjectReferenceOperand Recv) SetOperands(OoClassTable table, ObjectRefDescriptor send,
        ObjectRefDescriptor recv)
    {
        var s = SetOperand(table, send);
        var r = SetOperand(table, recv);
        // An ACTIVE-CLASS sender in a definition whose superclass is a parameter-name: its class inherits from the actual,
        // which may be the receiver's class or one implementing the receiver's interface (§2023:9.3.9), most favourable too; and in one
        // that implements a parameter-name, whose actual may be the receiver's interface or inherit from it (§2023:11.8.4 GR2).
        if (send.IsActiveClass && send.Name is not null && table.Names.ClassOf(send) is { } active)
        {
            if (active.InheritsFormal) s = s with { Classes = [.. s.Classes ?? [], .. r.Classes ?? []] };
            if (active.ImplementsFormal(send.Factory)) s = s with { Interfaces = [.. s.Interfaces ?? [], .. r.Interfaces ?? []] };
        }
        if (send.Formal && recv.Formal && CobolNames.Same(send.Name, recv.Name)) return (s, r);
        if (send.Formal)
            return (s with { Name = r.Name ?? s.Name, Classes = r.Classes ?? s.Classes, Interfaces = r.Interfaces ?? s.Interfaces }, r);
        if (recv.Formal)
            return (s, r with
            {
                Name = s.Name ?? r.Name,
                Classes = s.Classes is [var c, ..] ? [c] : r.Classes,
                Interfaces = s.Interfaces is [var i, ..] ? [i] : r.Interfaces,
            });
        return (s, r);
    }
}
