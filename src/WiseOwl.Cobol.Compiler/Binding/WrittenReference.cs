// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Frontend.Cst;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding;

using Core = CobolParserCore;

/// <summary>One part written after the head word of a data reference, in the order written: a qualifier's word
/// (<c>CobolWordContext</c>), a subscript list (<c>SubscriptPartContext</c>), a reference modifier (<c>RefModPartContext</c>) or the
/// non-word object of a property (<c>PropertyObjectContext</c>). The subscripts and modifiers a qualification carries follow
/// its word, and the modifiers of a function object's result (§2023:8.4.3.1.4 GR1g) follow the object.</summary>
/// <param name="Node">The part as parsed.</param>
/// <param name="ByIn">True for a qualifier written with the word IN rather than OF.</param>
internal readonly record struct WrittenPart(ParserRuleContext Node, bool ByIn = false);

/// <summary>A <c>dataReference</c> as written, the input of reference resolution: its head word, then every qualifier, subscript list, reference
/// modifier and property object in the order the source spells them, before any name is looked up. An immutable value
/// that <see cref="ReferenceResolver.ReadWritten"/> reads once; an unqualified, unsubscripted reference allocates nothing.
/// <para>The <b>written</b> reference is a thing in its own right, and it is what a statement's own syntax
/// rules are about. ISO §2023:14.9.37.3 SR1 ("Identifier-1 shall not be reference-modified"), SR2 ("… shall not be
/// subscripted at the level for which the SEARCH is applicable") and SR3 ("… contained within one or more
/// other tables, for which the subscripting is still required") are three predicates over this, not over the
/// resolved item and not over a rendered access path.</para>
/// <para>A member that takes a <see cref="WrittenReference"/> takes a parsed reference as it stands: the conversion is the one
/// decomposition.</para></summary>
internal readonly struct WrittenReference
{
    private readonly WrittenPart[]? _parts;
    private readonly string[]? _qualifiers;
    private readonly IToken? _stop;

    internal WrittenReference(Core.DataReferenceContext written, WrittenPart[]? parts)
    {
        Node = Whole = written;
        Head = written.cobolWord();
        _parts = parts;
        _qualifiers = QualifierWords(parts);
    }

    /// <summary>A slice: <paramref name="head"/> and <paramref name="parts"/> of a reference, written at <paramref name="node"/> and ending
    /// at <paramref name="stop"/>; the slice is what the parse node <paramref name="whole"/> names, when it names no more than the slice.</summary>
    private WrittenReference(ParserRuleContext node, Core.CobolWordContext head, WrittenPart[] parts, IToken stop, Core.DataReferenceContext? whole = null)
    {
        Node = node;
        Whole = whole;
        Head = head;
        _parts = parts.Length == 0 ? null : parts;
        _qualifiers = QualifierWords(_parts);
        _stop = stop;
    }

    /// <summary>The reference written at <paramref name="written"/>, decomposed (<see cref="ReferenceResolver.ReadWritten"/>).</summary>
    public static implicit operator WrittenReference(Core.DataReferenceContext written) => ReferenceResolver.ReadWritten(written);

    /// <summary>The node the programmer wrote the reference at: where a report about it stands, and what <see cref="ReferenceReports"/> counts one
    /// report by.</summary>
    public ParserRuleContext Node { get; }

    /// <summary>The <c>dataReference</c> this value is the reference of, or null for a slice that names a part of it: a fact about what a parse node names
    /// (<see cref="ResolvedOperands"/>) is the whole reference's, never a part's. A reference parsed with the word of a phrase after it
    /// (<see cref="WithoutTrailingWord"/>) is still its node's.</summary>
    public Core.DataReferenceContext? Whole { get; }

    /// <summary>The word the reference begins with; null for a counter register, which names no word, and for a parse-error recovery node.</summary>
    public Core.CobolWordContext? Head { get; }

    /// <summary>Everything written after the head word, in written order.</summary>
    public ReadOnlySpan<WrittenPart> Parts => _parts;

    /// <summary>True when nothing follows the head word.</summary>
    public bool IsBareWord => _parts is null && Head is not null;

    /// <summary>True when every part after the head word, if any, is a reference modifier.</summary>
    public bool WritesOnlyModifiers
    {
        get
        {
            foreach (var part in Parts)
                if (part.Node is not Core.RefModPartContext) return false;
            return true;
        }
    }

    /// <summary>The OF/IN qualifiers' words, inner → outer; empty for an unqualified reference.</summary>
    public IReadOnlyList<string> Qualifiers => _qualifiers ?? [];

    /// <summary>The last word of the reference when it is a qualifier written with IN and carries no subscript or modifier, else null: the words
    /// the phrase <c>IN alphabet-name-1</c> of a THROUGH range is parsed as after an identifier.</summary>
    public Core.CobolWordContext? TrailingInWord => Parts is [.., { ByIn: true, Node: Core.CobolWordContext word }] ? word : null;

    /// <summary>Whether <see cref="TrailingInWord"/> follows a subscript or a reference modifier. Those come after every qualifier
    /// (§2023:8.4.2.3.2, §2023:8.4.3.1.2 Format 3), so the word is none: it belongs to the enclosing construct whatever it names.</summary>
    public bool TrailingWordFollowsSuffix => Parts is [.., { Node: Core.SubscriptPartContext or Core.RefModPartContext }, _];

    /// <summary>The slice of this reference without its last qualifier (<see cref="TrailingInWord"/>): the reference the programmer wrote when the
    /// symbols show that the word belongs to the enclosing construct.</summary>
    public WrittenReference WithoutTrailingWord()
    {
        var kept = Parts[..^1].ToArray();
        return new(Node, Head!, kept, kept is [.., var last] ? last.Node.Stop : Head!.Stop, Whole);
    }

    /// <summary>The slice that is identifier-3 of a property reference written as a word chain: the reference less its head word (the
    /// property-name) and its reference modifiers (§2023:8.4.3.1.4 GR1g applies them to the property's value, last), keeping every
    /// qualifier, the subscripts and a trailing non-word object. It is written at its own first word. Null when no qualifier follows the
    /// head, so identifier-3 is the non-word object alone.</summary>
    public WrittenReference? ObjectOfProperty()
    {
        var parts = Parts;
        int first = 0;
        while (first < parts.Length && parts[first].Node is not Core.CobolWordContext) first++;
        if (first == parts.Length) return null;
        var kept = new List<WrittenPart>(parts.Length);
        foreach (var part in parts[(first + 1)..])
            if (part.Node is not Core.RefModPartContext) kept.Add(part);
        var head = (Core.CobolWordContext)parts[first].Node;
        return new WrittenReference(head, head, [.. kept], kept is [.., var last] ? StopWithoutResultRefMods(last.Node) : head.Stop);
    }

    /// <summary>The slice from the last word of the reference on: the reference itself when it is not qualified, else the innermost identifier-3
    /// (<see cref="ObjectOfProperty"/>). A function-identifier written without the word FUNCTION (§2023:8.4.3.2.3 SR2) cannot be qualified, so
    /// this is the one part of a reference that can be one: the whole of <c>F (A)</c>, the object of <c>P OF Q OF F (A)</c>.</summary>
    public WrittenReference FromLastWord()
    {
        var last = this;
        while (last.ObjectOfProperty() is { } inner) last = inner;
        return last;
    }

    /// <summary>The slice that is the subject of the object view this reference ends in: the head word, the parts before the view and
    /// the view's own operand, <paramref name="term"/>, as the last qualifier (<c>A OF G AS C</c> is a view of <c>A OF G</c>).</summary>
    public WrittenReference SubjectOfView(WrittenReference term)
    {
        var parts = new List<WrittenPart>();
        foreach (var part in Parts)
        {
            if (part.Node is Core.PropertyObjectContext) break;
            parts.Add(part);
        }
        parts.Add(new WrittenPart(term.Head!));
        parts.AddRange(term.Parts);
        return new(Node, Head!, [.. parts], term.Stop);
    }

    /// <summary>The non-word object (<see cref="PropertyObject"/>) as written, without its OF: with the reference modifiers of a function's
    /// result where this reference has them, and without them where it is a slice that does not.</summary>
    public string ObjectText
    {
        get
        {
            var written = PropertyObject!;
            var last = RefModPart is null ? StopWithoutResultRefMods(written) : written.Stop;
            return WrittenSource.Of(written.Start, last)[written.OF().Symbol.Text.Length..].Trim();
        }
    }

    /// <summary>The last token of <paramref name="part"/>, a function object's result modifiers left out.</summary>
    private static IToken StopWithoutResultRefMods(ParserRuleContext part) =>
        part is Core.PropertyObjectContext written && ObjectPropertyResolver.ResultRefModsOf(written) is [var first, ..]
            ? written.functionCall().FNARG_RPAREN().Symbol
            : part.Stop;

    /// <summary>True when the first qualifier is written with IN: an object property prints OF alone (§2023:8.4.3.9.2).</summary>
    public bool FirstQualifierByIn
    {
        get
        {
            foreach (var part in Parts)
                if (part.Node is Core.CobolWordContext) return part.ByIn;
            return false;
        }
    }

    /// <summary>The subscript list: the first one written, on the base word or in a qualification's tail (<c>K OF E (IX)</c> hangs it off the
    /// qualification).</summary>
    public Core.SubscriptPartContext? SubscriptGroup => First<Core.SubscriptPartContext>();

    /// <summary>The first reference modifier (<c>leftmost : length</c> as expressions).</summary>
    public Core.RefModPartContext? RefModPart => First<Core.RefModPartContext>();

    /// <summary>The non-word object the qualifier chain ends in (<c>OF SELF</c>, <c>OF SUPER</c>, <c>OF U AS C</c>, <c>OF FUNCTION F</c>,
    /// <c>OF NULL</c>): §2023:8.4.3.1.2 Format 7's identifier-3 where a word cannot spell it.</summary>
    public Core.PropertyObjectContext? PropertyObject => First<Core.PropertyObjectContext>();

    /// <summary>How many reference modifications the whole reference carries: §2023:8.4.3.3.3 SR3
    /// admits at most one, and the count is the only way to see a second one. Ref-mods only: a subscript followed by a
    /// ref-mod (<c>T(I) (2:3)</c>) is the legal §2023:8.4.3.1.4 GR1 a→g order.</summary>
    public int RefModCount
    {
        get
        {
            int count = 0;
            foreach (var part in Parts)
                if (part.Node is Core.RefModPartContext) count++;
            return count;
        }
    }

    /// <summary>True when the reference carries a reference modification in any of its spellings.</summary>
    public bool IsReferenceModified => RefModPart is not null;

    /// <summary>The name and its qualifiers as the symbol table keys them, the qualifiers' words read when the reference was decomposed. The
    /// reference writes a name (<see cref="Head"/>); <see cref="WrittenQualifiedName.Of(WrittenReference)"/> asks whether it does.</summary>
    public WrittenQualifiedName Name
    {
        get
        {
            var head = Head!.Start;
            if (_qualifiers is null) return new(head, head.Text, [], []);
            var tokens = new IToken[_qualifiers.Length];
            int i = 0;
            foreach (var part in Parts)
                if (part.Node is Core.CobolWordContext word) tokens[i++] = word.Start;
            return new(head, head.Text, tokens, _qualifiers);
        }
    }

    /// <summary>The reference as the source spells it (<see cref="WrittenSource"/>).</summary>
    public string Text => _stop is null ? WrittenSource.Of(Node) : WrittenSource.Of(Head!.Start, _stop);

    /// <summary>The last token of the reference.</summary>
    public IToken Stop => _stop ?? Node.Stop;

    private T? First<T>() where T : ParserRuleContext
    {
        foreach (var part in Parts)
            if (part.Node is T found) return found;
        return null;
    }

    private static string[]? QualifierWords(WrittenPart[]? parts)
    {
        int count = 0;
        foreach (var part in parts.AsSpan())
            if (part.Node is Core.CobolWordContext) count++;
        if (count == 0) return null;
        var words = new string[count];
        int i = 0;
        foreach (var part in parts.AsSpan())
            if (part.Node is Core.CobolWordContext word) words[i++] = word.Name();
        return words;
    }
}
