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
/// <para><b>The data items' image.</b> Each item the clause saves (<see cref="ApplyCommitModel.Items"/>) has one string
/// field holding its STORAGE image as of the last COMMIT (or the activation): <c>__CommitSave</c> stores
/// <see cref="RecordAreaImage.Expr"/> into it and <c>__CommitRestore</c> stores it back through
/// <see cref="SequentialIoEmitter.ImageInto"/> — the one record-area channel and its receiving inverse, arm for arm,
/// which carry every usage and shape a record area can have. The restore deposits the saved image VERBATIM
/// (<c>storesIntoOwnItem: false</c>, <see cref="ReceivingStore.VerbatimStorageArea"/>): it returns the item to the state it was
/// in at the COMMIT (§2023:14.9.36.4 GR3), so a boolean item is not re-converted. The usage pass makes each such group take the image round
/// trip and each elementary item a character channel (<c>UsageCollectionPass.Collect</c>).</para>
/// </summary>
internal sealed class TransactionEmitter(EmitContext ctx, PlaceTable places, SequentialIoEmitter seqIo)
{
    private ApplyCommitModel? Clause => ctx.Data.ApplyCommit;

    private static readonly PrimitiveType Flag = new(Primitive.Boolean);
    private static readonly PrimitiveType Str = new(Primitive.String);
    private static readonly PrimitiveType VoidType = new(Primitive.Void);
    private const string ActiveField = "__applyCommitActive";
    private const string SaveMethod = "__CommitSave", RestoreMethod = "__CommitRestore", StatusMethod = "__CommitStatus";

    /// <summary>The program-class members of an element with an APPLY COMMIT clause, as nodes of its program class: the per-instance activation flag, one image field
    /// per item, and the three methods the run unit calls back (<c>__CommitSave</c>, <c>__CommitRestore</c>, <c>__CommitStatus</c>). An element with no clause has none.</summary>
    public IEnumerable<EmitMember> EmitMembers()
    {
        if (Clause is not { } clause) yield break;
        var tree = ctx.Tree!;
        var b = tree.Builder;
        var self = tree.Self;
        using var family = b.Family(EmitFamily.MessagingAndTransactions);
        yield return b.Stamp(new FieldDecl(ActiveField, Flag, Nullability.Oblivious, false, false, Visibility.Private, []))
            with { Comments = [Note(b, "the element's APPLY COMMIT clause is active (ISO §2023:12.4.6.3.4 GR5)")] };
        for (int i = 0; i < clause.Items.Count; i++)
            yield return b.Stamp(new FieldDecl(ImageField(i), Str, Nullability.Oblivious, false, false, Visibility.Private, [], b.Constant(Str, "")))
                with { Comments = [Note(b, $"'{clause.Items[i].CobolName}' as of the last COMMIT (§2023:14.9.7.4 GR5)")] };
        var save = ImmutableArray.CreateBuilder<EmitStmt>();
        var restore = ImmutableArray.CreateBuilder<EmitStmt>();
        for (int i = 0; i < clause.Items.Count; i++)
        {
            if (places.Of(clause.Items[i]) is not { } place) continue;
            save.Add(b.Do(b.Store(Image(b, self, i), RecordAreaImage.Expr(tree, place))));
            // the saved image goes back through the record area's one receiving store, which takes the field's node where the place has a tree
            restore.Add(seqIo.ImageInto(b, place, b.Load(Image(b, self, i)), storesIntoOwnItem: false));
        }
        yield return b.Stamp(new MethodDecl(SaveMethod, [], VoidType, Nullability.Oblivious, false, Visibility.Private, b.Block(save.ToImmutable()), []))
            with { Comments = [Note(b, "ISO §2023:14.9.7.4 GR5: the data items are saved", CommentPlacement.OwnLine)] };
        yield return b.Stamp(new MethodDecl(RestoreMethod, [], VoidType, Nullability.Oblivious, false, Visibility.Private, b.Block(restore.ToImmutable()), []))
            with { Comments = [Note(b, "ISO §2023:14.9.36.4 GR3: the data items are restored", CommentPlacement.OwnLine)] };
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

    /// <summary>The clause's ACTIVATION, in <c>__Activate</c> after the connectors are registered (§2023:12.4.6.3.4 GR5:
    /// "active when the runtime element in which it is contained has been activated"), once per instance. GR3/GR4's
    /// EC-FLOW-APPLY-COMMIT is the ACTIVATING element's: the runtime raises it under the checking the activation boundary
    /// latched from the CALL (<c>ExceptionEngine.ActivatorFlowApplyCommit</c>). The run unit keeps the element's three callbacks, each bound to this instance.
    /// An element with no clause has no statement.</summary>
    public IEnumerable<EmitStmt> EmitActivation()
    {
        if (Clause is not { } clause) yield break;
        var b = ctx.Tree!.Builder;
        var self = ctx.Tree.Self;
        using var family = b.Family(EmitFamily.MessagingAndTransactions);
        var activate = RuntimeRefs.CobolFile.ActivateApplyCommit;
        EmitExpr Callback(MethodRef method, int parameter) => b.MethodGroup(method, activate.ParameterTypes[parameter], b.Load(b.ThisAt(self)));
        var call = b.Call(activate, null,
            b.Convert(b.Load(b.ThisAt(self)), activate.ParameterTypes[0], ConversionKind.Reference),
            b.ArrayInit(Str, [.. clause.Files.Select(f => UseTierEmitter.FileKey(b, f, self))]),
            Callback(new MethodRef(self, SaveMethod, [], VoidType, false, 0), 2),
            Callback(new MethodRef(self, RestoreMethod, [], VoidType, false, 0), 3),
            Callback(new MethodRef(self, StatusMethod, [Str], Flag, false, 0), 4));
        yield return b.If(b.Unary(UnaryOp.Not, b.Load(Active(b, self))), b.Block(b.Do(b.Store(Active(b, self), call))));
    }

    /// <summary>The end of the instance's storage (a CANCEL, or an INITIAL program's return): the clause is retired —
    /// its items are not restored and the next COMMIT or ROLLBACK deactivates it (§2023:14.9.7.4 GR3, §2023:14.9.36.4
    /// GR4-GR6). A statement of <c>EndStorage</c>, or null for an element with no clause.</summary>
    public EmitStmt? EmitRetire()
    {
        if (Clause is null) return null;
        var b = ctx.Tree!.Builder;
        var self = ctx.Tree.Self;
        using var family = b.Family(EmitFamily.MessagingAndTransactions);
        var retire = RuntimeRefs.CobolFile.RetireApplyCommit;
        return b.If(b.Load(Active(b, self)),
            b.Block(b.Do(b.Call(retire, null, b.Convert(b.Load(b.ThisAt(self)), retire.ParameterTypes[0], ConversionKind.Reference)))));
    }

    /// <summary>Whether the element needs <c>EndStorage</c> for its clause.</summary>
    public bool NeedsEndStorage => Clause is not null;

    private static string ImageField(int item) => $"__commitImage{item}";

    private static FieldPlace Active(EmitBuilder b, ModuleType self) => b.FieldAt(b.Load(b.ThisAt(self)), new FieldRef(self, ActiveField, Flag, false));

    private static FieldPlace Image(EmitBuilder b, ModuleType self, int item) => b.FieldAt(b.Load(b.ThisAt(self)), new FieldRef(self, ImageField(item), Str, false));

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
