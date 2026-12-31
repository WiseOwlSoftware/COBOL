// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound.Rules;
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Editions.Intrinsics;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding;

using Core = CobolParserCore;

/// <summary>
/// The declaration of a user-defined word (ISO §2023:8.3.2.2): the one funnel every declaration of
/// every type of user-defined word announces its word through (<see cref="DeclareUserWord(string, UserWordKind)"/>), with the rules about a word
/// as declared that are asked there once, one type per word in a source element, at least one letter, a second
/// declaration of an unqualifiable name, and a REPOSITORY intrinsic-function-name used as a user-defined word
/// (§2023:8.3.2.1 SR5, §2023:12.3.8.3 SR12/SR13), and the REPOSITORY intrinsic membership those rules and the
/// keyword-omitted function reference ask (<see cref="IsRepositoryIntrinsic"/>).
/// <para>It declares into the census and the configuration of the source element its <see cref="DataBinder"/> binds,
/// so it takes that binder as <see cref="LinkageBinder"/> does: the census (<c>WordCensus</c>, <c>OwnWords</c>), the
/// COPY words the driver hands the binder (<c>CopyWords</c>), the edition and the configuration stay the binder's.
/// Reached as <see cref="DataBinder.Words"/>.</para>
/// </summary>
internal sealed class UserWordDeclarations(DataBinder data)
{
    /// <summary>The one declaration funnel of a user-defined word (ISO §2023:8.3.2.2): every
    /// declaration of every §2023:8.3.2.2 type announces its word here, and the rules about a user-defined word as
    /// declared are asked here once. Today that is §2023:8.3.2.1 SR5 (intrinsic-function-names may be user-defined
    /// words "except for … intrinsic function names identified in a function-specifier in the REPOSITORY paragraph")
    /// which §2023:12.3.8.3 restates for the specifier's scope (SR12 for <c>FUNCTION name INTRINSIC</c>, SR13 for
    /// <c>FUNCTION ALL INTRINSIC</c>); the membership is <see cref="IsRepositoryIntrinsic"/>. Reported once per
    /// word (a TYPE expansion re-registers a clone). Returns true when the word is reserved.
    /// <para>The REPOSITORY sets are consulted at declaration time (§2023:12.3.8.3 SR12 / SR13), so a table named
    /// HIGHEST-ALGEBRAIC is refused rather than read by the keyword-omitted reference `HIGHEST-ALGEBRAIC(A1)`. The check
    /// reaches every type (data-, condition-, index-, file-, paragraph- and section-names, an alphabet-name,
    /// a class-name, a symbolic-character, a program-name and a function-prototype-name).
    /// <c>UserWordDeclarationDriftTests</c> keeps <see cref="UserWordKind"/> equal to the §2023:8.3.2.2 list of types.</para>
    /// </summary>
    internal bool DeclareUserWord(string word, UserWordKind kind)
    {
        CheckOneTypePerWord(word, kind);
        CheckLetter(word, kind);
        if (UserWordKinds.DeclaredUnqualifiable.Contains(kind)) CheckUnqualifiableDeclaration(word, kind);
        var function = FunctionWord.OfWrittenWord(word, data.CobolWords);
        if (VendorFunctions.Named(function.Name) is not null) return false;   // no name of §2023:8.11: the program may use it, and its declaration wins
        if (RepositoryIntrinsicSpecifier(function) is not { } specifier) return false;
        bool named = specifier != AllIntrinsics;   // SR12 (a named specifier) or SR13 (ALL)
        if (data.Symbols.Refusals.FirstRefusal(DeclarationRefusal.RepositoryIntrinsic, word))
            data.Edition.Error(DiagnosticArms.RepositoryIntrinsicNameAsUserWord.IntrinsicFunctionNameIdentifiedFunctionSpecifier,
                kind.Spelling(data.Edition.Edition), word, specifier, named ? "12" : "13");
        return true;
    }

    /// <summary>The same for a word that has a context of its own: the rules of the word stand at the word.</summary>
    internal bool DeclareUserWord(Antlr4.Runtime.ParserRuleContext word, UserWordKind kind)
    {
        using var atWord = data.Edition.At(word);
        return DeclareUserWord(word.GetText(), kind);
    }

    /// <summary>Record one <c>FUNCTION … INTRINSIC</c> specifier's members in the REPOSITORY membership
    /// <see cref="RepositoryIntrinsicSpecifier"/> reads: <c>ALL</c> (§2023:12.3.8.3 SR13) or each listed name (SR12) by
    /// its canonical name (an EQUATE / SUBSTITUTE synonym names its intrinsic), so every spelling of the function is
    /// a member. The one writer of that membership: a program's REPOSITORY loop and a
    /// parameterized definition's (<see cref="DeclareParameterNames"/>) both come here.</summary>
    internal void AddRepositoryIntrinsics(Core.RepositoryEntryContext re)
    {
        if (re.ALL() is not null) data.State.Configuration.RepositoryAllIntrinsic = true;
        else foreach (var inf in re.functionName())
            data.State.Configuration.RepositoryIntrinsics = data.State.Configuration.RepositoryIntrinsics.Add(new StandardWord(FunctionWord.OfToken(inf.Start, data.CobolWords).Name));
    }

    /// <summary>Declare a parameterized class or interface definition's parameter-names (§2023:11.3.2 / §2023:11.6.2
    /// <c>USING parameter-name-1</c>) through the one funnel, <see cref="DeclareUserWord(string, UserWordKind)"/>, within the scope of that
    /// definition's own REPOSITORY paragraph. <c>OoExpansion</c> replaces every formal by its actual
    /// before the class table exists, so an expansion's binder sees only the actual, and the binder that binds the
    /// definition as itself (<c>OoDriver.BindParameterized</c>) declares its REPOSITORY entries but not
    /// the USING clause's words. This method therefore asks each formal's own spelling §2023:12.3.8.3 SR12 ("Intrinsic-function-
    /// name-1 shall not be specified as a user-defined word within the scope of this REPOSITORY paragraph") and SR13
    /// (ALL), which refuses <c>CLASS-ID. C USING SQRT.</c> under <c>FUNCTION ALL INTRINSIC</c>. Only the INTRINSIC
    /// specifiers are recorded here: the class- and interface-specifiers that declare the formals are those formals
    /// (§2023:11.3.3 SR8), so declaring them again as object-class-names would make one word two types of user-defined
    /// word (§2023:8.3.2.2).</summary>
    internal void DeclareParameterNames(IEnumerable<Core.RepositoryEntryContext> repository,
        IEnumerable<Core.OoParameterNameContext> formals)
    {
        foreach (var re in repository)
            if (re.FUNCTION() is not null && re.INTRINSIC() is not null) AddRepositoryIntrinsics(re);
        foreach (var f in formals)
            DeclareUserWord(f, UserWordKind.ParameterName);
    }

    /// <summary>§1985:IV.4.2.2.1.1: a COPY statement's text-name and library-name are user-defined words, each of a disjoint set of
    /// its own, and "All user-defined words, except segment-numbers and level-numbers, can belong to one and only one of these
    /// disjoint sets". The preprocessor resolves them, so they reach no declaration of the tree; they are
    /// announced here, through the one funnel (<see cref="DeclareUserWord(string, UserWordKind)"/>), before any other declaration of the unit, so a
    /// data-name, an index-name, a paragraph-name or any other word spelled like one is the second declaration and is refused at
    /// its own place (COBOL2692), and a text-name that is also a library-name at the second of the two words.</summary>
    internal void DeclareCopyWords()
    {
        foreach (var (word, kind, at) in data.CopyWords)
            using (data.Edition.At(at)) DeclareUserWord(word, kind);
    }

    /// <summary>§2023:8.3.2.2: "<i>Within a source element, a given user-defined word may be used as only one type of
    /// user-defined word</i>", except as <see cref="UserWordKinds.MayBeOneWord"/> says. Asked at the one declaration funnel
    /// (<see cref="DeclareUserWord(string, UserWordKind)"/>), the second declaration being the one reported: the first type stands.
    /// No per-construct registry sees another's, so this census is what refuses
    /// <c>ALPHABET ZQ IS NATIVE</c> beside <c>01 ZQ PIC X</c>. The same TYPE declared twice is no
    /// conflict here (a TYPE expansion re-registers a clone of its template's words); whether two declarations of
    /// one type may coexist is §2023:8.4.2's uniqueness, decided where the type's own registry is. Every element's census
    /// also records the class-names its references resolve (<see cref="SourceElementScopes.RecordReferenceUse"/>),
    /// so a declaration after such a use is reported here too.</summary>
    private void CheckOneTypePerWord(string word, UserWordKind kind)
    {
        if (data.WordCensus.Record(word, kind, data.Edition.Edition) is not { } first) return;
        UserWordCensus.Report(data.Edition, word, first, kind);
    }

    /// <summary>The one refusal of a second unqualifiable declaration (ISO §2023:8.4.2.1): "In order to use a
    /// resource, a statement shall contain a reference that uniquely identifies that resource", and an alphabet-name, a
    /// class-name, a locale-name, an ordering-name, a dynamic-length-structure-name, a mnemonic-name, a switch's
    /// condition-name, a cd-name or a report-name has no qualifier to tell two declarations apart. The first declaration stands (every registry
    /// keeps it); the second is reported here, once per declaration, under one descriptor. Asked by
    /// <see cref="DeclareUserWord(string, UserWordKind)"/> for every kind in <see cref="UserWordKinds.DeclaredUnqualifiable"/> and, for a
    /// switch's condition-names (whose type is shared with the qualifiable level-88 entries), by
    /// <c>BindImplementorNameEntry</c>. A contained program or a method may re-declare a word its
    /// container declares (§2023:8.4.6.1): each is a source element with a census of its own.</summary>
    internal void CheckUnqualifiableDeclaration(string word, UserWordKind kind)
    {
        if (data.WordCensus.DeclareUnqualified(word, kind) < 2) return;
        data.Edition.Error(DiagnosticArms.SpecialNameDeclaredTwice.DeclaredSecondTimeSourceElementNo, kind.Spelling(data.Edition.Edition),
            word);
    }

    /// <summary>The one recorder of a reference to a name a configuration section declares: every
    /// <see cref="SymbolTable.Identify{T}(Antlr4.Runtime.ParserRuleContext, NameClassOf{T}, bool, NameReach, ReportSite)"/> of a configuration-section name with <c>report: true</c> (the mnemonic-names
    /// <c>Procedure.MnemonicRegistry</c> resolves included: they are the symbol table's too), lands here. §2023:8.3.2.2 counts a USE ("<i>a given user-defined word may be
    /// used as only one type of user-defined word</i>"), and a contained program or a method resolves names its
    /// container declares (§2023:8.4.6.1), so the use is recorded in the census of the element <paramref name="site"/> lies
    /// in (<see cref="SourceElementScopes.RecordReferenceUse"/>, the census that object-class-name references
    /// record into); a paragraph or data item spelled like it in that element is then refused COBOL2692 at
    /// whichever of the two comes second. A binder no driver made (a TYPE expansion's, a unit test's) has no element
    /// table, and records into its own census.</summary>
    internal void RecordConfigurationNameUse(Antlr4.Runtime.RuleContext? site, string word, UserWordKind kind)
    {
        if (data.Elements?.RecordReferenceUse(site, word, kind) == true) return;
        using (data.Edition.At(site as Antlr4.Runtime.ParserRuleContext)) CheckOneTypePerWord(word, kind);
    }

    /// <summary>§2023:8.3.2.2: "<i>With the exception of section-names, paragraph-names, and level-numbers, each
    /// user-defined word shall contain at least one basic letter or extended letter</i>". The lexer
    /// cannot ask it (a paragraph-name <c>1-2</c> is legal and a letterless word is the same IDENTIFIER token) so it
    /// is asked here, at the one declaration funnel, for every type not in <see cref="UserWordKinds.MayBeLetterless"/>:
    /// without this check <c>01 1-2 PIC X</c> would compile. The rule and its words are <see cref="CobolWordRule.LetterViolation"/>'s, which the
    /// compiler directives ask of a compilation-variable-name.</summary>
    private void CheckLetter(string word, UserWordKind kind)
    {
        if (UserWordKinds.MayBeLetterless.Contains(kind)
            || CobolWordRule.LetterViolation(word, kind.Spelling(data.Edition.Edition)) is not { } violation
            || !data.Symbols.Refusals.FirstRefusal(DeclarationRefusal.Letterless, word)) return;
        data.Edition.Error(violation);
    }

    /// <summary>Declare the unit's own name, the program-name of a PROGRAM-ID paragraph or the user-function-name of
    /// a FUNCTION-ID paragraph (§2023:8.3.2.2), once the REPOSITORY in scope is known: the unit's own paragraph and, for a
    /// contained program, its container's (inherited by <c>ConfigurationStep</c>; §2023:12.3.4 GR1, "the entries
    /// explicitly or implicitly specified in the configuration section of a source unit that contains other source
    /// units apply to each directly or indirectly contained source unit"). A class or interface is declared by the OO
    /// driver (<c>OoDriver.BindClassData</c> / <c>BindInterface</c>), a method's METHOD-ID by <see cref="OoDataBinder.BindMethodData"/>
    /// into the method's own census; their units reach this binder as synthetic contexts with no identification
    /// division.</summary>
    internal void DeclareUnitName(Core.ProgramUnitContext program)
    {
        if (UnitOwnName(program) is not var (at, word, kind)) return;
        using (data.Edition.At(at)) DeclareUserWord(word, kind);
    }

    /// <summary>The user-defined word a unit's own identification paragraph declares, and its type: null for a
    /// unit with no PROGRAM-ID / FUNCTION-ID paragraph (a class, interface or method reaches this binder as a synthetic
    /// context; <see cref="DeclareUnitName"/> names who declares those). The IS PROTOTYPE format declares a prototype-name instead (§2023:11.10.2
    /// Format 2, §2023:11.5.2 Format 2). Its one reader is <see cref="DeclareUnitName"/>.</summary>
    private static (Antlr4.Runtime.ParserRuleContext At, string Word, UserWordKind Kind)? UnitOwnName(Core.ProgramUnitContext program)
    {
        var id = program.identificationDivision()?.identificationBody();
        if (id?.programIdParagraph() is { } pid && pid.programName() is { } pgm)
            return (pgm, pgm.GetText(), pid.prototypePhrase() is null
                ? UserWordKind.ProgramName : UserWordKind.ProgramPrototypeName);
        if (id?.functionIdParagraph() is { } fid && fid.programName() is { } fn)
            return (fn, fn.GetText(), fid.prototypePhrase() is null
                ? UserWordKind.UserFunctionName : UserWordKind.FunctionPrototypeName);
        return null;
    }

    /// <summary>The one answer to "does the REPOSITORY paragraph in scope identify this word as an
    /// intrinsic-function-name?": asked by the declaration screen (<see cref="DeclareUserWord(string, UserWordKind)"/>),
    /// the keyword-omitted function reference (<c>IntrinsicBinder.KeywordOmittedFunction</c>) and the subscript
    /// renderer's function detection (<c>PositionBinder.IsFunctionBearing</c>); none of them asks
    /// <c>IntrinsicCatalog.TryGet(written word)</c> alone, which ignores both halves below.
    /// <list type="bullet">
    /// <item>&gt;&gt;COBOL-WORDS, through the one resolution (<c>CobolWordsMap.Resolve</c>): §2023:12.3.8.4
    /// GR14, ALL is "as if each of the intrinsic-function-names defined in 8.11 … except for those that may have
    /// been undefined by the COBOL-WORDS directive, were specified"; a SUBSTITUTE literal-4 is replaced in the list by
    /// its literal-5 and an EQUATE literal-2 is added to it. So an UNDEFINE'd or SUBSTITUTE'd-away name is not
    /// a member, and a synonym is one exactly when its canonical intrinsic is.</item>
    /// <item>The edition: the §2023:8.11 list is the targeted edition's, a name outside the edition window in which its function exists is no
    /// intrinsic-function-name there (Annex E.2 item 13: BASECONVERT, CONCAT, … are prohibited under ALL only from
    /// 2023).</item>
    /// </list></summary>
    /// <remarks>A nonstandard function (<see cref="VendorFunctions"/>) follows the REPOSITORY paragraph as the others do, unless the program gives the word a
    /// meaning of its own where <paramref name="at"/> stands: no edition reserves it.</remarks>
    internal bool IsRepositoryIntrinsic(FunctionWord word, Antlr4.Runtime.RuleContext? at = null) =>
        RepositoryIntrinsicSpecifier(word) is not null
        && (VendorFunctions.Named(word.Name) is null || !data.Symbols.Declared.GivesMeaning(word.Name, data.ActiveScope, at));

    private const string AllIntrinsics = "ALL";

    /// <summary>The membership behind <see cref="IsRepositoryIntrinsic"/>, naming the specifier that makes
    /// <paramref name="word"/> a member: its canonical intrinsic-function-name when a <c>FUNCTION name INTRINSIC</c>
    /// specifier identifies it (§2023:12.3.8.3 SR12), <see cref="AllIntrinsics"/> when only <c>FUNCTION ALL INTRINSIC</c>
    /// does (SR13), null when neither. <c>ConfigurationSlice.RepositoryIntrinsics</c> holds each named specifier's canonical
    /// name, so every spelling of one function answers alike.</summary>
    private string? RepositoryIntrinsicSpecifier(FunctionWord word)
    {
        if (!data.State.Configuration.RepositoryAllIntrinsic && data.State.Configuration.RepositoryIntrinsics.Count == 0) return null;   // no intrinsic specifier in scope
        if (!TryIntrinsicOfThisCompilation(word, out var sig)) return null;
        if (data.State.Configuration.RepositoryIntrinsics.Contains(new StandardWord(sig.Name))) return sig.Name;
        return data.State.Configuration.RepositoryAllIntrinsic ? AllIntrinsics : null;
    }

    /// <summary>Is <paramref name="word"/> an intrinsic-function-name of this compilation, through &gt;&gt;COBOL-WORDS
    /// (an EQUATE / SUBSTITUTE synonym names its canonical intrinsic; an UNDEFINE'd or SUBSTITUTE'd-away name names
    /// none: §2023:7.3.10.4 GR2-GR4) and inside its function's edition window (the §2023:8.11 list is the targeted
    /// edition's)? The one answer the REPOSITORY membership and <c>IntrinsicBinder.KeywordOmittedFunction</c> both
    /// ask.</summary>
    internal bool TryIntrinsicOfThisCompilation(FunctionWord word, out IntrinsicSig sig)
    {
        sig = default;
        return word.Canonical is { } canonical
            && IntrinsicCatalog.TryGet(canonical, out sig) && sig.IsDefinedAt(data.Edition.DialectLevel);
    }
}
