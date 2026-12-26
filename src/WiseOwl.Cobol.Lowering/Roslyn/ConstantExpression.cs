// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Globalization;
using System.Numerics;
using System.Text;

namespace WiseOwl.Cobol.Lowering.Roslyn;

/// <summary>
/// The parsed form of a rendered runtime-call expression, for the compile-time fold (<see cref="ConstantFold"/>). The
/// grammar is exactly the subset the intrinsic renderer writes around a call whose arguments are constants: a numeric, string,
/// character, <c>true</c>, <c>false</c> or <c>null</c> literal, a negation, a cast to a numeric type, a (qualified) static call, a
/// (qualified) static member such as an enum value, a constructor call, a method or property of such a value, parentheses, an array creation and a collection expression. Anything else
/// (an identifier of the program, an operator, a lambda) is not a constant and the parse says so by throwing
/// <see cref="FoldDeclined"/>.
/// </summary>
internal abstract record ConstantNode
{
    /// <summary>A literal of a CLR type (<c>int</c>, <c>long</c>, <c>ulong</c>, <c>double</c>, <c>decimal</c>, <c>string</c>, <c>char</c>, <c>bool</c>) or null.</summary>
    internal sealed record Literal(object? Value) : ConstantNode;

    /// <summary>A qualified name that is not called: an enum value or a static field.</summary>
    internal sealed record Member(string[] Parts) : ConstantNode;

    /// <summary>One argument of a call, written positionally or by name (<c>unbounded: true</c>).</summary>
    internal sealed record Argument(string? Name, ConstantNode Value);

    /// <summary>A static call of a qualified method.</summary>
    internal sealed record Call(string[] Parts, Argument[] Arguments) : ConstantNode;

    /// <summary><c>new T(arguments)</c>.</summary>
    internal sealed record Construct(string[] TypeParts, Argument[] Arguments) : ConstantNode;

    /// <summary><c>target.Method(arguments)</c> on a value of a runtime type.</summary>
    internal sealed record InstanceCall(ConstantNode Target, string Name, Argument[] Arguments) : ConstantNode;

    /// <summary><c>target.Property</c> on a value of a runtime type.</summary>
    internal sealed record Property(ConstantNode Target, string Name) : ConstantNode;

    /// <summary><c>new T[] { items }</c>.</summary>
    internal sealed record NewArray(string[] ElementTypeParts, ConstantNode[] Items) : ConstantNode;

    /// <summary>A collection expression <c>[ items ]</c>, typed by the parameter it initializes.</summary>
    internal sealed record Collection(ConstantNode[] Items) : ConstantNode;

    /// <summary><c>(type) operand</c> over a numeric type.</summary>
    internal sealed record Cast(string[] TypeParts, ConstantNode Operand) : ConstantNode;

    /// <summary>A parenthesized expression: a value a member can follow.</summary>
    internal sealed record Parenthesis(ConstantNode Inner) : ConstantNode;

    /// <summary>The unary minus.</summary>
    internal sealed record Negate(ConstantNode Operand) : ConstantNode;
}

/// <summary>The fold gave up: the expression is not a constant the compiler can evaluate, or evaluating it would not be the run-time
/// call. Never an error; the call stays in the generated program.</summary>
internal sealed class FoldDeclined(string reason) : Exception(reason);

/// <summary>The recursive-descent parser of <see cref="ConstantNode"/>.</summary>
internal sealed class ConstantExpressionParser
{
    private static readonly HashSet<string> CastTypes =
    [
        "sbyte", "byte", "short", "ushort", "int", "uint", "long", "ulong", "char", "double", "float", "decimal", "Int128", "UInt128",
    ];

    private readonly string _text;
    private int _pos;

    private ConstantExpressionParser(string text) => _text = text;

    /// <summary>Parses <paramref name="text"/> as one expression; throws <see cref="FoldDeclined"/> when it is not in the grammar.</summary>
    public static ConstantNode Parse(string text)
    {
        var parser = new ConstantExpressionParser(text);
        var node = parser.Expression();
        parser.SkipSpace();
        if (parser._pos != text.Length) throw new FoldDeclined("trailing text");
        return node;
    }

    private char Peek => _pos < _text.Length ? _text[_pos] : '\0';

    private void SkipSpace()
    {
        while (_pos < _text.Length && char.IsWhiteSpace(_text[_pos])) _pos++;
    }

    private bool TryEat(char c)
    {
        SkipSpace();
        if (Peek != c) return false;
        _pos++;
        return true;
    }

    private void Expect(char c)
    {
        if (!TryEat(c)) throw new FoldDeclined($"expected '{c}'");
    }

    private ConstantNode Expression()
    {
        var node = Primary();
        // A member of the value just written: `(x).Abs()`, `f(y).DeviceText(false)`, `(x).Length`.
        while (node is ConstantNode.Call or ConstantNode.Construct or ConstantNode.InstanceCall or ConstantNode.Property or ConstantNode.Parenthesis)
        {
            SkipSpace();
            if (Peek != '.' || _pos + 1 >= _text.Length || !IsIdentifierStart(_text[_pos + 1])) break;
            _pos++;
            var parts = QualifiedParts();
            if (parts.Length != 1) throw new FoldDeclined("a qualified member of a value");
            SkipSpace();
            node = Peek == '(' ? new ConstantNode.InstanceCall(node, parts[0], Arguments()) : new ConstantNode.Property(node, parts[0]);
        }
        return node;
    }

    private ConstantNode Primary()
    {
        SkipSpace();
        char c = Peek;
        if (c == '-')
        {
            _pos++;
            return new ConstantNode.Negate(Expression());
        }
        if (c == '(') return Parenthesized();
        if (c == '[') return CollectionExpression();
        if (c == '"') return new ConstantNode.Literal(StringLiteral());
        if (c == '\'') return new ConstantNode.Literal(CharLiteral());
        if (char.IsAsciiDigit(c)) return new ConstantNode.Literal(Number());
        if (IsIdentifierStart(c)) return Name();
        throw new FoldDeclined("unsupported token");
    }

    private ConstantNode Parenthesized()
    {
        _pos++;   // (
        SkipSpace();
        // A cast: ( numeric-type ) operand, the operand beginning where a primary can.
        int save = _pos;
        if (IsIdentifierStart(Peek))
        {
            var parts = QualifiedParts();
            SkipSpace();
            if (Peek == ')' && parts.Length >= 1 && IsCastType(parts))
            {
                _pos++;
                SkipSpace();
                char n = Peek;
                if (n == '(' || n == '-' || char.IsAsciiDigit(n) || IsIdentifierStart(n))
                    return new ConstantNode.Cast(parts, Expression());
            }
        }
        _pos = save;
        var inner = Expression();
        Expect(')');
        return new ConstantNode.Parenthesis(inner);
    }

    private static bool IsCastType(string[] parts) => CastTypes.Contains(parts[^1]);

    private ConstantNode CollectionExpression()
    {
        _pos++;   // [
        var items = new List<ConstantNode>();
        SkipSpace();
        if (Peek != ']')
        {
            do items.Add(Expression()); while (TryEat(','));
        }
        Expect(']');
        return new ConstantNode.Collection([.. items]);
    }

    private ConstantNode Name()
    {
        var parts = QualifiedParts();
        if (parts.Length == 1)
        {
            switch (parts[0])
            {
                case "true": return new ConstantNode.Literal(true);
                case "false": return new ConstantNode.Literal(false);
                case "null": return new ConstantNode.Literal(null);
                case "new": return New();
            }
        }
        SkipSpace();
        if (Peek == '(') return new ConstantNode.Call(parts, Arguments());
        return new ConstantNode.Member(parts);
    }

    private ConstantNode New()
    {
        SkipSpace();
        if (!IsIdentifierStart(Peek)) throw new FoldDeclined("new without a type");
        var type = QualifiedParts();
        SkipSpace();
        if (Peek == '(') return new ConstantNode.Construct(type, Arguments());
        if (Peek == '[')
        {
            _pos++;
            Expect(']');
            Expect('{');
            var items = new List<ConstantNode>();
            SkipSpace();
            if (Peek != '}')
            {
                do items.Add(Expression()); while (TryEat(','));
            }
            Expect('}');
            return new ConstantNode.NewArray(type, [.. items]);
        }
        throw new FoldDeclined("unsupported new form");
    }

    private ConstantNode.Argument[] Arguments()
    {
        Expect('(');
        var args = new List<ConstantNode.Argument>();
        SkipSpace();
        if (Peek != ')')
        {
            do args.Add(Argument()); while (TryEat(','));
        }
        Expect(')');
        return [.. args];
    }

    /// <summary>One argument: an expression, or <c>name: expression</c> (a colon that is not half of <c>::</c>).</summary>
    private ConstantNode.Argument Argument()
    {
        SkipSpace();
        int save = _pos;
        if (IsIdentifierStart(Peek))
        {
            int s = _pos;
            while (_pos < _text.Length && IsIdentifierPart(_text[_pos])) _pos++;
            string word = _text[s.._pos];
            SkipSpace();
            if (Peek == ':' && !(_pos + 1 < _text.Length && _text[_pos + 1] == ':'))
            {
                _pos++;
                return new ConstantNode.Argument(word, Expression());
            }
        }
        _pos = save;
        return new ConstantNode.Argument(null, Expression());
    }

    /// <summary>An identifier chain <c>a.b.c</c>, a leading <c>global::</c> read as nothing.</summary>
    private string[] QualifiedParts()
    {
        var parts = new List<string>();
        while (true)
        {
            SkipSpace();
            int s = _pos;
            if (!IsIdentifierStart(Peek)) throw new FoldDeclined("identifier expected");
            while (_pos < _text.Length && IsIdentifierPart(_text[_pos])) _pos++;
            string word = _text[s.._pos];
            if (!(parts.Count == 0 && word == "global" && string.CompareOrdinal(_text, _pos, "::", 0, 2) == 0)) parts.Add(word);
            if (string.CompareOrdinal(_text, _pos, "::", 0, 2) == 0) { _pos += 2; continue; }
            if (Peek == '.' && _pos + 1 < _text.Length && IsIdentifierStart(_text[_pos + 1])) { _pos++; continue; }
            return [.. parts];
        }
    }

    private static bool IsIdentifierStart(char c) => char.IsAsciiLetter(c) || c == '_';

    private static bool IsIdentifierPart(char c) => char.IsAsciiLetterOrDigit(c) || c == '_';

    private object Number()
    {
        int s = _pos;
        bool hex = Peek == '0' && _pos + 1 < _text.Length && (_text[_pos + 1] is 'x' or 'X');
        if (hex)
        {
            _pos += 2;
            int h = _pos;
            while (_pos < _text.Length && char.IsAsciiHexDigit(_text[_pos])) _pos++;
            if (_pos == h) throw new FoldDeclined("empty hex literal");
            return Suffixed(BigInteger.Parse("0" + _text[h.._pos], NumberStyles.AllowHexSpecifier, CultureInfo.InvariantCulture), isReal: false, digits: null);
        }
        while (_pos < _text.Length && char.IsAsciiDigit(_text[_pos])) _pos++;
        bool real = false;
        if (Peek == '.' && _pos + 1 < _text.Length && char.IsAsciiDigit(_text[_pos + 1]))
        {
            real = true;
            _pos++;
            while (_pos < _text.Length && char.IsAsciiDigit(_text[_pos])) _pos++;
        }
        if (Peek is 'e' or 'E')
        {
            int save = _pos;
            _pos++;
            if (Peek is '+' or '-') _pos++;
            if (char.IsAsciiDigit(Peek))
            {
                real = true;
                while (_pos < _text.Length && char.IsAsciiDigit(_text[_pos])) _pos++;
            }
            else _pos = save;
        }
        string digits = _text[s.._pos];
        return real ? Suffixed(default, isReal: true, digits) : Suffixed(BigInteger.Parse(digits, CultureInfo.InvariantCulture), isReal: false, digits);
    }

    private object Suffixed(BigInteger integer, bool isReal, string? digits)
    {
        int s = _pos;
        while (_pos < _text.Length && _text[_pos] is 'l' or 'L' or 'u' or 'U' or 'd' or 'D' or 'f' or 'F' or 'm' or 'M') _pos++;
        string suffix = _text[s.._pos].ToUpperInvariant();
        if (_pos < _text.Length && IsIdentifierPart(_text[_pos])) throw new FoldDeclined("malformed literal");
        switch (suffix)
        {
            case "D": return double.Parse(digits ?? integer.ToString(CultureInfo.InvariantCulture), CultureInfo.InvariantCulture);
            case "F": return float.Parse(digits ?? integer.ToString(CultureInfo.InvariantCulture), CultureInfo.InvariantCulture);
            case "M": return decimal.Parse(digits ?? integer.ToString(CultureInfo.InvariantCulture), NumberStyles.Float, CultureInfo.InvariantCulture);
        }
        if (isReal)
        {
            if (suffix.Length != 0) throw new FoldDeclined("malformed literal");
            return double.Parse(digits!, CultureInfo.InvariantCulture);
        }
        switch (suffix)
        {
            case "":
                if (integer <= int.MaxValue) return (int)integer;
                if (integer <= uint.MaxValue) return (uint)integer;
                if (integer <= long.MaxValue) return (long)integer;
                if (integer <= ulong.MaxValue) return (ulong)integer;
                break;
            case "U":
                if (integer <= uint.MaxValue) return (uint)integer;
                if (integer <= ulong.MaxValue) return (ulong)integer;
                break;
            case "L":
                if (integer <= long.MaxValue) return (long)integer;
                if (integer <= ulong.MaxValue) return (ulong)integer;
                break;
            case "UL" or "LU":
                if (integer <= ulong.MaxValue) return (ulong)integer;
                break;
        }
        throw new FoldDeclined("literal out of range");
    }

    private string StringLiteral()
    {
        _pos++;   // opening quote
        var sb = new StringBuilder();
        while (true)
        {
            if (_pos >= _text.Length) throw new FoldDeclined("unterminated string");
            char c = _text[_pos++];
            if (c == '"') break;
            if (c == '\\') sb.Append(Escape()); else sb.Append(c);
        }
        if (_pos < _text.Length && IsIdentifierPart(_text[_pos])) throw new FoldDeclined("string literal suffix");
        return sb.ToString();
    }

    private char CharLiteral()
    {
        _pos++;   // opening apostrophe
        if (_pos >= _text.Length) throw new FoldDeclined("unterminated char");
        char c = _text[_pos++];
        if (c == '\\')
        {
            string e = Escape();
            if (e.Length != 1) throw new FoldDeclined("char escape past the basic plane");
            c = e[0];
        }
        if (_pos >= _text.Length || _text[_pos++] != '\'') throw new FoldDeclined("malformed char");
        return c;
    }

    /// <summary>One escape after a backslash: the letter escapes and <c>\u</c> / <c>\U</c> code points (the ones <see cref="CSharpLiteral"/>
    /// writes); a <c>\U</c> beyond the basic plane is the two UTF-16 units of its pair.</summary>
    private string Escape()
    {
        if (_pos >= _text.Length) throw new FoldDeclined("dangling escape");
        char e = _text[_pos++];
        switch (e)
        {
            case '\\': return "\\";
            case '"': return "\"";
            case '\'': return "'";
            case '0': return "\0";
            case 'a': return "\a";
            case 'b': return "\b";
            case 'f': return "\f";
            case 'n': return "\n";
            case 'r': return "\r";
            case 't': return "\t";
            case 'v': return "\v";
            case 'u': return ((char)Hex(4)).ToString();
            case 'U':
            {
                int cp = Hex(8);
                if (cp is < 0 or > 0x10FFFF || cp is >= 0xD800 and <= 0xDFFF) throw new FoldDeclined("invalid code point");
                return char.ConvertFromUtf32(cp);
            }
            default: throw new FoldDeclined("unsupported escape");
        }
    }

    private int Hex(int digits)
    {
        if (_pos + digits > _text.Length) throw new FoldDeclined("short escape");
        int v = int.Parse(_text.AsSpan(_pos, digits), NumberStyles.AllowHexSpecifier, CultureInfo.InvariantCulture);
        _pos += digits;
        return v;
    }
}
