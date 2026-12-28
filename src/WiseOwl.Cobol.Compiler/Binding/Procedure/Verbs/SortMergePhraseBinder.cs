// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound.Rules;
using WiseOwl.Cobol.Compiler.Binding.DataDescription;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Runtime.IO;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

using Core = CobolParserCore;


/// <summary>A file a USING or GIVING phrase names, and where: a rule about it stands on its name (<see cref="WrittenPositions"/>).</summary>
internal readonly record struct NamedFile(FileModel File, Core.DataReferenceContext Written);

/// <summary>The phrases and SD facts SORT (§2023:14.9.40, Format 1) and MERGE (§2023:14.9.24) share, bound once for both
/// verbs: the declarative placement leg, the
/// file KEY phrase (through <see cref="SortKeyAdmission"/>, the one key-admissibility predicate), COLLATING SEQUENCE,
/// USING and GIVING, the INPUT/OUTPUT PROCEDURE ranges and their segmentation, the SD record the store carries, and the
/// screens over the files a statement names (same SAME clause, record sizes, an indexed GIVING file's key, a MERGE's
/// reels). <see cref="SortBinder"/> binds the statements and asks these; a rule both verbs print is written here once,
/// each message citing the verb being bound.</summary>
internal sealed class SortMergePhraseBinder(BinderContext ctx, StatementBindContext host)
{
    private readonly Model.RecordOffsets _offsets = new();

    /// <summary>The declarative leg of the SORT/MERGE placement rules: at COBOL-85 a SORT "may appear
    /// anywhere in the Procedure Division except in the declarative portion" (§1985:XI.4.4.3 SR1), a MERGE "may appear anywhere in the
    /// Procedure Division except in the declaratives portion" (§1985:XI.4.1.3 SR1), and a use for debugging section is in it (§1985:XV.3.2.3 SR1). "A SORT statement shall not
    /// appear in … a declarative procedure" (§2023:14.9.40.3 SR3, FORMAT 1) and a MERGE statement "may appear anywhere in
    /// the procedure division except … in a declarative procedure" (§2023:14.9.24.3 SR1). Asked once here for both verbs,
    /// from the bind position's own <see cref="EnclosingContext.InDeclarative"/>; it holds at every edition (Annex
    /// E.2 item 20 changed only the SORT/MERGE-procedure half of MERGE's rule, at 2023). The statement is reported
    /// and the bind continues, so one compile reports every violation it can see. The other two regions are the
    /// exception-checking PERFORM's (<c>ExceptionPerformBinder.CheckCrossStatementBans</c>, parse-tree) and the sort-merge
    /// procedures' (<c>ProcedureRangeRules.GateSortMergeProcedures</c>, over the bound paragraphs).</summary>
    internal void ScreenDeclarativePlacement(bool merge)
    {
        if (!ctx.Enclosing.InDeclarative) return;
        ctx.Edition.Error(merge
            ? DiagnosticArms.SortMergePlacement.MergeStatementNotAppearDeclarativeProcedure
            : DiagnosticArms.SortMergePlacement.SortStatementNotAppearDeclarativeProcedure);
    }

    /// <summary>A refused SORT/MERGE takes its procedure ranges with it, so the statement is told apart from its cascade:
    /// a statement the binder refused after its sort-merge file was resolved is never a <see cref="BoundSort"/>/<see cref="BoundMerge"/>,
    /// so the ranges of its INPUT/OUTPUT PROCEDURE phrases are lost, and the legal RELEASE/RETURN written in them would be reported by
    /// <c>ProcedureRangeRules.GateReleaseReturnRange</c> as outside every procedure. The refusal records the file and the ranges its
    /// phrases name, resolved quietly (the refusal is the statement's one error: a name that does not resolve was reported, or is the
    /// reason for the refusal, by the bind that refused). A phrase whose names do not resolve is recorded as unresolved.</summary>
    internal BoundStatement MarkRefusedSortMerge(BoundStatement bound, FileModel file,
        Core.ProcedureNameContext[]? inputNames, Core.ProcedureNameContext[]? outputNames)
    {
        if (bound is not BoundRejected refused) return bound;
        PcRange? input = SortRangeQuiet(inputNames), output = SortRangeQuiet(outputNames);
        return refused.RefusingSortMerge(new RefusedSortMerge(file, input, output,
            inputNames is { Length: > 0 } && input is null, outputNames is { Length: > 0 } && output is null));
    }

    /// <summary><see cref="SortRange"/> without its reports: the range of an INPUT/OUTPUT PROCEDURE phrase's names, or null when the phrase
    /// is not written or a name does not resolve.</summary>
    private PcRange? SortRangeQuiet(Core.ProcedureNameContext[]? names)
    {
        if (names is not { Length: > 0 } || ctx.Table.ResolveProcedureQuiet(names[0]) is not { } first) return null;
        if (names.Length < 2) return first.Range;
        return ctx.Table.ResolveProcedureQuiet(names[1]) is { } thru ? first.Range.Through(thru.Range) : null;
    }

    /// <summary>An SD with no record description entry is illegal source, not a compiler gap.
    /// §2023:13.4.6.3 SR2 ("One or more record description entries shall be associated with the sort-merge file
    /// description entry.") and <c>FileSectionBinder.BindFileSection</c> has already rejected it, COBOL1837. Were the three sort-family verbs to fall into their
    /// <c>BoundUnsupported</c> arms instead, the only
    /// diagnostic a record-less SD would draw is <c>SORT 'S1' without an SD record — not implemented</c>
    /// (COBOL1756, a warning): the compiler apologising for the source's error and then aborting the run unit
    /// at the statement. The statement binds to a no-op here because the entry's own error already failed the
    /// compile; announcing a deferral on top of it would be a second, wrong diagnosis of the same fault.</summary>
    internal static bool RecordLessSd(FileModel file) => file.Records.Count == 0;

    /// <summary>The SD's canonical record (the first 01; secondary 01s share its area via the synthesized
    /// REDEFINES, ISO §2023:9.1.2), or null when there is none or the sort store cannot hold it. The store carries record
    /// images, and every numeric leaf kind (zoned, radix-2, BCD, IEEE) has a fixed byte representation in the image, so the
    /// record is usable when it is elementary, image-capable, variable-length with a current extent that composes, or
    /// a group with managed slots (see <see cref="SortRecordCarriesSlots"/>). What is left is an SD whose record description was refused where it is
    /// written, and the caller answers with <see cref="RefusedSdRecord"/>.
    /// <para>A VARIABLE-LENGTH record whose current extent composes (<see cref="ImageCapability.extension(DataItem).CurrentExtentRecordImageCapable"/>)
    /// is admitted: the store carries its contiguous image (ISO §2023:8.5.1.11.2, RELEASE sends
    /// <c>CurrentImage()</c>) and RETURN decomposes it back (determination D-FRA, docs/conformance/3).</para></summary>
    internal static DataItem? SortRecordOf(FileModel file) =>
        file.Records.Count > 0 && (file.Records[0].IsElementary || file.Records[0].IsImageCapable
            || file.Records[0].CurrentExtentRecordImageCapable || SortRecordCarriesSlots(file))
            ? file.Records[0] : null;

    /// <summary>An SD RECORD that holds managed slots: the one record description of a sort-merge file,
    /// a strongly-typed group (§2023:13.18.60.3 SR14 confines a message tag or pointer to one) with a
    /// message-tag or pointer leaf (the file section admits no object reference, §2023:13.18.60.3 SR15). Such a group has no character image that reads back
    /// (<see cref="ImageCapability.extension(DataItem).IsImageCapable"/>), so the store carries the record as its one-way transfer image (the
    /// positions the keys are windows over) beside its leaf vector (<see cref="ActivationCrossing.LeafCarried"/>), the
    /// carrier the managed slots of D-SLOT (DOC-A.1-210) ride in everywhere else. A second record description or a SAME RECORD AREA
    /// peer would redefine the strongly-typed record, which §2023:13.18.57.3 SR4 forbids (COBOL5991), so the record is the only one of its area. A file whose records vary in
    /// size releases the image cut to the record's size, and the vector whole: §2023:13.18.43.4 GR13 leaves what lies past that size out of the record, so its content
    /// after a RETURN is no rule's. A USING, GIVING or MERGE file transfers the record as the file carries it, each pointer or
    /// message-tag leaf as its 8-position token: USING decodes it into the SD record
    /// (<c>SortTransferEmitter.EmitInputFile</c>) and GIVING writes the stored image, which is that token.</summary>
    private static bool SortRecordCarriesSlots(FileModel file) =>
        file.Records.Count == 1 && !file.SameRecordAreaPeers.Any()
        && ActivationCrossing.LeafCarried(file.Records[0]) && file.Records[0].TransferImageCapable;

    /// <summary>The answer of SORT, MERGE and RETURN on an SD whose record has no form the sort store holds (<see cref="SortRecordOf"/>): the record description was refused at
    /// its entry (a pointer outside a strong type declaration, §2023:13.18.60.3 SR14; a strongly-typed record that shares its area, §2023:13.18.57.3 SR4), so the statement adds no
    /// report of its own.</summary>
    internal BoundStatement RefusedSdRecord(FileModel file)
    {
        ctx.Edition.NoteCauseReportedAtEntry(file.Records.SelectMany(RecordTree.SelfAndDescendantsOf));
        return BoundRejected.Reported(ctx.Edition);
    }

    /// <summary>The minimum record size of a file whose records vary in size, or null: the keys of a statement ask it one by one, and it is read off
    /// every entry of the records.</summary>
    private int? MinimumOf(FileModel file) =>
        _minimums.TryGetValue(file, out int? minimum) ? minimum : _minimums[file] = file.RecordSizeVaries ? file.SpecifiedMinRecordSize : null;

    private readonly Dictionary<FileModel, int?> _minimums = new(ReferenceEqualityComparer.Instance);

    /// <summary>Bind one ASC/DESC key phrase's data-names into <paramref name="keys"/> (ISO §2023:14.9.40.4 GR1, the
    /// direction word is transitive across the phrase's data-names; each <c>sortKeyPhrase</c>/<c>mergeKeyPhrase</c>
    /// begins with its own ASCENDING|DESCENDING, so per-phrase application IS GR1, and GR2: significance is
    /// statement order, which the appended list preserves). Returns false when the phrase was refused and reported.</summary>
    internal bool SortAddFileKeys(bool descending, Core.DataReferenceListContext? list, FileModel file,
        List<BoundSortMergeKey> keys, SortKeyRules rules)
    {
        var drefs = list?.dataReference() ?? [];
        if (drefs.Length == 0)
            return Reject(DiagnosticArms.StatementOperandRule.SortMergeKeyPhraseWithoutData.With());
        foreach (var dref in drefs)
        {
            // §2023:14.9.40.2 Format 1 / §2023:14.9.24.2 print `KEY { data-name-1 } …`, a qualified-data-name, never an
            // identifier: §2023:8.4.3.3.3's NOTE forbids the reference-modifier and §2023:14.9.40.3 SR6b the subscript. The one
            // data-name-n screen refuses both before the resolver, which would otherwise hand back the base item
            // with the modifier dropped and key the file on the whole field.
            using var atKey = ctx.Edition.At(dref);
            if (!ctx.Data.DataNameOperands.ScreenDataNameShape(dref, "SORT/MERGE key", rules == SortKeyRules.Merge
                    ? DataNameOperands.OperandSubscriptRule(ctx.Edition.Edition,
                        "none of the data items identified by key data-names \"can be described by an entry that either contains an "
                            + "OCCURS clause or is subordinate to an entry that contains an OCCURS clause\" (§1985:XI.4.1.3 SR4e)",
                        "none of the data items identified by key data-names \"may be described by an entry that either contains an OCCURS clause or is subordinate to an entry that contains an OCCURS clause\" (ISO §2002:14.8.23.2 SR4f)",
                        "\"Key data-names shall not be subscripted\" (ISO §2014:14.9.23.2 SR4b)",
                        "\"Key data names shall not be subject to any OCCURS clauses\" (ISO §2023:14.9.24.3 SR4b)")
                    : DataNameOperands.OperandSubscriptRule(ctx.Edition.Edition,
                        "none of the data items identified by key data-names \"can be described by an entry which either contains an "
                            + "OCCURS clause or is subordinate to an entry which contains an OCCURS clause\" (§1985:XI.4.4.3 SR4e)",
                        "none of the data items identified by key data-names \"may be described by an entry that either contains an OCCURS clause or is subordinate to an entry that contains an OCCURS clause\" (ISO §2002:14.8.36.2 SR6f)",
                        "\"Key data items shall not be subscripted\" (ISO §2014:14.9.36.2 SR6b)",
                        "\"Key data names shall not be subject to any OCCURS clauses\" (ISO §2023:14.9.40.3 SR6b)")))
                return false;
            // Which items may be a KEY is the one admissibility predicate's: §2023:14.9.40.3 SR6b
            // c) d) f) / §2023:14.9.24.3 SR4, asked of the named item before any occurrence is resolved, the resolver's own
            // SR5 screen would answer a key under an OCCURS with "a table element needs a subscript", which is true
            // and is not the rule this statement breaks (SR6 b): no subscript would make it legal either).
            if (ctx.Refs.ResolveTableOperand(dref) is { } named && SortKeyAdmission.Violation(named.Item, rules, ctx.Edition.Edition) is { } violation)
                return Reject(violation);
            // Qualification supported (e.g. ST139A's `KEY-1 OF DATA-NAME-1`) via the one reference resolver.
            // A key that did not resolve carries the resolver's diagnostic, never a second "unresolvable" one.
            if (host.Operand.ResolveSending(dref).PlaceOrReported(ctx.Edition) is not { } kp) return false;
            DataItem item = kp.Item;
            DataItem root = item.Root;
            if (!file.HoldsRecord(root))
                return Reject(DiagnosticArms.StatementOperandRule.SortMergeKeyNotDescribedRecord.With(WrittenSource.Of(dref),
                    file.DisplayName, SortKeyAdmission.Clause(rules, ctx.Edition.Edition)));
            if (Model.RecordLayout.OffsetInRecord(root, item, _offsets) is null)
                return Reject(DiagnosticArms.StatementOperandRule.SortMergeKeyKeyDataNames.With(WrittenSource.Of(dref),
                    SortKeyAdmission.Clause(rules, ctx.Edition.Edition)));
            // The window is in bytes. OffsetInRecord above walks the PHYSICAL codec
            // layout (§2023:14.9.40.3 SR6e's "same character positions" over the record image, whose basis is bytes)
            // so the length must be the key's BYTE extent too. ByteWidth IS ImageWidth for every leaf kind but
            // NATIONAL, whose position is two bytes (§2023:13.18.60.4 GR8; D-N1), so this read is byte-identical for
            // every non-national key and keeps a national key's window from covering only its first half:
            // with ImageWidth, the three keys N"A"/N"B"/N"C" would all reduce to the shared high byte U+0000 and
            // compare equal, and a stable sort would return the release order.
            int len = item.IsGroup ? Model.RecordLayout.AreaWidth(item) : item.ByteWidth;
            if (len <= 0) return Reject(DiagnosticArms.StatementOperandRule.SortMergeKeyNoCharacterImage.With(WrittenSource.Of(dref)));
            // The key's window in its record, and how far it can reach: FileKeyMatching.KeyWindowOf
            // is the one answer the indexed key rules read too. A key a dynamic-length item or a dynamic-capacity
            // table precedes has no fixed position in the contiguous image the store holds (§2023:8.5.1.11.2), so it
            // carries its record's layout and is located per record at run time (D-KWV); it is not refused by
            // name here, which would reject legal source whenever trailing fixed material keeps it
            // within the minimum record size.
            if (Model.FileKeyMatching.KeyWindowOf(root, item, len, [], _offsets) is not { } win)
                return Reject(DiagnosticArms.StatementOperandRule.SortMergeKeyKeyDataNames.With(WrittenSource.Of(dref),
                    SortKeyAdmission.Clause(rules, ctx.Edition.Edition)));
            // §2023:14.9.40.3 SR6g / §2023:14.9.24.3 SR4g: with variable-length records every key lies within the first
            // n bytes, n the minimum record size, for ANY record, so a key that follows a variable-length member is
            // measured at its furthest reach (every preceding member at its maximum). The minimum is the file's
            // (§2023:13.18.43.4 GR9 when the RECORD clause states none, FileModel.SpecifiedMinRecordSize; at 85 the smaller of a format 3 clause's integer-4 and the smallest record described, §1985:VII.3.8.4 GR14), and the rule applies to
            // every file whose records vary, including the implied Format 2 of a variable-length record (D-FRA);
            // it fires whether or not a RECORD clause writes integer-2.
            if (MinimumOf(file) is { } min && win.MaxEnd > min)
                ctx.Edition.Error(DiagnosticArms.SortKeyBeyondMinimumRecord.SortMergeKeyRecordDescribesVariable, WrittenSource.Of(dref),
                    win.FollowsVariable
                        ? $"follows a variable-length member of record '{root.DisplayName}' and can reach byte {win.MaxEnd}"
                        : $"occupies character positions {win.Offset + 1}..{win.MaxEnd}", file.DisplayName, min,
                    ctx.Edition.Edition.Cite($"({SortKeyAdmission.Clause(rules, ctx.Edition.Edition)} {SortKeyAdmission.MinimumSize(ctx.Edition.Edition)})",
                        "(ISO §2023:14.9.40.3 SR6 g); §2023:14.9.24.3 SR4 g) for MERGE)",
                        y2002: "(ISO §2002:14.8.36.2 SR6g; §2002:14.8.23.2 SR4g for MERGE)",
                        y2014: "(ISO §2014:14.9.36.2 SR6g; §2014:14.9.23.2 SR4g for MERGE)"));
            // A numeric key carries the leaf itself, so the runtime decodes its window with the leaf's own
            // profile, the one description of its bytes (zoned digits for DISPLAY, radix-2 / BCD for
            // BINARY / PACKED, the IEEE interchange forms for the float family).
            // §2023:14.9.40.4 GR8 + §2023:8.8.4.2.4: numeric keys compare by algebraic value regardless of how their
            // usage is described, so the decode must match the representation exactly, CobolSort's column
            // builder dispatches on the profile's ByteForm (a float key's raw big-endian IEEE bytes would
            // order every negative after every positive, so it takes the algebraic double lane).
            // A strongly-typed group key is compared by its elementary items (SortKeyElements), each one a key with its own window and class.
            Place? written = kp;
            foreach (var (element, occurrences) in SortKeyElements.Of(item))
            {
                int width = ReferenceEquals(element, item) ? len : element.ByteWidth;
                if (Model.FileKeyMatching.KeyWindowOf(root, element, width, occurrences, _offsets) is not { } at)
                    throw new InvalidOperationException($"the elementary item '{element.CobolName}' of the key '{item.CobolName}' has no position in its record");
                // The class is the operand's, and it is asked once. §2023:14.9.40.4 GR5 / §2023:14.9.24.4 GR5
                // select the collating sequence by the KEY's class, so the key descriptor carries the class rather
                // than a single "numeric?" bit, and it reads OperandPic, the one operand-category reader, so a
                // national or bit GROUP key is the national / boolean operand §2023:13.18.29.4 GR2b/GR1b makes it.
                CollatingClass cls = CollatingSelection.Of(element.OperandPic);
                keys.Add(new BoundSortMergeKey(descending, at.Offset, width, element.ImageUnit, cls,
                    cls is CollatingClass.Numeric ? element : null,
                    at.FollowsVariable ? ctx.Refs.Places.ResolveItem(root) : null, written));
                written = null;   // the statement names the key once
            }
        }
        return true;

        bool Reject(DiagnosticMessage err) { ctx.Phrases.RejectStatementOperand(err); return false; }   
    }

    /// <summary>Resolve the COLLATING SEQUENCE phrase into the GR5 sequence pair. ISO §2023:14.9.40.4 GR5 /
    /// §2023:14.9.24.4 GR5 determine the two separately, each in this order of precedence: a) the statement's own
    /// phrase, alphabet-name-1 for keys of class alphabetic and alphanumeric, alphabet-name-2 for keys of class
    /// national, and a NATIVE/STANDARD-1/STANDARD-2 alphabet there forces the native order over any PCS; b) the
    /// program collating sequences. Null in either half = that class's native order, and a phrase naming only one
    /// class leaves the OTHER on its program collating sequence (GR5b, per class). The COLLATING keyword itself may
    /// be omitted in the source, it is an OPTIONAL word (§2023:5.2.3: the printed formats underline only SEQUENCE), so
    /// `SEQUENCE IS alphabet-name` (ST139A's spelling) is standard and nothing flags it. Alphabet-name-2 / the FOR
    /// NATIONAL form are CLASS-VALIDATED here by the one test every COLLATING SEQUENCE operand shares
    /// (<c>SpecialNamesBinder.CollatingAlphabetFault</c>; §2023:14.9.40.3 SR1/SR2, a UTF-8/UTF-16 alphabet references no
    /// collating sequence, §2023:12.3.7 Table 6), and the
    /// resolved national half is carried into the bound node: a national key reaches the comparator (national
    /// leaves are admitted to FD/SD records) and GR5 is what tells it which sequence to use.
    /// <para>The clause comes from the verb being bound: SORT and MERGE print the same phrase and
    /// state its rules under their own clauses (SORT §2023:14.9.40.2 / §2023:14.9.40.3 SR1 and SR2, MERGE §2023:14.9.24.2 /
    /// §2023:14.9.24.3 SR5 and SR6) so <see cref="SortCollatingClauses"/> is the one table a message reads them from,
    /// and a SORT diagnostic never sends its reader to MERGE's rule, or the reverse.</para></summary>
    internal (SortCollation Collation, BoundStatement? Error) SortBindCollating(Core.SortCollatingPhraseContext? c,
        bool merge)
    {
        var clauses = SortCollatingClauses(merge);
        // GR5b: the program collating sequences, per class (null ⇒ that class's native order).
        var pcs = new SortCollation(ctx.Data.State.Configuration.Collating, ctx.Data.State.Configuration.NationalCollating);
        if (c is null) return (pcs, null);

        var (alnumWord, natWord) = ChoiceIndicators.AlphabetPair(ctx.Edition, c.collatingForPhrase(),
            f => f.NATIONAL() is not null, f => f.cobolWord(), c.cobolWord(),
            "SORT/MERGE COLLATING SEQUENCE", clauses.Format, ConstructRegistry.Row(Constructs.SortCollatingNational2002));
        // The written names are the phrase's §2023:8.3.2.2 uses; the screens below read the definitions.
        foreach (var word in new[] { alnumWord, natWord }.OfType<Antlr4.Runtime.ParserRuleContext>()) ctx.Data.SpecialNames.UseAlphabetName(word);

        // Alphabet-name-2 (national keys, GR5a): resolve + class-validate, and carry the sequence. A name
        // that fails either check leaves the national half on the program collating sequence: the diagnostic is
        // the verdict, and inventing a sequence for a rejected alphabet-name would only add a second wrong answer.
        // Both slots ask the one class test the PROGRAM COLLATING SEQUENCE and the file COLLATING SEQUENCE clauses
        // ask (SpecialNamesBinder.CollatingAlphabetFault): SORT states the rules as SR1/SR2, MERGE as SR5/SR6,
        // and each message cites the bound verb's own rule (SortCollatingClauses).
        AlphabetDef? nat = pcs.National;
        if (natWord is not null)
        {
            using var atNational = ctx.Edition.At(natWord);
            var natAlphabet = ctx.Data.SpecialNames.WrittenAlphabet(natWord);
            if (SpecialNamesBinder.CollatingAlphabetFault(ctx.Edition.Edition, natAlphabet, national: true) is { } natFault)
                ctx.Edition.Error(SpecialNamesBinder.CollatingAlphabetViolation("SORT/MERGE COLLATING SEQUENCE",
                    natAlphabet.Name, national: true, natFault, clauses.National));
            else if (natAlphabet.National is { } def)
                nat = def.NonIdentity;   // GR5a: an identity national alphabet (NATIVE/UCS-4) ⇒ native
        }

        // Alphabet-name-1 (alphabetic/alphanumeric keys, GR5a); a FOR NATIONAL-only phrase leaves the
        // alphanumeric keys on the program collating sequence (GR5b per class).
        if (alnumWord is null) return (pcs with { National = nat }, null);
        using var atAlphabet = ctx.Edition.At(alnumWord);
        var alnumAlphabet = ctx.Data.SpecialNames.WrittenAlphabet(alnumWord);
        if (alnumAlphabet.Alphanumeric is not { } alnumDef)
        {
            if (SpecialNamesBinder.CollatingAlphabetFault(ctx.Edition.Edition, alnumAlphabet, national: false) is { } fault)
                ctx.Edition.Error(SpecialNamesBinder.CollatingAlphabetViolation("SORT/MERGE COLLATING SEQUENCE",
                    alnumAlphabet.Name, national: false, fault, clauses.Alphanumeric));
            // A FOR NATIONAL alphabet in the slot leaves the statement bindable (the alphanumeric keys fall to the
            // native order); any other word is no alphabet at all and the statement is rejected. A name whose ALPHABET clause was refused
            // is reported there, and the statement adds nothing.
            if (alnumAlphabet.National is not null) return (new SortCollation(null, nat), null);
            return (SortCollation.Native, alnumAlphabet.DeclarationRefused ? BoundRejected.OnRefusedClause(ctx.Edition) : BoundRejected.Reported(ctx.Edition));
        }
        // GR5a: the statement's own sequences (an identity alphabet ⇒ native, no carrier emitted).
        return (new SortCollation(alnumDef.NonIdentity, nat), null);
    }

    /// <summary>The clauses the bound verb states its COLLATING SEQUENCE phrase under: the general format that prints
    /// the FOR ALPHANUMERIC / FOR NATIONAL pair, and the syntax rules that alphabet-name-1 "shall reference an alphabet
    /// that defines an alphanumeric collating sequence" and alphabet-name-2 "a national collating sequence", SORT
    /// §2023:14.9.40.3 SR1 / SR2, MERGE §2023:14.9.24.3 SR5 / SR6. ANSI X3.23-1985 states the alphanumeric rule once, for SORT
    /// and MERGE alike, in the ALPHABET clause (§1985:VI.4.5.4 GR4: when alphabet-name-1 is referenced "in the COLLATING
    /// SEQUENCE phrase of a SORT or MERGE statement", the clause "specifies a collating sequence"); its FOR NATIONAL half has
    /// no 1985 counterpart.</summary>
    private (ChoiceIndicators.PairClause Format, string Alphanumeric, string National) SortCollatingClauses(bool merge) => merge
        ? (new("14.9.24.2", "14.9.23.1", "14.8.23.1"), ctx.Edition.Edition.Cite("§1985:VI.4.5.4 GR4", "ISO §2023:14.9.24.3 SR5",
                y2002: "ISO §2002:14.8.23.2 SR5", y2014: "ISO §2014:14.9.23.2 SR5"),
            ctx.Edition.Edition.CiteFrom2002("ISO §2002:14.8.23.2 SR6", "ISO §2023:14.9.24.3 SR6", "ISO §2014:14.9.23.2 SR6"))
        : (new("14.9.40.2", "14.9.36.1", "14.8.36.1"), ctx.Edition.Edition.Cite("§1985:VI.4.5.4 GR4", "ISO §2023:14.9.40.3 SR1",
                y2002: "ISO §2002:14.8.36.2 SR2", y2014: "ISO §2014:14.9.36.2 SR2"),
            ctx.Edition.Edition.CiteFrom2002("ISO §2002:14.8.36.2 SR3", "ISO §2023:14.9.40.3 SR2", "ISO §2014:14.9.36.2 SR3"));

    /// <summary>The report-file sub-rule of USING and GIVING, in the words every edition from 2002 prints, closed by the edition's
    /// own <paramref name="designator"/> and naming the <paramref name="files"/> it covers.</summary>
    private static string ReportFileRule(string designator, string files) =>
        $"{designator} — \"{files} shall be described in a file description entry that is not for a report file and is not a "
        + "sort-merge file description entry\"";

    /// <summary>Map a USING/GIVING file list to <see cref="FileModel"/>s. Each shall be an FD file, never an SD
    /// (ISO §2023:14.9.40.3 SR8), of ANY organization: the implicit OPEN/READ/WRITE/CLOSE of GR12/GR15 run through the
    /// runtime file facade, which dispatches to the sequential, relative and indexed connectors alike
    /// (<c>SortTransferEmitter</c>). A relative or indexed file is admitted when its access mode is not
    /// RANDOM (§2023:12.4.5.5.2 SR1 for USING and GIVING; §2023:14.9.40.3 SR12 / §2023:14.9.24.3 SR13 for USING).</summary>
    /// <remarks>The name resolves through the one statement file-name resolution, <c>ResolveFile</c>, which also
    /// refuses a REPORT file with the statement's own restatement of §2023:13.4.5.3 SR9: SORT §2023:14.9.40.3 SR8 / MERGE
    /// §2023:14.9.24.3 SR9, "described in a file description entry that is not for a report file" (this
    /// method does not look the name up privately and ask only the sort-merge half). A failure there is reported
    /// and answers false; so does every other refusal here, each reported once.</remarks>
    internal bool SortMapIoFiles(Core.DataReferenceListContext? list, List<NamedFile> files, bool merge, bool giving)
    {
        string verb = merge ? "MERGE USING/GIVING" : "SORT USING/GIVING";
        string reportRule2023 = merge
            ? ReportFileRule("ISO §2023:14.9.24.3 SR9", "File-name-2, file-name-3, and file-name-4")
            : ReportFileRule("ISO §2023:14.9.40.3 SR8", "File-name-2 and file-name-3");
        string reportRule2002 = merge
            ? ReportFileRule("ISO §2002:14.8.23.2 SR9", "File-name-2, file-name-3, and file-name-4")
            : ReportFileRule("ISO §2002:14.8.36.2 SR8", "File-name-2 and file-name-3");
        string reportRule2014 = merge
            ? ReportFileRule("ISO §2014:14.9.23.2 SR9", "File-name-2, file-name-3, and file-name-4")
            : ReportFileRule("ISO §2014:14.9.36.2 SR8", "File-name-2 and file-name-3");
        string reportRule = ctx.Edition.Edition.Cite("", reportRule2023, y2002: reportRule2002, y2014: reportRule2014);
        foreach (var dref in list?.dataReference() ?? [])
        {
            using var atFile = ctx.Edition.At(dref);
            if (!ctx.FileOperands.ResolveFile(dref, verb, out var f, statementRule: reportRule))
                return false;
            if (f.IsSortMerge)
                return ctx.Phrases.RejectStatementOperand((merge
                    ? DiagnosticArms.StatementOperandRule.FileNotSortMergeFile
                    : DiagnosticArms.StatementOperandRule.FileNotSortMergeFile2).With(verb,
                    f.DisplayName));
            // The ACCESS-MODE rule, BY NAME. §2023:12.4.5.5.2 SR1 ("The RANDOM clause shall not be
            // specified for file-names specified in the USING or GIVING phrase of a SORT or MERGE statement") holds for
            // both phrases; §2023:14.9.40.3 SR12 / §2023:14.9.24.3 SR13 restate it for USING ("If file-name-2 references a
            // relative or an indexed file, its access mode shall be sequential or dynamic").
            if (f.AccessMode == FileAccessMode.Random)
            {
                string statementRule = giving ? ""
                    : merge ? ctx.Edition.Edition.Cite("", "; §2023:14.9.24.3 SR13", y2002: "; §2002:14.8.23.2 SR13", y2014: "; §2014:14.9.23.2 SR13")
                    : ctx.Edition.Edition.Cite("", "; §2023:14.9.40.3 SR12", y2002: "; §2002:14.8.36.2 SR12", y2014: "; §2014:14.9.36.2 SR12");
                string moduleRule = f.Organization is FileOrganization.Indexed ? "IX.2.4.3 SR1" : "VIII.2.4.3 SR4";
                // COBOL-85 words it of the ACCESS MODE clause in the relative and indexed modules (§1985:VIII.2.4.3 SR4, IX.2.4.3 SR1).
                return ctx.Phrases.RejectStatementOperand(DiagnosticArms.StatementOperandRule.RandomClauseNotSpecifiedFileNames.With(verb,
                    f.DisplayName, moduleRule, statementRule));
            }
            files.Add(new(f, dref));
        }
        return true;
    }

    /// <summary>The INDEXED-GIVING KEY rule, one screen for both verbs. §2023:14.9.40.3 SR9: "If file-name-3
    /// references an indexed file, the first specification of data-name-1 shall be associated with an ASCENDING phrase
    /// and the data item referenced by that data-name-1 shall begin at the same byte location within its record and
    /// occupy the same number of bytes as the prime record key for that file"; §2023:14.9.24.3 SR10 is the MERGE twin ("shall
    /// occupy the same byte positions in its record as the data item associated with the prime record key"). The records
    /// reach an indexed file in the sort's order, so only an ascending first key on the prime key's bytes writes them
    /// in the prime key's order. Returns false when a violation was reported.</summary>
    internal bool ScreenIndexedGivingKey(IReadOnlyList<BoundSortMergeKey> keys, IReadOnlyList<NamedFile> givingFiles, bool merge)
    {
        if (keys.Count == 0) return true;
        var first = keys[0];
        foreach (var (g, written) in givingFiles)
        {
            using var atFile = ctx.Edition.At(written);
            if (g.Organization != FileOrganization.Indexed || g.PrimeKey is not { } prime) continue;
            // One decision over the first key's direction and the prime key's window, the window computed once; the
            // conforming arm is an explicit continue, so no arm leaves the reason unset.
            string why;
            switch (first.Descending, PrimeKeyBytes(prime))
            {
                case (true, _):
                    why = "the first specification of data-name-1 is associated with a DESCENDING phrase";
                    break;
                case (false, (false, _)):
                    continue;   // a key with no window: its clause's own rules have reported it
                case (false, (true, null)):
                    why = $"the prime record key '{prime.Face}' is the concatenation of data-name-2 operands that are not "
                        + $"one run of bytes in its record ({ctx.Edition.Edition.CiteRuleFrom2002("§2002:12.3.4.12.3 GR2", "§2023:12.4.5.12.4 GR2", y2014: "§2014:12.4.4.11.3 GR2")}), so no data item occupies its byte positions";
                    break;
                case (false, (true, { } pw)) when pw.Offset != first.Offset || pw.Bytes != first.Length:
                    why = $"the first key occupies bytes {first.Offset + 1}..{first.Offset + first.Length} of its record but the "
                        + $"prime record key '{prime.Face}' occupies bytes {pw.Offset + 1}..{pw.Offset + pw.Bytes}";
                    break;
                default:
                    continue;   // an ASCENDING first key on exactly the prime key's bytes: the conforming case
            }
            return ctx.Phrases.RejectStatementOperand((merge
                ? DiagnosticArms.StatementOperandRule.GivingFileIndexedFileFirstKey
                : DiagnosticArms.StatementOperandRule.GivingFileIndexedFileFirstKeyAscending).With(merge ? "MERGE" : "SORT",
                g.DisplayName, why));
        }
        return true;

        // The prime record key's byte location and size in its record: data-name-1's window, or a SOURCE-form key's
        // segments when each begins where the previous one ends. Locatable is false when a segment has
        // no window at all; Run is null when the windows are not one run.
        (bool Locatable, (int Offset, int Bytes)? Run) PrimeKeyBytes(RecordKey prime)
        {
            (int Offset, int End)? run = null;
            bool contiguous = true;
            for (int i = 0; i < prime.Segments.Count; i++)
            {
                var s = prime.Segments[i];
                if (Model.FileKeyMatching.KeyWindowOf(s.Root, s, s.ByteWidth, prime.OccurrenceOf(i), _offsets) is not { } w) return (false, null);
                contiguous &= run is not { } r || w.Offset == r.End;
                run = (run?.Offset ?? w.Offset, w.Offset + w.Bytes);
            }
            return (true, contiguous && run is { } whole ? (whole.Offset, whole.End - whole.Offset) : null);
        }
    }

    /// <summary>The record-size rules between a sort-merge FILE and the files of its USING and GIVING phrases, one screen
    /// for both verbs and both directions. USING (§2023:14.9.40.3 SR5; MERGE's twin §2023:14.9.24.3 SR3): "If the
    /// file description entry for file-name-1 describes variable-length records, the file description entry for
    /// file-name-2 shall describe neither records smaller than the smallest record nor larger than the largest record
    /// described for file-name-1. If the file description entry for file-name-1 describes fixed-length records, the file
    /// description entry for file-name-2 shall not describe a record that is larger than the record described for
    /// file-name-1." GIVING (§2023:14.9.40.3 SR11; MERGE's twin §2023:14.9.24.3 SR12) is the same rule with the two roles
    /// exchanged: the GIVING file's description is the bound, and the sort-merge file's records are the ones measured.
    /// Both reduce to one comparison of two <see cref="FileModel.RecordSizeRange"/>s: the bounding file's variable-length
    /// form bounds both ends, its fixed-length form only the upper one. A file with no record description has no size to
    /// compare (its own entry is refused where it is described). Returns false when a violation was reported.</summary>
    internal bool ScreenTransferRecordSizes(FileModel sd, IReadOnlyList<NamedFile> usingFiles, IReadOnlyList<NamedFile> givingFiles,
        bool merge)
    {
        string verb = merge ? "MERGE" : "SORT";
        foreach (var ((other, written), giving) in usingFiles.Select(f => (f, false)).Concat(givingFiles.Select(f => (f, true))))
        {
            using var atFile = ctx.Edition.At(written);
            // A file with a FORMAT clause and no record description entry formats the entry of a READ INTO or WRITE FROM operand (§2002:13.16.22.3 GR2c). The
            // transfer's implicit READ has no INTO phrase and its implicit WRITE no FROM phrase (§2023:14.9.40.4 GR12b, GR15b: "as if a READ statement with the NEXT
            // phrase, the IGNORING LOCK phrase, and the AT END phrase" and "as if a WRITE statement without any optional phrases"; MERGE's §2023:14.9.24.4 GR7b, GR12b),
            // so GR2c selects no entry and the standard defines no items to format: the statement is refused by name, never given an entry the standard does not name.
            if (other.FormatsByStatementOperand)
            {
                ctx.Edition.Error(merge
                    ? DiagnosticArms.RecordFormatTransferWithoutEntry.DescribeRecordsFile
                    : DiagnosticArms.RecordFormatTransferWithoutEntry.DescribeRecordsFile2, verb, giving ? "GIVING" : "USING",
                    other.DisplayName, RecordFormatCitations.FormatGeneral(ctx.Edition.DialectLevel, "GR2c"));
                return false;
            }
            if (sd.Records.Count == 0 || other.Records.Count == 0 || sd.RecordClauseRefused || other.RecordClauseRefused) continue;
            // The file whose description bounds the other: the sort-merge file for USING, the GIVING file for GIVING.
            var (bound, measured) = giving ? (other, sd) : (sd, other);
            var (lo, hi) = bound.RecordSizeRange;
            var (min, max) = measured.RecordSizeRange;
            bool tooSmall = bound.RecordSizeVaries && min < lo, tooLarge = max > hi;
            if (!tooSmall && !tooLarge) continue;
            string rule = (merge, giving) switch
            {
                (false, false) => ctx.Edition.Edition.Cite("§1985:XI.4.4.3 SR3", "ISO §2023:14.9.40.3 SR5",
                    y2002: "ISO §2002:14.8.36.2 SR5", y2014: "ISO §2014:14.9.36.2 SR5"),
                (false, true) => ctx.Edition.Edition.Cite("§1985:XI.4.4.3 SR10", "ISO §2023:14.9.40.3 SR11",
                    y2002: "ISO §2002:14.8.36.2 SR11", y2014: "ISO §2014:14.9.36.2 SR11"),
                (true, false) => ctx.Edition.Edition.Cite("§1985:XI.4.1.3 SR3", "ISO §2023:14.9.24.3 SR3",
                    y2002: "ISO §2002:14.8.23.2 SR3", y2014: "ISO §2014:14.9.23.2 SR3"),
                (true, true) => ctx.Edition.Edition.Cite("§1985:XI.4.1.3 SR11", "ISO §2023:14.9.24.3 SR12",
                    y2002: "ISO §2002:14.8.23.2 SR12", y2014: "ISO §2014:14.9.23.2 SR12"),
            };
            string Describe(FileModel f) =>
                f.RecordSizeVaries ? $"variable-length records of {f.RecordSizeRange.Min} to {f.RecordSizeRange.Max} bytes"
                : $"fixed-length records of {f.RecordSizeRange.Max} bytes";
            ctx.Phrases.RejectStatementOperand(DiagnosticArms.StatementOperandRule.DescribesDescribesFileDescriptionEntryDescribed.With(verb,
                giving ? "GIVING" : "USING", other.DisplayName, bound.DisplayName, Describe(bound), measured.DisplayName,
                Describe(measured),
                bound.RecordSizeVaries ? "describe neither records smaller than the smallest record nor larger than the largest record"
                    : "not describe a record that is larger than the record", rule));
            return false;
        }
        return true;
    }

    /// <summary>Where the statement names <paramref name="file"/> in its USING or GIVING phrase: the second of two files that may not stand together is the
    /// one a rule about the pair stands on (<see cref="WrittenPositions"/>).</summary>
    private static Core.DataReferenceContext WrittenOf(FileModel file, IReadOnlyList<NamedFile> usingFiles, IReadOnlyList<NamedFile> givingFiles) =>
        usingFiles.Concat(givingFiles).First(f => ReferenceEquals(f.File, file)).Written;

    /// <summary>The SAME-clause rules of the SORT and MERGE statements, one screen, over the I-O-CONTROL
    /// membership <see cref="FileModel.SameClauses"/> records for every SAME format. §2023:14.9.40.3 SR10: "No pair of
    /// file-names in the same SORT statement may be specified in the same SAME SORT AREA or SAME SORT-MERGE AREA
    /// clause. File-names associated with the GIVING phrase shall not be specified in the same SAME AREA clause."
    /// §2023:14.9.24.3 SR11: "No pair of file-names in a MERGE statement may be specified in the same SAME AREA, SAME SORT
    /// AREA, or SAME SORT-MERGE AREA clause. The only file-names in a MERGE statement that may be specified in the same
    /// SAME RECORD AREA clause are those associated with the GIVING phrase.", a pair of the statement's files (file-name-1
    /// included) in one barred clause, whatever else the clause names. Returns false when a violation was reported.
    /// <para>The EDITION is an axis for the SORT's GIVING sentence: §1985:XI.4.4.3 SR9 says "File-names associated
    /// with the GIVING phrase may not be specified in the same SAME clause", and the only SAME clause of the 1985 format that is not a
    /// sort or sort-merge area clause is SAME [RECORD] AREA (§1985:VII.2.13.2), so two GIVING files in one SAME RECORD AREA clause are
    /// refused below 2002; §2023:14.9.40.3 SR10 narrows the sentence to the SAME AREA clause. MERGE's sentence is the same words at every
    /// edition (§1985:XI.4.1.3 SR8), so its GIVING files may share a record area.</para></summary>
    internal bool ScreenSameClauses(FileModel sd, IReadOnlyList<NamedFile> usingFiles, IReadOnlyList<NamedFile> givingFiles,
        bool merge)
    {
        var statement = new List<FileModel> { sd };
        statement.AddRange(usingFiles.Concat(givingFiles).Select(f => f.File).Where(f => !ReferenceEquals(f, sd)).Distinct().ToList());
        var giving = givingFiles.Select(f => f.File).ToHashSet();
        string verb = merge ? "MERGE" : "SORT";
        string rule = merge ? ctx.Edition.Edition.Cite("§1985:XI.4.1.3 SR8", "ISO §2023:14.9.24.3 SR11", y2002: "ISO §2002:14.8.23.2 SR11", y2014: "ISO §2014:14.9.23.2 SR11") : ctx.Edition.Edition.Cite("§1985:XI.4.4.3 SR9", "ISO §2023:14.9.40.3 SR10", y2002: "ISO §2002:14.8.36.2 SR10", y2014: "ISO §2014:14.9.36.2 SR10");
        foreach (var clause in statement.SelectMany(f => f.SameClauses).Distinct())
        {
            var named = statement.Where(clause.Members.Contains).ToList();
            if (named.Count < 2) continue;
            string? why = clause.Kind switch
            {
                SameClauseKind.SortMergeArea =>
                    $"no pair of file-names in the {verb} statement may be specified in the same {clause.Written} clause",
                SameClauseKind.Area when merge =>
                    "no pair of file-names in the MERGE statement may be specified in the same SAME AREA clause",
                SameClauseKind.Area when named.Count(giving.Contains) > 1 =>
                    "file-names associated with the GIVING phrase shall not be specified in the same SAME AREA clause",
                SameClauseKind.RecordArea when !merge && !ctx.Edition.Edition.SortGivingFilesMayShareRecordArea && named.Count(giving.Contains) > 1 =>
                    "file-names associated with the GIVING phrase may not be specified in the same SAME clause",
                SameClauseKind.RecordArea when merge && named.Any(f => !giving.Contains(f)) =>
                    "the only file-names in a MERGE statement that may be specified in the same SAME RECORD AREA clause "
                    + "are those associated with the GIVING phrase",
                _ => null,
            };
            if (why is null) continue;
            // the one arm whose rule is the 1985 text's alone: the 2023 sentence does not bar a record area
            string cited = clause.Kind == SameClauseKind.RecordArea && !merge ? "§1985:XI.4.4.3 SR9" : rule;
            using var atSecond = ctx.Edition.At(WrittenOf(named[1], usingFiles, givingFiles));
            ctx.Phrases.RejectStatementOperand(DiagnosticArms.StatementOperandRule.FilesNamedOneSameClause.With(verb,
                string.Join(", ", named.Select(f => $"'{f.DisplayName}'")), why, cited));
            return false;
        }
        return true;
    }

    /// <summary>§1985:XI.4.1.3 SR6: "No two files specified in any one MERGE statement may reside on the same multiple
    /// file reel." The files that reside on one reel are those one MULTIPLE FILE TAPE clause names (§1985:VII.2.11.3 GR1),
    /// recorded as <see cref="FileModel.MultipleFileReels"/>. MERGE's alone: SORT's USING files may share
    /// a reel (§1985:XI.4.4.3 SR7). Returns false when a violation was reported.</summary>
    internal bool ScreenMultipleFileReels(FileModel sd, IReadOnlyList<NamedFile> usingFiles, IReadOnlyList<NamedFile> givingFiles)
    {
        var statement = usingFiles.Concat(givingFiles).Select(f => f.File).Prepend(sd).Distinct().ToList();
        foreach (var reel in statement.SelectMany(f => f.MultipleFileReels).Distinct())
        {
            var named = statement.Where(reel.Members.Contains).ToList();
            if (named.Count < 2) continue;
            using var atSecond = ctx.Edition.At(WrittenOf(named[1], usingFiles, givingFiles));
            ctx.Edition.Error(DiagnosticArms.MergeFilesOnOneReel.NoTwoFilesSpecifiedAnyOne,
                string.Join(", ", named.Select(f => $"'{f.DisplayName}'")));
            return false;
        }
        return true;
    }

    /// <summary>Check an INPUT or OUTPUT PROCEDURE against the COBOL-85 Segmentation module's restriction on it (§1985:XVI.3.3.3
    /// MERGE, XVI.3.3.4 SORT), each procedure on its own ("any input procedures or output procedures ... must
    /// appear"), positioned at its phrase.</summary>
    internal void CheckSegmentation(Antlr4.Runtime.ParserRuleContext phrase, PcRange range, string verb, string rule)
    {
        using (ctx.Edition.At(phrase))
            Segmentation.CheckProcedures(ctx, range, verb, rule);
    }

    /// <summary>An INPUT/OUTPUT PROCEDURE name pair → the inclusive pc range (ISO §2023:14.9.40.4 GR10/GR13, the range
    /// composes like PERFORM: a single SECTION name is its whole paragraph range, THRU extends through the second
    /// procedure's end). Resolved by the one procedure resolver, so section/qualified semantics match PERFORM.</summary>
    internal PcRange? SortRange(Core.ProcedureNameContext[] names, string phrase, string formatClause)
    {
        if (names.Length == 0)
        {
            ctx.Phrases.RejectStatementOperand(DiagnosticArms.StatementOperandRule.GeneralFormatPrintsProcedureName1.With(phrase,
                EditionInfo.Designated(formatClause)));
            return null;
        }
        // Each name reports itself, through the one procedure-name resolution: a caller reporting
        // procedureName(0) whichever of the two names failed would accuse the good name when the THRU name is bad.
        if (ctx.Table.ResolveProcedureOperand(names[0], phrase) is not { } first) return null;
        if (names.Length < 2) return first.Range;
        if (ctx.Table.ResolveProcedureOperand(names[1], phrase + " THRU") is not { } thru) return null;
        return first.Range.Through(thru.Range);   // GR4-style composition, EMPTY-aware
    }

    /// <summary>The varying-record model of an SD/FD for the sort verbs (§2023:13.18.43.4 GR13/GR15), with the DEPENDING
    /// item (when declared) resolved to its place; null when the file's records are fixed-length. Min/max default
    /// per GR9/GR10 (the smallest/largest record described) via the FileModel accessors.</summary>
    internal SortVaryingInfo? SortVaryingOf(FileModel file)
    {
        if (!file.RecordSizeVaries) return null;   // an explicit variable-length RECORD clause, or D-FRA's implied Format 2
        Place? dep = file.VaryingDependingItem is { } d
            ? ctx.Refs.Places.ResolveOccurrence(d, file.VaryingDependingOccurrence) : null;
        return new SortVaryingInfo(dep, file.VaryMin, file.VaryMax);
    }

}
