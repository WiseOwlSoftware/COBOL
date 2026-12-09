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
