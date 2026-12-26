// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary>
/// The comparison class that selects which collating sequence applies to an operand: the one place the rule is
/// written down. ISO §2023:8.8.4.2 gives one comparison clause per class and only two of them consult a sequence:
/// §2023:8.8.4.2.7 (alphanumeric, the alphanumeric sequence), §2023:8.8.4.2.9 (national, "the collating sequence of
/// characters specified for the current national program collating sequence"), §2023:8.8.4.2.8 (boolean, "a comparison
/// of their boolean value, regardless of their usage", never collated) and §2023:8.8.4.2.4 (numeric, algebraic, never
/// collated). §2023:14.9.40.4 GR5 / §2023:14.9.24.4 GR5 say the same thing for SORT/MERGE keys in one sentence: "The
/// alphanumeric collating sequence that applies to the comparison of key data items of class alphabetic and class
/// alphanumeric, and the national collating sequence that applies to the comparison of key data items of class
/// national, are each separately determined …".
/// <para>Every consumer picks its own rendering from this one classification (the relation-condition renderer's
/// trailing <c>__COLLATE</c>/<c>__COLLATE_NAT</c> argument, the table sort's comparer argument, the file sort's
/// runtime key descriptor) but none of them re-decides which class an operand is (a SORT key
/// comparator without a national arm, or one that gives boolean keys the alphanumeric weights, would misorder them).</para>
/// </summary>
public enum CollatingClass
{
    /// <summary>Class alphabetic / alphanumeric (and the edited categories, which compare as alphanumeric), plus
    /// every ordinary GROUP operand, §2023:8.8.4.2.1 "For comparison, an alphanumeric group item shall be treated as an
    /// elementary alphanumeric data item. A class alphabetic operand shall be treated as though it were an operand
    /// of class alphanumeric." (The source of this is not §2023:8.8.4.2.3 SR2: SR2 is the identifier-class syntax
    /// rule and says nothing about groups.)
    /// </summary>
    Alphanumeric,

    /// <summary>Class national (§2023:8.8.4.2.9), including a national GROUP, which operates as an elementary item of
    /// PICTURE N(m) (§2023:13.18.29.4 GR2b).</summary>
    National,

    /// <summary>Class boolean (§2023:8.8.4.2.8), including a bit GROUP (§2023:13.18.29.4 GR1b).</summary>
    Boolean,

    /// <summary>Class numeric (§2023:8.8.4.2.4): algebraic comparison by value, regardless of usage.</summary>
    Numeric,
}
