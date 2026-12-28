// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound.Rules;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;


/// <summary>What a VALIDATE statement asks of one element's content (§2023:14.9.50.4 GR6 a, c): the test of its format that its picture calls for, and
/// how a class condition of its CLASS clause reads it, whole or as characters. Nothing here reads the state of a compilation.</summary>
internal static class ValidateChecks
{
    /// <summary>Whether the item at <paramref name="p"/> is "of class alphabetic, alphanumeric, or national", the classes a CLASS clause may be
    /// written for (§2002:13.16.11.2 SR1, §2014:13.18.11.2 SR1, §2023:13.18.11.3 SR1) and so the classes this stage checks: the class lattice's
    /// answer read through its Table 2 class column (<see cref="ItemClass.TableTwoClass"/>), so a numeric-edited item is of class
    /// alphanumeric when its usage is display and of class national when its usage is national (§2002:8.5.2 Table 3; §2023:8.5.2.1 Table 2).
    /// A strongly-typed group's class is its type-name ("Both the class and the category of a strongly-typed group item are the type-name",
    /// §2023:8.5.2.1), where the lattice answers alphanumeric for a function argument alone. A variable-length group has none of the classes: "Unlike other
    /// group items, a variable-length group is not equivalent to an alphanumeric data item" (§2023:8.5.1.12.1).</summary>
    public static bool IsCharacterClass(Place p) => !StrongTypeModel.IsStrongGroup(p.Item) && !VariableLengthCompatibility.IsVariableLength(p.Item)
        && OperandClass.ClassOfPlace(p) is { } cls
        && ItemClass.TableTwoClass(cls) is Table2Class.Alphabetic or Table2Class.Alphanumeric or Table2Class.National;

    /// <summary>Whether a CLASS test reads the item at <paramref name="p"/> as itself: an item whose category every class test admits as
    /// identifier-1, of class alphabetic, alphanumeric or national and not numeric-edited. A numeric-edited item is of class alphanumeric or
    /// national (<see cref="IsCharacterClass"/>), but the class condition refuses ALPHABETIC, ALPHABETIC-LOWER, ALPHABETIC-UPPER, class-name-1
    /// and BOOLEAN over category numeric-edited (§2002:8.8.4.1.3.2 SR4 and SR5, §2014:8.8.4.1.3.2 SR4 and SR5, §2023:8.8.4.4.3 SR4 and SR5),
    /// while the CLASS clause checks "each character of the value of the data item" (§2002:13.16.11.3 GR3), so such an item is checked on its
    /// characters, as NUMERIC already reads them for every category but numeric (§2002:8.8.4.1.3.3 GR2a2).</summary>
    private static bool IsReadAsItself(Place p) => !StrongTypeModel.IsStrongGroup(p.Item)
        && OperandClass.ClassOfPlace(p) is Table2Class.Alphabetic or Table2Class.Alphanumeric or Table2Class.National;

    /// <summary>The view a CLASS test reads of an item of usage display or national (<see cref="IsReadAsItself"/>).</summary>
    public static ClassView ClassViewOf(Place p) => IsReadAsItself(p) ? ClassView.Item : ClassView.Characters;

    /// <summary>The place a CLASS test reads at <paramref name="at"/> through <paramref name="view"/>: the item, or a reference-modified view of its
    /// whole storage, which is of class and category alphanumeric, or national when the usage is national (§2002:8.4.2.3.3 GR6).</summary>
    public static Place ViewPlace(Place at, ClassView view) => view is ClassView.Characters ? new RefModPlace(at, new PositionConstant(1), null) : at;

    /// <summary>A class test bound over one subject, asked of another: the CLASS clause's test (<see cref="ValidationClauseBindings.ClassTestOf"/>)
    /// over an element of the operand, or over the default value stage one holds for it. A partial function over the open condition root: its
    /// arms are the three nodes <see cref="ValidationClauseScreen.ClassTest"/> binds, the only conditions <see cref="ValidationClauseBindings.RecordClassTest"/> holds.</summary>
    private static BoundCondition ClassTestOn(BoundCondition test, Place at) => test switch
    {
        BoundClassCondition c => c with { Operand = new BoundFieldOperand(at) },
        BoundUserClassCondition c => c with { Operand = new BoundFieldOperand(at) },
        BoundCodedSetClassCondition c => c with { Operand = new BoundFieldOperand(at) },
        _ => throw new InvalidOperationException($"a CLASS clause bound to {test.GetType().Name}, which is no class test"),
    };

    /// <summary>How a group's CLASS test applies to <paramref name="place"/>, a subordinate elementary item or a group below it (§2023:13.18.11.4 GR4:
    /// "General rules 2 and 3 are applied to each of its subordinate elementary items"; GR3 checks "each character of the value of the data item"
    /// as the class condition does). An item <see cref="IsReadAsItself"/> admits is tested as it is. Any other item whose usage is display or national
    /// (numeric, numeric-edited, boolean) is tested on its characters. An item of another usage holds no characters: the
    /// class condition admits it only for NUMERIC over a numeric item (§2023:8.8.4.4.3 SR3, SR8), whose test then reads the item itself
    /// (§2023:8.8.4.4.4 GR3n.1.b and c.), and every other test does not apply to it (D-VALIDATE-CLASS-NON-CHARACTER). Null when the test
    /// does not apply.</summary>
    public static ClassCheck? GroupClassCheck(BoundCondition test, Place place)
    {
        if (IsReadAsItself(place)) return new ClassCheck(test, ClassView.Item);
        if (ItemCategory.IsDisplayOrNationalUsage(place.Item)) return new ClassCheck(test, ClassView.Characters);
        return test is BoundClassCondition { ClassKind: ClassConditionModel.Numeric } && ItemCategory.IsElementaryNumericReference(place)
            ? new ClassCheck(test, ClassView.Item) : null;
    }

    /// <summary>What a CLASS test reads of the element it checks: the element itself, or its characters (a reference-modified view of its whole
    /// storage, §2023:8.4.3.3.4 GR5), never its value as a number.</summary>
    public enum ClassView { Item, Characters }

    /// <summary>One CLASS test of an element and the view of the element it reads (<see cref="GroupClassCheck"/>).</summary>
    public sealed record ClassCheck(BoundCondition Test, ClassView View);

    /// <summary>Stage three's checks of one element, built over a place: the element itself, or the default value stage one holds for it.
    /// <paramref name="Entries"/> are one kind, VALID or INVALID (<paramref name="Valid"/>; §2002:13.16.61.2 SR27). <paramref name="Activations"/> are
    /// the function activations the entries' WHEN conditions read, run once per check ahead of the entries (<see cref="ValidateBinder.BindWhen"/>).
    /// <paramref name="CheckRanges"/>: a THROUGH range that its collating sequence inverts can set EC-RANGE-INVALID (§2023:14.7.8 GR2), whose checking is the VALIDATE
    /// statement's (its guard).</summary>
    public sealed record ContentChecks(IReadOnlyList<ClassCheck> Classes, IReadOnlyList<(Condition88 Values, BoundCondition? When)> Entries,
        IReadOnlyList<BoundStatement> Activations, bool Valid, bool CheckRanges)
    {
        public bool IsEmpty => Classes.Count == 0 && Entries.Count == 0;

        /// <summary>True when the content at <paramref name="at"/> is valid on content, or null when there is no check. Each CLASS test holds
        /// (§2002:13.16.11.3 GR3). An entry whose WHEN condition is false is "as though ... omitted" (§2002:13.16.61.3 GR22); the value is in the
        /// union of the VALID entries' sets when any VALID entry applies (GR23), and in none of the INVALID entries' sets (GR24).</summary>
        public BoundCondition? On(Place at)
        {
            if (IsEmpty) return null;
            var all = new List<BoundCondition>(Classes.Select(c =>
                ClassTestOn(c.Test, ViewPlace(at, c.View))));
            if (Entries.Count > 0)
            {
                var members = new List<BoundCondition>();
                foreach (var (values, when) in Entries)
                {
                    BoundCondition member = new BoundCondition88(at, values, CheckRanges);
                    members.Add(when is null ? member : new BoundLogical(LogicalOperator.And, [when, member]));
                }
                BoundCondition inSet = members.Count == 1 ? members[0] : new BoundLogical(LogicalOperator.Or, members);
                BoundCondition entries;
                if (!Valid) entries = new BoundNot(inSet);
                else if (Entries.Any(e => e.When is null)) entries = inSet;
                else
                {
                    // Every VALID entry has a WHEN phrase: when none applies, no set of allowable values is defined.
                    var whens = Entries.Select(e => e.When!).ToList();
                    BoundCondition anyApplies = whens.Count == 1 ? whens[0] : new BoundLogical(LogicalOperator.Or, whens);
                    entries = new BoundLogical(LogicalOperator.Or, [new BoundNot(anyApplies), inSet]);
                }
                // The conditions above may ask a WHEN twice; the functions it activates run once, ahead of them all.
                all.Add(Activations.Count == 0 ? entries : new BoundPerEvaluation(Activations, entries));
            }
            return all.Count == 1 ? all[0] : new BoundLogical(LogicalOperator.And, all);
        }
    }

    /// <summary>Whether <paramref name="subject"/>'s entry follows <paramref name="named"/>'s within the subordinate items of
    /// <paramref name="operand"/> (§2002:14.8.46.3 GR10's exception): both are below it and the named item is defined first.</summary>
    public static bool Follows(DataItem subject, DataItem named, DataItem operand) =>
        IsWithin(named, operand) && IsWithin(subject, operand) && named.Uid.Number < subject.Uid.Number;

    /// <summary>Whether <paramref name="item"/> is <paramref name="group"/> or a data item subordinate to it (§2023:14.9.50.4 GR2). The item the CAPACITY phrase of an OCCURS clause
    /// defines is subordinate to no group: its place among the entries is for qualification alone (§2023:13.18.38.3 SR30; docs/conformance D-VALIDATE-CAPACITY).</summary>
    public static bool IsWithin(DataItem item, DataItem group)
    {
        if (item.CapacityOf is not null) return ReferenceEquals(item, group);
        for (DataItem? x = item; x is not null; x = x.Parent) if (ReferenceEquals(x, group)) return true;
        return false;
    }

    public static IEnumerable<DataItem> Elementaries(DataItem group) =>
        group.Children.Where(c => c.Renames is null).SelectMany(c => c.IsGroup ? Elementaries(c) : c.IsElementary ? [c] : Enumerable.Empty<DataItem>());

    /// <summary>Stage one's test for one elementary item (§2023:14.9.50.4 GR6 a: "compatibility with the PICTURE, SIGN, and USAGE clauses"): the content
    /// a numeric item holds is a number (the numeric class test, §2023:8.8.4.4.4 GR3n), an alphabetic item holds only letters and spaces (GR3 b) and a
    /// boolean item only 0 and 1 (GR3 e); an edited item's content, and that of an alphanumeric item with 'A' or '9' positions, is one its PICTURE
    /// admits (<see cref="BoundPictureConformance"/>, §2023:13.18.40.4 GR15, GR19). Null for an item every content suits.</summary>
    public static BoundCondition? FormatTest(Place place, DataItem item)
    {
        if (item.Pic is not { } pic) return null;
        if (PositionsOf(pic) is { } positions) return new BoundPictureConformance(new BoundFieldOperand(place), positions);
        if (ItemCategory.IsEditedCategory(pic)) return new BoundPictureConformance(new BoundFieldOperand(place), Positions: null);
        char? kind = pic.Category switch
        {
            PicCategory.Numeric when pic.IsClassNumeric => 'N',
            PicCategory.Boolean => 'B',
            PicCategory.Alphanumeric when pic.IsAlphabetic => 'A',
            _ => null,
        };
        return kind is { } k ? new BoundClassCondition(new BoundFieldOperand(place), k, Negated: false) : null;
    }

    /// <summary>The symbols of a PICTURE whose character positions are checked one by one, independently of each other (§2023:13.18.40.4 GR15): an
    /// alphanumeric-edited or national-edited picture, and an alphanumeric one with an 'A' or a '9' beside its other symbols (GR6 admits "a
    /// combination of symbols from the set 'A', 'X', and '9'", and GR14 NOTE 1 has the 'A' differ from the 'X' "within the execution of a VALIDATE
    /// statement"). Null for a picture all of one symbol, which a class test answers or every content suits, and for a numeric or numeric-edited one,
    /// whose positions depend on each other.</summary>
    public static string? PositionsOf(PicInfo pic) => pic switch
    {
        { IsCharacterEdited: true } => pic.EditMask,
        { Category: PicCategory.Alphanumeric, IsAlphabetic: false, Clause.CharacterString: { } symbols } when symbols.AsSpan().ContainsAny('A', '9') => symbols,
        _ => null,
    };
}
