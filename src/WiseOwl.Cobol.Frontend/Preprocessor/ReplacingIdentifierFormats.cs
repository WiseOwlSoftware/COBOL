// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Intrinsics;

namespace WiseOwl.Cobol.Frontend.Preprocessor;

/// <summary>
/// The identifier formats a COPY REPLACING operand admits: §2002:7.1.2.2 SR9 and §2014:7.2.2.2 SR9, "Text-1 and text-2 shall be one
/// of the following formats of identifiers: function-identifier, qualified-data-name-with-subscripts, reference-modification,
/// qualified-linage-counter, or qualified-report-counter", the same five for "any identifier specified in subscripts, reference
/// modifiers, or function arguments", and "Function identifiers in text-1 or text-2 shall be intrinsic function references only". The
/// rule is judged on the operand as written: §2002:7.1 and §2014:7.2 list the COPY statement among what shall be syntactically correct in
/// the initial source and library text, before any declaration is known, so the screen reads words only and refuses what the words alone show:
/// <list type="bullet">
/// <item>FUNCTION followed by a word that is no intrinsic function name of the edition (<see cref="IntrinsicFunctionNames"/>): the word is
/// a user-defined function's name, or a later edition's intrinsic function;</item>
/// <item>a word or operator only the other formats hold: ADDRESS (address-identifier), NULL (predefined-address, predefined-object), SELF,
/// SUPER and EXCEPTION-OBJECT (predefined-object), AS (object-view) and <c>::</c> (inline-method-invocation), each of them reserved from
/// COBOL-2002 on, so none is a data-name.</item>
/// </list>
/// What the words do not show is accepted, because the declaration that would show it is not known here: a listed name a function
/// prototype redefines, a user-defined function written without FUNCTION (it reads as a subscripted data-name) and an object property (it
/// reads as a qualified data-name).
/// </summary>
internal static class ReplacingIdentifierFormats
{
    /// <summary>A part of an operand that SR9 does not admit: where it starts in the text the words were scanned from, whether it is a function
    /// reference that is not intrinsic (else an identifier of another format), and what it is, for the message.</summary>
    internal readonly record struct Violation(int Start, bool IsFunctionReference, string What);

    /// <summary>The first part of the operand <paramref name="words"/> (text-1 or text-2: an identifier of more than one word, for a single
    /// word is word-1 or word-2 and has its own rule, SR10) that is no identifier of the five formats, or null.</summary>
    public static Violation? FirstOtherFormat(IReadOnlyList<TextWord> words, EditionInfo edition)
    {
        if (words.Count < 2) return null;
        for (int i = 0; i < words.Count; i++)
        {
            var w = words[i];
            if (w.IsWord("FUNCTION"))
            {
                bool named = i + 1 < words.Count && words[i + 1].Kind == TextWordKind.CharacterString;
                if (named && (IntrinsicFunctionNames.IsNameAt(words[i + 1].Value, edition) || VendorFunctions.Named(words[i + 1].Value) is not null)) continue;
                int end = named ? words[i + 1].End : w.End;
                return new(w.Start, true, $"the REPLACING operand holds '{w.Source[w.Start..end]}', which is no reference to an intrinsic function of {edition.StandardName}");
            }
            if (i + 1 < words.Count && IsColon(w) && IsColon(words[i + 1]) && w.End == words[i + 1].Start)
                return Other(w.Start, words[i + 1].End, w, "an inline method invocation");
            string? format =
                w.IsWord("ADDRESS") ? "an address-identifier"
                : w.IsWord("NULL") ? "a predefined address or object"
                : w.IsWord("SELF") || w.IsWord("SUPER") || w.IsWord("EXCEPTION-OBJECT") ? "a predefined object"
                : w.IsWord("AS") ? "an object view"
                : null;
            if (format is not null) return Other(w.Start, w.End, w, format);
        }
        return null;
    }

    private static Violation Other(int start, int end, in TextWord w, string format) =>
        new(start, false, $"the REPLACING operand holds '{w.Source[start..end]}', which makes {format}");

    private static bool IsColon(in TextWord w) => w.Kind == TextWordKind.Separator && w.Span[0] == ':';
}
