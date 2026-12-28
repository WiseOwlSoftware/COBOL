// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound.Rules;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>
/// The one screen of a procedure division header's formal parameters and RETURNING item, the rules
/// of ISO §2023:14.2.2 SR1 / SR5 / SR6 and the §2023:14.2.1 using-phrase format, asked once for every source element that has
/// such a header: <c>LinkageBinder.CallBindLinkage</c> (program and function) and <c>OoDataBinder.BindMethodData</c>
/// (method) do not each carry a private, different subset. Were the program arm to check REDEFINES / BASED on USING items
/// only, the method arm neither, and neither to record which names it has seen, then
/// <c>USING A A</c> would reach the backend as a duplicate member (CS0102) and a REDEFINES / BASED formal would reach it as a
/// missing one (CS0103). As with <c>RaisingPhrase.Partition</c>, the header's phrase rules live in one place, and
/// each binder is a caller.
/// <list type="bullet">
/// <item><b>SR1</b>, "A particular user-defined word shall not appear more than once as data-name-1", and the entry
/// "shall not contain a BASED clause or a REDEFINES clause" (<see cref="AdmitFormal"/>).</item>
/// <item><b>SR5</b>, the RETURNING item's entry shall not contain a BASED or REDEFINES clause; <b>SR6</b>, it shall
/// not be the same as a formal; and it shall not be an index data item, except a method's
/// (<see cref="AdmitReturning"/>).</item>
/// <item><b>§2023:14.2.1</b>, OPTIONAL is printed only in the BY REFERENCE alternative (<see cref="OptionalNeedsByReference"/>).</item>
/// </list>
/// One instance screens one header; the level-01/77-in-the-LINKAGE-SECTION half of SR1 / SR5 is the caller's, because
/// it is decided by the lookup that finds the item.
/// </summary>
internal sealed class ProcedureHeaderScreen(EditionContext edition, string where)
{
    /// <summary>The element whose header this screens, as its messages name it.</summary>
    public string Where => where;

    private readonly HashSet<DataItem> _formals = new(ReferenceEqualityComparer.Instance);

    private void Refuse(DiagnosticMessage message) => edition.Error(message);

    /// <summary>Screen one formal parameter (data-name-1) against SR1. Returns false when the parameter shall not be
    /// admitted as a formal: a repeated one, whose second occurrence would be a second formal of the same item.
    /// A BASED clause is cleared after the report (the flag discipline: the entry binds as an ordinary,
    /// already-diagnosed one, never as a carrier-resident formal over a based backing).</summary>
    public bool AdmitFormal(string written, DataItem item)
    {
        bool admitted = _formals.Add(item);
        if (!admitted)
            Refuse(DiagnosticArms.ProcedureHeaderParameter.DataName1AppearsMoreThan.With(where, written));
        if (item.RedefinesTargetName is not null)
            Refuse(DiagnosticArms.ProcedureHeaderParameter.FormalParameterNotContainRedefinesClause.With(where, written));
        if (item.IsBased)
        {
            Refuse(DiagnosticArms.ProcedureHeaderParameter.FormalParameterNotContainBasedClause.With(where, written));
            item.IsBased = false;
        }
        return admitted;
    }

    /// <summary>Screen the RETURNING item (data-name-2) against SR5 and SR6, after every formal was admitted, and against the
    /// USAGE clause's list of the places an index data item may be referenced in (<see cref="ReturningIndexItem"/>), which no
    /// rule widens for a program or a function. For a method (<paramref name="method"/>) §2023:9.3.6 rule 6 does ("If the
    /// invocation specifies a returning item and the returning item is usage … INDEX"; §2014:9.3.6 rule 6), and at every
    /// edition the PROPERTY clause defines a GET method of an index item as one whose header has
    /// <c>RETURNING LS-data-name</c> (§2002:13.16.40.3 GR1, §2023:13.18.42.4 GR1). Returns false when the item shall not be admitted: it is
    /// a formal parameter too.</summary>
    public bool AdmitReturning(string written, DataItem item, bool method)
    {
        if (!method) ReturningIndexItem(edition, item, $"{where}: RETURNING item '{written}'");
        if (item.RedefinesTargetName is not null)
            Refuse(DiagnosticArms.ProcedureHeaderParameter.ReturningItemNotContainRedefinesClause.With(where, written));
        if (item.IsBased)
        {
            Refuse(DiagnosticArms.ProcedureHeaderParameter.ReturningItemNotContainBasedClause.With(where, written));
            item.IsBased = false;
        }
        if (!_formals.Contains(item)) return true;
        Refuse(DiagnosticArms.ProcedureHeaderParameter.ReturningItemAlsoFormalParameterData.With(where, written));
        return false;
    }

    /// <summary>No index data item in the RETURNING phrase of a program's or function's procedure division header (a
    /// header is no statement; a CALL statement's RETURNING phrase is asked with every other name a statement writes,
    /// <see cref="ExplicitReferenceRules"/>). §2023:13.18.60.3 SR10 (§2014:13.18.60.2 SR10, §2002:13.16.58.2 SR9) closes the list: "An index data item
    /// may be referenced explicitly only in a SEARCH or SET statement, a relation condition, an intrinsic function argument, an
    /// inline method invocation argument, the USING phrase of a procedure division header, or the USING phrase of a CALL or
    /// INVOKE statement". The rules beside it admit a pointer in "a CALL statement" and "a procedure division header" whole
    /// (SR8, SR9), so the USING phrase is named here because the other one is not meant.</summary>
    /// <param name="edition">The edition in force and its diagnostics.</param>
    /// <param name="item">The data item the RETURNING phrase names.</param>
    /// <param name="subject">The reference, as the message opens.</param>
    private static void ReturningIndexItem(EditionContext edition, DataItem item, string subject)
    {
        // COBOL-85 has no RETURNING phrase: its edition gate is the one report there.
        if (ConstructRegistry.IsAvailable(edition.Edition, Constructs.ProcedureReturning2002) && ItemClass.ClassOfItem(item) is Table2Class.Index)
            edition.Error(DiagnosticArms.IndexDataItemContext.IndexDataItem, subject, edition.Edition.IndexDataItemRule());
    }

    /// <summary>§2023:14.2.2 SR2: "Each data-name-1 specified in a BY VALUE phrase shall be defined as a data item of class
    /// numeric, message-tag, object, or pointer." The class numeric (fixed-point or floating-point) and the managed
    /// classes (object and the three pointer categories) are the carried legs of the §2023:14.2.3 GR10 detached value copy;
    /// class message-tag (COBOL-2023's MCS usage) is admitted too. Asked of every BY VALUE formal by both
    /// header arms (the program/function arm and the method arm) so the class set is written once.
    /// <para>The class is asked of the one Table 2 classifier, never spelled as a PicCategory list:
    /// <see cref="ItemClass.ClassOfItem"/> is ISO §2023:8.5.2.1's class of a data item, the same answer the
    /// argument side takes (<c>CallOperandScreens.ValueClassScreen</c>, §2023:14.9.4.3 SR22; <c>UdfBinder</c>'s function-argument screen). A
    /// list read off the storage category would be wrong: a USAGE INDEX item carries category numeric for its storage model
    /// (<c>PicInfo.IndexItem</c>) while Table 2 puts it in class index, so it would pass as BY VALUE. A recovery profile (no class)
    /// is let through, as every other screen over the table does.</para>
    /// <para>The refusal names the class through <see cref="OperandClass.ClassNameOf(DataItem)"/>: a
    /// strongly-typed group is refused because its class is its type-name (§2023:8.5.2.1), and the message says so rather
    /// than the "alphanumeric" <see cref="ItemClass.ClassOfItem"/> answers for a function argument.</para></summary>
    public void ByValueClass(string written, DataItem item)
    {
        var cls = ItemClass.ClassOfItem(item);
        if (cls is null or Table2Class.MessageTag or Table2Class.Numeric or Table2Class.Object or Table2Class.Pointer) return;
        // Class message-tag is COBOL-2023's: §2002:14.1.2 SR2 and §2014:14.2.2 SR2 name "numeric, object, or pointer".
        edition.Error(DiagnosticArms.ByValueFormalClass.ValueFormalParameterClassClassNumeric, where, written,
            OperandClass.ClassNameOf(item));
    }

    /// <summary>§2023:14.2.1's using-phrase prints OPTIONAL only inside the BY REFERENCE alternative
    /// (<c>{ [BY REFERENCE] { [OPTIONAL] data-name-1 }… | BY VALUE { data-name-1 }… }…</c>): after a BY VALUE phrase,
    /// <c>OPTIONAL LY</c> continues the BY VALUE alternative, which has no OPTIONAL.</summary>
    public void OptionalNeedsByReference(string written) =>
        edition.Error(DiagnosticArms.ProcedureHeaderParameter.FormalParameterWrittenOptionalAfterValue, where, written);
}
