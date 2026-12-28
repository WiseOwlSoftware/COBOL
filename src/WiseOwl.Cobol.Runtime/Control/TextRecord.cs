// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Values.Text;

namespace WiseOwl.Cobol.Runtime.Control;

/// <summary>The characters of a detached record (<see cref="ManagedPointer{T}.Cell"/>): the record of an argument passed BY CONTENT (ISO §2023:14.2.3 GR9), or a RETURNING item
/// described with ANY LENGTH. They are a string until the record or a part of it is passed on BY REFERENCE. From then on they stand in a <see cref="StorageCell"/>, so that every
/// formal parameter laid over them occupies "the same storage area as the argument" (§2023:14.2.3 GR8).</summary>
internal sealed class TextRecord(string content)
{
    private const int NationalBits = NationalImage.BytesPerNational * CobolBits.BitsPerByte;

    private string _content = content;

    /// <summary>The area the characters stand in, or null while they are <see cref="_content"/>.</summary>
    private CellPointer? _area;

    /// <summary>The cell whose first component is the characters, once a part of them was treated by itself; null before, and when they stand in <see cref="_area"/>.</summary>
    private StorageCell? _parts;

    /// <summary>The number of bits a position takes in <see cref="_area"/>.</summary>
    private int _bits;

    /// <summary>The number of positions in <see cref="_area"/>; negative for a dynamic-length item, which is a component of the cell and has its own length.</summary>
    private int _positions;

    /// <summary>The characters of the record.</summary>
    public string Content
    {
        get => _area is not { } area ? _parts?.DynAt(0) ?? _content
            : _positions < 0 ? _bits == NationalBits ? NationalImage.FromStorage(area.Cell.DynAt(0)) : area.Cell.DynAt(0)
            : _positions == 0 ? ""
            : _bits switch
            {
                1 => area.Cell.BitWindow(0, _positions),
                NationalBits => area.Cell.NationalWindow(0, _positions),
                _ => area.Cell.Window(1, _positions),
            };
        set
        {
            if (_area is not { } area)
            {
                if (_parts is { } parts) parts.SetDynAt(0, value);
                else _content = value;
            }
            else if (_positions < 0) area.Cell.SetDynAt(0, _bits == NationalBits ? NationalImage.Bytes(value) : value);
            else if (value.Length != _positions) (_area, _parts, _content) = (null, null, value);   // an ANY LENGTH item has one length in one activation (§2023:13.18.2.4 GR1): this is the next one's record
            else if (_positions == 0) return;
            else if (_bits == 1) area.Cell.StoreBitWindow(0, value);
            else if (_bits == NationalBits) area.Cell.StoreNationalWindow(0, _positions, value);
            else area.Cell.StoreWindow(1, _positions, value);
        }
    }

    /// <summary>The characters where they stand, whose parts are read and stored there.</summary>
    /// <param name="maxSize">The maximum size the description of a dynamic-length formal over the record gives, or null for a formal of fixed length.</param>
    /// <param name="limit">The maximum a store through that formal keeps to.</param>
    public HeldCharacters Characters(int? maxSize, int limit)
    {
        var position = _area is null ? CellPosition.Character : _bits switch { 1 => CellPosition.Bit, NationalBits => CellPosition.National, _ => CellPosition.Character };
        if (_area is { } area && _positions >= 0) return new CellCharacters(area.Cell, position is CellPosition.Character ? 1 : 0, _positions, position);
        var cell = _area?.Cell ?? (_parts ??= new StorageCell("").SeedDyn(0, _content));
        // a dynamic-length item of usage bit holds its boolean characters
        var content = new DynamicCharacters(cell, 0, position is CellPosition.National, maxSize ?? int.MaxValue, limit);
        return maxSize is null ? new CellCharacters(content.Held, content.From, content.Positions, content.Position) : content;
    }

    /// <summary>The area the record occupies.</summary>
    /// <param name="bits">The number of bits one position takes in it.</param>
    /// <param name="component">Whether the record is a dynamic-length item, whose content is a component of the cell (<see cref="StorageCell.DynAt"/>) and has no position in it.</param>
    public CellPointer Area(int bits, bool component)
    {
        if (_area is { } standing) return standing;
        (_content, _parts) = (Content, null);
        (_bits, _positions) = (bits, component ? -1 : _content.Length);
        // a dynamic-length item of usage bit holds its boolean characters
        string image = bits == NationalBits ? NationalImage.Bytes(_content) : bits == 1 && !component ? CobolBits.Pack(_content) : _content;
        return _area = new CellPointer(component ? new StorageCell("").SeedDyn(0, image) : new StorageCell(image), 0) { Component = component };
    }
}
