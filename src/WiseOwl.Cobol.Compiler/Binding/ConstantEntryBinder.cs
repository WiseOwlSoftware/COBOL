// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Globalization;
using Antlr4.Runtime.Tree;
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Expressions;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Frontend.Preprocessor;

using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding;

using Core = CobolParserCore;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Compiler.Symbols;

/// <summary>
/// THE CONSTANT-ENTRY BINDER of one unit (kb/Work PB2358; ISO/IEC 1989:2023 §2023:13.10 constant entry + §2023:13.18.15 CONSTANT
/// RECORD; P10 Step 15). A constant entry defines a COMPILE-TIME substitution: §2023:13.10.4 GR1/GR3 make every
/// reference to constant-name-1 "as if [the] literal were written where constant-name-1 is written" — so a
/// constant occupies NO storage and produces NO <see cref="DataItem"/>; <see cref="BindConstantEntry"/> folds
/// the entry into the unit's symbol table (<c>ConstantNames.cs</c>), and the reference
/// chokepoints substitute the literal:
/// <list type="bullet">
/// <item><c>ExpressionBinder.FieldOperand</c> / <c>RefExpr</c> — the ONE dataReference→operand/expression
/// mappings every verb consumes (MOVE/DISPLAY sources, relations, PERFORM TIMES, arithmetic);</item>
/// <item><c>SubscriptBinder.ResolveSubscriptName</c> — subscript positions (§2023:13.10.3 SR2: an integer
/// constant-name stands where the format specifies an integer);</item>
/// <item><see cref="IntegerOperandValue"/> — every integer-n position (the OCCURS bounds, the report-writer LINE, COLUMN,
/// NEXT GROUP, PAGE and STEP integers, RESERVE, BLOCK CONTAINS, RECORD CONTAINS, DYNAMIC LENGTH LIMIT, PICTURE LOCALE
/// SIZE and the SYMBOLIC CHARACTERS ordinals; SR2, via the <c>integerOperand</c> grammar rule — and LINAGE's
/// "data-name-1 or integer-1" operands, whose constant-name parses as the data-name arm: <see cref="ConstantOperandValue"/>);</item>
/// <item><see cref="ExpandPicConstants"/> — PICTURE repetition <c>X(K)</c> (SR2 second sentence);</item>
/// <item><c>ExtractValue</c> — a VALUE-clause constant-name operand substitutes its raw literal text (the
/// text-plumbed data path, the ConcatFolder RawText precedent);</item>
/// <item><c>ExpressionBinder.ResolveReceiving</c> — a constant-name as a receiving operand rejects
/// (<c>COBOL1548</c> — a literal cannot be a receiver; SR2 permits a constant only where a LITERAL is
/// permitted).</item>
/// </list>
/// The four AS forms (§2023:13.10.2): <b>AS literal-1</b> (GR1/GR2 — the constant IS the literal, class and
/// category preserved; a single numeric literal in the arithmetic-expression position re-classifies as a
/// literal per SR1, so <c>AS 0.25</c> keeps its non-integer value); <b>AS arithmetic-expression-1</b>
/// (GR4 — evaluated per §2023:7.3.6 compile-time arithmetic: no exponentiation SR1a, fixed-point numeric literal
/// operands SR1b — a constant-name operand substitutes its literal per §2023:13.10.3 SR2/GR1, with SR4/SR5 ruling
/// out circularity — no division by zero SR1c, the final result truncated to its integer part §2023:7.3.6.3 GR3;
/// intermediate results ride the edition's compile-time arithmetic mode, <see cref="CompileTimeArithmetic.For"/> —
/// standard arithmetic at 2002, standard-decimal at 2014, the documented .NET <see cref="decimal"/> mode from 2023, kb/Work PB1592);
/// <b>AS LENGTH OF data-name-2</b> (GR6 — the value of the §2023:15.50 LENGTH function: <c>ItemLength.Positions</c>,
/// THE §2023:15.50.4 RV1/r2/r3 fold the FUNCTION LENGTH binder reads, which is maximum-allocation based so the GR6
/// occurs-depending exception holds); <b>AS BYTE-LENGTH OF data-name-1</b> (GR5 — the value of the §2023:15.14
/// BYTE-LENGTH function: <c>DataItem.ByteWidth</c>, the fold FUNCTION BYTE-LENGTH reads; the same binder and the same
/// SR3/SR10/SR12 screens as LENGTH OF, kb/Work PB1227).
/// The <b>FROM compilation-variable-name-1</b> form (GR1/GR2 — the &gt;&gt;DEFINE tie-in) reads the group's
/// compilation-variable TIMELINE at the entry's own line (<see cref="BindConstantFrom"/>; §2023:7.3.11.4 GR1, §2023:13.10.3
/// SR8 — kb/Work PB1368): the conditional-compilation driver records every DEFINE in the resultant line frame, PUSH/POP
/// revoke as they do for every directive state, and the binder receives it through <c>DirectiveResults</c>. That
/// timeline IS ordered: §2023:7.3.11.4 GR1 scopes a definition to the text that follows the DEFINE.
/// <para>⛔ THE CONSTANT ENTRIES THEMSELVES ARE NOT ORDERED (kb/Work PB1231). No clause of §2023:13.10 or §2023:8.4 makes a
/// reference follow the constant entry it names, and §2023:13.10.3 SR4/SR5 — a length or a value "shall not be dependent,
/// directly or indirectly, upon the value of constant-name-1" — could not be broken if one had to. So every entry is
/// DECLARED before anything binds (<see cref="DeclareDataEntries"/>), <c>SymbolTable.Identify</c> binds one on demand,
/// a re-entry is the reported cycle, and a length phrase may measure an item described later
/// (<see cref="LengthOperandItem"/>; the record-order half is <c>DataBinder.EntryOrder.cs</c>). It used to be filled
/// in declaration order, and every reference that preceded its entry was refused as undefined.</para>
/// </summary>
internal sealed class ConstantEntryBinder(DataBinder owner)
{
    // The constant-names themselves (each element's declared and bound entries, a method's other words, the containers'
    // GLOBAL constants) and their resolution are SymbolTable's (ConstantNames.cs; docs/rearchitecture/DESIGN-listing.md
    // section 6.7.1, listing step 6b slice 3): this binder declares the entries, binds them in order or on the table's
    // demand, and reads a constant-name only through SymbolTable.Identify.

    /// <summary>The constant a written word names here (<see cref="SymbolTable.Identify{T}(Antlr4.Runtime.ParserRuleContext, NameClassOf{T}, bool, NameReach, ReportSite)"/>'s
    /// constant arm, which binds a declared entry on demand), or null.</summary>
    private ConstantDef? ConstantNamed(Antlr4.Runtime.ParserRuleContext written, bool report) =>
        owner.Symbols.Identify(written, NameClasses.Constant, report)?.Symbol;

    // ── Declaration before binding (kb/Work PB1231) ──────────────────────────────────────────────────────────────

    /// <summary>Every constant entry declared in this binder, its methods' included, by its body — how an in-order walk
    /// finds the declaration it has reached.</summary>
    private readonly Dictionary<Core.ConstantEntryBodyContext, DeclaredConstant> _constantByBody = [];

    /// <summary>The constant entries being evaluated, outermost first: the demand chain a circular reference closes.</summary>
    private readonly List<DeclaredConstant> _constantsInProgress = [];

    /// <summary>Collect every constant entry under <paramref name="scope"/> (a DATA DIVISION, or a method's) BEFORE any
    /// of it binds, and every data description entry's place in its section (<see cref="DeclareDataEntryRuns"/>), so a
    /// reference can name an entry that follows it. A method's entries join the method's own table, beside every other
    /// word its data division defines (<c>ConstantNames.DeclareMethodWord</c>; §2023:11.7.4 GR5, kb/Work PB3164).</summary>
    internal void DeclareDataEntries(Core.DataDivisionContext? scope)
    {
        if (scope is null) return;
        var method = owner.Oo.BindingMethodScope;
        bool inTypeDeclaration = false;   // the walk is inside a level-1 TYPEDEF entry's subordinate entries
        foreach (var node in ParseTreeWalk.Descendants(scope))
        {
            if (node is Core.ReportDescriptionEntryContext rd) owner.Symbols.Reports.DeclareReportEntries(rd);
            if (node is Core.DataDescriptionEntryContext record && DataBinder.EntryLevel(record) is 1 or 77)
                inTypeDeclaration = record.dataDescriptionBody()?.dataDescriptionClauses()?.dataDescriptionClause()
                    .Any(static c => c.typedefClause() is not null) == true;
            switch (node)
            {
                case Core.DataDescriptionEntryContext e when e.dataDescriptionBody()?.constantEntryBody() is { } b:
                    DeclareConstant(e, e.levelNumber(), e.dataName(), b);
                    break;
                case Core.ConstantEntryContext c when c.constantEntryBody() is { } b:
                    DeclareConstant(c, c.levelNumber(), c.dataName(), b);
                    break;
                // A method's data-names, condition-names, index-names and type-names hide its object's words (§2023:11.7.4
                // GR5); the names inside one of its type declarations hide nothing (§2023:13.18.58.4 GR1).
                case Core.DataDescriptionEntryContext e when method is not null && e.dataName()?.GetText() is { } n
                        && !(inTypeDeclaration && DataBinder.EntryLevel(e) is not (1 or 77)):
                    owner.Symbols.Constants.DeclareMethodWord(method, n);
                    break;
                case Core.IndexNameListContext ix when method is not null && !inTypeDeclaration:
                    foreach (var w in ix.cobolWord()) owner.Symbols.Constants.DeclareMethodWord(method, w.GetText());
                    break;
            }
        }
        owner.DeclareDataEntryRuns(scope);
    }

    /// <summary>Declare one constant entry in the source element being bound — the method whose data is being bound,
    /// else this unit (kb/Work PB3164) — once, whichever walk reaches it first. A local declaration SHADOWS a
    /// container's GLOBAL constant of the same name from here on (§2023:8.4.6; kb/Work PB1009), whether or not its own bind
    /// succeeds.</summary>
    private DeclaredConstant DeclareConstant(Antlr4.Runtime.ParserRuleContext entry, Core.LevelNumberContext level,
        Core.DataNameContext? nameCtx, Core.ConstantEntryBodyContext body)
    {
        if (_constantByBody.TryGetValue(body, out var known)) return known;
        var d = new DeclaredConstant(entry, level, nameCtx, body, owner.Oo.BindingMethodScope);
        _constantByBody[body] = d;
        // Every entry that writes a name is a declaration the symbol table enters (a FILLER one too: the data map lists it); only a
        // constant-name joins the table's names (DESIGN-listing.md section 6.7.1, "Step 6b, the entry ids").
        if (nameCtx?.GetText() is { } name)
            owner.Symbols.Constants.Declare(d, named: !CobolNames.Same(name, "FILLER"));
        return d;
    }

    /// <summary>Bind every constant entry nothing has bound yet — the last step of the data division's bind, so the
    /// procedure division and every contained program see a complete table. A length phrase still waiting for its
    /// operand is decided now: its operand is bound by this point, or it is not defined.</summary>
    internal void BindRemainingConstants()
    {
        foreach (var d in _constantByBody.Values.ToList())
            if (d.State is not ConstantBindState.Finished) BindDeclaredConstant(d, demanded: true);
    }

    /// <summary>Bind one declared constant entry, in source order (<paramref name="demanded"/> false — reached by the
    /// section's walk) or on demand (a reference needs its value now). A re-entry while it is evaluating closes a
    /// circular dependence: reported once, as §2023:13.10.3 SR4 when a length phrase is on the cycle and SR5 otherwise. A
    /// length phrase whose operand is described LATER waits (<see cref="ConstantBindState.Postponed"/>) when reached in
    /// order, and is bound when first demanded or at <see cref="BindRemainingConstants"/>, whichever comes first.</summary>
    internal void BindDeclaredConstant(DeclaredConstant d, bool demanded)
    {
        switch (d.State)
        {
            case ConstantBindState.Finished:
                return;
            case ConstantBindState.Evaluating:
                ReportConstantCycle(d);
                return;
            case ConstantBindState.Postponed when !demanded:
                return;
        }
        using var _ = owner.Edition.At(d.Entry);
        string? name = d.NameCtx?.GetText();
        string where = $"constant entry '{name ?? "?"}'";
        if (!d.Screened)
        {
            d.Screened = true;
            // §2023:13.10.2: the general format admits level {1 | 01} only, and constant-name-1 is mandatory.
            if (d.Level.GetText() is not ("1" or "01"))
                owner.Edition.Error(DiagnosticCatalog.ConstantEntryRule,
                    $"{where}: a constant entry shall have level-number 1 or 01 (ISO §2023:13.10.2)");
            if (name is null || CobolNames.Same(name, "FILLER"))
            {
                owner.Edition.Error(DiagnosticCatalog.ConstantEntryRule,
                    "a constant entry shall be named — constant-name-1 is required (ISO §2023:13.10.2)");
                d.State = ConstantBindState.Finished;
                return;
            }
            owner.DeclareUserWord(name, UserWordKind.ConstantName);   // §2023:8.3.2.2 — the one declaration funnel (kb/Work PB1083)
        }
        if (name is null) { d.State = ConstantBindState.Finished; return; }

        d.State = ConstantBindState.Evaluating;
        _constantsInProgress.Add(d);
        ConstantDef? def;
        bool waits = false;
        try
        {
            def = EvaluateConstantEntry(d.Body, name, d.Level.Start.Line, where, demanded, out waits);
        }
        finally
        {
            _constantsInProgress.Remove(d);
        }
        if (waits)
        {
            d.State = ConstantBindState.Postponed;
            return;
        }
        d.State = ConstantBindState.Finished;
        if (def is null) return;
        d.Def = def;   // what the entry stands for, which the finished symbol table reads off the entry's symbol (SymbolTableFinish)

        // §2023:13.10.3 SR9: "If constant-name-1 duplicates another constant-name, the specification of
        // arithmetic-expression-1, literal-1, data-name-1, data-name-2, or compilation-variable-name-1 shall be the
        // same as specified in the other constant-name" — the SPECIFICATIONS, as written, not the values they fold to
        // (kb/Work PB1230: `AS 5` then `AS 2 + 3`, and `AS LENGTH OF W` then `AS 7`, compared equal by value and
        // compiled). ⚠ DETERMINATION: "the same" is text-word equality under the ONE matcher the standard itself
        // defines for comparing written text (§2023:7.2.3.4 GR9c), COPY REPLACING — separators collapse to a space, COBOL
        // words compare without regard to case), so `AS 5` / `AS 05` / `AS +5` are three specifications. The two
        // entries are compared whichever binds first (an entry may now be bound on demand, out of source order).
        // ⚠ DETERMINATION (kb/Work PB1009): SR9's "duplicates another constant-name" is read within one source element
        // — a contained program's own declaration SHADOWS a container's GLOBAL constant of the same name
        // (DeclareConstant drops the inherited one), never a cross-element obligation to repeat its specification.
        // So the entries compared are those of the entry's own element (d.Method): a METHOD is a source element of its
        // own (§2023:3.164; kb/Work PB3164), and two methods, or a method and its object, may each declare the name freely.
        if (owner.Symbols.Constants.BindConstant(d, def) is { } prior)
        {
            if (!WiseOwl.Cobol.Frontend.Preprocessor.TextWordSequence.Matches(prior.Specification, def.Specification,
                    owner.Edition.Edition.HasCompilerDirectives))
                owner.Edition.Error(DiagnosticCatalog.ConstantEntryRule, $"{where}: duplicates constant-name "
                    + $"'{prior.Name}' with a different specification ('{def.Specification}', where the other entry "
                    + $"specifies '{prior.Specification}') — a duplicated constant-name shall carry the same "
                    + "specification (ISO §2023:13.10.3 SR9)");
            return;
        }
    }

    /// <summary>Does <paramref name="written"/> name a constant entry being evaluated now, closing a circular dependence? The table
    /// answers which entry it re-enters (<see cref="ConstantNames.ReenteredConstant"/>) and this binder reports the cycle there, once
    /// (<see cref="ReportConstantCycle"/>); the caller recovers silently.</summary>
    private bool ClosesConstantCycle(Antlr4.Runtime.ParserRuleContext written)
    {
        if (owner.Symbols.Constants.ReenteredConstant(written) is not { } reentered) return false;
        ReportConstantCycle(reentered);
        return true;
    }

    /// <summary>Report the circular dependence <paramref name="reentered"/> closes, once, at that entry: the chain of
    /// entries being evaluated from it back to itself. §2023:13.10.3 SR4 when a length phrase is on the cycle (the length of
    /// its data-name then depends on the constant), SR5 otherwise (the value of its literals does).</summary>
    private void ReportConstantCycle(DeclaredConstant reentered)
    {
        if (reentered.CycleReported) return;
        reentered.CycleReported = true;
        int from = _constantsInProgress.IndexOf(reentered);
        var cycle = _constantsInProgress.Skip(Math.Max(from, 0)).ToList();
        string path = string.Join(" → ", cycle.Append(reentered).Select(c => c.NameCtx?.GetText() ?? "?"));
        string name = reentered.NameCtx?.GetText() ?? "?";
        using var _ = owner.Edition.At(reentered.Entry);
        owner.Edition.Error(DiagnosticCatalog.ConstantEntryRule, cycle.Any(c => c.IsLengthPhrase)
            ? $"constant entry '{name}': circular dependence ({path}) — the length of the LENGTH OF / BYTE-LENGTH OF "
                + $"operand depends, directly or indirectly, on the value of '{name}' (ISO §2023:13.10.3 SR4)"
            : $"constant entry '{name}': circular dependence ({path}) — its value depends, directly or indirectly, on "
                + $"the value of '{name}' itself (ISO §2023:13.10.3 SR5)");
    }

    /// <summary>Is the token <paramref name="name"/> an INTEGER constant-name — the shape §2023:13.10.3 SR2 admits where a format
    /// specifies an integer literal ("If constant-name-1 is an integer, …"; GR3 for the expression and length
    /// forms)?</summary>
    private bool IsIntegerConstant(Antlr4.Runtime.IToken name) =>
        owner.Symbols.Identify(WrittenWord.Of(name), NameClasses.Constant, report: true)?.Symbol
            is { Category: PicCategory.Numeric, IntegerText: not null };

    /// <summary>The constant a BARE (unqualified, unsubscripted) data reference names, or null. A constant-name
    /// takes no qualifiers, subscripts, or reference-modification — it substitutes a literal (§2023:13.10.4 GR1) —
    /// so any suffixed reference falls through to ordinary resolution.</summary>
    internal ConstantDef? ConstantOf(Core.DataReferenceContext dref) =>
        dref.dataReferenceSuffix().Length == 0 && dref.cobolWord() is { } w ? ConstantNamed(w, report: true) : null;

    // ── The constant-entry bind (§2023:13.10) ─────────────────────────────────────────────────────────────────────

    /// <summary>The section walk has REACHED one constant entry (§2023:13.10.2 general format) — the
    /// <c>constantEntryBody</c> of a <c>dataDescriptionBody</c> (a record area, WORKING-STORAGE, LOCAL-STORAGE,
    /// LINKAGE) or of a <c>constantEntry</c> standing in the REPORT SECTION (§2023:13.8.2, kb/Work PB1226). Both spell
    /// the same body, so the caller passes the host entry (the diagnostic anchor), the entry's level-number, its
    /// optional name and the body. The entry binds here unless a reference bound it already, or it waits for an
    /// operand described later (<see cref="BindDeclaredConstant"/>, kb/Work PB1231). Produces NO <see cref="DataItem"/> (§2023:13.10.4 GR1/GR3 — a constant is a substitution, not storage). The
    /// COBOL-2002 introduction gate is the VersionConformancePass parse arm (<c>VisitConstantEntryBody</c> →
    /// constant-entry-2002 → COBOL0900 below 2002), NOT here (the binder stays edition-agnostic — Step E).</summary>
    internal void BindConstantEntry(
        Antlr4.Runtime.ParserRuleContext entry, Core.LevelNumberContext level, Core.DataNameContext? nameCtx,
        Core.ConstantEntryBodyContext body)
    {
        // The entry was declared before anything bound (DeclareDataEntries); a host the declaration walk did not
        // reach is declared here, so the in-order walk never depends on that walk's coverage.
        BindDeclaredConstant(DeclareConstant(entry, level, nameCtx, body), demanded: false);
    }

    /// <summary>The value of one constant entry's operand (§2023:13.10.2's AS / FROM alternatives). <paramref name="waits"/>
    /// is set when a length phrase names a data item described LATER and the entry was reached in order
    /// (<paramref name="demanded"/> false): the entry waits rather than reorder the data division for a value nothing
    /// has asked for yet.</summary>
    private ConstantDef? EvaluateConstantEntry(
        Core.ConstantEntryBodyContext body, string name, int entryLine, string where, bool demanded, out bool waits)
    {
        waits = false;
        bool isGlobal = body.globalClause() is not null;
        if (body.cobolWord() is { } variable)   // FROM compilation-variable-name-1 (§2023:13.10.2)
            return BindConstantFrom(name, isGlobal, variable, entryLine, where);
        var cv = body.constantValue();
        string spec = WrittenSpecification(cv);
        return cv.LENGTH() is not null
                ? BindConstantLength(name, isGlobal, spec, cv.dataReference(), where, bytes: false, demanded, out waits)
            : cv.constantByteLengthWord() is not null
                ? BindConstantLength(name, isGlobal, spec, cv.dataReference(), where, bytes: true, demanded, out waits)
            : cv.nonNumericLiteral() is { } nn ? BindConstantStringLiteral(name, isGlobal, spec, nn, where)
            : ConstantLiteralOperand(cv.arithmeticExpression()) is { } named ? named with { Name = name, IsGlobal = isGlobal, Specification = spec }
            : BindConstantArithmetic(name, isGlobal, spec, cv.arithmeticExpression(), where);
    }

    /// <summary>The constant an AS operand written as ONE constant-name spells, or null for any other operand. The word
    /// is literal-1 — "constant-name-1 may be used anywhere that a format specifies a literal of the class and category of
    /// constant-name-1" (ISO §2023:13.10.3 SR2), and §2023:13.10.2 specifies literal-1 here — so the entry is "as if literal-1 …
    /// were written" (§2023:13.10.4 GR1) and takes that literal's class, category and text (GR2), whatever its class: an
    /// alphanumeric, national or boolean constant-name is no operand of arithmetic-expression-1, which refused it
    /// (kb/Work PB780), and a numeric one is a single numeric literal, "treated as a literal, not as an
    /// arithmetic-expression" (§2023:13.10.3 SR1), so <c>AS K</c> keeps K's 0.25 where the expression form truncates
    /// (§2023:13.10.4 GR4). A word that closes a circular dependence is left to the arithmetic path, which reports it
    /// once (§2023:13.10.3 SR5). The caller restates only the entry's own name, GLOBAL and specification (the word, SR9's
    /// subject); the named constant's <see cref="ConstantDef.WrittenLiteral"/> is literal-1 here too and is kept.</summary>
    private ConstantDef? ConstantLiteralOperand(Core.ArithmeticExpressionContext operand) =>
        SoleOperand.DataRef(operand) is { } word && !ClosesConstantCycle(word) ? ConstantOf(word) : null;

    /// <summary>The AS operand's specification as written (§2023:13.10.3 SR9's subject): its tokens' texts, one space
    /// apart. Built from the parse tree's TOKENS, not the source span, so a comment written inside a multi-line
    /// operand (<c>AS 2 *&gt; two</c> / <c>+ 3</c>) is not part of it — joined into one line, the comment would
    /// have swallowed the rest of the operand and made unequal specifications compare equal.
    /// <para>A length phrase's specification is its KEYWORD and its operand, never the optional word OF (§2023:13.10.2 does
    /// not underline it, §2023:5.2.3; kb/Work PB1225): SR9 compares "the specification of … data-name-1, data-name-2", so
    /// <c>LENGTH W</c> and <c>LENGTH OF W</c> specify the same data-name-2 and are spelled the same here, while
    /// <c>BYTE-LENGTH OF W</c> (data-name-1) stays a different specification.</para></summary>
    private static string WrittenSpecification(Core.ConstantValueContext cv)
    {
        var tokens = new List<Antlr4.Runtime.IToken>();
        SubscriptBinder.CollectLeafTokens(cv.dataReference() ?? (IParseTree)cv, tokens);
        string written = string.Join(' ', tokens.Select(t => t.Text));
        return cv.LENGTH() is not null ? "LENGTH OF " + written
            : cv.constantByteLengthWord() is not null ? "BYTE-LENGTH OF " + written
            : written;
    }

    /// <summary>FROM compilation-variable-name-1 (kb/Work PB1368, PB1228). The name is read in the &gt;&gt;DEFINE
    /// timeline AS OF THIS ENTRY'S LINE — §2023:7.3.11.4 GR1 scopes a definition to "text that follows a DEFINE directive
    /// specifying compilation-variable-name-1 without the OFF phrase", and the one place that may be used outside
    /// conditional compilation includes "a constant entry where the FROM phrase is specified":
    /// <list type="bullet">
    /// <item>§2023:13.10.3 SR8 — "Compilation-variable-name-1 shall be a compilation-variable-name for which the defined
    /// condition is currently true": never defined before the entry, last defined with OFF (§2023:7.3.11.4 GR2), or a
    /// PARAMETER the environment supplied no value for (GR4) — each refused here.</item>
    /// <item>§2023:13.10.4 GR1 — the constant is "as if … the text represented by compilation-variable-name-1 were written
    /// where constant-name-1 is written", and GR2 — its class and category are those of "the literal represented by
    /// compilation-variable-name-1" (<see cref="CtValue.Category"/>).</item>
    /// </list>
    /// The name lives in the compilation-variable namespace, never the data division's: §2023:8.3.2.2 1) lets it be spelled
    /// like any other user-defined word, so <c>FROM CQ</c> beside <c>01 CQ CONSTANT AS …</c> reads the variable.
    /// A numeric variable's text is the directive's literal, written with a period (NOTE 4 of §2023:12.3.7.4 — directives are
    /// processed before DECIMAL-POINT IS COMMA takes effect), so under the comma mode its decimal separator becomes the
    /// comma that writes the same value in this source unit.</summary>
    private ConstantDef? BindConstantFrom(
        string name, bool isGlobal, Core.CobolWordContext variable, int entryLine, string where)
    {
        string word = variable.GetText();
        if (owner.CompilationVariables.DefinitionAt(word, entryLine) is not { Value: { } value })
        {
            owner.Edition.Error(DiagnosticCatalog.ConstantEntryRule, $"{where}: FROM '{word}' — compilation-variable-name-1 "
                + "shall be a compilation-variable-name for which the defined condition is currently true (ISO §2023:13.10.3 "
                + "SR8): no >>DEFINE of it precedes the entry, or the last one specified OFF (ISO §2023:7.3.11.4 GR2) or "
                + "obtained no PARAMETER value (GR4)");
            return null;
        }
        // §2023:13.10.3 SR9 compares the specification as written; FROM and the name are the whole of it.
        string spec = "FROM " + word;
        if (value.Category == CtCategory.Numeric)
        {
            string text = owner.State.Configuration.DecimalPointIsComma ? value.Text.Replace('.', ',') : value.Text;
            string? integer = NumericLiteral.IsIntegerLiteralForm(value.Text) ? CtNumeric.ToIntegerText(value.Number) : null;
            return new ConstantDef(name, PicCategory.Numeric, text, integer, isGlobal, text, spec, WrittenLiteral: null);
        }
        var folded = VariableStringValue(value, where);
        return new ConstantDef(name, folded.Category, folded.Value, null, isGlobal, folded.RawText, spec, value.WrittenLiteral);
    }

    /// <summary>The class, category and value a STRING-class compilation variable gives the constant entry that names it
    /// in its FROM phrase (§2023:13.10.4 GR2: "the class and category of constant-name-1 is the same as that of … the
    /// literal represented by compilation-variable-name-1"). The ONE reading, shared by the data bind
    /// (<see cref="BindConstantFrom"/>) and the pre-bind reader (<c>PreBindConstants.Identify</c>), so the two cannot
    /// disagree on what a FROM constant is.</summary>
    internal static ConcatFolder.Folded VariableStringValue(CtValue value, string where) =>
        // ⛔ EVERY string category is named: a new CtCategory fails loudly here instead of binding as the last one.
        value.Category switch
        {
            CtCategory.Alphanumeric => new ConcatFolder.Folded(PicCategory.Alphanumeric, value.Text),
            CtCategory.National => new ConcatFolder.Folded(PicCategory.National, value.Text),
            CtCategory.Boolean => new ConcatFolder.Folded(PicCategory.Boolean, value.Bits!.Bits),
            _ => throw new InvalidOperationException($"{where}: compile-time category {value.Category} has no "
                + "constant-entry class — CtCategory grew a member this binder does not read"),
        };

    /// <summary>AS literal-1 for the STRING classes (§2023:13.10.4 GR1/GR2 — the constant is the literal; class and
    /// category preserved). A §2023:8.8.3 concatenation expression folds to its equivalent single literal FIRST
    /// (GR3 of §2023:8.8.3.3 — the ConcatFolder chokepoint), so <c>AS "A" &amp; "B"</c> is the literal "AB". A
    /// figurative constant is rejected (§2023:13.10.3 SR6).</summary>
    private ConstantDef? BindConstantStringLiteral(
        string name, bool isGlobal, string spec, Core.NonNumericLiteralContext nn, string where)
    {
        if (nn.concatenationExpression() is { } ce)
        {
            // A concatenation is "equivalent to a literal" (§2023:8.8.3.3 GR3), never one written literal token.
            var folded = ConcatFolder.Fold(ce, owner.Edition, owner.LiteralEnv);
            return new ConstantDef(name, folded.Category, folded.Value, null, isGlobal, folded.RawText, spec, WrittenLiteral: null);
        }
        if (nn.figurativeConstant() is not null)
        {
            owner.Edition.Error(DiagnosticCatalog.ConstantEntryRule, $"{where}: literal-1 shall not be a figurative "
                + $"constant (ISO §2023:13.10.3 SR6; '{WrittenSource.Of(nn)}')");
            return null;
        }
        // The predefined NULL is an identifier, not literal-1, and §2023:13.10.3 SR7 makes every operand of
        // arithmetic-expression-1 a literal — so no alternative of the AS operand admits it (kb/Work PB1427; this
        // decoder used to take it for the boolean arm and threw).
        if (nn.predefinedNull() is not null)
        {
            PredefinedNullRule.Report(owner.Edition, $"the AS operand of {where}, which is literal-1 or an arithmetic "
                + "expression whose operands are all literals (ISO §2023:13.10.2; §2023:13.10.3 SR7)");
            return null;
        }
        var token = LiteralTokenValue(nn, where);
        return new ConstantDef(name, token.Category, token.Value, null, isGlobal, token.RawText, spec, nn.GetText());
    }

    /// <summary>The class, category and value of a nonnumeric literal written as ONE literal token — an alphanumeric,
    /// hexadecimal, national or boolean literal (§2023:13.10.4 GR2 for a constant entry's literal-1). The caller has already
    /// taken the concatenation, figurative and NULL alternatives. The ONE decoder, shared by the data bind
    /// (<see cref="BindConstantStringLiteral"/>), the pre-bind reader (<c>PreBindConstants.Identify</c>) and the AS-phrase
    /// screen (<see cref="ExternalizedName"/>), whose literal and constant-name operands therefore decode alike.</summary>
    internal static ConcatFolder.Folded LiteralTokenValue(Core.NonNumericLiteralContext nn, string where) =>
        // ⛔ The quoted literal is read by the one QuotedLiteral reader (kb/Work PB2725); any other nonNumericLiteral arm
        // fails loudly here instead of being decoded as a literal.
        QuotedLiteral.In(nn) is { } literal ? ConcatFolder.Folded.Of(literal)
        : throw new InvalidOperationException($"{where}: nonNumericLiteral alternative '{WrittenSource.Of(nn)}' has no "
            + "decoding — the grammar rule grew an arm this decoder does not read");

    /// <summary>The arithmetic-expression AS form. §2023:13.10.3 SR1 first: an operand that is a SINGLE numeric
    /// literal is a LITERAL, not an arithmetic expression — <c>AS 0.25</c> keeps class/category numeric with
    /// its non-integer value (GR1/GR2), where the expression form would have truncated to an integer (GR4).
    /// Otherwise the expression evaluates per §2023:7.3.6 and the result is an integer (§2023:13.10.4 GR4 + §2023:7.3.6.3 GR3).</summary>
    private ConstantDef? BindConstantArithmetic(
        string name, bool isGlobal, string spec, Core.ArithmeticExpressionContext expr, string where)
    {
        // §2023:7.3.6 evaluation via the ONE shared evaluator — §2023:7.3.11.4 GR5 (single-literal reclassification, so
        // AS 0.25 keeps 0.25) and §2023:7.3.6.3 GR3 (integer truncation of an expression's final result) are applied at
        // its public boundary. The binder supplies numeric-name resolution (a numeric constant substitutes
        // its literal, §2023:13.10.3 SR2/GR1), routes the evaluator's diagnostics to its own codes, and names the
        // operand source per §2023:13.10.3.
        var evaluator = new CompileTimeExpressionEvaluator(
            edition: owner.Edition.Edition,
            resolveName: ResolveConstantName,
            diag: new ConstantEvaluatorDiagnostics(owner),
            vocab: new CtOperandVocabulary(
                "numeric constant-names substituting them", "ISO §2023:13.10.3 SR6, SR7 / §2023:7.3.6.2 SR1b"),
            decimalPointIsComma: owner.State.Configuration.DecimalPointIsComma);
        if (evaluator.EvaluateArithmeticOperand(expr, where) is not { } n) return null;
        // The constant carries the literal AS WRITTEN (§2023:13.10.4 GR1 — kb/Work PB1230), never a normalized form; its
        // value, where an integer position needs one, is the evaluator's — derived once, from the ONE literal parser.
        return new ConstantDef(name, PicCategory.Numeric, n.Literal,
            n.IsInteger ? CtNumeric.ToIntegerText(n.Value) : null, isGlobal, n.Literal, spec, WrittenLiteral: null);
    }

    /// <summary>The value of a BARE constant-name (§2023:7.3.6.2 SR1b / §2023:13.10.3 SR2 substitution), or null when the
    /// name is not a currently-defined constant — the shared compile-time evaluator's name-resolution callback.
    /// The CONSTANT-entry arithmetic path uses only the NUMERIC case (§2023:7.3.6.2 SR1b), so a non-numeric constant
    /// resolves to null and is rejected there, and so does a floating-point constant (§2023:7.3.6.2 SR1b — its
    /// substituted literal is not fixed-point). A constant's <see cref="ConstantDef.Text"/> is its literal AS WRITTEN
    /// (kb/Work PB1230), so its value is read the way the written literal's is: through the ONE numeric-literal
    /// normalizer in this program's DECIMAL-POINT mode (§2023:12.3.7.4 GR14a — already screened when the constant was
    /// bound, so no issue can arise here) and the ONE literal parser; it enters the expression in the edition's
    /// arithmetic mode at the evaluator.</summary>
    private CtValue? ResolveConstantName(Core.CobolWordContext word)
    {
        // A constant that closes a circular dependence (§2023:13.10.3 SR4/SR5, reported by ReportConstantCycle) or whose
        // own entry failed reads 1 (never 0: a recovered PICTURE repetition or divisor stays legal), so the evaluator
        // adds no second "not a constant-name" error for the same mistake (the compile has already failed — the
        // ExpandPicConstants "(1)" recovery precedent; kb/Work PB1231).
        if (ClosesConstantCycle(word)) return FailedConstantOperand;
        if (ConstantNamed(word, report: true) is { Category: PicCategory.Numeric } d
            && NumericLiteral.Normalize(d.Text, owner.State.Configuration.DecimalPointIsComma, out _) is var canonical
            && !NumericLiteral.IsFloatingPointForm(canonical)
            && CtNumeric.TryParseLiteral(canonical, out var v))
            return CtValue.Numeric(v, d.Text);
        return owner.Symbols.Constants.IsFailedConstant(word) ? FailedConstantOperand : null;
    }

    /// <summary>The recovery operand of a constant whose own entry was reported.</summary>
    private static readonly CtValue FailedConstantOperand = CtValue.Numeric(new WiseOwl.Cobol.Runtime.CobolDec(1, 0), "1");

    /// <summary>Routes the shared compile-time evaluator's diagnostics to the CONSTANT-entry binder's own codes: an
    /// arithmetic rule → the <c>ConstantEntryRule</c> descriptor; a §2023:12.3.7.4 GR14a separator violation →
    /// COBOL0895 — unchanged from the pre-shared-evaluator binder.</summary>
    private sealed class ConstantEvaluatorDiagnostics(DataBinder owner) : WiseOwl.Cobol.Frontend.Expressions.ICtDiagnostics
    {
        public void Report(WiseOwl.Cobol.Frontend.Expressions.CtDiagCode code, string message)
        {
            if (code == WiseOwl.Cobol.Frontend.Expressions.CtDiagCode.NumericSeparator)
                owner.Edition.Error(DiagnosticCatalog.NumericLiteralDecimalSeparator, message);
            else
                owner.Edition.Error(DiagnosticCatalog.ConstantEntryRule, message);
        }
    }

    /// <summary>The two length phrases of the constant entry, ONE binder (kb/Work PB1227): <b>AS LENGTH OF
    /// data-name-2</b> (§2023:13.10.4 GR6 — the value of the §2023:15.50 LENGTH function: <see cref="ItemLength.Positions"/>, THE
    /// §2023:15.50.4 RV1/r2/r3 fold the FUNCTION LENGTH binder reads) and <b>AS BYTE-LENGTH OF data-name-1</b> (GR5 — the value
    /// of the §2023:15.14 BYTE-LENGTH function: <see cref="DataItem.ByteWidth"/>, the fold FUNCTION BYTE-LENGTH reads for a
    /// fixed item). Both are maximum-allocation based, so each rule's occurs-depending-group exception — "the maximum
    /// size of the data item is used" — holds by construction. Every syntax rule of §2023:13.10.3 names data-name-1 and
    /// data-name-2 TOGETHER, so the two operands take the same screens: SR3 all subscripts shall be literals; §2023:8.4.2.3.3
    /// SR2/SR3/SR5 the subscript count against the item's OCCURS depth, through
    /// <see cref="SubscriptBinder.ScreenSubscriptArity"/> (kb/Work PB1016); SR10 no ANY LENGTH operand; SR12 no
    /// dynamic-length elementary item or variable-length group operand, through
    /// <see cref="VariableLengthCompatibility.DynamicLengthOrVariableLengthGroup"/>. The operand may be described AFTER
    /// the entry (kb/Work PB1231 — §2023:13.10.3 SR4 forbids only a length that depends on the constant): see
    /// <see cref="LengthOperandItem"/>.</summary>
    /// <param name="bytes">True for BYTE-LENGTH OF data-name-1 (GR5), false for LENGTH OF data-name-2 (GR6).</param>
    /// <param name="demanded">False when the section walk reached the entry; true when a reference needs its value.</param>
    /// <param name="waits">Set when the operand is described later and nothing needs the value yet.</param>
    private ConstantDef? BindConstantLength(
        string name, bool isGlobal, string spec, Core.DataReferenceContext dref, string where, bool bytes,
        bool demanded, out bool waits)
    {
        waits = false;
        string? baseName = dref.cobolWord()?.GetText();
        if (baseName is null) return null;
        // The phrase and operand as §2023:13.10.2 names them, for every diagnostic below.
        string phrase = bytes ? "BYTE-LENGTH OF" : "LENGTH OF";
        string operand = bytes ? "data-name-1" : "data-name-2";
        string written = WrittenSource.Of(dref);
        // ⛔ THE ONE DECOMPOSITION (ReferenceResolver.ReadWritten, kb/Work PB443/PB1016). This walked the suffix
        // list itself and looked only at a suffix's OWN subscript part, so a subscript hung off a qualification
        // (`CELL OF ROWX (3 2)`) was neither SR3-checked nor counted, and a separately parsed refModPart was
        // dropped unread.
        var w = ReferenceResolver.ReadWritten(dref);
        if (w.IsReferenceModified)
        {
            owner.Edition.Error(DiagnosticCatalog.ConstantEntryRule, $"{where}: {phrase} '{written}' — the operand is "
                + $"{operand} (ISO §2023:13.10.2), a data-name, and a data-name is not reference-modified");
            return null;
        }
        var resolver = new ReferenceResolver(owner, site: null);
        int subscripts = 0;   // the subscripts as written — §2023:8.4.2.3.3 SR2/SR3/SR5's operand, screened below
        if (w.SubscriptGroup is { } sub)
        {
            if (SubscriptBinder.IsEmptyGroup(sub))
            {
                owner.Edition.Error(DiagnosticCatalog.EmptyParenthesesOnDataReference,
                    $"{where}: {phrase} '{written}': " + SubscriptBinder.EmptyParenthesesMessage(owner.Edition.Edition));
                return null;
            }
            // §2023:13.10.3 SR3: all subscripts of data-name-1 and data-name-2 shall be literals. (A subscript never
            // changes the length — every occurrence has the same description — so the tokens are only validated.)
            // A subscript is an integer position, and SR2 lets an INTEGER constant-name stand "anywhere that a format
            // specifies a literal of the class and category of constant-name-1" — GR1/GR3 make it that integer
            // literal — so `LENGTH OF E (KI)` with `01 KI CONSTANT AS 2` is a literal subscript (kb/Work PB1232; the
            // procedure-division twin is SubscriptBinder.ResolveSubscriptName's constant arm).
            // §2002:13.9.2 has no such rule (SR3 says only "Data-name-1 and data-name-2 may be qualified"): at 2002 the subscripts
            // are ordinary ones (§2002:8.4.1.2.2), read below by the one subscript reading, and the FORM screen does not apply
            // (kb/Work PB5709; DialectBehavior.ConstantLengthSubscriptsAreLiterals).
            var toks = new List<Antlr4.Runtime.IToken>();
            SubscriptBinder.CollectLeafTokens(sub, toks);
            // GROUPING-PAREN-ONLY beside the list's own REF_ parens: a nested paren inside the list is a group (no
            // FNARG_ paren can occur without a FUNCTION, which is no literal).
            if (LiteralSubscriptsRequired
                && toks.Any(t => t.Type is not (Core.INTEGERLIT or Core.REF_LPAREN or Core.REF_RPAREN
                    or Core.LPAREN or Core.RPAREN or Core.FNARG_SEPARATOR or Core.COMMA)
                && !(SubscriptBinder.IsNameToken(t) && IsIntegerConstant(t))))
            {
                owner.Edition.Error(DiagnosticCatalog.ConstantEntryRule, $"{where}: all subscripts of the {phrase} "
                    + "operand shall be literals (ISO §2023:13.10.3 SR3)");
                return null;
            }
            subscripts = resolver.Subscripts.SubscriptSegments(dref)?.Count ?? 0;
        }
        if (LengthOperandItem(resolver, dref, baseName, w.Qualifiers, name, phrase, written, where, demanded, out waits)
            is not { } item)
            return null;
        // ⛔ §2023:8.4.2.3.3 SR2/SR3/SR5 — THE SUBSCRIPTS AGAINST THE ITEM'S DIMENSIONS, through the ONE screen every
        // procedure-division reference takes (kb/Work PB1016). §2023:13.10.3 SR3 above constrains only the FORM of a
        // subscript ("All subscripts of data-name-1 and data-name-2 shall be literals"); whether one may be
        // written at all, and how many, is §2023:8.4.2.3.3's, and a constant entry is not among SR5's seven
        // exemptions. `CONSTANT AS LENGTH OF PLAIN (1)` over a non-table item compiled and yielded 7.
        // From 2014 the subscripts are literals (SR3), so they are only counted; at 2002 they are ordinary subscripts and the one
        // reading (names, index-names, association, arity) takes them (kb/Work PB5709).
        if (LiteralSubscriptsRequired || w.SubscriptGroup is null)
        {
            if (resolver.Subscripts.ScreenSubscriptArity(dref, item, subscripts)) return null;
        }
        else if (resolver.Subscripts.ReadSubscripts(dref, item, w.SubscriptGroup, out _) is { } unread)
        {
            // A Reported answer has its diagnostic. A Deferred one is a position this data-division resolver has no statement to
            // evaluate (a function-identifier, a decimal literal, a non-integer constant-name): §2002:8.4.1.2.2 writes the
            // subscript as an arithmetic expression with no literal rule, GR1b makes a non-integer value a RUN-TIME condition,
            // and the length never depends on the value (§2002:13.9.3 GR5/GR6), so it is accepted and only its count was read
            // (kb/Work PB5709, review R1-1).
            if (unread.Outcome is not RefOutcome.Deferred) return null;
            // Every written name must still answer: an undefined one is reported here, inside a function argument too (nothing binds
            // a constant entry's subscript again, so no later pass would see it), and a constant-name must be numeric (§2002:8.8.1:
            // an arithmetic expression's operands reference numeric data items or are numeric literals; the procedure division
            // refuses the same subscript COBOL0844). The word after FUNCTION is the function's own name, not an operand.
            var written2 = new List<Antlr4.Runtime.IToken>();
            SubscriptBinder.CollectLeafTokens(w.SubscriptGroup, written2);
            // The category test holds the operands outside a function argument list; a name inside one is tested by the called
            // function's OWN argument rule (§2002:15.39.2 AR1 admits an alphanumeric argument for LENGTH, §2002:15.34.2 AR1
            // requires class numeric for INTEGER), and a function whose result is not numeric is no subscript operand
            // (§2002:8.8.1). `frames` is the paren nesting: a function's argument list (with the argument ordinal), a
            // reference-subscript list, or a grouping paren, which takes its enclosing frame's meaning (kb/Work PB6174).
            var frames = new Stack<SubscriptFrame>();
            for (int i = 0; i < written2.Count; i++)
            {
                var t = written2[i];
                switch (t.Type)
                {
                    case Core.FNARG_LPAREN:
                        var enclosing = frames.Count != 0 ? frames.Peek().Function : null;
                        string? called = i >= 2 && written2[i - 2].Type is Core.FUNCTION ? written2[i - 1].Text.ToUpperInvariant() : null;
                        frames.Push(new SubscriptFrame(called, Own: true, TopLevel: enclosing is null));
                        if (called is not null && enclosing is null && FunctionResultIsNotNumeric(called))
                        {
                            owner.Edition.Error(DiagnosticCatalog.ConstantEntryRule, $"{where}: {phrase} '{written}': FUNCTION "
                                + $"{called} returns a non-numeric value, and a subscript is an arithmetic expression whose operands "
                                + "are numeric (ISO §2002:8.4.1.2.2, §2002:8.8.1)");
                            return null;
                        }
                        continue;
                    case Core.REF_LPAREN: frames.Push(new SubscriptFrame(null, Own: true)); continue;
                    case Core.LPAREN:
                        frames.Push(frames.Count != 0 ? frames.Peek() with { Own = false } : new SubscriptFrame(null, Own: false));
                        continue;
                    case Core.FNARG_RPAREN or Core.REF_RPAREN or Core.RPAREN: if (frames.Count != 0) frames.Pop(); continue;
                    case Core.FNARG_SEPARATOR or Core.COMMA:
                        if (frames.Count != 0 && frames.Peek() is { Own: true, Function: not null }) frames.Push(frames.Pop().NextArgument());
                        continue;
                }
                string? function = frames.Count != 0 ? frames.Peek().Function : null;
                int argument = frames.Count != 0 ? frames.Peek().Argument : 0;
                bool topLevel = frames.Count != 0 && frames.Peek().TopLevel;
                if (!SubscriptBinder.IsNameToken(t) || (i > 0 && written2[i - 1].Type is Core.FUNCTION)) continue;
                var head = new WrittenQualifiedName(t, []);
                if (owner.Symbols.IdentifyDataName(head, report: false).Count != 0
                    || resolver.Names.ResolveIndexName(head, t).Outcome is not IndexRefOutcome.NotAnIndexName)
                    continue;
                var constant = owner.Symbols.Identify(WrittenWord.Of(t), NameClasses.Constant, report: false)?.Symbol;
                if (constant is null)
                    owner.Edition.Error(DiagnosticCatalog.ConstantEntryRule, $"{where}: {phrase} '{written}': the subscript "
                        + $"'{t.Text}' names no data item, index-name or constant-name (subscripting, ISO §2002:8.4.1.2.2)");
                else if (function is not null)
                {
                    if (IntrinsicArgumentRules.ConstantArgumentClause(function, argument, constant.Category, owner.Edition.Edition)
                        is { } clause)
                        owner.Edition.Error(DiagnosticCatalog.ConstantEntryRule, $"{where}: {phrase} '{written}': the argument "
                            + $"constant-name '{t.Text}' is not of a class FUNCTION {function} admits ({clause})");
                    else if (topLevel && constant.Category != PicCategory.Numeric && IntrinsicCatalog.TryGet(function, out var decided)
                        && decided.Result is IntrinsicResultRule.FollowsUniformArguments)
                        owner.Edition.Error(DiagnosticCatalog.ConstantEntryRule, $"{where}: {phrase} '{written}': FUNCTION "
                            + $"{function} of the non-numeric constant-name '{t.Text}' returns a non-numeric value, and a subscript is "
                            + "an arithmetic expression whose operands are numeric (ISO §2002:8.4.1.2.2, §2002:8.8.1)");
                    else continue;
                }
                else if (constant.Category != PicCategory.Numeric)
                    owner.Edition.Error(DiagnosticCatalog.ConstantEntryRule, $"{where}: {phrase} '{written}': the subscript "
                        + $"constant-name '{t.Text}' is not numeric, and a subscript is an arithmetic expression whose operands are "
                        + "numeric (ISO §2002:8.4.1.2.2, §2002:8.8.1)");
                else continue;
                return null;
            }
            if (resolver.Subscripts.ScreenSubscriptArity(dref, item, subscripts)) return null;
        }
        // §2023:13.10.4 GR5/GR6 measure the item AS DESCRIBED — its implied PICTURE, TYPE / SAME AS composition, group USAGE
        // and group SIGN applied — and the pipeline that applies them has not run yet (kb/Work PB2465): the operand's
        // description is completed now, by the same passes, before anything below reads it.
        owner.CompleteDescriptionAhead(item);
        if (item.IsAnyLength)
        {
            owner.Edition.Error(DiagnosticCatalog.ConstantEntryRule, $"{where}: the {phrase} operand shall not be "
                + "described with the ANY LENGTH clause (ISO §2023:13.10.3 SR10)");
            return null;
        }
        // §2023:13.10.3 SR12 — "Data-name-1 and data-name-2 shall not be dynamic-length elementary items or
        // variable-length groups", through the ONE screen of that pair (kb/Work PB1213). This asked a private
        // dynamic-capacity-TABLE walk, so a group made variable-length by a DYNAMIC LENGTH leaf passed and LENGTH
        // OF yielded its fixed part, while a DYNAMIC LENGTH operand itself fell to the GR6 "not computable" arm.
        if (VariableLengthCompatibility.DynamicLengthOrVariableLengthGroup(item) is { } variableShape)
        {
            owner.Edition.Error(DiagnosticCatalog.ConstantEntryRule, $"{where}: {phrase} '{written}' "
                + $"— the operand is {variableShape}; {operand} shall not be a dynamic-length elementary item or "
                + "a variable-length group (ISO §2023:13.10.3 SR12)");
            return null;
        }
        // §2023:13.10.4 GR6 — "determined as specified in the LENGTH intrinsic function": THE §2023:15.50.4 RV1/r2/r3 fold, the
        // one FUNCTION LENGTH takes (kb/Work PB1213; it used to read DataItem.ImageWidth, a drifted second copy).
        // §2023:13.10.4 GR5 — "determined as specified in the BYTE-LENGTH intrinsic function": DataItem.ByteWidth, the one
        // FUNCTION BYTE-LENGTH folds a fixed item to (IntrinsicBinder.BindByteLengthFold).
        // In 64 bits: a constant entry binds while the data division does, before the size limit screens the item it measures, so
        // an item past the limit has its true length here and is refused by CheckStorageLimitsPass (kb/Work PB5695).
        long width = bytes ? RecordLayout.ExactByteWidth(item) : ItemLength.ExactPositions(item);
        if (width <= 0)
        {
            // The description is complete (CompleteDescriptionAhead), so a zero width is an operand whose own
            // composition failed and was reported (an unresolved TYPE, a refused PICTURE) — loud, never a wrong 0.
            owner.Edition.Error(DiagnosticCatalog.ConstantEntryRule, $"{where}: the length of '{written}' is "
                + "not computable — its description describes no data (ISO §2023:13.10.4 "
                + (bytes ? "GR5 — the §2023:15.14 BYTE-LENGTH value" : "GR6 — the §2023:15.50 LENGTH value") + ")");
            return null;
        }
        string text = width.ToString(CultureInfo.InvariantCulture);
        return new ConstantDef(name, PicCategory.Numeric, text, text, isGlobal, text, spec, WrittenLiteral: null);
    }

    /// <summary>One paren of a constant entry's subscript list as <c>BindConstantLength</c> reads it: the function whose
    /// argument list it opens (null for a reference-subscript list), whether the paren is the frame's own (a grouping paren
    /// takes its enclosing frame's meaning and counts no separators), and the ordinal of the argument being read
    /// (kb/Work PB6174).</summary>
    private readonly record struct SubscriptFrame(string? Function, bool Own, int Argument = 0, bool TopLevel = false)
    {
        public SubscriptFrame NextArgument() => this with { Argument = Argument + 1 };
    }

    /// <summary>Does <paramref name="function"/>, written as a subscript operand, return a non-numeric value (§2002:8.8.1: an
    /// arithmetic expression's operands are numeric)? The catalog's §15.x.1 result type decides: a string or boolean row is
    /// not numeric. A function whose type follows its arguments (MAX, MIN) is judged at its constant-name argument.</summary>
    private static bool FunctionResultIsNotNumeric(string function) =>
        IntrinsicCatalog.TryGet(function, out var sig)
        && sig.Result is IntrinsicResultRule.Fixed or IntrinsicResultRule.FollowsArgument1 or IntrinsicResultRule.FollowsConcatArguments
            or IntrinsicResultRule.FollowsDestinationFormat
        && sig.Type is IntrinsicType.Alphanumeric or IntrinsicType.National or IntrinsicType.Boolean;

    /// <summary>The data item a length phrase's operand names (kb/Work PB1231). No clause of §2023:13.10 orders a constant
    /// entry after the item it measures, and §2023:13.10.3 SR4 — "The length of data-name-1 or data-name-2 shall not be
    /// dependent, directly or indirectly, upon the value of constant-name-1" — could not be broken if it had to, so
    /// the operand may be described later:
    /// <list type="bullet">
    /// <item>already bound and COMPLETE → it. An item whose description is still open (a group whose subordinates are
    /// being described, <see cref="IsDescriptionOpen"/>) is measured only through its own description, which is what
    /// referenced this constant: the SR4 cycle.</item>
    /// <item>described later, entry reached in order → <paramref name="waits"/>: nothing needs the value yet.</item>
    /// <item>described later, value demanded now → its record is bound now, out of source order
    /// (<see cref="BindLaterRecords"/>; the records keep their source order in the forest), then measured; or, when
    /// its record is the one being described, its own entry and subordinates are
    /// (<see cref="BindLaterEntriesOfOpenRecord"/>, kb/Work PB1941; the walk attaches them at their position).</item>
    /// <item>being described by the entry whose own description demanded the constant → the SR4 cycle.</item>
    /// </list></summary>
    private DataItem? LengthOperandItem(
        ReferenceResolver resolver, Core.DataReferenceContext dref, string baseName, IReadOnlyList<string> qualifiers, string constantName,
        string phrase, string written, string where, bool demanded, out bool waits)
    {
        waits = false;
        // A subordinate a TYPE or SAME AS clause supplies exists once its subject is composed (kb/Work PB2844):
        // `M OF V` with `01 V TYPE T.` names T's M, copied under V only when V's clause is expanded.
        var reference = WrittenQualifiedName.Of(dref);
        DataItem? FindComposed() => reference is not { } named ? null
            : resolver.Names.DataItemNamed(named) ?? (owner.ComposePendingSubjectsAhead() ? resolver.Names.DataItemNamed(named) : null);
        DataItem? item = FindComposed();
        if (item is null && owner.Symbols.Identify(dref, NameClasses.ReportEntry, report: true)?.Symbol
                is { } reportEntries)
            return ReportLengthOperand(reportEntries.Hits, baseName, phrase, written, where);
        // Any word of the reference may be described later: the data-name, or a qualifier whose TYPE or SAME AS clause
        // supplies a data-name its type declaration already declared (`M OF V` with `01 V TYPE T.` after the constant).
        string[] words = [baseName, .. qualifiers];
        string? laterWord = item is null ? words.FirstOrDefault(owner.IsDescribedLater) : null;
        if (laterWord is not null)
        {
            if (!demanded) { waits = true; return null; }
            // Both orders are asked (`|`, not `||`): a word may be declared in a record not yet begun AND later in the
            // record being described, and qualification picks among them once all are bound.
            bool bound = false;
            foreach (var word in words.Where(owner.IsDescribedLater))
                bound |= owner.BindLaterRecords(word) | owner.BindLaterEntriesOfOpenRecord(word);
            if (bound) item = FindComposed();
            laterWord = item is null ? words.FirstOrDefault(owner.IsDescribedLater) : null;
        }
        // A group an earlier constant bound ahead ALONE is completed before it is measured (kb/Work PB1941).
        if (item is not null) owner.CompletePreboundGroup(item);
        if ((item is not null && owner.IsDescriptionOpen(item)) || (item is null && owner.IsBeingDescribed(baseName)))
        {
            owner.Edition.Error(DiagnosticCatalog.ConstantEntryRule, $"{where}: {phrase} '{written}' — the description of "
                + $"'{baseName}' is not complete where it references '{constantName}', so the length of the operand "
                + $"depends on the value of '{constantName}' (ISO §2023:13.10.3 SR4: the length of data-name-1 or data-name-2 "
                + "shall not be dependent, directly or indirectly, upon the value of constant-name-1)");
            return null;
        }
        // Still described later: its entry is subordinate to an entry that has no item to measure it under (kb/Work
        // PB1941). The entry being described has one while its OCCURS bounds bind (BindTableBounds); before that, only a
        // PICTURE, VALUE or DYNAMIC LENGTH clause reads a constant, and none of them may describe a group (§2023:13.18.40.3
        // SR1, §2023:13.18.63.3 SR13, §2023:13.18.19.3 SR1) — or the ancestor's own entry was refused. That entry's diagnostic
        // names the rule; this one says why the constant has no value.
        if (laterWord is not null)
        {
            owner.Edition.Error(DiagnosticCatalog.ConstantEntryRule, $"{where}: {phrase} '{written}' — '{laterWord}' is "
                + $"subordinate to an entry that describes no item to measure it under: the entry whose PICTURE, VALUE or "
                + $"DYNAMIC LENGTH clause references '{constantName}' describes an elementary item (ISO §2023:13.18.40.3 SR1: "
                + "the PICTURE clause may be specified only at the elementary level; §2023:13.18.63.3 SR13), or the entry was "
                + "refused, so the length of the operand is not computable (ISO §2023:13.10.4 GR5/GR6)");
            return null;
        }
        if (item is null)
        {
            owner.Edition.Error(DiagnosticCatalog.ConstantEntryRule, $"{where}: {phrase} '{written}' — the data-name is not "
                + "defined (ISO §2023:13.10.2: data-name-1 and data-name-2 name data items)");
            return null;
        }
        return item;
    }

    /// <summary>A length phrase's operand that names a REPORT SECTION entry (kb/Work PB1226). §2023:13.10.3 SR11: "Data-name-1
    /// and data-name-2, if defined in the report section, shall reference elementary report items" — so a report
    /// group (an entry with subordinates) is refused by that rule, and an elementary report item is measured as its
    /// printable item's description (§2023:15.50 / §2023:15.14 over its PICTURE). A report entry is not a <see cref="DataItem"/>
    /// <see cref="NameResolution.DataItemNamed"/> sees; the symbol table resolves it (<see cref="NameClass.ReportEntry"/>), and more than
    /// one candidate is §2023:8.4.2.2.3 SR1's ambiguity. The item's description is read from its entry
    /// (<see cref="DescribeReportItem"/>, kb/Work PB1941), never from the report walk, so it is measured the same
    /// wherever the constant is evaluated — before the REPORT SECTION binds, or in a group, or an entry, that the walk
    /// has not finished.</summary>
    private DataItem? ReportLengthOperand(
        IReadOnlyList<DataBinder.ReportEntryLocation> candidates, string baseName, string phrase, string written, string where)
    {
        if (candidates is not [var entry])
        {
            owner.Edition.Error(DiagnosticCatalog.ConstantEntryRule, $"{where}: {phrase} '{written}' — '{baseName}' names "
                + $"{candidates.Count} report group description entries; a data-name shall be qualified until it is "
                + "unique (ISO §2023:8.4.2.2.3 SR1)");
            return null;
        }
        if (!entry.IsElementary)
        {
            owner.Edition.Error(DiagnosticCatalog.ConstantEntryRule, $"{where}: {phrase} '{written}' — '{baseName}' is a "
                + $"report group description entry of report '{entry.ReportName}' with subordinate entries; data-name-1 "
                + "and data-name-2, if defined in the report section, shall reference elementary report items (ISO "
                + "§2023:13.10.3 SR11)");
            return null;
        }
        var described = owner.DescribeReportItem(entry);
        PicInfo? pic;
        using (owner.Edition.At(entry.Entry)) pic = owner.ReportPrintablePicture(described, entry.ReportName, baseName);
        if (pic is null)
        {
            // No PICTURE written and none implied (§2023:13.15.3 SR12/SR14 — reported at the entry by the report walk).
            owner.Edition.Error(DiagnosticCatalog.ConstantEntryRule, $"{where}: the length of '{written}' is not computable — "
                + "the elementary report item has no PICTURE clause and none is implied, so it describes no data (ISO "
                + "§2023:13.10.4 GR5/GR6)");
            return null;
        }
        // The item as the printable item is SIZED (§2023:13.18.14) — what §2023:15.50 LENGTH and §2023:15.14 BYTE-LENGTH measure: its
        // PICTURE and its SIGN clause (a SEPARATE sign is a character position). JUSTIFIED and BLANK WHEN ZERO place
        // and blank characters but occupy none, so this item is not a copy of the description and carries neither;
        // the walk's printable item is built from the same DescribeReportItem / ReportPrintablePicture pair.
        return new DataItem
        {
            Level = DataBinder.ReportEntryLevel(entry.Entry),
            CobolName = baseName,
            ClrName = DataItem.WordIdentifier(baseName),
            DeclaredAt = owner.Edition.Cursor,
            Pic = pic,
            OwnSign = described.OwnSign,
        };
    }

    // ── The data-division substitution chokepoints (§2023:13.10.3 SR2) ────────────────────────────────────────────

    /// <summary>The constants' substituted <c>integer-n</c> values, by operand node — so an operand the report binder
    /// reads once per REPETITION of its entry (§2023:13.18.38.4 GR10 replays the subtree) is judged, and reported, once.
    /// A null value is a refusal already reported.</summary>
    private readonly Dictionary<Antlr4.Runtime.ParserRuleContext, string?> _integerOperandTexts = new(ReferenceEqualityComparer.Instance);

    /// <summary>What a binder site that cannot proceed without a number reads for an <c>integer-n</c> operand
    /// <see cref="IntegerOperandValue"/> refused (and reported): the smallest nonzero integer, which no later range
    /// rule of the clause objects to, so one bad constant is one diagnostic and not a cascade. The compile has failed
    /// by then; the value reaches no output.</summary>
    internal const int RecoveredIntegerOperand = 1;

    /// <summary>⛔ THE ONE READER OF AN <c>integer-n</c> POSITION THAT ADMITS A CONSTANT-NAME (the <c>integerOperand</c>
    /// grammar rule; kb/Work PB1947, from the OCCURS-only bound reader of kb/Work PB459): the integer as
    /// written, or an INTEGER constant-name substituting it (ISO §2023:13.10.3 SR2 — "constant-name-1 may be used anywhere
    /// that a format specifies a literal of the class and category of constant-name-1"; §2023:13.10.4 GR1/GR3 — "as if
    /// literal-1 … were written where constant-name-1 is written"). Because the constant stands for the literal, the
    /// substituted value meets what the WRITTEN literal meets: §2023:5.5 SR1's "unsigned and nonzero unless otherwise
    /// specified in the associated rules" (the clause's own exception, <see cref="WiseOwl.Cobol.Compiler.Validation.IntegerOperandRules.Classify"/>)
    /// and the host limit (COBOL2427, which <c>IntegerOperandPass</c> raises for a literal pre-bind and which a
    /// constant can only meet here, where its value is known). Null (reported) for a non-integer, a negative or zero-
    /// where-nonzero, an over-limit or an unknown constant-name.</summary>
    /// <param name="operand">The operand node of the clause that prints the <c>integer-n</c>.</param>
    /// <param name="where">The construct as the calling site names it, for a diagnostic.</param>
    internal int? IntegerOperandValue(Core.IntegerOperandContext operand, string where) =>
        IntegerOperandText(operand, where) is { } text ? WiseOwl.Cobol.Compiler.Validation.IntegerOperandRules.HostValue(text) : null;

    /// <summary>The same reader for a clause whose <c>integer-n</c> is read at FULL width, not as an
    /// <see cref="int"/> (<see cref="WiseOwl.Cobol.Compiler.Validation.IntegerOperandRules.FullValueSlots"/>: the DYNAMIC LENGTH LIMIT):
    /// the operand's integer as digits, the literal as written or the constant's canonical integer, with every refusal
    /// of <see cref="IntegerOperandValue"/> except the host limit, which a full-width slot does not have.</summary>
    internal string? IntegerOperandText(Core.IntegerOperandContext operand, string where) =>
        operand.integerLiteral() is { } il ? il.Digits() : ConstantIntegerText(operand, operand.cobolWord(), where);

    /// <summary>The value of a BARE <c>dataReference</c> that names a constant (<see cref="ConstantOf"/>) where the
    /// format prints "data-name-1 or integer-1" (LINAGE, ISO §2023:13.18.34.2) — the grammar cannot tell the constant-name
    /// from a data-name, so it parsed the word as the data-name arm and the binder, which knows the constant table,
    /// reads it as the integer it substitutes (§2023:13.10.3 SR2, §2023:13.10.4 GR1) by the same reader as every
    /// <c>integerOperand</c>. Null when refused (and reported).</summary>
    internal int? ConstantOperandValue(Core.DataReferenceContext dref, string where) =>
        ConstantIntegerText(dref, dref.cobolWord(), where) is { } text
            ? WiseOwl.Cobol.Compiler.Validation.IntegerOperandRules.HostValue(text) : null;

    /// <summary>⛔ A CONSTANT-NAME THAT STANDS FOR AN <c>integer-n</c> (ISO §2023:13.10.3 SR2), asked once per operand node
    /// — the <c>integerOperand</c> grammar rule's cobolWord arm, and the bare <c>dataReference</c> a clause that prints
    /// "data-name-1 or integer-1" (LINAGE) parsed the word as. <paramref name="operand"/> is the node the diagnostic
    /// anchors and the owning clause is read from; <paramref name="word"/> is the constant-name as written.</summary>
    internal string? ConstantIntegerText(Antlr4.Runtime.ParserRuleContext operand, Core.CobolWordContext word, string where)
    {
        if (_integerOperandTexts.TryGetValue(operand, out var known)) return known;
        return _integerOperandTexts[operand] = ConstantIntegerOperand(operand, word, where);
    }

    private string? ConstantIntegerOperand(Antlr4.Runtime.ParserRuleContext operand, Core.CobolWordContext written, string where)
    {
        string word = written.GetText();
        string what = "the OCCURS bound";
        if (WiseOwl.Cobol.Compiler.Validation.IntegerOperandRules.OwnerOf(operand) is not Core.OccursClauseContext)
        {
            // The clause is named once, in the construct position of the sentence, so the operand reads as itself.
            what = "the integer operand";
            where = $"{where} ({WiseOwl.Cobol.Compiler.Validation.IntegerOperandRules.ConstructName(operand)})";
        }
        if (ConstantNamed(written, report: true) is { } k)
        {
            // THE ONE integer-literal reader (kb/Work PB1579): an integer constant beyond the host range is still an
            // INTEGER constant-name — a TryParse here refused it as "not an INTEGER constant-name". Substituted for
            // integer-n (§2023:13.10.4 GR1), it meets the limit the written literal meets: IntegerOperandPass screens a
            // LITERAL pre-bind (COBOL2427), and a constant is known only here, so the same verdict is raised here
            // — never a saturated bound handed to the layout, which then tried to allocate it.
            if (k is { Category: PicCategory.Numeric, IntegerText: { } it }
                && WiseOwl.Cobol.Compiler.Validation.IntegerOperandRules.TryHostValue(it, out int kv, out bool beyondLimit))
            {
                // A FULL-WIDTH slot (DYNAMIC LENGTH LIMIT, PERFORM … TIMES) has no host limit to pass — the same
                // exemption IntegerOperandRules.BeyondHostLimit gives the written literal.
                if (beyondLimit && !WiseOwl.Cobol.Compiler.Validation.IntegerOperandRules.IsFullValueSlot(operand))
                {
                    owner.Edition.Error(DiagnosticCatalog.IntegerOperandBeyondLimit,
                        WiseOwl.Cobol.Compiler.Validation.IntegerOperandRules.BeyondLimitMessage(where, $"{what} '{word}', the integer {it},", owner.Edition.DialectLevel));
                    return null;
                }
                // §2023:5.5 SR1 — "unsigned": a negative literal is not an integer-n, so a constant that is one is not the
                // literal this position names; "nonzero unless otherwise specified in the associated rules" — the
                // clause's own exception is the ONE table IntegerOperandPass asks of a written literal.
                if (kv < 0)
                {
                    owner.Edition.Error(DiagnosticCatalog.ConstantEntryRule, $"{where}: {what} '{word}' is the negative integer "
                        + $"{it}: an integer-n shall be unsigned (ISO §2023:5.5 1), with §2023:13.10.4 GR1's substitution as if the "
                        + "literal were written)");
                    return null;
                }
                if (kv == 0 && WiseOwl.Cobol.Compiler.Validation.IntegerOperandRules.Classify(operand, owner.Edition.DialectLevel).Kind
                        == WiseOwl.Cobol.Compiler.Validation.IntegerSlotKind.NonZero)
                {
                    owner.Edition.Error(DiagnosticCatalog.IntegerOperandZero, $"{where}: {what} '{word}' is the integer 0, and "
                        + "the integer operand shall be nonzero — ISO §2023:5.5 1): an integer-n \"shall be unsigned and "
                        + "nonzero unless otherwise specified in the associated rules\", and no rule of this format "
                        + "permits zero here (§2023:13.10.4 GR1: the constant stands as if its literal were written)");
                    return null;
                }
                return it;
            }
            owner.Edition.Error(DiagnosticCatalog.ConstantEntryRule, $"{where}: {what} '{word}' shall be "
                + "an INTEGER constant-name (ISO §2023:13.10.3 SR2 — only an integer constant may specify an integer-n "
                + "position)");
            return null;
        }
        if (owner.Symbols.Constants.IsFailedConstant(written)) return null;   // its own entry was reported
        owner.Edition.Error(DiagnosticCatalog.ConstantEntryRule, ConstantNamesExist
            ? $"{where}: {what} '{word}' is not a defined constant-name — an integer-n position admits an integer "
              + "literal or an integer constant-name (ISO §2023:5.5 1) / §2023:13.10.3 SR2)"
            : $"{where}: {what} '{word}' is not an integer literal — an integer-n position admits an integer literal "
              + owner.Edition.Edition.Cite(
                  "(§1985:III.2, \"integer must be a numeric literal which is an integer\"), and COBOL-85 has no constant-name to stand for one",
                  "(ISO §2023:5.5 1)), and COBOL-85 has no constant-name to stand for one"));
        return null;
    }

    /// <summary>Whether every subscript of a LENGTH OF / BYTE-LENGTH OF operand shall be a literal: §2014:13.10.2 SR3 and
    /// §2023:13.10.3 SR3 say so, §2002:13.9.2 SR3 does not (kb/Work PB5709; <see cref="DialectBehavior.ConstantLengthSubscriptsAreLiterals"/>).</summary>
    private bool LiteralSubscriptsRequired =>
        DialectBehaviors.IsActive(DialectBehavior.ConstantLengthSubscriptsAreLiterals, owner.Edition.DialectLevel);

    /// <summary>⛔ WHETHER THE COMPILE EDITION HAS A CONSTANT-NAME TO STAND WHERE A FORMAT SPECIFIES A LITERAL (kb/Work
    /// PB4435): ISO §2023:13.10.3 SR2 puts one "anywhere that a format specifies a literal", and the constant entry that
    /// declares it is COBOL-2002's (constant-entry-2002), so a COBOL-85 refusal of a word in a literal position never
    /// offers one. The parse-side twin is <c>CobolParserCoreBase.PrintsConstantName</c>.</summary>
    private bool ConstantNamesExist =>
        WiseOwl.Cobol.Editions.ConstructRegistry.IsAvailable(owner.Edition.Edition, WiseOwl.Cobol.Editions.Constructs.ConstantEntry2002);

    /// <summary>Expand integer constant-name repetition counts inside a PICTURE character-string (ISO
    /// §2023:13.10.3 SR2 second sentence — "if constant-name-1 is an integer, it may also be used to specify
    /// repetition in a picture character-string, as specified in 13.18.40"): each parenthesized WORD (a
    /// repetition position is otherwise an unsigned nonzero integer, §2023:13.18.40.3 SR6) is replaced by its constant's
    /// value. Called only when the unit defines constants, so a constant-free program's PICTURE pipeline is
    /// byte-identical to before.</summary>
    /// <param name="picture">The PICTURE character-string's token: each repetition word is identified where it is written in it.</param>
    /// <param name="where">The entry named in a diagnostic.</param>
    /// <param name="diagnose">False for a MEASURING caller that reads the expanded string only for its width and
    /// leaves the diagnosis to the binder of the same entry, so one bad repetition word is reported once.</param>
    internal string ExpandPicConstants(Antlr4.Runtime.IToken picture, string where, bool diagnose = true)
    {
        return ParenthesizedRun.Replace(picture.Text,
            m =>
            {
                string word = m.Groups[1].Value;
                // The repetition word is a COBOL word as every other reference reads one: the §2023:8.3.2.1 shape
                // (letters, digits, hyphen, underscore, extended letters; no hyphen or underscore first or last)
                // holding at least one letter (§2023:8.3.2.2), so MAX_LEN and 2ND-LEN are constant-names and (5) is
                // an integer repetition this substitution leaves alone (kb/Work PB6450).
                if (!WiseOwl.Cobol.Editions.CobolCharacterRepertoire.IsWordShape(word)
                    || !word.Any(WiseOwl.Cobol.Editions.CobolCharacterRepertoire.IsLetter)) return m.Value;
                var repetition = new WrittenWord(picture, m.Groups[1].Index, m.Groups[1].Length);
                if (owner.Symbols.Identify(repetition, NameClasses.Constant, report: diagnose)?.Symbol is { } k)
                {
                    if (k is { Category: PicCategory.Numeric, IntegerText: { } it }) return "(" + it + ")";
                    if (diagnose)
                        owner.Edition.Error(DiagnosticCatalog.ConstantEntryRule, $"{where}: '{word}' in the PICTURE "
                            + "repetition position shall be an INTEGER constant-name (ISO §2023:13.10.3 SR2)");
                    return "(1)";   // recovery shape — the compile has already failed
                }
                if (diagnose && !owner.Symbols.Constants.IsFailedConstant(repetition))
                    owner.Edition.Error(DiagnosticCatalog.ConstantEntryRule, ConstantNamesExist
                        ? $"{where}: '{word}' in the PICTURE repetition position is not a defined constant-name (ISO "
                          + "§2023:13.18.40.3 SR6 — a repetition count is an unsigned nonzero integer, or an integer "
                          + "constant-name, §2023:13.10.3 SR2)"
                        : $"{where}: '{word}' in the PICTURE repetition position is not an unsigned integer (ISO "
                          + "§2023:13.18.40.3 SR6 — a repetition count is an unsigned nonzero integer), and COBOL-85 has no "
                          + "constant-name to stand for one");
                return "(1)";
            });
    }

    /// <summary>A parenthesized run of a PICTURE character-string, the candidate repetition position
    /// <see cref="ExpandPicConstants"/> reads (group 1 is its text, the blanks around it trimmed).</summary>
    private static readonly System.Text.RegularExpressions.Regex ParenthesizedRun =
        new(@"\(\s*([^()\s]+)\s*\)", System.Text.RegularExpressions.RegexOptions.CultureInvariant);

    /// <summary>The RAW literal text a VALUE-clause constant-name operand substitutes (§2023:13.10.3 SR2 — a VALUE
    /// operand is a literal position; §2023:13.10.4 GR1 — "as if [the] literal were written"), or null when the
    /// operand is not a bare constant-name reference. The raw-text form feeds the existing VALUE data path
    /// (ValidateValueCategory → FieldEmitter → ValueInitializer), which stores raw literal text and decodes at
    /// emit time — the ConcatFolder RawText precedent.</summary>
    internal string? ConstantValueRawText(Core.ValueClauseOperandContext op) =>
        // A word operand parses through the unaryExpression spine to a bare dataReference —
        // DataBinder.BareValueOperandWord is the ONE walk (any operator or suffix makes the operand a
        // non-constant shape, and returns null); it is the SAME accessor IsLiteralValueOperand's word arm
        // consults, so the screen and this substitution cannot disagree (kb/Work PB732).
        owner.BareValueOperandWord(op) is { } dref ? ConstantOf(dref)?.RawText : null;
}
