// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

/// <summary>How one activation names itself in the argument-conformance diagnostics, and which descriptors and
/// importing rules it reports under. The RULES are shared (<see cref="ParameterConformance"/>); only the syntax
/// rule that imports them differs between the activating statements.</summary>
/// <param name="Callee">The activation as the message names it — <c>CALL … AS NESTED</c>,
/// <c>CALL … program-prototype 'P'</c>, <c>FUNCTION F</c>.</param>
/// <param name="ImportingRule">The syntax rule that makes §2023:14.8.2 apply to this activation, as the edition in force numbers it
/// (<see cref="CallSyntaxRules.Clause"/>) — §2023:14.9.4.3 SR25 for a
/// Format-2 CALL, §2023:8.4.3.2.3 SR13 for a function-identifier.</param>
/// <param name="Conformance">The descriptor a §2023:14.8.2 non-conformance reports under.</param>
internal sealed record ActivationSite(string Callee, string ImportingRule, DiagnosticDescriptor Conformance);

/// <summary>The storage-section rule a CALL or INVOKE operand is screened against, as ONE value: the clause the message
/// cites and the section list that clause states. The two are never chosen by independent edition tests;
/// a caller cannot pass one edition's clause with the other's list, because the list comes from the factory
/// that made the rule.</summary>
/// <param name="Clause">The edition-qualified rule the message cites.</param>
/// <param name="Sections">The sections that rule names, as the message states them.</param>
internal readonly record struct StorageSectionRule(string Clause, string Sections)
{
    /// <summary>The rule as the edition in force numbers it, with the section list THAT edition's rule states
    /// (a diagnostic cites the rule of the edition the program is compiled under). The lists differ by edition:
    /// <list type="bullet">
    /// <item>COBOL-85: "a data item defined in the File, Working-Storage, Communication, or Linkage Section" (§1985:X.5.2.3 SR3;
    /// no Local-Storage Section);</item>
    /// <item>COBOL-2002: "the file, working-storage, local-storage, linkage, or communication section" (§2002:14.8.4.2 SR3 and SR7,
    /// §2002:14.8.22.2 SR9 and SR11);</item>
    /// <item>from COBOL-2014: "the file, working-storage, local-storage, or linkage section" (§2014:14.9.4.2 SR3, §2023:14.9.4.3 SR3),
    /// the communication section being gone.</item>
    /// </list></summary>
    /// <param name="edition">The edition in force.</param>
    /// <param name="y1985">The 1985 rule (the CALL's §1985:X.5.2.3 SR3; a statement 1985 lacks passes its 2002 rule).</param>
    /// <param name="y2002">The 2002 rule.</param>
    /// <param name="y2014">The 2014 rule.</param>
    /// <param name="y2023">The 2023 rule.</param>
    internal static StorageSectionRule For(EditionInfo edition, string y1985, string y2002, string y2014, string y2023) =>
        new(edition.Cite(y1985, y2023, y2002, y2014), edition.Cite(
            "a data item defined in the file, working-storage, communication, or linkage section",
            ModernSections, y2002: "a data item defined in the file, working-storage, local-storage, linkage, or communication section",
            y2014: ModernSections));

    /// <summary>A CALL USING operand, identifier-2: §1985:X.5.2.3 SR3, §2002:14.8.4.2 SR3, §2014:14.9.4.2 SR3, §2023:14.9.4.3 SR3.</summary>
    internal static StorageSectionRule CallUsing(EditionInfo edition) =>
        For(edition, "§1985:X.5.2.3 SR3", "§2002:14.8.4.2 SR3", "§2014:14.9.4.2 SR3", "§2023:14.9.4.3 SR3");

    /// <summary>The CALL RETURNING item, identifier-3 (COBOL-85's CALL has no RETURNING phrase): §2002:14.8.4.2 SR7,
    /// §2014:14.9.4.2 SR7, §2023:14.9.4.3 SR7.</summary>
    internal static StorageSectionRule CallReturning(EditionInfo edition) =>
        For(edition, "§2002:14.8.4.2 SR7", "§2002:14.8.4.2 SR7", "§2014:14.9.4.2 SR7", "§2023:14.9.4.3 SR7");

    /// <summary>An INVOKE USING operand, identifier-3 (COBOL-85 has no INVOKE): §2002:14.8.22.2 SR9, §2014:14.9.22.2 SR9,
    /// §2023:14.9.23.3 SR9.</summary>
    internal static StorageSectionRule InvokeUsing(EditionInfo edition) =>
        For(edition, "§2002:14.8.22.2 SR9", "§2002:14.8.22.2 SR9", "§2014:14.9.22.2 SR9", "§2023:14.9.23.3 SR9");

    /// <summary>The INVOKE RETURNING item, identifier-4: §2002:14.8.22.2 SR11, §2014:14.9.22.2 SR11, §2023:14.9.23.3 SR11.</summary>
    internal static StorageSectionRule InvokeReturning(EditionInfo edition) =>
        For(edition, "§2002:14.8.22.2 SR11", "§2002:14.8.22.2 SR11", "§2014:14.9.22.2 SR11", "§2023:14.9.23.3 SR11");

    private const string ModernSections = "a data item defined in the file, working-storage, local-storage, or linkage section";
}

/// <summary>The statements whose syntax rules ask a bit data item to be "aligned on a byte boundary" with literal
/// subscripting and reference modification (<see cref="BitAlignmentRule.For"/>).</summary>
internal enum BitAlignmentStatement
{
    /// <summary>A CALL USING argument passed BY REFERENCE.</summary>
    CallReference,
    /// <summary>A CALL RETURNING item.</summary>
    CallReturning,
    /// <summary>An INVOKE USING argument or RETURNING item.</summary>
    Invoke,
    /// <summary>A function-identifier argument whose formal is BY REFERENCE.</summary>
    Function,
    /// <summary>Identifier-1 of the FROM phrase of a WRITE with the FILE phrase.</summary>
    WriteFile,
    /// <summary>Identifier-1 of the FROM phrase of a REWRITE with the FILE phrase.</summary>
    RewriteFile,
    /// <summary>ADDRESS OF identifier-1.</summary>
    AddressOf,
}

/// <summary>⛔ THE ONE TABLE OF THE BIT-ALIGNMENT RULE'S EDITION FORMS: the clause a message cites, the
/// clause that states the byte alignment, and how much of a reference modification the rule asks to be literal. The
/// 2002 and 2014 texts of every one of these rules say "subscripting and reference modification ... consist of only
/// fixed-point numeric literals ..." — the leftmost position AND the length. The 2023 text of CALL
/// (§2023:14.9.4.3 SR6, SR8), INVOKE (§2023:14.9.23.3 SR12) and the function-identifier (§2023:8.4.3.2.3 SR14)
/// narrows it to "subscripting and the leftmost position in a reference modification"; ADDRESS OF (§2023:8.4.3.11.3 SR4)
/// and the FILE phrase (§2023:14.9.35.3 SR7, §2023:14.9.51.3 SR9) keep the whole of it.</summary>
/// <param name="Clause">The edition-qualified rule the message cites.</param>
/// <param name="AlignmentClause">The clause that places a bit item within its record at that edition.</param>
/// <param name="WholeRefMod">The length of a reference modification shall be a literal too.</param>
/// <param name="Operand">The operand the rule is about, as the message names it: an item is "passed by reference" only where the
/// statement passes one.</param>
internal readonly record struct BitAlignmentRule(string Clause, string AlignmentClause, bool WholeRefMod, string Operand)
{
    /// <summary>What a subscript or a leftmost position shall be, for a message.</summary>
    internal string Positions => WholeRefMod
        ? "shall consist of only fixed-point numeric literals or arithmetic expressions of such literals without exponentiation"
        : "shall consist of only fixed-point numeric literals or arithmetic expressions of numeric literals without exponentiation "
            + "whose result is a positive integer";

    /// <summary>Whether the rule admits <paramref name="position"/>, one it covers. The whole form asks "only fixed-point numeric literals or
    /// arithmetic expressions in which all operands are fixed-point numeric literals and the exponentiation operator is not
    /// specified" (§2014:14.9.4.2 SR6), and so admits an expression whose value is no integer, which is the subscript's own rule to judge.
    /// The narrowed form of COBOL-2023 asks "only fixed-point numeric literals or arithmetic expressions whose result is a positive integer,
    /// in which all operands are numeric literals and in which the exponentiation operator is not specified" (§2023:14.9.4.3 SR6).</summary>
    internal bool Admits(Position position) => position.LiteralOperands is { } operands
        && (WholeRefMod ? operands == LiteralOperands.FixedPoint
            : position is PositionConstant or PositionWideConstant || position.IsPositiveInteger != false);

    /// <summary>The rule <paramref name="statement"/> states in the edition of <paramref name="year"/> (a bit item exists
    /// from COBOL 2002; 1985 reads the 2002 form).</summary>
    internal static BitAlignmentRule For(BitAlignmentStatement statement, int year)
    {
        // The edition decides the citation through the one decider (kb/Work PB4950); 1985 reads the 2002 form (summary).
        var edition = EditionInfo.Of(year);
        string alignment = From2002(edition, "§2002:8.5.1.5.3", "§2014:8.5.1.5.3", "§2023:8.5.1.6.3");
        bool narrowed = edition.PassedBitItemLengthIsFree && statement is BitAlignmentStatement.CallReference or BitAlignmentStatement.CallReturning
            or BitAlignmentStatement.Invoke or BitAlignmentStatement.Function;
        string clause = statement switch
        {
            BitAlignmentStatement.CallReference => From2002(edition, "§2002:14.8.4.2 SR6", "§2014:14.9.4.2 SR6", "§2023:14.9.4.3 SR6"),
            BitAlignmentStatement.CallReturning => From2002(edition, "§2002:14.8.4.2 SR8", "§2014:14.9.4.2 SR8", "§2023:14.9.4.3 SR8"),
            BitAlignmentStatement.Invoke => From2002(edition, "§2002:14.8.22.2 SR12", "§2014:14.9.22.2 SR12", "§2023:14.9.23.3 SR12"),
            BitAlignmentStatement.Function => From2002(edition, "§2002:8.4.2.2.2 SR12", "§2014:8.4.2.2.2 SR14", "§2023:8.4.3.2.3 SR14"),
            BitAlignmentStatement.WriteFile => From2002(edition, "§2002:14.8.47.2 SR9", "§2014:14.9.47.2 SR9", "§2023:14.9.51.3 SR9"),
            BitAlignmentStatement.RewriteFile => From2002(edition, "§2002:14.8.33.2 SR7", "§2014:14.9.33.2 SR6", "§2023:14.9.35.3 SR7"),
            BitAlignmentStatement.AddressOf => From2002(edition, "§2002:8.4.2.11.2 SR3", "§2014:8.4.2.11.2 SR4", "§2023:8.4.3.11.3 SR4"),
            _ => throw new ArgumentOutOfRangeException(nameof(statement), statement, "a bit-alignment statement the table does not carry"),
        };
        string operand = statement switch
        {
            BitAlignmentStatement.CallReference or BitAlignmentStatement.Function => "a bit item passed by reference",
            BitAlignmentStatement.CallReturning => "a bit item in the RETURNING phrase of a CALL statement",
            BitAlignmentStatement.Invoke => "a bit item in the USING or RETURNING phrase of an INVOKE statement",
            BitAlignmentStatement.WriteFile => "a bit item in the FROM phrase of a WRITE statement with the FILE phrase",
            BitAlignmentStatement.RewriteFile => "a bit item in the FROM phrase of a REWRITE statement with the FILE phrase",
            BitAlignmentStatement.AddressOf => "a bit item whose address is taken",
            _ => throw new ArgumentOutOfRangeException(nameof(statement), statement, "a bit-alignment statement the table does not carry"),
        };
        return new BitAlignmentRule(clause, alignment, WholeRefMod: !narrowed, operand);
    }

    /// <summary>A rule of bit items, which begin in COBOL 2002: COBOL-85 reads the 2002 text (each text written once here).</summary>
    private static string From2002(EditionInfo edition, string y2002, string y2014, string y2023) =>
        edition.Cite(y2002, y2023, y2002, y2014);
}

/// <summary>
/// ⛔ THE ONE ARGUMENT HALF OF ISO §2023:14.8.2, PARAMETERS — for every activation whose activated element's formal
/// parameters are known when the activating statement binds. Two syntax rules import the
/// same regime: §2023:14.9.4.3 SR25 into a Format-2 CALL (the AS NESTED containment table or a program prototype's
/// §2023:12.3.8.4 GR10a definition), and §2023:8.4.3.2.3 SR13 into a function-identifier that names a function prototype
/// or a function pointer. §2023:14.8.2.3.2 rule 2 then lists "a program for which there is a program-specifier …", "a
/// program and the NESTED phrase …", "a method" and "a function" side by side — ONE rule over four activated
/// elements.
/// <para>⛔ WHY IT IS A COLLABORATOR OF ITS OWN. The CALL binder carried this regime privately, and the
/// user-defined-function binder (<see cref="UdfBinder"/>) re-implemented CALL's argument binding without it: a
/// <c>PIC X(4)</c> identifier reached a <c>PIC 9(4)</c> BY REFERENCE function formal and aliased it, a
/// <c>PIC X(4)</c> argument reached a <c>PIC X(2)</c> formal, a misaligned bit item crossed BY REFERENCE, and an
/// object reference crossed into a formal of a different object-reference description — each one a diagnostic on
/// the CALL side and a silent run on the function side. The rule lives here so the two activations cannot drift
/// again; both lanes ask it. INVOKE's third lane is
/// <c>OoBinder</c>'s, which asks the same run-time relations (<see cref="ActivationMatch"/>, <see cref="ArgumentConformance"/>),
/// and it asks this type for everything its statement words like CALL's: the storage-section rule and the keyword-less
/// mode test built on it (<see cref="ScreenSection"/>, <see cref="MeetsByReferenceRules"/> — §2023:14.9.23.3 SR9/SR11 and
/// §2023:14.9.23.4 GR6a, CALL's §2023:14.9.4.3 SR3/SR7 and §2023:14.9.4.4 GR9a), the bit-alignment proof (SR12, CALL's SR6/SR8)
/// and the literal-2 verdict (<see cref="ContentConformanceReason"/>).</para>
/// </summary>
internal sealed class ParameterConformance(BinderContext ctx, StatementBinder host)
{
    /// <summary>⛔ IS THE §2023:4.2.2 CONFORMANCE-CHECKING SUBOPTION ON? The one question every asker of a rule of
    /// §2023:14.8.2 (Parameters) or §2023:14.8.3 (Returning items) puts before it (<see cref="EditionContext.ConformanceChecking"/>):
    /// false under <c>--conformance-checking off</c>, and the rule is not asked. What is not a conformance RULE stays asked whatever
    /// the suboption says: the carrier residue (<see cref="CheckArgument"/>, <see cref="ReturningCarrierResidue"/>) is a limit of
    /// the activation boundary, and every syntax rule of the statement (the passing mode, OMITTED needing OPTIONAL).</summary>
    internal bool ChecksConformance => ctx.Edition.ConformanceChecking;

    /// <summary>The conformance chapter's clauses as the edition in force numbers them, which every reason this class asks of
    /// <see cref="ArgumentConformance"/> cites.</summary>
    private ConformanceClauses Clauses => ConformanceChapter.Of(ctx.Edition.Edition);

    /// <summary>⛔ THE ONE STATEMENT OF §2023:14.8.2.1's COUNT RULE, for every activation that knows its callee's formals (CALL, INVOKE,
    /// a function-identifier): "The number of arguments in the activating element shall be equal to the number of
    /// formal parameters in the activated element, with the exception of trailing formal parameters that are specified with an
    /// OPTIONAL phrase in the procedure division header of the activated element and omitted from the list of arguments." True when
    /// <paramref name="count"/> arguments conform to <paramref name="formals"/>, each of which <paramref name="optional"/> asks.</summary>
    internal static bool ArgumentCountConforms<TFormal>(IReadOnlyList<TFormal> formals, int count, Func<TFormal, bool> optional) =>
        count <= formals.Count && formals.Skip(count).All(optional);

    /// <summary>The count rule asked as a CHECK, for the three activations that report a count mismatch (CALL, INVOKE, a
    /// function-identifier): is <paramref name="count"/> a violation to report? Under
    /// <c>--conformance-checking off</c> a SHORTFALL is not asked (the omitted trailing formals take the omitted carrier, as an
    /// OPTIONAL one does), but an argument beyond the last formal parameter is refused whatever the suboption says: it has no
    /// formal parameter to cross into, which is no conformance verdict (<see cref="ChecksConformance"/>).</summary>
    internal bool CountViolated<TFormal>(IReadOnlyList<TFormal> formals, int count, Func<TFormal, bool> optional) =>
        !ArgumentCountConforms(formals, count, optional) && (ChecksConformance || count > formals.Count);

    /// <summary>One bound argument against its corresponding formal parameter, reported under
    /// <paramref name="site"/>. <paramref name="position"/> is 1-based. An OMITTED argument is never asked:
    /// §2023:14.8.2's rules are about a formal parameter's DESCRIPTION, which an omitted argument has none of.
    /// <list type="bullet">
    /// <item>An ADDRESS-IDENTIFIER is a pointer value with no storage behind it; its law is the
    /// class-pointer paragraph both passing regimes share.</item>
    /// <item>BY REFERENCE: §2023:14.8.2.3.2 / §2023:14.8.2.2 SR1 — the run-time CALL lane's relation over the two
    /// descriptions (<see cref="ByReferenceViolation"/>): rule 2's clause identity, "Additionally" d) / e) for ANY
    /// LENGTH, the class-pointer paragraph with its restricted-pointer sentence, the object-reference rules and the
    /// group rules.</item>
    /// <item>BY CONTENT / BY VALUE: §2023:14.8.2.3.3 / §2023:14.8.2.2 SR2 — the COMPUTE / SET / MOVE regime per formal
    /// category, asked of the same relation (<see cref="ContentConformanceReason"/>).</item>
    /// </list></summary>
    internal void CheckArgument(DataItem formal, BoundCallArg arg, int position, ActivationSite site)
    {
        if (arg.Omitted) return;
        // ⛔ A CARRIER RESIDUE, NOT A CONFORMANCE RULE. Two strong groups of one type
        // CONFORM (§2023:14.8.2.2 — OoConformance decides it for every lane). A group with a pointer or object-reference leaf has
        // no character image: its managed values (and a variable-length one's components) ride the
        // MANAGED SLOTS of a StorageCell, so the program ABI carries it
        // only as an AREA — BY REFERENCE the argument's own (§2023:14.2.3 GR8), BY CONTENT a detached copy of it (GR9's record,
        // CobolArgAdapt.ContentRecord) — and the activating element claims every such operand onto a cell
        // (PtrBindBasedAndAddressablesPass). The one argument left is storage no claim reaches (a LINKAGE item that
        // is not a formal): a copy of its image would silently drop the references, so it is refused HERE, naming why.
        if (ActivationCrossing.LeafCarried(formal)
            && SlotCarrierResidue(arg.Mode is CobolPassMode.Reference or CobolPassMode.Content ? arg.Place : null, ctx.Edition.Edition)
               is { } residue)
        {
            ctx.Edition.Error(site.Conformance,
                $"{site.Callee} argument {position}: formal parameter '{formal.DisplayName}' is a strongly-typed group with "
                + $"an object-reference or pointer leaf; the argument conforms ({EditionInfo.Designated(Clauses.GroupItems)} — both of the same type), but {residue}");
            return;
        }
        if (!ChecksConformance) return;
        if (arg.DataAddress is not null || arg.ProgramAddress is not null)
        {
            if (host.Ptr.AddressConformanceReason(formal, arg.DataAddress, arg.ProgramAddress, arg.Mode) is { } awhy)
                ctx.Edition.Error(site.Conformance,
                    $"{site.Callee} argument {position} (an address-identifier) does not conform to formal "
                    + $"parameter '{formal.DisplayName}': {awhy}");
            return;
        }
        if (arg.Mode is CobolPassMode.Reference && arg.Place is { } ap)
        {
            if (ByReferenceViolation(ap, formal) is { } why)
                ctx.Edition.Error(site.Conformance,
                    $"{site.Callee} argument {position} ('{ap.Item.DisplayName}') does not conform to formal "
                    + $"parameter '{formal.DisplayName}': {why} ({EditionInfo.Designated(CallSyntaxRules.Conformance(ctx.Edition.Edition))} via {site.ImportingRule})");
            return;
        }
        // §2023:14.8.2.3.3 (BY CONTENT / BY VALUE) + §2023:14.8.2.2 SR2 — the OTHER ARM OF THE SAME DISPATCH.
        // With no screen here, CobolArgAdapt's converting views would silently ADAPT a non-conforming pair:
        // `CALL "S" AS NESTED USING BY CONTENT A` with `A PIC X(4) VALUE "ABCD"` and a `PIC 9(4)` formal would print
        // `LA=0000` — a wrong answer, on source the standard says is in error, with no diagnostic.
        if (arg.Mode is CobolPassMode.Content or CobolPassMode.Value && ContentConformanceReason(formal, arg) is { } cwhy)
            ctx.Edition.Error(site.Conformance,
                $"{site.Callee} argument {position} "
                + $"({(arg.Place is { } cp ? $"'{cp.Item.DisplayName}'" : "the value operand")}) does not conform to "
                + $"formal parameter '{formal.DisplayName}' "
                + $"{(arg.Mode is CobolPassMode.Value ? "BY VALUE" : "BY CONTENT")}: {cwhy} "
                // §2023:14.8.2 as a whole, as the BY REFERENCE arm says it: the reason names its own subclause —
                // §2023:14.8.2.3.3 for an elementary formal, §2023:14.8.2.2 SR2 for a group one.
                + $"({EditionInfo.Designated(CallSyntaxRules.Conformance(ctx.Edition.Edition))} via {site.ImportingRule})");
        else if (arg.Mode is CobolPassMode.Content)
            GateFigurativeEdition(formal, arg.Value, $"{site.Callee} argument {position}");
    }

    /// <summary>⛔ §2023:14.9.25.3 SR5's EDITION ROWS FOR A FIGURATIVE ARGUMENT BY CONTENT. §2023:14.8.2.3.3 rule 2
    /// d): "Otherwise, the conformance rules are the same as for a MOVE statement with the argument as the sending
    /// operand and the corresponding formal parameter as the receiving operand" — so HIGH-VALUE, LOW-VALUE, QUOTE and a
    /// non-digit ALL literal BY CONTENT into a numeric-edited formal are under the rows the written MOVE is under: valid
    /// through 2014 and COBOL0902 at 2023 (QUOTE obsolete from 2014). The activation relation
    /// (<see cref="ContentConformanceReason"/>) is EDITION-BLIND and asks only the flat refusals (SPACE, ZERO, boolean
    /// characters, Table 16), so the rows are asked here, after it passed, through the ONE body every asker of the MOVE
    /// rules shares (<see cref="FigurativeAssociation.GateSr5"/>); CALL AS NESTED, a user-defined function (both through
    /// <see cref="CheckArgument"/>) and INVOKE (<c>OoBinder.OoBindInvocationArg</c>) are one rule over four activated
    /// elements (§2023:14.8.2.3.3 rule 2) and call this one method.
    /// <para>A NUMERIC formal is rule 2 a)'s COMPUTE, which takes no figurative but ZERO whatever the edition, so the
    /// relation has refused the pair and no row is asked; a group formal is §2023:14.8.2.2 SR2's conversion-free group move,
    /// which SR5 does not reach. A call whose activated program is located by name at run time has no formal here (and no
    /// run-time lane carries an edition): its argument is the activation boundary's.</para></summary>
    /// <param name="formal">The corresponding formal parameter.</param>
    /// <param name="value">The argument's operand (null for an argument with storage, which is no figurative).</param>
    /// <param name="subject">How the diagnostic names the argument, e.g. <c>CALL … AS NESTED argument 2</c>.</param>
    internal void GateFigurativeEdition(DataItem formal, BoundOperand? value, string subject)
    {
        if (!ChecksConformance) return;
        if (value is null || FigurativeAssociation.Sr5FigurativeText(value) is not { } figText) return;
        if (formal.Pic is not { Category: PicCategory.NumericEdited }
            || FigurativeAssociation.Sr5ReceiverOf(formal) is not { } receiver) return;
        FigurativeAssociation.GateSr5(ctx.Edition.Edition, ctx.Edition.Sink, value, receiver.Category, receiver.Integer,
            $"{subject}: {figText} BY CONTENT to formal parameter '{formal.DisplayName}' "
            + $"(the MOVE {EditionInfo.Designated(Clauses.ByContent)} rule 2 d) requires to be valid)");
    }

    /// <summary>⛔ ISO §2023:14.8.2.3.2 / §2023:14.8.2.2 FOR A BY REFERENCE ARGUMENT, ASKED OF THE ONE RELATION:
    /// <see cref="ArgumentConformance.CallArgumentViolation"/> — the copy a CALL located by name at run time
    /// asks (§2023:14.9.4.4 GR3d) — over the descriptions <see cref="WiseOwl.Cobol.Compiler.Oo.ActivationDescriptions"/> builds
    /// for both sides, so the bind-time and the run-time lanes cannot answer one pair differently. Every activation
    /// this entry serves is one §2023:14.8.2.3.2 rule 2 governs: "a program for which there is a program-specifier in the
    /// REPOSITORY paragraph", "a program and the NESTED phrase is specified on the CALL statement", "a function" — so
    /// the rule-2 clause identity, never rule 1's length. A reference-modified argument is the unique data item
    /// §2023:8.4.3.3.4 GR5 creates, which has no PICTURE clause (docs/CONFORMANCE.md D-RM1, decision PB3098): it conforms to
    /// an alphanumeric group formal of no more bytes and to no elementary formal. Null when the pair conforms.</summary>
    private string? ByReferenceViolation(Place argument, DataItem formal)
    {
        if (WiseOwl.Cobol.Compiler.Oo.ActivationDescriptions.EitherRefused(argument.Item, formal)) return null;
        if (WiseOwl.Cobol.Compiler.Oo.ActivationDescriptions.OfPlace(argument, host.OoClasses, ctx.Edition.Edition) is not { } a)
            return WiseOwl.Cobol.Compiler.Oo.ActivationDescriptions.NoDescriptionReason(argument.Item, "argument");
        if (WiseOwl.Cobol.Compiler.Oo.ActivationDescriptions.Of(formal, host.OoClasses, ctx.Edition.Edition) is not { } f)
            return WiseOwl.Cobol.Compiler.Oo.ActivationDescriptions.NoDescriptionReason(formal, "formal parameter");
        return ArgumentConformance.CallArgumentViolation(CobolPassMode.Reference, a, f, specifiedProgram: true, Clauses);
    }

    /// <summary>⛔ THE ONE RETURNING-ITEM HALF OF ISO §2023:14.8.3 — for every activation whose activated element's returning
    /// item is known when the activating statement binds: a Format-2 CALL (§2023:14.9.4.3 SR25) and an
    /// INVOKE (§2023:14.9.23.4 GR7c). §2023:14.8.3.1 makes "the returning item in the activated element the sending
    /// operand, the corresponding returning item in the activating element the receiving operand".
    /// <list type="bullet">
    /// <item>Both OBJECT REFERENCES — §2023:14.8.3.3 rule 1: "the conformance rules are the same as if a SET statement were
    /// performed in the activated runtime element with the returning item in the activated element as the sending
    /// operand and the corresponding returning item in the activating element as the receiving operand", so a
    /// subclass-typed sender conforms to a class-typed or universal receiver (§2023:14.9.39.3 SR12a.2, SR8) and a
    /// superclass sender does not; rule 2: an ACTIVE-CLASS returning item sends the description the INVOCATION gives
    /// it (<see cref="WiseOwl.Cobol.Compiler.Oo.OoConformance.ReturningSender"/>, <paramref name="invokedWith"/>) — a CALL
    /// has no invocation, and a program's returning item cannot be ACTIVE-CLASS, so rule 1 is its whole rule.
    /// This is NOT §2023:9.3.8.2.3's identity comparison, which would refuse every legal
    /// widening.</item>
    /// <item>Everything else — the run-time CALL lane's relation over the two descriptions
    /// (<see cref="ReturningConformance.CallReturningViolation"/>): §2023:14.8.3.2 groups (no prefix
    /// latitude — "the same length"), §2023:14.8.3.3's elementary identity and its "Additionally" 4) / 5) ANY LENGTH
    /// rules.</item>
    /// </list>
    /// ⛔ THE RECEIVING ITEM IS THE PLACE THE STATEMENT NAMES, never the item it windows (kb/Work PB8110): a reference-modified
    /// receiver is the unique data item §2023:8.4.3.3.4 GR5 creates, of its own length and with no PICTURE clause, so it takes a
    /// group of its length (§2023:14.8.3.2; a bit or national group, "Additionally" 2) / 3)) and no other elementary item
    /// (docs/conformance D-RM1), and a level-66 alias has the renamed item's description (§2023:13.18.45.4 GR1).
    /// A function-identifier asks nothing: its result temporary IS a clone of the RETURNING item (§2023:8.4.3.2.4 GR1), so
    /// the pair conforms by construction. Null when conformant, or when <see cref="ChecksConformance"/> is off.</summary>
    internal string? ReturningConformanceReason(DataItem activated, Place receiving,
        ObjectRefDescriptor? invokedWith = null) =>
        ChecksConformance ? ReturningConformanceViolation(activated, receiving, invokedWith) : null;

    /// <summary>The §2023:14.8.3 relation <see cref="ReturningConformanceReason"/> reports, asked whatever the §2023:4.2.2 suboption says:
    /// what the activation's delivery depends on (an INVOKE whose returning items match under §2023:9.3.6 rule 7 but do not conform
    /// delivers by that rule's MOVE, kb/Work PB7521), not a diagnostic. Null when conformant.</summary>
    internal string? ReturningConformanceViolation(DataItem activated, Place receiving, ObjectRefDescriptor? invokedWith = null)
    {
        if (WiseOwl.Cobol.Compiler.Oo.ActivationDescriptions.EitherRefused(activated, receiving.Item)) return null;
        if (activated.Pic is { Category: PicCategory.ObjectReference } sendPic
            && receiving.DescribedItem?.Pic is { Category: PicCategory.ObjectReference } recvPic)
            return host.OoClasses is { } classes
                ? WiseOwl.Cobol.Compiler.Oo.OoConformance.ObjectRefAssignmentMismatch(classes,
                    WiseOwl.Cobol.Compiler.Oo.OoConformance.ReturningSender(
                        sendPic.ObjectRef ?? ObjectRefDescriptor.Universal, invokedWith ?? ObjectRefDescriptor.Universal),
                    recvPic.ObjectRef ?? ObjectRefDescriptor.Universal, WiseOwl.Cobol.Compiler.Oo.OoConformance.SetRules(ctx.Edition.Edition))
                    is { } setReason
                    ? $"{setReason} ({EditionInfo.Designated(Clauses.ReturningElementary)} rule 1 — the conformance of a SET statement from the activated returning "
                      + "item into the activating one)"
                    : null
                : null;
        // Everything else is the run-time CALL lane's relation over the two descriptions: §2023:14.8.3.2's
        // groups, §2023:14.8.3.3's elementary identity and its "Additionally" 4) / 5) ANY LENGTH rules.
        if (WiseOwl.Cobol.Compiler.Oo.ActivationDescriptions.Of(activated, host.OoClasses, ctx.Edition.Edition) is not { } sending)
            return WiseOwl.Cobol.Compiler.Oo.ActivationDescriptions.NoDescriptionReason(activated, "returning item");
        if (WiseOwl.Cobol.Compiler.Oo.ActivationDescriptions.OfPlace(receiving, host.OoClasses, ctx.Edition.Edition) is not { } receivingItem)
            return WiseOwl.Cobol.Compiler.Oo.ActivationDescriptions.NoDescriptionReason(receiving.Item, "receiving item");
        if (ReturningConformance.CallReturningViolation(receivingItem, sending, Clauses) is not { } why) return null;
        return receiving is RefModPlace && !activated.IsGroup
            ? $"{why} — a reference-modified item has no PICTURE clause ("
              + ctx.Edition.Edition.CiteRuleFrom2002("§2002:8.4.2.3.3 GR6", "§2023:8.4.3.3.4 GR6", y2014: "§2014:8.4.2.3.3 GR6")
              + "), so it receives only a group item of its length; receive the result in an item described as the returning item is "
              + "and MOVE it, or describe the returning item as a group"
            : why;
    }

    /// <summary>The CALL lane's twin of <see cref="CheckArgument"/>'s carrier residue for the RETURNING item:
    /// a strong group with no character image is delivered into its receiver's AREA
    /// (<c>CobolArgAdapt.StoreReturnArea</c>), so the receiver must be storage that is a cell. Null when it is. Not asked
    /// by INVOKE, whose boundary carries the leaf vector.</summary>
    internal static string? ReturningCarrierResidue(DataItem activated, Place receiver, EditionInfo edition) =>
        ActivationCrossing.LeafCarried(activated) && SlotCarrierResidue(receiver, edition) is { } residue
            ? $"the returning item '{activated.DisplayName}' is a strongly-typed group with an object-reference or pointer "
              + $"leaf; {residue}"
            : null;

    /// <summary>Why <paramref name="operand"/> cannot carry a group whose values ride managed slots across a program
    /// activation, or null when its storage is a cell: the boundary carries such a group only as a cell
    /// AREA, and a character image would drop its references. The passing rules it names are the edition's own;
    /// a strongly-typed group came with COBOL-2002, whose number stands at COBOL-85.</summary>
    private static string? SlotCarrierResidue(Place? operand, EditionInfo edition) =>
        operand is { Item.Root.Class: { IsCellBacked: true } } ? null
        : "this activation boundary carries such a group only as a storage area of a cell, and the operand's storage is "
          + $"not one ({edition.CiteRuleFrom2002("§2002:14.1.3 GR8 / GR9", "§2023:14.2.3 GR8 / GR9", "§2014:14.2.3 GR8 / GR9")})";

    /// <summary>⛔ THE ONE reading of a figurative ZERO argument into an elementary NUMERIC formal, for the CALL, the INVOKE and the
    /// function activation alike. §2023:14.8.2.3.3 2) a): "If the formal parameter is numeric, the conformance rules
    /// are the same as for a COMPUTE statement with the argument as the sending operand", and a COMPUTE reads the
    /// figurative ZERO as the numeric value zero (§2023:8.8.1.1 names it among an arithmetic expression's operands;
    /// §2023:8.3.3.6.3 SR1a makes it the one figurative a numeric literal's position admits). So the argument IS the
    /// numeric literal 0: it takes the numeric-literal verdict and the numeric carrier. The character fill is for
    /// a character-carried formal only: crossed as the one-character fill "0", a ZERO lands in a <c>PIC 9(4) BINARY</c> formal
    /// as its character code, 48.</summary>
    internal static BoundOperand? ArgumentForFormal(BoundOperand? value, DataItem formal) =>
        value is BoundFigurative { Kind: 'Z' } && formal is { IsGroup: false, Pic.Category: PicCategory.Numeric }
            ? new BoundNumericLiteral("0")
            : value;

    /// <summary>⛔ ISO §2023:14.8.2.3.3 / §2023:14.8.2.2 SR2 FOR ONE BY CONTENT / BY VALUE ARGUMENT, ASKED OF THE ONE RELATION:
    /// <see cref="ArgumentConformance.CallArgumentViolation"/> — the copy a CALL located by name at run
    /// time asks (§2023:14.9.4.4 GR3d) — over the descriptions <see cref="WiseOwl.Cobol.Compiler.Oo.ActivationDescriptions"/>
    /// builds for both sides: an identifier as the place it is (a reference-modified one as the unique data item
    /// §2023:8.4.3.3.4 GR5 creates), and a value with no storage as the sending operand rule 2 names
    /// (<see cref="WiseOwl.Cobol.Compiler.Oo.ActivationDescriptions.OfValue"/>: a literal of its category, a figurative constant
    /// or an ALL literal of any, a numeric literal by its own digits — a BY VALUE literal bound as an expression too,
    /// §2023:14.9.4.4 GR8 —, an intrinsic function by its §2023:15.4 result, an arithmetic expression as a numeric COMPUTE sender
    /// with no character image, a boolean value, NULL). So the bind-time and the run-time lanes cannot answer one pair
    /// differently. Every activation this entry serves is one §2023:14.8.2.3.3 rule 2 governs ("a program for which there is a
    /// program-specifier …", "… the NESTED phrase …", "a method", "a function"), so the COMPUTE / SET / MOVE regime, never
    /// rule 1's length; §2023:14.8.2.2's strongly-typed and variable-length sentences govern this mode as they govern BY
    /// REFERENCE. A CONSTANT-NAME argument arrives already substituted as its literal (§2023:13.10.4 GR1).
    /// <para>⛔ ONE PAIR STAYS WITH THE CLASS TABLE: two object references. §2023:14.8.2.3.3's SET paragraph over them is the
    /// §2023:14.9.39.3 table both phases ask (<see cref="ObjectReferenceSet"/>), but the compile-time pair reads the class facts
    /// AS A PAIR (<see cref="WiseOwl.Cobol.Compiler.Oo.ObjectReferenceFacts.SetOperands"/>: a formal of a parameterized class stands for
    /// the actual most favourable to the pair), and an ACTIVE-CLASS formal's two alternatives are
    /// conditions on how the method is INVOKED (<paramref name="invokedWith"/>), which no description carries — the same
    /// split <see cref="ReturningConformanceReason"/> makes.</para>
    /// Null when conformant, and when the argument is a shape no description names (its binder has already reported
    /// whatever refused to bind).</summary>
    /// <param name="invokedWith">INVOKE only: how the method is invoked (§2023:14.8.2.3.3's ACTIVE-CLASS alternatives).</param>
    internal string? ContentConformanceReason(DataItem formal, BoundCallArg arg, ObjectRefDescriptor? invokedWith = null)
    {
        if (!ChecksConformance || WiseOwl.Cobol.Compiler.Oo.ActivationDescriptions.EitherRefused(formal, arg.Place?.Item)) return null;
        if (formal.Pic is { Category: PicCategory.ObjectReference } formalPic
            && arg.Place?.DescribedItem?.Pic is { Category: PicCategory.ObjectReference } argumentPic)
            return WiseOwl.Cobol.Compiler.Oo.OoConformance.ObjectReferenceContentMismatch(host.OoClasses, formalPic, argumentPic,
                invokedWith, WiseOwl.Cobol.Compiler.Oo.OoConformance.SetRules(ctx.Edition.Edition),
                WiseOwl.Cobol.Compiler.Binding.Model.ConformanceChapter.Of(ctx.Edition.Edition));
        if (WiseOwl.Cobol.Compiler.Oo.ActivationDescriptions.OfCallArgument(arg, programRestriction: null, host.OoClasses, ctx.Edition.Edition)
            is not { } a)
            return arg.Place is { } p ? WiseOwl.Cobol.Compiler.Oo.ActivationDescriptions.NoDescriptionReason(p.Item, "argument")
                : null;
        if (WiseOwl.Cobol.Compiler.Oo.ActivationDescriptions.Of(formal, host.OoClasses, ctx.Edition.Edition) is not { } f)
            return WiseOwl.Cobol.Compiler.Oo.ActivationDescriptions.NoDescriptionReason(formal, "formal parameter");
        return ArgumentConformance.CallArgumentViolation(arg.Mode, a, f, specifiedProgram: true, Clauses);
    }

    /// <summary>The ISO §2023:8.5.2.1 Table-2 class of an argument whose corresponding formal is BY VALUE — the question
    /// §2023:14.9.4.3 SR22 (CALL) and §2023:8.4.3.2.3 SR10 (function) both ask ("shall be of class numeric, object, or
    /// pointer"). Null when not statically decidable (the screens fail open).
    /// <para>⛔ CLASSIFY THE UNDERLYING REFERENCE, NOT THE WRAPPER. <see cref="IntrinsicArgumentRules.ClassOf"/>
    /// maps any <see cref="BoundComputedOperand"/> to NUMERIC — correct for a genuine arithmetic expression — so a
    /// bare identifier or index-name that reached the binder inside an expression node must be unwrapped first:
    /// a <see cref="BoundNumRef"/> is the identifier's own item, and a <see cref="BoundIndexRef"/> is class index
    /// (§2023:8.5.2.1 Table 2's own row).</para></summary>
    internal static CobolClass? ValueArgumentClass(BoundOperand op) => op switch
    {
        BoundComputedOperand { Expr: BoundNumRef { Place: { } place } } =>
            IntrinsicArgumentRules.ClassOf(new BoundFieldOperand(place)),
        BoundComputedOperand { Expr: BoundIndexRef } => CobolClass.Index,
        // A figurative constant's class is chosen by its context (§2023:8.3.3.6.4 GR1/GR4), so the general classifier
        // answers "undecidable" for it. A BY VALUE position admits the one reading that can be numeric — ZERO —
        // and no figurative or ALL literal is ever of class object or pointer.
        BoundFigurative { Kind: 'Z' } => CobolClass.Numeric,
        BoundFigurative or BoundAllLiteral => CobolClass.Alphanumeric,
        _ => IntrinsicArgumentRules.ClassOf(op),
    };

    /// <summary>⛔ THE STORAGE-SECTION MODE TEST, asked of a KEYWORD-LESS identifier argument before it
    /// is resolved: does it meet "the requirements of" the rule both activating statements write in the same words
    /// — an address-identifier or "a data item defined in the file, working-storage, local-storage, or linkage
    /// section" that is not factory/instance object data (INVOKE §2023:14.9.23.3 SR9 + SR10; CALL §2023:14.9.4.3 SR3, whose
    /// second sentence is the object-data half)? §2023:14.9.23.4 GR6a (INVOKE) and §2023:14.9.4.4 GR9a (Format-2 CALL)
    /// assume BY REFERENCE — a receiving operand — when it does, and BY CONTENT — a sending one — when it does not,
    /// so the answer decides the operand's ROLE and must come first. Non-diagnosing: a reference that identifies
    /// nothing answers true, and the BY REFERENCE resolution that follows reports it through the resolver's own rule.
    /// <para>The report and linage counters and EXCEPTION-OBJECT are recognized by their REFERENCE ahead of the
    /// probe, because the ordinary resolver does not build their places; an object property by its reference,
    /// because its temporary exists only once a statement binds it (<see cref="SectionDataItem"/> answers the
    /// rest from the probed place).</para></summary>
    internal bool MeetsByReferenceRules(WiseOwl.Cobol.Frontend.Parsing.CobolParserCore.DataReferenceContext dref)
    {
        if (dref.PAGE_COUNTER() is not null || dref.LINE_COUNTER() is not null || dref.LINAGE_COUNTER() is not null)
            return false;
        if (ctx.Refs.IsExceptionObjectRegister(dref) || ctx.Refs.ObjectProperties.IsObjectPropertyReference(dref)) return false;
        if (ctx.Refs.Probe(dref) is not { } probe) return true;
        return probe.NonSectionKind is null && !ctx.Data.Oo.IsObjectData(probe.Item);
    }

    /// <summary>The storage-section rule over a RESOLVED BY REFERENCE argument or RETURNING item — CALL §2023:14.9.4.3
    /// SR3/SR7, INVOKE §2023:14.9.23.3 SR9/SR11: <see cref="SectionDataItem"/> says what the place is
    /// when it is not a data item of the four sections. An OBJECT PROPERTY is admitted whatever its temporary:
    /// §2023:8.4.3.9.3 SR5/SR6 let it "be specified wherever a data item with that description would be valid" as a
    /// sending or receiving item. False having reported.</summary>
    /// <param name="p">The resolved operand.</param>
    /// <param name="written">The reference as written — the object-property test and the message text.</param>
    /// <param name="code">The descriptor the violation reports under.</param>
    /// <param name="subject">How the message names the operand — <c>CALL USING argument</c>,
    /// <c>INVOKE RETURNING item</c>.</param>
    /// <param name="rule">The rule the message cites and the section list it states, as one value.</param>
    /// <param name="addressAdmitted">The rule also admits an address-identifier (a USING argument; never the
    /// RETURNING item).</param>
    internal bool ScreenSection(Place p, WiseOwl.Cobol.Frontend.Parsing.CobolParserCore.DataReferenceContext written,
        DiagnosticDescriptor code, string subject, StorageSectionRule rule, bool addressAdmitted)
    {
        if (SectionDataItem.NonSectionKind(ctx.Edition.Edition, p) is not { } kind || ctx.Refs.ObjectProperties.IsObjectPropertyReference(written))
            return true;
        ctx.Edition.Error(code,
            $"{subject} '{WrittenSource.Of(written)}' references {kind}; {EditionInfo.Designated(rule.Clause)} requires "
            + (addressAdmitted ? "an address-identifier or " : "")
            + rule.Sections);
        return false;
    }

    /// <summary>The byte-boundary proof a bit data item passed BY REFERENCE owes — §2023:14.9.4.3 SR6/SR8 (CALL),
    /// §2023:14.9.23.3 SR12 (INVOKE) and
    /// §2023:8.4.3.2.3 SR14 (function), which state the SAME two requirements: the item is "aligned on a byte
    /// boundary", and its subscripting and reference-modification leftmost position consist of only what
    /// <see cref="BitAlignmentRule.Admits"/> admits: numeric literals, or arithmetic expressions of literals without exponentiation. The referenced occurrence's start
    /// bit is computed from the §2023:8.5.1.6.3 cursor walk (<see cref="BitLayout.StartBitWithin"/>) plus each table
    /// subscript times its element stride, plus a ref-mod's leftmost boolean position; a non-literal subscript is
    /// itself the violation. An operand shape the walk cannot model (an unmodelled overlay, an exotic carrier) is
    /// ACCEPTED — the screen must never reject legal source it cannot prove misaligned.</summary>
    /// <param name="p">The argument (or CALL RETURNING item) as resolved.</param>
    /// <param name="code">The descriptor the violation reports under.</param>
    /// <param name="subject">How the message names the operand — <c>CALL USING argument</c>,
    /// <c>FUNCTION F argument 2</c>.</param>
    /// <param name="statement">Which statement's rule this is; the edition's clause and the reach of the reference-modification
    /// requirement come from <see cref="BitAlignmentRule.For"/>.</param>
    internal void ScreenBitAlignment(Place p, DiagnosticDescriptor code, string subject, BitAlignmentStatement statement)
    {
        var rule = BitAlignmentRule.For(statement, ctx.Edition.Edition.Year);
        var start = BitStartOf(p, rule);
        switch (start.Fault)
        {
            case BitStartFault.NonLiteralRefMod:
                ctx.Edition.Error(code,
                    $"{subject} '{p.Item.DisplayName}': a bit item's reference-modification "
                    + (rule.WholeRefMod ? "leftmost position and length" : "leftmost position")
                    + $" {rule.Positions} ({EditionInfo.Designated(rule.Clause)})");
                return;
            case BitStartFault.NonLiteralSubscript:
                ctx.Edition.Error(code,
                    $"{subject} '{p.Item.DisplayName}': a bit item's subscripts {rule.Positions} ({EditionInfo.Designated(rule.Clause)})");
                return;
        }
        if (start.Bits is { } bits && bits % BitLayout.BitsPerCharacter != 0)
            ctx.Edition.Error(code,
                $"{subject} '{p.Item.DisplayName}' starts at bit {bits} of its record — {rule.Operand} "
                + $"shall be aligned on a byte boundary ({EditionInfo.Designated(rule.Clause)} / {rule.AlignmentClause})");
    }

    /// <summary>Why <see cref="BitStartOf"/> refuses the operand: a position the rule does not admit (<see cref="BitAlignmentRule.Admits"/>).</summary>
    internal enum BitStartFault
    {
        /// <summary>No fault: <see cref="BitStart.Bits"/> is the start bit, or null for a shape the walk cannot model.</summary>
        None,
        /// <summary>A reference-modification leftmost position, or a length, the rule does not admit.</summary>
        NonLiteralRefMod,
        /// <summary>A subscript the rule does not admit.</summary>
        NonLiteralSubscript,
    }

    /// <summary>The static start of a bit item: <paramref name="Bits"/> from the start of its level-01 record, or null
    /// when the chain is an unmodelled one or an admitted position has no integer value (never rejected); <paramref name="Fault"/>
    /// when the rule does not admit a position.</summary>
    internal readonly record struct BitStart(long? Bits, BitStartFault Fault);

    /// <summary>⛔ THE ONE STATIC-START WALK OF A BIT ITEM (§2023:8.5.1.6.3 cursor walk), shared by every rule that wants a
    /// bit item "aligned on a byte boundary" with literal subscripts and reference-modification positions — CALL
    /// §2023:14.9.4.3 SR6/SR8, INVOKE §2023:14.9.23.3 SR12, function §2023:8.4.3.2.3 SR14 (through
    /// <see cref="ScreenBitAlignment"/>) and the data-address-identifier §2023:8.4.3.11.3 SR4. It reports
    /// nothing; each rule words its own diagnostic.</summary>
    /// <param name="p">The operand as resolved.</param>
    /// <param name="rule">The rule asked: which positions it admits, and whether the LENGTH of a reference modification is one of
    /// them (<see cref="BitAlignmentRule.WholeRefMod"/>) or the leftmost position alone.</param>
    internal static BitStart BitStartOf(Place p, BitAlignmentRule rule)
    {
        long? extra = 0;
        Place core = p;
        while (core is PlaceDecorator dec)
        {
            if (core is RefModPlace rm)
            {
                if (!rule.Admits(rm.Start) || (rule.WholeRefMod && rm.Length is { } length && !rule.Admits(length)))
                    return new BitStart(null, BitStartFault.NonLiteralRefMod);
                extra += rm.Start.ConstantValue - 1;
            }
            core = dec.Inner;
        }
        // ⛔ THE TIER-B REDEFINES VIEW. A bit member of a REDEFINES class is a window over the
        // class's ONE backing, not a member path, so the walk below never saw it and the screen ACCEPTED the
        // operand unproven — a genuinely misaligned bit item crossed BY REFERENCE through any redefinition of
        // its record (measured: `05 R REDEFINES X. 10 RB1 PIC 1(3) BIT. 10 RB2 PIC 1(8) BIT.` passed RB2,
        // which starts at bit 3). The position is still statically known: §2023:13.18.44.4 GR1 — "Storage association
        // for the subject of the entry starts at the first bit of the data item referenced by data-name-2" —
        // puts every redefinition at the redefined item's own first bit, so the class canonical's start within its
        // record (the SAME §2023:8.5.1.6.3 walk, over its own parent chain) plus the member's class-relative bit
        // offset (BitWindow.ClassRelative — its in-class offset and each in-class subscript's stride) IS the
        // occurrence's start. A BASED class's runtime displacement is whole bytes and cannot move the answer.
        if (core is RedefViewPlace { Bit: { } bw, ViewItem.Class: { } viewCls })
        {
            if (bw.ClassRelative is PositionOffset { Terms: var terms } ? !terms.All(t => rule.Admits(t.Index)) : bw.ClassRelative.ConstantValue is null)
                return new BitStart(null, BitStartFault.NonLiteralSubscript);
            // an unmodelled chain has no start bit — never reject
            return new BitStart(BitLayout.StartBitInRecord(viewCls.Canonical) + bw.ClassRelative.ConstantValue + extra, BitStartFault.None);
        }
        AccessPath? path = core switch { MemberPlace mp => mp.Path, DynTablePlace dp => dp.Path, _ => null };
        if (path is null) return new BitStart(null, BitStartFault.None);
        var chain = new List<DataItem>();
        for (var d = core.Item; d is not null; d = d.Parent) chain.Insert(0, d);
        var subs = new Queue<Position>();
        foreach (var seg in path.Segments)
        {
            if (seg is FixedTableSegment ft) subs.Enqueue(ft.OneBasedIndex);
            else if (seg is DynTableSegment dt) subs.Enqueue(dt.OneBasedIndex);
        }
        long? bit = 0;
        for (int i = 0; i < chain.Count; i++)
        {
            if (i > 0)
            {
                int within = BitLayout.StartBitWithin(chain[i - 1], chain[i]);
                if (within < 0) return new BitStart(null, BitStartFault.None);
                bit += within;
            }
            bool tabled = chain[i].Occurs is not null || chain[i].IsDynamicTable || chain[i].OccursSpec is not null;
            if (tabled && subs.Count > 0)
            {
                var subscript = subs.Dequeue();
                if (!rule.Admits(subscript)) return new BitStart(null, BitStartFault.NonLiteralSubscript);
                bit = bit is { } at && subscript.ConstantValue is { } k
                    ? RecordLayout.Plus(at, RecordLayout.Product(k - 1, BitLayout.StrideBits(chain[i])))   // a SUBSCRIPT stride — ALIGNED strides whole bytes (§2023:13.18.1.4 GR2)
                    : null;
            }
        }
        return new BitStart(bit + extra, BitStartFault.None);
    }
}
