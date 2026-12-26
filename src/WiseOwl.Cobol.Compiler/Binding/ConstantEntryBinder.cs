// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime.Tree;
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Expressions;
using WiseOwl.Cobol.Frontend.Parsing;

using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding;

using Core = CobolParserCore;
using WiseOwl.Cobol.Runtime;

/// <summary>
/// THE CONSTANT-ENTRY BINDER of one unit (ISO/IEC 1989:2023 §2023:13.10 constant entry + §2023:13.18.15 CONSTANT
/// RECORD; P10 Step 15). A constant entry defines a COMPILE-TIME substitution: §2023:13.10.4 GR1/GR3 make every
/// reference to constant-name-1 "as if [the] literal were written where constant-name-1 is written" — so a
/// constant occupies NO storage and produces NO <see cref="DataItem"/>; <see cref="BindConstantEntry"/> folds
/// the entry into the unit's symbol table (<c>ConstantNames.cs</c>), and the reference
/// chokepoints substitute the literal:
/// <list type="bullet">
/// <item><c>OperandBinder.FieldOperand</c> / <c>RefExpr</c> — the ONE dataReference→operand/expression
/// mappings every verb consumes (MOVE/DISPLAY sources, relations, PERFORM TIMES, arithmetic);</item>
/// <item><c>PositionBinder.ResolveSubscriptName</c> — subscript positions (§2023:13.10.3 SR2: an integer
/// constant-name stands where the format specifies an integer);</item>
/// <item><see cref="IntegerOperandConstants.IntegerOperandValue"/> — every integer-n position (the OCCURS bounds, the report-writer LINE, COLUMN,
/// NEXT GROUP, PAGE and STEP integers, RESERVE, BLOCK CONTAINS, RECORD CONTAINS, DYNAMIC LENGTH LIMIT, PICTURE LOCALE
/// SIZE and the SYMBOLIC CHARACTERS ordinals; SR2, via the <c>integerOperand</c> grammar rule — and LINAGE's
/// "data-name-1 or integer-1" operands, whose constant-name parses as the data-name arm: <see cref="IntegerOperandConstants.ConstantOperandValue"/>);</item>
/// <item><see cref="IntegerOperandConstants.ExpandPicConstants"/> — PICTURE repetition <c>X(K)</c> (SR2 second sentence);</item>
/// <item><c>ExtractValue</c> — a VALUE-clause constant-name operand substitutes its raw literal text (the
/// text-plumbed data path, the ConcatFolder RawText precedent);</item>
/// <item><c>ReceivingOperandBinder.ResolveReceiving</c> — a constant-name as a receiving operand rejects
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
/// standard arithmetic at 2002, standard-decimal at 2014, the documented .NET <see cref="decimal"/> mode from 2023);
/// <b>AS LENGTH OF data-name-2</b> (GR6 — the value of the §2023:15.50 LENGTH function: <c>ItemLength.Positions</c>,
/// THE §2023:15.50.4 RV1/r2/r3 fold the FUNCTION LENGTH binder reads, which is maximum-allocation based so the GR6
/// occurs-depending exception holds); <b>AS BYTE-LENGTH OF data-name-1</b> (GR5 — the value of the §2023:15.14
/// BYTE-LENGTH function: <c>DataItem.ByteWidth</c>, the fold FUNCTION BYTE-LENGTH reads; the same binder and the same
/// SR3/SR10/SR12 screens as LENGTH OF).
/// The <b>FROM compilation-variable-name-1</b> form (GR1/GR2 — the &gt;&gt;DEFINE tie-in) reads the group's
/// compilation-variable TIMELINE where the entry stands, the text of an imported skeleton's expansion the table the skeleton recorded (<see cref="CompilationVariableScope"/>, <see cref="ConstantOperandEvaluator.BindConstantFrom"/>; §2023:7.3.11.4 GR1, §2023:13.10.3
/// SR8): the conditional-compilation driver records every DEFINE in the resultant line frame, PUSH/POP
/// revoke as they do for every directive state, and the binder receives it through <c>DirectiveResults</c>. That
/// timeline IS ordered: §2023:7.3.11.4 GR1 scopes a definition to the text that follows the DEFINE.
/// <para>⛔ THE CONSTANT ENTRIES THEMSELVES ARE NOT ORDERED. No clause of §2023:13.10 or §2023:8.4 makes a
/// reference follow the constant entry it names, and §2023:13.10.3 SR4/SR5 — a length or a value "shall not be dependent,
/// directly or indirectly, upon the value of constant-name-1" — could not be broken if one had to. So every entry is
/// DECLARED before anything binds (<see cref="DeclareDataEntries"/>), <c>SymbolTable.Identify</c> binds one on demand,
/// a re-entry is the reported cycle, and a length phrase may measure an item described later
/// (<see cref="ConstantLengthOperand.LengthOperandItem"/>; the record-order half is <c>DataBinder.EntryOrder.cs</c>). A reference that precedes its
/// entry is therefore not undefined.</para>
/// <para>⛔ ONE JOB PER TYPE: this binder DECLARES the entries, binds each in order or on demand and reports a
/// cycle; the operand of an entry is evaluated by <see cref="ConstantOperandEvaluator"/> (AS literal-1, AS
/// arithmetic-expression-1, FROM) and <see cref="ConstantLengthOperand"/> (LENGTH OF, BYTE-LENGTH OF), which it constructs; an
/// integer constant-name in an <c>integer-n</c> position or a PICTURE repetition is read by <see cref="IntegerOperandConstants"/>
/// (<c>DataBinder.IntegerOperands</c>), and the VALUE operand's raw text by <c>ValueOperandReader.ConstantValueRawText</c>.</para>
/// </summary>
internal sealed class ConstantEntryBinder(DataBinder owner)
{
    /// <summary>The AS and FROM operands' evaluator: it asks this binder whether a constant-name operand closes
    /// a cycle, and which constant a bare reference names.</summary>
    private ConstantOperandEvaluator Operands => field ??= new ConstantOperandEvaluator(owner, ClosesConstantCycle, ConstantOf);

    /// <summary>The LENGTH OF / BYTE-LENGTH OF operand's reader.</summary>
    private ConstantLengthOperand Length => field ??= new ConstantLengthOperand(owner);

    // The constant-names themselves (each element's declared and bound entries, a method's other words, the containers'
    // GLOBAL constants) and their resolution are SymbolTable's (ConstantNames.cs; docs/rearchitecture/DESIGN-listing.md
    // section 6.7.1, listing step 6b slice 3): this binder declares the entries, binds them in order or on the table's
    // demand, and reads a constant-name only through SymbolTable.Identify.

    /// <summary>The constant a written word names here (<see cref="SymbolTable.Identify{T}(Antlr4.Runtime.ParserRuleContext, NameClassOf{T}, bool, NameReach, ReportSite)"/>'s
    /// constant arm, which binds a declared entry on demand), or null.</summary>
    private ConstantDef? ConstantNamed(Antlr4.Runtime.ParserRuleContext written, bool report) =>
        owner.Symbols.Identify(written, NameClasses.Constant, report)?.Symbol;

    // ── Declaration before binding ──────────────────────────────────────────────────────────────

    /// <summary>Every constant entry declared in this binder, its methods' included, by its body — how an in-order walk
    /// finds the declaration it has reached.</summary>
    private readonly Dictionary<Core.ConstantEntryBodyContext, DeclaredConstant> _constantByBody = [];

    /// <summary>The constant entries being evaluated, outermost first: the demand chain a circular reference closes.</summary>
    private readonly List<DeclaredConstant> _constantsInProgress = [];

    /// <summary>Collect every constant entry under <paramref name="scope"/> (a DATA DIVISION, or a method's) BEFORE any
    /// of it binds, and every data description entry's place in its section (<see cref="DataBinder.DeclareDataEntryRuns"/>), so a
    /// reference can name an entry that follows it. A method's entries join the method's own table, beside every other
    /// word its data division defines (<c>ConstantNames.DeclareMethodWord</c>; §2023:11.7.4 GR5).</summary>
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
    /// else this unit — once, whichever walk reaches it first. A local declaration SHADOWS a
    /// container's GLOBAL constant of the same name from here on (§2023:8.4.6), whether or not its own bind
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
                    $"{where}: a constant entry shall have level-number 1 or 01 ({owner.Edition.Edition.CiteRule("§2023:13.10.2", "§2023:13.10.2", y2002: "§2002:13.9.1", y2014: "§2014:13.10.1")})");
            if (name is null || CobolNames.Same(name, "FILLER"))
            {
                owner.Edition.Error(DiagnosticCatalog.ConstantEntryRule,
                    $"a constant entry shall be named — constant-name-1 is required ({owner.Edition.Edition.CiteRule("§2023:13.10.2", "§2023:13.10.2", y2002: "§2002:13.9.1", y2014: "§2014:13.10.1")})");
                d.State = ConstantBindState.Finished;
                return;
            }
            owner.Words.DeclareUserWord(name, UserWordKind.ConstantName);   // §2023:8.3.2.2 — the one declaration funnel
        }
        if (name is null) { d.State = ConstantBindState.Finished; return; }

        int evaluated = owner.Edition.ErrorsRecorded;
        d.State = ConstantBindState.Evaluating;
        _constantsInProgress.Add(d);
        ConstantDef? def;
        bool waits = false;
        try
        {
            def = EvaluateConstantEntry(d.Body, name, d.Level.Start, where, demanded, out waits);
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
        if (def is null)
        {
            // The entry yielded no value, and the evaluation reported why (here, or at an entry it depends on): on the refusal
            // ledger, so a reference to the constant-name is that report's consequence (NameResolution; kb/Work PB7440).
            if (owner.Edition.ErrorsRecorded != evaluated
                || ParseTreeWalk.Descendants(d.Body).OfType<Core.CobolWordContext>().Any(owner.Symbols.Constants.IsFailedConstant))
                owner.Edition.NoteEntryRefusalReported(d);
            return;
        }
        d.Def = def;   // what the entry stands for, which the finished symbol table reads off the entry's symbol (SymbolTableFinish)

        // §2023:13.10.3 SR9: "If constant-name-1 duplicates another constant-name, the specification of
        // arithmetic-expression-1, literal-1, data-name-1, data-name-2, or compilation-variable-name-1 shall be the
        // same as specified in the other constant-name" — the SPECIFICATIONS, as written, not the values they fold to
        // (`AS 5` then `AS 2 + 3`, and `AS LENGTH OF W` then `AS 7`, specify equal values by different text and
        // so differ). ⚠ DETERMINATION: "the same" is text-word equality under the ONE matcher the standard itself
        // defines for comparing written text (§2023:7.2.3.4 GR9c), COPY REPLACING — separators collapse to a space, COBOL
        // words compare without regard to case), so `AS 5` / `AS 05` / `AS +5` are three specifications. The two
        // entries are compared whichever binds first (an entry may now be bound on demand, out of source order).
        // ⚠ DETERMINATION: SR9's "duplicates another constant-name" is read within one source element
        // — a contained program's own declaration SHADOWS a container's GLOBAL constant of the same name
        // (DeclareConstant drops the inherited one), never a cross-element obligation to repeat its specification.
        // So the entries compared are those of the entry's own element (d.Method): a METHOD is a source element of its
        // own (§2023:3.164), and two methods, or a method and its object, may each declare the name freely.
        if (owner.Symbols.Constants.BindConstant(d, def) is { } prior)
        {
            if (!WiseOwl.Cobol.Frontend.Preprocessor.TextWordSequence.Matches(prior.Specification, def.Specification,
                    owner.Edition.Edition.HasCompilerDirectives))
                owner.Edition.Error(DiagnosticCatalog.ConstantEntryRule, $"{where}: duplicates constant-name "
                    + $"'{prior.Name}' with a different specification ('{def.Specification}', where the other entry "
                    + $"specifies '{prior.Specification}') — a duplicated constant-name shall carry the same "
                    + $"specification ({owner.Edition.Edition.CiteRule("§2023:13.10.3 SR9", "§2023:13.10.3 SR9", y2002: "§2002:13.9.2 SR9", y2014: "§2014:13.10.2 SR9")})");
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
                + $"operand depends, directly or indirectly, on the value of '{name}' ({owner.Edition.Edition.CiteRule("§2023:13.10.3 SR4", "§2023:13.10.3 SR4", y2002: "§2002:13.9.2 SR4", y2014: "§2014:13.10.2 SR4")})"
            : $"constant entry '{name}': circular dependence ({path}) — its value depends, directly or indirectly, on "
                + $"the value of '{name}' itself ({owner.Edition.Edition.CiteRule("§2023:13.10.3 SR5", "§2023:13.10.3 SR5", y2002: "§2002:13.9.2 SR5", y2014: "§2014:13.10.2 SR5")})");
    }

    /// <summary>The constant a BARE (unqualified, unsubscripted) data reference names, or null. A constant-name
    /// takes no qualifiers, subscripts, or reference-modification — it substitutes a literal (§2023:13.10.4 GR1) —
    /// so any suffixed reference falls through to ordinary resolution.</summary>
    internal ConstantDef? ConstantOf(Core.DataReferenceContext dref) =>
        dref.dataReferenceSuffix().Length == 0 && dref.cobolWord() is { } w ? ConstantNamed(w, report: true) : null;

    // ── The constant-entry bind (§2023:13.10) ─────────────────────────────────────────────────────────────────────

    /// <summary>The section walk has REACHED one constant entry (§2023:13.10.2 general format) — the
    /// <c>constantEntryBody</c> of a <c>dataDescriptionBody</c> (a record area, WORKING-STORAGE, LOCAL-STORAGE,
    /// LINKAGE) or of a <c>constantEntry</c> standing in the REPORT SECTION (§2023:13.8.2). Both spell
    /// the same body, so the caller passes the host entry (the diagnostic anchor), the entry's level-number, its
    /// optional name and the body. The entry binds here unless a reference bound it already, or it waits for an
    /// operand described later (<see cref="BindDeclaredConstant"/>). Produces NO <see cref="DataItem"/> (§2023:13.10.4 GR1/GR3 — a constant is a substitution, not storage). The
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
        Core.ConstantEntryBodyContext body, string name, Antlr4.Runtime.IToken entryStart, string where, bool demanded, out bool waits)
    {
        waits = false;
        bool isGlobal = body.globalClause() is not null;
        if (body.cobolWord() is { } variable)   // FROM compilation-variable-name-1 (§2023:13.10.2)
            return Operands.BindConstantFrom(name, isGlobal, variable, entryStart, where);
        var cv = body.constantValue();
        string spec = WrittenSpecification(cv);
        return cv.LENGTH() is not null
                ? Length.BindConstantLength(name, isGlobal, spec, cv.dataReference(), where, bytes: false, demanded, out waits)
            : cv.constantByteLengthWord() is not null
                ? Length.BindConstantLength(name, isGlobal, spec, cv.dataReference(), where, bytes: true, demanded, out waits)
            : cv.nonNumericLiteral() is { } nn ? Operands.BindConstantStringLiteral(name, isGlobal, spec, nn, where)
            : Operands.ConstantLiteralOperand(cv.arithmeticExpression()) is { } named ? named with { Name = name, IsGlobal = isGlobal, Specification = spec }
            : Operands.BindConstantArithmetic(name, isGlobal, spec, cv.arithmeticExpression(), where);
    }

    /// <summary>The AS operand's specification as written (§2023:13.10.3 SR9's subject): its tokens' texts, one space
    /// apart. Built from the parse tree's TOKENS, not the source span, so a comment written inside a multi-line
    /// operand (<c>AS 2 *&gt; two</c> / <c>+ 3</c>) is not part of it — joined into one line, the comment would
    /// have swallowed the rest of the operand and made unequal specifications compare equal.
    /// <para>A length phrase's specification is its KEYWORD and its operand, never the optional word OF (§2023:13.10.2 does
    /// not underline it, §2023:5.2.3): SR9 compares "the specification of … data-name-1, data-name-2", so
    /// <c>LENGTH W</c> and <c>LENGTH OF W</c> specify the same data-name-2 and are spelled the same here, while
    /// <c>BYTE-LENGTH OF W</c> (data-name-1) stays a different specification.</para></summary>
    private static string WrittenSpecification(Core.ConstantValueContext cv)
    {
        var tokens = new List<Antlr4.Runtime.IToken>();
        WrittenListReader.CollectLeafTokens(cv.dataReference() ?? (IParseTree)cv, tokens);
        string written = string.Join(' ', tokens.Select(t => t.Text));
        return cv.LENGTH() is not null ? "LENGTH OF " + written
            : cv.constantByteLengthWord() is not null ? "BYTE-LENGTH OF " + written
            : written;
    }

    /// <summary>⛔ WHETHER THE COMPILE EDITION HAS A CONSTANT-NAME TO STAND WHERE A FORMAT SPECIFIES A LITERAL: ISO §2023:13.10.3 SR2 puts one "anywhere that a format specifies a literal", and the constant entry that
    /// declares it is COBOL-2002's (constant-entry-2002), so a COBOL-85 refusal of a word in a literal position never
    /// offers one. The parse-side twin is <c>EditionWordPredicates.PrintsConstantName</c>.</summary>
    internal static bool ConstantNamesExist(EditionContext edition) =>
        WiseOwl.Cobol.Editions.ConstructRegistry.IsAvailable(edition.Edition, WiseOwl.Cobol.Editions.Constructs.ConstantEntry2002);
}
