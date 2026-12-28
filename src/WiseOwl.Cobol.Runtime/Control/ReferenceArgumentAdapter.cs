// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.Control;

/// <summary>The argument adapter of a formal of class pointer or object, whose value is a managed reference, and the storage image that a
/// formal of another class holds of a class-pointer argument.</summary>
internal static class ReferenceArgumentAdapter
{
    /// <summary>Adapt argument <paramref name="i"/> to a managed-slot formal: a formal of class pointer or
    /// class object-reference, whose value is a managed reference and has no byte image at all
    /// (the <c>SlotWindow.CarriedBySlot</c> population, which is where the compiler decides the same thing about
    /// storage). It is the fourth crossing form beside the native cell, the character image and the
    /// variable-length carrier; a pointer formal adapted by <see cref="CharacterArgumentAdapter.Text"/> would arrive
    /// as a <c>ManagedPointer&lt;string&gt;</c> space image, and the generated C# would not compile.
    /// <para>The adaptation is pure aliasing and admits exactly the same carrier type, because §2023:14.8.2.3.2
    /// leaves no crossing to invent here: <i>"If either the argument or the formal parameter is of class
    /// pointer, the corresponding formal parameter or argument shall be of class pointer and the corresponding
    /// items shall be of the same category"</i>, and its object-reference rules 1-3 likewise force the same
    /// universal/interface-name/object-class-name on both sides. Same category plus same class means the same
    /// <c>PicInfo.Carrier</c>, so a conforming pairing is a same-<c>T</c> carrier (§2023:14.2.3 GR8's "same storage
    /// area", realized with zero indirection). A carrier of any other shape means the two sides disagreed about
    /// the crossing: it fails the activation (<see cref="ArgumentAdoption.Unreadable{T}"/>) rather than reinterpreting storage, the same way
    /// <see cref="GroupArgumentAdapter.VarGroup"/> does.</para>
    /// <para>That is the BY REFERENCE rule. A BY CONTENT argument's record is of the formal's description, filled by "a SET
    /// statement" (§2023:14.2.3 GR9), so an object reference of another description that the SET admits is read into a cell of the
    /// formal's type (<see cref="SetReference{T}"/>).</para>
    /// <para>The one other carrier a slot admits is <see cref="PredefinedNullArgument"/>: the predefined NULL
    /// written as the argument. It carries no storage of any type, because its category is the
    /// formal's (§2023:8.4.3.10.3 SR1 names "the associated data item's class"), so the formal's adapter supplies the
    /// value: a fresh cell holding the null of the formal's own carrier (<see cref="PredefinedNull{T}"/>).</para></summary>
    internal static ManagedPointer<T> Slot<T>(CobolArg[] args, int i)
    {
        if (!ArgumentAdoption.Present(args, i)) return ArgumentAdoption.Omitted<T>();
        return args[i].Carrier switch
        {
            ManagedPointer<T> mp => mp,
            PredefinedNullArgument => ManagedPointer<T>.Cell(PredefinedNull<T>()),
            { } sender when args[i].Mode is not CobolPassMode.Reference && SetReference<T>(sender) is { } record => record,
            _ => ArgumentAdoption.Unreadable<T>(args, i, "a pointer or object-reference formal"),
        };
    }

    /// <summary>The BY VALUE / BY CONTENT twin of <see cref="Slot{T}"/> (ISO §2023:14.2.3 GR10, a record "allocated
    /// by the activating runtime element", the argument its sending operand in <i>"a SET statement"</i> when the
    /// formal is of class object or pointer): a detached cell holding the argument's reference value, so the
    /// callee's stores never reach the caller's storage. That SET of one pointer (or object reference) from
    /// another of the same description is the reference copy this cell performs, and one of an object reference of another
    /// description is <see cref="SetReference{T}"/>'s. A NULL argument
    /// (§2023:14.9.4.3 SR22 admits identifier-4 of class pointer or object BY VALUE, and NULL is one, §2023:8.4.3.1.2
    /// Format 8) takes the same arm <see cref="Slot{T}"/> does.</summary>
    internal static ManagedPointer<T> SlotValue<T>(CobolArg[] args, int i)
    {
        if (!ArgumentAdoption.Present(args, i)) return ArgumentAdoption.Omitted<T>();
        return args[i].Carrier switch
        {
            ManagedPointer<T> mp => ManagedPointer<T>.Cell(mp.Value),
            PredefinedNullArgument => ManagedPointer<T>.Cell(PredefinedNull<T>()),
            { } sender when SetReference<T>(sender) is { } record => record,
            _ => ArgumentAdoption.Unreadable<T>(args, i, "a BY VALUE pointer or object-reference formal"),
        };
    }

    /// <summary>The "SET statement" of §2023:14.2.3 GR9 and GR10 between two object references of different descriptions: a record of the
    /// formal's type <typeparamref name="T"/> holding the reference <paramref name="sender"/> holds, or null when no SET is valid.
    /// §2023:14.8.2.3.3 p2 makes the pair conform "as if a SET statement were performed in the activating runtime element with the
    /// argument as the sending operand", so a reference to a subclass, or to a class or interface that implements the formal's
    /// interface, is the sender of the formal's (§2023:14.9.39.3 SR12), and any object reference is that of a universal formal
    /// (<see cref="CobolObject"/>, which C# does not derive an interface from). The answer is the descriptions', never the object's: a
    /// superclass reference is no sender for a subclass formal whatever it refers to, and a null one crosses as the null reference. A formal
    /// typed by a class itself admits a sender of that class only (it is described ONLY, SR12 a) 1., or its class is FINAL), which is the same
    /// carrier, except that every class is a subclass of the standard class BASE. The twin of the returning item's <see cref="ReturningDelivery.StoreReturn{T}(CobolArg?, T)"/>.</summary>
    private static ManagedPointer<T>? SetReference<T>(ManagedPointer sender) =>
        sender.ObjectReferenceType is { } described
            && (typeof(T) == typeof(CobolObject) || (typeof(T).IsInterface || typeof(T) == typeof(BASE) || typeof(T) == typeof(__FACTORY_BASE)) && Conforms<T>(described, sender))
            ? ManagedPointer<T>.Cell((T)sender.ObjectReferenceValue!)
            : null;

    /// <summary>Whether the class or interface <paramref name="described"/> inherits from or implements <typeparamref name="T"/>. The class of a class interface that a trimmed
    /// application does not have (<see cref="CobolObject.DescribedClassOf"/>) has no object there, so the reference answers: it is null, or of a class that carries the class.</summary>
    private static bool Conforms<T>(Type described, ManagedPointer sender) =>
        typeof(T).IsAssignableFrom(described) || CobolObject.IsClassInterface(described) && sender.ObjectReferenceValue is null or T;

    /// <summary>The NULL value of a managed-slot carrier, the one runtime statement of it. §2023:8.4.3.10.4
    /// GR1-GR3: associated with a data-pointer, program-pointer or function-pointer, the predefined address NULL
    /// "references a data item of category data-pointer that contains the null address" (and its program / function
    /// twins); §2023:8.4.3.7.4 GR1: the NULL object reference "contains the null object reference value". A data pointer's
    /// is the <see cref="ManagedPointer.Null"/> carrier, never a CLR null a later dereference would trip on;
    /// <see cref="ProgramPointer"/> and <see cref="FunctionPointer"/> are readonly structs whose <c>default</c> IS their
    /// null address; an object reference's CLR null is its null reference. The compiler's twin is each managed
    /// item's <c>PicInfo.InitialState</c>, which the INVOKE lane and INITIALIZE's implicit SET TO NULL render.</summary>
    internal static T PredefinedNull<T>() =>
        typeof(T) == typeof(ManagedPointer) ? (T)(object)ManagedPointer.Null : default!;

    /// <summary>The cheap pre-test for <see cref="WithPointerContent"/>: a BY CONTENT argument on a class-pointer
    /// slot. Asked first so the common (non-pointer) crossing never computes the formal's image width.</summary>
    internal static bool IsPointerContent(in CobolArg a) =>
        a.Mode is CobolPassMode.Content
        && a.Carrier is ManagedPointer<ManagedPointer> or ManagedPointer<ProgramPointer> or ManagedPointer<FunctionPointer>;

    /// <summary>A class-pointer argument passed by content to a non-pointer formal arrives as its storage image.
    /// ISO §2023:14.8.2.3.3 1), for a program activated with no program-specifier and no NESTED
    /// phrase, "the formal parameter shall be of the same length as the corresponding argument" is the whole
    /// conformance rule when the formal "is not of class object or pointer", so a <c>USAGE POINTER</c> argument
    /// BY CONTENT into a <c>PIC X(8)</c> (or an 8-byte binary) formal is conforming; and §2023:14.2.3 GR9 says what the
    /// formal then holds: "That argument is moved to this allocated record without conversion", the pointer's
    /// 8 storage positions, which <see cref="PointerImage"/> defines (DOC-A.1-216). The record is detached (GR9,
    /// it "does not occupy the same storage area as the argument"), so the image rides a fresh string cell and the
    /// ordinary character / numeric arms adopt it exactly as they adopt any other storage image.
    /// <para>Only BY CONTENT: BY REFERENCE §2023:14.8.2.3.2 requires a pointer formal for a pointer argument, and BY
    /// VALUE GR10 allocates the formal's own description filled by COMPUTE or SET, neither of which a pointer can
    /// send to a non-pointer, so both fail the activation (<see cref="ArgumentAdoption.Unreadable{T}"/>). A group formal is not
    /// routed here either: §2023:14.8.2.2 SR2 makes that pairing a MOVE, which a pointer cannot send. Nor is a formal of
    /// any length but the pointer's 8 (<paramref name="formalWidth"/>; negative = ANY LENGTH, whose length rule
    /// 2c "considered to match"): rule 1's same-length requirement is the pairing's whole conformance, and its
    /// violation is §2023:14.9.4.4 GR3d's EC-PROGRAM-ARG-MISMATCH.
    /// Returns <paramref name="args"/> itself (no allocation) whenever the argument is anything else.</para></summary>
    internal static CobolArg[] WithPointerContent(CobolArg[] args, int i, int formalWidth)
    {
        if (args[i].Mode is not CobolPassMode.Content || PointerImage.OfCarrier(args[i].Carrier) is not { } image
            || formalWidth >= 0 && formalWidth != image.Length)
            return args;
        return ArgumentAdoption.WithCarrier(args, i, ManagedPointer<string>.Cell(image));
    }
}
