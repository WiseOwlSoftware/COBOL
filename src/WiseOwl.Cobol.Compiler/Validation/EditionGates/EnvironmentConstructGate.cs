// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Cst;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Compiler.Validation.EditionGates;

/// <summary>The edition gate of <c>CobolEnvironment.g4</c>: the configuration section (SOURCE-COMPUTER, OBJECT-COMPUTER,
/// SPECIAL-NAMES, REPOSITORY).</summary>
internal sealed class EnvironmentConstructGate(ConformanceWalk walk, CobolWordsMap cobolWords) : ConstructGate(walk)
{
    /// <inheritdoc/>
    public override void Register(ConstructGateMap map)
    {
        map.On<CobolParserCore.MemorySizeClauseContext>(CheckMemorySizeClause);
        map.On<CobolParserCore.SegmentLimitClauseContext>(CheckSegmentLimitClause);
        map.On<CobolParserCore.DebuggingModeClauseContext>(CheckDebuggingModeClause);
        map.On<CobolParserCore.AlphabetClauseContext>(CheckAlphabetClause);
        map.On<CobolParserCore.DynamicLengthStructureClauseContext>(CheckDynamicLengthStructureClause);
        map.On<CobolParserCore.OrderTableClauseContext>(CheckOrderTableClause);
        map.On<CobolParserCore.CharacterClassificationClauseContext>(CheckCharacterClassificationClause);
        map.On<CobolParserCore.LocaleClauseContext>(CheckLocaleClause);
        map.On<CobolParserCore.CrtStatusClauseContext>(_ => CheckScreenSpecialNameClause("CRT STATUS"));
        map.On<CobolParserCore.CursorClauseContext>(_ => CheckScreenSpecialNameClause("CURSOR"));
        map.On<CobolParserCore.ProgramCollatingSequenceClauseContext>(CheckProgramCollatingSequenceClause);
        map.On<CobolParserCore.RepositoryParagraphContext>(CheckRepositoryParagraph);
        map.On<CobolParserCore.ObjectComputerParagraphContext>(CheckObjectComputerParagraph);
        map.On<CobolParserCore.SourceComputerParagraphContext>(CheckSourceComputerParagraph);
        map.On<CobolParserCore.ClassDefinitionClauseContext>(CheckClassDefinitionClause);
        map.On<CobolParserCore.SymbolicCharactersClauseContext>(CheckSymbolicCharactersClause);
        map.On<CobolParserCore.RepositoryEntryContext>(CheckRepositoryEntry);
        map.On<CobolParserCore.CurrencySignClauseContext>(CheckCurrencySignClause);
    }

    /// <summary>The three X3.23-1985 SOURCE-/OBJECT-COMPUTER clauses ISO 2002 deleted: MEMORY SIZE, SEGMENT-LIMIT and
    /// WITH DEBUGGING MODE, each its own registry row. They are modelled clauses:
    /// the gate reads the parsed node, never a token-text scan over the paragraph, which would also admit any other words at every
    /// edition in silence.</summary>
    private void CheckMemorySizeClause(CobolParserCore.MemorySizeClauseContext ctx)
    {
        Check(Constructs.MemorySizeRemoved2002, "the OBJECT-COMPUTER MEMORY SIZE clause");
    }

    /// <summary>The SPECIAL-NAMES clauses of the screen facility, CRT STATUS and CURSOR (ISO §2023:12.3.7): a COBOL-2002 introduction, gated on
    /// recognition like the SCREEN SECTION.</summary>
    private void CheckScreenSpecialNameClause(string clause) => Check(Constructs.ScreenSpecialNames2002, $"the SPECIAL-NAMES {clause} clause");

    private void CheckSegmentLimitClause(CobolParserCore.SegmentLimitClauseContext ctx)
    {
        Check(Constructs.SegmentLimitRemoved2002, "the OBJECT-COMPUTER SEGMENT-LIMIT clause");
        SegmentNumberScreen.Check(Edition, Sink, ctx.integerLiteral(), 1, 49, Constructs.SegmentLimitRemoved2002, "the SEGMENT-LIMIT clause",
            "§1985:XVI.2.3.3 SR1: \"Segment-number must be an integer ranging in value from 1 through 49.\"");
    }

    private void CheckDebuggingModeClause(CobolParserCore.DebuggingModeClauseContext ctx)
    {
        Check(Constructs.DebuggingModeRemoved2014, "the SOURCE-COMPUTER WITH DEBUGGING MODE clause");
    }

    /// <summary>ALPHABET … FOR ALPHANUMERIC/NATIONAL (ISO §2023:12.3.7): a COBOL-2002 introduction; the base ALPHABET
    /// clause is version-invariant. One of the three SPECIAL-NAMES FOR-phrase sites (all one constructId +
    /// where-string), gated once per clause on the FOR phrase's presence at its ISO position between the name
    /// and IS (a trailing FOR phrase is refused at every edition by ClosedFormatPass).
    /// The UCS-4/UTF-8/UTF-16 coded-set phrases (§2023:12.3.7.2, the FOR NATIONAL branch) are §2023:8.9
    /// context-sensitive words, read by codedCharacterSetWord there and as a plain entry in the other branch (which the binder
    /// refuses from 2002), and gated in both as their own 2002 introduction (alphabet-national-2002).</summary>
    private void CheckAlphabetClause(CobolParserCore.AlphabetClauseContext ctx)
    {
        if (ctx.specialNamesForPhrase() is not null)
            Check(Constructs.SpecialNamesForNational2002, "the FOR ALPHANUMERIC/NATIONAL phrase");
        if (ctx.alphabetDefinition() is { } def
            && (def.codedCharacterSetWord() ?? (def.alphabetEntry() is [{ ChildCount: 1 } entry] ? entry.GetChild(0) : null)) is { } w
            && cobolWords.Resolve(w.GetText()) is "UCS-4" or "UTF-8" or "UTF-16")
            Check(Constructs.AlphabetNational2002, $"the ALPHABET {WrittenSource.Of(w).ToUpperInvariant()} phrase");
        // `IS LOCALE [locale-name-2]` (§2023:12.3.7.2, either branch): the locale facility's collating sequence, a 2002
        // introduction (Annex A.4.9 item 10). The grammar recognizes the phrase at every edition as
        // its own rule (alphabetLocalePhrase, LOCALE is its formatWord keyword), which the binder reads too.
        if (ctx.alphabetDefinition()?.alphabetLocalePhrase() is not null)
            Check(Constructs.AlphabetLocale2002, "the ALPHABET LOCALE phrase");
    }

    private void CheckDynamicLengthStructureClause(CobolParserCore.DynamicLengthStructureClauseContext ctx)
    {
        // The SPECIAL-NAMES DYNAMIC LENGTH STRUCTURE clause (ISO §2023:12.3.7.2): a COBOL-2014
        // introduction with the DYNAMIC LENGTH clause it serves. Gated on recognition: DYNAMIC is reserved at
        // every edition, so the clause parses at all four and the sub-2014 answer is this explanatory
        // introduction diagnostic, not a parse error.
        Check(Constructs.DynamicLengthStructure2014, "the DYNAMIC LENGTH STRUCTURE clause");
    }

    /// <summary>The SPECIAL-NAMES ORDER TABLE clause (ISO §2023:12.3.7.2, the cultural ordering table
    /// STANDARD-COMPARE names, §2023:12.3.7.4 GR17): a 2002 introduction, gated on recognition.
    /// <para>The grammar recognizes the clause at every edition (unlike the LOCALE clause's edition-gated
    /// predicate, TABLE is reserved at all four, so ORDER + TABLE has no competing '85 reading), which is
    /// precisely what makes this gate reachable below 2002: the answer there is this explanatory
    /// introduction diagnostic rather than a parse error at the word TABLE.</para></summary>
    private void CheckOrderTableClause(CobolParserCore.OrderTableClauseContext ctx)
    {
        Check(Constructs.OrderTable2002, "the ORDER TABLE clause");
    }

    /// <summary>The OBJECT-COMPUTER CHARACTER CLASSIFICATION clause (ISO §2023:12.3.6.2, Annex A.4.9 item 7):
    /// a 2002 introduction, gated on recognition (the clause parses at every edition, CLASSIFICATION is a
    /// context-sensitive word matched by text).</summary>
    private void CheckCharacterClassificationClause(CobolParserCore.CharacterClassificationClauseContext ctx)
    {
        Check(Constructs.CharacterClassification2002, "the OBJECT-COMPUTER CHARACTER CLASSIFICATION clause");
    }

    /// <summary>The SPECIAL-NAMES LOCALE clause (ISO §2023:12.3.7.2, the locale facility's declaration, Annex A.4.9 item
    /// 10): a 2002 introduction, gated on recognition. The grammar recognizes the clause by shape at
    /// every edition (the '85 switch shapes are excluded by its predicate), so below 2002 the answer is this
    /// explanatory introduction diagnostic rather than a parse error at the clause's own literal.</summary>
    private void CheckLocaleClause(CobolParserCore.LocaleClauseContext ctx)
    {
        Check(Constructs.SpecialNamesLocale2002, "the SPECIAL-NAMES LOCALE clause");
    }

    /// <summary>PROGRAM COLLATING SEQUENCE's national surface (ISO §2023:12.3.6.2): alphabet-name-2 of the
    /// two-name IS form and the FOR ALPHANUMERIC/FOR NATIONAL forms are 2002 introductions (the 85 format is
    /// the single-name IS form); one gate per clause on recognition.</summary>
    private void CheckProgramCollatingSequenceClause(CobolParserCore.ProgramCollatingSequenceClauseContext ctx)
    {
        if (ctx.collatingForPhrase().Length > 0 || ctx.cobolWord().Length > 1)
            Check(Constructs.ProgramCollatingNational2002,
                "the PROGRAM COLLATING SEQUENCE alphabet-name-2 / FOR ALPHANUMERIC/NATIONAL forms");
    }

    /// <summary>The REPOSITORY paragraph is 2002's (§2023:12.3.8); every entry kind is gated by <see cref="CheckRepositoryEntry"/>, so
    /// the header alone is asked only when it writes no entry, the one shape no entry gate sees.</summary>
    private void CheckRepositoryParagraph(CobolParserCore.RepositoryParagraphContext ctx)
    {
        if (ctx.repositoryEntry().Length == 0)
            Check(Constructs.RepositoryParagraph2002, "the REPOSITORY paragraph");
    }

    /// <summary>OBJECT-COMPUTER clauses without computer-name-1 (ISO §2023:12.3.6.2, the name is optional and the
    /// clauses may follow the period directly): a 2002 relaxation, X3.23-1985 hung MEMORY SIZE / PROGRAM COLLATING
    /// SEQUENCE / SEGMENT-LIMIT off a required computer-name. The empty paragraph is legal at every
    /// edition; only a clause without a name is gated. CHARACTER CLASSIFICATION itself binds
    /// (the A.4.9 locale module is implemented).
    /// <para>The error production is no clause. A residue run the format does not print
    /// (<c>OBJECT-COMPUTER. "LIT".</c>) parses as an <c>objectComputerClause</c> whose one child is
    /// <c>unrecognizedClause</c>, which ClosedFormatPass refuses by name; counting it here would add a false
    /// "clause without computer-name-1" at 85 for a paragraph that writes no clause at all.</para></summary>
    private void CheckObjectComputerParagraph(CobolParserCore.ObjectComputerParagraphContext ctx)
    {
        if (ctx.computerName() is null && ctx.objectComputerClause().Any(c => c.unrecognizedClause() is null))
            Check(Constructs.ComputerNameOptional2002, "an OBJECT-COMPUTER clause without computer-name-1");
        CheckComputerName(ctx.computerName(), "OBJECT-COMPUTER");
        CheckLonePeriod(ctx, "OBJECT-COMPUTER");
    }

    /// <summary>SOURCE-COMPUTER followed by a second period and no entry; see <see cref="CheckLonePeriod"/>.
    /// <para>The WITH DEBUGGING MODE clause without computer-name-1 is the OBJECT-COMPUTER clauses' 2002 relaxation:
    /// §1985:VI.4.3.2 prints <c>[ computer-name [ WITH DEBUGGING MODE ] . ]</c>, the clause inside the name's bracket,
    /// and §2002:12.2.4.1 two independent brackets. The clause's own obsolete/removed gate is
    /// <see cref="CheckDebuggingModeClause"/>.</para></summary>
    private void CheckSourceComputerParagraph(CobolParserCore.SourceComputerParagraphContext ctx)
    {
        if (ctx.computerName() is null && ctx.debuggingModeClause() is not null)
            Check(Constructs.ComputerNameOptional2002, "the SOURCE-COMPUTER WITH DEBUGGING MODE clause without computer-name-1");
        CheckComputerName(ctx.computerName(), "SOURCE-COMPUTER");
        CheckLonePeriod(ctx, "SOURCE-COMPUTER");
    }

    /// <summary>§1985:IV.4.2.2.1.2: at COBOL-85 a computer-name is no implementor-name (COBOL7624). "Computer-name is
    /// a system-name." (§1985:VI.4.3.3 SR1, §1985:VI.4.4.3 SR1), and the three types of system-name, computer-name, implementor-name and
    /// language-name, "form disjoint sets; a given system-name may belong to one and only one of them". This implementation's
    /// computer-names are every well-formed system-name (DOC-A.1-198) but its implementor-names, which are every name it specifies
    /// at any position, read from the one registry of them (<see cref="ImplementorNameRegistry"/>): the SPECIAL-NAMES
    /// device-, feature- and switch-names, the ALPHABET code-names (X3.23-1985's implementor-name-2 of the ALPHABET clause), the
    /// ASSIGN device classes and the RECORD DELIMITER names. It specifies no language-name (§1985:VI.6.12.3 SR1: the ENTER
    /// statement is not provided), so no word is refused as one. The rule is 1985's alone: §2002:8.3.1.1.2 and
    /// §2023:8.3.2.3.1 keep the disjointness for device-name, feature-name and switch-name, and computer-name is not among them.</summary>
    private void CheckComputerName(CobolParserCore.ComputerNameContext? name, string paragraph)
    {
        if (!Edition.ComputerNameIsInADisjointSet || name is null) return;
        string word = name.GetText();
        if (ImplementorNameRegistry.Lookup(word) is not { } row) return;
        using var _ = Sink.At(name);
        Sink.Report(new EditionDiagnostic(DiagnosticCatalog.ComputerNameIsImplementorName.Code, DiagnosticSeverity.Error,
            DiagnosticCatalog.ComputerNameIsImplementorName.Id,
            $"the {paragraph} computer-name {CobolNames.UpperFold(word)} is one of this implementation's implementor-names ({row.Description})"
            + " — §1985:IV.4.2.2.1.2: \"Within a given implementation these three types of system-names form disjoint "
            + "sets; a given system-name may belong to one and only one of them.\"", CobolNames.UpperFold(word),
            DiagnosticCatalog.ComputerNameIsImplementorName.IsoSection));
    }

    /// <summary>The second separator period of a SOURCE-COMPUTER or OBJECT-COMPUTER paragraph that writes no entry: the 1985
    /// formats (§1985:VI.4.3.2, §1985:VI.4.4.2) print it inside the bracket that holds an unbracketed computer-name, and the 2002
    /// formats print it outside, with a syntax rule letting it go when nothing is written. The 1985 SPECIAL-NAMES and I-O-CONTROL
    /// formats (§1985:VI.4.5.2, §1985:VII.2.10.2) bracket every clause inside the bracket that holds the period, so the period
    /// alone is a spelling of them (§1985:IV.2.1.4) and is not gated. Read through
    /// the one reader, <see cref="ParagraphPeriods.LonePeriods"/>.</summary>
    private void CheckLonePeriod(Antlr4.Runtime.ParserRuleContext paragraph, string name)
    {
        if (ParagraphPeriods.LonePeriods(paragraph) is not [var period, ..]) return;
        using var _ = Sink.At(period.Symbol);
        Check(Constructs.ConfigurationParagraphLonePeriod2002, $"{name} followed by a second separator period and no entry");
    }

    /// <summary>CLASS … FOR ALPHANUMERIC/NATIONAL (ISO §2023:12.3.7): the second SPECIAL-NAMES FOR-phrase site.
    /// <para>The gate tests the subrule, never the word. It does not read <c>ctx.FOR()</c>,
    /// because FOR is an optional word in this format (folio 290 rules ALPHANUMERIC and NATIONAL and nothing
    /// else): a word-keyed gate would not fire when the program omits it, and
    /// `CLASS X IS "0" NATIONAL` would compile silently at COBOL-85. All three sites share
    /// <c>specialNamesForPhrase</c> and all three ask the same question of it.</para></summary>
    private void CheckClassDefinitionClause(CobolParserCore.ClassDefinitionClauseContext ctx)
    {
        if (ctx.specialNamesForPhrase() is not null)
            Check(Constructs.SpecialNamesForNational2002, "the FOR ALPHANUMERIC/NATIONAL phrase");
        // §1985:VI.4.5.2 prints no IN phrase for CLASS, and §1985:VI.4.5.4 GR10 takes a numeric literal as "The ordinal
        // number of a character within the native character set"; the 2002 phrase changes the class's members, so it
        // is refused below 2002 rather than read.
        if (ctx.IN() is { } inWord)
        {
            using var _ = Sink.At(inWord.Symbol);
            Check(Constructs.ClassClauseInAlphabet2002, "the IN alphabet-name phrase of the CLASS clause");
        }
    }

    /// <summary>SYMBOLIC CHARACTERS … FOR ALPHANUMERIC/NATIONAL (ISO §2023:12.3.7): the third SPECIAL-NAMES FOR-phrase
    /// site, keyed on the shared subrule for the reason spelled out on <see cref="CheckClassDefinitionClause"/>.
    /// The SYMBOLIC CHARACTERS clause itself is not edition-gated.</summary>
    private void CheckSymbolicCharactersClause(CobolParserCore.SymbolicCharactersClauseContext ctx)
    {
        if (ctx.specialNamesForPhrase() is not null)
            Check(Constructs.SpecialNamesForNational2002, "the FOR ALPHANUMERIC/NATIONAL phrase");
    }

    /// <summary>A REPOSITORY CLASS / INTERFACE / PROPERTY / PROGRAM specifier (ISO §2023:12.3.8): each a COBOL-2002
    /// introduction. Parse-arm (recognition): the entry is one <c>repositoryEntry</c> node, mirroring the binder's
    /// PROPERTY→PROGRAM→INTERFACE→CLASS <c>else if</c> order and its name-embedding where-strings. The
    /// FUNCTION-intrinsic alternatives are version-invariant (ungated). A CLASS reads the paragraph for each of its halves;
    /// the parse node is one, and so is the report. The
    /// property and program-prototype names still register for reference resolution in <c>DataBinder</c>.</summary>
    private void CheckRepositoryEntry(CobolParserCore.RepositoryEntryContext ctx)
    {
        if (ctx.PROPERTY() is not null && ctx.propertyName() is { } pn)
            Check(Constructs.RepositoryProperty2002, $"REPOSITORY PROPERTY '{WrittenSource.Of(pn)}'");
        // §2023:12.3.8.2's program-specifier: the one surface that declares a program-prototype-name.
        // The whole program-prototype facility is 2002 (the '85 CALL general format has Format 1 only), so the
        // declaration gate and the Format-2 CALL / prototype CANCEL gates all key on the same edition.
        else if (ctx.PROGRAM() is not null && ctx.programPrototypeName() is { } ppn)
            Check(Constructs.RepositoryProgram2002, $"REPOSITORY PROGRAM '{WrittenSource.Of(ppn)}'");
        else if (ctx.INTERFACE() is not null && ctx.interfaceName() is { } ifn)
            Check(Constructs.RepositoryInterface2002, $"REPOSITORY INTERFACE '{WrittenSource.Of(ifn)}'");
        else if (ctx.CLASS() is not null && ctx.className() is { } cn)
            Check(Constructs.RepositoryClass2002, $"REPOSITORY CLASS '{WrittenSource.Of(cn)}'");
        // §2023:12.3.8.2's intrinsic-function-specifier (`FUNCTION ALL INTRINSIC`, `FUNCTION name … INTRINSIC`) and
        // user-defined-function-specifier (`FUNCTION name [AS literal-5]`): the three FUNCTION alternatives are one
        // specifier family and one 2002 introduction. It is the declaration §2023:8.4.3.2.3 SR2 requires
        // before a function-identifier may omit the word FUNCTION, so an '85 program cannot write the omitted form.
        else if (ctx.FUNCTION() is not null)
            Check(Constructs.RepositoryFunction2002, ctx.ALL() is not null
                ? "REPOSITORY FUNCTION ALL INTRINSIC"
                : $"REPOSITORY FUNCTION {string.Join(' ', ctx.functionName().Select(WrittenSource.Of))}");
    }

    /// <summary>CURRENCY SIGN … WITH PICTURE SYMBOL (ISO §2023:12.3.7): the 1985 clause had only the
    /// single-character literal form; the PICTURE SYMBOL form is 2002+.</summary>
    private void CheckCurrencySignClause(CobolParserCore.CurrencySignClauseContext ctx)
    {
        if (ctx.PIC() is not null)
            Check(Constructs.CurrencyPictureSymbol2002, "CURRENCY SIGN … WITH PICTURE SYMBOL");
    }
}
