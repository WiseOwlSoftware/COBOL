// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding.DataDescription;

using Core = CobolParserCore;

/// <summary>
/// The rules of the USAGE clause that one data description entry can answer alone (ISO §2023:13.18.60, §2023:13.16.3 SR8 and SR10): which
/// clause it binds, what may stand beside its usage, what the <c>TO</c> phrases name, and which optional phrases the usage prints. The rules
/// that ask the group the entry belongs to are the usage-inheritance pass's.
/// </summary>
internal sealed class UsageClauseRules(DataBinder host) : DataDescriptionPart(host)
{
    /// <summary>The usage of the entry whose bound clause is <paramref name="clause"/>. The keyword is parsed once per entry: ParseUsage carries
    /// the guards of the usages the edition or the implementation lacks (ISO §2023:13.18.60), and a second parse would duplicate their
    /// diagnostics.</summary>
    internal EntryUsage Resolve(Core.UsageClauseContext? clause, string where)
    {
        string? keyword = clause is null ? null : UsageKeyword(clause);
        var usage = UsageKeywords.ParseUsage(keyword, Edition, where);
        return new EntryUsage(clause, keyword, usage, !UsageKeywords.IsNonstandard(keyword) && DataDescriptionGates.UsageRefused(usage, Edition));
    }

    /// <summary>What COMP-X (an extension, <c>ExtensionIds.UsageCompX</c>) says with the PICTURE of its entry: as many bytes of binary, the most
    /// significant first, as the picture has X's, without a sign and with the whole range of the bytes, so BINARY-CHAR, BINARY-SHORT, BINARY-LONG or
    /// BINARY-DOUBLE UNSIGNED; or the binary item of a numeric picture, which has the bytes of BINARY where the picture has 1 to 4, 8, 9, 17 or 18
    /// digits (<see cref="CompXDigits"/>). A picture of another size is refused, and so is the clause in an entry without a picture. Any other usage
    /// is returned as it is.</summary>
    internal EntryUsage SizeCompX(EntryClauses clauses, EntryUsage usage)
    {
        if (!UsageKeywords.IsCompX(usage.Keyword)) return usage;
        if (clauses.PictureText is not { } picture)
        {
            Edition.Error(DiagnosticArms.UsageClauseCompatibility.CompXWithoutPicture, clauses.Where, usage.Keyword);
            return usage;
        }
        if (XCount(picture) is not { } bytes) return usage;
        Usage? sized = bytes switch { 1 => Usage.BinaryChar, 2 => Usage.BinaryShort, 4 => Usage.BinaryLong, 8 => Usage.BinaryDouble, _ => null };
        if (sized is null) Edition.Error(DiagnosticArms.UsageClauseCompatibility.CompXOfOtherSize, clauses.Where, usage.Keyword, picture, bytes);
        clauses.PictureText = null;   // the usage alone now describes the item
        return new EntryUsage(usage.Clause, usage.Keyword, sized ?? Usage.BinaryDouble, refused: false);
    }

    /// <summary>The description of a COMP-X item with a numeric PICTURE, screened for a size BINARY does not have.</summary>
    internal void CompXDigits(EntryClauses clauses, EntryUsage usage, PicInfo? pic)
    {
        if (!UsageKeywords.IsCompX(usage.Keyword) || usage.Usage is not Usage.Binary || pic is not { Category: PicCategory.Numeric, IsRecovery: false }) return;
        int bytes = pic.Digits switch { <= 2 => 1, <= 4 => 2, <= 7 => 3, <= 9 => 4, <= 12 => 5, <= 14 => 6, <= 16 => 7, <= 18 => 8, _ => 16 };
        if (bytes is not (1 or 2 or 4 or 8))
            Edition.Error(DiagnosticArms.UsageClauseCompatibility.CompXOfOtherSize, clauses.Where, usage.Keyword, clauses.PictureText, bytes);
    }

    /// <summary>The character positions of a PICTURE of X's alone (X, XX, X(4)), or null for any other.</summary>
    private static int? XCount(string picture)
    {
        int count = 0;
        for (int i = 0; i < picture.Length; i++)
        {
            if (picture[i] is not ('X' or 'x')) return null;
            count++;
            if (i + 1 >= picture.Length || picture[i + 1] != '(') continue;
            int close = picture.IndexOf(')', i);
            if (close < 0 || !int.TryParse(picture.AsSpan(i + 2, close - i - 2), System.Globalization.NumberStyles.None, System.Globalization.CultureInfo.InvariantCulture, out int times))
                return null;
            count += times - 1;
            i = close;
        }
        return count;
    }

    /// <summary>The §2023:13.16.3 SR8 picture-less screen: one set, one site. "The PICTURE clause shall not be
    /// specified … for an item whose usage is binary-char, binary-short, binary-long, binary-double,
    /// float-short, float-long, float-extended, index, message-tag, object reference, pointer,
    /// function-pointer, or program-pointer": the usage alone fixes such an item's representation, so a
    /// PICTURE beside it is a violation and Analyze must never classify the incoherent pair. Reported, and the item then binds from its usage.
    /// <para>The set is <see cref="UsageFamilies.IsPictureless"/>: the same predicate UsageInheritancePass screens
    /// an inherited usage against (§2023:13.18.60.4 GR1 makes a group's clause the elementary item's clause), so
    /// the two spellings of one item cannot diverge. Each family keeps its own diagnostic code
    /// (<see cref="Sr8PicturelessVerdict"/>), and the message names the family the programmer actually wrote.</para>
    /// <para>True when the pair was refused here: the PICTURE describes one item and the usage another, so the refused entry describes neither
    /// (<see cref="DataItem.DescriptionRefused"/>); the rules about the USAGE clause itself, its placement among them, are asked of it as written.</para></summary>
    internal bool ScreenPictureless(EntryClauses clauses, EntryUsage usage)
    {
        if (clauses.PictureText is null || !UsageFamilies.IsPictureless(usage.Usage)) return false;
        clauses.PictureText = null;
        if (usage.Refused) return false;
        Edition.Error(Sr8PicturelessVerdict(Edition.Edition, usage.Usage, clauses.Where));
        return true;
    }

    /// <summary>A VALUE clause is prohibited on every usage whose subject admits none,
    /// UsageFamilies.AdmitsNoValueLiteral (PicInfo.cs), the one set, §2023:13.16.3 SR10's classes index,
    /// message-tag, object and pointer, of which §2023:13.18.63.3 SR9 restates four by usage. The usage an elementary item acquires from its
    /// group (§2023:13.18.60.4 GR1) is screened against the same set by UsageInheritanceElementary, with the same diagnostic.
    /// <para>The rule has four arms (index, message-tag, object, pointer), and the screen covers all four through the set.
    /// Without an arm, <c>01 O USAGE OBJECT REFERENCE VALUE "X".</c> would compile, link and run clean with the
    /// literal silently discarded, while <c>VALUE NULL</c> on an object reference or on a plain POINTER would reach the
    /// code generator and fail the whole compilation. Using the set rather than an <c>or</c>
    /// chain means a new pointer-class usage is screened as soon as it joins the set.</para>
    /// <para>§2023:13.16.3 SR10 is a rule about the subject ("shall not be specified") so it keys on the clause having been
    /// written, not on a value having been read: an operand the literal-position screen refused (<c>VALUE NULL</c>,
    /// COBOL2576) leaves no value, and the subject's own violation is reported as well.</para></summary>
    internal void RefuseValueOnUsage(EntryClauses clauses, EntryUsage usage)
    {
        if (UsageFamilies.AdmitsNoValueLiteral(usage.Usage) && (clauses.Written & ~clauses.CompositionRefused & DataClauseKind.Value) != 0 && !usage.Refused)
        {
            Edition.Error(DiagnosticArms.ValueOnNonLiteralUsage.ValueClauseNotSpecifiedUsage, clauses.Where,
                UsageFamilies.UsageWord(usage.Usage), UsageFamilies.NoValueClauseRule(usage.Usage, Edition.Edition));
            clauses.RawValue = null;
            clauses.TableValues = null;
        }
    }

    /// <summary>The three <c>TO</c> phrases of the §2023:13.18.60.2 general format (<c>POINTER [TO type-name-1]</c>,
    /// <c>PROGRAM-POINTER [TO program-prototype-name-1]</c>, <c>FUNCTION-POINTER TO function-prototype-name-1</c>) READ and screened here, once,
    /// off the one usage-clause node. §2023:13.18.60.4 GR25 ("If program-prototype-name-1 is specified, this data item is a
    /// restricted program-pointer") and GR26 ("A function-pointer shall contain only the predefined address
    /// NULL or the address of a function with the same signature as that identified by the specified
    /// function-prototype-name-1") differ only in which namespace the name is resolved in.
    /// <para>Optionality follows the printed general format (folio 503): POINTER's and
    /// PROGRAM-POINTER's operands are bracketed and FUNCTION-POINTER's is not, so every function-pointer is
    /// restricted to a prototype and a bare <c>USAGE FUNCTION-POINTER.</c> is nonconforming, which is also why
    /// §2023:13.18.60.4 GR26's signature invariant always has a prototype to name.</para>
    /// <para>The operand's presence decides, never the TO token's: TO is an optional word in all three phrases (not
    /// underlined on folio 503, §2023:5.2.3), so <c>USAGE POINTER T</c> restricts exactly as
    /// <c>USAGE POINTER TO T</c> does.</para></summary>
    internal void ReadRestriction(EntryClauses clauses, EntryUsage usage)
    {
        var word = usage.Clause?.usageKeyword();
        usage.RestrictedTypeName = word?.dataPointerUsage()?.cobolWord()?.GetText();
        usage.RestrictedPrototypeName =
            word?.functionPointerUsage()?.cobolWord()?.GetText() ?? word?.programPointerUsage()?.cobolWord()?.GetText();
        bool isFunctionPointer = usage.Usage is Usage.FunctionPointer;

        // (1) FUNCTION-POINTER's TO phrase is REQUIRED: the general format prints it unbracketed.
        if (isFunctionPointer && usage.RestrictedPrototypeName is null && !usage.Refused)
            Edition.Error(DiagnosticArms.PrototypePointerRestriction.UsageFunctionPointerFollowedFunctionPrototype, clauses.Where);
        if (!clauses.IsTypedef) RefuseRestrictionWithoutTypedef(clauses.Where, usage, isFunctionPointer);
        ScreenPrototypeScope(clauses.Where, usage, isFunctionPointer);
    }

    /// <summary>§2023:13.18.60.3 SR18 and SR19: one sentence written twice, so one screen: "If {type-name-1 |
    /// program-prototype-name-1} is specified, the TYPEDEF clause shall be specified for the subject of the
    /// entry." A restricted data-pointer or a restricted program-pointer is therefore declared as a TYPE
    /// declaration and referenced by a TYPE clause; <c>01 P USAGE POINTER TO T.</c> and
    /// <c>01 PP USAGE PROGRAM-POINTER TO PROTO.</c> are both nonconforming as written.
    /// <para>There is no FUNCTION-POINTER twin: §2023:13.18.60.3 stops at SR21 and carries no
    /// function-prototype-name sentence, so <c>01 FP USAGE FUNCTION-POINTER TO FP-PROTO.</c> at level 1 is
    /// conforming exactly as SR14 allows. Enforcing a third arm here would reject legal source.</para></summary>
    private void RefuseRestrictionWithoutTypedef(string where, EntryUsage usage, bool isFunctionPointer)
    {
        if (usage.RestrictedTypeName is not null)
        {
            Edition.Error(DiagnosticArms.UsageClauseCompatibility.UsagePointerDeclaresRestrictedDataPointer, where,
                usage.RestrictedTypeName);
            usage.RestrictedTypeName = null;
        }
        if (usage.RestrictedPrototypeName is not null && !isFunctionPointer)
        {
            Edition.Error(DiagnosticArms.UsageClauseCompatibility.UsageProgramPointerDeclaresRestrictedProgram, where,
                usage.RestrictedPrototypeName);
            usage.RestrictedPrototypeName = null;
        }
    }

    /// <summary>The prototype name's scope: §2023:8.4.6.6 for a function-prototype-name ("either the user-function-name
    /// of the containing function definition or a function-prototype-name declared in the REPOSITORY
    /// paragraph") and §2023:8.4.6.8 for a program-prototype-name, which is the same sentence over the other
    /// namespace. A name in neither leg names no signature, so the GR25/GR26 restriction would be
    /// unverifiable. The containing-definition leg is the set the prototype tables read (<see cref="PrototypeNames.DeclaresPrototypeName"/>).</summary>
    private void ScreenPrototypeScope(string where, EntryUsage usage, bool isFunctionPointer)
    {
        if (usage.RestrictedPrototypeName is not null && !Symbols.Prototypes.DeclaresPrototypeName(usage.RestrictedPrototypeName, function: isFunctionPointer))
        {
            Edition.Error(DiagnosticArms.PrototypePointerRestriction.UsagePointerNotPrototypeNameSource, where,
                isFunctionPointer ? "FUNCTION" : "PROGRAM", usage.RestrictedPrototypeName, isFunctionPointer ? "function" : "program",
                EditionInfo.Designated((isFunctionPointer ? "§2023:8.4.6.6" : "§2023:8.4.6.8")),
                isFunctionPointer ? "user-function-name of the containing function definition" : "program-name of a containing program definition");
            usage.RestrictedPrototypeName = null;
        }
    }

    /// <summary>The description a PICTURE-less entry takes from its USAGE clause, or null when the usage gives none: a group header, or an entry
    /// whose description <see cref="PendingOf"/> leaves to the completed forest.</summary>
    internal PicInfo? PictureOfUsage(EntryUsage usage) =>
        usage.Usage is Usage.Index ? PicInfo.IndexItem
        : usage.Usage is Usage.Binary && UsageKeywords.IsCompX(usage.Keyword) ? PicInfo.Recovery()   // refused by SizeCompX: no second report of the missing PICTURE
        : usage.Usage is Usage.Pointer ? PicInfo.PointerItem(usage.RestrictedTypeName)
        : usage.Usage is Usage.ProgramPointer ? PicInfo.ProgramPointerItem(usage.RestrictedPrototypeName)   // §2023:13.18.60.4 GR24/GR25
            // USAGE FUNCTION-POINTER (§2023:13.18.60.4 GR26): the ProgramPointer twin. The
            // restriction operand is mandatory in the general format, so a null here is the already-diagnosed
            // shape error (COBOL1958): the refused description keeps the item in its own category, where a null
            // description would let the failed compile classify it as alphanumeric, and each reference to it is silent.
        : usage.Usage is Usage.FunctionPointer
                ? usage.RestrictedPrototypeName is { } prototype ? PicInfo.FunctionPointerItem(prototype) : PicInfo.NotProvided(PicInfo.FunctionPointerItem(""))
            // USAGE MESSAGE-TAG (§2023:13.18.60.4 GR9): the PICTURE-less message-tag carrier, the
            // FunctionPointerItem pattern (§2023:13.16.3 SR8 exempts message-tag from a PICTURE).
        : usage.Usage is Usage.MessageTag ? PicInfo.MessageTagItem()
        : usage.Usage is Usage.ObjectReference ? PicInfo.ObjectReferenceItem(usage.ObjectReference)
        : UsageFamilies.IsFixedWidthBinary(usage.Usage)
                ? PicInfo.BinaryItem(usage.Usage, signed: !usage.Phrases.Unsigned)
            // A PICTURE-less floating-point item (COMP-1/COMP-2/FLOAT-SHORT/-long/-extended + the 2014
            // FLOAT-BINARY-*/FLOAT-DECIMAL-* family, §2023:13.18.60.2): its value is a native float/double, never
            // a scaled integer. The processor-dependent non-support forms
            // (binary128/decimal, rejected COBOL1564) still synthesize a Pic so the failed compile has no null description.
            // The item's effective endianness rides in, resolved by one null-coalesce over the two-level
            // derivation §2023:11.9.8.3 SR2/SR3 legislates: the item's own endianness-phrase (§2023:13.18.60.2, captured
            // above) where it stated one, else the OPTIONS FLOAT-BINARY model of the source element the entry is
            // in (§2023:11.9.8; _d.Oo.EntryOptions: a METHOD's own model while its data division binds, else the unit's, bound at
            // the top of BindDeclarations before any entry), whose clause is implied only "for … any data
            // item … in which an endianness-phrase is not specified". FloatItem then applies GR19a/b once, for
            // the standard binary float usages only.
        : usage.Usage is Usage.Float or Usage.Double or Usage.FloatShort or Usage.FloatLong or Usage.FloatExtended
                or Usage.FloatBinary32 or Usage.FloatBinary64 or Usage.FloatBinary128
                or Usage.FloatDecimal16 or Usage.FloatDecimal34
                ? PicInfo.FloatItem(usage.Usage, usage.Phrases.Endianness is FloatEndianness.Unspecified
                    ? _d.Oo.EntryOptions.FloatBinaryEndianness : usage.Phrases.Endianness)
        : null;

    /// <summary>What the completed forest has yet to decide about a PICTURE-less entry (<see cref="PicPending"/>).
    /// <para>A PICTURE-less USAGE NATIONAL/BIT entry is a GROUP header (legal, the usage sheds to subordinates,
    /// §2023:13.18.60.4 GR1) or an illegal picture-less elementary item (0881), unknowable until the forest is
    /// complete: UsageInheritancePass adjudicates via this explicit mark.</para>
    /// <para>GROUP-USAGE (§2023:13.18.29.3 SR2/SR3): "USAGE BIT / NATIONAL is implied for the subject of the entry.
    /// A USAGE clause shall not be explicitly specified for the subject", the implied usage is adjudicated the same way
    /// as a group-level USAGE BIT / NATIONAL clause (§2023:13.18.60.4 GR1: the usage passes to
    /// every subordinate elementary item, checked and applied by UsageInheritancePass), so the two spellings share one walk.</para></summary>
    internal PicPending PendingOf(EntryClauses clauses, EntryUsage usage, PicInfo? pic)
    {
        var pending = pic is null && usage.Usage is Usage.National ? PicPending.NationalUsage
            : pic is null && usage.Usage is Usage.Bit ? PicPending.BitUsage
            : PicPending.None;
        if (clauses.GroupUsage is not GroupUsage.None)
        {
            if (usage.Keyword is not null)
                Edition.Error(DiagnosticArms.GroupUsageRule.UsageClauseNotExplicitlySpecifiedSubject, clauses.Where,
                    clauses.GroupUsage is GroupUsage.Bit ? "BIT" : "NATIONAL", clauses.GroupUsage is GroupUsage.Bit ? "SR2" : "SR3");
            else if (pic is not null)
                Edition.Error(DiagnosticArms.GroupUsageRule.GroupUsageClauseMaySpecifiedOnly, clauses.Where);
            else
                pending = clauses.GroupUsage is GroupUsage.Bit ? PicPending.BitUsage : PicPending.NationalUsage;
        }
        return pending;
    }

    /// <summary>ISO §2023:13.18.60.3 syntax rule 21: <i>"If MESSAGE-TAG is specified, no other usage clauses shall
    /// be specified in the data description entry."</i>
    /// <para>The entry binds only one of its USAGE clauses (<see cref="BoundUsageClause"/>), so this screen reads all
    /// of them: <c>01 M USAGE MESSAGE-TAG USAGE DISPLAY PIC X(3).</c> would otherwise bind as a plain DISPLAY item
    /// with this rule never asked.</para>
    /// <para>The rule is one-directional and this screen is too: it fires when MESSAGE-TAG is among the
    /// entry's usage clauses AND there is more than one, whichever order they are written in, because SR21
    /// forbids "any other usage clauses" in the entry rather than any particular pairing.</para>
    /// <para>A repeated USAGE clause with no message-tag arm (<c>USAGE DISPLAY USAGE BINARY</c>) is also
    /// non-conforming (§2023:13.16.2 Format 1 prints <c>[ usage-clause ]</c> once). That is the wider rule about clause
    /// repetition in a closed general format, not §2023:13.18.60.3 SR21, and <c>ClosedFormatPass</c> refuses it
    /// (COBOL2423).</para>
    /// <para>The rule is COBOL-2023's: below it USAGE MESSAGE-TAG is a construct the edition lacks, so its introduction gate
    /// (COBOL0900) is its one report and no rule about it is asked (<see cref="DataDescriptionGates"/>, "the gate first and
    /// alone"); <see cref="BoundUsageClause"/> sees that the gate meets the clause.</para></summary>
    internal void CheckMessageTagExclusivity(
        Core.UsageClauseContext? firstUsage, List<Core.UsageClauseContext>? extraUsages, string entryWhere)
    {
        if (firstUsage is null || extraUsages is null) return;   // fewer than two clauses: nothing to exclude
        List<Core.UsageClauseContext> usageClauses = [firstUsage, .. extraUsages];
        var tag = usageClauses.FirstOrDefault(u => _d.CobolWords.Is(UsageKeyword(u), "MESSAGE-TAG"));
        if (tag is null || DataDescriptionGates.UsageRefused(Usage.MessageTag, Edition)) return;
        string others = string.Join(", ", usageClauses.Where(u => !ReferenceEquals(u, tag))
                                                      .Select(u => "USAGE " + UsageKeyword(u)));
        using var _ = Edition.At(tag);
        Edition.Error(DiagnosticArms.MessageTagUsageExclusive.EntrySpecifiesUsageMessageTagAlso, entryWhere, others);
    }

    /// <summary>The USAGE clause an entry binds: its one clause, or, of several (COBOL2423 refuses the repetition), the first whose
    /// usage the edition in force lacks, else the last. A clause of a usage a later edition introduced has to be the bound one: the
    /// introduction gate is reported from the bound description (<see cref="DataDescriptionGates.Of(DataItem)"/>), so any other choice would
    /// leave the programmer without it (<c>USAGE POINTER USAGE DISPLAY</c> at COBOL-85).</summary>
    internal Core.UsageClauseContext? BoundUsageClause(Core.UsageClauseContext? firstUsage, List<Core.UsageClauseContext>? extraUsages)
    {
        if (firstUsage is null || extraUsages is null) return firstUsage;
        return extraUsages.Prepend(firstUsage).FirstOrDefault(u =>
                !UsageKeywords.IsNonstandard(UsageKeyword(u)) && UsageKeywords.UsageOfKeyword(UsageKeyword(u)) is { } usage
                && DataDescriptionGates.UsageRefused(usage, Edition))
            ?? extraUsages[^1];
    }

    /// <summary>Extract a usage clause's canonical keyword text by TOKEN inspection, never string-stripping.
    /// Both spellings (<c>[USAGE IS] usageKeyword</c>, the USAGE word is optional, ISO §2023:13.18.60.2, one grammar
    /// alternative) carry the keyword in the <c>usageKeyword</c> child, and the clause's
    /// optional phrases (<c>binarySign</c>, <c>noSignPhrase</c>, <c>floatFormatPhrase</c>) are its siblings, read
    /// by <see cref="ScreenUsagePhrases"/>, never part of the keyword. (Taking the clause's <c>GetText()</c> would
    /// glue a sign phrase into the keyword: <c>BINARY-CHAR SIGNED</c> would read as <c>"BINARY-CHARSIGNED"</c>.)
    /// <c>USAGE OBJECT REFERENCE</c> (a rule, not one terminal) canonicalizes to <c>"OBJECT REFERENCE"</c>: its
    /// class-name operand is not part of the keyword.</summary>
    internal static string UsageKeyword(Core.UsageClauseContext usage)
    {
        if (usage.usageKeyword() is { } kw)
            return kw.objectReferenceUsage() is not null ? "OBJECT REFERENCE"
                // The pointer-to-prototype usages are RULES with an optional TO tail (§2023:13.18.60): GetText()
                // would glue the prototype name into the keyword (the OBJECT REFERENCE precedent).
                : kw.programPointerUsage() is not null ? "PROGRAM-POINTER"
                : kw.functionPointerUsage() is not null ? "FUNCTION-POINTER"
                // USAGE POINTER [TO type-name] (§2023:13.18.60.2) is a rule for the same reason: the restricted form's
                // type-name would otherwise glue into the keyword ("POINTERT") and reach ParseUsage's
                // internal-error arm.
                : kw.dataPointerUsage() is not null ? "POINTER"
                : kw.GetText();
        // Unreachable: `[USAGE IS] usageKeyword` is one alternative, so every spelling, bare
        // or prefixed, carries the usageKeyword node.
        return usage.GetChild(0).GetText();
    }

    /// <summary>Whether the general format prints <paramref name="phrase"/> after the usage <paramref name="clause"/> writes: the
    /// question of <see cref="ScreenUsagePhrases"/>, for the edition gate of the phrase, which asks it of the parse tree.</summary>
    internal static bool UsagePrints(Core.UsageClauseContext clause, UsagePhrase phrase) =>
        UsageKeywords.UsageOfKeyword(UsageKeyword(clause)) is { } usage && UsagePhraseRules.Of(phrase).Admits.Contains(usage);

    /// <summary>The one reader of a USAGE clause's optional phrases (ISO §2023:13.18.60.2).
    /// The grammar parses <c>binarySign? noSignPhrase? floatFormatPhrase*</c> after every usage word, so this
    /// method decides, for each phrase the clause carries, whether the usage's line of the general format prints
    /// it (by asking <see cref="UsagePhraseRules"/>, the one table of that fact) and refuses it by name when it
    /// does not. It runs where the entry's usage is resolved and before anything reads a phrase, and it runs
    /// whether or not the entry turns out to be a group, because which usage a phrase may follow is a fact about
    /// the written clause.
    /// <para>It is asked at every grammar host of <c>usageClause</c> the binder accepts: a data description entry
    /// (<c>BindEntry</c>) and a report group description entry (<c>DescribeReportItem</c>), whose USAGE clause
    /// §2023:13.15.4 GR2 makes "the same clauses as those that are described under the general format for a data
    /// description entry". The third host, a screen description entry, has the rule of its own section
    /// (§2023:13.18.60.3 SR17: DISPLAY or NATIONAL only, <c>ScreenSectionBinder</c>). <c>UsageClausePhraseDriftTests</c> reads every host out of the
    /// grammar and probes each, so a fourth cannot ship unscreened.</para>
    /// <para>The FLOAT-DECIMAL-16/-34 tail is a bracketed choice-indicator group, and the FLOAT-BINARY-* tail a
    /// single bracket, so the float phrases are also screened for repeat: §2023:5.2.6.4, "any single alternative may
    /// be specified only once" (COBOL1718). The same clause makes their order free ("The alternatives may be
    /// specified in any order"), which the grammar's <c>floatFormatPhrase*</c> already is. A phrase on
    /// FLOAT-BINARY-128 / FLOAT-DECIMAL-16 / -34 is applicable even though those usages are documented
    /// non-support (COBOL1564), so the refusal a user sees names the non-support.</para></summary>
    /// <param name="clause">The entry's USAGE clause, or <see langword="null"/> when it wrote none.</param>
    /// <param name="usage">The clause's resolved usage.</param>
    /// <param name="usageText">The usage word as written, for the diagnostic.</param>
    /// <param name="entryWhere">The entry, for the diagnostic.</param>
    internal UsageClausePhrases ScreenUsagePhrases(Core.UsageClauseContext? clause, Usage usage, string? usageText,
        string entryWhere)
    {
        if (clause is null) return default;

        bool? signedByWord = UsageKeywords.SignedByWord(usageText);
        bool unsigned = clause.binarySign() is { } sign && Admitted(UsagePhrase.Sign)
            && sign.UNSIGNED() is not null || signedByWord is false && UsageFamilies.IsFixedWidthBinary(usage);
        bool noSign = clause.noSignPhrase() is not null && Admitted(UsagePhrase.NoSign);

        FloatEndianness endianness = FloatEndianness.Unspecified;
        FloatEncoding encoding = FloatEncoding.Unspecified;
        foreach (var phrase in clause.floatFormatPhrase())
        {
            if (phrase.endiannessPhrase() is { } ep)
            {
                if (endianness is not FloatEndianness.Unspecified) Repeated("endianness-phrase");
                endianness = FloatFormatPhrase.Endianness(ep);
            }
            else if (phrase.encodingPhrase() is { } enc)
            {
                if (encoding is not FloatEncoding.Unspecified) Repeated("encoding-phrase");
                encoding = FloatFormatPhrase.Encoding(enc);
            }
        }
        if (endianness is not FloatEndianness.Unspecified && !Admitted(UsagePhrase.Endianness))
            endianness = FloatEndianness.Unspecified;
        if (encoding is not FloatEncoding.Unspecified && !Admitted(UsagePhrase.Encoding))
            encoding = FloatEncoding.Unspecified;

        return new UsageClausePhrases(unsigned, noSign, endianness, encoding);

        bool Admitted(UsagePhrase written)
        {
            var rule = UsagePhraseRules.Of(written);
            if (rule.Admits.Contains(usage) && !(written is UsagePhrase.Sign && signedByWord is not null)) return true;
            // An edition older than the phrase prints it on no usage, so its message sends the program to none.
            if (!ConstructRegistry.IsAvailable(Edition.Edition, rule.Construct))
            {
                Edition.Error(DiagnosticArms.UsageSignPhraseScope.UsageClauseCobolNoGeneralFormat.For(rule.Refusal), entryWhere,
                    Edition.DialectLevel, rule.Words, ConstructRegistry.Row(rule.Construct).IntroducedIn);
                return false;
            }
            Edition.Error(DiagnosticArms.UsageSignPhraseScope.WrittenOnlyNotUsageGeneralFormat.For(rule.Refusal), entryWhere, rule.Words,
                rule.AdmittedOn, usageText, rule.Rule(Edition.Edition));
            return false;
        }

        void Repeated(string words) =>
            Edition.Error(DiagnosticArms.UsageFloatFormatPhraseRepeated.SpecifiedMoreThanOnceUsageClause, entryWhere, words,
            EditionInfo.Designated(Edition.Edition.ChoiceIndicatorRule));
    }

    /// <summary>ISO §2023:13.16.3 SR8's verdict on a PICTURE written beside a picture-less usage: the diagnostic
    /// rule that usage family is refused under, and the message that names the family the programmer wrote.
    ///
    /// <para>One method for both ways an item can acquire the usage: its own USAGE clause
    /// (<c>BindEntry</c>) and §2023:13.18.60.4 GR1 group inheritance (<c>UsageInheritanceElementary</c>). The two
    /// call sites differ only in whose clause they name, never in the verdict, which is what GR1 requires: the
    /// two spellings describe one item. Guard every call with <see cref="UsageFamilies.IsPictureless"/>: the
    /// float family is a named arm and the fall-through throws, so a usage outside the set is a crash, never a wrong message.</para></summary>
    internal static DiagnosticMessage Sr8PicturelessVerdict(EditionInfo edition, Usage usage, string where, string origin = "") => usage switch
    {
        Usage.ObjectReference => DiagnosticArms.PictureWithObjectReferenceUsage.PictureMayNotSpecifiedUsageObject.With(where, origin),
        _ when UsageFamilies.IsFixedWidthBinary(usage) => DiagnosticArms.PictureWithFixedWidthBinaryUsage.PictureMayNotSpecifiedFixedWidth.With(where,
        origin),
        Usage.ProgramPointer or Usage.FunctionPointer => DiagnosticArms.UsageClauseCompatibility.PictureMayNotSpecifiedUsageItem.With(where,
        UsageFamilies.UsageWord(usage), origin),
        Usage.Pointer => DiagnosticArms.UsageClauseCompatibility.PictureMayNotSpecifiedUsagePointer.With(where, origin),
        Usage.Index => DiagnosticArms.UsageClauseCompatibility.PictureMayNotSpecifiedUsageIndex.With(where, origin),
        // §2023:13.16.3 SR8 names message-tag in the same sentence as the float usages, so it reaches this screen on
        // both paths (its own clause, and the usage a group hands down, §2023:13.18.60.4 GR1) and needs its own arm.
        Usage.MessageTag => DiagnosticArms.UsageClauseCompatibility.PictureMayNotSpecifiedUsageMessage.With(where, origin),
        // The float family is a named arm and the fall-through throws, so a new picture-less usage with no arm
        // is a crash, never a message naming the wrong family.
        Usage.Float or Usage.Double or Usage.FloatShort or Usage.FloatLong or Usage.FloatExtended
            or Usage.FloatBinary32 or Usage.FloatBinary64 or Usage.FloatBinary128
            or Usage.FloatDecimal16 or Usage.FloatDecimal34 => DiagnosticArms.PictureWithFloatingPointUsage.PictureMayNotSpecifiedFloatingPoint.With(where,
        origin),
        _ => throw new ArgumentOutOfRangeException(nameof(usage), usage,
            "Sr8PicturelessVerdict was asked about a usage with no verdict of its own — guard the call with "
            + "UsageFamilies.IsPictureless and give the new picture-less usage an arm"),
    };
}
