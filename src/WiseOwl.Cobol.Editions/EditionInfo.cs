// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Editions;

/// <summary>
/// The targeted ISO/IEC 1989 COBOL edition (85 / 2002 / 2014 / 2023, the CLI's <c>--std</c>) plus the
/// step of <see cref="Acceptance"/> (<c>--strict</c>, <c>--permissive</c>) and the compatibility mode (<c>--compat</c>). It is an immutable value and the single
/// source of the dialect year for the parser base, the frontend and the compiler. It carries no diagnostics:
/// reporting is the separate <see cref="IDiagnosticSink"/> channel.
/// </summary>
/// <remarks>
/// Threaded by value (never a global): constructed once from the compiler options, read by the parser's base
/// class, by the frontend preprocessor gates, and by the binder/validator.
/// <para>A rule that differs by edition is asked by name. A construct an edition has or lacks is
/// <see cref="ConstructRegistry"/>'s; a change in what a valid program does is the run time's <c>DialectBehaviors</c>'; every other
/// rule is a property here, which states the year once beside the text of each side. The build refuses a comparison of
/// <see cref="Year"/> anywhere else (<c>EditionComparisonAnalyzer</c>, WOCA0010). The properties stand in this type's files by area:
/// <c>EditionInfo.Source.cs</c>, <c>EditionInfo.DataDivision.cs</c>, <c>EditionInfo.Files.cs</c> and <c>EditionInfo.Procedure.cs</c>; this
/// file holds the value, its citations and the rules read by several areas.</para>
/// <para>A year outside <see cref="All"/> is unrepresentable (an unknown year fails loudly). The one
/// constructor is private, behind <see cref="Of(int, Acceptance, CompatibilityMode)"/>, which refuses any other year, and <see cref="Year"/> has no
/// setter, so neither <c>new EditionInfo(1999)</c> nor <c>edition with { Year = 1999 }</c> compiles. A value type still has
/// its <c>default</c> (Year 0), for which no constructor runs: <see cref="Year"/> refuses it at the first read, so every
/// question asked of it (<see cref="Cite"/>, each edition predicate) throws instead of answering for
/// a year no edition has.</para>
/// </remarks>
public readonly partial record struct EditionInfo
{
    /// <summary>The year as <see cref="All"/> spells it, or 0 in a <c>default(EditionInfo)</c>, which <see cref="Year"/> refuses.</summary>
    private readonly int year;

    private EditionInfo(int year, Acceptance acceptance, CompatibilityMode compatibility)
    {
        if (acceptance == Acceptance.Strict && compatibility != CompatibilityMode.None)
            throw new ArgumentException("a compatibility mode accepts what a strict compilation refuses: name one of them", nameof(acceptance));
        this.year = Validate(year);
        Acceptance = compatibility == CompatibilityMode.None ? acceptance : Acceptance.Permissive;
        Compatibility = compatibility;
    }

    /// <summary>The targeted edition's year: 85, 2002, 2014 or 2023 (<see cref="All"/>). Throws on a <c>default(EditionInfo)</c>,
    /// which no constructor validated.</summary>
    public int Year => year != 0 ? year
        : throw new InvalidOperationException("default(EditionInfo) holds no edition: name one with EditionInfo.Of, or take "
            + "EditionInfo.Latest");

    /// <summary>What the compilation accepts beyond the standard. <see cref="EditionSeverityPolicy"/> alone turns it into a severity.</summary>
    public Acceptance Acceptance { get; }

    /// <summary><c>--permissive</c>: a construct the targeted edition removed is accepted with a warning and keeps its meaning.</summary>
    public bool Permissive => Acceptance == Acceptance.Permissive;

    /// <summary><c>--strict</c>: a nonstandard use is an error.</summary>
    public bool Strict => Acceptance == Acceptance.Strict;

    /// <summary>The compatibility mode (the CLI's <c>--compat</c>), which includes <see cref="Permissive"/>.</summary>
    public CompatibilityMode Compatibility { get; }

    /// <summary>Whether the compilation accepts what <paramref name="rule"/> describes, the question of a reader that must build the relaxed
    /// reading. The warning goes with <see cref="EditionSeverityPolicy.Judge"/>.</summary>
    public bool Relaxes(RelaxedRule rule) => EditionSeverityPolicy.For(rule, this) != Diagnostics.DiagnosticSeverity.Error;

    /// <summary>The newest supported edition, the default target (<c>--std</c> defaults to COBOL-2023).</summary>
    public static readonly EditionInfo Latest = new(2023, Acceptance.Default, CompatibilityMode.None);

    /// <summary>The one way to name an edition: a validated value. Throws when <paramref name="year"/> is not a known ISO
    /// edition (<see cref="All"/>).</summary>
    public static EditionInfo Of(int year, Acceptance acceptance = Acceptance.Default, CompatibilityMode compatibility = CompatibilityMode.None) =>
        new(year, acceptance, compatibility);

    /// <summary><see cref="Of(int, Acceptance, CompatibilityMode)"/> for a caller that chooses between the default and <c>--permissive</c>.</summary>
    public static EditionInfo Of(int year, bool permissive, CompatibilityMode compatibility = CompatibilityMode.None) =>
        new(year, permissive ? Acceptance.Permissive : Acceptance.Default, compatibility);

    /// <summary>The value as text, which never throws: a <c>default(EditionInfo)</c> prints its year 0 for a debugger or an
    /// assertion message to show (the record's generated printer would read <see cref="Year"/>, which refuses it).</summary>
    [System.Diagnostics.CodeAnalysis.SuppressMessage("CodeQuality", "IDE0051", Justification = "The record's generated ToString calls it: the analyzer does not see the synthesized caller.")]
    private bool PrintMembers(System.Text.StringBuilder builder)
    {
        builder.Append("Year = ").Append(year).Append(", Acceptance = ").Append(Acceptance).Append(", Compatibility = ").Append(Compatibility);
        return true;
    }

    /// <summary>The fixed-point digit capacity of the targeted edition: 18 at COBOL-85, 31 at 2002+ (ISO
    /// §2023:8.3.3.3.2 fixed-point literals 1-31 digits; the §2023:14.7 composite-of-operands rules; PICTURE digit
    /// positions).</summary>
    public int MaxDigits => Year < 2002 ? 18 : 31;

    /// <summary>The most digits an item or literal has that a compilation accepts: <see cref="MaxDigits"/>, or the 38 the native carrier holds where the
    /// compilation relaxes that limit (<see cref="RelaxedRules.MoreThan31Digits"/>), from COBOL-2002 on.</summary>
    public int MaxAcceptedDigits => DigitLimitCanBeRelaxed && Relaxes(RelaxedRules.MoreThan31Digits) ? RelaxedMaxDigits : MaxDigits;

    /// <summary>The one question whether a fixed-point item or literal of <paramref name="digits"/> digits is accepted. A count that is not has been, or is about to
    /// be, reported as an error by the screen that counts it (<see cref="DigitCapacityFinding"/>), so a later rule leaves the item or literal alone; an accepted
    /// one, with a warning or without, is asked every rule and has its value.</summary>
    public bool AcceptsDigits(int digits) => digits <= MaxAcceptedDigits;

    /// <summary>Is the limit of <see cref="MaxDigits"/> one a relaxed rule names? The 31 digits are, the 18 of COBOL-85 are not.</summary>
    public bool DigitLimitCanBeRelaxed => Year >= 2002;

    /// <summary>The digits of the widest number the scaled carrier of an item holds (<c>Int128</c>).</summary>
    public const int RelaxedMaxDigits = 38;

    /// <summary>The relaxed rule a count of <paramref name="digits"/> digits past <see cref="MaxDigits"/> falls under, or null when no compilation accepts it.</summary>
    public RelaxedRule? DigitCapacityRelaxation(int digits) => DigitLimitCanBeRelaxed && digits <= RelaxedMaxDigits ? RelaxedRules.MoreThan31Digits : null;

    /// <summary>The longest text-word a COPY library text, a COPY REPLACING pseudo-text or a REPLACE pseudo-text may hold:
    /// 322 character positions at COBOL-2002 (§2002:7.1.2.2 SR11 "shall be from 1 through 322 character
    /// positions"; §2002:7.1.3.2 SR9), 65,535 from 2014 (§2014:7.2.2.2 SR11; §2023:7.2.3.3 SR9). COBOL-85 only says "The implementor
    /// must allow a length from 1 through 322 characters" (§1985:XII.2.3 SR8), a floor that leaves the ceiling to the implementor,
    /// and Wise Owl COBOL allows the later editions' 65,535 there.</summary>
    public int MaxTextWordLength => Year == 2002 ? 322 : 65_535;

    /// <summary>Whether a text-word is a sequence of contiguous COBOL CHARACTERS (§1985:III.2 GRL4.3 "Any other sequence of contiguous COBOL
    /// characters"; §2002:7.1.1.4 GR3 "any other sequence of contiguous COBOL characters bounded by separators") rather than, from 2014,
    /// "any other character or sequence of contiguous characters from the compile-time coded character set" (§2014:7.2.1.4 item 3): below
    /// 2014 a character outside the edition's COBOL character repertoire is in no text-word.</summary>
    public bool TextWordsAreCobolCharacters => Year < 2014;

    /// <summary>Whether the identifier operands of a COPY REPLACING phrase (text-1 and text-2) keep the restrictions of
    /// §2002:7.1.2.2 SR9 / §2014:7.2.2.2 SR9: five of the identifier formats only, in the operand and inside it, intrinsic function
    /// references only, and no arithmetic expression as a subscript "with the exception of a single literal or identifier, or an
    /// identifier plus or minus an integer". COBOL-2023 removed the operand form (Annex E.2), so its text holds no such rule;
    /// <c>--permissive</c> keeps accepting the removed form under the 2014 rule, as the word operand's SR10 does.</summary>
    public bool ReplacingIdentifierFormatsRestricted => Year is 2002 or 2014 || (Year == 2023 && Permissive);

    /// <summary>Whether an alphabetic item stands wherever an alphanumeric operand does: COBOL-2002 says "An alphabetic
    /// data item may be specified wherever an elementary alphanumeric data item is permitted as an operand. Where an alphabetic data
    /// item is not expressly permitted, the alphabetic data item is treated as though it were an alphanumeric data item" (§2002:8.5.2.1),
    /// so a rule worded "category alphanumeric" admits a PIC A item at that edition. COBOL-2014 withdrew it ("Data items of class and
    /// category alphabetic may be used only where rules explicitly allow them", §2014:E.2) and COBOL-2023 has no such sentence; COBOL-85
    /// has no general rule either. One predicate, asked through <c>ItemCategory.IsAlphanumericOrNational(Place, EditionInfo)</c> and
    /// the intrinsic argument class screen, never a per-site <c>Year == 2002</c>.</summary>
    public bool AlphabeticIsAlphanumeric => Year == 2002;

    /// <summary>Whether the edition has data of class national: COBOL-85 groups its categories "into three classes: alphabetic,
    /// numeric, and alphanumeric" (§1985:IV.4.3.3 p1), and class national came with COBOL-2002 (§2002:8.5.2 Table 3). A message
    /// that lists the classes a rule admits asks it, so that it offers none the edition does not have.</summary>
    public bool HasClassNational => Year >= 2002;

    /// <summary>Whether a report group description entry may repeat (§2002:13.13.3 GR3: several operands in its COLUMN or LINE clause, or an
    /// OCCURS clause): only a repeating entry may give its SOURCE or VALUE clause several operands, so COBOL-85's clauses name one.</summary>
    public bool ReportEntryMayRepeat => Year >= 2002;

    /// <summary>Whether a CONTROL operand may be an index data item: COBOL-85 provides for that control
    /// ("If the control data item is an index data item, the relation test is for the comparison of two index data items",
    /// §1985:XIII.3.7.4 GR3b) and limits explicit references to an index data item to Procedure Division statements
    /// (§1985:VI.5.14.3 SR5 read with §1985:IV.4.4.1), which a Report Section clause is not. COBOL-2023 makes a data-division
    /// clause naming a data item an explicit reference (§2023:8.4.5) and its SR10 list of the contexts of one
    /// (§2023:13.18.60.3) does not contain the CONTROL clause.</summary>
    public bool ControlOperandMayBeIndexDataItem => Year < 2002;

    /// <summary>Whether the ROUNDED phrase of a SUM clause needs the entry's COLUMN clause: COBOL-2014 states it
    /// ("The ROUNDED phrase may be specified in the SUM clause only if the COLUMN clause is specified for the subject of the entry",
    /// §2014:13.18.54.2 SR3) and COBOL-2023 keeps it (§2023:13.18.54.3 SR3). COBOL-2002's SUM clause prints the phrase in its general
    /// format (§2002:13.16.52.1) and its syntax rules (§2002:13.16.52.2) hold no such limit, so an entry with no COLUMN clause may
    /// write it. COBOL-85's SUM clause has no ROUNDED phrase.</summary>
    public bool SumRoundedRequiresColumn => Year >= 2014;

    /// <summary>The FROM, TO and USING clauses of a screen description entry have the rules COBOL-2014 added: "Identifier-1 shall not
    /// reference a variable-length group" (§2014:13.18.25.2 SR4; §2014:13.18.56.2 SR2 and §2014:13.18.61.2 SR3 say it of TO and USING)
    /// and "Literal-1 shall not be a zero-length literal" (§2014:13.18.25.2 SR5). §2002:13.16.23.2 has neither.</summary>
    public bool ScreenOperandRulesOf2014 => Year >= 2014;

    /// <summary>Whether two equivalent type declarations need the same STRONG phrase and external clause: COBOL-2023 makes it a
    /// conjunct of the equivalence ("Two type declarations are considered equivalent when they have the same type-name, both have the
    /// same presence or absence of the EXTERNAL clause and the STRONG phrase, and for each elementary item", §2023:8.5.3.1), so a STRONG
    /// declaration and a weak one of one type-name and layout are two types there. COBOL-2002 and COBOL-2014 state the equivalence
    /// without it ("Two type declarations are considered equivalent when they have the same type-name, and for each elementary item",
    /// §2002:8.5.3 and §2014:8.5.3): the two declarations are one type, so a weakly-typed item of it is "of the same type" as a
    /// strongly-typed one. COBOL-85 has no type declarations. Read by <c>StrongTypeModel</c>'s one equivalence relation and the type
    /// identity key built from it, never per site.</summary>
    public bool TypeEquivalenceComparesStrongAndExternal => Year >= 2023;

    /// <summary>Whether "THE SAME ... CLAUSES" includes the ALIGNED clause: every rule that lists the clauses two
    /// data descriptions shall have in common names ALIGNED from COBOL-2023 (type equivalence §2023:8.5.3.1, the method match
    /// §2023:9.3.6, the interface conformance §2023:9.3.8.2.3 GR3 and GR6, and as "ALIGN" the BY REFERENCE argument §2023:14.8.2.3.2
    /// and the returning item §2023:14.8.3.3). COBOL-2002 and COBOL-2014 have the clause and none of their lists names it
    /// (§2002:8.5.3 p6, §2002:9.3.7.1.2 GR3 and GR6, §2002:14.7.1.2.1, §2002:14.7.2.2; §2014:8.5.3, §2014:9.3.6, §2014:9.3.8.1.2,
    /// §2014:14.8.1.2.1, §2014:14.8.2.2), so two descriptions that differ only in it are the same there. Read by
    /// <c>ActivationDescriptions</c> and <c>StrongTypeModel</c>, which build the two identities, never per site.</summary>
    public bool ClauseIdentityComparesAligned => Year >= 2023;

    /// <summary>The one home of the excess arm of the digit capacity: the descriptor a count of
    /// <paramref name="digits"/> digit positions earns when it passes <see cref="MaxDigits"/> (more than 31 is
    /// <see cref="Diagnostics.DiagnosticCatalog.DigitCapacityOver31"/> at every edition, 19-31 at COBOL-85 is
    /// <see cref="Diagnostics.DiagnosticCatalog.DigitCapacityOver18Pre2002"/>) and null when the count fits. A PICTURE's digit
    /// positions (<c>EditionContext.CheckDigitCapacity</c>) and a numeric literal's digits (<c>LiteralScreen</c>) are two
    /// subjects of the one capacity, each wording its own message under the descriptor this returns. The finding is an error or, where a mode relaxes the limit, a
    /// warning: whether the count is accepted is <see cref="AcceptsDigits"/>'s answer, never this one's.</summary>
    public Diagnostics.DiagnosticDescriptor? DigitCapacityFinding(int digits) =>
        digits <= MaxDigits ? null
        : digits > 31 ? Diagnostics.DiagnosticCatalog.DigitCapacityOver31
        : Diagnostics.DiagnosticCatalog.DigitCapacityOver18Pre2002;

    /// <summary>Where a REPLACE statement's effect ends: at the end of the separately compiled program at
    /// COBOL-85 (§1985:XII.3.4 GR3, "until the next occurrence of the statement or the end of the separately compiled
    /// program"), at the end of the compilation group from 2002 (§2002:7.1.3.3 GR5; §2023:7.2.4.4 GR5), a group of one or more
    /// programs.</summary>
    public bool ReplaceScopeEndsWithSeparatelyCompiledProgram => Year < 2002;

    /// <summary>Whether text a replacement introduces is laid out in the lines of the fixed reference format:
    /// at COBOL-85 every introduced line takes "the same character as the line on which the text being replaced
    /// begins" in its indicator area (§1985:XII.3.4 GR11), and a literal too long for one line is continued onto a
    /// continuation line, which a debugging line cannot be ("If replacement requires the continued literal to be continued
    /// on a debugging line, the program is in error", the same rule; §1985:XII.2.4 GR9 for COPY). From 2002 the rule is the
    /// debugging line alone, "If the text being replaced begins on a debugging line, the resultant text is on a debugging
    /// line" (§2002:7.1.3.3 GR11), and no continued-literal error remains.</summary>
    public bool ReplacedTextIsLaidOutInFixedForm => Year < 2002;

    /// <summary>Whether the edition has compiler directive lines: COBOL-2002 introduced them ("A compiler directive
    /// shall be preceded only by zero, one, or more space characters", §2002:7.2.2 SR2; §2023:7.3.3 SR2), and COBOL-85 has none, so
    /// there a line that begins <c>&gt;&gt;</c> is ordinary text: a sequence of contiguous COBOL characters bounded by separators, a
    /// text-word (§1985:III.2 GRL4.3), which pseudo-text may hold (§1985:XII.3.3 SR3 / SR4).</summary>
    public bool HasCompilerDirectives => Year >= 2002;

    /// <summary>Whether a COPY statement's text-name and library-name are user-defined words: at COBOL-85 they
    /// are, each in a disjoint set of its own, and "All user-defined words, except segment-numbers and level-numbers, can belong
    /// to one and only one of these disjoint sets" (§1985:IV.4.2.2.1.1), so a data-name, an index-name or any other
    /// user-defined word of the same source program shall not be spelled like one. From 2002 they are system-names, "instead of
    /// user-defined words, and do not have to be different from user-defined words" (§2002:F.2, item 135).</summary>
    public bool CopyNamesAreUserDefinedWords => Year < 2002;

    /// <summary>Whether condition-names, data-names and record-names are one disjoint set of user-defined words: at
    /// COBOL-85 the fourth of §1985:IV.4.2.2.1.1's disjoint sets is "condition-names, data-names, and record-names", whose duplicates
    /// qualification makes unique (§1985:IV.4.3.8.1 SRL2.1). From 2002 a condition-name is a type of user-defined word of its own,
    /// outside the exception that lets a data-name, a record-name and three other types share one word (§2002:8.3.1.1.1;
    /// §2023:8.3.2.2).</summary>
    public bool ConditionNamesShareTheDataNameSet => Year < 2002;

    /// <summary>Whether a unary arithmetic operator may be followed by a left parenthesis with no separator space: from 2002
    /// "no space is required between a left parenthesis and a unary operator or between a unary operator and a left parenthesis"
    /// (§2002:8.7.1; §2023:8.7.1). COBOL-85 has no exception: its arithmetic operators, unary ones included, "must be preceded by a
    /// space and followed by a space" (§1985:VI.6.2.2). A left parenthesis directly BEFORE a unary operator (or a logical NOT) is accepted at
    /// every edition: the determination D-85-OPERATOR-SPACING (<c>docs/conformance/3/</c>) rules it from the 1985 text, which itself
    /// writes <c>(NOT (a = b))</c> (§1985:VI.6.3.3) and <c>(- argument-2)</c> (§1989:p.A-34).</summary>
    public bool UnaryOperatorMayTouchParenthesis => Year >= 2002;

    /// <summary>Whether the relational operators and the logical connectives of a condition each need a separator space on both sides:
    /// at COBOL-85 "A space must precede and follow each reserved word comprising the relational operator"
    /// (§1985:VI.6.3.1.1) and "The logical operators must be preceded by a space and followed by a space" (§1985:VI.6.3.2); no later
    /// edition states either sentence, so there a parenthesis or an operand's edge may touch them.</summary>
    public bool ConditionOperatorsNeedSeparatorSpaces => Year < 2002;

    /// <summary>What this edition's text calls the name a CLASS-ID paragraph declares: class-name in COBOL-2002 and COBOL-2014,
    /// object-class-name in COBOL-2023 (§2002:8.3.1.1.1, §2014:8.3.1.1.1, §2023:8.3.2.2). A message that names a metavariable of a
    /// general format or a rule (<c>object-class-name-1</c>) writes it with this word.</summary>
    public string ObjectClassName => Choose("class-name", "object-class-name", y2002: "class-name", y2014: "class-name");

    /// <summary><see cref="ObjectClassName"/> with its article.</summary>
    public string AnObjectClassName => Choose("a class-name", "an object-class-name", y2002: "a class-name", y2014: "a class-name");

    /// <summary>The name of the standard this edition is, as its document is titled: what the source listing's page heading
    /// prints beside <c>--std</c>.</summary>
    public string StandardName => Year switch
    {
        85 => "ANSI X3.23-1985",
        2002 => "ISO/IEC 1989:2002",
        2014 => "ISO/IEC 1989:2014",
        2023 => "ISO/IEC 1989:2023",
        _ => throw new InvalidOperationException($"edition {Year} has no standard name"),
    };

    /// <summary>The one choice of a rule's citation by edition (a diagnostic cites the rule of the edition the program
    /// was compiled under): <paramref name="y1985"/> at COBOL-85,
    /// <paramref name="y2002"/> at COBOL-2002, <paramref name="y2014"/> at COBOL-2014 and <paramref name="later"/> (COBOL-2023's) at
    /// COBOL-2023. Every arm is required: each edition stands on its own text, so a call names the clause of each
    /// edition, checked with <c>scripts/spec/cite.py --check</c> in that edition, and a call that leaves an edition out does not
    /// compile. Clause numbers move between editions (a statement is §2002:14.8.n but §2014:14.9.n; a syntax rule list is
    /// subclause .2 in 2002 and 2014 and .3 in 2023), so a 2023 clause is never the 2002 or 2014 one by default. A message never cites a
    /// clause the edition in force does not have, nor another edition's clause in its place: where the edition lacks the
    /// construct, the message cites the rule of the edition that introduces it (<see cref="CiteRuleFrom2002"/>,
    /// <see cref="CiteRuleFrom2014"/>).
    /// A null <paramref name="y2014"/> says COBOL-2014 prints <paramref name="y2002"/>'s text, and a null <paramref name="y2002"/>
    /// that COBOL-2002 prints <paramref name="later"/>'s: a site passes null only where that edition's text is the same. So a message
    /// sends the reader to the text of the edition they compile at. Every per-edition message asks it; no site spells its own <c>Year &lt; 2002 ? ... : ...</c> between texts
    /// (the build refuses one: EditionCiteAnalyzer in <c>src/WiseOwl.Cobol.Analyzers</c>, WOCA0001), and a 2002 or 2014 citation
    /// belongs in the argument chosen at that edition, never in <paramref name="y1985"/> alone (EditionCiteSlotAnalyzer, WOCA0004).
    /// A <paramref name="y1985"/> the rule lineage derives from <paramref name="later"/> is not written here: the
    /// site calls <see cref="CiteByChain"/> (the rule chains audit). Each citation is in the
    /// edition form (<c>§1985:VI.6.22.3 SR1</c>), checked by <c>scripts/spec/audit_code_citations.py</c>.</summary>
    public string Cite(string y1985, string later, string? y2002, string? y2014) => Choose(y1985, later, y2002, y2014);

    /// <summary>A diagnostic's message in the edition in force, asked by every place a diagnostic record is made (the binder's
    /// <c>EditionContext</c>, the front end's <c>DiagnosticBag</c>): at COBOL-2002 and COBOL-2014, each §2023 citation the message
    /// still carries becomes that edition's citation of the same rule (the same words under the same subject) or of the same
    /// clause (the same headings), read from the transcriptions (<c>RuleChains.Iso.g.cs</c>). A message whose
    /// 2023 citations are not all derivable, or that numbers anything else in 2023's terms, is returned unchanged: its site
    /// chooses its words with <see cref="Cite"/> (the edition's own rule, in its own words), and the conformance
    /// suite's citation net refuses it until it does. COBOL-85's and COBOL-2023's messages are never rewritten.</summary>
    public string CitingInForce(string message) => Year is 2002 or 2014 ? RuleChains.InForce(Year, message) : message;

    /// <summary>Does every rule <paramref name="message"/> cites belong to another edition than the one in force? Such a message states no
    /// violation of the edition in force; one that cites nothing makes no such claim. The 1989 and 1993 amendments of ANSI X3.23-1985
    /// are COBOL-85's own text.</summary>
    public bool CitesOnlyOtherEditions(string message)
    {
        bool cites = false;
        for (int at = message.IndexOf('§'); at >= 0; at = message.IndexOf('§', at + 1))
        {
            if (at + 5 >= message.Length || message[at + 5] != ':' || !int.TryParse(message.AsSpan(at + 1, 4), System.Globalization.NumberStyles.None,
                    System.Globalization.CultureInfo.InvariantCulture, out int edition))
                continue;
            if (Year < 2002 ? edition < 2002 : edition == Year) return false;
            cites = true;
        }
        return cites;
    }

    /// <summary><see cref="Cite"/>'s edition choice over any citation-bearing value, written once: <paramref name="y1985"/> at COBOL-85,
    /// <paramref name="y2002"/> at COBOL-2002 (and at COBOL-2014 unless <paramref name="y2014"/> is given), <paramref name="y2014"/> at
    /// COBOL-2014, and <paramref name="later"/> (COBOL-2023's) wherever an edition gives none. A table of one edition's clause
    /// designators (the runtime's <c>ConformanceClauses</c>) is chosen here, so its edition edges are these and no
    /// site writes its own.</summary>
    public T Choose<T>(T y1985, T later, T? y2002 = null, T? y2014 = null) where T : class =>
        Year < 2002 ? y1985 : Year < 2014 ? y2002 ?? later : Year < 2023 ? y2014 ?? y2002 ?? later : later;

    /// <summary>The rule <see cref="Cite"/> chooses, as a message prints it: through <see cref="Designated"/>, so <c>ISO §2023:14.9.37.3 SR7</c>
    /// from COBOL-2002 on and the bare <c>§1985:VI.6.22.3 SR1</c> at COBOL-85.</summary>
    public string CiteRule(string y1985, string later, string? y2002, string? y2014) =>
        Designated(Cite(y1985, later, y2002, y2014));

    /// <summary>The citation of a 2023 rule at the edition in force, its 1985 counterpart read from the rule lineage:
    /// at COBOL-85 the one 1985 rule whose change record carries into <paramref name="rule2023"/>, or <paramref name="rule2023"/>
    /// itself where the lineage records it NEW (<see cref="RuleChains.At1985"/>); from COBOL-2002 on <paramref name="y2002"/> and
    /// <paramref name="y2014"/>, each the site's own rule of that edition (the lineage links no 2002 or 2014 rule yet),
    /// both required as <see cref="Cite"/>'s are. The call is <see cref="Cite"/>'s, so the edition is chosen in one place. A site whose 2023 rule
    /// several 1985 rules carry into names the one it violates with <see cref="Cite"/> (the rule chains audit,
    /// <c>scripts/spec/rule_chains.py --check</c>, refuses the other way round as well: a hand pair the chain derives).</summary>
    public string CiteByChain(string rule2023, string? y2002, string? y2014) =>
        Cite(RuleChains.At1985(rule2023), rule2023, y2002, y2014);

    /// <summary>The rule <see cref="CiteByChain"/> chooses, as a message prints it (through <see cref="Designated"/>).</summary>
    public string CiteRuleByChain(string rule2023, string? y2002, string? y2014) =>
        Designated(CiteByChain(rule2023, y2002, y2014));

    /// <summary>The description-technique rules (how a general format is read), each cited at the edition in force: clause 5
    /// of each ISO edition numbers them differently (§2002:5.1, §2014:5.2, §2023:5.2), so a message that cites the 2023 number
    /// at COBOL-2002 sends the reader to a clause that does not exist there. Every message that rests on one of them asks
    /// here. <see cref="FormatSequenceRule"/>: the elements of a general format are written in the sequence it prints them.</summary>
    public string FormatSequenceRule => Cite("§1985:IV.2.1", "§2023:5.2.1", y2002: "§2002:5.1", y2014: "§2014:5.2");

    /// <summary>A keyword is required as the general format prints it (<see cref="FormatSequenceRule"/>'s family).</summary>
    public string KeywordRule => Cite("§1985:IV.2.1.2", "§2023:5.2.2", y2002: "§2002:5.1.1", y2014: "§2014:5.2.1");

    /// <summary>A bracket's portion of a general format may be omitted (<see cref="FormatSequenceRule"/>'s family).</summary>
    public string BracketRule => Cite("§1985:IV.2.1.4", "§2023:5.2.6.2", y2002: "§2002:5.1.5.1", y2014: "§2014:5.2.5.1");

    /// <summary>One alternative of a brace group is specified or implied (<see cref="FormatSequenceRule"/>'s family).</summary>
    public string BraceRule => Cite("§1985:IV.2.1.4", "§2023:5.2.6.3", y2002: "§2002:5.1.5.2", y2014: "§2014:5.2.5.2");

    /// <summary>Choice indicators: any single alternative only once. COBOL 2002 introduced them, so its rule stands for
    /// COBOL-85 too (<see cref="CiteFrom2002"/>).</summary>
    public string ChoiceIndicatorRule => CiteFrom2002("§2002:5.1.5.3", "§2023:5.2.6.4", y2014: "§2014:5.2.5.3");

    /// <summary>An ellipsis repeats only the portion its delimiters enclose (<see cref="FormatSequenceRule"/>'s family).</summary>
    public string EllipsisRule => Cite("§1985:IV.2.1.5", "§2023:5.2.7", y2002: "§2002:5.1.6", y2014: "§2014:5.2.6");

    /// <summary>The one citation of the rule that bars a reserved word from a user-defined word or system-name:
    /// §2023:8.3.2.1 SR1, "Reserved words shall not be used as user-defined words or system-names", and its counterpart at each
    /// edition. The COBOL0901 sentence (<see cref="ReservedWordSet.UserWordViolationMessage"/>) and the diagnostic's Citation
    /// field (<c>CobolWordGate.ReportReservedWord</c>) both print it, so one report names one clause. §2023:8.9 is the
    /// LIST of reserved words, which says which word is reserved, not the prohibition.</summary>
    public string ReservedWordProhibitionRule =>
        CiteRule("§1985:IV.4.2.2.1.3", "§2023:8.3.2.1 SR1", y2002: "§2002:8.3.1.1 SR1", y2014: "§2014:8.3.1.1 SR1");

    /// <summary>The rule of a construct COBOL-85 lacks: the rule as <see cref="CiteRule"/> prints it, where the
    /// construct came with COBOL-2002, so COBOL-85 has no rule of its own to cite. At COBOL-85 its construct gate refuses the
    /// construct (COBOL0876/0879/0880, COBOL0900), and a message that also speaks there sends the reader to the rule of the
    /// edition that introduced it, <paramref name="y2002"/>, never to an empty citation or to COBOL-2023's text. A caller
    /// writes no empty edition argument to <see cref="CiteRule"/>.</summary>
    public string CiteRuleFrom2002(string y2002, string later, string? y2014) => Designated(CiteFrom2002(y2002, later, y2014));

    /// <summary>The text <see cref="Cite"/> chooses for a construct COBOL-2002 introduced: <paramref name="y2002"/> stands for
    /// COBOL-85 too, the edition that lacks the construct (<see cref="CiteRuleFrom2002"/>).</summary>
    public string CiteFrom2002(string y2002, string later, string? y2014) => Cite(y2002, later, y2002, y2014);

    /// <summary>The rule COBOL-2014 introduced: the rule as <see cref="CiteRule"/> prints it, where COBOL-85 and
    /// COBOL-2002 have no such rule (a repeated parameter-name in a USING clause, §2014:11.3.2 SR9), so the
    /// introducing edition's rule, <paramref name="y2014"/>, stands for both, never an empty citation. The rule's own dialect
    /// behavior decides whether the message is reported below COBOL-2014; this decides only what it cites.</summary>
    public string CiteRuleFrom2014(string y2014, string later) => Designated(CiteFrom2014(y2014, later));

    /// <summary>The text <see cref="Cite"/> chooses for a construct COBOL-2014 introduced: <paramref name="y2014"/> stands for
    /// COBOL-85 and COBOL-2002 too, the editions that lack the construct (<see cref="CiteRuleFrom2014"/>).</summary>
    public string CiteFrom2014(string y2014, string later) => Cite(y2014, later, y2014, y2014);

    /// <summary>The rule of a construct COBOL-2014 removed: <paramref name="y1985"/> at COBOL-85 and
    /// <paramref name="y2002"/> at COBOL-2002, the two editions whose text states it, and at COBOL-2014 and COBOL-2023, whose texts no
    /// longer do, <paramref name="removedIn2014"/>, the 2014 text that records its removal (an Annex E.2 item, §2014:E.2 item 19 for the
    /// PADDING CHARACTER clause), never the COBOL-2002 rule as though it still governed there. Printed as <see cref="CiteRule"/> does.</summary>
    public string CiteRuleRemoved2014(string y1985, string y2002, string removedIn2014) => Designated(CiteRemoved2014(y1985, y2002, removedIn2014));

    /// <summary>The text <see cref="Cite"/> chooses for a construct COBOL-2014 removed (<see cref="CiteRuleRemoved2014"/>).</summary>
    public string CiteRemoved2014(string y1985, string y2002, string removedIn2014) => Cite(y1985, removedIn2014, y2002, removedIn2014);

    /// <summary>A citation as a message prints it, the standard named by the citation's own edition: a rule of
    /// ISO/IEC 1989 (its 2002, 2014 and 2023 editions) is preceded by <c>ISO </c>; a rule of American National Standard
    /// X3.23-1985 (<see cref="StandardName"/> at 85) or of its 1989 intrinsic-function amendment, ANSI X3.23a-1989, is printed bare in
    /// its edition form (<c>§1985:VII.2.7.3 SR1</c>, <c>§1989:A.2.2</c>), which names it: the 1985 text this compiler reads is ANSI's (specs/ANSI_COBOL_1985.md). The one place
    /// a message's citation takes its designation, so no message types <c>ISO</c> in front of a citation that can be 1985's.
    /// An empty citation stays empty.</summary>
    public static string Designated(string citation) =>
        citation.Length == 0 || citation.StartsWith("§1985:", StringComparison.Ordinal) || citation.StartsWith("§1989:", StringComparison.Ordinal)
            ? citation
            : "ISO " + citation;

    /// <summary>Every ISO edition this compiler targets, oldest first: the one list. <see cref="Validate"/>
    /// and every "was it so at an earlier edition?" walk read it, so a new edition is added in one place.</summary>
    public static ReadOnlySpan<int> All => [85, 2002, 2014, 2023];

    /// <summary>The editions strictly older than <paramref name="year"/>, oldest first.</summary>
    public static ReadOnlySpan<int> Before(int year)
    {
        var all = All;
        int n = 0;
        while (n < all.Length && all[n] < year) n++;
        return all[..n];
    }

    /// <summary>Whether the edition requires a SOURCE listing: COBOL-85 asks every compiler for "an
    /// output listing of the source program in reference format" (§1985:IV.7.1), so the CLI produces one by default there; the
    /// later editions leave the listing to the implementor (§2023:7.3.18.3), so it is produced on request. The CLI's default and
    /// its help text both read it.</summary>
    public bool RequiresSourceListing => Year < 2002;

    private static int Validate(int y)
    {
        foreach (int v in All) if (v == y) return y;
        throw new ArgumentOutOfRangeException(nameof(y), y, $"edition must be one of {string.Join("/", All.ToArray())}");
    }
}
