// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Compiler.Oo;
using WiseOwl.Cobol.Editions;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

using Core = CobolParserCore;
using CobolNames = WiseOwl.Cobol.Runtime.CobolNames;

/// <summary>The predefined object references SELF, SUPER, NULL and EXCEPTION-OBJECT (ISO §2023:8.4.3.6 to §2023:8.4.3.8): where each may be written, the class the search
/// through SELF or SUPER starts in, and what SELF may be assigned to.</summary>
internal sealed class PredefinedObjectRules(BinderContext ctx, StatementBindContext host)
{
    /// <summary>The one §2023:8.4.3.8 method-search root of SELF / [object-class-name-1 OF] SUPER, asked by
    /// both places that select a method through them: the invocation receiver (<see cref="InvokeBinder.OoBindByReceiver"/>) and the
    /// object of an object property (<see cref="PropertyObjectBinder.OoBindPropertyObject"/>, whose accessor is a method found the same way,
    /// §2023:8.4.3.9.4 GR1 "as though the associated get property method were invoked"). SELF searches the containing class
    /// (GR2, dispatched on the run-time class); SUPER starts at the class the INHERITS clause names (GR3), and
    /// <c>object-class-name-1 OF SUPER</c> at object-class-name-1, which SR4 requires to be one of those classes (GR4); in a
    /// class that INHERITS several, the qualifier is required (SR5). Null after a refusal: SR1 outside a method (COBOL6002),
    /// SR4 (COBOL2777), SR5, or SUPER in a class that inherits nothing,
    /// reported unless <paramref name="report"/> is false (a resolver probe, which never diagnoses).
    /// <paramref name="position"/> names the construct for the message ("INVOKE", "the object-property reference …").
    /// <paramref name="word"/> is the SELF or SUPER token the program wrote, where the refusals of that word are
    /// positioned: the unreserved word, SR1, SR5 and a root class's SUPER. SR4 is a rule of object-class-name-1, so its refusal
    /// is positioned at <paramref name="qualifier"/>.
    /// <para>A null <c>SearchRoot</c> is SUPER (or <c>parameter-name OF SUPER</c>) in a parameterized definition bound
    /// as itself whose INHERITS clause names a parameter-name (<see cref="OoClassSymbol.FormalBases"/>): the search
    /// starts in each expansion's actual, so the caller defers what it selects.</para></summary>
    internal (OoClassSymbol Current, OoClassSymbol? SearchRoot)? OoPredefinedSearchRoot(bool isSuper, Antlr4.Runtime.IToken word,
        Core.CobolWordContext? qualifier, string position, bool report = true)
    {
        string written = qualifier is not null ? $"{WrittenSource.Of(qualifier)} OF SUPER" : isSuper ? "SUPER" : "SELF";
        if (RefuseUnreservedPredefinedObject(word, isSuper, report)) return null;
        using var at = ctx.Edition.At(word);   // the refusals below are about the SELF / SUPER word, except SR4's
        if (!host.InMethod || host.OoCurrentClass is not { } cur)
        {
            if (report) _ = RefusePredefinedObjectOutsideMethod($"{position} {written}");
            return null;
        }
        if (!isSuper) return (cur, cur);
        if (qualifier is not null)
        {
            // §2023:8.4.3.8.3 SR4: "Object-class-name-1 shall be the name of a class specified in the INHERITS clause of the
            // containing class definition"; GR4: "the search for the method shall include only those methods defined
            // for object-class-name-1".
            using var atQualifier = ctx.Edition.At(qualifier);
            var lookup = host.OoClasses?.Names.Lookup(qualifier, qualifier, OoNameWant.Class) ?? default;
            // The formal superclass named as object-class-name-1: SR4 holds (it is the class the INHERITS clause names).
            if (lookup.IsFormal && ObjectClassNames.NamesFormalBase(qualifier, cur)) return (cur, null);
            var named = lookup.Class;
            if (named is null || !cur.Superclasses.Contains(named))
            {
                // The name the INHERITS clause writes, refused there, is refused there alone.
                if (cur.LineageUndecided && cur.Bases.Any(b => CobolNames.Same(b, qualifier.GetText())))
                {
                    if (report) ctx.Edition.NoteCauseReportedAtEntry(cur);
                    return null;
                }
                if (report)
                    ctx.Edition.Error(DiagnosticArms.SuperQualifierNotInherited.NameClassSpecifiedInheritsClauseContaining, position,
                        written, WrittenSource.Of(qualifier), named is null ? "not a class this source element may reference"
                        : cur.Bases.Count == 0 ? $"not inherited — class '{cur.DisplayName}' has no INHERITS clause"
                        : $"not a class the INHERITS clause of '{cur.DisplayName}' names ({string.Join(", ", InheritedNames(cur).Select(static n => $"'{n}'"))})",
                        host.InvokeOperand.ClassOperand);
                return null;
            }
            return (cur, named);
        }
        if (cur.Superclasses.Count + cur.FormalBases.Count > 1)
        {
            // §2023:8.4.3.8.3 SR5 (§2002:8.4.2.8.2 SR5): with several superclasses, a parameter-name among them or not, the search has no
            // one place to start, so the qualifier names it.
            if (report)
                ctx.Edition.Error(DiagnosticArms.SuperQualifierRequired.IfInheritsClauseContainingClassDefinition, position,
                    cur.DisplayName, string.Join(", ", InheritedNames(cur)), ctx.Edition.Edition.ObjectClassName,
                    host.InvokeOperand.ClassOperand);
            return null;
        }
        if (cur.Base is { } b) return (cur, b);   // GR3: the restricted search starts at the base class
        if (cur.InheritsFormal) return (cur, null);   // … at the actual of a formal superclass
        if (cur.LineageUndecided)   // the class has an INHERITS clause, and what it names was refused there
        {
            if (report) ctx.Edition.NoteCauseReportedAtEntry(cur);
            return null;
        }
        // SUPER in a class that inherits from none is a compile diagnostic, never an internal error (the same in a
        // factory method).
        if (report)
            ctx.Edition.Error(DiagnosticArms.PredefinedObjectReferencePlacement.SuperClassInheritsFromNoClass, position, cur.DisplayName);
        return null;
    }

    /// <summary>The classes the INHERITS clause of <paramref name="cls"/> names, as a message prints them, in the order written: its
    /// superclasses or, where a parameter-name stands for one (<see cref="OoClassSymbol.FormalBases"/>), the words of the clause.</summary>
    private static IEnumerable<string> InheritedNames(OoClassSymbol cls) =>
        cls.InheritsFormal ? cls.Bases : cls.Superclasses.Select(static s => s.DisplayName);

    /// <summary>§2023:8.4.3.8.3 SR1 ("This identifier format may be specified only in a method definition") for SELF / SUPER
    /// written outside one, as an INVOKE receiver or an object-view's identifier-1: the one spelling of
    /// the refusal those positions share. <paramref name="written"/> names the construct as the program wrote it.</summary>
    internal BoundRejected RefusePredefinedObjectOutsideMethod(string written) =>
        BoundRejected.Report(ctx.Edition, DiagnosticArms.PredefinedObjectReferencePlacement.MaySpecifiedOnlyWithinMethodDefinition,
        written);

    /// <summary>SELF and SUPER are predefined object references only where §2023:8.9 reserves them. Both words are reserved from
    /// COBOL 2002 on; at COBOL-85 a SELF or SUPER token that no entry declared names nothing, and the program must not
    /// draw the 2002 rules of a facility the edition does not have (SET's §2023:14.9.39.3 SR8 / SR9, §2023:8.4.3.8.3 SR1 / SR3) instead of the §2023:8.4.2.1 undefined
    /// reference. Every reader of the keyword asks this first: the OO identifier door (<see cref="OoIdentifierBinder.OoBindSelfOperand"/>),
    /// the readers that take SELF by name (SET's sender classifier, the INVOKE argument), the receiver of an INVOKE or an
    /// object property (<see cref="OoPredefinedSearchRoot"/>), an object-view's identifier-1 and RAISE.
    /// <para>True having reported, and the caller stops: the reference is as refused as any other undeclared name
    /// (<paramref name="report"/> false is a resolver probe, which never diagnoses).</para></summary>
    internal bool RefuseUnreservedPredefinedObject(Antlr4.Runtime.IToken? at, bool isSuper, bool report = true)
    {
        string word = isSuper ? "SUPER" : "SELF";
        if (!UnreservedKeywordReference.IsFreeAt(word, ctx.Edition)) return false;
        if (report)
        {
            using var _ = ctx.Edition.At(at);
            UnreservedKeywordReference.Report(ctx.Edition, word);
        }
        return true;
    }

    /// <summary><see cref="RefuseUnreservedPredefinedObject(Antlr4.Runtime.IToken?, bool, bool)"/> for a parsed
    /// <c>selfAndSuper</c> node, which names its own word, as the refused expression an operand channel carries on
    /// (null: the edition reserves the word, and the caller reads it as the predefined object reference).</summary>
    internal BoundExprError? UnreservedPredefinedObjectRefusal(Core.SelfAndSuperContext s) =>
        RefuseUnreservedPredefinedObject(s.Start, s.SUPER() is not null)
            ? BoundFailure.Refused<BoundExprError>(ctx.Edition, $"{WrittenSource.Of(s)}, a word "
                + ctx.Edition.Edition.Cite("the list of COBOL reserved words (§1985:IV.8) does not hold", "§2023:8.9 does not reserve",
                    y2002: "§2002:8.9 does not reserve", y2014: "§2014:8.9 does not reserve")
                + " at this edition")
            : null;

    /// <summary>What refuses SELF as the sending operand of an object-reference assignment into a receiver of
    /// description <paramref name="rd"/>: ISO §2023:14.9.39.3 SR8/SR10 d)/SR12 c)/SR14 b), read by the SET statement
    /// (Format 5) and by an INVOKE argument, whose BY CONTENT object-reference crossing conforms "as if a SET
    /// statement were performed" (§2023:14.8.2.3.3). Empty when SELF conforms.</summary>
    internal IEnumerable<string> SelfSenderRefusals(ObjectRefDescriptor rd, OoClassSymbol cur)
    {
        // Whether the class containing the statement is, or implements, what the receiver names turns on an actual when
        // the receiver names a parameter-name, the class inherits from one or, for an interface, implements one: those relations are each
        // expansion's (§2023:9.3.8.2.4), and only the ONLY and FACTORY axes below are asked here.
        // A refused INHERITS clause leaves them undecided too.
        bool relationTurnsOnFormal = rd.Formal || cur.LineageUndecided
            || (rd.Kind is ObjectRefKind.Interface ? cur.ImplementsFormal(host.OoInFactory) : cur.InheritsFormal);
        switch (rd.Kind)
        {
            case ObjectRefKind.Universal:
                yield break;   // SR8: a universal receiver accepts any object

            case ObjectRefKind.Interface:
                // SR10d: without this check an interface-typed receiver would pass and the emitter would render a raw
                // `(I)(this)` cast: a run-time InvalidCastException, or for a sealed class a Roslyn CS error on the
                // generated source, which user source must never produce.
                if (!relationTurnsOnFormal && host.OoClasses?.Names.InterfaceOf(rd) is { } tiface
                    && !ObjectReferenceFacts.ImplementsClosure(cur, host.OoInFactory).Contains(tiface))
                    yield return
                        $"the {(host.OoInFactory ? "factory" : "instance")} "
                        + $"definition of class '{cur.DisplayName}' does not IMPLEMENT interface '{tiface.DisplayName}' "
                        + $"({EditionInfo.Designated(OoConformance.SetRules(ctx.Edition.Edition))} SR10d{(host.OoInFactory ? 1 : 2)})";
                yield break;

            case ObjectRefKind.ObjectClass:
                // c)1., an ONLY receiver admits no SELF sender at all: SELF's run-time class is the
                // active class, which may be a subclass, and ONLY forbids exactly that.
                if (rd.Only)
                    yield return
                        $"the receiving item is described with the ONLY phrase, so SELF is not "
                        + $"a permitted sending operand ({EditionInfo.Designated(OoConformance.SetRules(ctx.Edition.Edition))} SR12c.1)";
                // c)2.: the class containing the SET statement shall be the receiver's class or a
                // subclass of it.
                else if (!relationTurnsOnFormal && host.OoClasses?.Names.ClassOf(rd) is { } tcls && !cur.ConformsTo(tcls))
                    yield return
                        $"class '{cur.DisplayName}' is not '{tcls.DisplayName}' or a "
                        + $"subclass of it ({EditionInfo.Designated(OoConformance.SetRules(ctx.Edition.Edition))} SR12c.2)";
                // c)3./c)4.: the FACTORY axis of the receiver picks which definition the method shall
                // be defined in, and SELF is the object of that definition.
                if (rd.Factory != host.OoInFactory)
                    yield return
                        $"the receiving item is described {(rd.Factory ? "with" : "without")} "
                        + "the FACTORY phrase, so the method containing the SET statement shall be "
                        + $"defined in the {(rd.Factory ? "factory" : "instance")} definition of its "
                        + $"containing class ({EditionInfo.Designated(OoConformance.SetRules(ctx.Edition.Edition))} SR12c{(rd.Factory ? 4 : 3)})";
                yield break;

            default:   // ObjectRefKind.ActiveClass: SR14 b)
                if (rd.Factory != host.OoInFactory)
                    yield return
                        $"the receiving item is described ACTIVE-CLASS "
                        + $"{(rd.Factory ? "with" : "without")} the FACTORY phrase, so the method "
                        + $"containing the SET statement shall be defined in the "
                        + $"{(rd.Factory ? "factory" : "instance")} definition of its containing class "
                        + $"({EditionInfo.Designated(OoConformance.SetRules(ctx.Edition.Edition))} SR14b{(rd.Factory ? 2 : 1)})";
                yield break;
        }
    }

    /// <summary>The one spelling test for the predefined object reference <c>EXCEPTION-OBJECT</c>
    /// (ISO §2023:8.4.3.6).
    /// <para>It is a word, not a token: the grammar reserves NULL, SELF and SUPER (<c>objectReference</c>) but
    /// spells EXCEPTION-OBJECT as an ordinary <c>cobolWord</c>, so every reader of a written reference has to
    /// ask this question of the TEXT. §2023:8.4.3.6.3 SR2 gives the answer's content ("EXCEPTION-OBJECT is
    /// implicitly described as class object and category object reference, as an external data item, and as a
    /// universal object reference") and because no data description entry declares it, a reader that does not
    /// ask would get "not defined" (COBOL1639) from the ordinary resolver, which is false about a name the standard declares.</para>
    /// <para>A binder does not call this for a written reference: it calls
    /// <c>ReferenceResolver.IsExceptionObjectRegister</c>, which adds the form and the edition to the spelling and
    /// asks this member for the spelling. The other caller is the §2023:8.9 reserved-word edition gate
    /// (<c>CobolWordGate</c>), which has only an IDENTIFIER token.
    /// Comparing the spelling in one place keeps every reader agreeing on what the name is.</para>
    /// <para>The word is asked through the group's <c>&gt;&gt;COBOL-WORDS</c> map. EXCEPTION-OBJECT is
    /// no lexer token (it is an ordinary <c>cobolWord</c>), so the retype never reaches a synonym of it, and §2023:7.3.10.4 GR2
    /// says of that synonym (EQUATE literal-2) that it "may be used in any syntax requiring the use of the reserved word,
    /// context-sensitive word, or intrinsic
    /// function name that is the content of literal-1": after
    /// <c>EQUATE "EXCEPTION-OBJECT" WITH "EXO"</c>, <c>EXO</c> is the predefined register, and a spelling test that
    /// ignored the map would read it as an undefined name (COBOL1639) and a reserved word used as a user-defined word
    /// (COBOL0901) at once. A word the directive de-reserved (UNDEFINE, SUBSTITUTE) is not the register (GR3, GR4).</para></summary>
    public static bool OoIsExceptionObject(string? word, Editions.CobolWordsMap words) =>
        words.Is(word, "EXCEPTION-OBJECT");
}
