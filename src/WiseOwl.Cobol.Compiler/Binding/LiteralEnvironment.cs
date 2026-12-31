// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.NameTables;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>
/// The compile-time context a §2023:8.8.3 concatenation expression folds in: the two things an
/// operand's value depends on besides its own spelling.
/// <list type="bullet">
/// <item><b>The HIGH-VALUE / LOW-VALUE characters.</b> §2023:8.3.3.6.4 GR6/GR7 make them the extremes of the collating
/// sequence in effect, and that sequence is a property of where the figurative is written: inside the SPECIAL-NAMES
/// paragraph it is the NATIVE sequence selected by the clause's NATIONAL phrase (§2023:12.3.7.4 GR10), everywhere else
/// the program collating sequence of the operand's class (§2023:12.3.7.4 GR8/GR9; the native pins when none is declared,
/// the <c>FigurativeConstants.FillChar</c> posture).</item>
/// <item><b>The words that stand for a literal.</b> §2023:13.10.3 SR2 lets a constant-name stand wherever a format
/// specifies a literal of its class and category, and §2023:12.3.7.4 GR11a makes a symbolic-character a figurative
/// constant, the §2023:8.8.3.1 format writes literal-1 / literal-2, so both are operands. They resolve through the
/// program's own tables: a symbolic-character as the table stands at the fold, a constant-name through
/// <c>SymbolTable.Identify</c>'s constant arm, which binds a constant entry written later on demand (no clause
/// orders a constant entry before its references; §2023:13.10.3 SR4/SR5 forbid only circular dependence).</item>
/// </list>
/// The constructor is private: an environment is obtained from one of the three named contexts below, so a
/// fold site cannot forget the national table or the word tables (without the national table, a national
/// HIGH-VALUE operand would fold as U+00FF).
/// </summary>
internal sealed class LiteralEnvironment
{
    private readonly DataBinder? _data;
    private readonly AlphabetDef? _collate;
    private readonly AlphabetDef? _natCollate;
    /// <summary>True inside the SPECIAL-NAMES paragraph, where §2023:12.3.7.4 GR10 makes HIGH-VALUE / LOW-VALUE the native
    /// extremes: "in the native national collating sequence, when the NATIONAL phrase is specified, or in the native
    /// alphanumeric collating sequence otherwise". Both native sequences are the 65,536 UTF-16 code units in code-unit
    /// order, so the phrase selects the same pair (<see cref="WiseOwl.Cobol.Runtime.Values.Text.NativeCollatingSequence"/>)
    /// and is not carried.</summary>
    private readonly bool _inSpecialNames;

    private LiteralEnvironment(DataBinder? data, AlphabetDef? collate, AlphabetDef? natCollate,
        bool inSpecialNames, bool refusesSymbolicCharacters)
    {
        _data = data;
        _collate = collate;
        _natCollate = natCollate;
        _inSpecialNames = inSpecialNames;
        RefusesSymbolicCharacters = refusesSymbolicCharacters;
    }

    /// <summary>A literal position that precedes every table a program declares, the OPTIONS paragraph and the
    /// identification-division AS phrases: no collating sequence is declared yet (the native pins apply) and no
    /// constant-name or symbolic-character is defined yet.</summary>
    public static LiteralEnvironment Unscoped { get; } = new(null, null, null, false, false);

    /// <summary>A literal position outside the SPECIAL-NAMES paragraph (the DATA and PROCEDURE divisions and the
    /// environment-division clauses bound after SPECIAL-NAMES): the program collating sequences and the program's
    /// constant-name and symbolic-character tables.</summary>
    public static LiteralEnvironment Program(DataBinder data) =>
        new(data, data.State.Configuration.CollatingSequence, data.State.Configuration.NationalCollating, false, false);

    /// <summary>A literal written inside the SPECIAL-NAMES paragraph (§2023:12.3.7.4 GR10's native extremes, see
    /// <see cref="_inSpecialNames"/>); <paramref name="refusesSymbolicCharacters"/>
    /// is true for the literals §2023:12.3.7.3 SR11 governs ("Literal-1, literal-2, literal-3, literal-4, literal-5,
    /// literal-6, and literal-9 shall specify neither a symbolic-character figurative constant nor a zero-length
    /// literal").</summary>
    public static LiteralEnvironment SpecialNames(DataBinder data, bool refusesSymbolicCharacters) =>
        new(data, null, null, true, refusesSymbolicCharacters);

    /// <summary>True where §2023:12.3.7.3 SR11 forbids a symbolic-character operand.</summary>
    public bool RefusesSymbolicCharacters { get; }

    /// <summary>The HIGH-VALUE character a figurative of class <paramref name="cat"/> stands for here
    /// (§2023:8.3.3.6.4 GR6): inside SPECIAL-NAMES the native extreme (§2023:12.3.7.4 GR10), elsewhere the one
    /// fill-character rule, <c>FigurativeConstants.FillChar</c>, over this position's program collating sequences
    /// (the class dispatch is never written a second time here).</summary>
    public char HighValue(PicCategory cat) => _inSpecialNames
        ? WiseOwl.Cobol.Runtime.Values.Text.NativeCollatingSequence.HighValue
        : FigurativeConstants.FillChar('H', _collate, cat, _natCollate);

    /// <summary>The LOW-VALUE character a figurative of class <paramref name="cat"/> stands for here
    /// (§2023:8.3.3.6.4 GR7), by the same two arms as <see cref="HighValue"/>.</summary>
    public char LowValue(PicCategory cat) => _inSpecialNames
        ? WiseOwl.Cobol.Runtime.Values.Text.NativeCollatingSequence.LowValue
        : FigurativeConstants.FillChar('L', _collate, cat, _natCollate);

    /// <summary>The character the HIGH-VALUE, LOW-VALUE or QUOTE figurative <paramref name="kind"/> stands for against an operand of
    /// class <paramref name="cat"/> here: <see cref="HighValue"/> and <see cref="LowValue"/> for the two extremes, the one fill-character
    /// rule for QUOTE (the procedure binder's digit-fill fact reads it here, not through the code generator's type).</summary>
    public char FigurativeCharacter(char kind, PicCategory cat) => kind switch
    {
        'H' => HighValue(cat),
        'L' => LowValue(cat),
        _ => FigurativeConstants.FillChar(kind, _collate, cat, _natCollate),
    };

    /// <summary>The constant the written word <paramref name="word"/> names here, or null (§2023:13.10.3 SR2), through the
    /// table's one lookup.</summary>
    public ConstantDef? Constant(Antlr4.Runtime.ParserRuleContext word) =>
        _data?.Symbols.Identify(word, NameClasses.Constant, report: true)?.Symbol;

    /// <summary>The figurative constant <paramref name="written"/> is: where it is <c>ALL</c> and the constant-name of a level-number 78 entry that names
    /// a figurative constant, that one (ALL adds nothing to it), else itself.</summary>
    public WiseOwl.Cobol.Frontend.Parsing.CobolParserCore.FigurativeConstantContext FigurativeOf(
        WiseOwl.Cobol.Frontend.Parsing.CobolParserCore.FigurativeConstantContext written) =>
        written.cobolWord() is { } word && Constant(word)?.Figurative is { } named ? named : written;

    /// <summary>What <paramref name="word"/> stands for at a position that admits both a literal and a system-name
    /// (§2023:13.10.3 SR2; ASSIGN's device-name-1 / literal-1): the constant it names, a refused constant
    /// entry, or no constant at all. <see cref="Unscoped"/> defines none, so every word is
    /// <see cref="ConstantReadingKind.NotAConstant"/> there.</summary>
    public ConstantReading ReadConstant(Antlr4.Runtime.ParserRuleContext word) => _data?.ReadConstant(word) ?? ConstantReading.NotAConstant;

    /// <summary>Whether <paramref name="word"/> is a symbolic-character name here, in SPECIAL-NAMES, one the
    /// paragraph declares in any clause, since the clauses are order-free.</summary>
    public bool IsSymbolicCharacter(string word) => _data is not null
        && (_inSpecialNames ? _data.SpecialNames.IsSymbolicCharacterName(word) : _data.SpecialNames.NamesSymbolic(word));

    /// <summary>The one character a bound symbolic-character stands for (§2023:12.3.7.4 GR11 b/c) with its category, or null
    /// when <paramref name="word"/> names none that is bound: <c>National</c> is true for one declared
    /// <c>SYMBOLIC CHARACTERS FOR NATIONAL</c> (GR11c), a national figurative rather than an alphanumeric one. There is no
    /// value-only accessor, so no caller can drop the category. A resolution of the written
    /// <paramref name="word"/>: its source element records the word as used as a symbolic-character (§2023:8.3.2.2).</summary>
    public (string Value, bool National)? SymbolicOf(Antlr4.Runtime.ParserRuleContext word) => _data?.SpecialNames.SymbolicOf(word);
}
