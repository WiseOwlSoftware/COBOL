// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Symbols;

namespace WiseOwl.Cobol.Compiler.Binding.NameTables;

/// <summary>What <see cref="SymbolTable.Identify{T}(ParserRuleContext, NameClassOf{T}, bool, NameReach, ReportSite)"/> found: the
/// symbol a written name denotes, of the class the position asked for, typed by it (<see cref="NameClassOf{T}"/>; kb/Work PB6274).
/// Only the table makes one (<c>NameTableOwnershipDriftTests</c> refuses one made anywhere else), so a symbol reached from a written
/// name has come through a recording point: <see cref="SymbolTable.Identify{T}(ParserRuleContext, NameClassOf{T}, bool, NameReach,
/// ReportSite)"/>, a typed funnel beside it (<see cref="SymbolTable.IdentifyProcedure"/>, whose answer is the sum
/// <see cref="ProcedureIdentification"/>), or, for an object-class-name or interface-name, the compilation group tier's
/// <see cref="ObjectClassNames.Lookup"/>, whose answer is a <see cref="Compiler.Oo.OoNameResult"/>
/// (docs/rearchitecture/DESIGN-listing.md section 6.7.1).
/// It carries the ENTRY the name's declaration made (<see cref="Id"/>, section 6.7.1 "Step 6b, the entry ids"), so listing step 7b
/// joins the occurrence it records to its entry by id, never by the answer. An answer with no entry cannot be made: the
/// constructor refuses one (a declaring path that entered nothing fails loudly at its first reference).</summary>
internal sealed record IdentifiedName<T> where T : class
{
    internal IdentifiedName(NameClass @class, T symbol, SymbolId id)
    {
        IdentifiedEntry.Require(@class, symbol, id);
        Class = @class;
        Symbol = symbol;
        Id = id;
    }

    /// <summary>The class of the symbol.</summary>
    public NameClass Class { get; }

    /// <summary>The entry the identified name's declaration made; none when <see cref="Symbol"/> is a candidate set
    /// (<see cref="ICandidateEntries"/>), which carries each candidate's.</summary>
    public SymbolId Id { get; }

    /// <summary>The symbol, of the type the class's token names (<see cref="NameClasses"/>).</summary>
    public T Symbol { get; }
}

/// <summary>The one refusal of an identification whose declaration entered no entry, which every answer's constructor asks
/// (<see cref="IdentifiedName{T}"/>, <see cref="ProcedureIdentification"/>): a symbol carries its declaration's entry, and a
/// candidate set carries none of its own and one per candidate (docs/rearchitecture/DESIGN-listing.md section 6.7.1, "Step 6b,
/// the entry ids").</summary>
internal static class IdentifiedEntry
{
    internal static void Require(NameClass @class, object symbol, SymbolId id)
    {
        if (symbol is ICandidateEntries candidates
                ? id.IsSet || !candidates.Ids.All(static c => c.IsSet)
                : !id.IsSet)
            throw new InvalidOperationException(
                $"SymbolTable identified a {@class} ({symbol.GetType().Name}) whose declaration entered no entry: every declaring "
                + "path enters its name (DESIGN-listing.md section 6.7.1, \"Step 6b, the entry ids\")");
    }
}

/// <summary>Where a name is written when no parse rule holds it alone: <see cref="Token"/>, or the word of
/// <see cref="Length"/> characters at <see cref="Start"/> inside it (a constant-name in a PICTURE character-string's repetition,
/// §2023:13.10.3 SR2). <see cref="SymbolTable.Identify{T}(WrittenWord, NameClassOf{T}, bool, NameReach)"/> keys its <see cref="Text"/>,
/// and listing step 7b records the occurrence at the token's position plus <see cref="Start"/>.</summary>
internal readonly record struct WrittenWord(IToken Token, int Start, int Length)
{
    /// <summary>A whole token.</summary>
    public static WrittenWord Of(IToken token) => new(token, 0, token.Text.Length);

    /// <summary>The word as written.</summary>
    public string Text => Token.Text.Substring(Start, Length);
}

/// <summary>A qualified name written where no parse rule holds it with its qualifiers: <see cref="Head"/>, the name, and
/// <see cref="Qualifiers"/>, the words of its <c>OF</c>/<c>IN</c> phrases innermost first (§2023:8.4.2.2.3 SR4), each a token of a
/// subscript's token list or of a <c>dataReference</c>'s qualifications. <see cref="SymbolTable.IdentifyIndexName"/> keys their
/// texts, and listing step 7b records the occurrence at <see cref="Head"/>. Every word is read off its token once, when the name is
/// made (a token's text is a new string at each read), and an unqualified name allocates no list (section 9's budget: every
/// subscript name is read so).</summary>
internal readonly record struct WrittenQualifiedName
{
    public WrittenQualifiedName(IToken head, IReadOnlyList<IToken> qualifiers)
        : this(head, head.Text, qualifiers, qualifiers.Count == 0 ? [] : [.. qualifiers.Select(static q => q.Text)])
    {
    }

    private WrittenQualifiedName(IToken head, string name, IReadOnlyList<IToken> qualifiers, IReadOnlyList<string> qualifierWords)
    {
        Head = head;
        Name = name;
        Qualifiers = qualifiers;
        QualifierWords = qualifierWords;
    }

    /// <summary>The name's token.</summary>
    public IToken Head { get; }

    /// <summary>The qualifiers' tokens, innermost first.</summary>
    public IReadOnlyList<IToken> Qualifiers { get; }

    /// <summary>The qualifiers' words as written, innermost first: made once with the name, so every reader shares one array.</summary>
    public IReadOnlyList<string> QualifierWords { get; }

    /// <summary>A <c>dataReference</c>'s name and the words of its qualifications (its subscripts and reference modifiers are not
    /// read), or null when the reference writes no name: a LINAGE-COUNTER, LINE-COUNTER or PAGE-COUNTER register, whose
    /// <c>cobolWord</c> is its file-name or report-name QUALIFIER (§2023:8.4.2.2.2 Formats 7 and 8), and a recovery node with no word.
    /// The name is never the reference's glued text (kb/Work PB2040).</summary>
    public static WrittenQualifiedName? Of(Frontend.Parsing.CobolParserCore.DataReferenceContext dref)
    {
        if (dref.LINAGE_COUNTER() is not null || dref.LINE_COUNTER() is not null || dref.PAGE_COUNTER() is not null
            || dref.cobolWord() is not { } word)
            return null;
        List<IToken>? qualifiers = null;
        foreach (var suffix in dref.dataReferenceSuffix())
            if (suffix.qualification() is { } q) (qualifiers ??= []).Add(q.cobolWord().Start);
        return new(word.Start, qualifiers ?? (IReadOnlyList<IToken>)[]);
    }

    /// <summary>A <c>dataReference</c> whose qualifier words the caller has ALREADY read off their tokens (its
    /// <c>ReferenceResolver.ReadWritten</c> decomposition): the name keeps that list, so the words are read once per reference,
    /// never again here (section 9's budget: every data reference is identified so), and only a qualified reference walks its
    /// qualifications again, for their tokens. <paramref name="dref"/> writes a name (the caller has screened the counter
    /// registers).</summary>
    internal static WrittenQualifiedName OfRead(Frontend.Parsing.CobolParserCore.DataReferenceContext dref,
        IReadOnlyList<string> qualifierWords)
    {
        var head = dref.cobolWord().Start;
        string name = head.Text;
        if (qualifierWords.Count == 0) return new(head, name, [], qualifierWords);
        List<IToken> qualifiers = new(qualifierWords.Count);
        foreach (var suffix in dref.dataReferenceSuffix())
            if (suffix.qualification() is { } q) qualifiers.Add(q.cobolWord().Start);
        return new(head, name, qualifiers, qualifierWords);
    }

    /// <summary>The name at <paramref name="at"/> of a token list and the qualifiers written after it (<c>OF</c> or <c>IN</c>, then a
    /// word <paramref name="isWord"/> admits), and the index of the last token read.</summary>
    public static WrittenQualifiedName Of(IReadOnlyList<IToken> tokens, int at, Func<IToken, bool> isWord, out int last)
    {
        List<IToken>? qualifiers = null;
        last = at;
        while (last + 2 < tokens.Count && tokens[last + 1].Type is Frontend.Parsing.CobolParserCore.OF or Frontend.Parsing.CobolParserCore.IN
               && isWord(tokens[last + 2]))
        {
            (qualifiers ??= []).Add(tokens[last + 2]);
            last += 2;
        }
        return new(tokens[at], qualifiers ?? (IReadOnlyList<IToken>)[]);
    }

    /// <summary>The name as written.</summary>
    public string Name { get; }
}

public sealed partial class SymbolTable
{
    /// <summary>
    /// THE lookup from a written name to a symbol of an element's tables (docs/rearchitecture/DESIGN-listing.md section 6.7.1; an
    /// object-class-name or interface-name is the compilation group's, identified by its twin <see cref="ObjectClassNames.Lookup"/>):
    /// <paramref name="written"/>
    /// is the name as the parser read it, <paramref name="wanted"/> the class its position admits, whose token fixes the type of
    /// the answer (<see cref="NameClasses"/>). Null when the name denotes no symbol of that class here. <paramref name="report"/>
    /// says whether this is the reference itself (true) or a probe that classifies a word before the reference is resolved
    /// (false); listing step 7b records an occurrence for a reference and none for a probe, so a probe followed by its resolution
    /// is one occurrence. <paramref name="reach"/> narrows a file-name position that names only this element's own entries
    /// (<see cref="NameReach.Own"/>). <paramref name="reportSite"/> is where a REPORT SECTION clause's name is written (its report
    /// and the VARYING counters in scope, <see cref="ReportSite"/>), read only by the sum-counter and VARYING classes. A
    /// report-section reference that may reach several entries (a report group, a sum counter, a report entry) answers every
    /// candidate (<see cref="ReportCandidates{T}"/>), and the class's own funnel words two or more. A procedure-name is
    /// <see cref="IdentifyProcedure"/>'s.
    /// <para>A function-prototype-name (<see cref="NameClasses.FunctionPrototype"/>) is keyed by the word the &gt;&gt;COBOL-WORDS
    /// directive made of its token (<see cref="FunctionWord"/>, §2023:7.3.10.4 GR2 to GR4), the name every function-name lookup
    /// reads, never the token's text a second time (kb/Work PB1372).</para>
    /// <para>A name is ONE word, and a COBOL word is one token (<c>cobolWord</c> in CobolWords.g4), so the key is that token's
    /// text. A context of several tokens is no name and denotes nothing: its <c>GetText()</c> glues the tokens, so
    /// <c>A - B</c> would read as the file-name <c>A-B</c> and <c>F OF G</c> as <c>FOFG</c> (kb/Work PB2040, PB5932 review
    /// round 1). The rule lives here, once, so no caller can hand the table a glued text. A REFERENCE RULE's context is the
    /// exception, and its class reads the words from its children: a REPORT SECTION name (<see cref="NameReading.Context"/>), and
    /// a procedure-name (<c>ProcedureNames.ProcedureWords</c>).</para>
    /// </summary>
    internal IdentifiedName<T>? Identify<T>(ParserRuleContext written, NameClassOf<T> wanted, bool report,
        NameReach reach = NameReach.Visible, ReportSite reportSite = default) where T : class
    {
        CobolName key = default;
        (T? Symbol, SymbolId Id) answer = wanted.Reading switch
        {
            NameReading.Context => wanted.Resolve(this, written, key, reach, reportSite),
            NameReading.FunctionWord => written.Start is { } only && written.Stop is { } last && only.TokenIndex == last.TokenIndex
                ? wanted.Resolve(this, written, key = FunctionKey(WrittenWord.Of(only)), reach, reportSite)
                : default,
            _ => NameKeys.WordOf(written) is { } word ? wanted.Resolve(this, written, key = word, reach, reportSite) : default,
        };
        if (answer.Symbol is null) return null;
        // A configuration-section name's reference is a §2023:8.3.2.2 USE of the word in the element it is written in
        // (kb/Work PB3153); a probe uses nothing, and records no occurrence (below).
        if (wanted.Use is { } use && report) _data.RecordConfigurationNameUse(written, key.Word, use);
        Entries.Record(ElementEntries.OneEntry(answer.Symbol, answer.Id), written, report);
        return new IdentifiedName<T>(wanted.Class, answer.Symbol, answer.Id);
    }

    /// <summary>
    /// THE lookup of a written PROCEDURE-NAME from <paramref name="site"/>, where it is written (its method and its containing
    /// section), which scopes its resolution (<see cref="ProcedureNames.ProcedureNamed"/>): a paragraph, a section, or, when the name denotes
    /// several, their candidates (the reference reports them, kb/Work PB466, and records no occurrence), as the closed answer
    /// <see cref="ProcedureIdentification"/> (DESIGN-architecture-review.md section 8.5). <paramref name="report"/> is
    /// <see cref="Identify{T}(ParserRuleContext, NameClassOf{T}, bool, NameReach, ReportSite)"/>'s.
    /// </summary>
    internal ProcedureIdentification? IdentifyProcedure(ParserRuleContext written, bool report, ProcedureSite site)
    {
        var answer = Procedures.ProcedureNamed(written, site);
        if (answer is null) return null;
        Entries.Record(answer.Entry, written, report);
        return answer;
    }

    /// <summary>The key of a function-prototype-name written as <paramref name="written"/>: the word the &gt;&gt;COBOL-WORDS directive
    /// made of the token (<see cref="FunctionWord.Name"/>; kb/Work PB1372: resolved once, from the token, never from its text a second
    /// time), or of the text for a word inside a token.</summary>
    private CobolName FunctionKey(WrittenWord written) =>
        NameKeys.Key((written.Start == 0 && written.Length == written.Token.Text.Length
            ? FunctionWord.OfToken(written.Token, _data.CobolWords)
            : FunctionWord.OfWrittenWord(written.Text, _data.CobolWords)).Name);

    /// <summary>
    /// The same lookup for a name no parse rule holds alone (docs/rearchitecture/DESIGN-listing.md section 6.7.1, "Step 6b, slice
    /// 3"): a whole token the binder reads from a token list (a constant-name subscript of a LENGTH OF operand, §2023:13.10.3
    /// SR3), or a word INSIDE one token (an integer constant-name in a PICTURE character-string's repetition, §2023:13.10.3 SR2,
    /// which the scanner reads as part of the PICTURE string). <see cref="WrittenWord"/> carries the token and the word's span
    /// in it, so the position listing step 7b records is exact. A function-name the binder reads off a token (the reserved
    /// intrinsic-function words, a keyword-omitted reference's head) is identified so too. A procedure-name is a reference rule and
    /// is never written so, and neither is a configuration-section name or a REPORT SECTION name (each is written in a context).
    /// </summary>
    internal IdentifiedName<T>? Identify<T>(WrittenWord written, NameClassOf<T> wanted, bool report, NameReach reach = NameReach.Visible)
        where T : class
    {
        CobolName key = wanted.Reading switch
        {
            NameReading.Word => NameKeys.Key(written.Text),
            NameReading.FunctionWord => FunctionKey(written),
            _ => throw new ArgumentOutOfRangeException(nameof(wanted), wanted, "a configuration-section or report-section name is written in a context: identify it"),
        };
        var (symbol, id) = wanted.Resolve(this, null, key, reach, default);
        if (symbol is null) return null;
        Entries.Record(ElementEntries.OneEntry(symbol, id), written, report);
        return new IdentifiedName<T>(wanted.Class, symbol, id);
    }

    /// <summary>
    /// THE lookup of a written INDEX-NAME (§2023:8.4.2.2.2 Format 3), a qualified name no parse rule holds with its qualifiers (a
    /// token of a subscript's token list, or read off a <c>dataReference</c>): its §2023:8.4.2.2 candidate set, whose count is the
    /// caller's verdict (<c>NameResolution.ResolveIndexName</c>), or null when the spelling names no index-name visible here (the
    /// reference is then a data-name one). A qualifiable name's identification IS its candidate set, typed and unboxed: an
    /// index-name is read at every subscript name, several times per reference, so it answers no <see cref="IdentifiedName"/>
    /// around a boxed set (docs/rearchitecture/DESIGN-listing.md section 6.7.1, "Step 6b, data-name lane, first slice"; the
    /// section 9 budget). <paramref name="report"/> is <see cref="Identify{T}(Antlr4.Runtime.ParserRuleContext, NameClassOf{T}, bool, NameReach, ReportSite)"/>'s:
    /// listing step 7b records the occurrence here when it is true and the set has one member.
    /// </summary>
    internal NameCandidates<IndexDeclaration>? IdentifyIndexName(WrittenQualifiedName written, bool report)
    {
        var candidates = Indexes.IndexCandidates(NameKeys.Key(written.Name), written.QualifierWords, _data.ActiveScope);
        if (report && candidates is { Single: { } one } && Entries.RecordsReferences) Entries.Record(Indexes.IndexEntryOf(one), written, report);
        return candidates;
    }

    /// <summary>The file the written file-name identifies at <paramref name="reach"/>, or null: <see cref="Identify{T}(Antlr4.Runtime.ParserRuleContext, NameClassOf{T}, bool, NameReach, ReportSite)"/> asked for the file-name class, its occurrence recorded when
    /// <paramref name="report"/> is true. The typed file-name question, so a caller outside the binding layer (the flag pass of
    /// compiler.validation) names no compiler.symbols type (kb/Work PB6173; docs/rearchitecture/architecture-edges.json).</summary>
    internal FileModel? IdentifyFile(Antlr4.Runtime.ParserRuleContext written, bool report, NameReach reach = NameReach.Visible)
        => Identify(written, NameClasses.File, report, reach)?.Symbol;

    /// <summary>The level-01 record among <paramref name="records"/> (one file description entry's) that the DATA RECORDS clause's
    /// data-name-1 <paramref name="written"/> names (§1985:VII.3.5.3 SR1); null when none does. The clause is the reference itself,
    /// so its occurrence is recorded.</summary>
    internal DataItem? IdentifyDataRecord(IReadOnlyList<DataItem> records, Frontend.Parsing.CobolParserCore.CobolWordContext written)
    {
        var key = NameKeys.Key(written.GetText());
        var item = records.FirstOrDefault(r => r.Level == 1 && r.CobolName is { } n && NameKeys.Key(n) == key);
        if (item is not null) RecordData(item, written, report: true);
        return item;
    }

    /// <summary>The report the written report-name identifies at <paramref name="reach"/>, or null: <see cref="Identify{T}(Antlr4.Runtime.ParserRuleContext, NameClassOf{T}, bool, NameReach, ReportSite)"/> asked for the report-name class, its occurrence recorded when
    /// <paramref name="report"/> is true. The typed report-name question, the twin of <see cref="IdentifyFile"/> (kb/Work PB6173).</summary>
    internal ReportModel? IdentifyReport(ParserRuleContext written, bool report, NameReach reach = NameReach.Visible)
        => Identify(written, NameClasses.Report, report, reach)?.Symbol;
}
