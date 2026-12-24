// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

/// <summary>Which sort-merge statement's key rules apply — each prints the same admissibility rule in its own
/// syntax rules, in its own words.</summary>
internal enum SortKeyRules
{
    /// <summary>SORT Format 1 (file) — §2023:14.9.40.3 SR6.</summary>
    FileSort,
    /// <summary>SORT Format 2 (table) — §2023:14.9.40.3 SR14.</summary>
    TableSort,
    /// <summary>MERGE — §2023:14.9.24.3 SR4.</summary>
    Merge,
}

/// <summary>⛔ THE ONE KEY-ADMISSIBILITY PREDICATE of the sort-merge verbs: which data items
/// may be a KEY, asked of the DATA DESCRIPTION alone, by the three statements that name keys. The rule is printed
/// three times — §2023:14.9.40.3 SR6 (SORT Format 1), §2023:14.9.40.3 SR14 (Format 2) and §2023:14.9.24.3 SR4 (MERGE) — and each
/// copy lists the same four shapes in slightly different words, so the statements would enforce whichever one
/// they remembered: the file verbs would ask only whether the key has a character image (which happens to catch a
/// dynamic-length item, and with the wrong diagnosis), the table sort would ask nothing at all, and a BOOLEAN key, a
/// POINTER key and an occurs-depending group key would compile clean in every one of them. Written once, here, so a fourth
/// shape is one arm and the three callers cannot drift apart.
/// <para>The arms, with the rule each is:</para>
/// <list type="bullet">
///   <item><b>OCCURS</b> — SORT Format 1 SR6 b) and f) ("Key data names shall not be subject to any OCCURS clauses";
///     "None of the data items identified by key data-names may be described by an entry that either contains an
///     OCCURS clause or is subordinate to an entry that contains an OCCURS clause"), MERGE SR4 b) and f). Format 2
///     has no such arm HERE: its keys lie inside the table, whose own OCCURS is the point, and SR14 e) — an OCCURS
///     BETWEEN the key and data-name-2 — is asked of the walk to data-name-2 (<c>SortBinder.KeyUnderInnerOccurs</c>).</item>
///   <item><b>Class</b> — SR6 c) / SR4 c): "Key data items shall not be of the class boolean, message-tag, object, or
///     pointer"; SR14 c): "boolean, object, or pointer" — and the table form refuses a message-tag key too, on §2023:8.8.4.2.14's
///     equality-only comparison. The class is the OPERAND's (<see cref="DataItem.OperandPic"/>,
///     the ONE operand-category reader), so a bit GROUP is the boolean operand §2023:13.18.29.4 GR1b makes it.</item>
///   <item><b>Shape</b> — SR6 d) / SR4 d): a variable-length group, an occurs-depending-on data item, a
///     dynamic-length elementary item, or an item subordinate to a dynamic-capacity table; SR14 d): a variable-length
///     group or an occurs-depending GROUP item (§2023:13.18.38.4 GR8 — a group with an entry subordinate to it that
///     specifies the DEPENDING phrase). A group holding an occurs-depending table is refused by every statement: its
///     length is not fixed, and the file verbs' SR6 e) takes "the same byte positions" as the key in every record.</item>
/// </list></summary>
internal static class SortKeyAdmission
{
    /// <summary>The syntax rule that prints the key rules of <paramref name="rules"/>, as a diagnostic cites it
    /// ("ISO §2023:14.9.40.3 SR6"; the lettered sub-rule follows) — the ONE place the statement-to-clause map is written,
    /// read by this predicate and by <c>SortMergePhraseBinder.SortAddFileKeys</c>'s own key screens (record membership, OCCURS
    /// position), so a MERGE key refusal never quotes SORT's clause.</summary>
    public static string Clause(SortKeyRules rules, EditionInfo edition) => rules switch
    {
        SortKeyRules.FileSort => edition.Cite("§1985:XI.4.4.3 SR4", "ISO §2023:14.9.40.3 SR6",
            y2002: "ISO §2002:14.8.36.2 SR6", y2014: "ISO §2014:14.9.36.2 SR6"),
        SortKeyRules.TableSort => edition.CiteFrom2002("ISO §2002:14.8.36.2 SR14", "ISO §2023:14.9.40.3 SR14", "ISO §2014:14.9.36.2 SR14"),
        _ => edition.Cite("§1985:XI.4.1.3 SR4", "ISO §2023:14.9.24.3 SR4",
            y2002: "ISO §2002:14.8.23.2 SR4", y2014: "ISO §2014:14.9.23.2 SR4"),
    };

    /// <summary>The lettered sub-rule of the key rule that is the same obligation in both printings, in the edition in force:
    /// COBOL-85 letters the record-membership rule a), the group-with-ODO rule c), the OCCURS rule e) and the
    /// minimum-record-size rule f); 2023 letters them a), d), b) and f), and g).</summary>
    public static string Occurs(EditionInfo edition) => edition.Cite("e)", "b) and f)", y2002: "f)", y2014: "f)");

    /// <summary>The 1985 and 2023 letter of the minimum-record-size sub-rule.</summary>
    public static string MinimumSize(EditionInfo edition) => edition.Cite("f)", "g)", y2002: "g)", y2014: "g)");

    /// <summary>The refusal text for <paramref name="key"/> under <paramref name="rules"/> — the violated rule quoted
    /// with its clause — or <see langword="null"/> when the key is admissible. The first violation in the order the
    /// rules are printed (b/f, c, d); one is enough to refuse, and naming the others would only restate it.</summary>
    public static string? Violation(DataItem key, SortKeyRules rules, EditionInfo edition)
    {
        string name = key.DisplayName;
        string clause = Clause(rules, edition);
        string verb = rules == SortKeyRules.Merge ? "MERGE" : "SORT";

        // SR6 b) / f): subject to OCCURS — its own entry or any entry above it. The file verbs only (see the type).
        if (rules != SortKeyRules.TableSort && key.IsTableElement)
        {
            // The level nearest the key — the table levels come from DataItem (the one arity walk).
            var n = key.SubscriptLevels()[^1];
            return $"{verb} key '{name}' is "
                + (ReferenceEquals(n, key) ? "described with an OCCURS clause" : $"subordinate to '{n.DisplayName}', "
                    + "which carries an OCCURS clause")
                + edition.Cite(
                    // SORT's SR4 e words it with "which" (§1985:XI.4.4.3), MERGE's with "that" (§1985:XI.4.1.3).
                    $": \"None of the data items identified by key data-names can be described by an entry {Relative1985(verb)} either "
                    + $"contains an OCCURS clause or is subordinate to an entry {Relative1985(verb)} contains an OCCURS clause\"",
                    ": \"Key data names shall not be subject to any OCCURS clauses\" and \"None of the data items "
                    + "identified by key data-names may be described by an entry that either contains an OCCURS clause "
                    + "or is subordinate to an entry that contains an OCCURS clause\"",
                    y2002: OccursOnlyRule, y2014: OccursOnlyRule)
                + $" ({clause} {Occurs(edition)})";
        }

        // SR6 c) / SR14 c): the key's CLASS.
        string? cls = key.OperandPic?.Category switch
        {
            PicCategory.Boolean => "boolean",
            PicCategory.ObjectReference => "object",
            PicCategory.Pointer or PicCategory.ProgramPointer or PicCategory.FunctionPointer => "pointer",
            PicCategory.MessageTag => "message-tag",
            _ => null,
        };
        // SR14 c) does not list message-tag, but a key is ORDERED and §2023:8.8.4.2.14 defines the message-tag comparison for
        // equality alone ("may be compared with another operand of class message-tag"; a tag has no order), so the table
        // form is refused on that ground.
        if (cls == "message-tag" && rules == SortKeyRules.TableSort)
            return $"{verb} key '{name}' is of class message-tag, which has no ordering: a message-tag operand "
                + "\"may be compared with another operand of class message-tag\" for equality only, and a sort key "
                + "is ordered (ISO §2023:8.8.4.2.14; " + clause + ")";
        if (cls is not null && !edition.HasClassNational)
            return $"{verb} key '{name}' is of class {cls}, and the classes of COBOL-85 data are alphabetic, numeric and alphanumeric (§1985:IV.4.3.3)";
        if (cls is not null)
            return $"{verb} key '{name}' is of class {cls}: \"Key data items shall not be of "
                + (rules == SortKeyRules.TableSort ? "class boolean, object, or pointer"
                    : edition.Choose("class boolean, object, or pointer", "the class boolean, message-tag, object, or pointer",
                        y2002: "class boolean, object, or pointer", y2014: "class boolean, object, or pointer"))
                + $"\" ({clause} c))";

        // An index data item: a KEY phrase references its key explicitly, and no edition's list of the contexts an index
        // data item may be referenced in names a sort or merge key (§2023:13.18.60.3 SR10; §1985:VI.5.14.3 SR5).
        if (!key.IsGroup && IntrinsicArgumentRules.ClassOfItem(key) == CobolClass.Index)
            return $"{verb} key '{name}' is an index data item: "
                + edition.Cite(
                    "\"An index data item can be referenced explicitly only in a SEARCH or SET statement, a relation condition, "
                    + "the USING phrase of a Procedure Division header, or the USING phrase of a CALL statement\" (§1985:VI.5.14.3 SR5; ",
                    IndexDataItemRule("ISO §2023:13.18.60.3 SR10"),
                    y2002: IndexDataItemRule("ISO §2002:13.16.58.2 SR9"), y2014: IndexDataItemRule("ISO §2014:13.18.60.2 SR10"))
                + clause + ")";

        // SR6 d) / SR14 d): the key's SHAPE — its length must not vary.
        string? shape = null;
        if (key.IsDynamicLength)
            shape = rules == SortKeyRules.TableSort ? null : "a dynamic-length elementary item";   // SR14 d) names groups only
        else if (key.IsGroup && DataItem.HasVariableLengthSubordinate(key))
            shape = edition.CiteFrom2014("a variable-length group (ISO §2014:8.5.1.9)", "a variable-length group (ISO §2023:8.5.1.12.1)");
        else if (key.IsGroup && DataItem.DescendantsOf(key).Any(d => d.OccursSpec is { Depending: not null }))
            shape = edition.Cite("an occurs-depending group item (a group item that contains a variable occurrence data item)",
                "an occurs-depending group item (ISO §2023:13.18.38.4 GR8)",
                y2002: "an occurs-depending group item, a variable-length data item (ISO §2002:13.16.36.3 GR8)",
                y2014: "an occurs-depending group item (ISO §2014:13.18.38.3 GR8)");
        if (shape is not null)
        {
            string quoted = "A key data item shall not " + rules switch
            {
                SortKeyRules.TableSort => "reference a variable-length group or an occurs-depending group item",
                // SORT Format 1 SR6 d) and MERGE SR4 d) list the same four shapes; MERGE's copy has a comma before
                // "or an item subordinate" and SORT's has none, and the quote is the clause's, verbatim.
                SortKeyRules.Merge => "be a variable-length group, an occurs-depending-on data item, a dynamic-length "
                    + "elementary item, or an item subordinate to a dynamic-capacity table",
                _ => "be a variable-length group, an occurs-depending-on data item, a dynamic-length elementary item "
                    + "or an item subordinate to a dynamic-capacity table",
            };
            quoted = $"\"{quoted}\" ({clause} d))";
            // COBOL-85 prints one sentence, about an occurs-depending group alone (§1985:XI.4.4.3 SR4c, §1985:XI.4.1.3 SR4c); the shapes a
            // variable-length group and a dynamic-length item are COBOL-2014's. COBOL-2002 prints one sentence for the three rules
            // (§2002:14.8.36.2 SR6d, SR14d, and §2002:14.8.23.2 SR4d).
            return $"{verb} key '{name}' is {shape}: "
                + edition.Cite("\"The data items identified by key data-names must not be group items that contain variable occurrence data "
                        + $"items\" ({clause} c))",
                    quoted,
                    y2002: $"\"The data items identified by key data-names shall not be variable-length data items\" ({clause} d))", y2014: quoted);
        }
        return null;
    }

    /// <summary>The OCCURS sub-rule of the key rule at COBOL-2002 and 2014 (§2002:14.8.36.2 SR6f, §2014:14.9.36.2 SR6f, and the
    /// MERGE twins SR4f): those editions letter the subscript sub-rule b) differently, so the one sentence is f).</summary>
    private const string OccursOnlyRule = ": \"None of the data items identified by key data-names may be described by an entry that either "
        + "contains an OCCURS clause or is subordinate to an entry that contains an OCCURS clause\"";

    /// <summary>The index-data-item rule a key phrase may not break, in the words of 2002 and later, closed by
    /// <paramref name="clause"/> (the edition's own designator).</summary>
    private static string IndexDataItemRule(string clause) =>
        "\"An index data item may be referenced explicitly only in a SEARCH or SET statement, a relation condition, an "
        + "intrinsic function argument, an inline method invocation argument, the USING phrase of a procedure division "
        + $"header, or the USING phrase of a CALL or INVOKE statement\" ({clause}; ";

    /// <summary>The relative pronoun COBOL-85's key rule prints: "which" in the SORT statement's SR4 e (§1985:XI.4.4.3), "that" in the
    /// MERGE statement's (§1985:XI.4.1.3).</summary>
    private static string Relative1985(string verb) => verb == "SORT" ? "which" : "that";
}
