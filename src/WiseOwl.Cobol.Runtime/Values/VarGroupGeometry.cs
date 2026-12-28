// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Runtime.CompilerServices;
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Control.Signals;
using WiseOwl.Cobol.Runtime.Values.Text;

namespace WiseOwl.Cobol.Runtime.Values;

/// <summary>
/// Where each atom of a §2023:8.5.1.12 layout lies in a <see cref="CobolVarGroup"/> carrier, and the correspondence of two
/// compatible layouts (the geometry the conversion, <see cref="VarGroupConversion"/>, and the comparison,
/// <see cref="VarGroupComparison"/>, both read). A component's ordinal in <see cref="CobolVarGroup.Components"/>, every other
/// atom's character offset in <see cref="CobolVarGroup.Fixed"/> (components contribute nothing to the fixed run). The
/// dependency runs one way: conversion and comparison read this, this reads <see cref="GroupCompatibility"/>, which reads
/// <see cref="GroupAtom"/>.
/// </summary>
internal sealed class VarGroupGeometry
{
    private readonly GroupAtom[] _atoms;
    private readonly int[] _fixedAt;

    /// <summary>Each atom's component ordinal: a component's own, the first component's of a fixed table of variable-length
    /// elements, -1 for any other atom.</summary>
    public readonly int[] Ordinal;

    /// <summary>The number of components a carrier in this shape holds.</summary>
    public readonly int ComponentCount;

    /// <summary>The characters of a carrier's fixed run in this shape.</summary>
    public int FixedLength => _fixedAt[^1];

    private VarGroupGeometry(GroupAtom[] atoms)
    {
        _atoms = atoms;
        _fixedAt = new int[atoms.Length + 1];
        Ordinal = new int[atoms.Length];
        int at = 0, ord = 0;
        for (int i = 0; i < atoms.Length; i++)
        {
            _fixedAt[i] = at;
            Ordinal[i] = -1;
            if (atoms[i].IsComponent) Ordinal[i] = ord++;
            else if (atoms[i].HoldsVariableElements)
            {
                var element = Of(ElementShape(atoms[i]));
                Ordinal[i] = ord;
                at += atoms[i].Occurs * element.FixedLength;
                ord += atoms[i].Occurs * element.ComponentCount;
            }
            else at += atoms[i].Chars;
        }
        _fixedAt[atoms.Length] = at;
        ComponentCount = ord;
    }

    private string? _spaceImage;
    private CobolVarGroup?[]? _blanks;
    private bool _blanksKnown;

    /// <summary>The space-filled fixed run of this shape. §2023:14.9.25.4 GR9b fills the excess part of a longer receiver so: a dynamic-length item
    /// is empty, a dynamic-capacity table's elements are space filled, and "All other character positions are filled with space characters".
    /// A position of a national item, one in a table's group element included, takes the national space (§2023:8.1.2). Every other position is
    /// one alphanumeric space, the bytes of a bit or numeric item among them: neither has a space of its own, and the rule fills positions, not values.
    /// §2023:14.6.9.2 and §2023:14.6.9.3 name the same spaces for the elements a table lacks.</summary>
    public string SpaceImage => _spaceImage ??= Spaces();

    private string Spaces()
    {
        var sb = new System.Text.StringBuilder(FixedLength);
        foreach (var a in _atoms)
        {
            if (a.IsComponent) continue;
            if (a.HoldsVariableElements)
                for (int n = 0; n < a.Occurs; n++) sb.Append(Of(ElementShape(a)).SpaceImage);
            else sb.Append(RunSpaces(a, 0, a.Chars));
        }
        return sb.ToString();
    }

    /// <summary><see cref="SpaceImage"/> over the group's storage: with each dynamic-capacity table's one-element reservation, spaces, in place
    /// (<see cref="StorageAt"/>).</summary>
    public string StorageSpaces()
    {
        var sb = new System.Text.StringBuilder();
        foreach (var a in _atoms)
            if (a.HoldsVariableElements)
                for (int n = 0; n < a.Occurs; n++) sb.Append(Of(ElementShape(a)).StorageSpaces());
            else sb.Append(a.IsComponent ? new string(' ', a.Chars) : RunSpaces(a, 0, a.Chars));
        return sb.ToString();
    }

    /// <summary>The characters [<paramref name="from"/>, <paramref name="to"/>) of the space-filled content (<see cref="Content"/>) of atom
    /// <paramref name="a"/>, a table's occurrences end to end. An occurrence of fewer bits than its bytes hold has the space's leading bits.</summary>
    public static string SpaceFill(GroupAtom a, int from, int to) =>
        a.ElementBits == 0 ? RunSpaces(a, from, to)
        : Repeated(new string(' ', a.ElementChars - 1) + (char)(' ' & 0xFF << (BitsPerByte - a.ElementBits % BitsPerByte)), from, to);

    private const int BitsPerByte = 8;

    /// <summary>The characters [<paramref name="from"/>, <paramref name="to"/>) of atom <paramref name="a"/> where it lies in the space-filled fixed run.</summary>
    private static string RunSpaces(GroupAtom a, int from, int to) =>
        a.National ? Repeated(NationalImage.SpacesFor(NationalImage.BytesPerNational, NationalImage.BytesPerNational), from, to)
        : a.Element is { } e && Of(e) is { HoldsNational: true } element ? Repeated(element.SpaceImage, from, to)
        : new string(' ', Math.Max(0, to - from));

    private static string Repeated(string period, int from, int to) =>
        string.Create(Math.Max(0, to - from), (period, from), static (span, s) =>
        {
            for (int i = 0; i < span.Length; i++) span[i] = s.period[(s.from + i) % s.period.Length];
        });

    /// <summary>The characters of atom <paramref name="a"/>'s <see cref="Content"/>: its own, or a packed table's occurrences at whole bytes each.</summary>
    public static int ContentChars(GroupAtom a) => a.Packed ? a.Occurs * a.ElementChars : a.Chars;

    /// <summary><paramref name="content"/> as atom <paramref name="a"/> holds it in the fixed run: cut or space filled to its extent, a packed table's
    /// occurrences side by side. <paramref name="over"/> is what the atom held, whose filler bits a packed table keeps.</summary>
    public static string Fitted(GroupAtom a, string content, string over = "")
    {
        int chars = ContentChars(a);
        string full = content.Length < chars ? content + SpaceFill(a, content.Length, chars) : CobolString.Store(content, chars);
        if (!a.Packed) return full;
        var image = over.PadRight(a.Chars, '\0').ToCharArray(0, a.Chars);
        for (int n = 0; n < a.Occurs; n++)
            CobolBits.WriteWindowInto(image, n * a.ElementBits, CobolBits.ReadWindow(full, n * a.ElementChars * BitsPerByte, a.ElementBits));
        return new string(image);
    }

    /// <summary>A packed table's characters <paramref name="image"/> as its occurrences at whole bytes each, the form a dynamic-capacity table's content
    /// has: those the image holds, at most <paramref name="used"/>.</summary>
    private static string Unpacked(GroupAtom a, string image, int used)
    {
        var sb = new System.Text.StringBuilder(ContentChars(a));
        for (int n = 0; n < Math.Min(a.Occurs, used) && n * a.ElementBits < image.Length * BitsPerByte; n++)
            sb.Append(CobolBits.Pack(CobolBits.ReadWindow(image, n * a.ElementBits, a.ElementBits)));
        return sb.ToString();
    }

    /// <summary><paramref name="run"/>, the fixed run of atoms [<paramref name="from"/>, <paramref name="to"/>), extended to those atoms' length
    /// with their spaces; a longer run is itself.</summary>
    public string Extended(string run, int from, int to)
    {
        int start = _fixedAt[from], width = FixedChars(from, to);
        return run.Length >= width ? run : run + SpaceImage[(start + run.Length)..(start + width)];
    }

    /// <summary><paramref name="run"/>, compared with the longer run of <paramref name="length"/> characters that begins at atom
    /// <paramref name="from"/> of this shape, extended to its length with this shape's spaces.</summary>
    public string Extending(string run, int length, int from) =>
        run + SpaceImage[(_fixedAt[from] + run.Length)..(_fixedAt[from] + length)];

    /// <summary>A position of the fixed run of this shape is a national one.</summary>
    private bool HoldsNational => SpaceImage.Contains('\0');

    /// <summary>The space-filled element of each component that is a table of group elements holding national items, else null; null when no
    /// component is one. The receiving store fills every other table itself (<see cref="CobolVarGroup.StoreTableComponent{T}"/>).</summary>
    public CobolVarGroup?[]? Blanks
    {
        get
        {
            if (_blanksKnown) return _blanks;
            var blanks = new CobolVarGroup?[ComponentCount];
            for (int i = 0; i < _atoms.Length; i++)
            {
                if (_atoms[i].Element is not { } e) continue;
                var element = Of(e);
                if (_atoms[i].IsComponent)
                {
                    if (!_atoms[i].National && (element.HoldsNational || element.Blanks is not null)) blanks[Ordinal[i]] = element.Blank();
                }
                else if (_atoms[i].HoldsVariableElements && element.Blanks is { } inner)
                    for (int n = 0; n < _atoms[i].Occurs; n++) inner.CopyTo(blanks, Ordinal[i] + n * inner.Length);
            }
            _blanks = Array.TrueForAll(blanks, static b => b is null) ? null : blanks;
            _blanksKnown = true;
            return _blanks;
        }
    }

    /// <summary>True when <paramref name="content"/>, atom <paramref name="i"/>'s, is a space fill, of its occurrences or of the run it lies in.</summary>
    public bool IsSpaces(int i, string content) =>
        content == SpaceFill(_atoms[i], 0, content.Length) || content == RunSpaces(_atoms[i], 0, content.Length);

    /// <summary>The space-filled carrier of this shape: its spaces, and no component carried, which each receiving store gives §2023:14.9.25.4
    /// GR9b's fill.</summary>
    private CobolVarGroup Blank() => WithBlanks(CobolVarGroup.OfImage(SpaceImage));

    /// <summary><paramref name="v"/>, a carrier of this shape, with each component's space-filled element stated (<see cref="Blanks"/>), the
    /// occurrences of its nested components included.</summary>
    public CobolVarGroup WithBlanks(CobolVarGroup v)
    {
        if (Blanks is not { } blanks) return v;
        var components = new VarComponent[Math.Max(v.Components.Length, blanks.Length)];
        for (int k = 0; k < components.Length; k++)
        {
            var c = k < v.Components.Length ? v.Components[k] : VarComponent.NotCarried;
            components[k] = k < blanks.Length ? c with { Blank = blanks[k] } : c;
        }
        for (int i = 0; i < _atoms.Length; i++)
            if (IsNested(_atoms[i]) && components[Ordinal[i]].Elements is { } elements)
            {
                var element = Of(ElementShape(_atoms[i]));
                components[Ordinal[i]] = components[Ordinal[i]] with { Elements = Array.ConvertAll(elements, element.WithBlanks) };
            }
        return v with { Components = components };
    }

    /// <summary>The pair plans already worked out, keyed by the two atom arrays' references (weakly: a plan lives as long as
    /// both arrays do). The compiler states each distinct array once, as a static field (<c>GroupAtomTable</c>), so a statement or a boundary that runs again meets the same two references and skips the §2023:8.5.1.12 walk.</summary>
    private static readonly ConditionalWeakTable<GroupAtom[], ConditionalWeakTable<GroupAtom[], GroupPair>>
        s_pairPlans = new();

    /// <summary>The per-array geometry already worked out, keyed by the array's reference (see <see cref="s_pairPlans"/>).</summary>
    private static readonly ConditionalWeakTable<GroupAtom[], VarGroupGeometry> s_geometries = new();

    /// <summary>The geometry of <paramref name="atoms"/>, worked out once per array.</summary>
    public static VarGroupGeometry Of(GroupAtom[] atoms) => s_geometries.GetValue(atoms, static a => new VarGroupGeometry(a));

    /// <summary>The correspondence of two compatible layouts, in the form the pair takes them: the segment boundaries of
    /// <see cref="VarGroupConversion.Reshape"/>, <see cref="VarGroupConversion.Overlay"/> and
    /// <see cref="VarGroupComparison.Compare"/>. Worked out once per pair of arrays (<see cref="s_pairPlans"/>); a pair that
    /// is not compatible is never cached, it is the internal fault below.</summary>
    public static GroupPair Correspondence(GroupAtom[] a, GroupAtom[] b)
    {
        var plans = s_pairPlans.GetValue(a, static _ => new());
        if (plans.TryGetValue(b, out var known)) return known;
        var pair = GroupCompatibility.Pair(a, b, out var why)
            ?? throw new InvalidOperationException(
                $"internal error: a variable-length group carrier was taken across an incompatible pair ({why!.Kind}) — "
                + "the §2023:8.5.1.12 relation should have refused it");
        plans.TryAdd(b, pair);
        return pair;
    }

    /// <summary>The one test for a nested component: a dynamic-capacity table whose element is
    /// itself a variable-length group, its element atoms hold a component. The emitted composer carries exactly these
    /// tables in <see cref="VarComponent.Elements"/> (<c>GroupImageCodec</c>'s nested arm, gated on the same declared shape).</summary>
    public static bool IsNested(GroupAtom t) =>
        t.Kind is GroupAtomKind.DynamicTable && t.Element is { } e && GroupCompatibility.HasComponent(e);

    /// <summary>Whether the pair of corresponding tables (<paramref name="a"/>, <paramref name="b"/>) is taken element by
    /// element, each occurrence a carrier of its own: one of them, dynamic or fixed, holds variable-length elements. Any other
    /// table is its occurrences' characters end to end.</summary>
    public static bool ByElement(GroupAtom a, GroupAtom b) =>
        IsNested(a) || IsNested(b) || a.HoldsVariableElements || b.HoldsVariableElements;

    /// <summary>A table atom's element shape: its element's atoms, or one run of fixed material for an elementary element.</summary>
    public static GroupAtom[] ElementShape(GroupAtom t) => t.Element
        ?? (t.National ? s_nationalElements.GetOrAdd(t.ElementChars, static n => [new GroupAtom(GroupAtomKind.Fixed, n, n) { National = true }])
            : GroupCompatibility.FixedRun(t.ElementChars));

    /// <summary>The shape of an elementary national element, once per length (<see cref="ElementShape"/>).</summary>
    private static readonly System.Collections.Concurrent.ConcurrentDictionary<int, GroupAtom[]> s_nationalElements = new();

    /// <summary>The fixed-run characters of atoms [<paramref name="from"/>, <paramref name="to"/>): contiguous,
    /// because the components among them contribute nothing to the fixed run.</summary>
    public string FixedSlice(CobolVarGroup v, int from, int to)
    {
        int start = Math.Min(_fixedAt[from], v.Fixed.Length);
        return v.Fixed[start..Math.Min(_fixedAt[to], v.Fixed.Length)];
    }

    /// <summary>Everything the carrier's fixed run holds from atom <paramref name="from"/> on: the run after the last
    /// corresponding item, whatever its length. Two methods of one slot may describe it at different lengths (ISO
    /// §2023:9.3.8.2.3 asks two variable-length groups only to be compatible and their variable-length items to correspond), so a
    /// carrier that crossed such a slot has the length its sender gave it, not the one the shape states.</summary>
    public string FixedTail(CobolVarGroup v, int from) => v.Fixed[Math.Min(_fixedAt[from], v.Fixed.Length)..];

    /// <summary>The character count of atoms [<paramref name="from"/>, <paramref name="to"/>) in the fixed run.</summary>
    public int FixedChars(int from, int to) => _fixedAt[to] - _fixedAt[from];

    /// <summary>Where atom <paramref name="i"/> starts in the group's storage, its fixed run with each dynamic-capacity
    /// table's one-element reservation in place (§2023:8.5.1.12.3: such a table counts "the length of a single element";
    /// <c>StorageCell.RunOf</c> cuts the reservations out of a cell's image): the positions a receiving reference is
    /// recorded in (<see cref="ReceivingReferences"/>).</summary>
    public int StorageAt(int i)
    {
        int at = 0;
        for (int j = 0; j < i; j++) at += _atoms[j].Chars;
        return at;
    }

    /// <summary>Atom <paramref name="i"/>'s content: a component's carried string (null when the carrier did not
    /// carry it), a fixed table's characters of the fixed run, the occurrences of a <see cref="GroupAtom.Packed"/> one at whole bytes each. A nested component has no characters; read through a
    /// shape that does not say so, its empty string would compare or move as if the table were empty: loud instead.</summary>
    public string? Content(CobolVarGroup v, int i) =>
        _atoms[i].IsComponent
            ? !v.HasDyn(Ordinal[i]) ? null
              : v.ElementsAt(Ordinal[i]) is not null && !IsNested(_atoms[i])
                  ? NotImplemented.Value<string>("a table of variable-length elements inside a variable-length group "
                      + "whose layout cannot be stated (a USAGE BIT leaf; ISO §2023:14.6.9.3)")
              : v.Components[Ordinal[i]].Content
            : _atoms[i].Packed ? Unpacked(_atoms[i], FixedSlice(v, i, i + 1), _atoms[i].Kind is GroupAtomKind.OdoTable ? v.TableOccurrences ?? int.MaxValue : int.MaxValue)
            : FixedSlice(v, i, i + 1);

    /// <summary>The number of occurrences of the fixed table of variable-length elements <paramref name="i"/> that
    /// <paramref name="v"/> carries: all of them, or for an OCCURS DEPENDING one the value of the DEPENDING operand
    /// (§2023:14.6.9.1), whose carrier holds the used occurrences' components and no more.</summary>
    private int CarriedOccurrences(CobolVarGroup v, int i)
    {
        int each = Of(ElementShape(_atoms[i])).ComponentCount, n = 0;
        while (n < _atoms[i].Occurs && v.HasDyn(Ordinal[i] + n * each)) n++;
        return n;
    }

    /// <summary>Table atom <paramref name="i"/>'s occurrences, each a carrier in the shape of the table's element:
    /// a nested component's carried occurrence carriers; otherwise the table's characters
    /// (<see cref="Content"/>) cut at one element's width, each the carrier of a fixed-length element; a fixed table of
    /// variable-length elements the window each carried occurrence takes in the carrier. Null when the sender did not
    /// carry the component.</summary>
    public CobolVarGroup[]? Occurrences(CobolVarGroup v, int i)
    {
        if (_atoms[i].IsComponent && IsNested(_atoms[i]))
            return v.HasDyn(Ordinal[i]) ? v.ElementCarriersAt(Ordinal[i]) : null;
        if (_atoms[i].HoldsVariableElements)
        {
            var element = Of(ElementShape(_atoms[i]));
            var slices = new CobolVarGroup[CarriedOccurrences(v, i)];
            for (int n = 0; n < slices.Length; n++)
                slices[n] = v.Slice(_fixedAt[i] + n * element.FixedLength, element.FixedLength,
                    Ordinal[i] + n * element.ComponentCount, element.ComponentCount);
            return slices;
        }
        return Content(v, i) is { } chars
            ? Array.ConvertAll(CobolVarGroup.Occurrences(chars, _atoms[i].ElementChars), static x => CobolVarGroup.OfImage(x))
            : null;
    }

    /// <summary>Atoms [<paramref name="from"/>, end) of <paramref name="v"/> as the characters they occupy in the
    /// group's contiguous image (§2023:8.5.1.11.2): fixed material, each component's content, each nested table's
    /// occurrences at their own extents, what the end of a §2023:8.8.4.2.17 comparison compares with the other group's
    /// end, and with spaces where that one has ended.</summary>
    public string Contiguous(CobolVarGroup v, int from) => Contiguous(v, from, spaces: false);

    /// <summary>The spaces <see cref="Contiguous(CobolVarGroup, int)"/> of the same carrier is compared with where the other group has ended.</summary>
    public string ContiguousSpaces(CobolVarGroup v, int from) => Contiguous(v, from, spaces: true);

    private string Contiguous(CobolVarGroup v, int from, bool spaces)
    {
        var sb = new System.Text.StringBuilder();
        for (int i = from; i < _atoms.Length; i++)
        {
            if (IsNested(_atoms[i]) || _atoms[i].HoldsVariableElements)
            {
                var shape = Of(ElementShape(_atoms[i]));
                foreach (var e in Occurrences(v, i) ?? []) sb.Append(shape.Contiguous(e, 0, spaces));
            }
            else if (!_atoms[i].IsComponent)
            {
                string run = FixedSlice(v, i, i + 1);
                sb.Append(spaces ? RunSpaces(_atoms[i], 0, run.Length) : run);
            }
            else if (Content(v, i) is { } content)
                sb.Append(spaces ? SpaceFill(_atoms[i], 0, content.Length) : content);
        }
        return sb.ToString();
    }
}
