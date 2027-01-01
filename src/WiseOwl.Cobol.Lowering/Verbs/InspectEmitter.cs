// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Bound.Rules;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Runtime.Values.Numeric;
using WiseOwl.Cobol.Runtime.Verbs;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Verbs;


/// <summary>The INSPECT verb emitter: the statement as emit-tree nodes of the <see cref="EmitFamily.StringHandling"/> family, built from
/// <see cref="OperandCharacters"/> for every operand (an operand's characters, §2023:14.9.22.4 GR4), <see cref="PlaceTree"/> for the store and <c>RuntimeRefs</c> for every runtime call. The statement
/// returns its nodes; a counter's store is the statements the numeric store returns.</summary>
internal sealed class InspectEmitter(EmitContext ctx, NumericStoreEmitter numericStore, OperandCharacters chars)
{
    private static readonly PrimitiveType Text = new(Primitive.String);
    private static readonly PrimitiveType Int = new(Primitive.Int32);
    private static readonly PrimitiveType Bool = new(Primitive.Boolean);
    private static readonly ArrayType Counts = new(new PrimitiveType(Primitive.Int64));

    /// <summary>
    /// INSPECT (ISO §2023:14.9.22) → one image snapshot + runtime cycle calls. Identifier-1's character image is read
    /// once (GR6 item identification; GR4, an edited/unsigned-numeric DISPLAY item inspects as its redefined
    /// character image, GR4d, a signed numeric item inspects de-signed); a format 3 then runs the tallying pass
    /// followed by the replacing pass over that same image (GR19, two successive statements; tallying never
    /// writes identifier-1 unless a counter shares its storage, GR13's undefined overlap, which docs/conformance
    /// D-INS1/D-INS2 define as: each later tallying operand, and the replacing pass, read identifier-1 and the
    /// operand data items again after the counters stored so far; a function-identifier, a temporary item no counter
    /// occupies, is evaluated once, so the one snapshot is exact whenever no counter can
    /// overlap what the statement reads, and the statement is then the single shared cycle). Tally counts ADD into their counters (GR11); a
    /// REPLACING/CONVERTING result stores back through the target's <see cref="Place"/>: the part that changed, where the positions
    /// of the target can be stored apart (<see cref="PlaceTree.StoresParts"/>), else the image, re-signing a signed
    /// numeric target with its retained original sign (GR4d).
    /// <para>An object-property identifier-1 or tally counter needs no placement here: GR6 identifies every
    /// identifier once, as the first operation, and INSPECT has no phrase body, so the statement-level accessors
    /// (<c>PropertyAccessBinder.OoWrapPropertyOps</c>: identifier-3 evaluated once, the GET before the statement, the SET after it) are
    /// exactly that identification.</para>
    /// </summary>
    public ImmutableArray<EmitStmt> Emit(BoundInspect statement)
    {
        var b = ctx.NodeBuilder;
        using var family = b.Family(EmitFamily.StringHandling);
        // GR6: item identification is the first operation, and it is done once: the binder identified every operand's
        // subscripts / reference modifier, left to right, in the BoundIdentify step that precedes this statement, so the statement
        // addresses the locals; nothing here reads a subscript variable again (GR19: a format 3's second pass shares the first's).
        var ins = statement;
        int id = ctx.Names.Ordinal(NameSequence.Inspect);
        // identifier-1 is read as its character image whatever its shape: a field, or (Format 1 only) a
        // function-identifier. The store below is what the shape constrains.
        var readImage = Characters(b, ins.Target, ins.Tallying.Count > 0 ? SendingRef.Normal : SendingRef.NotReferenced, category: null);
        // It is examined where it stands, and a format that changes it stores the part it changed there. An item no part of which can be stored is changed as an image.
        if (ins.Replacing.Count == 0 && ins.Converting is null || StoresParts(ins)) readImage = b.ExaminedInPlace(readImage);
        var img = b.NewLocal(NameStems.InspectImage.At(id), readImage.Type);
        var declared = b.LocalDecl(img, readImage);
        // GR2, a ZERO-LENGTH identifier-1 (a dynamic-length item at length 0, an occurs-depending group at count
        // 0, a function returning a zero-length value, §2023:8.5.4) leaves identifier-1 AND identifier-2 unchanged and
        // "control is immediately transferred to the end of the INSPECT statement". Without the
        // test the tallying pass would run `counter := counter + 0`, which is not a no-op: the arithmetic store
        // re-encodes identifier-2, so a counter holding a non-canonical image ("7 " in a PIC 99) would come back "07".
        // The one image read above is the whole of item identification this statement then owes (GR6).
        var body = EmitBody(b, ins, id, img, readImage);
        return [declared, b.If(b.Binary(BinaryOp.NotEqual, b.Call(RuntimeRefs.String.get_Length, b.Load(b.LocalAt(img))), b.Constant(Int, 0)), b.Block(body))];
    }

    /// <summary>The characters of one INSPECT operand, by the four treatments of GR4 (§2023:14.9.22.4 GR4, §2014:14.9.21.3 GR4, §2002:14.8.21.3 GR3, §1985:VI.6.18.4 GR3), and
    /// which of them reference the content of a boolean or numeric sending item, which §2023:14.6.13.2 checks:
    /// <list type="bullet">
    /// <item>An unsigned numeric item "is inspected as though it had been redefined as alphanumeric" (or national), GR4 b) and c): what is read is the redefinition, whose
    /// content no rule of §2023:14.6.13.2 checks. INSPECT N REPLACING LEADING SPACE BY "0" is the ordinary repair of an item that holds spaces.</item>
    /// <item>A signed numeric item is inspected "as though it had been moved to an unsigned numeric data item", GR4 d): the content of the item is referenced by that move, for
    /// every such operand as the statement begins, whatever its phrase then matches.</item>
    /// <item>An alphabetic, alphanumeric, boolean or national item is a character-string of its own category, GR4 a): a boolean item's content is checked.</item>
    /// </list>
    /// Identifier-1 is a sending operand of format 1 alone (§2023:14.9.22.3 SR8), and a format 3 executes a format 1 first (GR19); in a REPLACING or CONVERTING statement it is
    /// a receiving operand, whose content is not referenced as a sending item's (§2023:14.6.13.2 NOTE 2), so the caller passes <see cref="SendingRef.NotReferenced"/>.</summary>
    private EmitExpr Characters(EmitBuilder b, BoundOperand operand, SendingRef sending, PicCategory? category)
    {
        if (operand is BoundFieldOperand { Place: var p and not RefModPlace } && p.Item.Pic is { Category: PicCategory.Numeric, IsFloat: false } pic)
        {
            if (!pic.Signed) sending = SendingRef.NotReferenced;
            else if (PlaceFacts.HoldsNumericImage(p))
            {
                var image = Places.Read(p);
                var profile = Places.Profile(p.Item);
                if (sending.FixedPointChecked(pic)) image = b.Call(RuntimeRefs.NumericImage.SendingImage, null, image, profile);
                return b.Call(RuntimeRefs.ZonedImage.InspectedDigits, null, image, profile);
            }
        }
        return chars.AsItemCharacters(operand, deSign: true, category, sending);
    }

    /// <summary>The TALLYING / REPLACING / CONVERTING passes and the write-back, over the non-empty image.</summary>
    private ImmutableArray<EmitStmt> EmitBody(EmitBuilder b, BoundInspect ins, int id, Local img, EmitExpr readImage)
    {
        using var family = b.Family(EmitFamily.StringHandling);
        var body = ImmutableArray.CreateBuilder<EmitStmt>();
        EmitExpr Image() => b.Load(b.LocalAt(img));
        var back = b.Constant(Bool, ins.Backward);
        // The character context a figurative operand is read in: identifier-1's §2023:8.5.2.1 Table 2 class, never its raw
        // PICTURE category (a GROUP-USAGE NATIONAL identifier-1 takes the national collating
        // sequence rather than the alphanumeric one; one projection, so a numeric-edited USAGE NATIONAL one is national too).
        var cat = ItemClass.CharacterContext(OperandClass.ClassOf(ins.Target));

        // Every function-identifier operand is evaluated once, as the first operation, in source order, in whichever phrase
        // it stands (§2023:14.9.22.4 GR6, §2023:8.4.3.2.4 GR1; §1985:VI.6.18.4 GR5). The TALLYING operands, then
        // the REPLACING operands, then CONVERTING's: each is evaluated into a local here, before any counter is stored, so a
        // format 3's REPLACING function and the subscripts of its arguments read the state the statement began with (GR19:
        // the second pass shares the first's identification) and no counter store can reach them. A data item stays inline
        // (D-INS1 / D-INS3 re-read it where a counter may overlap it); a literal and a figurative read nothing.
        int onceCount = 0;
        EmitExpr Once(BoundOperand? op)
        {
            if (op is null) return b.Constant(Text, null);
            var read = Characters(b, op, SendingRef.Normal, cat);
            if (op is BoundFieldOperand || !ItemIdentification.IdentifiesAtRunTime(op)) return read;
            var local = b.NewLocal(NameStems.InspectOperand.At(id, onceCount++), Text);
            body.Add(b.LocalDecl(local, read));
            return b.Load(b.LocalAt(local));
        }
        EmitExpr Strings(IEnumerable<EmitExpr> items) => b.ArrayInit(Text, [.. items]);
        EmitExpr Ints(IEnumerable<int> items) => b.ArrayInit(Int, [.. items.Select(k => (EmitExpr)b.Constant(Int, k))]);
        EmitExpr Flags(IEnumerable<bool> items) => b.ArrayInit(Bool, [.. items.Select(f => (EmitExpr)b.Constant(Bool, f))]);

        var tallyOps = ins.Tallying.Select(t => (Pattern: Once(t.Pattern), Before: Once(t.Before), After: Once(t.After))).ToList();
        var replaceOps = ins.Replacing.Select(r => (Pattern: Once(r.Pattern), Replacement: Once(r.Replacement), Before: Once(r.Before), After: Once(r.After))).ToList();
        (EmitExpr From, EmitExpr To, EmitExpr Before, EmitExpr After)? convertOps = ins.Converting is { } c0
            ? (Once(c0.From), Once(c0.To), Once(c0.Before), Once(c0.After)) : null;
        EmitExpr BeforeFromLeftmost() => b.Constant(Bool, ins.BeforeFromLeftmost);

        if (ins.Tallying.Count > 0)
        {
            var t = ins.Tallying;
            var inputs = new StorageOverlap.Operands(t.SelectMany(x => new[] { x.Pattern, x.Before, x.After }).Append(ins.Target).OfType<BoundFieldOperand>().Select(f => f.Place));
            EmitExpr[] operands = [Ints(t.Select(x => TallyKind(x.Kind))), Strings(tallyOps.Select(o => o.Pattern)), Strings(tallyOps.Select(o => o.Before)), Strings(tallyOps.Select(o => o.After))];
            // the cycle runs more than once: its operands are held in arrays, so a further run states only what a counter changed, not the whole list again
            Local[] held = t.SkipLast(1).Any(x => inputs.MayShareStorage(x.Counter))
                ? [.. operands.Select(list => b.NewLocal(NameStems.InspectOperand.At(id, onceCount++), list.Type))] : [];
            body.AddRange(held.Select((list, i) => b.LocalDecl(list, operands[i])));
            EmitExpr List(int i) => held.Length == 0 ? operands[i] : b.Load(b.LocalAt(held[i]));
            EmitExpr Tally() => b.Call(RuntimeRefs.CobolInspect.Tally, null, Image(), List(0), List(1), List(2), List(3), back, BeforeFromLeftmost());
            // the operands that may lie in the storage of a counter, each with its list and its place there
            var changed = new Dictionary<DataItem, List<(int List, int At, BoundOperand Read)>>(ReferenceEqualityComparer.Instance);
            List<(int List, int At, BoundOperand Read)> ChangedBy(Place counter) => changed.TryGetValue(counter.Item, out var known) ? known
                : changed[counter.Item] = [.. t.SelectMany((x, at) => new[] { (1, at, x.Pattern), (2, at, x.Before), (3, at, x.After) })
                    .Where(o => MayReadStorageOf(o.Item3, counter)).Select(o => (o.Item1, o.Item2, o.Item3!))];
            var cnt = b.NewLocal(NameStems.InspectCounts.At(id), Counts);
            body.Add(b.LocalDecl(cnt, Tally()));
            // One add per operand, in source order, the same counter may appear under several operands and
            // accumulates each count (GR11, INSPECT adds, it never initializes).
            // A counter that shares storage with what the next operand reads (docs/conformance D-INS1; the
            // standard leaves it undefined, §2023:14.9.22.4 GR13 / Annex A.2 item 21 d)) changes that READ: each operand's
            // count is taken from the statement's state AFTER the preceding operands stored theirs, so identifier-1's
            // image (when that counter may overlap it) and every data-item operand are read again and the cycle re-run.
            // When no counter can overlap anything the statement reads (the proof is conservative, StorageOverlap) the
            // state never changes, the re-run would return the same counts, and the one shared cycle above is the
            // whole statement. A function-identifier is never read again (MayReadStorageOf).
            for (int k = 0; k < t.Count; k++)
            {
                if (k > 0 && CounterMayChangeInputs(inputs, t[k - 1].Counter))
                {
                    if (CounterMayOverlapTarget(ins, t[k - 1].Counter)) body.Add(b.Do(b.Store(b.LocalAt(img), readImage)));
                    foreach (var (list, at, read) in ChangedBy(t[k - 1].Counter))
                        body.Add(b.Do(b.Store(b.ElementAt(b.Load(b.LocalAt(held[list])), b.Constant(Int, at)), Characters(b, read, SendingRef.Normal, cat))));
                    body.Add(b.Do(b.Store(b.LocalAt(cnt), Tally())));
                }
                var count = b.Load(b.ElementAt(b.Load(b.LocalAt(cnt)), b.Constant(Int, k)));
                body.AddRange(numericStore.StoreSum(t[k].Counter, new NumX(count, 0)));
            }
            // GR19: a format 3 is two successive statements, so the REPLACING half takes identifier-1 as the
            // tallying half left it (D-INS2). The one snapshot is exact only while no counter overlaps identifier-1.
            // At --std 85 the second statement also takes an occurs-depending identifier-1's LENGTH at its own start
            // (ReplacingTakesLengthAnew; from 2002 the binder pinned the DEPENDING ON object instead).
            if (ins.Replacing.Count > 0 && (ins.ReplacingTakesLengthAnew || ins.Tallying.Any(x => CounterMayOverlapTarget(ins, x.Counter))))
                body.Add(b.Do(b.Store(b.LocalAt(img), readImage)));
        }

        // The changing pass, a call of the member that gives the part it changed or of the one that gives the whole image, and what stores its result.
        bool byParts = StoresParts(ins);
        void Change(MethodRef part, MethodRef whole, params ReadOnlySpan<EmitExpr> operands)
        {
            if (!byParts)
            {
                body.Add(b.Do(b.Store(b.LocalAt(img), b.Call(whole, null, [Image(), .. operands]))));
                return;
            }
            var (changed, at) = (b.NewLocal(NameStems.InspectChanged.At(id), Text), b.NewLocal(NameStems.InspectChangedAt.At(id), Int));
            body.Add(b.LocalDecl(at));
            body.Add(b.LocalDecl(changed, b.Call(part, null, [Image(), .. operands, b.AddressOf(b.LocalAt(at), EmitRefKind.Out)])));
            body.Add(Places.WriteChanged(((BoundFieldOperand)ins.Target).Place, b.Load(b.LocalAt(at)), b.Load(b.LocalAt(changed))));
        }

        // REPLACING / CONVERTING over an operand that shares identifier-1's storage (§2023:14.9.22.4 GR18 / GR21, Annex A.2
        // item 21 e) / f), undefined): docs/conformance D-INS3 / D-INS4, every operand value is read as the call's
        // arguments (the start of this pass), the cycle matches the pass's image, and the one write-back is the only
        // store, so an operand never observes the replacement.
        bool mutated = false;
        if (ins.Replacing.Count > 0)
        {
            var r = ins.Replacing;
            // GR14: a figurative literal-3 takes the size of its pattern, which the runtime knows and the binder may
            // not, so the flags travel, and the runtime fills.
            EmitExpr figs = r.Any(x => x.ReplacementIsFigurative) ? Flags(r.Select(x => x.ReplacementIsFigurative)) : b.Constant(new ArrayType(Bool), null);
            Change(RuntimeRefs.CobolInspect.ReplacedPart, RuntimeRefs.CobolInspect.Replace, Ints(r.Select(x => ReplaceKind(x.Kind))),
                Strings(replaceOps.Select(o => o.Pattern)), Strings(replaceOps.Select(o => o.Replacement)), Strings(replaceOps.Select(o => o.Before)), Strings(replaceOps.Select(o => o.After)),
                back, figs, BeforeFromLeftmost());
            mutated = true;
        }

        if (convertOps is var (from, to, before, after) && ins.Converting is { } cv)
        {
            Change(RuntimeRefs.CobolInspect.ConvertedPart, RuntimeRefs.CobolInspect.Convert, from, to, before, after, back, b.Constant(Bool, cv.ToIsFigurative), BeforeFromLeftmost());
            mutated = true;
        }

        // The invariant, asserted rather than assumed. `mutated` is true exactly for Formats 2/3/4
        // (the formats in which §2023:14.9.22.4 GR7/GR20 make identifier-1 a receiving operand) and §2023:8.4.3.2.3 SR1
        // bars a function-identifier from precisely those. So a non-field target reaching here means the
        // binder's COBOL1632 screen was bypassed, not that this statement needs a fallback: fail loud rather
        // than silently dropping the write-back, which would compute the replacement and discard it.
        if (mutated && !byParts)
        {
            if (ins.Target is not BoundFieldOperand fieldTarget)
            {
                body.Add(EmitText.LoudStmt(b, "INSPECT REPLACING/CONVERTING over a non-field identifier-1 (ISO §2023:8.4.3.2.3 SR1 — the "
                    + "InspectBinder screen should have rejected this with COBOL1632)"));
                return body.ToImmutable();
            }
            body.Add(EmitStore(b, fieldTarget.Place, Image()));
        }
        return body.ToImmutable();
    }

    /// <summary>Whether the statement changes an identifier-1 whose changed positions can be stored where they stand.</summary>
    private bool StoresParts(BoundInspect ins) => (ins.Replacing.Count > 0 || ins.Converting is not null) && ins.Target is BoundFieldOperand target && Places.StoresParts(target.Place);

    private static int TallyKind(InspectTallyKind k) => k switch
    {
        InspectTallyKind.All => CobolInspect.TallyAll,
        InspectTallyKind.Leading => CobolInspect.TallyLeading,
        InspectTallyKind.Trailing => CobolInspect.TallyTrailing,
        _ => CobolInspect.TallyCharacters,
    };

    private static int ReplaceKind(InspectReplaceKind k) => k switch
    {
        InspectReplaceKind.All => CobolInspect.ReplaceAll,
        InspectReplaceKind.First => CobolInspect.ReplaceFirst,
        InspectReplaceKind.Leading => CobolInspect.ReplaceLeading,
        InspectReplaceKind.Trailing => CobolInspect.ReplaceTrailing,
        _ => CobolInspect.ReplaceCharacters,
    };

    /// <summary>Can storing <paramref name="counter"/> change what identifier-1 reads (§2023:14.9.22.4 GR13's identifier-1
    /// overlap, GR19's format 3 hand-over)? A function-identifier identifier-1 never: its image is read once, into the
    /// statement's image local (see <see cref="MayReadStorageOf"/>).</summary>
    private static bool CounterMayOverlapTarget(BoundInspect ins, Place counter) => MayReadStorageOf(ins.Target, counter);

    /// <summary>Can storing <paramref name="counter"/> change anything the TALLYING cycle reads, identifier-1 or any
    /// operand's pattern or BEFORE/AFTER delimiter (§2023:14.9.22.4 GR13: identifier-1, identifier-3 or identifier-4 in the
    /// storage of identifier-2)? <paramref name="inputs"/> holds those that are data items (<see cref="MayReadStorageOf"/>).</summary>
    private static bool CounterMayChangeInputs(StorageOverlap.Operands inputs, Place counter) => inputs.MayShareStorage(counter);

    /// <summary>Does reading <paramref name="op"/> again possibly read the storage <paramref name="counter"/> names? Only a
    /// data-item reference can: it does when <see cref="StorageOverlap"/> cannot prove it disjoint. A literal or a
    /// figurative reads no storage. A function-identifier never does, whatever its arguments: it
    /// "references a temporary data item whose value is determined when the function is referenced at runtime"
    /// (§2023:8.4.3.2.4 GR1), and INSPECT references each identifier once (§2023:14.9.22.4 GR6), identifier-1 into the
    /// statement's image, any other operand into its own local (<c>EmitBody</c>'s <c>Once</c>), so no counter can
    /// occupy that temporary item and GR13's overlap cannot arise. Re-evaluating it after a counter store would
    /// evaluate one reference twice: <c>INSPECT FUNCTION UPPER-CASE(G) TALLYING T
    /// ...</c> with T inside G would count the counter's new digit, and <c>INSPECT FUNCTION CURRENT-DATE</c> would read the clock
    /// twice. GnuCOBOL 3.2 evaluates the function once.</summary>
    private static bool MayReadStorageOf(BoundOperand? op, Place counter) =>
        op is BoundFieldOperand f && StorageOverlap.MayShareStorage(counter, f.Place);

    /// <summary>Store the replaced/converted image back into identifier-1 by its storage shape: a group through the
    /// one group value writer in the alphabet it was read in (a Tier-B view group splices its window); an elementary
    /// item (alphanumeric / numeric-edited / a numeric item's character image) takes the image directly, except a
    /// signed numeric item, whose replaced characters are stored beside the retained original sign, a zero magnitude
    /// included (§2023:14.9.22.4 GR4 d, <see cref="ZonedImage.RetainSign"/>). A replacement need not be a digit: GR17 b)
    /// says each matched occurrence "is replaced by literal-3", in a signed item as in an unsigned one.</summary>
    private EmitStmt EmitStore(EmitBuilder b, Place p, EmitExpr image)
    {
        // A reference-modified identifier-1 is the elementary alphanumeric unique item of §2023:8.4.3.3.4 GR6: the
        // replaced image splices into it (a GROUP inner does not fall into the group arm).
        if (p is RefModPlace slice) return Places.WriteExamined(slice, image);
        // A group identifier-1 (§2023:14.9.22.3 SR1, "an alphanumeric or national group item"): the one group value
        // writer, in the alphabet the read used (a national group's national positions, never its byte image),
        // over the sending extent, §2023:14.9.22.4 GR1 sizes identifier-1 "as a sending data item", so
        // an occurs-depending group splices back over exactly its current-count part, positions past it unmodified.
        if (p.Item.IsGroup)
            return Places.WriteGroupValue(p, image, "INSPECT REPLACING/CONVERTING into group", AccessDir.Sending);
        // A numeric elementary identifier-1 is character-image stored: INSPECT is its character channel
        // (UsageCollectionPass.Visit(BoundInspect)). REPLACING / CONVERTING deposit characters, and
        // GR4 d) says "if identifier-1 is a signed numeric item, the original value of the sign is retained upon
        // completion of the INSPECT statement": a native value carrier holds no negative zero, so a replaced
        // image sent through a `long` would turn `S9(3) VALUE -5` `REPLACING ALL "5" BY "0"` into +0 (`00{` for `00}`).
        // A Tier-B view and a promoted leaf are the whole shape set (the invariant below). An OCCURS DYNAMIC element
        // is a promoted leaf too: its occurrence is promoted by the same rule (StorageFormPass.Classify), so the
        // table is a CobolDynTable<string> and the element holds the negative zero.
        if (p.Item.Pic is { Category: PicCategory.Numeric, IsFloat: false } pic)
        {
            if (!(p.Item.StoreAsImage || p is RedefViewPlace))
                throw new InvalidOperationException(
                    $"INSPECT identifier-1 '{p.Item.ClrName}' is a numeric item stored natively; UsageCollectionPass must have promoted it to its character image");
            // The replaced characters are stored as they are: the statement was "written to reference the redefined data item"
            // (GR4 b), and nothing converts what it leaves there to a number.
            if (pic.Signed)
            {
                // Beside them, the sign the original image carries, in the item's sign convention (GR4 d). A value cannot carry
                // a sign over a zero, so the sign is read off the image. That read is the store side re-deriving the
                // original's sign, not INSPECT's sending read of the operand.
                return Write(p, b.Call(RuntimeRefs.ZonedImage.RetainSign, null, image, Places.Read(p), Places.Profile(p.Item)));
            }
        }
        return Write(p, image);   // character-image stored: alphanumeric, numeric-edited, a numeric item's image
    }

    /// <summary>The store of <paramref name="value"/> into <paramref name="p"/> (<see cref="PlaceTree.Write"/>).</summary>
    private EmitStmt Write(Place p, EmitExpr value) => Places.Write(p, value);

    /// <summary>The places of the unit's emit tree.</summary>
    private PlaceTree Places => ctx.RequiredTree("INSPECT").Places;
}
