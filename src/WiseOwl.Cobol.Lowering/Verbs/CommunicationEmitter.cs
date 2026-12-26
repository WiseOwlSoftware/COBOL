// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Verbs;


/// <summary>
/// ⛔ THE COMPILER HALF OF THE COMMUNICATION FACILITY (ISO/IEC 1989:2002 Annex A; docs/rearchitecture/DESIGN-communication-facility.md §5). Every statement renders one
/// call of <c>WiseOwl.Cobol.Runtime.Communication.MessageControl</c>: the CD's area goes over as its image, through <see cref="RecordAreaImage.Of"/>, the one record-area channel, and
/// the image the call returns comes back through <see cref="SequentialIoEmitter.ImageInto"/>, its receiving inverse, verbatim, because other descriptions of the area read the same storage.
/// </summary>
internal sealed class CommunicationEmitter(EmitContext ctx, NumericRenderer num, PlaceTable places, SequentialIoEmitter seqIo, IStatementSink statements, DebugTriggerEmitter debug)
{
    /// <summary>The member that holds a CD's state (<c>CdActivation</c>): what the program holds about the CD lives as long as the CD's area, so a
    /// CANCELled program and each CALL of an INITIAL program start with none of it (§1985:XIV.2.2.4 GR31).</summary>
    private static string ActivationOf(DataBindResult data, CommunicationDescription cd) => $"__cdActivation{data.Communication.Declared.ToList().IndexOf(cd)}";

    /// <summary>The members of a program with a CD, as nodes of its program class: each CD's state, and for a CD of the INITIAL clause the flag that its area is set. A CD's area
    /// is a static item (§2002:8.6.3), so in a unit with static storage they are members of that storage (<see cref="StaticFields"/>).</summary>
    public IEnumerable<EmitMember> EmitMembers() =>
        ctx.Data.UnitStaticWs || ctx.Data.Communication.Declared.Count == 0 ? [] : Fields(ctx.Tree!.Builder, ctx.Data);

    /// <summary>The state of each CD <paramref name="data"/> declares, as fields of the unit's static storage (<see cref="StaticStorage"/>).</summary>
    public static IEnumerable<EmitMember> StaticFields(EmitBuilder b, DataBindResult data) => Fields(b, data);

    private static IEnumerable<EmitMember> Fields(EmitBuilder b, DataBindResult data)
    {
        var declared = data.Communication.Declared;
        if (declared.Count == 0) yield break;
        using var family = b.Family(EmitFamily.MessagingAndTransactions);
        foreach (var cd in declared)
            yield return b.Stamp(new FieldDecl(ActivationOf(data, cd), RuntimeRefs.Types.CdActivation, Nullability.Oblivious, false, false, Visibility.Internal, [],
                b.New(RuntimeRefs.CdActivation.New)));
        if (declared.Any(cd => cd.IsInitial))
            yield return b.Stamp(new FieldDecl(InitialSetField, Flag, Nullability.Oblivious, false, false, Visibility.Internal, []))
                with { Comments = [b.Stamp(new Comment("the INITIAL CD's symbolic names are set before the first statement (ISO §2002:A.1.2.3 GR6, GR28)", CommentPlacement.EndOfLine))] };
    }

    /// <summary>The statements of the static storage's <c>__Reset</c> for the CDs <paramref name="data"/> declares: their areas are in the initial state again, and so is what the
    /// program holds about them.</summary>
    public static ImmutableArray<EmitStmt> StateResets(EmitBuilder b, DataBindResult data, ModuleType unit)
    {
        var declared = data.Communication.Declared;
        if (declared.Count == 0) return [];
        using var family = b.Family(EmitFamily.MessagingAndTransactions);
        var resets = ImmutableArray.CreateBuilder<EmitStmt>();
        foreach (var cd in declared)
            resets.Add(b.Do(b.Store(StaticStorage.Own(b, unit, ActivationOf(data, cd), RuntimeRefs.Types.CdActivation), b.New(RuntimeRefs.CdActivation.New))));
        if (declared.Any(cd => cd.IsInitial))
            resets.Add(b.Do(b.Store(StaticStorage.Own(b, unit, InitialSetField, Flag), b.Constant(Flag, false))));
        return resets.ToImmutable();
    }

    /// <summary>The member <paramref name="name"/> of <see cref="Fields"/> as the program's code reaches it.</summary>
    private EmitPlace Member(EmitBuilder b, ModuleType self, string name, EmitType type) => ctx.Data.UnitStaticWs
        ? StaticStorage.Member(b, self, name, type)
        : b.FieldAt(b.Load(b.ThisAt(self)), new FieldRef(self, name, type, false));

    /// <summary>A.1.2.3 GR6, GR28: "The symbolic names are inserted or the initialization to spaces is completed prior to the execution of the first procedure division statement". Once, until
    /// the area is in its initial state again: in the fresh instance of a canceled or initial program, or after the reset of the unit's static storage. The statements of <c>__Activate</c>, none for a
    /// program with no INITIAL CD.</summary>
    public IEnumerable<EmitStmt> EmitActivation()
    {
        foreach (var cd in ctx.Data.Communication.Declared)
        {
            if (!cd.IsInitial || places.Of(cd.Area) is not { } area) continue;
            var tree = ctx.Tree!;
            var b = tree.Builder;
            var self = tree.Self;
            using var family = b.Family(EmitFamily.MessagingAndTransactions);
            var set = Member(b, self, InitialSetField, Flag);
            var initial = RuntimeRefs.MessageControl.InitialArea;
            var image = b.Call(initial, null, b.Load(Member(b, self, ActivationOf(ctx.Data, cd), RuntimeRefs.Types.CdActivation)),
                b.Constant(initial.ParameterTypes[1], (int)cd.Format), RecordAreaImage.Expr(tree, area));
            // the area's image goes back through the record area's one receiving store, which takes the call's node where the place has a tree
            yield return b.If(b.Unary(UnaryOp.Not, b.Load(set)), b.Block(
                b.Do(b.Store(set, b.Constant(Flag, true))),
                seqIo.ImageInto(b, area, image, storesIntoOwnItem: false)));
        }
    }

    private const string InitialSetField = "__initialCdSet";
    private static readonly PrimitiveType Flag = new(Primitive.Boolean);

    private static readonly PrimitiveType Str = new(Primitive.String);
    private static readonly PrimitiveType Int = new(Primitive.Int32);

    /// <summary>The CD's activation member of this program instance, as a read.</summary>
    private EmitExpr Activation(EmitBuilder b, CommunicationDescription cd)
    {
        var self = ctx.Tree!.Self;
        return b.Load(Member(b, self, ActivationOf(ctx.Data, cd), RuntimeRefs.Types.CdActivation));
    }

    /// <summary>A value of a run-time enumeration of the facility as the constant of <paramref name="target"/>'s parameter <paramref name="parameter"/>.</summary>
    private static EmitExpr EnumArg<T>(EmitBuilder b, MethodTarget target, int parameter, T value) where T : struct, System.Enum =>
        b.Constant(target.Definition.ParameterTypes[parameter], Convert.ToInt32(value, System.Globalization.CultureInfo.InvariantCulture));

    public ImmutableArray<EmitStmt> Emit(BoundCommunicationStatement n)
    {
        var tree = ctx.Tree!;
        var b = tree.Builder;
        using var family = b.Family(EmitFamily.MessagingAndTransactions);
        var image = RecordAreaImage.Expr(tree, n.Area);
        var cd = Activation(b, n.Cd);
        switch (n.Verb)
        {
            case CommunicationVerb.AcceptMessageCount:
                return StoreArea(n, b.Call(RuntimeRefs.MessageControl.AcceptMessageCount, null, image));
            case CommunicationVerb.Enable or CommunicationVerb.Disable:
            {
                var key = n.Key is { } written ? new OperandCharacters(num).AsTransferString(written, "the KEY phrase of") : b.Constant(Str, null);
                var call = n.Verb is CommunicationVerb.Enable ? RuntimeRefs.MessageControl.Enable : RuntimeRefs.MessageControl.Disable;
                return StoreArea(n, b.Call(call, null, cd, EnumArg(b, call, 1, n.Cd.Format), EnumArg(b, call, 2, n.Path), image, key));
            }
            case CommunicationVerb.Purge:
                return StoreArea(n, b.Call(RuntimeRefs.MessageControl.Purge, null, cd, EnumArg(b, RuntimeRefs.MessageControl.Purge, 1, n.Cd.Format), image));
            case CommunicationVerb.Send:
            {
                var text = n.Text is { } from ? SendingText(b, from) : b.Constant(Str, null);
                var indicator = n.IndicatorItem is { } item
                    ? b.Call(RuntimeRefs.MessageControl.IndicatorOf, null, new OperandCharacters(num).AsTransferString(item, "SEND WITH"))
                    : EnumArg(b, RuntimeRefs.MessageControl.Send, 4, n.Indicator);
                return StoreArea(n, b.Call(RuntimeRefs.MessageControl.Send, null, cd, EnumArg(b, RuntimeRefs.MessageControl.Send, 1, n.Cd.Format), image, text, indicator));
            }
            case CommunicationVerb.Receive:
                return EmitReceive(b, n, cd);
            default:
                throw new InvalidOperationException($"unknown communication statement {n.Verb}");
        }
    }

    /// <summary>⛔ THE TEXT OF SEND's identifier-1. §1985:XIV.3.6.4 GR3 counts the text length against "the size of the data
    /// item referenced by identifier-1", and "the size of an elementary data item or a group item is the number of characters in
    /// standard data format of the item" (§1985:IV.4.3.4), so at --std 85 an elementary item and a group are measured, and
    /// transferred, in the same characters: an elementary binary or packed item as its digits (<see cref="OperandCharacters.AsTransferString"/>),
    /// and a group with such an item as its storage image with each of them replaced by its digits
    /// (<c>CobolStandardData.Image</c>), the size <see cref="ItemLength.StandardDataFormatCharacters"/> counts. From 2002 the CD's records
    /// are measured in storage positions (<c>CommunicationSectionBinder.CheckRecords</c>) and a group is its storage image.</summary>
    private EmitExpr SendingText(EmitBuilder b, BoundOperand from)
    {
        var text = new OperandCharacters(num).AsTransferString(from, "SEND FROM");
        if (!Editions.EditionInfo.Of(ctx.Data.DialectLevel).CommunicationSizesAreStandardDataFormat || from is not BoundFieldOperand { Place: { } place } || place is RefModPlace) return text;
        if (place.Item.IsGroup)
            return ItemLength.StandardLayout(place.Item) is { } layout ? b.Call(RuntimeRefs.CobolStandardData.Image, null, text, StandardParts(b, layout)) : text;
        // A signed binary or packed item's DISPLAY image has a leading minus, a character the size does not count (§1985:VI.5.9.4 GR8d).
        return place.Item.Pic is { Signed: true } pic && ItemLength.IsStoredAsDigits(pic)
            ? b.Call(RuntimeRefs.CobolStandardData.Characters, null, text, ctx.Tree!.Places.Profile(place.Item))
            : text;
    }

    /// <summary>The layout of a group in standard data format (<see cref="ItemLength.StandardLayout"/>) as the <c>StandardDataPart[]</c> <c>CobolStandardData.Image</c> composes the
    /// characters from: each part's offset and width, the profile of an item stored as binary or packed decimal, its occurrences and its members, an argument left at its default
    /// where the part states none.</summary>
    private EmitExpr StandardParts(EmitBuilder b, IReadOnlyList<ItemLength.StandardPart> parts)
    {
        var ctor = RuntimeRefs.StandardDataPart.New;
        EmitExpr Part(ItemLength.StandardPart part) => b.New(ctor, b.Constant(Int, part.Offset), b.Constant(Int, part.Width),
            part.Converted is { } item ? b.New(RuntimeRefs.Nullable_1.New.On(RuntimeRefs.Types.NumProfile), ctx.Tree!.Places.ProfileValue(item)) : b.Omitted(ctor, 2),
            part.Count != 1 ? b.Constant(Int, part.Count) : b.Omitted(ctor, 3),
            part.Members is { } members ? StandardParts(b, members) : b.Omitted(ctor, 4));
        return b.ArrayInit(RuntimeRefs.Types.StandardDataPart, [.. parts.Select(Part)]);
    }

    private ImmutableArray<EmitStmt> StoreArea(BoundCommunicationStatement n, EmitExpr call) =>
        [seqIo.ImageInto(ctx.NodeBuilder, n.Area, call, storesIntoOwnItem: false)];

    /// <summary>A.2.5.3 GR3-GR5: the receipt fills the area and the receiving item, and its answer picks the phrase.</summary>
    private ImmutableArray<EmitStmt> EmitReceive(EmitBuilder b, BoundCommunicationStatement n, EmitExpr cd)
    {
        var body = ImmutableArray.CreateBuilder<EmitStmt>();
        var tree = ctx.Tree!;
        // §1985:IV.4.3.8: identifier-1 was identified by the binder (BoundIdentify), before the MCS updates the CD, so the receipt lands in the place the statement identified.
        var into = n.Into!;
        var receive = RuntimeRefs.MessageControl.Receive;
        var receipt = b.NewLocal(ctx.Names.Next(NameStems.CommunicationReceipt), RuntimeRefs.Types.CommunicationReceipt);
        EmitExpr Read(MethodTarget property) => b.Call(property, b.Load(b.LocalAt(receipt)));
        body.Add(b.LocalDecl(receipt, b.Call(receive, null, cd, EnumArg(b, receive, 1, n.Cd.Format), RecordAreaImage.Expr(tree, n.Area), b.Constant(Flag, n.Segment),
            RecordAreaImage.Expr(tree, into, use: AreaUse.Receiving), b.Constant(Flag, n.NoData is not null))));
        body.Add(seqIo.ImageInto(b, n.Area, Read(RuntimeRefs.CommunicationReceipt.get_Area), storesIntoOwnItem: false));
        // A reference-modified receiver is a window, whose write splices; the image store is for an item's whole storage.
        if (into is RefModPlace) body.Add(tree.Places.Write(into, Read(RuntimeRefs.CommunicationReceipt.get_Into)));
        else body.Add(seqIo.ImageInto(b, into, Read(RuntimeRefs.CommunicationReceipt.get_Into), storesIntoOwnItem: false));
        // §1985:XV.3.2.4 GR8 b: a cd-name's section runs after a RECEIVE "that does not result in the execution of the NO DATA
        // imperative-statement". The WITH DATA statements are inside the RECEIVE (§1985:XIV.3.5.4 GR4), so the section lands after them.
        if (n.WithData is null && n.NoData is null)
        {
            body.AddRange(debug.LandAfterAction());
            return body.ToImmutable();
        }
        var data = ImmutableArray.CreateBuilder<EmitStmt>();
        using (debug.OweAfterAction())
            if (n.WithData is { } yes) data.AddRange(statements.EmitStatementList(yes).Statements);
        data.AddRange(debug.LandAfterAction());
        var noData = n.NoData is { } no ? statements.EmitStatementList(no).Statements : [];
        body.Add(b.If(Read(RuntimeRefs.CommunicationReceipt.get_DataAvailable), b.Block(data.ToImmutable()), b.Block(noData)));
        return body.ToImmutable();
    }
}
