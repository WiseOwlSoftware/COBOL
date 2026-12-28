// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

using WiseOwl.Cobol.Compiler.Binding.Bound.Rules;
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Values;

namespace WiseOwl.Cobol.Compiler.Oo;

/// <summary>
/// The one builder of <see cref="ActivationDescription"/>: the description of an operand
/// crossing a UNIVERSAL object-reference dispatch, built from its data description entry for both sides, the caller's
/// argument and RETURNING item (<c>UniversalInvokeBinder.OoBindUniversalInvoke</c>) and the method's formals and returning item
/// (<c>UniversalDispatchEmitter.CobolInvokeCase</c>), so the two descriptions a run-time relation compares were derived by the
/// same code. The relations themselves (§2023:9.3.6 match, §2023:14.8.2 / §2023:14.8.3 conformance) are
/// <see cref="ActivationMatch"/>, <see cref="ArgumentConformance"/> and <see cref="ReturningConformance"/>, in the runtime.
/// <para>It is no string compared for equality, which could not express
/// either relation: a group keyed like a <c>PIC X(n)</c> of its width would match one (§2023:9.3.6 3) e) says it does not), a
/// smaller formal group would not match a larger argument (§2023:14.8.2.2 SR1 admits it), a national, boolean or
/// numeric-edited operand would have no key at all and be refused at bind (COBOL0866), and an ACTIVE-CLASS formal would be keyed
/// by its containing class where §2023:9.3.6 3) d) 4. asks a question of the argument's run-time object.</para>
/// </summary>
public static class ActivationDescriptions
{
    /// <summary>The description of <paramref name="item"/> (<see cref="ItemDescriptions.Of"/>), an object reference's with the class facts of
    /// <paramref name="classes"/> when there is a class table.</summary>
    public static ActivationDescription? Of(DataItem item, OoClassTable? classes) =>
        ItemDescriptions.Of(item) is not { } described ? null
            : described.Shape is ActivationShape.ObjectReference ? OfObjectReference(item.Pic!.ObjectRef ?? ObjectRefDescriptor.Universal, classes)
            : described;

    /// <summary>The description of an object reference described with <paramref name="d"/>: a data item's, or SELF's, which has the ACTIVE-CLASS description of its class.</summary>
    internal static ActivationDescription OfObjectReference(ObjectRefDescriptor d, OoClassTable? classes)
    {
        var described = ItemDescriptions.OfObjectReference(d);
        if (classes is null) return described;
        // The class facts by identity (the externalized names): a description is
        // compared with one of another, separately compiled group, whose words are its own.
        var facts = ObjectReferenceFacts.DescribedOperand(classes, d);
        return described with
        {
            ObjectName = d.IsActiveClass || (facts.Name ?? d.Identity ?? d.Name) is not { } named ? null : CobolNames.Fold(named),
            ObjectClasses = Folded(facts.Classes),
            ObjectInterfaces = Folded(facts.Interfaces),
        };
    }

    /// <summary>The number of positions at which <paramref name="argument"/>, an item whose length is a run-time value, matches <paramref name="formal"/>
    /// (§2023:9.3.6 match rule 3), or null when it matches at none it can have or is no such item. A slice can; an item described with the DYNAMIC LENGTH or the ANY
    /// LENGTH clause has that clause whatever its length.</summary>
    public static int? MatchingLength(ActivationDescription argument, ActivationDescription formal, ConformanceClauses clauses) =>
        argument.PositionsAreMaximum && argument.Positions >= formal.Positions
        && ActivationMatch.MatchViolation(argument with { PositionsAreMaximum = false, Positions = formal.Positions }, formal, clauses) is null
            ? formal.Positions : null;

    /// <summary>The class facts of a description as it carries them: folded, as <see cref="ActivationDescription.ObjectName"/>
    /// is, so a rendered description spells one name one way.</summary>
    private static string[]? Folded(IReadOnlyList<string>? names) => names?.Select(CobolNames.Fold).ToArray();

    /// <summary>The description of a place an activation names, an argument or a RETURNING item: a reference-modified
    /// operand is the unique data item §2023:8.4.3.3.4 GR5 creates (<see cref="ItemDescriptions.OfReferenceModification"/>), any other place
    /// the item whose description it has (<see cref="ItemDescriptions.Of"/> of <see cref="Place.DescribedItem"/>: a level-66 alias has the
    /// renamed item's, §2023:13.18.45.4 GR1). Null for a place that describes no item and is not
    /// reference-modified.</summary>
    public static ActivationDescription? OfPlace(Place p, OoClassTable? classes) =>
        p is RefModPlace r ? ItemDescriptions.OfReferenceModification(r) : p.DescribedItem is { } item ? ActivationDescriptions.Of(item, classes) : null;

    /// <summary>The description of one call argument whose activated program is located by name at run time:
    /// what §2023:14.9.4.4 GR3d compares with the activated program's registered formal
    /// (<c>ArgumentConformance.CallArgumentViolation</c>). An identifier is described as the place it is
    /// (<see cref="OfPlace"/>), an address-identifier as the unique pointer item it creates (<see cref="OfAddress"/>;
    /// <paramref name="prototypeRestriction"/> is a program- or function-address-identifier's prototype's two restrictions), and a BY
    /// CONTENT / BY VALUE argument that has no storage as the sending VALUE §2023:14.8.2.3.3 rule 2 names
    /// (<see cref="OfValue"/>). Null for an omitted argument (§2023:14.9.4.4 GR11), which has nothing to describe.</summary>
    internal static ActivationDescription? OfCallArgument(BoundCallArg a, PrototypeSignatures.PrototypeRestriction? prototypeRestriction,
        OoClassTable? classes, EditionInfo edition)
    {
        if (a.Omitted) return null;
        // §2023:14.9.4.2 Format 2's boolean-expression-1: a boolean value (§2023:8.8.2), with the character image of its bits.
        if (a.ContentBool is not null) return Value(ActivationShape.Literal, ActivationCategory.Boolean, Table16Category.Boolean);
        if (a.Address is { } address) return OfAddress(address, prototypeRestriction);
        if (a.Place is { } p) return OfPlace(p, classes);
        return a.Value is { } v ? OfValue(v, edition) : null;
    }

    /// <summary>The description of a BY CONTENT / BY VALUE argument that has no storage, as the sending operand ISO
    /// §2023:14.8.2.3.3 rule 2 names, the one description the relation (<c>ArgumentConformance.CallArgumentViolation</c>) is
    /// asked of, at bind time (<c>ParameterConformance.ContentConformanceReason</c>) and at run time alike: a nonnumeric literal is its category's Table 16 row; a
    /// numeric literal the numeric row of its own digits (the binder binds every written one, BY VALUE included, as a
    /// <see cref="BoundNumericLiteral"/>, §2023:14.9.4.4 GR8, so a computed operand is never one: <c>(3)</c> is an expression);
    /// a figurative constant or an ALL literal an alphanumeric value of any category, ZERO also a numeric COMPUTE sender
    /// (§2023:8.8.1.1), and the §2023:14.9.25.3 SR5 / SR6 / SR7 senders read apart (SPACE; ZERO; an ALL literal of boolean
    /// characters); an
    /// intrinsic function its §2023:15.2 type's row, a numeric one a value a MOVE sends whose digits a plain-group formal takes; a
    /// counter register the integer row, sent the same way;
    /// an arithmetic expression a numeric value with no character image, which is no MOVE sender, of the
    /// noninteger row (it carries no compile-time integer guarantee); NULL a SET sender only. Null for a
    /// shape none of these names.</summary>
    public static ActivationDescription? OfValue(BoundOperand value, EditionInfo edition) => value switch
    {
        BoundPredefinedNull => new ActivationDescription { Shape = ActivationShape.PredefinedNull },
        // What §2023:14.9.25.3 SR5 / SR6 / SR7 and §2023:8.3.3.6.3 SR3 read of the sender: the one
        // reader MoveTable16.FigurativeSenderOf, so the run-time relation asks the rules the bound MOVE asks. --permissive accepts a move the
        // edition removed, when the program is compiled and when it runs.
        BoundFigurative or BoundAllLiteral => Value(ActivationShape.Literal,
            ActivationCategory.OfFigurative(MoveTable16.FigurativeSenderOf(value)
                | (edition.Permissive ? FigurativeSender.RemovedMovesAccepted : FigurativeSender.Other)), Table16Category.None),
        BoundStringLiteral s => Value(ActivationShape.Literal, CategoryName(s.Category), MoveTable16.SenderPosition(s).Heading),
        BoundNumericLiteral n => Value(ActivationShape.Literal, ActivationCategory.Numeric, MoveTable16.SenderPosition(n).Heading),
        BoundComputedOperand { Expr: BoundIntrinsicCall { ResultCategory: not PicCategory.Numeric } ic } character =>
            Value(ActivationShape.Literal, CategoryName(ic.ResultCategory), MoveTable16.SenderPosition(character).Heading),
        // A numeric function's value is a value a MOVE sends, not an arithmetic expression: §2023:15.4 puts the returned
        // value in "a temporary elementary data item", and a function-identifier is a MOVE sending operand (§2023:14.9.25.4 GR1: "identifier-1 ... is a function-identifier"), so §2023:14.8.2.2
        // rule 2's "the same as for a MOVE statement with the argument as the sending operand" admits it opposite a plain-group formal,
        // where its digits are what GR4's move stores (docs/conformance D-B4). It does not take the arithmetic expression's
        // shape: a group formal refuses it (an expression is no MOVE sender), and that would refuse legal source.
        // The value of FUNCTION LENGTH of a variable-length group is the same function lowered to a BoundBinary sum
        // (LengthBinder.VariableLengthGroupSum): BoundComputedOperand.FunctionValue says it is no arithmetic expression.
        BoundComputedOperand { IsNumericFunctionValue: true } function =>
            Value(ActivationShape.Literal, ActivationCategory.Numeric, MoveTable16.SenderPosition(function).Heading),
        // LINE-COUNTER, PAGE-COUNTER and LINAGE-COUNTER are identifiers that reference a "temporary unsigned integer data item"
        // (§2023:8.4.3.15.4 GR1, §2023:8.4.3.14.4 GR1): a MOVE sender of the integer row, never the arithmetic expression `(LINE-COUNTER)` is.
        BoundComputedOperand { CounterRegisterValue: true } register =>
            Value(ActivationShape.Literal, ActivationCategory.Numeric, MoveTable16.SenderPosition(register).Heading),
        BoundComputedOperand => Value(ActivationShape.Expression, ActivationCategory.Numeric, Table16Category.NumericNoninteger),
        _ => null,
    };

    private static ActivationDescription Value(ActivationShape shape, string category, Table16Category table16) =>
        new() { Shape = shape, Category = category, Table16 = table16 };

    /// <summary>The data item a literal argument is considered to be equivalent to "for the purpose of determining an exact match" (§2014:9.3.6, §2023:9.3.6). An alphanumeric, boolean or
    /// national literal is "a data item with no PICTURE clause and a VALUE clause that specifies that literal", to which §2023:13.16.3 SR9 (§2014:13.16.2 SR9) gives an elementary item's
    /// PICTURE clause of the length of the literal (<see cref="ImpliedPicture"/>). A numeric one is an item of usage DISPLAY whose picture has a '9' for each digit, the literal's sign
    /// and its decimal separator. The implied character-string is read by the analyzer that reads a written one, so the two describe one item alike. Null for a literal no picture describes.</summary>
    internal static ActivationDescription? OfLiteral(BoundCallArg argument, EditionContext edition)
    {
        string? picture = (argument.ContentBool, argument.Value) switch
        {
            (BoundBoolLiteral { Bits.Length: > 0 and var length }, _) => new ImpliedPicture(LiteralClass.Boolean, length).Text,
            (_, BoundStringLiteral { Value.Length: > 0 and var length } text) =>
                new ImpliedPicture(text.Category is PicCategory.National ? LiteralClass.National : LiteralClass.Alphanumeric, length).Text,
            (_, BoundNumericLiteral number) => NumericPicture(number.Text),
            _ => null,
        };
        if (picture is null) return null;
        using var probe = edition.Probing();   // a literal longer than a picture may be is described by none, which is no error of the source
        var item = PictureAnalyzer.Analyze(picture, Usage.Display, edition, "");
        return item.IsRecovery || item.Clause is not { } clause ? null : new ActivationDescription
        {
            Shape = ActivationShape.Elementary,
            Category = ItemCategory.CategoryName(item),
            Usage = UsageFamilies.Representation(item.Usage).ToString(),
            Clauses = ItemDescriptions.ClausesOf(null, item, clause.Key, ItemDescriptions.Invariant(item.Length)),
            ClausePhrases = ItemDescriptions.PhrasesOf(null, item, clause.Phrases(), aligned: false),
            Positions = item.Length,
        };

        static string? NumericPicture(string text)
        {
            string digits = text.TrimStart('+', '-');
            return digits.All(c => char.IsAsciiDigit(c) || c is '.')
                ? (text[0] is '+' or '-' ? "S" : "") + new string([.. digits.Select(c => c is '.' ? 'V' : '9')]) : null;   // a floating-point literal has no such picture
        }
    }

    /// <summary>The §2023:8.5.2 category name of a character-valued operand's <see cref="PicCategory"/>.</summary>
    private static string CategoryName(PicCategory c) => c switch
    {
        PicCategory.National => ActivationCategory.National,
        PicCategory.Boolean => ActivationCategory.Boolean,
        _ => ActivationCategory.Alphanumeric,
    };

    /// <summary>The description of a method's formal parameter: its item's, with the OPTIONAL phrase (§2023:9.3.6 match
    /// rules 1 and 3 b)) and the BY VALUE phrase (rule 3 a)). Null when the item has no crossing form.</summary>
    public static ActivationDescription? OfFormal(OoFormal formal, OoClassTable? classes) =>
        ActivationDescriptions.Of(formal.Item, classes) is { } d ? ItemDescriptions.With(d, formal.Optional, formal.ByValue) : null;

    /// <summary>The description of an address-identifier argument: §2023:8.4.3.11.4 GR1, "a unique data
    /// item of class pointer and category data-pointer", restricted to its operand's type when that is a
    /// strongly-typed group or a restricted data-pointer (GR2, <see cref="StrongTypeModel.AddressOfRestriction"/>),
    /// §2023:8.4.3.13.4 GR1 a program-address-identifier one of category program-pointer and §2023:8.4.3.12.4 GR1 a
    /// function-address-identifier one of category function-pointer, each restricted by its prototype (GR3). Described exactly as <see cref="ItemDescriptions.Of"/> describes a pointer item of the same restriction.
    /// <paramref name="prototypeRestriction"/> is that prototype's two restrictions, the TO
    /// phrase's name and the identity of the prototype's signature (<see cref="PrototypeSignatures.Identity(RestrictedPrototype)"/>), resolved by the invoking unit's
    /// prototype table, null when it names none. The unique item has no TYPE clause, so it carries no
    /// <see cref="ActivationDescription.PointerType"/>: passed BY REFERENCE (an INVOKE argument, §2023:14.9.23.3 SR9) it is
    /// of the type its USAGE clause states (docs/conformance D-RP1).</summary>
    internal static ActivationDescription OfAddress(BoundAddressOperand address, PrototypeSignatures.PrototypeRestriction? prototypeRestriction)
    {
        if (address.Data is { } data)
        {
            var type = StrongTypeModel.AddressOfRestriction(data.Item);
            return Pointer(ActivationCategory.DataPointer, ItemDescriptions.Restriction(type), ItemDescriptions.Restriction(type),
                ItemDescriptions.PointerPhrase(Usage.Pointer, ItemDescriptions.TypePhrase(type)));
        }
        // The restrictions are identities (the prototype's folded name, its signature class's); the
        // phrase a reader sees names the prototype the identifier wrote (§2023:8.4.3.13.4 GR3: "a program-pointer restricted to
        // program-prototype-name-1").
        return Pointer(address.Function is null ? ActivationCategory.ProgramPointer : ActivationCategory.FunctionPointer,
            prototypeRestriction?.Named ?? ActivationDescription.Unrestricted,
            prototypeRestriction?.Content ?? ActivationDescription.Unrestricted,
            ItemDescriptions.PointerPhrase(address.Usage,
                prototypeRestriction is not null && (address.Program?.Prototype ?? address.Function?.Prototype) is { } prototype ? "TO " + prototype : null));
    }

    private static ActivationDescription Pointer(string category, string clauses, string content, string phrase) => new()
    {
        Shape = ActivationShape.Elementary, Category = category, Usage = category, Clauses = clauses,
        ContentRestriction = content, ClausePhrases = [phrase],
    };
}
