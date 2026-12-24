// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Lowering.Tree;
using System.Collections.Immutable;

namespace WiseOwl.Cobol.Lowering.Verbs;


/// <summary>
/// ⛔ THE COMPILER HALF OF COMMIT AND ROLLBACK (ISO §2023:9.1.18; DESIGN-runtime-library.md 2.2.1.10, "The compiler half"):
/// the element's APPLY COMMIT clause as members of its program class (emit-tree nodes, kb/Work PB6977), its activation, the COMMIT and
/// ROLLBACK statements, and the end of an instance that retires the clause. The run unit's half is
/// <c>WiseOwl.Cobol.Runtime.IO.TransactionControl</c>, reached through <c>CobolFile</c>.
/// <para><b>The data items.</b> <c>__CommitItems</c> answers where each item the clause saves (<see cref="ApplyCommitModel.Items"/>) is at that moment: the
/// area it occupies in its storage cell, which an argument of a CALL states too (<see cref="CallEmitter.ArgumentAreaNode"/>). The run unit keeps the one saved state
/// (<c>SavedDataItems</c>), so nothing of the content is the element's.</para>
/// </summary>
internal sealed class TransactionEmitter(EmitContext ctx, PlaceTable places, SequentialIoEmitter seqIo, CallEmitter call)
{
    private ApplyCommitModel? Clause => ctx.Data.ApplyCommit;

    private static readonly PrimitiveType Flag = new(Primitive.Boolean);
    private static readonly PrimitiveType Str = new(Primitive.String);
    private static readonly PrimitiveType VoidType = new(Primitive.Void);
    private static readonly PrimitiveType Int = new(Primitive.Int32);
    private static readonly EmitType Items = new ArrayType(RuntimeRefs.Types.CommitItem);
    private const string ItemsMethod = "__CommitItems", StatusMethod = "__CommitStatus";

    /// <summary>The program-class members of an element with an APPLY COMMIT clause, as nodes of its program class: the two methods the run unit calls back
    /// (<c>__CommitItems</c>, <c>__CommitStatus</c>). An element with no clause has none.</summary>
    public IEnumerable<EmitMember> EmitMembers()
    {
        if (Clause is not { } clause) yield break;
        var tree = ctx.Tree!;
        var b = tree.Builder;
        var self = tree.Self;
        using var family = b.Family(EmitFamily.MessagingAndTransactions);
        yield return b.Stamp(new MethodDecl(ItemsMethod, [], Items, Nullability.Oblivious, false, Visibility.Private,
                b.Block(b.Return(b.ArrayInit(RuntimeRefs.Types.CommitItem, [.. clause.Items.Select(i => Item(b, tree, i))]))), []))
            with { Comments = [Note(b, "where the data items a COMMIT saves are (ISO §2023:14.9.7.4 GR5)", CommentPlacement.OwnLine)] };
        // The refused file of a COMMIT or ROLLBACK is told to the program by its I-O status in the element that describes
        // it (DESIGN-runtime-library.md 2.2.1.10, "What the program is told"): true when this element stored it.
        var file = b.Load(b.ParamAt(0, "__file", Str));
        var status = ImmutableArray.CreateBuilder<EmitStmt>();
        foreach (var f in clause.Files)
        {
            var arm = ImmutableArray.CreateBuilder<EmitStmt>();
            if (seqIo.EmitStoreFileStatus(f) is { } statusStore) arm.Add(statusStore);
            arm.Add(b.Return(b.Constant(Flag, f.FileStatusOperand is not null)));
            status.Add(b.If(UseTierEmitter.Equal(b, file, UseTierEmitter.FileKey(b, f, self)), b.Block(arm.ToImmutable())));
        }
        status.Add(b.Return(b.Constant(Flag, false)));
        yield return b.Stamp(new MethodDecl(StatusMethod, [b.Stamp(new ParameterDecl("__file", Str, Nullability.Oblivious, null))], Flag, Nullability.Oblivious, false,
            Visibility.Private, b.Block(status.ToImmutable()), []));
    }

    /// <summary>Where one item of the clause is, a <c>CommitItem</c>: a carrier-resident formal's argument area with its carrier beside it, and any other item's area
    /// of its cell. An item subordinate to an area formal is displaced from the formal's own pointer, which the run unit tests before it reads (the storage of an
    /// argument can have ended since the activation), never read through it.</summary>
    private EmitExpr Item(EmitBuilder b, TreeEmission tree, ApplyCommitItem subject)
    {
        var item = subject.Item;
        int width = item.ByteWidth, components = CellComponents.PerOccurrence(item);
        EmitExpr I(int value) => b.Constant(Int, value);
        var place = places.OccurrenceOf(item, subject.Occurrence)
            ?? throw new InvalidOperationException($"internal: the APPLY COMMIT item '{item.DisplayName}' has no place");
        if (ctx.Element.Formals.FirstOrDefault(f => f.CarrierResident && ReferenceEquals(f.Item, item)) is { } formal)
        {
            var at = (formal.KeepsArgumentArea ? call.ArgumentAreaNode(place) : null) ?? b.Constant(RuntimeRefs.Types.CellPointer, null);
            var carrier = ActivatedFormalEmitter.CarrierPointer(b, tree, formal, ctx.Element.FormalCrossings[formal]);
            bool bits = item.Pic is { Usage: Usage.Bit };
            return item.IsAnyLength && !bits
                ? b.Call(RuntimeRefs.CommitItem.AnyLengthFormal, null, b.Convert(carrier, RuntimeRefs.CommitItem.AnyLengthFormal.ParameterTypes[0], ConversionKind.Reference), at,
                    I(item.Pic is { Usage: Usage.National } ? 2 : 1))
                : b.Call(RuntimeRefs.CommitItem.Formal, null, carrier, at, I(bits ? 0 : width), I(components));
        }
        bool inFormal = subject.Occurrence.Arity == 0 && !ReferenceEquals(item, item.Root)
            && ctx.Element.Formals.Any(f => f.IsArea && ReferenceEquals(f.Item, item.Root));
        var area = call.ArgumentAreaNode(inFormal ? places.Of(item.Root)! : place)
            ?? throw new InvalidOperationException($"internal: the APPLY COMMIT item '{item.DisplayName}' is in no storage cell");
        return b.Call(RuntimeRefs.CommitItem.Area, null, area, I(inFormal ? item.ClassOffset : 0), I(width), I(inFormal ? item.ClassDynOrdinal : 0), I(components),
            b.Constant(Flag, subject.OfContainer), b.Constant(Flag, item.Section is EntrySection.Linkage));
    }

    /// <summary>The clause's ACTIVATION, in <c>__Activate</c> after the connectors are registered (§2023:12.4.6.3.4 GR5:
    /// "active when the runtime element in which it is contained has been activated"), at every activation: a later one of the same instance binds its local-storage
    /// and its linkage items anew. GR3/GR4's EC-FLOW-APPLY-COMMIT is the ACTIVATING element's: the runtime raises it under the checking the activation boundary
    /// latched from the CALL (<c>ExceptionEngine.ActivatorFlowApplyCommit</c>). The run unit keeps the element's two callbacks, each bound to this instance.
    /// An element with no clause has no statement.</summary>
    public IEnumerable<EmitStmt> EmitActivation()
    {
        if (Clause is not { } clause) yield break;
        var b = ctx.Tree!.Builder;
        var self = ctx.Tree.Self;
        using var family = b.Family(EmitFamily.MessagingAndTransactions);
        var activate = RuntimeRefs.CobolFile.ActivateApplyCommit;
        EmitExpr Callback(MethodRef method, int parameter) => b.MethodGroup(method, activate.ParameterTypes[parameter], b.Load(b.ThisAt(self)));
        yield return b.Do(b.Call(activate, null,
            b.Convert(b.Load(b.ThisAt(self)), activate.ParameterTypes[0], ConversionKind.Reference),
            b.ArrayInit(Str, [.. clause.Files.Select(f => UseTierEmitter.FileKey(b, f, self))]),
            Callback(new MethodRef(self, ItemsMethod, [], Items, false, 0), 2),
            Callback(new MethodRef(self, StatusMethod, [Str], Flag, false, 0), 3)));
    }

    /// <summary>The end of the instance's storage (a CANCEL, or an INITIAL program's return): the clause is retired —
    /// its items are not restored and the next COMMIT or ROLLBACK deactivates it (§2023:14.9.7.4 GR3, §2023:14.9.36.4
    /// GR4-GR6). A statement of <c>EndStorage</c>, or null for an element with no clause.</summary>
    public EmitStmt? EmitRetire()
    {
        if (Clause is null) return null;
        var b = ctx.Tree!.Builder;
        using var family = b.Family(EmitFamily.MessagingAndTransactions);
        var retire = RuntimeRefs.CobolFile.RetireApplyCommit;
        return b.Do(b.Call(retire, null, b.Convert(b.Load(b.ThisAt(ctx.Tree.Self)), retire.ParameterTypes[0], ConversionKind.Reference)));
    }

    /// <summary>Whether the element needs <c>EndStorage</c> for its clause.</summary>
    public bool NeedsEndStorage => Clause is not null;

    private static Comment Note(EmitBuilder b, string text, CommentPlacement placement = CommentPlacement.EndOfLine) => b.Stamp(new Comment(text, placement));

    /// <summary>⛔ THE COMMIT AND ROLLBACK STATEMENTS (§2023:14.9.7, §2023:14.9.36). The run unit commits or rolls back every active
    /// clause (§2023:14.9.7.1). A file whose COMMIT or ROLLBACK the medium refuses, or which a ROLLBACK cannot open again, is told as an
    /// input-output statement's unsuccessful status would be (DESIGN-runtime-library.md 2.2.1.10, 2.2.2.7; docs/CONFORMANCE.md §5, A.4.3): '30',
    /// or the I-O status of that OPEN, in its I-O status and FILE STATUS item, and the status's EC-I-O condition through the file's exception processing — this element's USE
    /// procedures for a file of its own clause (<see cref="BoundCommitRollback.Files"/>, which carry the statement's
    /// (EC-I-O, file) checking), and for another element's file the condition under the checking a directive naming no
    /// file (or, for a container's GLOBAL file this element can name, a directive naming it) enabled, else DOC-A.1-103's
    /// termination when no declarative ran and no element gives it a FILE STATUS item —
    /// with §2023:14.6.13.1.3 GR8's unconditional ROLLBACK where checking for the condition is not enabled, after the
    /// declarative and before any transfer (the one rule, <c>SequentialIoEmitter.Item8Applies</c>). The executing
    /// element's format 1 USE procedures apply to another element's refused file as they do to any input-output
    /// statement's file, with or without checking (§2023:14.9.49.4 GR4, GR6 a)-e)): the file-name tier when the element names
    /// the file (a containing element's GLOBAL file) and the open-mode tier by the file's open mode
    /// (<c>SequentialIoEmitter.EmitForeignFileIoCheck</c>), which it keeps until the statement ends when the ROLLBACK closed it (the
    /// OPEN and CLOSE statements' scope, <c>OpenModeMachine</c>).</summary>
    public ImmutableArray<EmitStmt> EmitStatement(BoundCommitRollback n)
    {
        var tree = ctx.Tree!;
        var b = tree.Builder;
        using var family = b.Family(EmitFamily.MessagingAndTransactions);
        string verb = n.IsCommit ? "COMMIT" : "ROLLBACK";
        var refused = b.NewLocal(ctx.Names.Next(NameStems.TransactionRefused), Str);
        EmitExpr Refused() => b.Load(b.LocalAt(refused));
        var declaration = b.Commented(b.LocalDecl(refused, b.Call(n.IsCommit ? RuntimeRefs.CobolFile.Commit : RuntimeRefs.CobolFile.Rollback, null)),
            EditionInfo.Designated(n.IsCommit ? "§2023:14.9.7" : "§2023:14.9.36"));
        // The arms test the refused file against each file of the element's clause, then each foreign file this element can name; the last arm is the unnamed foreign one.
        var arms = ImmutableArray.CreateBuilder<(EmitExpr Test, ImmutableArray<EmitStmt> Body)>();
        foreach (var file in n.Files)
        {
            var body = ImmutableArray.CreateBuilder<EmitStmt>();
            if (seqIo.EmitStoreFileStatus(file) is { } statusStore) body.Add(statusStore);
            body.AddRange(seqIo.EmitUseHook(file, verb, out _));   // item 8's ROLLBACK is the hook's (SequentialIoEmitter.Item8Applies)
            arms.Add((UseTierEmitter.Equal(b, Refused(), UseTierEmitter.FileKey(b, file, tree.Self)), body.ToImmutable()));
        }
        // Another element's file: its own element stored the status (TransactionControl.Refused). The condition is
        // raised in THIS element when a directive naming no file enabled it here, or one naming the file when this
        // element can name it (§2023:7.3.25.4 GR6/GR8 scope a FILE phrase to the files it names), and this element's format 1
        // declaratives are selected by the status with or
        // without it (SequentialIoEmitter.EmitForeignFileIoCheck); when none qualified, DOC-A.1-103 decides.
        // Item 8's ROLLBACK is the check's (SequentialIoEmitter.Item8Applies), before that termination.
        ImmutableArray<EmitStmt> Foreign(FileModel? named)
        {
            var body = ImmutableArray.CreateBuilder<EmitStmt>();
            body.AddRange(seqIo.EmitForeignFileIoCheck(Refused(), out var noHandler, named));
            EmitStmt terminate = b.Do(b.Call(RuntimeRefs.CobolFile.TerminateOnRefusalWithoutStatusItem, null, Refused(), b.Constant(Str, verb)));
            body.Add(noHandler is null ? terminate : b.If(noHandler, b.Block(terminate)));
            return body.ToImmutable();
        }
        // A container's GLOBAL file this element can name, whose checking a directive naming it decides apart from the
        // unnamed foreign file's (§2023:7.3.25.4 GR6/GR8): its own arm, keyed like an own file's.
        foreach (var named in n.ForeignFiles)
            if (seqIo.ForeignFileCheckedApart(named))
                arms.Add((UseTierEmitter.Equal(b, Refused(), UseTierEmitter.FileKey(b, named, tree.Self)), Foreign(named)));
        var unnamed = Foreign(null);
        // arms chain as `if (a) {…} else if (b) {…} else {foreign}`; with no arm the foreign statements stand alone
        var tail = b.Block(unnamed);
        for (int i = arms.Count - 1; i >= 0; i--)
            tail = b.Block(b.If(arms[i].Test, b.Block(arms[i].Body), tail));
        var told = b.Try(tail, [], b.Block(b.Do(b.Call(RuntimeRefs.CobolFile.EndModeScope, null, Refused()))));
        return [declaration, b.If(b.IsNull(Refused(), negated: true), b.Block(told))];
    }
}
