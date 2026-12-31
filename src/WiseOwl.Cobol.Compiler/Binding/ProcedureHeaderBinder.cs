// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding;

using Core = CobolParserCore;

/// <summary>The source element whose procedure division header is bound: what decides the ANY LENGTH placement rules of
/// ISO §2023:13.18.2.3 SR2-SR4, the only rules that differ between the header arms.</summary>
internal enum ProcedureHeaderOwner
{
    /// <summary>An outermost program: no ANY LENGTH item (§2023:13.18.2.3 SR2 and its NOTE).</summary>
    OutermostProgram,
    /// <summary>A contained program: a BY REFERENCE formal or the RETURNING item (SR3).</summary>
    ContainedProgram,
    /// <summary>A function: a BY REFERENCE formal only (SR4).</summary>
    Function,
    /// <summary>A class's factory or instance data: no ANY LENGTH item (SR2).</summary>
    ClassData,
    /// <summary>A method that is not a property method: a BY REFERENCE formal or the RETURNING item (SR3).</summary>
    Method,
    /// <summary>A GET or SET property method: no ANY LENGTH item (SR2).</summary>
    PropertyMethod,
}

/// <summary>One formal parameter as the header binds it, before an arm names its carrier: the LINKAGE item, its 0-based
/// position, its passing mode (§2023:14.2.3 GR4), the OPTIONAL phrase (§2023:14.2.1) and whether it is carrier-resident
/// (<see cref="LinkageBinder.FormalIsCarrierResident"/>).</summary>
internal readonly record struct HeaderFormal(DataItem Item, int Position, bool ByValue, bool Optional, bool CarrierResident);

/// <summary>A bound procedure division header: its formals in order, and its RETURNING item or null.</summary>
internal sealed record ProcedureHeader(IReadOnlyList<HeaderFormal> Formals, DataItem? Returning)
{
    /// <summary>A USING operand was refused, with its report: <see cref="Formals"/> lacks it (<see cref="CalleeSignature.FormalsRefused"/>).</summary>
    public bool FormalsRefused { get; init; }

    /// <summary>The RETURNING operand was refused, with its report: <see cref="Returning"/> is null
    /// (<see cref="CalleeSignature.ReturningRefused"/>).</summary>
    public bool ReturningRefused { get; init; }

    /// <summary>An operand names no linkage item, or one that another operand names, so which item was meant, and what the header admits, is not
    /// known.</summary>
    public bool OperandRefused => FormalsRefused || ReturningRefused;

    /// <summary>A source element with no procedure division.</summary>
    public static readonly ProcedureHeader None = new([], null);
}

/// <summary>
/// The one binding of a procedure division header. The USING and RETURNING phrases of a program, a
/// function and a method follow the same rules, so they are bound here once and each arm (<c>LinkageBinder.CallBindLinkage</c>,
/// <c>OoDataBinder.BindMethodData</c>) only names the carrier of what this returns:
/// <list type="bullet">
/// <item>the using-phrase modes, BY REFERENCE / BY VALUE transitive across the parameters that follow until the other
/// phrase appears and BY REFERENCE assumed before the first (ISO §2023:14.2.3 GR4), with OPTIONAL a BY REFERENCE word
/// (§2023:14.2.1);</item>
/// <item>each operand a level-01/77 LINKAGE entry of the element (§2023:14.2.2 SR1 for a USING operand, SR5 for the
/// RETURNING one; COBOL0888 from this one site), screened
/// by <see cref="ProcedureHeaderScreen"/> (SR1, SR2, SR5, SR6);</item>
/// <item>which formals are carrier-resident (§2023:14.2.3 GR8; <see cref="LinkageBinder.FormalIsCarrierResident"/>);</item>
/// <item>the ANY LENGTH placement sweep (§2023:13.18.2.3 SR2-SR4, COBOL1542 and its subject rule from one site each), whose
/// only per-arm input is the <see cref="ProcedureHeaderOwner"/>.</item>
/// </list>
/// No arm writes all of this itself: were it so, a change such as the area formal, OPTIONAL or BY VALUE would have to be
/// made once per arm.
/// </summary>
internal static class ProcedureHeaderBinder
{
    /// <summary>Whether the header of the source element that <paramref name="linkageEntry"/> is written in names <paramref name="name"/>, in its USING phrase or its
    /// RETURNING phrase: asked of the parse tree, for a rule about the entry that is judged before the header is bound.</summary>
    internal static bool HeaderNames(Core.DataDescriptionEntryContext linkageEntry, string name)
    {
        Antlr4.Runtime.RuleContext? at = linkageEntry;
        while (at is not null and not Core.DataDivisionContext) at = at.Parent;
        if ((at?.Parent as Antlr4.Runtime.ParserRuleContext)?.GetRuleContext<Core.ProcedureDivisionContext>(0) is not { } division) return false;
        return (division.usingClause()?.usingParameter() ?? [])
            .Select(static p => p.usingByValue()?.dataReference() ?? p.usingByReference()?.dataReference() ?? p.dataReference())
            .Append(division.returningClause()?.dataReference())
            .Any(operand => operand is not null && NameKeys.Key(operand.GetText()) == NameKeys.Key(name));
    }

    /// <summary>Bind the USING and RETURNING phrases of <paramref name="pd"/> against the element's
    /// <paramref name="linkageRoots"/>. <paramref name="sharedNames"/> is asked only when the header has formals (
    /// the scan of the element's operands is wasted on a header with none). <paramref name="header"/> is the one screen of the
    /// header (§2023:14.2.2 SR1/SR2/SR5/SR6), which names the element; <paramref name="method"/> selects the
    /// method arm's spelling of the SR1 messages.</summary>
    internal static ProcedureHeader Bind(DataBinder data, Core.ProcedureDivisionContext pd, IReadOnlyList<DataItem> linkageRoots,
        Func<SharedNames> sharedNames, ProcedureHeaderScreen header, bool method)
    {
        var edition = data.Edition;
        string prefix = method ? header.Where + ": " : "";
        string owner = method ? " of the method" : "";
        var parameters = pd.usingClause()?.usingParameter() ?? [];
        var shared = parameters.Length == 0 ? SharedNames.None : sharedNames();
        var formals = new List<HeaderFormal>(parameters.Length);
        int pos = 0;
        bool byValue = false;
        foreach (var prm in parameters)
        {
            using var _ = edition.At(prm);
            Core.DataReferenceContext dref;
            bool optional = false;
            if (prm.usingByValue() is { } vb) { byValue = true; dref = vb.dataReference(); }
            else if (prm.usingByReference() is { } rb)
            {
                byValue = false;
                dref = rb.dataReference();
                optional = rb.OPTIONAL() is not null;
            }
            else { dref = prm.dataReference(); optional = prm.OPTIONAL() is not null; }

            string pname = dref.GetText();
            var item = data.Symbols.IdentifyHeaderOperand(linkageRoots, dref);
            if (item is null)
                edition.Error(DiagnosticArms.ProcedureHeaderItemNotLinkageRoot.ProcedureDivisionUsingParameterNotLevel, prefix,
                    WrittenSource.Of(dref), owner);
            // SR1: uniqueness, and no REDEFINES / BASED clause. A repeated formal is not admitted a second time (`USING A A`
            // would reach the backend as a duplicate carrier member).
            else if (header.AdmitFormal(pname, item))
            {
                if (optional && byValue) header.OptionalNeedsByReference(pname);   // §2023:14.2.1: OPTIONAL is a BY REFERENCE word
                // A formal described by a TYPE or SAME AS clause has no class, no ANY LENGTH clause and no subordinates until its
                // subject is composed, and both questions below ask for them: a BY VALUE formal is of class numeric, message-tag,
                // object or pointer (§2023:14.2.2 SR2, the carried legs of the §2023:14.2.3 GR10 value copy), and an elementary formal
                // is reached through its carrier. Asked of the uncomposed entry, every such formal would be an area formal, whose window is
                // the description's own length, so one the clause makes ANY LENGTH would be one character long.
                if (byValue || item.TypeRefName is not null || item.SameAs is not null) data.Demand.CompleteDescriptionAhead(item);
                if (byValue) header.ByValueClass(pname, item);
                formals.Add(new HeaderFormal(item, pos, byValue, optional,
                    LinkageBinder.FormalIsCarrierResident(item, linkageRoots, shared)));
            }
            pos++;
        }

        DataItem? returning = null;
        if (pd.returningClause()?.dataReference() is { } rref)
        {
            using var returningAt = edition.At(rref);   // the RETURNING item's own position, as each USING parameter's
            // SR5: "Data-name-2 shall be defined as a level 01 entry or level 77 entry in the linkage section."
            // §2023:14.2.3 GR6: the returning item's storage is allocated in the activated element; its value transfers out at
            // termination (GR7).
            returning = data.Symbols.IdentifyHeaderOperand(linkageRoots, rref);
            if (returning is null)
                edition.Error(DiagnosticArms.ProcedureHeaderItemNotLinkageRoot.ProcedureDivisionReturningItemNotLevel, prefix,
                    WrittenSource.Of(rref), owner);
            else if (!header.AdmitReturning(rref.GetText(), returning, method))   // SR5 / SR6, §2023:13.18.60.3 SR10
                returning = null;
        }
        return new ProcedureHeader(formals, returning)
        {
            FormalsRefused = formals.Count != parameters.Length,
            ReturningRefused = returning is null && pd.returningClause() is not null,
        };
    }

    /// <summary>The ANY LENGTH placement sweep (ISO §2023:13.18.2.3 SR2/SR3/SR4) over <paramref name="candidates"/>, once the
    /// element's sections and header are bound. SR2: an elementary level-1 LINKAGE entry (<paramref name="linkageRoots"/>) of a
    /// function, a contained program or a method that is not a property method: never an outermost program (a prototype-less
    /// CALL cannot associate arguments with an ANY LENGTH formal, the NOTE) and never a class's factory or instance data. SR3
    /// (contained program, method): referenced in the header as a formal with the by reference phrase (stated or implied; a
    /// BY VALUE formal does not qualify, SR3a) or as the RETURNING item. SR4 (function): as a BY REFERENCE formal only.
    /// A violation clears <see cref="DataItem.IsAnyLength"/> (the IsBased discipline: the item binds as its ordinary
    /// one-character shape under an already-failed compile, never a half-varying state). <paramref name="prefix"/> names the
    /// element in each message ("" for a program or function).
    /// <para>Asked twice, and the second pass over an item changes nothing: of the written entries when the element's header is
    /// bound, so an entry in the wrong place hands no ANY LENGTH clause to a copy; and of the composed forest
    /// (<c>CheckAnyLengthPlacementPass</c>), because a SAME AS clause acts "as though" the description it names "had been coded in
    /// place" (§2023:13.18.49.4 GR1), so the copy answers for the place the clause brings it to.</para></summary>
    internal static void SweepAnyLength(EditionContext edition, IEnumerable<DataItem> candidates, IReadOnlyList<DataItem> linkageRoots,
        ProcedureHeaderOwner owner, IEnumerable<DataItem> byReferenceFormals, DataItem? returningItem, string prefix)
    {
        foreach (var root in candidates)
        {
            if (!root.IsAnyLength) continue;
            using var _ = edition.At(root);   // the entry's own position
            string where = $"{prefix}data item '{root.DisplayName}'";
            if (!linkageRoots.Contains(root))
                edition.Error(DiagnosticArms.AnyLengthPlacement.AnyLengthClauseMaySpecifiedOnlyElementary, where);
            else if (root.Level != 1)   // a level 77 entry; a copy may bring the clause to one (BindEntry asks it of a written clause)
                edition.Error(DiagnosticArms.AnyLengthPlacement.AnyLengthClauseMaySpecifiedOnlyElementaryLevel, where, $"{root.Level:00}");
            else if (root.IsGroup)
                edition.Error(DiagnosticArms.AnyLengthPlacement.SubjectAnyLengthClauseElementaryEntry, where);
            else if (owner == ProcedureHeaderOwner.ClassData)
                edition.Error(DiagnosticArms.AnyLengthPlacement.AnyLengthClauseMaySpecifiedOnlyLinkage, where);
            else if (owner == ProcedureHeaderOwner.OutermostProgram
                && !edition.Relaxed(RelaxedRules.AnyLengthInOutermostProgram, DiagnosticArms.AnyLengthPlacement.AnyLengthClauseMayNotSpecified.With(where)))
            {
                // Reported. Where the mode accepts it, the item is judged below as a contained program's is.
            }
            else if (owner == ProcedureHeaderOwner.PropertyMethod)
                edition.Error(DiagnosticArms.AnyLengthPlacement.AnyLengthClauseMayNotSpecifiedProperty, where);
            else
            {
                bool formal = byReferenceFormals.Any(f => ReferenceEquals(f, root));   // SR3a/SR4: BY REFERENCE only
                bool returning = ReferenceEquals(returningItem, root);
                if (owner == ProcedureHeaderOwner.Function ? !formal : !(formal || returning))
                    edition.Error(owner == ProcedureHeaderOwner.Function
                        ? DiagnosticArms.AnyLengthSubjectNotInHeader.FunctionSubjectAnyLengthClauseReferenced
                        : DiagnosticArms.AnyLengthSubjectNotInHeader.SubjectAnyLengthClauseReferencedProcedure, where);
                else
                    continue;   // conformant: keep the flag. A RETURNING item (SR3b) takes the activator's receiver length at
                                // activation entry (§2023:13.18.2.4 GR1b; ActivatedFormalEmitter.EmitCallMethod, OoSignatureNodes).
            }
            root.RefuseLengthClause();
        }
    }
}
