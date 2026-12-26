// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Bound.Screens;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Runtime.Screens;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>
/// ACCEPT format 3 (ISO/IEC 1989:2023 §2023:14.9.1), DISPLAY format 2 (§2023:14.9.11) and SET format 6 (§2023:14.9.39) as emit-tree nodes
/// (docs/rearchitecture/DESIGN-screen-facility.md section 3.4). Each statement is one call of the screen record's engine (<see cref="ScreenSectionEmitter"/>), which
/// places the record, draws it and runs the field editor; what the statement itself writes is what the rules give the statement:
/// <list type="bullet">
/// <item>the operands of the AT phrase, each evaluated once, as the arguments of the call (line 1 and column 1 when the phrase does not write them);</item>
/// <item>for ACCEPT, the cursor locator read before the call (§2023:14.9.1.4 GR18), and the CRT status and the cursor locator stored after it, "prior to the execution of
/// any imperative statement associated with any ON EXCEPTION or NOT ON EXCEPTION clauses" (GR23);</item>
/// <item>the raise of one exception condition among those the outcome names and checking enables (§2023:14.6.13.1.1: "it is raised only if checking for that exception
/// condition is enabled"). The engine does not know what checking enables; the statement's enabled names are a constant of its call of
/// <c>ScreenStatement.Raised</c>. A statement with an ON EXCEPTION phrase sets the condition and the phrase takes it; one without runs the selection of
/// §2023:14.6.13.1.3 and §2023:14.6.13.1.4, where EC-DATA-INCOMPATIBLE, the one fatal condition of the six, ends the run unit unless a procedure resumes
/// (§2023:14.9.1.4 GR25 c 1);</item>
/// <item>the phrase: ON EXCEPTION when the ACCEPT "results in an unsuccessful completion, is terminated by a function key stroke, or causes an EC-SCREEN exception
/// condition to exist" (§2023:14.9.1.4 GR25) or the DISPLAY is unsuccessful (§2023:14.9.11.4 GR18, GR19), NOT ON EXCEPTION otherwise (GR24; GR17). The CRT status
/// decides the first two whatever checking says: a function key and status 8000 are no exception conditions.</item>
/// </list>
/// A GLOBAL screen record named in a contained program is the engine of the program that declares it (<c>ScreenScope.Depth</c>, §2023:13.18.27.4 GR2).
/// </summary>
internal sealed class ScreenStatementEmitter(EmitContext ctx, NumericRenderer num, NumericStoreEmitter numericStore, ConditionRaiseEmitter raises, CheckingScopeEmitter scopes, EcState ecState, IStatementSink statements)
{
    private static readonly PrimitiveType Int = new(Primitive.Int32);
    private static readonly PrimitiveType Long = new(Primitive.Int64);
    private static readonly PrimitiveType Bool = new(Primitive.Boolean);

    /// <summary>The conditions a DISPLAY screen statement can raise, each with the engine's flag for its event (§2023:14.9.11.4 GR13 to GR16, GR19; EC-SCREEN-IMP is
    /// the terminal that cannot show a screen, row I7 of the design).</summary>
    internal static readonly ImmutableArray<(string Ec, ScreenConditions Flag)> DisplayConditions =
    [
        ("EC-SCREEN-FIELD-OVERLAP", ScreenConditions.FieldOverlap), ("EC-SCREEN-ITEM-TRUNCATED", ScreenConditions.ItemTruncated),
        ("EC-SCREEN-LINE-NUMBER", ScreenConditions.LineNumber), ("EC-SCREEN-STARTING-COLUMN", ScreenConditions.StartingColumn),
        ("EC-SCREEN-IMP", ScreenConditions.Implementor),
    ];

    /// <summary>The conditions an ACCEPT screen statement can raise: DISPLAY's, EC-DATA-INCOMPATIBLE for inconsistent data that remains in a field
    /// (§2023:14.9.1.4 GR21), and EC-SIZE-TRUNCATION for a size error of the COMPUTE that transfers a numeric field (GR22 a and b; §2023:14.7.5).</summary>
    internal static readonly ImmutableArray<(string Ec, ScreenConditions Flag)> AcceptConditions =
        [.. DisplayConditions, ("EC-DATA-INCOMPATIBLE", ScreenConditions.DataIncompatible), (SizeTruncation, ScreenConditions.SizeTruncation)];

    /// <summary>The size error condition of a field's transfer. No phrase of the ACCEPT takes it: general rule 25 gives the ON EXCEPTION phrase an unsuccessful
    /// completion, a function key and the EC-SCREEN conditions, and a fatal condition goes to a conditional phrase only when "the rules for that statement indicate
    /// that the fatal exception condition is to be processed by the conditional phrase" (§2023:14.6.13.1.3 item 1).</summary>
    private const string SizeTruncation = "EC-SIZE-TRUNCATION";

    private TreeEmission Tree => ctx.RequiredTree("a screen statement");

    /// <summary>The engine of <paramref name="record"/>, in the program that declares it.</summary>
    private EmitExpr Engine(ScreenModel record) => Tree.Builder.Load(Tree.Places.ScreenEnginePlace(record.Ordinal, ctx.Data.Screens.Depth(record)));

    /// <summary>An operand of the AT phrase as the engine takes it: its value, or 1 when the phrase does not write it.</summary>
    private EmitExpr At(BoundOperand? operand) =>
        operand is null ? Tree.Builder.Constant(Long, 1L) : NumericRenderer.HostInt64Node(num.AsNum(operand, ReceiverContext.None));

    /// <summary>DISPLAY screen-name (§2023:14.9.11.4 GR13 to GR19).</summary>
    public ImmutableArray<EmitStmt> Emit(BoundDisplayScreen n)
    {
        var b = Tree.Builder;
        using var family = b.Family(EmitFamily.ScreenStatements);
        var outcome = b.NewLocal(ctx.Names.Next(NameStems.ScreenOutcome), RuntimeRefs.Types.ScreenOutcome);
        var call = b.Call(RuntimeRefs.CobolScreen.Display, Engine(n.Record), b.Constant(Int, n.Item.Index), At(n.Line), At(n.Column));
        return [b.LocalDecl(outcome, call), .. Outcome(b, outcome, DisplayConditions, n.OnException, n.NotOnException)];
    }

    /// <summary>ACCEPT screen-name (§2023:14.9.1.4 GR13 to GR25).</summary>
    public ImmutableArray<EmitStmt> Emit(BoundAcceptScreen n)
    {
        var b = Tree.Builder;
        using var family = b.Family(EmitFamily.ScreenStatements);
        var places = Tree.Places;
        var body = ImmutableArray.CreateBuilder<EmitStmt>();
        var outcome = b.NewLocal(ctx.Names.Next(NameStems.ScreenOutcome), RuntimeRefs.Types.ScreenOutcome);
        EmitExpr Read() => b.Load(b.LocalAt(outcome));
        // GR18 b): "the initial cursor position is that represented by the value of the cursor locator at the beginning of the execution of the ACCEPT screen statement"
        var locator = n.SpecialNames.Cursor switch
        {
            null => b.Constant(Long, 0L),
            { Item.IsGroup: true } group => b.Call(RuntimeRefs.ScreenStatement.CursorLocatorOf, null, places.GroupImage(group, transfer: true, "the cursor locator of ACCEPT screen,")),
            { } item => NumericRenderer.HostInt64Node(num.AsNum(new BoundFieldOperand(item), ReceiverContext.None)),
        };
        var accept = b.Call(RuntimeRefs.CobolScreen.Accept, Engine(n.Record), b.Constant(Int, n.Item.Index), At(n.Line), At(n.Column), locator);
        if (ecState.Active && ecState.Checks(SizeTruncation))
        {
            // GR22 a and b: the COMPUTE of a numeric field's transfer runs in the record's store, which is compiled outside every statement, as part of this statement;
            // the statement's EC-SIZE enablement reaches it at run time (§2023:14.7.5)
            body.Add(b.LocalDecl(outcome, b.Constant(RuntimeRefs.Types.ScreenOutcome, null)));
            body.AddRange(scopes.SizeCheckingScope(() => [b.Do(b.Store(b.LocalAt(outcome), accept))]));
        }
        else
            body.Add(b.LocalDecl(outcome, accept));
        // GR23 and §2023:9.2.3: the CRT status and the cursor locator are stored before any imperative statement of the two phrases runs
        if (n.SpecialNames.CrtStatus is { } status)
        {
            var value = b.Call(RuntimeRefs.ScreenOutcome.get_CrtStatus, Read());
            body.Add(b.Commented(status.Item.IsGroup ? places.WriteGroupValue(status, value, "the CRT status of ACCEPT screen into") : places.Write(status, value),
                "the CRT status (§2023:9.2.3)"));
        }
        if (n.SpecialNames.Cursor is { } cursor)
        {
            ImmutableArray<EmitStmt> store = cursor.Item.IsGroup
                ? [places.WriteGroupValue(cursor, b.Call(RuntimeRefs.ScreenStatement.CursorLocatorText, null, Read()), "the cursor locator of ACCEPT screen into")]
                : numericStore.StoreArith(cursor, new NumX(b.Call(RuntimeRefs.ScreenStatement.CursorLocator, null, Read()), 0), CobolRounding.Truncation);
            body.Add(b.Commented(b.If(b.Call(RuntimeRefs.ScreenStatement.StoresCursor, null, Read()), b.Block(store)),
                "the cursor locator: the line and column of the cursor when the ACCEPT terminates (§2023:14.9.1.4 GR23)"));
        }
        body.AddRange(Outcome(b, outcome, AcceptConditions, n.OnException, n.NotOnException));
        return body.ToImmutable();
    }

    /// <summary>SET screen-name ATTRIBUTE (§2023:14.9.39.4 GR11): one call for each attribute phrase, in the order written.</summary>
    public ImmutableArray<EmitStmt> Emit(BoundSetScreenAttribute n)
    {
        var b = Tree.Builder;
        using var family = b.Family(EmitFamily.ScreenStatements);
        var set = RuntimeRefs.CobolScreen.SetAttribute;
        return
        [
            .. n.Changes.Select(change => (EmitStmt)b.Do(b.Call(set, Engine(n.Record), b.Constant(Int, n.Item.Index),
                b.Constant(set.ParameterTypes[1], (int)change.Attribute), b.Constant(Bool, change.On)))),
        ];
    }

    /// <summary>What follows the engine's call: the raise of the one condition that exists, then the phrase the outcome selects.</summary>
    private ImmutableArray<EmitStmt> Outcome(EmitBuilder b, Local outcome, ImmutableArray<(string Ec, ScreenConditions Flag)> conditions,
        IReadOnlyList<BoundStatement>? onException, IReadOnlyList<BoundStatement>? notOnException)
    {
        var result = ImmutableArray.CreateBuilder<EmitStmt>();
        var enabled = ecState.Active ? conditions.Where(condition => ecState.Checks(condition.Ec)).ToImmutableArray() : [];
        var enabledType = RuntimeRefs.ScreenStatement.Raised.ParameterTypes[1];
        EmitExpr Read() => b.Load(b.LocalAt(outcome));
        EmitExpr Mask(IEnumerable<(string Ec, ScreenConditions Flag)> names) =>
            b.Constant(enabledType, names.Aggregate(0, static (mask, condition) => mask | (int)condition.Flag));
        // The conditions the phrases answer: every enabled one but the size error, which no phrase takes.
        EmitExpr Exception() => b.Call(RuntimeRefs.ScreenStatement.IsException, null, Read(), Mask(enabled.Where(static condition => condition.Ec != SizeTruncation)));
        ImmutableArray<EmitStmt> Phrases() => ConditionalPhrase.Pair(b, statements, Exception(), onException, notOnException,
            new NotPhraseNodes(b.Unary(UnaryOp.Not, Exception()), ComplementsPhrase: true, Gate: null));
        if (enabled.Length == 0)
            return Phrases();
        // One condition is raised: the first the engine detected, when it is enabled (row U7 of the design). The ON EXCEPTION phrase takes it (§2023:14.6.13.1.3 1),
        // §2023:14.6.13.1.4 1)); without the phrase the WHEN phrase of an exception-checking PERFORM or a USE declarative is selected (§2023:14.9.1.4 GR25 b,
        // §2023:14.9.11.4 GR18 b), and Table 13's fatality decides what follows when none applies (GR25 c).
        var raised = b.NewLocal(ctx.Names.Next(NameStems.ScreenOutcome), Int);
        result.Add(b.LocalDecl(raised, b.Call(RuntimeRefs.ScreenStatement.Raised, null, Read(), Mask(enabled))));
        var sections = enabled.Select(condition => b.Section([(int)condition.Flag], b.Block(onException is null || condition.Ec == SizeTruncation
            ? raises.RaiseCondition(condition.Ec, Why(condition.Flag))
            : raises.EmitConditionSet(condition.Ec, Why(condition.Flag))))).ToImmutableArray();
        result.Add(b.Switch(b.Load(b.LocalAt(raised)), sections));
        if (!enabled.Any(static condition => condition.Ec == SizeTruncation))
        {
            result.AddRange(Phrases());
            return result.ToImmutable();
        }
        // The size error ends the statement: no phrase takes it, so where a procedure resumes at the next statement neither phrase runs (§2023:14.6.13.1.3 item 1).
        result.Add(b.If(b.Binary(BinaryOp.NotEqual, b.Load(b.LocalAt(raised)), b.Constant(Int, (int)ScreenConditions.SizeTruncation)), b.Block(Phrases())));
        return result.ToImmutable();
    }

    /// <summary>The event that sets each condition to exist, with its rule.</summary>
    private static string Why(ScreenConditions condition) => condition switch
    {
        ScreenConditions.FieldOverlap => "two screen items of the statement overlap (§2023:14.9.1.4 GR22, §2023:14.9.11.4 GR13)",
        ScreenConditions.ItemTruncated => "a screen item does not fit between its starting column and the end of its line (§2023:13.18.14.4 GR19)",
        ScreenConditions.LineNumber => "a screen item's line is not a line of the terminal (§2023:13.18.35.4 GR14)",
        ScreenConditions.StartingColumn => "a screen item's starting column is not a column of the terminal (§2023:13.18.14.4 GR19)",
        ScreenConditions.Implementor => "the terminal cannot run the screen statement (implementor-defined, §2023:9.2.3 status 9xxx)",
        ScreenConditions.DataIncompatible => "inconsistent data remains in a screen item (§2023:14.9.1.4 GR21)",
        ScreenConditions.SizeTruncation => "the value of a numeric screen item is further from zero than its receiving item permits (§2023:14.9.1.4 GR22, §2023:14.7.5)",
        _ => throw new ArgumentOutOfRangeException(nameof(condition), condition, "no single screen condition"),
    };
}
