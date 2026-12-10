// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary>
/// A <i>data-name-n</i> operand of a data division clause AS WRITTEN: <see cref="Name"/>, the data-name, and
/// <see cref="Qualifiers"/>, the words of its <c>OF</c>/<c>IN</c> phrases innermost first (§2023:8.4.2.2.2 Format 1,
/// §2023:8.4.2.2.3 SR4). It is the model's form of the parser's <c>WrittenQualifiedName</c>: a clause operand is resolved after
/// the whole data division is declared, and the model holds no parse tree (a published entry read back from a repository has
/// none), so the operand keeps its written words, and only <see cref="SymbolTable"/> resolves them
/// (docs/rearchitecture/DESIGN-listing.md section 6.7.1, "Step 6b, remainder slice 2"; kb/Work PB5932). It replaces the
/// <c>(name, qualifiers)</c> pair every such clause kept, so no text pair reaches a lookup.
/// <para>Made by the one capture of a data-name-n operand (<c>DataBinder.ClauseDataName</c>, <c>ClauseDataNameSubscripted</c>)
/// and by a published entry's decoding. An operand that capture REFUSED keeps its whole written text as <see cref="Name"/> with
/// no qualifier: a text no data-name can spell (it holds a space or a parenthesis), registered so its resolution stays silent
///.</para>
/// </summary>
public readonly record struct WrittenDataName(string Name, IReadOnlyList<string> Qualifiers)
{
    /// <summary>An unqualified data-name.</summary>
    public WrittenDataName(string name) : this(name, []) { }

    /// <summary><see cref="Name"/> as the programmer wrote it (<see cref="Name"/> is the lexer's edition spelling, the one comparer's
    /// key, which stands a character the edition does not fold for a private-use one), or null where the two are one
    /// (<c>CobolWordRule.WrittenSpelling</c>, kb/Work PB6176).</summary>
    public string? NameAsWritten { get; init; }

    /// <summary><see cref="Qualifiers"/> as the programmer wrote them, in the same order, or null where they are written as spelled.</summary>
    public IReadOnlyList<string>? QualifiersAsWritten { get; init; }

    /// <summary>The data-name as a diagnostic quotes it: the word the programmer wrote.</summary>
    public string SpelledName => NameAsWritten ?? Name;

    /// <summary>The operand as a diagnostic quotes it: <c>K OF G OF R</c>, each word as the programmer wrote it.</summary>
    public string Written
    {
        get
        {
            var quals = QualifiersAsWritten ?? Qualifiers;
            return quals.Count == 0 ? SpelledName : SpelledName + " OF " + string.Join(" OF ", quals);
        }
    }

    /// <summary>Where the operand is written: the resultant line (1-based) of its first token, 0 for an operand no source wrote (a
    /// published entry read back from a repository, a refused operand's text, a key a SOURCE phrase names). Listing step 7b records the
    /// operand's occurrence there (docs/rearchitecture/DESIGN-listing.md section 6.7.1).</summary>
    public int Line { get; init; }

    /// <summary>The resultant column (0-based) of the operand's first token.</summary>
    public int Column { get; init; }

    /// <summary>The characters the operand is written in, its qualifiers included.</summary>
    public int Length { get; init; }

    /// <summary>The data-name and its qualifiers, as written.</summary>
    public override string ToString() => Written;
}
