// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound.Rules;
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;

using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding;

using Core = CobolParserCore;

/// <summary>The ALPHABET clause and the alphabet-name facilities (ISO §2023:12.3.7.2 ALPHABET, §2023:12.3.7.3 SR14-SR16, §2023:12.3.7.4 GR7; the THROUGH range's IN phrase, §2023:14.9.13.3 SR3).
/// A partial of <see cref="SpecialNamesBinder"/>.</summary>
public sealed partial class SpecialNamesBinder
{
    /// <summary>The per-type runtime carriers a THROUGH range's <c>IN alphabet-name-1</c> phrase needs (ISO
    /// §2023:14.7.8 GR2, "the collating sequence used for range evaluation is the collating sequence defined by that
    /// alphabet"), one per ALPHABET the phrase resolves to, in the order first named. Each is declared beside
    /// <c>__COLLATE</c> by <c>ObjectComputerEmit</c>, and the node of each range carries its identity
    /// (<see cref="RangeCollationId"/>: <see cref="Bound.BoundRangeMembership.Collation"/>, <see cref="Condition88.Collation"/>),
    /// so the backend looks no name up (a name table is
    /// the symbol table's). An identity and not a position, because the node crosses units: a GLOBAL condition-name is rendered
    /// in the contained programs too, which reach this unit's field through its type.
    /// <para>A field, not an inline carrier, and that is a correctness-adjacent performance rule rather than a
    /// preference: a range test sits inside a WHEN pair that is re-analysed on every execution of the EVALUATE, and
    /// constructing the <c>AlphanumericCollation</c> there would allocate its tables, one entry for each character specified,
    /// at every evaluation. SORT / MERGE / the indexed-file key registrations render their alphabet inline because
    /// each of those runs once per statement; a WHEN does not. The carriers are made at bind, so the field exists
    /// before any body that names it is rendered.</para>
    /// <para>The carriers are the unit's fact set <see cref="DataBindState.RangeCollations"/>: this binder
    /// appends to it and keeps only the two indexes below, which answer whether it already made an alphabet's carrier.</para></summary>
    private IAppends<RangeCollationCarrier> RangeCollations => _host.State.RangeCollations;

    /// <summary>Each carrier by the alphabet's definition (the symbol the name identified), never by its name.</summary>
    private readonly Dictionary<object, RangeCollationCarrier> _rangeCollationsByDefinition = new(ReferenceEqualityComparer.Instance);

    /// <summary>Each carrier by the identity a range's node carries.</summary>
    private readonly Dictionary<RangeCollationId, RangeCollationCarrier> _rangeCollationsById = [];

    /// <summary>The carrier a range's node names, which this unit made: the binder asks it only of the VALUE clause it is
    /// binding (§2023:13.18.63.3 SR26, §2023:13.18.63.3 SR27), whose phrase this unit's resolver resolved. A miss is a compiler defect and
    /// fails loudly.</summary>
    internal RangeCollationCarrier RangeCollation(RangeCollationId id) => _rangeCollationsById.TryGetValue(id, out var c) ? c
        : throw new InvalidOperationException($"range collation '{id.Name}' was not made by this unit's SPECIAL-NAMES binder");

    /// <summary>The carrier of an alphabet of either class as a range collating sequence, with no field when the alphabet is
    /// the native order (an identity sequence needs none: §2023:14.7.8 GR2's "the collating sequence defined by that
    /// alphabet" is the native one, and the two-argument <c>CobolString.Compare</c> overload is it).
    /// <para>Every accepted ALPHABET gets a carrier, the two that need no declaration of their own included: an
    /// identity sequence (a null field: the native comparison is "the collating sequence defined by that alphabet") and
    /// one that is the program collating sequence (whose <c>__COLLATE</c> is already declared). A range with no carrier
    /// would fall back to the category-derived sequence and silently reinstate the very default the phrase overrides.</para></summary>
    private RangeCollationId RangeCollationOf(string name, AlphabetDef def)
        => Register(def, name,
            def.IsNational
                ? ReferenceEquals(def, Cfg.NationalCollating) ? RangeCollationSequence.NationalProgramCollating : null
                : ReferenceEquals(def, Cfg.Collating) ? RangeCollationSequence.ProgramCollating : null,
            def.Table, def.Locale, National: def.IsNational);

    /// <summary>The edition gate of the <c>[ IN alphabet-name-1 ]</c> range phrase: a COBOL-2002 addition
    /// (the construct catalogue <c>range-in-alphabet-2002</c>; the edge is quoted in the row from §1985:VI.6.13.4 GR1g, §2002:14.6.7 and §2002:F.2 item 136).
    /// It sits at the one resolver and not in the parse arm because the phrase is decided by SYMBOL: IN is
    /// an optional word, so `THRU "M" AL` is the phrase only when AL names an alphabet, and an EVALUATE
    /// identifier-4 `IN AL` parses as a qualification until EvaluateBinder peels it. No recognition-time
    /// arm can see those spellings; every spelling reaches here once it is the phrase. The VALUE clause's
    /// no-THROUGH refusal (§2023:13.18.63.3 SR31, DiagnosticCatalog.ValueAlphabetWithoutThrough) calls it too, so a phrase the
    /// binder refuses for another reason still names its edition.</summary>
    internal void GateRangeAlphabetPhrase(string where) =>
        ConstructRegistry.Check(Edition.Edition, Edition.Sink, Constructs.RangeInAlphabet2002, where);

    /// <summary>The one resolution of a THROUGH range's <c>IN alphabet-name-1</c> phrase, for EVERY clause that
    /// prints one (§2023:14.9.13.2's range-expression and §2023:13.18.63.2 formats 3 and 5) because §2023:14.7.8 opens with
    /// "This specification applies to THROUGH phrases specified in the VALUE clause and the EVALUATE statement":
    /// one sentence governing both, so one resolver. It enforces both halves of §2023:14.9.13.3 SR3 (§2023:13.18.63.3 SR31 is
    /// the same rule for the VALUE clause) and makes the runtime carrier.
    /// <para>Returns the carrier's identity when the phrase is accepted, which the bound node carries; null when it was refused, and
    /// the range then keeps the implementor default sequence (§2023:14.7.8 GR2's no-phrase arm) rather than acquiring a
    /// second, invented error mode.</para></summary>
    /// <param name="written">alphabet-name-1 as written, identified through the symbol table.</param>
    /// <param name="rangeClass">The comparison class of the range's operands, from the one comparison-class rule
    /// (<see cref="CollatingSelection.ForComparison"/> over both bounds' categories): SR3's "of class alphabetic,
    /// alphanumeric, or national" test and its national-vs-alphanumeric split are the same question that rule
    /// answers, so it is asked once and passed in.</param>
    /// <param name="where">The construct, for the diagnostic ("EVALUATE WHEN range", "condition-name 'X'").</param>
    public RangeCollationId? TryResolveRangeAlphabet(Antlr4.Runtime.ParserRuleContext written, CollatingClass rangeClass,
        string where)
    {
        string alphabetName = written.GetText();
        using var atName = Edition.At(written);
        string alphabetNameWritten = WrittenSource.Of(written);
        // The TYPE first: a word that names no alphabet at all is not alphabet-name-1, whatever the range's class,
        // and since IN is an optional word, a stray trailing word after a THROUGH range reaches here
        // too, so it must be told it names nothing rather than that the range's class forbids a phrase it never was.
        if (!IsAlphabetName(alphabetName))
        {
            if (WrittenAlphabet(written).DeclarationRefused) return null;   // its ALPHABET clause reported
            Edition.Error(DiagnosticArms.RangeAlphabetUndeclared.AfterThroughPhraseAlphabetName1, where, alphabetNameWritten);
            return null;
        }
        GateRangeAlphabetPhrase(where);
        // SR3 sentence 1: the phrase is admitted only over a range a COLLATING SEQUENCE can order. §2023:14.7.8 GR1
        // orders a numeric range algebraically and names no sequence at all, and GR2 (the sequence rule) is
        // written for "alphanumeric or national literals"; a boolean range cannot carry THROUGH in the first place
        // (§2023:14.9.13.3 SR4 / §2023:13.18.63.3 SR29). The same predicate the exception-condition gates ask: §2023:14.7.8 GR2 owns the sequence,
        // the IN phrase and the exception together, so the three sites read one antecedent.
        if (!CollatingSelection.IsCollatedThroughRange(rangeClass))
        {
            Edition.Error(DiagnosticArms.RangeAlphabetOperandClass.MaySpecifiedOnlyWhenOperandsThrough, where, alphabetNameWritten);
            return null;
        }
        // SR3 sentence 2: the alphabet's class shall be the range's. The two domains are disjoint (§2023:12.3.6
        // SR1/SR2), so the lookup itself is the class test: a national range is identified as a national alphabet, an
        // alphanumeric one as an alphanumeric alphabet, and a name declared in the other class is the violation, not an absence.
        bool national = rangeClass is CollatingClass.National;
        if (national)
        {
            if (_host.Symbols.Identify(written, NameClasses.NationalAlphabet, report: true)?.Symbol is { } nd)
            {
                // §2023:12.3.7.4 Table 6: UTF-8 / UTF-16 name a coded character set only; their collating-sequence
                // column is empty, so they define no sequence this phrase could use.
                if (!nd.HasCollatingSequence)
                {
                    Edition.Error(DiagnosticArms.RangeAlphabetClassMismatch.AlphabetNamesNationalCodedCharacterSet, where,
                        alphabetNameWritten, nd.Phrase);
                    return null;
                }
                return nd.Incomplete ? null : RangeCollationOf(alphabetName, nd);
            }
        }
        else if (_host.Symbols.Identify(written, NameClasses.Alphabet, report: true)?.Symbol is { } ad)
            return ad.Incomplete ? null : RangeCollationOf(alphabetName, ad);
        // The name is an alphabet (the type test above) but not in this class's domain, so it is declared in the
        // other one: SR3 sentence 2's violation, told apart from a word that is no alphabet at all so the message
        // names the rule the program actually broke.
        Edition.Error(DiagnosticArms.RangeAlphabetClassMismatch.ThroughOperandsClassAlphabetName1, where,
            national ? "national" : "alphabetic / alphanumeric", national ? "a national" : "an alphanumeric", alphabetNameWritten);
        return null;
    }

    /// <param name="definition">The alphabet's definition, or the program collating sequence's; by identity, it has one
    /// carrier.</param>
    /// <param name="name">The alphabet-name the carrier is named after.</param>
    /// <param name="known">The program collating sequence this alphabet IS, whose field the unit already declares, or
    /// null when a fresh carrier is needed. An identity alphabet takes neither, and is recognised here (from both
    /// components being absent) rather than at each caller.</param>
    /// <param name="table">The ordinal positions of a literal alphabet, null for one that has none.</param>
    /// <param name="locale">The locale that collates, null for an alphabet without a LOCALE phrase.</param>
    /// <param name="National">Whether the sequence is one of national characters.</param>
    private RangeCollationId Register(object definition, string name, RangeCollationSequence? known, CollatingTable? table,
        LocaleCollatingSpec? locale, bool National)
    {
        if (_rangeCollationsByDefinition.TryGetValue(definition, out var made)) return made.Id;
        bool identity = table is null && locale is null;
        var sequence = identity ? RangeCollationSequence.Native : known ?? RangeCollationSequence.Own;
        var carrier = new RangeCollationCarrier(new RangeCollationId(name, sequence, _rangeCollationsById.Count), table, locale, National);
        RangeCollations.Add(carrier);
        _rangeCollationsByDefinition[definition] = carrier;
        _rangeCollationsById[carrier.Id] = carrier;
        return carrier.Id;
    }

    /// <summary>Is <paramref name="alphabetName"/> an alphabet "associated with a locale" (ISO §2023:8.8.4.4.3 SR2) /
    /// "specified with the LOCALE phrase" (§2023:12.3.7.3 SR16g / SR17d): of either class (<c>ALPHABET … IS LOCALE</c>
    /// declares an alphanumeric alphabet-name, <c>ALPHABET … FOR NATIONAL IS LOCALE</c> a national one, both in the symbol table)?
    /// Such an alphabet defines a collating sequence only (§2023:12.3.7.4 GR7, Table 6: the LOCALE row names no coded
    /// character set). The class condition's alphabet-name-1 asks this; the CLASS / SYMBOLIC CHARACTERS <c>IN</c>
    /// phrases and CODE-SET refuse such an alphabet through <see cref="CodedCharacterSetOf"/>. An undeclared name is not a
    /// locale alphabet: its own diagnostic is elsewhere. A predicate, recording no §2023:8.3.2.2 use: a true answer is a refusal.</summary>
    public bool IsLocaleAlphabet(string alphabetName) => _host.Symbols.Configuration.IsLocaleAlphabet(alphabetName);

    /// <summary>The one resolver of an alphabet-name referenced where a coded character set is required (ISO
    /// §2023:12.3.7.4 GR7 Table 6; used by the class condition's alphabet-name-1, SYMBOLIC CHARACTERS … IN,
    /// CLASS … IN, CODE-SET): the set of the named alphabet of either class, with the two refusals every site
    /// shares, a LOCALE alphabet defines a collating sequence only (Table 6's blank row → COBOL1669, citing
    /// <paramref name="localeRule"/>, the site's own rule), and an undeclared name identifies no resource (§2023:8.4.2.1 → COBOL5985),
    /// the same rule at every site. Null on either refusal.
    /// <paramref name="written"/> is the reference, identified through the symbol table, whose element's §2023:8.3.2.2 census
    /// records the use.</summary>
    internal CodedCharacterSet? CodedCharacterSetOf(Antlr4.Runtime.ParserRuleContext written, string site, string localeRule)
    {
        string alphabetName = WrittenSource.Of(written);
        using var atName = Edition.At(written);
        var a = _host.Symbols.Identify(written, NameClasses.Alphabet, report: true)?.Symbol;
        var n = a is null ? _host.Symbols.Identify(written, NameClasses.NationalAlphabet, report: true)?.Symbol : null;
        if (a is null && n is null)
        {
            Edition.Error(DiagnosticArms.AlphabetNameNotDeclared.NotAlphabetNameDeclaredSpecialNames, site, alphabetName);
            return null;
        }
        var set = (a ?? n)!.CodedSet;   // a LOCALE alphabet has a null CodedSet, never fall to the OTHER class
        if (set is null)
        {
            Edition.Error(DiagnosticArms.LocaleAlphabetNotACharacterSet.AlphabetAssociatedLocaleAlphabetLocaleDefines, site, alphabetName,
                localeRule);
            return null;
        }
        return set;
    }

    /// <summary>Build one <c>ALPHABET name IS …</c> clause (ISO §2023:12.3.7.4 GR7): NATIVE / STANDARD-1 / STANDARD-2 are
    /// the native (ISO/IEC 646) order, no table; a literal phrase assigns successive ascending positions per
    /// k)1-k)6, a numeric literal is the 1-based NATIVE ordinal (k1a), a multi-character literal positions each
    /// character leftmost-first (k1b), THRU expands the native run in either direction (k5), ALSO members share
    /// one position (k6), and every unspecified character takes a distinct ascending position above the highest
    /// specified, in native relative order (k3). HIGH-/LOW-VALUE written inside the clause are the NATIVE extremes
    /// (GR10, the PCS re-derivation applies only outside SPECIAL-NAMES).</summary>
    private void AlphabetBind(Core.AlphabetClauseContext alpha)
    {
        // ALPHABET … FOR ALPHANUMERIC/NATIONAL: the FOR phrase edition gate is VersionConformancePass
        // EnvironmentConstructGate.CheckAlphabetClause, as is the UCS-4/UTF-8/UTF-16 phrase gate
        // (alphabet-national-2002). The ISO position for the FOR phrase is between the name and IS
        // (§2023:12.3.7.2); a FOR phrase after the definition is refused by name in ClosedFormatPass
        // and read here only to recover.
        var word = alpha.cobolWord().Start;   // the declaring word, where the name's entry stands
        string name = word.Text;
        _host.Words.DeclareUserWord(alpha.cobolWord(), UserWordKind.AlphabetName);   // §2023:8.3.2.2: the one declaration funnel
        var def = alpha.alphabetDefinition();
        bool national = ForPhraseIsNational(alpha.specialNamesForPhrase(), alpha.misplacedSpecialNamesForPhrase());
        // `IS LOCALE [locale-name-2]` - either branch (§2023:12.3.7.2): Annex A.4.9 item 10 ("LOCALE phrases in the
        // ALPHABET clause"). The grammar recognizes it as its own rule, LOCALE is the phrase's keyword, a formatWord
        // (it draws no false "reserved word used as a user-defined word"), at every edition, and below 2002 the one construct gate (VersionConformancePass, alphabet-locale-2002) refuses it, so
        // there is nothing to bind there.
        if (def.alphabetLocalePhrase() is { } localePhrase)
        {
            if (!ConstructRegistry.IsAvailable(Edition.Edition, Constructs.AlphabetLocale2002)) return;
            // `IS LOCALE` (no locale-name-2): the LOCALE-based collating sequence of the locale CURRENT at each use
            // (§2023:12.3.7.4 GR7e; §2023:12.3.6.4 GR11/GR12): the runtime LocaleCollation over the derived CLDR/UCA engine
            // (one locale sequence serves both classes). Table 6 row LOCALE: a
            // collating sequence, not a coded character set, CODE-SET / SYMBOLIC … IN / CLASS … IN may not name it
            // (§2023:12.3.7.3 SR16g/SR17d); the one coded-set resolver (CodedCharacterSetOf) refuses it for all three with
            // COBOL1669, because AlphabetDef.CodedSet is null for this arm.
            // `IS LOCALE locale-name-2` (§2023:12.3.7.3 SR24: "locale-name-2 shall be a locale-name defined by the LOCALE clause"),
            // the named form: the sequence of that locale, whose external identification the symbol carries and
            // whose availability is decided at use (EC-LOCALE-MISSING). An undeclared name is COBOL1664 and the
            // alphabet falls back to the current-locale form so the rest of the program still binds.
            var locale = LocaleCollatingSpec.CurrentLocale;
            if (localePhrase.cobolWord() is { } localeName)
            {
                var sym = ResolveLocaleName(localeName, localeName.GetText(), $"ALPHABET {name}{(national ? " FOR NATIONAL" : "")} IS LOCALE {localeName.GetText()}",
                    Edition.Edition.CiteRuleFrom2002("§2002:12.2.6.2 SR21", "§2023:12.3.7.3 SR24", y2014: "§2014:12.3.6.2 SR24")
                    + " — locale-name-2 shall be a locale-name defined by the LOCALE clause");
                if (sym is not null) locale = new LocaleCollatingSpec(new LocaleRef(sym));
            }
            locale = locale with { IncompatibleRule = AtThisEdition(e => LocaleIncompatibleRule(e, national)), MissingRule = AtThisEdition(LocaleMissingRule) };
            if (national) _host.Symbols.Configuration.Declare(word, new AlphabetDef(CodedSetClass.National, null, locale, "LOCALE"));
            else _host.Symbols.Configuration.Declare(word, new AlphabetDef(CodedSetClass.Alphanumeric, null, locale, "LOCALE"));
            return;
        }
        if (national)
        {
            AlphabetBindNational(word, def);
            return;
        }

        // The ALPHANUMERIC branch (explicit FOR ALPHANUMERIC, or implied, §2023:12.3.7.3 SR13). The national
        // coded-set names are not in this branch's format (§2023:12.3.7.2 admits them only after FOR NATIONAL):
        // intercept them rather than mis-binding their letters as literal characters.
        if (CodeSetNameOf(def, _host.CobolWords) is { } wrongBranch)
        {
            // An edition without the national coded character sets has refused the name at its gate (the version pass's
            // AlphabetNational2002 check), and the branch rule below is that later edition's.
            if (ConstructRegistry.VerdictAt(Edition.Edition, Constructs.AlphabetNational2002) is { Availability: ConstructAvailability.NotYetIntroduced })
                return;
            Edition.Error(DiagnosticArms.AlphabetCodeSetBranch.CodedCharacterSetMayReferencedOnly, name, wrongBranch);
            return;
        }
        if (def.NATIVE() is not null || def.STANDARD_1() is not null || def.STANDARD_2() is not null)
        {
            // One identity COLLATING SEQUENCE, three distinct coded character sets (Table 6 + GR7 c/d: STANDARD-1/2
            // are the 128 ISO/IEC 646 IRV characters; NATIVE is the whole native set), the Phrase carries which;
            // IsIdentity stays true, so no runtime carrier is emitted either way.
            _host.Symbols.Configuration.Declare(word, def.NATIVE() is not null ? AlphabetDef.Native
                : new AlphabetDef(CodedSetClass.Alphanumeric, null, null, def.STANDARD_1() is not null ? "STANDARD-1" : "STANDARD-2"));
            return;
        }

        // A bare word that is not NATIVE / STANDARD-1 / STANDARD-2 / LOCALE and is not a figurative constant is
        // code-name-1 (§2023:12.3.7.2 general format), resolved against the implementor code-name table (§2023:12.3.7.3
        // SR15): the one lookup, shared with the national arm through AlphabetCodeName. A supported name carries
        // its collating sequence in the row's Table (null = the native order, GR7 i's positions being the native
        // ones) and its coded character set through the row itself (§2023:12.3.7.4 GR7 i, Table 6's two Y columns).
        switch (AlphabetCodeName(name, def, national: false, out var codeName))
        {
            case CodeNameOutcome.Refused: return;
            case CodeNameOutcome.Bound:
                _host.Symbols.Configuration.Declare(word, new AlphabetDef(CodedSetClass.Alphanumeric, codeName!.Table, null, codeName.Name, CodeName: codeName));
                return;
        }

        if (AlphabetLiteralPhrase(name, def, national: false) is { } phrase)
            _host.Symbols.Configuration.Declare(word, new AlphabetDef(CodedSetClass.Alphanumeric, phrase.Table, null, "literal-phrase", Incomplete: phrase.Incomplete));
    }

    /// <summary>A LOCALE sequence's run-time citation at the edition in force, or null where it is COBOL-2023's, the text the runtime's
    /// <c>LocaleCollation</c> already writes (the CALL site's pattern, <c>CallSiteEmitter</c>'s <c>Rule</c>): the run time has no edition of
    /// its own, so the compiled carrier hands it the edition's rule.</summary>
    private string? AtThisEdition(Func<Editions.EditionInfo, string> rule) =>
        rule(Edition.Edition) is var here && here == rule(Editions.EditionInfo.Latest) ? null : here;

    /// <summary>The rule that sets EC-LOCALE-INCOMPATIBLE for a locale-based comparison of the class a sequence is declared for:
    /// COBOL-2002 and COBOL-2014 print it in the locale-based comparison clause of each class, alphanumeric (§2002:8.8.4.1.1.6.2,
    /// §2014:8.8.4.1.1.6.2) and national (§2002:8.8.4.1.1.8.2, §2014:8.8.4.1.1.8.2): "If the locale does not define a collating sequence
    /// for all characters of the operands, the EC-LOCALE-INCOMPATIBLE exception condition is set to exist"; COBOL-2023 in its one
    /// clause, §2023:8.8.4.2.11. COBOL-85 has no locale.</summary>
    private static string LocaleIncompatibleRule(Editions.EditionInfo edition, bool national) =>
        edition.CiteRuleFrom2002(national ? "§2002:8.8.4.1.1.8.2" : "§2002:8.8.4.1.1.6.2", "§2023:8.8.4.2.11",
            y2014: national ? "§2014:8.8.4.1.1.8.2" : "§2014:8.8.4.1.1.6.2");

    /// <summary>The rules that set EC-LOCALE-MISSING for a named locale that is not available: "If the locale is not found during an
    /// operation requiring a locale, the EC-LOCALE-MISSING exception condition is set to exist" (§2002:8.2, §2014:8.2, §2023:8.2.1), with the
    /// LOCALE clause's identification of the locale (§2002:12.2.6.3 GR5, §2014:12.3.6.3 GR5, §2023:12.3.7.4 GR5).</summary>
    private static string LocaleMissingRule(Editions.EditionInfo edition) =>
        "ISO " + edition.CiteFrom2002("§2002:8.2 / §2002:12.2.6.3 GR5", "§2023:8.2.1 / §2023:12.3.7.4 GR5", y2014: "§2014:8.2 / §2014:12.3.6.3 GR5");

    /// <summary>What a bare-word alphabet definition turned out to be once <see cref="AlphabetCodeName"/> asked
    /// the implementor code-name table about it (ISO §2023:12.3.7.3 SR15).</summary>
    private enum CodeNameOutcome
    {
        /// <summary>The definition is not the one-bare-word shape code-name-1/-2 has: the caller continues to
        /// the literal-phrase reading.</summary>
        NotACodeName,

        /// <summary>A supported code-name; <c>row</c> carries its set and sequence.</summary>
        Bound,

        /// <summary>A bare word that is no supported code-name: refused, and the caller binds nothing.</summary>
        Refused,
    }

    /// <summary>The one §2023:12.3.7.3 SR15 resolution, for code-name-1 (alphanumeric) and code-name-2 (national)
    /// alike: "<i>The implementor shall specify the names supported for code-name-1 and code-name-2 in the ALPHABET
    /// clause, if any.</i>" The supported set is <see cref="ImplementorCodeNames"/>, a TABLE, so this method is a
    /// lookup with a refusal on miss and the next supported code-name is a row there, never an arm here.
    /// The words that may stand alone in an alphabet definition
    /// besides a code-name are the general format's own keywords (NATIVE, STANDARD-1, STANDARD-2, UCS-4, UTF-8,
    /// UTF-16, LOCALE), which the callers have already consumed, and the figurative constants of a one-operand
    /// literal phrase (§2023:12.3.7.4 GR10).
    /// <para>An unsupported word is never silently REINTERPRETED as the characters of its own spelling:
    /// <c>ALPHABET A-ASC IS ASCII</c> would build an alphabet whose first four positions are A, S, C, I,
    /// and every downstream reference (PROGRAM COLLATING SEQUENCE, SORT, SYMBOLIC CHARACTERS … IN) would read that. A
    /// bare word is not a literal at all (SR14 b2/c2 require an alphanumeric / national literal), so the
    /// literal-phrase reading is not even available to fall back on.</para>
    /// <para>The check is deliberately narrow: it fires only on a definition that is one bare word, which is the
    /// only shape code-name-1/-2 has in the general format. A word inside a multi-operand phrase is a figurative
    /// constant or an SR14 b2/c2 violation, and <see cref="AlphabetOperands"/> owns that.</para></summary>
    private CodeNameOutcome AlphabetCodeName(string name, Core.AlphabetDefinitionContext def, bool national,
        out ImplementorCodeName? row)
    {
        row = null;
        // A word the unit declares as a constant-name is literal-1 of a literal phrase (§2023:13.10.3 SR2),
        // determination: the program's own declaration of the word wins over the implementor's code-name of the same
        // spelling, as it does for the LOCALE clause's external-locale-name-1 (LocaleBind).
        if (def.alphabetEntry() is not [{ ChildCount: 1 } only] || only.GetChild(0) is not Core.CobolWordContext cw
            || IsAlphabetFigurativeWord(cw.GetText()) || _host.Symbols.Constants.NamesConstant(cw))
            return CodeNameOutcome.NotACodeName;
        if (ImplementorCodeNames.Find(cw.GetText(), national) is { } hit) { row = hit; return CodeNameOutcome.Bound; }
        Edition.Error(DiagnosticArms.AlphabetCodeNameUnsupported.NotSupportedCodeNameNamesImplementation, name,
            national ? " FOR NATIONAL" : "", WrittenSource.Of(cw), national ? "code-name-2" : "code-name-1",
            ImplementorCodeNames.Spellings(national),
            national ? "national coded character set keywords are NATIVE, UCS-4, UTF-8, and UTF-16" : "alphanumeric coded character set keywords are NATIVE, STANDARD-1, and STANDARD-2");
        return CodeNameOutcome.Refused;
    }

    /// <summary>The figurative constants a literal phrase may name (ISO §2023:12.3.7.4 GR10, "<i>When specified as
    /// literals in the SPECIAL-NAMES paragraph, the figurative constants HIGH-VALUE and LOW-VALUE are associated
    /// with those characters having the highest and lowest positions … in the native national collating sequence,
    /// when the NATIONAL phrase is specified, or in the native alphanumeric collating sequence otherwise</i>"; the
    /// remaining figurative words are §2023:8.3.3.6 constants of the clause's class). One list for both arms: the
    /// national arm keeps no copy of its own under a different name.</summary>
    private static bool IsAlphabetFigurativeWord(string word) => AlphabetFigurative(word) is not null;

    /// <summary>The one literal-phrase alphabet builder (ISO §2023:12.3.7.4 GR7k), for the ALPHANUMERIC arm and the
    /// <c>FOR NATIONAL</c> arm alike. GR7 k states its six sub-rules once, "<i>where the native coded character set
    /// is the type of coded character set or collating sequence being defined, either alphanumeric or national</i>",
    /// and both native sets are the 65,536 UTF-16 code units here (implementor item 188 / D-N1), so there is one
    /// builder and the <paramref name="national"/> flag reaches only the diagnostics and the literal CLASS rule.</summary>
    /// <remarks>k1a, a numeric literal is the 1-based ordinal in the native set; k1b, a (possibly multi-character)
    /// literal takes successive ascending positions leftmost-first; k2, the operand order is the ascending position
    /// order; k3, every unspecified character follows the highest specified one, in native relative order (realized
    /// SPARSELY: the runtime computes it arithmetically); k5, THROUGH expands the native run in either direction;
    /// k6, ALSO members share one position, of which literal-1 is the first character defined.
    /// <para>§2023:12.3.7.3 SR14 a is enforced here, in <c>Assign</c>: "<i>A given character shall not be specified
    /// more than once in that ALPHABET clause.</i>" The violation is reported, and the first specification is then kept so the
    /// rest of the program still binds.</para>
    /// <para>SR14 b4/c4 ("<i>The number of characters specified shall not exceed the number of characters in the
    /// native … character set</i>") needs no separate check: SR14 a makes every specified character distinct, and
    /// distinct characters of a set cannot outnumber the set. Enforcing a) enforces it.</para></remarks>
    /// <returns>The table, and whether a part of the phrase was refused and is missing from it; null when the phrase specified nothing (every operand failed its syntax rule and the
    /// diagnostics are already reported).</returns>
    private (CollatingTable Table, bool Incomplete)? AlphabetLiteralPhrase(string name, Core.AlphabetDefinitionContext def, bool national)
    {
        var rules = LiteralPhraseRules.Alphabet(name, national);
        string what = rules.What;
        int errorsBefore = Edition.ErrorCount;
        var pos = new Dictionary<char, int>();
        var specOrder = new List<char>();       // every specified character in source order (the GR8/GR9 tie rules)
        var repByPos = new List<char>();        // per position: the FIRST character DEFINED there (§2023:15.15.4 RV2 / GR7 k6)
        // An int, never a ushort: the position COUNT reaches 65,536 when the phrase specifies
        // every native character (SR14 b4/c4's bound is "shall not exceed", so equal is legal), one past what a
        // 16-bit counter holds, where it would wrap to 0 and the whole table would lose its specified block.
        int next = 0;
        void Assign(char c, bool advance)
        {
            if (pos.ContainsKey(c))
            {
                // SR14 a. For recovery the first specification wins, so the
                // sequence stays well-formed and the rest of the source still binds.
                Edition.Error(DiagnosticArms.AlphabetClauseViolation.CharacterSpecifiedMoreThanOnceGiven, what, DescribeChar(c));
                return;
            }
            pos[c] = next;
            specOrder.Add(c);
            if (repByPos.Count == next) repByPos.Add(c);   // the first occupant of the position wins (ALSO literal-1)
            if (advance) next++;
        }

        foreach (var entry in def.alphabetEntry())
        {
            bool thru = entry.THRU() is not null || entry.THROUGH() is not null;
            if (thru && entry.ALSO().Length > 0)
            {
                // One entry, one phrase (rendered, PDF p321 / folio 291). The literal-phrase
                // figure stacks `{THROUGH|THRU} literal-2` and `{ALSO literal-3}…` inside one pair of square brackets
                // with no choice indicators, so §2023:5.2.6.2 admits "one of the alternatives contained within the
                // brackets", never both. The grammar parses the union (superset-parse / bind-narrow) so the refusal
                // can name its rule; it does not reach the k5 branch below, which would `continue` past the ALSO operands
                // and leave them at the GR7 k3 unspecified positions with no diagnostic. There is no merged reading
                // to recover to (k5 and k6 place operands by incompatible rules) so the entry contributes nothing.
                Edition.Error(DiagnosticArms.AlphabetThroughWithAlso.EntrySpecifiesBothThroughPhraseAlso, what,
                    WrittenSource.Of(entry.GetChild(0)));
                continue;
            }
            var operands = AlphabetOperands(entry, rules);
            if (operands.Count == 0) continue;
            // SR14 b3/c3: "Each … literal, when a THROUGH or ALSO phrase is specified, shall be one character in
            // length." A multi-character operand is refused, never silently dropped on the alphanumeric arm
            // (the whole entry would vanish from the table with no diagnostic).
            if ((thru || entry.ALSO().Length > 0) && !OneCharacterOperands(operands, rules, through: thru)) continue;
            if (thru)
            {
                // k5: the native run from operand-1 to operand-2, in either direction, ascending positions.
                if (operands.Count < 2) continue;          // a malformed shape already drew a parse error
                int a = operands[0].Characters[0], b = operands[1].Characters[0], step = a <= b ? 1 : -1;
                for (int c = a; ; c += step) { Assign((char)c, advance: true); if (c == b) break; }
                continue;
            }
            if (entry.ALSO().Length > 0)
            {
                // k6: operand-1 and every ALSO operand share one ordinal position; operand-1 is the position's
                // first character (the CHAR() pick and the LOW-VALUE tie winner). The advance is guarded:
                // an all-duplicate ALSO group must not advance past an unoccupied position, GR7 k3
                // admits no hole, and RepByPos would acquire one.
                int before = repByPos.Count;
                foreach (var op in operands) Assign(op.Characters[0], advance: false);
                if (repByPos.Count > before) next++;
                continue;
            }
            // k1b: a (possibly multi-character) literal, each character, leftmost first, ascending positions.
            foreach (char c in operands[0].Characters) Assign(c, advance: true);
        }
        if (specOrder.Count == 0) return null;      // nothing was specified: the operand diagnostics stand alone

        // The sparse arrays and the §2023:12.3.7.4 GR8/GR9 extremes: CollatingTable.Build, the one place either is
        // computed, shared with the implementor code-name arm (GR7 i/j) which walks a code page instead of a
        // clause. This method carries no copy of its own of the extremes rule.
        return (CollatingTable.Build(pos, specOrder, repByPos, next), Incomplete: Edition.ErrorCount > errorsBefore);
    }

    /// <summary>A character named in a diagnostic: its literal form when it is printable, else its U+ code point.</summary>
    private static string DescribeChar(char c) => c > ' ' && c < (char)0x7F ? $"'{c}'" : $"U+{(int)c:X4}";

    /// <summary>The national coded-character-set name a definition consists of ("UCS-4" / "UTF-8" / "UTF-16"),
    /// or null. They are §2023:8.10 context-sensitive words of the ALPHABET clause, printed in its FOR NATIONAL branch alone: there the
    /// grammar reads the keyword (<c>codedCharacterSetWord</c>). In the other branch the word is a user-defined one, so a constant-name
    /// of that spelling is literal-1 (§2023:13.10.3 SR2); a word that names no constant is taken for the coded character set the
    /// program meant, and the caller refuses it by name.</summary>
    private string? CodeSetNameOf(Core.AlphabetDefinitionContext def, Editions.CobolWordsMap cobolWords)
    {
        Antlr4.Runtime.ParserRuleContext? w = def.codedCharacterSetWord();
        if (w is null)
        {
            if (def.alphabetEntry() is not [{ ChildCount: 1 } entry] || entry.GetChild(0) is not Core.CobolWordContext only
                || _host.Symbols.Constants.NamesConstant(only))
                return null;
            w = only;
        }
        // >>COBOL-WORDS (ISO §2023:7.3.10.4 GR2/GR3/GR4): a §2023:8.9/§2023:8.10 word the lexer does not
        // tokenize (UCS-4 / UTF-8 / UTF-16 are §2023:8.10 context-sensitive) is reached only through the map. The
        // canonical name is what is returned, so the downstream Phrase tag never carries a user synonym.
        string? t = cobolWords.Resolve(w.GetText());
        return t is "UCS-4" or "UTF-8" or "UTF-16" ? t : null;
    }

    /// <summary>Bind an <c>ALPHABET … FOR NATIONAL IS …</c> clause (ISO §2023:12.3.7.2 second branch): NATIVE, the
    /// native national coded set and collating sequence (GR7 d2, identity); UCS-4, the ISO/IEC 10646 coded set
    /// AND its appearance-order collating sequence (GR7 f), which on the D-N1 one-UTF-16-code-unit-per-position
    /// substrate is the native code-unit order (see <see cref="AlphabetDef"/>, §2023:8.5.1.4 denies surrogate
    /// -pair recognition, so the supplementary-plane codepoint/code-unit divergence is unreachable; the
    /// correspondence is the BMP identity, implementor item 188); UTF-8/UTF-16, coded character sets ONLY
    /// (GR7 g/h + Table 6: no collating sequence); a literal phrase, the sparse national collating table
    /// (GR7 k over the native national set). STANDARD-1/STANDARD-2 are not in the national branch's format
    /// (alphanumeric-branch-only); the LOCALE phrase is, and <see cref="AlphabetBind"/> binds it for both branches
    /// before reaching here. Unknown words are code-name-2: the implementor supports none (§2023:12.3.7.3 SR15).</summary>
    private void AlphabetBindNational(Antlr4.Runtime.IToken word, Core.AlphabetDefinitionContext def)
    {
        string name = word.Text;
        if (def.NATIVE() is not null)
        {
            _host.Symbols.Configuration.Declare(word, new AlphabetDef(CodedSetClass.National, null, null, "NATIVE"));
            return;
        }
        if (def.STANDARD_1() is not null || def.STANDARD_2() is not null)
        {
            Edition.Error(DiagnosticArms.AlphabetCodeSetBranch.Standard1Standard2NameIec, name);
            return;
        }
        if (CodeSetNameOf(def, _host.CobolWords) is { } cs)
        {
            // UCS-4 references both a coded set and a collating sequence; UTF-8/UTF-16 a coded set ONLY
            // (§2023:12.3.7.4 GR7 f/g/h + Table 6). All three collapse to the identity on this substrate: the
            // difference is only where the name may legally be referenced.
            _host.Symbols.Configuration.Declare(word, new AlphabetDef(CodedSetClass.National, null, null, cs, HasCollatingSequence: cs == "UCS-4"));
            return;
        }
        // A single non-figurative bare word that is not a coded-set name is code-name-2 (§2023:12.3.7.3 SR15,
        // implementor-defined). Figurative words are literal-phrase operands (GR10). One lookup, shared with the
        // alphanumeric arm, which has no SR15 check of its own. The table holds no
        // code-name-2 row (only alphanumeric spellings are supported), so this arm always
        // refuses; it is a lookup and not a refusal so that a national row would bind with no code change.
        switch (AlphabetCodeName(name, def, national: true, out var codeName))
        {
            case CodeNameOutcome.Refused: return;
            case CodeNameOutcome.Bound:
                _host.Symbols.Configuration.Declare(word, new AlphabetDef(CodedSetClass.National, codeName!.Table, null,
                    codeName.Name, CodeName: codeName));
                return;
        }
        if (AlphabetLiteralPhrase(name, def, national: true) is { } phrase)
            _host.Symbols.Configuration.Declare(word, new AlphabetDef(CodedSetClass.National, phrase.Table, null, "literal-phrase", Incomplete: phrase.Incomplete));
    }

    /// <summary>The ALPHABET clause's view of <see cref="LiteralPhraseOperand"/>: the operands of one alphabet
    /// entry (literal-1 and the THROUGH / ALSO operands), each held to §2023:12.3.7.3 SR14 b (ALPHANUMERIC) or SR14 c
    /// (NATIONAL). Neither arm has a copy of the decoder of its own, and neither does the CLASS clause: a second copy
    /// could miss the rules, which is why the decoder is shared by clause rather than by arm.</summary>
    private List<PhraseOperand> AlphabetOperands(Core.AlphabetEntryContext entry, LiteralPhraseRules rules)
    {
        var result = new List<PhraseOperand>();
        for (int i = 0; i < entry.ChildCount; i++)
            if (entry.GetChild(i) is Core.LiteralContext or Core.CobolWordContext
                && LiteralPhraseOperand(entry.GetChild(i), rules) is { } operand)
                result.Add(operand);
        return result;
    }

    /// <summary>The one §2023:12.3.7.4 GR10 mapping of a figurative constant written inside the SPECIAL-NAMES
    /// paragraph to the character it names: "<i>When specified as literals in the SPECIAL-NAMES paragraph, the
    /// figurative constants HIGH-VALUE and LOW-VALUE are associated with those characters having the highest and
    /// lowest positions, respectively, in the native national collating sequence, when the NATIONAL phrase is
    /// specified, or in the native alphanumeric collating sequence otherwise</i>", so they are the NATIVE extremes
    /// here, never the sequence being defined. SPACE, QUOTE and ZERO are their §2023:8.3.3.6 characters.
    /// <para>Null for any other word, which is then not an operand at all. Both native sequences answer HIGH-VALUE
    /// U+FFFF.</para></summary>
    private static string? AlphabetFigurative(string word) => FigurativeConstants.KindOf(word) switch
    {
        'H' => WiseOwl.Cobol.Runtime.Values.Text.NativeCollatingSequence.HighValue.ToString(),
        'L' => WiseOwl.Cobol.Runtime.Values.Text.NativeCollatingSequence.LowValue.ToString(),
        'S' => " ",
        'Q' => "\"",
        'Z' => "0",
        _ => null,
    };

    /// <summary>Why <paramref name="alphabet"/> does not define a collating sequence of the class asked for, as the
    /// clause's diagnostics print it, or null when it does. The one CLASS test for the three alphabet operands
    /// of §2023:12.4.5.7.3 (SR1 alphabet-name-1 alphanumeric, SR2 alphabet-name-2 national, SR7 alphabet-name-3 of the
    /// key's class). The two alphabet domains are disjoint (§2023:12.3.7: an ALPHABET clause defines one class), so the
    /// lookup is the class test; a national alphabet naming a coded character set only (UTF-8 / UTF-16, §2023:12.3.7.4
    /// Table 6's empty collating-sequence column) defines no sequence at all.
    /// <para>Asked by every site that names an ALPHABET as a collating sequence: the
    /// file-control collating sequence clause, the OBJECT-COMPUTER program collating sequence clause
    /// (<c>ResolveProgramCollating</c>) and the SORT/MERGE collating sequence phrase (<c>SortMergePhraseBinder</c>).</para>
    /// <para>A word whose ALPHABET clause did declare it but failed its own screens has no fault of its own: that
    /// clause reported already, and a second "not declared" would be false about the source (one fault, one
    /// verdict), the caller then finds no definition to apply and continues on the native order, in a compilation
    /// that cannot produce a program.</para></summary>
    internal static string? CollatingAlphabetFault(EditionInfo edition, CollatingAlphabet alphabet, bool national)
    {
        string name = alphabet.Name;
        if (!alphabet.IsAlphabetName && alphabet.DeclarationRefused) return null;
        if (national)
            return alphabet.National is { } nd
                ? nd.HasCollatingSequence ? null
                    : $"'{name}' ({nd.Phrase}) names a national coded character set only ("
                        + edition.CiteRuleFrom2002("§2002:12.2.6.3 Table 7", "§2023:12.3.7.4 Table 6", y2014: "§2014:12.3.6.3 Table 7") + ")"
                : alphabet.Alphanumeric is not null ? $"'{name}' is an alphanumeric alphabet"
                : $"'{name}' is not an alphabet declared in SPECIAL-NAMES";
        return alphabet.Alphanumeric is not null ? null
            : alphabet.National is not null ? $"'{name}' is defined FOR NATIONAL"
            : $"'{name}' is not an alphabet declared in SPECIAL-NAMES";
    }

    /// <summary>The alphabet-name a COLLATING SEQUENCE phrase or clause wrote, with what it names in either class, identified
    /// through the symbol table without recording a use (the clause records its use where it is written,
    /// <see cref="UseAlphabetName"/>): the value every screen of <see cref="CollatingAlphabetFault"/> and every key resolution
    /// reads, so a clause resolved after the bind (a file's record keys) reads the definition the name had where it was
    /// written. <see cref="CollatingAlphabet.DeclarationRefused"/> is a word an ALPHABET clause of this element declared
    /// that failed its own screens (SPECIAL-NAMES: never a method's, §2023:12.3.3 SR2).</summary>
    internal CollatingAlphabet WrittenAlphabet(Antlr4.Runtime.ParserRuleContext written)
    {
        string name = written.GetText();
        var alphanumeric = _host.Symbols.Identify(written, NameClasses.Alphabet, report: false)?.Symbol;
        var national = _host.Symbols.Identify(written, NameClasses.NationalAlphabet, report: false)?.Symbol;
        return new CollatingAlphabet(name, alphanumeric, national,
            DeclarationRefused: alphanumeric is null && national is null && _host.OwnWords.IsDeclaredAs(name, UserWordKind.AlphabetName));
    }

    /// <summary>The message of a COLLATING SEQUENCE alphabet that does not define the class its slot asks for:
    /// one text for the two statement-level sites that share <see cref="CollatingAlphabetFault"/> (PROGRAM COLLATING
    /// SEQUENCE and the SORT/MERGE phrase), alphabet-name-1 being the alphanumeric slot and alphabet-name-2 the
    /// national one. <paramref name="rule"/> names the slot's own syntax rule, never its sibling's.</summary>
    internal static DiagnosticMessage CollatingAlphabetViolation(string site, string name, bool national, string fault, string rule) =>
        DiagnosticArms.CollatingSequenceAlphabetKind.AlphabetNameReferenceAlphabetDefinesCollating.With(site, name, national ? 2 : 1,
        national ? "a NATIONAL" : "an ALPHANUMERIC", fault, rule);
}
