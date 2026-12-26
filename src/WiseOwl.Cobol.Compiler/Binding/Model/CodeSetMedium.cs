// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary>What ISO §2023:13.18.13.4 GR1/GR6 conversion a coded character set asks of the storage medium — the
/// four states a CODE-SET clause can be in, decided once by <see cref="CodedCharacterSet.Medium"/>.</summary>
public enum CodeSetMedium
{
    /// <summary>The set's correspondence with the native character set is the IDENTITY over the WHOLE one-byte
    /// record channel (NATIVE, UTF-16), so GR6's replacement is a no-op and the record crosses the boundary
    /// byte-exactly. No conversion is emitted; the file character set's own screen refuses what the channel
    /// cannot carry.</summary>
    Identity,

    /// <summary>The set is a single-byte code whose correspondence with the native set this processor realizes:
    /// GR6 a replaces each medium code unit with its native character on input, GR6 b the reverse on output,
    /// through <see cref="CodedCharacterSet.MediumCorrespondence"/> — a translated code (EBCDIC), or the identity
    /// over FEWER characters than the channel holds (ISO/IEC 646: STANDARD-1, STANDARD-2, ASCII), which the
    /// connector needs so an output statement can refuse a character outside the set.</summary>
    Translated,

    /// <summary>The set is UCS-4 or UTF-8 (<see cref="CodedCharacterSet.NationalMedium"/>): its characters are the native national ones, each
    /// coded in another number of bytes, so a record converted whole has another size on the medium (§2023:13.18.43.4 GR2).</summary>
    National,

    /// <summary>The set names a medium representation this processor does not provide — Annex A §2023:A.3 item 27,
    /// "<i>The CODE-SET clause is dependent upon a device capable of supporting the specified code</i>". Refused
    /// loudly (COBOL1672), never silently treated as the identity.</summary>
    NotProvided,
}
