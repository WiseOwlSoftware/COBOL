// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Oo;
using WiseOwl.Cobol.Editions;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

using CobolPassMode = WiseOwl.Cobol.Runtime.CobolPassMode;

/// <summary>What the typed invocation answers of one argument and its formal parameter, asked of the run-time relations over their descriptions: whether
/// it conforms (ISO §2023:14.8.2) and whether and how it matches (§2023:9.3.6), there and in a method of another signature.</summary>
internal sealed class InvocationArgumentVerdicts(BinderContext ctx, StatementBindContext host)
{
    /// <summary>⛔ THE TYPED LANE'S VERDICT ON ONE BY REFERENCE ARGUMENT — the universal switch's relations over the
    /// SAME descriptions (OO_DESIGN D6 item 6), read at compile time because a typed receiver's descriptions are
    /// all static. Two answers, under two different rules:
    /// <list type="bullet">
    /// <item><b>Legality</b> (<see cref="ArgumentVerdict.Refusal"/>): §2023:14.9.23.3 SR5c with §2023:14.8.1 asks §2023:14.8.2's
    /// CONFORMANCE of a typed receiver's argument at compile time, and that syntax rule alone decides whether the source is legal.
    /// When the pair MATCHES, the residue §2023:9.3.6 rule 3 did not already prove (<see cref="ArgumentConformance.ParameterViolation"/>,
    /// without GR7 c)'s universal-only ANY LENGTH ban); when it does not, <see cref="ArgumentConformance.NonMatchingParameterViolation"/>:
    /// an elementary pair's rules are the match's identities, a pair with a group on either side takes §2023:14.8.2.2.</item>
    /// <item><b>Resolution</b> (<see cref="ArgumentVerdict.NoMatch"/>): §2023:14.9.23.4 GR7b locates the method for every INVOKE
    /// by §2023:9.3.6 at run time (<see cref="ActivationMatch.MatchViolation"/>). A CONFORMING argument that does not match — an
    /// alphanumeric group opposite an elementary alphanumeric formal, which §2023:14.8.2.2 rule 1 admits and match rule 3 e)'s
    /// clause identity does not (kb/Work PB7491) — is legal source whose execution raises EC-OO-METHOD (§2023:9.3.6 6)) when
    /// no other method of the name that the search inspects matches (<see cref="MethodSearchBinder.OoBindSearchedInvoke"/>), as the universal
    /// switch answers the same pair at run time.</item>
    /// </list>
    /// An ACTIVE-CLASS formal's 3 d) 4./5. is a condition on the invocation, answered statically by §2023:14.8.2.3.2 rule 4 with
    /// <paramref name="invokedWith"/> (<see cref="OoConformance.ActiveClassFormalMismatch"/>), where the universal switch asks it of
    /// the run-time object. An operand with no crossing form (a group with no character image, carrier or leaf vector) is refused
    /// with the Tier-C reason, as the universal lane refuses it.</summary>
    internal static ArgumentVerdict ByReferenceArgumentVerdict(Place argument, OoFormal formal, OoClassTable? classes,
        ObjectRefDescriptor invokedWith, string setRules, EditionInfo edition, WiseOwl.Cobol.Runtime.ConformanceClauses clauses)
    {
        if (ActivationDescriptions.EitherRefused(argument.Item, formal.Item)) return default;
        if (ActivationDescriptions.OfPlace(argument, classes) is not { } a)
            return ArgumentVerdict.Refused(ActivationDescriptions.NoDescriptionReason(argument.Item, "argument"));
        if (ActivationDescriptions.OfFormal(formal, classes) is not { } f)
            return ArgumentVerdict.Refused(ActivationDescriptions.NoDescriptionReason(formal.Item, "formal parameter"));
        // ⛔ COBOL-2002 binds the method by its name alone (§2002:9.3.5), so there is no MATCH to ask: the typed lane's whole
        // question is §2002:14.7 conformance (§2002:14.8.22.2 SR5c), the one relation the universal switch asks at run time
        // (DialectBehavior.MethodResolutionBySignatureMatch).
        if (!WiseOwl.Cobol.Runtime.DialectBehaviors.IsActive(WiseOwl.Cobol.Runtime.DialectBehavior.MethodResolutionBySignatureMatch, edition.Year))
            return ArgumentVerdict.Refused(formal.Item.Pic?.ObjectRef is { Kind: ObjectRefKind.ActiveClass } activeClass2002
                ? OoConformance.ActiveClassFormalMismatch(null, activeClass2002,
                    argument.Item.Pic?.ObjectRef ?? ObjectRefDescriptor.Universal, invokedWith, byReference: true, setRules, clauses)
                : WiseOwl.Cobol.Runtime.ArgumentConformance.NameBoundParameterViolation(a, f));
        if (WiseOwl.Cobol.Runtime.ActivationMatch.MatchViolation(a, f, clauses) is { } noMatch)
        {
            // SR5c's conformance decides legality: an elementary pair's rules are the identities the match compared, so its
            // non-match is the refusal; a pair with a group on either side takes §2023:14.8.2.2, which may admit it.
            // The match is asked whatever the legality: a refused pair compiles under --conformance-checking off, and the method
            // it names is still not located (§2023:14.9.23.4 GR7b).
            // A slice whose length is a run-time value matches or not when the statement runs.
            int? length = ActivationDescriptions.MatchingLength(a, f, clauses);
            return new ArgumentVerdict(WiseOwl.Cobol.Runtime.ArgumentConformance.NonMatchingParameterViolation(a, f, noMatch, clauses),
                length is null ? noMatch : null) { MatchingLength = length };
        }
        if (formal.Item.Pic?.ObjectRef is { Kind: ObjectRefKind.ActiveClass } activeClass)
            return ArgumentVerdict.Refused(OoConformance.ActiveClassFormalMismatch(null, activeClass,
                argument.Item.Pic?.ObjectRef ?? ObjectRefDescriptor.Universal, invokedWith, byReference: true,
                setRules, clauses));
        return ArgumentVerdict.Refused(WiseOwl.Cobol.Runtime.ArgumentConformance.ParameterViolation(a, f, clauses));
    }

    /// <summary>⛔ THE TYPED LANE'S VERDICT ON ONE ARGUMENT PASSED BY CONTENT OR BY VALUE — the two rules
    /// <see cref="ByReferenceArgumentVerdict"/> separates, for §2023:9.3.6 match rules 4 and 5. <b>Legality</b>: §2023:14.8.2.3.3 through
    /// the one activation entry the CALL and function lanes ask (<see cref="ParameterConformance.ContentConformanceReason"/>, which
    /// §2023:4.2.2's suboption governs). <b>Resolution</b>: rules 4 / 5 c) and d), the SET or MOVE validity
    /// (<see cref="WiseOwl.Cobol.Runtime.ActivationMatch.ContentMatchViolation"/>), asked whatever the suboption says. The two differ:
    /// §2023:14.8.2.3.3 rule 2 a) reads a numeric formal as a COMPUTE receiver, rule 4 d) as a MOVE receiver, so a pair can conform and
    /// not match. COBOL-2002 binds by name (§2002:9.3.5) and asks no match.
    /// <para>⛔ AN ACTIVE-CLASS FORMAL'S SET IS THE ONE THE CONFORMANCE RULE STATES (docs/conformance/3/D-ACTIVE-CLASS-MATCH.md, kb/Work PB7819). The class such a
    /// formal means is the invocation's, which the SET rules, read against the formal alone, do not know: they admit no ONLY sender (§2023:14.9.39.3 SR14).
    /// §2023:14.8.2.3.3 names the receiving operand of the activating unit, "an object reference described with that object-class-name and the ONLY phrase" for a method
    /// invoked with one, so the match asks <see cref="OoConformance.ActiveClassFormalMismatch"/>, the relation the conformance asked. A pair it admits is an exact match (2 d) and e):
    /// the argument evaluates to an object of the class the method is invoked with, or to its factory object).</para>
    /// <para>An argument the source writes as a <paramref name="literal"/>, no figurative constant and no function's value the binder folded, is described for the exact match as the
    /// data item it is equivalent to (<see cref="ActivationDescriptions.OfLiteral"/>), and one the formal truncates matches in resolution step 5 alone (<see cref="LiteralTruncation"/>).</para></summary>
    internal ArgumentVerdict ContentArgumentVerdict(OoFormal formal, BoundCallArg argument, ObjectRefDescriptor? invokedWith = null, bool literal = false)
    {
        if (ActivationDescriptions.EitherRefused(formal.Item, argument.Place?.Item)) return default;
        if (host.Params.ContentConformanceReason(formal.Item, argument, invokedWith) is { } refusal)
            return ArgumentVerdict.Refused(refusal);
        if (!WiseOwl.Cobol.Runtime.DialectBehaviors.IsActive(WiseOwl.Cobol.Runtime.DialectBehavior.MethodResolutionBySignatureMatch,
                ctx.Edition.DialectLevel))
            return default;
        if (ActivationDescriptions.OfCallArgument(argument, prototypeRestriction: null, host.OoClasses) is not { } a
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
        var ofOtherKind = !host.MethodSearch.ResolvedByObject || ActivationDescriptions.OfOtherKind(formal) is not { } other
                || WiseOwl.Cobol.Runtime.ActivationMatch.ContentMatchViolation(a, other, clauses) is not null ? MethodMatch.None
            : DescribedAs(other) ? MethodMatch.Exact : MethodMatch.Match;
        return new ArgumentVerdict(null, WiseOwl.Cobol.Runtime.ActivationMatch.ContentMatchViolation(a, f, clauses), DescribedAs(f), ofOtherKind)
            { Truncated = literal && LiteralTruncation.Truncates(argument, formal.Item), ByName = OfAnotherSignature(argument, formal.ByValue, literal) };

        bool DescribedAs(WiseOwl.Cobol.Runtime.ActivationDescription parameter) => described is { } d && WiseOwl.Cobol.Runtime.ActivationMatch.DescribedAlike(d, parameter, clauses);
    }

    /// <summary><paramref name="argument"/>, passed by content or by value, for a method whose parameter this statement does not see (<see cref="BoundInvokeArg.ByName"/>), or null when the
    /// class of the object cannot have one. A <paramref name="literal"/> is described for the exact match as the data item it is equivalent to, and with the positions a parameter may truncate.</summary>
    internal ArgumentByName? OfAnotherSignature(BoundCallArg argument, bool byValue, bool literal = false) =>
        !host.MethodSearch.ResolvedByObject || ActivationDescriptions.OfCallArgument(argument, ctx.Symbols.Prototypes.RestrictionOf(argument.Address), host.OoClasses) is not { } description ? null
            : new(description, literal ? ActivationDescriptions.OfLiteral(argument, ctx.Edition) : description, literal ? LiteralTruncation.ShapeOf(argument) : null, argument,
                byValue ? CobolPassMode.Value : CobolPassMode.Content);

    /// <summary>Whether an argument passed by content or by value is an EXACT match of its formal (§2023:9.3.6, the three criteria after match
    /// rule 7): the same class and category, the same object reference description, or the same clauses (<see cref="WiseOwl.Cobol.Runtime.ActivationMatch.DescribedAlike"/>).</summary>
    internal bool SameDescription(OoFormal formal, BoundCallArg argument) =>
        ActivationDescriptions.OfCallArgument(argument, prototypeRestriction: null, host.OoClasses) is { } a
        && ActivationDescriptions.OfFormal(formal, host.OoClasses) is { } f
        && WiseOwl.Cobol.Runtime.ActivationMatch.DescribedAlike(a, f, ConformanceChapter.Of(ctx.Edition.Edition));

    /// <summary>The typed lane's two answers for one argument (<see cref="ByReferenceArgumentVerdict"/>,
    /// <see cref="ContentArgumentVerdict"/>), one per rule and each asked at its own time: <paramref name="Refusal"/>, the reason
    /// the source violates §2023:14.9.23.3 SR5c's conformance (null when it conforms), a compile-time rule that §2023:4.2.2's
    /// suboption may suppress; and <paramref name="NoMatch"/>, the reason the argument does not match its formal under §2023:9.3.6
    /// match rule 3, 4 or 5, so no method is located and the statement raises EC-OO-METHOD when it runs (null when it matches;
    /// null at COBOL-2002, which binds by name). Method resolution is a general rule of the run time, which no compile option
    /// turns off (kb/Work PB7520); an elementary BY REFERENCE pair that does not match also fails its conformance, so both are
    /// set. <paramref name="Exact"/> is whether an argument passed by content or by value that matches is an exact match
    /// (<see cref="SameDescription"/>); one passed by reference always is (§2023:9.3.6). <paramref name="OfOtherKind"/> is how the argument meets
    /// the parameter of a method of the name whose parameter is of the other kind (<see cref="ActivationDescriptions.OfOtherKind"/>), asked when the class of the object makes the search.</summary>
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
    /// (<see cref="ActivationDescriptions.OfOtherKind"/>): exactly or not at all (§2023:9.3.6: "All parameters passed by reference are exact matches"), and for a slice whose
    /// length is a run-time value exactly at one length.</summary>
    internal ArgumentVerdict WithMatchOfOtherKind(ArgumentVerdict verdict, Place argument, OoFormal formal)
    {
        if (!host.MethodSearch.ResolvedByObject || ActivationDescriptions.OfOtherKind(formal) is not { } other
            || ActivationDescriptions.OfPlace(argument, host.OoClasses) is not { } a) return verdict;
        var clauses = ConformanceChapter.Of(ctx.Edition.Edition);
        if (WiseOwl.Cobol.Runtime.ActivationMatch.MatchViolation(a, other, clauses) is null) return verdict with { OfOtherKind = MethodMatch.Exact };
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
