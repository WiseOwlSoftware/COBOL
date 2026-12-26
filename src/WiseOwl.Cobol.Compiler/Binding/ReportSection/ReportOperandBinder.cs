// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound.Reports;
using WiseOwl.Cobol.Compiler.Binding.DataDescription;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Expressions;

using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding.ReportSection;

using static WiseOwl.Cobol.Compiler.Binding.ReportSection.ReportGroupRules;

using Core = CobolParserCore;
using WiseOwl.Cobol.Runtime;

/// <summary>
/// ⛔ THE OPERANDS OF AN ENTRY'S SOURCE, SUM AND VALUE CLAUSES AS THE WALK BINDS THEM (DESIGN-architecture-review.md §8.3 (12), step 9): the SUM
/// counter family with its reserved id block, the SOURCE family whose occurrences a rolled total adds (§2023:13.18.54.4 GR6, "the value added is
/// that of the corresponding sum counter"), the occurrence recorder, which takes its presence from <see cref="ReportGroupBuild.Present"/>, and the
/// one operand-count screen both clauses feed. It shares the driver's <see cref="ReportControlOperands"/> and <see cref="ReportEntryScreens"/>;
/// the report section's binder holds it as <c>Operands</c>.
/// </summary>
internal sealed class ReportOperandBinder(DataBinder host, ReportScope scope, ReportControlOperands controls, ReportEntryScreens screens)
    : ReportSectionPart(host, scope)
{
    /// <summary>The one capture of an operand that names a control, which the driver shares.</summary>
    private readonly ReportControlOperands _controls = controls;

    /// <summary>The rules over the written entries and the per-item screens, which the driver shares.</summary>
    private ReportEntryScreens Screens { get; } = screens;

    /// <summary>
    /// The <see cref="ReportSumFamily"/> of SUM entry <paramref name="ge"/> — created at the entry's FIRST replay and
    /// found again by every later one. Creating it RESERVES the family's counter-id block (the next
    /// <see cref="ReportSumFamily.Count"/> ids after the previous family's), builds the register the counter is as
    /// a data item (GR1), and publishes the counter's name (GR5).
    /// <para><b>The extents</b> are §2023:13.15.4 GR3's repetition vehicles, outermost first: one per enclosing
    /// repeating entry (<see cref="ReportGroupBuild.Repetitions"/> — an OCCURS clause, or a multiple LINE clause by
    /// §2023:13.18.35.4 GR9), then the entry's own multiple COLUMN clause by §2023:13.18.14.4 GR12 ("functionally equivalent to
    /// a COLUMN clause with a single operand, together with a simple OCCURS clause whose integer is equal to the
    /// number of operands"). §2023:13.18.14.3 SR10a forbids an OCCURS clause in the same entry as a multiple COLUMN
    /// clause, so the entry's own vehicle is at most one of the two.</para>
    /// <para><b>The register</b> is the counter's ONE description, shared by every occurrence: the GR1 profile
    /// (<see cref="PicInfo.SumCounterItem"/>), and for a repeating entry a synthetic ancestor per enclosing
    /// repetition with <see cref="DataItem.Occurs"/> = its extent, the register itself carrying the COLUMN extent —
    /// so §2023:8.4.2.3.3 SR3's count (<see cref="DataItem.SubscriptArity"/>) and order
    /// (<see cref="DataItem.SubscriptLevels"/>) are the ordinary ones.</para>
    /// </summary>
    internal ReportSumFamily SumFamilyOf(Core.ReportGroupEntryContext ge, string? entryName, string? picText,
        int columnCount, List<(int Level, ReportPresentWhen? Cond, int Reps, string? Name)> chain,
        ReportModel model, ReportGroupBuild st)
    {
        if (st.SumFamilies.TryGetValue(ge, out var known)) return known;
        // Scale-derivation analysis (GR1) — threads the edition + the program currency symbol like every other
        // Analyze site (a custom §2023:12.3.7 currency symbol in a SUM counter's PICTURE must classify, not error).
        string sumWhere = $"RD '{model.DisplayName}' SUM counter '{entryName ?? "FILLER"}'";
        var pic = picText is not null
            ? PictureAnalyzer.Analyze(picText, Usage.Display, Edition, sumWhere, currencies: _d.State.Configuration.CurrencySigns,
                decimalPointIsComma: _d.State.Configuration.DecimalPointIsComma)
            : null;
        Screens.ScreenReportEntryPicture(ge, pic, picText, sumWhere, summed: true);   // §2023:13.18.40.3 SR14, §2023:13.18.54.3 SR2
        // ⛔ THE COUNTER'S SCALE IS THE ENTRY PICTURE'S RECEIVER SCALE, NOT `pic.Scale`. §2023:13.18.54.4 GR1
        // derives the counter's digits — integral AND fractional — from the entry's PICTURE excluding insertion editing
        // characters, and a NUMERIC-EDITED PicInfo carries Scale 0 (its fraction lives in the mask), so `PIC 99.99 SUM
        // WS-F` registered a scale-0 counter and truncated every addend to an integer (2.75 twice printed 04.00 for the
        // 05.50 owed). The one rule every store already asks (PicInfo.ReceiverScale) answers it.
        int sumScale = pic?.ReceiverScale() ?? 0;
        int baseId = model.SumFamilies.Count == 0 ? 0 : model.SumFamilies[^1].BaseId + model.SumFamilies[^1].Count;
        // The synthetic OCCURS chain: one ancestor per enclosing repetition (outermost first), each an implicit
        // table level of the counter — never storage, never in ByName, reachable only through the register.
        DataItem? parent = null;
        for (int k = 0; k < st.Repetitions.Count; k++)
        {
            var level = new DataItem
            {
                Level = 48,
                DeclaredAt = Edition.Cursor,
                ClrName = $"{NamingConvention.SumCounterName(model.Name, baseId)}_occ{k}",
                Occurs = st.Repetitions[k].Spec.Max,
                Parent = parent,
            };
            level.Uid = _d.TakeUid();
            parent = level;
        }
        var family = new ReportSumFamily
        {
            Name = entryName,
            Report = model,
            Entry = _d.ClauseSyntax.EntryOf(ge),
            Group = st.Group!,
            BaseId = baseId,
            Repetitions = [.. st.Repetitions.Select(f => f.Spec)],
            Columns = Math.Max(1, columnCount),
            Scale = sumScale,
            // §2023:8.4.2.2.3 SR4 — the counter is subordinate to every level above its entry.
            Qualification = [.. Enumerable.Reverse(chain).Select(f => f.Name)],
            // The counter AS A DATA ITEM (GR1) — the implicitly-defined register a procedure division reference
            // resolves to (GR5 names it, GR12 permits altering it). Off ByName/Roots, exactly like the OCCURS
            // DYNAMIC CAPACITY register: its value IS the engine's, so it allocates no storage.
            Register = new DataItem
            {
                Level = 49,
                DeclaredAt = Edition.Cursor,
                CobolName = entryName,
                ClrName = NamingConvention.SumCounterName(model.Name, baseId),
                Pic = PicInfo.SumCounterItem(pic is null ? 18 : SumCounterDigits(pic, Edition.DialectLevel), sumScale),
                Occurs = columnCount > 1 ? columnCount : null,
                Parent = parent,
                Uid = _d.TakeUid(),
            },
            // Preserve a floating-point-edited / national-edited PICTURE gate for the post-bind GateData report-Sums
            // walk (this PicInfo is otherwise discarded — only Scale is used — so the 0900 would drop; DEVLOG 740).
            SkeletonGate = pic?.ConstructId(),
            SkeletonWhere = sumWhere,
        };
        st.SumFamilies[ge] = family;
        family.Entry.Describe(family.Register);   // §2023:13.18.54.4 GR5: the entry's data-name names the counter
        model.SumFamilies.Add(family);
        model.EntryFamilies.Add(family);
        // §2023:13.18.54.4 GR5 — a data-name immediately after the level number names THE COUNTER. Publish it into
        // the source element's name space so GR12's permission to read or alter it can be exercised; the entry
        // keeps its own counter whether or not another entry spells its name the same way (GR1).
        if (entryName is not null)
        {
            _d.Symbols.Reports.DeclareSumCounter(entryName, model, family);
        }
        return family;
    }

    /// <summary>The <see cref="ReportSourceFamily"/> of SOURCE / VALUE entry <paramref name="ge"/> — created at the
    /// entry's FIRST replay and found again by every later one, the twin of
    /// <see cref="SumFamilyOf"/>: the same repetition geometry, so a rolled total maps an addend's occurrences onto a
    /// counter's by one arithmetic (§2023:13.18.54.4 GR8).</summary>
    internal ReportSourceFamily SourceFamilyOf(Core.ReportGroupEntryContext ge, string? entryName, int columnCount,
        List<(int Level, ReportPresentWhen? Cond, int Reps, string? Name)> chain,
        ReportModel model, ReportGroupBuild st)
    {
        if (st.SourceFamilies.TryGetValue(ge, out var known)) return known;
        var family = new ReportSourceFamily
        {
            Name = entryName,
            Report = model,
            Entry = _d.ClauseSyntax.EntryOf(ge),
            Group = st.Group!,
            Repetitions = [.. st.Repetitions.Select(f => f.Spec)],
            Columns = Math.Max(1, columnCount),
            // §2023:8.4.2.2.3 SR4 — the entry is subordinate to every level above it.
            Qualification = [.. Enumerable.Reverse(chain).Select(f => f.Name)],
        };
        st.SourceFamilies[ge] = family;
        model.EntryFamilies.Add(family);
        return family;
    }

    /// <summary>Record the occurrences of a SOURCE / VALUE entry for THIS replay: <paramref name="placements"/>
    /// of them — one per COLUMN operand of a multiple COLUMN clause, else one — each taking operand
    /// <c>(first ordinal + j) mod count</c> of <paramref name="operands"/> (§2023:13.18.53.4 GR4 / §2023:13.18.63.4 GR23:
    /// "successive operands are assigned to successive repeating printable items … If no further operands remain,
    /// assignment begins again from the first operand"), and each carrying the FULL presence chain §2023:13.18.54.4 GR11
    /// asks of data-name-1 — the conditions of every enclosing entry and of its own, its GROUP INDICATE clause
    /// (<paramref name="indicatedBy"/>) and this replay's OCCURS … DEPENDING tests — exactly as a SUM entry's counter carries them (GR10).</summary>
    internal void RecordSourceOccurrences(ReportSourceFamily family, IReadOnlyList<ReportFieldSource> operands,
        int placements, ReportPresentWhen? ownCond, ReportGroupBuild st, IReadOnlyList<ReportVaryingUse> varyings,
        ReportModel model, int? firstOrdinal = null, ReportEntry? indicatedBy = null)
    {
        for (int j = 0; j < Math.Max(1, placements); j++)
        {
            var coordinates = new List<int>(st.Repetitions.Count + 1);
            foreach (var frame in st.Repetitions) coordinates.Add(frame.Ordinal);
            if (family.Columns > 1) coordinates.Add(j);
            int ordinal = firstOrdinal is { } first ? first + j : family.Linear(coordinates);
            var occurrence = new ReportItemOccurrence
            {
                Family = family, Coordinates = coordinates, Source = operands[ordinal % operands.Count],
            };
            occurrence.Varyings.AddRange(varyings);
            st.Present(occurrence, ownCond, varyings, indicatedBy: indicatedBy);
            family.Occurrences.Add(occurrence);
            model.ItemOccurrences.Add(occurrence);
        }
    }

    /// <summary>Bind ONE SOURCE clause operand (ISO §2023:13.18.53.2 — the clause writes
    /// `{ identifier-1 | arithmetic-expression-1 } …`). identifier-1 is §2023:13.18.53.4 GR1's implicit MOVE sender; an
    /// arithmetic-expression-1 operand, an identifier under the clause's ROUNDED phrase (SR5) and a constant-name
    /// are <see cref="FieldComputeSource"/>, GR2's implicit COMPUTE. BOTH arms keep the operand as its parse tree
    /// and bind it in the PROCEDURE phase through the ONE host binder (a subscript may
    /// be an index-name or an expression and has no value at data bind), so every shape an operand can take — a
    /// subscript, a reference-modification, a counter of this or another report, a sum counter of the current
    /// report, a VARYING counter in scope — is bound by the machinery that already knows it.</summary>
    internal ReportFieldSource BindSourceOperand(Core.ReportValueOperandContext op, Core.RoundedPhraseContext? rounded)
    {
        // §2023:13.18.53.3 SR5 makes an identifier-1 written WITH the ROUNDED phrase an arithmetic-expression, so the
        // two forms merge here and GR2's COMPUTE governs both.
        if (SourceIdentifierOf(op) is not { } identifier || rounded is not null)
        {
            var expression = new FieldComputeSource(WrittenSource.Of(op))
            {
                At = ExpansionToken.CursorOf(op.Start), Words = WordsOf(op), HasRoundedPhrase = rounded is not null,
            };
            _d.ClauseSyntax.SourceExpressions.Add(expression, (op, rounded));
            return expression;
        }
        var reference = new FieldReferenceSource(WrittenSource.Of(op))
        {
            At = ExpansionToken.CursorOf(identifier.Start), Words = WordsOf(identifier), IsDataReference = identifier is Core.DataReferenceContext,
        };
        _d.ClauseSyntax.SourceIdentifiers.Add(reference, identifier);
        return reference;
    }

    /// <summary>ISO §2023:13.18.53.3 SR7 — "If the SOURCE clause has more than one operand of which at least one is an
    /// arithmetic-expression, each operand shall be enclosed in parentheses." ENFORCED, not assumed from the
    /// grammar's shape: operands are separated by nothing but a space, so without the parentheses the standard's
    /// own general format would not say where one operand ends. EVERY operand takes them, including the bare
    /// identifiers. The ROUNDED phrase makes every operand an arithmetic-expression: "If identifier-1 is specified with the ROUNDED
    /// phrase, it is considered to be an arithmetic-expression" (§2023:13.18.53.3 SR5), and the phrase is the clause's, after its last
    /// operand, so <c>SOURCES ARE A B ROUNDED</c> needs the parentheses and <c>SOURCES ARE A B</c> does not.</summary>
    internal void ScreenSourceOperandParens(Core.ReportValueOperandContext[] ops, bool rounded, string where)
    {
        if (ops.Length <= 1) return;
        if (!rounded && !ops.Any(o => SourceIdentifierOf(o) is null)) return;   // every operand is identifier-1 — SR7 is silent
        // "enclosed in parentheses": the operand's sole primary is `LPAREN arithmeticExpression RPAREN` (GROUPING-PAREN-ONLY:
        // a FUNCTION argument list's FNARG_LPAREN, §2023:8.4.3.2.3 SR6, belongs to `functionCall` and encloses no operand, so
        // `SOURCES ARE FUNCTION MAX(A B) (C)` leaves the first operand unparenthesized, which is what SR7 refuses).
        foreach (var o in ops.Where(o => SoleOperand.Primary(o.arithmeticExpression())?.LPAREN() is null))
            Edition.Error(DiagnosticCatalog.ReportSourceOperandParens, $"{where}: the SOURCE clause has "
                + $"{ops.Length} operands of which at least one is an arithmetic-expression"
                + (rounded ? $" (the ROUNDED phrase makes each operand one, {Edition.Edition.CiteRuleFrom2002("§2002:13.16.51.2 SR5", "§2023:13.18.53.3 SR5", y2014: "§2014:13.18.53.2 SR5")})" : "")
                + $", so each operand shall be enclosed in parentheses ({Edition.Edition.CiteRuleFrom2002("§2002:13.16.51.2 SR7", "§2023:13.18.53.3 SR7", y2014: "§2014:13.18.53.2 SR7")}); "
                + $"'{WrittenSource.Of(o)}' is not.");
    }

    /// <summary>⛔ THE ONE FORM CLASSIFIER OF A REPORT VALUE-CLAUSE OPERAND: the bare
    /// <c>dataReference</c> an operand IS when it is written as identifier-1 / data-name-1 — else null, meaning
    /// arithmetic-expression-1. <see cref="SoleOperand.DataRef"/> is the SYNTACTIC walk (the one sole-operand
    /// descent, so SOURCE and SUM class a form exactly as every other sole-operand rule does); this adds the one semantic fact
    /// the syntax cannot say: a bare word that names a CONSTANT is no identifier. §2023:13.10.3 SR2 lets a constant-name
    /// "be used anywhere that a format specifies a literal of the class and category of constant-name-1", the
    /// operand brace of §2023:13.18.53.2 / §2023:13.18.54.2 specifies an arithmetic-expression, and an arithmetic-expression's
    /// operand may be a numeric literal — so `SOURCE KC` is arithmetic-expression-1 whose one operand is the constant
    /// (SR3 then asks the entry for a numeric item, a non-numeric constant is §2023:8.8.1.1's refusal), never an
    /// identifier that fails to resolve in storage. SOURCE and SUM both ask it here, so neither can drift.</summary>
    private Core.DataReferenceContext? IdentifierOperandOf(Core.ReportValueOperandContext op) =>
        SoleOperand.DataRef(op.arithmeticExpression()) is { } dref && _d.ConstantOfIdentifierPosition(dref) is null ? dref : null;

    /// <summary>⛔ THE SOURCE CLAUSE'S identifier-1: the identifier a SOURCE operand IS when it is written
    /// as one — the bare data reference <see cref="IdentifierOperandOf"/> answers, or a function-identifier, inline method
    /// invocation, object-view or SELF / SUPER written as the whole operand (<see cref="SoleOperand.TemporaryIdentifier"/>)
    /// — else null, meaning arithmetic-expression-1. A function-identifier is an identifier (§2023:8.4.3.1.2 Format 1), and
    /// §2023:15.2 lets a function "be used anywhere a sending data item of that class and category may be specified", so
    /// `SOURCE FUNCTION UPPER-CASE(T)` is identifier-1, the sending operand of §2023:13.18.53.4 GR1's implicit MOVE, and SR3's
    /// numeric entry is not asked of it (§1985:IV.4.3.8.3.3 SR3 says the same of an alphanumeric function at 85). SUM keeps
    /// <see cref="IdentifierOperandOf"/>: its addend is added, so a sole function is arithmetic-expression-1 there.</summary>
    internal Antlr4.Runtime.ParserRuleContext? SourceIdentifierOf(Core.ReportValueOperandContext op) =>
        (Antlr4.Runtime.ParserRuleContext?)IdentifierOperandOf(op) ?? SoleOperand.TemporaryIdentifier(op.arithmeticExpression());

    /// <summary>⛔ ISO §2023:13.18.54.4 GR1 — the sum counter's digit count, "derived from the corresponding number of
    /// digits, excluding insertion editing characters, in the PICTURE clause of the entry containing the SUM
    /// clause". It is the counter's CAPACITY: an addition past it is the GR3 size error, and a set size error
    /// indicator prints the item as spaces (GR4), so an undercount is a wrong answer on every report. The count is per category, over the categories §2023:13.18.54.3 SR2 admits (a receiving operand of a
    /// numeric MOVE):
    /// <list type="bullet">
    /// <item>numeric — the '9' positions (<see cref="PicInfo.Digits"/>, the digits the item stores);</item>
    /// <item>numeric-edited — every DIGIT POSITION (<see cref="PicInfo.DigitPositions"/>: '9', 'Z', '*' and the
    /// floating-insertion positions), not <see cref="PicInfo.Digits"/>, which counts only the '9's — PIC ZZ9 is a
    /// three-digit counter, and reading it as a one-digit one made every total past 9 print as spaces;</item>
    /// <item>alphanumeric / national, edited or not — each character position except an insertion editing
    /// character ('B', '0', '/' — the simple insertion of §2023:13.18.40.5 GR1): the MOVE of an unsigned integer into such an
    /// item places one digit per position, so X(4) holds a four-digit counter. The clamp this replaced read the
    /// category's zero '9' count as ONE digit, printing "4" for a total of 24 (or spaces once the size error
    /// indicator existed). At COBOL-85 that count is capped: §1985:XIII.3.19.4 GR1 c. gives the alphanumeric and
    /// alphanumeric edited counter "the size of that data item, excluding any editing characters, or 18 characters,
    /// whichever is smaller", so an X(20) entry has an 18-digit counter that the GR4 MOVE left-justifies in its 20
    /// positions. The 2002 text dropped the cap (§2002:13.16.52.3 GR1 reads every category's digits the 2023 way).</item>
    /// </list></summary>
    internal static int SumCounterDigits(PicInfo pic, int year) => pic.Category switch
    {
        PicCategory.Numeric => pic.Digits,
        PicCategory.NumericEdited => pic.DigitPositions,
        _ when !DialectBehaviors.IsActive(DialectBehavior.SumCounterAlphanumericCap, year) => Math.Min(CharacterDigits(pic), Cobol85AlphanumericSumCounterDigits),
        _ => CharacterDigits(pic),
    };

    /// <summary>§1985:XIII.3.19.4 GR1 c.'s "18 characters".</summary>
    private const int Cobol85AlphanumericSumCounterDigits = 18;

    /// <summary>The character positions of an alphanumeric or national SUM entry's PICTURE, less its insertion editing
    /// characters ('B', '0', '/').</summary>
    private static int CharacterDigits(PicInfo pic) => pic.EditMask is { } mask
        ? mask.Count(c => c is not ('B' or '0' or '/'))
        : DataItemLayout.DisplayTextWidthOf(pic);

    /// <summary>Bind ONE OCCURRENCE of an entry's SUM clause (ISO §2023:13.18.54) into the <see cref="ReportSumModel"/>
    /// whose id is <paramref name="id"/> (<see cref="ReportSumFamily.IdAt"/>): the addend TERMS, their UPON
    /// operands, and the RESET operand. The counter's name, register and scale are the entry's
    /// (<paramref name="family"/>).
    /// <para>⛔ IT TAKES EVERY <c>SUM …</c> GROUP OF THE CLAUSE, not one. §2023:13.18.54.3 SR1 — "The
    /// whole clause is referred to as a SUM clause even though the SUM keyword may appear more than once" — and
    /// §2023:13.18.54.4 GR1 establishes ONE counter per ENTRY, so the groups are terms of a single counter and each
    /// keeps its OWN UPON list (GR7c2 attaches the phrase to its group). The clause's one RESET phrase and one
    /// rounded-phrase follow the groups (§2023:13.18.54.2), and the grammar says so.</para></summary>
    internal ReportSumModel BindSumClause(Core.ReportSumClauseContext clause, ReportSumFamily family,
        int id, string? entryName, ReportGroupModel group, ReportModel model, bool hasColumn)
    {
        var sum = new ReportSumModel
        {
            // §2023:13.18.54.4 GR1 — one counter per ENTRY OCCURRENCE: the identity is the occurrence's id within the
            // report description, and GR5's data-name rides on the family as the counter's NAME.
            Id = id,
            Family = family,
            PrintedIn = group,
        };
        foreach (var sg in clause.reportSumGroup())
        {
            var term = new ReportSumTerm();
            foreach (var op in sg.reportValueOperand())
                term.Addends.Add(SumAddendRef(op, model));
            // UPON data-name-2 (SR7) — the WHOLE written reference: the one qualifier the rule allows is a
            // report-name, and §2023:8.4.3.3.3 SR5's NOTE bars a ref-mod wherever a general format writes
            // data-name-n. Resolution waits for ResolveReports (a detail may be described after this entry).
            foreach (var up in sg.dataReference())
                if (UponDetailRef(up, model) is { } det) term.Upon.Add(det);
            sum.Terms.Add(term);
        }
        // §2023:13.18.54.2 — the rounded-phrase sits OUTSIDE the repeated SUM … UPON group (PDF p487 rendered), so the
        // clause has at most one. It governs §2023:13.18.54.4 GR4's delivery of the counter to the printable item, which
        // is why SR3 requires the COLUMN clause that defines that item.
        if (clause.roundedPhrase() is { } rnd)
        {
            if (!hasColumn && Edition.Edition.SumRoundedRequiresColumn)
                Edition.Error(DiagnosticCatalog.ReportSumRoundedWithoutColumn, $"RD '{model.DisplayName}' entry "
                    + $"'{entryName ?? "FILLER"}': the SUM clause writes a ROUNDED phrase, which is permitted "
                    + "only if the COLUMN clause is specified for the subject of the entry ("
                    + EditionInfo.Designated(SumRoundedClause + " SR3") + ") — the phrase governs "
                    + Edition.Edition.CiteFrom2014("§2014:13.18.54.3 GR4", "§2023:13.18.54.4 GR4")
                    + "'s transfer of the sum counter to the "
                    + "printable item, and this entry defines none.");
            else
            {
                sum.HasRoundedPhrase = true;
                _d.ClauseSyntax.SumRoundedPhrases.Add(sum, rnd);
            }
        }
        // §2023:13.18.54.2 — the RESET phrase sits OUTSIDE the repeated SUM … UPON group, so the clause has at most one.
        if (clause.reportSumReset() is { } reset)
        {
            sum.ResetAt = ExpansionToken.CursorOf(reset.Start);
            if (reset.FINAL() is not null) sum.ResetFinal = true;
            else if (reset.dataReference() is { } rref)
                sum.ResetOperand = _controls.ControlOperandRef(rref, DiagnosticCatalog.ReportResetNotControlOperand,
                    $"RD '{model.DisplayName}': SUM … RESET ON operand", new("§1985:XIII.3.19.3 SR4", "§2023:13.18.54.3 SR8", "§2002:13.16.52.2 SR7", "§2014:13.18.54.2 SR8"));
        }
        model.Sums.Add(sum);   // in binding order; SealSumCounters puts the list in id order
        return sum;
    }

    /// <summary>⛔ THE ONE CAPTURE OF A SUM ADDEND. An addend written as <c>identifier-1</c> is an
    /// ORDINARY IDENTIFIER — §2023:8.4.3.1.2 Format 2, <i>qualified-data-name-with-subscripts</i> — so the whole
    /// written reference is kept and the VALUE is bound in the procedure phase through the one expression binder.
    /// Only the shape a syntax rule forbids is screened here, lexically:
    /// <para>A REFERENCE-MODIFIED addend is rejected. §2023:13.18.54.3 SR5 requires identifier-1 to "specify a numeric
    /// data item", and §2023:8.4.3.3.4 GR6c makes the unique data item reference modification creates "class and
    /// category alphanumeric" unless the usage is national — never numeric — so no reference-modified spelling
    /// can satisfy SR5. It was being DROPPED silently: <c>SUM WS-TXT(1:2)</c> summed the whole item.</para>
    /// <para>The SUBSCRIPT is NOT screened — it is the legal spelling this helper exists to carry (§2023:8.4.2.3
    /// subscripting an identifier), and it reaches the emitter as a bound expression.</para>
    /// <para>⛔ THE THIRD ADDEND FORM. §2023:13.18.54.3 SR1 — "Each data-name-1, identifier-1 or
    /// arithmetic-expression-1 is an addend" — and an EXPRESSION addend is not a reference at all: its rule is
    /// SR6 ("any identifiers it contains may reference entries in any section of the data division other than
    /// the report section"), never SR4/SR5's, and §2023:13.18.54.4 GR3 gives it the COMPUTE-with-ON-SIZE-ERROR
    /// accumulation in place of the ADD. It carries no base name to screen here; the whole tree goes to the ONE
    /// expression binder, and the SR6 screen runs at resolution where the report-section name set is known.</para></summary>
    private ReportSumAddend SumAddendRef(Core.ReportValueOperandContext op, ReportModel model)
    {
        string written = WrittenSource.Of(op);
        var dref = IdentifierOperandOf(op);
        var addend = new ReportSumAddend
        {
            At = ExpansionToken.CursorOf(op.Start), Words = WordsOf(op), IsExpression = dref is null,
            Operand = dref is null ? new WrittenDataName("") : DataNameOperands.KeyReference(dref), Written = written,
        };
        _d.ClauseSyntax.SumAddends.Add(addend, (op, dref));
        if (dref is null) return addend;
        if (RefModBinder.SuffixParts(dref).RefMods.Count > 0)
        {
            Edition.Error(DiagnosticCatalog.ReportSumAddendNotNumeric, $"RD '{model.DisplayName}': SUM addend '{written}' is reference-modified. "
                + $"The addend shall specify a numeric data item ({Edition.Edition.CiteRule("§1985:XIII.3.19.3 SR1", "§2023:13.18.54.3 SR5", y2002: "§2002:13.16.52.2 SR4", y2014: "§2014:13.18.54.2 SR5")}), and reference "
                + $"modification creates a data item of class and category alphanumeric{Edition.Edition.Choose("", " unless the usage is national")} ({Edition.Edition.Cite("§1985:IV.4.3.8.4.4 GR5", "§2023:8.4.3.3.4 GR6c", y2002: "§2002:8.4.2.3.3 GR6c", y2014: "§2014:8.4.2.3.3 GR6c")}), so a reference-modified addend is never numeric.");
            addend.Rejected = true;
        }
        return addend;
    }

    /// <summary>⛔ THE ONE CAPTURE OF AN <c>UPON data-name-2</c> OPERAND. ISO §2023:13.18.54.3 SR7:
    /// "Data-name-2 shall be the name of a detail. It may be qualified only by a report-name." The operand is
    /// therefore a report-group reference exactly as <c>GENERATE data-name-1</c> writes one, and it resolves
    /// through the ONE funnel (<see cref="ReportGroupResolution"/>) in <see cref="ResolveReports"/>, once every
    /// group is described. Here only the SHAPE is screened — a data-name-n position admits no reference
    /// modification (§2023:8.4.3.3.3 SR5 NOTE) and no subscript (§2023:8.4.2.3.3 SR2 permits one only for an item that has
    /// an OCCURS clause, which a report group never does), and SR7 allows at most ONE qualifier.
    /// <para>Before this, the operand was reduced to <c>up.cobolWord()?.GetText()</c> — the first word — so the
    /// report-name qualifier was dropped and nothing checked that the name was a detail at all: <c>UPON CFT</c>
    /// (a control footing) and <c>UPON NOSUCH</c> both compiled clean and silently totalled nothing.</para>
    /// Returns null when the operand is rejected, so it contributes no run-time filter entry.</summary>
    private ReportDetailRef? UponDetailRef(Core.DataReferenceContext dref, ReportModel model)
    {
        var quals = ReferenceResolver.ReadWritten(dref).Qualifiers;
        string written = WrittenSource.Of(dref);
        var (subscripts, refMods) = RefModBinder.SuffixParts(dref);
        if (subscripts.Count > 0 || refMods.Count > 0)
        {
            Edition.Error(DiagnosticCatalog.ReportSumUponNotDetail, $"RD '{model.DisplayName}': the UPON operand '{written}' is "
                + $"{(refMods.Count > 0 ? "reference-modified" : "subscripted")}. Data-name-2 shall be the name of "
                + $"a detail ({Edition.Edition.CiteRuleByChain("§2023:13.18.54.3 SR7", y2002: "§2002:13.16.52.2 SR6", y2014: "§2014:13.18.54.2 SR7")}) — a report group is named, never indexed, and where a general "
                + "format writes data-name-n reference modification is not permitted"
                + Edition.Edition.Cite("", " (§2023:8.4.3.3.3 SR5 NOTE)",
                    y2002: " (§2002:8.4.2.3.2 SR5, which allows reference modification only where an identifier is permitted)",
                    y2014: " (§2014:8.4.2.3.2 SR5, which allows reference modification only where an identifier is permitted)") + ".");
            return null;
        }
        if (quals.Count > 1)
        {
            Edition.Error(DiagnosticCatalog.ReportSumUponNotDetail, $"RD '{model.DisplayName}': the UPON operand '{written}' carries "
                + $"{quals.Count} qualifiers; "
                + Edition.Edition.Cite("data-name-1 \"may be qualified by a report-name\" (§1985:XIII.3.19.3 SR2)",
                    "data-name-2 \"may be qualified only by a report-name\" (ISO §2023:13.18.54.3 SR7)",
                    y2002: "data-name-2 \"may be qualified by a report-name\" (ISO §2002:13.16.52.2 SR6)",
                    y2014: "data-name-2 \"may be qualified only by a report-name\" (ISO §2014:13.18.54.2 SR7)")
                + ", which is one qualifier" + Edition.Edition.Cite("", " (§2023:8.4.2.2.2 Format 1)", y2002: " (§2002:8.4.1.1.1 Format 1)", y2014: " (§2014:8.4.1.1.1 Format 1)") + ".");
            return null;
        }
        var detail = new ReportDetailRef { At = ExpansionToken.CursorOf(dref.Start), Written = ReportGroupResolution.Written(dref) };
        _d.ClauseSyntax.UponOperands.Add(detail, dref);
        return detail;
    }

    /// <summary>The SUM clause's ROUNDED rule's clause: §2014:13.18.54.2 at 2014, §2023:13.18.54.3 otherwise (asked from 2014 only,
    /// EditionInfo.SumRoundedRequiresColumn, so the earlier editions never show it).</summary>
    private string SumRoundedClause
    {
        get
        {
            return Edition.Edition.CiteFrom2014("§2014:13.18.54.2", "§2023:13.18.54.3");
        }
    }

    /// <summary>⛔ THE MULTI-OPERAND REPETITION RULE — ONE READER, TWO CLAUSES. ISO §2023:13.18.63.3
    /// SR35 (VALUE) and §2023:13.18.53.3 SR6 (SOURCE) are the same rule written twice: "If the … clause has more than
    /// one operand, the entry shall be a repeating entry or shall be subordinate to a repeating entry. The number
    /// of operands … shall be equal to the number of repetitions of the repeating entry or the same number
    /// multiplied by the number of repetitions of any number of successive repeating entries at higher levels
    /// than the repeating entry." The admissible counts are therefore the PREFIX PRODUCTS of
    /// <paramref name="repChain"/> — a non-repeating frame contributes a factor of 1, so the set is the same
    /// whether or not the non-repeating frames are filtered out — and sentence 1 is exactly "the full product is
    /// greater than 1". A single-operand clause is unconstrained by either sentence.
    /// <para>COBOL-85 has no repeating entry, and its formats give each clause one operand (VALUE §1985:XIII.3.22.2, SOURCE
    /// §1985:XIII.3.18.2), so that is what is said there. Operands whose number matches a repetition are left to the edition gate that
    /// refuses the repetition.</para></summary>
    internal void ScreenRepeatingOperandCount(int written, List<int> repChain, string where, string clause,
        DiagnosticDescriptor code, string rule)
    {
        if (written <= 1) return;
        int product = 1;
        var admissible = new List<int>(repChain.Count);
        foreach (int r in repChain) { product *= r; admissible.Add(product); }
        if (product > 1 && admissible.Contains(written)) return;
        if (!Edition.Edition.ReportEntryMayRepeat)
        {
            Edition.Error(code, $"{where}: the {clause} clause of a report group description entry names one operand ({written} written) ({rule})");
            return;
        }
        if (product <= 1)
        {
            Edition.Error(code, $"{where}: a {clause} clause with more than one operand ({written} written) requires "
                + $"the entry to be a repeating entry or to be subordinate to a repeating entry ({rule}); this entry "
                + "has no repetition — a multiple COLUMN clause, a multiple LINE clause or an OCCURS clause "
                + $"({Edition.Edition.CiteRuleFrom2002("§2002:13.13.3 GR3", "§2023:13.15.4 GR3", y2014: "§2014:13.15.3 GR3")})");
            return;
        }
        Edition.Error(code, $"{where}: a {clause} clause with more than one operand shall have as many operands "
            + $"as the entry has repetitions, or that number multiplied by the repetitions of successive higher "
            + $"repeating entries ({rule}) — {written} operands against "
            + $"{string.Join(" / ", admissible.Distinct())} admissible");
    }

    /// <summary>THE §2023:13.15.4 GR3 REPETITION COUNT of one report group description entry: "An entry that contains
    /// either an OCCURS clause or a LINE or COLUMN clause with more than one operand is said to be a repeating
    /// entry, and the number of repetitions is defined to be integer-2 of the OCCURS clause or the number of
    /// operands of the LINE or COLUMN clause, whichever is applicable. The number of repetitions of an entry that
    /// is not a repeating entry is defined to be 1."
    /// <para>ALL THREE of GR3's vehicles are LIVE: the multiple COLUMN clause as an operand
    /// list on one printable item, and the report-writer OCCURS clause (§2023:13.18.38 Format 3) and the multiple
    /// LINE clause (§2023:13.18.35.4 GR9's "simple OCCURS clause") as the subtree replay, on either axis. An entry
    /// whose vehicle a syntax rule REFUSED never reaches the operand-count screen. An entry carrying both an
    /// OCCURS and a multiple COLUMN clause defines integer-2 × operands distinct report items — the replay
    /// produces exactly that — so GR3's "whichever is applicable" is their product here; an OCCURS and a
    /// multiple LINE clause cannot share an entry (§2023:13.18.35.3 SR10d).</para></summary>
    internal static int EntryRepetitions(List<ReportColumnSpec> columns, ReportOccursSpec? occurs = null)
        => (columns.Count > 1 ? columns.Count : 1) * (occurs?.Max ?? 1);

    /// <summary>The repetition counts governing an entry, INNERMOST FIRST: the entry's own (§2023:13.15.4 GR3) then
    /// each enclosing entry's, so §2023:13.18.63.3 SR35 / §2023:13.18.53.3 SR6 read "the repeating entry … multiplied by
    /// the number of repetitions of any number of successive repeating entries at higher levels" straight off
    /// the scope stack.</summary>
    internal static List<int> RepetitionChain(List<ReportColumnSpec> columns, ReportOccursSpec? occurs,
        List<(int Level, ReportPresentWhen? Cond, int Reps, string? Name)> chain)
    {
        var reps = new List<int>(chain.Count + 1) { EntryRepetitions(columns, occurs) };
        for (int i = chain.Count - 1; i >= 0; i--) reps.Add(chain[i].Reps);
        return reps;
    }
}
