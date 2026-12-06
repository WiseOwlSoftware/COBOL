// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Compiler.CodeGen;

/// <summary>
/// ⛔ THE SEQUENCE POINT OF A LINE THE WRITER ITSELF EMITTED, READ WITHOUT A PARSE (DESIGN-listing.md section 6.9; kb/Work PB6822).
/// <see cref="CodeWriter"/> must know where the first code of each line that Roslyn gives a sequence point begins and ends, and which
/// locals a declaration with a constant initializer declares. The emitters write each line from a closed set of shapes, so the writer
/// reads those shapes by their own text: the keyword a line begins with, the closing parenthesis of a header, the first semicolon outside
/// a string, a declaration's name and its initializer. A parse of every line with Roslyn (and a second of every statement that declares
/// a constant local) was most of a second parse of the generated file.
/// <para>THE CONTRACT IS EXACTNESS OR REFUSAL: <see cref="TryRead"/> answers only a line whose shape it reads with certainty, and the
/// same answer Roslyn's parser gives (<c>CodeWriter.ParsedSequencePoint</c>); any other line (a lambda, a switch expression, an
/// interpolated or verbatim string, a comment before the point's end, a brace, a generic or array or nullable type, a keyword statement it
/// does not name) is left to the parser. <c>CodeWriterTests</c> holds the two equal on every line of real programs' generated source and
/// on every shape, so a new emitter shape that the reading answers wrongly fails there and never reaches a PDB.</para>
/// </summary>
internal static class LexicalLine
{
    // Every C# reserved word that is not a built-in type name: a line that begins with one is a keyword statement or an expression the
    // reading does not know, except the keywords it names in TryRead.
    private static readonly HashSet<string> Reserved = new(StringComparer.Ordinal)
    {
        "abstract", "as", "base", "break", "case", "catch", "checked", "class", "const", "continue", "default", "delegate", "do",
        "else", "enum", "event", "explicit", "extern", "false", "finally", "fixed", "for", "foreach", "goto", "if", "implicit", "in",
        "interface", "internal", "is", "lock", "namespace", "new", "null", "operator", "out", "override", "params", "private",
        "protected", "public", "readonly", "ref", "return", "sealed", "sizeof", "stackalloc", "static", "struct", "switch", "throw",
        "true", "try", "typeof", "unchecked", "unsafe", "using", "virtual", "volatile", "while", "yield",
        // Contextual words that can follow a type name or a name in an expression and so never name a declared local.
        "when", "and", "or", "not", "with", "await", "async",
    };

    /// <summary>Read the first sequence point of <paramref name="text"/> (see <see cref="CodeWriter.PointOf(string)"/>) without a parse.
    /// True when the line's shape is one this reading answers with certainty; <paramref name="point"/> is then the answer (null: the
    /// line begins no code that carries a point). False: the parser must decide.</summary>
    internal static bool TryRead(string text, out CodeWriter.LinePoint? point)
    {
        point = null;
        int start = 0;
        while (start < text.Length && text[start] == ' ') start++;
        if (start == text.Length) return true;
        foreach (char c in text)
            if (c < ' ' || c is '$' or '@') return false;   // layout characters; interpolated and verbatim strings
        if (text.Contains("\"\"\"", StringComparison.Ordinal)) return false;   // a raw string

        if (text[start] is '{' or '}')
        {
            // The braces the writer's own Block and CloseBrace write, alone on their line: no code, no point.
            foreach (char c in text.AsSpan(start))
                if (c is not (' ' or '{' or '}')) return false;
            return true;
        }
        if (!IsIdentifierStart(text[start])) return false;

        int wordEnd = IdentifierEnd(text, start);
        var word = text.AsSpan(start, wordEnd - start);
        var rest = text.AsSpan(wordEnd);
        if (Reserved.Contains(word.ToString()))
        {
            // try, else, finally and do alone on their line head a block: the first statement inside it carries the point.
            if (word is "try" or "else" or "finally" or "do") return rest.IsWhiteSpace();
            if (word is "if" or "while" or "switch" or "lock" or "using") return ReadHeader(text, start, wordEnd, out point);
            if (word is "for") return ReadFor(text, start, wordEnd, out point);
            if (word is "return" or "throw" or "goto" or "break" or "continue") return ReadJump(text, start, out point);
            return false;
        }
        return ReadStatement(text, start, wordEnd, out point);
    }

    // An if, while, switch, lock or using header: the point runs from the keyword to the closing parenthesis.
    private static bool ReadHeader(string text, int start, int wordEnd, out CodeWriter.LinePoint? point)
    {
        point = null;
        int open = wordEnd;
        while (open < text.Length && text[open] == ' ') open++;
        if (open == text.Length || text[open] != '(') return false;
        int close = MatchClose(text, open);
        if (close < 0 || LambdaIn(text, start, close + 1)) return false;
        var condition = text.AsSpan(open + 1, close - open - 1).Trim();
        if (condition.IsEmpty) return false;
        // A while on the constant `true` carries no point of its own (the loop's first statement's is the line's): the parser decides.
        if (text.AsSpan(start, wordEnd - start) is "while" && condition is "true") return false;
        point = new CodeWriter.LinePoint(start, close + 1, null);
        return true;
    }

    // A for statement: the point is its declaration or first initializer, which runs from the parenthesis to the first semicolon.
    private static bool ReadFor(string text, int start, int wordEnd, out CodeWriter.LinePoint? point)
    {
        point = null;
        int open = wordEnd;
        while (open < text.Length && text[open] == ' ') open++;
        if (open == text.Length || text[open] != '(') return false;
        int close = MatchClose(text, open);
        if (close < 0 || LambdaIn(text, start, close + 1)) return false;
        int first = open + 1;
        while (first < close && text[first] == ' ') first++;
        int semicolon = FindStatementEnd(text, first, out bool comma);
        if (semicolon < 0 || semicolon > close || comma) return false;
        int end = semicolon - 1;
        while (end > first && text[end - 1] == ' ') end--;
        if (end <= first) return false;   // no initializer: the condition or the body carries the point, which the parser decides
        point = new CodeWriter.LinePoint(first, end, null);
        return true;
    }

    // A return, throw, goto, break or continue statement: the point is the statement, through its semicolon.
    private static bool ReadJump(string text, int start, out CodeWriter.LinePoint? point)
    {
        point = null;
        int end = FindStatementEnd(text, start, out _);
        if (end < 0 || LambdaIn(text, start, end)) return false;
        point = new CodeWriter.LinePoint(start, end, null);
        return true;
    }

    // A line that begins with a name: a local declaration (a type, a name, perhaps an initializer) or an expression statement (an
    // assignment, a call, an increment).
    private static bool ReadStatement(string text, int start, int wordEnd, out CodeWriter.LinePoint? point)
    {
        point = null;
        // The qualified name: Name, Name.Member, global::Name.Member.
        int at = wordEnd;
        while (at < text.Length)
        {
            if (text[at] == '.' && at + 1 < text.Length && IsIdentifierStart(text[at + 1])) at = IdentifierEnd(text, at + 1);
            else if (text[at] == ':' && at + 2 < text.Length && text[at + 1] == ':' && IsIdentifierStart(text[at + 2])) at = IdentifierEnd(text, at + 2);
            else break;
        }
        int next = at;
        while (next < text.Length && text[next] == ' ') next++;
        if (next == text.Length) return false;   // no semicolon: the parser decides

        if (next > at && IsIdentifierStart(text[next]))
        {
            // Name Name: a declaration. Its type is the qualified name; a generic, array, nullable or pointer type has a character the
            // reading does not accept between the two names, so none gets here.
            int nameEnd = IdentifierEnd(text, next);
            string name = text[next..nameEnd];
            if (Reserved.Contains(name)) return false;
            int after = nameEnd;
            while (after < text.Length && text[after] == ' ') after++;
            if (after == text.Length) return false;
            if (text[after] == ';') return true;   // `T name;` declares a local with no store: no point
            if (text[after] != '=' || (after + 1 < text.Length && text[after + 1] is '=' or '>')) return false;
            int end = FindStatementEnd(text, after + 1, out bool comma);
            if (end < 0 || comma || LambdaIn(text, start, end)) return false;
            var initializer = text.AsSpan(after + 1, end - 1 - (after + 1)).Trim();
            if (!IsLiteral(initializer, out bool known)) { if (!known) return false; point = new CodeWriter.LinePoint(start, end, null); return true; }
            point = new CodeWriter.LinePoint(start, end, [name]);
            return true;
        }

        // An expression statement: the name is followed by what continues an expression, never by what makes the line a label, a
        // generic or array or nullable or pointer declaration, or a comparison.
        char c = text[next];
        char after1 = next + 1 < text.Length ? text[next + 1] : '\0';
        bool continues = c switch
        {
            '(' => true,
            '=' => true,
            '[' => after1 is not (']' or ','),
            '+' => after1 is '+' or '=',
            '-' => after1 is '-' or '=',
            '*' or '/' or '%' => after1 == '=',
            _ => false,
        };
        if (!continues) return false;
        int stop = FindStatementEnd(text, next, out _);
        if (stop < 0 || LambdaIn(text, start, stop)) return false;
        point = new CodeWriter.LinePoint(start, stop, null);
        return true;
    }

    // A lambda, an anonymous method or a switch expression arm inside [start, end) takes a sequence point of its own in another method,
    // and the point ends before it: the parser decides where.
    private static bool LambdaIn(string text, int start, int end) =>
        text.AsSpan(start, end - start).Contains("=>", StringComparison.Ordinal)
        || text.AsSpan(start, end - start).Contains("delegate", StringComparison.Ordinal);

    // The index after the first semicolon at nesting depth 0, outside strings and characters, from `from`; -1 when the statement has
    // none, holds a brace or a comment before it, or a literal is not terminated. `comma` is set when a comma stands at depth 0 before it
    // (a declaration of several variables, or a generic's arguments: both left to the parser).
    private static int FindStatementEnd(string text, int from, out bool comma)
    {
        comma = false;
        int depth = 0;
        for (int i = from; i < text.Length; i++)
        {
            switch (text[i])
            {
                case '"' or '\'':
                    i = SkipLiteral(text, i);
                    if (i < 0) return -1;
                    break;
                case '(' or '[':
                    depth++;
                    break;
                case ')' or ']':
                    depth--;
                    break;
                case '{' or '}':
                    return -1;
                case '/' when i + 1 < text.Length && text[i + 1] is '/' or '*':
                    return -1;
                case ',' when depth == 0:
                    comma = true;
                    break;
                case ';' when depth == 0:
                    return i + 1;
            }
        }
        return -1;
    }

    // The index of the parenthesis that closes the one at `open`; -1 when none, or a brace or a comment comes first.
    private static int MatchClose(string text, int open)
    {
        int depth = 0;
        for (int i = open; i < text.Length; i++)
        {
            switch (text[i])
            {
                case '"' or '\'':
                    i = SkipLiteral(text, i);
                    if (i < 0) return -1;
                    break;
                case '(':
                    depth++;
                    break;
                case ')':
                    if (--depth == 0) return i;
                    break;
                case '{' or '}':
                    return -1;
                case '/' when i + 1 < text.Length && text[i + 1] is '/' or '*':
                    return -1;
            }
        }
        return -1;
    }

    // The index of the quote that ends the string or character literal that begins at `open`; -1 when it is not terminated.
    private static int SkipLiteral(string text, int open)
    {
        char quote = text[open];
        for (int i = open + 1; i < text.Length; i++)
        {
            if (text[i] == '\\') i++;
            else if (text[i] == quote) return i;
        }
        return -1;
    }

    /// <summary>Whether <paramref name="initializer"/> is a literal expression (or <c>default</c>), the kind of initializer whose store
    /// an optimized build drops when nothing reads the local. <paramref name="known"/> is false when the reading cannot tell (a number
    /// with a sign inside it); the parser decides.</summary>
    private static bool IsLiteral(ReadOnlySpan<char> initializer, out bool known)
    {
        known = true;
        if (initializer.IsEmpty) { known = false; return false; }
        if (initializer is "true" or "false" or "null" or "default") return true;
        char first = initializer[0];
        if (first is '"' or '\'')
        {
            int close = SkipLiteral(initializer.ToString(), 0);
            if (close < 0) { known = false; return false; }
            var tail = initializer[(close + 1)..];
            return tail.IsEmpty || (first == '"' && (tail is "u8" or "U8"));
        }
        if (char.IsAsciiDigit(first) || (first == '.' && initializer.Length > 1 && char.IsAsciiDigit(initializer[1])))
        {
            // 1e-3 is a literal, 1 - x is not: the parser tells them apart.
            if (initializer.IndexOfAny('+', '-') >= 0) { known = false; return false; }
            foreach (char c in initializer)
                if (!(char.IsAsciiLetterOrDigit(c) || c is '_' or '.')) return false;
            return true;
        }
        if (initializer.StartsWith("default(", StringComparison.Ordinal))
            return MatchClose(initializer.ToString(), 7) == initializer.Length - 1;
        return false;
    }

    /// <summary>Whether any of <paramref name="locals"/> may be read in <paramref name="text"/>, a statement's C# from the declaration of
    /// a constant local (<c>CodeWriter.Kept</c>). False only when every occurrence of every name, as a whole word, is the target of a
    /// plain assignment (<c>name = value</c>, the declaration itself being one): no occurrence reads the local, so no store of it is kept
    /// on the evaluation stack across a read, whatever the nesting. Any other occurrence (a member of another object, a compound
    /// assignment, an argument, an operand, a word inside a string) answers true, and the parser decides.</summary>
    internal static bool MayBeRead(string text, List<string> locals)
    {
        foreach (string local in locals)
        {
            for (int at = text.IndexOf(local, StringComparison.Ordinal); at >= 0; at = text.IndexOf(local, at + local.Length, StringComparison.Ordinal))
            {
                int end = at + local.Length;
                if (at > 0 && (IsIdentifierStart(text[at - 1]) || char.IsAsciiDigit(text[at - 1]))) continue;   // the end of another name
                if (at > 0 && text[at - 1] == '.') return true;   // a member of another object, whose name Roslyn also reads: the parser's
                if (end < text.Length && (IsIdentifierStart(text[end]) || char.IsAsciiDigit(text[end]))) continue;   // a longer name
                int next = end;
                while (next < text.Length && text[next] == ' ') next++;
                bool assigned = next < text.Length && text[next] == '=' && !(next + 1 < text.Length && text[next + 1] is '=' or '>');
                if (!assigned) return true;
            }
        }
        return false;
    }

    private static bool IsIdentifierStart(char c) => char.IsAsciiLetter(c) || c == '_';

    private static int IdentifierEnd(string text, int from)
    {
        int i = from;
        while (i < text.Length && (char.IsAsciiLetterOrDigit(text[i]) || text[i] == '_')) i++;
        return i;
    }
}
