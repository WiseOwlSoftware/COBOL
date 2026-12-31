// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;

using WiseOwl.Cobol.Compiler.Binding.Model;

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

    /// <summary>The literal environment of a position outside the SPECIAL-NAMES paragraph.</summary>
    internal LiteralEnvironment LiteralEnv => LiteralEnvironment.Program(this);

    /// <summary>The constant a bare reference names where the format admits a data-name too: an operand
    /// position that takes "identifier or literal", which a constant-name may stand in (§2023:13.10.3 SR2). A constant-name and a
    /// data-name may have one spelling in a source element, "the same name may be used as any of the following types of
    /// user-defined words: constant-name, data-name, property-name, record-key-name, record-name" (§2023:8.3.2.2 exception 3;
    /// §2002:8.3.1.1.1), and the name is then not unique: §2023:8.4.2.2.1 SR1 lets it be written unqualified only when "No other
    /// name has the identical spelling", a constant-name takes no qualifier, and §2023:8.4.2.2.3 SR1 refuses the reference
    /// that does not uniquely identify its item. So the constant is one candidate among the data items of its spelling, counted
    /// with them as <c>CounterResolver</c> counts a sum counter: COBOL1639 at the reference, once per node,
    /// and under <c>--permissive</c> a warning and the constant. A program that never
    /// references the name stays legal. The data items are the ones the active scope sees (<see cref="SymbolTable.IdentifyDataName(WrittenQualifiedName, bool)"/>,
    /// the set every ordinary lookup reads), so a position that cannot be reached by an identifier asks <see cref="ConstantEntryBinder.ConstantOf"/>
    /// instead, as do the silent probes.</summary>
    internal ConstantDef? ConstantOfIdentifierPosition(WrittenReference reference)
    {
        if (Constants.ConstantOf(reference) is not { } constant) return null;
        // The constant-name is the reference's one word (ConstantOf answers only a bare reference).
        var written = reference.Name;
        string name = written.Name;
        // §2023:8.4.6.2.1 GR3: among items of one spelling declared at different tiers the nearest declaration is the referenced
        // item, a constant this source element declares is "the item in source element B is the referenced item" (GR3a), a
        // GLOBAL constant of the n-th container is "The item in source element A if the name is declared in source element A"
        // (GR3b.1, applied outward). So only a data item declared at the constant's own tier competes with it: one farther out is
        // hidden by the constant, and one nearer hides an inherited constant (SymbolTable.NearerNameHides). The tier is
        // 0 for a constant of this element (or of the method being bound), else the container's distance.
        int constantTier = Symbols.Constants.IsDeclaredConstant(name) ? 0 : Symbols.Constants.InheritedConstantDepthOf(name);
        int dataItems = Symbols.IdentifyDataName(written, report: false)
            .Where(d => State.Forest.DeclaringDepth(d) == constantTier).Count;
        if (dataItems > 0 && (Edition.KeepsReports ? _sharedSpellingReported.Add(reference.Node) : !_sharedSpellingReported.Contains(reference.Node)))
        {
            var message = DiagnosticArms.UndefinedReference.EachNonUniqueUserDefinedName.With(reference.Text,
                dataItems == 1 ? "a data item" : $"{dataItems} data items");
            if (Edition.Permissive)
                Edition.Tolerated(DiagnosticArms.UndefinedReference.PermissiveResolvesConstant, message.In(Edition.Edition));
            else
                Edition.Error(message);
        }
        return constant;
    }

    /// <summary>The references <see cref="ConstantOfIdentifierPosition"/> has already reported: one report per source node
    /// however many binders resolve the node.</summary>
    private readonly HashSet<Antlr4.Runtime.ParserRuleContext> _sharedSpellingReported = [];

    /// <summary>The one constant-name reading of a word at a SPECIAL-NAMES literal position: literal-1
    /// … literal-9 of §2023:12.3.7.2. ISO §2023:13.10.3 SR2, "Except in a compiler directive, constant-name-1 may be used anywhere
    /// that a format specifies a literal of the class and category of constant-name-1", and §2023:13.10.4 GR1, "the
    /// effect of specifying constant-name-1 in other than this entry is as if literal-1 … were written where
    /// constant-name-1 is written". The constant entry stands later, in the DATA DIVISION; it was declared before this
    /// paragraph binds (DeclareDataEntries), so <c>SymbolTable.Identify</c> binds it now, on demand. The caller holds the
    /// returned literal-1 to its own operand's rules (class, form, length), exactly as it holds a written literal.
    /// Null, reported under <paramref name="code"/>, when the word names no constant entry; null
    /// silently when it names one whose own entry was refused (that entry was reported).</summary>
    /// <param name="word">The word at the literal position.</param>
    /// <param name="code">The clause's own diagnostic, for a word that names no constant entry.</param>
    /// <param name="what">The clause as the caller names it, for the diagnostic.</param>
    /// <param name="operand">The standard's name for the operand ("literal-7").</param>
    internal ConstantDef? SpecialNamesConstant(Core.CobolWordContext word, DiagnosticDescriptor code, string what, string operand)
    {
        string name = word.GetText();
        if (Symbols.Identify(word, NameClasses.Constant, report: true)?.Symbol is { } constant) return constant;
        if (!Symbols.Constants.IsFailedConstant(word))
            Edition.Error(DiagnosticArms.SpecialNamesLiteralClass.LiteralNamesNoConstantEntryWord.For(code), what, operand, name);
        return null;
    }

    /// <summary>What the word <paramref name="written"/> stands for at a literal position inside the data bind: the AS phrase of a REPOSITORY specifier or of an EXTERNAL clause, read by <see cref="ExternalizedName.Screen"/>,
    /// ASSIGN's operand and the PADDING CHARACTER clause's. The same lookup as <see cref="SpecialNamesConstant"/>
    /// (<c>SymbolTable.Identify</c> binds the entry on demand and sees a container's GLOBAL constant), answered as a
    /// <see cref="ConstantReading"/>, the shape the pre-bind reader (<c>PreBindConstants.Identify</c>) gives the
    /// AS phrases read before this bind. Only one word is a name: a reference of several tokens is no constant.</summary>
    internal ConstantReading ReadConstant(Antlr4.Runtime.ParserRuleContext written) =>
        Symbols.Identify(written, NameClasses.Constant, report: true)?.Symbol is { } k
            ? ConstantReading.Of(k.Literal) with { IsFigurative = k.Figurative is not null }
        : Symbols.Constants.IsFailedConstant(written) ? ConstantReading.Refused
        : ConstantReading.NotAConstant;
}
