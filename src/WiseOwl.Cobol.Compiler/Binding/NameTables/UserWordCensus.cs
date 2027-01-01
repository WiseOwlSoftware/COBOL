// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;

namespace WiseOwl.Cobol.Compiler.Binding.NameTables;

/// <summary>The census of one source element behind ISO §2023:8.3.2.2's "<i>Within a source element, a given user-defined
/// word may be used as only one type of user-defined word</i>": the type each word was first recorded as, and the
/// words already reported as two types. A program's binder is one source element and owns one census; a class
/// binder also hosts its methods, each a source element of its own (§2023:10.5, "A source element is a source unit
/// excluding any contained source units"), so each method has its own census, which the class table keeps for its symbol
/// (<see cref="SourceElementScopes.CensusOf(Model.OoMethodSymbol)"/>: one shared census would refuse a METHOD-ID spelled like its
/// CLASS-ID, and a condition-name in one method spelled like a data-name in another, both COBOL2692 on legal
/// source). Each element's census is the one <see cref="SourceElementScopes.CensusOf(Antlr4.Runtime.RuleContext?)"/> keeps for it. Recorded
/// by <see cref="UserWordDeclarations.DeclareUserWord(string, UserWordKind)"/> for every declaration, and by
/// <see cref="SourceElementScopes.RecordReferenceUse"/> for every reference to an object-class-name,
/// interface-name or parameter-name, including one another element declares (a method's class, a contained
/// program's container), and for every reference to a name a configuration section declares
/// (<see cref="UserWordDeclarations.RecordConfigurationNameUse"/>: a contained program's class condition over its
/// container's class-name). A table of the names of one element, so it is a type of the name tables' namespace (a table keyed by a COBOL name lives in Binding.NameTables),
/// keyed by <see cref="CobolName"/>; it holds no
/// symbol, only the type each word was used as, so its members take the word as text.</summary>
internal sealed class UserWordCensus
{
    private readonly Dictionary<CobolName, UserWordKind> _firstType = [];
    private readonly HashSet<CobolName> _conflictReported = [];
    private readonly HashSet<CobolName> _reusedProgramNames = [];

    /// <summary>Record one declaration or one use of <paramref name="word"/> as <paramref name="kind"/>. §2023:8.3.2.2 says
    /// "used": a word an element references as a type another element declares (the class-name a method INVOKEs, a
    /// class a contained program's container's REPOSITORY names) is used in the referring element as that type, so a
    /// METHOD-ID or a paragraph-name spelled like that class-name is two types in the referring source element,
    /// while the same word in an element that never references the class-name is legal (§2023:8.4.6.1). Returns the
    /// type the word was first recorded as when this record is a §2023:8.3.2.2 conflict not
    /// yet reported; null for a first record, a pair <see cref="UserWordKinds.MayBeOneWord"/> admits at <paramref name="edition"/> (the same type
    /// twice included: a TYPE expansion re-registers a clone of its template's words, and a class-name is referenced
    /// as often as it is written), or a word already reported, so a third record does not repeat the refusal.</summary>
    public UserWordKind? Record(string word, UserWordKind kind, EditionInfo edition)
    {
        var key = NameKeys.Key(word);
        if (UserWordKinds.MayShareOneName.Contains(kind)) _sharedName.Add((key, kind));
        if (_firstType.TryAdd(key, kind)) return null;
        var first = _firstType[key];
        if (IsProgramNameReused(first, kind) && edition.Relaxes(RelaxedRules.ProgramNameReused))
        {
            if (first == UserWordKind.ProgramName) _firstType[key] = kind;   // a third type is compared with the word's use beside the program-name
            return _reusedProgramNames.Add(key) ? first : null;
        }
        return UserWordKinds.MayBeOneWord(first, kind, edition) || !_conflictReported.Add(key) ? null : first;
    }

    /// <summary>The one wording of a §2023:8.3.2.2 conflict (COBOL2692), for the declaration funnel and the method
    /// reference record alike: <paramref name="first"/> is the type the word was first recorded as.</summary>
    private static DiagnosticMessage Conflict(string word, UserWordKind first, UserWordKind second, EditionInfo edition) =>
        (UserWordKinds.IsCopyName(first) || UserWordKinds.IsCopyName(second)
        ? DiagnosticArms.UserWordTypeConflict.AllUserDefinedWordsExceptSegment
        : DiagnosticArms.UserWordTypeConflict.NamesTwoTypesUserDefinedWord).With(word,
        first.Spelling(edition), second.Spelling(edition));

    /// <summary>Report the conflict: an error, or where one of the two types is the program-name and the relaxed rule accepts that, a
    /// warning. The program-name is no operand of a statement, so the two never meet where a reference is resolved.</summary>
    public static void Report(EditionContext edition, string word, UserWordKind first, UserWordKind second)
    {
        var refusal = Conflict(word, first, second, edition.Edition);
        if (IsProgramNameReused(first, second))
            edition.Relaxed(RelaxedRules.ProgramNameReused, refusal);
        else
            edition.Error(refusal);
    }

    /// <summary>Whether the two types are the program-name and a name of an item, a file or a procedure: the pair of <see cref="RelaxedRules.ProgramNameReused"/>.</summary>
    private static bool IsProgramNameReused(UserWordKind first, UserWordKind second)
    {
        return first == UserWordKind.ProgramName && NamesAnItemOrAProcedure(second) || second == UserWordKind.ProgramName && NamesAnItemOrAProcedure(first);

        static bool NamesAnItemOrAProcedure(UserWordKind kind) => kind is UserWordKind.DataName or UserWordKind.RecordName or UserWordKind.ConditionName
            or UserWordKind.IndexName or UserWordKind.FileName or UserWordKind.ParagraphName or UserWordKind.SectionName;
    }

    private readonly HashSet<(CobolName Word, UserWordKind Kind)> _sharedName = [];

    /// <summary>The type that defines <paramref name="word"/> in this source element as a constant-name, property-name or record-key-name, or
    /// null: the three types of <see cref="UserWordKinds.MayShareOneName"/> whose declarations no data-name table holds. One of them beside a
    /// data-name is no conflict of types (<see cref="Record"/>), so a rule that a data-name "shall not be defined elsewhere in the source
    /// element" asks it here (<see cref="SymbolTable.DefinedElsewhere"/>).</summary>
    public UserWordKind? DefinedBesideDataNames(string word)
    {
        var key = NameKeys.Key(word);
        foreach (var kind in (ReadOnlySpan<UserWordKind>)[UserWordKind.ConstantName, UserWordKind.RecordKeyName, UserWordKind.PropertyName])
            if (_sharedName.Contains((key, kind))) return kind;
        return null;
    }

    private readonly Dictionary<(CobolName Word, UserWordKind Kind), int> _unqualifiedDeclarations = [];

    /// <summary>Record one declaration of a word that can be referenced only unqualified
    /// (<see cref="UserWordKinds.DeclaredUnqualifiable"/>, a switch's condition-name) and return how
    /// many this source element has now declared: 1 for the first, more for a repeat that
    /// <c>UserWordDeclarations.DeclareUserWord</c> refuses (ISO §2023:8.4.2.1).</summary>
    public int DeclareUnqualified(string word, UserWordKind kind) =>
        _unqualifiedDeclarations[(NameKeys.Key(word), kind)] = _unqualifiedDeclarations.GetValueOrDefault((NameKeys.Key(word), kind)) + 1;

    /// <summary>How many unqualifiable declarations of <paramref name="word"/> as <paramref name="kind"/> this source
    /// element has made.</summary>
    public int UnqualifiedDeclarations(string word, UserWordKind kind) =>
        _unqualifiedDeclarations.GetValueOrDefault((NameKeys.Key(word), kind));

    /// <summary>The type <paramref name="word"/> was first recorded as in this source element, or null when nothing in it declares or uses the word.</summary>
    public UserWordKind? TypeOf(string word) => _firstType.TryGetValue(NameKeys.Key(word), out var kind) ? kind : null;

    /// <summary>True when <paramref name="word"/> was first recorded in this source element as
    /// <paramref name="kind"/>.</summary>
    public bool IsDeclaredAs(string word, UserWordKind kind) =>
        _firstType.TryGetValue(NameKeys.Key(word), out var declared) && declared == kind;
}
