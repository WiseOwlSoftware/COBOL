// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding;

using Core = CobolParserCore;

/// <summary>
/// The file control entry's COLLATING SEQUENCE clauses (ISO §2023:12.4.5.7), file-level and key-level: captured as written while
/// <see cref="FileControlBinder"/> walks the SELECT entry (<see cref="CaptureFileCollating"/>), and resolved to each key's alphabet once
/// the keys are items (<see cref="ResolveFileCollating"/>). The data binder constructs one per unit
/// (<see cref="DataBinder.FileCollating"/>).
/// </summary>
internal sealed class FileCollatingResolver(DataBinder host, EditionContext edition)
{
    private readonly DataBinder _host = host;

    private EditionContext Edition { get; } = edition;

    /// <summary>Capture one file-control COLLATING SEQUENCE clause as written (ISO §2023:12.4.5.7) — resolved to per-key
    /// weight tables post-build in <see cref="ResolveFileCollating"/> (the keys are not yet bound here). Format 2 is
    /// OF-led; Format 1 is the FOR-split or the IS alphabet-name-1 [alphabet-name-2] form.</summary>
    internal void CaptureFileCollating(FileModel file, Core.FileCollatingSequenceClauseContext ctx)
    {
        using var _ = Edition.At(ctx);
        if (ctx.OF() is not null)   // Format 2 (key-level): OF {key}… IS alphabet-name-3
        {
            // Each key through the ONE data-name-n capture: qualified names are legal (§2023:8.4.2.2.1),
            // and SR6's "shall not be subscripted" is refused by name there.
            var keys = ctx.dataReference()
                .Select(d => _host.DataNameOperands.ClauseDataNameSubscripted(d, "COLLATING SEQUENCE OF", SubscriptedClauseOperand.KeyCollatingSequence, _host.DataNameOperands.OperandSubscriptRule("", "", "\"Data-name-1 and record-key-name-1 shall not be subscripted\" (ISO §2014:12.4.4.6.2 SR6)", "\"Data-name-1 and record-key-name-1 shall not be subscripted\" (ISO §2023:12.4.5.7.3 SR6)")))
                .Select(k => new CollatingKeyOperand { Operand = k.Name, Subscripts = k.Subscripts })
                .ToList();
            var clause = new KeyLevelCollatingClause(keys, _host.SpecialNames.WrittenAlphabet(ctx.cobolWord(0)), Edition.Cursor);
            file.KeyLevelCollating.Add(clause);
            _host.SpecialNames.UseAlphabetName(ctx.cobolWord(0));   // the clause's §2023:8.3.2.2 use
            return;
        }
        if (file.FileLevelCollatingCount++ == 0) file.FileLevelCollatingAt = Edition.Cursor;   // §2023:12.4.5.7.3 SR3 — at most one file-level clause
        var (alnumWord, natWord) = ChoiceIndicators.AlphabetPair(Edition, ctx.collatingForPhrase(),
            f => f.NATIONAL() is not null, f => f.cobolWord(), ctx.cobolWord(),
            $"file '{file.DisplayName}' COLLATING SEQUENCE", new("12.4.5.7.2 Format 1", "12.4.4.6.1 Format 1", "12.3.4.6.1 Format 1"), ConstructRegistry.Row(Constructs.FileCollatingClause2002));
        // Each written name is read where it stands (SpecialNamesBinder.WrittenAlphabet); SR1/SR2 screen them post-build.
        file.FileLevelCollating = (alnumWord is null ? null : _host.SpecialNames.WrittenAlphabet(alnumWord),
            natWord is null ? null : _host.SpecialNames.WrittenAlphabet(natWord));
        // The written names are this clause's §2023:8.3.2.2 uses.
        foreach (var word in new[] { alnumWord, natWord }.OfType<Antlr4.Runtime.ParserRuleContext>()) _host.SpecialNames.UseAlphabetName(word);
    }

    /// <summary>Resolve each INDEXED key's collating-weight table from the file's §2023:12.4.5.7 COLLATING SEQUENCE
    /// clauses (post-build — the keys are bound by now). Per §2023:12.4.5.7.4 the sequence for a key is, in order: (GR6)
    /// a Format-2 clause naming it; else (GR2/GR3) the Format-1 default for the key's CLASS; else (GR4/GR5) the
    /// native sequence of that class (null weights = ordinal) — see <see cref="ResolveKeyCollating"/>. The clause's
    /// syntax rules are screened HERE, as written and before any key is resolved: SR3 (one file-level clause),
    /// SR1/SR2 (the Format-1 alphabets' classes), SR4/SR5 (Format-2 names are declared keys), SR7 (alphabet-name-3
    /// against each named key's class) and SR8 (a key in at most one clause).
    /// <para>⛔ SR1/SR2 ARE RULES ABOUT THE CLAUSE, NOT ABOUT THE KEYS IT REACHES. They are NOT
    /// checked lazily, inside the per-key resolution: an alphabet-name-1 that every key's Format-2 clause
    /// shadowed would never be looked at (`COLLATING SEQUENCE IS NOSUCH` would compile clean) and alphabet-name-2 would never be
    /// read at all.</para></summary>
    internal void ResolveFileCollating(FileModel file)
    {
        using var fileLevelAt = Edition.At(file.ClauseOrEntryAt(file.FileLevelCollatingAt));   // the file-level clause
        if (file.FileLevelCollatingCount > 1)
            Edition.Error(DiagnosticCatalog.FileCollatingKey, $"file '{file.DisplayName}': at most one file-level "
                + "COLLATING SEQUENCE clause may be specified in one file control entry (ISO §2023:12.4.5.7.3 SR3)");
        if (file.FileLevelCollating is null && file.KeyLevelCollating.Count == 0) return;   // no clause → native

        // ⛔ THIS IS §2023:12.4.5.2 SR8's FIRST SENTENCE over the collating-sequence-clause operand, not §2023:12.4.5.7.1.
        // The clause appears ONLY in §2023:12.4.5.1's Format 1 (indexed), so writing it specifies Format 1, and SR8 —
        // "Format 1 shall be specified only for an indexed file" — is the sentence that forbids it elsewhere.
        // §2023:12.4.5.7.1 is the clause's GENERAL paragraph ("…for an indexed file"), which is descriptive prose and
        // states no obligation, so it is not cited as a rule. The rule's other operands — the RECORD KEY, ALTERNATE RECORD KEY and RELATIVE KEY clauses —
        // are rows of FileControlKeyRules; this one stays here because the test is also the GUARD that stops the
        // rest of this method (there are no keys on a non-indexed file to resolve alphabets for), and splitting
        // a guard from its report would leave the resolution running on an entry it has already refused.
        if (file.Organization != FileOrganization.Indexed)
        {
            Edition.Error(DiagnosticCatalog.FileCollatingKey, $"file '{file.DisplayName}': a file-control COLLATING "
                + "SEQUENCE clause is a Format-1 clause and shall be specified only for an indexed file — this "
                + $"file is {file.OrganizationFace(Edition.Edition)} (ISO " + Edition.Edition.CiteFrom2002("§2002:12.3.4.2 SR9", "§2023:12.4.5.2 SR8", y2014: "§2014:12.4.4.2 SR8") + $")");
            return;
        }

        // SR4/SR5: every Format-2 operand shall name a declared RECORD KEY or ALTERNATE RECORD KEY of this file — SR4
        // a data-name-1 key, SR5 a SOURCE-form key by its record-key-name. A data-name operand is a qualified
        // data-name, so it is RESOLVED — §2023:8.4.2.2 over the file's key items — and compared by ITEM:
        // two files' keys may share a name, and only qualification tells them apart.
        var fileKeys = new List<RecordKey>();
        if (file.PrimeKey is { } pk) fileKeys.Add(pk);
        fileKeys.AddRange(file.AlternateKeys.Select(a => a.Key));
        // SR8: "Neither data-name-1 nor record-key-name-1 shall be specified in more than one COLLATING SEQUENCE
        // clause." The boundary is the CLAUSE, and the screen is per OPERAND *within* it: §2023:12.4.5.7.2's Format-2
        // figure is `OF { data-name-1 | record-key-name-1 } … IS alphabet-name-3`, and by §2023:5.2.7 the ellipsis
        // applies to the brace group, so ONE clause may list the same key twice — and one clause is never "more
        // than one". Hence the shared ConstructOperandRegister (the clause is the construct), never a HashSet
        // hoisted out of the clause loop: that screened per operand across ALL clauses at once and rejected
        // `COLLATING SEQUENCE OF IX-KEY IX-KEY IS ALPHA-X` with a diagnostic the program itself falsified
        // (the same shape holds on §2023:14.9.49.3's USE rules, through the same register).
        // GR6 is unaffected by the repeat: ResolveKeyCollating takes the FIRST clause naming the key, and a key
        // listed twice in one clause is named by that one clause, so it resolves to that clause's alphabet-name-3.
        var namedIn = new ConstructOperandRegister<RecordKey>(ReferenceEqualityComparer.Instance);
        foreach (var clause in file.KeyLevelCollating)
        {
            var (keys, alphabet3, at) = clause;
            using var _ = Edition.At(at);
            foreach (var k in keys)
            {
                string written = k.Operand.Written;
                if (_host.State.Clauses.RefusedClauseOperands.Contains(k.Operand.Name)) continue;   // SR6 / shape — refused at capture
                k.Key = CollatingKeyNamed(file, k, fileKeys, written);
                if (k.Key is null) continue;
                if (namedIn.Register(k.Key) is ConstructOperand.Duplicate)   // an EARLIER clause named it
                    Edition.Error(DiagnosticCatalog.FileCollatingKey, $"file '{file.DisplayName}': key '{written}' is "
                        + "named in more than one COLLATING SEQUENCE clause (ISO §2023:12.4.5.7.3 SR8)");
            }
            namedIn.EndConstruct();   // the clause is complete — a repeat from here on is across clauses
            // SR7 — alphabet-name-3 against the class of EACH key the clause names: "When the class of data-name-1
            // or record-key-name-1 is national, alphabet-name-3 shall reference an alphabet that defines a national
            // collating sequence; otherwise, alphabet-name-3 shall reference an alphabet that defines an
            // alphanumeric collating sequence." An undeclared alphabet breaks both halves and is said once.
            if (!alphabet3.IsAlphabetName)
            {
                Edition.Error(DiagnosticCatalog.FileCollatingAlphabet, $"file '{file.DisplayName}': COLLATING SEQUENCE "
                    + $"OF {string.Join(' ', keys.Select(k => k.Operand.Written))} IS '{alphabet3.Name}' — alphabet-name-3 names no alphabet declared in SPECIAL-NAMES "
                    + "(ISO " + Edition.Edition.CiteFrom2002("§2002:12.3.4.6.2 SR6", "§2023:12.4.5.7.3 SR7", y2014: "§2014:12.4.4.6.2 SR7") + ")");
                continue;
            }
            foreach (var k in keys.Where(k => k.Key is not null).DistinctBy(k => k.Key!, ReferenceEqualityComparer.Instance))
                if (k.Key is { } key && ItemCategory.IsAlphanumericOrNational(key.CategorySource, Edition.Edition)
                    && SpecialNamesBinder.CollatingAlphabetFault(Edition.Edition, alphabet3, IsNationalKey(key)) is { } fault)
                    Edition.Error(DiagnosticCatalog.FileCollatingAlphabet, $"file '{file.DisplayName}': COLLATING "
                        + $"SEQUENCE OF '{k.Operand.Written}' IS '{alphabet3.Name}' — "
                        + $"'{k.Operand.Written}' is of class "
                        + $"{(IsNationalKey(key) ? "national" : "alphanumeric")}, so alphabet-name-3 shall reference an "
                        + $"alphabet that defines {(IsNationalKey(key) ? "a national" : "an alphanumeric")} collating "
                        + $"sequence; {fault} (ISO " + Edition.Edition.CiteFrom2002("§2002:12.3.4.6.2 SR6", "§2023:12.4.5.7.3 SR7", y2014: "§2014:12.4.4.6.2 SR7") + $")");
        }

        // SR1/SR2 — the Format-1 alphabet names, screened as WRITTEN, whatever keys they end up reaching.
        if (file.FileLevelCollating is var (alnum, nat))
        {
            using var _ = Edition.At(file.FileLevelCollatingAt);
            if (alnum is not null && SpecialNamesBinder.CollatingAlphabetFault(Edition.Edition, alnum, national: false) is { } f1)
                Edition.Error(DiagnosticCatalog.FileCollatingAlphabet, $"file '{file.DisplayName}': COLLATING SEQUENCE "
                    + $"'{alnum.Name}' — alphabet-name-1 shall reference an alphabet that defines an alphanumeric collating "
                    + $"sequence; {f1} (ISO " + Edition.Edition.CiteFrom2002("§2002:12.3.4.6.2 SR1", "§2023:12.4.5.7.3 SR1", y2014: "§2014:12.4.4.6.2 SR1") + $")");
            if (nat is not null && SpecialNamesBinder.CollatingAlphabetFault(Edition.Edition, nat, national: true) is { } f2)
                Edition.Error(DiagnosticCatalog.FileCollatingAlphabet, $"file '{file.DisplayName}': COLLATING SEQUENCE "
                    + $"'{nat.Name}' — alphabet-name-2 shall reference an alphabet that defines a national collating "
                    + $"sequence; {f2} (ISO " + Edition.Edition.CiteFrom2002("§2002:12.3.4.6.2 SR2", "§2023:12.4.5.7.3 SR2", y2014: "§2014:12.4.4.6.2 SR2") + $")");
        }

        file.PrimeKeyCollation = ResolveKeyCollating(file, file.PrimeKey);
        foreach (var alt in file.AlternateKeys)
            file.AlternateKeyCollations.Add(ResolveKeyCollating(file, alt.Key));
    }

    /// <summary>A record key's CLASS for §2023:12.4.5.7 — national when the key is category national (a PIC N item or a
    /// GROUP-USAGE NATIONAL group), alphanumeric otherwise. Only keys §2023:12.4.5.12.3 SR2 / §2023:12.4.5.6.3 SR2 admit
    /// (alphanumeric or national) reach a caller.</summary>
    private bool IsNationalKey(RecordKey key) => !ItemCategory.IsAlphanumeric(key.CategorySource, Edition.Edition);

    /// <summary>The RECORD KEY or ALTERNATE RECORD KEY one key-level COLLATING SEQUENCE operand names — ISO
    /// §2023:12.4.5.7.3 SR4: "shall be a name specified as the data-name in an ALTERNATE RECORD KEY clause or in a
    /// RECORD KEY clause in the file control entry", SR5: "Record-key-name-1 shall be a name specified as a
    /// record-key-name in an ALTERNATE RECORD KEY clause or in a RECORD KEY clause in the file control entry" — or
    /// null, REPORTED, when it names none (kb/Work PB1099).
    /// <para>⛔ BOTH READINGS IN ONE COUNTED SET (kb/Work PB1099). The operand position admits
    /// data-name-1 or record-key-name-1, and §2023:8.3.2.2 lets one word be both, so the record-key-names this entry
    /// declares (<see cref="FileNames.RecordKeyNamesOf"/>, which reads §2023:8.4.2.2.2 Format 6's file-name
    /// qualifier) and the qualified data-names resolved by §2023:8.4.2.2 and narrowed to this file's data-name-1 key
    /// items are ONE candidate set: qualification is what separates two files' same-named keys (the case that used
    /// to be a parse error), and a reference that still leaves two readings is ambiguous (§2023:8.4.2.2.3 SR1) — never
    /// "the record-key-name first". A key clause whose own operand failed to resolve has already been reported, so
    /// an operand naming it is not reported a second time as "not a key"
    /// (<see cref="FileNames.DeclaresUnresolvedKeyNamed"/>: one fault, one verdict).</para></summary>
    private RecordKey? CollatingKeyNamed(FileModel file, CollatingKeyOperand k, IReadOnlyList<RecordKey> keys,
                                         string written)
    {
        var readings = _host.Symbols.Files.RecordKeyNamesOf(file, k.Operand)
            .Plus(_host.Symbols.IdentifyDataName(k.Operand, Model.Scope.Program)
                .Where(i => keys.Any(key => key.Names(i, k.Subscripts)))
                .Select(KeyNameReading (i) => new KeyNameReading.DataName(i)));
        if (readings.Count > 0)
            return _host.Uniqueness.UniqueOrReportAmbiguous(readings, $"file '{file.DisplayName}': COLLATING SEQUENCE OF", written, out _) switch
            {
                KeyNameReading.RecordKeyName rk => file.KeyAt(rk.KeyIndex),
                KeyNameReading.DataName dn => keys.Single(key => key.Names(dn.Item, k.Subscripts)),
                _ => null,
            };
        if (!_host.Symbols.Files.DeclaresUnresolvedKeyNamed(file, k.Operand))
            Edition.Error(DiagnosticCatalog.FileCollatingKey, $"file '{file.DisplayName}': COLLATING SEQUENCE OF "
                + $"'{written}' — '{written}' is not a RECORD KEY or ALTERNATE RECORD KEY of this file "
                + $"({Edition.Edition.CiteRuleFrom2002("§2002:12.3.4.6.2 SR4/SR5", "§2023:12.4.5.7.3 SR4/SR5", y2014: "§2014:12.4.4.6.2 SR4/SR5")})");
        return null;
    }

    /// <summary>Resolve one key's collating sequence BY THE KEY'S CLASS (§2023:12.4.5.7.4): a Format-2 alphabet naming
    /// the key wins (GR6); else the Format-1 alphabet of the key's class — alphabet-name-1 for a key of class
    /// alphanumeric (GR2), alphabet-name-2 for a key of class national (GR3); else that class's native sequence
    /// (GR4/GR5 — null, ordinal). An alphabet whose class the screen above refused resolves to native (the compile
    /// has already failed).
    /// <para>⛔ THE ALPHABET IS PICKED BY KEY CLASS: a key that took <c>keyLevel ?? FileLevelCollating.Alnum</c> regardless would let an
    /// alphanumeric alphabet re-order — and re-judge the uniqueness of — a NATIONAL key (a spurious '22' on a
    /// legal WRITE), and <c>FOR NATIONAL IS alphabet-name-2</c> would be stored and never read, silently.</para>
    /// <para>Either class's alphabet resolves to its <see cref="AlphabetDef"/> — a literal-phrase table or, per
    /// owner decision Q3 (determination L8), a LOCALE sequence — which the connector compares the key's character
    /// positions under. An alphabet that is the native sequence of its class (NATIVE, UCS-4 —
    /// <see cref="AlphabetDef.IsIdentity"/>) resolves to native.</para></summary>
    private AlphabetDef? ResolveKeyCollating(FileModel file, RecordKey? key)
    {
        if (key is null || !ItemCategory.IsAlphanumericOrNational(key.CategorySource, Edition.Edition)) return null;   // SR2 has refused it
        bool national = IsNationalKey(key);
        CollatingAlphabet? alphabet = null;
        // GR6 — the FIRST key-level clause naming this key ITEM (operands resolved in ResolveFileCollating, never compared by spelling: a qualified operand would not name its key).
        foreach (var clause in file.KeyLevelCollating)
            if (clause.Keys.Any(k => ReferenceEquals(k.Key, key))) { alphabet = clause.Alphabet; break; }
        if (alphabet is null && file.FileLevelCollating is { } fileLevel)
            alphabet = national ? fileLevel.Nat : fileLevel.Alnum;   // GR3 / GR2
        return (national ? alphabet?.National : alphabet?.Alphanumeric)?.NonIdentity;   // no alphabet: GR5 / GR4
    }
}
