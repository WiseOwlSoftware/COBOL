// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>
/// ⛔ THE ONE SCREEN OF A PROCEDURE DIVISION HEADER'S FORMAL PARAMETERS AND RETURNING ITEM — the rules
/// of ISO §2023:14.2.2 SR1 / SR5 / SR6 and the §2023:14.2.1 using-phrase format, asked once for every source element that has
/// such a header: <c>LinkageBinder.CallBindLinkage</c> (program and function) and <c>OoDataBinder.BindMethodData</c>
/// (method) do not each carry a private, DIFFERENT subset. Were the program arm to check REDEFINES / BASED on USING items
/// only, the method arm neither, and neither to record which names it has seen, then
/// <c>USING A A</c> would reach the backend as a duplicate member (CS0102) and a REDEFINES / BASED formal would reach it as a
/// missing one (CS0103). The <c>RaisingPhrase.Partition</c> precedent: the header's phrase rules live in ONE place, and
/// each binder is a caller.
/// <list type="bullet">
/// <item><b>SR1</b> — "A particular user-defined word shall not appear more than once as data-name-1", and the entry
/// "shall not contain a BASED clause or a REDEFINES clause" (<see cref="AdmitFormal"/>).</item>
/// <item><b>SR5</b> — the RETURNING item's entry shall not contain a BASED or REDEFINES clause; <b>SR6</b> — it shall
/// not be the same as a formal; and it shall not be an index data item, except a method's
/// (<see cref="CheckReturning"/>).</item>
/// <item><b>§2023:14.2.1</b> — OPTIONAL is printed only in the BY REFERENCE alternative (<see cref="OptionalNeedsByReference"/>).</item>
/// </list>
/// One instance screens one header; the level-01/77-in-the-LINKAGE-SECTION half of SR1 / SR5 is the caller's, because
/// it is decided by the lookup that FINDS the item.
/// </summary>
internal sealed class ProcedureHeaderScreen(EditionContext edition, string where)
{
    /// <summary>The element whose header this screens, as its messages name it.</summary>
    public string Where => where;

    private readonly HashSet<DataItem> _formals = new(ReferenceEqualityComparer.Instance);

    private void Refuse(string requirement, string rule, string? rule1985 = null) =>
        edition.Error(DiagnosticCatalog.ProcedureHeaderParameter,
            // The procedure division header's syntax rules are numbered alike at 2002 (§2002:14.1.2), 2014 (§2014:14.2.2) and 2023
            // (§2023:14.2.2), SR1 to SR13.
            $"{where}: {requirement} ({edition.Edition.CiteRule(rule1985 ?? $"§2002:14.1.2 {rule}", $"§2023:14.2.2 {rule}",
                $"§2002:14.1.2 {rule}", $"§2014:14.2.2 {rule}")})");

    /// <summary>Screen one formal parameter (data-name-1) against SR1. Returns false when the parameter shall not be
    /// admitted as a formal — a repeated one, whose second occurrence would be a second formal of the same item.
    /// A BASED clause is cleared after the report (the flag discipline: the entry binds as an ordinary,
    /// already-diagnosed one, never as a carrier-resident formal over a based backing).</summary>
    public bool AdmitFormal(string written, DataItem item)
    {
        bool admitted = _formals.Add(item);
        if (!admitted)
            Refuse($"data-name-1 '{written}' appears more than once in the USING phrase — "
                + edition.Edition.Cite("\"A particular user-defined word may not appear more than once as data-name-1\"",
                    "\"A particular user-defined word shall not appear more than once as data-name-1\"",
                    y2002: "\"A particular user-defined word shall not appear more than once as data-name-1\"",
                    y2014: "\"A particular user-defined word shall not appear more than once as data-name-1\""), "SR1", "§1985:X.5.1");
        if (item.RedefinesTargetName is not null)
            Refuse($"formal parameter '{written}' shall not contain a REDEFINES clause — "
                + edition.Edition.Cite("\"The data description entry for data-name-1 must not contain a REDEFINES clause\"",
                    "\"The data description entry for data-name-1 shall not contain a BASED clause or a REDEFINES clause\"",
                    y2002: "\"The data description entry for data-name-1 shall not contain a BASED clause or a REDEFINES clause\"",
                    y2014: "\"The data description entry for data-name-1 shall not contain a BASED clause or a REDEFINES clause\""), "SR1", "§1985:X.5.1");
        if (item.IsBased)
        {
            Refuse($"formal parameter '{written}' shall not contain a BASED clause — \"The data description entry for "
                + "data-name-1 shall not contain a BASED clause or a REDEFINES clause\"", "SR1");
            item.IsBased = false;
        }
        return admitted;
    }

    /// <summary>Screen the RETURNING item (data-name-2) against SR5 and SR6, after every formal was admitted, and against the
    /// USAGE clause's list of the places an index data item may be referenced in (<see cref="ReturningIndexItem"/>), which no
    /// rule widens for a program or a function. For a method (<paramref name="method"/>) §2023:9.3.6 rule 6 does ("If the
    /// invocation specifies a returning item and the returning item is usage … INDEX"; §2014:9.3.6 rule 6), and at every
    /// edition the PROPERTY clause defines a GET method of an index item as one whose header has
    /// <c>RETURNING LS-data-name</c> (§2002:13.16.40.3 GR1, §2023:13.18.42.4 GR1).</summary>
    public void CheckReturning(string written, DataItem item, bool method)
    {
        if (!method) ReturningIndexItem(edition, item, $"{where}: RETURNING item '{written}'");
        if (item.RedefinesTargetName is not null)
            Refuse($"RETURNING item '{written}' shall not contain a REDEFINES clause — \"The data description entry "
                + "for data-name-2 shall not contain a BASED clause or a REDEFINES clause\"", "SR5");
        if (item.IsBased)
        {
            Refuse($"RETURNING item '{written}' shall not contain a BASED clause — \"The data description entry for "
                + "data-name-2 shall not contain a BASED clause or a REDEFINES clause\"", "SR5");
            item.IsBased = false;
        }
        if (_formals.Contains(item))
            Refuse($"RETURNING item '{written}' is also a formal parameter — \"Data-name-2 shall not be the same as "
                + "data-name-1\"", "SR6");
    }

    /// <summary>⛔ NO INDEX DATA ITEM IN THE RETURNING PHRASE of a program's or function's procedure division header (a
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
        if (ConstructRegistry.IsAvailable(edition.Edition, Constructs.ProcedureReturning2002) && IntrinsicArgumentRules.ClassOfItem(item) is CobolClass.Index)
            edition.Error(DiagnosticCatalog.IndexDataItemContext, $"{subject} is an index data item "
                + $"({edition.Edition.IndexDataItemRule()})");
    }

    /// <summary>§2023:14.2.2 SR2 — "Each data-name-1 specified in a BY VALUE phrase shall be defined as a data item of class
    /// numeric, message-tag, object, or pointer." The class numeric (fixed-point or floating-point) and the managed
    /// classes (object and the three pointer categories) are the carried legs of the §2023:14.2.3 GR10 detached value copy;
    /// class message-tag is the MCS module (not modeled, so undeclarable). Asked of every BY VALUE formal by BOTH
    /// header arms — the program/function arm and the method arm — so the class set is written once.
    /// <para>⛔ THE CLASS IS ASKED OF THE ONE TABLE-2 CLASSIFIER, never spelled as a PicCategory list:
    /// <see cref="IntrinsicArgumentRules.ClassOfItem"/> is ISO §2023:8.5.2.1's class of a data item, the same answer the
    /// argument side takes (<c>CallOperandScreens.ValueClassScreen</c>, §2023:14.9.4.3 SR22; <c>UdfBinder</c>'s function-argument screen). The list
    /// this replaced read the STORAGE category, and a USAGE INDEX item carries category numeric for its storage model
    /// (<c>PicInfo.IndexItem</c>) while Table 2 puts it in class index, so an index formal passed as BY VALUE; it also
    /// re-diagnosed a recovery profile (no class) that every other screen over the table fails open on.</para>
    /// <para>The refusal names the class through <see cref="IntrinsicArgumentRules.ClassNameOf(DataItem)"/>: a
    /// strongly-typed group is refused because its class is its type-name (§2023:8.5.2.1), and the message says so rather
    /// than the "alphanumeric" <see cref="IntrinsicArgumentRules.ClassOfItem"/> answers for a function argument.</para></summary>
    public void ByValueClass(string written, DataItem item)
    {
        var cls = IntrinsicArgumentRules.ClassOfItem(item);
        if (cls is null or CobolClass.MessageTag or CobolClass.Numeric or CobolClass.Object or CobolClass.Pointer) return;
        edition.Error(DiagnosticCatalog.ByValueFormalClass,
            $"{where}: BY VALUE formal parameter '{written}' is of class {IntrinsicArgumentRules.ClassNameOf(item)}; it shall "
            // Class message-tag is COBOL-2023's: §2002:14.1.2 SR2 and §2014:14.2.2 SR2 name "numeric, object, or pointer".
            + edition.Edition.Cite("be of class numeric, object, or pointer", "be of class numeric, message-tag, object, or pointer",
                y2002: "be of class numeric, object, or pointer", y2014: "be of class numeric, object, or pointer")
            + $" ({EditionInfo.Designated(edition.Edition.CiteFrom2002("§2002:14.1.2 SR2", "§2023:14.2.2 SR2", y2014: "§2014:14.2.2 SR2"))})");
    }

    /// <summary>§2023:14.2.1's using-phrase prints OPTIONAL only inside the BY REFERENCE alternative
    /// (<c>{ [BY REFERENCE] { [OPTIONAL] data-name-1 }… | BY VALUE { data-name-1 }… }…</c>): after a BY VALUE phrase,
    /// <c>OPTIONAL LY</c> continues the BY VALUE alternative, which has no OPTIONAL.</summary>
    public void OptionalNeedsByReference(string written) =>
        edition.Error(DiagnosticCatalog.ProcedureHeaderParameter,
            $"{where}: formal parameter '{written}' is written OPTIONAL after a BY VALUE phrase — the OPTIONAL word "
            + "belongs to the BY REFERENCE alternative of the using-phrase only (ISO §2023:14.2.1)");
}
