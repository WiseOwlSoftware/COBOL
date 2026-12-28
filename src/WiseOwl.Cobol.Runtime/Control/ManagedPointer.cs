// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Values;

namespace WiseOwl.Cobol.Runtime.Control;

/// <summary>
/// The one managed-reference carrier base. Untyped view for the opaque ABI;
/// the typed accessor lives on <see cref="ManagedPointer{T}"/>. <see cref="Null"/> is the NULL pointer state
/// (an OMITTED argument, an unset data-pointer, a freed BASED item).
/// </summary>
[GeneratedCodeCallable]
public abstract class ManagedPointer
{
    /// <summary>The NULL carrier (OMITTED argument / NULL pointer, ISO §2023:14.9.4.4 GR11-12).</summary>
    [GeneratedCodeCallable]
    public static readonly ManagedPointer Null = new NullManagedPointer();

    /// <summary>Store <paramref name="value"/> into the referenced storage when the carried type can hold it, the
    /// type-erased face of <see cref="ManagedPointer{T}.Value"/>, for a delivery whose sender and receiver are
    /// described differently but conform (§2023:14.8.3.3 rule 1, an object reference of a class conforms
    /// to a receiver of a superclass or a universal one "as if a SET statement were performed", so the sender's
    /// carrier type is a subclass of the receiver's). False when it cannot: a pair no conformance rule admits.</summary>
    internal virtual bool TryAssign(object? value) => false;

    /// <summary>The referenced storage's current content without its static type, the reading twin of <see cref="TryAssign"/>; null for a carrier of no
    /// storage.</summary>
    internal virtual object? Content => null;

    /// <summary>The CLR type the referenced storage is described by when it is an object reference (the class or interface of its description, <see cref="CobolObject"/> for a
    /// universal one), null for every other carrier.</summary>
    internal virtual Type? ObjectReferenceType => null;

    /// <summary>The reference an object-reference carrier (<see cref="ObjectReferenceType"/>) holds, read without its static type.</summary>
    internal virtual object? ObjectReferenceValue => null;

    /// <summary>The kind of item the carrier reaches, as a run-time message names it to the user of the program; no message shows a type of the runtime.</summary>
    internal virtual string ItemKind => "an address";

    /// <summary>True for the NULL carrier.</summary>
    [GeneratedCodeCallable]
    public virtual bool IsNull => false;

    /// <summary>Data-pointer equality (ISO §2023:8.8.4.2.16 / §2023:8.8.4.2, "equal if they reference the same
    /// address"): structural over (storage cell, byte offset) for window pointers; two NULLs are equal; an
    /// accessor carrier compares by instance (the CALL-ABI closures carry no address identity).</summary>
    /// <param name="a">One pointer; null is the address NULL.</param>
    /// <param name="b">The other pointer; null is the address NULL.</param>
    [GeneratedCodeCallable]
    public static bool SameTarget(ManagedPointer? a, ManagedPointer? b)
    {
        if (a is null || a.IsNull) return b is null || b.IsNull;
        if (b is null || b.IsNull) return false;
        if (a is CellPointer wa && b is CellPointer wb)
            return ReferenceEquals(wa.Cell, wb.Cell) && wa.Offset == wb.Offset;
        if (a is ForeignAddress fa && b is ForeignAddress fb) return fa.Image == fb.Image;   // the same unresolved eight positions
        return ReferenceEquals(a, b);
    }

    /// <summary>A window pointer at <paramref name="offset"/> character positions into <paramref name="cell"/>
    /// (the ADDRESS OF / ALLOCATE value shape).</summary>
    /// <param name="cell">The storage area.</param>
    /// <param name="offset">The 0-based character position in the area.</param>
    [GeneratedCodeCallable]
    public static ManagedPointer At(StorageCell cell, long offset) => new CellPointer(cell, offset);

    private sealed class NullManagedPointer : ManagedPointer
    {
        public override bool IsNull => true;
    }
}

/// <summary>
/// The typed managed-reference carrier. Two main construction modes: <see cref="OverField"/>, an
/// accessor over the owner's native field (WORKING-STORAGE stays unboxed; only the genuine alias carries
/// indirection), and <see cref="Cell"/>, a standalone storage cell (BY CONTENT copies, literals, ALLOCATE).
/// </summary>
/// <typeparam name="T">The carried storage type: <see cref="long"/> for a native fixed-point item,
/// <see cref="string"/> for character storage (alphanumeric / edited / zoned image / whole-group image).</typeparam>
[GeneratedCodeCallable]
public sealed class ManagedPointer<T> : ManagedPointer
{
    private readonly Func<T> _get;
    private readonly Action<T> _set;

    private readonly bool _omittedArgument;

    /// <summary>What this view is a window of (<see cref="TextViews"/>), or null for a carrier that is
    /// not a view the CALL ABI composes: the next adaptation reads it to build its view over the underlying storage
    /// instead of over this view, so a formal passed on through N activations stays one indirection deep.</summary>
    internal object? ViewTag { get; private init; }

    /// <summary>The function result this pointer reaches as its image (<see cref="FunctionResult.Carrier"/>), or null.</summary>
    internal FunctionResult? Result { get; private init; }

    /// <summary>The pointer to <paramref name="result"/>'s image.</summary>
    internal static ManagedPointer<T> OverResult(FunctionResult result, Func<T> get, Action<T> set) => new(get, set) { Result = result };

    /// <summary>The record this pointer is the carrier of, when it is a detached record of characters (<see cref="Cell"/>); null for every other carrier.</summary>
    internal TextRecord? Record { get; private init; }

    /// <summary>The store of a view over storage that a store through the formal can grow (<see cref="OverStorage"/>),
    /// which takes the receiving references the activated element made; null for every other carrier.</summary>
    private readonly Action<T, ReceivingReferences?>? _overStorage;

    /// <summary>The fresh area this view's value was copied into (<see cref="Watch"/>), whose receiving references the
    /// store hands to <see cref="_overStorage"/>.</summary>
    private CellPointer? _watched;

    private ManagedPointer(Func<T> get, Action<T> set, bool omittedArgument = false,
        Action<T, ReceivingReferences?>? overStorage = null)
    {
        _get = get;
        _set = set;
        _omittedArgument = omittedArgument;
        _overStorage = overStorage;
    }

    /// <summary>A by reference view of the argument's storage whose store can create storage: a fixed
    /// table of the formal opposite a dynamic-capacity table of the argument, where a store through an occurrence past the
    /// capacity creates it (ISO §2023:8.5.1.9.3; §2023:14.2.3 GR8). <paramref name="store"/> receives the value and the receiving
    /// references the activated element made in the fresh area the value was copied into (<see cref="Watch"/>), or null
    /// when nothing recorded them (the view stored into directly).</summary>
    /// <param name="get">Reads the value from the argument's storage.</param>
    /// <param name="store">Writes the value into it.</param>
    [GeneratedCodeCallable]
    public static ManagedPointer<T> OverStorage(Func<T> get, Action<T, ReceivingReferences?> store) =>
        new(get, v => store(v, null), overStorage: store);

    /// <summary>The activated element has filled the fresh area <paramref name="area"/> from this view (<c>CobolArgAdapt.Area</c>;
    /// §2023:14.2.3 GR8 realized by a copy): from now on the area records the receiving references made through it, and the
    /// store back hands them to the view. A no-op for a view that cannot create storage: every carrier but
    /// <see cref="OverStorage"/>'s.</summary>
    /// <param name="area">The fresh area, as <c>CobolArgAdapt.Area</c> returned it.</param>
    [GeneratedCodeCallable]
    public void Watch(ManagedPointer area)
    {
        if (_overStorage is null || area is not CellPointer cell) return;
        cell.Cell.WatchReceiving();
        _watched = cell;
    }

    /// <summary>True for the omitted-argument carrier (ISO §2023:14.9.4.4 GR11): the
    /// §2023:8.8.4.8 omitted-argument condition, <c>CobolArgAdapt.Present</c>, and GR1c's transitive omission (an
    /// omitted formal forwarded as an argument) all read presence through this one test.</summary>
    [GeneratedCodeCallable]
    public override bool IsNull => _omittedArgument;

    /// <summary>An omitted/absent CALL argument's typed carrier: IsNull answers true;
    /// the accessors raise nothing (the omitted-argument exception condition is raised at the reference, <see cref="OmittedFormal"/>).</summary>
    internal static ManagedPointer<T> OmittedArgument(Func<T> get, Action<T> set) => new(get, set, omittedArgument: true);

    /// <summary>An accessor carrier over a native field: reads/writes go straight through to the owner's storage,
    /// the BY REFERENCE "same storage area" semantics (ISO §2023:14.2.3 GR8) with zero indirection on the owner's
    /// own accesses.</summary>
    /// <param name="get">Reads the field.</param>
    /// <param name="set">Writes the field.</param>
    [GeneratedCodeCallable]
    public static ManagedPointer<T> OverField(Func<T> get, Action<T> set) => new(get, set);

    /// <summary>An <see cref="OverField"/> accessor that records <paramref name="tag"/>, the window it is
    /// (<see cref="ViewTag"/>).</summary>
    internal static ManagedPointer<T> OverView(Func<T> get, Action<T> set, object? tag, HeldCharacters? characters = null) =>
        new(get, set) { ViewTag = tag, Characters = characters };

    /// <summary>The characters of a cell this carrier reads and stores and nothing else, when it is such a view (<see cref="StorageCell.Carrier"/> and the
    /// <see cref="TextViews"/> over one); null for a carrier that converts, fits or only computes its value.</summary>
    internal HeldCharacters? Characters { get; private init; }

    /// <summary>A standalone storage cell seeded with <paramref name="initial"/>, the BY CONTENT copy
    /// (ISO §2023:14.2.3 GR9: "a record allocated by the activating element"). Not the ALLOCATE backing: dynamic
    /// storage lives in <see cref="StorageCell"/> behind a <see cref="CellPointer"/> window, because
    /// closures carry no address identity for §2023:8.8.4.2 structural equality and no byte offset for SET Format 10.</summary>
    /// <param name="initial">The content the cell starts with.</param>
    [GeneratedCodeCallable]
    public static ManagedPointer<T> Cell(T initial)
    {
        if (typeof(T) == typeof(string))
        {
            var record = new TextRecord((string)(object)initial!);
            return (ManagedPointer<T>)(object)new ManagedPointer<string>(() => record.Content, v => record.Content = v) { Record = record };
        }
        var box = new T[1] { initial };
        return new(() => box[0], v => box[0] = v);
    }

    internal override bool TryAssign(object? value)
    {
        if (value is T typed) { Value = typed; return true; }
        if (value is null && default(T) is null) { Value = default!; return true; }
        return false;
    }

    internal override object? Content => _get();

    internal override Type? ObjectReferenceType =>
        typeof(T).IsInterface || typeof(CobolObject).IsAssignableFrom(typeof(T)) ? DescribedClass.Type : null;

    /// <summary>The class or interface an object reference typed by <typeparamref name="T"/> is described with, looked up once.</summary>
    private static class DescribedClass
    {
        internal static readonly Type Type = CobolObject.DescribedClassOf(typeof(T));
    }

    internal override string ItemKind =>
        typeof(T) == typeof(string) ? "a character or display numeric item"
        : typeof(T) == typeof(CobolVarGroup) ? "a variable-length group"
        : typeof(T) == typeof(ManagedPointer) ? "a data-pointer"
        : typeof(T) == typeof(ProgramPointer) ? "a program-pointer"
        : typeof(T) == typeof(FunctionPointer) ? "a function-pointer"
        : typeof(T) == typeof(Messaging.MessageTag) ? "a message-tag"
        : ObjectReferenceType is { } described ? described == typeof(CobolObject) ? "a universal object reference" : $"an object reference to '{CobolObject.DeclaredName(described)}'"
        : "a binary or floating-point item";

    internal override object? ObjectReferenceValue => ObjectReferenceType is null ? null : _get();

    /// <summary>The referenced storage's current value (get) / store into the referenced storage (set).</summary>
    [GeneratedCodeCallable]
    public T Value
    {
        get => _get();
        set
        {
            if (_watched is { } area) _overStorage!(value, area.Cell.ReceivedFrom(area.Offset, area.DynBase));
            else _set(value);
        }
    }
}
