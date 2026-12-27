// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Oo;
using WiseOwl.Cobol.Editions;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

using CobolPassMode = WiseOwl.Cobol.Runtime.Control.CobolPassMode;

/// <summary>What the typed invocation answers of one argument and its formal parameter, asked of the run-time relations over their descriptions: whether
/// it conforms (ISO §2023:14.8.2) and whether and how it matches (§2023:9.3.6), there and in a method of another signature.</summary>
internal sealed class InvocationArgumentVerdicts(BinderContext ctx, StatementBindContext host)
{
    /// <summary>The typed lane's verdict on one by reference argument: the universal switch's relations over the
    /// same descriptions, read at compile time because a typed receiver's descriptions are
    /// all static. Two answers, under two different rules:
    /// <list type="bullet">
    /// <item><b>Legality</b> (<see cref="ArgumentVerdict.Refusal"/>): §2023:14.9.23.3 SR5c with §2023:14.8.1 asks §2023:14.8.2's
    /// CONFORMANCE of a typed receiver's argument at compile time, and that syntax rule alone decides whether the source is legal.
    /// When the pair matches, the residue §2023:9.3.6 rule 3 did not already prove (<see cref="WiseOwl.Cobol.Runtime.Control.ArgumentConformance.ParameterViolation"/>,
    /// without GR7 c)'s universal-only ANY LENGTH ban); when it does not, <see cref="WiseOwl.Cobol.Runtime.Control.ArgumentConformance.NonMatchingParameterViolation"/>:
    /// an elementary pair's rules are the match's identities, a pair with a group on either side takes §2023:14.8.2.2.</item>
    /// <item><b>Resolution</b> (<see cref="ArgumentVerdict.NoMatch"/>): §2023:14.9.23.4 GR7b locates the method for every INVOKE
    /// by §2023:9.3.6 at run time (<see cref="WiseOwl.Cobol.Runtime.Control.ActivationMatch.MatchViolation"/>). A conforming argument that does not match, an
    /// alphanumeric group opposite an elementary alphanumeric formal, which §2023:14.8.2.2 rule 1 admits and match rule 3 e)'s
    /// clause identity does not, is legal source whose execution raises EC-OO-METHOD (§2023:9.3.6 6)) when
    /// no other method of the name that the search inspects matches (<see cref="MethodSearchBinder.OoBindSearchedInvoke"/>), as the universal
    /// switch answers the same pair at run time.</item>
    /// </list>
    /// An ACTIVE-CLASS formal's 3 d) 4./5. is a condition on the invocation, answered statically by §2023:14.8.2.3.2 rule 4 with
    /// <paramref name="invokedWith"/> (<see cref="OoConformance.ActiveClassFormalMismatch"/>), where the universal switch asks it of
    /// the run-time object. An operand with no crossing form (a group with no character image, carrier or leaf vector) is refused
    /// with the Tier-C reason, as the universal lane refuses it.</summary>
    internal static ArgumentVerdict ByReferenceArgumentVerdict(Place argument, OoFormal formal, OoClassTable? classes,
        ObjectRefDescriptor invokedWith, string setRules, EditionInfo edition, WiseOwl.Cobol.Runtime.Control.ConformanceClauses clauses)
    {
        if (ItemDescriptions.EitherRefused(argument.Item, formal.Item)) return default;
        if (ActivationDescriptions.OfPlace(argument, classes) is not { } a)
            return ArgumentVerdict.Refused(ItemDescriptions.NoDescriptionReason(argument.Item, "argument"));
        if (ActivationDescriptions.OfFormal(formal, classes) is not { } f)
            return ArgumentVerdict.Refused(ItemDescriptions.NoDescriptionReason(formal.Item, "formal parameter"));
        // COBOL-2002 binds the method by its name alone (§2002:9.3.5), so there is no match to ask: the typed lane's whole
        // question is §2002:14.7 conformance (§2002:14.8.22.2 SR5c), the one relation the universal switch asks at run time
        // (DialectBehavior.MethodResolutionBySignatureMatch).
        if (!WiseOwl.Cobol.Runtime.Control.DialectBehaviors.IsActive(WiseOwl.Cobol.Runtime.Control.DialectBehavior.MethodResolutionBySignatureMatch, edition.Year))
            return new ArgumentVerdict(formal.Item.Pic?.ObjectRef is { Kind: ObjectRefKind.ActiveClass } activeClass2002
                ? OoConformance.ActiveClassFormalMismatch(null, activeClass2002,
                    argument.Item.Pic?.ObjectRef ?? ObjectRefDescriptor.Universal, invokedWith, byReference: true, setRules, clauses)
                : WiseOwl.Cobol.Runtime.Control.ArgumentConformance.NameBoundParameterViolation(a, f),
                Untransferable(a, f, clauses) ?? OverOtherStorage(argument.Item, formal.Item, a, f));
        if (WiseOwl.Cobol.Runtime.Control.ActivationMatch.MatchViolation(a, f, clauses) is { } noMatch)
        {
            // SR5c's conformance decides legality: an elementary pair's rules are the identities the match compared, so its
            // non-match is the refusal; a pair with a group on either side takes §2023:14.8.2.2, which may admit it.
            // The match is asked whatever the legality: a refused pair compiles under --conformance-checking off, and the method
            // it names is still not located (§2023:14.9.23.4 GR7b).
            // A slice whose length is a run-time value matches or not when the statement runs.
            int? length = ActivationDescriptions.MatchingLength(a, f, clauses);
            return new ArgumentVerdict(WiseOwl.Cobol.Runtime.Control.ArgumentConformance.NonMatchingParameterViolation(a, f, noMatch, clauses),
                length is null ? noMatch : null) { MatchingLength = length };
        }
        if (formal.Item.Pic?.ObjectRef is { Kind: ObjectRefKind.ActiveClass } activeClass)
            return ArgumentVerdict.Refused(OoConformance.ActiveClassFormalMismatch(null, activeClass,
                argument.Item.Pic?.ObjectRef ?? ObjectRefDescriptor.Universal, invokedWith, byReference: true,
                setRules, clauses));
        return ArgumentVerdict.Refused(WiseOwl.Cobol.Runtime.Control.ArgumentConformance.ParameterViolation(a, f, clauses));
    }

    /// <summary>The typed lane's verdict on one argument passed by content or by value: the two rules
    /// <see cref="ByReferenceArgumentVerdict"/> separates, for §2023:9.3.6 match rules 4 and 5. <b>Legality</b>: §2023:14.8.2.3.3 through
    /// the one activation entry the CALL and function lanes ask (<see cref="ParameterConformance.ContentConformanceReason"/>, which
    /// §2023:4.2.2's suboption governs). <b>Resolution</b>: rules 4 / 5 c) and d), the SET or MOVE validity
    /// (<see cref="WiseOwl.Cobol.Runtime.Control.ActivationMatch.ContentMatchViolation"/>), asked whatever the suboption says. The two differ:
    /// §2023:14.8.2.3.3 rule 2 a) reads a numeric formal as a COMPUTE receiver, rule 4 d) as a MOVE receiver, so a pair can conform and
    /// not match. COBOL-2002 binds by name (§2002:9.3.5) and asks no match.
    /// <para>An ACTIVE-CLASS formal's SET is the one the CONFORMANCE rule states (docs/conformance/3/D-ACTIVE-CLASS-MATCH.md). The class such a
    /// formal means is the invocation's, which the SET rules, read against the formal alone, do not know: they admit no only sender (§2023:14.9.39.3 SR14).
    /// §2023:14.8.2.3.3 names the receiving operand of the activating unit, "an object reference described with that object-class-name and the ONLY phrase" for a method
    /// invoked with one, so the match asks <see cref="OoConformance.ActiveClassFormalMismatch"/>, the relation the conformance asked. A pair it admits is an exact match (2 d) and e):
    /// the argument evaluates to an object of the class the method is invoked with, or to its factory object).</para>
    /// <para>An argument the source writes as a <paramref name="literal"/>, no figurative constant and no function's value the binder folded, is described for the exact match as the
    /// data item it is equivalent to (<see cref="ActivationDescriptions.OfLiteral"/>), and one the formal truncates matches in resolution step 5 alone (<see cref="LiteralTruncation"/>).</para></summary>
    internal ArgumentVerdict ContentArgumentVerdict(OoFormal formal, BoundCallArg argument, ObjectRefDescriptor? invokedWith = null, bool literal = false)
    {
        if (ItemDescriptions.EitherRefused(formal.Item, argument.Place?.Item)) return default;
        if (host.Params.ContentConformanceReason(formal.Item, argument, invokedWith) is { } refusal)
            return ArgumentVerdict.Refused(refusal);
        if (!WiseOwl.Cobol.Runtime.Control.DialectBehaviors.IsActive(WiseOwl.Cobol.Runtime.Control.DialectBehavior.MethodResolutionBySignatureMatch,
                ctx.Edition.DialectLevel))
            return new ArgumentVerdict(null, NameBoundUntransferable(formal, argument));
        if (ActivationDescriptions.OfCallArgument(argument, ctx.Symbols.Prototypes.RestrictionOf(argument.Address), host.OoClasses, ctx.Edition.Edition) is not { } a
            || ActivationDescriptions.OfFormal(formal, host.OoClasses) is not { } f) return default;
        var clauses = ConformanceChapter.Of(ctx.Edition.Edition);
        if (formal.Item.Pic?.ObjectRef is { Kind: ObjectRefKind.ActiveClass } activeClass && invokedWith is { } invocation
            && argument.Place?.DescribedItem?.Pic is { Category: PicCategory.ObjectReference } reference)
        {
            string? mismatch = OoConformance.ActiveClassFormalMismatch(host.OoClasses, activeClass, reference.ObjectRef ?? ObjectRefDescriptor.Universal,
                invocation, byReference: false, OoConformance.SetRules(ctx.Edition.Edition), clauses);
            return new ArgumentVerdict(null, mismatch is null ? null : $"{mismatch} (ISO {clauses.MethodMatch} GRL3.{(formal.ByValue ? '5' : '4')}c)", Exact: mismatch is null)
                { ByName = OfAnotherSignature(argument, formal.ByValue) };
        }
        var described = literal ? ActivationDescriptions.OfLiteral(argument, ctx.Edition) : a;
        var ofOtherKind = !host.MethodSearch.ResolvedByObject || ItemDescriptions.OfOtherKind(formal) is not { } other
                || WiseOwl.Cobol.Runtime.Control.ActivationMatch.ContentMatchViolation(a, other, clauses) is not null ? MethodMatch.None
            : DescribedAs(other) ? MethodMatch.Exact : MethodMatch.Match;
        return new ArgumentVerdict(null, WiseOwl.Cobol.Runtime.Control.ActivationMatch.ContentMatchViolation(a, f, clauses), DescribedAs(f), ofOtherKind)
            { Truncated = literal && LiteralTruncation.Truncates(argument, formal.Item), ByName = OfAnotherSignature(argument, formal.ByValue, literal) };

        bool DescribedAs(WiseOwl.Cobol.Runtime.Control.ActivationDescription parameter) => described is { } d && WiseOwl.Cobol.Runtime.Control.ActivationMatch.DescribedAlike(d, parameter, clauses);
    }

    /// <summary><see cref="Untransferable"/> for an argument that is not necessarily a data item, of a method COBOL-2002 binds by its name.</summary>
    private string? NameBoundUntransferable(OoFormal formal, BoundCallArg argument) =>
        ActivationDescriptions.OfCallArgument(argument, ctx.Symbols.Prototypes.RestrictionOf(argument.Address), host.OoClasses, ctx.Edition.Edition) is { } a
        && ActivationDescriptions.OfFormal(formal, host.OoClasses) is { } f ? Untransferable(a, f, ConformanceChapter.Of(ctx.Edition.Edition)) : null;

    /// <summary><see cref="Untransferable"/> for the returning item <paramref name="sending"/> of a method and the item <paramref name="receiving"/> of the statement that activates it.</summary>
    internal string? UntransferableReturning(DataItem sending, Place receiving) =>
        ActivationDescriptions.OfPlace(receiving, host.OoClasses) is { } r && ActivationDescriptions.Of(sending, host.OoClasses) is { } d
        && WiseOwl.Cobol.Runtime.Control.ActivationMatch.Untransferable(d, r, ConformanceChapter.Of(ctx.Edition.Edition)) is { } why
            ? $"no SET and no MOVE statement transfers the method's returning item ({d}) to the invocation's returning item ({r}): {why}" : null;

    /// <summary>Why no statement transfers an argument to a parameter at COBOL-2002, where a method is bound by its name (§2002:9.3.5) and no match is asked: one side is of class index, object or
    /// pointer and the other is not of that class, or a boolean argument meets a numeric parameter (<see cref="WiseOwl.Cobol.Runtime.Control.ActivationMatch.Untransferable"/>), so there is nothing the parameter could hold. The conformance
    /// rules refuse the pair, so it is met only when they are not checked (§2023:4.2.2); the statement then raises EC-OO-METHOD, as it does at the later editions, whose match refuses the
    /// pair (docs/conformance/3/D-NONCONFORMING-ACTIVATION.md). Null for every other pair.</summary>
    private static string? Untransferable(WiseOwl.Cobol.Runtime.Control.ActivationDescription argument, WiseOwl.Cobol.Runtime.Control.ActivationDescription formal, WiseOwl.Cobol.Runtime.Control.ConformanceClauses clauses) =>
        WiseOwl.Cobol.Runtime.Control.ActivationMatch.Untransferable(argument, formal, clauses) is { } why
            ? $"no SET and no MOVE statement transfers the argument ({argument}) to the formal parameter ({formal}): {why}" : null;

    /// <summary>Why a floating-point parameter cannot be laid over the storage of an argument passed by reference, or null: "the activated runtime element operates as if the formal parameter
    /// occupies the same storage area as the argument" (§2002:14.1.3 GR8), and the representation of a floating-point item is no other item's. The conformance rules ask the same USAGE
    /// clause, so this too is met only when they are not checked.</summary>
    private static string? OverOtherStorage(DataItem argument, DataItem formal, WiseOwl.Cobol.Runtime.Control.ActivationDescription a, WiseOwl.Cobol.Runtime.Control.ActivationDescription f) =>
        formal.Pic is { IsFloat: true } to && !(argument.Pic is { IsFloat: true } from && from.Usage == to.Usage)
            ? $"the formal parameter ({f}) is a floating-point item and the argument passed by reference ({a}) is not of its usage" : null;

    /// <summary>The verdict on an address-identifier whose conformance is decided already (<c>PtrBinder.AddressConformanceReason</c>), or suppressed by §2023:4.2.2's suboption: whether it matches its
    /// formal, as every other argument is asked (match rule 3 for one passed by reference, rules 4 and 5 for a sending one). The function of <c>ADDRESS OF FUNCTION identifier-1</c> is known when
    /// the statement runs, so the match is asked there (<see cref="WiseOwl.Cobol.Runtime.Control.ActivationMatch.RequireFunction"/>).</summary>
    internal ArgumentVerdict AddressArgumentVerdict(OoFormal formal, BoundCallArg argument)
    {
        bool byReference = argument.Mode is CobolPassMode.Reference;
        var verdict = new ArgumentVerdict(null, null, Exact: byReference || SameDescription(formal, argument)) { ByName = OfAnotherSignature(argument, formal.ByValue) };
        if (!WiseOwl.Cobol.Runtime.Control.DialectBehaviors.IsActive(WiseOwl.Cobol.Runtime.Control.DialectBehavior.MethodResolutionBySignatureMatch, ctx.Edition.DialectLevel))
            return verdict with { NoMatch = NameBoundUntransferable(formal, argument) };
        if (argument.Address is { LocatesFunctionAtRunTime: true } && !byReference && formal.Item.Pic?.Category is PicCategory.FunctionPointer
            || ActivationDescriptions.OfCallArgument(argument, ctx.Symbols.Prototypes.RestrictionOf(argument.Address), host.OoClasses, ctx.Edition.Edition) is not { } a
            || ActivationDescriptions.OfFormal(formal, host.OoClasses) is not { } f) return verdict;
        var clauses = ConformanceChapter.Of(ctx.Edition.Edition);
        return verdict with
        {
            NoMatch = byReference ? WiseOwl.Cobol.Runtime.Control.ActivationMatch.MatchViolation(a, f, clauses) : WiseOwl.Cobol.Runtime.Control.ActivationMatch.ContentMatchViolation(a, f, clauses),
        };
    }

    /// <summary><paramref name="argument"/>, passed by content or by value, for a method whose parameter this statement does not see (<see cref="BoundInvokeArg.ByName"/>), or null when the
    /// class of the object cannot have one. A <paramref name="literal"/> is described for the exact match as the data item it is equivalent to, and with the positions a parameter may truncate.</summary>
    internal ArgumentByName? OfAnotherSignature(BoundCallArg argument, bool byValue, bool literal = false) =>
        !host.MethodSearch.ResolvedByObject || ActivationDescriptions.OfCallArgument(argument, ctx.Symbols.Prototypes.RestrictionOf(argument.Address), host.OoClasses, ctx.Edition.Edition) is not { } description ? null
            : new(description, literal ? ActivationDescriptions.OfLiteral(argument, ctx.Edition) : description, literal ? LiteralTruncation.ShapeOf(argument) : null, argument,
                byValue ? CobolPassMode.Value : CobolPassMode.Content);

    /// <summary>Whether an argument passed by content or by value is an exact match of its formal (§2023:9.3.6, the three criteria after match
    /// rule 7): the same class and category, the same object reference description, or the same clauses (<see cref="WiseOwl.Cobol.Runtime.Control.ActivationMatch.DescribedAlike"/>).</summary>
    internal bool SameDescription(OoFormal formal, BoundCallArg argument) =>
        ActivationDescriptions.OfCallArgument(argument, ctx.Symbols.Prototypes.RestrictionOf(argument.Address), host.OoClasses, ctx.Edition.Edition) is { } a
        && ActivationDescriptions.OfFormal(formal, host.OoClasses) is { } f
        && WiseOwl.Cobol.Runtime.Control.ActivationMatch.DescribedAlike(a, f, ConformanceChapter.Of(ctx.Edition.Edition));

    /// <summary>The typed lane's two answers for one argument (<see cref="ByReferenceArgumentVerdict"/>,
    /// <see cref="ContentArgumentVerdict"/>), one per rule and each asked at its own time: <paramref name="Refusal"/>, the reason
    /// the source violates §2023:14.9.23.3 SR5c's conformance (null when it conforms), a compile-time rule that §2023:4.2.2's
    /// suboption may suppress; and <paramref name="NoMatch"/>, the reason the argument does not match its formal under §2023:9.3.6
    /// match rule 3, 4 or 5, so no method is located and the statement raises EC-OO-METHOD when it runs (null when it matches;
    /// null at COBOL-2002, which binds by name). Method resolution is a general rule of the run time, which no compile option
    /// turns off; an elementary BY REFERENCE pair that does not match also fails its conformance, so both are
    /// set. <paramref name="Exact"/> is whether an argument passed by content or by value that matches is an exact match
    /// (<see cref="SameDescription"/>); one passed by reference always is (§2023:9.3.6). <paramref name="OfOtherKind"/> is how the argument meets
    /// the parameter of a method of the name whose parameter is of the other kind (<see cref="ItemDescriptions.OfOtherKind"/>), asked when the class of the object makes the search.</summary>
    internal readonly record struct ArgumentVerdict(string? Refusal, string? NoMatch, bool Exact = false, MethodMatch OfOtherKind = MethodMatch.None)
    {
        /// <summary>The verdict of a pair that matches, or whose refusal is <paramref name="refusal"/>.</summary>
        public static ArgumentVerdict Refused(string? refusal) => new(refusal, null);

        /// <summary>The length that decides the match when the statement runs (<see cref="BoundInvokeArg.MatchingLength"/>), or null.</summary>
        public int? MatchingLength { get; init; }

        /// <summary>Whether the argument is a literal the parameter truncates (<see cref="LiteralTruncation"/>), so that it matches in resolution step 5 only.</summary>
        public bool Truncated { get; init; }

        /// <summary>The argument for a method of another signature (<see cref="BoundInvokeArg.ByName"/>).</summary>
        public ArgumentByName? ByName { get; init; }
    }

    /// <summary><paramref name="verdict"/> with how <paramref name="argument"/>, passed by reference, meets a parameter of the other kind than <paramref name="formal"/>
    /// (<see cref="ItemDescriptions.OfOtherKind"/>): exactly or not at all (§2023:9.3.6: "All parameters passed by reference are exact matches"), and for a slice whose
    /// length is a run-time value exactly at one length.</summary>
    internal ArgumentVerdict WithMatchOfOtherKind(ArgumentVerdict verdict, Place argument, OoFormal formal)
    {
        if (!host.MethodSearch.ResolvedByObject || ItemDescriptions.OfOtherKind(formal) is not { } other
            || ActivationDescriptions.OfPlace(argument, host.OoClasses) is not { } a) return verdict;
        var clauses = ConformanceChapter.Of(ctx.Edition.Edition);
        if (WiseOwl.Cobol.Runtime.Control.ActivationMatch.MatchViolation(a, other, clauses) is null) return verdict with { OfOtherKind = MethodMatch.Exact };
        return ActivationDescriptions.MatchingLength(a, other, clauses) is { } length
            ? verdict with { OfOtherKind = MethodMatch.Exact, MatchingLength = length } : verdict;
    }

    /// <summary>The item whose description the value of a BY CONTENT argument is converted to for a parameter of the other kind than
    /// <paramref name="formal"/>, or null when the two values are the same: an alphanumeric sending operand fills the positions of a group and of an
    /// elementary alphanumeric item alike, and any other is converted for an elementary item and moved to a group as it stands (§2023:14.9.25.4 GR4).</summary>
    internal DataItem? OtherKindOf(BoundInvokeArg argument, OoFormal formal)
    {
        if (host.MethodSearch.Asking || !argument.ByContent || argument.OfOtherKind is MethodMatch.None || argument.ContentFill is not null
            || argument.StringLiteral is { Category: PicCategory.Alphanumeric }) return null;
        if (argument.Source is { } source && (source is RefModPlace || source.DescribedItem is not { } item || item.IsPlainGroup
                || item.Pic is { Usage: Usage.Display, Category: PicCategory.Alphanumeric })) return null;
        return ctx.Data.Temps.ForArgumentOfOtherKind(formal.Item);
    }
}
