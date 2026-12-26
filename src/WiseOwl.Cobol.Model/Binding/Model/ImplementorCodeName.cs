// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary>
/// ONE ROW of the implementor code-name table — one name this implementation supports in the
/// <c>code-name-1</c> / <c>code-name-2</c> position of an ALPHABET clause, together with everything ISO
/// §2023:12.3.7.4 GR7 i/j obliges the implementor to specify for it.
/// <para>GR7 i, in full: "<i>When code-name-1 is specified, the alphanumeric coded character set and collating
/// sequence referenced are defined by the implementor. The implementor shall specify the ordinal number of each
/// character for use when code-name-1 references a coded character set and the collating position of each
/// character for use when code-name-1 references a collating sequence. The implementor also shall specify the
/// correspondence between characters of the alphanumeric coded character set specified by code-name-1 and the
/// characters of the native alphanumeric coded character set.</i>" GR7 j says the same of code-name-2 over the
/// national sets. §2023:12.3.7.4 Table 6 gives BOTH code-name rows a Y in the coded-character-set column AND a Y in
/// the collating-sequence column, so one row supplies both halves: <see cref="OrdinalCount"/> +
/// <see cref="MediumCorrespondence"/> are the SET, <see cref="Table"/> is the SEQUENCE.</para>
/// <para>"<i>The coded character set referenced by code-name-1 is statically defined</i>" (GR7 i, last sentence)
/// — hence a compile-time table with no runtime resolution step, unlike the LOCALE arm.</para>
/// </summary>
/// <param name="Name">The code-name's spelling, matched case-insensitively in the ALPHABET clause's bare-word
/// position. It is NOT a reserved word and means a code-name ONLY there (§2023:12.3.7.3 SR15 defines the names for
/// "the ALPHABET clause"), so a program may still use the spelling as a user-defined word elsewhere.</param>
/// <param name="National">The class this row serves: false = code-name-1, the ALPHANUMERIC branch of the
/// §2023:12.3.7.2 general format; true = code-name-2, the FOR NATIONAL branch. A row serves exactly one, because
/// GR7 a/b make the referenced set and sequence take the class of the branch they are written in.</param>
/// <param name="OrdinalCount">GR7 i/j's "<i>the ordinal number of each character</i>" — how many characters the
/// coded character set HAS, which is the §2023:12.3.7.3 SR16 e/f (SYMBOLIC CHARACTERS … IN) and SR17 b2 (CLASS … IN)
/// range bound. Ordinal n names the character at <see cref="MediumCorrespondence"/>[n−1], or the native
/// character U+(n−1) when the correspondence is the identity.</param>
/// <param name="Table">GR7 i/j's "<i>the collating position of each character</i>", as the ONE sparse
/// <see cref="CollatingTable"/> every non-identity sequence in this compiler uses — or NULL when the collating
/// sequence IS the native order, in which case no runtime carrier is emitted at all.</param>
/// <param name="MediumCorrespondence">GR7 i/j's "<i>the correspondence between characters of the … coded
/// character set specified by code-name-1 and the characters of the native … coded character set</i>", as the
/// native character each code unit 0…<see cref="OrdinalCount"/>−1 of THIS set represents — or NULL when that
/// correspondence is the IDENTITY (the set's code unit n IS native character U+00nn). It is what
/// §2023:13.18.13.4 GR6 replaces on each side of a CODE-SET conversion; an identity row with fewer characters than
/// the one-byte channel (ASCII) still converts, through the identity table
/// <see cref="CodedCharacterSet.MediumCorrespondence"/> derives from <see cref="OrdinalCount"/>.</param>
public sealed record ImplementorCodeName(string Name, bool National, int OrdinalCount,
    CollatingTable? Table, char[]? MediumCorrespondence);
