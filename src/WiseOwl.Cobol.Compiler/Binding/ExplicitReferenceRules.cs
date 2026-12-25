// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>The USAGE syntax rules that list the only places a data item may be referenced explicitly: a program-pointer
/// (§2023:13.18.60.3 SR8), a data-pointer (SR9) and an index data item (SR10; §1985:VI.5.14.3 SR5). "An explicit reference in
/// a procedure division statement occurs when the name of the item is written in that procedure division statement"
/// (§2023:8.4.5), so a statement outside the list that names such an elementary item breaks the rule, whatever the statement's
/// own rules say of its operand. No such list is printed for a function-pointer or a message-tag data item, and a group that
/// holds any of them is referenced by its own name.</summary>
/// <remarks>Asked by the statements whose own rules admit an operand of any class: WRITE, REWRITE and RELEASE of a
/// record-name, and SEARCH of its table. Every other statement's class rules refuse these operands where the list does.
/// EVALUATE is not one of them: it forms a relation condition from each pair of subject and object
/// (§2023:14.9.13.4 GR4a.6).</remarks>
internal static class ExplicitReferenceRules
{
    /// <summary>Why <paramref name="statement"/> may not name <paramref name="item"/>, or null when it may.</summary>
    public static string? Refusal(EditionInfo edition, DataItem item, string statement)
    {
        if (item.IsGroup) return null;
        if (item.OperandPic?.Category is PicCategory.ProgramPointer)
            return "a program-pointer data item may be referenced explicitly only in a CALL, INITIALIZE, INVOKE or SET "
                + "statement, a relation condition, a procedure division header, the argument list of an inline method "
                + $"invocation or a function-identifier, and {statement} is none of these ("
                + edition.CiteFrom2002("§2002:13.16.58.2 SR7", "§2023:13.18.60.3 SR8", y2014: "§2014:13.18.60.2 SR8") + ")";
        if (item.OperandPic?.Category is PicCategory.Pointer)
            return "a data-pointer data item may be referenced explicitly only in a CALL, INITIALIZE, INVOKE, SET or FREE "
                + "statement, a relation condition, a procedure division header, the argument list of an inline method "
                + $"invocation, a function-identifier or the RETURNING phrase of ALLOCATE, and {statement} is none of these ("
                + edition.CiteFrom2002("§2002:13.16.58.2 SR8", "§2023:13.18.60.3 SR9", y2014: "§2014:13.18.60.2 SR9") + ")";
        // The index list alone names SEARCH.
        if (IntrinsicArgumentRules.ClassOfItem(item) == CobolClass.Index && !statement.StartsWith("SEARCH", StringComparison.Ordinal))
            return $"an index data item may be referenced explicitly only where its rule lists, and {statement} is not there ("
                + edition.IndexDataItemRule() + ")";
        return null;
    }
}
