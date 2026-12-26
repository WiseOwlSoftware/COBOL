// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;

using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.Repository;
using WiseOwl.Cobol.Compiler.Oo;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Compiler.Binding;

using Core = CobolParserCore;

/// <summary>
/// The configuration-section services the data binder keeps for itself: the REPOSITORY paragraph's specifier screens
/// (§2023:12.3.8.3) and the constant-name readings a configuration literal asks (§2023:13.10.3 SR2). The seed that makes a contained
/// unit's configuration its container's (§2023:12.3.4 GR1) is <see cref="ConfigurationStep"/>'s; the SPECIAL-NAMES state and its
/// binding are <see cref="SpecialNamesBinder"/>'s.
/// </summary>
public sealed partial class DataBinder
{
    /// <summary>The unit's SPECIAL-NAMES binder and the configuration state it declares (ISO §2023:12.3.6, §2023:12.3.7): the
    /// switches, classes, alphabets, symbolic characters, locales, ordering tables, collating sequences, decimal
    /// point and currency signs. One per binder, made with it; every reader of these facts asks it here.</summary>
    public SpecialNamesBinder SpecialNames => field ??= new(this, Edition);

    /// <summary>The unit's FILE-CONTROL binder (ISO §2023:12.4.5): the entries it captures into <see cref="FileSlice.Declared"/>.
    /// One per binder, made with it.</summary>
    public FileControlBinder FileControl => field ??= new(this, Edition);

    /// <summary>The unit's FILE SECTION binder (ISO §2023:13.4.5, §2023:13.4.6): the FD and SD entries, attached to the files the
    /// FILE-CONTROL paragraph declared. One per binder, made with it.</summary>
    internal FileSectionBinder FileSection => field ??= new(this, Edition);

    /// <summary>The binder of the FD and SD clauses COBOL-2002 deleted: DATA RECORDS, VALUE OF and LABEL RECORDS. One per binder, made
    /// with it.</summary>
    internal ObsoleteFdClauseBinder ObsoleteFdClauses => field ??= new(this, Edition);

    /// <summary>The binder of the file control entries' PADDING CHARACTER clauses. One per binder, made with it.</summary>
    internal PaddingClauseBinder PaddingClause => field ??= new(this, Edition);

    /// <summary>The file control entries' COLLATING SEQUENCE clauses (ISO §2023:12.4.5.7) and their resolution to each key's alphabet.
    /// One per binder, made with it.</summary>
    internal FileCollatingResolver FileCollating => field ??= new(this, Edition);

    /// <summary>The resolution of every file's clause operands to data items, once the data division is built. One per binder, made with
    /// it.</summary>
    internal FileResolver FileResolution => field ??= new(this, Edition);

    /// <summary>The unit's I-O-CONTROL binder (ISO §2023:12.4.6): the SAME, MULTIPLE FILE and RERUN clauses, bound against the files
    /// the FILE-CONTROL paragraph declared. One per binder, made with it.</summary>
    internal IoControlBinder IoControl => field ??= new(this, Edition);

    /// <summary>The binder of the unit's APPLY COMMIT clause (ISO §2023:12.4.6.3), its rules and the items it saves. One per binder,
    /// made with it.</summary>
    internal ApplyCommitBinder ApplyCommit => field ??= new(this, Edition);

    // ── The §2023:12.3.8.2 program-specifier ──────────────────────────────────────────────────────
    /// <summary>Bind ONE <c>PROGRAM program-prototype-name-1 [AS literal-3]</c> entry of the REPOSITORY paragraph
    /// (ISO §2023:12.3.8.2's program-specifier, PDF page 334). Two declaration rules apply and both are checked here:
    /// §2023:12.3.8.3 syntax rule 2 (literal-3's class), and syntax rule 1 — "If any … program-prototype-name-1 … is
    /// specified more than once in the REPOSITORY paragraph, all the specifications for that name shall be
    /// identical", which for a program-specifier means the same externalized name.
    /// <para>What the specifier RESOLVES to — §2023:12.3.8.4 GR10's a)/b)/c) search of the compilation group, and
    /// §2023:12.3.8.3 SR15's "this specifier is ignored" for the unit's own or a containing program's name — needs the
    /// unit's identity and its siblings, which this binder does not have. Those run in
    /// <see cref="RepositoryPrototypeBinder.ResolvePrograms"/>, exactly where the function twin's GR11 search runs
    /// (<c>RepositoryPrototypeBinder.ResolveFunctions</c>, through <c>RepositoryResolver</c>). Collecting the SYNTAX here and resolving
    /// it there is the same split. The specifier is the symbol table's (<see cref="PrototypeNames.DeclareProgramSpecifier"/>).</para></summary>
    private void BindProgramSpecifier(Core.RepositoryEntryContext re, string name)
    {
        // A rejected literal-3 registers NO prototype (a CALL through it then draws the
        // undeclared-prototype diagnostic rather than silently activating the declared word), but the word IS declared by
        // the paragraph: it is remembered apart, so that diagnostic never calls it undeclared.
        if (BindSpecifierExternalizedName(re, "PROGRAM", name) is { } externalized)
            Symbols.Prototypes.DeclareProgramSpecifier(new ProgramSpecifier(name, externalized, re.externalizedNamePhrase() is not null, re));
        else
        {
            Symbols.Prototypes.RefuseProgramSpecifier(name, ProgramSpecifierRefusal.Literal3, re);
            Edition.NoteEntryRefusalReported(re);   // reported by BindSpecifierExternalizedName
        }
    }

    /// <summary>Bind ONE class-specifier or interface-specifier of the REPOSITORY paragraph, which declares <paramref name="word"/>.
    /// §2023:12.3.8.3 SR6 and SR9: without EXPANDS, "there shall be information in the external repository for the class" (the
    /// interface) — REPO-1 at the specifier when nothing answers it, COBOL1508 when several declare its word, and COBOL2969 when a second one declares the word (determination
    /// D-R3). The class table resolves the specifier (<see cref="RepositorySpecifierAnswers"/>); a program- or function-specifier waits
    /// for the group's units (<see cref="RepositoryPrototypeBinder"/>).</summary>
    private void BindClassOrInterfaceSpecifier(Core.RepositoryEntryContext re, string word, bool isInterface)
    {
        if (BindSpecifierExternalizedName(re, isInterface ? "INTERFACE" : "CLASS", word) is not { } identity)
        {
            Edition.NoteEntryRefusalReported(re);   // SR2 reported it; nothing remains to search for
            return;
        }
        if (re.expandsPhrase() is not null || RepositoryAnswers is not { } answers) return;
        bool byLiteral = re.externalizedNamePhrase() is not null;
        var family = isInterface ? RepositoryFamily.Interface : RepositoryFamily.Class;
        using var _ = Edition.At(re);
        if (answers.Ask(re, word, identity, isInterface) is not { } answer) return;
        if (answer.Outcome is SpecifierOutcome.Unanswered)
        {
            RepositoryNameRule.ReportUnanswered(family, word, identity, byLiteral, answer.Unit, () => answers.Searched(identity, isInterface), Edition);
            Edition.NoteEntryRefusalReported(re);
        }
        else if (answer.Outcome is SpecifierOutcome.Answered) RepositoryNameRule.ReportShadowed(family, word, answer.Unit, Edition);
    }

    /// <summary>The number the edition's general format gives the literal of a specifier: §2023:12.3.8.2 writes the class, interface,
    /// program, property and function specifiers in that order; §2002:12.2.7.1 and §2014:12.3.7.1 write the function's third.</summary>
    private string SpecifierLiteral(string kind) => kind switch
    {
        "CLASS" => "literal-1",
        "INTERFACE" => "literal-2",
        "FUNCTION" => Edition.Edition.CiteFrom2002("literal-3", "literal-5", y2014: "literal-3"),
        "PROGRAM" => Edition.Edition.CiteFrom2002("literal-4", "literal-3", y2014: "literal-4"),
        "PROPERTY" => Edition.Edition.CiteFrom2002("literal-5", "literal-4", y2014: "literal-5"),
        _ => throw new InvalidOperationException($"a REPOSITORY {kind} specifier writes no AS literal"),
    };

    /// <summary>⛔ THE ONE SCREEN OF A REPOSITORY SPECIFIER'S <c>[ AS literal-n ]</c> — class, interface, program, property and
    /// user-defined function, numbered by <see cref="SpecifierLiteral"/>.
    /// Returns the externalized name — the literal's
    /// value, or the declared name when there is no AS phrase (§2023:12.3.8.4 GR10 NOTE 1 / GR11 NOTE 2) — or null when
    /// the literal was rejected (and reported).
    /// <para>§2023:12.3.8.3 SR2: "Literal-1, literal-2, literal-3, literal-4, and literal-5 shall be alphanumeric literals
    /// or national literals and shall be neither figurative constants nor zero-length literals" — the SAME sentence
    /// the identification paragraphs restate, so the ONE <c>ExternalizedName.Screen</c>. SR1 is asked
    /// of the WHOLE specification by <see cref="RepeatedRepositorySpecification"/>.</para></summary>
    private string? BindSpecifierExternalizedName(Core.RepositoryEntryContext re, string kind, string name)
    {
        using var _ = Edition.At(re);   // the sink stamps every report below with THIS entry's position
        string externalized = name;
        if (re.externalizedNamePhrase() is { } asPhrase)
        {
            if (ExternalizedName.Screen(asPhrase, ReadConstant, Edition, DiagnosticCatalog.RepositoryProgramSpecifier,
                    $"REPOSITORY {kind} '{name}' AS {ExternalizedName.Written(asPhrase)}", SpecifierLiteral(kind), "ISO " + Edition.Edition.CiteFrom2002("§2002:12.2.7.2 SR2", "§2023:12.3.8.3 SR2", y2014: "§2014:12.3.7.2 SR2") + "",
                    LiteralEnv) is not { } literal) return null;
            externalized = literal;
        }
        var spec = new RepositorySpecification(kind, re.externalizedNamePhrase() is null ? null : externalized,
            ExpandsText(re.expandsPhrase()));
        return RepeatedRepositorySpecification(name, spec, externalized) ?? externalized;
    }

    /// <summary>⛔ THE ONE REPORTER OF THE §2023:12.3.8.3 SR1 DIFFERENCE: the table compares the whole specification
    /// with the name's first (<see cref="PrototypeNames.RepeatOfRepositorySpecification"/>), and this reports a difference. Returns the
    /// FIRST specification's externalized name when <paramref name="name"/> repeats; null when the name is new.</summary>
    private string? RepeatedRepositorySpecification(string name, RepositorySpecification specification, string externalized)
    {
        if (Symbols.Prototypes.RepeatOfRepositorySpecification(name, specification, externalized) is not { } repeat) return null;
        if (repeat.DifferentFirst is { } prior)
            Edition.Error(DiagnosticCatalog.RepositoryProgramSpecifier,
                $"REPOSITORY '{name}' is specified more than once with different specifications ('{prior}' then "
                + $"'{specification}'); {Edition.Edition.CiteRuleFrom2002("§2002:12.2.7.2 SR1", "§2023:12.3.8.3 SR1", y2014: "§2014:12.3.7.2 SR1")} "
                + "requires all the specifications for one name to be identical");
        return repeat.Externalized;
    }

    /// <summary>The kind an intrinsic-function-name-1 of <c>FUNCTION { intrinsic-function-name-1 } … INTRINSIC</c>
    /// is specified with.</summary>
    private const string IntrinsicKind = "FUNCTION … INTRINSIC";

    // ── The §2023:12.3.8.2 function-specifier, intrinsic format ───────────────────────────────────
    /// <summary>Bind ONE <c>FUNCTION { intrinsic-function-name-1 } … INTRINSIC</c> or <c>FUNCTION ALL INTRINSIC</c> entry of the
    /// REPOSITORY paragraph (§2002:12.2.7.1 Format 2; §2014:12.3.7.1; §2023:12.3.8.2). Each intrinsic-function-name-1 is one
    /// of the names §2023:12.3.8.3 SR1 compares, and each must BE an intrinsic-function-name: "a COBOL word that identifies a
    /// specific intrinsic function. The list of intrinsic function names is given in 8.11" (§2002:8.3.1.1.5; §2014:8.3.1.1.5;
    /// §2023:8.3.2.6) — the list of the edition in force, as the &gt;&gt;COBOL-WORDS directive left it, which is the one
    /// membership <see cref="UserWordDeclarations.TryIntrinsicOfThisCompilation"/>. A word outside it is refused here, at the
    /// specifier, by <see cref="ScreenIntrinsicFunctionName"/>. ALL names no word: GR14 makes it "as if each of the
    /// intrinsic-function-names defined in 8.11 … were specified", the same edition's list, so it is screened by construction.
    /// The members are recorded (<see cref="UserWordDeclarations.AddRepositoryIntrinsics"/>) whatever the screen said: the
    /// membership asks the same question of every word it is handed, so a refused name is never a member.</summary>
    private void BindIntrinsicSpecifier(Core.RepositoryEntryContext re)
    {
        foreach (var inf in re.functionName())
            using (Edition.At(re))
            {
                RepeatedRepositorySpecification(inf.GetText(), new RepositorySpecification(IntrinsicKind, null, null),
                    inf.GetText());
                ScreenIntrinsicFunctionName(inf);
            }
        Words.AddRepositoryIntrinsics(re);
    }

    /// <summary>Refuse an intrinsic-function-name-1 of the REPOSITORY paragraph that names no intrinsic function of this
    /// compilation, by its cause, in the words the function-identifier uses for the same cause
    /// (<see cref="IntrinsicAvailability"/>): COBOL5776 for a function a &gt;&gt;COBOL-WORDS directive withdrew, COBOL1502 /
    /// COBOL1503 for a function outside the edition's window (TRIM at COBOL-2002), and COBOL1501 for a word that names no
    /// intrinsic function of any edition.</summary>
    private void ScreenIntrinsicFunctionName(Core.FunctionNameContext inf)
    {
        var word = FunctionWord.OfToken(inf.Start, CobolWords);
        if (Words.TryIntrinsicOfThisCompilation(word, out _)) return;
        string written = inf.GetText();
        string upper = written.ToUpperInvariant();
        string specifier = $"REPOSITORY FUNCTION {written} INTRINSIC";
        if (word.RemovedByDirective && IntrinsicCatalog.TryGet(word.Written, out _) && CobolWords.RemovedBy(word.Written) is { } removedBy)
            Edition.Error(DiagnosticCatalog.IntrinsicRemovedByCobolWords,
                $"{specifier}: {upper} is not an intrinsic-function-name in this compilation group: "
                + IntrinsicAvailability.RemovalClause(removedBy, Edition));
        else if (word.Canonical is { } canonical && IntrinsicCatalog.TryGet(canonical, out var sig))
            IntrinsicAvailability.ReportOutsideWindow(sig, Edition, $"{specifier} names FUNCTION {sig.Name}, which");
        else
            Edition.Error(DiagnosticCatalog.IntrinsicFunctionUnknown,
                $"{specifier}: {upper} is not an intrinsic-function-name — "
                + Edition.Edition.CiteFrom2002("§2002:8.3.1.1.5", "§2023:8.3.2.6", y2014: "§2014:8.3.1.1.5")
                + " defines one as \"a COBOL word that identifies a specific intrinsic function\", and the list of "
                + Edition.Edition.CiteFrom2002("§2002:8.11", "§2023:8.11", y2014: "§2014:8.11") + " has no " + upper);
    }

    /// <summary>The canonical text of an EXPANDS phrase — <c>EXPANDS target USING actual …</c>, each word
    /// in its one spelling <see cref="CobolNames.UpperFold"/>, so two spellings of one phrase compare equal and two class-names
    /// the edition keeps apart do not.</summary>
    private static string? ExpandsText(Core.ExpandsPhraseContext? ep) => ep is null ? null
        : $"EXPANDS {CobolNames.UpperFold(ep.expandsTarget().GetText())} USING "
          + string.Join(" ", ep.expandsActual().Select(a => CobolNames.UpperFold(a.GetText())));

    /// <summary>The literal environment of a position OUTSIDE the SPECIAL-NAMES paragraph.</summary>
    internal LiteralEnvironment LiteralEnv => LiteralEnvironment.Program(this);

    /// <summary>⛔ THE CONSTANT A BARE REFERENCE NAMES WHERE THE FORMAT ADMITS A DATA-NAME TOO: an operand
    /// position that takes "identifier or literal", which a constant-name may stand in (§2023:13.10.3 SR2). A constant-name and a
    /// data-name may have one spelling in a source element — "the same name may be used as any of the following types of
    /// user-defined words: constant-name, data-name, property-name, record-key-name, record-name" (§2023:8.3.2.2 exception 3;
    /// §2002:8.3.1.1.1) — and the name is then not unique: §2023:8.4.2.2.1 SR1 lets it be written unqualified only when "No other
    /// name has the identical spelling", a constant-name takes no qualifier, and §2023:8.4.2.2.3 SR1 refuses the reference
    /// that does not uniquely identify its item. So the constant is ONE CANDIDATE AMONG THE DATA ITEMS OF ITS SPELLING, counted
    /// with them as <c>CounterResolver</c> counts a sum counter: COBOL1639 at the reference, once per node,
    /// and under <c>--permissive</c> a warning and the constant (the reading this lookup always took). A program that never
    /// references the name stays legal. The data items are the ones the active scope sees (<see cref="SymbolTable.IdentifyDataName(WrittenQualifiedName, bool)"/>,
    /// the set every ordinary lookup reads), so a position that cannot be reached by an identifier asks <see cref="ConstantEntryBinder.ConstantOf"/>
    /// instead, as do the silent probes.</summary>
    internal ConstantDef? ConstantOfIdentifierPosition(Core.DataReferenceContext dref)
    {
        if (Constants.ConstantOf(dref) is not { } constant) return null;
        // The constant-name is the reference's one word (ConstantOf answers only a bare reference).
        var written = new WrittenQualifiedName(dref.cobolWord().Start, []);
        string name = written.Name;
        // §2023:8.4.6.2.1 GR3: among items of one spelling declared at different tiers the NEAREST declaration is the referenced
        // item — a constant THIS source element declares is "the item in source element B is the referenced item" (GR3a), a
        // GLOBAL constant of the n-th container is "The item in source element A if the name is declared in source element A"
        // (GR3b.1, applied outward). So only a data item declared AT THE CONSTANT'S OWN TIER competes with it: one farther out is
        // hidden by the constant, and one nearer has already removed an inherited constant (InheritStep.DropShadowed). The tier is
        // 0 for a constant of this element (or of the method being bound), else the container's distance.
        int constantTier = Symbols.Constants.IsDeclaredConstant(name) ? 0 : Symbols.Constants.InheritedConstantDepthOf(name);
        int dataItems = Symbols.IdentifyDataName(written, report: false)
            .Where(d => State.Forest.DeclaringDepth(d) == constantTier).Count;
        if (dataItems > 0 && _sharedSpellingReported.Add(dref))
        {
            string msg = $"'{WrittenSource.Of(dref)}' does not uniquely identify its item — it is the name of a constant-name "
                + $"(ISO " + Edition.Edition.CiteFrom2002("§2002:13.9.2 SR2", "§2023:13.10.3 SR2", y2014: "§2014:13.10.2 SR2") + $") and of {(dataItems == 1 ? "a data item" : $"{dataItems} data items")} "
                + "(" + Edition.Edition.CiteFrom2002("§2002:8.3.1.1.1", "§2023:8.3.2.2", y2014: "§2014:8.3.1.1.1") + " exception 3 lets them share a spelling), and a constant-name cannot be qualified: \"For each non unique "
                + "user-defined name that is explicitly referenced, uniqueness shall be established through a sequence of qualifiers "
                + "that precludes any ambiguity of reference\" (ISO " + Edition.Edition.CiteFrom2002("§2002:8.4.1.1.2 SR1", "§2023:8.4.2.2.3 SR1", y2014: "§2014:8.4.1.1.2 SR1") + "; " + Edition.Edition.CiteFrom2002("§2002:8.4.1.1", "§2023:8.4.2.2.1", y2014: "§2014:8.4.1.1") + " rule 1)";
            if (Edition.Permissive)
                Edition.Warning(DiagnosticCatalog.UndefinedReference, msg + "; --permissive resolves to the constant");
            else
                Edition.Error(DiagnosticCatalog.UndefinedReference, msg);
        }
        return constant;
    }

    /// <summary>The references <see cref="ConstantOfIdentifierPosition"/> has already reported — one report per source node
    /// however many binders resolve the node.</summary>
    private readonly HashSet<Core.DataReferenceContext> _sharedSpellingReported = [];

    /// <summary>⛔ THE ONE CONSTANT-NAME READING OF A WORD AT A SPECIAL-NAMES LITERAL POSITION: literal-1
    /// … literal-9 of §2023:12.3.7.2. ISO §2023:13.10.3 SR2 — "Except in a compiler directive, constant-name-1 may be used anywhere
    /// that a format specifies a literal of the class and category of constant-name-1" — and §2023:13.10.4 GR1 — "the
    /// effect of specifying constant-name-1 in other than this entry is as if literal-1 … were written where
    /// constant-name-1 is written". The constant entry stands later, in the DATA DIVISION; it was declared before this
    /// paragraph binds (DeclareDataEntries), so <c>SymbolTable.Identify</c> binds it now, on demand. The caller holds the
    /// returned literal-1 to its own operand's rules (class, form, length), exactly as it holds a written literal.
    /// Null, reported through the caller's <paramref name="report"/>, when the word names no constant entry; null
    /// silently when it names one whose own entry was refused (that entry was reported).</summary>
    /// <param name="report">The caller's clause diagnostic, for the no-constant report.</param>
    /// <param name="what">The clause as the caller names it, for the diagnostic.</param>
    /// <param name="operand">The standard's name for the operand ("literal-7").</param>
    internal ConstantDef? SpecialNamesConstant(Core.CobolWordContext word, Action<string> report, string what, string operand)
    {
        string name = word.GetText();
        if (Symbols.Identify(word, NameClasses.Constant, report: true)?.Symbol is { } constant) return constant;
        if (!Symbols.Constants.IsFailedConstant(word))
            report($"{what}: {ConstantReading.NotAConstantMessage(Edition.Edition, operand, name)}");
        return null;
    }

    /// <summary>What the word <paramref name="written"/> stands for at a literal position INSIDE the data bind: the AS phrase of a REPOSITORY specifier or of an EXTERNAL clause, read by <see cref="ExternalizedName.Screen"/>,
    /// ASSIGN's operand and the PADDING CHARACTER clause's. The same lookup as <see cref="SpecialNamesConstant"/>
    /// (<c>SymbolTable.Identify</c> binds the entry on demand and sees a container's GLOBAL constant), answered as a
    /// <see cref="ConstantReading"/>, the shape the pre-bind reader (<c>PreBindConstants.Identify</c>) gives the
    /// AS phrases read before this bind. Only one word is a name: a reference of several tokens is no constant.</summary>
    internal ConstantReading ReadConstant(Antlr4.Runtime.ParserRuleContext written) =>
        Symbols.Identify(written, NameClasses.Constant, report: true)?.Symbol is { } k
            ? ConstantReading.Of(new ConcatFolder.Folded(k.Category, k.Text))
        : Symbols.Constants.IsFailedConstant(written) ? ConstantReading.Refused
        : ConstantReading.NotAConstant;
}
