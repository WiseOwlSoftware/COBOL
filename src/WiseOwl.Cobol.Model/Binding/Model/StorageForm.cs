// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary>
/// The canonical storage representation of an elementary item or table element.
/// A closed, pure value classification, with no C# strings and no emit logic. It is computed by <c>StorageFormPass</c>
/// and held on <c>DataItem.Storage</c>; <c>DataItem.StoreAsImage</c> is a read-only projection of it. A new
/// representation is a new case (an exhaustive switch makes a missing arm a compile error, not a runtime loud-stmt).
/// <para>The <c>Width</c> carried on some cases is the item's character-image width (<c>ElementaryImageWidth</c>),
/// recorded at construction: the byte-form width for a BINARY, PACKED or float item, the digit count plus any
/// separate-sign position (ISO §2023:13.18.52) for a zoned numeric item, and otherwise the PICTURE length.</para>
/// </summary>
public closed record StorageForm
{
    /// <summary>Native scaled integer: <c>long</c> (≤18 digits) or <c>Int128</c> (>18). Not character-imageable as
    /// itself, but image-capable (its image in its byte form, for example zoned digits, is derived on demand).
    /// <paramref name="Width"/> is that image's width.</summary>
    public sealed record NativeInt(bool Wide, int Digits, int Width) : StorageForm
    {
    }

    /// <summary>Native IEEE float (COMP-1/FLOAT-SHORT) or double (COMP-2). In a record image it is its IEEE bytes,
    /// derived on demand.</summary>
    public sealed record NativeFloat(bool Single, int Width) : StorageForm
    {
    }

    /// <summary>A C# <c>string</c> of exactly <paramref name="Width"/> characters, the fixed-width string-stored case:
    /// alphanumeric / numeric-edited / national / boolean, or a numeric leaf promoted to its image because a
    /// character channel uses it, for example a whole-group operand (§2023:14.9.25.4 GR4). <paramref
    /// name="Category"/> is retained so the numeric pipeline decodes and encodes those images and so the
    /// promoted-numeric sub-case (<c>Category is Numeric</c>) is what <c>DataItem.StoreAsImage</c> answers.</summary>
    public sealed record CharImage(int Width, PicCategory Category) : StorageForm
    {
    }

    /// <summary>A Tier-B REDEFINES view: a typed (offset, width) window over the class's one shared character area.
    /// Assigned only to a non-canonical Tier-B member that is not image-promoted; a promoted numeric leaf is
    /// <see cref="CharImage"/>(Numeric) instead.</summary>
    public sealed record TierBWindow(RedefinesClass Class, int Offset, int Width) : StorageForm
    {
    }

    // Every numeric leaf kind has a pinned byte form (NumericByteForm), so TierBWindow serves them all: there is no
    // separate window kind for numeric byte views.

    /// <summary>An out-of-line OCCURS DYNAMIC table (<c>CobolDynTable&lt;T&gt;</c>). <paramref name="Element"/> is
    /// the per-occurrence element's form: image-promoted by the same rule as any leaf, so a numeric element a
    /// character channel writes is <see cref="CharImage"/>. The table itself is never
    /// character-image (an item-level query short-circuits on IsDynamicTable).</summary>
    public sealed record DynamicTable(StorageForm Element) : StorageForm
    {
    }

    /// <summary>A DYNAMIC LENGTH elementary item (ISO §2023:8.5.1.10 / §2023:13.18.19; COBOL-2014): a variable-length,
    /// minimum-length-zero native <c>string</c> whose current length varies at runtime. Never a fixed character
    /// image: a dynamic-length item makes its enclosing group a variable-length group (§2023:8.5.1.12), so an item-level
    /// query short-circuits on it just like <see cref="DynamicTable"/>. <paramref name="Category"/> is Alphanumeric
    /// (PIC X) or National (PIC N), §2023:13.18.19.4 GR1. <paramref name="MaxSize"/> is the maximum character count: the
    /// bound from the LIMIT phrase (§2023:13.18.19.4 GR2), or the implementor-defined maximum when none is written.</summary>
    public sealed record DynamicString(PicCategory Category, int MaxSize) : StorageForm
    {
    }

    /// <summary>A .NET object reference. Carries the whole §2023:13.18.60.2 description (kind × FACTORY × ONLY ×
    /// name) rather than a class name, so the storage form and <c>PicInfo.Carrier</c> derive the emitted type
    /// from one place: <c>ObjectRefDescriptor.Class</c>. Zero character positions.</summary>
    public sealed record ObjectRef(ObjectRefDescriptor Desc) : StorageForm
    {
    }

    /// <summary>A data pointer (<c>ManagedPointer</c>). Zero character positions.</summary>
    public sealed record PointerRef : StorageForm
    {
    }

    /// <summary>A program pointer (<c>ProgramPointer</c>, the address of an outermost program, ISO §2023:13.18.60
    /// GR24). Zero character positions (representation is implementor-defined, this
    /// implementation's is the managed identity carrier, never storage bytes).</summary>
    public sealed record ProgramPointerRef : StorageForm
    {
    }

    /// <summary>A function pointer (<c>FunctionPointer</c>, the address of a function, ISO §2023:13.18.60.4 GR26).
    /// Zero character positions, exactly like its ProgramPointerRef twin (GR26 leaves the
    /// representation implementor-defined, this implementation's is the managed identity carrier).</summary>
    public sealed record FunctionPointerRef : StorageForm
    {
    }

    /// <summary>A message tag (<c>MessageTag</c>, ISO §2023:13.18.60.4 GR9). Zero character positions, like
    /// its function-pointer sibling (GR9 leaves the representation implementor-defined, DOC-A.1-212: the managed slot).</summary>
    public sealed record MessageTagRef : StorageForm
    {
    }

    /// <summary>A USAGE INDEX cell (a <c>long</c> occurrence number). Its image is the 8-byte occurrence number,
    /// <paramref name="Width"/> character positions.</summary>
    public sealed record IndexCell(int Width) : StorageForm
    {
    }
}
