// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Runtime.Exceptions;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>
/// ⛔ THE ONE OWNER OF "CAN THIS EXCEPTION BE ENABLED" FOR A COMPILATION GROUP. Checking is off for every exception condition until something enables it
/// (§2023:14.6.13.1.1, §2014:14.6.12.1.1, §2002:14.5.12.1), and the standard has two ways:
/// <list type="bullet">
/// <item>the TURN directive (§2023:7.3.25.4 GR6; §2014:7.3.20.3 GR5; §2002:7.2.19.3 GR4), the only one at 2002 and 2014;</item>
/// <item>the WHEN phrase of an exception-checking PERFORM (2023): "an implicit TURN directive for exception-name-1 or exception-name-2 is assumed before the first
/// statement in imperative-statement-1" (§2023:14.9.28.4 GR14).</item>
/// </list>
/// The SIZE ERROR phrase enables checking for the arithmetic of its own statement alone (§2023:14.7.5) and is the statement's. The PROPAGATE directive decides where a raised
/// condition goes and enables none (§2023:7.3.21.4 GR2), and neither a USE statement nor a RAISING phrase enables one.
/// <para>The state of ONE statement is a <see cref="TurnState"/>: <see cref="Directives"/>, or inside an exception-checking PERFORM the state
/// <c>ExceptionPerformBinder</c> derives from it. A question about the GROUP is asked here and only here: <see cref="TurnState"/> has no such member, because the state that
/// holds the directives does not hold a PERFORM's implicit ones.</para>
/// </summary>
internal sealed class GroupChecking
{
    private readonly string[] _enabling;
    private readonly int _dialectLevel;
    private readonly Dictionary<CobolParserCore.StatementBlockContext, TurnState> _states = [];

    /// <param name="directives">The fold of the group's TURN directives.</param>
    /// <param name="whenNames">Every exception-name a WHEN phrase of an exception-checking PERFORM of the group names.</param>
    /// <param name="dialectLevel">The edition a hierarchy name expands in (<see cref="ExceptionCatalog.DirectiveCovers"/>).</param>
    public GroupChecking(TurnState directives, IEnumerable<string> whenNames, int dialectLevel)
    {
        Directives = directives;
        _dialectLevel = dialectLevel;
        _enabling = [.. directives.EnablingNames.Concat(whenNames).Distinct(StringComparer.Ordinal)];
        Reach = CanEnableAny ? ReachOf(CanEnable, any: true) : default;
    }

    /// <summary>The checking state the group's TURN directives leave at each line: the state of a statement outside every exception-checking PERFORM, and of a
    /// procedure division header, which stands in none.</summary>
    public TurnState Directives { get; }

    /// <summary>Whether anything in the group enables checking at all: the gate of the exception machinery, so a group that enables nothing carries none.</summary>
    public bool CanEnableAny => _enabling.Length > 0;

    /// <summary>Whether anything in the group enables checking for the level-3 name <paramref name="level3"/> at some statement.</summary>
    public bool CanEnable(string level3) => Array.Exists(_enabling, name => ExceptionCatalog.DirectiveCovers(name, level3, _dialectLevel));

    /// <summary>What the group can enable for the evaluation of an operand.</summary>
    public CheckingReach Reach { get; }

    /// <summary>The reach of an extent of the source in which <paramref name="enabled"/> says whether checking for a level-3 name is enabled.
    /// <paramref name="any"/> is true where something is enabled that no catalogued level-3 name answers for.</summary>
    internal static CheckingReach ReachOf(Func<string, bool> enabled, bool any)
    {
        bool odo = enabled("EC-BOUND-ODO");
        bool operand = ExceptionCatalog.Level3Rows.Any(row => !ExceptionCatalog.SizeErrorNames.Contains(row.Name) && enabled(row.Name));
        return new CheckingReach(
            OdoReference: odo,
            OperandBounds: odo || enabled("EC-BOUND-SUBSCRIPT") || enabled("EC-BOUND-REF-MOD"),
            Operand: operand,
            Function: any || operand || ExceptionCatalog.SizeErrorNames.Any(enabled),
            DataConversion: enabled("EC-DATA-CONVERSION"));
    }

    /// <summary>Record that the statements of <paramref name="phrase"/>, a phrase of an exception-checking PERFORM, are bound under <paramref name="state"/>.</summary>
    public void Record(CobolParserCore.StatementBlockContext phrase, TurnState state) => _states[phrase] = state;

    /// <summary>The state recorded for <paramref name="block"/>, or null for a block that is no phrase of an exception-checking PERFORM: it stands under the state of
    /// the text around it.</summary>
    public TurnState? StateOf(CobolParserCore.StatementBlockContext block) => _states.GetValueOrDefault(block);
}

/// <summary>The exception-names that the WHEN phrases of a text's exception-checking PERFORM statements name, each of which GR14's implicit TURN enables over
/// imperative-statement-1 (§2023:14.9.28.4 GR14). A name that is no exception-name is passed over here and refused where the statement is bound; an edition
/// without the statement refuses it whole. A phrase that names a file or an open mode enables the EC-I-O conditions of that file or of the files in that mode
/// (<see cref="TurnState.WithImplicitEnable"/>), so the group can enable EC-I-O.</summary>
internal sealed class WhenPhraseNames : IRuleWalkParticipant
{
    private readonly HashSet<string> _names = new(StringComparer.Ordinal);

    public IReadOnlyCollection<string> Names => _names;

    public void Register(FusedRuleWalk.RuleSetBuilder rules) => rules.On<CobolParserCore.PerformWhenPhraseContext>(when =>
    {
        if (when.performWhenModeList() is not null) _names.Add("EC-I-O");
        foreach (var operand in when.performWhenEcList()?.exceptionSelectionOperand() ?? [])
            if (ExceptionCatalog.TryGet(operand.cobolWord().GetText(), out var info)) _names.Add(info.Name);
        return true;   // imperative-statement-2 may hold another
    });
}
