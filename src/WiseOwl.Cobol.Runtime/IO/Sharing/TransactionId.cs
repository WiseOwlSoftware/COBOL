// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.IO.Sharing;

/// <summary>The name of one transaction of a run unit: drawn at random, the same in every file the transaction changes, and a new one after each COMMIT and ROLLBACK
/// (<see cref="RunUnitChanges"/>). The files a transaction keeps are named by it, so no two transactions meet in one name.</summary>
internal readonly record struct TransactionId(Guid Value)
{
    /// <summary>A WIRE VALUE: the length of an id in a log.</summary>
    internal const int Bytes = 16;

    internal static TransactionId Draw() => new(Guid.NewGuid());

    /// <summary>A WIRE VALUE: the id as the names of a transaction's files carry it, 32 lower-case hexadecimal digits.</summary>
    public override string ToString() => Value.ToString("N");

    internal static bool TryParse(ReadOnlySpan<char> text, out TransactionId id)
    {
        bool isOne = Guid.TryParseExact(text, "N", out var value);
        id = new(value);
        return isOne;
    }

    /// <summary>A WIRE VALUE: the bytes in the order of <see cref="ToString"/>.</summary>
    internal void WriteTo(Span<byte> into) => Value.TryWriteBytes(into, bigEndian: true, out _);

    internal static TransactionId ReadFrom(ReadOnlySpan<byte> from) => new(new Guid(from[..Bytes], bigEndian: true));
}
