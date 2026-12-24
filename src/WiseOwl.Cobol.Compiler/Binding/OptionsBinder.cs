// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Frontend.Parsing;

using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;

namespace WiseOwl.Cobol.Compiler.Binding;

using Core = CobolParserCore;
using WiseOwl.Cobol.Runtime;

/// <summary>
/// Builds the <see cref="OptionsModel"/> from a source unit's OPTIONS paragraph (ISO/IEC 1989:2023 §2023:11.9). The
/// paragraph is now structurally parsed (<c>optionsClause+</c>), so each clause maps to a model field with a typed
/// accessor — no token scanning. An absent paragraph (or clause) leaves the ISO-implied default.
/// </summary>
internal static class OptionsBinder
{
    /// <summary>A program unit's OPTIONS paragraph, written in its identification division, or null. The OO
    /// definitions carry theirs on the SKELETON (§2023:10.6.1), which <see cref="ConfigurationSlice.OptionsParagraph"/>
    /// and <c>OoDataBinder.BindMethodData</c> hand to <see cref="BindParagraph"/> directly.</summary>
    public static Core.OptionsParagraphContext? ParagraphOf(Core.ProgramUnitContext program) =>
        program.identificationDivision()?.identificationBody()?.identificationParagraph()
            .Select(p => p.optionsParagraph()).FirstOrDefault(o => o is not null);

    /// <summary>Read a source element's OPTIONS paragraph into an <see cref="OptionsModel"/>. The OPTIONS
    /// paragraph was introduced by ISO/IEC 1989:2002 (§2002:11.8.1 `OPTIONS. [ arithmetic-clause ] [ entry-convention-clause ] .`, with
    /// the ARITHMETIC clause; §2023:11.9; the edge quoted from the edition texts): targeting 85 REJECTS it with an
    /// edition diagnostic and the implied defaults (native arithmetic, nearest-away-from-zero bare ROUNDED)
    /// apply. The later clauses (DEFAULT ROUNDED, INTERMEDIATE ROUNDING, ENTRY-CONVENTION, FLOAT-BINARY/-DECIMAL,
    /// INITIALIZE; the STANDARD-BINARY/-DECIMAL keywords) carry per-clause edition rows in the pass (P10 Step 12) —
    /// a strict compile below a clause's edition fails on those diagnostics before the bound model matters.</summary>
    /// <param name="baseline">The model the element's clauses override — the CONTAINING element's model (ISO
    /// §2023:11.9.4 GR1: the container's clauses apply "unless overridden by a clause in an OPTIONS paragraph in a
    /// contained source element"), null for an outermost element (the all-defaults model).</param>
    /// <param name="constants">The element's symbol table, whose <c>Identify</c> reads a constant-name: the INITIALIZE
    /// clause's literal-1 may be written as a constant-name (§2023:13.10.3 SR2), so the caller binds the
    /// paragraph only after the element's constant entries are declared.</param>
    public static OptionsModel BindParagraph(Core.OptionsParagraphContext? options, EditionContext? edition, OptionsModel? baseline,
        SymbolTable constants)
    {
        var start = baseline ?? OptionsModel.Default;
        if (options is null) return start;

        // options-paragraph-2002: the pass owns the edition gate (Exec Step E); below 2002 the paragraph is
        // routed INERT (the baseline) — the strict compile fails on the pass's diagnostic before the model matters.
        if (edition is not null && !ConstructRegistry.IsAvailable(edition.Edition, Constructs.OptionsParagraph2002))
            return start;

        // The clauses fold in written order; a clause written twice or out of the §2023:11.9.2 sequence is refused by
        // ClosedFormatPass from the ClauseCardinalities row, so a compile that reaches the model
        // has each clause at most once.
        var model = start;
        foreach (var clause in options.optionsClause())
            model = Apply(model, clause, edition, constants);
        return model;
    }

    private static OptionsModel Apply(OptionsModel m, Core.OptionsClauseContext c, EditionContext? edition,
        SymbolTable constants)
    {
        if (c.arithmeticClause()?.arithmeticMethod() is { } am)
            return m with { Arithmetic = ArithmeticOf(am, edition) };
        if (c.defaultRoundedClause()?.roundingModeName() is { } dr)
            return m with { DefaultRounding = RoundingModes.Map(dr) };
        if (c.entryConventionClause() is { } ec)
        {
            ScreenEntryConvention(ec, edition);
            return m;
        }
        if (c.floatBinaryClause()?.endiannessPhrase() is { } fb)
            return m with { FloatBinaryEndianness = FloatFormatPhrase.Endianness(fb) };
        if (c.floatDecimalClause() is { } fdc)
            return DeclineFloatDecimal(m, fdc, edition);
        if (c.intermediateRoundingClause()?.intermediateRoundingMode() is { } ir)
            return m with { WrittenIntermediateRounding = RoundingModes.MapIntermediate(ir) };
        if (c.optionsInitializeClause() is { } init)
            return m with { Initialize = InitializeOf(init, edition, constants) };
        return m;
    }

    /// <summary>The ENTRY-CONVENTION clause (ISO §2023:11.9.7) — screened HERE, at the single construction point every
    /// options-bearing production reaches (the <see cref="ArithmeticOf"/> precedent), so the clause is read by
    /// something other than the edition gate.
    ///
    /// <para>⛔ THE CLAUSE HAS NO MODEL FIELD. A clause that passes this screen says COBOL, which is
    /// also the convention when the clause is absent (§2023:11.9.7.4 GR4c), so it can change nothing; a field
    /// holding the written name would be read by nobody. Should an entry-convention-name ever be defined, its field
    /// arrives WITH its consumer (<c>OptionsModelConsumerDriftTests</c>).</para>
    ///
    /// <para>§2023:11.9.7.3 SR1 — "The ENTRY-CONVENTION clause may be specified only in a class definition, a function
    /// definition, a function-prototype definition, an interface definition, a program prototype definition, or a
    /// program definition that is not contained within another program." The clause's source element is read off
    /// the parse tree: a contained program, a method definition, and a class's FACTORY / OBJECT paragraph are the
    /// options-bearing elements the list leaves out.</para>
    ///
    /// <para>§2023:11.9.7.4 GR3 — "When entry-convention-name-1 is specified, the meaning of the entry convention is
    /// implementor-defined." This implementation defines NO entry-convention-name (docs/CONFORMANCE.md §7, Annex A.1
    /// item 64): every runtime element is activated through the one COBOL convention, <c>ICobolProgram.Call</c>
    /// with the §2023:8.3.2.2 name mapping (GR2). A name written anyway is refused by name rather than silently activated
    /// with the COBOL convention — a silently-ignored calling convention is a clean compile and a wrong ABI at the
    /// boundary.</para></summary>
    private static void ScreenEntryConvention(Core.EntryConventionClauseContext ec, EditionContext? edition)
    {
        if (edition is null) return;
        string name = ec.entryConventionName().GetText();
        using var _ = edition.At(ec);
        if (EntryConventionForbiddenIn(ec) is { } element)
            edition.Error(DiagnosticCatalog.EntryConventionViolation, $"the ENTRY-CONVENTION clause is specified in "
                + $"{element} — it may be specified only in a class, function, function-prototype, interface or "
                + "program-prototype definition, or a program definition that is not contained within another "
                + $"program ({edition.Edition.CiteRuleFrom2002("§2002:11.8.5.2 SR1", "§2023:11.9.7.3 SR1", y2014: "§2014:11.9.6.2 SR1")})");
        if (!CobolNames.Same(name, "COBOL"))
            edition.Error(DiagnosticCatalog.EntryConventionViolation, $"ENTRY-CONVENTION IS {name}: this "
                + "implementation defines no entry-convention-name — the meaning of one is implementor-defined "
                + $"({edition.Edition.CiteRuleFrom2002("§2002:11.8.5.3 GR2", "§2023:11.9.7.4 GR3", y2014: "§2014:11.9.6.3 GR3")}) and the only convention provided is COBOL "
                // The item of the implementor-defined list, under each edition's own number.
                + $"({edition.Edition.Choose("Annex B.1 item 44", "Annex A.1 item 64", y2002: "Annex B.1 item 44", y2014: "Annex A.1 item 56")})");
    }

    /// <summary>The source element §2023:11.9.7.3 SR1 leaves out that <paramref name="ec"/> is written in, or null when
    /// the clause is where SR1 permits it. The NEAREST enclosing element decides: a method's OPTIONS paragraph sits
    /// inside a class definition, and it is the method that is the clause's source element.</summary>
    private static string? EntryConventionForbiddenIn(Core.EntryConventionClauseContext ec)
    {
        for (Antlr4.Runtime.RuleContext? n = ec.Parent; n is not null; n = n.Parent)
            switch (n)
            {
                case Core.MethodDefinitionContext: return "a method definition";
                case Core.FactoryParagraphContext: return "a factory definition";
                case Core.ObjectParagraphContext: return "an object definition";
                case Core.NestedProgramContext: return "a program contained within another program";
                case Core.ProgramUnitContext or Core.ClassDefinitionContext or Core.InterfaceDefinitionContext:
                    return null;
            }
        return null;
    }

    /// <summary>The ARITHMETIC clause's mode — AND the one place WiseOwl COBOL declines STANDARD-BINARY.
    ///
    /// <para>⛔ THE SCREEN LIVES HERE BECAUSE THIS IS THE SINGLE CONSTRUCTION POINT. It does not live in
    /// <c>DataBinder</c>, which binds programs, functions and the class/factory/object skeletons but NOT a
    /// method's or an interface's OPTIONS paragraph — so <c>METHOD-ID … OPTIONS. ARITHMETIC IS STANDARD-BINARY.</c>
    /// would compile with NO diagnostic at all at <c>--std 2014</c>, and the
    /// INTERFACE-ID arm would be hollow the same way. Six grammar productions carry <c>optionsParagraph?</c>
    /// (identificationParagraph · classDefinition · factoryParagraph · objectParagraph · interfaceDefinition ·
    /// methodDefinition) and every one of them reaches THIS method, so screening the clause where it is READ
    /// makes the next options-bearing production automatic instead of adding a seventh place to remember.
    /// <c>ArithmeticModeScreenDriftTests</c> enumerates the productions out of the grammar and fails when one
    /// is added without a covering fixture.</para>
    ///
    /// <para>The decline is a §2023:4.2.6 processor-dependence choice, not an obsolescence one: A.3 item 2 makes the
    /// clause processor-dependent ("The ARITHMETIC IS STANDARD-BINARY clause in the OPTIONS paragraph is
    /// dependent on the capabilities of the processor"), and §2023:4.2.6 grants the discretion to decline plus the
    /// obligation to warn and to document. Obsolescence grants nothing — F.2 says a conforming implementation
    /// "shall support obsolete language elements EXCEPT for elements that are also optional or
    /// processor-dependent", so it is the processor-dependence that carries this, and F.2 item 3's
    /// reevaluation note is why the decline is recorded as REVISITABLE. docs/CONFORMANCE.md DOC-A.3-2.</para>
    ///
    /// <para>Screening the CLAUSE rather than the resulting model also keeps §2023:11.9.4 GR1 inheritance quiet: a
    /// contained unit that merely inherits the container's mode has written nothing, and is not diagnosed twice.</para>
    /// </summary>
    private static ArithmeticMode ArithmeticOf(Core.ArithmeticMethodContext m, EditionContext? edition)
    {
        if (m.STANDARD_BINARY() is not null)
        {
            using var at = edition?.At(m);   // the clause's own position, as DeclineFloatDecimal's
            // STANDARD-BINARY came with COBOL-2014, which lists it as processor-dependent (§2014:A.3 item 2) and not as obsolete;
            // COBOL-2023 adds the obsolescence. Below 2014 the construct gate (COBOL0900) speaks too, so the sentence names the
            // edition it targets.
            edition?.NotProvided(DiagnosticCatalog.ArithmeticStandardBinaryUnsupported, "ARITHMETIC IS STANDARD-BINARY "
                + edition.Edition.Cite(
                    "is a processor-dependent element of COBOL-2014 (targeting COBOL-85) (ISO Annex A.3 item 2, §2014:3.2.5) for which "
                    + "support is not claimed",
                    "is a processor-dependent language element (ISO Annex A.3 item 2) for which support is not claimed "
                    + "(§2023:4.2.6); it is also obsolete (§2023:8.8.1.4.1 NOTE 1 / Annex F.2 item 3)",
                    y2002: "is a processor-dependent element of COBOL-2014 (targeting COBOL-2002) (ISO Annex A.3 item 2, §2014:3.2.5) "
                    + "for which support is not claimed",
                    y2014: "is a processor-dependent language element (ISO Annex A.3 item 2) for which support is not claimed "
                    + "(§2014:3.2.5)")
                // the methods the edition's own clause offers (§2002:11.8.4 prints NATIVE | STANDARD; STANDARD-DECIMAL begins in 2014);
                // COBOL-85 has no OPTIONS paragraph (COBOL0804)
                + edition.Edition.Choose("", ". Use NATIVE or STANDARD-DECIMAL",
                    y2002: ". Use NATIVE or STANDARD", y2014: ". Use NATIVE or STANDARD-DECIMAL"));
            return ArithmeticMode.StandardBinary;
        }
        return m.STANDARD_DECIMAL() is not null ? ArithmeticMode.StandardDecimal
            : m.STANDARD() is not null ? ArithmeticMode.Standard
            : ArithmeticMode.Native;
    }

    /// <summary>The FLOAT-DECIMAL clause (ISO §2023:11.9.9) — DECLINED, accepted inert with the §2023:4.2.6 ¶3 warning
    /// (COBOL2424, kb/Work R43). Annex A.3 item 13 makes the clause dependent "both on the capabilities of the
    /// processor and on support for the standard decimal floating-point usages", and FLOAT-DECIMAL-16/-34 are not
    /// provided (A.3 item 19, refused COBOL1564 in <c>PictureAnalyzer.ParseUsage</c>). Every rule the clause
    /// states implies a phrase for "any data item described with a standard decimal floating-point usage"
    /// (§2023:11.9.9.3 SR1-SR6), and no such item can exist, so the model records NOTHING: a field this method
    /// filled would be read by nobody, which is what an inert clause's model looks like when it
    /// is honest about it. The general format is still the clause's: §2023:11.9.9.2 encloses encoding-phrase and
    /// endianness-phrase in choice indicators, so each is written at most once, a contradictory pair
    /// (<c>BINARY-ENCODING DECIMAL-ENCODING</c>) being one alternative written twice (COBOL2104,
    /// <see cref="ChoiceIndicators.AtMostOnce{T}"/>).</summary>
    private static OptionsModel DeclineFloatDecimal(OptionsModel m, Core.FloatDecimalClauseContext clause,
        EditionContext? edition)
    {
        // Below 2014 the clause is not this edition's to decline: the pass's COBOL0900 (options-float-decimal-2014)
        // is the whole answer, and a COBOL2424 warning beside it would name a 2014 facility to a 2002 program
        // (StatementBinder.BindDeclinedMcs is the precedent).
        if (edition is null || !ConstructRegistry.IsAvailable(edition.Edition, Constructs.OptionsFloatDecimal2014))
            return m;
        AtMostOnce("encoding-phrase", p => p.encodingPhrase() is not null);
        AtMostOnce("endianness-phrase", p => p.endiannessPhrase() is not null);
        using var _ = edition.At(clause);
        edition.Declined(DiagnosticCatalog.FloatDecimalClauseUnsupported);
        return m;

        void AtMostOnce(string alternative, Func<Core.FloatFormatPhraseContext, bool> isAlternative)
        {
            var occurrences = clause.floatFormatPhrase().Where(isAlternative).ToArray();
            if (occurrences.Length == 0) return;
            using var _ = edition.At(occurrences.Length > 1 ? occurrences[1] : occurrences[0]);   // the repeat, as ClosedFormatPass reports
            ChoiceIndicators.AtMostOnce(edition, occurrences, "the FLOAT-DECIMAL clause of the OPTIONS paragraph", alternative,
                "11.9.9.2", clause2014: "11.9.8.1", clause2002: null, clause1985: null, ConstructRegistry.Row(Constructs.OptionsFloatDecimal2014));
        }
    }

    private static OptionsInitialize InitializeOf(Core.OptionsInitializeClauseContext init, EditionContext? edition,
        SymbolTable constants)
    {
        var target = init.optionsInitializeTarget();
        OptionsSections sections = target.ALL() is not null ? OptionsSections.All : SectionsOf(target, edition);

        var fill = init.optionsInitializeFill();
        using var at = edition?.At(fill);   // the fill's diagnostics carry its position
        // literal-1 written as a constant-name (§2023:13.10.3 SR2: it "may be used anywhere that a format specifies a
        // literal"): the effect "is as if literal-1 … were written where constant-name-1 is written"
        // (§2023:13.10.4 GR1), so SR1 below is asked of the entry's literal-1 exactly as of a written one. SR1 asks the
        // literal's FORM (hexadecimal-alphanumeric), which the entry's value does not carry (RawText re-quotes it:
        // X'2A' is "*"), so it is asked of ConstantDef.WrittenLiteral: literal-1 as written, reached through a
        // constant-name the entry is written AS (KY AS KX) or the literal a FROM compilation variable was defined as
        // — never the entry's Specification, which for AS KX is the word KX. An operand
        // of any other shape (a concatenation, an arithmetic expression, a length phrase) has no written literal
        // and is not one hexadecimal-alphanumeric literal: it is refused.
        if (fill.cobolWord() is { } word)
        {
            string name = word.GetText();
            if (constants.Identify(word, NameClasses.Constant, report: true)?.Symbol is { } k)
                return LiteralFill(sections, k.WrittenLiteral, $"constant-name {name}, standing for {k.StandsFor} "
                    + "(ISO §2023:13.10.4 GR1),", figurative: false, edition);
            edition?.Error(DiagnosticCatalog.OptionsInitializeFillLiteral, $"the INITIALIZE clause's fill {name} is "
                + "neither a literal nor a constant-name in scope — literal-1 shall be a one-byte "
                + "hexadecimal-alphanumeric literal, written X\"nn\" (or X'nn') or as a constant-name that stands for "
                + "one (ISO §2023:11.9.10.3 SR1; §2023:13.10.3 SR2)");
            return new OptionsInitialize(sections, OptionsFill.Literal, name, null);
        }
        // §2023:8.8.3.3 GR3: a concatenation-expression fill literal folds to its equivalent literal's raw text
        // (GetText would glue the operand tokens). OPTIONS precedes SPECIAL-NAMES, so no PCS table applies.
        if (fill.literal() is { } lit)
        {
            string raw = lit.nonNumericLiteral()?.concatenationExpression() is { } ce && edition is not null
                ? ConcatFolder.Fold(ce, edition, LiteralEnvironment.Unscoped).RawText
                : lit.GetText();
            // A figurative constant reaches literal-1 only when it is NOT one of the clause's four fill keywords as
            // printed — the singular spellings: the diagnostic names the keyword it missed.
            return LiteralFill(sections, raw, $"literal {WrittenSource.Of(lit)}", lit.nonNumericLiteral()?.figurativeConstant() is not null, edition);
        }
        OptionsFill kind =
            fill.BINARY() is not null ? OptionsFill.BinaryZeroes
            : fill.HIGH_VALUES() is not null ? OptionsFill.HighValues
            : fill.LOW_VALUES() is not null ? OptionsFill.LowValues
            : OptionsFill.Spaces;
        // ⛔ No figurative character is resolved here — see OptionsInitialize.LiteralFillChar. GR5 b/d depend on
        // the PROGRAM COLLATING SEQUENCE (§2023:8.3.3.6.4 GR6), which this compiler defines in exactly one place.
        return new OptionsInitialize(sections, kind, null, null);
    }

    /// <summary>The literal-1 arm, written or substituted for a constant-name: ISO §2023:11.9.10.3 SR1 asked of
    /// <paramref name="raw"/>, the literal's text (null: a constant whose literal-1 is no one written literal).
    /// <paramref name="described"/> names what the program wrote.</summary>
    private static OptionsInitialize LiteralFill(OptionsSections sections, string? raw, string described, bool figurative,
        EditionContext? edition)
    {
        char? c = OneByteHexAlphanumeric(raw);
        if (c is null)
            edition?.Error(DiagnosticCatalog.OptionsInitializeFillLiteral, $"the INITIALIZE clause's fill "
                + $"{described} is not a one-byte hexadecimal-alphanumeric literal — literal-1 shall be "
                + "written in the format-2 alphanumeric form X\"nn\" (or X'nn'), exactly two hexadecimal "
                + "digits (ISO §2023:11.9.10.3 SR1; §2023:8.3.3.2.2 format 2; §2023:8.3.3.2.3 SR5)"
                + (figurative
                    ? "; the clause's figurative fills are the keywords BINARY ZEROES, HIGH-VALUES, LOW-VALUES "
                      + "and SPACES, each in that one spelling (ISO §2023:11.9.10.2)"
                    : ""));
        // Recovery leaves the byte UNRESOLVED (null), never a guessed one off the rejected literal:
        // InitialStateBackground then falls back to the §2023:11.9.10.4 GR6 no-clause background, so a rejected
        // clause behaves as though it were absent instead of laying down a character the program did not
        // conformingly ask for.
        return new OptionsInitialize(sections, OptionsFill.Literal, raw, c);
    }

    /// <summary>ISO §2023:11.9.10.3 SR1's decode: literal-1's byte, or null when the literal is not a ONE-BYTE
    /// HEXADECIMAL-ALPHANUMERIC literal.
    ///
    /// <para>⛔ "Hexadecimal-alphanumeric literal" is a DEFINED TERM and this predicate is written to it, not to
    /// a paraphrase. §2023:8.3.3.2.2 gives the alphanumeric literal exactly two general formats — format 1
    /// (<c>"…"</c> / <c>'…'</c>) and format 2 (<c>X"…"</c> / <c>X'…'</c>) — and "hexadecimal-alphanumeric" names
    /// FORMAT 2. A format-1 literal such as <c>"Z"</c> is therefore NOT admitted however short it is, which is
    /// the one place a natural reading of SR1 ("surely a one-character quoted literal is fine") diverges from
    /// what it says. §2023:8.3.3.2.3 SR5 requires the hex-character-sequence to be composed of hexadecimal digits,
    /// and ONE BYTE is exactly two of them.</para></summary>
    private static char? OneByteHexAlphanumeric(string? raw)
    {
        if (raw is null || raw.Length != 5) return null;                       // X + quote + 2 digits + quote
        if (raw[0] is not ('X' or 'x')) return null;
        if (raw[1] is not ('"' or '\'') || raw[4] != raw[1]) return null;
        // The ONE hexadecimal-alphanumeric decoder maps the byte to its character by the storage-byte law
        // (X"FF" is U+FFFF); a private (char)b here was a second copy of that mapping.
        return WiseOwl.Cobol.Frontend.Common.CobolLiteral.DecodeHex(raw) is { Length: 1 } one ? one[0] : null;
    }

    /// <summary>The storage-section targets of the INITIALIZE clause. ISO §2023:11.9.10.2 encloses
    /// <c>LOCAL-STORAGE | SCREEN | WORKING-STORAGE</c> in CHOICE INDICATORS inside braces, so §2023:5.2.6.4 admits "any
    /// single alternative … only once" (in any order): the grammar's <c>optionsInitializeSection+</c> is the
    /// any-order half and each alternative's once-only half is read by the ONE reader,
    /// <see cref="ChoiceIndicators.AtMostOnce{T}"/> (COBOL2104; a bitwise OR would fold
    /// <c>WORKING-STORAGE WORKING-STORAGE</c> into one target in silence). The first occurrence of each is bound.</summary>
    private static OptionsSections SectionsOf(Core.OptionsInitializeTargetContext target, EditionContext? edition)
    {
        var sections = OptionsSections.None;
        foreach (var alternative in target.optionsInitializeSection().GroupBy(SectionWord))
        {
            var occurrences = alternative.ToArray();
            Core.OptionsInitializeSectionContext first = occurrences[0];
            if (edition is not null)
            {
                using var _ = edition.At(occurrences.Length > 1 ? occurrences[1] : first);   // the repeat, as ClosedFormatPass reports
                first = ChoiceIndicators.AtMostOnce(edition, occurrences, "the INITIALIZE clause of the OPTIONS paragraph",
                    alternative.Key, "11.9.10.2", clause2014: null, clause2002: null, clause1985: null, ConstructRegistry.Row(Constructs.OptionsInitialize2023))!;
            }
            sections |= SectionOf(first, edition);
        }
        return sections;
    }

    /// <summary>The alternative a storage-section target is, as the figure spells it.</summary>
    private static string SectionWord(Core.OptionsInitializeSectionContext s)
        => s.LOCAL_STORAGE() is not null ? "LOCAL-STORAGE" : s.SCREEN() is not null ? "SCREEN" : "WORKING-STORAGE";

    /// <summary>One target of the OPTIONS INITIALIZE clause (ISO §2023:11.9.10.2).
    /// <para>⛔ THE EXPLICIT <c>SCREEN</c> LEG IS REFUSED; THE <c>ALL</c> LEG IS NOT — and the standard itself
    /// split them, which is what makes the distinction legitimate rather than convenient. §2023:11.9.10.4 GR3 ("If
    /// SCREEN is specified, all data items in the screen section are initialized…") is solely conditioned on
    /// the declined Annex A.4.2 module and is refused by name; GR1 ("If ALL is specified, LOCAL-STORAGE, SCREEN,
    /// and WORKING-STORAGE apply") names three targets of which TWO are supported, so <c>INITIALIZE ALL SECTION
    /// TO SPACES</c> stays fully legal — refusing it would reject legal source over a section the program does
    /// not have. A SCREEN leg that parsed, set a flag, and was read by nothing would be a declined
    /// facility a program could write and get a clean compile out of.</para></summary>
    private static OptionsSections SectionOf(Core.OptionsInitializeSectionContext s, EditionContext? edition)
    {
        if (s.LOCAL_STORAGE() is not null) return OptionsSections.LocalStorage;
        if (s.SCREEN() is null) return OptionsSections.WorkingStorage;
        if (edition is not null) ScreenFacility.ReportOptionsInitializeScreen(edition, s);
        return OptionsSections.Screen;
    }
}
