// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using WiseOwl.Cobol.Compiler.Symbols;

namespace WiseOwl.Cobol.Compiler.Binding.NameTables;

/// <summary>How a class's name is read from what the parser wrote, before its table is asked
/// (docs/rearchitecture/DESIGN-architecture-review.md section 8.3 (10), "Typed identification is a token").</summary>
internal enum NameReading
{
    /// <summary>One word: the key of a context that is exactly one token, or of a <see cref="WrittenWord"/>.</summary>
    Word,

    /// <summary>One word of a configuration-section class: read as <see cref="Word"/>, and a reference to it is a §2023:8.3.2.2 USE of
    /// the word in the element it is written in (<see cref="NameClassOf.Use"/>). Written only in a context.</summary>
    ConfigurationWord,

    /// <summary>A function-prototype-name: the word the &gt;&gt;COBOL-WORDS directive made of its one token (§2023:7.3.10.4 GR2 to GR4).</summary>
    FunctionWord,

    /// <summary>A REPORT SECTION name, which the class's resolver reads from the written context itself (a qualified reference is
    /// read from the context's children, never its glued text). Written only in a context.</summary>
    Context,
}

/// <summary>
/// A name class a position asks <see cref="SymbolTable.Identify{T}(ParserRuleContext, NameClassOf{T}, bool, NameReach, ReportSite)"/>
/// for, untyped: what every token shares, so a list of classes of different answer types (a validation's categories) can ask
/// whether a word is declared in one. Each token is a <see cref="NameClassOf{T}"/> of <see cref="NameClasses"/>; the enum
/// <see cref="NameClass"/> it carries is what the snapshot and the listing read (kb/Work PB6274, PB6476 decision 6).
/// </summary>
internal abstract class NameClassOf
{
    private protected NameClassOf(NameClass @class, NameReading reading, UserWordKind? use)
    {
        Class = @class;
        Reading = reading;
        Use = use;
    }

    /// <summary>The class, as the snapshot and the listing name it.</summary>
    public NameClass Class { get; }

    /// <summary>How the name is read before the table is asked.</summary>
    internal NameReading Reading { get; }

    /// <summary>The type of user-defined word a reference to a name of this class uses it as (§2023:8.3.2.2), for a
    /// configuration-section class; null for every other class, whose use the declaring binders record.</summary>
    internal UserWordKind? Use { get; }

    /// <summary>Is the one word <paramref name="key"/> declared here as a name of this configuration-section class (this element's
    /// own or inherited)? Records nothing: the question a disambiguation or a declaration asks. Any other class throws.</summary>
    internal abstract bool Declares(SymbolTable table, CobolName key);

    public override string ToString() => Class.ToString();
}

/// <summary>
/// A name class whose identification answers a <typeparamref name="T"/> (docs/rearchitecture/DESIGN-architecture-review.md
/// section 8.3 (10); kb/Work PB6274): the class the position asks for fixes the answer's type, so the request carries it, an arm
/// whose answer type changes does not compile, and a caller reads <see cref="IdentifiedName{T}.Symbol"/> with no cast. The
/// resolver is the class's table lookup; only <see cref="SymbolTable"/> calls it, through the recording funnel (it takes the
/// <c>CobolName</c> key, so <c>NameTableOwnershipDriftTests</c> rule (2) refuses a call of it outside the store).
/// </summary>
internal sealed class NameClassOf<T> : NameClassOf where T : class
{
    private readonly Func<SymbolTable, ParserRuleContext?, CobolName, NameReach, ReportSite, (T? Symbol, SymbolId Id)> _resolve;

    internal NameClassOf(NameClass @class, NameReading reading,
        Func<SymbolTable, ParserRuleContext?, CobolName, NameReach, ReportSite, (T? Symbol, SymbolId Id)> resolve, UserWordKind? use = null)
        : base(@class, reading, use) => _resolve = resolve;

    /// <summary>The symbol of this class the name denotes in <paramref name="table"/>, and the entry its declaration made: the
    /// written context (null for a <see cref="WrittenWord"/>), the one word's key (default for a <see cref="NameReading.Context"/>
    /// class), the reach of a file-name or report-name position and where a REPORT SECTION name is written.</summary>
    internal (T? Symbol, SymbolId Id) Resolve(SymbolTable table, ParserRuleContext? written, CobolName key, NameReach reach, ReportSite site)
        => _resolve(table, written, key, reach, site);

    internal override bool Declares(SymbolTable table, CobolName key) =>
        Reading == NameReading.ConfigurationWord
            ? Resolve(table, null, key, NameReach.Visible, default).Symbol is not null
            : throw new InvalidOperationException($"a {Class} is no configuration-section name: ask the declarations (SymbolTable.Declarations)");
}
