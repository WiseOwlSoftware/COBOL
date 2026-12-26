// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions.Diagnostics;

namespace WiseOwl.Cobol.Compiler.Binding.StatementRules;

using DialectBehavior = WiseOwl.Cobol.Runtime.DialectBehavior;
using DialectBehaviors = WiseOwl.Cobol.Runtime.DialectBehaviors;

/// <summary>The syntax rules of the READ statement (§2023:14.9.30.3) over the file's organization and access mode.</summary>
internal sealed class ReadRules(EditionContext edition, StatementPhraseRules phrases)
{
    /// <summary>READ … PREVIOUS on a file whose records end at a line delimiter is refused (COBOL1720), by the rule each edition has.
    /// COBOL-2023, which has the line sequential file, forbids it: "The phrase PREVIOUS shall not be specified if FILE ORGANIZATION LINE
    /// SEQUENTIAL is specified in the file control entry for file-name-1" (§2023:14.9.30.3 SR7). COBOL-2002 and COBOL-2014 have no such
    /// file and no such rule: the file is a sequential file whose RECORD DELIMITER clause names LINE-SEQUENTIAL, a method this
    /// implementation provides (docs/conformance/7/DOC-A.1-150.md). There PREVIOUS is processor-dependent (§2002:B.3 item 25, §2014:A.3
    /// item 33), and an implementation may support a subset it documents (§2002:3.1.5, §2014:3.2.5): this one reads no
    /// line-delimited file in reverse order, and the message says that it is this implementation's limit.</summary>
    public void CheckReadPreviousOrganization(FileModel file)
    {
        if (file.Organization is not FileOrganization.LineSequential) return;
        var info = edition.Edition;
        if (DialectBehaviors.IsActive(DialectBehavior.LineSequentialFileRules, info.Year))
        {
            phrases.ScreenForbiddenPhrase(true, "PREVIOUS", "READ", "a file with line sequential organization", "ISO §2023:14.9.30.3 SR7");
            return;
        }
        edition.Removed(DiagnosticCatalog.IoPhraseForbiddenHere.Code,
            $"READ '{file.DisplayName}' PREVIOUS — the records of the file end at a line delimiter, and WiseOwl COBOL does not read such "
            + "a file in reverse order (WiseOwl COBOL's conformance statement, section 7, DOC-A.1-150; the PREVIOUS phrase is "
            + $"processor-dependent, ISO {info.CiteFrom2002("§2002:B.3 item 25", "§2023:A.3 item 39", y2014: "§2014:A.3 item 33")})");
    }

    /// <summary>⛔ THE ONE ENFORCEMENT OF ISO §2023:14.9.30.3 SR6 — "None of the phrases ADVANCING, AT END, NEXT,
    /// NOT AT END, or PREVIOUS shall be specified if ACCESS MODE RANDOM is specified in the file control entry
    /// for file-name-1." Both READ binder arms call THIS: the rule is about the file control entry's access
    /// mode, which every organization has, and a copy per arm is how §2023:14.9.30.3's other phrase rules came to be
    /// enforced on one arm only. ⚠ On the SEQUENTIAL-organization arm it is
    /// DEFENCE IN DEPTH, not the only guard: §2023:12.4.5.5.2 SR2 ("The DYNAMIC and RANDOM phrases shall not be
    /// specified for a sequential file") is screened at the FILE CONTROL ENTRY
    /// (<c>FileControlKeyScreen</c>, COBOL1858), so <c>IsSequential &amp;&amp; AccessMode is Random</c>
    /// does not reach a statement at all. It stays because it is the STATEMENT's own rule and costs a
    /// field test — never because the entry rule might be missing.
    /// <para>The message names EVERY phrase the statement actually wrote — the at-end bracket carries choice
    /// indicators (§2023:5.2.6.4), so AT END and NOT AT END can both be present and both are named.</para></summary>
    public bool CheckReadRandomAccessPhrases(FileModel file, bool advancing, bool atEnd, bool notAtEnd,
        bool next, bool previous)
    {
        if (file.AccessMode != FileAccessMode.Random) return true;
        if (WrittenSequentialReadPhrases(advancing, atEnd, notAtEnd, next, previous) is not { Length: > 0 } present)
            return true;
        phrases.ScreenForbiddenPhrase(true, present, "READ",
            "a file whose file control entry specifies ACCESS MODE RANDOM",
            phrases.IoRule(file, "§1985:VII.4.4.2", "§1985:VIII.4.5.3 SR4", "§1985:IX.4.5.3 SR6", "§2023:14.9.30.3 SR6",
                "§2002:14.8.29.2 SR6", "§2014:14.9.29.2 SR5"));
        return false;
    }

    /// <summary>⛔ THE ONE ENFORCEMENT OF COBOL-85's "THE NEXT PHRASE MUST BE SPECIFIED FOR FILES IN DYNAMIC ACCESS MODE, WHEN
    /// RECORDS ARE TO BE RETRIEVED SEQUENTIALLY" — §1985:VIII.4.5.3 SR3 (relative) and §1985:IX.4.5.3 SR5
    /// (indexed). The 1985 READ of both organizations prints AT END and NOT AT END in format 1 only, and format 1 is the
    /// sequential retrieval (format 2, the random one, carries INVALID KEY), so a READ of a dynamic-access file that writes
    /// either phrase is a sequential read and must write NEXT. COBOL-2002 and later imply the NEXT phrase from those
    /// phrases (§2023:14.9.30.3 SR9), so the requirement is the 1985 dialect's alone, and <c>KeyedIoBinder.BindRead</c> binds the READ as the implied
    /// NEXT it reads either way, the refusal being reported beside it. A PREVIOUS phrase written in NEXT's place is the edition gate's (COBOL0900). Returns true when the statement conforms.</summary>
    public bool CheckReadDynamicNextWritten(FileModel file, bool atEnd, bool notAtEnd, bool next, bool previous)
    {
        if (!edition.Edition.DynamicReadWritesNext || file.AccessMode != FileAccessMode.Dynamic || next || previous || !(atEnd || notAtEnd))
            return true;
        // Each organization's rule is quoted as its own module prints it: the indexed SR5 has a comma the relative SR3 lacks.
        string rule = file.Organization == FileOrganization.Indexed
            ? "§1985:IX.4.5.3 SR5: \"The NEXT phrase must be specified for files in dynamic access mode, when records are to be "
              + "retrieved sequentially\""
            : "§1985:VIII.4.5.3 SR3: \"The NEXT phrase must be specified for files in dynamic access mode when records are to be "
              + "retrieved sequentially\"";
        edition.Error(DiagnosticCatalog.ReadDynamicNextRequired,
            $"READ of {file.Organization.ToString().ToLowerInvariant()} file '{file.DisplayName}' (ACCESS MODE IS DYNAMIC) retrieves "
            + $"sequentially but specifies no NEXT phrase ({rule})");
        return false;
    }

    /// <summary>The phrases ISO §2023:14.9.30.3 SR6 lists, which only a sequential (Format 1) READ prints —
    /// "ADVANCING, AT END, NEXT, NOT AT END, or PREVIOUS" — as the statement wrote them, joined with " / ", or
    /// null when it wrote none. ⛔ THE ONE LIST: <see cref="CheckReadRandomAccessPhrases"/> (SR6 itself) and
    /// <see cref="CheckReadKeyFormat"/> (the same phrases beside a KEY phrase) both name what the statement
    /// ACTUALLY wrote from it, so the two diagnostics cannot disagree about which words make a READ sequential.</summary>
    private static string? WrittenSequentialReadPhrases(bool advancing, bool atEnd, bool notAtEnd, bool next,
        bool previous)
    {
        var present = new List<string>();
        if (advancing) present.Add("ADVANCING");
        if (atEnd) present.Add("AT END");
        if (notAtEnd) present.Add("NOT AT END");
        if (next) present.Add("NEXT");
        if (previous) present.Add("PREVIOUS");
        return present.Count == 0 ? null : string.Join(" / ", present);
    }

    /// <summary>⛔ THE ONE ENFORCEMENT OF "A READ WITH A KEY PHRASE IS A FORMAT 2 (RANDOM) READ",
    /// asked of an INDEXED file after <see cref="CheckReadKeyOrganization"/> (SR10) has passed. ISO §2023:14.9.30.2
    /// prints the KEY phrase in Format 2 only, and Format 2 prints none of the phrases ADVANCING, AT END, NEXT,
    /// NOT AT END or PREVIOUS; §2023:14.9.30.4 GR19: "An implicit or explicit NEXT phrase or a PREVIOUS phrase results
    /// in a sequential read: otherwise, the read is a random read and the rules for format 2 apply." The statement
    /// is refused in either of two ways, and the message names the one that applies, never the other:
    /// <list type="number">
    /// <item><b>It writes a sequential-read phrase beside the KEY phrase</b> (<c>READ f NEXT KEY IS k</c>): the
    /// message names every such phrase the statement wrote, from the list SR6 itself names.</item>
    /// <item><b>It writes none and the file's access mode is SEQUENTIAL</b> (written, or assumed when the ACCESS
    /// MODE clause is absent, §2023:12.4.5.5.3 GR1): ⛔ <b>THE READING IS THE ONE THE BINDER AND ITS SIBLING SCREEN
    /// ALREADY USE.</b> §2023:14.9.30.3 SR8 ("If neither the NEXT phrase nor the PREVIOUS phrase is specified and ACCESS
    /// MODE SEQUENTIAL is specified in the file control entry for file-name-1, the NEXT phrase is implied")
    /// supplies the NEXT phrase, GR19 makes a statement with an implicit NEXT a sequential read, and a sequential
    /// read has no KEY phrase to bind. That is how <c>KeyedIoBinder.BindRead</c> chooses <see cref="ReadKind.Next"/>
    /// and how the INVALID KEY screen on a sequential-organization READ words its refusal
    /// (<see cref="DiagnosticCatalog.IoPhraseForbiddenHere"/>: a READ that binds sequential, by SR8, SR9 or GR19, is a
    /// Format-1 read, at its two READ sites), so
    /// the two diagnostics cannot explain the same shape by contradictory readings of SR8 and GR19. The statement
    /// has no phrase in it that is wrong: the FILE is the wrong mode for it, so the message names the access mode
    /// and the implied NEXT, never a phrase the statement wrote. Random retrieval needs ACCESS MODE RANDOM
    /// (§2023:12.4.5.5.3 GR3) or DYNAMIC (GR4: "accessed sequentially, randomly, or both").</item></list>
    /// An ACCESS MODE RANDOM file is not asked: <see cref="CheckReadRandomAccessPhrases"/> has already named every
    /// sequential-read phrase against SR6 (a warning under <c>--permissive</c> with the bind unchanged, so the
    /// KEY phrase still binds as the random read it is), and a second diagnostic for the same words would only
    /// repeat it. A hard error at every edition, where the INVALID KEY screen is a strict-error/permissive-warning
    /// seam: a dead INVALID KEY arm selects no record, so tolerating it changes nothing the program reads, but the
    /// KEY phrase selects the record, and binding the implied-NEXT read would silently read a different one
    /// (GnuCOBOL does exactly that: "KEY ignored with sequential READ"). Returns true when the statement
    /// conforms.</summary>
    public bool CheckReadKeyFormat(FileModel file, bool advancing, bool atEnd, bool notAtEnd, bool next,
        bool previous)
    {
        if (file.AccessMode == FileAccessMode.Random) return true;
        var ed = edition.Edition;
        string? refusal = WrittenSequentialReadPhrases(advancing, atEnd, notAtEnd, next, previous) is { } phrases
            ? $"the KEY phrase belongs to the random READ (Format 2), whose general format prints none of the phrases "
                + $"ADVANCING, AT END, NEXT, NOT AT END or PREVIOUS ({ed.CiteRule("§1985:IX.4.5.2", "§2023:14.9.30.2", y2002: "§2002:14.8.29.1", y2014: "§2014:14.9.29.1")}), and this statement specifies {phrases}; "
                + $"those phrases make a sequential read ({ed.CiteRule("§1985:IX.4.5.3 SR4", "§2023:14.9.30.4 GR19", y2002: "§2002:14.8.29.3 GR16", y2014: "§2014:14.9.29.3 GR17")}), which has no KEY phrase"
            : file.AccessMode == FileAccessMode.Sequential
                ? "the file's access mode is SEQUENTIAL"
                    + (file.AccessModeWritten ? "" : $" (the ACCESS MODE clause is not specified, so sequential access is assumed, {ed.CiteRule("§1985:IX.2.4.4 GR1", "§2023:12.4.5.5.3 GR1", y2002: "§2002:12.3.4.4.3 GR1", y2014: "§2014:12.4.4.4.3 GR1")})")
                    + $", so the NEXT phrase is implied ({ed.CiteRule("§1985:IX.4.5.4 GR2", "§2023:14.9.30.3 SR8", y2002: "§2002:14.8.29.2 SR7", y2014: "§2014:14.9.29.2 SR6")}) and the READ is a sequential read ({ed.CiteRule("§1985:IX.4.5.3 SR4", "§2023:14.9.30.4 GR19", y2002: "§2002:14.8.29.3 GR16", y2014: "§2014:14.9.29.3 GR17")}), "
                    + $"which has no KEY phrase: the KEY phrase belongs to the random READ (Format 2, {ed.CiteRule("§1985:IX.4.5.3 SR6", "§2023:14.9.30.2", y2002: "§2002:14.8.29.1", y2014: "§2014:14.9.29.1")}); specify "
                    + $"ACCESS MODE IS RANDOM, or DYNAMIC to read both ways ({ed.CiteRule("§1985:IX.2.4.4 GR3, GR4", "§2023:12.4.5.5.3 GR3, GR4", y2002: "§2002:12.3.4.4.3 GR3, GR4", y2014: "§2014:12.4.4.4.3 GR3, GR4")})"
                : null;
        if (refusal is null) return true;
        edition.Error(DiagnosticCatalog.ReadKeyOnNonIndexedFile, $"READ KEY on '{file.DisplayName}': {refusal}");
        return false;
    }

    /// <summary>⛔ THE ONE ENFORCEMENT OF ISO §2023:13.4.5.3 SR3c — "When no record description entries are specified:
    /// … c) an INTO phrase shall be specified on all READ statements associated with the file." The
    /// rule is about the FILE DESCRIPTION ENTRY, which every organization has, so <c>SequentialIoBinder.BindRead</c>
    /// asks it BEFORE its organization reroute and the relative arm (<c>KeyedIoBinder.BindRead</c>) is under it too
    /// (feedback_two_arm_dispatch). The record area such a READ fills is §2023:14.9.30.4 GR6's implied entry, which has no
    /// record-name, so without INTO the program could never see what it read.
    /// <para>SR3 b) — the WRITE/REWRITE half — has no screen of its own because none can be reached: the
    /// record-name-1 alternative names "a logical record in the file section" (§2023:14.9.51.3 SR5, §2023:14.9.35.3 SR1), which
    /// a record-less entry does not have, so the <c>FILE file-name-1</c> alternative (Annex A.4.13) is the only
    /// WRITE and REWRITE such a file can bind.</para>
    /// <para>A hard error at every edition: the source states a READ the standard gives no meaning, so there is no
    /// lenient corpus to protect and nothing for <c>--permissive</c> to keep. Returns true when the statement
    /// conforms; the caller still binds it, the compile having already failed.</para>
    /// <para>⛔ NOT ASKED OVER A REFUSED ENTRY. SR3 speaks of an entry it PERMITS to omit its record descriptions; where the
    /// entry itself was refused for omitting them (COBOL1837 — every such entry at COBOL-85, an indexed one at every edition),
    /// the READ is that error's consequence, and a second report under this rule would be a cascade (kb/Work PB7397). So the
    /// rule is reached at COBOL-2002 and later only, and cites those editions.</para></summary>
    public bool CheckReadIntoOnRecordLessFile(FileModel file, bool intoWritten)
    {
        if (intoWritten || !file.HasNoRecordDescriptionEntries || file.RecordLessEntryRefused) return true;
        edition.Error(DiagnosticCatalog.RecordLessFdReadWithoutInto, $"READ {file.DisplayName}: the file "
            + "description entry specifies no record description entries, so an INTO phrase shall be specified on "
            + "all READ statements associated with the file ("
            + edition.Edition.CiteRuleFrom2002("§2002:13.3.4.2 SR3c", "§2023:13.4.5.3 SR3c", "§2014:13.4.4.2 SR3c")
            + ") — its record area is the implied record of "
            + edition.Edition.CiteFrom2002("§2002:14.8.29.3 GR5", "§2023:14.9.30.4 GR6", "§2014:14.9.29.3 GR6") + ", which has no name"
            + ", and only READ … INTO can deliver the record. Write "
            + $"READ {file.DisplayName} INTO identifier, or describe the record under the FD.");
        return false;
    }

    /// <summary>⛔ THE ONE ENFORCEMENT OF ISO §2023:14.9.30.3 SR10 — "The KEY phrase may be specified only if
    /// ORGANIZATION IS INDEXED is specified in the file control entry for file-name-1." The rule names an
    /// ORGANIZATION, so it cannot live on one organization's binder arm: it was enforced only in
    /// <c>KeyedIoBinder.BindRead</c> (which reaches RELATIVE) while <c>SequentialIoBinder.BindRead</c> — the arm
    /// every SEQUENTIAL and LINE SEQUENTIAL file takes — never called <c>readKey()</c> at all, so the phrase was
    /// parsed and dropped without a word. Returns true when the organization admits the
    /// phrase.</summary>
    public bool CheckReadKeyOrganization(FileModel file)
    {
        if (file.Organization == FileOrganization.Indexed) return true;
        edition.Error(DiagnosticCatalog.ReadKeyOnNonIndexedFile, $"READ KEY on '{file.DisplayName}': the KEY phrase may be "
            + $"specified only when ORGANIZATION IS INDEXED ({edition.Edition.CiteRule("§1985:IX.4.5.2", "§2023:14.9.30.3 SR10", y2002: "§2002:14.8.29.2 SR9", y2014: "§2014:14.9.29.2 SR8")})");
        return false;
    }
}
