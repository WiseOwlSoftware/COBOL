// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Compiler.Binding.Bound.Reports;

/// <summary>
/// ONE operand of the CONTROL clause AS WRITTEN (ISO §2023:13.18.16.3): the data-name, its IN/OF qualifier words in
/// written order (§2023:8.4.2.2), and — SR4 — the optional reference modification, whose leftmost-position and length
/// are integer literals.
/// <para>⛔ THE SAME WRITTEN REFERENCE IS HOW TWO OTHER CLAUSES NAME A CONTROL LEVEL, so the "is this one of the
/// CONTROL clause's operands" test is written down ONCE, here: §2023:13.18.57.3 SR10 — "Data-name-1
/// and data-name-2 may be qualified and reference-modified. If data-name-1 or data-name-2 is reference-modified,
/// leftmost-position and length shall be integer literals. Each data-name-1, data-name-2, and FINAL, if
/// specified, shall be the same as one of the operands of the CONTROL clause of the corresponding report
/// description entry." — and §2023:13.18.54.3 SR8, the same sentence for SUM … RESET ON data-name-3. All three sites
/// previously kept only the base word (TYPE, RESET) or the base word plus qualifiers (CONTROL) and compared by
/// NAME, so <c>CX(1:3)</c> and <c>CX(4:3)</c> were the same operand and the minor control footing silently bound
/// to the major level — the three-arm form of this repo's two-arm-dispatch defect.</para>
/// <para>Equality is over the WRITTEN reference, which is what SR6 makes unique ("Data-name-1 shall be unique in
/// any given CONTROL clause") — and unique it must be TEXTUALLY, because SR6's own second sentence permits two
/// operands to "refer to the same physical data item or to overlapping data items", so the referenced item
/// cannot be what distinguishes them.</para>
/// </summary>
/// <param name="Operand">The data-name and its IN/OF qualifier words, innermost first (§2023:8.4.2.2), as written: only the symbol
/// table resolves it (<c>SymbolTable.IdentifyDataName</c>; docs/rearchitecture/DESIGN-listing.md section 6.7.1, "Step 6b, remainder
/// slice 3").</param>
/// <param name="RefModStart">The reference modification's leftmost-position integer literal; null when the
/// operand is not reference-modified.</param>
/// <param name="RefModLength">Its length integer literal; null both when there is no ref-mod and for
/// §2023:8.4.3.3.2's omitted, bracketed length (the slice then runs to the rightmost position, §2023:8.4.3.3.4 GR5c).</param>
/// <param name="Subscript">The subscripts written on the operand, as the identity of the written reference: integer literals by value
/// (<c>1, 2</c>), any other form by its words, upper-cased and separated by one space (§2023:8.2: COBOL words are case-insensitive;
/// a comma is a separator, §2002:8.3.3.4); empty when none. COBOL-2002 admits them (§2002:5.1.3, §2002:13.16.15.2 SR3 "may be
/// qualified" with the operand's subscription), 2014 and later refuse them (§2014:13.18.16.2 SR3), so a non-empty text is a 2002 operand.</param>
public sealed record ReportControlRef(
    WrittenDataName Operand, string Subscript, int? RefModStart, int? RefModLength)
{
    /// <summary>The identity ISO §2023:13.18.57.3 SR10 requires — "the same as one of the operands of the CONTROL
    /// clause" — which §2023:13.18.54.3 SR8 asks of its own operand in its own words ("Data-name-3 or FINAL shall be
    /// an operand of the CONTROL clause of the current report description"). The record's synthesized equality
    /// cannot serve — the operand's qualifiers are a list, compared by reference — and COBOL words are
    /// case-insensitive (§2023:8.2), so the test is spelled out.</summary>
    public bool SameOperandAs(ReportControlRef other)
    {
        if (!CobolNames.Same(Operand.Name, other.Operand.Name)) return false;
        if (RefModStart != other.RefModStart || RefModLength != other.RefModLength) return false;
        if (Operand.Qualifiers.Count != other.Operand.Qualifiers.Count || Subscript != other.Subscript) return false;
        for (int i = 0; i < Operand.Qualifiers.Count; i++)
            if (!CobolNames.Same(Operand.Qualifiers[i], other.Operand.Qualifiers[i])) return false;
        return true;
    }

    /// <summary>The operand as written — the form every diagnostic about it quotes.</summary>
    public override string ToString()
    {
        var sb = new System.Text.StringBuilder(Operand.Written);
        if (Subscript.Length > 0) sb.Append('(').Append(Subscript).Append(')');
        if (RefModStart is { } s) sb.Append('(').Append(s).Append(':').Append(RefModLength?.ToString() ?? "").Append(')');
        return sb.ToString();
    }
}
