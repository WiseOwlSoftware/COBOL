// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Validation.EditionGates;

/// <summary>The edition gate of <c>CobolIdentification.g4</c>: the source-element headers, the IDENTIFICATION DIVISION paragraphs
/// and the OPTIONS paragraph.</summary>
internal sealed class IdentificationConstructGate(ConformanceWalk walk) : ConstructGate(walk)
{
    /// <inheritdoc/>
    public override void Register(ConstructGateMap map)
    {
        map.On<CobolParserCore.AuthorParagraphContext>(CheckAuthorParagraph);
        map.On<CobolParserCore.InstallationParagraphContext>(CheckInstallationParagraph);
        map.On<CobolParserCore.DateWrittenParagraphContext>(CheckDateWrittenParagraph);
        map.On<CobolParserCore.DateCompiledParagraphContext>(CheckDateCompiledParagraph);
        map.On<CobolParserCore.SecurityParagraphContext>(CheckSecurityParagraph);
        map.On<CobolParserCore.RemarksParagraphContext>(CheckRemarksParagraph);
        map.On<CobolParserCore.IdentificationDivisionContext>(CheckIdentificationDivision);
        map.On<CobolParserCore.ExternalizedNamePhraseContext>(CheckExternalizedNamePhrase);
        map.On<CobolParserCore.FunctionIdParagraphContext>(CheckFunctionIdParagraph);
        map.On<CobolParserCore.PrototypePhraseContext>(CheckPrototypePhrase);
        map.On<CobolParserCore.ProgramIdAttributesContext>(CheckProgramIdAttributes);
        map.On<CobolParserCore.OptionsParagraphContext>(CheckOptionsParagraph);
        map.On<CobolParserCore.ArithmeticMethodContext>(CheckArithmeticMethod);
        map.On<CobolParserCore.DefaultRoundedClauseContext>(CheckDefaultRoundedClause);
        map.On<CobolParserCore.IntermediateRoundingClauseContext>(CheckIntermediateRoundingClause);
        map.On<CobolParserCore.FloatBinaryClauseContext>(CheckFloatBinaryClause);
        map.On<CobolParserCore.FloatDecimalClauseContext>(CheckFloatDecimalClause);
        map.On<CobolParserCore.OptionsInitializeClauseContext>(CheckOptionsInitializeClause);
    }

    /// <summary>The five identification comment paragraphs — obsolete '85 elements deleted 2002 (one registry row, the
    /// paragraph named per site).</summary>
    private void CheckAuthorParagraph(CobolParserCore.AuthorParagraphContext ctx) =>
        Check(Constructs.IdentificationCommentsRemoved2002, "the AUTHOR paragraph");

    private void CheckInstallationParagraph(CobolParserCore.InstallationParagraphContext ctx) =>
        Check(Constructs.IdentificationCommentsRemoved2002, "the INSTALLATION paragraph");

    private void CheckDateWrittenParagraph(CobolParserCore.DateWrittenParagraphContext ctx) =>
        Check(Constructs.IdentificationCommentsRemoved2002, "the DATE-WRITTEN paragraph");

    private void CheckDateCompiledParagraph(CobolParserCore.DateCompiledParagraphContext ctx) =>
        Check(Constructs.IdentificationCommentsRemoved2002, "the DATE-COMPILED paragraph");

    private void CheckSecurityParagraph(CobolParserCore.SecurityParagraphContext ctx) =>
        Check(Constructs.IdentificationCommentsRemoved2002, "the SECURITY paragraph");

    /// <summary>REMARKS — in no held edition: the X3.23-1985 Identification Division general format
    /// (§1985:VI.3.2.1.1) prints only PROGRAM-ID and the five comment paragraphs above, the CODASYL Journal of
    /// Development 1968 having deleted REMARKS (§1985:A.2.5). The grammar recognizes it only so every edition
    /// refuses it by name, and <c>--permissive</c> warns instead.</summary>
    private void CheckRemarksParagraph(CobolParserCore.RemarksParagraphContext ctx) =>
        Check(Constructs.RemarksRemoved85, "the REMARKS paragraph");

    /// <summary>A program or function source unit WITHOUT the IDENTIFICATION DIVISION header (ISO §2023:11.2.1 prints
    /// `[ IDENTIFICATION DIVISION. ]` in brackets): a 2002 relaxation — X3.23-1985 required the header.
    /// The class, factory, object, interface and method units reach the same optional header through
    /// their own rules (Core/CobolOO.g4), whose units are themselves 2002 introductions gated elsewhere.</summary>
    private void CheckIdentificationDivision(CobolParserCore.IdentificationDivisionContext ctx)
    {
        if (ctx.IDENTIFICATION() is null)
            Check(Constructs.IdentificationHeaderOptional2002, "a source unit without the IDENTIFICATION DIVISION header");
    }

    /// <summary>The AS externalized-name phrase (ISO §2023:8.3.2.2 2)) wherever an identification-division
    /// paragraph prints it — PROGRAM-ID §2023:11.10.2, FUNCTION-ID §2023:11.5.2, CLASS-ID §2023:11.3.2, INTERFACE-ID
    /// §2023:11.6.2, METHOD-ID §2023:11.7.2 — and on §2023:12.3.8.2's program-specifier, which shares the grammar rule.
    /// A 2002 introduction: X3.23-1985's PROGRAM-ID paragraph has no AS phrase and AS is user-definable
    /// there (the user-word-as-2002 twin). ONE arm for one rule, so a sixth AS site is gated by writing
    /// `externalizedNamePhrase?` and nothing else. The specifier's OWN
    /// repository-program-2002 gate stands beside this one exactly as options-paragraph-2002 stands beside
    /// arithmetic-standard-2002 — two true statements about one line of source.</summary>
    private void CheckExternalizedNamePhrase(CobolParserCore.ExternalizedNamePhraseContext ctx)
    {
        Check(Constructs.ExternalizedNameAs2002, "the AS externalized-name phrase");
    }

    /// <summary>The FUNCTION-ID paragraph of a function DEFINITION (§2023:11.5 Format 1) — with its END FUNCTION marker
    /// (§2023:10.7.2), a COBOL-2002 introduction (row FMT-10.7.2). The prototype format is gated once,
    /// on its <c>prototypePhrase</c>, by <see cref="CheckPrototypePhrase"/>; END FUNCTION closing a PROGRAM-ID
    /// unit is §2023:10.6.1's keyword rule at every edition (<c>SourceUnitShape</c>), so recognizing the paragraph
    /// covers every END FUNCTION an 85 source can write.</summary>
    private void CheckFunctionIdParagraph(CobolParserCore.FunctionIdParagraphContext ctx)
    {
        if (ctx.prototypePhrase() is null)
            Check(Constructs.FunctionDefinition2002, "a FUNCTION-ID paragraph (user-defined function definition)");
    }

    /// <summary>The IS PROTOTYPE tail — FUNCTION-ID's prototype format and §2023:11.10.2 Format 2 (PROGRAM-ID), both
    /// COBOL-2002 introductions. ONE parse node, <c>prototypePhrase</c>, identifies both, so the gate is
    /// recognition-fired here. It is not a BOUND-arm check over <c>BoundUnit.IsPrototype</c>:
    /// a parse rule identifies the construct, and the placement rule puts a recognition gate on the parse arm.</summary>
    private void CheckPrototypePhrase(CobolParserCore.PrototypePhraseContext ctx)
    {
        if (ctx.Parent is CobolParserCore.FunctionIdParagraphContext)
            Check(Constructs.FunctionPrototype2002, "a FUNCTION-ID … IS PROTOTYPE (function prototype)");
        else
            Check(Constructs.ProgramPrototype2002, "a PROGRAM-ID … IS PROTOTYPE (program prototype)");
    }

    /// <summary>PROGRAM-ID … RECURSIVE (ISO §2023:11.10) — a 2002 introduction. Recognized by TOKEN TYPE within
    /// the attribute list (the END-ACCEPT scan idiom), never by word text — the AS phrase is a sibling
    /// of the attribute list, not a member of it, so it cannot collide.</summary>
    private void CheckProgramIdAttributes(CobolParserCore.ProgramIdAttributesContext ctx)
    {
        if (FindsToken(ctx, CobolLexer.RECURSIVE))
            Check(Constructs.ProgramIdRecursive2002, "PROGRAM-ID … RECURSIVE");
    }

    private static bool FindsToken(Antlr4.Runtime.Tree.IParseTree node, int tokenType)
    {
        if (node is Antlr4.Runtime.Tree.ITerminalNode t) return t.Symbol.Type == tokenType;
        for (int i = 0; i < node.ChildCount; i++)
            if (FindsToken(node.GetChild(i), tokenType)) return true;
        return false;
    }

    /// <summary>The OPTIONS paragraph (ISO §2023:11.9) — a 2002 introduction (§2002:11.8.1 prints
    /// `OPTIONS. [ arithmetic-clause ] [ entry-convention-clause ] .` and §2002:F.1 item 6 adds the reserved
    /// word OPTIONS). The binder still returns <c>OptionsModel.Default</c> below 2002 (silent routing — this
    /// arm owns the diagnostic). The 2014-only clauses have their own checks below.</summary>
    private void CheckOptionsParagraph(CobolParserCore.OptionsParagraphContext ctx) =>
        Check(Constructs.OptionsParagraph2002, "the OPTIONS paragraph");

    /// <summary>The ARITHMETIC clause's mode keywords (ISO §2023:11.9.5). STANDARD is the dual-window
    /// 2002 mode: introduced 2002, obsolete 2014, DROPPED by 2023 (Annex E.2 item 21 — use STANDARD-DECIMAL);
    /// the Removed verdict is error-strict / warning-permissive (a permissive 2023 compile continues under
    /// standard arithmetic). STANDARD-BINARY / STANDARD-DECIMAL are 2014 keywords of the 2002 clause, so their introduction
    /// edges are here (NATIVE needs none: the paragraph row IS its introduction).</summary>
    private void CheckArithmeticMethod(CobolParserCore.ArithmeticMethodContext ctx)
    {
        if (ctx.STANDARD() is not null)
            Check(Constructs.ArithmeticStandard2002, "ARITHMETIC IS STANDARD");
        if (ctx.STANDARD_DECIMAL() is not null)
            Check(Constructs.ArithmeticStandardDecimal2014, "ARITHMETIC IS STANDARD-DECIMAL");
        if (ctx.STANDARD_BINARY() is not null)
            Check(Constructs.ArithmeticStandardBinary2014, "ARITHMETIC IS STANDARD-BINARY");
    }

    // The 2014 OPTIONS clauses (ISO §2023:11.9.6-§2023:11.9.11): the paragraph is 2002's, and each 2014 clause has its own introduction
    // row. ENTRY-CONVENTION is not one of them: the clause is in ISO/IEC 1989:2002 (§2002:11.8.5, ENTRY-CONVENTION IS
    // entry-convention-name-1), and at 2002 COBOL is the entry-convention-name this implementation defines (§2002:11.8.5.3 GR2: its
    // meaning is implementor-defined; docs/CONFORMANCE.md 2002-DOC-B.1-44 shares DOC-A.1-64), the convention 2014 made the
    // format's COBOL alternative, so no edition edge falls inside the clause.

    /// <summary>DEFAULT ROUNDED (ISO §2023:11.9.6) — a 2014 clause of the 2002 OPTIONS paragraph.</summary>
    private void CheckDefaultRoundedClause(CobolParserCore.DefaultRoundedClauseContext ctx) =>
        Check(Constructs.OptionsDefaultRounded2014, "the DEFAULT ROUNDED clause");

    /// <summary>INTERMEDIATE ROUNDING (ISO §2023:11.9.11) — a 2014 clause of the 2002 OPTIONS paragraph.</summary>
    private void CheckIntermediateRoundingClause(CobolParserCore.IntermediateRoundingClauseContext ctx) =>
        Check(Constructs.OptionsIntermediateRounding2014, "the INTERMEDIATE ROUNDING clause");

    /// <summary>FLOAT-BINARY (ISO §2023:11.9.8) — a 2014 clause of the 2002 OPTIONS paragraph.</summary>
    private void CheckFloatBinaryClause(CobolParserCore.FloatBinaryClauseContext ctx) =>
        Check(Constructs.OptionsFloatBinary2014, "the FLOAT-BINARY clause");

    /// <summary>FLOAT-DECIMAL (ISO §2023:11.9.9) — a 2014 clause of the 2002 OPTIONS paragraph.</summary>
    private void CheckFloatDecimalClause(CobolParserCore.FloatDecimalClauseContext ctx) =>
        Check(Constructs.OptionsFloatDecimal2014, "the FLOAT-DECIMAL clause");

    /// <summary>OPTIONS INITIALIZE (ISO §2023:11.9.10) — a 2023 clause of the 2002 OPTIONS paragraph (Annex E §2023:E.3.3
    /// item 33: a NEW 2023 clause using already-reserved words, not a 2014 clause).</summary>
    private void CheckOptionsInitializeClause(CobolParserCore.OptionsInitializeClauseContext ctx) =>
        Check(Constructs.OptionsInitialize2023, "the OPTIONS INITIALIZE clause");
}
