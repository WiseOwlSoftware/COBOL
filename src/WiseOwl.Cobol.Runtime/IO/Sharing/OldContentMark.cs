// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Security.Cryptography;

namespace WiseOwl.Cobol.Runtime.IO.Sharing;

/// <summary>
/// What a COMMIT that replaces the content of a plain file writes behind the old content before it cuts that off. Whoever comes later sees by it whether the file was cut: once the log says that the
/// medium has the mark, a file in which it does not stand was. The old content cannot tell that, for other programs rewrite its records and append to it until the COMMIT, and the new content can begin
/// with the same bytes.
/// <para>It has the form of a record, so that a program that appends behind it begins at the beginning of one, and nobody rewrites it, for it is none.</para>
/// </summary>
/// <param name="At">Its place: the end of the old content.</param>
/// <param name="Random">What only this mark has.</param>
internal sealed record OldContentMark(long At, byte[] Random)
{
    /// <summary>A WIRE VALUE: how many random bytes it has.</summary>
    internal const int RandomBytes = 16;

    /// <summary>A mark behind content of <paramref name="length"/> bytes.</summary>
    internal static OldContentMark Behind(long length) => new(length, RandomNumberGenerator.GetBytes(RandomBytes));

    /// <summary>Its bytes in a file of <paramref name="form"/>.</summary>
    internal byte[] Bytes(RecordForm form)
    {
        int head = form.Kind is RecordFormKind.Framed ? (int)RecordFraming.FrameHeadBytes(null, 0) : 0, shortest = head + RandomBytes;
        byte[] bytes = new byte[shortest + (form.Kind is RecordFormKind.Lines ? 1 : form.LackingBehind(At + shortest))];
        if (head > 0) RecordFraming.EncodeFrameHead(bytes, RandomBytes, null, null);
        for (int i = head; i < bytes.Length; i++) bytes[i] = Random[(i - head) % RandomBytes];
        if (form.Kind is RecordFormKind.Lines) bytes[^1] = (byte)'\n';
        return bytes;
    }
}
