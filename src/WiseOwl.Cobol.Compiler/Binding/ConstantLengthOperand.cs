// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Globalization;
using Antlr4.Runtime;
using WiseOwl.Cobol.Compiler.Binding.Bound.Rules;
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;

using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding;

using Core = CobolParserCore;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Compiler.Symbols;
/// <summary>The LENGTH OF / BYTE-LENGTH OF operand of a constant entry (ISO §2023:13.10.4 GR5/GR6, §2023:13.10.3 SR3/SR4/SR10/SR11/SR12;
/// one job of the constant-entry binder): the operand read, its subscripts screened, the item found wherever it
/// is described (later in the section, in a record not yet bound, in the REPORT SECTION) and measured as described. The entry's
/// declaration, order and cycles are <see cref="ConstantEntryBinder"/>'s, which constructs this reader. It reads the data
/// binder's description-demand machinery (the records bound ahead, the open descriptions, the description completed ahead),
/// whose home is the data binder's.</summary>
internal sealed class ConstantLengthOperand(DataBinder owner)
{
    /// <summary>The last length phrase read has no value because the description it measures is refused: that refusal is the one report.</summary>
    internal bool RestsOnRefusedDescription { get; private set; }

    /// <summary>The operands measured in a description still open, each with the scope it is written in: the item each names, a subordinate a
    /// TYPE or SAME AS clause supplies or a level-66 item, is declared only when that description is complete.</summary>
    private readonly List<(WrittenQualifiedName Name, Scope Scope)> _namedInOpenDescriptions = [];

    /// <summary>Record the reference each operand measured in an open description makes, once every data item it can name is declared.</summary>
    internal void RecordReferencesToOpenDescriptions()
    {
        foreach (var (name, scope) in _namedInOpenDescriptions) owner.Symbols.IdentifyDataName(name, scope, report: true);
        _namedInOpenDescriptions.Clear();
    }

    private T? OfRefusedDescription<T>() where T : class
    {
        RestsOnRefusedDescription = true;
        return null;
    }

    /// <summary>Is the token <paramref name="name"/> an integer constant-name: the shape §2023:13.10.3 SR2 admits where a format
    /// specifies an integer literal ("If constant-name-1 is an integer, …"; GR3 for the expression and length
    /// forms)?</summary>
    private bool IsIntegerConstant(IToken name) =>
        owner.Symbols.Identify(WrittenWord.Of(name), NameClasses.Constant, report: true)?.Symbol
            is { Category: PicCategory.Numeric, IntegerText: not null };

    /// <summary>The two length phrases of the constant entry, one binder: <b>AS LENGTH OF
    /// data-name-2</b> (§2023:13.10.4 GR6, the value of the §2023:15.50 LENGTH function: <see cref="ItemLength.Positions"/>, the
    /// §2023:15.50.4 RV1/r2/r3 fold the FUNCTION LENGTH binder reads) and <b>AS BYTE-LENGTH OF data-name-1</b> (GR5, the value
    /// of the §2023:15.14 BYTE-LENGTH function: <see cref="DataItemLayout.extension(DataItem).ByteWidth"/>, the fold FUNCTION BYTE-LENGTH reads for a
    /// fixed item). Both are maximum-allocation based, so each rule's occurs-depending-group exception ("the maximum
    /// size of the data item is used") holds by construction. Every syntax rule of §2023:13.10.3 names data-name-1 and
    /// data-name-2 together, so the two operands take the same screens: SR3 all subscripts shall be literals; §2023:8.4.2.3.3
    /// SR2/SR3/SR5 the subscript count against the item's OCCURS depth, through
    /// <see cref="SubscriptBinder.ScreenSubscriptArity"/>; SR10 no ANY LENGTH operand; SR12 no
    /// dynamic-length elementary item or variable-length group operand, through
    /// <see cref="VariableLengthCompatibility.DynamicLengthOrVariableLengthGroup"/>. The operand may be described after
    /// the entry (§2023:13.10.3 SR4 forbids only a length that depends on the constant): see
    /// <see cref="LengthOperandItem"/>.</summary>
    /// <param name="name">Constant-name-1, which the operand's length may not depend on.</param>
    /// <param name="isGlobal">Whether the entry has the GLOBAL phrase.</param>
    /// <param name="spec">The AS or FROM phrase as written, which the constant keeps.</param>
    /// <param name="dref">The data reference written after LENGTH OF or BYTE-LENGTH OF.</param>
    /// <param name="where">The entry as the message names it.</param>
    /// <param name="bytes">True for BYTE-LENGTH OF data-name-1 (GR5), false for LENGTH OF data-name-2 (GR6).</param>
    /// <param name="demanded">False when the section walk reached the entry; true when a reference needs its value.</param>
    /// <param name="waits">Set when the operand is described later and nothing needs the value yet.</param>
    internal ConstantDef? BindConstantLength(
        string name, bool isGlobal, string spec, Core.DataReferenceContext dref, string where, bool bytes,
        bool demanded, out bool waits)
    {
        using var atOperand = owner.Edition.At(dref);
        waits = false;
        RestsOnRefusedDescription = false;
        string? baseName = dref.cobolWord()?.GetText();
        if (baseName is null) return null;
        // The phrase and operand as §2023:13.10.2 names them, for every diagnostic below.
        string phrase = bytes ? "BYTE-LENGTH OF" : "LENGTH OF";
        string operand = bytes ? "data-name-1" : "data-name-2";
        string written = WrittenSource.Of(dref);
        // The one decomposition (ReferenceResolver.ReadWritten). Walking the suffix
        // list here and looking only at a suffix's own subscript part would leave a subscript hung off a qualification
        // (`CELL OF ROWX (3 2)`) neither SR3-checked nor counted, and a separately parsed refModPart dropped unread.
        var w = ReferenceResolver.ReadWritten(dref);
        if (w.IsReferenceModified)
        {
            owner.Edition.Error(DiagnosticArms.ConstantEntryRule.OperandDataNameDataNameNot, where, phrase, written, operand);
            return null;
        }
        var resolver = new ReferenceResolver(owner, site: null);
        int subscripts = 0;   // the subscripts as written: §2023:8.4.2.3.3 SR2/SR3/SR5's operand, screened below
        if (w.SubscriptGroup is { } sub)
        {
            if (SubscriptBinder.IsEmptyGroup(sub))
            {
                owner.Edition.Error(DiagnosticArms.EmptyParenthesesOnDataReference.ParenthesesNothingInsideThemFollowData, where, phrase,
                    written);
                return null;
            }
            // §2023:13.10.3 SR3: all subscripts of data-name-1 and data-name-2 shall be literals. (A subscript never
            // changes the length, every occurrence has the same description, so the tokens are only validated.)
            // A subscript is an integer position, and SR2 lets an INTEGER constant-name stand "anywhere that a format
            // specifies a literal of the class and category of constant-name-1" (GR1/GR3 make it that integer
            // literal) so `LENGTH OF E (KI)` with `01 KI CONSTANT AS 2` is a literal subscript (the
            // procedure-division twin is PositionBinder.ResolveSubscriptName's constant arm).
            // §2002:13.9.2 has no such rule (SR3 says only "Data-name-1 and data-name-2 may be qualified"): at 2002 the subscripts
            // are ordinary ones (§2002:8.4.1.2.2), read below by the one subscript reading, and the form screen does not apply
            // (DialectBehavior.ConstantLengthSubscriptsAreLiterals).
            var toks = new List<IToken>();
            WrittenListReader.CollectLeafTokens(sub, toks);
            // GROUPING-PAREN-ONLY beside the list's own ref_ parens: a nested paren inside the list is a group (no
            // FNARG_ paren can occur without a FUNCTION, which is no literal).
            if (LiteralSubscriptsRequired
                && toks.Any(t => t.Type is not (Core.INTEGERLIT or Core.REF_LPAREN or Core.REF_RPAREN
                    or Core.LPAREN or Core.RPAREN or Core.LIST_SEPARATOR or Core.COMMA)
                && !(WrittenListReader.IsNameToken(t) && IsIntegerConstant(t))))
            {
                owner.Edition.Error(DiagnosticArms.ConstantEntryRule.AllSubscriptsOperandLiterals, where, phrase);
                return null;
            }
            subscripts = resolver.Subscripts.SubscriptSegments(dref)?.Count ?? 0;
        }
        if (LengthOperandItem(resolver, dref, baseName, w.Qualifiers, name, phrase, written, where, demanded, out waits, out var supply)
            is not { } item)
            return null;
        // §2023:8.4.2.3.3 SR2/SR3/SR5: the subscripts against the item's dimensions, through the one screen every
        // procedure-division reference takes. §2023:13.10.3 SR3 above constrains only the form of a
        // subscript ("All subscripts of data-name-1 and data-name-2 shall be literals"); whether one may be
        // written at all, and how many, is §2023:8.4.2.3.3's, and a constant entry is not among SR5's seven
        // exemptions, so `CONSTANT AS LENGTH OF PLAIN (1)` over a non-table item is refused.
        // From 2014 the subscripts are literals (SR3), so they are only counted; at 2002 they are ordinary subscripts and the one
        // reading (names, index-names, association, arity) takes them.
        // A CAPACITY register takes no subscript at all (§2023:13.18.38.3 SR31).
        bool isRegister = owner.Demand.IsRegisterAhead(item);
        if (isRegister && resolver.RegisterLengthOperandRefused(dref, item, w.SubscriptGroup is not null)) return null;
        if (LiteralSubscriptsRequired || w.SubscriptGroup is null)
        {
            if (resolver.Subscripts.ScreenSubscriptArity(dref, supply ?? item, subscripts)) return null;
        }
        else if (resolver.Subscripts.ReadSubscripts(w, supply ?? item, out _) is { } unread)
        {
            // A Reported answer has its diagnostic. A Deferred one is a position this data-division resolver has no statement to
            // evaluate (a function-identifier, a decimal literal, a non-integer constant-name): §2002:8.4.1.2.2 writes the
            // subscript as an arithmetic expression with no literal rule, GR1b makes a non-integer value a run-time condition,
            // and the length never depends on the value (§2002:13.9.3 GR5/GR6), so it is accepted and only its count is read.
            if (unread.Outcome is not RefOutcome.Deferred) return null;
            // Every written name must still answer: an undefined one is reported here, inside a function argument too (nothing binds
            // a constant entry's subscript again, so no later pass would see it), and a constant-name must be numeric (§2002:8.8.1:
            // an arithmetic expression's operands reference numeric data items or are numeric literals; the procedure division
            // refuses the same subscript COBOL0844). The word after FUNCTION is the function's own name, not an operand.
            var written2 = new List<IToken>();
            WrittenListReader.CollectLeafTokens(w.SubscriptGroup, written2);
            // The category test holds the operands outside a function argument list; a name inside one is tested by the called
            // function's own argument rule (§2002:15.39.2 AR1 admits an alphanumeric argument for LENGTH, §2002:15.34.2 AR1
            // requires class numeric for INTEGER), and a function whose result is not numeric is no subscript operand
            // (§2002:8.8.1). `frames` is the paren nesting: a function's argument list (with the argument ordinal), a
            // reference-subscript list, or a grouping paren, which takes its enclosing frame's meaning.
            var frames = new Stack<SubscriptFrame>();
            var laterArguments = LaterArguments(w.SubscriptGroup);
            for (int i = 0; i < written2.Count; i++)
            {
                var t = written2[i];
                if (laterArguments.Contains(t)) frames.Push(frames.Pop().NextArgument());
                switch (t.Type)
                {
                    case Core.FNARG_LPAREN:
                        var enclosing = frames.Count != 0 ? frames.Peek().Function : null;
                        string? called = i >= 2 && written2[i - 2].Type is Core.FUNCTION ? CobolNames.UpperFold(written2[i - 1].Text) : null;
                        frames.Push(new SubscriptFrame(called, Own: true, TopLevel: enclosing is null));
                        if (called is not null && enclosing is null && FunctionResultIsNotNumeric(called))
                        {
                            owner.Edition.Error(DiagnosticArms.ConstantEntryRule.FunctionReturnsNonNumericValueSubscript, where, phrase,
                                written, called);
                            return null;
                        }
                        continue;
                    case Core.REF_LPAREN: frames.Push(new SubscriptFrame(null, Own: true)); continue;
                    case Core.LPAREN:
                        frames.Push(frames.Count != 0 ? frames.Peek() with { Own = false } : new SubscriptFrame(null, Own: false));
                        continue;
                    case Core.FNARG_RPAREN or Core.REF_RPAREN or Core.RPAREN: if (frames.Count != 0) frames.Pop(); continue;
                    case Core.LIST_SEPARATOR or Core.COMMA: continue;
                }
                string? function = frames.Count != 0 ? frames.Peek().Function : null;
                int argument = frames.Count != 0 ? frames.Peek().Argument : 0;
                bool topLevel = frames.Count != 0 && frames.Peek().TopLevel;
                if (!WrittenListReader.IsNameToken(t) || (i > 0 && written2[i - 1].Type is Core.FUNCTION)) continue;
                var head = new WrittenQualifiedName(t, []);
                bool qualifies = i > 0 && written2[i - 1].Type is Core.OF or Core.IN;   // a qualifier is part of the reference it qualifies
                if (owner.Symbols.IdentifyDataName(head, report: !qualifies).Count != 0
                    || resolver.Names.ResolveIndexName(head, t).Outcome is not IndexRefOutcome.NotAnIndexName)
                    continue;
                var constant = owner.Symbols.Identify(WrittenWord.Of(t), NameClasses.Constant, report: !qualifies)?.Symbol;
                if (constant is null)
                    owner.Edition.Error(DiagnosticArms.ConstantEntryRule.SubscriptNamesNoDataItemIndex, where, phrase, written, t.Text);
                else if (function is not null)
                {
                    if (IntrinsicFunctionNames.Named(function) is { } intrinsic
                        && IntrinsicArgumentRules.ConstantArgumentClause(intrinsic, argument, constant.Category, owner.Edition.Edition) is { } clause)
                        owner.Edition.Error(DiagnosticArms.ConstantEntryRule.ArgumentConstantNameNotClassFunction, where, phrase, written,
                            t.Text, function, clause);
                    else if (topLevel && constant.Category != PicCategory.Numeric && IntrinsicCatalog.TryGet(function, out var decided)
                        && decided.Result is IntrinsicResultRule.FollowsUniformArguments)
                        owner.Edition.Error(DiagnosticArms.ConstantEntryRule.FunctionNonNumericConstantNameReturns, where, phrase, written,
                            function, t.Text);
                    else continue;
                }
                else if (constant.Category != PicCategory.Numeric)
                    owner.Edition.Error(DiagnosticArms.ConstantEntryRule.SubscriptConstantNameNotNumericSubscript, where, phrase, written,
                        t.Text);
                else continue;
                return null;
            }
            if (resolver.Subscripts.ScreenSubscriptArity(dref, supply ?? item, subscripts)) return null;
        }
        // §2023:13.10.4 GR5/GR6 measure the item as described (its implied PICTURE, TYPE / SAME AS composition, group USAGE
        // and group SIGN applied) and the pipeline that applies them has not run yet: the operand's
        // description is completed now, by the same passes, before anything below reads it.
        // A level-66 item has none of its own: the item its RENAMES clause describes is measured (RenamedItem).
        if (item.Renames is { } renames)
        {
            if (RenamedItem(owner.Demand.OutlineOf(item), renames.FromOperand, renames.ThruOperand, baseName, name, phrase, written, where)
                is not { } renamed) return null;
            item = renamed;
        }
        if (!isRegister) owner.Demand.CompleteDescriptionAhead(item);
        // A description that was refused, or one that holds a refused entry, states no length to measure: that refusal is the report, and
        // the constant is a failed one, which no rule measures anything against.
        if (RecordTree.SelfAndDescendantsOf(item).Any(static d => d.Pic is { IsRecovery: true })) return OfRefusedDescription<ConstantDef>();
        if (item.IsAnyLength)
        {
            owner.Edition.Error(DiagnosticArms.ConstantEntryRule.OperandNotDescribedAnyLengthClause, where, phrase);
            return null;
        }
        // §2023:13.10.3 SR12: "Data-name-1 and data-name-2 shall not be dynamic-length elementary items or
        // variable-length groups", through the one screen of that pair, so a group made variable-length by a DYNAMIC LENGTH leaf and a DYNAMIC LENGTH operand itself are both
        // refused here, never measured as a fixed part or left to the GR6 "not computable" arm.
        if (VariableLengthCompatibility.DynamicLengthOrVariableLengthGroup(item, owner.Edition.Edition) is { } variableShape)
        {
            owner.Edition.Error(DiagnosticArms.ConstantEntryRule.OperandNotDynamicLengthElementaryItem, where, phrase, written,
                variableShape, operand);
            return null;
        }
        // §2023:13.10.4 GR6, "determined as specified in the LENGTH intrinsic function": the §2023:15.50.4 RV1/r2/r3 fold, the
        // one FUNCTION LENGTH takes (not DataItem.ImageWidth, which is not that fold).
        // §2023:13.10.4 GR5, "determined as specified in the BYTE-LENGTH intrinsic function": DataItem.ByteWidth, the one
        // FUNCTION BYTE-LENGTH folds a fixed item to (LengthBinder.BindLengthFold in bytes).
        // In 64 bits: a constant entry binds while the data division does, before the size limit screens the item it measures, so
        // an item past the limit has its true length here and is refused by CheckStorageLimitsPass.
        long width = bytes ? RecordLayout.ExactByteWidth(item) : ItemLength.ExactPositions(item);
        if (width <= 0)
        {
            // The description is complete (CompleteDescriptionAhead), so a zero width is an operand whose own
            // composition failed and was reported (an unresolved TYPE, a refused PICTURE): loud, never a wrong 0.
            owner.Edition.Error(bytes
                ? DiagnosticArms.ConstantEntryRule.LengthNotComputableDescriptionDescribesNo
                : DiagnosticArms.ConstantEntryRule.LengthNotComputableDescriptionDescribesNoData, where, written);
            return null;
        }
        string text = width.ToString(CultureInfo.InvariantCulture);
        return new ConstantDef(name, PicCategory.Numeric, text, text, isGlobal, text, spec, WrittenLiteral: null);
    }

    /// <summary>One paren of a constant entry's subscript list as <c>BindConstantLength</c> reads it: the function whose
    /// argument list it opens (null for a reference-subscript list), whether the paren is the frame's own (a grouping paren
    /// takes its enclosing frame's meaning and counts no separators), and the ordinal of the argument being read.</summary>
    private readonly record struct SubscriptFrame(string? Function, bool Own, int Argument = 0, bool TopLevel = false)
    {
        public SubscriptFrame NextArgument() => this with { Argument = Argument + 1 };
    }

    /// <summary>The first token of every argument after the first in the argument lists under <paramref name="group"/>.</summary>
    private static HashSet<IToken> LaterArguments(ParserRuleContext group)
    {
        var found = new HashSet<IToken>(ReferenceEqualityComparer.Instance);
        var open = new Stack<ParserRuleContext>([group]);
        while (open.TryPop(out var node))
        {
            if (node is Core.FunctionArgListContext list) found.UnionWith(list.functionArgument().Skip(1).Select(static argument => argument.Start));
            foreach (var child in node.children?.OfType<ParserRuleContext>() ?? []) open.Push(child);
        }
        return found;
    }

    /// <summary>Does <paramref name="function"/>, written as a subscript operand, return a non-numeric value (§2002:8.8.1: an
    /// arithmetic expression's operands are numeric)? The catalog's §15.x.1 result type decides: a string or boolean row is
    /// not numeric. A function whose type follows its arguments (MAX, MIN) is judged at its constant-name argument.</summary>
    private static bool FunctionResultIsNotNumeric(string function) =>
        IntrinsicCatalog.TryGet(function, out var sig)
        && sig.Result is IntrinsicResultRule.Fixed or IntrinsicResultRule.FollowsArgument1 or IntrinsicResultRule.FollowsConcatArguments
            or IntrinsicResultRule.FollowsDestinationFormat
        && sig.Type is IntrinsicType.Alphanumeric or IntrinsicType.National or IntrinsicType.Boolean;

    /// <summary>The data item a length phrase's operand names. No clause of §2023:13.10 orders a constant
    /// entry after the item it measures, and §2023:13.10.3 SR4 ("The length of data-name-1 or data-name-2 shall not be
    /// dependent, directly or indirectly, upon the value of constant-name-1") could not be broken if it had to, so
    /// the operand may be described later:
    /// <list type="bullet">
    /// <item>already bound and complete → it. An item whose description is still open (a group whose subordinates are
    /// being described, <see cref="DescriptionDemand.IsDescriptionOpen(DataItem)"/>) is measured only through its own description, which is what
    /// referenced this constant: the SR4 cycle.</item>
    /// <item>described later, entry reached in order → <paramref name="waits"/>: nothing needs the value yet.</item>
    /// <item>described later, value demanded now → its record is bound now, out of source order
    /// (<see cref="DescriptionDemand.BindLaterRecords"/>; the records keep their source order in the forest), then measured; or, when
    /// its record is the one being described, its own entry and subordinates are
    /// (<see cref="DescriptionDemand.BindLaterEntriesOfOpenRecord"/>; the walk attaches them at their position).</item>
    /// <item>being described by the entry whose own description demanded the constant → the SR4 cycle.</item>
    /// </list>
    /// <paramref name="supply"/> is set when the item is one written in an open description that a TYPE or SAME AS clause will copy: the
    /// subordinate the clause supplies, which stands under the tables of the subject and so decides the subscripts.</summary>
    private DataItem? LengthOperandItem(
        ReferenceResolver resolver, Core.DataReferenceContext dref, string baseName, IReadOnlyList<string> qualifiers, string constantName,
        string phrase, string written, string where, bool demanded, out bool waits, out DataItem? supply)
    {
        waits = false;
        supply = null;
        // A subordinate a TYPE or SAME AS clause supplies exists once its subject is composed:
        // `M OF V` with `01 V TYPE T.` names T's M, copied under V only when V's clause is expanded.
        var reference = WrittenQualifiedName.Of(dref);
        bool ambiguousRegister = false;
        DataItem? FindComposed()
        {
            if (reference is not { } named) return null;
            var data = resolver.Names.DataItemNamed(named) ?? (owner.Demand.ComposePendingSubjectsAhead() ? resolver.Names.DataItemNamed(named) : null);
            // data-name-3 of an OCCURS DYNAMIC table is a data item too (§2023:13.18.38.4 GR15), described by the table's entry.
            return owner.Demand.CapacityRegisterNamed(named, data, out ambiguousRegister) ?? data;
        }
        DataItem? item = FindComposed();
        if (item is null && owner.Symbols.Identify(dref, NameClasses.ReportEntry, report: true)?.Symbol
                is { } reportEntries)
            return ReportLengthOperand(reportEntries.Hits, baseName, phrase, written, where);
        // Any word of the reference may be described later: the data-name, or a qualifier whose TYPE or SAME AS clause
        // supplies a data-name its type declaration already declared (`M OF V` with `01 V TYPE T.` after the constant).
        // A qualified reference that reaches a container's GLOBAL item may also be answered by an entry of this element still to come, the
        // nearer of the two (§2023:8.4.6.2.1 GR1, GR3), so an item of a container is treated like no item found.
        string[] words = [baseName, .. qualifiers];
        bool unresolvedHere() => item is null || owner.IsDescribedInContainer(item);
        string? laterWord = unresolvedHere() ? words.FirstOrDefault(owner.Demand.IsDescribedLater) : null;
        if (laterWord is not null)
        {
            if (!demanded) { waits = true; return null; }
            // Both orders are asked (`|`, not `||`): a word may be declared in a record not yet begun AND later in the
            // record being described, and qualification picks among them once all are bound.
            bool bound = false;
            foreach (var word in words.Where(owner.Demand.IsDescribedLater))
                bound |= owner.Demand.BindLaterRecords(word) | owner.Demand.BindLaterEntriesOfOpenRecord(word);
            if (bound) item = FindComposed();
            // A level-66 item of the record being described, whose entry follows every other of the record.
            if (unresolvedHere() && owner.Demand.RenamesOfOpenRecord(baseName, qualifiers) is { } renames)
            {
                if (reference is { } alias) _namedInOpenDescriptions.Add((alias, owner.ActiveScope));
                var clause = renames.Clause;
                if (WrittenQualifiedName.Of(clause.dataReference(0)) is not { } from) return OfRefusedDescription<DataItem>();
                WrittenDataName? thru = null;
                if (clause.dataReference(1) is { } last)
                {
                    if (WrittenQualifiedName.Of(last) is not { } through) return OfRefusedDescription<DataItem>();
                    thru = OperandOf(through);
                }
                return RenamedItem(renames.Record, OperandOf(from), thru, baseName, constantName, phrase, written, where);
            }
            laterWord = unresolvedHere() ? words.FirstOrDefault(owner.Demand.IsDescribedLater) : null;
        }
        // A subordinate that a TYPE or SAME AS clause supplies from a description that is still open: the clause cannot copy it yet, and the
        // subordinate it will supply has the length of the one written there (§2023:13.18.57.4 GR1, §2023:13.18.49.4 GR1).
        if (unresolvedHere() && reference is { } supplied && owner.Demand.OutlinesWithOpenSource() is { Count: > 0 } outlines)
        {
            var found = outlines.Select(o => (Item: o.ItemNamed(OperandOf(supplied), out var place), Place: place)).Where(static f => f.Item is not null).ToList();
            if (found is [var one])
            {
                _namedInOpenDescriptions.Add((supplied, owner.ActiveScope));
                supply = one.Place;
                return one.Item;
            }
            if (item is null && outlines.Exists(static o => o.DependsOnOpenEntry))
            {
                owner.Edition.Error(DiagnosticArms.ConstantEntryRule.DescriptionNotCompleteWhereReferencesLength, where, phrase, written,
                    baseName, constantName);
                return null;
            }
        }
        if (item is not null && ambiguousRegister)
        {
            owner.Edition.Error(DiagnosticArms.ConstantEntryRule.NamesCapacityRegistersMoreThanOne, where, phrase, written, baseName);
            return null;
        }
        // A group an earlier constant bound ahead alone is completed before it is measured.
        if (item is not null) owner.Demand.CompletePreboundGroup(item);
        if ((item is not null && owner.Demand.IsDescriptionOpen(item)) || (item is null && owner.Demand.IsBeingDescribed(baseName)))
        {
            owner.Edition.Error(DiagnosticArms.ConstantEntryRule.DescriptionNotCompleteWhereReferencesLength, where, phrase, written,
                baseName, constantName);
            return null;
        }
        // Still described later: its entry is subordinate to an entry that has no item to measure it under.
        // The entry being described has one while its OCCURS bounds bind (BindTableBounds); before that, only a
        // PICTURE, VALUE or DYNAMIC LENGTH clause reads a constant, and none of them may describe a group (§2023:13.18.40.3
        // SR1, §2023:13.18.63.3 SR13, §2023:13.18.19.3 SR1), or the ancestor's own entry was refused. That entry's diagnostic
        // names the rule; this one says why the constant has no value.
        if (laterWord is not null)
        {
            owner.Edition.Error(DiagnosticArms.ConstantEntryRule.SubordinateEntryDescribesNoItemMeasure, where, phrase, written, laterWord,
                constantName);
            return null;
        }
        if (item is null)
        {
            owner.Edition.Error(DiagnosticArms.ConstantEntryRule.DataNameNotDefinedDataName, where, phrase, written);
            return null;
        }
        return item;
    }

    private static WrittenDataName OperandOf(WrittenQualifiedName name) => new(name.Name, name.QualifierWords);

    /// <summary>What a length phrase measures for the level-66 item <paramref name="name"/> of <paramref name="record"/>: without THROUGH the item
    /// <paramref name="from"/>, for "all of the data attributes of data-name-2 become the data attributes of data-name-1" (§2023:13.18.45.4 GR1);
    /// with it, the area through <paramref name="thru"/> (GR2). Each is measured from the entries it needs alone, and the length depends on the
    /// constant only when one of these does, which is reported here. Null then, and when a clause is refused, which is its own report.</summary>
    private DataItem? RenamedItem(RecordOutline record, WrittenDataName from, WrittenDataName? thru, string name, string constantName,
        string phrase, string written, string where)
    {
        if ((thru is { } last ? RenamedArea(record, name, from, last) : record.RenamesOperand(from)) is { } renamed) return renamed;
        if (!record.DependsOnOpenEntry) return OfRefusedDescription<DataItem>();
        owner.Edition.Error(DiagnosticArms.ConstantEntryRule.DescriptionNotCompleteWhereReferencesLength, where, phrase, written, name, constantName);
        return null;
    }

    /// <summary>"An alphanumeric group item" (§2023:13.18.45.4 GR2) over the area from <paramref name="from"/> through <paramref name="thru"/> of
    /// <paramref name="record"/>, so its length in character positions and in bytes is the area's; null when the area has none to state
    /// (<see cref="RecordOutline.BytesThrough"/>).</summary>
    private DataItem? RenamedArea(RecordOutline record, string name, WrittenDataName from, WrittenDataName thru) =>
        record.BytesThrough(from, thru) is not { } bytes ? null : new DataItem
        {
            Level = 66,
            CobolName = name,
            ClrName = CsNames.WordIdentifier(name),
            DeclaredAt = owner.Edition.Cursor,
            Pic = new PicInfo(PicCategory.Alphanumeric, Usage.Display, Length: RecordLayout.ItemSize(bytes), Digits: 0, Scale: 0, Signed: false),
        };

    /// <summary>A length phrase's operand that names a REPORT SECTION entry. §2023:13.10.3 SR11: "Data-name-1
    /// and data-name-2, if defined in the report section, shall reference elementary report items", so a report
    /// group (an entry with subordinates) is refused by that rule, and an elementary report item is measured as its
    /// printable item's description (§2023:15.50 / §2023:15.14 over its PICTURE). A report entry is not a <see cref="DataItem"/>
    /// <see cref="NameResolution.DataItemNamed"/> sees; the symbol table resolves it (<see cref="NameClass.ReportEntry"/>), and more than
    /// one candidate is §2023:8.4.2.2.3 SR1's ambiguity. The item's description is read from its entry
    /// (<see cref="DataBinder.DescribeReportItem"/>), never from the report walk, so it is measured the same
    /// wherever the constant is evaluated, before the REPORT SECTION binds, or in a group, or an entry, that the walk
    /// has not finished.</summary>
    private DataItem? ReportLengthOperand(
        IReadOnlyList<DataBinder.ReportEntryLocation> candidates, string baseName, string phrase, string written, string where)
    {
        if (candidates is not [var entry])
        {
            owner.Edition.Error(DiagnosticArms.ConstantEntryRule.NamesReportGroupDescriptionEntriesData, where, phrase, written, baseName,
                candidates.Count);
            return null;
        }
        if (!entry.IsElementary)
        {
            owner.Edition.Error(DiagnosticArms.ConstantEntryRule.ReportGroupDescriptionEntryReportSubordinate, where, phrase, written,
                baseName, entry.ReportWritten);
            return null;
        }
        var described = owner.DescribeReportItem(entry);
        PicInfo? pic;
        using (owner.Edition.At(entry.Entry)) pic = owner.ReportPrintablePicture(described, entry.ReportWritten, baseName);
        if (pic is null)
        {
            // No PICTURE written and none implied (§2023:13.15.3 SR12/SR14, reported at the entry by the report walk).
            owner.Edition.Error(DiagnosticArms.ConstantEntryRule.LengthNotComputableElementaryReportItem, where, written);
            return null;
        }
        // The item as the printable item is sized (§2023:13.18.14), what §2023:15.50 LENGTH and §2023:15.14 BYTE-LENGTH measure: its
        // PICTURE and its SIGN clause (a SEPARATE sign is a character position). JUSTIFIED and BLANK WHEN ZERO place
        // and blank characters but occupy none, so this item is not a copy of the description and carries neither;
        // the walk's printable item is built from the same DescribeReportItem / ReportPrintablePicture pair.
        return new DataItem
        {
            Level = DataBinder.ReportEntryLevel(entry.Entry),
            CobolName = baseName,
            ClrName = CsNames.WordIdentifier(baseName),
            DeclaredAt = owner.Edition.Cursor,
            Pic = pic,
            OwnSign = described.OwnSign,
        };
    }

    /// <summary>Whether every subscript of a LENGTH OF / BYTE-LENGTH OF operand shall be a literal: §2014:13.10.2 SR3 and
    /// §2023:13.10.3 SR3 say so, §2002:13.9.2 SR3 does not (<see cref="DialectBehavior.ConstantLengthSubscriptsAreLiterals"/>).</summary>
    private bool LiteralSubscriptsRequired =>
        DialectBehaviors.IsActive(DialectBehavior.ConstantLengthSubscriptsAreLiterals, owner.Edition.DialectLevel);
}
