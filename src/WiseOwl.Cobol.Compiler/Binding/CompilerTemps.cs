// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>
/// The compiler-synthesized temporary items of one <see cref="DataBinder"/>:
/// the level-1 items the procedure binders mint (a property reference's, an inline method invocation's, a
/// user function's result, an object view's, SELF's, a sending value's) each cloned from a model item's description and
/// appended to the binder's roots so the emitters declare it like any other item. While a method or a clause operand is bound
/// (<c>ProcedureBindState.TemporaryOwner</c>), it is also given to that owner, whose code declares it as a local of the activation. <see cref="Create"/> is the one
/// constructor; the <c>For…</c> members name the object-reference families that go through it.
/// </summary>
internal sealed class CompilerTemps(DataBinder data)
{
    /// <summary>Synthesize the GR1/GR2/GR3 compiler temp for one property reference: a level-1 elementary
    /// item cloned from the accessor's crossing description (<paramref name="model"/> = the GET RETURNING
    /// item or the SET formal, identical by the §2023:13.18.42 clone rule and the §2023:11.7.3 SR7 single-USING accessor
    /// check). One temp per REFERENCE (GR1 temp-1 / GR2 temp-2; GR3 reuses one, the caller decides). <paramref name="written"/> is
    /// the property as the source writes it, which a diagnostic about the temp names (<see cref="Create"/>).</summary>
    internal DataItem ForProperty(DataItem model, string prop, string written) =>
        ForResult(model, "__PROP-TEMP-", "__prop", prop, written);

    /// <summary>Synthesize the §2023:8.4.3.4.4 GR1 b)/c) temporary of one inline method invocation:
    /// "temp-identifier has the same description, class, and category as the RETURNING parameter in
    /// the specification of the method identified by literal-1", and it "is a temporary item that exists for
    /// the purpose of effecting the inline invocation in this way and for no other purpose". <paramref
    /// name="model"/> is that RETURNING item, so the delivery into the temp is an identity crossing,
    /// which is why the §2023:14.8.3.3 conformance check the written-RETURNING form runs has nothing to say here.
    /// It is made by the same <see cref="Create"/> as the property and user-function temporaries.</summary>
    internal DataItem ForInvocation(DataItem model, string method, string written) =>
        ForResult(model, "__INV-TEMP-", "__inv", method, written);

    /// <summary>Synthesize the temporary a function-identifier references (§2023:8.4.3.2.4 GR1): "the description, class, and category of the
    /// temporary data item is that specified by the description in the linkage section of the item specified in the RETURNING phrase". A numeric result of a function this
    /// compilation group does not compile (<paramref name="compiledHere"/> false) can hold content no value tells, and nothing here says whether it does, so the temporary's storage is
    /// the <see cref="FormalCarrier.Result"/>; the temporary of one compiled here takes the storage form of the function's own item (<c>StorageFormPass</c>).</summary>
    internal DataItem ForFunction(DataItem model, string function, string written, bool compiledHere)
    {
        var temp = ForResult(model, "__FNRES-", "__fnres", function, written);
        if (!compiledHere && ActivationCrossing.HoldsAnyCharacters(temp)) temp.ResidentCarrier = new FormalCarrier.Result();
        return temp;
    }

    /// <summary>The temporary an activation places a result in. When the RETURNING item leaves its count behind
    /// (<see cref="OdoModel.CountLeftBehind"/>), the temporary's table depends on a count item minted with it, which the activation
    /// stores: every reader of the group's length then finds it where it finds a declared item's.</summary>
    private DataItem ForResult(DataItem model, string cobolPrefix, string csPrefix, string tag, string written)
    {
        var temp = Create(model, cobolPrefix, csPrefix, tag, written);
        if (OdoModel.CountLeftBehind(model) && RecordTree.OdoTableBeneath(temp) is { OccursSpec: { } spec })
        {
            var count = new DataItem { Level = 1, CobolName = "__COUNT", ClrName = "__count", Pic = PicInfo.BinaryItem(Usage.BinaryDouble, signed: true) };
            spec.Depending = Create(count, "__RESCNT-", "__rescnt", tag);
            spec.DependingOccurrence = ClauseOccurrence.None;   // one scalar, whatever occurrence the activated element's data-name-1 is
            spec.CountArrivesWithResult = true;
        }
        return temp;
    }

    /// <summary>The §2002:8.4.2.4.3 GR1 temporary of an inline invocation of the standard class BASE's New or FactoryObject
    /// below the 2014 ACTIVE-CLASS ban: described <paramref name="result"/>, the class view the method's
    /// ACTIVE-CLASS returning item stands for, since that item has no description of its own to clone.</summary>
    internal DataItem ForInvocationObject(ObjectRefDescriptor result, string written) =>
        ForObjectReference(result, "__INV-TEMP-", "__inv", written);

    /// <summary>Synthesize the temporary an object-view references (§2023:8.4.3.5.4 GR1): "This reference
    /// of identifier-1 is treated at compile-time as though it had the description specified by the AS phrase", so the
    /// temporary is a USAGE OBJECT REFERENCE item described <paramref name="view"/>.</summary>
    internal DataItem ForObjectView(ObjectRefDescriptor view, string written) =>
        ForObjectReference(view, "__VIEW-TEMP-", "__view", written);

    /// <summary>Synthesize the temporary SELF references when it is written as an operand: §2023:8.4.3.8.3
    /// SR7 makes SELF class object and category object reference, not universal, and §2023:8.4.3.8.4 GR1 the object the
    /// method was invoked on, the description ACTIVE-CLASS spells (§2023:13.18.60.4 GR22e), FACTORY OF in a factory
    /// method.</summary>
    internal DataItem ForSelf(OoClassSymbol containingClass, bool factory) =>
        ForObjectReference(containingClass.ActiveClass(factory),
            "__SELF-TEMP-", "__self", "SELF");

    /// <summary>Synthesize the "unique data item of class pointer" an address-identifier creates (§2023:8.4.3.11.4 GR1,
    /// §2023:8.4.3.12.4 GR1, §2023:8.4.3.13.4 GR1), described as the pointer the identifier is: a data-pointer restricted to
    /// the type of identifier-1 when that is a strongly-typed group or a restricted data-pointer (§2023:8.4.3.11.4 GR2), a
    /// program-pointer restricted to the program-prototype it names (§2023:8.4.3.13.4 GR3), a function-pointer restricted to
    /// the function-prototype it names (§2023:8.4.3.12.4 GR3; the identifier-1 arm names none before run time). A strongly-typed group that is a
    /// subordinate of its type declaration is restricted to its own description, so that item stands as the declaration.</summary>
    internal DataItem ForAddress(BoundAddressOperand address, string written)
    {
        PicInfo pic;
        if (address.Data is { } area)
        {
            var type = StrongTypeModel.AddressOfRestriction(area.Item);
            pic = PicInfo.PointerItem(type.Name) with { RestrictedTypeDecl = type.Member ?? type.Declaration };
        }
        else pic = address.Function is { } function ? PicInfo.FunctionPointerItem(function.Prototype ?? "") : PicInfo.ProgramPointerItem(address.Program?.Prototype);
        var model = new DataItem { Level = 1, CobolName = "__ADDR", ClrName = "__addr", Pic = pic };
        model.RestrictedPrototype = address.Function?.Restriction
            ?? data.Symbols.Prototypes.RestrictedProgramPrototypeOf(model);   // null for a data-pointer and an unrestricted program-pointer
        PrototypeSignatures.StampContentRestrictions([model]);
        return Create(model, "__ADDR-TEMP-", "__addr", address.Data is not null ? "DATA" : address.Function is null ? "PROGRAM" : "FUNCTION", written);
    }

    /// <summary>Synthesize the temporary that holds the object a receiving object-property reference identified:
    /// identifier-3 is evaluated into it once, when the statement identifies the receiver, and the property's GET
    /// and SET both reach that object (§2023:8.4.3.9.4 GR3, one temporary, one property of one object), however the
    /// statement changes identifier-3's subscripts in between. Described as identifier-3 is.</summary>
    internal DataItem ForIdentifiedObject(ObjectRefDescriptor description, string written) =>
        ForObjectReference(description, "__OBJ-TEMP-", "__obj", written);

    /// <summary>The one object-reference temporary: a USAGE OBJECT REFERENCE item described
    /// <paramref name="description"/>, the description every object-reference rule then asks of it. The same
    /// <see cref="Create"/> as the other temporaries; each client names its own fixed family.</summary>
    private DataItem ForObjectReference(ObjectRefDescriptor description, string cobolPrefix, string csPrefix, string written)
    {
        var model = new DataItem
        {
            Level = 1, CobolName = "__OREF", ClrName = "__oref",
            Pic = PicInfo.ObjectReferenceItem(description),
        };
        return Create(model, cobolPrefix, csPrefix, description.Name ?? "UNIVERSAL", written);
    }

    /// <summary>Synthesize the item a CALL that names no prototype passes for an integer value, <c>LENGTH OF identifier</c> or an integer
    /// literal: a four-byte binary integer.</summary>
    internal DataItem ForBinaryArgument(string written) =>
        Create(new DataItem { Level = 1, CobolName = "__INTEGER", ClrName = "__integer", Pic = PicInfo.BinaryItem(Usage.BinaryLong, signed: true) },
            "__INTEGER-TEMP-", "__integer", "OF", written);

    /// <summary>Synthesize the item that holds the occurrence number of an index-name written as an operand, where a compatibility mode admits one
    /// (<see cref="Editions.RelaxedRules.IndexNameAsOperand"/>): a signed integer of nine digits, the size GnuCOBOL gives an index.</summary>
    internal DataItem ForIndexOccurrence(string written) =>
        Create(new DataItem { Level = 1, CobolName = "__OCCURRENCE", ClrName = "__occurrence",
                Pic = new PicInfo(PicCategory.Numeric, Usage.Display, Length: 9, Digits: 9, Scale: 0, Signed: true) },
            "__OCCURRENCE-TEMP-", "__occurrence", "OF", written);

    /// <summary>Synthesize the item a BY CONTENT argument is converted to for a method whose parameter is of the other kind than <paramref name="formal"/>
    /// (<see cref="Bound.BoundInvokeArg.ConvertedForOtherKind"/>): the elementary <c>PIC X(n)</c> item an alphanumeric group of n positions is equivalent to
    /// (§2023:9.3.8.2.3), and an alphanumeric group of n positions for an elementary item.</summary>
    internal DataItem ForArgumentOfOtherKind(DataItem formal)
    {
        var model = formal.IsGroup ? AlphanumericItem(1, formal.ImageWidth) : AlphanumericGroup(formal.Pic!.Length);
        return Create(model, "__ARG-TEMP-", "__arg", "OTHER-KIND");
    }

    /// <summary>The description of an alphanumeric group item of <paramref name="positions"/> character positions, its content one elementary item.</summary>
    internal static DataItem AlphanumericGroup(int positions)
    {
        var group = new DataItem { Level = 1, CobolName = "FILLER", ClrName = "__content" };
        group.AddMember(AlphanumericItem(2, positions));
        return group;
    }

    private static DataItem AlphanumericItem(int level, int length) => new()
    {
        Level = level, CobolName = "FILLER", ClrName = "__content",
        Pic = new PicInfo(PicCategory.Alphanumeric, Usage.Display, length, Digits: 0, Scale: 0, Signed: false),
    };

    /// <summary>The one description of a run-time-length character carrier (§2023:8.5.1.10.4, a dynamic-length elementary item "used as a sending operand … is treated as a fixed-length
    /// data item whose length is the dynamic-length elementary item's current length"): a PICTURE of the category and usage with no static length. The temporary created from it is
    /// given the §2023:8.5.1.10 limit. A sending value whose length is known at run time (<c>SendingValueTemp</c>) and the item of <see cref="ForExaminedCharacters"/> are this one
    /// shape.</summary>
    internal static DataItem CharacterCarrier(string cobolName, string csName, PicCategory category, Usage usage) => new()
    {
        Level = 1, CobolName = cobolName, ClrName = csName,
        Pic = new PicInfo(category, usage, Length: 0, Digits: 0, Scale: 0, Signed: false),
    };

    /// <summary>The usage of a function result's character carrier: NATIONAL for category national, BIT for category boolean,
    /// DISPLAY otherwise. A boolean function's returned value "is a boolean item of usage bit" (ISO §2023:15.13.4 RV1), and
    /// §2023:15.2 GR2 gives every boolean function "an implicit usage bit" - so the temporary that stands for it has that usage,
    /// or a MOVE of it into a group (§2023:14.9.25.4 GR4's move "without conversion of data from one form of internal
    /// representation to another") copies its '0'/'1' TEXT, a DISPLAY representation the function never had
    /// (`MOVE FUNCTION BOOLEAN-OF-INTEGER(255 8) TO G8` must store 11111111, not 00110001).</summary>
    internal static Usage CharacterUsage(PicCategory category) => category switch
    {
        PicCategory.National => Usage.National,
        PicCategory.Boolean => Usage.Bit,
        _ => Usage.Display,
    };

    /// <summary>
    /// <b>The conceptual sending item</b> of a statement whose own general rule defines an elementary sender and
    /// then stores it "according to the rules for the MOVE statement". ISO §2023:14.9.48.4 GR11c:
    /// "The characters examined, excluding any delimiting characters, shall be treated as an elementary national
    /// data item if identifier-1 is of category national, and otherwise as an elementary alphanumeric data item,
    /// and shall be moved into the current receiving area according to the rules for the MOVE statement": and
    /// GR11 d) says the same of the delimiting characters.
    /// <para>The item has a run-time length (the number of characters examined), so it is the
    /// <see cref="CharacterCarrier"/> shape, limited only by the largest character value the runtime carries. The
    /// statement's emitter writes the characters into it and the receiver's store is an ordinary
    /// <c>BoundMove</c> from it, bound through <c>MoveBinder.BindMoveOf</c>, so every receiver shape the
    /// MOVE statement knows (ANY LENGTH, reference-modified, dynamic-length, national, group, JUSTIFIED, numeric)
    /// is stored by the one MOVE mechanism rather than by a verb-private copy of it.</para>
    /// <para>No step ahead of the statement fills it: its value is produced inside the
    /// statement, once per receiving area, by the carrying statement itself.</para></summary>
    /// <param name="category">Category alphanumeric or national, GR11 c)'s two cases.</param>
    /// <param name="tag">A short source tag for the temp's synthesized names.</param>
    internal DataItem ForExaminedCharacters(PicCategory category, string tag)
    {
        var temp = Create(CharacterCarrier("__CONCEPT", "__concept", category, CharacterUsage(category)), "__CONCEPT-", "__concept", tag);
        temp.IsDynamicLength = true;
        temp.DynMaxSize = WiseOwl.Cobol.Runtime.Values.Text.CobolDynString.MaxLength;
        return temp;
    }

    /// <summary>The (temp, model) clone pairs <see cref="Create"/> produced (and the table and grid members of
    /// <see cref="CreateTable"/> and <see cref="CreateGrid"/>). <c>StorageFormPass</c> re-syncs each temporary's storage with its model's
    /// after every procedure has bound: <c>StoreAsImage</c> is still mutable while procedure bodies bind (a ref-mod store or a figurative
    /// MOVE inside the model's own unit can set it after a temporary has been cloned from it).</summary>
    internal List<(DataItem Temp, DataItem Model)> Clones { get; } = [];

    /// <summary>The numeric temporaries that hold their model's CONTENT (<see cref="BoundHoldContent"/>), each with the model: <c>StorageFormPass</c> gives the temporary
    /// the storage form it settled for the model.</summary>
    internal List<(DataItem Temp, DataItem Model)> ContentClones { get; } = [];

    /// <summary>The one synthesized-compiler-temporary constructor: a level-1 item cloned from <paramref name="model"/>'s description,
    /// appended to <see cref="ForestSlice.Roots"/> so the emitters declare it like any other item. A GROUP model deep-clones its
    /// subtree (the §2023:8.4.3.2.4 GR1 "description … is that specified by the description in the linkage
    /// section" for a group RETURNING item) via <see cref="CloneNode"/>, structurally like the TYPEDEF
    /// <c>CloneItem</c> but unregistered: a temp's subordinates are never referenceable (a function result is
    /// only ever a whole sending operand, §2023:8.4.3.2.3 SR1), and registering the callee's LINKAGE member names
    /// in the caller's scope would collide/ambiguate legal caller names. The pair is recorded for the
    /// post-bind <c>StoreAsImage</c> re-sync (see <see cref="Clones"/>); a group temp's
    /// numeric-DISPLAY leaves are promoted by the <c>UsageCollectionPass</c> whole-group collection instead
    /// (the temp is a <c>BoundCallProgram.Returning</c> whole-group operand).
    /// <para>The description is not listed here. §2023:8.4.3.2.4 GR1 gives the temporary "the
    /// description, class, and category" of the RETURNING item (the whole entry, not a chosen subset) and
    /// this constructor spells none of its clauses by hand (a hand-written PICTURE, SIGN, JUSTIFIED, BLANK WHEN ZERO and USAGE on a subordinate
    /// would lose GROUP-USAGE, so a <c>GROUP-USAGE NATIONAL</c> result would measure 8 where
    /// the byte-identical working-storage item measures 4). Every clause goes through the one
    /// <see cref="DescriptionCopier"/>, for a <see cref="DescriptionReceiver.Temporary"/>.</para>
    /// <para><paramref name="written"/> is the identifier the temporary stands for, as the source writes it: a diagnostic that names the
    /// temporary (<see cref="DataItem.DisplayName"/>) names that, for the source spells no other name of it. Null for a temporary that
    /// holds a value already screened under its own operand's name.</para></summary>
    internal DataItem Create(DataItem model, string cobolPrefix, string csPrefix, string tag, string? written = null)
    {
        var t = new DataItem
        {
            Level = 1,
            CobolName = cobolPrefix + data.NextUid,
            WrittenName = written,
            ClrName = csPrefix + data.NextUid + "_" + CsNames.WordIdentifier(tag),
            IsCompilerTemp = true,   // marks the item as one the source does not declare
            IsImported = model.IsImported,   // an imported model has no entry, so no edition gate, in this compilation
            // StoreAsImage is not copied here: StorageFormPass derives the temporary's storage from its model's state
            // as it stands before the whole-group promotion, once every procedure has bound.
        };
        DescriptionCopier.Copy(model, t, DescriptionReceiver.Temporary);
        // a group subordinate to a strongly-typed item is strongly typed with no TYPE clause of its own (ISO §2023:8.5.3.1), which its clone, a record, has no other item to say
        t.StrongType |= StrongTypeModel.IsStrongGroup(model);
        t.Uid = data.TakeUid();
        // A temporary made while an operand is bound on trial stands in no statement: it is a description, asked how it meets a parameter.
        bool declared = !data.Edition.OnTrial;
        // A temporary belongs to the activation that executes its statement (§2023:9.3.4, §2023:14.6.4): in a method, or in a clause
        // operand's evaluation, it is a local of the code that runs, never a member of the object every activation shares.
        if (declared && data.Procedure.TemporaryOwner.Current is { } owner)
        {
            t.ActivationLocal = new MethodDataLocal(t);
            data.Linkage.SuppressRootField(t.ClrName);
            owner.Add(t);
        }
        if (model.IsGroup)
        {
            CloneSubordinates(model, t);
            LinkDepending(model, t, model, t);
        }
        if (!declared) return t;
        data.State.Forest.AddTemporaryRoot(t);
        // A value that rides managed slots crosses a program or function activation only as an AREA, delivered into the temporary
        // (a function's result) or passed from it (§2023:14.8.2.2), so its storage is a cell.
        data.ClaimTemporarySlotCarriedCell(t, "temporary");
        Clones.Add((t, model));
        return t;
    }

    /// <summary>A compiler-temp TABLE: a level-1 group holding one table whose element is a clone of
    /// <paramref name="element"/>'s description - the held form of a table(ALL) function argument (<c>BoundHoldTableAll</c>). The
    /// table has <paramref name="occurs"/> occurrences, or - when that is null - is a dynamic-capacity table (§2023:8.5.1.9) whose
    /// capacity the holder sets. It goes through <see cref="Create"/> like every other temporary, over a scratch group
    /// model whose one member is <see cref="CloneNode"/>'s clone of the element with this table's OCCURS clause in place of the
    /// element's own, so the description clauses are copied by the one <see cref="DescriptionCopier"/> and none is listed here.
    /// <paramref name="cell"/> is the table's member, the item an occurrence of it is addressed by; a dynamic table's CAPACITY
    /// register is the one every cloned table gets (<see cref="AddClone"/>).</summary>
    internal DataItem CreateTable(DataItem element, int? occurs, string cobolPrefix, string csPrefix, string tag, out DataItem cell)
    {
        var model = new DataItem { Level = 1, CobolName = cobolPrefix + "MODEL", ClrName = csPrefix + "model" };
        // the element's own OCCURS clause belongs to the table it came from, not to this one
        (int? Occurs, OccursSpec? Spec) table = occurs is null
            ? (null, new OccursSpec { Min = 0, Max = 0, IsDynamic = true })
            : (occurs, null);
        model.AddMember(CloneNode(element, model, table));
        var temp = Create(model, cobolPrefix, csPrefix, tag);
        cell = temp.Children[0];
        if (!data.Edition.OnTrial) Clones.Add((cell, element));   // the member's storage form follows the element's (StorageFormPass)
        return temp;
    }

    /// <summary>A compiler-temp grid: one cell for each occurrence of <paramref name="element"/>, a table element, so a value of each
    /// occurrence is held apart (a VALIDATE default that depends on the occurrence, <c>ValidateBinder.TryHoldDefault</c>). The grid nests
    /// one table per entry of <paramref name="dimensions"/>, outermost first, each a group of no description of its own (a fixed table of that
    /// many occurrences, or for a null entry a dynamic-capacity table, §2023:8.5.1.9, whose capacity grows as a cell is stored, as
    /// <see cref="CreateTable"/>'s does), and
    /// <paramref name="cell"/>, the innermost member, is a clone of the element's description without its own OCCURS clause: the
    /// element's own table, when it has one, is the innermost dimension. A cell is addressed by the element's occurrence numbers, one per
    /// dimension (<c>PlaceBuilder.PlaceForItem</c>). It goes through <see cref="Create"/> like every other temporary.</summary>
    internal DataItem CreateGrid(DataItem element, IReadOnlyList<int?> dimensions, string cobolPrefix, string csPrefix, string tag, out DataItem cell)
    {
        var model = new DataItem { Level = 1, CobolName = cobolPrefix + "MODEL", ClrName = csPrefix + "model" };
        DataItem parent = model;
        for (int i = 0; i < dimensions.Count; i++)
        {
            var table = new DataItem
            {
                Level = 2 + i, CobolName = "FILLER", ClrName = csPrefix + "occ" + (i + 1), Occurs = dimensions[i],
                OccursSpec = dimensions[i] is null ? new OccursSpec { Min = 0, Max = 0, IsDynamic = true } : null,
            };
            parent.AddMember(table);
            parent = table;
        }
        parent.AddMember(CloneNode(element, parent, (null, null)));
        var temp = Create(model, cobolPrefix, csPrefix, tag);
        cell = temp;
        for (int i = 0; i <= dimensions.Count; i++)
            cell = cell.Children[0];
        Clones.Add((cell, element));   // the cell's storage form follows the element's (StorageFormPass)
        return temp;
    }

    /// <summary>Deep-clone one description node under a compiler temp (see <see cref="Create"/>):
    /// fresh <see cref="DataItem.Uid"/> (StructName/ProfileName ride on it), the immutable
    /// <see cref="DataItem.Pic"/> shared, the <see cref="DataItem.ClrName"/> uniquified among siblings, and,
    /// unlike the TYPEDEF <c>CloneItem</c>, NOT registered (no by-name entry, no 88s, no index-names: a temp's
    /// subordinates are unreachable by reference). The name, the position and OCCURS come from
    /// <see cref="DescriptionCopier.NewMember"/> and the clauses from <see cref="DescriptionCopier.Copy"/>, as a TYPE or SAME AS
    /// clone's do.</summary>
    /// <param name="src">The description to copy.</param>
    /// <param name="newParent">The clone's group, or the temporary's own root for its first subordinate.</param>
    /// <param name="table">When given, the clone carries this OCCURS clause in place of the source's own
    /// (<see cref="CreateTable"/>); a subordinate always keeps its own.</param>
    private DataItem CloneNode(DataItem src, DataItem newParent, (int? Occurs, OccursSpec? Spec)? table = null)
    {
        var clone = DescriptionCopier.NewMember(src, src.Level, table);
        DescriptionCopier.Copy(src, clone, DescriptionReceiver.Temporary);
        clone.Uid = data.TakeUid();
        clone.Parent = newParent;
        CloneSubordinates(src, clone);
        return clone;
    }

    /// <summary>The subordinates of <paramref name="src"/>, cloned under <paramref name="clone"/>, but for one that redefines another: it
    /// describes storage the other already has (ISO §2023:13.18.44.4 GR1) and is no larger (§2023:13.18.44.3 SR8), and no reference reaches a
    /// subordinate of a temporary, so without it the temporary has the size and the content of the item it stands for.</summary>
    private void CloneSubordinates(DataItem src, DataItem clone)
    {
        foreach (var child in ClonedChildren(src))
            AddClone(clone, CloneNode(child, clone));
    }

    /// <summary>The subordinates a temporary has of <paramref name="src"/>'s (<see cref="CloneSubordinates"/>), in order.</summary>
    private static IEnumerable<DataItem> ClonedChildren(DataItem src) => src.Children.Where(static c => c.RedefinesTargetName is null);

    /// <summary>An OCCURS DEPENDING TABLE of a temporary depends on the temporary's own data-name-1. The temporary has the description of
    /// <paramref name="model"/>, so where that description places data-name-1 in the group, the item the table depends on is the copy of it the
    /// temporary holds, and the group's current length (§2023:13.18.38.4 GR8 b) is the count that came with its content. The link is the
    /// resolved one (<see cref="OccursSpec.Depending"/>), which <see cref="DataBinder.CloneOccursSpec"/> leaves open because it is a fact of the
    /// receiver's tree; every reader of the length (<c>PlaceBuilder.ResolveDepending</c>) reads it from there, as it does for a declared item.
    /// A data-name-1 the temporary has no copy of leaves the link open for the client that knows its count (<see cref="ForResult"/>,
    /// <c>SendingValueTemp.FreezeOdoExtent</c>).</summary>
    private static void LinkDepending(DataItem src, DataItem clone, DataItem model, DataItem temp)
    {
        if (src.OccursSpec is { Depending: { } depending } && clone.OccursSpec is { } spec && CloneOf(depending, model, temp) is { } own)
            spec.Depending = own;
        foreach (var (child, copy) in ClonedChildren(src).Zip(clone.Children))
            LinkDepending(child, copy, model, temp);
    }

    /// <summary>The item of <paramref name="temp"/> that stands for <paramref name="item"/> of its model, or null when the model does not hold
    /// it or the temporary has no copy of it (<see cref="CloneSubordinates"/>).</summary>
    private static DataItem? CloneOf(DataItem item, DataItem model, DataItem temp)
    {
        if (ReferenceEquals(item, model)) return temp;
        return item.Parent is { } parent && CloneOf(parent, model, temp) is { } owner
            ? ClonedChildren(parent).Zip(owner.Children).FirstOrDefault(pair => ReferenceEquals(pair.First, item)).Second : null;
    }

    /// <summary>Adds <paramref name="clone"/> to its place in a compiler temporary, and gives a dynamic-capacity table its CAPACITY
    /// register (<see cref="Passes.DynamicResolvePass.RegisterOf"/>): the view of the current capacity (§2023:13.18.38.4 GR15), unnamed
    /// here because no reference reaches a temporary's subordinate. A copy without it would have no readable count, so the element moves of
    /// a held variable-length group (§2023:14.6.9.2) could not be built. The register is named after the table once the table has been
    /// added to <paramref name="parent"/>, which fixes the table's name among its siblings.</summary>
    private void AddClone(DataItem parent, DataItem clone)
    {
        parent.AddMember(clone);
        if (clone.OccursSpec is { IsDynamic: true } spec)
            spec.CapacityRegister = Passes.DynamicResolvePass.RegisterOf(parent, clone, name: null, written: null, data.TakeUid());
    }
}
