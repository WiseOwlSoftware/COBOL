// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Cst;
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
    /// <summary>The usage of the entry whose bound clause is <paramref name="clause"/>. The keyword is parsed ONCE per entry: ParseUsage carries
    /// the guards of the usages the edition or the implementation lacks (ISO §2023:13.18.60), and a second parse would duplicate their
    /// diagnostics.</summary>
    internal EntryUsage Resolve(Core.UsageClauseContext? clause, string where)
    {
        string? keyword = clause is null ? null : UsageKeyword(clause);
        var usage = PictureAnalyzer.ParseUsage(keyword, Edition, where);
        return new EntryUsage(clause, keyword, usage, DataDescriptionGates.UsageRefused(usage, Edition));
    }

    /// <summary>⛔ THE §2023:13.16.3 SR8 PICTURE-LESS SCREEN — ONE SET, ONE SITE. "The PICTURE clause shall not be
    /// specified … for an item whose usage is binary-char, binary-short, binary-long, binary-double,
    /// float-short, float-long, float-extended, index, message-tag, object reference, pointer,
    /// function-pointer, or program-pointer": the usage ALONE fixes such an item's representation, so a
    /// PICTURE beside it is a violation and Analyze must never classify the incoherent pair. Reported, and the item then binds from its usage.
    /// <para>The SET is <see cref="UsageFamilies.IsPictureless"/> — the SAME predicate UsageInheritancePass screens
    /// an INHERITED usage against (§2023:13.18.60.4 GR1 makes a group's clause the elementary item's clause), so
    /// the two spellings of one item cannot diverge. Each family keeps its own diagnostic code
    /// (<see cref="Sr8PicturelessVerdict"/>), and the message names the family the programmer actually wrote.</para>
    /// <para>True when the pair was refused here: the PICTURE describes one item and the usage another, so the refused entry describes neither
    /// (<see cref="DataItem.DescriptionRefused"/>); the rules about the USAGE clause itself, its placement among them, are asked of it as written
    /// (kb/Work PB9221).</para></summary>
    internal bool ScreenPictureless(EntryClauses clauses, EntryUsage usage)
    {
        if (clauses.PictureText is null || !UsageFamilies.IsPictureless(usage.Usage)) return false;
        clauses.PictureText = null;
        if (usage.Refused) return false;
        (DiagnosticDescriptor rule, string text) = Sr8PicturelessVerdict(Edition.Edition, usage.Usage);
        Edition.Error(rule, $"{clauses.Where}: {text}");
        return true;
    }

    /// <summary>A VALUE clause is prohibited on EVERY usage whose subject admits none —
    /// UsageFamilies.AdmitsNoValueLiteral (PicInfo.cs), THE ONE SET — §2023:13.16.3 SR10's classes index,
    /// message-tag, object and pointer, of which §2023:13.18.63.3 SR9 restates four by usage. The usage an elementary item ACQUIRES from its
    /// group (§2023:13.18.60.4 GR1) is screened against the same set by UsageInheritanceElementary, with the same diagnostic.
    /// <para>⛔ THE RULE HAS FOUR ARMS (index, message-tag, object, pointer), and the screen covers all four through the SET.
    /// Without an arm, <c>01 O USAGE OBJECT REFERENCE VALUE "X".</c> would compile, link and RUN CLEAN with the
    /// literal silently discarded, while <c>VALUE NULL</c> on an object reference or on a plain POINTER would reach the
    /// code generator and fail the whole compilation. Writing the SET rather than a longer <c>or</c>
    /// chain is what makes the next pointer-class usage screened on the day it is added.</para>
    /// <para>§2023:13.16.3 SR10 is a rule about the SUBJECT — "shall not be specified" — so it keys on the clause having been
    /// WRITTEN, not on a value having been read: an operand the literal-position screen refused (<c>VALUE NULL</c>,
    /// COBOL2576) leaves no value, and the subject's own violation is reported as well.</para></summary>
    internal void RefuseValueOnUsage(EntryClauses clauses, EntryUsage usage)
    {
        if (UsageFamilies.AdmitsNoValueLiteral(usage.Usage) && (clauses.Written & ~clauses.CompositionRefused & DataClauseKind.Value) != 0 && !usage.Refused)
        {
            Edition.Error(DiagnosticCatalog.ValueOnNonLiteralUsage, $"{clauses.Where}: the VALUE clause shall not be "
                + $"specified with USAGE {UsageFamilies.UsageWord(usage.Usage)} ({UsageFamilies.NoValueClauseRule(usage.Usage, Edition.Edition)})");
            clauses.RawValue = null;
            clauses.TableValues = null;
        }
    }

    /// <summary>⛔ THE THREE <c>TO</c> PHRASES of the §2023:13.18.60.2 general format — <c>POINTER [TO type-name-1]</c>,
    /// <c>PROGRAM-POINTER [TO program-prototype-name-1]</c>, <c>FUNCTION-POINTER TO function-prototype-name-1</c> — READ AND SCREENED HERE, once,
    /// off the ONE usage-clause node. §2023:13.18.60.4 GR25 ("If program-prototype-name-1 is specified, this data item is a
    /// restricted program-pointer") and GR26 ("A function-pointer shall contain only the predefined address
    /// NULL or the address of a function with the same signature as that identified by the specified
    /// function-prototype-name-1") differ only in which namespace the name is resolved in.
    /// <para>⛔ OPTIONALITY IS MEASURED, NOT ASSUMED (printed folio 503, rendered at 300 dpi): POINTER's and
    /// PROGRAM-POINTER's operands are BRACKETED and FUNCTION-POINTER's is NOT, so every function-pointer is
    /// restricted to a prototype and a bare <c>USAGE FUNCTION-POINTER.</c> is nonconforming — which is also why
    /// §2023:13.18.60.4 GR26's signature invariant always has a prototype to name.</para>
    /// <para>The OPERAND's presence decides, never the TO token's: TO is an optional word in all three phrases (not
    /// underlined on folio 503, §2023:5.2.3), so <c>USAGE POINTER T</c> restricts exactly as
    /// <c>USAGE POINTER TO T</c> does.</para></summary>
    internal void ReadRestriction(EntryClauses clauses, EntryUsage usage)
    {
        var word = usage.Clause?.usageKeyword();
        usage.RestrictedTypeName = word?.dataPointerUsage()?.cobolWord()?.GetText();
        usage.RestrictedPrototypeName =
            word?.functionPointerUsage()?.cobolWord()?.GetText() ?? word?.programPointerUsage()?.cobolWord()?.GetText();
        bool isFunctionPointer = usage.Usage is Usage.FunctionPointer;

        // (1) FUNCTION-POINTER's TO phrase is REQUIRED — the general format prints it unbracketed.
        if (isFunctionPointer && usage.RestrictedPrototypeName is null && !usage.Refused)
            Edition.Error(DiagnosticCatalog.PrototypePointerRestriction, $"{clauses.Where}: USAGE FUNCTION-POINTER "
                + "shall be followed by [TO] function-prototype-name — the operand is not bracketed in the general "
                + "format (ISO " + Edition.Edition.CiteFrom2014("§2014:13.18.60.1", "§2023:13.18.60.2") + "), and "
                + Edition.Edition.CiteRuleFrom2014("§2014:13.18.60.3 GR25", "§2023:13.18.60.4 GR26") + " takes every function-pointer's "
                + "signature restriction from it");
        if (!clauses.IsTypedef) RefuseRestrictionWithoutTypedef(clauses.Where, usage, isFunctionPointer);
        ScreenPrototypeScope(clauses.Where, usage, isFunctionPointer);
    }

    /// <summary>§2023:13.18.60.3 SR18 and SR19 — ONE sentence written twice, so ONE screen: "If {type-name-1 |
    /// program-prototype-name-1} is specified, the TYPEDEF clause shall be specified for the subject of the
    /// entry." A restricted data-pointer or a restricted program-pointer is therefore declared as a TYPE
    /// DECLARATION and referenced by a TYPE clause; <c>01 P USAGE POINTER TO T.</c> and
    /// <c>01 PP USAGE PROGRAM-POINTER TO PROTO.</c> are both nonconforming as written.
    /// <para>⛔ THERE IS NO FUNCTION-POINTER TWIN — measured: §2023:13.18.60.3 stops at SR21 and carries no
    /// function-prototype-name sentence, so <c>01 FP USAGE FUNCTION-POINTER TO FP-PROTO.</c> at level 1 is
    /// conforming exactly as SR14 allows. Enforcing a third arm here would reject legal source.</para></summary>
    private void RefuseRestrictionWithoutTypedef(string where, EntryUsage usage, bool isFunctionPointer)
    {
        if (usage.RestrictedTypeName is not null)
        {
            Edition.Error(DiagnosticCatalog.UsageClauseCompatibility, $"{where}: USAGE POINTER TO {usage.RestrictedTypeName} declares a "
                + "RESTRICTED data-pointer, and the TYPEDEF clause shall be specified for the subject of such an "
                + $"entry ({Edition.Edition.CiteRule("§2023:13.18.60.3 SR18", "§2023:13.18.60.3 SR18", y2002: "§2002:13.16.58.2 SR17", y2014: "§2014:13.18.60.2 SR18")}) — declare the restricted pointer as a type declaration and "
                + "reference it with a TYPE clause");
            usage.RestrictedTypeName = null;
        }
        if (usage.RestrictedPrototypeName is not null && !isFunctionPointer)
        {
            Edition.Error(DiagnosticCatalog.UsageClauseCompatibility, $"{where}: USAGE PROGRAM-POINTER TO "
                + $"{usage.RestrictedPrototypeName} declares a RESTRICTED program-pointer, and the TYPEDEF clause "
                + $"shall be specified for the subject of such an entry ({Edition.Edition.CiteRule("§2023:13.18.60.3 SR19", "§2023:13.18.60.3 SR19", y2002: "§2002:13.16.58.2 SR18", y2014: "§2014:13.18.60.2 SR19")}) — declare the "
                + "restricted pointer as a type declaration and reference it with a TYPE clause");
            usage.RestrictedPrototypeName = null;
        }
    }

    /// <summary>The prototype name's SCOPE — §2023:8.4.6.6 for a function-prototype-name ("either the user-function-name
    /// of the containing function definition or a function-prototype-name declared in the REPOSITORY
    /// paragraph") and §2023:8.4.6.8 for a program-prototype-name, which is the same sentence over the other
    /// namespace. A name in neither leg names no signature, so the GR25/GR26 restriction would be
    /// unverifiable. The containing-definition leg is the set the prototype tables read (<see cref="PrototypeNames.DeclaresPrototypeName"/>).</summary>
    private void ScreenPrototypeScope(string where, EntryUsage usage, bool isFunctionPointer)
    {
        if (usage.RestrictedPrototypeName is not null && !Symbols.Prototypes.DeclaresPrototypeName(usage.RestrictedPrototypeName, function: isFunctionPointer))
        {
            Edition.Error(DiagnosticCatalog.PrototypePointerRestriction, $"{where}: USAGE "
                + $"{(isFunctionPointer ? "FUNCTION" : "PROGRAM")}-POINTER TO {usage.RestrictedPrototypeName} — "
                + $"'{usage.RestrictedPrototypeName}' is not a {(isFunctionPointer ? "function" : "program")}-prototype-name "
                + $"in this source element's scope ({EditionInfo.Designated((isFunctionPointer ? "§2023:8.4.6.6" : "§2023:8.4.6.8"))}: it shall be "
                + $"either the {(isFunctionPointer ? "user-function-name of the containing function definition" : "program-name of a containing program definition")} "
                + "or a name declared in the REPOSITORY paragraph)");
            usage.RestrictedPrototypeName = null;
        }
    }

    /// <summary>The description a PICTURE-less entry takes from its USAGE clause, or null when the usage gives none: a group header, or an entry
    /// whose description <see cref="PendingOf"/> leaves to the completed forest.</summary>
    internal PicInfo? PictureOfUsage(EntryUsage usage) =>
        usage.Usage is Usage.Index ? PicInfo.IndexItem
        : usage.Usage is Usage.Pointer ? PicInfo.PointerItem(usage.RestrictedTypeName)
        : usage.Usage is Usage.ProgramPointer ? PicInfo.ProgramPointerItem(usage.RestrictedPrototypeName)   // §2023:13.18.60.4 GR24/GR25 (P10 Step 7)
            // USAGE FUNCTION-POINTER (§2023:13.18.60.4 GR26) — the ProgramPointer twin. The
            // restriction operand is MANDATORY in the general format, so a null here is the already-diagnosed
            // shape error; the recovery profile keeps the item in its own category rather than letting the
            // errored compile misclassify it as alphanumeric (which is what the PICTURE-less fall-through did).
        : usage.Usage is Usage.FunctionPointer ? PicInfo.FunctionPointerItem(usage.RestrictedPrototypeName ?? "")
            // USAGE MESSAGE-TAG (§2023:13.18.60.4 GR9) — the PICTURE-less message-tag carrier, the
            // FunctionPointerItem pattern (§2023:13.16.3 SR8 exempts message-tag from a PICTURE).
        : usage.Usage is Usage.MessageTag ? PicInfo.MessageTagItem()
        : usage.Usage is Usage.ObjectReference ? PicInfo.ObjectReferenceItem(usage.ObjectReference)
        : UsageFamilies.IsFixedWidthBinary(usage.Usage)
                ? PicInfo.BinaryItem(usage.Usage, signed: !usage.Phrases.Unsigned)
            // A PICTURE-less floating-point item (COMP-1/COMP-2/FLOAT-SHORT/-LONG/-EXTENDED + the 2014
            // FLOAT-BINARY-*/FLOAT-DECIMAL-* family, §2023:13.18.60.2, D16) — its value is a native float/double, never
            // scaled-integer (before this the chain fell to null → NRE). The processor-dependent non-support forms
            // (binary128/decimal, rejected COBOL1564) still synthesize a Pic so the errored compile does not NRE.
            // The item's effective endianness rides in, resolved by ONE null-coalesce over the two-level
            // derivation §2023:11.9.8.3 SR2/SR3 legislates: the ITEM's own endianness-phrase (§2023:13.18.60.2, captured
            // above) where it stated one, else the OPTIONS FLOAT-BINARY model of the source element the entry is
            // in (§2023:11.9.8; _d.Oo.EntryOptions: a METHOD's own model while its data division binds, else the unit's, bound at
            // the top of BindDeclarations before any entry), whose clause is implied only "for … any data
            // item … IN WHICH AN ENDIANNESS-PHRASE IS NOT SPECIFIED". FloatItem then applies GR19a/b ONCE, for
            // the standard binary float usages only.
        : usage.Usage is Usage.Float or Usage.Double or Usage.FloatShort or Usage.FloatLong or Usage.FloatExtended
                or Usage.FloatBinary32 or Usage.FloatBinary64 or Usage.FloatBinary128
                or Usage.FloatDecimal16 or Usage.FloatDecimal34
                ? PicInfo.FloatItem(usage.Usage, usage.Phrases.Endianness is FloatEndianness.Unspecified
                    ? _d.Oo.EntryOptions.FloatBinaryEndianness : usage.Phrases.Endianness)
        : null;

    /// <summary>What the completed forest has yet to decide about a PICTURE-less entry (<see cref="PicPending"/>).
    /// <para>A PICTURE-less USAGE NATIONAL/BIT entry is a GROUP header (legal — the usage sheds to subordinates,
    /// §2023:13.18.60.4 GR1) or an illegal picture-less elementary item (0881) — unknowable until the forest is
    /// complete: ResolveIndexItems adjudicates via this EXPLICIT mark.</para>
    /// <para>GROUP-USAGE (§2023:13.18.29.3 SR2/SR3; D20): "USAGE BIT / NATIONAL is implied for the subject of the entry.
    /// A USAGE clause shall not be explicitly specified for the subject" — the implied usage rides the SAME
    /// adjudication a group-level USAGE BIT / NATIONAL clause rides (§2023:13.18.60.4 GR1: the usage sheds to
    /// every subordinate leaf, checked and applied in ResolveIndexItems), so the two spellings share one walk.</para></summary>
    internal PicPending PendingOf(EntryClauses clauses, EntryUsage usage, PicInfo? pic)
    {
        var pending = pic is null && usage.Usage is Usage.National ? PicPending.NationalUsage
            : pic is null && usage.Usage is Usage.Bit ? PicPending.BitUsage
            : PicPending.None;
        if (clauses.GroupUsage is not GroupUsage.None)
        {
            if (usage.Keyword is not null)
                Edition.Error(DiagnosticCatalog.GroupUsageRule, $"{clauses.Where}: a USAGE clause shall not be explicitly "
                    + $"specified for the subject of a GROUP-USAGE {(clauses.GroupUsage is GroupUsage.Bit ? "BIT" : "NATIONAL")} "
                    + $"entry — the usage is implied by the GROUP-USAGE clause ({Edition.Edition.CiteRule("§2023:13.18.29.3", "§2023:13.18.29.3", y2002: "§2002:13.16.27.2", y2014: "§2014:13.18.29.2")} "
                    + $"{(clauses.GroupUsage is GroupUsage.Bit ? "SR2" : "SR3")})");
            else if (pic is not null)
                Edition.Error(DiagnosticCatalog.GroupUsageRule, $"{clauses.Where}: the GROUP-USAGE clause may be specified "
                    + "only if the subject of the entry is a group item — this entry has a PICTURE clause "
                    + "(ISO " + Edition.Edition.CiteFrom2002("§2002:13.16.27.2 SR1", "§2023:13.18.29.3 SR1", y2014: "§2014:13.18.29.2 SR1") + ")");
            else
                pending = clauses.GroupUsage is GroupUsage.Bit ? PicPending.BitUsage : PicPending.NationalUsage;
        }
        return pending;
    }

    /// <summary>ISO §2023:13.18.60.3 syntax rule 21: <i>"If MESSAGE-TAG is specified, no other usage clauses shall
    /// be specified in the data description entry."</i>
    /// <para>⛔ RAISED AS A SYNTAX RULE OF THE USAGE CLAUSE. Without this
    /// screen the rule would have no subject at all: <c>usageText</c> is overwritten by each successive USAGE
    /// clause, so <c>01 M USAGE MESSAGE-TAG USAGE DISPLAY PIC X(3).</c> would bind as a plain DISPLAY item and
    /// compile with NO diagnostic at every edition.</para>
    /// <para>The rule is one-directional and this screen is too: it fires when MESSAGE-TAG is among the
    /// entry's usage clauses AND there is more than one, whichever order they are written in, because SR21
    /// forbids "any other usage clauses" in the entry rather than any particular pairing.</para>
    /// <para>⚠ A repeated USAGE clause with NO message-tag arm (<c>USAGE DISPLAY USAGE BINARY</c>) is ALSO
    /// non-conforming — §2023:13.16.2 Format 1 prints <c>[ usage-clause ]</c> once — and is still accepted here,
    /// silently, with the last clause winning. That is a WIDER rule about clause repetition in a closed
    /// general format, not §2023:13.18.60.3 SR21, and it is registered as its own mechanism; this list is the
    /// structure it will be enforced from.</para>
    /// <para>The rule is COBOL-2023's: below it USAGE MESSAGE-TAG is a construct the edition lacks, so its introduction gate
    /// (COBOL0900) is its one report and no rule about it is asked (<see cref="DataDescriptionGates"/>, "the gate first and
    /// alone"); <see cref="BoundUsageClause"/> sees that the gate meets the clause.</para></summary>
    internal void CheckMessageTagExclusivity(
        Core.UsageClauseContext? firstUsage, List<Core.UsageClauseContext>? extraUsages, string entryWhere)
    {
        if (firstUsage is null || extraUsages is null) return;   // fewer than two clauses — nothing to exclude
        List<Core.UsageClauseContext> usageClauses = [firstUsage, .. extraUsages];
        var tag = usageClauses.FirstOrDefault(u => _d.CobolWords.Is(UsageKeyword(u), "MESSAGE-TAG"));
        if (tag is null || DataDescriptionGates.UsageRefused(Usage.MessageTag, Edition)) return;
        string others = string.Join(", ", usageClauses.Where(u => !ReferenceEquals(u, tag))
                                                      .Select(u => "USAGE " + UsageKeyword(u)));
        using var _ = Edition.At(tag);
        Edition.Error(DiagnosticCatalog.MessageTagUsageExclusive,
            $"{entryWhere}: the entry specifies USAGE MESSAGE-TAG and also {others} — \"If MESSAGE-TAG is "
            + "specified, no other usage clauses shall be specified in the data description entry\" "
            + "(ISO §2023:13.18.60.3 SR21). §2023:13.18.60.4 GR9 makes the class and category of a message-tag data "
            + "item message-tag, which no other usage clause can also be true of.");
    }

    /// <summary>The USAGE clause an entry binds: its one clause, or, of several (COBOL2423 refuses the repetition), the first whose
    /// usage the edition in force lacks, else the last. A clause of a usage a later edition introduced has to be the bound one: the
    /// introduction gate is reported from the bound description (<see cref="DataDescriptionGates.Of"/>), so any other choice would
    /// leave the programmer without it (<c>USAGE POINTER USAGE DISPLAY</c> at COBOL-85).</summary>
    internal Core.UsageClauseContext? BoundUsageClause(Core.UsageClauseContext? firstUsage, List<Core.UsageClauseContext>? extraUsages)
    {
        if (firstUsage is null || extraUsages is null) return firstUsage;
        return extraUsages.Prepend(firstUsage).FirstOrDefault(u =>
                PictureAnalyzer.UsageOfKeyword(UsageKeyword(u)) is { } usage && DataDescriptionGates.UsageRefused(usage, Edition))
            ?? extraUsages[^1];
    }

    /// <summary>Extract a usage clause's canonical keyword text by TOKEN inspection — never string-stripping.
    /// Both spellings (<c>[USAGE IS] usageKeyword</c> — the USAGE word is optional, ISO §2023:13.18.60.2, one grammar
    /// alternative) carry the keyword in the <c>usageKeyword</c> child, and the clause's
    /// optional phrases (<c>binarySign</c>, <c>noSignPhrase</c>, <c>floatFormatPhrase</c>) are its SIBLINGS, read
    /// by <see cref="ScreenUsagePhrases"/>, never part of the keyword. The historical
    /// <c>GetText()</c>-and-strip fallback GLUED the sign phrase into the keyword (bare <c>BINARY-CHAR
    /// SIGNED</c> → <c>"BINARY-CHARSIGNED"</c>, which then silently misbound to DISPLAY — the W2 loud-guard
    /// sweep), and even bare <c>DISPLAY</c> survived it only by accident. <c>USAGE OBJECT REFERENCE</c> (a rule,
    /// not one terminal) canonicalizes to <c>"OBJECT REFERENCE"</c> — its class-name operand is not part of the
    /// keyword.</summary>
    internal static string UsageKeyword(Core.UsageClauseContext usage)
    {
        if (usage.usageKeyword() is { } kw)
            return kw.objectReferenceUsage() is not null ? "OBJECT REFERENCE"
                // The pointer-to-prototype usages are RULES with an optional TO tail (§2023:13.18.60) — GetText()
                // would glue the prototype name into the keyword (the OBJECT REFERENCE precedent).
                : kw.programPointerUsage() is not null ? "PROGRAM-POINTER"
                : kw.functionPointerUsage() is not null ? "FUNCTION-POINTER"
                // USAGE POINTER [TO type-name] (§2023:13.18.60.2) is a RULE for the same reason: the restricted form's
                // type-name would otherwise glue into the keyword ("POINTERT") and reach ParseUsage's
                // internal-error arm.
                : kw.dataPointerUsage() is not null ? "POINTER"
                : kw.GetText();
        // Unreachable: `[USAGE IS] usageKeyword` is ONE alternative, so every spelling, bare
        // or prefixed, carries the usageKeyword node.
        return usage.GetChild(0).GetText();
    }

    /// <summary>Whether the general format prints <paramref name="phrase"/> after the usage <paramref name="clause"/> writes: the
    /// question of <see cref="ScreenUsagePhrases"/>, for the edition gate of the phrase, which asks it of the parse tree.</summary>
    internal static bool UsagePrints(Core.UsageClauseContext clause, UsagePhrase phrase) =>
        PictureAnalyzer.UsageOfKeyword(UsageKeyword(clause)) is { } usage && UsagePhraseRules.Of(phrase).Admits.Contains(usage);

    /// <summary>⛔ THE ONE READER OF A USAGE CLAUSE'S OPTIONAL PHRASES (ISO §2023:13.18.60.2).
    /// The grammar parses <c>binarySign? noSignPhrase? floatFormatPhrase*</c> after every usage word, so this
    /// method decides, for each phrase the clause carries, whether the usage's line of the general format prints
    /// it — by asking <see cref="UsagePhraseRules"/>, the one table of that fact — and refuses it by name when it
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
    /// single bracket, so the float phrases are also screened for REPEAT: §2023:5.2.6.4, "any single alternative may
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

        bool unsigned = clause.binarySign() is { } sign && Admitted(UsagePhrase.Sign)
            && sign.UNSIGNED() is not null;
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
            if (rule.Admits.Contains(usage)) return true;
            // An edition older than the phrase prints it on no usage, so its message sends the program to none (kb/Work PB7772).
            if (!ConstructRegistry.IsAvailable(Edition.Edition, rule.Construct))
            {
                Edition.Error(rule.Refusal, $"{entryWhere}: the USAGE clause of COBOL-{Edition.DialectLevel} has no {rule.Words} "
                    + $"({Edition.Edition.CiteRule("§1985:VI.5.14.2", "§2023:13.18.60.2", y2002: "§2002:13.16.58.1", y2014: "§2014:13.18.60.1")} general format); "
                    + $"it is a COBOL-{ConstructRegistry.Row(rule.Construct).IntroducedIn} introduction");
                return false;
            }
            Edition.Error(rule.Refusal, $"{entryWhere}: the {rule.Words} is written only with {rule.AdmittedOn}, "
                + $"not USAGE {usageText} ({Edition.Edition.CiteRuleFrom2002("§2002:13.16.58.1", "§2023:13.18.60.2", y2014: "§2014:13.18.60.1")} general format; "
                + $"{rule.Rule(Edition.Edition)})");
            return false;
        }

        void Repeated(string words) =>
            Edition.Error(DiagnosticCatalog.UsageFloatFormatPhraseRepeated, $"{entryWhere}: the {words} is "
                + $"specified more than once on this USAGE clause ({EditionInfo.Designated(Edition.Edition.ChoiceIndicatorRule)} — any single alternative may be "
                + "specified only once)");
    }

    /// <summary>ISO §2023:13.16.3 SR8's verdict on a PICTURE written beside a PICTURE-LESS usage: the diagnostic
    /// rule that usage family is refused under, and the message that names the family the programmer wrote.
    ///
    /// <para>⛔ ONE method for BOTH ways an item can acquire the usage — its own USAGE clause
    /// (<c>BindEntry</c>) and §2023:13.18.60.4 GR1 group inheritance (<c>UsageInheritanceElementary</c>). The two
    /// call sites differ only in WHOSE clause they name, never in the verdict, which is what GR1 requires: the
    /// two spellings describe one item. Guard every call with <see cref="UsageFamilies.IsPictureless"/> — the
    /// float family is a named arm and the fall-through throws, so a usage outside the set is a crash, never a wrong message.</para></summary>
    internal static (DiagnosticDescriptor Rule, string Text) Sr8PicturelessVerdict(EditionInfo edition, Usage usage) => usage switch
    {
        Usage.ObjectReference => (DiagnosticCatalog.PictureWithObjectReferenceUsage,
            $"PICTURE may not be specified with USAGE OBJECT REFERENCE ({edition.CiteRule("§2023:13.16.3 SR8", "§2023:13.16.3 SR8", y2002: "§2002:13.14.2 SR8", y2014: "§2014:13.16.2 SR8")} — an "
            + "object-reference item is picture-less)"),
        _ when UsageFamilies.IsFixedWidthBinary(usage) => (DiagnosticCatalog.PictureWithFixedWidthBinaryUsage,
            "PICTURE may not be specified with a fixed-width binary usage "
            + $"(BINARY-CHAR/-SHORT/-LONG/-DOUBLE) — the item is picture-less ({edition.CiteRule("§2023:13.16.3 SR8", "§2023:13.16.3 SR8", y2002: "§2002:13.14.2 SR8", y2014: "§2014:13.16.2 SR8")})"),
        Usage.ProgramPointer or Usage.FunctionPointer => (DiagnosticCatalog.UsageClauseCompatibility,
            $"PICTURE may not be specified with USAGE {UsageFamilies.UsageWord(usage)} — the item "
            + $"is picture-less ({edition.CiteRule("§2023:13.16.3 SR8", "§2023:13.16.3 SR8", y2002: "§2002:13.14.2 SR8", y2014: "§2014:13.16.2 SR8")})"),
        Usage.Pointer => (DiagnosticCatalog.UsageClauseCompatibility,
            "PICTURE may not be specified with USAGE POINTER — a data-pointer item is picture-less "
            + $"({edition.CiteRule("§2023:13.16.3 SR8", "§2023:13.16.3 SR8", y2002: "§2002:13.14.2 SR8", y2014: "§2014:13.16.2 SR8")})"),
        Usage.Index => (DiagnosticCatalog.UsageClauseCompatibility,
            "PICTURE may not be specified with USAGE INDEX — an index data item is picture-less, and "
            + "its content is an occurrence number rather than a pictured value ("
            + edition.CiteRule("§1985:VI.5.14.3 SR6; §1985:VI.5.9.3 SR5", "§2023:13.16.3 SR8; §2023:13.18.60.4 GR10",
                y2002: "§2002:13.14.2 SR8; §2002:13.16.58.3 GR9",
                y2014: "§2014:13.16.2 SR8; §2014:13.18.60.3 GR9") + ")"),
        // §2023:13.16.3 SR8 names message-tag in the same sentence as the float usages, so it reaches this screen on
        // BOTH paths (its own clause, and the usage a group hands down — §2023:13.18.60.4 GR1), and before this arm the
        // fall-through below told the programmer their message-tag item was floating-point.
        Usage.MessageTag => (DiagnosticCatalog.UsageClauseCompatibility,
            "PICTURE may not be specified with USAGE MESSAGE-TAG — a message-tag item is picture-less "
            + "(ISO §2023:13.16.3 SR8; §2023:13.18.60.4 GR9)"),
        // The float family is a NAMED arm and the fall-through refuses, so a picture-less usage added tomorrow
        // is a crash in the drift test that enumerates Usage, never a message naming the wrong family.
        Usage.Float or Usage.Double or Usage.FloatShort or Usage.FloatLong or Usage.FloatExtended
            or Usage.FloatBinary32 or Usage.FloatBinary64 or Usage.FloatBinary128
            or Usage.FloatDecimal16 or Usage.FloatDecimal34 => (DiagnosticCatalog.PictureWithFloatingPointUsage,
            "PICTURE may not be specified with a floating-point usage "
            + $"({edition.Choose("COMP-1/COMP-2", "COMP-1/COMP-2/FLOAT-SHORT/-LONG/-EXTENDED/FLOAT-BINARY-*/FLOAT-DECIMAL-*", y2002: "COMP-1/COMP-2/FLOAT-SHORT/-LONG/-EXTENDED", y2014: "COMP-1/COMP-2/FLOAT-SHORT/-LONG/-EXTENDED/FLOAT-BINARY-*/FLOAT-DECIMAL-*")}) — a "
            + $"floating-point item is picture-less ({edition.CiteRule("§2023:13.16.3 SR8", "§2023:13.16.3 SR8", y2002: "§2002:13.14.2 SR8", y2014: "§2014:13.16.2 SR8")}; {edition.Cite("§2023:13.18.60.2", "§2023:13.18.60.2", y2002: "§2002:13.16.58.1", y2014: "§2014:13.18.60.1")})"),
        _ => throw new ArgumentOutOfRangeException(nameof(usage), usage,
            "Sr8PicturelessVerdict was asked about a usage with no verdict of its own — guard the call with "
            + "UsageFamilies.IsPictureless and give the new picture-less usage an arm"),
    };
}
