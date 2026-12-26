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

/// <summary>⛔ A <c>dataReference</c> AS WRITTEN, THE FUNNEL'S INPUT: its head word, then every qualifier, subscript list, reference
/// modifier and property object in the order the source spells them, before any name is looked up. An immutable value
/// that <see cref="ReferenceResolver.ReadWritten"/> reads once; an unqualified, unsubscripted reference allocates nothing.
/// <para>The <b>written</b> reference is a thing in its own right, and it is what a statement's own syntax
/// rules are about. ISO §2023:14.9.37.3 SR1 ("Identifier-1 shall not be reference-modified"), SR2 ("… shall not be
/// subscripted at the level for which the SEARCH is applicable") and SR3 ("… contained within one or more
/// other tables, for which the subscripting is still required") are three predicates over THIS, not over the
/// resolved item and not over a rendered access path.</para>
/// <para>A member that takes a <see cref="WrittenReference"/> takes a parsed reference as it stands: the conversion is the one
/// decomposition.</para></summary>
internal readonly struct WrittenReference
{
    private readonly WrittenPart[]? _parts;
    private readonly string[]? _qualifiers;

    internal WrittenReference(Core.DataReferenceContext written, WrittenPart[]? parts)
    {
        Node = written;
        Head = written.cobolWord();
        _parts = parts;
        _qualifiers = QualifierWords(parts);
    }

    /// <summary>The reference written at <paramref name="written"/>, decomposed (<see cref="ReferenceResolver.ReadWritten"/>).</summary>
    public static implicit operator WrittenReference(Core.DataReferenceContext written) => ReferenceResolver.ReadWritten(written);

    /// <summary>The node the programmer wrote: where a report about the reference stands, and what <see cref="ReferenceReports"/> counts one report by.</summary>
    public Core.DataReferenceContext Node { get; }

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
    /// admits at most one, and the count is the only way to see a second one. ⛔ REF-MODS ONLY: a subscript followed by a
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
    public string Text => WrittenSource.Of(Node);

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
