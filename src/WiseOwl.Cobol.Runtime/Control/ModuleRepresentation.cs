// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.ComponentModel;
using WiseOwl.Cobol.Runtime.Values.Numeric;

namespace WiseOwl.Cobol.Runtime.Control;

/// <summary>
/// One run unit stores data in one representation. The standard leaves some
/// representations to the implementor, and a compile option may choose between two. An activated element "operates as if the formal parameter
/// occupies the same storage area as the argument" (ISO §2023:14.2.3 GR8), and an EXTERNAL record or file record area is one storage area for every
/// element that describes it, so two modules of a run unit read each other's characters. A group carries them under a description that only one
/// side may know, so no boundary can convert them, and a module that stores them in another representation is refused.
/// <para>The option of this kind is <c>--sign-encoding</c>: the characters of an operational sign that shares a position with a digit
/// (§2023:13.18.52.4 GR4). Every other representation is one for every compilation or is stated by the source (USAGE, SIGN, the OPTIONS
/// paragraph), where the rules of conformance compare it. <c>CompileStateDriftTests</c> names each compile option as one or the other.</para>
/// <para>A module states its representation only when it holds such an item, so a module with none runs with any other. The registration
/// (<see cref="ProgramTable.RegisterModule(string, string, int, Action, Action[], SignEncoding)"/>) and the compiler, which reads the repository
/// entry, both refuse in the words of <see cref="Conflict"/>.</para>
/// </summary>
[EditorBrowsable(EditorBrowsableState.Never)]
public static class ModuleRepresentation
{
    /// <summary>Why a module compiled with the sign encoding <paramref name="encoding"/> cannot share a run unit with
    /// <paramref name="other"/>, compiled with <paramref name="otherEncoding"/>, or null when it can.</summary>
    /// <param name="encoding">The module's convention.</param>
    /// <param name="other">What the other side is, in words.</param>
    /// <param name="otherEncoding">The other side's convention.</param>
    public static string? Conflict(SignEncoding encoding, string other, SignEncoding otherEncoding) =>
        encoding == otherEncoding ? null
        : $"it was compiled with --sign-encoding {Spelling(encoding)} and {other} with --sign-encoding {Spelling(otherEncoding)}, "
          + "and each holds a signed item whose sign shares a character position with a digit, which the other would read as another value; "
          + "compile both with one --sign-encoding";

    /// <summary>The convention as <c>--sign-encoding</c> spells it.</summary>
    private static string Spelling(SignEncoding encoding) => encoding.ToString().ToLowerInvariant();
}
