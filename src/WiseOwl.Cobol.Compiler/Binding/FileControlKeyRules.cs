// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Frozen;
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using static WiseOwl.Cobol.Compiler.Binding.FileEntryFormats;

namespace WiseOwl.Cobol.Compiler.Binding;
/// <summary>
/// ⛔ THE ONE TABLE OF THE FILE CONTROL ENTRY'S KEY SYNTAX RULES (ISO/IEC 1989:2023 §2023:12.4.5), screened by
/// <see cref="FileControlKeyScreen"/> from <c>FileControlBinder.ResolveFiles</c> over EVERY declared file once the data forest is indexed.
/// <para>WHY IT EXISTS. These rules are not enforced by <c>KeyedIoBinder.KeyedValidateFile</c>, which runs on the
/// FIRST KEYED VERB that names the file: an entry whose RECORD KEY and ALTERNATE RECORD KEY both sit under an
/// OCCURS clause would then compile with zero diagnostics when the procedure division only OPENs and CLOSEs the
/// file, and draw two errors the moment a READ is added. They are syntax rules of the
/// ENTRY: the entry violates them whether or not a statement references the file, and §2023:4.2.2's mechanism has to
/// be able to indicate it. The screen therefore lives with the entry, and the verbs keep only the rules that are
/// genuinely stated about a STATEMENT.</para>
/// <para>⛔ THE ORGANIZATION COLUMN IS A SET (<see cref="FileKinds"/>), NOT A SCALAR. It began as one
/// <see cref="FileOrganization"/> that meant two things at once — the format that CARRIES a clause and the files
/// a rule is IN FORCE over — which are the same for a rule stated inside a format and OPPOSITE for §2023:12.4.5.2 SR8
/// and SR9, whose whole subject is a clause written where its format does not apply. Those two rules therefore
/// need a row of their own, or they have no site: `SELECT F ASSIGN … RECORD KEY IS K.` (no ORGANIZATION clause, so record sequential by
/// §2023:12.4.5.10.3 GR6) would compile clean and bind a key nothing reads.</para>
/// <para>⛔ TWO ARMS OF ONE SENTENCE ARE TWO ROWS WITH ONE RULE-ID. §2023:12.4.5.12.3 SR2 and §2023:12.4.5.6.3 SR2 each
/// join a CATEGORY and a LOCATION with "within"; screening only the location arm lets a `PIC 9(5)` prime
/// key build an index on an operand the standard forbids, silently. The inventory row is one, and
/// it earns CONFORMS only when every row carrying its id is live, so neither earns a verdict
/// while the location arm stands alone.</para>
/// <para>WHY A TABLE. The three key clauses state overlapping rule SETS keyed by organization — §2023:12.4.5.12.3 and
/// §2023:12.4.5.6.3 state the identical OCCURS ban word for word, §2023:12.4.5.13.3 states it a third time for the relative
/// key — and the shape where one member of such a set is written down is exactly the shape in which the missing
/// members hide. One row per rule, one loop, one report site:
/// adding the next key rule is a row, and <c>FileControlKeyRuleDriftTests</c> re-derives every row's RULE TEXT
/// from <c>specs/ISO_COBOL_2023.md</c> so a row can neither carry an inherited clause number nor go stale.</para>
/// <para>⛔ EDITIONS ARE A COLUMN, NOT A SWITCH. The RECORD KEY, ALTERNATE RECORD KEY and RELATIVE KEY clauses
/// and their syntax rules all predate COBOL-85, and every edition prints most of them in the words <see cref="Rules"/> quotes,
/// so a 2023 row is in force at every edition by default. Where an edition prints a rule DIFFERENTLY, the rule is a row of
/// its own whose <see cref="FileControlKeyRule.Window"/> is that edition alone and which RESTATES the 2023 row it stands for
/// (<see cref="FileControlKeyRule.Supersedes"/>): <see cref="Rules1985"/> (below COBOL-2002: the 1985 numbering and wording, and
/// §1985:IX.2.7.3 SR3 and §1985:IX.2.5.3 SR3's group holding an OCCURS DEPENDING ON table), <see cref="Rules2002"/>
/// (COBOL-2002's wider "variable-length data item") and <see cref="Rules2014"/> (the 2014 OCCURS rule). A 2023 row whose words a
/// lower edition does not print at all carries a window from the edition that does. <see cref="RulesFor"/> is then one filter
/// for every edition: the rows the edition's window holds, less the 2023 rows a held row restates. The SORT-MERGE entry is
/// one such case: below COBOL-2002 it is SELECT and ASSIGN only (§1985:XI.2.3.3 SR2), one rule that answers every clause the
/// 2002+ sort-merge rows would, so it is a 1985 row and those rows are windowed from 2002 (<see cref="FileModel.BeyondAssign"/>).</para>
/// <para>⚖ THE SIBLING SITES. Entry rules that are decidable from the CLAUSES ALONE (§2023:12.4.5.9.3 SR2, §2023:12.4.5.2 SR12) stay inline
/// in <c>FileControlBinder.BindFileControl</c>, because they need nothing resolved and can report as the entry is read;
/// §2023:12.4.5.5.2 SR2 (no DYNAMIC or RANDOM on a sequential file) needs the kind of file the file description entry decides and is
/// <see cref="FileControlKeyScreen"/>'s own. This table holds the rules that need a RESOLVED DATA ITEM: a key clause names a data-name whose OCCURS
/// ancestry, PICTURE and owning record description are unknown until the data forest is indexed. That is the
/// whole criterion for which of the two a new entry rule joins — `FILES_DESIGN.md` D19.</para>
/// <para>⛔ WHICH FORMAT AN ENTRY SPECIFIES IS ONE TABLE TOO, and its home is <see cref="FileEntryFormats"/>:
/// the §2023:12.4.5.2 SR8, SR9, SR11 and SR13 rows below ask it which format a written clause belongs to, and
/// <see cref="FileControlKeyScreen"/> runs these rows and its required clauses over every entry.</para>
/// <para>NOT HERE, deliberately: the DESCRIPTIVE rules of the same clauses — §2023:12.4.5.12.3 SR5 and §2023:12.4.5.6.3 SR6,
/// "Record-key-name-1 has the class and category of data-name-2" — which state a property of the key, not an
/// obligation on the source: the resolved key takes its class and category from data-name-2
/// (<see cref="RecordKey.CategorySource"/>, which every consumer of a key's class reads), and SR2's "All
/// occurrences of data-name-2 shall be of the same category" — rows below — is what makes that one answer
/// (kb/Work PB1099 Q1). Every
/// other syntax rule of the three key clauses is a row, which is the point of the table — §2023:12.4.5.6.3 SR5 and SR7
/// and §2023:12.4.5.12.3 SR4 became rows exactly that way, and SR3 and SR4 of the ALTERNATE
/// RECORD KEY after them.</para>
/// <para>ALSO NOT HERE, and the one place §2023:12.4.5.2 SR8 is written down twice: the COLLATING SEQUENCE clause is a
/// Format-1 clause too, and a file-level one on a non-indexed file is refused by
/// <c>FileControlBinder.ResolveFileCollating</c> (COBOL1582) — because that test is ALSO the guard that stops the
/// rest of that method, and splitting a guard from its report would leave the resolution running on an entry it
/// has already refused. Its citation was §2023:12.4.5.7.1, the clause's descriptive General paragraph; it is SR8 and
/// now says so. The traceability row `SR-12.4.5.2-8` names both sites.</para>
/// </summary>
internal static class FileControlKeyRules
{
    /// <summary>The file control entry's sequential format, at the edition in force.</summary>
    private static string SequentialFormatOf(EditionInfo edition) => edition.CiteRuleFrom2002(
        "§2002:12.3.4.1 Format 3", "§2023:12.4.5.1 Format 3", y2014: "§2014:12.4.4.1 Format 3");

    /// <summary>The syntax rule that keeps the sequential format to a sequential or report file and away from a sort-merge
    /// file, at the edition in force.</summary>
    private static string SequentialFormatRule(EditionInfo edition) => edition.CiteRuleFrom2002(
        "§2002:12.3.4.2 SR12", "§2023:12.4.5.2 SR11", y2014: "§2014:12.4.4.2 SR11");

    /// <summary>Every file-control-entry key syntax rule this compiler screens, keyed by organization and role.
    /// ⛔ ORDER IS SIGNIFICANT ONLY WITHIN A ROLE, and only so a program hears the most specific true sentence
    /// first: the "clause absent" and "operand references nothing in a record of this file" rows are mutually
    /// exclusive by construction, and every operand rule below them tests <c>Item</c>, which both of those leave
    /// null.</summary>
    internal static readonly ImmutableArray<FileControlKeyRule> Rules =
    [
        // ── Format 1 (indexed) — the prime RECORD KEY ────────────────────────────────────────────────────────
        // ⚠ ITS REQUIREDNESS IS NOT A ROW HERE: §2023:12.4.5.1 prints `RECORD KEY IS …` with no bracket, which is a rule
        // of the GENERAL FORMAT and not of a key clause that was written, so it is RequiredClauses' row beside
        // ASSIGN's and reports under COBOL5701. Every row below judges a key that IS written.
        new("SR-12.4.5.12.3-2", "12.4.5.12.3", "ISO §2023:12.4.5.12.3 SR2",
            "within a record description entry associated with the file-name specified in this file control entry",
            FileKinds.Indexed, FileKeyRole.PrimeRecordKey,
            f => f.HasFd && f.Records.Count > 0,
            (f, op) => op.Name is not null && !FileKeyMatching.IsInRecordOfFile(f, op.Item),
            (f, op) => $"{op.ClauseFace} {op.Written} {(op.Item is null ? "references nothing described in this program" : "references an item outside this file's record descriptions")}; "
                + $"{op.OperandFace} shall reference a data item within a record description entry associated with "
                + $"'{f.SelectName}' (ISO §2023:12.4.5.12.3 SR2)"),

        // SR2's OTHER obligation. The sentence joins a CATEGORY and a LOCATION with "within", and a rule read as
        // one predicate gets one screen: the location half above alone would let a `PIC 9(5)` prime key build
        // an index on an operand the standard forbids, silently. Two rows, one rule-id — the
        // inventory row is CONFORMS only when BOTH are live.
        new("SR-12.4.5.12.3-2", "12.4.5.12.3", "ISO §2023:12.4.5.12.3 SR2",
            "shall reference a data item of category alphanumeric or category national",
            FileKinds.Indexed, FileKeyRole.PrimeRecordKey,
            _ => true,
            (_, op) => op.Item is { } i && !ItemCategory.IsAlphanumericOrNational(i, op.Edition),
            (_, op) => $"{op.ClauseFace} {op.Written} is {ItemCategory.Face(op.Item!, op.Edition)}; {op.OperandFace} shall reference "
                + "a data item of category alphanumeric or category national (ISO §2023:12.4.5.12.3 SR2)"),

        // SR2's THIRD obligation, its last sentence — kb/Work PB1099 Q1. Stated only of the SOURCE phrase's operands,
        // and the reason SR5's "Record-key-name-1 has the class and category of data-name-2" names ONE category.
        new("SR-12.4.5.12.3-2", "12.4.5.12.3", "ISO §2023:12.4.5.12.3 SR2",
            "All occurrences of data-name-2 shall be of the same category",
            FileKinds.Indexed, FileKeyRole.PrimeRecordKey,
            _ => true,
            (_, op) => op.CategoryDiffersFromFirstSource,
            (_, op) => $"{op.ClauseFace} {op.Written} is {ItemCategory.Face(op.Item!, op.Edition)}, but the first data-name-2 "
                + $"{op.FirstSourceFace}; all occurrences of data-name-2 shall be of the same category (ISO §2023:12.4.5.12.3 SR2)"),

        // ⛔ THE OCCURS BANS OF THE THREE KEY CLAUSES ARE COBOL-2023'S WORDS, so the three rows are in force at
        // 2023 alone. §2002:12.3.4.12.2 SR1, §2002:12.3.4.5.2 SR1 and §2002:12.3.4.13.2 SR1 each say only "may be qualified" (a
        // data-name-n at COBOL-2002 includes subscription if needed, §2002:5.1.3), so at 2002 the key names the occurrence its
        // integer-literal subscripts select and an unsubscripted table element is §2002:8.4.1.2.2 SR5's omitted subscript, which
        // DataNameOccurrences.ScreenOperandOccurrence screens once the operand resolves; 2014 prints "shall not be subscripted" instead
        // (§2014:12.4.4.11.2 SR1), and its rows and the 1985 ones restate these (Rules2014, Rules1985).
        new("SR-12.4.5.12.3-1", "12.4.5.12.3", "ISO §2023:12.4.5.12.3 SR1",
            "Data-name-1 and data-name-2 shall not be subject to any OCCURS clauses",
            FileKinds.Indexed, FileKeyRole.PrimeRecordKey,
            _ => true,
            (_, op) => op.Item is { } i && RecordLayout.IsSubjectToOccurs(i),
            (_, op) => $"{op.ClauseFace} {op.Written} is subject to an OCCURS clause; {op.OperandFace} shall not be "
                + "(ISO §2023:12.4.5.12.3 SR1)")
        { Window = Cobol2023 },

        // SR3. §2023:8.5.1.11.1 defines the term: "a dynamic-capacity table or a dynamic-length
        // elementary item". The TABLE arm is a key under an OCCURS clause and SR1 above already reports it (a
        // dynamic-capacity table cannot even be in a record, COBOL1526), so this row asks the elementary arm
        // alone rather than telling the program the same fact in two sentences. A GROUP that merely CONTAINS a
        // dynamic-length item is a variable-length GROUP, which the standard names separately wherever it means
        // to forbid one (§2023:12.4.5.8.3 SR3, §2023:13.10.3 SR12) and does NOT name here.
        new("SR-12.4.5.12.3-3", "12.4.5.12.3", "ISO §2023:12.4.5.12.3 SR3",
            "Data-name-1 and data-name-2 shall not reference a variable-length data item",
            FileKinds.Indexed, FileKeyRole.PrimeRecordKey,
            _ => true,
            (_, op) => op.Item is { IsDynamicLength: true },
            (_, op) => $"{op.ClauseFace} {op.Written} is a dynamic-length elementary item, which is a variable-length "
                + $"data item (ISO " + op.Edition.CiteFrom2014("§2014:8.5.1.8", "§2023:8.5.1.11.1") + $"); {op.OperandFace} shall not reference one (ISO " + op.Edition.CiteFrom2002("§2002:12.3.4.12.2 SR3", "§2023:12.4.5.12.3 SR3", y2014: "§2014:12.4.4.11.2 SR3") + $")"),

        // ⛔ THE MINIMUM-RECORD-SIZE RULE. A RECORD KEY that a
        // dynamic-length item precedes would compile clean, be sliced at its FIXED-run offset, and a READ … KEY
        // would return a different record. The reach is FileKeyMatching.KeyWindowOf's — the ONE answer SORT/MERGE's
        // §2023:14.9.40.3 SR6g reads too — so a key after a variable-length member is measured at its furthest byte.
        new("SR-12.4.5.12.3-4", "12.4.5.12.3", "ISO §2023:12.4.5.12.3 SR4",
            "data-name-1 and each data-name-2 shall be contained within the first n bytes of the record",
            FileKinds.Indexed, FileKeyRole.PrimeRecordKey,
            f => f.RecordSizeVaries,
            (f, op) => BeyondMinimum(f, op.Item, op.Occurrence) is not null,
            (f, op) => BeyondMinimumMessage(f, op, "n", "ISO " + op.Edition.CiteFrom2002("§2002:12.3.4.12.2 SR4", "§2023:12.4.5.12.3 SR4", y2014: "§2014:12.4.4.11.2 SR4") + "")),

        // §2023:12.4.5.2 SR8 sentence 1, over the PRIME key clause. Screened on every organization EXCEPT indexed —
        // this is the row the scalar Organization column could not hold. `AnyOrganization & ~Indexed` includes
        // the OMITTED clause, which §2023:12.4.5.10.3 GR6 makes record sequential and which is the shape that hits
        // this in practice: `SELECT F ASSIGN … RECORD KEY IS K.`. A SORT-MERGE file is NOT in the
        // set — a file with no organization cannot be "not an indexed file" in sentence 1's sense; sentence 2's
        // Entry row below is what speaks about it, so the entry hears one true sentence rather than two.
        new("SR-12.4.5.2-8", "12.4.5.2", "ISO §2023:12.4.5.2 SR8",
            "Format 1 shall be specified only for an indexed file",
            FileKinds.AnyOrganization & ~FileKinds.Indexed, FileKeyRole.PrimeRecordKey,
            _ => true,
            (_, op) => op.Name is not null && op.IsClauseHead,
            (f, op) => $"file '{f.DisplayName}' has a {op.ClauseFace} clause, which appears only in the indexed file "
                + $"control entry (ISO " + op.Edition.CiteFrom2002("§2002:12.3.4.1 Format 1", "§2023:12.4.5.1 Format 1", y2014: "§2014:12.4.4.1 Format 1") + $"), but this file is {f.OrganizationFace(op.Edition)}; Format 1 shall "
                + "be specified only for an indexed file (ISO " + op.Edition.CiteFrom2002("§2002:12.3.4.2 SR9", "§2023:12.4.5.2 SR8", y2014: "§2014:12.4.4.2 SR8") + ")"),

        // ── Format 1 (indexed) — each ALTERNATE RECORD KEY clause ────────────────────────────────────────────
        new("SR-12.4.5.6.3-2", "12.4.5.6.3", "ISO §2023:12.4.5.6.3 SR2",
            "within a record description entry associated with the file-name to which the ALTERNATE RECORD KEY clause is subordinate",
            FileKinds.Indexed, FileKeyRole.AlternateRecordKey,
            f => f.HasFd && f.Records.Count > 0,
            (f, op) => !FileKeyMatching.IsInRecordOfFile(f, op.Item),
            (f, op) => $"{op.ClauseFace} {op.Written} {(op.Item is null ? "references nothing described in this program" : "references an item outside this file's record descriptions")}; "
                + $"{op.OperandFace} shall be defined within a record description entry associated with "
                + $"'{f.SelectName}' (ISO §2023:12.4.5.6.3 SR2)"),

        new("SR-12.4.5.6.3-2", "12.4.5.6.3", "ISO §2023:12.4.5.6.3 SR2",
            "shall be defined as a data item of category alphanumeric or national",
            FileKinds.Indexed, FileKeyRole.AlternateRecordKey,
            _ => true,
            (_, op) => op.Item is { } i && !ItemCategory.IsAlphanumericOrNational(i, op.Edition),
            (_, op) => $"{op.ClauseFace} {op.Written} is {ItemCategory.Face(op.Item!, op.Edition)}; {op.OperandFace} shall be defined "
                + "as a data item of category alphanumeric or national (ISO §2023:12.4.5.6.3 SR2)"),

        // SR2's last sentence — the ALTERNATE RECORD KEY twin of the prime-key row above (kb/Work PB1099 Q1).
        new("SR-12.4.5.6.3-2", "12.4.5.6.3", "ISO §2023:12.4.5.6.3 SR2",
            "All occurrences of data-name-2 shall be of the same category",
            FileKinds.Indexed, FileKeyRole.AlternateRecordKey,
            _ => true,
            (_, op) => op.CategoryDiffersFromFirstSource,
            (_, op) => $"{op.ClauseFace} {op.Written} is {ItemCategory.Face(op.Item!, op.Edition)}, but the first data-name-2 "
                + $"{op.FirstSourceFace}; all occurrences of data-name-2 shall be of the same category (ISO §2023:12.4.5.6.3 SR2)"),

        new("SR-12.4.5.6.3-1", "12.4.5.6.3", "ISO §2023:12.4.5.6.3 SR1",
            "Data-name-1 and data-name-2 shall not be subject to any OCCURS clauses",
            FileKinds.Indexed, FileKeyRole.AlternateRecordKey,
            _ => true,
            (_, op) => op.Item is { } i && RecordLayout.IsSubjectToOccurs(i),
            (_, op) => $"{op.ClauseFace} {op.Written} is subject to an OCCURS clause; {op.OperandFace} shall not "
                + "be (ISO §2023:12.4.5.6.3 SR1)")
        { Window = Cobol2023 },

        // SR3 — the ALTERNATE RECORD KEY twin of §2023:12.4.5.12.3 SR3 above, same one-arm reading.
        new("SR-12.4.5.6.3-3", "12.4.5.6.3", "ISO §2023:12.4.5.6.3 SR3",
            "Data-name-1 and data-name-2 shall not reference a variable-length data item",
            FileKinds.Indexed, FileKeyRole.AlternateRecordKey,
            _ => true,
            (_, op) => op.Item is { IsDynamicLength: true },
            (_, op) => $"{op.ClauseFace} {op.Written} is a dynamic-length elementary item, which is a variable-length "
                + $"data item (ISO " + op.Edition.CiteFrom2014("§2014:8.5.1.8", "§2023:8.5.1.11.1") + $"); {op.OperandFace} shall not reference one (ISO " + op.Edition.CiteFrom2002("§2002:12.3.4.5.2 SR3", "§2023:12.4.5.6.3 SR3", y2014: "§2014:12.4.4.5.2 SR3") + $")"),

        // SR4. The rule is stated about the ALTERNATE key and counts the PRIME key and every OTHER
        // alternate clause as the keys it may not coincide with, so two clauses naming the same item each violate it
        // (each coincides with the other) and a prime key is never itself a subject. Its closing sentence — "This
        // restriction does not apply in the case where either key is specified using the SOURCE phrase" — is
        // CoincidingKey's first test: a SOURCE-form subject is exempt, and a SOURCE-form key is no other key to
        // coincide with (kb/Work PB1099).
        // "Leftmost byte position" is the position in the key's own record (FileKeyMatching.KeyWindowOf, the one
        // reader every key rule uses), so a key a variable-length member precedes is compared by its fixed-run
        // position AND that fact.
        new("SR-12.4.5.6.3-4", "12.4.5.6.3", "ISO §2023:12.4.5.6.3 SR4",
            "Data-name-1 shall not reference an item whose leftmost byte position corresponds to the leftmost byte position of the prime record key, or of another alternate record key",
            FileKinds.Indexed, FileKeyRole.AlternateRecordKey,
            _ => true,
            (f, op) => CoincidingKey(f, op) is not null,
            (f, op) => $"{op.ClauseFace} '{op.Name}' begins at the same byte position as "
                + $"{CoincidingKey(f, op) ?? "the prime record key or another alternate record key"}; data-name-1 "
                + "shall not reference an item whose leftmost byte position corresponds to the leftmost byte position "
                + "of the prime record key, or of another alternate record key (ISO §2023:12.4.5.6.3 SR4)"),

        // SR5 — the ALTERNATE RECORD KEY twin of §2023:12.4.5.12.3 SR4 above, one reach reader for both.
        new("SR-12.4.5.6.3-5", "12.4.5.6.3", "ISO §2023:12.4.5.6.3 SR5",
            "each data-name-1 and data-name-2 shall be contained within the first x bytes of the record",
            FileKinds.Indexed, FileKeyRole.AlternateRecordKey,
            f => f.RecordSizeVaries,
            (f, op) => BeyondMinimum(f, op.Item, op.Occurrence) is not null,
            (f, op) => BeyondMinimumMessage(f, op, "x", "ISO " + op.Edition.CiteFrom2002("§2002:12.3.4.5.2 SR5", "§2023:12.4.5.6.3 SR5", y2014: "§2014:12.4.4.5.2 SR5") + "")),

        // SR7 — the SUPPRESS WHEN literal-1. ONE numbered rule, THREE obligations, three rows with
        // one rule-id: the operand's KIND, its CATEGORY against data-name-1's, and an ALL literal's length. Nothing
        // screened any of them, so SUPPRESS WHEN 5 / B"1" / ALL "AB" and a national literal on an alphanumeric key
        // compiled clean. The operand is read ONCE (FileControlBinder.ReadSuppressWhen, the literal-position chokepoint),
        // so a constant-name, a symbolic-character and a concatenation expression arrive here as the literal they
        // stand for. A keyword figurative has no category of its own (§2023:8.3.3.6.4 GR1 — it takes the context's), so
        // the category row asks only a literal.
        new("SR-12.4.5.6.3-7", "12.4.5.6.3", "ISO §2023:12.4.5.6.3 SR7",
            "Literal-1 shall be an alphanumeric literal, a national literal, or a figurative constant",
            FileKinds.Indexed, FileKeyRole.AlternateRecordKey,
            _ => true,
            (_, op) => op.SuppressWhen is { } s
                && (s.Form is SuppressWhenForm.NotAlphanumericOrNational || s.Class is LiteralClass.Boolean),
            (_, op) => $"{op.ClauseFace} '{op.Name}': SUPPRESS WHEN {op.SuppressWhen?.Written} is "
                + $"{SuppressWhenFace(op.SuppressWhen)}; literal-1 shall be an alphanumeric literal, a national literal, "
                + "or a figurative constant (ISO §2023:12.4.5.6.3 SR7)"),

        new("SR-12.4.5.6.3-7", "12.4.5.6.3", "ISO §2023:12.4.5.6.3 SR7",
            "shall be of the same category as data-name-1 or data-name-2",
            FileKinds.Indexed, FileKeyRole.AlternateRecordKey,
            _ => true,
            (_, op) => op is { SuppressWhen.Class: LiteralClass.Alphanumeric or LiteralClass.National, Item: { } i }
                && ItemCategory.IsAlphanumericOrNational(i, op.Edition)   // SR2 speaks about any other key
                && (op.SuppressWhen!.Class is LiteralClass.National) != !ItemCategory.IsAlphanumeric(i, op.Edition),
            (_, op) => $"{op.ClauseFace} '{op.Name}': SUPPRESS WHEN {op.SuppressWhen?.Written} is "
                + $"{SuppressWhenFace(op.SuppressWhen)}, but '{op.Name}' is {ItemCategory.Face(op.Item!, op.Edition)}; literal-1 "
                + $"shall be of the same category as {op.OperandFace} (ISO §2023:12.4.5.6.3 SR7)"),

        new("SR-12.4.5.6.3-7", "12.4.5.6.3", "ISO §2023:12.4.5.6.3 SR7",
            "If ALL literal is specified, the literal shall be one character long",
            FileKinds.Indexed, FileKeyRole.AlternateRecordKey,
            _ => true,
            (_, op) => op.SuppressWhen is { Form: SuppressWhenForm.AllLiteral, Characters.Length: not 1 },
            (_, op) => $"{op.ClauseFace} '{op.Name}': SUPPRESS WHEN {op.SuppressWhen?.Written} is an ALL literal "
                + $"{op.SuppressWhen?.Characters.Length} characters long; if ALL literal is specified, the literal "
                + "shall be one character long (ISO §2023:12.4.5.6.3 SR7)"),

        // SR8 sentence 1 over each ALTERNATE RECORD KEY clause. Every written clause violates it (the operand
        // list holds the clauses AS WRITTEN, so there is no absent case to exclude).
        new("SR-12.4.5.2-8", "12.4.5.2", "ISO §2023:12.4.5.2 SR8",
            "Format 1 shall be specified only for an indexed file",
            FileKinds.AnyOrganization & ~FileKinds.Indexed, FileKeyRole.AlternateRecordKey,
            _ => true,
            (_, op) => op.IsClauseHead,
            (f, op) => $"file '{f.DisplayName}' has an {op.ClauseFace} clause, which appears only in the indexed file "
                + $"control entry (ISO " + op.Edition.CiteFrom2002("§2002:12.3.4.1 Format 1", "§2023:12.4.5.1 Format 1", y2014: "§2014:12.4.4.1 Format 1") + $"), but this file is {f.OrganizationFace(op.Edition)}; Format 1 shall "
                + "be specified only for an indexed file (ISO " + op.Edition.CiteFrom2002("§2002:12.3.4.2 SR9", "§2023:12.4.5.2 SR8", y2014: "§2014:12.4.4.2 SR8") + ")"),

        // ── Format 2 (relative) — the RELATIVE KEY clause ────────────────────────────────────────────────────
        // ⚠ THE REQUIREMENT IS §2023:12.4.5.2 SR10, NOT §2023:12.4.5.13. The old site cited "§2023:12.4.5.13 — required for
        // random/dynamic access"; §2023:12.4.5.13 has no syntax rules at all (they are in §2023:12.4.5.13.3, and none of
        // the three requires the clause), and the RELATIVE KEY clause is BRACKETED in the §2023:12.4.5.1 Format 2
        // diagram, so the format does not require it either. SR10 is the one sentence that does.
        new("SR-12.4.5.2-10", "12.4.5.2", "ISO §2023:12.4.5.2 SR10",
            "The RELATIVE clause shall be specified if the DYNAMIC or RANDOM phrase of the ACCESS clause is specified",
            FileKinds.Relative, FileKeyRole.RelativeKey,
            f => f.AccessMode != FileAccessMode.Sequential,
            (_, op) => op.Name is null,
            (f, op) => $"relative file '{f.DisplayName}' is ACCESS {f.AccessMode.ToString().ToUpperInvariant()} but "
                + $"has no {op.ClauseFace} clause; the RELATIVE clause shall be specified if the DYNAMIC or RANDOM "
                + "phrase of the ACCESS clause is specified (ISO §2023:12.4.5.2 SR10)"),

        new("SR-12.4.5.13.3-1", "12.4.5.13.3", "ISO §2023:12.4.5.13.3 SR1",
            "Data-name-1 shall not be subject to any OCCURS clauses",
            FileKinds.Relative, FileKeyRole.RelativeKey,
            _ => true,
            (_, op) => op.Item is { } i && RecordLayout.IsSubjectToOccurs(i),
            (_, op) => $"{op.ClauseFace} '{op.Name}' is subject to an OCCURS clause; data-name-1 shall not be "
                + "(ISO §2023:12.4.5.13.3 SR1)")
        { Window = Cobol2023 },

        new("SR-12.4.5.13.3-2", "12.4.5.13.3", "ISO §2023:12.4.5.13.3 SR2",
            "shall reference an unsigned integer data item whose description does not contain the picture symbol",
            FileKinds.Relative, FileKeyRole.RelativeKey,
            _ => true,
            (_, op) => op.Item is { IsUndescribed: false } i && i.Pic is not ({ Category: PicCategory.Numeric, Scale: 0, Signed: false }),
            (_, op) => $"{op.ClauseFace} '{op.Name}' shall be an unsigned integer without the symbol 'P' "
                + "(ISO §2023:12.4.5.13.3 SR2)"),

        new("SR-12.4.5.13.3-3", "12.4.5.13.3", "ISO §2023:12.4.5.13.3 SR3",
            "shall not be defined in a record description entry subordinate to the associated file-name",
            FileKinds.Relative, FileKeyRole.RelativeKey,
            _ => true,
            (f, op) => op.Item is { } i && FileKeyMatching.IsInRecordOfFile(f, i),
            (f, op) => $"{op.ClauseFace} '{op.Name}' shall not be defined within a record description of file "
                + $"'{f.DisplayName}' (ISO §2023:12.4.5.13.3 SR3)"),

        // §2023:12.4.5.2 SR9 sentence 1, the twin of SR8 one format over: the RELATIVE KEY clause appears only in
        // §2023:12.4.5.1's Format 2, so writing it on a file that is not relative specifies Format 2 for a file the
        // rule does not admit. `ORGANIZATION IS SEQUENTIAL … RELATIVE KEY IS R` compiled clean and bound a key
        // no path ever read.
        new("SR-12.4.5.2-9", "12.4.5.2", "ISO §2023:12.4.5.2 SR9",
            "Format 2 shall be specified only for a relative file",
            FileKinds.AnyOrganization & ~FileKinds.Relative, FileKeyRole.RelativeKey,
            _ => true,
            (_, op) => op.Name is not null,
            (f, op) => $"file '{f.DisplayName}' has a {op.ClauseFace} clause, which appears only in the relative file "
                + $"control entry (ISO " + op.Edition.CiteFrom2002("§2002:12.3.4.1 Format 2", "§2023:12.4.5.1 Format 2", y2014: "§2014:12.4.4.1 Format 2") + $"), but this file is {f.OrganizationFace(op.Edition)}; Format 2 shall "
                + "be specified only for a relative file (ISO " + op.Edition.CiteFrom2002("§2002:12.3.4.2 SR10", "§2023:12.4.5.2 SR9", y2014: "§2014:12.4.4.2 SR9") + ")"),

        // ── The ENTRY — §2023:12.4.5.2 SR8 / SR9's SECOND sentence ───────────────────────────────────────────────
        // ⚠ EVERY SORT-MERGE ROW IS IN FORCE FROM COBOL-2002: the 1985 sort-merge entry is SELECT and ASSIGN only (§1985:XI.2.3.2,
        // §1985:XI.2.3.3 SR2), not Format 4, and its one rule is a row of Rules1985 that answers every clause these would.
        // ⛔ ONE SENTENCE, PRINTED TWICE. "The associated file description entry shall not be a sort-merge file
        // description entry" closes both SR8 and SR9 verbatim, so both rows quote it and both report under the
        // same code: the violation is not a key clause's, it is the ENTRY's, and the remedy is to describe the
        // file with an FD or to stop writing the format's clauses. It cannot be an operand rule because the
        // format may be specified by the ORGANIZATION clause ALONE — `SD` + `ORGANIZATION IS INDEXED` with no
        // key clause at all is a measured silent accept — which is why FileKeyRole.Entry exists.
        new("SR-12.4.5.2-8", "12.4.5.2", "ISO §2023:12.4.5.2 SR8",
            "The associated file description entry shall not be a sort-merge file description entry",
            FileKinds.SortMerge, FileKeyRole.Entry,
            SpecifiesIndexedFormat,
            (_, _) => true,
            (f, op) => $"file '{f.DisplayName}' is described by a sort-merge file description entry, but its file "
                + $"control entry specifies the indexed format ({IndexedFormatMarker(f)}); the file description "
                + "entry associated with ISO " + op.Edition.CiteFrom2002("§2002:12.3.4.1 Format 1", "§2023:12.4.5.1 Format 1", y2014: "§2014:12.4.4.1 Format 1") + " shall not be a sort-merge file description entry "
                + "(ISO " + op.Edition.CiteFrom2002("§2002:12.3.4.2 SR9", "§2023:12.4.5.2 SR8", y2014: "§2014:12.4.4.2 SR8") + ")",
            DiagnosticCatalog.FileControlFormatOnSortMerge)
        { Window = From2002 },

        new("SR-12.4.5.2-9", "12.4.5.2", "ISO §2023:12.4.5.2 SR9",
            "The associated file description entry shall not be a sort-merge file description entry",
            FileKinds.SortMerge, FileKeyRole.Entry,
            SpecifiesRelativeFormat,
            (_, _) => true,
            (f, op) => $"file '{f.DisplayName}' is described by a sort-merge file description entry, but its file "
                + $"control entry specifies the relative format ({RelativeFormatMarker(f)}); the file description "
                + "entry associated with ISO " + op.Edition.CiteFrom2002("§2002:12.3.4.1 Format 2", "§2023:12.4.5.1 Format 2", y2014: "§2014:12.4.4.1 Format 2") + " shall not be a sort-merge file description entry "
                + "(ISO " + op.Edition.CiteFrom2002("§2002:12.3.4.2 SR10", "§2023:12.4.5.2 SR9", y2014: "§2014:12.4.4.2 SR9") + ")",
            DiagnosticCatalog.FileControlFormatOnSortMerge)
        { Window = From2002 },

        // ── The ENTRY — §2023:12.4.5.2 SR11 and SR13 ─────────────────────────────────────────────
        // SR11 is SR8/SR9's twin one format over: Format 3 (sequential) is specified by a clause that ONLY Format 3
        // prints, ORGANIZATION IS LINE SEQUENTIAL or RECORD DELIMITER. Its second sentence is the SD arm (the same
        // sentence SR8 and SR9 close with, one code); its first is the organization arm, which only an indexed or
        // relative file can break. A SORT-MERGE file is left to the second sentence, and a REPORT file is one
        // Format 3 is stated FOR ("a sequential file or a report file"), so it is exempt from the first.
        new("SR-12.4.5.2-11", "12.4.5.2", "ISO §2023:12.4.5.2 SR11",
            "The associated file description entry shall not be a sort-merge file description entry",
            FileKinds.SortMerge, FileKeyRole.Entry,
            SpecifiesSequentialFormat,
            (_, _) => true,
            (f, op) => $"file '{f.DisplayName}' is described by a sort-merge file description entry, but its file "
                + $"control entry specifies the sequential format ({SequentialFormatMarker(f)}); the file description "
                + "entry associated with ISO " + op.Edition.CiteFrom2002("§2002:12.3.4.1 Format 3", "§2023:12.4.5.1 Format 3", y2014: "§2014:12.4.4.1 Format 3") + " shall not be a sort-merge file description entry "
                + "(ISO " + op.Edition.CiteFrom2002("§2002:12.3.4.2 SR12", "§2023:12.4.5.2 SR11", y2014: "§2014:12.4.4.2 SR11") + ")",
            DiagnosticCatalog.FileControlFormatOnSortMerge)
        { Window = From2002 },

        new("SR-12.4.5.2-11", "12.4.5.2", "ISO §2023:12.4.5.2 SR11",
            "Format 3 shall be specified only for a sequential file or a report file",
            FileKinds.Indexed | FileKinds.Relative, FileKeyRole.Entry,
            f => !f.IsReportFile && SpecifiesSequentialFormat(f),
            (_, _) => true,
            (f, op) => $"file '{f.DisplayName}' is {f.OrganizationFace(op.Edition)}, but its file control entry specifies the "
                + $"sequential format ({SequentialFormatMarker(f)}), which appears only in {SequentialFormatOf(op.Edition)}; "
                + $"Format 3 shall be specified only for a sequential file or a report file ({SequentialFormatRule(op.Edition)})",
            DiagnosticCatalog.FileControlFormat3OnKeyedFile),

        // SR13 — the SD's own rule: the entry of a sort-merge file is Format 4 (SELECT [OPTIONAL], ASSIGN,
        // [[ORGANIZATION IS] SEQUENTIAL]). It answers the clauses SR8/SR9/SR11 cannot name a format for — ACCESS MODE,
        // FILE STATUS, LOCK MODE, RESERVE and SHARING each belong to Formats 1 to 3 together — so every clause beyond
        // Format 4 is reported by exactly one row. The quoted sentence is the one that ties Format 4 to the SD.
        new("SR-12.4.5.2-13", "12.4.5.2", "ISO §2023:12.4.5.2 SR13",
            "The associated file description entry shall be a sort-merge file description entry",
            FileKinds.SortMerge, FileKeyRole.Entry,
            f => SharedClauseBeyondFormat4(f) is not null,
            (_, _) => true,
            (f, op) => $"file '{f.DisplayName}' is described by a sort-merge file description entry, so its file control "
                + "entry shall be ISO " + op.Edition.CiteFrom2002("§2002:12.3.4.1 Format 4", "§2023:12.4.5.1 Format 4", y2014: "§2014:12.4.4.1 Format 4") + " — SELECT, ASSIGN and [ORGANIZATION IS] SEQUENTIAL only — but "
                + $"it writes {SharedClauseBeyondFormat4(f)}, which Format 4 does not print; Format 4 is the entry "
                + "of a sort-merge file and the file description entry associated with it shall be a sort-merge "
                + "file description entry (ISO " + op.Edition.CiteFrom2002("§2002:12.3.4.2 SR13", "§2023:12.4.5.2 SR13", y2014: "§2014:12.4.4.2 SR12") + ")",
            DiagnosticCatalog.FileControlFormatOnSortMerge)
        { Window = From2002 },
    ];

    /// <summary>What a SUPPRESS WHEN operand IS, in the words §2023:12.4.5.6.3 SR7 uses — the phrase its three rows
    /// print.</summary>
    private static string SuppressWhenFace(SuppressWhenOperand? s) => s switch
    {
        { Form: SuppressWhenForm.NotAlphanumericOrNational } =>
            "neither an alphanumeric nor a national literal nor a character figurative constant",
        { Form: SuppressWhenForm.Figurative } => "a figurative constant",
        { Form: SuppressWhenForm.AllLiteral } => $"an ALL {ClassFace(s.Class)} literal",
        _ => $"{(s?.Class is LiteralClass.Alphanumeric ? "an" : "a")} {ClassFace(s?.Class)} literal",
    };

    private static string ClassFace(LiteralClass? c) => c switch
    {
        LiteralClass.National => "national",
        LiteralClass.Boolean => "boolean",
        _ => "alphanumeric",
    };

    /// <summary>The key's window when it reaches past the file's minimum record size (§2023:12.4.5.12.3 SR4 /
    /// §2023:12.4.5.6.3 SR5 — "contained within the first n bytes of the record, where n equals the minimum record size
    /// specified for the file"; §2023:13.18.43.4 GR9 supplies the minimum a RECORD clause leaves unstated; at --std 85 the minimum is the smaller of the format 3 clause's integer-4 and the smallest record described, §1985:VII.3.8.4 GR14, never the maximum-sized RecordSizeRange of GR15: FileModel.SpecifiedMinRecordSize), else null.
    /// A key outside this file's records is SR2's to report, and is not measured here.</summary>
    private static FileKeyMatching.KeyWindow? BeyondMinimum(FileModel f, DataItem? key, IReadOnlyList<int> occurrence) =>
        FileKeyMatching.KeyWindowInFile(f, key, occurrence) is { } w && w.MaxEnd > f.SpecifiedMinRecordSize ? w : null;

    /// <summary>The key — the prime record key, or ANOTHER alternate record key clause — whose leftmost byte
    /// position is the position of <paramref name="op"/>'s item (§2023:12.4.5.6.3 SR4), rendered for the message, else
    /// null. Positions are compared as <see cref="FileKeyMatching.KeyWindow"/>'s record offset PLUS whether a
    /// variable-length member precedes the key: two keys can only share a fixed-run offset by overlapping or by one
    /// following a zero-width dynamic-length member, and in the second case they are not at one position.
    /// The prime key is asked first so an alternate that coincides with both hears about the one SR4 names first.</summary>
    private static string? CoincidingKey(FileModel f, FileKeyOperand op)
    {
        // SR4's last sentence: "This restriction does not apply in the case where either key is specified using the
        // SOURCE phrase" — so a SOURCE-form subject has no rule here, and a SOURCE-form key is no other key to
        // coincide with (its clause's data-name-1 Item is null, and the prime's PrimeKey.Item is null).
        if (op.Source is not null || FileKeyMatching.KeyWindowInFile(f, op.Item, op.Occurrence) is not { } mine) return null;
        bool Same(DataItem? other, IReadOnlyList<int> occurrence) =>
            FileKeyMatching.KeyWindowInFile(f, other, occurrence) is { } w && w.Offset == mine.Offset && w.FollowsVariable == mine.FollowsVariable;
        if (Same(f.PrimeKey?.Item, f.PrimeKey?.Subscripts ?? [])) return $"the prime record key '{f.RecordKeyOperand?.Name}'";
        for (int i = 0; i < f.AlternateKeyNames.Count; i++)
            if (i != op.Ordinal && Same(f.AlternateKeyNames[i].Item, f.AlternateKeyNames[i].Subscripts))
                return $"another alternate record key '{f.AlternateKeyNames[i].Operand.Name}'";
        return null;
    }

    private static string BeyondMinimumMessage(FileModel f, FileKeyOperand op, string n, string citation, string unit = "bytes")
    {
        string where = BeyondMinimum(f, op.Item, op.Occurrence) switch
        {
            { FollowsVariable: true } w => $"follows a variable-length member of its record and can reach byte {w.MaxEnd}",
            { } w => $"occupies bytes {w.Offset + 1}..{w.MaxEnd} of the record",
            null => "is not contained within the minimum record size",
        };
        return $"{op.ClauseFace} {op.Written} {where}, but indexed file '{f.DisplayName}' contains variable-length "
            + $"records with minimum size {f.SpecifiedMinRecordSize}; the key shall be contained within the first {n} {unit} of the "
            + $"record, where {n} equals the minimum record size ({citation})";
    }

    /// <summary>⛔ THE 1985 READING OF THE VARIABLE-LENGTH KEY RULE. §2023:12.4.5.12.3 SR3 and
    /// §2023:12.4.5.6.3 SR3 say "Data-name-1 and data-name-2 shall not reference a variable-length data item" (a dynamic-length
    /// elementary item or a dynamic-capacity table), which <see cref="Rules"/> screens; COBOL-85 says something else — "Data-name-1
    /// must not reference a group item that contains a variable occurrence data item" (§1985:IX.2.7.3 SR3 for the RECORD KEY,
    /// §1985:IX.2.5.3 SR3 for the ALTERNATE RECORD KEY) — a group holding an OCCURS DEPENDING ON table, which the 2023 rules do
    /// NOT forbid. A different rule, so its own rows, in force below COBOL-2002 only (the group's window) and
    /// re-derived from <c>specs/ANSI_COBOL_1985.md</c> by <c>FileControlKeyRuleDriftTests</c>. The 1985 SOURCE phrase does not
    /// exist, so every operand is a data-name-1.</summary>
    internal static readonly ImmutableArray<FileControlKeyRule> Rules1985 = In(Cobol85,
    [
        // ⛔ SR2 OF BOTH KEY CLAUSES, THE 1985 PRINTING: "Data-name-1 must reference a data item of the category
        // alphanumeric within a record description entry associated with the file-name to which the … clause is subordinate" —
        // two obligations (a category and a location), so two rows each, as §2023:12.4.5.12.3 SR2 / §2023:12.4.5.6.3 SR2. They
        // REPLACE those rows below COBOL-2002 (Supersedes), so a key outside the file's records, or a sum counter named as a key
        // (§1985:XIII.3.9.3 SR10d makes it a data-name), is refused under the rule its edition's text prints. COBOL-85 has no
        // national category, so the category row asks for alphanumeric alone.
        new("1985-SR-IX.2.7.3-2", "IX.2.7.3", "ANSI §1985:IX.2.7.3 SR2",
            "alphanumeric within a record description entry associated with the file-name to which the RECORD KEY clause is subordinate",
            FileKinds.Indexed, FileKeyRole.PrimeRecordKey,
            f => f.HasFd && f.Records.Count > 0,
            (f, op) => op.Name is not null && !FileKeyMatching.IsInRecordOfFile(f, op.Item),
            (f, op) => $"{op.ClauseFace} {op.Written} {(op.Item is null ? "references nothing described in this program" : "references an item outside this file's record descriptions")}; "
                + $"{op.OperandFace} must reference a data item within a record description entry associated with "
                + $"'{f.SelectName}' (ANSI §1985:IX.2.7.3 SR2)")
        { Supersedes = "SR-12.4.5.12.3-2" },
        new("1985-SR-IX.2.7.3-2", "IX.2.7.3", "ANSI §1985:IX.2.7.3 SR2",
            "must reference a data item of the category alphanumeric",
            FileKinds.Indexed, FileKeyRole.PrimeRecordKey,
            _ => true,
            (_, op) => op.Item is { } i && !ItemCategory.IsAlphanumeric(i, op.Edition),
            (_, op) => $"{op.ClauseFace} {op.Written} is {ItemCategory.Face(op.Item!, op.Edition)}; {op.OperandFace} must reference "
                + "a data item of the category alphanumeric (ANSI §1985:IX.2.7.3 SR2)")
        { Supersedes = "SR-12.4.5.12.3-2" },
        new("1985-SR-IX.2.5.3-2", "IX.2.5.3", "ANSI §1985:IX.2.5.3 SR2",
            "alphanumeric within a record description entry associated with the file-name to which the ALTERNATE RECORD KEY clause is subordinate",
            FileKinds.Indexed, FileKeyRole.AlternateRecordKey,
            f => f.HasFd && f.Records.Count > 0,
            (f, op) => !FileKeyMatching.IsInRecordOfFile(f, op.Item),
            (f, op) => $"{op.ClauseFace} {op.Written} {(op.Item is null ? "references nothing described in this program" : "references an item outside this file's record descriptions")}; "
                + $"{op.OperandFace} must be defined within a record description entry associated with "
                + $"'{f.SelectName}' (ANSI §1985:IX.2.5.3 SR2)")
        { Supersedes = "SR-12.4.5.6.3-2" },
        new("1985-SR-IX.2.5.3-2", "IX.2.5.3", "ANSI §1985:IX.2.5.3 SR2",
            "must be defined as a data item of the category alphanumeric",
            FileKinds.Indexed, FileKeyRole.AlternateRecordKey,
            _ => true,
            (_, op) => op.Item is { } i && !ItemCategory.IsAlphanumeric(i, op.Edition),
            (_, op) => $"{op.ClauseFace} {op.Written} is {ItemCategory.Face(op.Item!, op.Edition)}; {op.OperandFace} must be defined "
                + "as a data item of the category alphanumeric (ANSI §1985:IX.2.5.3 SR2)")
        { Supersedes = "SR-12.4.5.6.3-2" },

        new("1985-SR-IX.2.7.3-3", "IX.2.7.3", "ANSI §1985:IX.2.7.3 SR3",
            "must not reference a group item that contains a variable occurrence data item",
            FileKinds.Indexed, FileKeyRole.PrimeRecordKey,
            _ => true,
            (_, op) => op.Item is { IsGroup: true } g && DataItem.HasOdoBeneath(g),
            (_, op) => $"{op.ClauseFace} {op.Written} is a group item that contains a variable occurrence data item "
                + "(a table with OCCURS DEPENDING ON); it must not be (ANSI §1985:IX.2.7.3 SR3)"),
        new("1985-SR-IX.2.5.3-3", "IX.2.5.3", "ANSI §1985:IX.2.5.3 SR3",
            "must not reference a group item that contains a variable occurrence data item",
            FileKinds.Indexed, FileKeyRole.AlternateRecordKey,
            _ => true,
            (_, op) => op.Item is { IsGroup: true } g && DataItem.HasOdoBeneath(g),
            (_, op) => $"{op.ClauseFace} {op.Written} is a group item that contains a variable occurrence data item "
                + "(a table with OCCURS DEPENDING ON); it must not be (ANSI §1985:IX.2.5.3 SR3)"),

        // ⛔ THE OCCURS BAN OF THE THREE KEY CLAUSES, THE 1985 PRINTING. COBOL-85 has no rule that an operand "shall not
        // be subject to any OCCURS clauses"; it has §1985:IV.4.3.8.2.3 SR4, "Each table element reference must be subscripted except
        // when such reference appears" in four contexts that are none of these clauses, and the clauses' formats write no subscript. One
        // rule, so one designation (ClauseOperandRules1985.TableElementSubscripted) and three rows, each RESTATING its 2023 row (which
        // is COBOL-2023's alone) at COBOL-85.
        Of1985(ClauseOperandRules1985.TableElementSubscripted, "SR-12.4.5.12.3-1",
            (_, op) => $"{op.ClauseFace} {op.Written} is subject to an OCCURS clause, so naming it is a table element reference, which must be "
                + $"subscripted, and {op.OperandFace} is written without a subscript ({ClauseOperandRules1985.TableElementSubscripted.Citation})"),
        Of1985(ClauseOperandRules1985.TableElementSubscripted, "SR-12.4.5.6.3-1",
            (_, op) => $"{op.ClauseFace} {op.Written} is subject to an OCCURS clause, so naming it is a table element reference, which must be "
                + $"subscripted, and {op.OperandFace} is written without a subscript ({ClauseOperandRules1985.TableElementSubscripted.Citation})"),
        Of1985(ClauseOperandRules1985.TableElementSubscripted, "SR-12.4.5.13.3-1",
            (_, op) => $"{op.ClauseFace} '{op.Name}' is subject to an OCCURS clause, so naming it is a table element reference, which must be "
                + $"subscripted, and data-name-1 is written without a subscript ({ClauseOperandRules1985.TableElementSubscripted.Citation})"),

        // The RELATIVE KEY item's own rules (§1985:VIII.2.4.3 SR2 and SR3), which §2023:12.4.5.13.3 SR2 and SR3 re-number.
        Of1985(ClauseOperandRules1985.RelativeKeyUnsignedInteger, "SR-12.4.5.13.3-2",
            (_, op) => $"{op.ClauseFace} '{op.Name}' must reference an unsigned integer data item whose description does not contain the "
                + $"PICTURE symbol 'P' ({ClauseOperandRules1985.RelativeKeyUnsignedInteger.Citation})"),
        Of1985(ClauseOperandRules1985.RelativeKeyNotInRecord, "SR-12.4.5.13.3-3",
            (f, op) => $"{op.ClauseFace} '{op.Name}' must not be defined within a record description of file '{f.DisplayName}' "
                + $"({ClauseOperandRules1985.RelativeKeyNotInRecord.Citation})"),

        // ⛔ THE KEY RULES COBOL-85 PRINTS WITH ITS OWN NUMBERS (kb/Work PB4950): the same obligations as §2023:12.4.5.6.3 SR4 and
        // SR5 and §2023:12.4.5.12.3 SR4, in the indexed module's wording ("character position"), each REPLACING its 2023 row below
        // COBOL-2002.
        new("1985-SR-IX.2.5.3-4", "IX.2.5.3", "ANSI §1985:IX.2.5.3 SR4",
            "must not reference an item whose leftmost character position corresponds to the leftmost character position of the prime record key or of any other alternate record key",
            FileKinds.Indexed, FileKeyRole.AlternateRecordKey,
            _ => true,
            (f, op) => CoincidingKey(f, op) is not null,
            (f, op) => $"{op.ClauseFace} '{op.Name}' begins at the same character position as "
                + $"{CoincidingKey(f, op) ?? "the prime record key or another alternate record key"}; data-name-1 "
                + "must not reference an item whose leftmost character position corresponds to the leftmost character position "
                + "of the prime record key or of any other alternate record key (ANSI §1985:IX.2.5.3 SR4)")
        { Supersedes = "SR-12.4.5.6.3-4" },
        new("1985-SR-IX.2.5.3-5", "IX.2.5.3", "ANSI §1985:IX.2.5.3 SR5",
            "each alternate record key must be contained within the first x character positions of the record",
            FileKinds.Indexed, FileKeyRole.AlternateRecordKey,
            f => f.RecordSizeVaries,
            (f, op) => BeyondMinimum(f, op.Item, op.Occurrence) is not null,
            (f, op) => BeyondMinimumMessage(f, op, "x", "ANSI §1985:IX.2.5.3 SR5", "character positions"))
        { Supersedes = "SR-12.4.5.6.3-5" },
        new("1985-SR-IX.2.7.3-4", "IX.2.7.3", "ANSI §1985:IX.2.7.3 SR4",
            "the prime record key must be contained within the first x character positions of the record",
            FileKinds.Indexed, FileKeyRole.PrimeRecordKey,
            f => f.RecordSizeVaries,
            (f, op) => BeyondMinimum(f, op.Item, op.Occurrence) is not null,
            (f, op) => BeyondMinimumMessage(f, op, "x", "ANSI §1985:IX.2.7.3 SR4", "character positions"))
        { Supersedes = "SR-12.4.5.12.3-4" },

        // ⛔ THE FORMAT-LEVEL RULES (§2023:12.4.5.2 SR8, SR9, SR10) HAVE NO NUMBERED COBOL-85 RULE: the 1985 file control entry of
        // each organization PRINTS the clauses it takes (§1985:IX.2.3.2 the RECORD KEY and ALTERNATE RECORD KEY clauses of the indexed
        // entry, §1985:VIII.2.3.2 and §1985:VIII.2.4.2 the RELATIVE KEY clause of the relative entry), so a clause written in the entry
        // of an organization that does not print it breaks the general format, and an ACCESS RANDOM or DYNAMIC relative file prints
        // its RELATIVE KEY phrase in the format. Rule ids carry FMT where the quoted words are the general format's (re-derived by
        // FileControlKeyRuleDriftTests from the clause's "General Format" subsection).
        new("1985-FMT-IX.2.3.2-RECORD-KEY", "IX.2.3.2", "ANSI §1985:IX.2.3.2",
            "RECORD KEY IS data-name-1",
            FileKinds.AnyOrganization & ~FileKinds.Indexed, FileKeyRole.PrimeRecordKey,
            _ => true,
            (_, op) => op.Name is not null && op.IsClauseHead,
            (f, op) => $"file '{f.DisplayName}' has a {op.ClauseFace} clause, which the general format prints only in the indexed file "
                + $"control entry (ANSI §1985:IX.2.3.2), but this file is {f.OrganizationFace(EditionInfo.Of(85))}")
        { Supersedes = "SR-12.4.5.2-8" },
        new("1985-FMT-IX.2.3.2-ALTERNATE-RECORD-KEY", "IX.2.3.2", "ANSI §1985:IX.2.3.2",
            "ALTERNATE RECORD KEY IS data-name-2",
            FileKinds.AnyOrganization & ~FileKinds.Indexed, FileKeyRole.AlternateRecordKey,
            _ => true,
            (_, op) => op.IsClauseHead,
            (f, op) => $"file '{f.DisplayName}' has an {op.ClauseFace} clause, which the general format prints only in the indexed file "
                + $"control entry (ANSI §1985:IX.2.3.2), but this file is {f.OrganizationFace(EditionInfo.Of(85))}")
        { Supersedes = "SR-12.4.5.2-8" },
        new("1985-FMT-VIII.2.3.2-RELATIVE-KEY", "VIII.2.3.2", "ANSI §1985:VIII.2.3.2",
            "RELATIVE KEY IS data-name-1",
            FileKinds.AnyOrganization & ~FileKinds.Relative, FileKeyRole.RelativeKey,
            _ => true,
            (_, op) => op.Name is not null,
            (f, op) => $"file '{f.DisplayName}' has a {op.ClauseFace} clause, which the general format prints only in the relative file "
                + $"control entry (ANSI §1985:VIII.2.3.2), but this file is {f.OrganizationFace(EditionInfo.Of(85))}")
        { Supersedes = "SR-12.4.5.2-9" },
        new("1985-FMT-VIII.2.4.2-RELATIVE-KEY", "VIII.2.4.2", "ANSI §1985:VIII.2.4.2",
            "RELATIVE KEY IS data-name-1",
            FileKinds.Relative, FileKeyRole.RelativeKey,
            f => f.AccessMode != FileAccessMode.Sequential,
            (_, op) => op.Name is null,
            (f, op) => $"relative file '{f.DisplayName}' is ACCESS {f.AccessMode.ToString().ToUpperInvariant()} but has no "
                + $"{op.ClauseFace} clause; the general format of the ACCESS MODE clause prints RELATIVE KEY IS data-name-1 with "
                + "RANDOM and DYNAMIC (ANSI §1985:VIII.2.4.2)")
        { Supersedes = "SR-12.4.5.2-10" },
        // §2023:12.4.5.2 SR11's organization sentence ("Format 3 shall be specified only for a sequential file or a report file")
        // has no numbered COBOL-85 rule either: the PADDING CHARACTER and RECORD DELIMITER clauses are printed by the sequential
        // file control entry (§1985:VII.2.3.2) and by neither the relative (§1985:VIII.2.3.2) nor the indexed (§1985:IX.2.3.2) one.
        // It replaces only that arm (COBOL2912); SR11's sort-merge sentence keeps its own row and code.
        new("1985-FMT-VII.2.3.2-SEQUENTIAL-CLAUSE", "VII.2.3.2", "ANSI §1985:VII.2.3.2",
            "PADDING CHARACTER IS",
            FileKinds.Indexed | FileKinds.Relative, FileKeyRole.Entry,
            f => !f.IsReportFile && SpecifiesSequentialFormat(f),
            (_, _) => true,
            (f, _) => $"file '{f.DisplayName}' is {f.OrganizationFace(EditionInfo.Of(85))}, but its file control entry has {SequentialFormatMarker(f)}, "
                + "which the general format prints only in the sequential file control entry (ANSI §1985:VII.2.3.2); the relative "
                + "and indexed file control entries print no such clause (§1985:VIII.2.3.2, §1985:IX.2.3.2)",
            DiagnosticCatalog.FileControlFormat3OnKeyedFile)
        { Supersedes = "SR-12.4.5.2-11" },

        // ⛔ THE 1985 SORT-MERGE ENTRY IS SELECT AND ASSIGN ONLY. §1985:XI.2.3.2 prints
        // `SELECT file-name-1 ASSIGN TO {implementor-name-1 | literal-1} …` and §1985:XI.2.3.3 SR2 says "Since file-name-1
        // represents a sort or merge file, only the ASSIGN clause is permitted to follow file-name-1 in the FILE-CONTROL
        // paragraph." — Format 4's OPTIONAL and [ORGANIZATION IS] SEQUENTIAL are COBOL-2002's. One rule answers every clause an
        // SD's entry writes, one report per clause (as the 2002+ rows report one per clause beyond Format 4), so the 2023
        // sort-merge rows are windowed from 2002 rather than reporting beside it.
        new("1985-SR-XI.2.3.3-2", "XI.2.3.3", "§1985:XI.2.3.3 SR2",
            "only the ASSIGN clause is permitted to follow file-name-1",
            FileKinds.SortMerge, FileKeyRole.ClauseBeyondAssign,
            _ => true,
            (_, _) => true,
            (f, op) => $"file '{f.DisplayName}' is described by a sort-merge file description entry, but its file control entry "
                + $"writes {op.Name}; §1985:XI.2.3.3 SR2: \"Since file-name-1 represents a sort or merge file, only the ASSIGN clause "
                + "is permitted to follow file-name-1 in the FILE-CONTROL paragraph.\" (§1985:XI.2.3.2 prints SELECT file-name-1 "
                + "ASSIGN TO and nothing else)",
            DiagnosticCatalog.FileControlFormatOnSortMerge),
    ]);

    /// <summary>One <see cref="Rules1985"/> row from its <see cref="Rule1985"/> designation: the id, clause, citation and quoted text are
    /// the designation's, so a row cannot cite a clause its text is not in, and it REPLACES the 2023 row
    /// <paramref name="supersedes"/> below COBOL-2002.</summary>
    private static FileControlKeyRule Of1985(Rule1985 rule, string supersedes, Func<FileModel, FileKeyOperand, string> message) =>
        Restating(supersedes, $"1985-SR-{rule.Clause}-{rule.Ordinal}", rule.Clause, rule.Citation, rule.RuleText, message);

    /// <summary>⛔ A ROW THAT RESTATES A 2023 ROW IN ANOTHER EDITION'S WORDS TAKES ITS SUBJECT FROM THAT ROW: the file
    /// kinds it is screened on, the clause it is stated about, its precondition and its violated predicate are the
    /// <paramref name="supersedes"/> row's, which is what "the same obligation under the other edition's numbering and wording"
    /// means, so the two cannot drift; only the id, the citation, the quoted rule and the message are the edition's own.</summary>
    private static FileControlKeyRule Restating(
        string supersedes, string ruleId, string clause, string citation, string ruleText, Func<FileModel, FileKeyOperand, string> message)
    {
        var from2023 = Rules.Single(r => r.RuleId == supersedes);
        return new(ruleId, clause, citation, ruleText, from2023.ScreenedOn, from2023.Role, from2023.Applies, from2023.Violated, message,
            from2023.Code)
        { Supersedes = supersedes };
    }

    /// <summary>⛔ THE OCCURS BANS AT COBOL-2014. The 2014 text prints "Data-name-1 and data-name-2 shall not be subscripted"
    /// for the RECORD KEY and ALTERNATE RECORD KEY clauses (§2014:12.4.4.11.2 SR1, §2014:12.4.4.5.2 SR1) and "Data-name-1 shall not be
    /// subscripted" for RELATIVE KEY (§2014:12.4.4.12.2 SR1), which the capture refuses where it is written; the 2023 words "shall not be subject to any OCCURS clauses" are not in it. A key that
    /// names a table element is then an unsubscripted table element reference, which §2014:8.4.1.2.2 SR5 refuses, so each 2023 OCCURS
    /// row is restated at 2014 by that rule, the one the other editions below 2023 cite for the same refusal.</summary>
    internal static readonly ImmutableArray<FileControlKeyRule> Rules2014 = In(Cobol2014,
    [
        .. new[] { "SR-12.4.5.12.3-1", "SR-12.4.5.6.3-1", "SR-12.4.5.13.3-1" }.Select(id => Restating(
            id, "2014-SR-8.4.1.2.2-5", "8.4.1.2.2", "ISO §2014:8.4.1.2.2 SR5",
            "Each table element reference shall be subscripted except when such reference appears",
            (_, op) => $"{op.ClauseFace} {(op.Role is FileKeyRole.RelativeKey ? $"'{op.Name}'" : op.Written)} is subject to an OCCURS clause, so naming it "
                + $"is a table element reference, which shall be subscripted, and {(op.Role is FileKeyRole.RelativeKey ? "data-name-1" : op.OperandFace)} "
                + "is written without a subscript (ISO §2014:8.4.1.2.2 SR5)")),
    ]);

    /// <summary>⛔ THE 2002 READING OF THE SAME RULE. COBOL-2002 words the rule as the 2023 text does
    /// — "Data-name-1 and data-name-2 shall not reference a variable-length data item" (§2002:12.3.4.12.2 SR3 for the RECORD KEY,
    /// §2002:12.3.4.5.2 SR3 for the ALTERNATE RECORD KEY) — but defines the term wider: an alphanumeric group item "that has an
    /// entry subordinate to it that specifies the variable-table format of the OCCURS clause is a variable-length data item"
    /// (§2002:13.16.36.3 GR8), where §2014:8.5.1.8 narrows it to a dynamic-capacity table or a dynamic-length elementary item.
    /// So at COBOL-2002 alone a group holding an OCCURS DEPENDING ON table is refused, and <see cref="Rules"/>' IsDynamicLength
    /// test (which a 2002 program cannot meet) is no screen of it. Re-derived from <c>specs/ISO_COBOL_2002.md</c> by
    /// <c>FileControlKeyRuleDriftTests</c>.</summary>
    internal static readonly ImmutableArray<FileControlKeyRule> Rules2002 = In(Cobol2002,
    [
        new("2002-SR-12.3.4.12.2-3", "12.3.4.12.2", "§2002:12.3.4.12.2 SR3",
            "shall not reference a variable-length data item",
            FileKinds.Indexed, FileKeyRole.PrimeRecordKey,
            _ => true,
            (_, op) => op.Item is { IsGroup: true } g && DataItem.HasOdoBeneath(g),
            (_, op) => $"{op.ClauseFace} {op.Written} is a group item that contains a variable-table OCCURS clause "
                + "(OCCURS DEPENDING ON), so it is a variable-length data item and shall not be referenced "
                + "(§2002:12.3.4.12.2 SR3 and §2002:13.16.36.3 GR8)"),
        new("2002-SR-12.3.4.5.2-3", "12.3.4.5.2", "§2002:12.3.4.5.2 SR3",
            "shall not reference a variable-length data item",
            FileKinds.Indexed, FileKeyRole.AlternateRecordKey,
            _ => true,
            (_, op) => op.Item is { IsGroup: true } g && DataItem.HasOdoBeneath(g),
            (_, op) => $"{op.ClauseFace} {op.Written} is a group item that contains a variable-table OCCURS clause "
                + "(OCCURS DEPENDING ON), so it is a variable-length data item and shall not be referenced "
                + "(§2002:12.3.4.5.2 SR3 and §2002:13.16.36.3 GR8)"),
    ]);

    /// <summary>Every row of every edition, in the order a program hears them: the 2023 rows, then each lower edition's own (only one
    /// lower edition's rows are in force at any edition, so the rows in force keep that order).</summary>
    private static readonly ImmutableArray<FileControlKeyRule> Table = [.. Rules, .. Rules1985, .. Rules2002, .. Rules2014];

    /// <summary>The rows in force at each edition (<see cref="RulesFor"/>), computed once.</summary>
    private static readonly FrozenDictionary<int, ImmutableArray<FileControlKeyRule>> InForce = ByEdition();

    private static FrozenDictionary<int, ImmutableArray<FileControlKeyRule>> ByEdition()
    {
        var byYear = new Dictionary<int, ImmutableArray<FileControlKeyRule>>();
        foreach (int year in EditionInfo.All)
        {
            var held = Table.Where(r => r.Window.IsInForceAt(year)).ToList();
            byYear[year] = [.. held.Where(r => !held.Any(n => n.Replaces(r)))];
        }
        return byYear.ToFrozenDictionary();
    }

    /// <summary>⛔ THE ROWS IN FORCE AT <paramref name="edition"/>, ONE FILTER FOR EVERY EDITION: each row whose
    /// <see cref="FileControlKeyRule.Window"/> holds the edition, less the 2023 rows a held row restates under the same diagnostic
    /// (<see cref="FileControlKeyRule.Replaces"/>). A rule a new edition adds or rewords is a row with its window; no arm here
    /// names an edition.</summary>
    internal static ImmutableArray<FileControlKeyRule> RulesFor(EditionInfo edition) => InForce[edition.Year];

    /// <summary>A group of rows in force in <paramref name="window"/> alone: one lower edition's own rows.</summary>
    private static ImmutableArray<FileControlKeyRule> In(EditionWindow window, FileControlKeyRule[] rows) =>
        [.. rows.Select(r => r with { Window = window })];

    // The windows the rows carry. Properties rather than fields, so no row initializer above can read one before it is set.
    private static EditionWindow Cobol85 => new(85, RemovedIn: 2002);
    private static EditionWindow Cobol2002 => new(2002, RemovedIn: 2014);
    private static EditionWindow Cobol2014 => new(2014, RemovedIn: 2023);
    private static EditionWindow Cobol2023 => new(2023);
    private static EditionWindow From2002 => new(2002);
}
