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
    /// <summary>⛔ THE ONE §2023:8.4.3.8 METHOD-SEARCH ROOT OF SELF / [object-class-name-1 OF] SUPER, asked by
    /// both places that select a method through them: the invocation receiver (<see cref="InvokeBinder.OoBindByReceiver"/>) and the
    /// object of an object property (<see cref="PropertyObjectBinder.OoBindPropertyObject"/>, whose accessor is a method found the same way,
    /// §2023:8.4.3.9.4 GR1 "as though the associated get property method were invoked"). SELF searches the containing class
    /// (GR2, dispatched on the run-time class); SUPER starts at the class the INHERITS clause names (GR3), and
    /// <c>object-class-name-1 OF SUPER</c> at object-class-name-1, which SR4 requires to be that class (GR4) — a class
    /// INHERITS one class here (a multiple-INHERITS class is declined, Annex A.4.10 item 1). Null after the refusal is
    /// reported: SR1 outside a method (COBOL6002), SR4 (COBOL2777), SUPER in a class that inherits nothing —
    /// reported unless <paramref name="report"/> is false (a resolver PROBE, which never diagnoses).
    /// <paramref name="position"/> names the construct for the message ("INVOKE", "the object-property reference …").
    /// <paramref name="word"/> is the SELF or SUPER token the program wrote, where every refusal here is positioned — the
    /// unreserved word, SR1, SR4 and a root class's SUPER (the qualifier of <c>object-class-name-1 OF SUPER</c> is a
    /// different word, and a bare SELF or SUPER has none).
    /// <para>A null <c>SearchRoot</c> is SUPER (or <c>parameter-name OF SUPER</c>) in a parameterized definition bound
    /// as itself whose INHERITS clause names a parameter-name (<see cref="OoClassSymbol.FormalBaseName"/>): the search
    /// starts in each expansion's actual, so the caller defers what it selects.</para></summary>
    internal (OoClassSymbol Current, OoClassSymbol? SearchRoot)? OoPredefinedSearchRoot(bool isSuper, Antlr4.Runtime.IToken word,
        Core.CobolWordContext? qualifier, string position, bool report = true)
    {
        string written = qualifier is not null ? $"{WrittenSource.Of(qualifier)} OF SUPER" : isSuper ? "SUPER" : "SELF";
        if (RefuseUnreservedPredefinedObject(word, isSuper, report)) return null;
        using var at = ctx.Edition.At(word);   // every refusal below is about the SELF / SUPER word too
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
            var lookup = host.OoClasses?.Names.Lookup(qualifier, qualifier, OoNameWant.Class) ?? default;
            // The formal superclass named as object-class-name-1: SR4 holds (it IS the class the INHERITS clause names).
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
                    ctx.Edition.Error(DiagnosticCatalog.SuperQualifierNotInherited,
                    $"{position} {written}: '{WrittenSource.Of(qualifier)}' is "
                    + (named is null ? "not a class this source element may reference"
                        : cur.Base is null ? $"not inherited — class '{cur.DisplayName}' has no INHERITS clause"
                        : $"not a class the INHERITS clause of '{cur.DisplayName}' names ({string.Join(", ", cur.Superclasses.Select(s => $"'{s.DisplayName}'"))})")
                    + $" ({ctx.Edition.Edition.CiteRuleFrom2002("§2002:8.4.2.8.2 SR4", "§2023:8.4.3.8.3 SR4", y2014: "§2014:8.4.2.8.2 SR4")} — {host.InvokeOperand.ClassOperand} shall be the name of a class specified in the "
                    + "INHERITS clause of the containing class definition)");
                return null;
            }
            return (cur, named);
        }
        if (cur.Superclasses.Count > 1)
        {
            // §2023:8.4.3.8.3 SR5 (§2002:8.4.2.8.2 SR5): with several superclasses the search has no one place to start, so
            // the qualifier names it.
            if (report)
                ctx.Edition.Error(DiagnosticCatalog.SuperQualifierRequired,
                    $"{position} SUPER in class '{cur.DisplayName}', which INHERITS FROM {string.Join(", ", cur.Superclasses.Select(s => s.DisplayName))}: "
                    + $"if the INHERITS clause of the containing class definition specifies more than one {ctx.Edition.Edition.ObjectClassName}, "
                    + $"{host.InvokeOperand.ClassOperand} shall be specified ("
                    + EditionInfo.Designated(ctx.Edition.Edition.CiteFrom2002("§2002:8.4.2.8.2 SR5", "§2023:8.4.3.8.3 SR5", y2014: "§2014:8.4.2.8.2 SR5"))
                    + ")");
            return null;
        }
        if (cur.Base is { } b) return (cur, b);   // GR3 — the restricted search STARTS at the base class
        if (cur.FormalBaseName is not null) return (cur, null);   // … at the actual of a formal superclass
        if (cur.LineageUndecided)   // the class has an INHERITS clause, and what it names was refused there
        {
            if (report) ctx.Edition.NoteCauseReportedAtEntry(cur);
            return null;
        }
        // Trap #7 — SUPER in a root class is a clean compile diagnostic, never an internal error (applies identically
        // to the FACTORY flavor).
        if (report)
            ctx.Edition.Error(DiagnosticCatalog.PredefinedObjectReferencePlacement, $"{position} SUPER in class '{cur.DisplayName}', which INHERITS from no class "
            + "(ISO §2023:8.4.3.8 — SUPER references the inherited class's methods)");
        return null;
    }

    /// <summary>§2023:8.4.3.8.3 SR1 — "This identifier format may be specified only in a method definition" — for SELF / SUPER
    /// written outside one, as an INVOKE receiver or an object-view's identifier-1: the one spelling of
    /// the refusal those positions share. <paramref name="written"/> names the construct as the program wrote it.</summary>
    internal BoundRejected RefusePredefinedObjectOutsideMethod(string written) =>
        BoundRejected.Report(ctx.Edition, DiagnosticCatalog.PredefinedObjectReferencePlacement, $"{written} may be specified only within a method definition "
            + "(ISO §2023:8.4.3.8.3 SR1 — the predefined object references of the current object)");

    /// <summary>⛔ SELF AND SUPER ARE PREDEFINED OBJECT REFERENCES ONLY WHERE §2023:8.9 RESERVES THEM. Both words are reserved from
    /// COBOL 2002 on; at COBOL-85 a SELF or SUPER token that no entry declared names nothing, and the program must not
    /// draw the 2002 rules of a facility the edition does not have (SET's §2023:14.9.39.3 SR8 / SR9, §2023:8.4.3.8.3 SR1 / SR3) instead of the §2023:8.4.2.1 undefined
    /// reference. EVERY reader of the keyword asks this FIRST: the OO identifier door (<see cref="OoIdentifierBinder.OoBindSelfOperand"/>),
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

    /// <summary>What refuses SELF as the SENDING operand of an object-reference assignment into a receiver of
    /// description <paramref name="rd"/> — ISO §2023:14.9.39.3 SR8/SR10 d)/SR12 c)/SR14 b), read by the SET statement
    /// (Format 5) and by an INVOKE argument, whose BY CONTENT object-reference crossing conforms "as if a SET
    /// statement were performed" (§2023:14.8.2.3.3). Empty when SELF conforms.</summary>
    internal IEnumerable<string> SelfSenderRefusals(ObjectRefDescriptor rd, OoClassSymbol cur)
    {
        // Whether the class containing the statement is, or implements, what the receiver names turns on an actual when
        // the receiver names a parameter-name or the class inherits from one: those relations are each
        // expansion's (§2023:9.3.8.2.4), and only the ONLY and FACTORY axes below are asked here.
        // A refused INHERITS clause leaves them undecided too.
        bool relationTurnsOnFormal = rd.Formal || cur.FormalBaseName is not null || cur.LineageUndecided;
        switch (rd.Kind)
        {
            case ObjectRefKind.Universal:
                yield break;   // SR8 — a universal receiver accepts any object

            case ObjectRefKind.Interface:
                // `Find` is class-only, so before the SR10d landing an interface-typed receiver fell
                // through unchecked and the emitter rendered a raw `(I)(this)` cast — a runtime
                // InvalidCastException, or a Roslyn CS error on generated user source for a sealed
                // class, which the G4 no-CS-on-user-source rule forbids.
                if (!relationTurnsOnFormal && host.OoClasses?.Names.InterfaceOf(rd) is { } tiface
                    && !ObjectReferenceFacts.ImplementsClosure(cur, host.OoInFactory).Contains(tiface))
                    yield return
                        $"the {(host.OoInFactory ? "factory" : "instance")} "
                        + $"definition of class '{cur.DisplayName}' does not IMPLEMENT interface '{tiface.DisplayName}' "
                        + $"({EditionInfo.Designated(OoConformance.SetRules(ctx.Edition.Edition))} SR10d{(host.OoInFactory ? 1 : 2)})";
                yield break;

            case ObjectRefKind.ObjectClass:
                // c)1. — an ONLY receiver admits no SELF sender at all: SELF's run-time class is the
                // ACTIVE class, which may be a subclass, and ONLY forbids exactly that.
                if (rd.Only)
                    yield return
                        $"the receiving item is described with the ONLY phrase, so SELF is not "
                        + $"a permitted sending operand ({EditionInfo.Designated(OoConformance.SetRules(ctx.Edition.Edition))} SR12c.1)";
                // c)2. — the class containing the SET statement shall be the receiver's class or a
                // subclass of it.
                else if (!relationTurnsOnFormal && host.OoClasses?.Names.ClassOf(rd) is { } tcls && !cur.ConformsTo(tcls))
                    yield return
                        $"class '{cur.DisplayName}' is not '{tcls.DisplayName}' or a "
                        + $"subclass of it ({EditionInfo.Designated(OoConformance.SetRules(ctx.Edition.Edition))} SR12c.2)";
                // c)3./c)4. — the FACTORY axis of the receiver picks WHICH definition the method shall
                // be defined in, and SELF is the object of that definition.
                if (rd.Factory != host.OoInFactory)
                    yield return
                        $"the receiving item is described {(rd.Factory ? "with" : "without")} "
                        + "the FACTORY phrase, so the method containing the SET statement shall be "
                        + $"defined in the {(rd.Factory ? "factory" : "instance")} definition of its "
                        + $"containing class ({EditionInfo.Designated(OoConformance.SetRules(ctx.Edition.Edition))} SR12c{(rd.Factory ? 4 : 3)})";
                yield break;

            default:   // ObjectRefKind.ActiveClass — SR14 b)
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

    /// <summary>⛔ THE ONE SPELLING TEST for the predefined object reference <c>EXCEPTION-OBJECT</c>
    /// (ISO §2023:8.4.3.6).
    /// <para>It is a WORD, not a token: the grammar reserves NULL, SELF and SUPER (<c>objectReference</c>) but
    /// spells EXCEPTION-OBJECT as an ordinary <c>cobolWord</c>, so every reader of a written reference has to
    /// ask this question of the TEXT. §2023:8.4.3.6.3 SR2 gives the answer's content — "EXCEPTION-OBJECT is
    /// implicitly described as class object and category object reference, as an external data item, and as a
    /// universal object reference" — and because no data description entry declares it, a reader that does NOT
    /// ask gets "not defined" from the ordinary resolver, which is false about a name the standard declares.
    /// That was the shape of the false COBOL1639 on <c>SET EXCEPTION-OBJECT TO E</c>.</para>
    /// <para>⛔ A WRITTEN REFERENCE IS NOT ASKED HERE — it is asked of
    /// <c>ReferenceResolver.IsExceptionObjectRegister</c>, which adds the FORM and the EDITION to the spelling and
    /// is what every binder calls. This overload exists for the one reader that has neither a parse context nor a
    /// resolver: the §2023:8.9 reserved-word funnel in <c>VersionConformancePass</c>, which sees an IDENTIFIER token.
    /// Comparing the spelling in one place is the point — a hand-written <c>== "EXCEPTION-OBJECT"</c> is exactly
    /// how the compiler came to hold three different opinions about what this name is (feedback_one_rule_one_place).</para>
    /// <para>⛔ THE WORD IS ASKED THROUGH THE GROUP'S <c>&gt;&gt;COBOL-WORDS</c> MAP. EXCEPTION-OBJECT is
    /// no lexer token (it is an ordinary <c>cobolWord</c>), so the retype never reaches a synonym of it, and §2023:7.3.10.4 GR2
    /// says of that synonym (EQUATE literal-2) that it "may be used in any syntax requiring the use of the reserved word,
    /// context-sensitive word, or intrinsic
    /// function name that is the content of literal-1": after
    /// <c>EQUATE "EXCEPTION-OBJECT" WITH "EXO"</c>, <c>EXO</c> IS the predefined register and a spelling test that
    /// ignores the map read it as an undefined name (COBOL1639) and a reserved word used as a user-defined word
    /// (COBOL0901) at once. A word the directive de-reserved (UNDEFINE, SUBSTITUTE) is not the register (GR3, GR4).</para></summary>
    public static bool OoIsExceptionObject(string? word, Editions.CobolWordsMap words) =>
        words.Is(word, "EXCEPTION-OBJECT");
}
