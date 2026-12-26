// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound.Rules;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding;

using Core = CobolParserCore;

/// <summary>
/// ⛔ <b>WHAT A REFERENCE RESOLVER ASKS OF THE STATEMENT IT RESOLVES FOR</b> (docs/rearchitecture/DESIGN-architecture-review.md §8.3 (4)). A procedure-division reference can carry what only the
/// statement binder can bind: a function-bearing subscript or reference-modifier position (D18), the occurs-depending
/// length a reference modifier's pre-ops must not overtake (§2023:14.6.4 steps 6 then 7), the EC-BOUND-REF-MOD checking
/// state at a line, and the object of an object property or object view that no word spells (§2023:8.4.3.1.2 Format 7,
/// §2023:8.4.3.5). The resolver is a lower layer than the statement binder, so the dependency runs ONE way: the
/// statement binder implements this interface and hands itself to the resolver it constructs
/// (<c>new ReferenceResolver(data, site)</c>); a DATA-division resolver is constructed with none.
/// <para>It replaced five settable delegates the statement binder installed on the resolver and three of its parts
/// after construction, each separately nullable, so one resolver object was a data-division resolver until a binder
/// mutated it into a procedure one. The two are now two constructions, and the site cannot change under a resolver.</para>
/// </summary>
internal interface IStatementSite
{
    /// <summary>Bind a subscript or reference-modifier position the resolver's direct walk cannot read (the D18 route) and
    /// answer the §2023:15.4 temporary its value lands in, the store registered as a statement pre-op.
    /// <para>⚠ Binding happens at RESOLVE time, not at the drain. That is load-bearing for nesting: an inner segment's
    /// store must register before its consumer's — <c>W-E(FUNCTION INTEGER(W-F(FUNCTION INTEGER(2))))</c> — which only
    /// binding while the reference resolves gives.</para>
    /// <para>⛔ The POSITION is part of the question: §2023:13.18.38.3 SR7 lists "as a subscript" among
    /// the contexts an index-name may be referenced in and does not list a reference-modification position, so the two
    /// bind in different contexts.</para></summary>
    SegmentValue MaterializeSegment(Core.ArithmeticExpressionContext expression, SegmentPosition position, int line);

    /// <summary>Pin every OCCURS DEPENDING ON object <paramref name="inner"/>'s identification reads into a compiler temp at
    /// <paramref name="preOpMark"/> in the pending pre-ops, and answer the place reading the temps (§2023:14.6.4 steps 6
    /// then 7).</summary>
    Place FreezeOdoExtent(Place inner, int preOpMark, int line);

    /// <summary>True when checking for EC-BOUND-REF-MOD is enabled at <paramref name="line"/>, an exception-checking
    /// PERFORM's overlay included.</summary>
    bool RefModCheckingAt(int line);

    /// <summary>The receiver of an object property whose object no word spells (SELF, SUPER, an object view, a function,
    /// NULL): null having reported, or — under a <paramref name="probe"/> — null when the answer would need
    /// a side effect or a diagnostic.</summary>
    PropertyReceiver? BindPropertyObject(Core.PropertyObjectContext propertyObject, Core.CobolWordContext? superQualifier,
        bool probe);

    /// <summary>True when the word chain <paramref name="written"/>, the object of a property, is a function-identifier without the word
    /// FUNCTION (§2023:8.4.3.2.3 SR2): <paramref name="receiver"/> is then the answer of <see cref="BindPropertyObject"/>.</summary>
    bool TryBindPropertyFunction(WrittenReference written, bool probe, out PropertyReceiver? receiver);

    /// <summary>The object view (§2023:8.4.3.5) of an already resolved <paramref name="subject"/>, written as <paramref name="written"/>;
    /// <paramref name="subjectProperties"/> is the property-op mark from before the subject was resolved. Null having reported.</summary>
    Place? ApplyObjectView(Place subject, Core.ObjectViewContext view, WrittenReference written, int subjectProperties);

    /// <summary>The RETURNING item that describes the value of the user-defined function or the method <paramref name="activation"/>
    /// activates (a function-identifier with or without the word FUNCTION, §2023:8.4.3.2.4 GR1, or an inline method invocation,
    /// §2023:8.4.3.4.4 GR1b), read without binding or reporting anything; null for any other operand.</summary>
    DataItem? ProbeActivationResult(Antlr4.Runtime.ParserRuleContext activation);

    /// <summary>The intrinsic function <paramref name="reference"/> references, the word FUNCTION written or omitted (§2023:8.4.3.2.3 SR2),
    /// read without binding or reporting anything; null for a user-defined function and any other node.</summary>
    IntrinsicSig? ProbeIntrinsic(Antlr4.Runtime.ParserRuleContext reference);
}

/// <summary>The statement site's answer to <see cref="IStatementSite.MaterializeSegment"/>: the temporary, or none, and
/// whether none means the position's own operand is a DEFERRED shape (its expression came back unbuilt), so the
/// reference is deferred rather than refused.</summary>
internal readonly record struct SegmentValue(DataItem? Temp, bool Unbuilt);
