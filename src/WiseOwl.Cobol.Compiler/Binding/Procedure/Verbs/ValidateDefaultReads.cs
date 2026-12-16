// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

/// <summary>How one reference a VALIDATE condition makes reads its data item (§2002:13.16.16.3 GR1): the item's content
/// (<see cref="Content"/>), or <see cref="Read"/>, a temporary that <see cref="Select"/> fills each time the reference is read with the default value
/// stage one established where GR1's circumstance holds, and with the content otherwise; <see cref="Refused"/> when the reference is one the binder
/// refused (reported).</summary>
internal readonly record struct ReferenceRead(Place? Read, IReadOnlyList<BoundStatement>? Select, bool Refused)
{
    /// <summary>The reference reads the item's content: no default value can differ from it.</summary>
    public static ReferenceRead Content => default;

    /// <summary>The reference was refused (reported where it was classified).</summary>
    public static ReferenceRead Refusal => new(null, null, Refused: true);

    /// <summary>The reference reads <paramref name="read"/>, which <paramref name="select"/> fills with the default where it is established and
    /// with the item's content otherwise.</summary>
    public static ReferenceRead Default(Place read, IReadOnlyList<BoundStatement> select) => new(read, select, Refused: false);
}

/// <summary>
/// ⛔ §2002:13.16.16.3 GR1 INSIDE A CONDITION THE VALIDATE STATEMENT EVALUATES: where a default value is established for an element of the operand,
/// "any subsequent reference to that data item during the execution of the current VALIDATE statement uses the default value rather than the
/// actual content of the item". A WHEN phrase of a content-validation entry (stage three) and an INVALID clause (stage four) are evaluated after
/// stage one, so each reference they make to such an element reads the default where GR1's circumstance holds for the occurrence it names, and the
/// content otherwise.
/// <para>The choice is made per simple condition, the one place the reference is read: a simple condition <c>c</c> whose references
/// <c>r1 … rn</c> can read a default becomes the evaluation <c>select(r1) … select(rn); c[ri := read(ri)]</c> (a
/// <see cref="BoundUdfEvaluated"/>), where <c>select(r)</c> fills <c>read(r)</c> with the default where <c>established(r)</c> holds and with
/// the content otherwise. Each simple condition evaluates its references' circumstances when it is itself evaluated, so a simple condition
/// an AND or OR does not reach evaluates none, and the condition grows by one selection per reference, never by a copy of the simple condition
/// per combination of circumstances. Each reference's circumstance is a property of the occurrence at that moment, which nothing changes
/// between the simple conditions of one condition, so selecting for each simple condition alone is the same as selecting for the whole.</para>
/// <para>A reference is substituted where the condition reads it as an operand: a relation's, class or sign condition's operand, an arithmetic
/// or boolean expression's term, an intrinsic function's argument, a condition-name's conditional variable. A reference a classifier answers
/// with a default that sits anywhere else (a subscript, a reference modifier's position, the argument of a function activated ahead of the test)
/// is answered as unreached, never read as content.</para>
/// </summary>
internal static class ValidateDefaultReads
{
    /// <summary><paramref name="condition"/> with each reference <paramref name="readOf"/> answers with a default read through it where its
    /// circumstance holds. Null when a reference was refused (reported by <paramref name="readOf"/>) or is one this rewrite cannot reach
    /// (<paramref name="unreached"/>, for the caller to report).</summary>
    public static BoundCondition? Substitute(BoundCondition condition, Func<Place, ReferenceRead> readOf, out Place? unreached)
    {
        unreached = null;
        var answers = new Dictionary<Place, ReferenceRead>(ReferenceEqualityComparer.Instance);
        return Rewrite(condition, Classify, ref unreached);

        ReferenceRead Classify(Place p)
        {
            if (!answers.TryGetValue(p, out var read)) answers[p] = read = readOf(p);
            return read;
        }
    }

    private static BoundCondition? Rewrite(BoundCondition c, Func<Place, ReferenceRead> readOf, ref Place? unreached)
    {
        switch (c)
        {
            case BoundLogical l:
                var operands = new List<BoundCondition>(l.Operands.Count);
                foreach (var operand in l.Operands)
                {
                    if (Rewrite(operand, readOf, ref unreached) is not { } rewritten) return null;
                    operands.Add(rewritten);
                }
                return l with { Operands = operands };
            case BoundNot n:
                return Rewrite(n.Operand, readOf, ref unreached) is { } inner ? n with { Operand = inner } : null;
            case BoundUdfEvaluated u:
                // The functions a later operand of AND or OR activates run ahead of it: their arguments are not operands of the condition.
                foreach (var activation in u.Activations)
                    foreach (var p in BoundReferences.Of(activation).Places)
                        if (!Reads(p, readOf, ref unreached)) return null;
                return Rewrite(u.Inner, readOf, ref unreached) is { } evaluated ? u with { Inner = evaluated } : null;
            default:
                return Simple(c, readOf, ref unreached);
        }
    }

    /// <summary>False when <paramref name="p"/>, a reference outside every operand position, is refused or reads a default (<paramref name="unreached"/>).</summary>
    private static bool Reads(Place p, Func<Place, ReferenceRead> readOf, ref Place? unreached)
    {
        var read = readOf(p);
        if (read.Refused) return false;
        if (read.Read is null) return true;
        unreached = p;
        return false;
    }

    /// <summary>One simple condition, reading each reference that can read a default through its selection, filled ahead of the test.</summary>
    private static BoundCondition? Simple(BoundCondition atom, Func<Place, ReferenceRead> readOf, ref Place? unreached)
    {
        // The references in operand positions (a condition-name's conditional variable among them, which the reference walk leaves out as an
        // implicit operand), then every other reference the simple condition makes: one of those that reads a default is unreached.
        var direct = new HashSet<Place>(ReferenceEqualityComparer.Instance);
        Map(atom, p => { direct.Add(p); return p; });
        var reads = new Dictionary<Place, Place>(ReferenceEqualityComparer.Instance);
        var select = new List<BoundStatement>();
        foreach (var p in direct)
        {
            var read = readOf(p);
            if (read.Refused) return null;
            if (read.Read is not { } selected) continue;
            reads[p] = selected;
            select.AddRange(read.Select!);
        }
        foreach (var p in BoundReferences.OfOperand(atom).Places)
            if (!direct.Contains(p) && !Reads(p, readOf, ref unreached)) return null;
        return reads.Count == 0 ? atom : new BoundUdfEvaluated(select, Map(atom, p => reads.GetValueOrDefault(p, p)));
    }

    /// <summary>The simple condition with <paramref name="f"/> applied to each reference in an operand position. A simple condition of another
    /// shape is returned unchanged: its references are then not operand positions, and <see cref="Simple"/> answers one that reads a default as
    /// unreached.</summary>
    private static BoundCondition Map(BoundCondition c, Func<Place, Place> f) => c switch
    {
        BoundRelational r => r with { Left = Map(r.Left, f), Right = Map(r.Right, f) },
        BoundRangeMembership r => r with { Left = Map(r.Left, f), Lo = Map(r.Lo, f), Hi = Map(r.Hi, f) },
        BoundCondition88 n => n with { Parent = f(n.Parent) },
        BoundSignCondition n => n with { Expr = Map(n.Expr, f) },
        BoundClassCondition n => n with { Operand = Map(n.Operand, f) },
        BoundUserClassCondition n => n with { Operand = Map(n.Operand, f) },
        BoundCodedSetClassCondition n => n with { Operand = Map(n.Operand, f) },
        BoundPictureConformance n => n with { Operand = new BoundFieldOperand(f(n.Operand.Place)) },
        BoundBooleanCondition n => n with { Expr = Map(n.Expr, f) },
        _ => c,
    };

    private static BoundOperand Map(BoundOperand o, Func<Place, Place> f) => o switch
    {
        BoundFieldOperand x => x with { Place = f(x.Place) },
        BoundComputedOperand x => x with { Expr = Map(x.Expr, f) },
        BoundBoolOperand x => x with { Expr = Map(x.Expr, f) },
        _ => o,
    };

    private static BoundExpr Map(BoundExpr e, Func<Place, Place> f) => e switch
    {
        BoundNumRef x => x with { Place = f(x.Place) },
        BoundBinary x => x with { Left = Map(x.Left, f), Right = Map(x.Right, f) },
        BoundNegate x => x with { Operand = Map(x.Operand, f) },
        BoundPower x => x with { Base = Map(x.Base, f), Exp = Map(x.Exp, f) },
        BoundIntrinsicCall x => Map(x, f),
        _ => e,
    };

    private static BoundIntrinsicCall Map(BoundIntrinsicCall call, Func<Place, Place> f) =>
        call with { Args = [.. call.Args.Select(a => Map(a, f))] };

    private static BoundBoolExpr Map(BoundBoolExpr e, Func<Place, Place> f) => e switch
    {
        BoundBoolRef x => x with { Place = f(x.Place) },
        BoundBoolBinary x => x with { Left = Map(x.Left, f), Right = Map(x.Right, f) },
        BoundBoolNot x => x with { Operand = Map(x.Operand, f) },
        BoundBoolCall x => x with { Call = Map(x.Call, f) },
        BoundBoolShift x => x with { Operand = Map(x.Operand, f), Count = Map(x.Count, f) },
        _ => e,
    };
}
