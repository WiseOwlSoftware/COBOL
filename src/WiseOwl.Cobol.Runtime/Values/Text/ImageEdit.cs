// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Buffers;

namespace WiseOwl.Cobol.Runtime;

/// <summary>
/// ⛔ <b>THE ONE COPY-ON-WRITE EDIT OF A CHARACTER IMAGE</b> (kb/Work PB6251). The string carrier is immutable, so a write
/// that changes some positions of an n-character image yields a new image; every splice kernel of the carrier (a
/// reference-modified store, an image window, a national or bit window, a boolean shift, INSPECT REPLACING and CONVERTING)
/// edits through this one working copy. The copy is a POOLED buffer, so the edit allocates exactly the one n-character
/// result <see cref="ToImage"/> returns; the kernels used to allocate a <c>char[n]</c> copy (<c>ToCharArray</c>) and then a
/// second n-character string from it on every call.
/// <para><see cref="Buffer"/> is the working copy: positions <c>[0, Length)</c> hold the image and the kernel writes them in
/// place (a kernel whose engine reports through a callback, INSPECT's match cycle, captures the array). <see cref="ToImage"/>
/// ends the edit and returns the buffer to the pool, so it is called once; an edit abandoned by an exception leaves its buffer
/// to the collector, which is harmless.</para>
/// </summary>
internal readonly struct ImageEdit
{
    /// <summary>The working copy; positions <c>[0, <see cref="Length"/>)</c> are the image being edited.</summary>
    public char[] Buffer { get; }

    /// <summary>The image's length, which the edit never changes.</summary>
    public int Length { get; }

    /// <summary>A working copy of <paramref name="image"/>.</summary>
    public ImageEdit(string image)
    {
        Length = image.Length;
        Buffer = Length == 0 ? [] : ArrayPool<char>.Shared.Rent(Length);   // an empty image rents nothing
        image.CopyTo(0, Buffer, 0, Length);
    }

    /// <summary>The image's positions, writable in place.</summary>
    public Span<char> Chars => Buffer.AsSpan(0, Length);

    /// <summary>The edited image, and the end of the edit.</summary>
    public string ToImage()
    {
        string image = new(Buffer, 0, Length);
        if (Length > 0) ArrayPool<char>.Shared.Return(Buffer);
        return image;
    }
}
