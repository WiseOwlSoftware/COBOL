// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Frontend.Common;

#pragma warning disable CS8524 // an unnamed value of DataClauseKind is no clause and throws; DescriptionRuleSet.cs says more

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>
/// The one copy of a data description from the entry that wrote it to an item that has it "as though" it were written there: the subject of a
/// TYPE or SAME AS clause, a subordinate that either reproduces, and a compiler temporary. <see cref="DescriptionRuleSet"/> says which clauses
/// travel to which receiver, and <see cref="CopierOf"/> which properties of <see cref="DataItem"/> hold each clause.
/// <para>A property that holds an operand or an effect of a clause is copied by that clause's copier here. A property that no clause sets (the
/// identity of the item, its place in the tree, what a pass resolves or computes in the item's own scope) is not copied.</para>
/// <para>The receiver's own clause wins. §2023:13.16.3 SR12 and SR14 leave the subject of SAME AS or TYPE almost none that can meet a copied
/// one: VALUE (§2023:13.18.57.4 GR3), BASED (GR4) and the validation-clauses, beside TYPE.</para>
/// </summary>
internal static class DescriptionCopier
{
    /// <summary>One clause's copy, from the entry that holds it to the receiver.</summary>
    private delegate void ClauseCopier(in Source from, DataItem to);

    /// <summary>The entry a description is copied from, and its PICTURE side: what the entry holds, or what it held before the usage walk
    /// rewrote it, when a constant's length phrase completed the entry ahead of the pipeline
    /// (<see cref="DataBinder.CopyClauseDescription"/>). The validation-clauses as written are in the source element's clause syntax, which a
    /// copy to a temporary, given none of them, has no need of.</summary>
    private readonly record struct Source(DataItem Entry, DescriptionDemand.PictureAsWritten PictureSide, ClauseSyntax? Syntax);

    /// <summary>Gives <paramref name="to"/>, a <paramref name="receiver"/>, the description <paramref name="from"/> has.
    /// <paramref name="picAsWritten"/> is the PICTURE side of <paramref name="from"/> as written, when it no longer holds it.</summary>
    internal static void Copy(DataItem from, DataItem to, DescriptionReceiver receiver, DescriptionDemand.PictureAsWritten? picAsWritten = null,
        ClauseSyntax? syntax = null)
    {
        var source = new Source(from, picAsWritten ?? new DescriptionDemand.PictureAsWritten(from.Pic, from.PicIsUsageSynthesized, from.Pending), syntax);
        foreach (var kind in DescriptionRuleSet.Clauses)
            if (DescriptionRuleSet.CarryOf(receiver, kind) is ClauseCarry.Carried) CopierOf(kind)(in source, to);
    }

    /// <summary>A new item for a subordinate of a copied description: what it has beside the clauses, which are the name and the position of the
    /// entry <paramref name="from"/> and its OCCURS clause, or <paramref name="table"/> in place of that clause. The OCCURS specification is
    /// copied and not shared: the DEPENDING object and the capacity register are resolved for each table where it stands.</summary>
    internal static DataItem NewMember(DataItem from, int level, (int? Occurs, OccursSpec? Spec)? table = null) => new()
    {
        Level = level,
        DeclaredAt = from.DeclaredAt,
        CobolName = from.CobolName,
        WrittenName = from.WrittenName,
        ClrName = from.ClrName,   // the base name: AddMember allocates the item's own among its siblings
        Occurs = table is { } given ? given.Occurs : from.Occurs,
        OccursSpec = table is { } own ? own.Spec : from.OccursSpec is { } spec ? DataBinder.CloneOccursSpec(spec) : null,
    };

    /// <summary>The properties that hold each clause. A clause no receiver is given by a copy has none.</summary>
    private static ClauseCopier CopierOf(DataClauseKind kind) => kind switch
    {
        DataClauseKind.Picture => CopyPicture,
        DataClauseKind.Usage => CopyUsage,
        DataClauseKind.GroupUsage => CopyGroupUsage,
        DataClauseKind.Sign => CopySign,
        DataClauseKind.Value => CopyValue,
        DataClauseKind.Synchronized => CopySynchronized,
        DataClauseKind.Aligned => CopyAligned,
        DataClauseKind.Type => CopyType,
        DataClauseKind.Based => CopyBased,
        DataClauseKind.Justified => CopyJustified,
        DataClauseKind.BlankWhenZero => CopyBlankWhenZero,
        DataClauseKind.AnyLength => CopyAnyLength,
        DataClauseKind.DynamicLength => CopyDynamicLength,
        DataClauseKind.Property => CopyProperty,
        DataClauseKind.Validation => CopyValidation,
        DataClauseKind.Occurs or DataClauseKind.Redefines or DataClauseKind.External or DataClauseKind.Global or DataClauseKind.ConstantRecord
            or DataClauseKind.Typedef or DataClauseKind.SelectWhen or DataClauseKind.SameAs
            or DataClauseKind.None or DataClauseKind.Unrecognized => throw DescriptionRuleSet.NoClause(kind),
    };

    /// <summary>PICTURE (§2023:13.18.40): the analyzed profile with what is known of its origin, written or implied by the VALUE clause ("that
    /// implicit PICTURE clause becomes part of the description of the subject of the entry", §2023:13.18.57.4 GR3) or by a picture-less usage,
    /// and what the usage walk still owes it. The character-string travels on a condition of its own: §2023:13.16.3 SR8's recovery clears the
    /// profile and keeps the string, which the later screens name.</summary>
    private static void CopyPicture(in Source from, DataItem to)
    {
        bool takesPicture = to.Pic is null && from.PictureSide.Pic is not null;
        from.PictureSide.GiveTo(to);
        if (takesPicture) to.PicIsValueImplied = from.Entry.PicIsValueImplied;
        to.PictureText ??= from.Entry.PictureText;
    }

    /// <summary>USAGE (§2023:13.18.60) with its WITH NO SIGN phrase, which the general format prints inside the clause
    /// (§2023:13.18.60.2), and the prototype its TO phrase names with what that lets the pointer contain (GR25, GR26). The name is one of the
    /// element that wrote the entry: a temporary made after it was resolved (a function's result, §2023:8.4.3.2.4 GR1) stands in an element whose own
    /// REPOSITORY may give the word another prototype, or none. A copy made before has none to give, and is resolved with its forest.</summary>
    private static void CopyUsage(in Source from, DataItem to)
    {
        to.OwnUsage ??= from.Entry.OwnUsage;
        to.OwnNoSign |= from.Entry.OwnNoSign;
        to.RestrictedPrototype ??= from.Entry.RestrictedPrototype;
        to.PointerRestrictionIdentity ??= from.Entry.PointerRestrictionIdentity;
    }

    /// <summary>GROUP-USAGE (§2023:13.18.29), which makes the item a bit or a national group: its class, its category and the unit its length
    /// counts in, and through §2023:13.16.4 GR1 and GR2 those of every group under it.</summary>
    private static void CopyGroupUsage(in Source from, DataItem to)
    {
        if (to.GroupUsage is GroupUsage.None) to.GroupUsage = from.Entry.GroupUsage;
    }

    /// <summary>SIGN (§2023:13.18.52).</summary>
    private static void CopySign(in Source from, DataItem to) => to.OwnSign ??= from.Entry.OwnSign;

    /// <summary>VALUE (§2023:13.18.63) in either of its formats, of which an entry writes one, and the entry that wrote it: the rules about a
    /// VALUE clause and its group (§2023:13.18.63.3 SR13, SR14) are asked of that entry and not of each copy.</summary>
    private static void CopyValue(in Source from, DataItem to)
    {
        if (to.RawValue is null && to.TableValues is null)   // §2023:13.18.57.4 GR3: the subject's own is used
        {
            if (from.Entry.RawValue is not null || from.Entry.TableValues is not null) to.ValueCopiedFrom = from.Entry;
            to.TableValues = from.Entry.TableValues;
        }
        to.RawValue ??= from.Entry.RawValue;
    }

    /// <summary>SYNCHRONIZED (§2023:13.18.55) with its phrase.</summary>
    private static void CopySynchronized(in Source from, DataItem to) => to.Synchronized ??= from.Entry.Synchronized;

    /// <summary>ALIGNED (§2023:13.18.1), and the level 1 alignment a TYPE clause gave the source (§2023:13.18.57.4 GR2 d)), which is part of
    /// the description a SAME AS clause or a reproduced subordinate copies.</summary>
    private static void CopyAligned(in Source from, DataItem to)
    {
        to.IsAligned |= from.Entry.IsAligned;
        to.AlignedAsLevelOne |= from.Entry.AlignedAsLevelOne;
    }

    /// <summary>TYPE (§2023:13.18.57), as the identity of the type (§2023:8.5.3): its clause is expanded before its entry is copied.</summary>
    private static void CopyType(in Source from, DataItem to)
    {
        to.TypeName ??= from.Entry.TypeName;
        to.TypeDeclaration ??= from.Entry.TypeDeclaration;
        to.StrongType |= from.Entry.StrongType;
    }

    /// <summary>BASED (§2023:13.18.5). §2023:13.18.57.4 GR4 says whose clause it is when the subject writes one too; both say the same. The
    /// level and the section the clause needs are asked of the receiver's place (<c>TypeExpansion.ScreenComposedBased</c>).</summary>
    private static void CopyBased(in Source from, DataItem to) => to.IsBased |= from.Entry.IsBased;

    /// <summary>JUSTIFIED (§2023:13.18.32).</summary>
    private static void CopyJustified(in Source from, DataItem to) => to.Justified |= from.Entry.Justified;

    /// <summary>BLANK WHEN ZERO (§2023:13.18.8).</summary>
    private static void CopyBlankWhenZero(in Source from, DataItem to) => to.BlankWhenZero |= from.Entry.BlankWhenZero;

    /// <summary>ANY LENGTH (§2023:13.18.2). §2023:13.18.2.3 SR2 to SR4 are asked of the receiver's place, and clear it where they fail.</summary>
    private static void CopyAnyLength(in Source from, DataItem to) => to.IsAnyLength |= from.Entry.IsAnyLength;

    /// <summary>DYNAMIC LENGTH (§2023:13.18.19) with its maximum size (§2023:8.5.1.10.1) and its dynamic-length-structure-name.</summary>
    private static void CopyDynamicLength(in Source from, DataItem to)
    {
        if (to.IsDynamicLength || !from.Entry.IsDynamicLength) return;
        to.IsDynamicLength = true;
        to.DynMaxSize = from.Entry.DynMaxSize;
        to.DynStructure = from.Entry.DynStructure;
    }

    /// <summary>PROPERTY (§2023:13.18.42).</summary>
    private static void CopyProperty(in Source from, DataItem to) => to.Property ??= from.Entry.Property;

    /// <summary>The validation-clauses (§2023:13.16.2), the receiver's own beside the copied.</summary>
    private static void CopyValidation(in Source from, DataItem to)
    {
        var syntax = from.Syntax!;
        if (syntax.ValidationOf(from.Entry) is { } validation) syntax.SetValidation(to, ValidationClauses.Compose(to, syntax.ValidationOf(to), validation));
    }
}
